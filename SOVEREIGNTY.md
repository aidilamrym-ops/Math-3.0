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

### Amendment A1 — S4/S9 coverage (Owner-approved 2026-12-01)

This amendment changes the recorded enforcement status and the §7 scope, not the text of S4 or S9. It is enacted under this protocol with the Owner sign-off in item 6.

**1. Rule IDs and exact old text.**

- §6, S4 row: “**partial** — 4 gates covered by isolated negative fixtures; 3 recorded `NOT_COVERED` (`manifest_verify`, `repokeeper --verify`, `audit_hardcoded_nodes`)”
- §6, S9 row: “**partial** — canary passes; 3 gates remain `NOT_COVERED`, so the suite is not fully audited”
- §7: “Gates without an isolated-fixture interface (`manifest_verify.py`, `repokeeper.py --verify`, `audit_hardcoded_nodes.py`) are recorded as `NOT_COVERED` with the reason, not silently omitted.”
- §7: “It runs 13 cases (12 control, 1 boundary) across the four gates above”
- §10: “S4 and S9 nevertheless remain `partial`, because `manifest_verify.py`, `repokeeper.py --verify`, and `audit_hardcoded_nodes.py` are recorded as `NOT_COVERED` rather than silently omitted.”

**2. New text.**

- §6, S4 row: “**enforced** — 7/7 gates covered by isolated negative and positive fixtures; `NOT_COVERED = 0`; receipt `reports/meta_audit.json`”
- §6, S9 row: “**enforced** — 19 cases (18 control, 1 boundary) + engine canary PASS; 7/7 gates; `NOT_COVERED = 0`”
- §7: the seven gates are enumerated; the `NOT_COVERED` paragraph is removed; the driver runs 19 cases.
- §10: S4 and S9 are `enforced` under this amendment, limited to the enumerated gate suite.

**3. Reason.**

The 13-case meta-audit left three gates without an isolated-fixture interface. On those surfaces a gate that always returned `PASS` would have been invisible to the meta-audit; `NOT_COVERED` was honest but not mechanized. The fix adds opt-in fixture flags (`--root` for `manifest_verify.py` and `repokeeper.py`; `--root`, `--py-target`, `--lean-dir` for `audit_hardcoded_nodes.py`) without changing any default invocation. The old behavior is distinguishable: before the change, `audit_hardcoded_nodes.py` ignored the flags and scanned the production corpus (exit 0 on the clean repository), so the negative fixture would have survived; `repokeeper.py --root` was an unknown flag (exit 2); `manifest_verify.py` ignored `--root` and verified the live repository, not the fixture.

**4. Negative and positive fixtures that distinguish old and new behavior.**

- `manifest_verify.rejects_mutated_file` — one byte of a tracked file changes after the seal; the gate must exit 1 with `mismatched=1`.
- `manifest_verify.accepts_matching_manifest` — a matching mini-ledger must exit 0 with `unpinned=0` and `readme_stale=0`.
- `repokeeper.rejects_unpinned_and_corrupt` — an unrecorded `extra.txt` and a corrupted pinned `data/input.txt`; the gate must exit 1 with `unpinned:  1` and `mismatch:  1`.
- `repokeeper.accepts_clean_repo` — a clean mini-repository must exit 0 with `readme:    OK`.
- `hardcoded_nodes.rejects_constant_return` — `return True` (bypassed gate) and `return 0` (static threshold); the gate must exit 1 with two constant-return findings.
- `hardcoded_nodes.accepts_dynamic_surface` — input-derived verdicts and a clean Lean probe must exit 0 with `[AUDIT SUCCESS]`.

The mini-repositories are sealed by the real `repokeeper.py --reseal --root`; the receipt hashes the tree after any post-seal mutation.

**5. Receipt.**

`python tools/meta_audit/run_meta_audit.py` → exit 0; 19/19 cases PASS; engine canary PASS (`strict.accepts_clean`); `NOT_COVERED = 0`; all seven gate hashes pinned. `reports/meta_audit.json` canonical SHA-256 `279321717c95ad83131af43e6d5b77a5920de0825b1e6b5c15fbe9fb72af2fac` (raw `a9388fa51b2b84a791c4bac9aa49512e41a874079c4c64b60befa178a1420cb8`).

**6. Owner sign-off.**

The Owner approved Step 1 and directed this enactment on 2026-12-01: “Step 1 is approved. Proceed with Step 2 (Constitutional Amendment of `SOVEREIGNTY.md`).”

**Boundary #6 (recorded with this amendment).** The positive mini-ledgers are written by `repokeeper.py --reseal`, so they prove that the sealer and the verifiers agree, not that the digest algorithm matches an external specification. The negative cases mutate the tree after sealing, so rejection does not depend on the sealer being correct.

### Amendment A2 — Seal-line anchoring and witness-digest preservation (Owner-approved 2026-12-01)

**Rule IDs:** S6 (receipts over narratives), S8 (atomic seals), and §7 (meta-audit gate maintenance). This amendment fixes `mcp/t2n/core/repokeeper.py::_is_seal_line`, adds one regression case to the §7 meta-audit (19 → 20), and records the new receipt. It does not change the text of S4, S6, S8, or S9; it makes the existing rules effective for README prose that contains a digest.

**1. Rule IDs and exact old text.**

- `mcp/t2n/core/repokeeper.py`, `_is_seal_line`:
  ```python
  SEAL_CONTEXT = ("sha-256", "seal", "ledger signature", "manifest")

  def _is_seal_line(line: str) -> bool:
      lowered = line.lower()
      return any(marker in lowered for marker in SEAL_CONTEXT)
  ```
  The caller concatenated the digest line with the two lines above it, so any occurrence of the substring `seal` — including the verb `seals` — made every 64-hex token on that line eligible for rewriting.
- §6, S9 row: “**enforced** — 19 cases (18 control, 1 boundary) + engine canary PASS; 7/7 gates; `NOT_COVERED = 0` (Amendment A1)”
- §7: “It runs 19 cases (18 control, 1 boundary)”
- §10: “covering 19 cases (18 control, 1 boundary)” and “under Amendment A1 (§5)”

**2. New text.**

- `_is_seal_line` matches explicit anchors only:
  ```python
  SEAL_ANCHOR_RE = re.compile(
      r"(?i)(definitive\s+verified\s+ledger\s+signature"
      r"|^[ \t>*_`-]*manifest(?:\s+seal)?\s*(?:\(sha-?256\)|sha-?256)?\s*:"
      r"|^[ \t>*_`-]*manifest\b[^\n]{0,60}\blocked\b)"
  )

  def _is_seal_line(line: str) -> bool:
      return SEAL_ANCHOR_RE.search(line.strip()) is not None
  ```
  `seal_digests` and `sync_readme` now test the candidate line and its two predecessors independently through `_has_seal_anchor`, instead of concatenating them into one substring window.
- §6, S9 row: “**enforced** — 20 cases (19 control, 1 boundary) + engine canary PASS; 7/7 gates; `NOT_COVERED = 0` (Amendment A2)”
- §7: “It runs 20 cases (19 control, 1 boundary)”, with the new case named.
- §10: “covering 20 cases (19 control, 1 boundary)” and “under Amendments A1 and A2 (§5)”, with the new receipt digest.

**3. Reason.**

During the 100k certificate seal, a README sentence of the form “`…seals` the 273 Mordell-class primes … (witness digest `<64-hex>`) …” was silently rewritten: the old predicate saw the verb `seals` and replaced the witness digest with the manifest digest on the next reseal. The failure mode is the same class as the earlier “replace every 64-hex token” defect: a word in prose is not a seal declaration. The pre-fix and post-fix behaviors were measured on the same fixture: with the old predicate the suite is 19/20 and the new case fails with `prose witness digest was overwritten by reseal`; with the fix it is 20/20.

**4. Negative and positive fixture.**

- `repokeeper.preserves_witness_digest_on_prose_seals` (control) — a mini-repository `README.MD` contains (a) the prose line `This theorem seals the 273 witnesses (sha256: 0561f46a70ef94a08c5ea00ff19ec256f4e7f7a99d6a0925b820b334b1015a4f).` and (b) an explicit `**Definitive Verified Ledger Signature (SHA-256):**` anchor with a 64-zero placeholder. After `repokeeper.py --reseal --root`, the prose digest must remain `0561…`, the placeholder must be replaced, and the new seal must equal the manifest digest.
- Pre-fix control — the same fixture with the old predicate yields 19/20; the new case fails with the overwrite problem above.
- Fixture template: `tools/meta_audit/fixtures/repokeeper_witness_digest.md`, canonical SHA-256 `1cc190ed46e98d90b7c619e5583e5d7126c92922e2dfa096c2e4437c91280f5b`.

**5. Receipt.**

`python tools/meta_audit/run_meta_audit.py` → exit 0; 20/20 cases PASS; engine canary PASS (`strict.accepts_clean`); `NOT_COVERED = 0`; all seven gate hashes pinned. `reports/meta_audit.json` canonical SHA-256 `4cb840cf94bfdb60b258046b4358287775134efa417fbaf085933fb48b155c84` (raw `685bc70b923f2c0c4d4fb0b5adab72e2f182fb6e0af52a6b6fc1dbd165ee7369`). The pre-fix run was not committed; its failing receipt recorded 19/20 with the problem text above.

**6. Owner sign-off.**

The Owner authorized this enactment on 2026-12-01: “OWNER SIGN-OFF & CONSTITUTIONAL AMENDMENT A2 AUTHORIZATION: Proceed to fix the defect in `mcp/t2n/core/repokeeper.py::_is_seal_line` under `SOVEREIGNTY.md` §5 Amendment Protocol, expand the meta-audit suite to 20 cases, enact Amendment A2, and reseal the repository.”

**Boundary #7 (recorded with this amendment).** The predicate still treats a prose line that deliberately begins with `Manifest:` or the ledger-signature marker and carries an unrelated 64-hex token as a seal. The regression pins the ordinary verb-`seals` prose form, not adversarial phrasing that mimics the anchor. The post-check also computes the manifest digest with the same CRLF→LF convention as the sealer, so it proves README/sealer agreement, not an external digest specification.

---

## 6. Enforcement Map

This map is deliberately honest about what is automated and what is human-enforced. A “partial” status is not a waiver; it is a statement that the rule is not yet fully mechanized.

| Rule | Mechanism | Current status |
|---|---|---|
| S1 No self-issued PASS | kernel/solver exit codes, receipts, pre-commit, human review | **partial** — artifacts are checked; narrative can still overclaim |
| S2 Scope before proof | scope manifest, README boundaries, theorem audit | **partial** — scope is declared, not always machine-enforced |
| S3 Zero trust tokens | `gate_strict.py`, anti-circularity gate, pre-commit | **enforced** for the Lean surface |
| S4 Negative controls | `gate_selftest.py`; `tools/meta_audit/run_meta_audit.py` | **enforced** — 7/7 gates covered by isolated negative and positive fixtures; `NOT_COVERED = 0`; receipt `reports/meta_audit.json` (Amendment A1) |
| S5 Population-scoped metrics | report fields, meta-audit receipt, human review | **partial** — reports carry counts; summaries can conflate |
| S6 Receipts over narratives | seal pipeline, manifest verifier, pre-commit | **enforced** for files; **partial** for prose claims |
| S7 Open-problem quarantine | README boundaries, `FORMAL_*` declarations, human review | **human-enforced** |
| S8 Atomic seals | `seal_pipeline.py`, pre-commit, manifest verifier | **enforced** |
| S9 Meta-audit of gates | `tools/meta_audit/run_meta_audit.py` (20 cases + engine canary) | **enforced** — 20 cases (19 control, 1 boundary) + engine canary PASS; 7/7 gates; `NOT_COVERED = 0` (Amendment A2) |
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

The scope is the full gate suite, each with an isolated-fixture interface:

1. `tools/omega_audit/gate_strict.py` — trust tokens;
2. `tools/omega_audit/substantiveness_gate.py` — vacuous/trivial declarations;
3. `tools/readme_theorem_audit.py` — unresolved README identifiers;
4. `tools/readme_lean_audit.py` — unresolved README file citations;
5. `tools/omega_audit/manifest_verify.py` — ledger digests and completeness (`--root`);
6. `mcp/t2n/core/repokeeper.py --verify` — ledger and README seal (`--root`);
7. `tools/audit_hardcoded_nodes.py` — constant returns and static seals (`--root`, `--py-target`, `--lean-dir`).

The last three gates previously had no isolated-fixture interface and were recorded as `NOT_COVERED`. They now expose opt-in flags; their default invocations are unchanged, so production behavior is not altered by the fixture interface. No gate is recorded as `NOT_COVERED` (Amendment A1).

The driver is `tools/meta_audit/run_meta_audit.py`; its receipt is `reports/meta_audit.json`. It runs 20 cases (19 control, 1 boundary) across the seven gates above, plus an engine canary that inverts a passing case and injects an impossible token; the canary must detect both. Fixtures are stored as inert templates (`.lean.txt`, `.py.txt`, `.md`) under `tools/meta_audit/fixtures/`, materialized under `staging/meta_audit/runs/<id>/`, and deleted after the run, so no trust-token fixture is ever stored as a `.lean` file in the pinned tree. Mini-repositories are sealed by the real `repokeeper.py --reseal --root`, and the receipt hashes the tree after any post-seal mutation. The first run found a real gate defect (§8.6); the seal-line overwrite found during the 100k seal is §8.7; both defects are now regression cases.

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

### 8.7 The prose-`seals` overwrite

During the 100k certificate seal, `repokeeper.py::_is_seal_line` treated any 64-hex token within two lines of the substring `seal` as a manifest seal. A README sentence that said the theorem “seals the 273 … witnesses (sha256: …)” therefore had its witness digest replaced by the manifest digest on the next reseal. The fix anchors the predicate to explicit ledger/manifest markers (`SEAL_ANCHOR_RE`) and tests each context line separately. The regression case is `repokeeper.preserves_witness_digest_on_prose_seals`; against the old predicate it fails with `prose witness digest was overwritten by reseal` (19/20), and against the fix it passes (20/20).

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

This constitution is in force when it is sealed into `manifest.json` and the README carries the matching seal. The meta-audit receipt required by S4/S9 is `reports/meta_audit.json`; it exists with a `PASS` verdict covering 20 cases (19 control, 1 boundary) across seven gates, with the engine canary passing and `NOT_COVERED = 0`; its canonical SHA-256 is `4cb840cf94bfdb60b258046b4358287775134efa417fbaf085933fb48b155c84`. S4 and S9 are therefore `enforced` under Amendments A1 and A2 (§5). This promotion applies only to the gate suite enumerated in §7; it does not promote S1, S2, S5, S6, S7, or S10, and it does not change the mathematical status of any theorem. A `PASS` receipt is not a promotion of a rule's status; only an Owner-approved amendment is.
