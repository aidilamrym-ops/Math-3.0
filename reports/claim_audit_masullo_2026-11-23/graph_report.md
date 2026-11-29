# Math 3.0 Graph Audit Report

**Generated on**: 2026-11-29T02:06:25.010926+00:00

**Graph file**: graph_audit.json
**Audit date**: 2026-11-27T06:31:08.427729+00:00

## Verdict

**CONSISTENT** — every computed check agrees with the graph record.

## Summary Statistics

- Total nodes: 15
- Formal nodes: 6 (40.0%)
- Open nodes: 9 (60.0%)
- Conditional nodes: 0
- Errors: 0

## Evidence Checks

| Check | Result | Detail |
|---|---|---|
| Fidelity receipts | 6 | read fidelity_receipts.json (6 receipts) |
| Formal nodes without a receipt | 0 | none |
| Receipts without a formal node | 0 | none |
| Negative controls | 11/11 | read graph_negative_controls.json (11/11 ok) |
| Failing controls | 0 | none |
| Staleness | UNKNOWN | no independent seal timestamp exists in the report directory |

## Negative Controls

- Declared `all_controls_ok`: true
- Computed: 11/11 controls report `ok: true`
- Failing: none

## Fidelity Receipts

- Receipts in file: 6
- Formal nodes: 6
- Formal nodes without a digest-bound receipt: 0
- A receipt proves the reviewed bytes are unchanged; it does not prove the review was correct.

## References

- [graph_audit.json](reports/claim_audit_masullo_2026-11-23/graph_audit.json)
- [fidelity_receipts.json](reports/claim_audit_masullo_2026-11-23/fidelity_receipts.json)
- [graph_negative_controls.json](reports/claim_audit_masullo_2026-11-23/graph_negative_controls.json)
