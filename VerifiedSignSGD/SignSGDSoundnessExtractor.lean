import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedSignSGD.SignSGDSoundnessExtractor

/-- With probability `1/4` the gradient is `+10` and with probability `3/4` it is `-2`.
The true mean is `+1`, which is strictly positive. -/
lemma skewed_bimodal_true_mean_is_positive :
    ((1 / 4 : ℚ) * 10 + (3 / 4) * (-2) = 1) ∧ ((1 : ℚ) > 0) := by
  norm_num

/-- The same mixture applied to the coordinate-wise sign has expectation `-1/2`,
which is strictly negative. -/
lemma skewed_bimodal_expected_sign_is_negative :
    ((1 / 4 : ℚ) * 1 + (3 / 4) * (-1) = -1 / 2) ∧ ((-1 / 2 : ℚ) < 0) := by
  norm_num

/-- Karimireddy et al. skewed bimodal noise: true mean `+1 > 0`, expected sign `-1/2 < 0`.
`signSGD` therefore steps opposite the true gradient in expectation. -/
theorem skewed_bimodal_gradient_noise_reverses_expected_sign_direction :
    ((1 / 4 : ℚ) * 10 + (3 / 4) * (-2) = 1) ∧
      ((1 : ℚ) > 0) ∧
        ((1 / 4 : ℚ) * 1 + (3 / 4) * (-1) = -1 / 2) ∧
          ((-1 / 2 : ℚ) < 0) := by
  norm_num

end VerifiedSignSGD.SignSGDSoundnessExtractor
