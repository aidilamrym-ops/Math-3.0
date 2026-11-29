#!/usr/bin/env python3
"""Fail-closed claim-dependency audit.

Every node in ``graph.json`` declares a status:

  * ``formal``       — backed by a compiled Lean declaration whose axiom
                       footprint is within the permitted set, and whose
                       ``fidelity`` is ``reviewed``;
  * ``conditional``  — stated but not formalized here;
  * ``open``         — unverified or explicitly unfinished.

The audit recomputes each node's effective status by joining its declared status
with the effective status of every dependency (weakest link).  A node declared
``formal`` whose effective status is weaker is a status inflation and fails the
audit.  Cycles and dangling edges fail closed.

Compilation and a clean axiom footprint do not establish that a declaration's
definitions carry the mathematics their names suggest.  The ``fidelity`` field
records that a reviewer compared the node's ``statement`` with the declaration's
type.  A receipt in ``fidelity_receipts.json`` binds that review to concrete
bytes: the canonical digest of the Lean source (CRLF collapsed to LF), the
declaration name, and the SHA-256 of the statement string.  The validator
recomputes all three and refuses a ``formal`` label when any differs.  It can
check that the review is recorded and that the reviewed bytes are unchanged; it
cannot check that the comparison was correct.

Exit codes:
  0  all structural, evidence and status checks passed
  1  at least one check failed
  2  missing input, unreadable JSON, or no Lean toolchain

The audit does not decide whether a mathematical statement is true.  It only
checks that a ``formal`` label is backed by compiled evidence and that no
``formal`` claim rests on an open dependency.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEAN_DIR = ROOT / "lean"
AUDIT_DIR = ROOT / "reports" / "claim_audit_masullo_2026-11-23"
DEFAULT_GRAPH = AUDIT_DIR / "graph.json"
DEFAULT_EVIDENCE = AUDIT_DIR / "lean_evidence.json"
DEFAULT_RECEIPTS = AUDIT_DIR / "fidelity_receipts.json"
DEFAULT_OUT = AUDIT_DIR / "graph_audit.json"

STATUSES = {"formal", "conditional", "open"}
FIDELITIES = {"reviewed", "unreviewed"}
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}

# Each item names a comparison the reviewer asserts.  The validator checks that
# all three are recorded, not that the assertions are true.
CHECKLIST = (
    "statement_matches_type",
    "hypotheses_match",
    "definitions_nonvacuous",
)


def canonical_sha256(path: Path) -> str:
    """SHA-256 with CRLF collapsed to LF (the repository sealing convention)."""
    data = path.read_bytes()
    return hashlib.sha256(data.replace(b"\r\n", b"\n")).hexdigest()


def statement_sha256(statement: str) -> str:
    """SHA-256 of the statement string as decoded from graph.json."""
    return hashlib.sha256(statement.encode("utf-8")).hexdigest()

DECL_RE = re.compile(
    r"(?m)^\s*(?:theorem|lemma|def)\s+(?P<name>[A-Za-z_][A-Za-z0-9_'.]*)"
)
AXIOM_LINE = re.compile(r"^'([^']+)' depends on axioms: \[(.*?)\]\s*$")
NO_AXIOM_LINE = re.compile(r"^'([^']+)' does not depend on any axioms\s*$")


def load_json(path: Path) -> dict | None:
    if not path.is_file():
        print(f"FATAL: missing input {path}")
        return None
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        print(f"FATAL: invalid JSON in {path}: {exc}")
        return None
    if not isinstance(payload, dict):
        print(f"FATAL: {path} must contain a JSON object")
        return None
    return payload


def join(left: str, right: str) -> str:
    if left == "open" or right == "open":
        return "open"
    if left == "conditional" or right == "conditional":
        return "conditional"
    return "formal"


def parse_axioms(output: str) -> dict[str, list[str]]:
    found: dict[str, list[str]] = {}
    for line in output.splitlines():
        stripped = line.strip()
        match = AXIOM_LINE.match(stripped)
        if match:
            names = [part.strip() for part in match.group(2).split(",") if part.strip()]
            found[match.group(1)] = names
            continue
        match = NO_AXIOM_LINE.match(stripped)
        if match:
            found[match.group(1)] = []
    return found


def compile_files(files: list[str]) -> dict | None:
    lake = shutil.which("lake")
    if lake is None:
        print("FATAL: lake not found on PATH")
        return None

    records: dict[str, dict] = {}
    declarations: dict[str, dict] = {}
    for rel in files:
        source = ROOT / rel
        if not source.is_file():
            print(f"FATAL: missing Lean source {rel}")
            return None
        command_path = source.relative_to(LEAN_DIR)
        try:
            completed = subprocess.run(
                [lake, "env", "lean", str(command_path)],
                cwd=str(LEAN_DIR),
                capture_output=True,
                text=True,
                timeout=900,
                check=False,
            )
            exit_code = completed.returncode
            output = completed.stdout + "\n" + completed.stderr
        except subprocess.TimeoutExpired:
            exit_code = 124
            output = ""
        records[rel] = {"exit_code": exit_code, "output_tail": output[-2000:]}
        for name, axioms in parse_axioms(output).items():
            declarations[name] = {"exit_code": exit_code, "axioms": axioms}

    return {
        "generated": datetime.now(timezone.utc).isoformat(),
        "files": records,
        "declarations": declarations,
    }


def validate(
    graph: dict, evidence: dict, receipts: dict
) -> tuple[list[str], dict[str, dict], dict[str, str]]:
    errors: list[str] = []
    if receipts.get("hash_algorithm") != "sha256":
        errors.append("receipts.hash_algorithm must be sha256")
    receipts_map = receipts.get("receipts")
    if not isinstance(receipts_map, dict):
        errors.append("receipts.receipts must be an object")
        receipts_map = {}
    raw_nodes = graph.get("nodes")
    if not isinstance(raw_nodes, list) or not raw_nodes:
        return ["graph.nodes must be a non-empty list"], {}, {}

    nodes: dict[str, dict] = {}
    for index, node in enumerate(raw_nodes):
        if not isinstance(node, dict):
            errors.append(f"node {index} is not an object")
            continue
        node_id = node.get("id")
        if not isinstance(node_id, str) or not node_id:
            errors.append(f"node {index} has no string id")
            continue
        if node_id in nodes:
            errors.append(f"duplicate node id {node_id}")
            continue
        status = node.get("status")
        if status not in STATUSES:
            errors.append(f"{node_id}: invalid status {status!r}")
        fidelity = node.get("fidelity")
        if fidelity is not None and fidelity not in FIDELITIES:
            errors.append(f"{node_id}: invalid fidelity {fidelity!r}")
        deps = node.get("depends_on")
        if not isinstance(deps, list) or not all(isinstance(d, str) for d in deps):
            errors.append(f"{node_id}: depends_on must be a list of ids")
            deps = []
        nodes[node_id] = {**node, "depends_on": deps}

    for node_id, node in nodes.items():
        for dep in node["depends_on"]:
            if dep not in nodes:
                errors.append(f"{node_id}: dangling dependency {dep}")
            if dep == node_id:
                errors.append(f"{node_id}: self dependency")

    memo: dict[str, str] = {}
    visiting: set[str] = set()

    def effective(node_id: str) -> str:
        """Status after propagating declared status and all dependencies."""
        if node_id in memo:
            return memo[node_id]
        if node_id in visiting:
            errors.append(f"cycle detected at {node_id}")
            return "open"
        visiting.add(node_id)
        result = nodes[node_id]["status"]
        for dep in nodes[node_id]["depends_on"]:
            if dep in nodes:
                result = join(result, effective(dep))
            else:
                result = "open"
        visiting.discard(node_id)
        memo[node_id] = result
        return result

    statuses: dict[str, str] = {}
    details: dict[str, dict] = {}
    declarations = evidence.get("declarations")
    if not isinstance(declarations, dict):
        errors.append("evidence.declarations must be an object")
        declarations = {}

    for node_id in sorted(nodes):
        node = nodes[node_id]
        computed_status = effective(node_id)
        statuses[node_id] = computed_status
        notes: list[str] = []
        evidence_ok = True

        if node["status"] == "formal":
            if computed_status != "formal":
                notes.append(
                    f"status inflation: declared formal, effective {computed_status}"
                )
            fidelity = node.get("fidelity")
            if fidelity != "reviewed":
                notes.append(
                    f"fidelity not reviewed: {fidelity!r} "
                    "(formal needs a recorded statement/type comparison)"
                )
                evidence_ok = False
            lean = node.get("lean")
            rel = None
            decl = None
            if not isinstance(lean, dict):
                notes.append("formal node has no lean evidence block")
                evidence_ok = False
            else:
                rel = lean.get("file")
                decl = lean.get("decl")
                if not isinstance(rel, str) or not isinstance(decl, str):
                    notes.append("lean block needs string file and decl")
                    evidence_ok = False
                else:
                    source = (ROOT / rel).resolve()
                    if not source.is_relative_to(ROOT.resolve()):
                        notes.append(f"lean file escapes the repository: {rel}")
                        evidence_ok = False
                    elif not source.is_file():
                        notes.append(f"lean file missing: {rel}")
                        evidence_ok = False
                    else:
                        text = source.read_text(encoding="utf-8", errors="replace")
                        short = decl.split(".")[-1]
                        pattern = (
                            r"(?m)^\s*(?:theorem|lemma|def)\s+"
                            + re.escape(short)
                            + r"\b"
                        )
                        if re.search(pattern, text) is None:
                            notes.append(f"declaration {short} not found in {rel}")
                            evidence_ok = False
                    record = declarations.get(decl)
                    if not isinstance(record, dict):
                        notes.append(f"no compile evidence for {decl}")
                        evidence_ok = False
                    else:
                        if record.get("exit_code") != 0:
                            notes.append(f"compile exit {record.get('exit_code')} for {decl}")
                            evidence_ok = False
                        axioms = record.get("axioms")
                        if not isinstance(axioms, list):
                            notes.append(f"missing axiom list for {decl}")
                            evidence_ok = False
                        else:
                            forbidden = sorted(set(axioms) - ALLOWED_AXIOMS)
                            if forbidden:
                                notes.append(f"forbidden axioms for {decl}: {forbidden}")
                                evidence_ok = False

            statement = node.get("statement")
            if not isinstance(statement, str) or not statement.strip():
                notes.append("formal node has no statement to bind a receipt to")
                evidence_ok = False

            receipt = receipts_map.get(node_id)
            if not isinstance(receipt, dict):
                notes.append(
                    f"no fidelity receipt for {node_id} "
                    "(formal needs a recorded, digest-bound review)"
                )
                evidence_ok = False
            elif isinstance(rel, str) and isinstance(decl, str):
                if receipt.get("file") != rel:
                    notes.append(
                        f"receipt file mismatch: {receipt.get('file')!r} != {rel!r}"
                    )
                    evidence_ok = False
                if receipt.get("decl") != decl:
                    notes.append(
                        f"receipt decl mismatch: {receipt.get('decl')!r} != {decl!r}"
                    )
                    evidence_ok = False
                source = (ROOT / rel).resolve()
                if source.is_file() and source.is_relative_to(ROOT.resolve()):
                    if receipt.get("file_sha256") != canonical_sha256(source):
                        notes.append(
                            f"receipt file digest mismatch for {rel} "
                            "(the reviewed bytes changed)"
                        )
                        evidence_ok = False
                if isinstance(statement, str):
                    if receipt.get("statement_sha256") != statement_sha256(statement):
                        notes.append(
                            "receipt statement digest mismatch "
                            "(the reviewed statement changed)"
                        )
                        evidence_ok = False
                reviewed_at = receipt.get("reviewed_at")
                if not isinstance(reviewed_at, str) or not reviewed_at.strip():
                    notes.append("receipt has no reviewed_at date")
                    evidence_ok = False
                checklist = receipt.get("checklist")
                if not isinstance(checklist, list) or sorted(checklist) != sorted(CHECKLIST):
                    notes.append(
                        f"receipt checklist must be exactly {list(CHECKLIST)}"
                    )
                    evidence_ok = False

        details[node_id] = {
            "declared": node["status"],
            "effective": computed_status,
            "fidelity": node.get("fidelity"),
            "evidence_ok": evidence_ok,
            "notes": notes,
        }
        errors.extend(f"{node_id}: {note}" for note in notes)

    return errors, details, statuses


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--graph", type=Path, default=DEFAULT_GRAPH)
    parser.add_argument("--evidence", type=Path, default=DEFAULT_EVIDENCE)
    parser.add_argument("--receipts", type=Path, default=DEFAULT_RECEIPTS)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument(
        "--compile",
        action="store_true",
        help="recompile every formal node source and rewrite the evidence file",
    )
    args = parser.parse_args()

    graph = load_json(args.graph)
    if graph is None:
        return 2

    if args.compile:
        files: list[str] = []
        for node in graph.get("nodes", []):
            if not isinstance(node, dict) or node.get("status") != "formal":
                continue
            lean = node.get("lean")
            if isinstance(lean, dict) and isinstance(lean.get("file"), str):
                if lean["file"] not in files:
                    files.append(lean["file"])
        evidence = compile_files(sorted(files))
        if evidence is None:
            return 2
        args.evidence.write_text(
            json.dumps(evidence, indent=2, sort_keys=True) + "\n", encoding="utf-8"
        )
        print(f"evidence written: {args.evidence}")
    else:
        evidence = load_json(args.evidence)
        if evidence is None:
            return 2

    receipts = load_json(args.receipts)
    if receipts is None:
        return 2

    errors, details, statuses = validate(graph, evidence, receipts)

    receipts_path = args.receipts.resolve()
    receipts_label = (
        str(receipts_path.relative_to(ROOT.resolve()))
        if receipts_path.is_relative_to(ROOT.resolve())
        else str(receipts_path)
    )
    report = {
        "graph": graph.get("graph"),
        "audited_at": datetime.now(timezone.utc).isoformat(),
        "nodes": details,
        "effective_status": statuses,
        "receipts": {
            "file": receipts_label,
            "count": len(receipts.get("receipts", {})),
        },
        "errors": errors,
        "all_checks_ok": not errors,
    }
    args.out.write_text(
        json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )

    counts = {status: sum(1 for s in statuses.values() if s == status) for status in sorted(STATUSES)}
    print(f"nodes={len(statuses)} effective={counts}")
    print(f"errors={len(errors)}")
    for error in errors:
        print(f"  {error}")
    print(f"report: {args.out}")
    return 0 if not errors else 1


if __name__ == "__main__":
    sys.exit(main())
