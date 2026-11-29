#!/usr/bin/env python3
"""Write fidelity receipts for the formal nodes of ``graph.json``.

A receipt binds three things together:

  * the reviewed Lean source file, by canonical SHA-256 (CRLF collapsed to LF);
  * the reviewed declaration name;
  * the claim statement in ``graph.json``, by SHA-256 of its UTF-8 bytes.

``tools/claim_graph.py`` recomputes both digests and refuses a ``formal`` label
when either differs.  The receipt records that a comparison happened and that
the reviewed bytes are unchanged; it does not prove the comparison was correct.

Fail-closed regeneration: if a receipt is missing or its digests differ, this
script refuses to write unless ``--re-review`` is passed.  That flag is the
reviewer's explicit statement that the new bytes were compared again.  Without
it, a silent edit cannot quietly refresh its own attestation.

Exit codes:
  0  receipts written, or already current
  1  changes are needed but ``--re-review`` was not passed
  2  missing or malformed input
"""

from __future__ import annotations

import argparse
import copy
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

import claim_graph as cg

GRAPH = cg.DEFAULT_GRAPH
OUT = cg.DEFAULT_RECEIPTS


def build_receipts(graph: dict, previous: dict, re_review: bool) -> tuple[dict, list[str], list[str], list[str], list[str]]:
    """Return (receipts, added, changed, removed, blocked)."""
    old = previous.get("receipts")
    if not isinstance(old, dict):
        old = {}
    receipts: dict[str, dict] = {}
    added: list[str] = []
    changed: list[str] = []
    blocked: list[str] = []
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")

    for node in graph.get("nodes", []):
        if not isinstance(node, dict) or node.get("status") != "formal":
            continue
        node_id = node.get("id")
        lean = node.get("lean")
        statement = node.get("statement")
        if not isinstance(node_id, str) or not isinstance(lean, dict):
            blocked.append(f"{node_id}: formal node without a lean block")
            continue
        rel = lean.get("file")
        decl = lean.get("decl")
        if not isinstance(rel, str) or not isinstance(decl, str):
            blocked.append(f"{node_id}: lean block needs string file and decl")
            continue
        source = (cg.ROOT / rel).resolve()
        if not source.is_file() or not source.is_relative_to(cg.ROOT.resolve()):
            blocked.append(f"{node_id}: lean file missing or outside the repository: {rel}")
            continue
        if not isinstance(statement, str) or not statement.strip():
            blocked.append(f"{node_id}: formal node has no statement")
            continue

        fresh = {
            "file": rel,
            "file_sha256": cg.canonical_sha256(source),
            "decl": decl,
            "statement_sha256": cg.statement_sha256(statement),
            "reviewed_at": today,
            "checklist": list(cg.CHECKLIST),
        }
        prior = old.get(node_id)
        if not isinstance(prior, dict):
            added.append(node_id)
            receipts[node_id] = fresh
            continue
        same = all(
            prior.get(key) == fresh[key]
            for key in ("file", "file_sha256", "decl", "statement_sha256")
        )
        if same:
            kept = dict(prior)
            if not isinstance(kept.get("reviewed_at"), str) or not kept["reviewed_at"].strip():
                kept["reviewed_at"] = today
                changed.append(node_id)
            receipts[node_id] = kept
        else:
            changed.append(node_id)
            receipts[node_id] = fresh

    removed = sorted(set(old) - set(receipts))
    if not re_review:
        pending = bool(added or changed or removed or blocked)
        if pending:
            return {}, added, changed, removed, blocked
    return receipts, added, changed, removed, blocked


def self_check() -> int:
    """Fail-closed regeneration: changed bytes need an explicit --re-review."""
    graph = cg.load_json(GRAPH)
    previous = cg.load_json(OUT)
    if graph is None or previous is None:
        return 2
    mutated = copy.deepcopy(graph)
    target = next(
        (node for node in mutated.get("nodes", []) if node.get("id") == "LN-FIDELITY"),
        None,
    )
    if not isinstance(target, dict):
        print("self-check: LN-FIDELITY not found in graph")
        return 1
    new_statement = target["statement"] + " (tampered)"
    target["statement"] = new_statement

    refused, added, changed, _, _ = build_receipts(mutated, previous, False)
    if not changed or refused:
        print("self-check: a changed statement was blessed without --re-review")
        return 1
    accepted, _, changed_again, _, _ = build_receipts(mutated, previous, True)
    expected = cg.statement_sha256(new_statement)
    if not changed_again or accepted.get("LN-FIDELITY", {}).get("statement_sha256") != expected:
        print("self-check: --re-review did not record the new statement digest")
        return 1

    missing = copy.deepcopy(previous)
    missing["receipts"].pop("LN-ZERO", None)
    refused_added, added_again, _, _, _ = build_receipts(graph, missing, False)
    if "LN-ZERO" not in added_again or refused_added:
        print("self-check: a missing receipt was created without --re-review")
        return 1
    print("self-check: changed and missing receipts both blocked without --re-review")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--graph", type=Path, default=GRAPH)
    parser.add_argument("--out", type=Path, default=OUT)
    parser.add_argument(
        "--self-check",
        action="store_true",
        help="check that changed and missing receipts are blocked without --re-review",
    )
    parser.add_argument(
        "--re-review",
        action="store_true",
        help="record that the changed bytes were compared again",
    )
    args = parser.parse_args()
    if args.self_check:
        return self_check()

    graph = cg.load_json(args.graph)
    if graph is None:
        return 2
    previous: dict = {}
    if args.out.is_file():
        loaded = cg.load_json(args.out)
        if loaded is None:
            return 2
        previous = loaded

    receipts, added, changed, removed, blocked = build_receipts(
        graph, previous, args.re_review
    )

    for label, items in (("added", added), ("changed", changed), ("removed", removed)):
        for node_id in items:
            print(f"{label}: {node_id}")
    for message in blocked:
        print(f"blocked: {message}")

    if blocked:
        print("refusing to write receipts for malformed formal nodes")
        return 1
    if not receipts and (added or changed or removed):
        print("refusing to write: pass --re-review after comparing the new bytes")
        return 1

    payload = {
        "control": "fidelity_receipts",
        "version": 1,
        "hash_algorithm": "sha256",
        "file_canonicalization": "sha256 over file bytes with CRLF collapsed to LF",
        "statement_canonicalization": "sha256 over the UTF-8 bytes of the graph.json statement",
        "receipts": receipts,
    }
    args.out.write_text(
        json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    print(f"receipts: {len(receipts)} -> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
