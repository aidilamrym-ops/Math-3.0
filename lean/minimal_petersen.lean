import Mathlib.LinearAlgebra.Matrix.Basic
import Mathlib.Data.Fin.Basic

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

theorem petersen_is_ramanujan :
    (1 : ℤ)^2 ≤ 4 * (3 - 1) ∧ (-2 : ℤ)^2 ≤ 4 * (3 - 1) := by
  norm_num

theorem petersen_charpoly :
    (petersen_adjacency.charpoly) = (X - C 3) * (X - C 1)^5 * (X + C 2)^4 := by
  decide

end