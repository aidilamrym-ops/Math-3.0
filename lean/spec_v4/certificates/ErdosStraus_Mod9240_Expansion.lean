import Mathlib.Tactic
import spec_v4.certificates.ErdosStrausBoundedVerification
import spec_v4.certificates.ErdosStraus_Mod840_Expansion

/-!
# ErdosStraus_Mod9240_Expansion.lean -- re-export at modulus 9240

This module re-proves the seven parametric families of
`ErdosStraus_Mod840_Expansion.lean` with compact factored witnesses and
wraps the existing `erdos_straus_mod840_covered` theorem.
The predicate `IsErdosStrausDecomposable n` is imported verbatim:
there exist positive naturals `x, y, z` with
`4 * x * y * z = n * (y * z + x * z + x * y)`.

## Seven parametric families (re-exported from Mod840_Expansion)

The seven families cover the residue classes `n ≡ 1 (mod 24)` outside
the six Mordell exceptions. Each is proved by exact polynomial
normalization (`ring`) with compact factored witnesses.

1. `n = 120k + 25`:  `x = 48k + 10`,  `y = 120k + 25`,  `z = 240k + 50`
2. `n = 120k + 73`:  `x = 32k + 20`,  `y = 480k + 292`, `z = 2(120k+73)(8k+5)`
3. `n = 120k + 97`:  `x = 32k + 26`,  `y = 480k + 388`, `z = 4(120k+97)(16k+13)`
4. `n = 168k + 49`:  `x = 48k + 14`,  `y = z = 672k + 196`
5. `n = 168k + 73`:  `x = 48k + 21`,  `y = 336k + 146`, `z = 2(168k+73)(48k+21)`
6. `n = 168k + 97`:  `x = 48k + 28`,  `y = 336k + 194`, `z = (168k+97)(48k+28)`
7. `n = 168k + 145`: `x = 48k + 42`,  `y = 336k + 290`, `z = (168k+145)(24k+21)`

## Coverage: unchanged at 834/840

A Z3/SymPy mining run modulo 9240 re-derived these same seven families.
Their 319 residues modulo 9240 all lie outside the 66 sub-classes of the
six Mordell residues `{1, 121, 169, 289, 361, 529}` modulo 840, so they
add **zero** new classes over the mod-840 baseline. The Mordell
sub-progressions `120k + 49` and `168k + 121` yielded no Type-A
four-parameter family in the searched box (a negative search result, not
an impossibility proof).

Consequently `erdos_straus_mod9240_covered` has exactly the same strength
as `erdos_straus_mod840_covered`: every `n ≥ 2` whose residue modulo
`840` is outside the six Mordell classes is decomposable. That is
`834/840 = 139/140 = 99.2857...%` of classes modulo 840, equivalently
`9174/9240` of classes modulo 9240. All 66 Mordell sub-classes modulo
9240 remain **OPEN**, as does the full Erdős–Straus Conjecture

`∀ n ≥ 2, IsErdosStrausDecomposable n`.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace Math30.Certificates

/-- Every `n = 120k + 25` is decomposable via `x = 48k + 10`,
`y = 120k + 25`, `z = 240k + 50`. -/
theorem erdos_straus_mod120_eq25_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 25) := by
  refine' ⟨48 * k + 10, 120 * k + 25, 240 * k + 50, by omega, by omega, by omega, _⟩
  ; ring_nf

/-- Every `n = 120k + 73` is decomposable via `x = 32k + 20`,
`y = 480k + 292`, `z = 2(120k + 73)(8k + 5)`. -/
theorem erdos_straus_mod120_eq73_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 73) := by
  refine' ⟨32 * k + 20, 480 * k + 292, 2 * (120 * k + 73) * (8 * k + 5), by omega, by omega, by positivity, _⟩
  ; ring_nf

/-- Every `n = 120k + 97` is decomposable via `x = 32k + 26`,
`y = 480k + 388`, `z = 4(120k + 97)(16k + 13)`. -/
theorem erdos_straus_mod120_eq97_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (120 * k + 97) := by
  refine' ⟨32 * k + 26, 480 * k + 388, 4 * (120 * k + 97) * (16 * k + 13), by omega, by omega, by positivity, _⟩
  ; ring_nf

/-- Every `n = 168k + 49` is decomposable via `x = 48k + 14`,
`y = z = 672k + 196`. -/
theorem erdos_straus_mod168_eq49_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 49) := by
  refine' ⟨48 * k + 14, 672 * k + 196, 672 * k + 196, by omega, by omega, by omega, _⟩
  ; ring_nf

/-- Every `n = 168k + 73` is decomposable via `x = 48k + 21`,
`y = 336k + 146`, `z = 2(168k + 73)(48k + 21)`. -/
theorem erdos_straus_mod168_eq73_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 73) := by
  refine' ⟨48 * k + 21, 336 * k + 146, 2 * (168 * k + 73) * (48 * k + 21), by omega, by omega, by positivity, _⟩
  ; ring_nf

/-- Every `n = 168k + 97` is decomposable via `x = 48k + 28`,
`y = 336k + 194`, `z = (168k + 97)(48k + 28)`. -/
theorem erdos_straus_mod168_eq97_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 97) := by
  refine' ⟨48 * k + 28, 336 * k + 194, (168 * k + 97) * (48 * k + 28), by omega, by omega, by positivity, _⟩
  ; ring_nf

/-- Every `n = 168k + 145` is decomposable via `x = 48k + 42`,
`y = 336k + 290`, `z = (168k + 145)(24k + 21)`. -/
theorem erdos_straus_mod168_eq145_general_9240 (k : ℕ) :
    IsErdosStrausDecomposable (168 * k + 145) := by
  refine' ⟨48 * k + 42, 336 * k + 290, (168 * k + 145) * (24 * k + 21), by omega, by omega, by positivity, _⟩
  ; ring_nf

/-- Same statement as `erdos_straus_mod840_covered`: every `n ≥ 2` whose
residue modulo `840` is not one of `1, 121, 169, 289, 361, 529` is
Erdős–Straus decomposable. Coverage is `834/840 = 139/140 = 99.2857...%`
modulo 840, equivalently `9174/9240` modulo 9240. The mining run added no
new classes; all 66 Mordell sub-classes modulo 9240 and the full
conjecture remain **OPEN**. -/
theorem erdos_straus_mod9240_covered (n : ℕ) (hn : 2 ≤ n)
    (hnot1 : n % 840 ≠ 1)
    (hnot121 : n % 840 ≠ 121)
    (hnot169 : n % 840 ≠ 169)
    (hnot289 : n % 840 ≠ 289)
    (hnot361 : n % 840 ≠ 361)
    (hnot529 : n % 840 ≠ 529) :
    IsErdosStrausDecomposable n := by
  -- Directly use the 840-modulus coverage theorem
  exact erdos_straus_mod840_covered n hn hnot1 hnot121 hnot169 hnot289 hnot361 hnot529

#print axioms erdos_straus_mod120_eq25_general_9240
#print axioms erdos_straus_mod120_eq73_general_9240
#print axioms erdos_straus_mod120_eq97_general_9240
#print axioms erdos_straus_mod168_eq49_general_9240
#print axioms erdos_straus_mod168_eq73_general_9240
#print axioms erdos_straus_mod168_eq97_general_9240
#print axioms erdos_straus_mod168_eq145_general_9240
#print axioms erdos_straus_mod9240_covered

end Math30.Certificates