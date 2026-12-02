import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic
import Mathlib.Data.Matrix.Basic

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

#eval petersen_adjacency.charpoly