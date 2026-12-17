import Mathlib

/-!
DAN-42 / RESEARCH_ONLY / NON_CANONICAL / NO_RH_PROOF_CLAIM

Formal support for the exact two-block weighted ANOVA / center-shift identity
used in the A16/A17 finite-analytic variance paper.

This file proves only the algebraic identity. Prime-distribution estimates,
finite interval certificates, and analytic tail bounds remain external.
-/

namespace DAN42

/-- Exact two-block weighted ANOVA identity.

For positive weights Wp,Wq and aggregate sums Ap,Aq, the variance of the union
is the sum of the within-block variances plus the center-shift correction.
-/
theorem weightedANOVA_twoBlock
    {Wp Wq Ap Aq Ep Eq : ℝ}
    (hWp : 0 < Wp) (hWq : 0 < Wq) :
    (Ep + Eq) - (Ap + Aq)^2 / (Wp + Wq)
      =
    (Ep - Ap^2 / Wp)
      + (Eq - Aq^2 / Wq)
      + (Wp * Wq / (Wp + Wq)) * (Ap / Wp - Aq / Wq)^2 := by
  have hWp0 : Wp ≠ 0 := ne_of_gt hWp
  have hWq0 : Wq ≠ 0 := ne_of_gt hWq
  have hsum : Wp + Wq ≠ 0 := by
    nlinarith
  field_simp [hWp0, hWq0, hsum]
  ring

/-- The center-shift correction is nonnegative for positive weights. -/
theorem weightedANOVA_shift_nonneg
    {Wp Wq muP muQ : ℝ}
    (hWp : 0 ≤ Wp) (hWq : 0 ≤ Wq) (hsum : 0 < Wp + Wq) :
    0 ≤ (Wp * Wq / (Wp + Wq)) * (muP - muQ)^2 := by
  have hprod : 0 ≤ Wp * Wq := mul_nonneg hWp hWq
  have hquot : 0 ≤ Wp * Wq / (Wp + Wq) := div_nonneg hprod (le_of_lt hsum)
  positivity


/-! A16/A17 published v0.11, Section 1: finite weighted least-squares
    definition and exact minimizer. No prime-distribution hypothesis is used
    in these algebraic steps. The analytic limit and explicit upper bound
    are separate obligations. -/

def a16Weight {ι : Type*} (s : Finset ι) (w : ι → ℝ) : ℝ :=
  s.sum w

def a16FirstMoment {ι : Type*} (s : Finset ι) (w u : ι → ℝ) : ℝ :=
  s.sum (fun i => w i * u i)

def a16SecondMoment {ι : Type*} (s : Finset ι) (w u : ι → ℝ) : ℝ :=
  s.sum (fun i => w i * (u i)^2)

def a16Energy {ι : Type*} (s : Finset ι) (w u : ι → ℝ) (c : ℝ) : ℝ :=
  s.sum (fun i => w i * (u i - c)^2)

theorem a16_energy_expand {ι : Type*} (s : Finset ι)
    (w u : ι → ℝ) (c : ℝ) :
    a16Energy s w u c =
      a16SecondMoment s w u - 2*c*a16FirstMoment s w u +
        c^2*a16Weight s w := by
  unfold a16Energy a16SecondMoment a16FirstMoment a16Weight
  calc
    s.sum (fun i => w i * (u i - c)^2) =
        s.sum (fun i => w i*(u i)^2 - 2*c*(w i*u i) + c^2*w i) := by
          apply Finset.sum_congr rfl
          intro i hi
          ring
    _ = _ := by
      simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.mul_sum]

theorem a16_energy_completeSquare {ι : Type*} (s : Finset ι)
    (w u : ι → ℝ) (hW : 0 < a16Weight s w) (c : ℝ) :
    a16Energy s w u c =
      a16SecondMoment s w u - (a16FirstMoment s w u)^2 / a16Weight s w +
        a16Weight s w * (c - a16FirstMoment s w u / a16Weight s w)^2 := by
  rw [a16_energy_expand]
  field_simp [ne_of_gt hW] <;> ring

/-- The minimum is attained at B/W and equals A-B²/W. -/
theorem a16_energy_minimum {ι : Type*} (s : Finset ι)
    (w u : ι → ℝ) (hW : 0 < a16Weight s w) :
    a16Energy s w u (a16FirstMoment s w u / a16Weight s w) =
      a16SecondMoment s w u - (a16FirstMoment s w u)^2 / a16Weight s w ∧
    ∀ c : ℝ, a16SecondMoment s w u - (a16FirstMoment s w u)^2 / a16Weight s w
      ≤ a16Energy s w u c := by
  constructor
  · rw [a16_energy_completeSquare s w u hW] <;> simp
  · intro c
    rw [a16_energy_completeSquare s w u hW]
    exact le_add_of_nonneg_right (mul_nonneg (le_of_lt hW) (sq_nonneg _))

/-- Empty bins have zero energy for every center. -/
theorem a16_energy_empty {ι : Type*} (w u : ι → ℝ) (c : ℝ) :
    a16Energy (∅ : Finset ι) w u c = 0 := by
  simp [a16Energy]

/-- A singleton bin attains zero energy at its single observation. -/
theorem a16_energy_singleton {ι : Type*} (i : ι) (w u : ι → ℝ) :
    a16Energy ({i} : Finset ι) w u (u i) = 0 := by
  simp [a16Energy]

/-- Adding observations with nonnegative weights increases energy at each
    fixed center. Combined with the attained minimum, this yields subset
    monotonicity of the minimized energy. -/
theorem a16_energy_mono {ι : Type*} {s t : Finset ι}
    (hst : s ⊆ t) (w u : ι → ℝ) (hw : ∀ i ∈ t, 0 ≤ w i) (c : ℝ) :
    a16Energy s w u c ≤ a16Energy t w u c := by
  unfold a16Energy
  exact Finset.sum_le_sum_of_subset_of_nonneg hst
    (fun i hi _ => mul_nonneg (hw i hi) (sq_nonneg _))

/-- The paper's prime-bin first moment is B = sum log p. -/
theorem a16_prime_firstMoment (s : Finset ℕ) (hp : ∀ p ∈ s, 2 ≤ p) :
    a16FirstMoment s (fun p => (p : ℝ))
      (fun p => Real.log (p : ℝ) / (p : ℝ)) =
      s.sum (fun p => Real.log (p : ℝ)) := by
  unfold a16FirstMoment
  apply Finset.sum_congr rfl
  intro p hps
  have hpn : 0 < p := lt_of_lt_of_le (by decide : 0 < (2 : ℕ)) (hp p hps)
  have hpr : 0 < (p : ℝ) := by exact_mod_cast hpn
  field_simp [ne_of_gt hpr]

/-- The paper's prime-bin second moment is A = sum (log p)^2/p. -/
theorem a16_prime_secondMoment (s : Finset ℕ) (hp : ∀ p ∈ s, 2 ≤ p) :
    a16SecondMoment s (fun p => (p : ℝ))
      (fun p => Real.log (p : ℝ) / (p : ℝ)) =
      s.sum (fun p => (Real.log (p : ℝ))^2 / (p : ℝ)) := by
  unfold a16SecondMoment
  apply Finset.sum_congr rfl
  intro p hps
  have hpn : 0 < p := lt_of_lt_of_le (by decide : 0 < (2 : ℕ)) (hp p hps)
  have hpr : 0 < (p : ℝ) := by exact_mod_cast hpn
  field_simp [ne_of_gt hpr] <;> ring

#print axioms a16_energy_minimum
#print axioms a16_energy_mono
#print axioms a16_prime_firstMoment
#print axioms a16_prime_secondMoment

/-! A16/A17 v0.11 Sections 1–3: minimized subset property, harmonic
coefficient finite sum, normalized moment limit, and rational intercept budget.
The PNT/Stieltjes estimates and uniform tail for the concrete prime bins
are separate hypotheses/obligations. -/

theorem a16_minimized_subset {ι : Type*} {s t : Finset ι}
    (hst : s ⊆ t) (w u : ι → ℝ)
    (hw : ∀ i ∈ t, 0 ≤ w i)
    (hs : 0 < a16Weight s w) (ht : 0 < a16Weight t w) :
    a16SecondMoment s w u - (a16FirstMoment s w u)^2 / a16Weight s w
      ≤ a16SecondMoment t w u - (a16FirstMoment t w u)^2 / a16Weight t w := by
  calc
    _ ≤ a16Energy s w u (a16FirstMoment t w u / a16Weight t w) :=
      (a16_energy_minimum s w u hs).2 _
    _ ≤ a16Energy t w u (a16FirstMoment t w u / a16Weight t w) :=
      a16_energy_mono hst w u hw _
    _ = _ := (a16_energy_minimum t w u ht).1

/-- Zero-based index n corresponds to the manuscript's m = n+1. -/
noncomputable def a16HarmonicCoefficient (n : ℕ) : ℝ :=
  Real.log ((n : ℝ) + 1 + 1) - Real.log ((n : ℝ) + 1) -
    2 / (2 * (n : ℝ) + 3)

theorem a16_coefficient_log_ratio (n : ℕ) :
    a16HarmonicCoefficient n =
      Real.log (((n : ℝ) + 1 + 1) / ((n : ℝ) + 1)) -
        2 / (2 * (n : ℝ) + 3) := by
  unfold a16HarmonicCoefficient
  rw [Real.log_div (by positivity : (n : ℝ) + 1 + 1 ≠ 0)
    (by positivity : (n : ℝ) + 1 ≠ 0)]

noncomputable def a16Harmonic (n : ℕ) : ℝ :=
  (Finset.range n).sum (fun i => (1 : ℝ) / ((i : ℝ) + 1))

theorem a16_harmonic_step (n : ℕ) :
    a16Harmonic (n + 1) = a16Harmonic n + 1 / ((n : ℝ) + 1) := by
  unfold a16Harmonic
  rw [Finset.sum_range_succ]

/-- Exact finite coefficient sum in Section 2, not yet its Euler constant limit. -/
theorem a16_coefficient_partial_sum (N : ℕ) :
    (Finset.range N).sum a16HarmonicCoefficient =
      Real.log ((N : ℝ) + 1) - 2 * a16Harmonic (2*N+1) +
        a16Harmonic N + 2 := by
  induction N with
  | zero =>
      norm_num [a16Harmonic]
  | succ n ih =>
      have hdouble : a16Harmonic (2*(n+1)+1) =
          a16Harmonic (2*n+1) + 1/(2*(n : ℝ)+2) + 1/(2*(n : ℝ)+3) := by
        rw [show 2*(n+1)+1 = ((2*n+1)+1)+1 by omega,
          a16_harmonic_step ((2*n+1)+1), a16_harmonic_step (2*n+1)]
        have h2 : ((↑(2*n+1) : ℝ) + 1) = 2*(n : ℝ)+2 := by
          push_cast
          ring
        have h3 : ((↑((2*n+1)+1) : ℝ) + 1) = 2*(n : ℝ)+3 := by
          push_cast
          ring
        rw [h2, h3]
      rw [Finset.sum_range_succ, ih, hdouble, a16_harmonic_step n]
      simp only [a16HarmonicCoefficient, Nat.cast_succ]
      have h1 : (n : ℝ)+1 ≠ 0 := by positivity
      have h2 : 2*(n : ℝ)+2 ≠ 0 := by positivity
      have h3 : 2*(n : ℝ)+3 ≠ 0 := by positivity
      field_simp [h1, h2, h3] <;> ring

/-- Exact normalization of A-B²/W used in the fixed-bin limit. -/
theorem a16_normalized_bin_energy
    (A B W k L : ℝ) (hW : W ≠ 0) (hk : k ≠ 0) (hL : L ≠ 0) :
    (A - B^2/W)/L = A/L - (B/k)^2/(W*L/k^2) := by
  field_simp [hW, hk, hL] <;> ring

open scoped Topology in
/-- Given convergence of the three normalized moments, the normalized energy
expression converges. This does not discharge the PNT moment hypotheses. -/
theorem a16_fixed_bin_limit {ι : Type*} {l : Filter ι}
    (A B W : ι → ℝ) (a b w : ℝ)
    (hA : Filter.Tendsto A l (𝓝 a))
    (hB : Filter.Tendsto B l (𝓝 b))
    (hW : Filter.Tendsto W l (𝓝 w)) (hw : w ≠ 0) :
    Filter.Tendsto (fun k => A k - (B k)^2 / W k) l (𝓝 (a-b^2/w)) := by
  exact hA.sub ((hB.pow 2).div hW hw)

/-- Head/tail epsilon estimate for Section 2. A concrete uniform tail bound
and finite-head convergence must still be supplied. -/
theorem a16_head_tail_epsilon
    (total head target partialSum ε : ℝ)
    (h₁ : -ε/3 < total-head) (h₂ : total-head < ε/3)
    (h₃ : -ε/3 < head-partialSum) (h₄ : head-partialSum < ε/3)
    (h₅ : -ε/3 < partialSum-target) (h₆ : partialSum-target < ε/3) :
    -ε < total-target ∧ total-target < ε := by
  constructor <;> linarith

/-- The strict rational intercept comparisons in Section 3.
The analytic reductions to these constants remain separate. -/
theorem a16_intercept_budget :
    (3 * (3 * (15 : ℚ)^3 / 2 + 4 * 15^2 + 8 * 15)) / (12 * 1800) =
      811 / 960 ∧
    (811 : ℚ) / 960 < 845 / 1000 ∧
    (8 : ℚ) / 5 * 2 * (3 * 15 / 2 + 4 + 8 / 15) / 15^2 < 845 / 1000 ∧
    (62 : ℚ) / 100 + 845 / 1000 = 1465 / 1000 := by
  norm_num

#print axioms a16_minimized_subset
#print axioms a16_coefficient_partial_sum
#print axioms a16_normalized_bin_energy
#print axioms a16_fixed_bin_limit
#print axioms a16_head_tail_epsilon
#print axioms a16_intercept_budget

end DAN42
