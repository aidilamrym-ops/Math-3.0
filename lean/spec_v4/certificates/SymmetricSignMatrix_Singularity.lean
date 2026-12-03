import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic

/-!
# Family #239 — Sharp singularity rates for symmetric random sign matrices (finite parity fragment)

Scope: FORMAL_GENERAL_THEOREM + FORMAL_FINITE_THEOREM (dual formal scope).

* `FORMAL_GENERAL_THEOREM`
  - `det_even_of_sign_matrix`: for every `n ≥ 2`, every `n × n` matrix with
    entries in `{1, -1}` has an even determinant.  The proof reduces the matrix
    modulo `2`, where all rows become equal, so the determinant vanishes; hence
    `2` divides the integer determinant.
  - `sym2_det`: the determinant of the symmetric `2 × 2` sign matrix
    `!![a, b; b, c]` is `0` when `a = c` and `-2` otherwise.
  - `sym2_singular_iff`: consequently, a symmetric `2 × 2` sign matrix is
    singular exactly when its two diagonal entries agree.

* `FORMAL_FINITE_THEOREM`
  - there are exactly `8` symmetric `2 × 2` sign matrices and exactly `4` of
    them are singular (singularity rate `1/2`);
  - there are exactly `64` symmetric `3 × 3` sign matrices and exactly `32` of
    them are singular (singularity rate `1/2`).

The asymptotic sharp exponential singularity rate for symmetric Bernoulli
matrices, and the companion biased-sign refinements, are **OPEN** and are not
claimed here.  Only the parity obstruction and the exact finite counts for
orders `2` and `3` are machine-checked.
-/

open Matrix

namespace Math30.Certificates.SymmetricSignMatrix

/-- Every `n × n` sign matrix with `n ≥ 2` has even determinant. -/
theorem det_even_of_sign_matrix {n : ℕ} (hn : 2 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℤ)
    (hA : ∀ i j, A i j = 1 ∨ A i j = -1) : 2 ∣ A.det := by
  let f : ℤ →+* ZMod 2 := Int.castRingHom (ZMod 2)
  have hmap : (A.det : ZMod 2) = (A.map f).det := by
    simpa using RingHom.map_det f A
  have hrow : ∀ i j : Fin n, A.map f i j = 1 := by
    intro i j
    rcases hA i j with h | h <;> simp [h]
  have h0n : 0 < n := Nat.lt_of_lt_of_le (by norm_num : 0 < 2) hn
  have h1n : 1 < n := Nat.lt_of_lt_of_le (by norm_num : 1 < 2) hn
  let i0 : Fin n := ⟨0, h0n⟩
  let i1 : Fin n := ⟨1, h1n⟩
  have h01 : i0 ≠ i1 := by
    intro h
    have hv := congrArg Fin.val h
    simp [i0, i1] at hv
  have hzero : (A.map f).det = 0 := by
    apply Matrix.det_zero_of_row_eq h01
    funext j
    rw [hrow i0 j, hrow i1 j]
  have hcast : (A.det : ZMod 2) = 0 := by rw [hmap, hzero]
  exact (ZMod.intCast_zmod_eq_zero_iff_dvd A.det 2).mp hcast

#print axioms det_even_of_sign_matrix

/-- A sign matrix is a matrix of Boolean signs, interpreted as `±1` by
`signInt`. -/
abbrev SignMat (n : ℕ) := Matrix (Fin n) (Fin n) Bool

/-- Interpret a Boolean sign as `1` (true) or `-1` (false). -/
def signInt (b : Bool) : ℤ := if b then 1 else -1

/-- Interpret a Boolean sign matrix as an integer matrix. -/
def toIntMatrix {n : ℕ} (A : SignMat n) : Matrix (Fin n) (Fin n) ℤ := A.map signInt

/-- The symmetric `2 × 2` sign matrix with independent entries `a`, `b`, `c`. -/
def sym2 (a b c : Bool) : SignMat 2 := !![a, b; b, c]

/-- The six independent entries of a symmetric `3 × 3` sign matrix. -/
structure Sym3 where
  a : Bool
  b : Bool
  c : Bool
  d : Bool
  e : Bool
  f : Bool
  deriving DecidableEq, Fintype

/-- The symmetric `3 × 3` sign matrix determined by `Sym3`. -/
def sym3 (x : Sym3) : SignMat 3 :=
  !![x.a, x.b, x.c; x.b, x.d, x.e; x.c, x.e, x.f]

/-- The determinant of the symmetric `2 × 2` sign matrix is `0` when the
diagonal entries agree and `-2` otherwise. -/
theorem sym2_det (a b c : Bool) :
    (toIntMatrix (sym2 a b c)).det = if a = c then 0 else -2 := by
  fin_cases a <;> fin_cases b <;> fin_cases c <;> decide

#print axioms sym2_det

/-- A symmetric `2 × 2` sign matrix is singular exactly when its diagonal
entries agree. -/
theorem sym2_singular_iff (a b c : Bool) :
    (toIntMatrix (sym2 a b c)).det = 0 ↔ a = c := by
  rw [sym2_det]
  split <;> simp_all

#print axioms sym2_singular_iff

/-- There are exactly `8` symmetric `2 × 2` sign matrices. -/
theorem card_sym2_entries : Fintype.card (Bool × Bool × Bool) = 8 := by decide

#print axioms card_sym2_entries

/-- Exactly `4` of the `8` symmetric `2 × 2` sign matrices are singular. -/
theorem card_singular_sym2 :
    (Finset.univ.filter (fun p : Bool × Bool × Bool =>
      (toIntMatrix (sym2 p.1 p.2.1 p.2.2)).det = 0)).card = 4 := by decide

#print axioms card_singular_sym2

/-- There are exactly `64` symmetric `3 × 3` sign matrices. -/
theorem card_sym3_entries : Fintype.card Sym3 = 64 := by decide

#print axioms card_sym3_entries

/-- Exactly `32` of the `64` symmetric `3 × 3` sign matrices are singular. -/
theorem card_singular_sym3 :
    (Finset.univ.filter (fun x : Sym3 =>
      (toIntMatrix (sym3 x)).det = 0)).card = 32 := by decide

#print axioms card_singular_sym3

end Math30.Certificates.SymmetricSignMatrix
