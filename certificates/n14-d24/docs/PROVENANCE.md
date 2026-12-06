# Numerical search and exact certification

The certified result is n=14, d=24, maximum inner product 1/2,
B=31739/10=3173.90, hence the integer kissing-number upper bound is 3173.
This is a feasible witness, without an assertion of SDP optimality or priority.

The numerical search used our FD5/Ozaki SDP implementation and numerical
preconditioning. Further feasibility improvement continued saved variables from
checkpoint 248 through checkpoint 266, rather than restarting the numerical
problem from scratch. The final numerical snapshot and all 66 exact rational
preconditioners are preserved privately. Their presence is not required for this
public proof check.

The rationalization workflow recovered original-coordinate matrices and used
512-bit dyadic approximation, followed by exact rational affine corrections.
Consequently the public matrices are the corrected original F_k, a_k and SOS
Gram matrices. They are not the internal numerical solver's X_VAR or a raw
numerical snapshot. There is no further inverse congruence for a recipient to apply.
A small positive original-coordinate margin was introduced while constructing
the candidate; final identities and positivity were subsequently verified from
the resulting exact rationals, not inferred from that margin.

The final witness SHA256 is
`e026339e1eeeb6b393f0836effd9bf94d0caba9148c3dff8b493762504998c80`.
The generic exact verifier core SHA256 is
`2e5d7f1bd21f4799d7fb91e2fcb7f85f86540e04005e7011367d2a388210c78c`.
This core is byte-identical to the independent original-coordinate verifier used
for the successful server check and to the previously released generic N12 core;
it is parameterized by n, d and the target B. Its candidate-repair helpers remain
in the source for byte identity, but neither the historical independent check nor
the public `verify.jl` invokes them: both use `repair=false`.

The historical check reconstructed both complete polynomial identities exactly
over QQ and certified strict positivity of all 91 rational matrices using
outward-rounded Arb Cholesky. Its exit status was 0. The original successful log
and a small public summary are under `validation/`. Release assembly also checks
the complete gzip round trip, raw SHA, exact objective, model layout and
mathematical positive/negative controls. See `validation/ASSEMBLY.json` for which
entry points were executed; no assembly test is mislabeled as an additional full
certificate verification.

A recipient can rerun every mathematical check with the public read-only
`verify.jl`, independently of the numerical search or any saved server state.
Neither GPU arithmetic nor SDP convergence is an assumption of the certificate.
The original rational problem, recurrences and bases are included in
`PROBLEM.md`, `FORMAT.md` and `src/portable_exact_core.jl`.
