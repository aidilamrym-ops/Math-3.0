import Mathlib.Tactic
import spec_v4.certificates.ErdosStrausBoundedVerification

/-!
# ErdosStraus_Mod24_Expansion.lean -- parametric expansion to 23 of 24 classes

This module extends the bounded/general Erdős--Straus certificate in
`ErdosStrausBoundedVerification.lean`. The predicate is imported verbatim:

`IsErdosStrausDecomposable n` means that there exist positive naturals
`x, y, z` with `4 * x * y * z = n * (y * z + x * z + x * y)`, the
division-free form of `4 / n = 1 / x + 1 / y + 1 / z`.

## New parametric families

* `n = 12k + 5`:
  `x = 4k + 2`, `y = 12k + 5`, `z = (12k + 5)(4k + 2)`.
* `n = 12k + 9`:
  `x = y = 8k + 6`, `z = 12k + 9`.
* `n = 24k + 13`:
  `x = 6k + 4`, `y = (24k + 13)(3k + 2)`,
  `z = (24k + 13)(6k + 4)`.
* `n = 24k + 17`:
  `x = 8k + 6`, `y = 24k + 17`, `z = (24k + 17)(8k + 6)`.

Each witness is positive for every `k >= 0`, and the identity is proved by
exact polynomial normalization (`ring`), not by numerical sampling.

## Coverage

The baseline already covers every even `n` and every `n = 4k + 3`: 18 of the
24 residue classes modulo 24. The families above add the residues
`{5, 9, 13, 17, 21}`, so

`erdos_straus_23_of_24_covered` proves every `n >= 2` with `n % 24 != 1`
is decomposable. That is **23 of 24 residue classes**, natural density
**95.83%**.

The progression `24k + 17` is a sub-progression of `12k + 5` (take
`k = 2m + 1`); its separate theorem is included for direct parametric use but
does not add a new residue class. The new residues beyond the baseline are
exactly `{5, 9, 13, 17, 21}`, not five plus a redundant sixth.

## Epistemic boundary

The single remaining class `n = 1 (mod 24)` is **OPEN**. The full
Erdős--Straus conjecture

`forall n >= 2, IsErdosStrausDecomposable n`

is **OPEN** and is not asserted here. This file proves a general parametric
theorem for 23 residue classes; it does not claim the last class, and it does
not turn the 95.83% density statement into a proof of the full conjecture.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace Math30.Certificates

/-- Every `n = 12k + 5` is decomposable via
`x = 4k + 2`, `y = 12k + 5`, `z = (12k + 5)(4k + 2)`. -/
theorem erdos_straus_mod12_eq5_general (k : ℕ) :
    IsErdosStrausDecomposable (12 * k + 5) := by
  refine ⟨4 * k + 2, 12 * k + 5, (12 * k + 5) * (4 * k + 2),
    by omega, by omega, by positivity, by ring⟩

/-- Every `n = 12k + 9` is decomposable via
`x = y = 8k + 6`, `z = 12k + 9`. -/
theorem erdos_straus_mod12_eq9_general (k : ℕ) :
    IsErdosStrausDecomposable (12 * k + 9) := by
  refine ⟨8 * k + 6, 8 * k + 6, 12 * k + 9,
    by omega, by omega, by omega, by ring⟩

/-- Every `n = 24k + 13` is decomposable via
`x = 6k + 4`, `y = (24k + 13)(3k + 2)`,
`z = (24k + 13)(6k + 4)`. -/
theorem erdos_straus_mod24_eq13_general (k : ℕ) :
    IsErdosStrausDecomposable (24 * k + 13) := by
  refine ⟨6 * k + 4, (24 * k + 13) * (3 * k + 2),
    (24 * k + 13) * (6 * k + 4),
    by omega, by positivity, by positivity, by ring⟩

/-- Every `n = 24k + 17` is decomposable via
`x = 8k + 6`, `y = 24k + 17`, `z = (24k + 17)(8k + 6)`.
This progression is already a sub-progression of `12k + 5`. -/
theorem erdos_straus_mod24_eq17_general (k : ℕ) :
    IsErdosStrausDecomposable (24 * k + 17) := by
  refine ⟨8 * k + 6, 24 * k + 17, (24 * k + 17) * (8 * k + 6),
    by omega, by omega, by positivity, by ring⟩

/-- Master classification: every `n >= 2` outside the single class
`n = 1 (mod 24)` is Erdős--Straus decomposable. Equivalently, 23 of the 24
residue classes modulo 24 are covered, a natural density of 95.83%. -/
theorem erdos_straus_23_of_24_covered (n : ℕ) (hn : 2 ≤ n)
    (hmod : n % 24 ≠ 1) : IsErdosStrausDecomposable n := by
  have hn_ge : 2 ≤ n := hn
  have hmod_ne : n % 24 ≠ 1 := hmod
  have hcases :
      n % 2 = 0 ∨ n % 4 = 3 ∨ n % 12 = 5 ∨ n % 12 = 9 ∨ n % 24 = 13 := by
    omega
  rcases hcases with h2 | h4 | h12_5 | h12_9 | h24_13
  · obtain ⟨k, hk, hn_eq⟩ : ∃ k, 1 ≤ k ∧ n = 2 * k := by
      refine ⟨n / 2, ?_, ?_⟩
      · have hdiv := Nat.div_add_mod n 2
        omega
      · have hdiv := Nat.div_add_mod n 2
        omega
    exact erdos_straus_even_general n ⟨k, hk, hn_eq⟩
  · obtain ⟨k, hn_eq⟩ : ∃ k, n = 4 * k + 3 := by
      refine ⟨n / 4, ?_⟩
      have hdiv := Nat.div_add_mod n 4
      omega
    exact erdos_straus_mod4_eq3_general n ⟨k, hn_eq⟩
  · obtain ⟨k, hn_eq⟩ : ∃ k, n = 12 * k + 5 := by
      refine ⟨n / 12, ?_⟩
      have hdiv := Nat.div_add_mod n 12
      omega
    rw [hn_eq]
    exact erdos_straus_mod12_eq5_general k
  · obtain ⟨k, hn_eq⟩ : ∃ k, n = 12 * k + 9 := by
      refine ⟨n / 12, ?_⟩
      have hdiv := Nat.div_add_mod n 12
      omega
    rw [hn_eq]
    exact erdos_straus_mod12_eq9_general k
  · obtain ⟨k, hn_eq⟩ : ∃ k, n = 24 * k + 13 := by
      refine ⟨n / 24, ?_⟩
      have hdiv := Nat.div_add_mod n 24
      omega
    rw [hn_eq]
    exact erdos_straus_mod24_eq13_general k

#print axioms erdos_straus_mod12_eq5_general
#print axioms erdos_straus_mod12_eq9_general
#print axioms erdos_straus_mod24_eq13_general
#print axioms erdos_straus_mod24_eq17_general
#print axioms erdos_straus_23_of_24_covered

end Math30.Certificates
