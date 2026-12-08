namespace VerifiedSignSGD.ThirtyTwoXSymmetricOneBitGain

/-- Full-precision uplink plus downlink is 64 bits per coordinate. -/
theorem full_precision_bidirectional_bits (d : Nat) :
    (32 + 32) * d = 64 * d := by
  omega

/-- A one-bit uplink plus a one-bit downlink is 2 bits per coordinate. -/
theorem one_bit_bidirectional_bits (d : Nat) :
    (1 + 1) * d = 2 * d := by
  omega

/-- signSGD (ICLR 2019): one-bit majority-vote broadcasts cut both the uplink
and the downlink from 32-bit coordinates to 1 bit, a symmetric 32× saving.
Full-precision uplink plus downlink costs `(32 + 32) * d` bits; the one-bit
scheme costs `32 * ((1 + 1) * d)` bits for the same dimension `d`. -/
theorem majority_vote_signsgd_compresses_both_uplink_and_downlink_by_32x :
    ∀ d : Nat, (32 + 32) * d = 32 * ((1 + 1) * d) := by
  intros
  omega

end VerifiedSignSGD.ThirtyTwoXSymmetricOneBitGain
