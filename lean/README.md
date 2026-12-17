# Lean 4 companion: three published preprints

Released 2026-12-18 (JST). Author: Akihisa Ono (YutoriKomeiji). AI-assisted mathematical exploration, implementation, checking and documentation: Luminalia 9 Sisters using ChatGPT. The human author is responsible for the release and claims.

This is a partial formalization companion, not a fully formalized paper, an independent peer review, or a proof of RH/GRH.

## Build and inspect

Install Elan and Git. From this directory:

```sh
lake update
lake exe cache get
lake build
lake env lean DAN42/WeightedANOVA.lean
lake env lean DAN42/GammaOperatorSupport.lean
lake env lean DAN42/Y7O2GapBudget.lean
```

Lean 4.15.0 and Mathlib commit `9837ca9d65d9de6fad1ef4381750ca688774e608` are pinned. The Lake manifest is resolved by Lake; the public aggregate import file is new. The listed commands are reproduction instructions, not a claim that a fresh public build has already run. For source integrity run `sha256sum -c SHA256SUMS` from this directory. See [provenance](PROVENANCE.json).

## Evidence and theorem correspondence

| Paper | Exact checked modules and scope | Remaining obligations |
| --- | --- | --- |
| [A16/A17 v0.11](../releases/a16-a17-weighted-variance/) | [WeightedANOVA](DAN42/WeightedANOVA.lean): finite weighted-energy algebra, minimized subset inequality for positive total weights, exact finite harmonic coefficient sum (Section 2), normalized moment identity and conditional fixed-bin limit, head/tail epsilon transport and rational intercept budget (Section 3). Eight additional theorem scripts typechecked on 2026-12-18 after a reserved-identifier repair; six new named axiom lists contain only propext, Classical.choice, Quot.sound. | Euler–Mascheroni limit, actual PNT/Stieltjes moment estimates for prime bins, concrete uniform tail, effective Chebyshev bound and prime-power transfer. |
| [A33 v1](../releases/a33-odd-kernel-bound/) | [GammaRho](DAN42/GammaRho.lean), [GammaSectorSupport](DAN42/GammaSectorSupport.lean), [GammaOperatorSupport](DAN42/GammaOperatorSupport.lean): pointwise rho bounds, scalar kernel subtraction/reflection/affine support, monotone-fold cell upper and gap (Theorem 1, conditional scalar implications). Aggregate compiled 2026-12-10; gap axiom audit lists only the three standard axioms above. | Concrete primitive/cell hypotheses, exact rational enclosure linkage, L² odd-sector transport and final operator bound below 0.070, full Legendre support formalization. |
| [A24 v0.4g](../releases/a24-finite-inertia/) | [Y7O2GapBudget](DAN42/Y7O2GapBudget.lean): scalar strict shift transport, conditional restored scalar bounds and midpoint budget identities. Aggregate compiled 2026-12-11; each of the three named new lemmas lists only the three standard axioms above. | Weyl/actual matrix binding, full finite inertia implication, operator bridge; frozen interval row-radius replay is now distributed separately in [A24 frozen certificate and Lean replay](a24/). |

Historical exact-source build receipts are summarized in the provenance file. They refer to the prior internal checked source, not externally accessible job logs or a new public CI run. Full mathematical proofs require the stated hypotheses and remaining obligations. No `sorry` or `admit` placeholders were identified in the exported theorem code.

## Licenses

Original Lean sources and build code: [MIT](LICENSE). This documentation and provenance metadata: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), to the extent rights are held by the author. Mathlib and third-party software retain their own licenses; no third-party dependency is vendored here.

## A24 frozen interval replay — supplementary release

The [A24 frozen certificate and Lean row replay](a24/) provides the exact original interval data, standalone deterministic Lean generator, two Python checkers, commands and evidence boundaries. No new public Lean compilation is claimed.

## A16/A17 additional paper-facing lemmas — 2026-12-18 JST

The updated [WeightedANOVA.lean](DAN42/WeightedANOVA.lean) adds eight checked theorem declarations. In particular `a16_coefficient_partial_sum` establishes the exact finite coefficient sum in Section 2, and `a16_fixed_bin_limit` transports convergence of three normalized moments assuming their limits and a nonzero limiting denominator. It does **not** establish the prime-specific moment limits by itself. `a16_intercept_budget` checks four rational comparisons in Section 3, not the analytic bounds used to reach them. All earlier theorems are retained. The first build failed on a reserved identifier (`partial`); the corrected build and six named axiom prints succeeded in the pinned internal environment. See [provenance](PROVENANCE.json). No fresh public CI run or entire paper formalization is claimed.
