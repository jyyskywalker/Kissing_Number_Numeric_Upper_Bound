# Certificate identity and verification scope

Original-coordinate three-point model n=18, d=25, maximum inner product 1/2.
Exact feasible target B=327519/20=16375.95 implies the integer upper bound 16375.
No claim of SDP optimality or priority over other publications is made.

Witness SHA256: `528837a453762cfc26e619a33c68437552e18db0e8559ebf1979a93dc1cdde40`.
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
