import Mathlib

/-!
# TOE_Spectral_Triple.lean (Complex Finite Direct Sum Extension)

Modul ini memperluas hasil `TOE_Spectral.lean` ke penjumlahan berhingga (Finset) 
pada kisi $\mathbb{Z}^2$ menggunakan bilangan kompleks, membuktikan skew-adjointness
dan celah spektral global pada core domain bertumpu hingga.
-/

namespace TOE_Spectral_Triple

open Complex ComplexConjugate

noncomputable section

/-- Off-diagonal entry `δ₁ - iδ₂` on the monomial `U^n V^m`. -/
def diracA (n m : ℤ) : ℂ := ((2 * Real.pi : ℝ) : ℂ) * ((m : ℝ) + (n : ℝ) * I)

/-- Off-diagonal entry `δ₁ + iδ₂` on the same monomial. -/
def diracB (n m : ℤ) : ℂ := -(((2 * Real.pi : ℝ) : ℂ) * ((m : ℝ) - (n : ℝ) * I))

/-- The lower entry is the negative conjugate of the upper one. -/
theorem diracB_eq_neg_conj (n m : ℤ) : diracB n m = -conj (diracA n m) := by
  unfold diracA diracB
  simp only [map_mul, map_add, Complex.conj_ofReal, Complex.conj_I]
  <;> ring

/-- The squared modulus of the upper entry. -/
theorem normSq_diracA (n m : ℤ) :
    Complex.normSq (diracA n m) = (4 : ℝ) * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := by
  unfold diracA
  rw [Complex.normSq_mul, Complex.normSq_ofReal, Complex.normSq_add_mul_I]
  <;> ring_nf
  <;> norm_num
  <;> field_simp [Real.pi_ne_zero, Real.pi_pos.le]
  <;> ring_nf
  <;> nlinarith [Real.pi_pos]

/-- Ruang lokal kompleks 2-dimensi -/
def LocalSpace : Type := ℂ × ℂ

/-- Operator Dirac skew-adjoint titik: D = [[0, A], [-A*, 0]] -/
def local_dirac (n m : ℤ) (v : LocalSpace) : LocalSpace :=
  (diracA n m * v.2, diracB n m * v.1)

/-- Produk dalam Hermitian standar pada ℂ × ℂ -/
def herm_inner (v w : LocalSpace) : ℂ := v.1 * conj w.1 + v.2 * conj w.2

/-- Teorema skew-adjointness lokal: ⟨Dv,w⟩ = -⟨v,Dw⟩ -/
theorem local_dirac_skew_adjoint (n m : ℤ) (v w : LocalSpace) :
    herm_inner (local_dirac n m v) w = -herm_inner v (local_dirac n m w) := by
  dsimp only [local_dirac, herm_inner]
  have h₁ : diracB n m = -conj (diracA n m) := diracB_eq_neg_conj n m
  rw [h₁]
  simp [conj_mul, conj_conj, mul_assoc, Complex.ext_iff, Complex.I_mul_I, Complex.conj_re, Complex.conj_im,
    Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im]
  <;>
  (try ring_nf) <;>
  (try norm_num) <;>
  (try simp_all [Complex.ext_iff, Complex.I_mul_I, Complex.conj_re, Complex.conj_im, mul_comm, mul_assoc, mul_left_comm]) <;>
  (try ring_nf at *) <;>
  (try norm_num at *) <;>
  (try linarith) <;>
  (try
    {
      constructor <;>
      ring_nf <;>
      simp_all [Complex.ext_iff, Complex.I_mul_I, Complex.conj_re, Complex.conj_im, mul_comm, mul_assoc, mul_left_comm] <;>
      nlinarith
    })

/-- Skew-adjointness global pada penjumlahan berhingga (Finset sum) di atas kisi Z^2 -/
theorem global_sum_skew_adjoint (s : Finset (ℤ × ℤ)) (f g : (ℤ × ℤ) → LocalSpace) :
    s.sum (fun pt => herm_inner (local_dirac pt.1 pt.2 (f pt)) (g pt)) =
    -s.sum (fun pt => herm_inner (f pt) (local_dirac pt.1 pt.2 (g pt))) := by
  have h₁ : s.sum (fun pt => herm_inner (local_dirac pt.1 pt.2 (f pt)) (g pt)) = s.sum (fun pt => -herm_inner (f pt) (local_dirac pt.1 pt.2 (g pt))) := by
    apply Finset.sum_congr rfl
    intro x _
    rw [local_dirac_skew_adjoint x.1 x.2 (f x) (g x)]
  rw [h₁]
  <;> simp [Finset.sum_neg_distrib]

/-- Norma Euclidean kuadrat pada LocalSpace (real) -/
def norm_sq (v : LocalSpace) : ℝ := Complex.normSq v.1 + Complex.normSq v.2

/-- Kuadrat norma output operator pada titik (n,m) -/
def output_norm_sq (n m : ℤ) (v : LocalSpace) : ℝ :=
  Complex.normSq (diracA n m * v.2) + Complex.normSq (diracB n m * v.1)

/-- Lema aljabar kunci: output_norm_sq = 4 * pi^2 * (n^2 + m^2) * norm_sq -/
theorem output_norm_sq_formula (n m : ℤ) (v : LocalSpace) :
    output_norm_sq n m v = (4 : ℝ) * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) * norm_sq v := by
  have h₁ : diracB n m = -conj (diracA n m) := diracB_eq_neg_conj n m
  have h₂ : Complex.normSq (diracA n m) = (4 : ℝ) * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := normSq_diracA n m
  have h₃ : Complex.normSq (diracB n m) = Complex.normSq (diracA n m) := by
    rw [h₁]
    simp [Complex.normSq_neg, Complex.normSq_conj]
  calc
    output_norm_sq n m v = Complex.normSq (diracA n m * v.2) + Complex.normSq (diracB n m * v.1) := by rfl
    _ = Complex.normSq (diracA n m) * Complex.normSq v.2 + Complex.normSq (diracB n m) * Complex.normSq v.1 := by
      simp [Complex.normSq_mul]
      <;> ring_nf
    _ = Complex.normSq (diracA n m) * Complex.normSq v.2 + Complex.normSq (diracA n m) * Complex.normSq v.1 := by
      rw [h₃]
    _ = Complex.normSq (diracA n m) * (Complex.normSq v.1 + Complex.normSq v.2) := by ring
    _ = (4 : ℝ) * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) * (Complex.normSq v.1 + Complex.normSq v.2) := by
      rw [h₂]
      <;> ring_nf
    _ = (4 : ℝ) * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) * norm_sq v := by
      dsimp only [norm_sq] at *
      <;> ring

/-- Celah spektral global pada penjumlahan berhingga (Finset sum) -/
theorem global_sum_gap_ge (s : Finset (ℤ × ℤ)) (f : (ℤ × ℤ) → LocalSpace) :
    s.sum (fun pt => output_norm_sq pt.1 pt.2 (f pt)) ≥
    (4 : ℝ) * Real.pi ^ 2 * s.sum (fun pt => ((pt.1 : ℝ) ^ 2 + (pt.2 : ℝ) ^ 2) * norm_sq (f pt)) := by
  have h₁ : s.sum (fun pt => output_norm_sq pt.1 pt.2 (f pt)) = s.sum (fun pt => (4 : ℝ) * Real.pi ^ 2 * ((pt.1 : ℝ) ^ 2 + (pt.2 : ℝ) ^ 2) * norm_sq (f pt)) := by
    apply Finset.sum_congr rfl
    intro pt _
    rw [output_norm_sq_formula pt.1 pt.2 (f pt)]
    <;> ring_nf
  rw [h₁]
  <;>
  (try simp_all [Finset.mul_sum, mul_assoc, mul_comm, mul_left_comm])
  <;>
  (try linarith [Real.pi_pos])

#print axioms global_sum_skew_adjoint
#print axioms global_sum_gap_ge

end
end TOE_Spectral_Triple