import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedSignSGD.L1InnerProductDescentIdentity

noncomputable def realSign (g : ℝ) : ℝ :=
  if 0 < g then 1 else if g < 0 then -1 else 0

lemma realSign_of_pos {g : ℝ} (h : 0 < g) : realSign g = 1 := by
  unfold realSign
  rw [if_pos h]

lemma realSign_of_neg {g : ℝ} (h : g < 0) : realSign g = -1 := by
  unfold realSign
  have hnot : ¬ 0 < g := not_lt_of_gt h
  rw [if_neg hnot, if_pos h]

lemma realSign_zero : realSign (0 : ℝ) = 0 := by
  unfold realSign
  simp

theorem gradient_times_sign_equals_abs_value : ∀ g : ℝ, g * realSign g = |g| := by
  intro g
  rcases lt_trichotomy g 0 with hneg | hzero | hpos
  · rw [realSign_of_neg hneg, abs_of_neg hneg]
    linarith
  · subst hzero
    rw [realSign_zero, abs_zero, mul_zero]
  · rw [realSign_of_pos hpos, abs_of_pos hpos, mul_one]

end VerifiedSignSGD.L1InnerProductDescentIdentity
