#!/usr/bin/env python3
"""
Automated Positive & Negative Test Suite for Web RE Protocol v2.1.0 Validators.
Covers Production protection, Origin pinning, HTTP method mutation anti-bypass,
Atomic Web AUTH-XXX, Multi-viewport ledger keys, Responsive visual & A11y parity,
Golden Corpus (BR + FRM error-path coverage), and Combined Verdict precedence.

Run:
  python3 scripts/tests/test_web_validators.py -v
"""

import copy
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from typing import Any, Dict, List, Tuple

ROOT_DIR = Path(__file__).resolve().parent
SCRIPTS_DIR = ROOT_DIR if (ROOT_DIR / "validate_web_re_artifacts.py").exists() else ROOT_DIR.parent
RE_VALIDATOR = SCRIPTS_DIR / "validate_web_re_artifacts.py"
GC_VALIDATOR = SCRIPTS_DIR / "validate_web_golden_corpus.py"
SCHEMA_FILES = [
    "web-id-registry.schema.json",
    "web-exploration-ledger.schema.json",
    "web-traceability-matrix.schema.json",
    "web-phase-state.schema.json",
]


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def build_valid_wre4_fixture(base_dir: Path) -> Tuple[Path, Dict[str, Any], Dict[str, Any], Dict[str, Any], Dict[str, Any], List[Dict[str, Any]]]:
    ev_dir = base_dir / "web-re-output" / "evidence"
    ev_dir.mkdir(parents=True, exist_ok=True)
    for sf in SCHEMA_FILES:
        src = ROOT_DIR / sf
        if not src.exists():
            alt = ROOT_DIR.parent.parent / "web-re-output" / "evidence" / sf
            src = alt if alt.exists() else src
        shutil.copy(src, ev_dir / sf)

    ss_ref = ev_dir / "screenshots" / "reference" / "RTE-001"
    ss_tgt = ev_dir / "screenshots" / "target" / "RTE-001"
    a11y_dir = ev_dir / "a11y"
    ss_ref.mkdir(parents=True, exist_ok=True)
    ss_tgt.mkdir(parents=True, exist_ok=True)
    a11y_dir.mkdir(parents=True, exist_ok=True)

    ref_png = ss_ref / "STATE-001-desktop.png"
    tgt_png = ss_tgt / "STATE-001-desktop.png"
    a11y_tgt = a11y_dir / "RTE-001-target-axe.json"
    ref_png.write_bytes(b"WEB_REF_PNG_BYTES")
    tgt_png.write_bytes(b"WEB_TGT_PNG_BYTES")
    a11y_tgt.write_bytes(b'{"violations":[]}')

    ref_sha = sha256_bytes(b"WEB_REF_PNG_BYTES")
    tgt_sha = sha256_bytes(b"WEB_TGT_PNG_BYTES")
    a11y_sha = sha256_bytes(b'{"violations":[]}')
    site_sha = "c" * 64

    registry = {
        "schema_version": "2.1.0",
        "project_name": "web-fixture-portal",
        "created_at": "2026-11-20T09:00:00Z",
        "updated_at": "2026-11-20T10:00:00Z",
        "targets": [
            {
                "target_id": "SITE-001", "target_side": "reference",
                "base_url": "https://staging.example.com",
                "allowed_origins": ["https://staging.example.com", "https://api-staging.example.com"],
                "environment_classification": "STAGING",
                "detected_stack": "Angular SPA",
                "snapshot_sha256": site_sha,
                "registered_at": "2026-11-20T09:00:00Z"
            },
            {
                "target_id": "SITE-002", "target_side": "target",
                "base_url": "http://localhost:4200",
                "allowed_origins": ["http://localhost:4200"],
                "environment_classification": "LOCAL_DEV",
                "detected_stack": "Angular Target",
                "snapshot_sha256": site_sha,
                "registered_at": "2026-11-20T09:30:00Z"
            }
        ],
        "environments": [
            {
                "environment_id": "ENV-001", "browser": "chromium", "browser_version": "131.0",
                "viewport_class": "desktop", "viewport": "1440x900", "device_scale_factor": 1.0,
                "locale": "fa-IR", "rtl": True, "color_scheme": "light", "auth_role": "anonymous",
                "visual_diff_tool": "pixelmatch@5.3.0", "a11y_tool": "axe-core@4.10.0",
                "registered_at": "2026-11-20T09:00:00Z"
            },
            {
                "environment_id": "ENV-002", "browser": "chromium", "browser_version": "131.0",
                "viewport_class": "mobile", "viewport": "390x844", "device_scale_factor": 2.0,
                "locale": "fa-IR", "rtl": True, "color_scheme": "dark", "auth_role": "anonymous",
                "visual_diff_tool": "pixelmatch@5.3.0", "a11y_tool": "axe-core@4.10.0",
                "registered_at": "2026-11-20T09:00:00Z"
            }
        ],
        "authorizations": [
            {
                "auth_id": "AUTH-001",
                "scope_summary": "Submit synthetic form on Staging in WRE-2",
                "operations": [
                    {
                        "action": "SUBMIT_FORM",
                        "target_scope": "STAGING_BACKEND",
                        "mutation_class": "PERSISTENT_MUTATION",
                        "risk_level": "MEDIUM",
                        "data_type": "SYNTHETIC_ONLY",
                        "account_type": "ANONYMOUS",
                        "allowed_origins": ["https://staging.example.com"],
                        "allowed_http_methods": ["POST"],
                        "backend_isolation_mode": "STAGING_ISOLATED",
                        "allowed_target_ids": ["SITE-001"],
                        "allowed_environment_ids": ["ENV-001", "ENV-002"]
                    },
                    {
                        "action": "CLICK",
                        "target_scope": "BROWSER_STORAGE_LOCAL",
                        "mutation_class": "PERSISTENT_MUTATION",
                        "risk_level": "MEDIUM",
                        "data_type": "NONE",
                        "account_type": "ANONYMOUS",
                        "allowed_origins": ["https://staging.example.com"],
                        "allowed_http_methods": ["NONE"],
                        "backend_isolation_mode": "READ_ONLY_REMOTE",
                        "allowed_target_ids": ["SITE-001"],
                        "allowed_environment_ids": ["ENV-001", "ENV-002"]
                    }
                ],
                "max_operations": 3,
                "cleanup_plan": "Delete synthetic staging rows",
                "valid_phases": ["WRE-2"],
                "status": "APPROVED",
                "expires_at": "2026-11-20T12:00:00Z",
                "updated_at": "2026-11-20T09:00:00Z"
            },
            {
                "auth_id": "AUTH-002",
                "scope_summary": "Replay synthetic form on Local Target in WRE-4",
                "operations": [
                    {
                        "action": "SUBMIT_FORM",
                        "target_scope": "LOCAL_TARGET_SERVER",
                        "mutation_class": "PERSISTENT_MUTATION",
                        "risk_level": "MEDIUM",
                        "data_type": "SYNTHETIC_ONLY",
                        "account_type": "ANONYMOUS",
                        "allowed_origins": ["http://localhost:4200"],
                        "allowed_http_methods": ["POST"],
                        "backend_isolation_mode": "LOCAL_ONLY",
                        "allowed_target_ids": ["SITE-002"],
                        "allowed_environment_ids": ["ENV-001"]
                    }
                ],
                "max_operations": 3,
                "cleanup_plan": "Reset local target DB",
                "valid_phases": ["WRE-4"],
                "status": "APPROVED",
                "expires_at": "2026-11-20T12:00:00Z",
                "updated_at": "2026-11-20T09:30:00Z"
            }
        ],
        "verification_policy": {
            "approved_wildcards": [
                {
                    "token": "{{REQUEST_TRACE}}",
                    "allowed_field_patterns": ["*trace*"],
                    "approval_status": "APPROVED",
                    "decision_ref": "DEC-001"
                }
            ],
            "approved_tolerances": [
                {
                    "rule_id": "BR-001",
                    "rel": 1e-6,
                    "abs": 1e-9,
                    "is_financial_or_integer": False,
                    "approval_status": "APPROVED",
                    "decision_ref": "DEC-002"
                }
            ],
            "error_path_exemptions": []
        },
        "entries": [
            {"id": "RTE-001", "entity_type": "RTE", "title": "Agenda Create Page", "route_pattern": "/agenda/new", "status": "ACTIVE", "registered_in_phase": "WRE-1", "registered_at": "2026-11-20T09:01:00Z"},
            {"id": "STATE-001", "entity_type": "STATE", "title": "Default Form State", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001"},
            {"id": "FRM-001", "entity_type": "FRM", "title": "Agenda Submission Form", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001"},
            {"id": "API-001", "entity_type": "API", "title": "POST /api/v1/agendas", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001"},
            {"id": "ELM-001", "entity_type": "ELM", "title": "Submit Button", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001", "element_kind": "INTERACTIVE"},
            {"id": "INT-001", "entity_type": "INT", "title": "Submit synthetic agenda form", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001"},
            {"id": "BR-001", "entity_type": "BR", "title": "Conditional entity type fields & ratio", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:02:00Z", "host_route_id": "RTE-001"},
            {"id": "JRN-001", "entity_type": "JRN", "title": "Create Agenda Flow", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:03:00Z"},
            {"id": "AC-001", "entity_type": "AC", "title": "Agenda submits with conditional validation", "status": "ACTIVE", "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:03:00Z"},
            {"id": "STORY-001", "entity_type": "STORY", "title": "Story Create Agenda", "status": "ACTIVE", "registered_in_phase": "WRE-3", "registered_at": "2026-11-20T09:10:00Z", "external_story_key": "BMAD-W101"},
            {
                "id": "EV-001", "entity_type": "EV", "title": "Ref Desktop Screenshot", "status": "ACTIVE",
                "registered_in_phase": "WRE-2", "registered_at": "2026-11-20T09:05:00Z",
                "evidence_metadata": {
                    "target_id": "SITE-001", "target_side": "reference", "source_type": "RUNTIME",
                    "evidence_kind": "SCREENSHOT", "environment_id": "ENV-001", "provenance": "OBSERVED",
                    "pointer_or_path": "web-re-output/evidence/screenshots/reference/RTE-001/STATE-001-desktop.png",
                    "artifact_sha256": ref_sha, "rea_evidence_id": "rw1", "tool_name": "playwright",
                    "tool_version": "1.50.0", "sanitized_tool_inputs": {}, "redaction_status": "CLEAN",
                    "captured_at": "2026-11-20T09:05:00Z"
                }
            },
            {
                "id": "EV-002", "entity_type": "EV", "title": "Target Desktop Screenshot", "status": "ACTIVE",
                "registered_in_phase": "WRE-4", "registered_at": "2026-11-20T09:40:00Z",
                "evidence_metadata": {
                    "target_id": "SITE-002", "target_side": "target", "source_type": "RUNTIME",
                    "evidence_kind": "SCREENSHOT", "environment_id": "ENV-001", "provenance": "OBSERVED",
                    "pointer_or_path": "web-re-output/evidence/screenshots/target/RTE-001/STATE-001-desktop.png",
                    "artifact_sha256": tgt_sha, "rea_evidence_id": None, "tool_name": "playwright",
                    "tool_version": "1.50.0", "sanitized_tool_inputs": {}, "redaction_status": "CLEAN",
                    "captured_at": "2026-11-20T09:40:00Z"
                }
            },
            {
                "id": "EV-003", "entity_type": "EV", "title": "Target axe-core report", "status": "ACTIVE",
                "registered_in_phase": "WRE-4", "registered_at": "2026-11-20T09:42:00Z",
                "evidence_metadata": {
                    "target_id": "SITE-002", "target_side": "target", "source_type": "RUNTIME",
                    "evidence_kind": "A11Y_AXE_REPORT", "environment_id": "ENV-001", "provenance": "OBSERVED",
                    "pointer_or_path": "web-re-output/evidence/a11y/RTE-001-target-axe.json",
                    "artifact_sha256": a11y_sha, "rea_evidence_id": None, "tool_name": "axe-core",
                    "tool_version": "4.10.0", "sanitized_tool_inputs": {}, "redaction_status": "CLEAN",
                    "captured_at": "2026-11-20T09:42:00Z"
                }
            }
        ]
    }

    def make_rec(rec_id: str, side: str, rec_phase: str, site_id: str, origin: str, tscope: str, bcontact: str, env_id: str, ev_id: str, auth_id: str, ts: str) -> Dict[str, Any]:
        return {
            "record_id": rec_id, "interaction_id": "INT-001", "target_side": side,
            "recorded_in_phase": rec_phase, "source_entity_id": "FRM-001",
            "host_route_id": "RTE-001", "state_id": "STATE-001", "element_id": "ELM-001",
            "trigger_type": "ELEMENT_ACTION", "action": "SUBMIT_FORM", "action_parameters": {},
            "target_origin": origin, "http_method_triggered": "POST",
            "target_scope": tscope, "data_type_used": "SYNTHETIC_ONLY",
            "account_type_used": "ANONYMOUS", "backend_contact": bcontact,
            "discovery_source": "HYBRID", "mutation_class": "PERSISTENT_MUTATION",
            "risk_level": "MEDIUM", "auth_id": auth_id, "preconditions": [],
            "target_id": site_id, "environment_id": env_id, "timestamp": ts,
            "execution_status": "EXECUTED", "observation_status": "OBSERVED",
            "application_outcome": "SUCCESS", "verification_status": "VERIFIED_MATCH",
            "expected_outcome": "HTTP 201 Created", "observed_result": "201",
            "expected_transitions": [{"target_entity_id": "RTE-001", "target_state_id": "STATE-001", "effect_summary": "Toast displayed"}],
            "observed_transitions": [{"target_entity_id": "RTE-001", "target_state_id": "STATE-001", "effect_summary": "Toast displayed", "evidence_ref": ev_id}],
            "assertions": [{"assertion_id": "A1", "description": "API returned 201", "passed": True, "evidence_ref": ev_id}],
            "destination_id": "RTE-001", "destination_state_id": "STATE-001",
            "evidence_refs": [ev_id], "failure_reason": None, "unknown_reason": None,
            "retry_count": 0, "attempt_history": []
        }

    ledger = {
        "schema_version": "2.1.0",
        "updated_at": "2026-11-20T10:00:00Z",
        "records": [
            make_rec("REC-001", "reference", "WRE-2", "SITE-001", "https://staging.example.com", "STAGING_BACKEND", "STAGING_ISOLATED", "ENV-001", "EV-001", "AUTH-001", "2026-11-20T09:05:00Z"),
            make_rec("REC-002", "target", "WRE-4", "SITE-002", "http://localhost:4200", "LOCAL_TARGET_SERVER", "LOCAL_ONLY", "ENV-001", "EV-002", "AUTH-002", "2026-11-20T09:45:00Z"),
        ]
    }

    matrix = {
        "schema_version": "2.1.0",
        "current_phase": "WRE-4",
        "updated_at": "2026-11-20T10:00:00Z",
        "visual_thresholds": {
            "status": "APPROVED", "pixel_diff_max_pct": 2.0, "ssim_min": 0.95,
            "overlay_max_shift_px": 2.0, "visual_diff_tool": "pixelmatch@5.3.0",
            "mask_regions_policy": "Mask dynamic timestamps and live badges"
        },
        "visual_comparisons": [
            {
                "comparison_id": "VCMP-001", "route_id": "RTE-001", "state_id": "STATE-001",
                "reference_ev_id": "EV-001", "target_ev_id": "EV-002", "diff_ev_id": None,
                "environment_id": "ENV-001", "pixel_diff_pct": 0.3, "ssim_score": 0.992,
                "overlay_max_shift_px": 0.5, "structural_status": "PASS", "overall_status": "PASS",
                "mask_regions_used": ["header_clock"], "compared_at": "2026-11-20T09:50:00Z"
            }
        ],
        "a11y_comparisons": [
            {
                "a11y_id": "A11Y-001", "route_id": "RTE-001", "environment_id": "ENV-001",
                "reference_ev_id": None, "target_ev_id": "EV-003",
                "critical_violations": 0, "serious_violations": 0, "new_regressions_vs_reference": 0,
                "overall_status": "PASS", "compared_at": "2026-11-20T09:51:00Z"
            }
        ],
        "links": [
            {"link_id": "LNK-001", "from_id": "EV-001", "from_type": "EV", "relation": "SUPPORTS", "to_id": "AC-001", "to_type": "AC", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:10:00Z"},
            {"link_id": "LNK-002", "from_id": "STORY-001", "from_type": "STORY", "relation": "IMPLEMENTS", "to_id": "AC-001", "to_type": "AC", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:10:00Z"},
            {"link_id": "LNK-003", "from_id": "src/app/agenda/agenda-form.component.ts", "from_type": "TARGET_CODE", "relation": "IMPLEMENTS", "to_id": "STORY-001", "to_type": "STORY", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:35:00Z"},
            {"link_id": "LNK-004", "from_id": "e2e/agenda-form.spec.ts", "from_type": "TARGET_TEST", "relation": "VERIFIES", "to_id": "AC-001", "to_type": "AC", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:45:00Z"},
            {"link_id": "LNK-005", "from_id": "EV-002", "from_type": "EV", "relation": "SUPPORTS", "to_id": "e2e/agenda-form.spec.ts", "to_type": "TARGET_TEST", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:45:00Z"},
            {"link_id": "LNK-006", "from_id": "e2e/agenda-form.spec.ts", "from_type": "TARGET_TEST", "relation": "VERIFIES", "to_id": "JRN-001", "to_type": "JRN", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:45:00Z"},
            {"link_id": "LNK-007", "from_id": "GC-0001", "from_type": "GC", "relation": "VERIFIES", "to_id": "BR-001", "to_type": "BR", "validation_status": "VERIFIED", "updated_at": "2026-11-20T09:45:00Z"}
        ]
    }

    phase_state = {
        "schema_version": "2.1.0",
        "current_approved_phase": "WRE-3",
        "current_in_progress_phase": "WRE-4",
        "last_user_approval_at": "2026-11-20T09:20:00Z",
        "active_scope_route_ids": ["RTE-001"],
        "provisional_snapshot_path": None,
        "approved_baseline_registry_path": None,
        "approved_baseline_registry_sha256": None,
        "last_validation": None,
        "independent_audit_status": "IN_PROGRESS",
        "updated_at": "2026-11-20T10:00:00Z"
    }

    golden_cases = [
        {
            "case_id": "GC-0001", "route_id": "RTE-001", "rule_or_interaction_ref": "BR-001",
            "trap_category": "FORM_CONDITIONAL_BRANCH", "provenance": "OBSERVED",
            "evidence_ref": "EV-001", "environment_id": "ENV-001", "pre_state_id": "STATE-001",
            "input": {"entity_type": "organization", "title": "دستور\u200cکار ۱۲۳"},
            "expected_output": {"visible_fields": ["company_name", "reg_no"], "ratio": 0.5, "created_at": "{{ISO_TIMESTAMP}}", "req_trace": "{{REQUEST_TRACE}}"},
            "expected_error": None,
            "numeric_tolerance": {"rel": 1e-6, "abs": 1e-9}
        },
        {
            "case_id": "GC-0002", "route_id": "RTE-001", "rule_or_interaction_ref": "BR-001",
            "trap_category": "ERROR_EXCEPTION_PARITY", "provenance": "OBSERVED",
            "evidence_ref": "EV-001", "environment_id": "ENV-001", "pre_state_id": "STATE-001",
            "input": {"entity_type": "organization", "reg_no": ""},
            "expected_output": None,
            "expected_error": {"error_key": "err_reg_no_required"},
            "numeric_tolerance": None
        },
        {
            "case_id": "GC-0003", "route_id": "RTE-001", "rule_or_interaction_ref": "FRM-001",
            "trap_category": "HAPPY_PATH", "provenance": "OBSERVED",
            "evidence_ref": "EV-001", "environment_id": "ENV-001", "pre_state_id": "STATE-001",
            "input": {"title": "Synthetic Agenda"},
            "expected_output": {"http_status": 201},
            "expected_error": None,
            "numeric_tolerance": None
        },
        {
            "case_id": "GC-0004", "route_id": "RTE-001", "rule_or_interaction_ref": "FRM-001",
            "trap_category": "HTTP_ERROR_OFFLINE_PARITY", "provenance": "OBSERVED",
            "evidence_ref": "EV-001", "environment_id": "ENV-001", "pre_state_id": "STATE-001",
            "input": {"title": "Duplicate"},
            "expected_output": None,
            "expected_error": {"http_status": 409, "error_key": "err_duplicate_agenda"},
            "numeric_tolerance": None
        }
    ]
    return ev_dir, registry, ledger, matrix, phase_state, golden_cases


def write_fixture(ev_dir: Path, reg: Any, led: Any, mat: Any, ps: Any, gcs: List[Any]) -> None:
    (ev_dir / "web-id-registry.json").write_text(json.dumps(reg, indent=2), encoding="utf-8")
    (ev_dir / "web-exploration-ledger.json").write_text(json.dumps(led, indent=2), encoding="utf-8")
    (ev_dir / "web-traceability-matrix.json").write_text(json.dumps(mat, indent=2), encoding="utf-8")
    if ps is not None:
        (ev_dir / "web-phase-state.json").write_text(json.dumps(ps, indent=2), encoding="utf-8")
    lines = "\n".join(json.dumps(c, ensure_ascii=False) for c in gcs)
    (ev_dir / "golden-cases.jsonl").write_text(lines + ("\n" if lines else ""), encoding="utf-8")


def run_re(ev_dir: Path, phase: str, extra: List[str] = None) -> Tuple[int, Dict[str, Any]]:
    cmd = [sys.executable, str(RE_VALIDATOR), "--evidence-dir", str(ev_dir), "--phase", phase] + (extra or [])
    res = subprocess.run(cmd, capture_output=True, text=True)
    return res.returncode, json.loads(res.stdout)


def run_gc(ev_dir: Path, phase: str) -> Tuple[int, Dict[str, Any]]:
    cmd = [sys.executable, str(GC_VALIDATOR), "--evidence-dir", str(ev_dir), "--phase", phase]
    res = subprocess.run(cmd, capture_output=True, text=True)
    return res.returncode, json.loads(res.stdout)


class TestWebValidatorsV210(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.base = Path(self._tmp.name)
        self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs = build_valid_wre4_fixture(self.base)
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def test_01_full_valid_wre4_combined_pass(self) -> None:
        rc, out = run_re(self.ev_dir, "WRE-4", ["--check-files", "--require-phase-state", "--with-golden-gate"])
        self.assertEqual(rc, 0, msg=out)
        self.assertEqual(out["combined_verdict"], "PASS")
        self.assertEqual(out["metrics"]["axis_4b_responsive_visual_and_a11y_parity_dimension_5"]["visual_audit_route_coverage"], "1/1 (100.0%)")

    def test_02_p0_production_http_mutation_hard_blocked(self) -> None:
        # Mark SITE-001 as PRODUCTION -> attempting POST MUST fail even with AUTH-001!
        self.reg["targets"][0]["environment_classification"] = "PRODUCTION"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("PRODUCTION_HTTP_MUTATION_FORBIDDEN", "\n".join(out["blockers"]))

    def test_03_p0_off_origin_crawl_blocked(self) -> None:
        self.led["records"][0]["target_origin"] = "https://evil-third-party.com"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("OFF_ORIGIN_VIOLATION", "\n".join(out["blockers"]))

    def test_04_p0_auth_bypass_via_fake_read_only_on_post_blocked(self) -> None:
        self.led["records"][0]["mutation_class"] = "READ_ONLY"
        self.led["records"][0]["risk_level"] = "LOW"
        self.led["records"][0]["auth_id"] = None
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        joined = "\n".join(out["blockers"])
        self.assertIn("MUTATION_CLASS_UNDERREPORTED", joined)
        self.assertIn("RISK_UNDERREPORTED", joined)
        self.assertIn("MISSING_AUTH", joined)

    def test_05_p0_atomic_auth_blocks_cartesian_product(self) -> None:
        # AUTH-001 allows (SUBMIT_FORM, STAGING_BACKEND, POST) and (CLICK, BROWSER_STORAGE_LOCAL, NONE),
        # NOT (SUBMIT_FORM, BROWSER_STORAGE_LOCAL, POST)
        self.led["records"][0]["target_scope"] = "BROWSER_STORAGE_LOCAL"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("AUTH_ATOMIC_OPERATION_MISMATCH", "\n".join(out["blockers"]))

    def test_06_p0_quota_counts_retries_and_tool_errors(self) -> None:
        self.led["records"][0]["retry_count"] = 4
        self.led["records"][0]["attempt_history"] = [
            {
                "attempt_no": i, "timestamp": "2026-11-20T09:04:00Z",
                "execution_status": "TOOL_ERROR" if i < 4 else "EXECUTED",
                "observation_status": "NOT_OBSERVED" if i < 4 else "OBSERVED",
                "application_outcome": "UNKNOWN" if i < 4 else "SUCCESS",
                "failure_reason": "timeout" if i < 4 else None,
                "evidence_refs": ["EV-001"]
            }
            for i in range(1, 5)
        ]
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("AUTH_QUOTA_EXCEEDED", "\n".join(out["blockers"]))

    def test_07_p0_multi_viewport_same_interaction_allowed(self) -> None:
        # Same INT-001 tested on Desktop ENV-001 AND Mobile ENV-002 must pass
        rec_mobile = copy.deepcopy(self.led["records"][0])
        rec_mobile["record_id"] = "REC-003"
        rec_mobile["environment_id"] = "ENV-002"
        self.led["records"].append(rec_mobile)
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 0, msg=out)

    def test_08_p0_check_files_blocks_missing_a11y_or_screenshot(self) -> None:
        (self.ev_dir / "a11y" / "RTE-001-target-axe.json").unlink()
        rc, out = run_re(self.ev_dir, "WRE-4", ["--check-files"])
        self.assertEqual(rc, 1)
        self.assertIn("MISSING_EVIDENCE_FILE", "\n".join(out["blockers"]))

    def test_09_p0_pending_reference_record_blocked_in_wre3(self) -> None:
        self.mat["current_phase"] = "WRE-3"
        self.ps["current_approved_phase"] = "WRE-2"
        self.led["records"] = [copy.deepcopy(self.led["records"][0])]
        self.led["records"][0]["execution_status"] = "PENDING"
        self.led["records"][0]["observation_status"] = "NOT_OBSERVED"
        self.led["records"][0]["application_outcome"] = "NOT_APPLICABLE"
        self.led["records"][0]["verification_status"] = "UNVERIFIED"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-3")
        self.assertEqual(rc, 1)
        self.assertIn("UNRESOLVED_PENDING_INT", "\n".join(out["blockers"]))

    def test_10_p0_failed_assertion_with_verified_match_blocked(self) -> None:
        self.led["records"][1]["assertions"][0]["passed"] = False
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("VERIFIED_WITH_FAILED_ASSERTION", "\n".join(out["blockers"]))

    def test_11_p0_retroactive_auth_loosening_blocked(self) -> None:
        baseline = self.base / "baseline-web-reg.json"
        baseline.write_text(json.dumps(self.reg, indent=2), encoding="utf-8")
        self.reg["authorizations"][0]["max_operations"] = 99
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--baseline-registry", str(baseline)])
        self.assertEqual(rc, 1)
        self.assertIn("AUTH_RETROACTIVE_LOOSENING", "\n".join(out["blockers"]))

    def test_12_p1_responsive_multi_viewport_visual_coverage_caps_at_100(self) -> None:
        vc_mobile = copy.deepcopy(self.mat["visual_comparisons"][0])
        vc_mobile["comparison_id"] = "VCMP-002"
        vc_mobile["environment_id"] = "ENV-002"
        self.mat["visual_comparisons"].append(vc_mobile)
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 0, msg=out)
        vstats = out["metrics"]["axis_4b_responsive_visual_and_a11y_parity_dimension_5"]
        self.assertEqual(vstats["visual_audit_route_coverage"], "1/1 (100.0%)")
        self.assertEqual(vstats["visual_comparison_pairs_total"], 2)

    def test_13_p1_a11y_false_pass_blocked(self) -> None:
        self.mat["a11y_comparisons"][0]["critical_violations"] = 1
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("A11Y_FALSE_PASS", "\n".join(out["blockers"]))

    def test_14_p1_contradiction_revokes_ledger_verified_match(self) -> None:
        self.mat["links"].append({
            "link_id": "LNK-099", "from_id": "EV-002", "from_type": "EV",
            "relation": "CONTRADICTS", "to_id": "INT-001", "to_type": "INT",
            "validation_status": "UNVERIFIED", "updated_at": "2026-11-20T09:55:00Z"
        })
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("UNREVOKED_LEDGER_CONTRADICTION", "\n".join(out["blockers"]))

    def test_15_p1_wre4_requires_target_code_link(self) -> None:
        self.mat["links"] = [l for l in self.mat["links"] if l["from_type"] != "TARGET_CODE"]
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4")
        self.assertEqual(rc, 1)
        self.assertIn("WRE4_STORY_NO_TARGET_CODE", "\n".join(out["blockers"]))

    def test_16_p1_phase_state_blocks_phase_skipping(self) -> None:
        self.ps["current_approved_phase"] = "WRE-1"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--require-phase-state"])
        self.assertEqual(rc, 1)
        self.assertIn("PHASE_SKIPPED", "\n".join(out["blockers"]))

    def test_17_gc_empty_file_fails_in_wre2_plus(self) -> None:
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, [])
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        self.assertIn("EMPTY_GOLDEN_CORPUS", "\n".join(out["blockers"]))

    def test_18_gc_human_curated_cannot_replace_reference_oracle(self) -> None:
        for c in self.gcs:
            c["provenance"] = "HUMAN_CURATED_REGRESSION"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        self.assertIn("OBLIGATION_MISSING_REFERENCE_GOLDEN_CASE", "\n".join(out["blockers"]))

    def test_19_gc_frm_missing_error_path_and_abusable_flag_blocked(self) -> None:
        # Remove GC-0004 (FRM-001 error path) and try to bypass via per-record flag
        trimmed = [copy.deepcopy(c) for c in self.gcs if c["case_id"] != "GC-0004"]
        trimmed[2]["error_path_not_applicable"] = True
        trimmed[2]["error_path_na_reason"] = "skip"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, trimmed)
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        joined = "\n".join(out["blockers"])
        self.assertIn("ABUSEABLE_EXEMPTION_FORBIDDEN", joined)
        self.assertIn("OBLIGATION_MISSING_ERROR_PATH", joined)

    def test_20_gc_wildcard_on_http_status_or_business_field_blocked(self) -> None:
        self.gcs[2]["expected_output"]["http_status"] = "{{EPHEMERAL_TOKEN}}"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        self.assertIn("WILDCARD_ON_BUSINESS_FIELD", "\n".join(out["blockers"]))

    def test_21_gc_unapproved_wildcard_blocked(self) -> None:
        self.gcs[0]["expected_output"]["custom_trace"] = "{{MAGIC_TOKEN}}"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        self.assertIn("UNAPPROVED_WILDCARD", "\n".join(out["blockers"]))

    def test_22_gc_loosened_tolerance_blocked(self) -> None:
        self.gcs[0]["numeric_tolerance"] = {"rel": 1e-2, "abs": 1e-9}
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_gc(self.ev_dir, "WRE-2")
        self.assertEqual(rc, 1)
        self.assertIn("TOLERANCE_LOOSENED", "\n".join(out["blockers"]))

    def test_23_combined_verdict_blocked_not_overridden_by_gc_pass(self) -> None:
        self.mat["visual_comparisons"][0]["overall_status"] = "BLOCKED"
        self.mat["visual_comparisons"][0]["structural_status"] = "BLOCKED"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--with-golden-gate"])
        self.assertEqual(rc, 2)
        self.assertEqual(out["combined_verdict"], "BLOCKED")
        self.assertEqual(out["golden_corpus_gate"]["verdict"], "PASS")

    def test_24_combined_verdict_gc_fail_overrides_re_blocked(self) -> None:
        self.mat["visual_comparisons"][0]["overall_status"] = "BLOCKED"
        self.mat["visual_comparisons"][0]["structural_status"] = "BLOCKED"
        self.gcs[0]["expected_output"]["amount"] = "{{ISO_TIMESTAMP}}"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--with-golden-gate"])
        self.assertEqual(rc, 1)
        self.assertEqual(out["combined_verdict"], "FAIL")



    def test_25_v220_browser_required_blocks_silent_passive_fallback(self) -> None:
        self.reg["environments"] = []
        self.ps["browser_required"] = True
        for ev in self.reg["entries"]:
            if ev.get("entity_type") == "EV" and isinstance(ev.get("evidence_metadata"), dict):
                ev["evidence_metadata"]["source_type"] = "STATIC"
                ev["evidence_metadata"]["evidence_kind"] = "HTML_OR_MANIFEST"
                ev["evidence_metadata"]["environment_id"] = None
        for r in self.led["records"]:
            r["environment_id"] = None
        self.mat["visual_comparisons"] = []
        self.mat["a11y_comparisons"] = []
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--require-phase-state", "--with-golden-gate"])
        self.assertEqual(rc, 1, msg=out)
        joined = "\n".join(out["blockers"])
        self.assertIn("BROWSER_REQUIRED_NO_RUNTIME_ENV", joined)
        self.assertIn("BROWSER_REQUIRED_NO_REF_SCREENSHOTS", joined)

    def test_26_v220_static_proof_gate_blocks_missing_static_ev(self) -> None:
        self.ps["static_proof_required"] = True
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--require-phase-state", "--with-golden-gate"])
        self.assertEqual(rc, 1, msg=out)
        self.assertIn("MISSING_STATIC_ANALYSIS_PROOF", "\n".join(out["blockers"]))

    def test_27_v220_phase_state_accepts_awaiting_wre4_audit(self) -> None:
        self.ps["schema_version"] = "2.2.0"
        self.ps["current_in_progress_phase"] = "AWAITING_WRE4_AUDIT"
        self.ps["active_story_id"] = "STORY-001"
        write_fixture(self.ev_dir, self.reg, self.led, self.mat, self.ps, self.gcs)
        rc, out = run_re(self.ev_dir, "WRE-4", ["--check-files", "--require-phase-state", "--with-golden-gate"])
        self.assertEqual(rc, 0, msg=out)

    def test_28_v220_web_l10n_integrity_catches_physical_css_and_hardcoded_persian(self) -> None:
        proj = self.base / "web_proj"
        (proj / "src" / "i18n").mkdir(parents=True, exist_ok=True)
        (proj / "src" / "i18n" / "fa.json").write_text(json.dumps({"greet": "سلام {{name}}"}), encoding="utf-8")
        (proj / "src" / "i18n" / "en.json").write_text(json.dumps({"greet": "Hello {{user}}"}), encoding="utf-8")
        (proj / "src" / "page.tsx").write_text(
            '<div className="ml-4 tracking-wide">سلام دنیا</div>\nconst d = new Date().toLocaleDateString();\n',
            encoding="utf-8",
        )
        l10n_script = RE_VALIDATOR.parent / "check_web_l10n_integrity.py"
        res = subprocess.run(
            [sys.executable, str(l10n_script), "--project-root", str(proj), "--require-bilingual"],
            capture_output=True, text=True, check=False,
        )
        self.assertEqual(res.returncode, 1, msg=res.stdout + res.stderr)
        data = json.loads(res.stdout)
        codes = {b["code"] for b in data["blockers"]}
        self.assertIn("I18N_PLACEHOLDER_MISMATCH", codes)
        self.assertIn("PHYSICAL_TAILWIND_OR_CSS", codes)
        self.assertIn("NONZERO_PERSIAN_LETTER_SPACING", codes)
        self.assertIn("RAW_LOCALE_DATE_FORMAT", codes)
        self.assertIn("HARDCODED_PERSIAN_UI_TEXT", codes)

    def test_29_v220_web_preflight_probe_blocks_missing_browser_when_required(self) -> None:
        probe_script = RE_VALIDATOR.parent / "web_preflight_probe.py"
        empty_proj = self.base / "empty_web"
        empty_proj.mkdir(parents=True, exist_ok=True)
        res = subprocess.run(
            [sys.executable, str(probe_script), "--project-root", str(empty_proj), "--require-browser"],
            capture_output=True, text=True, check=False,
        )
        self.assertEqual(res.returncode, 1, msg=res.stdout + res.stderr)
        data = json.loads(res.stdout)
        self.assertEqual(data["verdict"], "FAIL")
        self.assertEqual(data["recommended_web_re_mode"], "BLOCKED_BROWSER_REQUIRED")


if __name__ == "__main__":
    unittest.main()
