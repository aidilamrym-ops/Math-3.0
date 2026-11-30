# Substantiveness Gate

- Generated: 2026-11-30T02:54:23Z
- Lean files: **1**  declarations: **21**  predicates: **1**
- Z3 premise check: **available**
- Findings: HIGH **0**, MEDIUM **0**, LOW **0**
- Waived constant definitions: **0**
- Verdict: **PASS**

## Mutation Results

- Mutants: **12**  KILLED: **12**  SURVIVED: **0**  survival rate: **0.0**

| File | Declaration | Hypothesis | Verdict |
|---|---|---|---|
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_even_miss_shift_ge_two` | `hk` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_area_contradiction_witness` | `hbound` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_minimum_window_length` | `hL` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_window_dominates_estimate` | `hI` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_bound_self` | `hT1` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_bound_gt_288` | `hT1` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_bound_ge_288` | `hT1` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_bound_pos` | `hT1` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `turing_bound_mono` | `hT1` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `missed_zero_area_shift_nonneg` | `hL` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `missed_zero_area_shift_pos` | `hk` | **KILLED** |
| `lean/spec_v4/certificates/Turing_Method_Bound.lean` | `no_missed_pairs_of_window` | `hbound` | **KILLED** |

No substantiveness findings detected.
