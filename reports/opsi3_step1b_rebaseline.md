# Opsi 3 · Step 1B — Upstream re-baseline of the 234 Atlas-`unformalized` families

**Date:** 2026-12-01  
**Status:** analysis complete — **awaiting S10 sign-off**  
**Worktree:** `D:/Opencode AI Agent/Math 3.0 Tools` (HEAD `4363569`)  
**Changes made by this step:** one report (this file), one JSON partition receipt, and one digest manifest. **No `.lean` file, no `README.MD` row, no `manifest.json` entry has been written or modified.**

---

## 1. Verdict

The 2026-11-06 Atlas flags **234 of 373 families** as `unformalized`. Re-baselining those 234 against the **current upstream `lean/` tree** (toolchain `leanprover/lean4:v4.34.1`) gives a clean two-way split:

| Bucket | Families | Meaning |
|---|---:|---|
| **A — Unregistered upstream** | **105** | Upstream has a scope page (`lean/docs/NNN.md`), a comparator config, and a clean solution module that states the family's result. The paper is simply absent from `formalization.yaml`. |
| **B — Truly unformalized** | **129** | No scope page, no paper entry in `formalization.yaml`, and no upstream module stating the principal theorem. Some families have auxiliary/conditional reduction files, none of which proves the headline result. |
| **Total** | **234** | |

Three consequences drive the rest of this report:

1. **Option B was the right call.** Every candidate in the Step 1 dossier — **#189** (cycle–clique Ramsey), **#266** (MUBs six), **#161** (Sidorenko), and the dropped **#187** (Snaky) — is now in bucket A. Upstream already carries a complete comparator formalization for all four. Building them locally would have duplicated upstream work.
2. **There is a large registry gap.** 148 comparator formalizations belonging to 105 Atlas families are complete and clean, yet **none** of them appears in `formalization.yaml`. That is a registry/bookkeeping defect upstream, not a mathematical gap — and it is the single largest block of newly available formalizations.
3. **129 families remain genuinely open targets.** They are the hard tail of the corpus: no complete upstream proof exists. The best bounded target among them is **family #321, Wall's finite D(2) problem**, whose counterexample rests on an explicit finite Fox-matrix computation that is kernel-checkable today (Section 7).

**Recommended next move:** authorize family **#321** at the bounded scope of Section 7.3 (`FORMAL_FINITE_THEOREM`), leaving the topological Theorem 1.1 explicitly `OPEN` in this repository.

---

## 2. What exactly was compared

### 2.1 Inputs

| Input | Value | SHA-256 / note |
|---|---|---|
| Atlas snapshot | `reports/openai_math_verification_atlas.json`, generated 2026-11-06 | `830030ed12a196f67029da03b66d5f98933a1d0774321d9373d93438594e5b6f` |
| Upstream `formalization.yaml` (current `main`) | 173 sources · 200 main results · 189 comparator configs | `45319c4161637e6a9e5a627e2c6e865fe36c40aa3c69bf9d1b83d9c07660542a` |
| Upstream scope pages | 242 files `lean/docs/NNN.md`, 341 paper links | fetched 2026-12-01, 0 errors |
| Upstream comparator configs | 416 `ComparatorChallenges/*.json` | fetched 2026-12-01, 0 errors |
| Upstream Lean tree | 122,458 `.lean` files under `lean/OAI`, 416 under `lean/ComparatorChallenges` | sparse clone |
| Upstream commit | `12fe0796ed4adb4f4865a6a75056d62ee2de6244` (2026-10-11) | `https://github.com/hamzabellouch/math.git` |
| Upstream toolchain | `leanprover/lean4:v4.34.1` | |
| Local toolchain | `leanprover/lean4:v4.33.1` | **not the same version** — see §2.4 |

### 2.2 Mapping chain

There is no direct paper → Lean module edge in the upstream repository. The only per-paper index is the scope page, and the only per-result index is the comparator. The chain used here is therefore:

```text
Atlas family ── manuscript_dirs ──► preprints/<dir>/
             ── exact dir match ──► lean/docs/NNN.md        (upstream scope page)
             ── comparator links ─► ComparatorChallenges/<Name>.json
             ── solution_module ──► OAI/.../X.lean          (solution module)
             ── import closure ───► OAI/.../*.lean         (dependencies)
```

Exact matching is done on the paper-directory stem after stripping the trailing `-<Month>-<d>-<yyyy>` date. The 242 scope pages reference 341 paper directories; **all 341 resolve to an Atlas family** (0 orphans). 241 of the 373 Atlas families are covered by a scope page (136 formalized + 105 unformalized); one page, `docs/337.md`, links no preprint directory at all.

### 2.3 Rules applied

**(A) Unregistered upstream** requires all five:

- a `lean/docs/<index>.md` scope page that links the family's paper directory;
- at least one comparator on that page that resolves to an existing config;
- a `solution_module` that exists on disk and, after comment stripping, contains none of `sorry`, `sorryAx`, `admit`, `axiom`, `Abort`, `native_decide`, `implemented_by`;
- no OAI module in its transitive import closure contains any of those tokens (reverse-taint over 115,881 importing modules / 278,523 import edges);
- the paper directory is **absent** from `formalization.yaml` sources.

**(B) Truly unformalized** is the complement: no scope page and no `formalization.yaml` source. The report additionally records, for every such family, the nearest same-topic OAI directory found by a fuzzy name screen, and states the residual uncertainty explicitly (§5.3).

Token scanning is **comment-stripped**: `/- … -/` blocks and `--` lines are removed before the scan. This matters: four OAI files contain the word `axiom` in a docstring only (`Computability/MaxCut/Machines/Printer.lean`, `SetTheory/PartitionConsistency/Models/LocalRecords.lean`, `RepresentationTheory/RowColumn/HookModel.lean`, `AlgebraicTopology/CWComplex/CoverTopology.lean`). They are not `axiom` declarations.

The raw-text screen is much noisier than the code screen: 170 `OAI` files contain the English word `admit` and 111 contain `axiom`, and every one of those occurrences disappears under comment stripping (`admit_check.py` re-scanned all 170 files and found 0 surviving occurrences). `sorry`, `sorryAx`, `Abort`, `native_decide` and `implemented_by` have zero raw hits anywhere under `OAI/`.

### 2.4 What this is not

This is a **textual screen, not a build**. Nothing in this report was compiled:

- upstream pins Lean `v4.34.1`; this repository pins `v4.33.1`;
- no `lake build`, no `lean` invocation, and no Comparator run was performed against upstream;
- `formalization.yaml` itself declares `review.status: unchecked` (Atlas transcription);
- the fuzzy topic-directory screen is a *heuristic* and is reported as such, never as an attribution.

Every count below is reproducible from the receipt `reports/opsi3_step1b_partition.json` (per-family rows, evidence fields, docs pages, comparators, modules).

---

## 3. Partition result

### 3.1 Headline numbers

| Quantity | Value |
|---|---:|
| Families in the Atlas | 373 |
| Formalized in the Atlas | 139 |
| Unformalized in the Atlas | 234 |
| → Unregistered upstream (bucket A) | **105** |
| → Truly unformalized (bucket B) | **129** |
| Comparator formalizations in bucket A | 148 refs / 147 distinct modules |
| Bucket A formalizations registered in `formalization.yaml` | **0** |
| Comparator configs in bucket A that are endpoint- and closure-clean | **148 / 148** |

### 3.2 Independent cross-checks

| Check | Result |
|---|---|
| Registry arithmetic | 416 config files on disk = 189 registered + 227 unregistered. The Atlas snapshot independently reports 227 unreferenced configs. **Exact agreement.** |
| Solution-module existence | 416 / 416 solution modules exist on disk. |
| Endpoint placeholder scan | 416 / 416 solution modules are clean after comment stripping. |
| Comparator theorem names | 201 / 201 `theorem_names` on the 148 bucket-A configs resolve textually to a declaration in the solution module or its OAI import closure (name match, not a type check). |
| Import-closure taint | 0 OAI modules transitively import a dirty module; the 416 dirty modules are exactly the 416 `ComparatorChallenges/*.lean` **statement stubs** (which carry `sorry` by design). |
| OAI placeholder scan | 0 of 122,458 `OAI/**/*.lean` files contain `sorry`, `sorryAx`, `admit`, `axiom`, `Abort`, `native_decide` or `implemented_by` in code (comment-stripped). Raw-text noise for the same tokens is quantified in §2.3. |
| Scope-page orphans | 0 of 341 paper links point outside the Atlas. |
| Registry drift | Snapshot 176 sources / 208 results / 192 referenced configs → current 173 / 200 / 189. Exactly 3 sources, 8 main results and 3 configs are no longer present. The three Atlas-formalized families no longer in the registry are **#32, #79, #378** (§3.4). |

### 3.3 Why the split is not an artifact of the scope pages

The scope pages are upstream's own per-paper formalization statements. They are strictly *broader* than the registry (341 paper links vs 173 registered sources), so they cannot be dismissed as merely the registry restated. Conversely, they cover 241 of 373 families, so the 129 families in bucket B are not "whatever the docs happened to skip" in a random sense: they are precisely the families for which upstream has **not** published a scope statement, **and** for which no paper entry exists in `formalization.yaml`.

The remaining uncertainty is whether upstream might have a complete but *undocumented and unregistered* module for one of the 129. §5.3 quantifies and bounds that risk.

### 3.4 Side finding — three families dropped out of the registry

Families **#32** (rational Hodge for CM abelian varieties), **#79** (local smoothing for the Euclidean wave equation) and **#378** (disproof of ETH) are marked `formalized` by the 2026-11-06 Atlas but have **no source entry** in the current `formalization.yaml` and no scope page. Their comparator configs are also gone: the snapshot's comparator audit lists `ComparatorChallenges/HodgeConjectureCMAbelianVarieties/main.json` for #32, no such directory exists now, and none of the 416 current configs has a name containing `Hodge`, `ETH` or `Smoothing`. This is the exact 3-source shrinkage noted above. It is worth an explicit owner decision later (restore, or record as withdrawn); it does not affect the 234.

---

## 4. Bucket A — 105 unregistered-upstream families

### 4.1 What the evidence looks like

Family **#189** (`Cycle–clique Ramsey numbers`) is representative:

```text
docs/189.md
  → preprints/Cycle-clique-Ramsey-numbers-September-25-2026/
  → ComparatorChallenges/CycleCliqueRamsey.json
  → solution_module = OAI.Combinatorics.Ramsey.CycleClique.Main
  → endpoint clean (0 placeholders), closure clean (0 tainted imports)
  → absent from formalization.yaml
```

The scope page itself states the formalized range: `R(C_m,K_n) = (m-1)(n-1)+1` for all `m ≥ n ≥ 3` except `(3,3)`, where `R(C_3,K_3)=6`. That is a complete statement of the paper's main theorem, not a reduction. **#189 is exactly what Option B was designed to detect.**

### 4.2 Distribution

| Comparators on the family's scope page | Families |
|---|---:|
| 1 | 78 |
| 2 | 18 |
| 3 | 4 |
| 4 | 4 |
| 6 | 1 |

The 148 comparators resolve to 147 distinct solution modules: family **#376** has six comparators but five modules, because `BalancedThreeStack` and `ForcedNavierStokesComputation` are both proved by `OAI.MathematicalPhysics.NavierStokes.BalancedTransport.MainResult`. No module is shared across families.

### 4.3 The registry gap is the actionable finding

These 105 families are **not** a formalization task. They are a *registration* task: the Lean work already exists upstream, is placeholder-free at the textual level, and is absent from `formalization.yaml`. If the goal is to raise the Atlas's formalized count honestly, the cheapest correct action is to reconcile the upstream registry (or to re-run the Atlas against the current tree), not to re-prove these results locally.

Full evidence for every row: `reports/opsi3_step1b_partition.json`, field `bucket = UNREGISTERED_UPSTREAM`.

---

## 5. Bucket B — 129 truly unformalized families

### 5.1 Evidence standard

A family is in bucket B only if: no scope page, no `formalization.yaml` source, and no upstream module that states the family's principal theorem. The third condition is the only non-mechanical one, and it is supported by two independent screens:

- **Path screen.** Every family stem/title is matched against the 550 top-level OAI topic directories and 122,458 module paths by IDF-weighted token overlap.
- **Content screen.** The 416 comparator solution modules and their full OAI import closures are scanned for placeholders; none of the bucket-B families appears in that set.

### 5.2 The nine families with no same-topic directory at all

`#18` Margulis–Platonov · `#31` Uchida · `#38` Fujita freeness · `#44` equivariant Hikita · `#67` Campana–Peternell in dimension six · `#136` quasilinear PCP for PPAD · `#259` a group without fixed price · `#321` Wall's finite `D(2)` problem · `#375` De Giorgi in dimension eight.

These are the highest-confidence bucket-B entries: the fuzzy screen finds no OAI directory whose name shares a distinctive token with the paper.

### 5.3 Residual uncertainty (stated, not hidden)

- 120 of the 129 families have *some* fuzzy same-topic OAI directory at score > 0 (85 at score ≥ 0.5).
- Manual inspection of the highest-scoring matches shows that the matched artifacts are **conditional reductions or belong to different papers**. Examples:
  - `#340` → `OAI/Geometry/NearbyLagrangian/`: 93 files, but `MainReduction.main_reduction` takes `KernelFamilyGoal` and `OneCriticalTubeNullityGoal` as hypotheses; it is explicitly a *conditional reduction*.
  - `#332` → `OAI/Analysis/LipschitzHilbert/`: `main_of_three_published_inputs (hVariation : LepingleInput) (hLL : LaceyLiInput) …` — conditional on three published inputs.
  - `#171` → parent directory `OAI/Combinatorics/Ramsey/` (nearest name `SharpRamsey`, 0.68): its `Hypercube.lean` contains `large_cube_of_not_linear (hnot : ¬ ∃ C, …)` and `counterexample_sequence_of_not_linear` — the contrapositive reduction, not the paper's linear upper bound.
  - `#51`/`#338` both match the single `OAI/Geometry/Kahler/` directory; only one of them can own it.
  - `#164` matches `OAI/Analysis/ProductSpaces/` (a Gaussian/product-measure analysis paper), not Hindman's theorem.
- Therefore the bucket-B label means: **no complete, principal-theorem module was found by the screens**. It does not mean "upstream has never written a file about this topic". A build-level attribution would require a paper→module map that upstream does not maintain.

### 5.4 The 129 families

The `fuzzy dir` column is the nearest OAI directory by name only (score), shown for ≥ 0.5. **It is not an attribution.**

| # | Family | fuzzy dir (score) — not an attribution |
|---:|---|---|
| 1 | Milne’s rationality conjecture and algebraic specialization. | `CharacterVarieties` (0.54) |
| 2 | The full BSD formula from low Selmer corank. | — |
| 4 | Hilbert’s tenth problem over ℚ. | — |
| 6 | Goldfeld’s conjecture: densities and mean analytic rank. | `RankMatching` (0.52) |
| 10 | Unrestricted pro-modularity at the prime two. | — |
| 11 | Prime-factor statistics of $`p-1`$. | `TotientFibers` (0.66) |
| 14 | Restricted geometric Langlands, global Arthur enhancements, and generic Ramanujan. | — |
| 16 | Zilber–Pink in abelian varieties and the Siegel threefold. | `DivisionRing` (0.62) |
| 18 | The Margulis–Platonov conjecture over global fields. | — |
| 19 | The local p-adic section conjecture and global consequences. | `SectionFields` (0.63) |
| 22 | The weak inhomogeneous Duffin–Schaeffer conjecture. | `DuffinSchaeffer` (0.76) |
| 29 | Primitive roots for every admissible integer base. | — |
| 30 | Modularity of elliptic curves over imaginary quadratic fields. | — |
| 31 | Uchida’s conjecture for open homomorphisms of Galois groups. | — |
| 34 | Log abundance for compact Kähler spaces under logarithmic Iitaka subadditivity. | `NefAdjoint` (0.61) |
| 35 | Log-canonical threefold abundance in numerical dimension one. | `NumericalDimension` (0.64) |
| 36 | Numerical semiampleness and generalized minimal models. | `NefAdjoint` (0.64) |
| 37 | The ordinary-double-point volume gap. | — |
| 38 | Fujita’s freeness conjecture. | — |
| 40 | Bloch’s conjecture for complex surfaces. | — |
| 41 | Hyperkähler SYZ and projective-space bases. | — |
| 42 | Oka classification for minimal compact complex surfaces: Kodaira dimension zero and cla… | — |
| 43 | P = W for fixed-determinant SLn moduli spaces. | `RankMatching` (0.53) |
| 44 | The equivariant cohomological Hikita conjecture. | — |
| 46 | Shafarevich counterexamples in dimension two and with large fundamental group. | `UniversalGroup` (0.64) |
| 48 | A characteristic-zero counterexample to Lipman–Zariski. | — |
| 51 | Kobayashi’s canonical-ampleness conjecture. | `Kahler` (0.66) |
| 53 | A counterexample to Pixton completeness in Chow. | `PerfectCompleteness` (0.56) |
| 54 | Irrational cubic fourfolds with Hodge-theoretic and categorical K3 associations. | — |
| 55 | Gepner symmetry and large-volume stability on threefolds. | `Stability` (0.63) |
| 56 | Termination of projective and Kähler fourfold minimal model programs. | `Kahler` (0.62) |
| 57 | Fundamental groups of special complex varieties and root orbifolds. | `Kahler` (0.62) |
| 59 | Counterexamples to Zariski’s multiplicity conjecture. | `HypersurfaceGerms` (0.68) |
| 60 | The Global Spherical Shell conjecture. | `SphericalField` (0.67) |
| 62 | Projective contact classification and the LeBrun–Salamon conjecture. | — |
| 63 | The generalized Mukai conjecture. | — |
| 64 | Topological triviality of μ-constant surface singularities. | — |
| 65 | Virasoro constraints for complete intersections and projective-bundle towers. | — |
| 67 | The Campana–Peternell conjecture in dimension six. | — |
| 68 | Anticanonical nonvanishing in every dimension. | `Torus` (0.62) |
| 69 | Global quantum geometric Langlands at irrational level. | `Quantum` (0.66) |
| 74 | Kakeya in three and four dimensions. | `Kakeya` (0.64) |
| 77 | Fourier restriction for positively curved surfaces. | `FourierExtension` (0.66) |
| 78 | The three-dimensional Bochner–Riesz conjecture. | — |
| 80 | The exact Sobolev endpoint for Schrödinger convergence. | `PlanarEndpoint` (0.67) |
| 86 | An L3 bound for the trilinear Hilbert transform. | `FourierTransform` (0.53) |
| 93 | Dimension-free logarithmic Sobolev inequality for subgaussian log-concave measures. | `LogConcave` (0.71) |
| 101 | The sharp simplex conjecture for isotropic constants. | `EntropyCounterexample` (0.67) |
| 109 | Integer multiplication below $`n\log n`$. | `MatrixMultiplication` (0.70) |
| 120 | Almost-linear-time exact matching and prescribed-degree factors in general graphs. | `FiniteFactor` (0.64) |
| 136 | A quasilinear PCP theorem for PPAD. | — |
| 138 | Subset Sum in $`O(2^{0.49n})`$ time. | `LowSpaceSubsetSum` (0.75) |
| 141 | Existential–universal real sentences in the counting hierarchy. | `UniversalGroup` (0.66) |
| 142 | Deterministic polynomial factorization over prime fields. | `DeterministicSum` (0.50) |
| 147 | The near-boundary Birkhoff conjecture. | `TriangleBilliards` (0.54) |
| 153 | Arithmetic classification and non-Pisot singularity for Bernoulli convolutions. | — |
| 154 | Pointwise multiple ergodic averages for mixing transformations. | `MultipleMixing` (0.65) |
| 164 | Hindman’s finite sums and products conjecture. | `ProductSpaces` (0.65) |
| 166 | The higher-dimensional Erdős distinct-distances conjecture. | `Distances` (0.71) |
| 171 | The hypercube Ramsey conjecture. | `SharpRamsey` (0.68) |
| 178 | Deterministic nonbipartite Ramanujan graphs in every fixed degree. | — |
| 193 | Serre’s intersection-multiplicity conjecture. | `Multiplicity` (0.68) |
| 200 | Eisenbud–Green–Harris and lex-plus-powers. | `DivisionRing` (0.63) |
| 201 | A counterexample to Kurosh’s division-ring problem. | `Kurosh` (0.73) |
| 202 | The blockwise Alperin weight conjecture. | `AlperinWeights` (0.63) |
| 203 | Donovan's conjecture over fields and complete mixed-characteristic DVRs. | `Integral` (0.62) |
| 204 | Tensor saturation for even spin groups. | `Tensor` (0.70) |
| 208 | Finite symmetric tensor categories and the Verlinde tower. | `Tensor` (0.64) |
| 209 | Integral counterexamples to Gersten’s conjecture. | `Integral` (0.68) |
| 216 | Critical and near-critical XY scaling and BKT universality. | `MatrixScaling` (0.62) |
| 217 | The low-temperature Sherrington–Kirkpatrick fluctuation law. | — |
| 219 | GOE bulk universality for regular graphs with weak Anderson disorder. | `Anderson` (0.64) |
| 223 | Random-cluster interfaces: critical, disordered, thermal, and natural-time scaling. | `Limits` (0.62) |
| 224 | Critical and quenched near-critical universality for Poisson–Voronoi percolation. | `CriticalPercolation` (0.66) |
| 225 | Gaussian free field limits throughout the balanced six-vertex regime. | `Limits` (0.66) |
| 226 | The double-dimer loop ensemble converges to CLE4. | `PlaneCurves` (0.63) |
| 232 | Gaussian fields and interfaces for triangular-lattice Lipschitz heights. | `LipschitzFree` (0.64) |
| 233 | The joint critical Ashkin–Teller current limit. | `MatrixScaling` (0.65) |
| 239 | Sharp singularity rates for symmetric random sign matrices. | — |
| 258 | Gersten’s conjecture and virtual compact specialness of one-relator groups. | `HyperbolicGroups` (0.64) |
| 259 | A group without fixed price. | — |
| 264 | Strong cosmic censorship near two-ended Kerr data. | — |
| 265 | Area laws and tensor networks for two-dimensional gapped systems. | `TensorNetwork` (0.64) |
| 268 | The spin-one Haldane gap. | `PeriodicGroups` (0.65) |
| 270 | Threshold and positive-energy bound states of the BFSS matrix model. | `SharpThreshold` (0.63) |
| 278 | Failure of Kohn–Sham ensemble representation. | `MatrixState` (0.64) |
| 282 | From scale symmetry to local conformal symmetry in four-dimensional QFT. | `Quantum` (0.64) |
| 283 | Polynomial-time unitary synthesis from a Boolean oracle. | `Unitary` (0.67) |
| 284 | The optimal quartic separation between randomized and quantum queries. | `Quantum` (0.64) |
| 285 | Counterexamples to Baum–Connes and Kadison–Kaplansky. | `Kaplansky` (0.63) |
| 286 | Rigidity and arithmetic of lattice von Neumann algebras. | `StableGraphs` (0.62) |
| 300 | Approximation and quadratic strong-operator paving. | — |
| 302 | Radius of comparison equals half the mean dimension. | `ProductSpaces` (0.63) |
| 304 | The Hilbert–Smith conjecture in every dimension. | — |
| 305 | Four-dimensional disk embedding and Wall's conjecture. | `MarkedTensor` (0.67) |
| 306 | The purely cosmetic surgery conjecture. | — |
| 308 | Finite Smith–Toda complexes at every height. | — |
| 309 | The Kervaire invariant problem at the prime three. | `Kervaire` (0.70) |
| 310 | Quillen's conjecture in rational homology. | — |
| 311 | The Hovey–Strickland and Chai conjectures. | `Tensor` (0.63) |
| 313 | Finite generation for the $`K(n)`$-local sphere. | — |
| 314 | Cyclic length and chromatic fixed-point loss. | `Chromatic` (0.67) |
| 315 | The four-dimensional Singer conjecture. | — |
| 316 | Curtis’s conjecture. | `StableGraphs` (0.66) |
| 318 | Chromatic splitting: filtrations and counterexamples. | `FiniteKernel` (0.61) |
| 319 | Counterexamples to finite generation at chromatic height two. | `Chromatic` (0.67) |
| 320 | Nonhomeomorphic closed aspherical four-manifolds. | `Homotopy` (0.67) |
| 321 | A counterexample to Wall's finite D(2) problem. | — |
| 332 | Metric Markov cotype of ℓ1 and Hilbert-space Lipschitz extension. | `LipschitzHilbert` (0.70) |
| 335 | Gromov’s integral scalar-curvature bound for simplicial volume. | `Simplicial` (0.63) |
| 336 | Spectral scalar curvature, Urysohn width, and macroscopic dimension. | — |
| 337 | Sharp Cartan–Hadamard isoperimetry and rigidity. | `Hadamard` (0.66) |
| 338 | Yau's uniformization conjecture. | `Kahler` (0.67) |
| 339 | Katok's entropy rigidity conjecture. | `NegativeCurvature` (0.70) |
| 340 | A counterexample to the nearby Lagrangian conjecture. | `NearbyLagrangian` (1.00) |
| 341 | Donaldson's hypersymplectic deformation conjecture. | — |
| 344 | The metric Blaschke conjecture. | `MetricEntropy` (0.56) |
| 345 | Infinitely many closed geodesics on Riemannian spheres and closed three-manifolds. | `Riemannian` (0.64) |
| 346 | Sharp singular-set bounds for stationary integral varifolds. | `Varifold` (0.64) |
| 349 | The Solomon–Yau least-volume conjecture. | — |
| 351 | Scalar curvature and finite-time Ricci-flow singularities. | `PathSelection` (0.64) |
| 352 | A finite-time singularity of Calabi flow. | — |
| 355 | Unique tangent flows at the first surface singularity. | — |
| 357 | Bi-Lipschitz coordinates at every regular RCD point. | `RCD` (0.64) |
| 364 | Kinetic limits and fluctuations over the Boltzmann lifespan. | `Limits` (0.65) |
| 366 | The planar Mumford–Shah regularity conjecture and local weak-L4 gradient bounds. | `MumfordShah` (0.67) |
| 368 | The three-dimensional Ball–Evans approximation problem. | — |
| 375 | De Giorgi's conjecture in dimension eight. | — |
| 377 | Interior $`C^{1,\alpha}`$ regularity for infinity-harmonic functions. | `OInfinity` (0.67) |

---

## 6. Ranking the 129

### 6.1 Rubric

Each candidate is scored 0–3 on three axes:

| Axis | 0 | 3 |
|---|---|---|
| **U — unformalized-ness** | registered upstream | no upstream artifact at all |
| **M — Mathlib proximity** | needs theories absent from Mathlib | finite algebra / `SimpleGraph` / `Matrix` |
| **S — bounded-scope kernel-checkability** | no self-contained finite statement | one explicit certificate provable in a single file |

### 6.2 Score table

| Rank | Family | U | M | S | Total | Bounded scope available today? |
|---:|---|---:|---:|---:|---:|---|
| **1** | **#321** Wall's finite `D(2)` problem | 3 | 2 | 3 | **8** | Yes — the 4×5 evaluated Fox matrix and its nonsingular minor |
| **2** | **#171** The hypercube Ramsey conjecture | 2 | 3 | 2 | **7** | Partly — the classical two-block lower bound `R(Q_n) ≥ 3·2^{n−1} − 1` is **not** in upstream; the linear upper bound is not reachable soon |
| **3** | **#178** Deterministic nonbipartite Ramanujan graphs | 3 | 2 | 2 | **7** | Partly — one explicit Ramanujan graph (Petersen, `d = 3`) via an exact characteristic-polynomial certificate |
| 4 | #200 Artinian lex-plus-powers | 3 | 1 | 1 | 5 | No — needs graded Tor/Betti infrastructure absent from Mathlib |
| 5 | #202 Blockwise Alperin weight conjecture | 3 | 1 | 1 | 5 | No — needs block/defect-group/weight theory |

### 6.3 Why #321 is #1

- **No upstream artifact at all** — one of the nine families with no same-topic OAI directory; no scope page; no registry entry; no token hit for `D(2)`/`plus construction` anywhere in `OAI/`.
- **The paper's own proof contains a finite certificate that is already fully explicit**: the four rows of the evaluated Fox matrix, and the `(x₁, a₁, x₂, s)` minor with determinant `−4(1−ζ²) ≠ 0`.
- **The certificate is exactly the kind of object this repository already seals** — a concrete matrix identity over an explicit ring, checkable by `norm_num` / `linear_combination` with the axiom footprint `[propext, Classical.choice, Quot.sound]`.
- **The scope boundary is unambiguous**: the matrix computation is `FORMAL_FINITE_THEOREM`; the topological conclusion of Theorem 1.1 stays `OPEN` here.

### 6.4 Why not the others

- **#171** is attractive (closest to Mathlib) but upstream already ships `Hypercube.lean` with a conditional reduction and the trivial bounds `2^n ≤ R(Q_n) ≤ 2^{2^{n+1}}`. Any bounded contribution would sit next to an existing module and would be the *classical* lower bound, not the paper's upper bound.
- **#178** needs spectral graph theory that Mathlib does not yet package; a single graph instance is honest but small relative to the paper's all-`d` algorithmic theorem.
- **#200, #202, #204, #208, #309, #310, #316, #318, #319** all require theories (graded Tor, block theory, tensor categories, chromatic homotopy, poset homology) that are absent or thin in Mathlib; a one-cycle artifact would be definitional scaffolding, not a theorem.
- **#22, #29, #166, #375, #377** are deep analysis/number theory; no bounded kernel-checkable core is visible without a large new library.

---

## 7. Candidate #1 — dossier for family #321

### 7.1 The paper

- **Family:** #321
- **Title:** *A counterexample to Wall's finite D(2) problem*
- **Manuscript:** `preprints/A-Counterexample-to-Walls-D2-Problem-October-6-2026/`
- **Theorem 1.1 (paper):** there is a finite connected 3-dimensional CW complex `X` with `H_i(X̃; ℤ) = 0` for `i > 2` and `H³(X; M) = 0` for every `ℤ[π₁(X)]`-module `M`, but `X` is not homotopy equivalent to any finite CW complex of dimension ≤ 2.
- **Proof shape:** (i) a tower obstruction for rank-one local systems on finite 2-complexes; (ii) a finite plus construction; (iii) an explicit 5-generator, 4-relator presentation, a perfect normal subgroup `K = ⟨⟨x₁², x₂³⟩⟩`, and a character `ρ` with `ρ(x₁) = −1`; (iv) the exact 4×5 twisted boundary matrix.

### 7.2 The finite core

The presentation is

```text
P = ⟨ x₁, a₁, x₂, a₂, s |  x₁a₁x₁⁻¹ = a₁⁴,  x₂a₂x₂⁻¹ = a₂³,
                            x₁ = a₂¹³,      s x₂ s⁻¹ = a₁⁵  ⟩
```

With `ζ` a primitive cube root of unity, the character is

```text
ρ(x₁) = −1,  ρ(a₁) = ζ,  ρ(x₂) = ζ²,  ρ(a₂) = −1,  ρ(s) = 1.
```

Ordering the five edges `x₁, a₁, x₂, a₂, s`, the evaluated Fox matrix is

```text
        ⎛ 1−ζ   −2    0    0      0    ⎞
    D = ⎜  0     0    2   ζ²−1    0    ⎟
        ⎜  1     0    0   −1      0    ⎟
        ⎝  0  −(1+ζ)  1    0    1−ζ²  ⎠
```

and the `(x₁, a₁, x₂, s)` minor has determinant `−4(1−ζ²) ≠ 0`. Four independent rows in a 4×5 matrix give `rank D = 4`. The twisted second boundary is the transpose `∂₂ = Dᵀ : ℂ⁴ → ℂ⁵` (one coordinate per 2-cell, one per edge), and `rank D = 4` is exactly `ker ∂₂ = 0`. Since `B` has no 3-cells, `H₂(B; L_ρ) = ker ∂₂ = 0`. This is the paper's `lem:twisted-vanishing`, and it is a finite algebraic identity.

Independent check (SymPy, outside Lean): `det = 4ζ² − 4 = −4(1−ζ²)`; `rank D = 4`; at a numerical primitive root the determinant is nonzero. This is a *sanity check on the transcription*, not a verification claim.

### 7.3 Proposed Lean 4 scope and exact signatures

**File:** `lean/spec_v4/certificates/WallD2_FoxCertificate.lean`  
**Namespace:** `Math30.Certificates.WallD2`  
**Scope:** `FORMAL_FINITE_THEOREM` — the evaluated Fox matrix, its minor determinant identity, the nonvanishing of that determinant, injectivity of the twisted boundary, and the `H₀`-vanishing lemma.  
**Explicitly out of scope:** perfectness of `K`, the finite plus construction, the tower obstruction, and Theorem 1.1 itself. Those remain `OPEN` in this repository.

```lean
import Mathlib.Data.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# WallD2_FoxCertificate.lean — the finite Fox-matrix certificate for
# Wall's finite D(2) problem (Atlas family 321)

## Epistemic Boundary: FORMAL_FINITE_THEOREM
Scope: the evaluated Fox matrix `D(ζ)` of the four relators of the
five-generator presentation, and the non-vanishing of its
`(x₁, a₁, x₂, s)` minor (paper, `lem:twisted-vanishing`).
The topological conclusion of Theorem 1.1 is **not** formalized here
and remains OPEN in this repository.
-/

namespace Math30.Certificates.WallD2

open Matrix

/-- A primitive cube root of unity. -/
structure PrimitiveCubeRoot where
  z : ℂ
  root : z ^ 2 + z + 1 = 0
  ne_one : z ≠ 1

/-- Evaluated Fox matrix of the four relators, edges ordered
`x₁, a₁, x₂, a₂, s` (paper, `eq:fox-matrix`). -/
def foxMatrix (ζ : ℂ) : Matrix (Fin 4) (Fin 5) ℂ :=
  !![1 - ζ, -2, 0, 0, 0;
     0, 0, 2, ζ ^ 2 - 1, 0;
     1, 0, 0, -1, 0;
     0, -(1 + ζ), 1, 0, 1 - ζ ^ 2]

/-- The `(x₁, a₁, x₂, s)` minor of `foxMatrix`. -/
def foxMinor (ζ : ℂ) : Matrix (Fin 4) (Fin 4) ℂ :=
  !![1 - ζ, -2, 0, 0;
     0, 0, 2, 0;
     1, 0, 0, 0;
     0, -(1 + ζ), 1, 1 - ζ ^ 2]

/-- Determinant of the `(x₁, a₁, x₂, s)` minor (paper, `eq:nonzero-minor`). -/
theorem foxMinor_det (ζ : ℂ) :
    (foxMinor ζ).det = -4 * (1 - ζ ^ 2)

/-- The minor is nonsingular at a primitive cube root of unity. -/
theorem foxMinor_det_ne_zero (ζ : ℂ) (hζ : ζ ^ 2 + ζ + 1 = 0)
    (h1 : ζ ≠ 1) : (foxMinor ζ).det ≠ 0

/-- The four rows of `D(ζ)` are linearly independent. -/
theorem foxMatrix_rows_linearIndependent (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    LinearIndependent ℂ (fun i : Fin 4 => (foxMatrix ζ).row i)

/-- The twisted second boundary `∂₂ = D(ζ)ᵀ : ℂ⁴ → ℂ⁵` is injective,
i.e. `H₂(B; L_ρ) = 0` for the presentation 2-complex. -/
theorem twisted_boundary_injective (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    Function.Injective (fun v : Fin 4 → ℂ => Matrix.vecMul v (foxMatrix ζ))

/-- Nontrivial monodromy forces `H₀ = 0`: the augmentation ideal
generated by `ρ(g) − 1` is the whole coefficient ring. -/
theorem h0_vanishes {G : Type*} [Group G] (ρ : G →* ℂˣ) (x : G)
    (hx : (ρ x : ℂ) = -1) :
    Submodule.span ℂ (Set.range fun g : G => ((ρ g : ℂˣ) : ℂ) - 1) = ⊤

/-- The four relators hold under the character of `eq:character`:
`ρ(x₁) = −1`, `ρ(a₁) = ζ`, `ρ(x₂) = ζ²`, `ρ(a₂) = −1`, `ρ(s) = 1`. -/
theorem character_respects_relators (ζ : ℂ) (hζ : ζ ^ 2 + ζ + 1 = 0) :
    ζ ^ 4 = ζ ∧ (-1 : ℂ) ^ 3 = -1 ∧ (-1 : ℂ) ^ 13 = -1
      ∧ ζ ^ 5 = ζ ^ 2

end Math30.Certificates.WallD2
```

The declarations above are **signatures with proof bodies deliberately omitted** — this dossier does not pretend to contain a compiling file. Intended proof routes, to be implemented and checked one at a time in Step 2:

- `foxMinor_det` — explicit 4×4 Laplace/Fox expansion; the identity `det = −4(1−ζ²)` is exact and holds for every `ζ`, with no use of `ζ² + ζ + 1 = 0`.
- `foxMinor_det_ne_zero` — if `ζ² = 1` and `ζ² + ζ + 1 = 0`, then `ζ = −2` and `4 = 1`, a contradiction. `h1 : ζ ≠ 1` is carried for the semantic reading of “primitive”, not needed by the algebra.
- `foxMatrix_rows_linearIndependent` — if `∑ cᵢ • rowᵢ = 0`, restrict the identity to columns `0, 1, 2, 4`; this is the row-vector equation `cᵀ * foxMinor ζ = 0`, and the nonzero determinant forces `c = 0`.
- `twisted_boundary_injective` — `Matrix.vecMul v D` is, by definition, the row-vector product `vᵀ * D`; injectivity is the row-independence lemma read in that orientation.
- `character_respects_relators` — `ζ ^ 3 = 1` follows from `hζ`, which gives both `ζ ^ 4 = ζ` and `ζ ^ 5 = ζ ^ 2`; the other two conjuncts are `norm_num`.
- `h0_vanishes` — `ρ x − 1 = −2` is a unit, so the span is `⊤`.

Two orientation traps are called out because an earlier draft of this dossier had them wrong: `foxMatrix` is 4×5 with **rows** indexed by relators, so `Matrix.mulVecLin (foxMatrix ζ)` has a 1-dimensional kernel for dimension reasons; the injective map is the transpose `v ↦ Matrix.vecMul v (foxMatrix ζ)`. Likewise the fourth character check is `ζ ^ 5 = ζ ^ 2` (`s x₂ s⁻¹ = a₁⁵`), not `(ζ ^ 2) ^ 5 = ζ ^ 2`.

Nothing here is claimed verified until `lake env lean` returns exit 0 with a clean `#print axioms`. Mathlib lemma names (`Matrix.det_fin_four`, the row-independence lemmas, the `Matrix.vecMul` rewrites) are to be pinned at Step 2 against the local `v4.33.1` toolchain, not assumed here.

### 7.4 Why this is a real contribution, not a toy

- The matrix is not an arbitrary 4×4 determinant: it is the **complete twisted chain complex** of the presentation 2-complex. Proving `rank D = 4`, equivalently `ker Dᵀ = 0`, is exactly the statement `H₂(B; L_ρ) = 0`, which is the input to the tower obstruction.
- The `H₀` lemma is the second half of the local-system vanishing package, and it is stated for an arbitrary group and character — reusable beyond this paper.
- The character-relation lemma is the finite verification that `ρ` descends to `G`; without it the matrix entries are unjustified.
- The companion stretch goal — **perfectness of `K`** (`lem:perfect`) — is a genuine group-ring argument. Its Lean form would be a statement about `Abelianization (Subgroup.normalClosure {x₁², x₂³})` for the presented group `P`, using the coprime-exponent identities `4² − 1 = 15 = 3·5` and `3³ − 1 = 26 = 2·13`. It is deliberately **not** in the first file.

### 7.5 Epistemic boundary

```text
CLAIM:      The evaluated Fox matrix of the Wall-D(2) presentation has
            a nonsingular (x₁,a₁,x₂,s) minor; hence its four rows are
            linearly independent, the twisted second boundary Dᵀ is
            injective, and H₂(B; L_ρ) = 0.
SCOPE:      FORMAL_FINITE_THEOREM
COMMAND:    lake env lean spec_v4/certificates/WallD2_FoxCertificate.lean
EXIT:       <to be produced in Step 2; not yet run>
RECEIPT:    <to be produced in Step 2>
AXIOMS:     expected [propext, Classical.choice, Quot.sound]
POPULATION: the single matrix D(ζ) and its 4×4 minor; ζ with ζ²+ζ+1 = 0, ζ ≠ 1
BOUNDARY:   Theorem 1.1 (no finite 2-dimensional model), the perfectness of K,
            the plus construction, and the tower obstruction remain OPEN here.
```

### 7.6 Risks

| Risk | Mitigation |
|---|---|
| Mathlib API drift (`Matrix.det_fin_four`, row-independence lemmas, `Matrix.vecMul` rewrites) | Step 2 begins by compiling the definitions alone, then the determinant identity, then the linear-algebra corollaries. |
| Matrix orientation | `foxMatrix` is 4×5; injectivity is stated for `v ↦ Matrix.vecMul v (foxMatrix ζ)` (`Dᵀ : ℂ⁴ → ℂ⁵`). The untransposed `Matrix.mulVecLin` has a 1-dimensional kernel by rank–nullity and is **not** the statement being proved. |
| The paper's `D` uses a Fox-derivative convention that may differ by row signs | The determinant identity is sign-robust; the transcription is checked against SymPy and against the paper's stated `−4(1−ζ²)`. |
| Small scope seen as cosmetic | The stretch step (perfectness of `K`, `lem:perfect`) is the substantive follow-on; the first file deliberately stops at the part that is already fully explicit. |
| Mislabeling a family that upstream actually has | #321 is one of the nine families with no same-topic OAI directory and no `D(2)` token hit. |

---

## 8. Candidate #2 and #3 — one-paragraph sketches

**#2 · #171 The hypercube Ramsey conjecture.** Upstream has `OAI/Combinatorics/Ramsey/Hypercube.lean` (12,391 bytes) with `elementary_cube_bounds : 2^n ≤ R(Q_n) ≤ 2^{2^{n+1}}` and the conditional reduction `large_cube_of_not_linear`. The paper's *classical* lower bound `R(Q_n) ≥ 3·2^{n−1} − 1` (two blocks of sizes `2^n − 1` and `2^{n−1} − 1`, red inside, blue across) is **not** in upstream and is a clean, general, Mathlib-`SimpleGraph` statement. The linear upper bound — the actual theorem — needs a long Conlon–Fox–Lee–Sudakov argument and is not a one-cycle target.

**#3 · #178 Deterministic nonbipartite Ramanujan graphs.** The paper constructs, for every fixed `d ≥ 3`, a deterministic polynomial-time algorithm producing `d`-regular Ramanujan graphs. A bounded kernel-checkable instance is the Petersen graph (`d = 3`, spectrum `3, 1^5, (−2)^4`, all non-trivial eigenvalues within `2√2`), certified by an exact characteristic-polynomial computation. The bottleneck is Mathlib's spectral graph theory, not the mathematics.

---

## 9. Receipts and reproduction

| Artifact | Path | SHA-256 |
|---|---|---|
| Partition receipt (234 rows) | `reports/opsi3_step1b_partition.json` | `3b380e0817a7395e8c654298b91a4be8e1dd17e014bdfe2dc7d3672f1287563c` |
| Atlas input | `reports/openai_math_verification_atlas.json` | `830030ed12a196f67029da03b66d5f98933a1d0774321d9373d93438594e5b6f` |
| Upstream registry input | `lean/formalization.yaml` @ `12fe0796ed4a` | `45319c4161637e6a9e5a627e2c6e865fe36c40aa3c69bf9d1b83d9c07660542a` |
| Upstream tree | `lean/` @ `12fe0796ed4adb4f4865a6a75056d62ee2de6244` | `https://github.com/hamzabellouch/math.git` |

Reproduction outline (Windows PowerShell; full tree required because the import closure is scanned):

```powershell
git clone --depth 1 --filter=blob:none --no-checkout https://github.com/hamzabellouch/math.git $tmp
git -C $tmp sparse-checkout init --cone
git -C $tmp sparse-checkout set lean
git -C $tmp checkout main
# fetch lean/docs/*.md and ComparatorChallenges/*.json
# run the partition builder over: family -> docs -> comparator -> solution_module
# scan comment-stripped sources for sorry | sorryAx | admit | axiom | Abort | native_decide
# reverse-taint the import graph, then emit reports/opsi3_step1b_partition.json
```

The working scripts for this session are in `%TEMP%/opencode/` (`fetch_docs.py`, `fetch_challenges.py`, `taint_scan.py`, `verify_imports.py`, `residual_match.py`, `verify_theorem_names.py`, `admit_check.py`, `docs_coverage.py`, `receipt_build.py`, `gen_report.py`). They are analysis tools, not repository artifacts; only the report and the JSON receipt are pinned.

This report's own SHA-256 is pinned in `reports/opsi3_step1b_digests.json`, together with the partition receipt's, because a file cannot contain its own hash without a fixed-point construction. Verify with `Get-FileHash -Algorithm SHA256`.

---

## 10. Sign-off requested (S10)

No Lean file and no `README.MD` change will be made until the Owner answers:

1. **Accept the partition** (105 unregistered / 129 truly unformalized) as the Step 1B baseline?
2. **Accept #321 as the primary target**, at the bounded `FORMAL_FINITE_THEOREM` scope of §7.3, with Theorem 1.1 explicitly `OPEN`?
3. **Or prefer #171** (closest to Mathlib, but overlapping an existing upstream module) **or #178** (spectral certificate, weaker library support)?
4. **Registry gap:** should the 105 unregistered-upstream families be reported upstream / reconciled, or left as a finding of this report?

Until sign-off: `HEAD 4363569`, working tree clean except for this report, the receipt, and the previously approved dossier.
