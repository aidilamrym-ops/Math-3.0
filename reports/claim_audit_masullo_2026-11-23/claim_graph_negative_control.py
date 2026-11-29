"""Executable negative controls for ``tools/claim_graph.py``.

Each control mutates a copy of ``graph.json`` or ``lean_evidence.json`` in a
temporary directory, runs the real validator, and records the exit code that
was observed.  The baseline control must be accepted (exit 0); every corruption
must be refused (non-zero).

If the baseline is rejected, the controls are meaningless and this script exits
2 instead of reporting success.
"""

from __future__ import annotations

import copy
import json
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
VALIDATOR = ROOT / "tools" / "claim_graph.py"
GRAPH = HERE / "graph.json"
EVIDENCE = HERE / "lean_evidence.json"
RECEIPTS = HERE / "fidelity_receipts.json"
REFUSAL = 1


def run_validator(graph: Path, evidence: Path, receipts: Path, out: Path) -> tuple[int, list[str]]:
    completed = subprocess.run(
        [
            sys.executable,
            str(VALIDATOR),
            "--graph",
            str(graph),
            "--evidence",
            str(evidence),
            "--receipts",
            str(receipts),
            "--out",
            str(out),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    errors: list[str] = []
    if out.is_file():
        try:
            payload = json.loads(out.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            payload = {}
        raw = payload.get("errors") if isinstance(payload, dict) else None
        if isinstance(raw, list):
            errors = [item for item in raw if isinstance(item, str)]
    return completed.returncode, errors


def find_node(graph: dict, node_id: str) -> dict:
    for node in graph["nodes"]:
        if node.get("id") == node_id:
            return node
    raise KeyError(node_id)


def main() -> int:
    for required in (VALIDATOR, GRAPH, EVIDENCE, RECEIPTS):
        if not required.is_file():
            print(f"FATAL: missing {required}")
            return 2

    base_graph = json.loads(GRAPH.read_text(encoding="utf-8"))
    base_evidence = json.loads(EVIDENCE.read_text(encoding="utf-8"))
    base_receipts = json.loads(RECEIPTS.read_text(encoding="utf-8"))

    controls: list[dict[str, object]] = []
    with tempfile.TemporaryDirectory(prefix="claim_graph_control_") as raw:
        work = Path(raw)

        def check(
            control_id: str,
            graph: dict,
            evidence: dict,
            receipts: dict,
            expect_zero: bool,
            expect_reason: str | None = None,
        ) -> None:
            graph_path = work / f"{control_id}.graph.json"
            evidence_path = work / f"{control_id}.evidence.json"
            receipts_path = work / f"{control_id}.receipts.json"
            out_path = work / f"{control_id}.out.json"
            graph_path.write_text(json.dumps(graph, indent=2) + "\n", encoding="utf-8")
            evidence_path.write_text(
                json.dumps(evidence, indent=2) + "\n", encoding="utf-8"
            )
            receipts_path.write_text(
                json.dumps(receipts, indent=2) + "\n", encoding="utf-8"
            )
            observed, errors = run_validator(
                graph_path, evidence_path, receipts_path, out_path
            )
            matched = next(
                (error for error in errors if expect_reason and expect_reason in error),
                None,
            )
            if expect_zero:
                ok = observed == 0 and not errors
            else:
                ok = observed != 0 and matched is not None
            controls.append(
                {
                    "id": control_id,
                    "expect_accept": expect_zero,
                    "expect_reason": expect_reason,
                    "observed_exit": observed,
                    "reason": matched or (errors[0] if errors else None),
                    "ok": ok,
                }
            )

        check(
            "baseline",
            copy.deepcopy(base_graph),
            copy.deepcopy(base_evidence),
            copy.deepcopy(base_receipts),
            True,
        )

        # A formal node that gains an open dependency keeps its valid receipt, so
        # the refusal can only come from status inflation.
        inflated = copy.deepcopy(base_graph)
        find_node(inflated, "LN-FOLD")["depends_on"].append("MS12")
        check(
            "status_inflation",
            inflated,
            copy.deepcopy(base_evidence),
            copy.deepcopy(base_receipts),
            False,
            "status inflation",
        )

        missing = copy.deepcopy(base_evidence)
        missing["declarations"].pop("Math3.ClaimGraph.fold_formal_iff", None)
        check(
            "missing_evidence",
            copy.deepcopy(base_graph),
            missing,
            copy.deepcopy(base_receipts),
            False,
            "no compile evidence",
        )

        cyclic = copy.deepcopy(base_graph)
        find_node(cyclic, "LN-FOLD")["depends_on"].append("LN-BLOCK")
        check(
            "cycle",
            cyclic,
            copy.deepcopy(base_evidence),
            copy.deepcopy(base_receipts),
            False,
            "cycle detected",
        )

        dangling = copy.deepcopy(base_graph)
        find_node(dangling, "LN-AUDIT")["depends_on"].append("NO-SUCH-NODE")
        check(
            "dangling_dependency",
            dangling,
            copy.deepcopy(base_evidence),
            copy.deepcopy(base_receipts),
            False,
            "dangling dependency",
        )

        tampered = copy.deepcopy(base_evidence)
        record = tampered["declarations"]["Math3.ClaimAudit.strict_pos_lower_excludes_zero"]
        record["axioms"] = list(record.get("axioms", [])) + ["sorryAx"]
        check(
            "forbidden_axiom",
            copy.deepcopy(base_graph),
            tampered,
            copy.deepcopy(base_receipts),
            False,
            "forbidden axioms",
        )

        unreviewed = copy.deepcopy(base_graph)
        find_node(unreviewed, "LN-AUDIT")["fidelity"] = "unreviewed"
        check(
            "unreviewed_fidelity",
            unreviewed,
            copy.deepcopy(base_evidence),
            copy.deepcopy(base_receipts),
            False,
            "fidelity not reviewed",
        )

        bad_file = copy.deepcopy(base_receipts)
        bad_file["receipts"]["LN-AUDIT"]["file_sha256"] = "0" * 64
        check(
            "tampered_receipt_file",
            copy.deepcopy(base_graph),
            copy.deepcopy(base_evidence),
            bad_file,
            False,
            "receipt file digest mismatch",
        )

        bad_statement = copy.deepcopy(base_receipts)
        bad_statement["receipts"]["LN-FIDELITY"]["statement_sha256"] = "0" * 64
        check(
            "tampered_receipt_statement",
            copy.deepcopy(base_graph),
            copy.deepcopy(base_evidence),
            bad_statement,
            False,
            "receipt statement digest mismatch",
        )

        no_receipt = copy.deepcopy(base_receipts)
        no_receipt["receipts"].pop("LN-ZERO", None)
        check(
            "missing_receipt",
            copy.deepcopy(base_graph),
            copy.deepcopy(base_evidence),
            no_receipt,
            False,
            "no fidelity receipt",
        )

        bad_decl = copy.deepcopy(base_receipts)
        bad_decl["receipts"]["LN-POS"]["decl"] = "Math3.ClaimAudit.finite_audit_not_global"
        check(
            "receipt_decl_mismatch",
            copy.deepcopy(base_graph),
            copy.deepcopy(base_evidence),
            bad_decl,
            False,
            "receipt decl mismatch",
        )

    baseline = next(c for c in controls if c["id"] == "baseline")
    all_ok = bool(baseline["ok"]) and all(bool(c["ok"]) for c in controls)
    receipt = {
        "control": "claim_graph_negative_controls",
        "date": datetime.now(timezone.utc).strftime("%Y-%m-%d"),
        "controls": controls,
        "all_controls_ok": all_ok,
    }
    (HERE / "graph_negative_controls.json").write_text(
        json.dumps(receipt, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    print(json.dumps(receipt, indent=2, sort_keys=True))
    if not bool(baseline["ok"]):
        return 2
    return 0 if all_ok else REFUSAL


if __name__ == "__main__":
    sys.exit(main())
