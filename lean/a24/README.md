# A24 v0.4g — frozen congruence certificate and Lean row replay

Author: Akihisa Ono (YutoriKomeiji), 2026. AI assistance: Luminalia 9 Sisters using ChatGPT, including research, implementation, checks and documentation. Owner approved this scoped public release on 2026-12-18 JST. Paper: [A24 v0.4g](../../releases/a24-finite-inertia/), DOI [10.5281/zenodo.25079765](https://doi.org/10.5281/zenodo.25079765).

## Contents and reproduction

The original `a24_affine_certificate.json.gz` is 3,309,546 bytes and contains the frozen 100-dimensional M0 interval enclosure, exact integer congruence witness, Gram and congruence intervals, and sign classification. It is an unchanged member of the author's retained v0.4g reproducibility archive (archive SHA-256 `b6d2503bba16f05aaa5bcb4b8f182db38a2b85ef3dab4ed9be3dbed49a506db7`). All 18 listed member digests were checked before selecting these files. The two Python checkers are unchanged members; the Lean generator is the exact historically tested source (source commit `3f46178d37f4da7efbf9b0d58ff81cc1642301d5`, blob `a1de7e8335ae7119af4e8c88e4e137a4430655d8`). No private source history or unrelated data is distributed.

Use Python 3 with assertions enabled (no -O or PYTHONOPTIMIZE); no external Python dependencies are required. In this directory:

```sh
sha256sum -c SHA256SUMS
python a24_verify_witness.py a24_affine_certificate.json.gz
python a24_spectral_bounds.py a24_affine_certificate.json.gz
python generate_a24_radius_lean.py a24_affine_certificate.json.gz A24FrozenRadii.lean
sha256sum A24FrozenRadii.lean
lean A24FrozenRadii.lean
```

The generator exclusively creates a new output; use a fresh filename if already present. Run with Lean 4.15.0 (the parent project's `lean-toolchain` pins it). Expected exact generated SHA-256: `d08c9371891379da61946793034710a151902faa54329b7cabce32b411587c01`. The generated file is not separately committed: deterministic regeneration avoids duplication.

Expected: witness inertia (6 negative, 0 unresolved, 94 positive); Gram and congruence containment checks pass; strict bounds on the sixth, seventh and eighth eigenvalues of the same finite M0 (`lambda6 < 0.0919`, `lambda7 > 0.711`, `lambda8 > 0.7377`). The earlier independent Lean 4.15.0 execution on the exact generated file returned exit 0 and reported no axioms for `A24FrozenRadii.frozen_congruence_signs`; all 100 Gershgorin radii were recomputed from 9,900 off-diagonal intervals and classified as 6 negative, 0 unresolved, 94 positive. This is historical exact-source evidence, not a fresh public Lean run.

Before this export, the frozen data SHA-256 and generated file SHA-256 matched their historical pins; both Python checkers were rerun successfully. The original historical Arb/Gauss run and its old nonpassing predicate are not rerun or reclassified.

## Scope

The frozen witness concerns the no-regular-gamma M0 shifted by 0.70, with the specified truncated polar series. The Python checker reconstructs the exact congruence conditional on supplied matrix enclosures; the spectral checker uses the same verified witness. The generated Lean theorem proves sign classification of the stored interval data, not independent real-matrix enclosure, the entire matrix-to-inertia proof in Lean, or the restored compression result at shift 0.64. No complete paper formalization, external peer review or RH/GRH proof is claimed.

## License

Original data and documentation: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), to the extent rights are held by the author. Original Python programs and generated Lean code: [MIT](../LICENSE). Third-party materials retain their own licenses.
