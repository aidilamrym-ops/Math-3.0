# Meta-Audit of the Gate Suite

- Generated: 2026-12-01T06:24:45.543487+00:00
- Run id: `20261201T062439Z-714a6fd3`
- Commit: `3a5d99a3215106b08ba20e7b1123c9ac18efbeb1`
- Verdict: **PASS**
- Cases: **13** (passed **13**, failed **0**)
- Engine canary: **PASS**

## Cases

| Result | Case | Gate | Expected | Actual |
|---|---|---|---|---|
| **PASS** | `strict.accepts_clean` | `tools/omega_audit/gate_strict.py` | 0 | 0 |
| **PASS** | `strict.rejects_plain_sorry` | `tools/omega_audit/gate_strict.py` | 1 | 1 |
| **PASS** | `strict.rejects_sorryax` | `tools/omega_audit/gate_strict.py` | 1 | 1 |
| **PASS** | `strict.rejects_private_axiom` | `tools/omega_audit/gate_strict.py` | 1 | 1 |
| **PASS** | `substantiveness.rejects_vacuous_true` | `tools/omega_audit/substantiveness_gate.py` | 1 | 1 |
| **PASS** | `substantiveness.accepts_substantive` | `tools/omega_audit/substantiveness_gate.py` | 0 | 0 |
| **PASS** | `substantiveness.strict_rejects_constant_def` | `tools/omega_audit/substantiveness_gate.py` | 1 | 1 |
| **PASS** | `theorem_audit.present` | `tools/readme_theorem_audit.py` | 0 | 0 |
| **PASS** | `theorem_audit.missing` | `tools/readme_theorem_audit.py` | 1 | 1 |
| **PASS** | `theorem_audit.negative` | `tools/readme_theorem_audit.py` | 0 | 0 |
| **PASS** | `readme_lean.accepts_compiling_file` | `tools/readme_lean_audit.py` | 0 | 0 |
| **PASS** | `readme_lean.rejects_noncompiling_file` | `tools/readme_lean_audit.py` | 1 | 1 |
| **PASS** | `readme_lean.rejects_missing_file` | `tools/readme_lean_audit.py` | 1 | 1 |

## Tested Gates

| Gate | SHA-256 |
|---|---|
| `tools/omega_audit/gate_strict.py` | `bce50f4d84915d8711493f9193faf09e7cf0ee7b5cd9dfc95a2ed534c25785b1` |
| `tools/omega_audit/substantiveness_gate.py` | `46c973b77a1be2dd628702284296ecd26fa108454d341e9508a35542f94ffd67` |
| `tools/readme_theorem_audit.py` | `79491b540c4227dfda544cb2f073e9d3f874582c0052a5d0fc876dec96d90870` |
| `tools/readme_lean_audit.py` | `4a13adc7346f47690cc3bb98abc9899c2a59de3c78f116474bd0d917cc198112` |

## Not Covered

- `tools/omega_audit/manifest_verify.py` — Derives the repository root from its own location and verifies the live manifest. There is no isolated-fixture interface; a fixture would have to reproduce the entire ledger. Covered end-to-end by tools/seal_pipeline.py and the pre-commit hook.
- `mcp/t2n/core/repokeeper.py --verify` — Verifies the live manifest and README seal, same as above. Covered by the seal pipeline, not by an isolated fixture.
- `tools/audit_hardcoded_nodes.py` — Targets are hardcoded repository paths (8 Python solvers, 28 Lean certificates); the tool has no --surface/--readme interface. Covered by the end-to-end `make audit` run.

## Known Boundaries

- `tools/omega_audit/substantiveness_gate.py` — Raises ValueError (exit 1) when --surface is outside the repository root, because it calls Path.relative_to(ROOT). This is fail-closed, not a soundness hole; the meta-audit therefore materializes fixtures under staging/.
- `tools/readme_theorem_audit.py` — Drops a citation when the text after it, up to the next clause boundary, contains a negative marker such as `does not exist`. A false negative sentence is therefore invisible to the audit by design. The theorem_audit.suppresses_negative_context case pins this behavior.
- `tools/readme_lean_audit.py` — Derives ROOT from its own location and writes reports/ there. The meta-audit runs a byte-identical copy rooted at the fixture tree and records the source and copy SHA-256; the copy is the real gate, not a reimplementation.
- `tools/readme_lean_audit.py` — On Windows, subprocess.run(['lake', ...]) resolves lake.exe through CreateProcess and does not execute a lake.bat shim placed earlier on PATH. A negative fixture must fail at the Lean level (a cited file that does not compile), not by shimming the toolchain.
- `tools/omega_audit/substantiveness_gate.py (--mutate)` — compile_mutant returns False on any exception, including a 600 s TimeoutExpired, so a timed-out mutant is recorded as KILLED. The 12/12 run completed without a timeout, but the code path does not distinguish a compile error from a timeout. This is a mutation-evidence boundary, not a soundness claim.

## Method Notes

- Every case invokes the real gate as a subprocess with sys.executable; the driver never imports the gate's decision logic.
- Fixtures are stored as .lean.txt templates, materialized under staging/meta_audit/runs/<id>/, and deleted after the run. No trust-token fixture is ever stored as a .lean file in the pinned tree.
- The engine canary re-runs the comparator with an inverted exit code and an injected impossible token; it must report both mismatches.

## Canary

```json
{
  "case_id": "strict.accepts_clean",
  "actual_exit": 0,
  "inverted_expected_exit": 1,
  "injected_token": "__meta_audit_canary_token__",
  "detected_problems": [
    "exit 0 != expected 1",
    "missing output token '__meta_audit_canary_token__'"
  ],
  "result": "PASS",
  "note": "The comparator must detect both the inverted exit code and the injected token. Fewer than two detections means the engine is not sensitive to one of its checks."
}
```
