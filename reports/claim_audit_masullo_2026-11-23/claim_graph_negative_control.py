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
REFUSAL = 1


def run_validator(graph: Path, evidence: Path, out: Path) -> int:
    completed = subprocess.run(
        [
            sys.executable,
            str(VALIDATOR),
            "--graph",
            str(graph),
            "--evidence",
            str(evidence),
            "--out",
            str(out),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    return completed.returncode


def find_node(graph: dict, node_id: str) -> dict:
    for node in graph["nodes"]:
        if node.get("id") == node_id:
            return node
    raise KeyError(node_id)


def main() -> int:
    for required in (VALIDATOR, GRAPH, EVIDENCE):
        if not required.is_file():
            print(f"FATAL: missing {required}")
            return 2

    base_graph = json.loads(GRAPH.read_text(encoding="utf-8"))
    base_evidence = json.loads(EVIDENCE.read_text(encoding="utf-8"))

    controls: list[dict[str, object]] = []
    with tempfile.TemporaryDirectory(prefix="claim_graph_control_") as raw:
        work = Path(raw)

        def check(control_id: str, graph: dict, evidence: dict, expect_zero: bool) -> None:
            graph_path = work / f"{control_id}.graph.json"
            evidence_path = work / f"{control_id}.evidence.json"
            out_path = work / f"{control_id}.out.json"
            graph_path.write_text(json.dumps(graph, indent=2) + "\n", encoding="utf-8")
            evidence_path.write_text(
                json.dumps(evidence, indent=2) + "\n", encoding="utf-8"
            )
            observed = run_validator(graph_path, evidence_path, out_path)
            ok = (observed == 0) if expect_zero else (observed != 0)
            controls.append(
                {
                    "id": control_id,
                    "expect_accept": expect_zero,
                    "observed_exit": observed,
                    "ok": ok,
                }
            )

        check("baseline", copy.deepcopy(base_graph), copy.deepcopy(base_evidence), True)

        inflated = copy.deepcopy(base_graph)
        node = find_node(inflated, "MSCH13")
        node["status"] = "formal"
        node["fidelity"] = "reviewed"
        node["lean"] = {
            "file": "lean/spec_v4/ClaimAuditBoundary.lean",
            "decl": "Math3.ClaimAudit.finite_audit_not_global",
        }
        check("status_inflation", inflated, copy.deepcopy(base_evidence), False)

        missing = copy.deepcopy(base_evidence)
        missing["declarations"].pop("Math3.ClaimGraph.fold_formal_iff", None)
        check("missing_evidence", copy.deepcopy(base_graph), missing, False)

        cyclic = copy.deepcopy(base_graph)
        find_node(cyclic, "LN-FOLD")["depends_on"].append("LN-BLOCK")
        check("cycle", cyclic, copy.deepcopy(base_evidence), False)

        dangling = copy.deepcopy(base_graph)
        find_node(dangling, "LN-AUDIT")["depends_on"].append("NO-SUCH-NODE")
        check("dangling_dependency", dangling, copy.deepcopy(base_evidence), False)

        tampered = copy.deepcopy(base_evidence)
        record = tampered["declarations"]["Math3.ClaimAudit.strict_pos_lower_excludes_zero"]
        record["axioms"] = list(record.get("axioms", [])) + ["sorryAx"]
        check("forbidden_axiom", copy.deepcopy(base_graph), tampered, False)

        unreviewed = copy.deepcopy(base_graph)
        find_node(unreviewed, "LN-AUDIT")["fidelity"] = "unreviewed"
        check("unreviewed_fidelity", unreviewed, copy.deepcopy(base_evidence), False)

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
