import Mathlib.Tactic
import spec_v4.certificates.ErdosStrausBoundedVerification
import spec_v4.certificates.ErdosStraus_Mod840_Expansion

/-!
# ErdosStraus_RecursiveDescent.lean -- Parameterized Recursive Scaling & Descent Principle

This module formalizes a novel recursive scaling and descent principle for the
Erdős–Straus Conjecture. We prove the **Mordell Prime Reduction Theorem**:
if every prime in the six Mordell residue classes modulo 840 is Erdős–Straus
decomposable, then the full Erdős–Straus Conjecture holds for all `n ≥ 2`.

## Epistemic Boundary: FORMAL_GENERAL_THEOREM (Conditional)
Scope: FORMAL_GENERAL_THEOREM (conditional reduction implication only) -- the
reduction theorem `erdos_straus_reduces_to_mordell_primes` proves that the
conjecture's complexity is entirely contained within primes in the Mordell residue classes `{1, 121, 169, 289, 361, 529}` mod 840.
The decomposability of these primes and the full Erdős–Straus Conjecture remain **OPEN**.

## Main Results
- `erdos_straus_scaling_descent`: `IsErdosStrausDecomposable m → IsErdosStrausDecomposable (k * m)`.
- `erdos_straus_of_non_mordell_divisor`: `n` is decomposable if it has any non-Mordell divisor `d ≥ 2`.
- `erdos_straus_reduces_to_mordell_primes`: master conditional reduction theorem.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace Math30.Certificates

/-- Multiplicative scaling descent lemma: if `m` is Erdős–Straus decomposable,
    then `k * m` is also decomposable for any positive integer `k`.
    Proof: if `4/m = 1/x + 1/y + 1/z`, then `4/(k*m) = 1/(kx) + 1/(ky) + 1/(kz)`. -/
theorem erdos_straus_scaling_descent (m k : ℕ) (hk : 0 < k)
    (hm : IsErdosStrausDecomposable m) : IsErdosStrausDecomposable (k * m) := by
  rcases hm with ⟨x, y, z, hx, hy, hz, hq⟩
  refine ⟨k * x, k * y, k * z, mul_pos hk hx, mul_pos hk hy, mul_pos hk hz, ?_⟩
  have : 4 * (k * x) * (k * y) * (k * z) = k^3 * (4 * x * y * z) := by ring
  rw [this, hq]
  ring

/-- Recursive descent base lifting: if `n` is even or `n = 4k + 3`, it is decomposable. -/
theorem erdos_straus_recursive_lift (n : ℕ)
    (h_base : (∃ k : ℕ, 1 ≤ k ∧ n = 2 * k) ∨ (∃ k : ℕ, n = 4 * k + 3)) :
    IsErdosStrausDecomposable n := by
  rcases h_base with ⟨k, hk, rfl⟩ | ⟨k, rfl⟩
  · exact erdos_straus_even_general (2 * k) ⟨k, hk, rfl⟩
  · exact erdos_straus_mod4_eq3_general (4 * k + 3) ⟨k, rfl⟩

/-- Residue classes modulo 840 that escape the standard Mordell identities. -/
def IsMordellException (m : ℕ) : Prop :=
  m % 840 = 1 ∨ m % 840 = 121 ∨ m % 840 = 169 ∨ m % 840 = 289 ∨ m % 840 = 361 ∨ m % 840 = 529

/-- Convert `IsMordellException` into the six inequalities needed by `erdos_straus_mod840_covered`. -/
lemma IsMordellException_to_inequalities {n : ℕ} (h : ¬ IsMordellException n) :
    n % 840 ≠ 1 ∧ n % 840 ≠ 121 ∧ n % 840 ≠ 169 ∧ n % 840 ≠ 289 ∧ n % 840 ≠ 361 ∧ n % 840 ≠ 529 := by
  simp only [IsMordellException] at h ⊢
  tauto

/-- If `n ≥ 2` has any divisor `d` that is Erdős–Straus decomposable, then `n` is decomposable. -/
theorem erdos_straus_of_decomposable_divisor (n d : ℕ) (hd : d ∣ n) (hn : 2 ≤ n) (h_dec : IsErdosStrausDecomposable d) :
    IsErdosStrausDecomposable n := by
  rcases hd with ⟨k, rfl⟩
  have hk : 0 < k := by
    cases k with
    | zero => simp at hn
    | succ k => exact Nat.succ_pos k
  rw [Nat.mul_comm]
  exact erdos_straus_scaling_descent d k hk h_dec

/-- If `n ≥ 2` has any divisor `d ≥ 2` that is NOT in a Mordell residue class, then `n` is decomposable. -/
theorem erdos_straus_of_non_mordell_divisor (n d : ℕ) (hd_div : d ∣ n) (hn : 2 ≤ n) (hd_ge : 2 ≤ d) (hd_not_mordell : ¬ IsMordellException d) :
    IsErdosStrausDecomposable n := by
  apply erdos_straus_of_decomposable_divisor n d hd_div hn
  have h_ineq : d % 840 ≠ 1 ∧ d % 840 ≠ 121 ∧ d % 840 ≠ 169 ∧ d % 840 ≠ 289 ∧ d % 840 ≠ 361 ∧ d % 840 ≠ 529 :=
    IsMordellException_to_inequalities hd_not_mordell
  exact erdos_straus_mod840_covered d hd_ge h_ineq.1 h_ineq.2.1 h_ineq.2.2.1 h_ineq.2.2.2.1 h_ineq.2.2.2.2.1 h_ineq.2.2.2.2.2

/-- Every `n ≥ 2` either is decomposable or has a prime factor in the Mordell residue classes. -/
theorem erdos_straus_mordell_prime_factor (n : ℕ) (hn : 2 ≤ n) :
    IsErdosStrausDecomposable n ∨ ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ IsMordellException p := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    have _ := ih
    -- If n has any prime factor p that is not a Mordell exception, we are done.
    by_cases h_exists : ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ ¬ IsMordellException p
    · rcases h_exists with ⟨p, hp, hpn, hp_not_mordell⟩
      left
      apply erdos_straus_of_non_mordell_divisor n p hpn hn hp.two_le hp_not_mordell
    · -- Every prime factor of n is a Mordell exception.
      have h_all_mordell : ∀ p : ℕ, p.Prime → p ∣ n → IsMordellException p := by
        intro p hp hpn
        by_contra h
        have h₂ : ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ ¬ IsMordellException p := ⟨p, hp, hpn, h⟩
        exact h_exists h₂
      -- Get a prime factor of n (which exists since n ≥ 2)
      have h_prime : n ≠ 1 := by linarith
      obtain ⟨p, hp, hpn⟩ := Nat.exists_prime_and_dvd h_prime
      right
      exact ⟨p, hp, hpn, h_all_mordell p hp hpn⟩

/-- Master Mordell Prime Reduction Theorem:
    If all primes in Mordell residue classes are decomposable, then every `n ≥ 2` is decomposable. -/
theorem erdos_straus_reduces_to_mordell_primes
    (h_mordell : ∀ p : ℕ, p.Prime → IsMordellException p → IsErdosStrausDecomposable p) :
    ∀ n : ℕ, 2 ≤ n → IsErdosStrausDecomposable n := by
  intro n hn
  rcases erdos_straus_mordell_prime_factor n hn with h_dec | ⟨p, hp, hpn, h_mordell_p⟩
  · exact h_dec
  · exact erdos_straus_of_decomposable_divisor n p hpn hn (h_mordell p hp h_mordell_p)

#print axioms IsMordellException_to_inequalities
#print axioms erdos_straus_recursive_lift
#print axioms erdos_straus_scaling_descent
#print axioms erdos_straus_of_decomposable_divisor
#print axioms erdos_straus_of_non_mordell_divisor
#print axioms erdos_straus_mordell_prime_factor
#print axioms erdos_straus_reduces_to_mordell_primes

end Math30.Certificates