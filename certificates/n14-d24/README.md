# Exact rational certificate: the kissing number in dimension 14 is at most 3173

This package provides an exact feasible witness for the three-point kissing-number
bound with dimension **n = 14**, **d = 24**, and maximum inner product **1/2**.
Its rational objective is **B = 31739/10 = 3173.90**. Hence the kissing number,
which is an integer, is at most **3173**.

The witness satisfies both complete polynomial identities over the rationals.
All **91** rational matrices are positive definite, as established by rigorous
outward-rounded Arb Cholesky. Verification does not use a numerical feasibility
tolerance, an SDP solver, a GPU, sampling points, or whitening matrices.

This is a feasible certificate, not a claim that 3173.90 is the SDP optimum.
No claim of priority relative to other publications is made here.

## Verify

With Julia 1.12 installed, run the following commands from this directory
(`certificates/n14-d24/` in the Git repository). Install the pinned dependency
Nemo 0.51.1:

```sh
julia --startup-file=no --project=. -e 'using Pkg; Pkg.instantiate()'
```

Download the [compressed witness](https://github.com/jyyskywalker/Kissing_Number_Numeric_Upper_Bound/releases/download/n14-d24-B3173p90-v1/n14-d24-B3173p90-certificate.txt.gz)
from the [N14 release](https://github.com/jyyskywalker/Kissing_Number_Numeric_Upper_Bound/releases/tag/n14-d24-B3173p90-v1).
Its expected size and SHA-256 are recorded in [artifact.json](artifact.json).
Prepare the witness, run the controls, and verify the full certificate:

```sh
python3 prepare_witness.py /path/to/n14-d24-B3173p90-certificate.txt.gz
python3 test_transport.py
OPENBLAS_NUM_THREADS=1 FLINT_NUM_THREADS=1 \
  julia --startup-file=no --threads=4 --project=. test_model.jl
OPENBLAS_NUM_THREADS=1 FLINT_NUM_THREADS=1 \
  julia --startup-file=no --threads=4 --project=. verify.jl
```

Use an absolute archive path or a path relative to the working directory. In the
local handoff bundle the asset is at `../release-assets/`.
The Python step checks file integrity and decompresses; it does not prove the bound.
The Julia step checks the full certificate. Success requires **exit status 0**,
`FULL_EXACT_IDENTITIES_ZERO`, all `RIGOROUS_PD_BLOCK 1/91` through `91/91`, and
the final `EXACT_N14_CERTIFICATE_VERIFIED` marker. A fresh receipt is written to
`artifacts/verification.toml` only after all checks pass. A historical receipt or
log is not a substitute for rerunning the verifier.

Allow 16 GiB RAM and 4 GiB free disk for a comfortable verification environment.
The lossless asset is 569,997,920 bytes; the uncompressed witness is
1,882,442,260 bytes. Historical successful original-coordinate verification is
included under `validation/`; the release entry point uses the identical verifier
core, adds pinned hash/shape checks, and writes a fresh receipt after success.
Assembly controls and their exact scope are recorded in `validation/ASSEMBLY.json`.

The [verification log](validation/github-release/verify.log) and
[receipt](validation/github-release/verification.toml) record the independent
Windows verification for this GitHub release.

## Original problem construction

The complete unwhitened rational polynomial formulation, recurrences, basis order,
SOS weights and matrix dimensions are specified in [docs/PROBLEM.md](docs/PROBLEM.md)
and [docs/FORMAT.md](docs/FORMAT.md). `src/portable_exact_core.jl` constructs those
polynomials directly over QQ. To print the model layout without loading a witness:

```sh
julia --startup-file=no --project=. describe_problem.jl
```

The model is reconstructed from the mathematical three-point formulation of
Leijenhorst and de Laat. This is not a claim of byte-for-byte identity to a
particular official exported SDP matrix file. The final checker does not read
the sampled numerical SDP at all. It reads original-coordinate rational matrices
and verifies full coefficient identities; it performs no repair or congruence.

`portable_exact_core.jl` retains the historical candidate-repair helpers to keep
its bytes identical to the previously verified core. The release entry point
`verify.jl` explicitly calls `identities(...; repair=false)` and never calls those
helpers. The exact witness is never modified.

## Files and preservation

* `artifact.json`: exact claim, data sizes and pinned hashes.
* `verify.jl`, `src/portable_exact_core.jl`: complete mathematical verifier.
* `describe_problem.jl`, `docs/`: original problem construction and witness format.
* `validation/`: historical successful checks and release-assembly checks.
* `Project.toml`, `Manifest.toml`: verification environment.
* Release asset: the complete rational witness, losslessly gzip-compressed.

The numerical X/Y snapshots and preprocessing transforms have also been archived
privately. They are not needed to check this proof and are not included in the
public release. The rigorous witness consists of the original-coordinate
`F_k`, `a_k` and SOS Gram matrices. It is not the raw numerical `X_VAR`, nor
merely an inverse congruence of that matrix. See [docs/PROVENANCE.md](docs/PROVENANCE.md).

## References

The three-point formulation is from Nando Leijenhorst and David de Laat,
*Solving clustered low-rank semidefinite programs arising from polynomial
optimization*, Mathematical Programming Computation 16 (2024), 503–534,
[doi:10.1007/s12532-024-00264-w](https://doi.org/10.1007/s12532-024-00264-w), §6.1.
The underlying three-point SDP bound is due to Christine Bachoc and Frank
Vallentin, *New upper bounds for kissing numbers from semidefinite programming*,
[arXiv:math/0608426](https://arxiv.org/abs/math/0608426).

For exact rounding, see Henry Cohn, David de Laat and Nando Leijenhorst,
*Optimality of spherical codes via exact semidefinite programming bounds*,
[arXiv:2403.16874](https://arxiv.org/abs/2403.16874), and Maria Dostert, David de Laat
and Philippe Moustrou, *Exact semidefinite programming bounds for packing problems*,
[arXiv:2001.00256](https://arxiv.org/abs/2001.00256).
For rigorous ball arithmetic, see Fredrik Johansson, *Arb: efficient arbitrary-precision
midpoint-radius interval arithmetic*, IEEE Transactions on Computers 66 (2017), 1281–1292,
[doi:10.1109/TC.2017.2690633](https://doi.org/10.1109/TC.2017.2690633).

This artifact uses its own recorded exact projection workflow, informed by those
methods; it does not claim the released witness was produced by an unmodified
call to the upstream `exact_solution` routine. All mathematical checks can be
rerun independently of how the candidate was found.
