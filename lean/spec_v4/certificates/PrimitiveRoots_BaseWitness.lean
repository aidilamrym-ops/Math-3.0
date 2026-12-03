import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic

/-!
# Family #29 — Primitive roots for every admissible integer base

Scope: FORMAL_GENERAL_THEOREM + FORMAL_FINITE_THEOREM (dual formal scope).

* `FORMAL_GENERAL_THEOREM`
  - `primitive_root_criterion`: for every prime `p`, every nonzero `a : ZMod p` whose
    powers `a ^ ((p - 1) / q)` differ from `1` at every prime `q ∣ p - 1` has
    `orderOf a = p - 1`.
  - `isPrimitiveRoot_iff_criterion`: the same test is equivalent to
    `IsPrimitiveRoot a (p - 1)`, i.e. to `a` generating the full multiplicative group
    `(ZMod p)ˣ` of order `p - 1`.

* `FORMAL_FINITE_THEOREM` (explicit witnesses)
  - base `2` is a primitive root modulo `3`, `5`, `11`, `13`, `19` and `29`;
  - base `3` is a primitive root modulo `7` and `17`;
  - base `5` is a primitive root modulo `7`.

The asymptotic content of the family — Artin's primitive root conjecture, which asserts
that every admissible base (`a ≠ -1` and `a` not a perfect square) is a primitive root
for infinitely many primes, together with the conditional lower bound of the companion
manuscript — is **OPEN** and is not claimed here.  Only the general finite-group
criterion and the listed finite witnesses are machine-checked.
-/

namespace Math30.Certificates.PrimitiveRootBase

/-- Criterion for a primitive root modulo a prime: if `a ^ ((p - 1) / q) ≠ 1` for every
prime `q` dividing `p - 1`, then `a` has order `p - 1` in `ZMod p`. -/
theorem primitive_root_criterion (p : ℕ) [Fact p.Prime] (a : ZMod p) (ha : a ≠ 0)
    (hd : ∀ q : ℕ, q.Prime → q ∣ p - 1 → a ^ ((p - 1) / q) ≠ 1) :
    orderOf a = p - 1 := by
  have hp2 : 2 ≤ p := (Fact.out : p.Prime).two_le
  have hx : a ^ (p - 1) = 1 := ZMod.pow_card_sub_one_eq_one ha
  exact orderOf_eq_of_pow_and_pow_div_prime (by omega) hx hd

#print axioms primitive_root_criterion

/-- The prime-power test is equivalent to being a primitive root: `a` has order `p - 1`
exactly when no proper prime-factor power of the exponent collapses to `1`. -/
theorem isPrimitiveRoot_iff_criterion (p : ℕ) [Fact p.Prime] (a : ZMod p) (ha : a ≠ 0) :
    IsPrimitiveRoot a (p - 1) ↔
      ∀ q : ℕ, q.Prime → q ∣ p - 1 → a ^ ((p - 1) / q) ≠ 1 := by
  constructor
  · intro hpr q hq hdvd hpow
    have hp2 : 2 ≤ p := (Fact.out : p.Prime).two_le
    have hq2 : 2 ≤ q := hq.two_le
    have hqpos : 0 < q := by omega
    have hp1 : 0 < p - 1 := Nat.sub_pos_of_lt (by omega)
    have hlt : (p - 1) / q < p - 1 := Nat.div_lt_self hp1 (by omega)
    have hdvd' : p - 1 ∣ (p - 1) / q :=
      (IsPrimitiveRoot.pow_eq_one_iff_dvd hpr ((p - 1) / q)).mp hpow
    have hqle : q ≤ p - 1 := Nat.le_of_dvd hp1 hdvd
    have hquot : 0 < (p - 1) / q := Nat.div_pos hqle hqpos
    have hle : p - 1 ≤ (p - 1) / q := Nat.le_of_dvd hquot hdvd'
    omega
  · intro hd
    rw [IsPrimitiveRoot.iff_orderOf]
    exact primitive_root_criterion p a ha hd

#print axioms isPrimitiveRoot_iff_criterion

/-- Base `2` is a primitive root modulo `3`. -/
theorem two_primitive_mod_three : IsPrimitiveRoot (2 : ZMod 3) 2 := by
  refine (@isPrimitiveRoot_iff_criterion 3 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (2 : ℕ).divisors, q.Prime → (2 : ZMod 3) ^ (2 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_three

/-- Base `2` is a primitive root modulo `5`. -/
theorem two_primitive_mod_five : IsPrimitiveRoot (2 : ZMod 5) 4 := by
  refine (@isPrimitiveRoot_iff_criterion 5 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (4 : ℕ).divisors, q.Prime → (2 : ZMod 5) ^ (4 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_five

/-- Base `2` is a primitive root modulo `11`. -/
theorem two_primitive_mod_eleven : IsPrimitiveRoot (2 : ZMod 11) 10 := by
  refine (@isPrimitiveRoot_iff_criterion 11 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (10 : ℕ).divisors, q.Prime → (2 : ZMod 11) ^ (10 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_eleven

/-- Base `2` is a primitive root modulo `13`. -/
theorem two_primitive_mod_thirteen : IsPrimitiveRoot (2 : ZMod 13) 12 := by
  refine (@isPrimitiveRoot_iff_criterion 13 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (12 : ℕ).divisors, q.Prime → (2 : ZMod 13) ^ (12 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_thirteen

/-- Base `2` is a primitive root modulo `19`. -/
theorem two_primitive_mod_nineteen : IsPrimitiveRoot (2 : ZMod 19) 18 := by
  refine (@isPrimitiveRoot_iff_criterion 19 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (18 : ℕ).divisors, q.Prime → (2 : ZMod 19) ^ (18 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_nineteen

/-- Base `2` is a primitive root modulo `29`. -/
theorem two_primitive_mod_twentyNine : IsPrimitiveRoot (2 : ZMod 29) 28 := by
  refine (@isPrimitiveRoot_iff_criterion 29 ⟨by norm_num⟩ 2 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (28 : ℕ).divisors, q.Prime → (2 : ZMod 29) ^ (28 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms two_primitive_mod_twentyNine

/-- Base `3` is a primitive root modulo `7`. -/
theorem three_primitive_mod_seven : IsPrimitiveRoot (3 : ZMod 7) 6 := by
  refine (@isPrimitiveRoot_iff_criterion 7 ⟨by norm_num⟩ 3 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (6 : ℕ).divisors, q.Prime → (3 : ZMod 7) ^ (6 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms three_primitive_mod_seven

/-- Base `3` is a primitive root modulo `17`. -/
theorem three_primitive_mod_seventeen : IsPrimitiveRoot (3 : ZMod 17) 16 := by
  refine (@isPrimitiveRoot_iff_criterion 17 ⟨by norm_num⟩ 3 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (16 : ℕ).divisors, q.Prime → (3 : ZMod 17) ^ (16 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms three_primitive_mod_seventeen

/-- Base `5` is a primitive root modulo `7`. -/
theorem five_primitive_mod_seven : IsPrimitiveRoot (5 : ZMod 7) 6 := by
  refine (@isPrimitiveRoot_iff_criterion 7 ⟨by norm_num⟩ 5 (by decide)).mpr ?_
  have hcheck : ∀ q ∈ (6 : ℕ).divisors, q.Prime → (5 : ZMod 7) ^ (6 / q) ≠ 1 := by
    decide
  intro q hq hdvd
  exact hcheck q (Nat.mem_divisors.mpr ⟨by simpa using hdvd, by norm_num⟩) hq

#print axioms five_primitive_mod_seven

end Math30.Certificates.PrimitiveRootBase
