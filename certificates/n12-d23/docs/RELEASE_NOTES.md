# Suggested GitHub release text

Title: Exact n=12, d=23 three-point certificate: B=1354.92, integer bound 1354

Tag suggestion: `n12-d23-B1354p92-v1`

This release contains the complete rational, original-coordinate certificate for
the three-point kissing-number upper bound B=33873/25=1354.92 in dimension 12.
It implies the integer upper bound 1354.

The source release includes the original exact polynomial construction,
an independent-from-solver verifier, a pinned Julia/Nemo environment, data
format documentation and verification receipts. The `.txt.gz` asset contains
the exact rational witness; its decompressed SHA256 is
`8258a231df514f8f6949c068b676aedb1952e593ac251d3e5a7862bc4e3570a5`.

Verification checks the full QQ polynomial identities and rigorous positivity
of all 88 matrices. No GPU, numerical SDP export, whitening transform or
candidate repair is used in verification. Follow README.md in the accompanying
source directory. Download the compressed witness asset and check artifact.json
before unpacking. A numerical solver log alone is not the certificate.

This certifies a feasible bound and does not assert SDP optimality or priority
over other work. See the source README for the underlying three-point and
exact-rounding references.
