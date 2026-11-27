#!/usr/bin/env python3
"""
Standalone Web Golden Behavioral Corpus, Approved Wildcards & Error-Path Gate (v2.1.0)
Companion validator to scripts/validate_web_re_artifacts.py.

Enforces:
  1. Strict JSONL parsing, unique GC-XXXX IDs, required fields, and valid Web semantic-trap enums.
  2. Canonical registry FK validation (NO blind regex): exact type matching for RTE, BR/FRM/INT, EV, STATE, ENV.
  3. Evidence provenance consistency (OBSERVED -> reference RUNTIME EV; STATICALLY_DERIVED -> reference STATIC EV).
  4. Strict separation of HUMAN_CURATED_REGRESSION from Reference Oracle coverage.
  5. Mandatory non-empty corpus & per-BR/FRM Reference Oracle + Error-Path coverage in WRE-2/WRE-3/WRE-4
     (rejects abusable per-record `error_path_not_applicable`; exemptions require APPROVED `verification_policy.error_path_exemptions`).
  6. Approval-aware Wildcards & field-path guards (standard wildcards + APPROVED custom wildcards only;
     forbidden from masking deterministic business, HTTP status, or error fields).
  7. Approval-aware `numeric_tolerance` validation (bounds check, APPROVED status, financial/integer ban).
  8. 3-state verdict contract: PASS (exit 0), FAIL (exit 1), BLOCKED (exit 2).
"""

import argparse
import fnmatch
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

PHASE_ORDER = {"WRE-1": 1, "WRE-2": 2, "WRE-3": 3, "WRE-4": 4}
CASE_ID_RE = re.compile(r"^GC-[0-9]{4,}$")
WILDCARD_RE = re.compile(r"\{\{[A-Z0-9_]+\}\}")

VALID_PROVENANCE = {"OBSERVED", "STATICALLY_DERIVED", "HUMAN_CURATED_REGRESSION"}
REFERENCE_ORACLE_PROVENANCE = {"OBSERVED", "STATICALLY_DERIVED"}
VALID_TRAPS = {
    "UNICODE_RTL_TEXT",
    "NUMERIC_PRECISION_OVERFLOW",
    "ORDERING_COLLATION",
    "TEMPORAL_CALENDAR_TZ",
    "FORM_CONDITIONAL_BRANCH",
    "URL_QUERY_ENCODING",
    "HTTP_ERROR_OFFLINE_PARITY",
    "ERROR_EXCEPTION_PARITY",
    "HAPPY_PATH",
}

DEFAULT_STANDARD_WILDCARDS: Dict[str, List[str]] = {
    "{{ISO_TIMESTAMP}}": ["*timestamp*", "*_at", "*date_time*", "*datetime*", "*time*", "*ts*"],
    "{{JALALI_NOW}}": ["*jalali*", "*persian_date*", "*now*", "*today*", "*_at", "*date*"],
    "{{UUID}}": ["*uuid*", "*guid*", "*request_id*", "*trace_id*", "*correlation_id*"],
    "{{AUTO_INC_ID}}": ["id", "*_id", "*row_id*", "*pk*"],
    "{{EPHEMERAL_TOKEN}}": ["*token*", "*nonce*", "*csrf*", "*session*", "*signature*", "*etag*"],
}

FORBIDDEN_WILDCARD_FIELD_KEYWORDS = {
    "amount",
    "price",
    "total",
    "balance",
    "subtotal",
    "tax",
    "discount",
    "fee",
    "count",
    "matched_count",
    "error",
    "error_code",
    "error_key",
    "error_message",
    "status",
    "status_code",
    "http_status",
    "code",
    "result",
    "sorted",
    "items",
    "valid",
    "is_valid",
    "currency",
    "quantity",
    "qty",
    "visible_fields",
    "required_fields",
}


class GoldenReport:
    def __init__(self) -> None:
        self.blockers: List[str] = []
        self.blocked_gates: List[str] = []
        self.warnings: List[str] = []

    def blocker(self, code: str, message: str) -> None:
        self.blockers.append(f"[BLOCKER][{code}] {message}")

    def blocked(self, code: str, message: str) -> None:
        self.blocked_gates.append(f"[BLOCKED][{code}] {message}")

    def warn(self, code: str, message: str) -> None:
        self.warnings.append(f"[WARN][{code}] {message}")


def iter_json_string_leaves(obj: Any, path: str = "") -> List[Tuple[str, str]]:
    leaves: List[Tuple[str, str]] = []
    if isinstance(obj, dict):
        for k, v in obj.items():
            sub_path = f"{path}.{k}" if path else str(k)
            leaves.extend(iter_json_string_leaves(v, sub_path))
    elif isinstance(obj, list):
        for idx, v in enumerate(obj):
            sub_path = f"{path}[{idx}]"
            leaves.extend(iter_json_string_leaves(v, sub_path))
    elif isinstance(obj, str):
        leaves.append((path, obj))
    return leaves


def leaf_field_name(field_path: str) -> str:
    clean = re.sub(r"\[[0-9]+\]", "", field_path)
    parts = [p for p in clean.split(".") if p]
    return parts[-1].lower() if parts else ""


def field_matches_any_pattern(field_path: str, patterns: List[str]) -> bool:
    fname = leaf_field_name(field_path)
    full_low = field_path.lower()
    for pat in patterns:
        pat_low = pat.lower()
        if fnmatch.fnmatch(fname, pat_low) or fnmatch.fnmatch(full_low, pat_low):
            return True
    return False


def evaluate_golden_corpus(
    evidence_dir: Path,
    phase: str,
    golden_file: Optional[Path] = None,
) -> Dict[str, Any]:
    report = GoldenReport()
    reg_path = evidence_dir / "web-id-registry.json"
    gc_path = golden_file if golden_file is not None else (evidence_dir / "golden-cases.jsonl")
    ps_path = evidence_dir / "web-phase-state.json"

    if not reg_path.exists():
        report.blocker("MISSING_REGISTRY", f"web-id-registry.json not found at {reg_path}")
        return _finalize(phase, report, {})

    try:
        registry = json.loads(reg_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        report.blocker("INVALID_REGISTRY_JSON", f"web-id-registry.json parse error: {exc}")
        return _finalize(phase, report, {})

    active_scope_routes: Optional[Set[str]] = None
    if ps_path.exists():
        try:
            ps_data = json.loads(ps_path.read_text(encoding="utf-8"))
            if isinstance(ps_data.get("active_scope_route_ids"), list) and ps_data["active_scope_route_ids"]:
                active_scope_routes = set(ps_data["active_scope_route_ids"])
        except json.JSONDecodeError:
            report.warn("PHASE_STATE_PARSE_WARN", "Could not parse web-phase-state.json for scope filtering.")

    entries_by_id: Dict[str, Dict[str, Any]] = {}
    for entry in registry.get("entries", []):
        cid = entry.get("id")
        if isinstance(cid, str):
            entries_by_id[cid] = entry

    envs_by_id: Dict[str, Dict[str, Any]] = {
        e["environment_id"]: e for e in registry.get("environments", []) if isinstance(e, dict) and "environment_id" in e
    }

    # Build approval-aware verification policy maps
    vpolicy = registry.get("verification_policy") or {}
    approved_wildcards: Dict[str, List[str]] = dict(DEFAULT_STANDARD_WILDCARDS)
    for wc in vpolicy.get("approved_wildcards", []):
        tok = wc.get("token")
        st = wc.get("approval_status")
        pats = wc.get("allowed_field_patterns") or []
        dref = wc.get("decision_ref")
        if st == "STANDARD" and tok in DEFAULT_STANDARD_WILDCARDS:
            approved_wildcards[tok] = list(pats) if pats else DEFAULT_STANDARD_WILDCARDS[tok]
        elif st == "APPROVED":
            if not dref:
                report.blocker("WILDCARD_NO_DECISION", f"Custom wildcard {tok} marked APPROVED without decision_ref.")
            elif tok and pats:
                approved_wildcards[tok] = list(pats)
        elif st == "PROPOSED":
            report.warn("PROPOSED_WILDCARD", f"Wildcard {tok} is still PROPOSED (not yet approved for use).")

    approved_tolerances: Dict[str, Dict[str, Any]] = {}
    for tol in vpolicy.get("approved_tolerances", []):
        rid = tol.get("rule_id")
        if not rid:
            continue
        if tol.get("is_financial_or_integer") and (tol.get("rel", 0) > 0 or tol.get("abs", 0) > 0):
            report.blocker(
                "FINANCIAL_TOLERANCE_FORBIDDEN",
                f"verification_policy grants non-zero tolerance to financial/integer rule '{rid}'.",
            )
        if tol.get("approval_status") == "APPROVED":
            if not tol.get("decision_ref"):
                report.blocker("TOLERANCE_NO_DECISION", f"Tolerance for {rid} marked APPROVED without decision_ref.")
            else:
                approved_tolerances[rid] = tol

    approved_error_exemptions: Set[str] = set()
    for ex in vpolicy.get("error_path_exemptions", []):
        tid = ex.get("target_id")
        if ex.get("approval_status") == "APPROVED" and ex.get("decision_ref") and tid:
            approved_error_exemptions.add(tid)

    # Identify in-scope ACTIVE Business Rules (BR-XXX) AND Forms (FRM-XXX)
    all_active_obligations: Dict[str, Dict[str, Any]] = {
        cid: e
        for cid, e in entries_by_id.items()
        if e.get("entity_type") in {"BR", "FRM"} and e.get("status") == "ACTIVE"
    }
    if phase == "WRE-2" and active_scope_routes is not None:
        in_scope_obligations = {
            cid: e
            for cid, e in all_active_obligations.items()
            if e.get("host_route_id") in active_scope_routes or e.get("host_route_id") is None
        }
    else:
        in_scope_obligations = all_active_obligations

    raw_lines: List[Tuple[int, str]] = []
    if gc_path.exists():
        for lineno, raw in enumerate(gc_path.read_text(encoding="utf-8").splitlines(), 1):
            if raw.strip():
                raw_lines.append((lineno, raw))
    elif PHASE_ORDER[phase] >= PHASE_ORDER["WRE-2"]:
        report.blocker("MISSING_GOLDEN_FILE", f"golden-cases.jsonl missing at {gc_path} in phase {phase}.")

    if phase == "WRE-1" and not raw_lines:
        return _finalize(
            phase,
            report,
            {
                "total_cases": 0,
                "reference_oracle_cases": 0,
                "human_curated_regression_cases": 0,
                "in_scope_active_br_and_frm": len(in_scope_obligations),
                "obligations_with_reference_oracle": 0,
                "obligations_with_error_path": 0,
            },
        )

    if PHASE_ORDER[phase] >= PHASE_ORDER["WRE-2"] and not raw_lines:
        if in_scope_obligations:
            report.blocker(
                "EMPTY_GOLDEN_CORPUS",
                f"Phase {phase} has {len(in_scope_obligations)} active BR/FRM item(s) but golden-cases.jsonl has 0 cases.",
            )
        else:
            report.blocked(
                "EMPTY_GOLDEN_CORPUS_NO_BR_FRM",
                f"Phase {phase}: golden-cases.jsonl is empty and 0 active BR/FRM items are registered; verify scope.",
            )

    seen_case_ids: Set[str] = set()
    ref_oracle_count = 0
    human_curated_count = 0
    ref_happy_count = 0
    ref_error_count = 0
    ob_ref_cases: Dict[str, int] = {}
    ob_error_cases: Dict[str, int] = {}
    ref_cases_by_route: Dict[str, int] = {}

    for lineno, raw in raw_lines:
        try:
            case = json.loads(raw)
        except json.JSONDecodeError as exc:
            report.blocker("GC_INVALID_JSON", f"Line {lineno}: invalid JSON ({exc}).")
            continue
        if not isinstance(case, dict):
            report.blocker("GC_NOT_OBJECT", f"Line {lineno}: JSONL row must be an object.")
            continue

        required_keys = (
            "case_id",
            "route_id",
            "rule_or_interaction_ref",
            "trap_category",
            "provenance",
            "evidence_ref",
            "environment_id",
            "pre_state_id",
            "input",
            "expected_output",
            "expected_error",
            "numeric_tolerance",
        )
        missing_keys = [k for k in required_keys if k not in case]
        if missing_keys:
            report.blocker("GC_MISSING_FIELDS", f"Line {lineno}: missing required fields {missing_keys}.")
            continue

        if case.get("error_path_not_applicable") is True:
            report.blocker(
                "ABUSEABLE_EXEMPTION_FORBIDDEN",
                f"{case.get('case_id', f'Line {lineno}')}: per-record 'error_path_not_applicable' is forbidden. Register an APPROVED exemption in web-id-registry.json -> verification_policy.error_path_exemptions.",
            )

        cid = str(case.get("case_id", ""))
        if not CASE_ID_RE.match(cid):
            report.blocker("GC_BAD_CASE_ID", f"Line {lineno}: invalid case_id '{cid}' (expected GC-XXXX).")
        if cid in seen_case_ids:
            report.blocker("GC_DUP_CASE_ID", f"Line {lineno}: duplicate case_id '{cid}'.")
        seen_case_ids.add(cid)

        prov = case.get("provenance")
        trap = case.get("trap_category")
        if prov not in VALID_PROVENANCE:
            report.blocker("GC_BAD_PROVENANCE", f"{cid}: invalid provenance '{prov}'.")
        if trap not in VALID_TRAPS:
            report.blocker("GC_BAD_TRAP", f"{cid}: invalid trap_category '{trap}'.")

        rte_id = case.get("route_id")
        if rte_id not in entries_by_id or entries_by_id[rte_id].get("entity_type") != "RTE":
            report.blocker("GC_BAD_ROUTE_FK", f"{cid}: route_id='{rte_id}' is not a registered RTE-XXX.")

        ref_id = case.get("rule_or_interaction_ref")
        if ref_id not in entries_by_id or entries_by_id[ref_id].get("entity_type") not in {"BR", "FRM", "INT"}:
            report.blocker(
                "GC_BAD_RULE_OR_INT_FK",
                f"{cid}: rule_or_interaction_ref='{ref_id}' must be a registered BR-XXX, FRM-XXX, or INT-XXX.",
            )

        pre_state = case.get("pre_state_id")
        if pre_state is not None:
            if pre_state not in entries_by_id or entries_by_id[pre_state].get("entity_type") != "STATE":
                report.blocker("GC_BAD_STATE_FK", f"{cid}: pre_state_id='{pre_state}' is not a registered STATE-XXX.")

        env_id = case.get("environment_id")
        if env_id is not None and env_id not in envs_by_id:
            report.blocker("GC_BAD_ENV_FK", f"{cid}: environment_id='{env_id}' is not a registered ENV-XXX.")

        ev_id = case.get("evidence_ref")
        if ev_id not in entries_by_id or entries_by_id[ev_id].get("entity_type") != "EV":
            report.blocker("GC_BAD_EV_FK", f"{cid}: evidence_ref='{ev_id}' is not a registered EV-XXX.")
        else:
            ev_meta = entries_by_id[ev_id].get("evidence_metadata") or {}
            ev_side = ev_meta.get("target_side")
            ev_src = ev_meta.get("source_type")
            if prov in REFERENCE_ORACLE_PROVENANCE and ev_side != "reference":
                report.blocker(
                    "GC_EV_SIDE_MISMATCH",
                    f"{cid}: Reference oracle provenance '{prov}' must cite target_side='reference' EV-XXX (got '{ev_side}').",
                )
            if prov == "OBSERVED":
                if ev_src != "RUNTIME":
                    report.blocker("GC_OBSERVED_NEEDS_RUNTIME_EV", f"{cid}: provenance=OBSERVED requires RUNTIME evidence '{ev_id}'.")
                if env_id is None:
                    report.blocker("GC_OBSERVED_NEEDS_ENV", f"{cid}: provenance=OBSERVED requires non-null environment_id.")
                elif ev_meta.get("environment_id") != env_id:
                    report.blocker(
                        "GC_ENV_MISMATCH_EV",
                        f"{cid}: environment_id='{env_id}' mismatches {ev_id} environment_id='{ev_meta.get('environment_id')}'.",
                    )
            elif prov == "STATICALLY_DERIVED" and ev_src != "STATIC":
                report.blocker("GC_STATIC_NEEDS_STATIC_EV", f"{cid}: provenance=STATICALLY_DERIVED requires STATIC evidence '{ev_id}'.")

        for section_name in ("expected_output", "expected_error"):
            section_val = case.get(section_name)
            for fpath, sval in iter_json_string_leaves(section_val, section_name):
                tokens = WILDCARD_RE.findall(sval)
                if not tokens:
                    continue
                fname = leaf_field_name(fpath)
                if fname in FORBIDDEN_WILDCARD_FIELD_KEYWORDS:
                    report.blocker(
                        "WILDCARD_ON_BUSINESS_FIELD",
                        f"{cid}: wildcard {tokens} is forbidden on deterministic business/HTTP/error field '{fpath}'.",
                    )
                for tok in tokens:
                    if tok not in approved_wildcards:
                        report.blocker(
                            "UNAPPROVED_WILDCARD",
                            f"{cid}: unapproved normalizer wildcard '{tok}' at '{fpath}'. Register & approve in web-id-registry.json -> verification_policy.approved_wildcards.",
                        )
                    else:
                        allowed_pats = approved_wildcards[tok]
                        if not field_matches_any_pattern(fpath, allowed_pats):
                            report.blocker(
                                "WILDCARD_FIELD_MISMATCH",
                                f"{cid}: wildcard '{tok}' at '{fpath}' is outside allowed_field_patterns={allowed_pats}.",
                            )

        ntol = case.get("numeric_tolerance")
        if ntol is not None:
            if not isinstance(ntol, dict) or "rel" not in ntol or "abs" not in ntol:
                report.blocker("BAD_NUMERIC_TOLERANCE", f"{cid}: numeric_tolerance must be {{'rel': number, 'abs': number}} or null.")
            else:
                rel_v, abs_v = ntol.get("rel"), ntol.get("abs")
                if not isinstance(rel_v, (int, float)) or not isinstance(abs_v, (int, float)) or rel_v < 0 or abs_v < 0:
                    report.blocker("BAD_NUMERIC_TOLERANCE", f"{cid}: numeric_tolerance rel/abs must be non-negative numbers.")
                else:
                    pol_tol = approved_tolerances.get(str(ref_id))
                    if pol_tol is None:
                        report.blocker(
                            "UNAPPROVED_NUMERIC_TOLERANCE",
                            f"{cid}: numeric_tolerance used for '{ref_id}' without an APPROVED entry in verification_policy.approved_tolerances.",
                        )
                    else:
                        if pol_tol.get("is_financial_or_integer"):
                            report.blocker("FINANCIAL_TOLERANCE_FORBIDDEN", f"{cid}: financial/integer rule '{ref_id}' must use exact matching (numeric_tolerance=null).")
                        if rel_v > pol_tol.get("rel", 0) or abs_v > pol_tol.get("abs", 0):
                            report.blocker(
                                "TOLERANCE_LOOSENED",
                                f"{cid}: numeric_tolerance {ntol} exceeds approved policy bounds (rel<={pol_tol.get('rel')}, abs<={pol_tol.get('abs')}) for '{ref_id}'.",
                            )

        is_error_case = (case.get("expected_error") is not None) or (trap in {"ERROR_EXCEPTION_PARITY", "HTTP_ERROR_OFFLINE_PARITY"})
        if prov in REFERENCE_ORACLE_PROVENANCE:
            ref_oracle_count += 1
            if is_error_case:
                ref_error_count += 1
            else:
                ref_happy_count += 1
            ref_cases_by_route[str(rte_id)] = ref_cases_by_route.get(str(rte_id), 0) + 1
            if ref_id in entries_by_id and entries_by_id[ref_id].get("entity_type") in {"BR", "FRM"}:
                ob_ref_cases[str(ref_id)] = ob_ref_cases.get(str(ref_id), 0) + 1
                if is_error_case:
                    ob_error_cases[str(ref_id)] = ob_error_cases.get(str(ref_id), 0) + 1
        elif prov == "HUMAN_CURATED_REGRESSION":
            human_curated_count += 1

    if PHASE_ORDER[phase] >= PHASE_ORDER["WRE-2"]:
        for ob_id in sorted(in_scope_obligations.keys()):
            etype = in_scope_obligations[ob_id].get("entity_type")
            if ob_ref_cases.get(ob_id, 0) == 0:
                report.blocker(
                    "OBLIGATION_MISSING_REFERENCE_GOLDEN_CASE",
                    f"Active {etype} '{ob_id}' ({in_scope_obligations[ob_id].get('title')}) has 0 Reference-grounded (OBSERVED/STATICALLY_DERIVED) golden cases. HUMAN_CURATED_REGRESSION cannot substitute.",
                )
            elif ob_error_cases.get(ob_id, 0) == 0 and ob_id not in approved_error_exemptions:
                report.blocker(
                    "OBLIGATION_MISSING_ERROR_PATH",
                    f"Active {etype} '{ob_id}' has {ob_ref_cases[ob_id]} happy-path case(s) but 0 Reference error-path cases and no APPROVED exemption in verification_policy.error_path_exemptions.",
                )

    metrics = {
        "total_cases": len(raw_lines),
        "reference_oracle_cases": ref_oracle_count,
        "reference_happy_path_cases": ref_happy_count,
        "reference_error_path_cases": ref_error_count,
        "human_curated_regression_cases": human_curated_count,
        "in_scope_active_br_and_frm": len(in_scope_obligations),
        "obligations_with_reference_oracle": sum(1 for b in in_scope_obligations if ob_ref_cases.get(b, 0) > 0),
        "obligations_with_error_path_or_approved_exemption": sum(
            1 for b in in_scope_obligations if ob_error_cases.get(b, 0) > 0 or b in approved_error_exemptions
        ),
        "routes_with_reference_cases": len(ref_cases_by_route),
    }
    return _finalize(phase, report, metrics)


def _finalize(phase: str, report: GoldenReport, metrics: Dict[str, Any]) -> Dict[str, Any]:
    if report.blockers:
        verdict, exit_code = "FAIL", 1
    elif report.blocked_gates:
        verdict, exit_code = "BLOCKED", 2
    else:
        verdict, exit_code = "PASS", 0
    return {
        "validator": "validate_web_golden_corpus",
        "validator_version": "2.1.0",
        "phase": phase,
        "verdict": verdict,
        "exit_code": exit_code,
        "blocker_count": len(report.blockers),
        "blocked_gate_count": len(report.blocked_gates),
        "warning_count": len(report.warnings),
        "blockers": report.blockers,
        "blocked_gates": report.blocked_gates,
        "warnings": report.warnings,
        "metrics": metrics,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Standalone Web Golden Corpus & Error-Path Gate (v2.1.0)")
    parser.add_argument("--evidence-dir", required=True, help="Path to web-re-output/evidence directory")
    parser.add_argument("--phase", required=True, choices=["WRE-1", "WRE-2", "WRE-3", "WRE-4"], help="Current Web RE phase")
    parser.add_argument("--golden-file", help="Optional override path to golden-cases.jsonl")
    args = parser.parse_args()

    result = evaluate_golden_corpus(
        evidence_dir=Path(args.evidence_dir),
        phase=args.phase,
        golden_file=Path(args.golden_file) if args.golden_file else None,
    )
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return int(result["exit_code"])


if __name__ == "__main__":
    sys.exit(main())
