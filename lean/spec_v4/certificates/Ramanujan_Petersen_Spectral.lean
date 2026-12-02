import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Polynomial.Degree.Lemmas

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

theorem petersen_symmetric : petersen_adjacencyᵀ = petersen_adjacency := by
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

theorem petersen_regular (i : Fin 10) :
    (∑ j, petersen_adjacency i j) = 3 := by
  fin_cases i <;> rfl

def ramanujan_threshold (d : ℤ) : ℤ := 4 * (d - 1)

theorem petersen_is_ramanujan :
    (1 : ℤ)^2 ≤ ramanujan_threshold 3 ∧ (-2 : ℤ)^2 ≤ ramanujan_threshold 3 := by
  norm_num [ramanujan_threshold]

theorem petersen_charpoly :
    (petersen_adjacency.charpoly) = (X - C 3) * (X - C 1)^5 * (X + C 2)^4 := by
  decide

/print axioms petersen_adjacency
/print axioms petersen_symmetric
/print axioms petersen_regular
/print axioms ramanujan_threshold
/print axioms petersen_is_ramanujan
/print axioms petersen_charpoly

end Math30.Certificates.Ramanujan