# Certificate identity and verification scope

Original-coordinate three-point model n=17, d=25, maximum inner product 1/2.
Exact feasible target B=219099/20=10954.95 implies the integer upper bound 10954.
No claim of SDP optimality or priority over other publications is made.

Witness SHA256: `5bdf4fdb972145f1ccf27bf4271f7e9e383c90d60aff0e2109cd1d0ca629f2b8`.
Verifier core SHA256: `2e5d7f1bd21f4799d7fb91e2fcb7f85f86540e04005e7011367d2a388210c78c`.
The independent server entry point read the final rational witness with repair=false,
verified both full polynomial identities over QQ, certified all 94 matrices
rigorously positive definite, and exited 0. Its complete unmodified log is in
validation/. This is a historical verification run; assembly checks recorded
separately are not another full proof run. Recipients can run verify.jl themselves.

Verification needs no SDP solver, samples, GPU, numerical variables or whitening
transforms. The witness already uses original polynomial coordinates.
The generic core retains unused correction helpers to preserve byte identity;
the public read-only verifier does not call them or modify the witness.
Internal generation, diagnostics, failed attempts and numerical snapshots are
excluded from this public bundle.
