import Mathlib

/-!
DAN-42 / RESEARCH_ONLY / NON_CANONICAL / NO_RH_PROOF_CLAIM

Scalar budget lemma for the Y=7 O2 no-gamma shifted-inertia route.
The numerical/spectral hypotheses are external certificate inputs; this file
only fixes the exact real-arithmetic implication.
-/

namespace DAN42

/--
If a certified no-gamma spectral lower bound is strictly above 0.7 and the
omitted gamma perturbation costs strictly less than 0.5, then the perturbed
lower bound remains strictly above 0.2.
-/
theorem y7_o2_gap_budget
    (lamNoGamma gammaDebit : ℝ)
    (hLam : (7 : ℝ) / 10 < lamNoGamma)
    (hGamma : gammaDebit < (1 : ℝ) / 2) :
    (1 : ℝ) / 5 < lamNoGamma - gammaDebit := by
  linarith

/--
The rational budget itself has 0.0 margin exactly:
0.7 - 0.5 = 0.2.
Strict hypotheses above are therefore sufficient for a strict final gap.
-/
theorem y7_o2_rational_budget_identity :
    (7 : ℝ) / 10 - (1 : ℝ) / 2 = (1 : ℝ) / 5 := by
  norm_num

/-- Scalar endpoint transport for the finite shifted-inertia corollary.
The two spectral perturbation inequalities are hypotheses, not a proof of Weyl's theorem. -/
theorem a24_strict_shift_transport
    (lo hi x y xNew yNew eps tau : ℝ)
    (hx : x < lo) (hy : hi < y)
    (hupper : xNew ≤ x + eps) (hlower : y - eps ≤ yNew)
    (htlo : lo + eps ≤ tau) (hthi : tau ≤ hi - eps) :
    xNew < tau ∧ tau < yNew := by
  constructor <;> linarith

/-- The exact interval budget used for the complete finite compression.
A33 and the polar-series norm bound are external hypotheses. -/
theorem a24_restored_scalar_bounds
    (l6 l7 l8 u6 u7 u8 gammaDebit polarDebit : ℝ)
    (h6 : l6 < 919 / 10000) (h7 : 711 / 1000 < l7)
    (h8 : 7377 / 10000 < l8)
    (hg : gammaDebit ≤ 7 / 100) (hp : polarDebit ≤ 1 / 10000)
    (hu6 : u6 ≤ l6 + gammaDebit + polarDebit)
    (hu7 : l7 - gammaDebit - polarDebit ≤ u7)
    (hu8 : l8 - gammaDebit - polarDebit ≤ u8) :
    u6 < 163 / 1000 ∧ 64 / 100 < u7 ∧ 6676 / 10000 < u8 := by
  constructor
  · linarith
  constructor <;> linarith

/-- A uniform perturbation budget for the optimal certified midpoint. -/
theorem a24_midpoint_budget_identity :
    (919 : ℝ) / 10000 + 6191 / 20000 = 8029 / 20000 ∧
    (711 : ℝ) / 1000 - 6191 / 20000 = 8029 / 20000 := by
  norm_num

#print axioms a24_strict_shift_transport
#print axioms a24_restored_scalar_bounds
#print axioms a24_midpoint_budget_identity

end DAN42
