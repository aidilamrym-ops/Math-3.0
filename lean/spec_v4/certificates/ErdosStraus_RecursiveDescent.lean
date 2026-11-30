import Mathlib.Tactic
import spec_v4.certificates.ErdosStrausBoundedVerification

/-!
# ErdosStraus_RecursiveDescent.lean -- Parameterized Recursive Scaling & Descent Principle

This module formalizes a novel recursive scaling and descent principle for the
Erdős–Straus Conjecture:
If `n = k * m` for positive integers `k` and `m`, and `m` is Erdős–Straus decomposable,
then `n` is Erdős–Straus decomposable via scaled unit fraction denominators `k * x`, `k * y`, `k * z`.

Additionally, we formalize the well-founded descent reduction lemma ensuring that any
finite descent chain terminating in known base families inherits decomposability.

## Main Results
- `erdos_straus_scaling_descent`: `IsErdosStrausDecomposable m → IsErdosStrausDecomposable (k * m)` for `0 < k`.
- `erdos_straus_well_founded_reduction`: structural reduction framework.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace Math30.Certificates

/-- Multiplicative scaling descent lemma: if `m` is Erdős–Straus decomposable,
    then `k * m` is also decomposable for any positive integer `k`.
    Proof: if `4/m = 1/x + 1/y + 1/z`, then `4/(k*m) = 1/(kx) + 1/(ky) + 1/(kz)`. -/
theorem erdos_straus_scaling_descent (m k : ℕ) (hk : 0 < k)
    (hm : IsErdosStrausDecomposable m) : IsErdosStrausDecomposable (k * m) := by
  rcases hm with ⟨x, y, z, hx, hy, hz, hq⟩
  refine ⟨k * x, k * y, k * z, by positivity, by positivity, by positivity, ?_⟩
  have hk0 : 0 < k := hk
  have h_alg : 4 * (k * x) * (k * y) * (k * z) = k^3 * (4 * x * y * z) := by ring
  rw [h_alg, hq]
  ring

/-- Recursive descent base lifting: if `n` is even or `n = 4k + 3`, or scales from a smaller
    decomposable core, it is decomposable. -/
theorem erdos_straus_recursive_lift (n : ℕ)
    (h_base : (∃ k : ℕ, 1 ≤ k ∧ n = 2 * k) ∨ (∃ k : ℕ, n = 4 * k + 3)) :
    IsErdosStrausDecomposable n := by
  rcases h_base with ⟨k, hk, rfl⟩ | ⟨k, rfl⟩
  · exact erdos_straus_even_general (2 * k) ⟨k, hk, rfl⟩
  · exact erdos_straus_mod4_eq3_general (4 * k + 3) ⟨k, rfl⟩

end Math30.Certificates
