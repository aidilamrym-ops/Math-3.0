"""Executable negative controls for ``audit_claims.py`` (fail-closed check).

Each control runs the real audit script against a deliberately broken input and
records the exit code that was actually observed.  The receipt is written only
from those observations; no verdict is hard-coded.

Control 1 (``missing_input``): point the audit at an empty directory.  It must
refuse with exit 2.

Control 2 (``tampered_digest``): copy ``remark.pdf`` and append one byte.  The
pinned SHA-256 no longer matches, so the audit must refuse with exit 2.

If the source PDF is unavailable the controls cannot run, and this script exits
2 rather than reporting a pass.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
AUDIT = HERE / "audit_claims.py"
EXPECTED_REFUSAL = 2


def run_audit(pdf_dir: Path) -> int:
    completed = subprocess.run(
        [sys.executable, str(AUDIT), "--pdf-dir", str(pdf_dir)],
        capture_output=True,
        text=True,
        check=False,
    )
    return completed.returncode


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--pdf-dir",
        type=Path,
        default=Path.home() / "Downloads",
        help="directory containing the pristine remark.pdf",
    )
    args = parser.parse_args()

    if not AUDIT.is_file():
        print(f"FATAL: missing audit script {AUDIT}")
        return EXPECTED_REFUSAL

    controls: list[dict[str, object]] = []

    with tempfile.TemporaryDirectory(prefix="claim_audit_control_") as raw:
        root = Path(raw)

        empty = root / "empty"
        empty.mkdir()
        observed = run_audit(empty)
        controls.append(
            {
                "id": "missing_input",
                "expected_exit": EXPECTED_REFUSAL,
                "observed_exit": observed,
                "ok": observed == EXPECTED_REFUSAL,
            }
        )

        tampered = root / "tampered"
        tampered.mkdir()
        source = args.pdf_dir / "remark.pdf"
        if not source.is_file():
            print("FATAL: remark.pdf not supplied; cannot run tampered_digest control")
            return EXPECTED_REFUSAL
        target = tampered / "remark.pdf"
        shutil.copyfile(source, target)
        with target.open("ab") as handle:
            handle.write(b"\x00")
        observed = run_audit(tampered)
        controls.append(
            {
                "id": "tampered_digest",
                "expected_exit": EXPECTED_REFUSAL,
                "observed_exit": observed,
                "ok": observed == EXPECTED_REFUSAL,
            }
        )

    all_ok = all(bool(control["ok"]) for control in controls)
    receipt = {
        "control": "claim_audit_negative_controls",
        "date": datetime.now(timezone.utc).strftime("%Y-%m-%d"),
        "expected_refusal_exit": EXPECTED_REFUSAL,
        "controls": controls,
        "all_controls_ok": all_ok,
    }
    (HERE / "negative_controls.json").write_text(
        json.dumps(receipt, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    print(json.dumps(receipt, indent=2, sort_keys=True))
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
