#!/usr/bin/env python3
"""
Automated Read-Only Phase WRE-0 Environment & Preflight Probe (v2.2.0).
Checks host prerequisites (Python + mandatory `jsonschema`, Node, npm, Playwright,
@axe-core/playwright, pixelmatch/pngjs, REA CLI, schemas, validators, governance files,
and optional read-only HTTP GET/robots/sitemap check when `--url` is supplied).

Enforces hard blockers when `--require-browser` or `--strict-governance` are supplied so
silent fallback to Passive/Static-Only Mode without screenshots is impossible.
"""

import argparse
import json
import platform
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any, Dict, List


def run_cmd(cmd: List[str], timeout: int = 15) -> Dict[str, Any]:
    if not shutil.which(cmd[0]):
        return {"available": False, "command": " ".join(cmd), "output": "NOT_IN_PATH"}
    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        out = (res.stdout or res.stderr or "").strip().splitlines()
        return {
            "available": res.returncode == 0,
            "exit_code": res.returncode,
            "command": " ".join(cmd),
            "output": out[0] if out else "",
        }
    except Exception as exc:  # noqa: BLE001
        return {"available": False, "command": " ".join(cmd), "output": str(exc)}


def check_node_pkg(root: Path, pkg_name: str) -> Dict[str, Any]:
    pkg_json = root / "node_modules" / pkg_name / "package.json"
    if pkg_json.is_file():
        try:
            data = json.loads(pkg_json.read_text(encoding="utf-8"))
            return {"installed": True, "version": data.get("version", "unknown")}
        except Exception:  # noqa: BLE001
            return {"installed": True, "version": "unknown"}
    return {"installed": False, "version": None}


def probe_http_readonly(url: str) -> Dict[str, Any]:
    parsed = urllib.parse.urlparse(url)
    if parsed.scheme not in {"http", "https"} or not parsed.netloc:
        return {"error": f"Invalid HTTP(S) URL: {url}"}
    origin = f"{parsed.scheme}://{parsed.netloc}"
    result: Dict[str, Any] = {"url": url, "origin": origin, "checks": {}}

    for label, target_url in [
        ("root", url),
        ("robots_txt", f"{origin}/robots.txt"),
        ("sitemap_xml", f"{origin}/sitemap.xml"),
    ]:
        req = urllib.request.Request(target_url, method="GET", headers={"User-Agent": "Web-RE-Preflight-ReadOnly/2.2"})
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                hdrs = {k.lower(): v for k, v in resp.headers.items()}
                body_sample = resp.read(2048).decode("utf-8", errors="replace")
                result["checks"][label] = {
                    "status": resp.status,
                    "final_url": resp.geturl(),
                    "content_type": hdrs.get("content-type"),
                    "server": hdrs.get("server"),
                    "x_powered_by": hdrs.get("x-powered-by"),
                    "csp_present": "content-security-policy" in hdrs,
                    "hsts_present": "strict-transport-security" in hdrs,
                    "has_set_cookie": "set-cookie" in hdrs,
                    "body_bytes_sampled": len(body_sample),
                }
        except urllib.error.HTTPError as exc:
            result["checks"][label] = {"status": exc.code, "error": str(exc)}
        except Exception as exc:  # noqa: BLE001
            result["checks"][label] = {"status": None, "error": str(exc)}
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description="Automated Read-Only Phase WRE-0 Preflight Probe (v2.2.0)")
    parser.add_argument("--project-root", default=".", help="Path to project root")
    parser.add_argument("--url", help="Optional target URL for read-only HTTP GET/robots/sitemap reconnaissance")
    parser.add_argument("--strict-governance", action="store_true", help="Fail if baseline governance markdown files are missing")
    parser.add_argument("--require-browser", action="store_true", help="HARD BLOCKER if Node/Playwright/axe-core/pixelmatch are missing (prevents silent Passive-Only fallback)")
    args = parser.parse_args()

    root = Path(args.project_root).resolve()
    blockers: List[str] = []
    warnings: List[str] = []

    try:
        import jsonschema  # type: ignore
        jsonschema_info = {"installed": True, "version": getattr(jsonschema, "__version__", "unknown")}
    except ImportError:
        jsonschema_info = {"installed": False, "version": None}
        blockers.append("Python package 'jsonschema' is NOT installed (mandatory for v2.2.0 validators). Run: pip install jsonschema")

    required_files = [
        "scripts/validate_web_re_artifacts.py",
        "scripts/validate_web_golden_corpus.py",
        "scripts/web_visual_diff.mjs",
        "scripts/web_ui_explorer.mjs",
        "scripts/check_web_l10n_integrity.py",
        "scripts/tests/test_web_validators.py",
        "web-re-output/evidence/web-id-registry.schema.json",
        "web-re-output/evidence/web-exploration-ledger.schema.json",
        "web-re-output/evidence/web-traceability-matrix.schema.json",
        "web-re-output/evidence/web-phase-state.schema.json",
    ]
    files_status = {rel: (root / rel).is_file() for rel in required_files}
    for rel, ok in files_status.items():
        if not ok:
            blockers.append(f"Missing required Web RE machine-gate file: {rel}")

    governance_files = [
        "START-HERE.md",
        "SOUL.md",
        "AGENTS.md",
        "WEB-REVERSE-ENGINEERING-PROTOCOL.md",
        "INDEPENDENT-ADVERSARIAL-AUDIT.md",
        ".agents/rules/web-general.md",
        ".agents/rules/web-bilingual-rtl-pixel.md",
    ]
    governance_status = {rel: (root / rel).is_file() for rel in governance_files}
    if args.strict_governance:
        for rel, ok in governance_status.items():
            if not ok:
                blockers.append(f"Missing required governance file (--strict-governance): {rel}")

    node_probe = run_cmd(["node", "-v"])
    npm_probe = run_cmd(["npm", "-v"])
    pw_cli = run_cmd(["npx", "--no-install", "playwright", "--version"])
    pw_pkg = check_node_pkg(root, "@playwright/test")
    axe_pkg = check_node_pkg(root, "@axe-core/playwright")
    pm_pkg = check_node_pkg(root, "pixelmatch")
    png_pkg = check_node_pkg(root, "pngjs")

    if args.require_browser:
        if not node_probe.get("available"):
            blockers.append("NODE_MISSING (--require-browser): Node.js is not installed/in PATH. Silent fallback to Passive-Only Mode is FORBIDDEN.")
        if not (pw_cli.get("available") or pw_pkg["installed"]):
            blockers.append("PLAYWRIGHT_MISSING (--require-browser): Playwright is not installed. Run: npm install && npm run playwright:install")
        if not axe_pkg["installed"]:
            blockers.append("AXE_CORE_MISSING (--require-browser): '@axe-core/playwright' not installed. Run: npm install")
        if not (pm_pkg["installed"] and png_pkg["installed"]):
            blockers.append("VISUAL_DIFF_PKGS_MISSING (--require-browser): 'pixelmatch'/'pngjs' not installed. Run: npm install")
    else:
        if not (pw_cli.get("available") or pw_pkg["installed"]):
            warnings.append("Playwright not detected; run `npm install && npm run playwright:install` for interactive browser capture.")

    tools = {
        "python3": platform.python_version(),
        "jsonschema": jsonschema_info,
        "node": node_probe,
        "npm": npm_probe,
        "npx": run_cmd(["npx", "--version"]),
        "rea_cli": run_cmd(["rea", "--version"]),
        "playwright_cli": pw_cli,
        "node_packages": {
            "@playwright/test": pw_pkg,
            "@axe-core/playwright": axe_pkg,
            "pixelmatch": pm_pkg,
            "pngjs": png_pkg,
        },
        "git": run_cmd(["git", "--version"]),
    }

    if node_probe.get("available") and (pw_cli.get("available") or pw_pkg["installed"]):
        recommended_mode = "FULL_INTERACTIVE_BROWSER"
    elif args.require_browser:
        recommended_mode = "BLOCKED_BROWSER_REQUIRED"
    else:
        recommended_mode = "PASSIVE_STATIC_ONLY"

    report: Dict[str, Any] = {
        "probe": "web_preflight_probe",
        "version": "2.2.0",
        "os": platform.platform(),
        "project_root": str(root),
        "browser_required": args.require_browser,
        "recommended_web_re_mode": recommended_mode,
        "tools": tools,
        "machine_gate_files": files_status,
        "governance_files": governance_status,
        "warnings": warnings,
        "blockers": blockers,
        "verdict": "PASS" if not blockers else "FAIL",
    }

    if args.url:
        report["readonly_http_recon"] = probe_http_readonly(args.url)

    print(json.dumps(report, indent=2, ensure_ascii=False))
    return 0 if not blockers else 1


if __name__ == "__main__":
    sys.exit(main())
