# Meta-Audit of the Gate Suite

- Generated: 2026-12-01T06:23:02.639378+00:00
- Run id: `20261201T062257Z-baaca52b`
- Commit: `9e51cec454b2a23a7c01c40aa7aac1b60a6b23e4`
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
