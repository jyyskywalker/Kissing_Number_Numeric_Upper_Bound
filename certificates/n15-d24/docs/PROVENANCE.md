# Certificate identity and verification scope

The certificate is for the original-coordinate three-point problem with n=15,
d=24, maximum inner product 1/2 and exact target B=48529/10=4852.90.
It proves an integer kissing-number upper bound of 4852. It does not assert
that B is the SDP optimum or establish priority over other publications.

The witness SHA256 is `2e913cc2782637fc726afdf0d8bad2d636fb10f14194388669b5f8c35cabbf2a`.
The exact verifier core SHA256 is `2e5d7f1bd21f4799d7fb91e2fcb7f85f86540e04005e7011367d2a388210c78c`.
The same core was used for the successful full independent server check.
That check read the final rational witness with `repair=false`, reconstructed
both full polynomial identities over QQ, certified all 91 matrices rigorously
positive definite, and exited with status 0. Its unmodified verification log is
included in validation/. Assembly checks are separately recorded in
validation/ASSEMBLY.json and are not presented as another full proof run.

Verification requires no numerical SDP, saved variables, sampling points,
preconditioning transforms or GPU. The generic core retains its mathematical
candidate-correction helpers for byte identity with the verified source; neither
the independent server entry point nor the public verify.jl calls them.
The public verifier never modifies the witness. The original problem and basis
order are fully specified in PROBLEM.md, FORMAT.md and the core source.

This public bundle contains the final result and verification evidence. Internal
troubleshooting notes, unsuccessful attempts and development controllers are
not part of the release.
