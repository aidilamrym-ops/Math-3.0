import Mathlib.Tactic
import spec_v4.certificates.ErdosStrausBoundedVerification
import spec_v4.certificates.ErdosStraus_Mod24_Expansion

/-!
# ErdosStraus_Mod840_Expansion.lean -- Mordell reduction modulo 840

This module extends the 23-of-24 parametric certificate in
`ErdosStraus_Mod24_Expansion.lean`.  The predicate is imported verbatim:

`IsErdosStrausDecomposable n` means that there exist positive naturals
`x, y, z` with `4 * x * y * z = n * (y * z + x * z + x * y)`, the
division-free form of `4 / n = 1 / x + 1 / y + 1 / z`.

## New parametric families

The module proves seven explicit families, all with positive witnesses for
every `k >= 0`:

* `n = 120k + 25`:  `x = 2n/5`, `y = n`, `z = 2n`.
* `n = 120k + 73`:  `x = 4(n+2)/15`, `y = 4n`, `z = 2n(n+2)/15`.
* `n = 120k + 97`:  `x = 2(2n+1)/15`, `y = 4n`, `z = 4n(2n+1)/15`.
* `n = 168k + 49`:  `x = 2n/7`, `y = z = 4n`.
* `n = 168k + 73`:  `x = (2n+1)/7`, `y = 2n`, `z = 2n(2n+1)/7`.
* `n = 168k + 97`:  `x = 2(n+1)/7`, `y = 2n`, `z = 2n(n+1)/7`.
* `n = 168k + 145`: `x = 2(n+2)/7`, `y = 2n`, `z = n(n+2)/7`.

The last three are Mordell's identities for `n = 3, 6, 5 (mod 7)`
respectively; the first three are his identities for `5 | n`,
`n = 3 (mod 5)`, and `n = 2 (mod 5)`, restricted to the branch
`n = 1 (mod 3)` forced by `n = 1 (mod 24)`.  Every identity is proved by
exact polynomial normalization (`ring`), never by sampling.

The requested sub-progressions `120k + 49` and `168k + 121` do **not** admit
the simple Type-A polynomial family searched here.  This is consistent with
Mordell's quadratic-residue obstruction: `49 = 4 (mod 5)` is a square modulo
`5`, and `121 = 2 (mod 7)` is a square modulo `7`.  No impossibility claim is
made for those two progressions; the master theorem below simply does not use
them.  Most of their members are still covered by a further split modulo the
other prime.  The status of a full polynomial identity for either individual
sub-progression remains `OPEN`.

## Master coverage modulo 840

`erdos_straus_mod840_covered` proves that every `n >= 2` whose residue modulo
`840` is **not** one of

`1, 121, 169, 289, 361, 529`

is Erdős--Straus decomposable.  The baseline supplies the `805 = 23 * 35`
residue classes with `n != 1 (mod 24)`; the seven families above supply the
remaining `29` classes with `n = 1 (mod 24)` outside the six exceptions.  Thus
`805 + 29 = 834` of the `840` classes are covered:

`834 / 840 = 139 / 140 = 99.2857...%`.

The six exceptional residues are exactly the classes with `n = 1 (mod 24)`,
`n` a quadratic residue modulo `5` (so `n = 1` or `4 (mod 5)`), and `n` a
quadratic residue modulo `7` (so `n = 1, 2`, or `4 (mod 7)`).  Mordell's
theorem explains why these are the classes that resist the standard modular
identities.  They are not asserted to be counterexamples: the full
Erdős--Straus Conjecture

`forall n >= 2, IsErdosStrausDecomposable n`

and the six residual classes themselves remain **OPEN**.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace Math30.Certificates

/-- Every `n = 120k + 25` is decomposable via `x = 48k + 10`,
`y = 120k + 25`, `z = 240k + 50`. -/
theorem erdos_straus_mod120_eq25_general (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 25) := by
  refine ⟨48 * k + 10, 120 * k + 25, 240 * k + 50,
    by omega, by omega, by omega, by ring⟩

/-- Every `n = 120k + 73` is decomposable via `x = 32k + 20`,
`y = 480k + 292`, `z = 2(120k + 73)(8k + 5)`. -/
theorem erdos_straus_mod120_eq73_general (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 73) := by
  refine ⟨32 * k + 20, 480 * k + 292,
    2 * (120 * k + 73) * (8 * k + 5),
    by omega, by omega, by positivity, by ring⟩

/-- Every `n = 120k + 97` is decomposable via `x = 32k + 26`,
`y = 480k + 388`, `z = 4(120k + 97)(16k + 13)`. -/
theorem erdos_straus_mod120_eq97_general (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 97) := by
  refine ⟨32 * k + 26, 480 * k + 388,
    4 * (120 * k + 97) * (16 * k + 13),
    by omega, by omega, by positivity, by ring⟩

/-- Every `n = 168k + 49` is decomposable via `x = 48k + 14`,
`y = z = 672k + 196`. -/
theorem erdos_straus_mod168_eq49_general (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 49) := by
  refine ⟨48 * k + 14, 672 * k + 196, 672 * k + 196,
    by omega, by omega, by omega, by ring⟩

/-- Every `n = 168k + 73` is decomposable via `x = 48k + 21`,
`y = 336k + 146`, `z = 2(168k + 73)(48k + 21)`. -/
theorem erdos_straus_mod168_eq73_general (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 73) := by
  refine ⟨48 * k + 21, 336 * k + 146,
    2 * (168 * k + 73) * (48 * k + 21),
    by omega, by omega, by positivity, by ring⟩

/-- Every `n = 168k + 97` is decomposable via `x = 48k + 28`,
`y = 336k + 194`, `z = (168k + 97)(48k + 28)`. -/
theorem erdos_straus_mod168_eq97_general (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 97) := by
  refine ⟨48 * k + 28, 336 * k + 194,
    (168 * k + 97) * (48 * k + 28),
    by omega, by omega, by positivity, by ring⟩

/-- Every `n = 168k + 145` is decomposable via `x = 48k + 42`,
`y = 336k + 290`, `z = (168k + 145)(24k + 21)`. -/
theorem erdos_straus_mod168_eq145_general (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 145) := by
  refine ⟨48 * k + 42, 336 * k + 290,
    (168 * k + 145) * (24 * k + 21),
    by omega, by omega, by positivity, by ring⟩

/-- Master classification modulo 840: every `n >= 2` whose residue modulo
`840` is not one of `1, 121, 169, 289, 361, 529` is Erdős--Straus
decomposable.  This covers `834 / 840 = 139 / 140` of the residue classes.
The six exceptions and the full conjecture remain **OPEN**. -/
theorem erdos_straus_mod840_covered (n : ℕ) (hn : 2 ≤ n)
    (hnot1 : n % 840 ≠ 1)
    (hnot121 : n % 840 ≠ 121)
    (hnot169 : n % 840 ≠ 169)
    (hnot289 : n % 840 ≠ 289)
    (hnot361 : n % 840 ≠ 361)
    (hnot529 : n % 840 ≠ 529) :
    IsErdosStrausDecomposable n := by
  by_cases h24 : n % 24 = 1
  · have h5lt : n % 5 < 5 := Nat.mod_lt _ (by norm_num)
    interval_cases h5 : n % 5
    · obtain ⟨k, hk⟩ : ∃ k, n = 120 * k + 25 := by
        refine ⟨n / 120, ?_⟩
        have hdiv := Nat.div_add_mod n 120
        omega
      rw [hk]
      exact erdos_straus_mod120_eq25_general k
    · have h7lt : n % 7 < 7 := Nat.mod_lt _ (by norm_num)
      interval_cases h7 : n % 7
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 49 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq49_general k
      · exfalso
        apply hnot1
        omega
      · exfalso
        apply hnot121
        omega
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 73 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq73_general k
      · exfalso
        apply hnot361
        omega
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 145 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq145_general k
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 97 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq97_general k
    · obtain ⟨k, hk⟩ : ∃ k, n = 120 * k + 97 := by
        refine ⟨n / 120, ?_⟩
        have hdiv := Nat.div_add_mod n 120
        omega
      rw [hk]
      exact erdos_straus_mod120_eq97_general k
    · obtain ⟨k, hk⟩ : ∃ k, n = 120 * k + 73 := by
        refine ⟨n / 120, ?_⟩
        have hdiv := Nat.div_add_mod n 120
        omega
      rw [hk]
      exact erdos_straus_mod120_eq73_general k
    · have h7lt : n % 7 < 7 := Nat.mod_lt _ (by norm_num)
      interval_cases h7 : n % 7
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 49 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq49_general k
      · exfalso
        apply hnot169
        omega
      · exfalso
        apply hnot289
        omega
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 73 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq73_general k
      · exfalso
        apply hnot529
        omega
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 145 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq145_general k
      · obtain ⟨k, hk⟩ : ∃ k, n = 168 * k + 97 := by
          refine ⟨n / 168, ?_⟩
          have hdiv := Nat.div_add_mod n 168
          omega
        rw [hk]
        exact erdos_straus_mod168_eq97_general k
  · exact erdos_straus_23_of_24_covered n hn h24

#print axioms erdos_straus_mod120_eq25_general
#print axioms erdos_straus_mod120_eq73_general
#print axioms erdos_straus_mod120_eq97_general
#print axioms erdos_straus_mod168_eq49_general
#print axioms erdos_straus_mod168_eq73_general
#print axioms erdos_straus_mod168_eq97_general
#print axioms erdos_straus_mod168_eq145_general
#print axioms erdos_straus_mod840_covered

end Math30.Certificates
