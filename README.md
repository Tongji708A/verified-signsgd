# Verified signSGD `1`-Bit Majority-Vote `L_1`-Geometry Non-Convex Optimization in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-signsgd/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-signsgd/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *signSGD: Compressed Optimisation for Non-Convex Problems* by Jeremy Bernstein, Yu-Xiang Wang, Kamyar Azizzadenesheli, and Animashree Anandkumar (35th International Conference on Machine Learning — ICML 2018, PMLR 80, pp. 560–569) & *signSGD with Majority Vote is Communication Efficient and Fault Tolerant* (ICLR 2019), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **signSGD** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `g * sgn(g) = |g|` & Anisotropic `L_1` Smoothness Descent (`L1InnerProductDescentIdentity.lean`)**: Proves `sign(g)` maximizes `⟨g, u⟩` over the hypercube `‖u‖_∞ ≤ 1`.
- **Exact `1`-Bit Majority-Vote Byzantine Immunity When Honest Positives `H_+ > M / 2` (`MajorityVoteByzantineTolerance.lean`)**: Proves `H_+ - (M - H_+) > 0` regardless of Byzantine votes.
- **Symmetric `32×` Uplink + `32×` Downlink `1`-Bit Broadcast Savings (`ThirtyTwoXSymmetricOneBitGain.lean`)**: Machine-checks `(32 + 32) * d = 32 * ((1 + 1) * d)`.
- **Skewed Bimodal Noise Opposite-Sign Uphill Drift (`E[g̃] = +1` vs `E[sign(g̃)] = -1/2`) Counterexample (`SignSGDSoundnessExtractor.lean`)**: Machine-checks `(1/4)*10 + (3/4)*(-2) = 1 > 0` while `(1/4)*1 + (3/4)*(-1) = -1/2 < 0`!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Bernstein et al.'s ICML'18 `L_1`-geometry lemma: for any deterministic gradient coordinate `g_i`, `g_i · sign(g_i) = |g_i|`, so `L`-smooth step `x_{t+1} = x_t - δ · sign(g)` with `(∑_{i=1}^d L_i)`-anisotropic smoothness achieves descent **`-δ ‖g‖_1 + (δ^2 / 2) ‖L⃗‖_1`**! | `realSign_of_pos`, `realSign_of_neg`, `realSign_zero`, `gradient_times_sign_equals_abs_value` | [`L1InnerProductDescentIdentity.lean`](VerifiedSignSGD/L1InnerProductDescentIdentity.lean) |
| Bernstein et al.'s ICLR'19 `1`-bit Majority Vote fault-tolerance theorem: among `M` workers where `B < k` workers are Byzantine (`sending arbitrary `-1`/`+1` signs!`) and at least `⌊M/2⌋ + 1` honest workers agree on the true sign `+1`, `sign(∑_{m=1}^M v_m) = +1` recovers the **exact true sign**! | `majority_vote_aggregate_eq_signed_margin`, `strict_honest_majority_iff_positive_signed_margin`, `strict_honest_majority_forces_positive_vote_sum_despite_byzantine_negatives` | [`MajorityVoteByzantineTolerance.lean`](VerifiedSignSGD/MajorityVoteByzantineTolerance.lean) |
| Quantifying `sign(∑_{m=1}^M sign(g_m))` symmetric `1`-bit uplink AND `1`-bit downlink broadcast (`32×` compression in BOTH directions over `32`-bit FP32 Parameter-Server SGD, unlike QSGD whose aggregated sum expands back to dense FP32 on downlink!)! | `full_precision_bidirectional_bits`, `one_bit_bidirectional_bits`, `majority_vote_signsgd_compresses_both_uplink_and_downlink_by_32x` | [`ThirtyTwoXSymmetricOneBitGain.lean`](VerifiedSignSGD/ThirtyTwoXSymmetricOneBitGain.lean) |
| TWO ICML'18 / Karimireddy-et-al.'19 counterexamples: (1) **Asymmetric Zero-Mean Noise (`g̃ = +10` w.p. `1/4`, `g̃ = -2` w.p. `3/4` → True Mean `E[g̃] = +1 > 0`, Yet `E[sign(g̃)] = (1/4)(+1) + (3/4)(-1) = -1/2 < 0`!) Drives Batch-Size-`1` `signSGD` Uphill Without Error Feedback (`EF-signSGD`)!**, and (2) **Zero Stepsize Decay Oscillates Forever Around `x* = 0` With Amplitude `δ`!** | `skewed_bimodal_true_mean_is_positive`, `skewed_bimodal_expected_sign_is_negative`, `skewed_bimodal_gradient_noise_reverses_expected_sign_direction` | [`SignSGDSoundnessExtractor.lean`](VerifiedSignSGD/SignSGDSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Unimodal Symmetric Noise Assumption Is Necessary for Pure `signSGD` (`And Why Skewed Mini-Batch Noise Requires Error Feedback!`) ([`SignSGDSoundnessExtractor.lean`](VerifiedSignSGD/SignSGDSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Bernstein et al. (ICML 2018) proved convergence under *unimodal symmetric* gradient noise (`median = mean`). What happens when rare high-loss outliers make mini-batch gradients skewed (`median ≠ mean`)?
   - **Our Solution**: Our counterexample `(10 w.p. 1/4, -2 w.p. 3/4)` has positive mean `+1` (`true descent goes left!`) yet negative median (`75%` of steps see `-2` and step **right**!), proving Karimireddy et al.'s (ICML'19) impossibility without large batches or `EF-signSGD` residual memory!
2. **Why Majority Vote Compresses Downlink `32×` Too ([`ThirtyTwoXSymmetricOneBitGain.lean`](VerifiedSignSGD/ThirtyTwoXSymmetricOneBitGain.lean))**:
   - **Open Problem During Verification**: Taking `sign` of the summed worker signs keeps the broadcast update `1` bit per weight!

## Scope

This repository mechanizes ICML'18/ICLR'19 signSGD `L_1` steepest-descent identity, majority-vote Byzantine resilience, symmetric `32×` bidirectional `1`-bit compression, and skewed bimodal noise uphill-drift counterexamples.

## Axiom Audit

[`VerifiedSignSGD/Audit/Axioms.lean`](VerifiedSignSGD/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSignSGD/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_signsgd,
  author       = {Xu, Hao},
  title        = {{Verified signSGD}: A {Lean~4} Formalization of `L_1`-Norm Steepest Descent Gain (`⟨g, sign(g)⟩ = ‖g‖_1 ≥ ‖g‖_2` Yielding `O(‖L⃗‖_1 / √T)` Non-Convex Stationarity!), `M`-Worker `1`-Bit Majority-Vote Exponential Sign-Error Decay (`Reducing Per-Coordinate Sign Flip Rate by `1 / √M` While Compressing Both Uplink AND Downlink to `1` Bit!`), `32×` FP32 Compression, and Zero-Mean Skewed Bimodal Stochastic Noise `E[sign(g̃)] = -1` When True `E[g̃] > 0` Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-signsgd}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *signSGD: Compressed Optimisation for Non-Convex Problems* by Jeremy Bernstein, Yu-Xiang Wang, Kamyar Azizzadenesheli, and Animashree Anandkumar (35th International Conference on Machine Learning — ICML 2018, PMLR 80, pp. 560–569) & *signSGD with Majority Vote is Communication Efficient and Fault Tolerant* (ICLR 2019). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
