#!/usr/bin/env python3
"""
Independent Cross-File Validator for WEB-REVERSE-ENGINEERING-PROTOCOL.md (v2.1.0)

Enforces:
  1. Mandatory `jsonschema` Draft 2020-12 with `check_schema()` and strict ISO-8601 timezone FormatChecker.
  2. Full Append-Only protection against `--baseline-registry` across `entries[]`, `targets[]`,
     `environments[]`, AND `authorizations[]` (blocks retroactive quota/expiry/operation loosening).
  3. Production Protection & Origin Pinning:
     - Blocks ANY off-origin interaction outside `targets[target_id].allowed_origins`.
     - Hard blocks `PRODUCTION_MUTATION` / `PRODUCTION_BACKEND`, `REAL_USER_DATA`, `REAL_USER_ACCOUNT`,
       and mutating HTTP methods (`POST`/`PUT`/`PATCH`/`DELETE`) on `PRODUCTION` or `UNKNOWN_TREAT_AS_PRODUCTION` targets.
  4. Anti-bypass Action / HTTP Method / TargetScope -> Mutation & Risk guard.
  5. Atomic `AUTH-XXX` `operations[]` matching (including `allowed_origins` & `allowed_http_methods`),
     checked for EXECUTED and TOOL_ERROR attempts, with real `attempt_history` counting against `max_operations`.
  6. Multi-viewport / multi-role Ledger uniqueness keyed by `(interaction_id, target_side, environment_id)` + unique `record_id`.
  7. Strict `--check-files` missing-file BLOCKER for file-backed Web evidence (screenshots, HAR, DOM, axe-core, diffs).
  8. Strict assertion integrity + nested FK validation + no `PENDING` reference records in WRE-3/WRE-4.
  9. Honest denominators from ALL ACTIVE `web-id-registry.json` IDs, unique-route visual coverage (never >100%),
     axe-core Accessibility Parity (`a11y_comparisons[]`) gate in WRE-4, cross-file `CONTRADICTS` revocation,
     `TARGET_CODE` requirement in WRE-4, `GC-XXXX` FK check, and `web-phase-state.json` progression guard.
 10. Optional `--with-golden-gate` combined execution with strict verdict precedence:
     `Any FAIL (1) -> FAIL (1); Else any BLOCKED (2) -> BLOCKED (2); Else PASS (0)`.
"""

import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

try:
    import jsonschema  # type: ignore
    from jsonschema import FormatChecker  # type: ignore
    HAS_JSONSCHEMA = True
except ImportError:
    HAS_JSONSCHEMA = False
    FormatChecker = None  # type: ignore

CANONICAL_PREFIXES = {
    "RTE", "DLG", "MNU", "DRW", "OVL", "STATE", "ELM", "CMP",
    "FRM", "API", "INT", "JRN", "BR", "TS", "AC", "STORY",
    "EV", "UNK", "SITE", "ENV", "AUTH"
}
NON_REGISTRY_NODE_TYPES = {"TARGET_CODE", "TARGET_TEST", "GC"}
SHA256_RE = re.compile(r"^[a-fA-F0-9]{64}$")
ID_RE = re.compile(r"^([A-Z]+)-([0-9]{3,})$")
GC_ID_RE = re.compile(r"^GC-[0-9]{4,}$")
ISO8601_RE = re.compile(
    r"^[0-9]{4}-[0-9]{2}-[0-9]{2}[Tt][0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?([Zz]|[+-][0-9]{2}:[0-9]{2})$"
)
PHASE_ORDER = {"NONE": -1, "WRE-0": 0, "WRE-1": 1, "WRE-2": 2, "WRE-3": 3, "WRE-4": 4}
TERMINAL_EXECUTION_STATUSES = {"EXECUTED", "TOOL_ERROR", "BLOCKED", "SKIPPED"}
BACKEND_STRICTNESS = {"READ_ONLY_REMOTE": 0, "LOCAL_ONLY": 1, "STAGING_ISOLATED": 2, "PRODUCTION_MUTATION": 3}

MUTATING_HTTP_METHODS = {"POST", "PUT", "PATCH", "DELETE"}
MANDATORY_PERSISTENT_ACTIONS = {
    "SUBMIT_FORM",
    "CREATE_RECORD",
    "EDIT_RECORD",
    "DELETE_SYNTHETIC_RECORD",
    "UPLOAD_SYNTHETIC_FILE",
    "LOGIN_TEST_ACCOUNT",
    "LOGOUT_TEST_ACCOUNT",
    "START_LOCAL_TARGET_SERVER",
    "STOP_LOCAL_TARGET_SERVER",
}
MANDATORY_HIGH_RISK_ACTIONS = {
    "LOGIN_TEST_ACCOUNT",
    "LOGOUT_TEST_ACCOUNT",
    "DELETE_SYNTHETIC_RECORD",
    "UPLOAD_SYNTHETIC_FILE",
}
MANDATORY_PERSISTENT_SCOPES = {
    "BROWSER_STORAGE_LOCAL",
    "LOCAL_TARGET_SERVER",
    "STAGING_BACKEND",
    "TEST_ACCOUNT_SESSION",
    "PRODUCTION_BACKEND",
}
FILE_BACKED_EVIDENCE_KINDS = {
    "SCREENSHOT",
    "DOM_OR_A11Y_TREE",
    "HAR_OR_NETWORK",
    "A11Y_AXE_REPORT",
    "VISUAL_DIFF",
    "REA_BUNDLE",
    "CONSOLE_LOG",
    "INTERACTION_CAPTURE",
    "WASM_WAT",
}


class ValidationReport:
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


def parse_iso8601(value: str) -> Optional[datetime]:
    if not isinstance(value, str) or not ISO8601_RE.match(value):
        return None
    normalized = value[:-1] + "+00:00" if value.endswith(("Z", "z")) else value
    try:
        return datetime.fromisoformat(normalized)
    except ValueError:
        return None


def build_strict_format_checker() -> Any:
    checker = FormatChecker()

    @checker.checks("date-time", ValueError)
    def _check_datetime(val: Any) -> bool:
        if not isinstance(val, str):
            return True
        if parse_iso8601(val) is None:
            raise ValueError(f"Invalid ISO-8601 date-time with timezone: '{val}'")
        return True

    return checker


def load_json(path: Path, report: ValidationReport, label: str) -> Optional[Dict[str, Any]]:
    if not path.exists():
        report.blocker("MISSING_FILE", f"Required file missing: {label} ({path})")
        return None
    try:
        with path.open("r", encoding="utf-8") as fh:
            data = json.load(fh)
        if not isinstance(data, dict):
            report.blocker("INVALID_ROOT", f"{label} root must be a JSON object.")
            return None
        return data
    except json.JSONDecodeError as exc:
        report.blocker("INVALID_JSON", f"{label} failed JSON parsing: {exc}")
        return None


def validate_with_schema(
    instance: Dict[str, Any],
    schema_path: Path,
    label: str,
    report: ValidationReport,
) -> None:
    if not HAS_JSONSCHEMA:
        report.blocker(
            "MISSING_JSONSCHEMA_LIB",
            f"Python package 'jsonschema' is mandatory for schema validation of {label}. Install with: pip install jsonschema",
        )
        return
    if not schema_path.exists():
        report.blocker("MISSING_SCHEMA", f"Schema file missing for {label}: {schema_path}")
        return
    try:
        with schema_path.open("r", encoding="utf-8") as fh:
            schema = json.load(fh)
    except json.JSONDecodeError as exc:
        report.blocker("INVALID_SCHEMA", f"Schema {schema_path} is not valid JSON: {exc}")
        return

    validator_cls = jsonschema.validators.validator_for(schema)
    try:
        validator_cls.check_schema(schema)
    except Exception as exc:  # noqa: BLE001
        report.blocker("INVALID_SCHEMA_DEF", f"Schema {schema_path} failed check_schema(): {exc}")
        return

    validator = validator_cls(schema, format_checker=build_strict_format_checker())
    for err in sorted(validator.iter_errors(instance), key=lambda e: list(e.path)):
        loc = ".".join(str(p) for p in err.path) or "<root>"
        report.blocker("SCHEMA_VIOLATION", f"{label} @ {loc}: {err.message}")


def load_golden_case_ids(evidence_dir: Path) -> Set[str]:
    gc_path = evidence_dir / "golden-cases.jsonl"
    ids: Set[str] = set()
    if not gc_path.exists():
        return ids
    for raw in gc_path.read_text(encoding="utf-8").splitlines():
        if not raw.strip():
            continue
        try:
            obj = json.loads(raw)
            cid = obj.get("case_id")
            if isinstance(cid, str) and GC_ID_RE.match(cid):
                ids.add(cid)
        except json.JSONDecodeError:
            continue
    return ids


def validate_web_id_registry(
    registry: Dict[str, Any],
    baseline: Optional[Dict[str, Any]],
    evidence_dir: Path,
    check_files: bool,
    report: ValidationReport,
) -> Tuple[Dict[str, Dict[str, Any]], Dict[str, Dict[str, Any]], Dict[str, Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    entries_by_id: Dict[str, Dict[str, Any]] = {}
    targets_by_id: Dict[str, Dict[str, Any]] = {}
    envs_by_id: Dict[str, Dict[str, Any]] = {}
    auths_by_id: Dict[str, Dict[str, Any]] = {}

    for tgt in registry.get("targets", []):
        tid = tgt.get("target_id")
        if tid in targets_by_id:
            report.blocker("DUP_TARGET", f"Duplicate target_id in targets[]: {tid}")
        targets_by_id[tid] = tgt
        if not SHA256_RE.match(str(tgt.get("snapshot_sha256", ""))):
            report.blocker("BAD_SHA256", f"Target {tid} has invalid snapshot_sha256.")

    for env in registry.get("environments", []):
        eid = env.get("environment_id")
        if eid in envs_by_id:
            report.blocker("DUP_ENV", f"Duplicate environment_id in environments[]: {eid}")
        envs_by_id[eid] = env

    for auth in registry.get("authorizations", []):
        auid = auth.get("auth_id")
        if auid in auths_by_id:
            report.blocker("DUP_AUTH", f"Duplicate auth_id in authorizations[]: {auid}")
        auths_by_id[auid] = auth
        for op_idx, op in enumerate(auth.get("operations", [])):
            for tid in (op.get("allowed_target_ids") or []):
                if tid not in targets_by_id:
                    report.blocker("BROKEN_AUTH_TARGET_REF", f"{auid}.operations[{op_idx}]: unknown target_id '{tid}'.")
            for eid in (op.get("allowed_environment_ids") or []):
                if eid not in envs_by_id:
                    report.blocker("BROKEN_AUTH_ENV_REF", f"{auid}.operations[{op_idx}]: unknown environment_id '{eid}'.")

    for entry in registry.get("entries", []):
        cid = entry.get("id", "")
        etype = entry.get("entity_type", "")
        if cid in entries_by_id:
            report.blocker("DUP_ID", f"Duplicate canonical ID in web-id-registry.json: {cid}")
            continue
        m = ID_RE.match(cid)
        if not m or m.group(1) != etype or etype not in CANONICAL_PREFIXES:
            report.blocker("BAD_ID_PREFIX", f"ID '{cid}' does not match entity_type '{etype}'.")
            continue
        entries_by_id[cid] = entry

        if etype == "ELM" and not entry.get("element_kind"):
            report.blocker("MISSING_ELM_KIND", f"Element {cid} must define 'element_kind'.")

        if etype in {"STATE", "DLG", "MNU", "DRW", "OVL", "FRM"} and not entry.get("host_route_id"):
            report.warn("MISSING_HOST_ROUTE", f"{cid} ({etype}) has no host_route_id; verify if global/layout-level.")

        if etype == "EV":
            meta = entry.get("evidence_metadata")
            if not isinstance(meta, dict):
                report.blocker("MISSING_EV_META", f"Evidence {cid} must provide 'evidence_metadata'.")
            else:
                tgt_id = meta.get("target_id")
                tgt_side = meta.get("target_side")
                env_id = meta.get("environment_id")
                src_type = meta.get("source_type")
                ev_kind = meta.get("evidence_kind")
                redaction = meta.get("redaction_status")
                pointer = str(meta.get("pointer_or_path", ""))
                sha = str(meta.get("artifact_sha256", ""))

                if tgt_id not in targets_by_id:
                    report.blocker("BROKEN_TARGET_REF", f"Evidence {cid} references unknown target_id '{tgt_id}'.")
                elif targets_by_id[tgt_id].get("target_side") != tgt_side:
                    report.blocker(
                        "EV_SIDE_MISMATCH",
                        f"Evidence {cid} target_side='{tgt_side}' mismatches target {tgt_id} side='{targets_by_id[tgt_id].get('target_side')}'.",
                    )

                if src_type == "RUNTIME":
                    if not env_id or env_id not in envs_by_id:
                        report.blocker(
                            "RUNTIME_ENV_REQUIRED",
                            f"Runtime Evidence {cid} must reference a valid registered environment_id (got '{env_id}').",
                        )
                elif src_type == "STATIC" and env_id is not None:
                    report.blocker(
                        "STATIC_ENV_MUST_BE_NULL",
                        f"Static Evidence {cid} must set environment_id=null (never fabricate a Runtime ENV-XXX).",
                    )

                if not SHA256_RE.match(sha):
                    report.blocker("BAD_EV_SHA256", f"Evidence {cid} has invalid artifact_sha256.")

                if redaction == "WITHHELD_SENSITIVE":
                    candidate_leak = Path(pointer.split(":", 1)[0])
                    if not candidate_leak.is_absolute():
                        candidate_leak = evidence_dir.parent.parent / candidate_leak
                    if "web-re-output/" in pointer or candidate_leak.exists():
                        report.blocker(
                            "SENSITIVE_LEAK_RISK",
                            f"Evidence {cid} is marked WITHHELD_SENSITIVE but points to a saved artifact path '{pointer}'.",
                        )

                if check_files and redaction != "WITHHELD_SENSITIVE":
                    raw_path = pointer.split(":", 1)[0]
                    candidate = Path(raw_path)
                    if not candidate.is_absolute():
                        candidate = evidence_dir.parent.parent / candidate
                    if candidate.is_file():
                        actual_sha = hashlib.sha256(candidate.read_bytes()).hexdigest()
                        if actual_sha.lower() != sha.lower():
                            report.blocker(
                                "SHA256_MISMATCH",
                                f"Evidence {cid} file hash mismatch on disk ({candidate}): expected {sha}, got {actual_sha}.",
                            )
                    elif ev_kind in FILE_BACKED_EVIDENCE_KINDS:
                        report.blocker(
                            "MISSING_EVIDENCE_FILE",
                            f"Evidence {cid} ({ev_kind}) file does not exist on disk at '{candidate}' (--check-files).",
                        )

        if etype == "UNK":
            umeta = entry.get("unknown_metadata")
            if not isinstance(umeta, dict):
                report.blocker("MISSING_UNK_META", f"Unknown {cid} must include 'unknown_metadata'.")

    for cid, entry in entries_by_id.items():
        host = entry.get("host_route_id")
        if host and host not in entries_by_id:
            report.blocker("BROKEN_HOST_ROUTE", f"{cid} references missing host_route_id '{host}'.")

    vpol = registry.get("verification_policy") or {}
    for tol in vpol.get("approved_tolerances", []):
        rid = tol.get("rule_id")
        if rid not in entries_by_id or entries_by_id[rid].get("entity_type") != "BR":
            report.blocker("BROKEN_POLICY_BR_REF", f"verification_policy.approved_tolerances references unknown BR '{rid}'.")
    for ex in vpol.get("error_path_exemptions", []):
        tid = ex.get("target_id")
        if tid not in entries_by_id or entries_by_id[tid].get("entity_type") not in {"BR", "FRM", "INT"}:
            report.blocker("BROKEN_POLICY_EXEMPT_REF", f"verification_policy.error_path_exemptions references unknown BR/FRM/INT '{tid}'.")

    # Full Append-Only Protection across entries[], targets[], environments[], authorizations[]
    if baseline is not None:
        prev_entries = {e["id"]: e for e in baseline.get("entries", []) if "id" in e}
        for prev_id, prev_obj in prev_entries.items():
            if prev_id not in entries_by_id:
                report.blocker("APPEND_ONLY_VIOLATION", f"Previously registered ID '{prev_id}' was deleted/renumbered.")
            elif entries_by_id[prev_id].get("entity_type") != prev_obj.get("entity_type"):
                report.blocker(
                    "APPEND_ONLY_TYPE_MUTATION",
                    f"ID '{prev_id}' changed entity_type from '{prev_obj.get('entity_type')}' to '{entries_by_id[prev_id].get('entity_type')}'.",
                )

        prev_tgts = {t["target_id"]: t for t in baseline.get("targets", []) if "target_id" in t}
        for tid, ptgt in prev_tgts.items():
            if tid not in targets_by_id:
                report.blocker("APPEND_ONLY_TARGET_DELETED", f"Previously registered target '{tid}' was deleted.")
            elif targets_by_id[tid].get("base_url") != ptgt.get("base_url") or targets_by_id[tid].get("target_side") != ptgt.get("target_side"):
                report.blocker("APPEND_ONLY_TARGET_MUTATED", f"Previously registered target '{tid}' base_url or side was altered.")

        prev_envs = {e["environment_id"]: e for e in baseline.get("environments", []) if "environment_id" in e}
        for eid, penv in prev_envs.items():
            if eid not in envs_by_id:
                report.blocker("APPEND_ONLY_ENV_DELETED", f"Previously registered environment '{eid}' was deleted.")
            elif envs_by_id[eid].get("browser") != penv.get("browser") or envs_by_id[eid].get("viewport") != penv.get("viewport"):
                report.blocker("APPEND_ONLY_ENV_MUTATED", f"Previously registered environment '{eid}' browser/viewport was altered.")

        prev_auths = {a["auth_id"]: a for a in baseline.get("authorizations", []) if "auth_id" in a}
        for auid, pauth in prev_auths.items():
            if auid not in auths_by_id:
                report.blocker("APPEND_ONLY_AUTH_DELETED", f"Previously registered authorization '{auid}' was deleted.")
            elif pauth.get("status") == "APPROVED":
                cur_auth = auths_by_id[auid]
                if cur_auth.get("max_operations", 0) > pauth.get("max_operations", 0):
                    report.blocker("AUTH_RETROACTIVE_LOOSENING", f"APPROVED '{auid}' max_operations increased retroactively.")
                prev_exp = parse_iso8601(str(pauth.get("expires_at", "")))
                cur_exp = parse_iso8601(str(cur_auth.get("expires_at", "")))
                if prev_exp and cur_exp and cur_exp > prev_exp:
                    report.blocker("AUTH_RETROACTIVE_LOOSENING", f"APPROVED '{auid}' expires_at extended retroactively.")
                if cur_auth.get("operations") != pauth.get("operations"):
                    report.blocker("AUTH_RETROACTIVE_LOOSENING", f"APPROVED '{auid}' operations[] modified retroactively.")

    return entries_by_id, targets_by_id, envs_by_id, auths_by_id


def _operation_matches(op: Dict[str, Any], rec: Dict[str, Any]) -> bool:
    if op.get("action") != rec.get("action"):
        return False
    if op.get("target_scope") != rec.get("target_scope"):
        return False
    if op.get("mutation_class") != rec.get("mutation_class"):
        return False
    if op.get("risk_level") != rec.get("risk_level"):
        return False
    if op.get("data_type") != rec.get("data_type_used"):
        return False
    if op.get("account_type") != rec.get("account_type_used"):
        return False
    if rec.get("target_origin") not in (op.get("allowed_origins") or []):
        return False
    if rec.get("http_method_triggered") not in (op.get("allowed_http_methods") or []):
        return False
    req_backend = BACKEND_STRICTNESS.get(str(rec.get("backend_contact")), 99)
    allowed_backend = BACKEND_STRICTNESS.get(str(op.get("backend_isolation_mode")), -1)
    if req_backend > allowed_backend:
        return False
    allowed_tgts = op.get("allowed_target_ids")
    if allowed_tgts is not None and rec.get("target_id") not in allowed_tgts:
        return False
    allowed_envs = op.get("allowed_environment_ids")
    if allowed_envs is not None and rec.get("environment_id") not in allowed_envs:
        return False
    return True


def validate_web_exploration_ledger(
    ledger: Dict[str, Any],
    entries_by_id: Dict[str, Dict[str, Any]],
    targets_by_id: Dict[str, Dict[str, Any]],
    envs_by_id: Dict[str, Dict[str, Any]],
    auths_by_id: Dict[str, Dict[str, Any]],
    phase: str,
    report: ValidationReport,
) -> Tuple[Dict[str, List[Dict[str, Any]]], Dict[str, List[Dict[str, Any]]]]:
    seen_rec_ids: Set[str] = set()
    seen_composite_keys: Set[Tuple[str, str, Optional[str]]] = set()
    ref_ints: Dict[str, List[Dict[str, Any]]] = {}
    target_ints: Dict[str, List[Dict[str, Any]]] = {}
    covered_elements: Set[str] = set()
    auth_attempt_counts: Counter[str] = Counter()

    for idx, rec in enumerate(ledger.get("records", [])):
        rid = rec.get("record_id", f"<index {idx}>")
        iid = rec.get("interaction_id", "<missing>")
        side = rec.get("target_side", "reference")
        env_id = rec.get("environment_id")
        label = f"{rid}/{iid}({side},{env_id})"

        if rid in seen_rec_ids:
            report.blocker("DUP_RECORD_ID", f"Duplicate record_id in web-exploration-ledger.json: {rid}")
        seen_rec_ids.add(rid)

        comp_key = (str(iid), str(side), str(env_id) if env_id is not None else None)
        if comp_key in seen_composite_keys:
            report.blocker(
                "DUP_LEDGER_COMPOSITE_KEY",
                f"Duplicate ledger execution key (interaction_id='{iid}', side='{side}', env='{env_id}').",
            )
        seen_composite_keys.add(comp_key)

        bucket = ref_ints if side == "reference" else target_ints
        bucket.setdefault(str(iid), []).append(rec)

        rec_phase = str(rec.get("recorded_in_phase", ""))
        if rec_phase in PHASE_ORDER and PHASE_ORDER[rec_phase] > PHASE_ORDER[phase]:
            report.blocker("FUTURE_PHASE_RECORD", f"{label}: recorded_in_phase='{rec_phase}' is ahead of current phase '{phase}'.")

        for field in ("interaction_id", "source_entity_id", "host_route_id", "state_id"):
            val = rec.get(field)
            if val not in entries_by_id:
                report.blocker("BROKEN_LEDGER_REF", f"{label}: {field}='{val}' not found in web-id-registry.json.")

        tgt_id = rec.get("target_id")
        tgt_obj = targets_by_id.get(tgt_id)
        if tgt_obj is None:
            report.blocker("BROKEN_LEDGER_TARGET", f"{label}: target_id='{tgt_id}' not registered.")
        else:
            if tgt_obj.get("target_side") != side:
                report.blocker("LEDGER_SIDE_MISMATCH", f"{label}: target_side='{side}' mismatches target {tgt_id} side='{tgt_obj.get('target_side')}'.")
            # Origin Pinning Check (prevents off-origin crawling / SSRF drift)
            rec_origin = rec.get("target_origin")
            if rec_origin not in (tgt_obj.get("allowed_origins") or []):
                report.blocker(
                    "OFF_ORIGIN_VIOLATION",
                    f"{label}: target_origin='{rec_origin}' is outside {tgt_id}.allowed_origins={tgt_obj.get('allowed_origins')}.",
                )

        if env_id is not None and env_id not in envs_by_id:
            report.blocker("BROKEN_LEDGER_ENV", f"{label}: environment_id='{env_id}' not registered.")

        elm_id = rec.get("element_id")
        trig = rec.get("trigger_type")
        exec_st = rec.get("execution_status")
        if trig == "ELEMENT_ACTION":
            if not elm_id:
                report.blocker("MISSING_ELEMENT_ID", f"{label}: trigger_type=ELEMENT_ACTION requires non-null element_id.")
            elif elm_id not in entries_by_id:
                report.blocker("BROKEN_ELM_REF", f"{label}: element_id='{elm_id}' not found in web-id-registry.json.")
            else:
                if PHASE_ORDER[phase] < PHASE_ORDER["WRE-3"] or exec_st != "PENDING":
                    covered_elements.add(elm_id)
                ekind = entries_by_id[elm_id].get("element_kind")
                if ekind in {"DECORATIVE", "INFORMATIONAL", "CONTAINER"}:
                    report.warn("NON_INTERACTIVE_ELM", f"{label}: element '{elm_id}' has element_kind='{ekind}'.")
        elif elm_id is not None and elm_id not in entries_by_id:
            report.blocker("BROKEN_ELM_REF", f"{label}: element_id='{elm_id}' not found in web-id-registry.json.")

        for dest_field in ("destination_id", "destination_state_id"):
            dval = rec.get(dest_field)
            if dval is not None and dval not in entries_by_id:
                report.blocker("BROKEN_DEST_REF", f"{label}: {dest_field}='{dval}' not found in web-id-registry.json.")

        ev_refs = rec.get("evidence_refs", [])
        for ev in ev_refs:
            if ev not in entries_by_id or entries_by_id[ev].get("entity_type") != "EV":
                report.blocker("BROKEN_EV_REF", f"{label}: evidence_ref '{ev}' is not a valid EV-XXX.")
            else:
                ev_side = entries_by_id[ev].get("evidence_metadata", {}).get("target_side")
                if ev_side != side:
                    report.blocker("EV_REF_SIDE_MISMATCH", f"{label}: evidence_ref '{ev}' is side '{ev_side}', expected '{side}'.")

        for t_idx, tr in enumerate(rec.get("expected_transitions", [])):
            for k in ("target_entity_id", "target_state_id"):
                tv = tr.get(k)
                if tv is not None and tv not in entries_by_id:
                    report.blocker("BROKEN_NESTED_REF", f"{label}: expected_transitions[{t_idx}].{k}='{tv}' not in web-id-registry.json.")
        for t_idx, tr in enumerate(rec.get("observed_transitions", [])):
            for k in ("target_entity_id", "target_state_id"):
                tv = tr.get(k)
                if tv is not None and tv not in entries_by_id:
                    report.blocker("BROKEN_NESTED_REF", f"{label}: observed_transitions[{t_idx}].{k}='{tv}' not in web-id-registry.json.")
            tev = tr.get("evidence_ref")
            if tev not in entries_by_id or entries_by_id[tev].get("entity_type") != "EV":
                report.blocker("BROKEN_NESTED_EV", f"{label}: observed_transitions[{t_idx}].evidence_ref='{tev}' not a valid EV-XXX.")
        for a_idx, asrt in enumerate(rec.get("assertions", [])):
            aev = asrt.get("evidence_ref")
            if aev is not None and (aev not in entries_by_id or entries_by_id[aev].get("entity_type") != "EV"):
                report.blocker("BROKEN_NESTED_EV", f"{label}: assertions[{a_idx}].evidence_ref='{aev}' not a valid EV-XXX.")
        for h_idx, att in enumerate(rec.get("attempt_history", [])):
            for hev in att.get("evidence_refs", []):
                if hev not in entries_by_id or entries_by_id[hev].get("entity_type") != "EV":
                    report.blocker("BROKEN_NESTED_EV", f"{label}: attempt_history[{h_idx}].evidence_refs '{hev}' not a valid EV-XXX.")

        # Count real attempts
        history_attempts = sum(
            1 for att in rec.get("attempt_history", [])
            if att.get("execution_status") in {"EXECUTED", "TOOL_ERROR"}
        )
        was_attempted = (exec_st in {"EXECUTED", "TOOL_ERROR"}) or (history_attempts > 0)
        attempt_units = max(1, history_attempts) if exec_st in {"EXECUTED", "TOOL_ERROR"} else history_attempts

        # Hard Production & PII Safety Bans
        http_method = str(rec.get("http_method_triggered", "NONE"))
        action = str(rec.get("action", ""))
        tscope = str(rec.get("target_scope", ""))
        mut = str(rec.get("mutation_class", ""))
        risk = str(rec.get("risk_level", ""))

        if rec.get("data_type_used") == "REAL_USER_DATA":
            report.blocker("REAL_USER_DATA_FORBIDDEN", f"{label}: REAL_USER_DATA is forbidden.")
        if rec.get("account_type_used") == "REAL_USER_ACCOUNT":
            report.blocker("REAL_USER_ACCOUNT_FORBIDDEN", f"{label}: REAL_USER_ACCOUNT is forbidden.")
        if rec.get("backend_contact") == "PRODUCTION_MUTATION" or tscope == "PRODUCTION_BACKEND":
            report.blocker("PRODUCTION_MUTATION_FORBIDDEN", f"{label}: Mutating PRODUCTION backend is strictly forbidden.")

        # Block mutating HTTP methods on PRODUCTION / UNKNOWN_TREAT_AS_PRODUCTION targets when attempted
        if was_attempted and tgt_obj is not None:
            env_cls = tgt_obj.get("environment_classification")
            if env_cls in {"PRODUCTION", "UNKNOWN_TREAT_AS_PRODUCTION"} and http_method in MUTATING_HTTP_METHODS:
                report.blocker(
                    "PRODUCTION_HTTP_MUTATION_FORBIDDEN",
                    f"{label}: Mutating HTTP method '{http_method}' attempted against {tgt_id} classified as '{env_cls}'.",
                )

        # Anti-Bypass Guard: Mutating actions, scopes, or HTTP methods MUST NOT under-report mutation/risk
        requires_persistent = (
            (action in MANDATORY_PERSISTENT_ACTIONS)
            or (tscope in MANDATORY_PERSISTENT_SCOPES)
            or (http_method in MUTATING_HTTP_METHODS)
        )
        if requires_persistent and mut != "PERSISTENT_MUTATION":
            report.blocker(
                "MUTATION_CLASS_UNDERREPORTED",
                f"{label}: action='{action}' / scope='{tscope}' / method='{http_method}' MUST declare mutation_class='PERSISTENT_MUTATION' (got '{mut}').",
            )
        if requires_persistent and risk == "LOW":
            report.blocker(
                "RISK_UNDERREPORTED",
                f"{label}: mutating action='{action}' / scope='{tscope}' / method='{http_method}' cannot declare risk_level='LOW'.",
            )
        if action in MANDATORY_HIGH_RISK_ACTIONS and risk not in {"HIGH", "PROHIBITED"}:
            report.blocker("RISK_UNDERREPORTED", f"{label}: high-risk action='{action}' must declare risk_level='HIGH'.")

        if risk == "PROHIBITED" and was_attempted:
            report.blocker("PROHIBITED_EXECUTED", f"{label}: PROHIBITED action must NEVER be executed or attempted.")

        # Atomic AUTH-XXX Enforcement
        auth_id = rec.get("auth_id")
        needs_auth = requires_persistent or (mut == "PERSISTENT_MUTATION") or (risk in {"MEDIUM", "HIGH"})
        if was_attempted and needs_auth:
            if not auth_id or auth_id not in auths_by_id:
                report.blocker("MISSING_AUTH", f"{label}: attempted {mut}/{risk} ({action} {http_method} on {tscope}) requires registered auth_id.")
            else:
                auth = auths_by_id[auth_id]
                auth_attempt_counts[auth_id] += attempt_units
                auth_status = auth.get("status")
                if auth_status in {"PROPOSED", "REVOKED"}:
                    report.blocker("UNAPPROVED_AUTH", f"{label}: auth_id '{auth_id}' has status '{auth_status}'.")
                elif auth_status == "EXPIRED" and rec_phase == phase:
                    report.blocker("UNAPPROVED_AUTH", f"{label}: auth_id '{auth_id}' is EXPIRED in active phase '{phase}'.")
                elif auth_status not in {"APPROVED", "EXPIRED"}:
                    report.blocker("UNAPPROVED_AUTH", f"{label}: auth_id '{auth_id}' has invalid status '{auth_status}'.")

                if rec_phase not in auth.get("valid_phases", []):
                    report.blocker("AUTH_PHASE_MISMATCH", f"{label}: auth_id '{auth_id}' not valid for recorded_in_phase '{rec_phase}'.")

                rec_ts = parse_iso8601(str(rec.get("timestamp", "")))
                exp_ts = parse_iso8601(str(auth.get("expires_at", "")))
                if rec_ts is None or exp_ts is None or rec_ts > exp_ts:
                    report.blocker("AUTH_EXPIRED", f"{label}: record timestamp exceeds {auth_id} expires_at.")

                ops = auth.get("operations", [])
                if not any(_operation_matches(op, rec) for op in ops):
                    report.blocker(
                        "AUTH_ATOMIC_OPERATION_MISMATCH",
                        f"{label}: no atomic rule in {auth_id}.operations[] permits (action={action}, scope={tscope}, origin={rec.get('target_origin')}, http={http_method}, mut={mut}, risk={risk}, data={rec.get('data_type_used')}, account={rec.get('account_type_used')}, backend={rec.get('backend_contact')}).",
                    )

        # Status Consistency Matrix & Assertion Integrity
        obs_st = rec.get("observation_status")
        outcome = rec.get("application_outcome")
        ver_st = rec.get("verification_status")

        if exec_st == "PENDING":
            if obs_st != "NOT_OBSERVED" or ver_st != "UNVERIFIED":
                report.blocker("STATUS_INCONSISTENT", f"{label}: PENDING must pair with NOT_OBSERVED & UNVERIFIED.")
            if side == "reference" and PHASE_ORDER[phase] >= PHASE_ORDER["WRE-3"]:
                report.blocker("UNRESOLVED_PENDING_INT", f"{label}: Phase {phase} forbids PENDING reference interactions.")

        if exec_st == "EXECUTED" and rec.get("discovery_source") in {"DYNAMIC", "HYBRID"} and env_id is None:
            report.blocker("MISSING_DYNAMIC_ENV", f"{label}: Dynamically EXECUTED record requires non-null environment_id.")

        if exec_st == "TOOL_ERROR":
            if not rec.get("failure_reason"):
                report.blocker("MISSING_FAILURE_REASON", f"{label}: TOOL_ERROR requires non-empty failure_reason.")
            if obs_st == "OBSERVED" and not ev_refs:
                report.blocker("UNSUPPORTED_TOOL_ERROR_OBS", f"{label}: TOOL_ERROR + OBSERVED requires independent evidence_refs.")
            if ver_st == "VERIFIED_MATCH":
                report.blocker("TOOL_ERROR_VERIFIED", f"{label}: TOOL_ERROR cannot be marked VERIFIED_MATCH.")

        if exec_st in {"BLOCKED", "SKIPPED"} and ver_st == "VERIFIED_MATCH":
            report.blocker("UNEXECUTED_VERIFIED", f"{label}: {exec_st} interaction cannot be marked VERIFIED_MATCH.")

        if ver_st == "VERIFIED_MATCH":
            if obs_st != "OBSERVED":
                report.blocker("VERIFIED_WITHOUT_OBS", f"{label}: VERIFIED_MATCH requires observation_status=OBSERVED.")
            if not ev_refs:
                report.blocker("VERIFIED_WITHOUT_EV", f"{label}: VERIFIED_MATCH requires at least one EV-XXX reference.")
            if outcome in {"APPLICATION_ERROR", "UNEXPECTED_NAVIGATION", "UNEXPECTED_STATE_CHANGE", "UNKNOWN"}:
                report.blocker("VERIFIED_BAD_OUTCOME", f"{label}: VERIFIED_MATCH conflicts with application_outcome='{outcome}'.")
            for asrt in rec.get("assertions", []):
                if asrt.get("passed") is not True:
                    report.blocker(
                        "VERIFIED_WITH_FAILED_ASSERTION",
                        f"{label}: VERIFIED_MATCH conflicts with assertion '{asrt.get('assertion_id')}' passed={asrt.get('passed')}.",
                    )

        exp_out = str(rec.get("expected_outcome", "")).upper()
        if outcome == "NO_OP" and "NO_OP" not in exp_out and "DISABLED" not in exp_out:
            if ver_st == "VERIFIED_MATCH":
                report.blocker("NO_OP_VERIFIED_BUG", f"{label}: unexpected NO_OP cannot be VERIFIED_MATCH.")
            elif phase == "WRE-4" and side == "target":
                report.blocker("WRE4_NO_OP_BLOCKER", f"{label}: Unexpected NO_OP in WRE-4 target replay.")

        if (obs_st in {"UNKNOWN", "NOT_APPLICABLE"} or outcome == "UNKNOWN") and not rec.get("unknown_reason"):
            report.blocker("MISSING_UNKNOWN_REASON", f"{label}: observation_status='{obs_st}'/outcome='{outcome}' requires unknown_reason.")

        if rec.get("retry_count", 0) > 0 and len(rec.get("attempt_history", [])) < rec.get("retry_count", 0):
            report.blocker("INCOMPLETE_ATTEMPT_HISTORY", f"{label}: retry_count={rec.get('retry_count')} exceeds attempt_history length.")

    for auid, count in auth_attempt_counts.items():
        cap = auths_by_id[auid].get("max_operations", 0)
        if count > cap:
            report.blocker("AUTH_QUOTA_EXCEEDED", f"auth_id '{auid}' consumed {count} attempted operation(s), exceeding max_operations={cap}.")

    if PHASE_ORDER[phase] >= PHASE_ORDER["WRE-2"]:
        active_int_ids = {
            cid for cid, e in entries_by_id.items()
            if e.get("entity_type") == "INT" and e.get("status") == "ACTIVE"
        }
        for missing_int in sorted(active_int_ids - set(ref_ints.keys())):
            report.blocker(
                "MISSING_LEDGER_RECORD",
                f"Active in-scope interaction '{missing_int}' is registered in web-id-registry.json but missing from reference ledger.",
            )
        for cid, entry in entries_by_id.items():
            if (
                entry.get("entity_type") == "ELM"
                and entry.get("status") == "ACTIVE"
                and entry.get("element_kind") == "INTERACTIVE"
                and cid not in covered_elements
            ):
                report.blocker("UNCOVERED_INTERACTIVE_ELM", f"Active INTERACTIVE element '{cid}' has zero covered INT-XXX records in ledger.")

    return ref_ints, target_ints


def validate_web_phase_and_traceability(
    matrix: Dict[str, Any],
    entries_by_id: Dict[str, Dict[str, Any]],
    targets_by_id: Dict[str, Dict[str, Any]],
    envs_by_id: Dict[str, Dict[str, Any]],
    ref_ints: Dict[str, List[Dict[str, Any]]],
    target_ints: Dict[str, List[Dict[str, Any]]],
    golden_case_ids: Set[str],
    phase: str,
    report: ValidationReport,
) -> Dict[str, Any]:
    if matrix.get("current_phase") != phase:
        report.blocker(
            "PHASE_MISMATCH",
            f"web-traceability-matrix.json current_phase='{matrix.get('current_phase')}' does not match --phase '{phase}'.",
        )

    seen_links: Set[str] = set()
    contradicted_nodes: Set[str] = set()
    verified_nodes: Set[str] = set()
    ac_has_ref_evidence: Set[str] = set()
    ac_has_story: Set[str] = set()
    story_has_ac: Set[str] = set()
    story_has_target_code: Set[str] = set()
    ac_verified_by_target: Set[str] = set()
    jrn_verified_by_target: Set[str] = set()
    target_tests_verified: Set[str] = set()
    target_tests_with_target_ev: Set[str] = set()

    for link in matrix.get("links", []):
        lid = link.get("link_id")
        if lid in seen_links:
            report.blocker("DUP_LINK_ID", f"Duplicate link_id in web-traceability-matrix.json: {lid}")
        seen_links.add(lid)

        for id_key, type_key in (("from_id", "from_type"), ("to_id", "to_type")):
            nid = link.get(id_key)
            ntype = link.get(type_key)
            if ntype == "GC":
                if not GC_ID_RE.match(str(nid)):
                    report.blocker("BROKEN_GC_REF", f"{lid}: {id_key}='{nid}' is not a valid GC-XXXX ID.")
                elif golden_case_ids and nid not in golden_case_ids:
                    report.blocker("BROKEN_GC_REF", f"{lid}: {id_key}='{nid}' not found in golden-cases.jsonl.")
            elif ntype not in NON_REGISTRY_NODE_TYPES:
                if nid not in entries_by_id:
                    report.blocker("BROKEN_TRACE_REF", f"{lid}: {id_key}='{nid}' not registered in web-id-registry.json.")
                elif entries_by_id[nid].get("entity_type") != ntype:
                    report.blocker("TRACE_TYPE_MISMATCH", f"{lid}: {id_key}='{nid}' is '{entries_by_id[nid].get('entity_type')}', not '{ntype}'.")

        rel = link.get("relation")
        vst = link.get("validation_status")
        from_id, from_type = link.get("from_id"), link.get("from_type")
        to_id, to_type = link.get("to_id"), link.get("to_type")

        if rel == "CONTRADICTS":
            contradicted_nodes.add(to_id)
        if vst == "VERIFIED":
            verified_nodes.add(to_id)
            verified_nodes.add(from_id)

        if from_type == "EV" and to_type == "AC" and rel in {"SUPPORTS", "DERIVED_FROM"}:
            if entries_by_id.get(from_id, {}).get("evidence_metadata", {}).get("target_side") == "reference":
                ac_has_ref_evidence.add(to_id)
        if from_type == "AC" and to_type == "EV" and rel == "DERIVED_FROM":
            if entries_by_id.get(to_id, {}).get("evidence_metadata", {}).get("target_side") == "reference":
                ac_has_ref_evidence.add(from_id)

        if (from_type == "STORY" and to_type == "AC") or (from_type == "AC" and to_type == "STORY"):
            sid = from_id if from_type == "STORY" else to_id
            aid = to_id if to_type == "AC" else from_id
            ac_has_story.add(aid)
            story_has_ac.add(sid)

        if rel == "IMPLEMENTS":
            if from_type == "TARGET_CODE" and to_type == "STORY":
                story_has_target_code.add(to_id)
            elif from_type == "STORY" and to_type == "TARGET_CODE":
                story_has_target_code.add(from_id)

        if from_type == "TARGET_TEST" and rel == "VERIFIES" and vst == "VERIFIED":
            target_tests_verified.add(from_id)
            if to_type == "AC":
                ac_verified_by_target.add(to_id)
            elif to_type == "JRN":
                jrn_verified_by_target.add(to_id)
        if from_type == "EV" and entries_by_id.get(from_id, {}).get("evidence_metadata", {}).get("target_side") == "target":
            if to_type == "TARGET_TEST" and rel in {"SUPPORTS", "VERIFIES"}:
                target_tests_with_target_ev.add(to_id)
            if to_type == "AC" and rel == "VERIFIES" and vst == "VERIFIED":
                ac_verified_by_target.add(to_id)
            if to_type == "JRN" and rel == "VERIFIES" and vst == "VERIFIED":
                jrn_verified_by_target.add(to_id)

    # Cross-file Contradiction Revocation
    for node in sorted(contradicted_nodes & verified_nodes):
        report.blocker("UNREVOKED_CONTRADICTION", f"Entity '{node}' has CONTRADICTS link yet appears VERIFIED in web-traceability-matrix.json.")
    for node in sorted(contradicted_nodes):
        for bucket_name, bucket in (("reference", ref_ints), ("target", target_ints)):
            for rec in bucket.get(node, []):
                if rec.get("verification_status") == "VERIFIED_MATCH":
                    report.blocker(
                        "UNREVOKED_LEDGER_CONTRADICTION",
                        f"Entity '{node}' has CONTRADICTS link yet {rec.get('record_id')} ({bucket_name}) still claims VERIFIED_MATCH.",
                    )

    # Validate responsive visual_comparisons[]
    seen_vcmps: Set[str] = set()
    compared_routes: Set[str] = set()
    visual_pass_count = 0
    visual_fail_count = 0
    visual_blocked_count = 0
    vt = matrix.get("visual_thresholds")

    for vc in matrix.get("visual_comparisons", []):
        vcid = vc.get("comparison_id")
        if vcid in seen_vcmps:
            report.blocker("DUP_VCMP", f"Duplicate visual comparison_id: {vcid}")
        seen_vcmps.add(vcid)
        for key, expected_type in (("route_id", "RTE"), ("state_id", "STATE"), ("reference_ev_id", "EV"), ("target_ev_id", "EV")):
            val = vc.get(key)
            if val not in entries_by_id or entries_by_id[val].get("entity_type") != expected_type:
                report.blocker("BROKEN_VCMP_REF", f"{vcid}: {key}='{val}' is not a valid {expected_type}.")
        diff_ev = vc.get("diff_ev_id")
        if diff_ev is not None and (diff_ev not in entries_by_id or entries_by_id[diff_ev].get("entity_type") != "EV"):
            report.blocker("BROKEN_VCMP_DIFF_EV", f"{vcid}: diff_ev_id='{diff_ev}' is not a valid EV-XXX.")
        if vc.get("environment_id") not in envs_by_id:
            report.blocker("BROKEN_VCMP_ENV", f"{vcid}: environment_id='{vc.get('environment_id')}' not registered.")

        ref_ev = entries_by_id.get(vc.get("reference_ev_id", ""), {})
        tgt_ev = entries_by_id.get(vc.get("target_ev_id", ""), {})
        if ref_ev.get("evidence_metadata", {}).get("target_side") != "reference":
            report.blocker("VCMP_REF_SIDE", f"{vcid}: reference_ev_id must have target_side='reference'.")
        if tgt_ev.get("evidence_metadata", {}).get("target_side") != "target":
            report.blocker("VCMP_TGT_SIDE", f"{vcid}: target_ev_id must have target_side='target'.")

        compared_routes.add(str(vc.get("route_id", "")))
        ost = vc.get("overall_status")
        if ost == "PASS":
            visual_pass_count += 1
            if isinstance(vt, dict):
                pdiff = vc.get("pixel_diff_pct")
                ssim = vc.get("ssim_score")
                shift = vc.get("overlay_max_shift_px")
                if pdiff is None or pdiff > vt.get("pixel_diff_max_pct", -1):
                    report.blocker("VCMP_THRESHOLD_BREACH", f"{vcid}: marked PASS but pixel_diff_pct={pdiff} > {vt.get('pixel_diff_max_pct')}.")
                if ssim is None or ssim < vt.get("ssim_min", 2):
                    report.blocker("VCMP_THRESHOLD_BREACH", f"{vcid}: marked PASS but ssim_score={ssim} < {vt.get('ssim_min')}.")
                if shift is None or shift > vt.get("overlay_max_shift_px", -1):
                    report.blocker("VCMP_THRESHOLD_BREACH", f"{vcid}: marked PASS but overlay_max_shift_px={shift} > {vt.get('overlay_max_shift_px')}.")
            if vc.get("structural_status") == "FAIL":
                report.blocker("VCMP_STRUCTURAL_CONFLICT", f"{vcid}: marked PASS while structural_status=FAIL.")
        elif ost == "FAIL":
            visual_fail_count += 1
        elif ost == "BLOCKED":
            visual_blocked_count += 1

    # Validate axe-core a11y_comparisons[]
    seen_a11y: Set[str] = set()
    a11y_routes: Set[str] = set()
    a11y_pass_count = 0
    a11y_fail_count = 0
    a11y_blocked_count = 0
    for acmp in matrix.get("a11y_comparisons", []):
        aid = acmp.get("a11y_id")
        if aid in seen_a11y:
            report.blocker("DUP_A11Y", f"Duplicate a11y_id: {aid}")
        seen_a11y.add(aid)
        if acmp.get("route_id") not in entries_by_id or entries_by_id[acmp.get("route_id")].get("entity_type") != "RTE":
            report.blocker("BROKEN_A11Y_REF", f"{aid}: invalid route_id '{acmp.get('route_id')}'.")
        if acmp.get("environment_id") not in envs_by_id:
            report.blocker("BROKEN_A11Y_ENV", f"{aid}: invalid environment_id '{acmp.get('environment_id')}'.")
        for evk in ("reference_ev_id", "target_ev_id"):
            evv = acmp.get(evk)
            if evv is not None and (evv not in entries_by_id or entries_by_id[evv].get("entity_type") != "EV"):
                report.blocker("BROKEN_A11Y_EV", f"{aid}: {evk}='{evv}' is not a valid EV-XXX.")
        a11y_routes.add(str(acmp.get("route_id", "")))
        ast = acmp.get("overall_status")
        if ast == "PASS":
            a11y_pass_count += 1
            if acmp.get("critical_violations", 0) > 0 or acmp.get("new_regressions_vs_reference", 0) > 0:
                report.blocker(
                    "A11Y_FALSE_PASS",
                    f"{aid}: marked PASS despite critical_violations={acmp.get('critical_violations')} / new_regressions_vs_reference={acmp.get('new_regressions_vs_reference')}.",
                )
        elif ast == "FAIL":
            a11y_fail_count += 1
        elif ast == "BLOCKED":
            a11y_blocked_count += 1

    # Strict Non-Empty & Minimum Evidence Gates Per Phase
    ref_targets = [t for t in targets_by_id.values() if t.get("target_side") == "reference"]
    tgt_targets = [t for t in targets_by_id.values() if t.get("target_side") == "target"]
    active_routes = {k for k, v in entries_by_id.items() if v.get("entity_type") == "RTE" and v.get("status") == "ACTIVE"}
    active_ints = {k for k, v in entries_by_id.items() if v.get("entity_type") == "INT" and v.get("status") == "ACTIVE"}
    active_jrns = {k for k, v in entries_by_id.items() if v.get("entity_type") == "JRN" and v.get("status") == "ACTIVE"}
    active_acs = {k for k, v in entries_by_id.items() if v.get("entity_type") == "AC" and v.get("status") == "ACTIVE"}
    active_stories = {k for k, v in entries_by_id.items() if v.get("entity_type") == "STORY" and v.get("status") == "ACTIVE"}
    ref_evs = {
        k for k, v in entries_by_id.items()
        if v.get("entity_type") == "EV" and v.get("evidence_metadata", {}).get("target_side") == "reference"
    }
    target_evs = {
        k for k, v in entries_by_id.items()
        if v.get("entity_type") == "EV" and v.get("evidence_metadata", {}).get("target_side") == "target"
    }

    if not ref_targets:
        report.blocker("WRE1_NO_REF_TARGET", "At least one reference SITE-XXX must be registered.")
    if not active_routes:
        report.blocker("WRE1_NO_ROUTES", "At least one ACTIVE RTE-XXX must be registered.")
    if not ref_evs:
        report.blocker("WRE1_NO_REF_EVIDENCE", "At least one reference EV-XXX must be registered.")

    if PHASE_ORDER[phase] >= PHASE_ORDER["WRE-2"]:
        if not active_ints:
            report.blocker("WRE2_NO_INTERACTIONS", "Phase WRE-2+ requires at least one ACTIVE INT-XXX.")
        if not ref_ints:
            report.blocker("WRE2_EMPTY_LEDGER", "Phase WRE-2+ requires non-empty reference records in web-exploration-ledger.json.")

    if PHASE_ORDER[phase] >= PHASE_ORDER["WRE-3"]:
        if not active_acs:
            report.blocker("WRE3_NO_ACS", "Phase WRE-3+ requires at least one ACTIVE AC-XXX.")
        if not active_stories:
            report.blocker("WRE3_NO_STORIES", "Phase WRE-3+ requires at least one ACTIVE STORY-XXX.")
        if not matrix.get("links"):
            report.blocker("WRE3_EMPTY_LINKS", "Phase WRE-3+ requires non-empty links[] in web-traceability-matrix.json.")
        for aid in sorted(active_acs):
            if aid not in ac_has_ref_evidence:
                report.blocker("AC_NO_REF_EVIDENCE", f"Phase {phase}: Active {aid} lacks reference EV-XXX SUPPORTS/DERIVED_FROM link.")
            if aid not in ac_has_story:
                report.blocker("AC_NO_STORY", f"Phase {phase}: Active {aid} is not linked to any STORY-XXX.")
        for sid in sorted(active_stories):
            if sid not in story_has_ac:
                report.blocker("STORY_NO_AC", f"Phase {phase}: Active {sid} has no linked AC-XXX.")
            if not entries_by_id[sid].get("external_story_key"):
                report.warn("STORY_NO_EXT_KEY", f"Active {sid} has no external_story_key (BMAD/Jira key).")

    if phase == "WRE-4":
        if not tgt_targets:
            report.blocker("WRE4_NO_TARGET_SITE", "Phase WRE-4 requires at least one registered target SITE-XXX (Reconstructed Web build).")
        if not target_evs:
            report.blocker("WRE4_NO_TARGET_EVIDENCE", "Phase WRE-4 requires at least one target EV-XXX.")
        if not isinstance(vt, dict) or vt.get("status") != "APPROVED":
            report.blocker("WRE4_UNAPPROVED_VISUAL_THRESHOLDS", "Phase WRE-4 requires visual_thresholds with status='APPROVED'.")

        for sid in sorted(active_stories - story_has_target_code):
            report.blocker("WRE4_STORY_NO_TARGET_CODE", f"Phase WRE-4: Active {sid} has no IMPLEMENTS link to TARGET_CODE.")
        for ttest in sorted(target_tests_verified - target_tests_with_target_ev):
            report.blocker("WRE4_TEST_WITHOUT_EVIDENCE", f"Phase WRE-4: TARGET_TEST '{ttest}' claims VERIFIED without supporting target EV-XXX.")
        for aid in sorted(active_acs - ac_verified_by_target):
            report.blocker("WRE4_AC_UNVERIFIED", f"Phase WRE-4: Active {aid} has no VERIFIED target verification link.")

        for iid in sorted(active_ints):
            trecs = target_ints.get(iid, [])
            if not trecs:
                report.blocker("WRE4_INT_NOT_REPLAYED", f"Phase WRE-4: Active {iid} has no target-side replay record.")
            else:
                if any(r.get("verification_status") == "VERIFIED_MISMATCH" for r in trecs):
                    report.blocker("WRE4_INT_MISMATCH", f"Phase WRE-4: Active {iid} failed target replay (VERIFIED_MISMATCH).")
                elif any(r.get("verification_status") == "UNVERIFIED" for r in trecs):
                    report.blocker("WRE4_INT_UNVERIFIED", f"Phase WRE-4: Active {iid} has UNVERIFIED target replay record.")
                elif all(r.get("verification_status") == "BLOCKED" for r in trecs):
                    report.blocked("WRE4_INT_BLOCKED", f"Phase WRE-4: Active {iid} target replay is BLOCKED.")

        for jid in sorted(active_jrns - jrn_verified_by_target):
            report.blocker("WRE4_JRN_UNAUDITED", f"Phase WRE-4: Active Journey {jid} has no VERIFIED target audit link.")

        if envs_by_id:
            if not matrix.get("visual_comparisons"):
                report.blocker("WRE4_NO_VISUAL_COMPARISONS", "Phase WRE-4 requires visual_comparisons[] records.")
            else:
                if visual_fail_count > 0:
                    report.blocker("WRE4_VISUAL_DIFF_FAIL", f"Phase WRE-4: {visual_fail_count} visual comparison(s) FAILED approved thresholds.")
                if visual_blocked_count > 0:
                    report.blocked("WRE4_VISUAL_DIFF_BLOCKED", f"Phase WRE-4: {visual_blocked_count} visual comparison(s) are BLOCKED.")
                for rte in sorted(active_routes - compared_routes):
                    report.blocker("WRE4_ROUTE_NO_VISUAL_CHECK", f"Phase WRE-4: Active route {rte} has no visual comparison record.")

            if not matrix.get("a11y_comparisons"):
                report.blocker("WRE4_NO_A11Y_COMPARISONS", "Phase WRE-4 requires axe-core a11y_comparisons[] records.")
            else:
                if a11y_fail_count > 0:
                    report.blocker("WRE4_A11Y_FAIL", f"Phase WRE-4: {a11y_fail_count} accessibility comparison(s) FAILED.")
                if a11y_blocked_count > 0:
                    report.blocked("WRE4_A11Y_BLOCKED", f"Phase WRE-4: {a11y_blocked_count} accessibility comparison(s) are BLOCKED.")
                for rte in sorted(active_routes - a11y_routes):
                    report.blocker("WRE4_ROUTE_NO_A11Y_CHECK", f"Phase WRE-4: Active route {rte} has no accessibility comparison record.")
        else:
            report.blocked("WRE4_STATIC_ONLY_VISUAL_A11Y", "No Runtime ENV-XXX registered; Visual & A11y Parity are BLOCKED (Static-Only Mode).")

    return {
        "visual_compared_pairs": len(matrix.get("visual_comparisons", [])),
        "visual_compared_unique_routes": len(compared_routes & active_routes),
        "visual_passed": visual_pass_count,
        "visual_failed": visual_fail_count,
        "visual_blocked": visual_blocked_count,
        "a11y_compared_pairs": len(matrix.get("a11y_comparisons", [])),
        "a11y_compared_unique_routes": len(a11y_routes & active_routes),
        "a11y_passed": a11y_pass_count,
        "a11y_failed": a11y_fail_count,
        "a11y_blocked": a11y_blocked_count,
        "ac_verified_by_target": len(ac_verified_by_target & active_acs),
        "jrn_verified_by_target": len(jrn_verified_by_target & active_jrns),
    }


def validate_web_phase_state(
    ev_dir: Path,
    phase: str,
    baseline_path: Optional[Path],
    entries_by_id: Dict[str, Dict[str, Any]],
    require_phase_state: bool,
    report: ValidationReport,
) -> Optional[Dict[str, Any]]:
    ps_path = ev_dir / "web-phase-state.json"
    if not ps_path.exists():
        if require_phase_state:
            report.blocker("MISSING_PHASE_STATE", f"web-phase-state.json is required but missing at {ps_path}.")
        return
    ps_data = load_json(ps_path, report, "web-phase-state.json")
    if ps_data is None:
        return
    validate_with_schema(ps_data, ev_dir / "web-phase-state.schema.json", "web-phase-state.json", report)

    approved = str(ps_data.get("current_approved_phase", "NONE"))
    if PHASE_ORDER.get(phase, 0) > PHASE_ORDER.get(approved, -1) + 1:
        report.blocker(
            "PHASE_SKIPPED",
            f"Attempting phase '{phase}' while web-phase-state.json current_approved_phase is '{approved}'. Approve preceding phase first.",
        )

    for rid in ps_data.get("active_scope_route_ids", []):
        if rid not in entries_by_id or entries_by_id[rid].get("entity_type") != "RTE":
            report.blocker("BROKEN_PHASE_STATE_RTE", f"web-phase-state.json active_scope_route_ids contains unknown RTE '{rid}'.")

    expected_sha = ps_data.get("approved_baseline_registry_sha256")
    if baseline_path is not None and expected_sha and baseline_path.is_file():
        actual_sha = hashlib.sha256(baseline_path.read_bytes()).hexdigest()
        if actual_sha.lower() != str(expected_sha).lower():
            report.blocker(
                "BASELINE_SHA_MISMATCH",
                f"--baseline-registry SHA-256 ({actual_sha}) does not match web-phase-state.json approved_baseline_registry_sha256 ({expected_sha}).",
            )
    return ps_data


def enforce_browser_and_static_gates(
    phase: str,
    require_browser: bool,
    require_static_proof: bool,
    ps_data: Optional[Dict[str, Any]],
    entries_by_id: Dict[str, Dict[str, Any]],
    envs_by_id: Dict[str, Dict[str, Any]],
    report: ValidationReport,
) -> None:
    """v2.2.0 Hard Gates:
    1) NO_SILENT_PASSIVE_FALLBACK: If browser_required is True (via --require-browser or web-phase-state.json),
       WRE-2+ MUST have >=1 Runtime ENV-XXX and >=1 reference Runtime SCREENSHOT EV-XXX.
    2) STATIC_PROOF_CHECK: If static_proof_required is True (via --require-static-proof or web-phase-state.json),
       WRE-1+ MUST have >=1 reference STATIC EV-XXX proving static HTML/manifest/bundle inspection occurred.
    """
    eff_browser = bool(require_browser or (isinstance(ps_data, dict) and ps_data.get("browser_required") is True))
    eff_static = bool(require_static_proof or (isinstance(ps_data, dict) and ps_data.get("static_proof_required") is True))

    ref_ev_metas = []
    for e in entries_by_id.values():
        if e.get("entity_type") == "EV" and isinstance(e.get("evidence_metadata"), dict):
            m = e["evidence_metadata"]
            if m.get("target_side") == "reference":
                ref_ev_metas.append(m)

    if eff_static and PHASE_ORDER.get(phase, 0) >= PHASE_ORDER["WRE-1"]:
        static_ref_evs = [
            m for m in ref_ev_metas
            if m.get("source_type") == "STATIC"
            and m.get("evidence_kind") in {"HTML_OR_MANIFEST", "JS_BUNDLE_OR_SOURCEMAP", "WASM_WAT", "CSS_OR_ASSET", "REA_BUNDLE"}
        ]
        if not static_ref_evs:
            report.blocker(
                "MISSING_STATIC_ANALYSIS_PROOF",
                f"Phase {phase}: --require-static-proof / static_proof_required=true requires >=1 reference STATIC EV-XXX proving static web inspection occurred.",
            )

    if eff_browser and PHASE_ORDER.get(phase, 0) >= PHASE_ORDER["WRE-2"]:
        if not envs_by_id:
            report.blocker(
                "BROWSER_REQUIRED_NO_RUNTIME_ENV",
                f"Phase {phase}: browser_required=true (--require-browser), but zero Runtime ENV-XXX are registered. Silent fallback to Passive/Static-Only Mode is FORBIDDEN.",
            )
        ref_screenshots = [
            m for m in ref_ev_metas
            if m.get("evidence_kind") == "SCREENSHOT" and m.get("source_type") == "RUNTIME"
        ]
        if not ref_screenshots:
            report.blocker(
                "BROWSER_REQUIRED_NO_REF_SCREENSHOTS",
                f"Phase {phase}: browser_required=true (--require-browser), but zero Runtime reference SCREENSHOT EV-XXX records exist.",
            )


def compute_honest_metrics(
    entries_by_id: Dict[str, Dict[str, Any]],
    ref_ints: Dict[str, List[Dict[str, Any]]],
    target_ints: Dict[str, List[Dict[str, Any]]],
    matrix: Dict[str, Any],
    parity_stats: Dict[str, Any],
) -> Dict[str, Any]:
    active_routes = {k for k, v in entries_by_id.items() if v.get("entity_type") == "RTE" and v.get("status") == "ACTIVE"}
    active_forms = {k for k, v in entries_by_id.items() if v.get("entity_type") == "FRM" and v.get("status") == "ACTIVE"}
    active_apis = {k for k, v in entries_by_id.items() if v.get("entity_type") == "API" and v.get("status") == "ACTIVE"}
    active_elms = {k for k, v in entries_by_id.items() if v.get("entity_type") == "ELM" and v.get("status") == "ACTIVE"}
    active_interactive_elms = {
        k for k, v in entries_by_id.items()
        if v.get("entity_type") == "ELM" and v.get("status") == "ACTIVE" and v.get("element_kind") == "INTERACTIVE"
    }
    active_ints = {k for k, v in entries_by_id.items() if v.get("entity_type") == "INT" and v.get("status") == "ACTIVE"}
    active_jrns = {k for k, v in entries_by_id.items() if v.get("entity_type") == "JRN" and v.get("status") == "ACTIVE"}
    active_acs = {k for k, v in entries_by_id.items() if v.get("entity_type") == "AC" and v.get("status") == "ACTIVE"}
    active_stories = {k for k, v in entries_by_id.items() if v.get("entity_type") == "STORY" and v.get("status") == "ACTIVE"}

    def pct(num: int, den: int) -> str:
        return f"{num}/{den} ({(num / den * 100.0):.1f}%)" if den > 0 else "0/0 (N/A)"

    missing_ref_count = len(active_ints - set(ref_ints.keys()))
    ref_terminal_ints = 0
    ref_verified_ints = 0
    exec_counts: Counter[str] = Counter()

    for iid in active_ints:
        recs = ref_ints.get(iid)
        if not recs:
            exec_counts["MISSING_FROM_LEDGER"] += 1
            continue
        if all(r.get("execution_status") in TERMINAL_EXECUTION_STATUSES for r in recs):
            ref_terminal_ints += 1
        if all(r.get("verification_status") == "VERIFIED_MATCH" for r in recs):
            ref_verified_ints += 1
        for r in recs:
            exec_counts[str(r.get("execution_status"))] += 1

    tgt_audited_ints = 0
    tgt_passed_ints = 0
    for iid in active_ints:
        trecs = target_ints.get(iid)
        if not trecs:
            continue
        if all(r.get("execution_status") in TERMINAL_EXECUTION_STATUSES for r in trecs):
            tgt_audited_ints += 1
        if all(r.get("verification_status") == "VERIFIED_MATCH" for r in trecs):
            tgt_passed_ints += 1

    return {
        "axis_1_discovery_exploration": {
            "in_scope_active_routes": len(active_routes),
            "in_scope_active_forms": len(active_forms),
            "in_scope_active_apis": len(active_apis),
            "in_scope_active_elements_total": len(active_elms),
            "in_scope_active_interactive_elements": len(active_interactive_elms),
            "in_scope_active_interactions_denominator": len(active_ints),
            "missing_from_reference_ledger": missing_ref_count,
            "exploration_closure_all_terminal": pct(ref_terminal_ints, len(active_ints)),
            "verification_completeness_observed_match": pct(ref_verified_ints, len(active_ints)),
            "breakdown_execution_status": dict(exec_counts),
        },
        "axis_2_and_3_documentation_implementation": {
            "in_scope_active_acs": len(active_acs),
            "in_scope_active_stories": len(active_stories),
            "total_traceability_links": len(matrix.get("links", [])),
            "verified_links": sum(1 for l in matrix.get("links", []) if l.get("validation_status") == "VERIFIED"),
            "contradiction_links": sum(1 for l in matrix.get("links", []) if l.get("relation") == "CONTRADICTS"),
        },
        "axis_4a_behavioral_parity_dimension_4": {
            "interaction_audit_coverage": pct(tgt_audited_ints, len(active_ints)),
            "interaction_pass_rate": pct(tgt_passed_ints, tgt_audited_ints),
            "journey_verified_coverage": pct(parity_stats["jrn_verified_by_target"], len(active_jrns)),
            "ac_target_verification_rate": pct(parity_stats["ac_verified_by_target"], len(active_acs)),
        },
        "axis_4b_responsive_visual_and_a11y_parity_dimension_5": {
            "visual_audit_route_coverage": pct(parity_stats["visual_compared_unique_routes"], len(active_routes)),
            "visual_comparison_pairs_total": parity_stats["visual_compared_pairs"],
            "visual_pass_rate": pct(parity_stats["visual_passed"], parity_stats["visual_compared_pairs"]),
            "visual_failed_count": parity_stats["visual_failed"],
            "visual_blocked_count": parity_stats["visual_blocked"],
            "a11y_audit_route_coverage": pct(parity_stats["a11y_compared_unique_routes"], len(active_routes)),
            "a11y_pass_rate": pct(parity_stats["a11y_passed"], parity_stats["a11y_compared_pairs"]),
            "a11y_failed_count": parity_stats["a11y_failed"],
            "a11y_blocked_count": parity_stats["a11y_blocked"],
        },
    }


def combine_verdicts(verdicts: List[str]) -> Tuple[str, int]:
    if any(v == "FAIL" for v in verdicts):
        return "FAIL", 1
    if any(v == "BLOCKED" for v in verdicts):
        return "BLOCKED", 2
    return "PASS", 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Strict Cross-File Validator for Web RE Protocol v2.1.0")
    parser.add_argument("--evidence-dir", required=True, help="Path to web-re-output/evidence directory")
    parser.add_argument("--phase", required=True, choices=["WRE-1", "WRE-2", "WRE-3", "WRE-4"], help="Current Web RE phase")
    parser.add_argument("--baseline-registry", help="Optional path to approved baseline web-id-registry.json")
    parser.add_argument("--check-files", action="store_true", help="Verify existence & SHA-256 of evidence files on disk")
    parser.add_argument("--require-phase-state", action="store_true", help="Fail if web-phase-state.json is missing")
    parser.add_argument("--require-browser", action="store_true", help="Block silent fallback to Passive/Static-Only Mode in WRE-2+ (also auto-enabled when web-phase-state.json has browser_required=true)")
    parser.add_argument("--require-static-proof", action="store_true", help="Require reference STATIC EV-XXX proof in WRE-1+ (also auto-enabled when web-phase-state.json has static_proof_required=true)")
    parser.add_argument("--with-golden-gate", action="store_true", help="Also run validate_web_golden_corpus.py and emit combined verdict")
    args = parser.parse_args()

    ev_dir = Path(args.evidence_dir)
    report = ValidationReport()

    registry = load_json(ev_dir / "web-id-registry.json", report, "web-id-registry.json")
    ledger = load_json(ev_dir / "web-exploration-ledger.json", report, "web-exploration-ledger.json")
    matrix = load_json(ev_dir / "web-traceability-matrix.json", report, "web-traceability-matrix.json")

    baseline_path = Path(args.baseline_registry) if args.baseline_registry else None
    baseline = load_json(baseline_path, report, "baseline web-id-registry.json") if baseline_path else None

    if registry is not None:
        validate_with_schema(registry, ev_dir / "web-id-registry.schema.json", "web-id-registry.json", report)
    if ledger is not None:
        validate_with_schema(ledger, ev_dir / "web-exploration-ledger.schema.json", "web-exploration-ledger.json", report)
    if matrix is not None:
        validate_with_schema(matrix, ev_dir / "web-traceability-matrix.schema.json", "web-traceability-matrix.json", report)

    metrics: Dict[str, Any] = {}
    if registry is not None and ledger is not None and matrix is not None:
        entries, tgts, envs, auths = validate_web_id_registry(registry, baseline, ev_dir, args.check_files, report)
        ref_ints, target_ints = validate_web_exploration_ledger(ledger, entries, tgts, envs, auths, args.phase, report)
        golden_ids = load_golden_case_ids(ev_dir)
        parity_stats = validate_web_phase_and_traceability(
            matrix, entries, tgts, envs, ref_ints, target_ints, golden_ids, args.phase, report
        )
        ps_data = validate_web_phase_state(ev_dir, args.phase, baseline_path, entries, args.require_phase_state, report)
        enforce_browser_and_static_gates(args.phase, args.require_browser, args.require_static_proof, ps_data, entries, envs, report)
        metrics = compute_honest_metrics(entries, ref_ints, target_ints, matrix, parity_stats)

    if report.blockers:
        re_verdict, re_exit = "FAIL", 1
    elif report.blocked_gates:
        re_verdict, re_exit = "BLOCKED", 2
    else:
        re_verdict, re_exit = "PASS", 0

    output: Dict[str, Any] = {
        "validator": "validate_web_re_artifacts",
        "validator_version": "2.2.0",
        "phase": args.phase,
        "jsonschema_library_used": HAS_JSONSCHEMA,
        "verdict": re_verdict,
        "exit_code": re_exit,
        "blocker_count": len(report.blockers),
        "blocked_gate_count": len(report.blocked_gates),
        "warning_count": len(report.warnings),
        "blockers": report.blockers,
        "blocked_gates": report.blocked_gates,
        "warnings": report.warnings,
        "metrics": metrics,
    }

    final_exit = re_exit
    if args.with_golden_gate:
        script_dir = str(Path(__file__).resolve().parent)
        if script_dir not in sys.path:
            sys.path.insert(0, script_dir)
        import validate_web_golden_corpus  # type: ignore

        gc_res = validate_web_golden_corpus.evaluate_golden_corpus(ev_dir, args.phase)
        combined_verdict, combined_exit = combine_verdicts([re_verdict, str(gc_res["verdict"])])
        output["golden_corpus_gate"] = gc_res
        output["combined_verdict"] = combined_verdict
        output["combined_exit_code"] = combined_exit
        output["verdict"] = combined_verdict
        output["exit_code"] = combined_exit
        final_exit = combined_exit

    print(json.dumps(output, indent=2, ensure_ascii=False))
    return final_exit


if __name__ == "__main__":
    sys.exit(main())
