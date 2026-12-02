import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Fin.Basic

open Matrix
open Polynomial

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

def M (x : ℤ) : Matrix (Fin 10) (Fin 10) ℤ :=
  fun i j => if i = j then x - petersen_adjacency i j else -petersen_adjacency i j

theorem test_det_zero : (M 0).det = 48 := by
  norm_num [petersen_adjacency, M, Matrix.det_succ_row_zero, Fin.sum_univ_succ, Fin.val_zero, Fin.val_succ]
  <;> rfl