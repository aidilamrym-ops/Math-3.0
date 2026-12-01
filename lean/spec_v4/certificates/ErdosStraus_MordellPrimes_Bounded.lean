import Mathlib.Tactic
import spec_v4.certificates.ErdosStraus_RecursiveDescent

/-!
# ErdosStraus_MordellPrimes_Bounded.lean -- 50x bounded Erdős–Straus range

Combines the conditional Mordell prime reduction theorem with exact witness
certificates for every Mordell-class prime p <= 10000.

## Epistemic Boundary: FORMAL_FINITE_THEOREM
Scope: FORMAL_FINITE_THEOREM -- `erdos_straus_all_integers_up_to_10000` proves
`∀ n, 2 ≤ n → n ≤ 10000 → IsErdosStrausDecomposable n` unconditionally.
This is a 50x upgrade of the legacy n <= 200 explicit range. Witnesses are
stored only for the 27 Mordell-class primes <= 10000; every other integer in
the range is handled by the general residue families or multiplicative scaling.
The unbounded conjecture `∀ n ≥ 2, IsErdosStrausDecomposable n` stays OPEN.
-/

namespace Math30.Certificates

/-- Exact witness table: one decomposition per Mordell-class prime <= 10000. -/
theorem erdos_straus_mordell_primes_up_to_10000 (p : ℕ) (hp_le : p ≤ 10000)
    (hp_prime : Nat.Prime p) (h_exc : IsMordellException p) :
    IsErdosStrausDecomposable p := by
  have h1009 : IsErdosStrausDecomposable 1009 := by
    refine ⟨253, 85100, 944524900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h1129 : IsErdosStrausDecomposable 1129 := by
    refine ⟨285, 29354, 8365890, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h1201 : IsErdosStrausDecomposable 1201 := by
    refine ⟨306, 15980, 172727820, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h1801 : IsErdosStrausDecomposable 1801 := by
    refine ⟨451, 270764, 5364105604, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h2521 : IsErdosStrausDecomposable 2521 := by
    refine ⟨636, 70588, 5611746, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h2689 : IsErdosStrausDecomposable 2689 := by
    refine ⟨676, 121186, 8472598004, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3049 : IsErdosStrausDecomposable 3049 := by
    refine ⟨765, 213430, 32654790, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3361 : IsErdosStrausDecomposable 3361 := by
    refine ⟨841, 942210, 91836266490, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3529 : IsErdosStrausDecomposable 3529 := by
    refine ⟨884, 446199, 370502652, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3889 : IsErdosStrausDecomposable 3889 := by
    refine ⟨975, 344708, 100542705900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4201 : IsErdosStrausDecomposable 4201 := by
    refine ⟨1053, 403296, 141556896, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4561 : IsErdosStrausDecomposable 4561 := by
    refine ⟨1143, 474344, 542175192, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4729 : IsErdosStrausDecomposable 4729 := by
    refine ⟨1185, 520190, 24657006, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5209 : IsErdosStrausDecomposable 5209 := by
    refine ⟨1305, 617990, 28971989190, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5569 : IsErdosStrausDecomposable 5569 := by
    refine ⟨1394, 1141645, 38815930, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5881 : IsErdosStrausDecomposable 5881 := by
    refine ⟨1473, 788054, 1160803542, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h6841 : IsErdosStrausDecomposable 6841 := by
    refine ⟨1711, 3901670, 774048409630, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h7561 : IsErdosStrausDecomposable 7561 := by
    refine ⟨1895, 756100, 286561900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h7681 : IsErdosStrausDecomposable 7681 := by
    refine ⟨1921, 4918438, 642234878726, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8089 : IsErdosStrausDecomposable 8089 := by
    refine ⟨2023, 5454688, 5250633576608, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8521 : IsErdosStrausDecomposable 8521 := by
    refine ⟨2132, 2595259, 1149938500828, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8689 : IsErdosStrausDecomposable 8689 := by
    refine ⟨2173, 6293750, 2242142143750, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8761 : IsErdosStrausDecomposable 8761 := by
    refine ⟨2193, 1787244, 76851492, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8929 : IsErdosStrausDecomposable 8929 := by
    refine ⟨2233, 6646162, 4569455698346, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9241 : IsErdosStrausDecomposable 9241 := by
    refine ⟨2312, 3053574, 6639547608, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9601 : IsErdosStrausDecomposable 9601 := by
    refine ⟨2405, 1248130, 46180810, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9769 : IsErdosStrausDecomposable 9769 := by
    refine ⟨2444, 3428919, 644636772, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 11 := by
    have h_p_le : p ≤ 10000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rcases h_exc with hr1 | hr121 | hr169 | hr289 | hr361 | hr529
  · -- residue 1 mod 840
    interval_cases q
    · have hp_eq : p = 1 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 841 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1681 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 2521 := by omega
      subst p
      exact h2521
    · have hp_eq : p = 3361 := by omega
      subst p
      exact h3361
    · have hp_eq : p = 4201 := by omega
      subst p
      exact h4201
    · have hp_eq : p = 5041 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 5881 := by omega
      subst p
      exact h5881
    · have hp_eq : p = 6721 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7561 := by omega
      subst p
      exact h7561
    · have hp_eq : p = 8401 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 9241 := by omega
      subst p
      exact h9241
  · -- residue 121 mod 840
    interval_cases q
    · have hp_eq : p = 121 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 961 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1801 := by omega
      subst p
      exact h1801
    · have hp_eq : p = 2641 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 3481 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 4321 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 5161 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 6001 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 6841 := by omega
      subst p
      exact h6841
    · have hp_eq : p = 7681 := by omega
      subst p
      exact h7681
    · have hp_eq : p = 8521 := by omega
      subst p
      exact h8521
    · have hp_eq : p = 9361 := by omega
      subst p
      norm_num at hp_prime
  · -- residue 169 mod 840
    interval_cases q
    · have hp_eq : p = 169 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1009 := by omega
      subst p
      exact h1009
    · have hp_eq : p = 1849 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 2689 := by omega
      subst p
      exact h2689
    · have hp_eq : p = 3529 := by omega
      subst p
      exact h3529
    · have hp_eq : p = 4369 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 5209 := by omega
      subst p
      exact h5209
    · have hp_eq : p = 6049 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 6889 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7729 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 8569 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 9409 := by omega
      subst p
      norm_num at hp_prime
  · -- residue 289 mod 840
    interval_cases q
    · have hp_eq : p = 289 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1129 := by omega
      subst p
      exact h1129
    · have hp_eq : p = 1969 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 2809 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 3649 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 4489 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 5329 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 6169 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7009 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7849 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 8689 := by omega
      subst p
      exact h8689
    · have hp_eq : p = 9529 := by omega
      subst p
      norm_num at hp_prime
  · -- residue 361 mod 840
    interval_cases q
    · have hp_eq : p = 361 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1201 := by omega
      subst p
      exact h1201
    · have hp_eq : p = 2041 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 2881 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 3721 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 4561 := by omega
      subst p
      exact h4561
    · have hp_eq : p = 5401 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 6241 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7081 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7921 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 8761 := by omega
      subst p
      exact h8761
    · have hp_eq : p = 9601 := by omega
      subst p
      exact h9601
  · -- residue 529 mod 840
    interval_cases q
    · have hp_eq : p = 529 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 1369 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 2209 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 3049 := by omega
      subst p
      exact h3049
    · have hp_eq : p = 3889 := by omega
      subst p
      exact h3889
    · have hp_eq : p = 4729 := by omega
      subst p
      exact h4729
    · have hp_eq : p = 5569 := by omega
      subst p
      exact h5569
    · have hp_eq : p = 6409 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 7249 := by omega
      subst p
      norm_num at hp_prime
    · have hp_eq : p = 8089 := by omega
      subst p
      exact h8089
    · have hp_eq : p = 8929 := by omega
      subst p
      exact h8929
    · have hp_eq : p = 9769 := by omega
      subst p
      exact h9769

/-- Full bounded Erdős–Straus theorem: every `2 ≤ n ≤ 10000` is decomposable. -/
theorem erdos_straus_all_integers_up_to_10000 (n : ℕ) (hn2 : 2 ≤ n) (hn10 : n ≤ 10000) :
    IsErdosStrausDecomposable n := by
  rcases erdos_straus_mordell_prime_factor n hn2 with h_dec | ⟨p, hp, hpn, h_exc⟩
  · exact h_dec
  · have hp_le : p ≤ 10000 := le_trans (Nat.le_of_dvd (by omega) hpn) hn10
    exact erdos_straus_of_decomposable_divisor n p hpn hn2
      (erdos_straus_mordell_primes_up_to_10000 p hp_le hp h_exc)

#print axioms erdos_straus_mordell_primes_up_to_10000
#print axioms erdos_straus_all_integers_up_to_10000

end Math30.Certificates
