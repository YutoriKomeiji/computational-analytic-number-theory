import Mathlib

/-!
DAN-42 / RESEARCH_ONLY / NON_CANONICAL / NO_RH_PROOF_CLAIM

Representation-independent formal support for the A33 odd-sector kernel paper.

The difficult source-specific analytic work is the pointwise proof
0 <= rho <= 1/4 and the exact scalar enclosure.  This file proves the
algebraic consequences once those inputs are supplied.
-/

namespace DAN42

/-- If x lies in [0,1/4], subtracting the constant kernel gives the exact
pointwise deficit |x-1/4| = 1/4-x. -/
theorem quarter_deficit_abs
    {x : ℝ} (hx0 : 0 ≤ x) (hxq : x ≤ (1 : ℝ) / 4) :
    |x - (1 : ℝ) / 4| = (1 : ℝ) / 4 - x := by
  rw [abs_of_nonpos]
  · ring
  · linarith

/-- Abstract scalar form of constant-kernel cancellation on a mean-zero sector. -/
theorem constant_kernel_cancels
    (c mean : ℝ) (hmean : mean = 0) :
    c * mean = 0 := by
  simp [hmean]

/-- Transport a certified scalar Schur bound below 1/5 to the operator norm. -/
theorem norm_lt_fifth_of_schur_bound
    {opNorm scalarBound : ℝ}
    (hbound : opNorm ≤ scalarBound)
    (hscalar : scalarBound < (1 : ℝ) / 5) :
    opNorm < (1 : ℝ) / 5 :=
  lt_of_le_of_lt hbound hscalar

/-- A nonnegative operator norm bounded above by a scalar in [0,1/5)
remains strictly below 1/5.  The nonnegativity premise is recorded to match
the mathematical interpretation even though the transitive inequality alone
does not require it. -/
theorem nonneg_norm_lt_fifth_of_bound
    {opNorm scalarBound : ℝ}
    (_hnonneg : 0 ≤ opNorm)
    (hbound : opNorm ≤ scalarBound)
    (hscalar : scalarBound < (1 : ℝ) / 5) :
    opNorm < (1 : ℝ) / 5 :=
  lt_of_le_of_lt hbound hscalar

end DAN42
