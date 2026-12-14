#!/usr/bin/env python3
"""
Funnel Convergence & Ratchet Audit Loop Controller (v3.0.0)
Works seamlessly for Mobile/App RE (`re-output/evidence`), Web RE (`web-re-output/evidence`),
and Greenfield/Brownfield Projects (`_bmad-output/implementation-artifacts`).

Enforces 4 mechanical guarantees between Dev implementation and Fresh-Session Independent Audit:
  1. PRE-STORY MACHINE LOCK (`check-entry`): Blocks starting any new Story if `phase-state`/`project-state`
     is locked in `AWAITING_RE4_AUDIT` / `AWAITING_WRE4_AUDIT` / `AWAITING_AUDIT` or if any previously
     implemented Story is missing from `audited_story_ids[]`.
  2. STAGE 7 AUTO-LOCK (`lock-story`): Locks state to `AWAITING_RE4_AUDIT` / `AWAITING_WRE4_AUDIT` /
     `AWAITING_AUDIT`, registers `STORY-XXX` at Cycle 1 (`FULL_AUDIT`), and prints the mandatory Persian
     Fresh-Session Audit Alert prompt.
  3. FUNNEL CONVERGENCE & RATCHET ARBITER (`evaluate`):
     - Evidence-Gated Findings: BLOCKER/SHOULD_FIX without reproducible `proof_ref` are deferred to `backlog-nits.md`.
     - Ratchet Rule: Every fixed BLOCKER/SHOULD_FIX MUST declare `regression_test_added` (prevents ping-pong).
     - Narrowing Funnel: Cycle 1=FULL_AUDIT | Cycle 2=VERIFY_AND_UNMASK | Cycle 3=HARD_CONVERGENCE.
       `NIT` and out-of-funnel findings are auto-routed to `backlog-nits.md` and never block convergence.
     - Oscillation Circuit Breaker: Any `reopen_count >= 1` OR open/pending/missing-ratchet/failed-gates at `max_cycles`
       exits `3` (`CIRCUIT_BREAKER_RCA`) to force Root Cause Analysis instead of infinite patching.
     - Full Evidence Preservation (Load Minimal): `--run-gates` writes raw stdout/stderr of each gate to separate
       disk artifacts under `<evidence_dir>/logs/` and includes only artifact paths + exit codes in JSON output.
     - Dispatch Mode (`--dispatch`): Read-only orchestration query for `run_audit_loop.sh`—ensures Cycle 1
       dispatches Fresh Auditor (never Dev Fixer and never auto-converges) without double-incrementing cycles.
  4. AUTO-UNLOCK ON CONVERGENCE: When all blocking gaps are VERIFIED_CLOSED with regression tests and
     machine gates pass, appends `STORY-XXX` to `audited_story_ids[]`, unlocks state back to
     `IMPLEMENTATION`, and exits `0` (`CONVERGED`).

Exit Codes:
  0  = PASS / CONVERGED (or entry allowed / story locked)
  1  = BLOCKED_ENTRY / VALIDATION_ERROR
  3  = CIRCUIT_BREAKER_RCA (oscillation or max_cycles exceeded with unresolved items)
  10 = CONTINUE_DEV_FIX (open gaps, missing ratchet tests, or failed gates -> send to Dev session)
  11 = CONTINUE_FRESH_AUDIT (awaiting Cycle 1 audit or fixes ready for verification -> send to Fresh Auditor session)
"""

import argparse
import json
import os
import hmac
import hashlib
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")

def compute_approval_hmac(story_id: str, ref: str, status: str, secret: str) -> str:
    msg = f"{story_id}:{ref}:{status.upper()}".encode("utf-8")
    return hmac.new(secret.encode("utf-8"), msg, hashlib.sha256).hexdigest()



def detect_mode_and_paths(project_root: Path, mode_arg: str) -> Tuple[str, Path, Path, Path, Path, str]:
    re_ev = project_root / "re-output" / "evidence"
    web_ev = project_root / "web-re-output" / "evidence"
    gf_ev = project_root / "_bmad-output" / "implementation-artifacts"
    if mode_arg == "auto":
        if (web_ev / "web-phase-state.json").exists() or (web_ev / "web-phase-state.schema.json").exists():
            mode = "web"
        elif (re_ev / "phase-state.json").exists() or (re_ev / "phase-state.schema.json").exists():
            mode = "app"
        elif (gf_ev / "project-state.json").exists():
            mode = "greenfield"
        else:
            mode = "greenfield" if (project_root / "START-HERE.md").exists() else "app"
    else:
        mode = mode_arg

    if mode == "web":
        ev_dir = web_ev
        ps_file = ev_dir / "web-phase-state.json"
        nits_file = project_root / "web-re-output" / "backlog-nits.md"
        lock_state = "AWAITING_WRE4_AUDIT"
    elif mode in ("greenfield", "brownfield"):
        ev_dir = gf_ev
        ps_file = ev_dir / "project-state.json"
        nits_file = ev_dir / "backlog-nits.md"
        lock_state = "AWAITING_AUDIT"
    else:
        ev_dir = re_ev
        ps_file = ev_dir / "phase-state.json"
        nits_file = project_root / "re-output" / "backlog-nits.md"
        lock_state = "AWAITING_RE4_AUDIT"

    loop_file = ev_dir / "audit-loop-state.json"
    return mode, ev_dir, ps_file, loop_file, nits_file, lock_state


def load_json_safe(path: Path) -> Optional[Dict[str, Any]]:
    if not path.is_file():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def save_json(path: Path, data: Dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")



CRITICAL_PATH_PATTERNS = [
    r"(^|/)auth(/|$|[._-])",
    r"(^|/)security(/|$|[._-])",
    r"(^|/)migrations?(/|$|[._-])",
    r"(^|/)schema(\.|/|$|_)",
    r"(^|/)guards?(/|$|[._-])",
    r"(^|/)rbac(/|$|[._-])",
    r"(^|/)permissions?(/|$|[._-])",
    r"(^|/)payments?(/|$|[._-])",
    r"(^|/)billing(/|$|[._-])",
    r"(^|/)crypto(/|$|[._-])",
    r"(^|/)tokens?(/|$|[._-])",
    r"(^|/)sessions?(/|$|[._-])",
    r"(^|/)projects/[^/]+/src/lib/",
    r"(^|/)libs/[^/]+/",
    r"(^|/)packages/shared/",
    r"(^|/)core/(routing|router|di|state)/",
]


def find_ticket_declared_tier(project_root: Path, story_id: str) -> Optional[int]:
    """
    Scan BMAD v7 Ticket Tree (`_bmad-output/**/tickets.toml`) for declared `tier`
    or `critical = true` for `story_id` without requiring external TOML packages.
    """
    bmad_out = project_root / "_bmad-output"
    if not bmad_out.is_dir():
        return None
    for tf in sorted(bmad_out.rglob("tickets.toml")):
        try:
            raw = tf.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        blocks = re.split(r"(?m)^\s*\[+", raw)
        for blk in blocks:
            if not re.search(rf'\b{re.escape(story_id)}\b', blk):
                continue
            m_tier = re.search(r"(?m)^\s*tier\s*=\s*([1-4])\b", blk)
            if m_tier:
                return int(m_tier.group(1))
            if re.search(r"(?im)^\s*critical\s*=\s*true\b", blk):
                return 3
    return None


class GitScanError(RuntimeError):
    """Raised when git diff/status scanning fails inside a Git repository (fail-closed)."""


def detect_critical_changed_files(project_root: Path, explicit_files: Optional[List[str]] = None, skip_git_scan: bool = False) -> List[str]:
    """
    Fail-closed critical path detector: unions explicit `--changed-files` with real Git diff/untracked files.
    Any git command failure inside a `.git` repository raises GitScanError instead of silently continuing.
    """
    seen = set()
    candidates: List[str] = []
    if explicit_files:
        for f in explicit_files:
            p = f.replace("\\", "/").lstrip("./")
            if p and p not in seen:
                seen.add(p)
                candidates.append(p)
    if not skip_git_scan and (project_root / ".git").exists():
        try:
            head_check = subprocess.run(["git", "rev-parse", "--verify", "HEAD"], cwd=str(project_root), capture_output=True, text=True, timeout=5)
            has_head = (head_check.returncode == 0)
            git_cmds = [
                ["git", "diff", "--cached", "--name-only"],
                ["git", "ls-files", "--others", "--exclude-standard"],
            ]
            if has_head:
                git_cmds.insert(0, ["git", "diff", "--name-only", "HEAD"])
            for git_cmd in git_cmds:
                r = subprocess.run(git_cmd, cwd=str(project_root), capture_output=True, text=True, timeout=10)
                if r.returncode != 0:
                    raise GitScanError(f"Git scan command failed ({' '.join(git_cmd)}, rc={r.returncode}): {(r.stderr or r.stdout).strip()[:200]}")
                for ln in r.stdout.splitlines():
                    p = ln.strip().replace("\\", "/").lstrip("./")
                    if p and p not in seen:
                        seen.add(p)
                        candidates.append(p)
        except GitScanError:
            raise
        except Exception as exc:
            raise GitScanError(f"Git scan execution error: {exc}") from exc

    matched: List[str] = []
    for path_str in candidates:
        low = path_str.lower()
        if any(re.search(pat, low) for pat in CRITICAL_PATH_PATTERNS):
            matched.append(path_str)
    return sorted(set(matched))


def build_fresh_epic_audit_prompt(epic_id: str, cycle: int, open_verify_ids: List[str], mode: str = "auto") -> str:
    mode_flag = f"--mode {mode} " if mode and mode != "auto" else ""
    base = (
        f"[FRESH SESSION REQUIRED — EPIC AUDIT CYCLE {cycle}/3 ({funnel_mode_for_cycle(cycle)})]\n"
        f"Open a NEW chat session (never self-audit). Run BMAD v7 `bmad-retrospective` + `@INDEPENDENT-ADVERSARIAL-AUDIT.md` "
        f"across the unified diff of Epic {epic_id} (READ-ONLY ON CODEBASE).\n"
    )
    if cycle == 1:
        base += "Scope: Full end-of-epic independent audit across all Stories in the Epic. Record proven BLOCKER/SHOULD_FIX gaps with proof_ref.\n"
    elif cycle == 2:
        base += f"Scope (NARROWING FUNNEL): Verify fixes + regression tests for {open_verify_ids}, direct regressions, and unmasked blockers only.\n"
    else:
        base += f"Scope (HARD CONVERGENCE): Close remaining gaps {open_verify_ids} and verify machine gates pass.\n"
    base += (
        f"End turn by running: `rtk bypass python3 scripts/audit_loop_controller.py {mode_flag}evaluate --epic {epic_id} --run-gates --summary` "
        f"and printing a 5-6 line Caveman Epic Card (zero EPIC-XX-summary.md file on disk)."
    )
    return base


def default_loop_state(mode: str, max_cycles: int = 3) -> Dict[str, Any]:
    return {
        "schema_version": "2.2.0",
        "mode": mode,
        "max_cycles": max_cycles,
        "stories": {},
        "epics": {},
        "updated_at": now_iso(),
    }


def funnel_mode_for_cycle(cycle: int) -> str:
    if cycle <= 1:
        return "FULL_AUDIT"
    if cycle == 2:
        return "VERIFY_AND_UNMASK"
    return "HARD_CONVERGENCE"


def append_nits_to_backlog(nits_file: Path, story_id: str, nits: List[Dict[str, Any]]) -> None:
    if not nits:
        return
    nits_file.parent.mkdir(parents=True, exist_ok=True)
    existing = (
        nits_file.read_text(encoding="utf-8")
        if nits_file.is_file()
        else "# Non-Blocking Audit Backlog (NITs & Out-of-Funnel Notes)\n\n"
    )
    lines_to_add = []
    for g in nits:
        marker = f"{story_id} | {g['gap_id']}"
        if marker not in existing:
            lines_to_add.append(f"- `{marker}` ({g.get('category', 'GENERAL')}): {g.get('summary', '')}\n")
    if lines_to_add:
        nits_file.write_text(existing + "".join(lines_to_add), encoding="utf-8")


def _eval_cmd_str(target_id: str, mode: str, is_epic: bool = False) -> str:
    mode_flag = f" --mode {mode}" if mode != "auto" else ""
    target_flag = "--epic" if is_epic else "--story"
    return f"python3 scripts/audit_loop_controller.py{mode_flag} evaluate {target_flag} {target_id} --run-gates --summary"


def build_fresh_audit_prompt(story_id: str, cycle: int, open_verify_ids: List[str], mode: str = "auto") -> str:
    eval_cmd = _eval_cmd_str(story_id, mode)
    if cycle <= 1:
        return (
            f"@START-HERE.md Run Independent Audit (Cycle 1 — FULL_AUDIT) for {story_id}. "
            f"Every BLOCKER or SHOULD_FIX finding must include a reproducible proof_ref recorded in audit-loop-state.json. "
            f"Finish by running `{eval_cmd}` (with `RTK_DISABLED=1` / `rtk bypass` when RTK is active)."
        )
    if cycle == 2:
        ids_str = ", ".join(open_verify_ids) if open_verify_ids else "Cycle 1 findings"
        return (
            f"@START-HERE.md Run Independent Audit (Cycle 2 — VERIFY_AND_UNMASK) for {story_id}. "
            f"Strictly limited to 3 scopes (new NITs or unrelated refactors are forbidden): "
            f"1) verify closure of {ids_str} and permanent regression_test_added for each; "
            f"2) direct regressions from Cycle 1 fixes (origin=REGRESSION); "
            f"3) newly unmasked BLOCKERs (origin=UNMASKED_BLOCKER). "
            f"Finish by running `{eval_cmd}` (with `RTK_DISABLED=1` / `rtk bypass` when RTK is active)."
        )
    ids_str = ", ".join(open_verify_ids) if open_verify_ids else "remaining Cycle 2 findings"
    return (
        f"@START-HERE.md Run Independent Audit (Cycle 3 — HARD_CONVERGENCE) for {story_id}. "
        f"Only verifying closure of {ids_str} and running machine gates is permitted (no new findings except direct test/gate failures). "
        f"Finish by running `{eval_cmd}` (with `RTK_DISABLED=1` / `rtk bypass` when RTK is active)."
    )


def build_dev_fix_prompt(
    story_id: str,
    cycle: int,
    gap_ids: List[str],
    missing_tests: List[str],
    mode: str = "auto",
    is_epic: bool = False,
) -> str:
    eval_cmd = _eval_cmd_str(story_id, mode, is_epic=is_epic)
    scope_lbl = f"Epic {story_id}" if is_epic else story_id
    parts = [f"@START-HERE.md Apply Independent Audit Cycle {cycle} fixes for {scope_lbl}:"]
    if gap_ids:
        parts.append(f"Resolve open findings: {', '.join(gap_ids)}.")
    if missing_tests:
        parts.append(
            f"Ratchet rule: write a permanent regression test for {', '.join(missing_tests)} and record its path in regression_test_added."
        )
    parts.append(
        f"Once tests and machine gates pass, mark each GAP as FIXED_PENDING_VERIFY and run "
        f"`{eval_cmd}` (with `RTK_DISABLED=1` / `rtk bypass` when RTK is active)."
    )
    return " ".join(parts)


def _run_and_log_gate(
    cmd: List[str],
    tool_name: str,
    logs_dir: Path,
    project_root: Path,
) -> Dict[str, Any]:
    logs_dir.mkdir(parents=True, exist_ok=True)
    stem = Path(tool_name).stem
    out_file = logs_dir / f"gate-{stem}.stdout.log"
    err_file = logs_dir / f"gate-{stem}.stderr.log"

    try:
        r = subprocess.run(cmd, cwd=str(project_root), capture_output=True, text=True, check=False, timeout=120)
        rc = r.returncode
        out_txt = r.stdout or ""
        err_txt = r.stderr or ""
    except subprocess.TimeoutExpired as exc:
        rc = 124
        out_txt = (exc.stdout.decode("utf-8", errors="ignore") if isinstance(exc.stdout, bytes) else (exc.stdout or ""))
        err_txt = f"GATE_TIMEOUT_EXPIRED (120s): {cmd}\n" + (exc.stderr.decode("utf-8", errors="ignore") if isinstance(exc.stderr, bytes) else (exc.stderr or ""))
    out_file.write_text(out_txt, encoding="utf-8")
    err_file.write_text(err_txt, encoding="utf-8")

    try:
        out_rel = str(out_file.relative_to(project_root))
        err_rel = str(err_file.relative_to(project_root))
    except ValueError:
        out_rel = str(out_file)
        err_rel = str(err_file)

    return {
        "tool": tool_name,
        "exit_code": rc,
        "passed": rc == 0,
        "stdout_artifact": out_rel,
        "stderr_artifact": err_rel,
    }


def _resolve_baseline_registry(project_root: Path, ev_dir: Path, ps_file: Path, mode: str) -> Optional[Path]:
    ps = load_json_safe(ps_file)
    if ps:
        raw = ps.get("approved_baseline_registry_path")
        if isinstance(raw, str) and raw.strip():
            cand = Path(raw)
            if not cand.is_absolute():
                cand = project_root / cand
            if cand.is_file():
                return cand
    fallback_name = "web-id-registry-WRE-3.json" if mode == "web" else "id-registry-RE-3.json"
    fallback = ev_dir / ".snapshots" / fallback_name
    if fallback.is_file():
        return fallback
    return None


def run_machine_gates(project_root: Path, mode: str, ev_dir: Path, ps_file: Path) -> Dict[str, Any]:
    """Fail-closed machine gate runner: 0 executed gates or missing mandatory artifacts MUST fail."""
    results: Dict[str, Any] = {"all_passed": False, "checks": [], "missing_required": []}
    scripts_dir = project_root / "scripts"
    logs_dir = ev_dir / "logs"

    if mode in ("greenfield", "brownfield"):
        for l10n_name in ["check_l10n_integrity.py", "check_web_l10n_integrity.py"]:
            l10n_script = scripts_dir / l10n_name
            if l10n_script.is_file():
                results["checks"].append(_run_and_log_gate([sys.executable, str(l10n_script), "--project-root", str(project_root)], l10n_script.name, logs_dir, project_root))
        doc_script = scripts_dir / "env_doctor.py"
        if doc_script.is_file():
            results["checks"].append(_run_and_log_gate([sys.executable, str(doc_script), "--project-root", str(project_root)], doc_script.name, logs_dir, project_root))
        if not results["checks"]:
            results["missing_required"].append("No verification scripts found under scripts/ (fail-closed: 0 gates executed).")
            results["all_passed"] = False
        else:
            results["all_passed"] = all(c["passed"] for c in results["checks"])
        return results

    l10n_name = "check_web_l10n_integrity.py" if mode == "web" else "check_l10n_integrity.py"
    l10n_script = scripts_dir / l10n_name
    if not l10n_script.is_file():
        results["missing_required"].append(f"Missing mandatory l10n gate script: scripts/{l10n_name}")
        results["checks"].append({"tool": l10n_name, "exit_code": 2, "passed": False, "error": "MISSING_SCRIPT"})
    else:
        results["checks"].append(_run_and_log_gate([sys.executable, str(l10n_script), "--project-root", str(project_root)], l10n_script.name, logs_dir, project_root))

    val_name = "validate_web_re_artifacts.py" if mode == "web" else "validate_re_artifacts.py"
    val_script = scripts_dir / val_name
    phase_name = "WRE-4" if mode == "web" else "RE-4"
    reg_file = ev_dir / ("web-id-registry.json" if mode == "web" else "id-registry.json")
    if not val_script.is_file():
        results["missing_required"].append(f"Missing mandatory RE validator script: scripts/{val_name}")
        results["checks"].append({"tool": val_name, "exit_code": 2, "passed": False, "error": "MISSING_SCRIPT"})
    elif not reg_file.is_file():
        results["missing_required"].append(f"Missing mandatory evidence registry: {reg_file}")
        results["checks"].append({"tool": val_name, "exit_code": 2, "passed": False, "error": "MISSING_EVIDENCE_REGISTRY"})
    else:
        cmd = [sys.executable, str(val_script), "--evidence-dir", str(ev_dir), "--phase", phase_name, "--check-files", "--require-phase-state", "--with-golden-gate"]
        baseline = _resolve_baseline_registry(project_root, ev_dir, ps_file, mode)
        if baseline is not None:
            cmd.extend(["--baseline-registry", str(baseline)])
        results["checks"].append(_run_and_log_gate(cmd, val_script.name, logs_dir, project_root))

    results["all_passed"] = bool(results["checks"]) and not results["missing_required"] and all(c["passed"] for c in results["checks"])
    return results


def cmd_check_entry(args: argparse.Namespace) -> int:
    root = Path(args.project_root).resolve()
    mode, _, ps_file, loop_file, _, lock_state = detect_mode_and_paths(root, args.mode)
    ps = load_json_safe(ps_file)
    loop_state = load_json_safe(loop_file)
    blockers: List[str] = []

    VALID_PHASES = {
        "RE-0", "RE-1", "RE-2", "RE-3", "RE-4", "WRE-0", "WRE-1", "WRE-2", "WRE-3", "WRE-4",
        "IMPLEMENTATION", "AWAITING_AUDIT", "AWAITING_RE4_AUDIT", "AWAITING_WRE4_AUDIT",
        "AWAITING_EPIC_AUDIT", "COMPLETED", "STORIES_PENDING_APPROVAL", "UNLOCKED",
    }
    if ps is None and loop_state is None:
        blockers.append(
            f"UNINITIALIZED_STATE: Neither {ps_file.name} nor {loop_file.name} exists in {root}. "
            f"Initialize project/phase state before entering Stage 1 for '{args.story}'."
        )
    elif ps is not None:
        cur_p = ps.get("current_in_progress_phase") if isinstance(ps, dict) else None
        cur_l = ps.get("audit_lock_status") if isinstance(ps, dict) else None
        if not isinstance(ps, dict) or not (cur_p or cur_l):
            blockers.append(
                f"INVALID_OR_EMPTY_STATE: {ps_file.name} exists but lacks required state fields (`current_in_progress_phase` or `audit_lock_status`)."
            )
        else:
            if cur_p and cur_p not in VALID_PHASES:
                blockers.append(f"INVALID_STATE_ENUM: {ps_file.name} has unknown current_in_progress_phase='{cur_p}'.")
            if cur_l and cur_l not in VALID_PHASES:
                blockers.append(f"INVALID_STATE_ENUM: {ps_file.name} has unknown audit_lock_status='{cur_l}'.")
            # Validate against JSON schema in RE modes when schema file & jsonschema are available
            schema_name = "web-phase-state.schema.json" if mode == "web" else ("phase-state.schema.json" if mode == "app" else None)
            if schema_name and (ps_file.parent / schema_name).is_file():
                try:
                    import jsonschema
                    jsonschema.validate(instance=ps, schema=load_json_safe(ps_file.parent / schema_name))
                except ModuleNotFoundError:
                    blockers.append("MISSING_JSONSCHEMA_DEPENDENCY: Python package `jsonschema` is required for strict state validation (pip install jsonschema).")
                except Exception as exc:
                    blockers.append(f"PHASE_STATE_SCHEMA_ERROR: {str(exc).splitlines()[0][:220]}")

    if ps:
        cur = ps.get("current_in_progress_phase") or ps.get("audit_lock_status")
        active_story = ps.get("active_story_id")
        audited = set(ps.get("audited_story_ids", []))
        closed_t12 = set(ps.get("closed_tier12_story_ids", [])) if mode in ("greenfield", "brownfield") else set()
        cleared = audited | closed_t12

        active_epic = ps.get("active_epic_id")
        audited_epics = set(ps.get("audited_epic_ids", []))

        if cur == lock_state:
            blockers.append(
                f"LOCKED_AWAITING_AUDIT: {ps_file.name} is locked in '{lock_state}' for '{active_story or 'UNKNOWN'}'. "
                f"Run Fresh-Session Independent Audit and converge via audit_loop_controller.py before starting '{args.story}'."
            )
        if cur == "AWAITING_EPIC_AUDIT":
            blockers.append(
                f"LOCKED_AWAITING_EPIC_AUDIT: {ps_file.name} is locked in 'AWAITING_EPIC_AUDIT' for Epic '{active_epic or 'UNKNOWN'}'. "
                f"Run Fresh-Session bmad-retrospective + Independent Audit (`evaluate --epic {active_epic or 'EPIC-XX'}`) before starting '{args.story}'."
            )
        if active_story and active_story != args.story and active_story not in cleared:
            blockers.append(
                f"UNAUDITED_PRIOR_STORY: Prior story '{active_story}' is not in audited_story_ids[]. Complete Independent Audit first."
            )

    if loop_state:
        audited = set((ps or {}).get("audited_story_ids", []))
        closed_t12 = set((ps or {}).get("closed_tier12_story_ids", [])) if mode in ("greenfield", "brownfield") else set()
        cleared = audited | closed_t12
        audited_epics = set((ps or {}).get("audited_epic_ids", []))
        for sid, sdata in loop_state.get("stories", {}).items():
            if sid != args.story and sdata.get("loop_status") != "CONVERGED" and sid not in cleared:
                blockers.append(
                    f"UNCONVERGED_STORY_IN_LOOP: Prior story '{sid}' has loop_status='{sdata.get('loop_status')}' (not CONVERGED)."
                )
        for eid, edata in loop_state.get("epics", {}).items():
            if eid != args.story and edata.get("loop_status") != "CONVERGED" and eid not in audited_epics:
                blockers.append(
                    f"UNCONVERGED_EPIC_IN_LOOP: Epic '{eid}' has loop_status='{edata.get('loop_status')}' (not CONVERGED)."
                )

    verdict = "PASS" if not blockers else "BLOCKED"
    out = {
        "tool": "audit_loop_controller.py",
        "command": "check-entry",
        "mode": mode,
        "requested_story": args.story,
        "verdict": verdict,
        "blockers": blockers,
        "next_action": "PROCEED_STAGE_1" if not blockers else "OPEN_FRESH_CHAT_AND_RUN_INDEPENDENT_AUDIT",
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not blockers else 1


def cmd_lock_story(args: argparse.Namespace) -> int:
    root = Path(args.project_root).resolve()
    mode, _, ps_file, loop_file, _, lock_state = detect_mode_and_paths(root, args.mode)
    ps = load_json_safe(ps_file)
    if ps is None:
        print(json.dumps({"verdict": "FAIL", "error": f"Phase state file not found: {ps_file}"}, indent=2))
        return 1

    ps["current_in_progress_phase"] = lock_state
    if mode in ("greenfield", "brownfield"):
        ps["audit_lock_status"] = lock_state
        if getattr(args, "tier", None) is not None:
            ps["active_story_tier"] = int(args.tier)
    ps["active_story_id"] = args.story
    ps["updated_at"] = now_iso()
    if "audited_story_ids" not in ps:
        ps["audited_story_ids"] = []
    save_json(ps_file, ps)

    loop_state = load_json_safe(loop_file) or default_loop_state(mode, args.max_cycles)
    existing = loop_state["stories"].get(args.story)
    if not existing:
        loop_state["stories"][args.story] = {
            "story_id": args.story,
            "current_cycle": 1,
            "loop_status": "AWAITING_AUDIT",
            "last_machine_gates_passed": False,
            "last_head_sha": args.head_sha,
            "gaps": [],
            "updated_at": now_iso(),
        }
    else:
        existing["loop_status"] = "AWAITING_AUDIT"
        existing["last_head_sha"] = args.head_sha or existing.get("last_head_sha")
        existing["updated_at"] = now_iso()
    loop_state["updated_at"] = now_iso()
    save_json(loop_file, loop_state)

    print(json.dumps({
        "tool": "audit_loop_controller.py",
        "command": "lock-story",
        "mode": mode,
        "story_id": args.story,
        "locked_phase": lock_state,
        "verdict": "LOCKED",
        "fresh_audit_prompt": build_fresh_audit_prompt(
            args.story, loop_state["stories"][args.story]["current_cycle"], [], mode=mode
        ),
    }, indent=2, ensure_ascii=False))
    return 0




def cmd_lock_epic(args: argparse.Namespace) -> int:
    """
    Lock project-state.json into AWAITING_EPIC_AUDIT at the completion of an Epic so
    ONE Fresh-Session bmad-retrospective + Independent Adversarial Audit runs on the unified Epic diff.
    """
    root = Path(args.project_root).resolve()
    mode, _, ps_file, loop_file, _, _ = detect_mode_and_paths(root, args.mode)
    ps = load_json_safe(ps_file)
    if ps is None:
        print(json.dumps({"verdict": "FAIL", "error": f"Phase state file not found: {ps_file}"}, indent=2))
        return 1

    ps["current_in_progress_phase"] = "AWAITING_EPIC_AUDIT"
    if mode in ("greenfield", "brownfield"):
        ps["audit_lock_status"] = "AWAITING_EPIC_AUDIT"
    ps["active_epic_id"] = args.epic
    ps["updated_at"] = now_iso()
    if "audited_epic_ids" not in ps:
        ps["audited_epic_ids"] = []
    save_json(ps_file, ps)

    loop_state = load_json_safe(loop_file) or default_loop_state(mode, args.max_cycles)
    if "epics" not in loop_state:
        loop_state["epics"] = {}
    existing = loop_state["epics"].get(args.epic)
    if not existing:
        loop_state["epics"][args.epic] = {
            "epic_id": args.epic,
            "stories": list(args.stories or []),
            "current_cycle": 1,
            "loop_status": "AWAITING_EPIC_AUDIT",
            "last_machine_gates_passed": False,
            "last_head_sha": args.head_sha,
            "gaps": [],
            "updated_at": now_iso(),
        }
    else:
        existing["loop_status"] = "AWAITING_EPIC_AUDIT"
        if args.stories:
            existing["stories"] = list(args.stories)
        existing["last_head_sha"] = args.head_sha or existing.get("last_head_sha")
        existing["updated_at"] = now_iso()
    loop_state["updated_at"] = now_iso()
    save_json(loop_file, loop_state)

    print(json.dumps({
        "tool": "audit_loop_controller.py",
        "version": "3.0.0",
        "command": "lock-epic",
        "mode": mode,
        "epic_id": args.epic,
        "locked_phase": "AWAITING_EPIC_AUDIT",
        "verdict": "LOCKED_EPIC",
        "fresh_audit_prompt": build_fresh_epic_audit_prompt(
            args.epic, loop_state["epics"][args.epic]["current_cycle"], [], mode=mode
        ),
    }, indent=2, ensure_ascii=False))
    return 0


def _dispatch_read_only(
    story_id: str,
    mode: str,
    story: Dict[str, Any],
    max_cycles: int,
    is_epic: bool = False,
) -> int:
    """
    Read-only dispatch query for automated runners (run_audit_loop.sh).
    Never mutates state, never double-increments current_cycle, and guarantees
    Cycle 1 dispatches Fresh Auditor first for both Story (`AWAITING_AUDIT`)
    and Epic (`AWAITING_EPIC_AUDIT`) locks.
    """
    cycle = int(story.get("current_cycle", 1))
    default_status = "AWAITING_EPIC_AUDIT" if is_epic else "AWAITING_AUDIT"
    status = story.get("loop_status", default_status)
    gaps = story.get("gaps", [])

    open_blocking = [g["gap_id"] for g in gaps if g.get("status") in {"OPEN", "REOPENED"} and g.get("severity") != "NIT"]
    pending_verify = [g["gap_id"] for g in gaps if g.get("status") == "FIXED_PENDING_VERIFY" and g.get("severity") != "NIT"]
    missing_ratchet = [
        g["gap_id"]
        for g in gaps
        if g.get("status") in {"FIXED_PENDING_VERIFY", "VERIFIED_CLOSED"}
        and g.get("severity") != "NIT"
        and not (g.get("regression_test_added") or "").strip()
    ]

    if status == "CONVERGED":
        decision, rc = "CONVERGED", 0
        next_prompt = (
            f"Epic {story_id} CONVERGED! Lock released. Print 5-6 line Caveman Epic Card."
            if is_epic
            else f"{story_id} CONVERGED! Lock released."
        )
    elif status == "CIRCUIT_BREAKER_RCA":
        decision, rc = "CIRCUIT_BREAKER_RCA", 3
        next_prompt = f"CIRCUIT BREAKER ACTIVE for {story_id}. Stop patching and run 5-Step RCA."
    elif status in ("AWAITING_AUDIT", "AWAITING_EPIC_AUDIT", "CONTINUE_FRESH_AUDIT"):
        decision, rc = "CONTINUE_FRESH_AUDIT", 11
        next_prompt = (
            build_fresh_epic_audit_prompt(story_id, cycle, pending_verify, mode=mode)
            if is_epic
            else build_fresh_audit_prompt(story_id, cycle, pending_verify, mode=mode)
        )
    else:
        decision, rc = "CONTINUE_DEV_FIX", 10
        next_prompt = build_dev_fix_prompt(
            story_id, cycle, open_blocking, missing_ratchet, mode=mode, is_epic=is_epic
        )

    print(json.dumps({
        "tool": "audit_loop_controller.py",
        "version": "3.0.0",
        "command": "evaluate",
        "dispatch": True,
        "mode": mode,
        "scope_type": "epic" if is_epic else "story",
        "story_id": None if is_epic else story_id,
        "epic_id": story_id if is_epic else None,
        "cycle": cycle,
        "max_cycles": max_cycles,
        "funnel_mode": funnel_mode_for_cycle(cycle),
        "decision": decision,
        "exit_code": rc,
        "summary": {
            "open_blocking": open_blocking,
            "pending_verify": pending_verify,
            "missing_ratchet_tests": missing_ratchet,
            "last_machine_gates_passed": story.get("last_machine_gates_passed"),
        },
        "next_prompt": next_prompt,
    }, indent=2, ensure_ascii=False))
    return rc


def cmd_evaluate(args: argparse.Namespace) -> int:
    root = Path(args.project_root).resolve()
    mode, ev_dir, ps_file, loop_file, nits_file, _ = detect_mode_and_paths(root, args.mode)
    is_epic = bool(getattr(args, "epic", None))
    target_id = args.epic if is_epic else args.story
    bucket_key = "epics" if is_epic else "stories"

    loop_state = load_json_safe(loop_file)
    if loop_state is None or target_id not in loop_state.get(bucket_key, {}):
        lock_cmd = "lock-epic" if is_epic else "lock-story"
        kind_lbl = "Epic" if is_epic else "Story"
        print(json.dumps({"verdict": "FAIL", "error": f"{kind_lbl} '{target_id}' not initialized in {loop_file}. Run {lock_cmd} first."}, indent=2))
        return 1

    max_cycles = int(loop_state.get("max_cycles", 3))
    story = loop_state[bucket_key][target_id]

    if args.dispatch:
        return _dispatch_read_only(target_id, mode, story, max_cycles, is_epic=is_epic)

    cycle = int(story.get("current_cycle", 1))
    gaps: List[Dict[str, Any]] = story.get("gaps", [])

    if (
        story.get("loop_status") in ("AWAITING_AUDIT", "AWAITING_EPIC_AUDIT")
        and not args.run_gates
        and args.gates_passed is None
        and not gaps
    ):
        return _dispatch_read_only(target_id, mode, story, max_cycles, is_epic=is_epic)

    gate_report = None
    if args.run_gates:
        gate_report = run_machine_gates(root, mode, ev_dir, ps_file)
        story["last_machine_gates_passed"] = bool(gate_report["all_passed"])
    elif args.gates_passed is not None:
        story["last_machine_gates_passed"] = (args.gates_passed == "true")

    if getattr(args, "verify_ratchet_cmd", None):
        r_entry = _run_and_log_gate(["bash", "-lc", args.verify_ratchet_cmd], "ratchet_regression_tests", ev_dir / "logs", root)
        if gate_report is None:
            gate_report = {"all_passed": r_entry["passed"], "checks": [r_entry]}
        else:
            gate_report["checks"].append(r_entry)
            gate_report["all_passed"] = bool(gate_report["all_passed"]) and r_entry["passed"]
        if not r_entry["passed"]:
            story["last_machine_gates_passed"] = False

    open_blocking: List[str] = []
    pending_verify: List[str] = []
    missing_ratchet_tests: List[str] = []
    reopened_gaps: List[str] = []
    unproven_findings: List[str] = []
    nits_to_defer: List[Dict[str, Any]] = []

    for g in gaps:
        gid = g["gap_id"]
        sev = g["severity"]
        st = g["status"]
        origin = g.get("origin", "INITIAL_AUDIT")
        found_c = int(g.get("found_in_cycle", 1))
        proof = (g.get("proof_ref") or "").strip()
        reg_test = (g.get("regression_test_added") or "").strip()
        reopens = int(g.get("reopen_count", 0))

        # Route NITs & out-of-funnel additions in Cycle >= 2 out of blocking path
        if sev == "NIT" or (found_c >= 2 and origin == "OUT_OF_FUNNEL"):
            if st != "DEFERRED_NIT":
                g["status"] = "DEFERRED_NIT"
            nits_to_defer.append(g)
            continue

        # Evidence-Gated Finding check: unproven findings cannot hold loop open; defer to backlog
        if not proof:
            unproven_findings.append(gid)
            if st != "DEFERRED_NIT":
                g["status"] = "DEFERRED_NIT"
            nits_to_defer.append(g)
            continue

        # Oscillation check
        if st == "REOPENED" or reopens >= 1:
            reopened_gaps.append(gid)

        # Ratchet check: fixed/closed BLOCKER or SHOULD_FIX MUST reference a real, non-empty test file with actual test assertions
        if st in {"FIXED_PENDING_VERIFY", "VERIFIED_CLOSED"}:
            reg_path_clean = reg_test.split("::", 1)[0].split(":", 1)[0].strip() if reg_test else ""
            reg_file = (root / reg_path_clean) if reg_path_clean else None
            is_test_like = bool(
                reg_path_clean
                and re.search(r"(?:^|/)(?:tests?|__tests__|spec)/|(?:^|/)test_[^/]+$|_(?:test|spec)\.[^/]+$|\.(?:test|spec)\.[^/]+$", reg_path_clean.replace("\\", "/"), re.I)
                and not re.search(r"\.(?:md|txt|json|yml|yaml|toml)$", reg_path_clean, re.I)
            )
            has_real_test_code = False
            if reg_file and reg_file.is_file() and is_test_like and reg_file.stat().st_size > 0:
                t_body = reg_file.read_text(encoding="utf-8", errors="ignore")
                stripped_lines = [ln.strip() for ln in t_body.splitlines() if ln.strip() and not ln.strip().startswith(("#", "//"))]
                assert_lines = [ln for ln in stripped_lines if re.search(r"\b(assert|expect\(|self\.assert)\b", ln)]
                non_tautological = [
                    ln for ln in assert_lines
                    if not re.match(r"^(?:assert\s+True|assert\s+1\s*==\s*1|expect\(true\)\.toBe\(true\)|expect\(1\)\.toBe\(1\))\s*;?$", ln, re.I)
                ]
                has_real_test_code = bool(non_tautological)
            if not has_real_test_code:
                missing_ratchet_tests.append(gid)
            elif sev == "BLOCKER" and (args.run_gates or getattr(args, "require_ratchet_exec", False)) and not getattr(args, "verify_ratchet_cmd", None):
                missing_ratchet_tests.append(f"{gid}:UNEXECUTED_RATCHET_CMD")

        if st in {"OPEN", "REOPENED"}:
            open_blocking.append(gid)
        elif st == "FIXED_PENDING_VERIFY":
            pending_verify.append(gid)

    append_nits_to_backlog(nits_file, target_id, nits_to_defer)

    has_unresolved = bool(
        open_blocking
        or pending_verify
        or missing_ratchet_tests
        or not story.get("last_machine_gates_passed")
    )

    if reopened_gaps or (cycle >= max_cycles and has_unresolved):
        decision = "CIRCUIT_BREAKER_RCA"
        exit_code = 3
        story["loop_status"] = "CIRCUIT_BREAKER_RCA"
        next_prompt = (
            f"CIRCUIT BREAKER TRIGGERED for {target_id} "
            f"(cycle={cycle}/{max_cycles}, reopened={reopened_gaps}, open={open_blocking}, "
            f"missing_ratchet={missing_ratchet_tests}). "
            f"STOP surface patching immediately and run a 5-Step Root Cause Analysis (RCA) on architecture/contracts before modifying more code."
        )
    elif open_blocking or missing_ratchet_tests or not story.get("last_machine_gates_passed"):
        decision = "CONTINUE_DEV_FIX"
        exit_code = 10
        story["loop_status"] = "CONTINUE_DEV_FIX"
        next_prompt = build_dev_fix_prompt(target_id, cycle, open_blocking, missing_ratchet_tests, mode=mode, is_epic=is_epic)
    elif pending_verify:
        next_cycle = cycle + 1
        if next_cycle > max_cycles:
            decision = "CIRCUIT_BREAKER_RCA"
            exit_code = 3
            story["loop_status"] = "CIRCUIT_BREAKER_RCA"
            next_prompt = f"Max audit cycles ({max_cycles}) exceeded while gaps {pending_verify} remain unverified. Escalate to RCA."
        else:
            story["current_cycle"] = next_cycle
            story["loop_status"] = "CONTINUE_FRESH_AUDIT"
            decision = "CONTINUE_FRESH_AUDIT"
            exit_code = 11
            next_prompt = (
                build_fresh_epic_audit_prompt(target_id, next_cycle, pending_verify, mode=mode)
                if is_epic
                else build_fresh_audit_prompt(target_id, next_cycle, pending_verify, mode=mode)
            )
    else:
        decision = "CONVERGED"
        exit_code = 0
        story["loop_status"] = "CONVERGED"
        if is_epic:
            next_prompt = f"Epic {target_id} CONVERGED! Lock released and added to audited_epic_ids[]. Print 5-6 line Caveman Epic Card (zero extra summary file)."
        else:
            next_prompt = f"{target_id} CONVERGED! Lock released and {target_id} added to audited_story_ids[]. You may now start the next Story."
        ps = load_json_safe(ps_file)
        if ps is not None:
            if is_epic:
                audited_epics = list(ps.get("audited_epic_ids", []))
                if target_id not in audited_epics:
                    audited_epics.append(target_id)
                ps["audited_epic_ids"] = audited_epics
                ps["active_epic_id"] = None
            else:
                audited = list(ps.get("audited_story_ids", []))
                if target_id not in audited:
                    audited.append(target_id)
                ps["audited_story_ids"] = audited
                ps["active_story_id"] = None
            ps["current_in_progress_phase"] = "IMPLEMENTATION"
            if mode in ("greenfield", "brownfield"):
                ps["audit_lock_status"] = "UNLOCKED"
            ps["independent_audit_status"] = "PASS"
            ps["updated_at"] = now_iso()
            save_json(ps_file, ps)

    story["updated_at"] = now_iso()
    loop_state["updated_at"] = now_iso()
    save_json(loop_file, loop_state)

    payload = {
        "tool": "audit_loop_controller.py",
        "version": "3.0.0",
        "command": "evaluate",
        "mode": mode,
        "scope_type": "epic" if is_epic else "story",
        "story_id": None if is_epic else target_id,
        "epic_id": target_id if is_epic else None,
        "cycle": story["current_cycle"],
        "max_cycles": max_cycles,
        "funnel_mode": funnel_mode_for_cycle(story["current_cycle"]),
        "decision": decision,
        "exit_code": exit_code,
        "summary": {
            "open_blocking": open_blocking,
            "pending_verify": pending_verify,
            "missing_ratchet_tests": missing_ratchet_tests,
            "reopened_gaps": reopened_gaps,
            "unproven_findings_ignored": unproven_findings,
            "unproven_findings_deferred": unproven_findings,
            "nits_deferred_count": len(nits_to_defer),
            "last_machine_gates_passed": story.get("last_machine_gates_passed"),
        },
        "machine_gates_report": gate_report,
        "next_prompt": next_prompt,
    }
    if getattr(args, "out", None):
        save_json(Path(args.out), payload)
    if getattr(args, "summary", False):
        compact = {
            "tool": payload["tool"],
            "scope_type": payload["scope_type"],
            "target_id": target_id,
            "cycle": payload["cycle"],
            "decision": decision,
            "exit_code": exit_code,
            "open_blocking": open_blocking,
            "pending_verify": pending_verify,
            "missing_ratchet_tests": missing_ratchet_tests,
            "gates_passed": story.get("last_machine_gates_passed"),
            "full_report_artifact": args.out,
            "next_prompt": next_prompt,
        }
        print(json.dumps(compact, indent=2, ensure_ascii=False))
    else:
        print(json.dumps(payload, indent=2, ensure_ascii=False))
    return exit_code



def cmd_close_story(args: argparse.Namespace) -> int:
    """
    Close a Tier 1 or Tier 2 Story in Greenfield/Brownfield mode after Stage 7 Path A
    and explicit user Final Approval, with 3-Layer Critical Story Detection:
      1) Rejects RE modes (`app`/`web`) and explicit Tier 3-4.
      2) Verifies BMAD v7 `tickets.toml` declared tier (blocks if declared tier >= 3).
      3) Scans changed files (explicit `--changed-files` or `git diff`) against CRITICAL_PATH_PATTERNS
         (auth/security/migration/schema/guard/payment/shared-lib) and auto-escalates unless
         explicitly user-overridden via `--override-critical-approved`.
    """
    root = Path(args.project_root).resolve()
    mode, _, ps_file, loop_file, _, lock_state = detect_mode_and_paths(root, args.mode)
    if mode not in ("greenfield", "brownfield"):
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED",
            "error": f"close-story is forbidden in Reverse Engineering mode ('{mode}'). Use lock-story and Fresh-Session Audit.",
        }, indent=2, ensure_ascii=False))
        return 1

    if int(args.tier) >= 3:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_CRITICAL_TIER",
            "error": f"Tier {args.tier} Stories require Mandatory Fresh-Session Audit. Run `lock-story --story {args.story} --tier {args.tier}`.",
        }, indent=2, ensure_ascii=False))
        return 1

    ps = load_json_safe(ps_file)
    if ps is None:
        print(json.dumps({"verdict": "FAIL", "error": f"Phase state file not found: {ps_file}"}, indent=2))
        return 1

    override_ok = bool(getattr(args, "override_critical_approved", False))
    approval_ref = (getattr(args, "approval_ref", None) or "").strip()
    recorded_approval = (ps.get("story_approvals") or {}).get(args.story) or {}

    approval_secret = os.environ.get("MD_APPROVAL_SECRET", "").strip()
    require_signed = bool(approval_secret) or bool(getattr(args, "require_signed_approval", False))

    def _verify_on_disk_approval(ref: str) -> Tuple[bool, str]:
        """Verify approval against on-disk record; when MD_APPROVAL_SECRET or --require-signed-approval is active, require valid HMAC-SHA256."""
        if require_signed and not approval_secret:
            return False, "BLOCKED_MISSING_MD_APPROVAL_SECRET"

        if not ref:
            if not require_signed and recorded_approval.get("status") == "APPROVED" and str(recorded_approval.get("approved_by") or recorded_approval.get("ref") or "").strip():
                return True, "PRE_RECORDED_STATE_APPROVAL"
            return False, "BLOCKED_MISSING_USER_APPROVAL"

        is_dec = bool(re.match(r"^DEC-\d{3,}$", ref, re.I))
        is_structured = bool(re.match(r"^APPROVAL:[A-Za-z0-9._-]+:[A-Za-z0-9._:-]+$", ref))
        if not (is_dec or is_structured):
            return False, "BLOCKED_INVALID_APPROVAL_REF"

        # 1) Check dedicated approvals.json ledger (supports cryptographic HMAC-SHA256 signature verification)
        for a_cand in (ps_file.parent / "approvals.json", root / "_bmad-output" / "implementation-artifacts" / "approvals.json", root / ".agents" / "approvals.json"):
            adata = load_json_safe(a_cand)
            if isinstance(adata, dict):
                recs = adata.get("approvals") if isinstance(adata.get("approvals"), list) else []
                for rec in recs:
                    if isinstance(rec, dict) and rec.get("ref") == ref and rec.get("story_id") in (args.story, None, "*") and str(rec.get("status", "")).upper() in ("APPROVED", "SETTLED"):
                        if require_signed:
                            expected = compute_approval_hmac(args.story, ref, str(rec.get("status")), approval_secret)
                            sig = str(rec.get("hmac_sha256") or "")
                            if not sig or not hmac.compare_digest(sig, expected):
                                return False, "BLOCKED_UNSIGNED_OR_FORGED_APPROVAL"
                            return True, f"HMAC_VERIFIED_IN:{a_cand.name}"
                        return True, f"VERIFIED_IN:{a_cand.name}"

        if require_signed:
            return False, "BLOCKED_UNSIGNED_OR_FORGED_APPROVAL"

        # 2) Unsigned local mode fallback: DECISIONS.md or pre-recorded story_approvals
        for d_cand in (root / "DECISIONS.md", root / "docs" / "DECISIONS.md", root / "_bmad-output" / "DECISIONS.md"):
            if d_cand.is_file():
                dtxt = d_cand.read_text(encoding="utf-8", errors="ignore")
                if re.search(rf"{re.escape(ref)}[^\n]*\b(SETTLED|APPROVED)\b", dtxt, re.I):
                    return True, f"VERIFIED_IN:{d_cand.name}"

        if recorded_approval.get("status") == "APPROVED" and recorded_approval.get("ref") == ref:
            return True, "VERIFIED_IN:project-state.json"

        return False, "BLOCKED_UNVERIFIED_APPROVAL_RECORD"

    appr_ok, appr_reason = _verify_on_disk_approval(approval_ref)
    if not appr_ok:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": appr_reason,
            "error": f"Cannot close '{args.story}': approval '{approval_ref or 'NONE'}' is not backed by an on-disk APPROVED/SETTLED record in DECISIONS.md, approvals.json, or project-state.json.",
        }, indent=2, ensure_ascii=False))
        return 1

    declared_tier = find_ticket_declared_tier(root, args.story)
    if declared_tier is None:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_MISSING_TICKET",
            "error": f"No valid BMAD v7 ticket found for '{args.story}' in `_bmad-output/**/tickets.toml`.",
        }, indent=2, ensure_ascii=False))
        return 1
    if declared_tier >= 3 and not override_ok:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_CRITICAL_TICKET",
            "declared_ticket_tier": declared_tier,
            "error": f"BMAD tickets.toml marks '{args.story}' as Tier {declared_tier} (CRITICAL). Run `lock-story --story {args.story} --tier {declared_tier}` or obtain explicit user override.",
        }, indent=2, ensure_ascii=False))
        return 1
    if declared_tier != int(args.tier) and not override_ok:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_TIER_MISMATCH",
            "declared_ticket_tier": declared_tier,
            "claimed_tier": int(args.tier),
            "error": f"Claimed --tier {args.tier} does not match BMAD tickets.toml tier {declared_tier} for '{args.story}'.",
        }, indent=2, ensure_ascii=False))
        return 1

    explicit_files = getattr(args, "changed_files", None)
    if explicit_files is None and not (root / ".git").exists():
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_NO_GIT_SCAN",
            "error": "Cannot verify critical changed paths: no `.git` directory and no `--changed-files` supplied (fail-closed).",
        }, indent=2, ensure_ascii=False))
        return 1

    try:
        critical_hits = detect_critical_changed_files(root, explicit_files=explicit_files, skip_git_scan=False)
    except GitScanError as exc:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_GIT_SCAN_FAILED",
            "error": str(exc),
        }, indent=2, ensure_ascii=False))
        return 1
    if critical_hits and not override_ok:
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED_CRITICAL_PATH_ESCALATION",
            "matched_critical_paths": critical_hits,
            "error": f"Auto-detected critical paths in '{args.story}' ({critical_hits[:5]}). Escalate to Tier 3 and run `lock-story --story {args.story} --tier 3`, or pass `--override-critical-approved` only with explicit user approval.",
        }, indent=2, ensure_ascii=False))
        return 1

    cur_lock = ps.get("current_in_progress_phase") or ps.get("audit_lock_status")
    if cur_lock in (lock_state, "AWAITING_EPIC_AUDIT"):
        print(json.dumps({
            "tool": "audit_loop_controller.py",
            "command": "close-story",
            "verdict": "BLOCKED",
            "error": f"Workspace is already locked in '{cur_lock}'. Converge via Independent Audit instead of bypassing with close-story.",
        }, indent=2, ensure_ascii=False))
        return 1

    closed = list(ps.get("closed_tier12_story_ids", []))
    if args.story not in closed:
        closed.append(args.story)
    ps["closed_tier12_story_ids"] = closed
    if getattr(args, "epic", None):
        ep_map = dict(ps.get("epic_closed_stories", {}))
        ep_list = list(ep_map.get(args.epic, []))
        if args.story not in ep_list:
            ep_list.append(args.story)
        ep_map[args.epic] = ep_list
        ps["epic_closed_stories"] = ep_map
    ps["current_in_progress_phase"] = "IMPLEMENTATION"
    ps["audit_lock_status"] = "UNLOCKED"
    if approval_ref:
        ps.setdefault("story_approvals", {})[args.story] = {"status": "APPROVED", "ref": approval_ref, "recorded_at": now_iso()}
    if ps.get("active_story_id") == args.story:
        ps["active_story_id"] = None
    ps["updated_at"] = now_iso()
    save_json(ps_file, ps)

    print(json.dumps({
        "tool": "audit_loop_controller.py",
        "version": "3.0.0",
        "command": "close-story",
        "mode": mode,
        "story_id": args.story,
        "epic_id": getattr(args, "epic", None),
        "tier": int(args.tier),
        "critical_override_used": override_ok,
        "verdict": "CLOSED_TIER12",
        "next_action": "READY_FOR_NEXT_STORY_OR_LOCK_EPIC",
    }, indent=2, ensure_ascii=False))
    return 0



def cmd_sign_approval(args: argparse.Namespace) -> int:
    """Record a human operator approval signed with MD_APPROVAL_SECRET (HMAC-SHA256) in approvals.json."""
    root = Path(args.project_root).resolve()
    _, _, ps_file, _, _, _ = detect_mode_and_paths(root, args.mode)
    secret = os.environ.get("MD_APPROVAL_SECRET", "").strip()
    if not secret:
        print(json.dumps({"verdict": "BLOCKED", "error": "MD_APPROVAL_SECRET environment variable must be set outside the repository to sign approvals."}, indent=2))
        return 1
    ref = args.ref.strip()
    if not (re.match(r"^DEC-\d{3,}$", ref, re.I) or re.match(r"^APPROVAL:[A-Za-z0-9._-]+:[A-Za-z0-9._:-]+$", ref)):
        print(json.dumps({"verdict": "FAIL", "error": f"Invalid ref format: {ref}"}, indent=2))
        return 1
    appr_file = ps_file.parent / "approvals.json"
    data = load_json_safe(appr_file) or {"schema_version": "3.3.3", "approvals": []}
    sig = compute_approval_hmac(args.story, ref, "APPROVED", secret)
    data.setdefault("approvals", []).append({
        "story_id": args.story,
        "ref": ref,
        "status": "APPROVED",
        "hmac_sha256": sig,
        "signed_at": now_iso(),
    })
    save_json(appr_file, data)
    print(json.dumps({"verdict": "SIGNED", "story_id": args.story, "ref": ref, "approvals_file": str(appr_file), "hmac_sha256": sig}, indent=2))
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Funnel Convergence, Critical-Story & Epic Audit Loop Controller (v3.0.0)")
    parser.add_argument("--project-root", default=".", help="Project root directory")
    parser.add_argument(
        "--mode",
        choices=["auto", "app", "web", "greenfield", "brownfield"],
        default="auto",
        help="Project mode (auto-detected from output folder)",
    )

    sub = parser.add_subparsers(dest="command", required=True)

    p_check = sub.add_parser("check-entry", help="Block starting a new Story if a prior Story or Epic is awaiting Independent Audit")
    p_check.add_argument("--story", required=True, help="STORY-XXX or EPIC-XX about to start")

    p_lock = sub.add_parser("lock-story", help="Lock state into AWAITING_*_AUDIT for a Critical Story (Tier 3-4) or RE Story")
    p_lock.add_argument("--story", required=True, help="Completed STORY-XXX")
    p_lock.add_argument("--head-sha", default=None, help="Current git HEAD SHA")
    p_lock.add_argument("--max-cycles", type=int, default=3, help="Max funnel cycles before Circuit Breaker (default: 3)")
    p_lock.add_argument("--tier", type=int, choices=[1, 2, 3, 4], default=None, help="Optional Risk Tier (1-4)")

    p_lock_epic = sub.add_parser("lock-epic", help="Lock state into AWAITING_EPIC_AUDIT at end of an Epic (1 Fresh-Session bmad-retrospective + IAA)")
    p_lock_epic.add_argument("--epic", required=True, help="Completed EPIC-XX")
    p_lock_epic.add_argument("--stories", nargs="*", default=[], help="Optional list of STORY-XXX IDs included in this Epic")
    p_lock_epic.add_argument("--head-sha", default=None, help="Current git HEAD SHA")
    p_lock_epic.add_argument("--max-cycles", type=int, default=3, help="Max funnel cycles before Circuit Breaker (default: 3)")

    p_close = sub.add_parser("close-story", help="Close Tier 1-2 Story after Stage 7 Path A + user approval (auto-blocks critical tickets/paths)")
    p_close.add_argument("--story", required=True, help="Completed Tier 1-2 STORY-XXX")
    p_close.add_argument("--tier", type=int, required=True, choices=[1, 2, 3, 4], help="Risk Tier (only 1 or 2 permitted)")
    p_close.add_argument("--epic", default=None, help="Optional parent EPIC-XX ID")
    p_close.add_argument("--changed-files", nargs="*", default=None, help="Optional explicit changed file paths to scan against critical patterns")
    p_close.add_argument("--approval-ref", default=None, help="Explicit user Final Approval reference")
    p_close.add_argument("--require-signed-approval", action="store_true", help="Require HMAC-SHA256 signed approval verified with MD_APPROVAL_SECRET")
    p_close.add_argument("--override-critical-approved", action="store_true", help="Explicit user-approved override for a detected critical path/ticket")

    p_sign = sub.add_parser("sign-approval", help="Sign a human operator story approval into approvals.json using MD_APPROVAL_SECRET")
    p_sign.add_argument("--story", required=True, help="STORY-XXX being approved")
    p_sign.add_argument("--ref", required=True, help="Structured approval ref (APPROVAL:<actor>:<id> or DEC-XXX)")

    p_eval = sub.add_parser("evaluate", help="Evaluate Story or Epic audit-loop-state.json against Funnel, Ratchet & Circuit Breaker rules")
    grp_target = p_eval.add_mutually_exclusive_group(required=True)
    grp_target.add_argument("--story", help="STORY-XXX under audit")
    grp_target.add_argument("--epic", help="EPIC-XX under end-of-epic audit")
    p_eval.add_argument("--run-gates", action="store_true", help="Execute local l10n & RE validator gates automatically (logs saved to disk)")
    p_eval.add_argument("--gates-passed", choices=["true", "false"], default=None, help="Explicitly record external machine gate status")
    p_eval.add_argument("--dispatch", action="store_true", help="Read-only dispatch query for run_audit_loop.sh (no state mutation or cycle increment)")
    p_eval.add_argument("--out", help="Write full verbatim JSON output to this file path")
    p_eval.add_argument("--summary", action="store_true", help="Print compact summary JSON to stdout (best paired with --out)")
    p_eval.add_argument("--verify-ratchet-cmd", default=None, help="Shell command to execute regression ratchet tests and enforce exit 0")
    p_eval.add_argument("--require-ratchet-exec", action="store_true", help="Require --verify-ratchet-cmd when verifying BLOCKER gaps")

    args = parser.parse_args()
    if args.command == "check-entry":
        return cmd_check_entry(args)
    if args.command == "lock-story":
        return cmd_lock_story(args)
    if args.command == "lock-epic":
        return cmd_lock_epic(args)
    if args.command == "close-story":
        return cmd_close_story(args)
    if args.command == "evaluate":
        return cmd_evaluate(args)
    if args.command == "sign-approval":
        return cmd_sign_approval(args)
    return 1


if __name__ == "__main__":
    sys.exit(main())
