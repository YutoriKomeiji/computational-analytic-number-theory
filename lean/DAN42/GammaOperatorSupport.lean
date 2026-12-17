import Mathlib
import DAN42.GammaRho
import DAN42.GammaSectorSupport

/-!
DAN-42 / RESEARCH_ONLY / NON_CANONICAL / NO_RH_PROOF_CLAIM

Concrete source-side support for the A33 odd-sector operator wrapper.

This file intentionally stops before the L2 Schur-test operator-norm theorem.
It formalizes the exact constant-kernel cancellation and source residual-kernel
algebra needed before the API-heavy operator layer.
-/

namespace DAN42

noncomputable section

open scoped Interval

/-- OW1: on a source function with zero interval mean, a constant kernel
contribution integrates to zero. -/
theorem constant_kernel_interval_cancels
    (c : ℝ) (f : ℝ → ℝ)
    (hmean : (∫ y in (-1 : ℝ)..1, f y) = 0) :
    (∫ y in (-1 : ℝ)..1, c * f y) = 0 := by
  rw [intervalIntegral.integral_const_mul, hmean, mul_zero]

/-- Source residual kernel after subtracting the constant 1/4 piece. -/
def a33ResidualKernel (A x y : ℝ) : ℝ :=
  A * (rho (A * |x - y|) - (1 : ℝ) / 4)

/-- OW6-0: the original signed source kernel, not the finite Taylor Gamma_M. -/
def a33SignedKernel (A x y : ℝ) : ℝ :=
  -A * rho (A * |x - y|)

/-- Exact pointwise signed source decomposition; no parity, positivity, or
integrability hypothesis is needed for this algebraic identity. -/
theorem a33SignedKernel_add_residual (A x y : ℝ) :
    a33SignedKernel A x y + a33ResidualKernel A x y = -A / 4 := by
  unfold a33SignedKernel a33ResidualKernel
  ring

/-- Symmetry of the original signed source kernel. -/
theorem a33SignedKernel_symm (A x y : ℝ) :
    a33SignedKernel A x y = a33SignedKernel A y x := by
  unfold a33SignedKernel
  rw [abs_sub_comm]

/-- OW6-0a: bind the original signed source kernel to the residual integral
on a zero-mean source representative. Integrability assumptions are explicit;
this lemma does not assert the full L2 operator or Hilbert-Schmidt bound. -/
theorem a33SignedKernel_integral_eq_neg_residual_of_mean_zero
    (A x : ℝ) (f : ℝ → ℝ)
    (hmean : (∫ y in (-1 : ℝ)..1, f y ∂volume) = 0)
    (hconst : IntervalIntegrable
      (fun y : ℝ => (-A / 4) * f y) volume (-1) 1)
    (hres : IntervalIntegrable
      (fun y : ℝ => a33ResidualKernel A x y * f y) volume (-1) 1) :
    (∫ y in (-1 : ℝ)..1, a33SignedKernel A x y * f y ∂volume)
      = -(∫ y in (-1 : ℝ)..1, a33ResidualKernel A x y * f y ∂volume) := by
  calc
    (∫ y in (-1 : ℝ)..1, a33SignedKernel A x y * f y ∂volume)
        = ∫ y in (-1 : ℝ)..1,
            (-A / 4) * f y - a33ResidualKernel A x y * f y ∂volume := by
      apply intervalIntegral.integral_congr
      intro y _
      have h := a33SignedKernel_add_residual A x y
      calc
        a33SignedKernel A x y * f y
            = (a33SignedKernel A x y + a33ResidualKernel A x y
                - a33ResidualKernel A x y) * f y := by ring
        _ = (-A / 4 - a33ResidualKernel A x y) * f y := by rw [h]
        _ = (-A / 4) * f y - a33ResidualKernel A x y * f y := by ring
    _ = (∫ y in (-1 : ℝ)..1, (-A / 4) * f y ∂volume)
          - (∫ y in (-1 : ℝ)..1, a33ResidualKernel A x y * f y ∂volume) := by
      exact intervalIntegral.integral_sub hconst hres
    _ = -(∫ y in (-1 : ℝ)..1, a33ResidualKernel A x y * f y ∂volume) := by
      simp only [intervalIntegral.integral_const_mul, hmean, mul_zero, zero_sub]

/-- OW6-0b: a pointwise odd real function has vanishing integral over
[-1,1]. This auxiliary lemma is not yet the a.e. odd L2-sector statement. -/
theorem a33PointwiseOdd_integral_zero
    (f : ℝ → ℝ) (hodd : ∀ y : ℝ, f (-y) = -f y) :
    (∫ y in (-1 : ℝ)..1, f y ∂MeasureTheory.volume) = 0 := by
  have hreflect :
      (∫ y in (-1 : ℝ)..1, f (-y) ∂MeasureTheory.volume)
        = ∫ y in (-1 : ℝ)..1, f y ∂MeasureTheory.volume := by
    simpa only [neg_neg] using (intervalIntegral.integral_comp_neg
      (f := f) (a := (-1 : ℝ)) (b := (1 : ℝ)))
  have hneg :
      (∫ y in (-1 : ℝ)..1, f (-y) ∂MeasureTheory.volume)
        = -(∫ y in (-1 : ℝ)..1, f y ∂MeasureTheory.volume) := by
    calc
      (∫ y in (-1 : ℝ)..1, f (-y) ∂MeasureTheory.volume)
          = ∫ y in (-1 : ℝ)..1, -f y ∂MeasureTheory.volume := by
        apply intervalIntegral.integral_congr
        intro y _
        exact hodd y
      _ = -(∫ y in (-1 : ℝ)..1, f y ∂MeasureTheory.volume) := by
        simp only [intervalIntegral.integral_neg]
  linarith

/-- The scalar cell upper bound from Theorem 1 of the monotone-fold paper.
The primitive is nondecreasing on the source interval. This lemma does not
identify the scalar expression with an integral or an operator norm. -/
theorem a33MonotoneFoldCell_upper (D : ℝ → ℝ) (L a b s : ℝ)
    (hD : MonotoneOn D (Set.Icc 0 L))
    (ha : L / 2 ≤ a) (has : a ≤ s) (hsb : s ≤ b) (hb : b ≤ L)
    (hL : 0 ≤ L) :
    D s - D (L - s) - 2 * D (s - L / 2) ≤
      D b - D (L - b) - 2 * D (a - L / 2) := by
  have hs_mem : s ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hb_mem : b ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, hb⟩
  have hLb_mem : L - b ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hLs_mem : L - s ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have ha_mem : a - L / 2 ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hs_shift_mem : s - L / 2 ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have h₁ := hD hs_mem hb_mem hsb
  have h₂ := hD hLb_mem hLs_mem (by linarith : L - b ≤ L - s)
  have h₃ := hD ha_mem hs_shift_mem (by linarith : a - L / 2 ≤ s - L / 2)
  linarith

/-- The quantitative scalar cell gap in Theorem 1 of the monotone-fold paper.
The one-sided Lipschitz premise is explicit; the concrete primitive and
odd-sector operator identification are independent remaining obligations. -/
theorem a33MonotoneFoldCell_gap (D : ℝ → ℝ) (L a b s M : ℝ)
    (hD : MonotoneOn D (Set.Icc 0 L))
    (hLip : ∀ x y : ℝ, x ∈ Set.Icc 0 L → y ∈ Set.Icc 0 L →
      x ≤ y → D y - D x ≤ M * (y - x))
    (ha : L / 2 ≤ a) (has : a ≤ s) (hsb : s ≤ b) (hb : b ≤ L)
    (hL : 0 ≤ L) :
    0 ≤ (D b - D (L - b) - 2 * D (a - L / 2)) -
      (D s - D (L - s) - 2 * D (s - L / 2)) ∧
    (D b - D (L - b) - 2 * D (a - L / 2)) -
      (D s - D (L - s) - 2 * D (s - L / 2)) ≤ 2 * M * (b - a) := by
  have hs_mem : s ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hb_mem : b ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, hb⟩
  have hLb_mem : L - b ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hLs_mem : L - s ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have ha_mem : a - L / 2 ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have hs_shift_mem : s - L / 2 ∈ Set.Icc (0 : ℝ) L := ⟨by linarith, by linarith⟩
  have h₁ := hLip s b hs_mem hb_mem hsb
  have h₂ := hLip (L - b) (L - s) hLb_mem hLs_mem (by linarith)
  have h₃ := hLip (a - L / 2) (s - L / 2) ha_mem hs_shift_mem (by linarith)
  constructor
  · exact sub_nonneg.mpr (a33MonotoneFoldCell_upper D L a b s hD ha has hsb hb hL)
  · nlinarith only [h₁, h₂, h₃]

#print axioms a33MonotoneFoldCell_gap

/-- OW6-0c: the full signed source kernel reduces to the negative residual
on pointwise odd representatives under the explicit integrability gates. -/
theorem a33SignedKernel_integral_eq_neg_residual_of_pointwise_odd
    (A x : ℝ) (f : ℝ → ℝ)
    (hodd : ∀ y : ℝ, f (-y) = -f y)
    (hconst : IntervalIntegrable
      (fun y : ℝ => (-A / 4) * f y) MeasureTheory.volume (-1) 1)
    (hres : IntervalIntegrable
      (fun y : ℝ => a33ResidualKernel A x y * f y) MeasureTheory.volume (-1) 1) :
    (∫ y in (-1 : ℝ)..1, a33SignedKernel A x y * f y ∂MeasureTheory.volume)
      = -(∫ y in (-1 : ℝ)..1, a33ResidualKernel A x y * f y ∂MeasureTheory.volume) := by
  exact a33SignedKernel_integral_eq_neg_residual_of_mean_zero
    A x f (a33PointwiseOdd_integral_zero f hodd) hconst hres

/-- OW2: inside the proved Y=7 rho interval, the absolute residual kernel is
exactly A times the nonnegative quarter deficit. -/
theorem abs_a33ResidualKernel_eq_deficit
    {A x y : ℝ} (hA : 0 ≤ A)
    (hz7 : A * |x - y| ≤ Real.log 7) :
    |a33ResidualKernel A x y|
      = A * ((1 : ℝ) / 4 - rho (A * |x - y|)) := by
  have hz0 : 0 ≤ A * |x - y| := mul_nonneg hA (abs_nonneg _)
  have hr0 : 0 ≤ rho (A * |x - y|) :=
    rho_nonneg_y7_target _ hz0 hz7
  have hrq : rho (A * |x - y|) ≤ (1 : ℝ) / 4 :=
    rho_le_quarter_target _ hz0
  unfold a33ResidualKernel
  rw [abs_mul, abs_of_nonneg hA, quarter_deficit_abs hr0 hrq]

/-- The source residual kernel is symmetric in its two spatial variables. -/
theorem a33ResidualKernel_symm (A x y : ℝ) :
    a33ResidualKernel A x y = a33ResidualKernel A y x := by
  unfold a33ResidualKernel
  rw [abs_sub_comm]


/-- Quarter-deficit function used by the A33 Schur row bound. -/
def a33Deficit (z : ℝ) : ℝ :=
  (1 : ℝ) / 4 - rho z

/-- OW3-left: exact affine substitution on the left half-interval.
This is the source-specific change z = A(x-y), before the absolute-value split
is assembled. -/
theorem a33Deficit_left_affine_substitution (A x : ℝ) :
    A * (∫ y in (-1 : ℝ)..x, a33Deficit (A*x - A*y))
      = ∫ z in (0 : ℝ)..A * (x+1), a33Deficit z := by
  change A • (∫ y in (-1 : ℝ)..x, a33Deficit (A*x - A*y)) = _
  rw [intervalIntegral.smul_integral_comp_sub_mul]
  congr 1 <;> ring

/-- OW3-right: exact affine substitution on the right half-interval.
This is the source-specific change z = A(y-x), before the absolute-value split
is assembled. -/
theorem a33Deficit_right_affine_substitution (A x : ℝ) :
    A * (∫ y in x..(1 : ℝ), a33Deficit (A*y - A*x))
      = ∫ z in (0 : ℝ)..A * (1-x), a33Deficit z := by
  change A • (∫ y in x..(1 : ℝ), a33Deficit (A*y - A*x)) = _
  rw [intervalIntegral.smul_integral_comp_mul_sub]
  congr 1 <;> ring


/-- Source scale A = log 7 / 2. -/
def a33Scale : ℝ :=
  Real.log 7 / 2

theorem a33Scale_pos : 0 < a33Scale := by
  unfold a33Scale
  have hlog : 0 < Real.log (7 : ℝ) := Real.log_pos (by norm_num)
  positivity

/-- OW4-left algebra: for x in [-1,1], the left change-of-variables endpoint
A(x+1) lies in [0, log 7]. -/
theorem a33_left_limit_mem
    {x : ℝ} (hxlo : -1 ≤ x) (hxhi : x ≤ 1) :
    0 ≤ a33Scale * (x + 1) ∧
      a33Scale * (x + 1) ≤ Real.log 7 := by
  have hA : 0 ≤ a33Scale := le_of_lt a33Scale_pos
  have hx0 : 0 ≤ x + 1 := by linarith
  have hx2 : x + 1 ≤ 2 := by linarith
  constructor
  · exact mul_nonneg hA hx0
  · unfold a33Scale
    have hlog : 0 ≤ Real.log (7 : ℝ) := le_of_lt (Real.log_pos (by norm_num))
    nlinarith [mul_le_mul_of_nonneg_left hx2 hlog]

/-- OW4-right algebra: for x in [-1,1], the right change-of-variables endpoint
A(1-x) lies in [0, log 7]. -/
theorem a33_right_limit_mem
    {x : ℝ} (hxlo : -1 ≤ x) (hxhi : x ≤ 1) :
    0 ≤ a33Scale * (1 - x) ∧
      a33Scale * (1 - x) ≤ Real.log 7 := by
  have hA : 0 ≤ a33Scale := le_of_lt a33Scale_pos
  have hx0 : 0 ≤ 1 - x := by linarith
  have hx2 : 1 - x ≤ 2 := by linarith
  constructor
  · exact mul_nonneg hA hx0
  · unfold a33Scale
    have hlog : 0 ≤ Real.log (7 : ℝ) := le_of_lt (Real.log_pos (by norm_num))
    nlinarith [mul_le_mul_of_nonneg_left hx2 hlog]


/-- The quarter deficit is nonnegative on the proved Y=7 interval. -/
theorem a33Deficit_nonneg_y7
    {z : ℝ} (hz0 : 0 ≤ z) (_hz7 : z ≤ Real.log 7) :
    0 ≤ a33Deficit z := by
  unfold a33Deficit
  linarith [rho_le_quarter_target z hz0]

/-- OW4 integral majorant: every prefix integral of the nonnegative deficit on
[0, log 7] is bounded by the full interval integral.  Integrability is kept as
an explicit interface hypothesis for the later operator wrapper. -/
theorem a33Deficit_prefix_le_full
    {t : ℝ} (ht0 : 0 ≤ t) (ht7 : t ≤ Real.log 7)
    (hint : IntervalIntegrable a33Deficit volume 0 (Real.log 7)) :
    (∫ z in (0 : ℝ)..t, a33Deficit z ∂volume)
      ≤ ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
  have hlog0 : 0 ≤ Real.log (7 : ℝ) :=
    le_of_lt (Real.log_pos (by norm_num))
  have h0mem : (0 : ℝ) ∈ [[(0 : ℝ), Real.log 7]] := by
    rw [Set.uIcc_of_le hlog0]
    exact ⟨le_rfl, hlog0⟩
  have htmem : t ∈ [[(0 : ℝ), Real.log 7]] := by
    rw [Set.uIcc_of_le hlog0]
    exact ⟨ht0, ht7⟩
  have hLmem : Real.log 7 ∈ [[(0 : ℝ), Real.log 7]] := by
    rw [Set.uIcc_of_le hlog0]
    exact ⟨hlog0, le_rfl⟩
  have hprefix : IntervalIntegrable a33Deficit volume 0 t :=
    hint.mono_set (Set.uIcc_subset_uIcc h0mem htmem)
  have hsuffix : IntervalIntegrable a33Deficit volume t (Real.log 7) :=
    hint.mono_set (Set.uIcc_subset_uIcc htmem hLmem)
  have hsuffix_nonneg :
      0 ≤ ∫ z in t..Real.log 7, a33Deficit z ∂volume := by
    exact intervalIntegral.integral_nonneg ht7 (fun z hz =>
      a33Deficit_nonneg_y7 (ht0.trans hz.1) hz.2)
  have hadd :=
    intervalIntegral.integral_add_adjacent_intervals hprefix hsuffix
  calc
    (∫ z in (0 : ℝ)..t, a33Deficit z ∂volume)
        ≤ (∫ z in (0 : ℝ)..t, a33Deficit z ∂volume)
            + ∫ z in t..Real.log 7, a33Deficit z ∂volume :=
      le_add_of_nonneg_right hsuffix_nonneg
    _ = ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
      exact hadd

/-- OW4-left majorant at the source scale. -/
theorem a33_left_deficit_integral_le_full
    {x : ℝ} (hxlo : -1 ≤ x) (hxhi : x ≤ 1)
    (hint : IntervalIntegrable a33Deficit volume 0 (Real.log 7)) :
    (∫ z in (0 : ℝ)..a33Scale *(x+1), a33Deficit z ∂volume)
      ≤ ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
  exact a33Deficit_prefix_le_full
    (a33_left_limit_mem hxlo hxhi).1
    (a33_left_limit_mem hxlo hxhi).2 hint

/-- OW4-right majorant at the source scale. -/
theorem a33_right_deficit_integral_le_full
    {x : ℝ} (hxlo : -1 ≤ x) (hxhi : x ≤ 1)
    (hint : IntervalIntegrable a33Deficit volume 0 (Real.log 7)) :
    (∫ z in (0 : ℝ)..a33Scale *(1-x), a33Deficit z ∂volume)
      ≤ ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
  exact a33Deficit_prefix_le_full
    (a33_right_limit_mem hxlo hxhi).1
    (a33_right_limit_mem hxlo hxhi).2 hint


/-- OW4-combined: the two exact change-of-variables prefixes are jointly
bounded by twice the full Y=7 deficit integral.  This is the scalar row
majorant before reconnecting the prefixes to the absolute residual kernel. -/
theorem a33_split_deficit_integrals_le_two_full
    {x : ℝ} (hxlo : -1 ≤ x) (hxhi : x ≤ 1)
    (hint : IntervalIntegrable a33Deficit volume 0 (Real.log 7)) :
    (∫ z in (0 : ℝ)..a33Scale * (x + 1), a33Deficit z ∂volume)
        + (∫ z in (0 : ℝ)..a33Scale * (1 - x), a33Deficit z ∂volume)
      ≤ 2 * ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
  have hleft :=
    a33_left_deficit_integral_le_full hxlo hxhi hint
  have hright :=
    a33_right_deficit_integral_le_full hxlo hxhi hint
  calc
    (∫ z in (0 : ℝ)..a33Scale * (x + 1), a33Deficit z ∂volume)
        + (∫ z in (0 : ℝ)..a33Scale * (1 - x), a33Deficit z ∂volume)
      ≤ (∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume)
          + (∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume) :=
        add_le_add hleft hright
    _ = 2 * ∫ z in (0 : ℝ)..Real.log 7, a33Deficit z ∂volume := by
      ring


/-- Left-half pointwise specialization of the residual deficit formula. -/
theorem abs_a33ResidualKernel_left_eq
    {x y : ℝ} (hxhi : x ≤ 1) (hylo : -1 ≤ y) (hyle : y ≤ x) :
    |a33ResidualKernel a33Scale x y|
      = a33Scale * a33Deficit (a33Scale*x - a33Scale*y) := by
  have hA : 0 ≤ a33Scale := le_of_lt a33Scale_pos
  have hxy0 : 0 ≤ x - y := sub_nonneg.mpr hyle
  have hxy2 : x - y ≤ 2 := by linarith
  have hz7 : a33Scale * |x-y| ≤ Real.log 7 := by
    rw [abs_of_nonneg hxy0]
    unfold a33Scale
    have hlog : 0 ≤ Real.log (7 : ℝ) := le_of_lt (Real.log_pos (by norm_num))
    nlinarith [mul_le_mul_of_nonneg_left hxy2 hlog]
  rw [abs_a33ResidualKernel_eq_deficit hA hz7]
  unfold a33Deficit
  congr 2
  rw [abs_of_nonneg hxy0]
  ring

/-- Right-half pointwise specialization of the residual deficit formula. -/
theorem abs_a33ResidualKernel_right_eq
    {x y : ℝ} (hxlo : -1 ≤ x) (hyhi : y ≤ 1) (hxle : x ≤ y) :
    |a33ResidualKernel a33Scale x y|
      = a33Scale * a33Deficit (a33Scale*y - a33Scale*x) := by
  have hA : 0 ≤ a33Scale := le_of_lt a33Scale_pos
  have hyx0 : 0 ≤ y - x := sub_nonneg.mpr hxle
  have hyx2 : y - x ≤ 2 := by linarith
  have hz7 : a33Scale * |x-y| ≤ Real.log 7 := by
    rw [abs_sub_comm, abs_of_nonneg hyx0]
    unfold a33Scale
    have hlog : 0 ≤ Real.log (7 : ℝ) := le_of_lt (Real.log_pos (by norm_num))
    nlinarith [mul_le_mul_of_nonneg_left hyx2 hlog]
  rw [abs_a33ResidualKernel_eq_deficit hA hz7]
  unfold a33Deficit
  congr 2
  rw [abs_sub_comm, abs_of_nonneg hyx0]
  ring

end

end DAN42
