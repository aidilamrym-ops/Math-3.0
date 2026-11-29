#!/usr/bin/env python3
"""Generate a report from graph_audit.json, verifying every number it prints.

Nothing in the output is hardcoded.  The script recomputes:

* the formal/open node counts from `effective_status`;
* which formal nodes have a digest-bound fidelity receipt, by reading
  `fidelity_receipts.json` and comparing its keys with the formal node ids;
* how many negative controls actually passed, by reading
  `graph_negative_controls.json` and testing each `ok` field;
* whether the graph audit is stale, but only when an independent seal
  timestamp exists.  Otherwise the report says UNKNOWN instead of passing.

Usage:
    python tools\\generate_report.py --graph reports/claim_audit_masullo_2026-11-23/graph_audit.json --out reports/claim_audit_masullo_2026-11-23/graph_report.md

Exit codes:
    0  report written; every computed check agrees with the graph record
    1  input missing, unreadable, or malformed
    2  output directory missing
    3  report written, but an inconsistency was found (listed in the report)
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path


def load_object(path: Path) -> dict | None:
    """Return the JSON object at `path`, or None if it cannot be read."""
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"FATAL: cannot read {path}: {exc}", file=sys.stderr)
        return None
    if not isinstance(data, dict):
        print(f"FATAL: {path} is not a JSON object", file=sys.stderr)
        return None
    return data


def resolve_receipt_path(graph_path: Path, declared: str) -> Path | None:
    """Resolve the receipt path recorded in the graph.

    Evidence next to the graph wins over the path as written, so a report can
    never silently read a receipt from a different directory than the graph it
    is describing.
    """
    if not declared:
        return None
    candidate = Path(declared)
    if candidate.is_absolute():
        return candidate if candidate.is_file() else None
    sibling = graph_path.parent / candidate.name
    if sibling.is_file():
        return sibling
    if candidate.is_file():
        return candidate
    return None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--graph", type=Path, required=True, help="Path to graph_audit.json")
    parser.add_argument("--out", type=Path, required=True, help="Path to output graph_report.md")
    args = parser.parse_args()

    if not args.graph.is_file():
        print(f"FATAL: graph file not found: {args.graph}", file=sys.stderr)
        return 1
    if not args.out.parent.is_dir():
        print(f"FATAL: output directory missing: {args.out.parent}", file=sys.stderr)
        return 2

    graph = load_object(args.graph)
    if graph is None:
        return 1

    effective_status = graph.get("effective_status")
    nodes = graph.get("nodes")
    errors = graph.get("errors")
    if not isinstance(effective_status, dict) or not effective_status:
        print("FATAL: graph has no non-empty effective_status", file=sys.stderr)
        return 1
    if not isinstance(nodes, dict):
        print("FATAL: graph has no nodes object", file=sys.stderr)
        return 1
    if not isinstance(errors, list):
        print("FATAL: graph has no errors list", file=sys.stderr)
        return 1

    audited_at = str(graph.get("audited_at") or "")
    formal_ids = {node for node, status in effective_status.items() if status == "formal"}
    open_ids = {node for node, status in effective_status.items() if status == "open"}
    conditional_ids = {
        node for node, status in effective_status.items() if status == "conditional"
    }
    other_ids = set(effective_status) - formal_ids - open_ids - conditional_ids

    problems: list[str] = []

    # --- fidelity receipts -------------------------------------------------
    receipts_block = graph.get("receipts")
    declared_count = None
    receipt_ids: set[str] = set()
    receipt_detail = "receipt file not recorded in the graph"
    receipt_path = None
    if isinstance(receipts_block, dict):
        raw_count = receipts_block.get("count")
        declared_count = raw_count if isinstance(raw_count, int) else None
        receipt_path = resolve_receipt_path(args.graph, str(receipts_block.get("file") or ""))
    if receipt_path is not None:
        receipts_doc = load_object(receipt_path)
        if receipts_doc is None:
            return 1
        receipts = receipts_doc.get("receipts")
        if not isinstance(receipts, dict):
            print(f"FATAL: {receipt_path} has no receipts object", file=sys.stderr)
            return 1
        receipt_ids = set(receipts)
        receipt_detail = f"read {receipt_path.name} ({len(receipt_ids)} receipts)"
        if declared_count is not None and declared_count != len(receipt_ids):
            problems.append(
                f"receipt count mismatch: graph declares {declared_count}, "
                f"file holds {len(receipt_ids)}"
            )
    missing_receipts = sorted(formal_ids - receipt_ids)
    orphan_receipts = sorted(receipt_ids - formal_ids)
    if receipt_path is None:
        problems.append("no fidelity receipt file could be resolved")
    if missing_receipts:
        problems.append(f"formal nodes without a receipt: {', '.join(missing_receipts)}")
    if orphan_receipts:
        problems.append(f"receipts for non-formal nodes: {', '.join(orphan_receipts)}")

    # --- negative controls -------------------------------------------------
    controls_path = args.graph.parent / "graph_negative_controls.json"
    declared_all_ok = None
    controls_total = 0
    controls_ok = 0
    failing_controls: list[str] = []
    controls_detail = "graph_negative_controls.json not found"
    if controls_path.is_file():
        controls_doc = load_object(controls_path)
        if controls_doc is None:
            return 1
        raw_all_ok = controls_doc.get("all_controls_ok")
        declared_all_ok = raw_all_ok if isinstance(raw_all_ok, bool) else None
        controls = controls_doc.get("controls")
        if not isinstance(controls, list):
            print(f"FATAL: {controls_path} has no controls list", file=sys.stderr)
            return 1
        controls_total = len(controls)
        for control in controls:
            if isinstance(control, dict) and control.get("ok") is True:
                controls_ok += 1
            else:
                name = control.get("id") if isinstance(control, dict) else "?"
                failing_controls.append(str(name))
        computed_all_ok = controls_total > 0 and controls_ok == controls_total
        controls_detail = f"read {controls_path.name} ({controls_ok}/{controls_total} ok)"
        if declared_all_ok is not None and declared_all_ok != computed_all_ok:
            problems.append(
                f"negative controls: file declares all_controls_ok={declared_all_ok}, "
                f"computed {computed_all_ok}"
            )
        if failing_controls:
            problems.append(f"failing negative controls: {', '.join(failing_controls)}")

    # --- staleness ---------------------------------------------------------
    # A seal timestamp must come from a file other than the graph itself,
    # otherwise the comparison is vacuous.  manifest.json carries digests but
    # no timestamp, so absence of evidence is reported as UNKNOWN.
    seal_timestamps: list[tuple[str, str]] = []
    for candidate in sorted(args.graph.parent.glob("*.json")):
        if candidate == args.graph:
            continue
        try:
            doc = json.loads(candidate.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if isinstance(doc, dict) and isinstance(doc.get("audited_at"), str):
            seal_timestamps.append((candidate.name, doc["audited_at"]))
    if not audited_at:
        staleness = "UNKNOWN"
        staleness_note = "the graph records no audit date"
    elif not seal_timestamps:
        staleness = "UNKNOWN"
        staleness_note = "no independent seal timestamp exists in the report directory"
    else:
        try:
            audit_dt = datetime.fromisoformat(audited_at.replace("Z", "+00:00"))
            latest_name, latest_raw = max(seal_timestamps, key=lambda item: item[1])
            seal_dt = datetime.fromisoformat(latest_raw.replace("Z", "+00:00"))
        except ValueError:
            staleness = "UNKNOWN"
            staleness_note = "a timestamp could not be parsed as ISO-8601"
        else:
            if audit_dt < seal_dt:
                staleness = "STALE"
                staleness_note = f"audit {audited_at} predates seal {latest_raw} in {latest_name}"
            else:
                staleness = "CURRENT"
                staleness_note = f"audit {audited_at} is not older than seal {latest_raw} in {latest_name}"

    if errors:
        problems.append(f"graph records {len(errors)} error(s)")
    if other_ids:
        problems.append(f"nodes with an unrecognised status: {', '.join(sorted(other_ids))}")

    total_nodes = len(effective_status)
    verdict = "CONSISTENT" if not problems else "INCONSISTENT"

    # --- write report ------------------------------------------------------
    lines: list[str] = []
    lines.append("# Math 3.0 Graph Audit Report\n")
    lines.append(f"**Generated on**: {datetime.now(timezone.utc).isoformat()}\n")
    lines.append(f"**Graph file**: {args.graph.name}")
    lines.append(f"**Audit date**: {audited_at or '(none recorded)'}\n")
    lines.append("## Verdict\n")
    if problems:
        lines.append(f"**{verdict}** — {len(problems)} problem(s) found:\n")
        lines.extend(f"- {problem}" for problem in problems)
    else:
        lines.append(f"**{verdict}** — every computed check agrees with the graph record.")
    lines.append("")
    lines.append("## Summary Statistics\n")
    lines.append(f"- Total nodes: {total_nodes}")
    lines.append(f"- Formal nodes: {len(formal_ids)} ({len(formal_ids) / total_nodes:.1%})")
    lines.append(f"- Open nodes: {len(open_ids)} ({len(open_ids) / total_nodes:.1%})")
    lines.append(f"- Conditional nodes: {len(conditional_ids)}")
    lines.append(f"- Errors: {len(errors)}\n")
    lines.append("## Evidence Checks\n")
    lines.append("| Check | Result | Detail |")
    lines.append("|---|---|---|")
    lines.append(
        f"| Fidelity receipts | {len(receipt_ids)} | {receipt_detail} |"
    )
    lines.append(
        f"| Formal nodes without a receipt | {len(missing_receipts)} | "
        f"{', '.join(missing_receipts) if missing_receipts else 'none'} |"
    )
    lines.append(
        f"| Receipts without a formal node | {len(orphan_receipts)} | "
        f"{', '.join(orphan_receipts) if orphan_receipts else 'none'} |"
    )
    lines.append(
        f"| Negative controls | {controls_ok}/{controls_total} | {controls_detail} |"
    )
    lines.append(
        f"| Failing controls | {len(failing_controls)} | "
        f"{', '.join(failing_controls) if failing_controls else 'none'} |"
    )
    lines.append(f"| Staleness | {staleness} | {staleness_note} |\n")
    lines.append("## Negative Controls\n")
    if declared_all_ok is None:
        lines.append("- Declared `all_controls_ok`: (not recorded)")
    else:
        lines.append(f"- Declared `all_controls_ok`: {str(declared_all_ok).lower()}")
    lines.append(f"- Computed: {controls_ok}/{controls_total} controls report `ok: true`")
    lines.append(
        f"- Failing: {', '.join(failing_controls) if failing_controls else 'none'}\n"
    )
    lines.append("## Fidelity Receipts\n")
    lines.append(f"- Receipts in file: {len(receipt_ids)}")
    lines.append(f"- Formal nodes: {len(formal_ids)}")
    lines.append(
        f"- Formal nodes without a digest-bound receipt: "
        f"{len(missing_receipts)}"
    )
    lines.append(
        "- A receipt proves the reviewed bytes are unchanged; it does not prove "
        "the review was correct.\n"
    )
    lines.append("## References\n")
    lines.append(f"- [{args.graph.name}]({args.graph.as_posix()})")
    if receipt_path is not None:
        lines.append(f"- [{receipt_path.name}]({receipt_path.as_posix()})")
    if controls_path.is_file():
        lines.append(f"- [{controls_path.name}]({controls_path.as_posix()})")

    args.out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Report generated: {args.out}")
    print(f"Verdict: {verdict}")
    for problem in problems:
        print(f"  - {problem}")
    return 0 if not problems else 3


if __name__ == "__main__":
    sys.exit(main())
