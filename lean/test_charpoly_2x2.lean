import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic
import Mathlib.Data.Matrix.Basic

open Matrix
open Polynomial

def A : Matrix (Fin 2) (Fin 2) ℤ := !![1, 2; 3, 4]

theorem test_charpoly_2x2 : A.charpoly = X^2 - C 5 * X - C 2 := by
  norm_num [A, Matrix.charpoly, Matrix.det_succ_row_zero, Fin.sum_univ_succ, Polynomial.C_sub, Polynomial.C_mul]
  <;>
  ring_nf at *
  <;>
  norm_num at *
  <;>
  rfl