import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic
import Mathlib.Data.Matrix.Basic

open Matrix
open Polynomial

def A : Matrix (Fin 3) (Fin 3) ℤ := !![1, 2, 0; 3, 4, 0; 0, 0, 5]

-- Compute charpoly
def my_charpoly : Polynomial ℤ X := A.charpoly

-- Check value at 0
def val0 : ℤ := (my_charpoly).eval 0

theorem test_eval_0 : (my_charpoly).eval 0 = -det A := by
  norm_num [my_charpoly, Matrix.charpoly, Matrix.det_succ_row_zero, Fin.sum_univ_succ]
  <;>
  rfl