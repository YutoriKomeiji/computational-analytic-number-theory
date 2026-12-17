import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Series
import Mathlib.Analysis.Calculus.MeanValue

/-!
DAN-42 / RESEARCH_ONLY / NON_CANONICAL / NO_RH_PROOF_CLAIM

Formalization staging file for the elementary gamma-kernel inequality.
The paper proof uses positivity of the power-series coefficients of
  F z = (2+z) sinh z - 2 z exp(z/2).
This file records the stable theorem targets; current source is intended to be placeholder-free.
-/

namespace DAN42

noncomputable section

def rho (z : ℝ) : ℝ :=
  if z = 0 then (1 : ℝ) / 4
  else Real.exp (3*z/2) / (Real.exp (2*z) - 1) - 1/(2*z)

/-- The regularized endpoint is definitionally the paper value. -/
@[simp] theorem rho_zero : rho 0 = (1 : ℝ) / 4 := by
  simp [rho]

/-- Away from zero, unfold the source formula without changing normalization. -/
theorem rho_of_ne_zero {z : ℝ} (hz : z ≠ 0) :
    rho z = Real.exp (3*z/2) / (Real.exp (2*z) - 1) - 1/(2*z) := by
  simp [rho, hz]

/-- Any proof of the positive-z upper bound transports to the regularized kernel.
This isolates the z=0 branch from the remaining analytic work. -/
theorem rho_le_quarter_of_pos_proof
    (hpos : ∀ z : ℝ, 0 < z →
      Real.exp (3*z/2) / (Real.exp (2*z) - 1) - 1/(2*z) ≤ (1 : ℝ) / 4)
    (z : ℝ) (hz : 0 ≤ z) :
    rho z ≤ (1 : ℝ) / 4 := by
  rcases eq_or_lt_of_le hz with rfl | hzpos
  · simp
  · rw [rho_of_ne_zero (ne_of_gt hzpos)]
    exact hpos z hzpos

/-- Any proof of the positive-z Y=7 lower bound transports to the regularized
kernel, again leaving only the analytic z>0 obligation. -/
theorem rho_nonneg_y7_of_pos_proof
    (hpos : ∀ z : ℝ, 0 < z → z ≤ Real.log 7 →
      0 ≤ Real.exp (3*z/2) / (Real.exp (2*z) - 1) - 1/(2*z))
    (z : ℝ) (hz0 : 0 ≤ z) (hz7 : z ≤ Real.log 7) :
    0 ≤ rho z := by
  rcases eq_or_lt_of_le hz0 with rfl | hzpos
  · norm_num [rho]
  · rw [rho_of_ne_zero (ne_of_gt hzpos)]
    exact hpos z hzpos hz7

/-- For positive z, the source denominator exp(2z)-1 is strictly positive.
This is the sign fact needed before clearing the denominator in the upper and
lower rho inequalities. -/
theorem exp_two_mul_sub_one_pos {z : ℝ} (hz : 0 < z) :
    0 < Real.exp (2*z) - 1 := by
  have h2z : 0 < 2*z := by positivity
  have hexp : 1 < Real.exp (2*z) := by
    simpa using (Real.one_lt_exp_iff.mpr h2z)
  linarith

/-- Clearing the two positive denominators reduces the source upper bound to
the polynomial-exponential inequality used by the paper proof. -/
theorem rho_formula_le_quarter_of_cleared
    {z : ℝ} (hz : 0 < z)
    (hclear : 4*z*Real.exp (3*z/2) ≤ (2+z)*(Real.exp (2*z)-1)) :
    Real.exp (3*z/2) / (Real.exp (2*z)-1) - 1/(2*z) ≤ (1 : ℝ) / 4 := by
  have hden : 0 < Real.exp (2*z) - 1 := exp_two_mul_sub_one_pos hz
  have hz4 : 0 < 4*z := by positivity
  have hfrac :
      Real.exp (3*z/2) / (Real.exp (2*z)-1) ≤ (2+z) / (4*z) := by
    apply (div_le_div_iff₀ hden hz4).2
    nlinarith [hclear]
  calc
    Real.exp (3*z/2) / (Real.exp (2*z)-1) - 1/(2*z)
        ≤ (2+z)/(4*z) - 1/(2*z) := sub_le_sub_right hfrac _
    _ = (1 : ℝ)/4 := by
      field_simp [ne_of_gt hz]
      ring

/-- Exact source identity used by the paper:
exp(2z)-1 = 2 exp(z) sinh(z). -/
theorem exp_two_mul_sub_one_eq_two_exp_mul_sinh (z : ℝ) :
    Real.exp (2*z) - 1 = 2 * Real.exp z * Real.sinh z := by
  rw [Real.sinh_eq]
  have hsq : Real.exp z * Real.exp z = Real.exp (2*z) := by
    rw [← Real.exp_add]
    congr 1
    ring
  have hcancel : Real.exp z * Real.exp (-z) = 1 := by
    rw [← Real.exp_add]
    norm_num
  rw [← hsq, ← hcancel]
  ring

/-- The cleared upper-bound difference factors through the paper's
F(z)=(2+z)sinh(z)-2z exp(z/2). -/
theorem cleared_upper_difference_factorization (z : ℝ) :
    (2+z)*(Real.exp (2*z)-1) - 4*z*Real.exp (3*z/2)
      =
    2*Real.exp z*((2+z)*Real.sinh z - 2*z*Real.exp (z/2)) := by
  rw [exp_two_mul_sub_one_eq_two_exp_mul_sinh]
  have h32 : Real.exp (3*z/2) = Real.exp z * Real.exp (z/2) := by
    rw [← Real.exp_add]
    congr 1
    ring
  rw [h32]
  ring

/-- Elementary arithmetic core for the odd Taylor coefficients:
n+1 <= 2^n for every natural n. -/
theorem nat_succ_le_two_pow (n : ℕ) : n + 1 ≤ 2^n := by
  induction n with
  | zero =>
      norm_num
  | succ n ih =>
      have hstep : n + 2 ≤ 2 * (n + 1) := by omega
      have hdouble : 2 * (n + 1) ≤ 2 * 2^n :=
        Nat.mul_le_mul_left 2 ih
      calc
        n + 2 ≤ 2 * (n + 1) := hstep
        _ ≤ 2 * 2^n := hdouble
        _ = 2^(n+1) := by
          rw [pow_succ]
          ring

/-- Paper form of the same bound: for m>=1, m <= 2^(m-1). -/
theorem nat_le_two_pow_pred {m : ℕ} (hm : 1 ≤ m) :
    m ≤ 2^(m-1) := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : m ≠ 0)
  simpa using nat_succ_le_two_pow n

/-- Real-valued bridge for the paper coefficient inequalities. -/
theorem natCast_le_two_pow_pred {m : ℕ} (hm : 1 ≤ m) :
    (m : ℝ) ≤ ((2 : ℝ) ^ (m-1)) := by
  exact_mod_cast nat_le_two_pow_pred hm


/-- Nat-form power bound used by the even reindexed coefficient. -/
theorem one_le_four_pow_nat (k : ℕ) : 1 ≤ 4^k := by
  exact Nat.one_le_pow k 4 (by omega)

/-- Nat-form bound used by the odd reindexed coefficient:
2k+3 <= 4^(k+1). This is a direct specialization of m <= 2^(m-1). -/
theorem two_mul_add_three_le_four_pow_succ (k : ℕ) :
    2*k + 3 ≤ 4^(k+1) := by
  have h := nat_le_two_pow_pred (m := 2*k + 3) (by omega)
  have hsub : 2*k + 3 - 1 = 2 * (k+1) := by omega
  rw [hsub] at h
  calc
    2*k + 3 ≤ 2^(2*(k+1)) := h
    _ = (2^2)^(k+1) := by rw [pow_mul]
    _ = 4^(k+1) := by norm_num

/-- Real cast of the even power bound. -/
theorem one_le_four_pow_real (k : ℕ) :
    (1 : ℝ) ≤ (4 : ℝ)^k := by
  exact_mod_cast one_le_four_pow_nat k

/-- Real cast of the odd power bound. -/
theorem two_mul_add_three_le_four_pow_succ_real (k : ℕ) :
    ((2*k + 3 : ℕ) : ℝ) ≤ (4 : ℝ)^(k+1) := by
  exact_mod_cast two_mul_add_three_le_four_pow_succ k

/-- Every natural factorial remains strictly positive after casting to Real. -/
theorem factorial_cast_pos_real (n : ℕ) :
    0 < (Nat.factorial n : ℝ) := by
  exact_mod_cast Nat.factorial_pos n

/-- Reindexed even Taylor coefficient of F at m=2k+2.
This avoids negative Nat exponents: 2^(2-m)=1/4^k. -/
def a33EvenCoeff (k : ℕ) : ℝ :=
  (1 - 1 / ((4 : ℝ) ^ k)) / (Nat.factorial (2*k + 1) : ℝ)

/-- Reindexed odd Taylor coefficient of F at m=2k+3.
This avoids negative Nat exponents: 2^(2-m)=1/(2*4^k). -/
def a33OddCoeff (k : ℕ) : ℝ :=
  (2 / (((2*k + 3 : ℕ) : ℝ)) - 1 / (2 * ((4 : ℝ) ^ k))) /
    (Nat.factorial (2*k + 2) : ℝ)

/-- Even reindexed coefficients are nonnegative. -/
theorem a33EvenCoeff_nonneg (k : ℕ) : 0 ≤ a33EvenCoeff k := by
  have hqpos : 0 < (4 : ℝ)^k := pow_pos (by norm_num) k
  have hq : (1 : ℝ) ≤ (4 : ℝ)^k := one_le_four_pow_real k
  have hrecip : 1 / ((4 : ℝ)^k) ≤ 1 := by
    apply (div_le_iff₀ hqpos).2
    simpa using hq
  have hnum : 0 ≤ 1 - 1 / ((4 : ℝ)^k) := by linarith
  have hfac : 0 ≤ (Nat.factorial (2*k + 1) : ℝ) :=
    le_of_lt (factorial_cast_pos_real (2*k + 1))
  exact div_nonneg hnum hfac

/-- Odd reindexed coefficients are nonnegative. -/
theorem a33OddCoeff_nonneg (k : ℕ) : 0 ≤ a33OddCoeff k := by
  have hqpos : 0 < (4 : ℝ)^k := pow_pos (by norm_num) k
  have hmpos : 0 < ((2*k + 3 : ℕ) : ℝ) := by positivity
  have hleftpos : 0 < 2 * ((4 : ℝ)^k) := by positivity
  have hpow : ((2*k + 3 : ℕ) : ℝ) ≤ (4 : ℝ)^(k+1) :=
    two_mul_add_three_le_four_pow_succ_real k
  have hpow' : ((2*k + 3 : ℕ) : ℝ) ≤ 4 * ((4 : ℝ)^k) := by
    rw [pow_succ] at hpow
    nlinarith [hpow]
  have hrecip : 1 / (2 * ((4 : ℝ)^k)) ≤ 2 / ((2*k + 3 : ℕ) : ℝ) := by
    apply (div_le_div_iff₀ hleftpos hmpos).2
    nlinarith
  have hnum : 0 ≤ 2 / ((2*k + 3 : ℕ) : ℝ) - 1 / (2 * ((4 : ℝ)^k)) := by
    linarith
  have hfac : 0 ≤ (Nat.factorial (2*k + 2) : ℝ) :=
    le_of_lt (factorial_cast_pos_real (2*k + 2))
  exact div_nonneg hnum hfac

/-- Existing Mathlib sinh series, scaled by 2. -/
theorem hasSum_two_sinh_series (z : ℝ) :
    HasSum (fun n : ℕ => 2 * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ)))
      (2 * Real.sinh z) := by
  simpa [mul_assoc] using (Real.hasSum_sinh z).mul_left 2

/-- Existing Mathlib sinh series, scaled by z. This is the even stream after
one power shift, but we keep the original n-index until the final coefficient alignment. -/
theorem hasSum_z_mul_sinh_series (z : ℝ) :
    HasSum (fun n : ℕ => z * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ)))
      (z * Real.sinh z) := by
  simpa [mul_assoc] using (Real.hasSum_sinh z).mul_left z

/-- Parity-preserving decomposition of the A33 upper analytic core.
The first bracket has only odd powers; the second only even powers. -/
theorem a33_F_parity_split (z : ℝ) :
    (2+z) * Real.sinh z - 2*z*Real.exp (z/2)
      =
    (2*Real.sinh z - 2*z*Real.cosh (z/2))
      + (z*Real.sinh z - 2*z*Real.sinh (z/2)) := by
  rw [← Real.sinh_add_cosh (z/2)]
  ring

/-- Odd-power HasSum component of the parity split. -/
theorem hasSum_a33_odd_stream (z : ℝ) :
    HasSum
      (fun n : ℕ =>
        2 * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ))
          - 2*z * ((z/2)^(2*n) / (Nat.factorial (2*n) : ℝ)))
      (2*Real.sinh z - 2*z*Real.cosh (z/2)) := by
  exact (hasSum_two_sinh_series z).sub
    ((Real.hasSum_cosh (z/2)).mul_left (2*z))

/-- Even-power HasSum component of the parity split. -/
theorem hasSum_a33_even_stream (z : ℝ) :
    HasSum
      (fun n : ℕ =>
        z * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ))
          - 2*z * ((z/2)^(2*n+1) / (Nat.factorial (2*n+1) : ℝ)))
      (z*Real.sinh z - 2*z*Real.sinh (z/2)) := by
  exact (hasSum_z_mul_sinh_series z).sub
    ((Real.hasSum_sinh (z/2)).mul_left (2*z))

/-- Raw odd-stream term from the parity-local HasSum source. -/
def a33OddStreamTerm (z : ℝ) (n : ℕ) : ℝ :=
  2 * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ))
    - 2*z * ((z/2)^(2*n) / (Nat.factorial (2*n) : ℝ))

/-- Raw even-stream term from the parity-local HasSum source. -/
def a33EvenStreamTerm (z : ℝ) (n : ℕ) : ℝ :=
  z * (z^(2*n+1) / (Nat.factorial (2*n+1) : ℝ))
    - 2*z * ((z/2)^(2*n+1) / (Nat.factorial (2*n+1) : ℝ))

/-- The odd stream has an exact zero head term. -/
@[simp] theorem a33OddStreamTerm_zero (z : ℝ) :
    a33OddStreamTerm z 0 = 0 := by
  norm_num [a33OddStreamTerm]

/-- Factored even stream term used after the raw-term identity. -/
def a33EvenFactoredTerm (z : ℝ) (k : ℕ) : ℝ :=
  a33EvenCoeff k * z^(2*k+2)

/-- Factored odd successor term used after the raw-term identity. -/
def a33OddFactoredTerm (z : ℝ) (k : ℕ) : ℝ :=
  a33OddCoeff k * z^(2*k+3)

/-- Factored even terms are nonnegative for z>=0. -/
theorem a33EvenFactoredTerm_nonneg {z : ℝ} (hz : 0 ≤ z) (k : ℕ) :
    0 ≤ a33EvenFactoredTerm z k := by
  exact mul_nonneg (a33EvenCoeff_nonneg k) (pow_nonneg hz _)

/-- Factored odd successor terms are nonnegative for z>=0. -/
theorem a33OddFactoredTerm_nonneg {z : ℝ} (hz : 0 ≤ z) (k : ℕ) :
    0 ≤ a33OddFactoredTerm z k := by
  exact mul_nonneg (a33OddCoeff_nonneg k) (pow_nonneg hz _)

/-- Raw even stream term equals its coefficient-times-power factorization. -/
theorem a33EvenStreamTerm_eq_factored (z : ℝ) (k : ℕ) :
    a33EvenStreamTerm z k = a33EvenFactoredTerm z k := by
  unfold a33EvenStreamTerm a33EvenFactoredTerm a33EvenCoeff
  rw [div_pow]
  have htwo : (2 : ℝ)^(2*k+1) = 2 * (4 : ℝ)^k := by
    rw [show 2*k+1 = 2*k + 1 by omega, pow_add, pow_mul]
    norm_num
    ring
  rw [htwo]
  have hfac : (Nat.factorial (2*k+1) : ℝ) ≠ 0 :=
    ne_of_gt (factorial_cast_pos_real (2*k+1))
  field_simp [hfac]
  ring

/-- Raw odd successor term equals its coefficient-times-power factorization. -/
theorem a33OddStreamTerm_succ_eq_factored (z : ℝ) (k : ℕ) :
    a33OddStreamTerm z (k+1) = a33OddFactoredTerm z k := by
  unfold a33OddStreamTerm a33OddFactoredTerm a33OddCoeff
  rw [div_pow]
  have hpow : (2 : ℝ)^(2*(k+1)) = (4 : ℝ)^(k+1) := by
    rw [pow_mul]
    norm_num
  rw [hpow]
  have hfac : (Nat.factorial (2*k+2) : ℝ) ≠ 0 :=
    ne_of_gt (factorial_cast_pos_real (2*k+2))
  have hfacsucc_nat :
      Nat.factorial (2*(k+1)+1)
        = (2*k+3) * Nat.factorial (2*k+2) := by
    have hi : 2*(k+1)+1 = (2*k+2)+1 := by omega
    rw [hi, Nat.factorial_succ]
  have hfacsucc :
      (Nat.factorial (2*(k+1)+1) : ℝ)
        = ((2*k+3 : ℕ) : ℝ) * (Nat.factorial (2*k+2) : ℝ) := by
    exact_mod_cast hfacsucc_nat
  rw [hfacsucc]
  field_simp [hfac]
  ring

/-- Every raw even-stream term is nonnegative for z>=0. -/
theorem a33EvenStreamTerm_nonneg {z : ℝ} (hz : 0 ≤ z) (k : ℕ) :
    0 ≤ a33EvenStreamTerm z k := by
  rw [a33EvenStreamTerm_eq_factored]
  exact a33EvenFactoredTerm_nonneg hz k

/-- Every raw odd-stream term is nonnegative for z>=0. -/
theorem a33OddStreamTerm_nonneg {z : ℝ} (hz : 0 ≤ z) (n : ℕ) :
    0 ≤ a33OddStreamTerm z n := by
  cases n with
  | zero => simp
  | succ k =>
      simpa [Nat.succ_eq_add_one, a33OddStreamTerm_succ_eq_factored] using
        (a33OddFactoredTerm_nonneg hz k)

/-- The even parity stream has nonnegative sum for z>=0. -/
theorem a33_even_stream_value_nonneg {z : ℝ} (hz : 0 ≤ z) :
    0 ≤ z*Real.sinh z - 2*z*Real.sinh (z/2) := by
  have hs : HasSum (fun n : ℕ => a33EvenStreamTerm z n)
      (z*Real.sinh z - 2*z*Real.sinh (z/2)) := by
    simpa [a33EvenStreamTerm] using hasSum_a33_even_stream z
  exact HasSum.nonneg (fun n => a33EvenStreamTerm_nonneg hz n) hs

/-- The odd parity stream has nonnegative sum for z>=0. -/
theorem a33_odd_stream_value_nonneg {z : ℝ} (hz : 0 ≤ z) :
    0 ≤ 2*Real.sinh z - 2*z*Real.cosh (z/2) := by
  have hs : HasSum (fun n : ℕ => a33OddStreamTerm z n)
      (2*Real.sinh z - 2*z*Real.cosh (z/2)) := by
    simpa [a33OddStreamTerm] using hasSum_a33_odd_stream z
  exact HasSum.nonneg (fun n => a33OddStreamTerm_nonneg hz n) hs

/-- The A33 upper analytic core is nonnegative on z>=0. -/
theorem a33_F_nonneg {z : ℝ} (hz : 0 ≤ z) :
    0 ≤ (2+z) * Real.sinh z - 2*z*Real.exp (z/2) := by
  rw [a33_F_parity_split]
  exact add_nonneg (a33_odd_stream_value_nonneg hz) (a33_even_stream_value_nonneg hz)

/-- Stable target: the regular gamma scalar kernel is bounded above by 1/4. -/
theorem rho_le_quarter_target (z : ℝ) (hz : 0 ≤ z) :
    rho z ≤ (1 : ℝ) / 4 := by
  apply rho_le_quarter_of_pos_proof ?_ z hz
  intro x hx
  apply rho_formula_le_quarter_of_cleared hx
  have hF :
      0 ≤ (2+x) * Real.sinh x - 2*x*Real.exp (x/2) :=
    a33_F_nonneg (le_of_lt hx)
  have hdiff :
      0 ≤ (2+x)*(Real.exp (2*x)-1) - 4*x*Real.exp (3*x/2) := by
    rw [cleared_upper_difference_factorization]
    exact mul_nonneg (mul_nonneg (by norm_num) (le_of_lt (Real.exp_pos x))) hF
  linarith

/-- A33 lower analytic core. -/
def a33LowerCore (z : ℝ) : ℝ :=
  2*z - Real.exp (z/2) + Real.exp (-3*z/2)

/-- The lower analytic core vanishes at the regular endpoint. -/
@[simp] theorem a33LowerCore_zero :
    a33LowerCore 0 = 0 := by
  norm_num [a33LowerCore]

/-- Exact cleared lower-bound difference factorization through the paper core h. -/
theorem cleared_lower_difference_factorization (z : ℝ) :
    2*z*Real.exp (3*z/2) - (Real.exp (2*z)-1)
      = Real.exp (3*z/2) * a33LowerCore z := by
  have h2 :
      Real.exp (2*z) = Real.exp (3*z/2) * Real.exp (z/2) := by
    rw [← Real.exp_add]
    congr 1
    ring
  have hone :
      (1 : ℝ) = Real.exp (3*z/2) * Real.exp (-3*z/2) := by
    rw [← Real.exp_add]
    have hzsum : 3*z/2 + (-3*z/2) = 0 := by ring
    rw [hzsum]
    norm_num
  rw [h2, hone]
  unfold a33LowerCore
  ring

/-- Closed form of the first derivative of the A33 lower core, kept as a
separate source object before binding calculus APIs. -/
def a33LowerDerivCore (z : ℝ) : ℝ :=
  2 - (1/2) * Real.exp (z/2) - (3/2) * Real.exp (-3*z/2)

/-- Closed form of the second derivative of the A33 lower core. -/
def a33LowerSecondCore (z : ℝ) : ℝ :=
  -(1/4) * Real.exp (z/2) + (9/4) * Real.exp (-3*z/2)

/-- The first-derivative core vanishes at z=0. -/
@[simp] theorem a33LowerDerivCore_zero :
    a33LowerDerivCore 0 = 0 := by
  norm_num [a33LowerDerivCore]

/-- Exact source factorization controlling the sign change of h'' at log 3:
h''(z) = (1/4) exp(-3z/2) (9-exp(2z)). -/
theorem a33LowerSecondCore_factorization (z : ℝ) :
    a33LowerSecondCore z
      = (1/4) * Real.exp (-3*z/2) * (9 - Real.exp (2*z)) := by
  have hexp :
      Real.exp (z/2) = Real.exp (-3*z/2) * Real.exp (2*z) := by
    rw [← Real.exp_add]
    congr 1
    ring
  unfold a33LowerSecondCore
  rw [hexp]
  ring

/-- Calculus binding: the named first-derivative core is the derivative of h. -/
theorem a33LowerCore_hasDerivAt (z : ℝ) :
    HasDerivAt a33LowerCore (a33LowerDerivCore z) z := by
  unfold a33LowerCore a33LowerDerivCore
  have hlin1 : HasDerivAt (fun x : ℝ => x / 2) (1/2) z := by
    simpa using (hasDerivAt_id z).div_const 2
  have hlin2 : HasDerivAt (fun x : ℝ => -3*x / 2) (-3/2) z := by
    convert ((hasDerivAt_id z).const_mul (-3)).div_const 2 using 1 <;> ring
  convert
    (((hasDerivAt_id z).const_mul 2).sub hlin1.exp).add hlin2.exp
    using 1 <;> ring

/-- Calculus binding: the named second-derivative core is the derivative of h'. -/
theorem a33LowerDerivCore_hasDerivAt (z : ℝ) :
    HasDerivAt a33LowerDerivCore (a33LowerSecondCore z) z := by
  unfold a33LowerDerivCore a33LowerSecondCore
  have hlin1 : HasDerivAt (fun x : ℝ => x / 2) (1/2) z := by
    simpa using (hasDerivAt_id z).div_const 2
  have hlin2 : HasDerivAt (fun x : ℝ => -3*x / 2) (-3/2) z := by
    convert ((hasDerivAt_id z).const_mul (-3)).div_const 2 using 1 <;> ring
  have hc : HasDerivAt (fun _ : ℝ => (2 : ℝ)) 0 z := hasDerivAt_const z 2
  convert
    ((hc.sub ((hlin1.exp).const_mul (1/2))).sub
      ((hlin2.exp).const_mul (3/2)))
    using 1 <;> ring

/-- On the left interval, the second-derivative core is nonnegative. -/
theorem a33LowerSecondCore_nonneg_of_le_log_three
    {z : ℝ} (hz0 : 0 ≤ z) (hz3 : z ≤ Real.log 3) :
    0 ≤ a33LowerSecondCore z := by
  rw [a33LowerSecondCore_factorization]
  have hlog : Real.exp (Real.log (3 : ℝ)) = 3 := by
    rw [Real.exp_log]
    norm_num
  have h2log : Real.exp (2 * Real.log (3 : ℝ)) = 9 := by
    rw [show 2 * Real.log (3 : ℝ) = Real.log 3 + Real.log 3 by ring,
      Real.exp_add, hlog]
    norm_num
  have hz2 : 2*z ≤ 2 * Real.log 3 := by linarith
  have hexp : Real.exp (2*z) ≤ 9 := by
    have hmono := Real.exp_le_exp.mpr hz2
    simpa [h2log] using hmono
  have hfactor : 0 ≤ 9 - Real.exp (2*z) := by linarith
  exact mul_nonneg
    (mul_nonneg (by norm_num) (le_of_lt (Real.exp_pos (-3*z/2))))
    hfactor

/-- On the right interval, the second-derivative core is nonpositive. -/
theorem a33LowerSecondCore_nonpos_of_log_three_le
    {z : ℝ} (hz3 : Real.log 3 ≤ z) :
    a33LowerSecondCore z ≤ 0 := by
  rw [a33LowerSecondCore_factorization]
  have hlog : Real.exp (Real.log (3 : ℝ)) = 3 := by
    rw [Real.exp_log]
    norm_num
  have h2log : Real.exp (2 * Real.log (3 : ℝ)) = 9 := by
    rw [show 2 * Real.log (3 : ℝ) = Real.log 3 + Real.log 3 by ring,
      Real.exp_add, hlog]
    norm_num
  have hz2 : 2 * Real.log 3 ≤ 2*z := by linarith
  have hexp : 9 ≤ Real.exp (2*z) := by
    have hmono := Real.exp_le_exp.mpr hz2
    simpa [h2log] using hmono
  have hfactor : 9 - Real.exp (2*z) ≤ 0 := by linarith
  exact mul_nonpos_of_nonneg_of_nonpos
    (mul_nonneg (by norm_num) (le_of_lt (Real.exp_pos (-3*z/2))))
    hfactor

/-- The first-derivative core is monotone on [0, log 3]. -/
theorem a33LowerDerivCore_monotoneOn_left :
    MonotoneOn a33LowerDerivCore (Set.Icc 0 (Real.log 3)) := by
  apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc _ _)
  · exact (continuous_iff_continuousAt.2
      (fun x => (a33LowerDerivCore_hasDerivAt x).continuousAt)).continuousOn
  · intro x hx
    exact (a33LowerDerivCore_hasDerivAt x).hasDerivWithinAt
  · intro x hx
    have hx' : x ∈ Set.Icc (0 : ℝ) (Real.log 3) := interior_subset hx
    exact a33LowerSecondCore_nonneg_of_le_log_three hx'.1 hx'.2

/-- The first-derivative core is antitone on [log 3, log 7]. -/
theorem a33LowerDerivCore_antitoneOn_right :
    AntitoneOn a33LowerDerivCore (Set.Icc (Real.log 3) (Real.log 7)) := by
  apply antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc _ _)
  · exact (continuous_iff_continuousAt.2
      (fun x => (a33LowerDerivCore_hasDerivAt x).continuousAt)).continuousOn
  · intro x hx
    exact (a33LowerDerivCore_hasDerivAt x).hasDerivWithinAt
  · intro x hx
    have hx' : x ∈ Set.Icc (Real.log 3) (Real.log 7) := interior_subset hx
    exact a33LowerSecondCore_nonpos_of_log_three_le hx'.1

/-- The right-end derivative value is strictly positive.
This avoids introducing square-root infrastructure: exp(log 7 / 2)^2=7<9,
and exp(-3 log 7 / 2)<exp(-log 7)=1/7. -/
theorem a33LowerDerivCore_log_seven_pos :
    0 < a33LowerDerivCore (Real.log 7) := by
  have hlog7 : 0 < Real.log (7 : ℝ) := Real.log_pos (by norm_num)
  have hexp7 : Real.exp (Real.log (7 : ℝ)) = 7 := by
    rw [Real.exp_log]
    norm_num
  have hhalf_sq :
      Real.exp (Real.log 7 / 2) * Real.exp (Real.log 7 / 2) = 7 := by
    rw [← Real.exp_add]
    have hsum : Real.log 7 / 2 + Real.log 7 / 2 = Real.log 7 := by ring
    rw [hsum, hexp7]
  have hhalf_pos : 0 < Real.exp (Real.log 7 / 2) := Real.exp_pos _
  have hhalf_lt_three : Real.exp (Real.log 7 / 2) < 3 := by
    nlinarith
  have harg : -3 * Real.log 7 / 2 < - Real.log 7 := by
    nlinarith
  have hneg_lt :
      Real.exp (-3 * Real.log 7 / 2) < 1 / 7 := by
    have h := Real.exp_lt_exp.mpr harg
    have hneglog : Real.exp (- Real.log (7 : ℝ)) = 1 / 7 := by
      rw [Real.exp_neg, hexp7]
      norm_num
    simpa [hneglog] using h
  unfold a33LowerDerivCore
  nlinarith

/-- The first-derivative core is nonnegative throughout [0, log 7]. -/
theorem a33LowerDerivCore_nonneg_y7
    {z : ℝ} (hz0 : 0 ≤ z) (hz7 : z ≤ Real.log 7) :
    0 ≤ a33LowerDerivCore z := by
  have hlog3pos : 0 < Real.log (3 : ℝ) := Real.log_pos (by norm_num)
  have hlog3le7 : Real.log (3 : ℝ) ≤ Real.log 7 :=
    Real.log_le_log (by norm_num) (by norm_num)
  by_cases hz3 : z ≤ Real.log 3
  · have h0mem : (0 : ℝ) ∈ Set.Icc 0 (Real.log 3) := by
      exact ⟨le_rfl, le_of_lt hlog3pos⟩
    have hzmem : z ∈ Set.Icc 0 (Real.log 3) := ⟨hz0, hz3⟩
    have hmono := a33LowerDerivCore_monotoneOn_left h0mem hzmem hz0
    simpa using hmono
  · have hz3' : Real.log 3 ≤ z := le_of_not_ge hz3
    have hzmem : z ∈ Set.Icc (Real.log 3) (Real.log 7) := ⟨hz3', hz7⟩
    have h7mem : Real.log (7 : ℝ) ∈ Set.Icc (Real.log 3) (Real.log 7) :=
      ⟨hlog3le7, le_rfl⟩
    have hanti :=
      a33LowerDerivCore_antitoneOn_right hzmem h7mem hz7
    exact le_trans (le_of_lt a33LowerDerivCore_log_seven_pos) hanti

/-- The lower core h is monotone on the Y=7 interval. -/
theorem a33LowerCore_monotoneOn_y7 :
    MonotoneOn a33LowerCore (Set.Icc 0 (Real.log 7)) := by
  apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc _ _)
  · exact (continuous_iff_continuousAt.2
      (fun x => (a33LowerCore_hasDerivAt x).continuousAt)).continuousOn
  · intro x hx
    exact (a33LowerCore_hasDerivAt x).hasDerivWithinAt
  · intro x hx
    have hx' : x ∈ Set.Icc (0 : ℝ) (Real.log 7) := interior_subset hx
    exact a33LowerDerivCore_nonneg_y7 hx'.1 hx'.2

/-- The A33 lower analytic core is nonnegative throughout the Y=7 interval. -/
theorem a33LowerCore_nonneg_y7
    {z : ℝ} (hz0 : 0 ≤ z) (hz7 : z ≤ Real.log 7) :
    0 ≤ a33LowerCore z := by
  have hlog7pos : 0 < Real.log (7 : ℝ) := Real.log_pos (by norm_num)
  have h0mem : (0 : ℝ) ∈ Set.Icc 0 (Real.log 7) :=
    ⟨le_rfl, le_of_lt hlog7pos⟩
  have hzmem : z ∈ Set.Icc 0 (Real.log 7) := ⟨hz0, hz7⟩
  have hmono := a33LowerCore_monotoneOn_y7 h0mem hzmem hz0
  simpa using hmono

/-- Clearing the positive denominators reduces the source lower bound to
the exact inequality already factored through a33LowerCore. -/
theorem rho_formula_nonneg_of_cleared
    {z : ℝ} (hz : 0 < z)
    (hclear : Real.exp (2*z) - 1 ≤ 2*z*Real.exp (3*z/2)) :
    0 ≤ Real.exp (3*z/2) / (Real.exp (2*z)-1) - 1/(2*z) := by
  have hden : 0 < Real.exp (2*z) - 1 := exp_two_mul_sub_one_pos hz
  have h2z : 0 < 2*z := by positivity
  rw [sub_nonneg]
  apply (div_le_div_iff₀ h2z hden).2
  nlinarith

/-- Y=7 interval target for nonnegativity, transported from the now explicit
lower-core sign proof. -/
theorem rho_nonneg_y7_target (z : ℝ) (hz0 : 0 ≤ z) (hz7 : z ≤ Real.log 7) :
    0 ≤ rho z := by
  apply rho_nonneg_y7_of_pos_proof ?_ z hz0 hz7
  intro x hx hx7
  apply rho_formula_nonneg_of_cleared hx
  have hh : 0 ≤ a33LowerCore x :=
    a33LowerCore_nonneg_y7 (le_of_lt hx) hx7
  have hdiff :
      0 ≤ 2*x*Real.exp (3*x/2) - (Real.exp (2*x)-1) := by
    rw [cleared_lower_difference_factorization]
    exact mul_nonneg (le_of_lt (Real.exp_pos (3*x/2))) hh
  linarith


end

end DAN42
