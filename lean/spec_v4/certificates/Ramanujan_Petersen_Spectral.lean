import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-!
# Family #178 — Petersen graph spectral fragment (Ramanujan bound)

Scope: FORMAL_FINITE_THEOREM.

The Petersen graph is the standard cubic Ramanujan graph on ten vertices.  This
certificate machine-checks the finite spectral facts that are used by the
Ramanujan-graph fragment of Atlas family #178:

* `petersen_symmetric`: the adjacency matrix is symmetric;
* `petersen_regular`: every row sums to `3`, i.e. the graph is `3`-regular;
* `petersen_srg_identity`: the strongly-regular identity
  `A * A + A - 2 • 1 = J`, where `J` is the all-ones matrix.  Equivalently,
  `A ^ 2 = 2 • 1 + J - A`, the `(10, 3, 0, 1)` strongly-regular parameter set;
* `petersen_eigenvector_three`, `petersen_eigenvector_one`,
  `petersen_eigenvector_neg_two`: explicit integer eigenvectors for the three
  eigenvalue classes `3`, `1`, and `-2`;
* `petersen_witnessed_spectrum_in_ramanujan_bound`: the two nontrivial
  witnessed eigenvalues satisfy `lam ^ 2 ≤ 4 * (d - 1) = 8` at `d = 3`.

The full characteristic-polynomial factorization
`(X - 3) * (X - 1) ^ 5 * (X + 2) ^ 4`, the completeness of the spectrum, and
the general Lubotzky–Phillips–Sarnak / Margulis existence theorem are **OPEN**
and not claimed here (S7).  Only the listed finite matrix identities and
eigenvector witnesses are machine-checked.  No `sorry`, `admit`, `axiom`,
`native_decide`, or `trivial` is used.
-/

open Matrix

namespace Math30.Certificates.Ramanujan

/-- Adjacency matrix of the Petersen graph on `Fin 10`. -/
def petersen_adjacency : Matrix (Fin 10) (Fin 10) ℤ :=
  !![0, 1, 0, 0, 1, 1, 0, 0, 0, 0;
     1, 0, 1, 0, 0, 0, 1, 0, 0, 0;
     0, 1, 0, 1, 0, 0, 0, 1, 0, 0;
     0, 0, 1, 0, 1, 0, 0, 0, 1, 0;
     1, 0, 0, 1, 0, 0, 0, 0, 0, 1;
     1, 0, 0, 0, 0, 0, 0, 1, 1, 0;
     0, 1, 0, 0, 0, 0, 0, 0, 1, 1;
     0, 0, 1, 0, 0, 1, 0, 0, 0, 1;
     0, 0, 0, 1, 0, 1, 1, 0, 0, 0;
     0, 0, 0, 0, 1, 0, 1, 1, 0, 0]

#print axioms petersen_adjacency

/-- The Petersen adjacency matrix is symmetric. -/
theorem petersen_symmetric : petersen_adjacency.transpose = petersen_adjacency := by
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

#print axioms petersen_symmetric

/-- The Petersen graph is `3`-regular: every row of the adjacency matrix sums
to `3`. -/
theorem petersen_regular (i : Fin 10) :
    (∑ j, petersen_adjacency i j) = 3 := by
  fin_cases i <;> rfl

#print axioms petersen_regular

/-- Ramanujan threshold `4 * (d - 1)` for a `d`-regular graph. -/
def ramanujan_threshold (d : ℤ) : ℤ := 4 * (d - 1)

#print axioms ramanujan_threshold

/-- Strongly-regular identity for the Petersen graph:
`A * A + A - 2 • 1 = J`, where `J` is the all-ones matrix. -/
theorem petersen_srg_identity :
    petersen_adjacency * petersen_adjacency + petersen_adjacency -
        2 • (1 : Matrix (Fin 10) (Fin 10) ℤ) = fun _ _ => (1 : ℤ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> decide

#print axioms petersen_srg_identity

/-- The all-ones vector is an eigenvector of the Petersen adjacency matrix with
eigenvalue `3`. -/
theorem petersen_eigenvector_three :
    petersen_adjacency *ᵥ (fun _ => (1 : ℤ)) = 3 • (fun _ => (1 : ℤ)) := by
  decide

#print axioms petersen_eigenvector_three

/-- The vector `(1, 0, -1, -1, 0, 1, 0, 0, 0, 0)` is an eigenvector of the
Petersen adjacency matrix with eigenvalue `1`. -/
theorem petersen_eigenvector_one :
    petersen_adjacency *ᵥ (![1, 0, -1, -1, 0, 1, 0, 0, 0, 0] : Fin 10 → ℤ) =
      (1 : ℤ) • (![1, 0, -1, -1, 0, 1, 0, 0, 0, 0] : Fin 10 → ℤ) := by
  decide

#print axioms petersen_eigenvector_one

/-- The vector `(2, -2, 1, 0, -1, -1, 1, 0, 0, 0)` is an eigenvector of the
Petersen adjacency matrix with eigenvalue `-2`. -/
theorem petersen_eigenvector_neg_two :
    petersen_adjacency *ᵥ (![2, -2, 1, 0, -1, -1, 1, 0, 0, 0] : Fin 10 → ℤ) =
      (-2 : ℤ) • (![2, -2, 1, 0, -1, -1, 1, 0, 0, 0] : Fin 10 → ℤ) := by
  decide

#print axioms petersen_eigenvector_neg_two

/-- The witnessed nontrivial eigenvalues `1` and `-2` satisfy the Ramanujan
bound `lam ^ 2 ≤ 4 * (d - 1)` at `d = 3`. -/
theorem petersen_witnessed_spectrum_in_ramanujan_bound :
    (1 : ℤ) ^ 2 ≤ ramanujan_threshold 3 ∧ (-2 : ℤ) ^ 2 ≤ ramanujan_threshold 3 := by
  norm_num [ramanujan_threshold]

#print axioms petersen_witnessed_spectrum_in_ramanujan_bound

end Math30.Certificates.Ramanujan
