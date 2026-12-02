import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Fin.Basic

open Matrix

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

def J : Matrix (Fin 10) (Fin 10) ℤ := 1

def I : Matrix (Fin 10) (Fin 10) ℤ := 1

theorem petersen_A2 : petersen_adjacency * petersen_adjacency = 2 • I - petersen_adjacency + J := by
  ext i j
  fin_cases i <;> fin_cases j <;>
  simp [petersen_adjacency, J, I, Matrix.mul_apply, Finset.sum_const, Finset.card_range, Matrix.one_apply, Matrix.smul_apply, Matrix.add_apply, Matrix.sub_apply]
  <;> norm_num <;> rfl