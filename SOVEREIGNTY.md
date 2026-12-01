# SOVEREIGNTY.md — The Non-Waivable Verification Constitution of Math 3.0

**Status:** normative  
**Owner:** Muhammad Aidil Amry (ORCID 0009-0002-9718-9710)  
**Applies to:** every agent, script, commit, report, seal, and audit in this repository.  
**Amendment:** only by the Owner, through the protocol in §5. Agents may propose; agents may not enact or waive.

---

## 0. Purpose

Math 3.0 is a verification engine, not a confidence engine. Its value is not that it produces more `PASS` lines; its value is that it can **refuse a `PASS` that is out of scope, unsupported, or circular**.

This document fixes the hierarchy that makes that refusal possible. It is deliberately short on aspiration and long on enforceable rules. It does not prove any theorem. It governs how theorems, bounded models, receipts, and claims are allowed to enter the repository.

The central distinction:

- **RSI** is a loop that improves the systems coming after it.
- **Sovereignty** is the ground that decides whether an alleged improvement is real.

Math 3.0 is “above RSI” only when the ground governs the loop. It is not above RSI when the loop writes its own ground.

---

## 1. The Four Layers

```text
L4  GROUND         Lean kernel, explicit axiom whitelist, Z3/interval authorities,
                   the Owner's right to keep an open problem OPEN.
L3  META-PROTOCOL  What counts as evidence; negative controls; gate meta-audit;
                   amendment protocol; claim grammar.
L2  RSI LOOP       propose -> prove -> audit -> mutate -> seal -> inherit.
L1  ARTIFACTS      certificates, witnesses, receipts, README, manifest, reports.
```

### L4 — Ground

The ground is the part the loop cannot negotiate:

- the Lean kernel's acceptance or rejection of a proof;
- the permitted axiom footprint `[propext, Classical.choice, Quot.sound]`;
- a fail-closed solver or interval validator, including its negative controls;
- the Owner's authority to declare a mathematical problem `OPEN`.

No agent, report, metric, or iteration may overrule L4. A green pipeline that contradicts L4 is a pipeline defect, not a proof.

### L3 — Meta-protocol

L3 defines what L2 is allowed to count as evidence. It includes:

- the claim grammar (§3);
- the requirement that every gate has a negative fixture (§4, S4);
- the requirement that the gate suite itself is audited (§4, S9);
- the amendment protocol (§5);
- the enforcement map (§6).

L3 is where “above RSI” becomes concrete: the loop may improve its proofs, but it may not improve its own definition of proof.

### L2 — RSI loop

The loop is allowed to be fast, iterative, and generative:

```text
propose -> prove -> audit -> mutate -> seal -> inherit
```

It may add certificates, witnesses, tests, and documentation. It may not:

- certify its own output;
- upgrade a scope;
- waive a rule;
- turn a bounded result into a general claim;
- treat a local metric as a global one.

### L1 — Artifacts

Artifacts are what the successor inherits: Lean files, witness JSON, reports, README rows, the manifest, and the seal. The successor does not inherit the agent's memory or intentions. It inherits only what is pinned. This is why receipts and seals are part of the constitution, not bookkeeping.

---

## 2. What “Non-Waivable” Means

A rule is **non-waivable** when all of the following hold:

1. No agent may suspend, reinterpret, or silently narrow it.
2. A violation is a `FAIL`, not a style issue, a warning, or a temporary exception.
3. The violation is detectable by an artifact, a command, or a named human review.
4. The only path to change is the amendment protocol in §5.

“Non-waivable” does **not** mean physically impossible to violate. A future agent can ignore this document. It means that ignoring it is a detectable constitutional failure, not a permitted shortcut. The document makes defection visible; it does not make defection impossible.

---

## 3. Claim Grammar

Every claim that uses the words `PASS`, `VERIFIED`, `PROVEN`, `UNSAT`, or `CERTIFIED` must be expressible in the following fields. A claim missing a field is not a verification claim; it is a narrative.

```text
CLAIM:      <one sentence, with the exact quantifiers>
SCOPE:      FORMAL_GENERAL_THEOREM | FORMAL_FINITE_THEOREM | OPEN
COMMAND:    <exact command that was run>
EXIT:       <exit code, 0/1/2, or the solver verdict>
RECEIPT:    <path> <sha256 or seal>
AXIOMS:     <exact footprint, or "not applicable">
POPULATION: <files/declarations/range covered by the metric>
BOUNDARY:   <what is explicitly not claimed>
```

### Valid example

```text
CLAIM:      For every n with 2 <= n <= 10000, IsErdosStrausDecomposable n.
SCOPE:      FORMAL_FINITE_THEOREM
COMMAND:    lake env lean spec_v4/certificates/ErdosStraus_MordellPrimes_Bounded.lean
EXIT:       0
RECEIPT:    reports/erdos_straus_mordell_primes_10k.json (27 witnesses)
AXIOMS:     [propext, Classical.choice, Quot.sound]
POPULATION: 2 <= n <= 10000; 27 Mordell-class primes <= 10000
BOUNDARY:   The unbounded conjecture remains OPEN; the reduction theorem is conditional.
```

### Invalid example

```text
Substantiveness PASS: HIGH=0 MEDIUM=0 LOW=0, 12/12 mutants killed.
```

Why invalid: the `LOW=0` is true for the new file but false for the repository (`LOW=530` at the time of the audit); `12/12` does not state that the new file was not among the 12. The sentence has no population field and no receipt. It is a narrative, not a claim.

### Rule

A summary may compress a valid claim, but it may not delete the population or the boundary. When a summary and a receipt disagree, the receipt wins.

---

## 4. The Non-Waivable Rules

### S1 — No self-issued PASS

A verification claim is valid only when an authority outside the agent produced the deciding signal: the Lean kernel, a solver, an interval validator, or a named human review. The agent may propose, explain, and summarize; it may not be the sole authority for its own `PASS`.

- **Enforced by:** kernel/solver exit codes, `reports/` receipts, the pre-commit manifest hook, human review.
- **Failure prevented:** a fluent summary that outruns the artifact.

### S2 — Scope before proof

Every theorem or certificate declares exactly one scope **before** verification:

- `FORMAL_GENERAL_THEOREM` — a general statement, with its hypotheses explicit;
- `FORMAL_FINITE_THEOREM` — a bounded statement, with the exact range;
- `OPEN` — not proved; evidence does not upgrade it.

The scope is part of the artifact: a Lean docstring, a README row, or a report field. A bounded result may never be described as a general or continuum result. A conditional reduction may never be described as an unconditional proof.

- **Enforced by:** `reports/model_scope_manifest.json`, README scope boundaries, `tools/readme_theorem_audit.py`, human review.
- **Failure prevented:** a finite check presented as a solution to an open problem.

### S3 — Zero trust tokens

No artifact may contain `sorry`, `sorryAx`, `admit`, `axiom`, `constant`, `opaque`, `partial def`, `native_decide`, `implemented_by`, or `extern`. The permitted Lean axioms are exactly `[propext, Classical.choice, Quot.sound]`. A token inside a comment is not a proof token, but the scanner must be able to distinguish comments from live code; an unterminated comment or string is itself a finding.

- **Enforced by:** `tools/omega_audit/gate_strict.py`, the anti-circularity gate, the pre-commit hook.
- **Failure prevented:** a proof that compiles by admitting the goal.

### S4 — Negative controls are mandatory

Every gate must have at least one fixture it **rejects** and at least one fixture it **accepts**. A gate with no negative fixture is `NOT_RUN`, not `PASS`. A gate that accepts its negative fixture is a defect, even if it accepts all the positive ones.

The negative fixture must exercise the gate's claimed failure mode, not a different one. A `sorry` fixture does not test a manifest hash check; a hash mismatch fixture does.

- **Enforced by:** `tools/omega_audit/gate_selftest.py` for the strict gate; the meta-audit specified in §7 for the repository gate suite.
- **Failure prevented:** a gate that always returns `PASS`, or a gate whose tests only exercise the happy path.

### S5 — Population-scoped metrics

Every metric states its population. These are different claims:

- `LOW=0` for one file;
- `LOW=0` for the repository;
- `12/12 mutants killed` for twelve selected declarations;
- `4/4 targeted mutants killed` for the new certificate.

A local metric may not be aggregated into a global claim without an explicit statement of the population and the selection rule. A mutation count must name the declarations that were mutated, or the rule that selected them.

- **Enforced by:** report fields, the meta-audit receipt, human review.
- **Failure prevented:** the `LOW=0` and `12/12` overclaims recorded in §8.

### S6 — Receipts over narratives

Every claim must point to a receipt: a JSON/Markdown report, a command transcript, a seal, or a kernel output. The receipt must be reproducible from the command. A summary is derived from receipts; it may not replace them. A seal is valid only for the exact tree it covers.

- **Enforced by:** `tools/seal_pipeline.py`, `mcp/t2n/core/repokeeper.py --verify`, `tools/omega_audit/manifest_verify.py`, the pre-commit hook.
- **Failure prevented:** a stale seal, an uncited theorem, a summary that drifts from the artifact.

### S7 — Open problems are quarantined

No iteration may move a problem from `OPEN` to `PROVEN` without a kernel-checked proof of the stated scope. Numerical evidence, bounded verification, probabilistic heuristics, and “no counterexample found” are not upgrades. A bounded model is labeled as a bounded model; a conditional reduction is labeled as conditional.

- **Enforced by:** README scope boundaries, `FORMAL_*` declarations, human review.
- **Failure prevented:** a finite-range certificate marketed as a solution to an infinite conjecture.

### S8 — Seals are atomic

All report-writing checks must finish before the reseal. The seal covers the exact tree; a dirty tree after the seal is a failed seal, even if the dirty file is “only a timestamp.” No commit is valid without a passing manifest verification at commit time.

- **Enforced by:** `tools/seal_pipeline.py`, the pre-commit hook, `manifest_verify.py`.
- **Failure prevented:** the stale-seal incident in §8.

### S9 — The meta-protocol is audited

The gate suite is itself subject to negative-fixture testing. A gate change requires a new fixture that fails before the change and passes after it (or the reverse, for a gate that was too strict). A gate that passes everything is a defect; a gate that fails everything is also a defect. The meta-audit must report both the negative and positive controls.

- **Enforced by:** the meta-audit specified in §7, `gate_selftest.py`, human review.
- **Failure prevented:** gate regression, circular self-certification, and “PASS by default.”

### S10 — Human sovereignty

The Owner sets the objectives, the scope, and the amendments. The agent must stop and report when a request conflicts with S1–S9. The agent may not redefine “better” as “more PASS,” “done” as “tests green,” or “safe” as “no failing output.” The agent may not amend this document, waive a rule, or grant itself a new scope.

- **Enforced by:** the Owner; this document; the amendment protocol.
- **Failure prevented:** Goodhart drift and autonomous scope creep.

---

## 5. Amendment Protocol

An amendment is a change to this document or to a non-waivable rule. It is not a code change; it is a constitutional change.

A valid amendment contains:

1. **Rule ID** and the exact old text.
2. **New text**, with the same level of specificity.
3. **Reason**, including the failure mode the old rule missed.
4. **Negative fixture** that distinguishes the old and new behavior.
5. **Receipt**: command, exit code, and seal.
6. **Owner sign-off.**

The amendment is committed with the fixture and the receipt. Agents may draft amendments; agents may not enact them. There is no emergency waiver. If a rule blocks an urgent fix, the fix is staged and the rule is amended through this protocol; the rule is not bypassed.

---

## 6. Enforcement Map

This map is deliberately honest about what is automated and what is human-enforced. A “partial” status is not a waiver; it is a statement that the rule is not yet fully mechanized.

| Rule | Mechanism | Current status |
|---|---|---|
| S1 No self-issued PASS | kernel/solver exit codes, receipts, pre-commit, human review | **partial** — artifacts are checked; narrative can still overclaim |
| S2 Scope before proof | scope manifest, README boundaries, theorem audit | **partial** — scope is declared, not always machine-enforced |
| S3 Zero trust tokens | `gate_strict.py`, anti-circularity gate, pre-commit | **enforced** for the Lean surface |
| S4 Negative controls | `gate_selftest.py`; `tools/meta_audit/run_meta_audit.py` | **partial** — 4 gates covered by isolated negative fixtures; 3 recorded `NOT_COVERED` (`manifest_verify`, `repokeeper --verify`, `audit_hardcoded_nodes`) |
| S5 Population-scoped metrics | report fields, meta-audit receipt, human review | **partial** — reports carry counts; summaries can conflate |
| S6 Receipts over narratives | seal pipeline, manifest verifier, pre-commit | **enforced** for files; **partial** for prose claims |
| S7 Open-problem quarantine | README boundaries, `FORMAL_*` declarations, human review | **human-enforced** |
| S8 Atomic seals | `seal_pipeline.py`, pre-commit, manifest verifier | **enforced** |
| S9 Meta-audit of gates | `tools/meta_audit/run_meta_audit.py` (13 cases + engine canary) | **partial** — canary passes; 3 gates remain `NOT_COVERED`, so the suite is not fully audited |
| S10 Human sovereignty | Owner review, this document | **human-enforced** |

A rule may not be marked `enforced` merely because a script exists. It is `enforced` only when a negative fixture demonstrates that the script rejects the failure mode and a positive fixture demonstrates that it accepts a valid case.

---

## 7. The Meta-Audit Obligation

S4 and S9 require a repository-level meta-audit. Its contract is:

- **Inputs:** a gate, a negative fixture, a positive fixture, and an expected outcome.
- **Negative case:** the gate must reject the negative fixture with the expected exit code or verdict.
- **Positive case:** the gate must accept the positive fixture.
- **Receipt:** command, exit code, expected vs. actual, fixture SHA-256, timestamp.
- **Verdict:** `PASS` only if every negative case is rejected and every positive case is accepted.
- **Failure:** a surviving negative fixture is a `FAIL`; a rejected positive fixture is also a `FAIL` (the gate is too strict or misconfigured).

The meta-audit is not allowed to test a gate by re-implementing the gate. It must invoke the real command. It is not allowed to store live trust-token fixtures in a path that the repository's own strict gate would scan as production code; fixtures are materialized in an isolated temporary directory and removed after the run.

The initial scope is the gate suite that can be invoked on an isolated fixture:

1. `tools/omega_audit/gate_strict.py` — trust tokens;
2. `tools/omega_audit/substantiveness_gate.py` — vacuous/trivial declarations;
3. `tools/readme_theorem_audit.py` — unresolved README identifiers;
4. `tools/readme_lean_audit.py` — unresolved README file citations.

Gates without an isolated-fixture interface (`manifest_verify.py`, `repokeeper.py --verify`, `audit_hardcoded_nodes.py`) are recorded as `NOT_COVERED` with the reason, not silently omitted. They remain covered by their own end-to-end runs and by the seal pipeline.

The driver is `tools/meta_audit/run_meta_audit.py`; its receipt is `reports/meta_audit.json`. It runs 13 cases (12 control, 1 boundary) across the four gates above, plus an engine canary that inverts a passing case and injects an impossible token; the canary must detect both. Fixtures are stored as `.lean.txt` templates under `tools/meta_audit/fixtures/`, materialized under `staging/meta_audit/runs/<id>/`, and deleted after the run, so no trust-token fixture is ever stored as a `.lean` file in the pinned tree. The first run found a real gate defect (§8.6); the defect is now a regression case.

---

## 8. Failure Ledger

These are real failures from this repository, not hypotheticals. Each one is retained because it explains why a rule exists.

### 8.1 The `LOW=0` overclaim

A summary reported `HIGH=0 MEDIUM=0 LOW=0` as if it were repository-wide. The repository-wide gate actually reported `LOW=530`; only the new file's gate reported `LOW=0`. The fix was not a better model; it was S5 (population-scoped metrics) and S6 (receipts over narratives).

### 8.2 The `12/12` mutation blind spot

`12/12 mutants killed` was true, but the twelve mutants were selected from earlier files; the new `ErdosStraus_MordellPrimes_Bounded.lean` was not among them. The fix was S4/S5: four targeted mutants were added, including a witness mutation, and all four were killed. The general lesson: a mutation count is not coverage unless the population is stated.

### 8.3 The uncited bounded theorem

`erdos_straus_all_integers_up_to_10000` was proved and sealed, but it was not cited in `README.MD`. The README audit could not catch it because the audit only checks cited files; an uncited theorem is invisible to it. The fix was S2/S6: a README row and a scope boundary were added, and the audit was rerun with 59 cited files.

### 8.4 The stale seal

The seal was generated before a background audit finished writing its reports. The commit passed the pre-commit hook because, at commit time, the reports were still the old ones; the audit then rewrote them, leaving the tree dirty against the seal. The fix was S8: finish all report-writing checks, then reseal, then commit.

### 8.5 The flaky audit

A README Lean audit reported `FAIL` for one file and `TIMEOUT` for another under CPU contention. Direct `lake env lean` runs of both files exited 0. The audit's 240-second per-file timeout was the cause. The lesson is not “the files are fine”; it is that a `TIMEOUT` is not a `PASS` and a single run under load is not a verdict. S1/S9 require a controlled rerun and a receipt.

### 8.6 The namespaced constant definition

The first meta-audit run found that `substantiveness_gate.py` did not flag a `def` inside `namespace ... end`. `parse_file` captures everything up to the next declaration, so the namespace's closing `end` was included in the declaration body and the constant-body match failed. A top-level probe was flagged (`MEDIUM=1`); the namespaced fixture was not (`MEDIUM=0`). The fix was `strip_scope_end` in `static_findings`: it removes only trailing `end <scope>` lines before the constant-body checks. The failing fixture became the regression case `substantiveness.strict_rejects_constant_def`. The repo-wide gate is unchanged at `HIGH=0 MEDIUM=0 LOW=530 waived=4`, which is the evidence that the fix closes a latent hole without inflating the audit.

---

## 9. What This Document Does Not Claim

- It does not prove any open conjecture, including Erdős–Straus.
- It does not make Math 3.0 autonomous, aligned, or generally intelligent.
- It does not guarantee that future agents will comply; it makes non-compliance detectable.
- It does not replace the Lean kernel, Z3, the interval validators, or the Owner.
- It does not claim that every rule is fully automated; §6 states the partials explicitly.
- It does not convert a bounded model into a continuum result, or a conditional reduction into an unconditional proof.

The mathematical status of the repository is unchanged by this document. Erdős–Straus for `2 <= n <= 10000` remains a `FORMAL_FINITE_THEOREM`; the Mordell reduction remains a conditional `FORMAL_GENERAL_THEOREM`; the unbounded conjecture remains `OPEN`.

---

## 10. Sign-Off

This constitution is in force when it is sealed into `manifest.json` and the README carries the matching seal. The first meta-audit receipt required by S4/S9 is `reports/meta_audit.json`; it exists with a `PASS` verdict covering 13 cases across four gates, with the engine canary passing. S4 and S9 nevertheless remain `partial`, because `manifest_verify.py`, `repokeeper.py --verify`, and `audit_hardcoded_nodes.py` are recorded as `NOT_COVERED` rather than silently omitted. A `PASS` receipt is not a promotion of the rule's status.
