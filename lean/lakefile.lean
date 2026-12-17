import Lake
open Lake DSL

package «dan42» where

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "9837ca9d65d9de6fad1ef4381750ca688774e608"

@[default_target]
lean_lib DAN42 where
  srcDir := "."
