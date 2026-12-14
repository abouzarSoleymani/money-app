#!/usr/bin/env python3
"""
Bilingual & Persian/RTL Integrity Gate for Flutter Projects (v2.2.0).
Executed during Stage 5 and Stage 7 to mechanically catch:
  1. Missing or mismatched ARB keys/placeholders across locales (e.g. app_fa.arb vs app_en.arb).
  2. Empty strings across locales.
  3. Forbidden physical left/right layout APIs in lib/ (EdgeInsets.only(left/right),
     Alignment.centerLeft/Right, TextAlign.left/right, Positioned(left/right)) unless
     explicitly annotated with `// physical-layout-justified:`.
  4. Raw `showDatePicker(` calls bypassing AppCalendarAdapter (causes Gregorian calendar in Persian).
  5. Hardcoded Persian/Arabic strings inside UI widgets (`Text('...')`) outside l10n/test files.
  6. Non-zero `letterSpacing` on Persian text styles (breaks cursive letter joining).

Exit codes: 0 = PASS, 1 = FAIL
"""

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Set

PLACEHOLDER_RE = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)\}")

FORBIDDEN_PATTERNS = [
    (
        "PHYSICAL_LAYOUT_API",
        re.compile(r"\b(?:EdgeInsets\.only\([^)]*\b(?:left|right)\s*:|Alignment\.(?:center|top|bottom)(?:Left|Right)\b|TextAlign\.(?:left|right)\b|Positioned\([^)]*\b(?:left|right)\s*:)"),
        "Use direction-aware APIs (EdgeInsetsDirectional, AlignmentDirectional, TextAlign.start/end, PositionedDirectional) or add '// physical-layout-justified: <reason>'.",
    ),
    (
        "RAW_DATE_PICKER",
        re.compile(r"\bshowDatePicker\s*\("),
        "Bypassing AppCalendarAdapter causes Gregorian DatePicker in Persian (fa_IR). Route through AppCalendarAdapter.",
    ),
    (
        "NONZERO_PERSIAN_LETTER_SPACING",
        re.compile(r"letterSpacing\s*:\s*(?!0(?:\.0+)?\b|null\b)[0-9.-]+"),
        "Non-zero letterSpacing breaks Persian cursive letter joining. Keep letterSpacing: 0/null for Persian styles or annotate '// latin-only-style:'.",
    ),
]

HARDCODED_PERSIAN_UI_RE = re.compile(r"""(?:Text|Tooltip|labelText|hintText|title|subtitle)\s*[:(]\s*['"]([^'"]*[\u0600-\u06FF][^'"]*)['"]""")


def check_arbs(l10n_dir: Path, blockers: List[Dict[str, Any]], warnings: List[Dict[str, Any]]) -> Dict[str, Any]:
    arb_files = sorted(l10n_dir.glob("*.arb")) if l10n_dir.is_dir() else []
    if len(arb_files) < 2:
        warnings.append({"code": "FEWER_THAN_TWO_ARBS", "path": str(l10n_dir), "message": f"Found {len(arb_files)} ARB file(s) in {l10n_dir}; bilingual parity requires >=2 locales (e.g., app_fa.arb & app_en.arb)."})
        return {"arb_files": [p.name for p in arb_files], "total_keys": 0}

    loaded: Dict[str, Dict[str, Any]] = {}
    all_keys: Set[str] = set()
    for p in arb_files:
        try:
            data = json.loads(p.read_text(encoding="utf-8"))
        except Exception as exc:  # noqa: BLE001
            blockers.append({"code": "INVALID_ARB_JSON", "file": str(p), "message": str(exc)})
            continue
        msg_keys = {k: v for k, v in data.items() if not k.startswith("@") and isinstance(v, str)}
        loaded[p.name] = msg_keys
        all_keys.update(msg_keys.keys())

    for fname, keys_map in loaded.items():
        for k in sorted(all_keys):
            if k not in keys_map:
                blockers.append({"code": "MISSING_ARB_KEY", "file": fname, "key": k, "message": f"Key '{k}' is missing from {fname}."})
            elif not keys_map[k].strip():
                blockers.append({"code": "EMPTY_ARB_VALUE", "file": fname, "key": k, "message": f"Key '{k}' has an empty value in {fname}."})

    if len(loaded) >= 2:
        names = sorted(loaded.keys())
        base_name = names[0]
        base_map = loaded[base_name]
        for other_name in names[1:]:
            other_map = loaded[other_name]
            for k in sorted(all_keys):
                if k in base_map and k in other_map:
                    ph_base = set(PLACEHOLDER_RE.findall(base_map[k]))
                    ph_other = set(PLACEHOLDER_RE.findall(other_map[k]))
                    if ph_base != ph_other:
                        blockers.append({
                            "code": "ARB_PLACEHOLDER_MISMATCH",
                            "key": k,
                            "message": f"Placeholders differ for '{k}': {base_name}={sorted(ph_base)} vs {other_name}={sorted(ph_other)}.",
                        })

    return {"arb_files": sorted(loaded.keys()), "total_keys": len(all_keys)}


def scan_dart_lib(lib_dir: Path, blockers: List[Dict[str, Any]], warnings: List[Dict[str, Any]]) -> Dict[str, Any]:
    scanned = 0
    if not lib_dir.is_dir():
        warnings.append({"code": "LIB_DIR_NOT_FOUND", "path": str(lib_dir), "message": "Flutter lib/ directory not found."})
        return {"dart_files_scanned": 0}

    for dart_file in sorted(lib_dir.rglob("*.dart")):
        rel = str(dart_file.relative_to(lib_dir))
        if (
            rel.endswith(".g.dart")
            or rel.endswith(".freezed.dart")
            or "/l10n/" in f"/{rel}"
            or "app_localizations" in dart_file.name
        ):
            continue
        scanned += 1
        lines = dart_file.read_text(encoding="utf-8", errors="replace").splitlines()
        for idx, line in enumerate(lines, 1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            for code, pat, msg in FORBIDDEN_PATTERNS:
                if pat.search(line):
                    if code == "PHYSICAL_LAYOUT_API" and "physical-layout-justified" in line:
                        continue
                    if code == "NONZERO_PERSIAN_LETTER_SPACING" and "latin-only-style" in line:
                        continue
                    if code == "RAW_DATE_PICKER" and "calendar_adapter" in rel.lower():
                        continue
                    blockers.append({"code": code, "file": f"lib/{rel}", "line": idx, "snippet": stripped[:140], "message": msg})
            if HARDCODED_PERSIAN_UI_RE.search(line) and "l10n-exempt" not in line:
                blockers.append({
                    "code": "HARDCODED_PERSIAN_STRING",
                    "file": f"lib/{rel}",
                    "line": idx,
                    "snippet": stripped[:140],
                    "message": "Hardcoded Persian UI string detected outside l10n ARB files. Move to ARB and reference via AppLocalizations.",
                })
    return {"dart_files_scanned": scanned}



def _emit_json_report(payload, out_path, summary_only, compact_keys=None):
    if out_path:
        op = Path(out_path)
        op.parent.mkdir(parents=True, exist_ok=True)
        op.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    if not summary_only:
        print(json.dumps(payload, indent=2, ensure_ascii=False))
        return
    compact = {}
    keys = compact_keys or [
        "tool", "probe", "phase", "verdict", "combined_verdict",
        "exit_code", "combined_exit_code", "blocker_count",
        "blocked_gate_count", "warning_count",
        "recommended_re_mode", "recommended_web_re_mode",
    ]
    for k in keys:
        if k in payload:
            compact[k] = payload[k]
    for list_key in ("blockers", "blocked_gates"):
        if isinstance(payload.get(list_key), list):
            items = payload[list_key]
            compact[f"{list_key}_count"] = len(items)
            if items:
                compact[f"{list_key}_sample"] = items[:10]
    if isinstance(payload.get("warnings"), list):
        compact["warnings_count"] = len(payload["warnings"])
    if isinstance(payload.get("golden_corpus_gate"), dict):
        gc = payload["golden_corpus_gate"]
        compact["golden_corpus_verdict"] = gc.get("verdict")
        compact["golden_corpus_exit_code"] = gc.get("exit_code")
        gc_b = gc.get("blockers") or []
        if gc_b:
            compact["golden_blockers_sample"] = gc_b[:10]
    if out_path:
        compact["full_report_artifact"] = out_path
    print(json.dumps(compact, indent=2, ensure_ascii=False))


def main() -> int:
    parser = argparse.ArgumentParser(description="Bilingual & Persian/RTL Integrity Gate (v2.2.0)")
    parser.add_argument("--project-root", default=".", help="Flutter project root")
    parser.add_argument("--l10n-dir", default="lib/l10n", help="Relative path to ARB directory (default: lib/l10n)")
    parser.add_argument("--lib-dir", default="lib", help="Relative path to Dart lib/ directory (default: lib)")
    parser.add_argument("--require-bilingual", action="store_true", help="Fail if fewer than 2 ARB locale files exist")
    parser.add_argument("--out", help="Write full verbatim JSON report to this disk artifact path")
    parser.add_argument("--summary", action="store_true", help="Print compact summary JSON to stdout while preserving exact exit code (pair with --out)")
    parser.add_argument("--locales", default="en,fa", help="Comma-separated required locale codes for --require-bilingual (default: en,fa)")
    args = parser.parse_args()

    root = Path(args.project_root).resolve()
    blockers: List[Dict[str, Any]] = []
    warnings: List[Dict[str, Any]] = []

    arb_stats = check_arbs(root / args.l10n_dir, blockers, warnings)
    if args.require_bilingual:
        req_locs = [x.strip().lower() for x in args.locales.split(",") if x.strip()]
        found_arbs = [f.lower() for f in arb_stats.get("arb_files", [])]
        missing_locs = [loc for loc in req_locs if not any(re.search(rf"(?:^|[_-]){re.escape(loc)}\.arb$", fn) for fn in found_arbs)]
        if len(found_arbs) < max(2, len(req_locs)) or missing_locs:
            blockers.append({"code": "BILINGUAL_ARBS_REQUIRED", "missing_locales": missing_locs, "message": f"Expected ARB files for locales {req_locs} under {args.l10n_dir}, found {arb_stats.get('arb_files', [])} (missing: {missing_locs})."})
    dart_stats = scan_dart_lib(root / args.lib_dir, blockers, warnings)

    verdict = "PASS" if not blockers else "FAIL"
    payload = {
        "tool": "check_l10n_integrity.py",
        "version": "2.5.0",
        "verdict": verdict,
        "blocker_count": len(blockers),
        "warning_count": len(warnings),
        "arb_stats": arb_stats,
        "dart_stats": dart_stats,
        "blockers": blockers,
        "warnings": warnings,
    }
    _emit_json_report(payload, args.out, args.summary)
    return 0 if verdict == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
