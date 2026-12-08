namespace VerifiedSignSGD.MajorityVoteByzantineTolerance

/-- Aggregate of honest +1 votes and the remaining -1 votes equals 2 * H_pos - M. -/
theorem majority_vote_aggregate_eq_signed_margin (M H_pos : Int) :
    H_pos * 1 + (M - H_pos) * (-1) = 2 * H_pos - M := by
  omega

/-- A strict honest majority is exactly a positive signed margin. -/
theorem strict_honest_majority_iff_positive_signed_margin (M H_pos : Int) :
    2 * H_pos > M ↔ 2 * H_pos - M > 0 := by
  omega

/-- signSGD (ICLR 2019): a strict honest majority of +1 votes still yields a
positive aggregate when every remaining worker casts -1. -/
theorem strict_honest_majority_forces_positive_vote_sum_despite_byzantine_negatives
    (M H_pos : Int) (h : 2 * H_pos > M) :
    H_pos * 1 + (M - H_pos) * (-1) > 0 := by
  omega

end VerifiedSignSGD.MajorityVoteByzantineTolerance
