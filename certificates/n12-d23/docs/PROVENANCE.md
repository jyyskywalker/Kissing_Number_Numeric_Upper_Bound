# Construction and preservation

The archived numerical computation gave approximately 1354.911157 for n=12,d=23.
We selected the slightly looser exact rational target 33873/25=1354.92 and solved
a fixed-target feasibility problem with a positive margin in a transformed basis.
The numerical search used our dual-A100 multi-double/Ozaki SDP solver.

The numerical search basis used recorded rational congruences. In schematic form
the original Gram blocks are recovered by P^T (Z + delta I) P, with delta=2^-140.
After numerical affine refinement, the candidate was converted to rationals and
corrected over QQ to satisfy the full original polynomial identities. Thus the
final witness is already in original coordinates and already includes the exact
rational corrections. It must not be transformed again by an inverse whitening
matrix during verification.

There are several notions of X/Y in an interior-point implementation. The rigorous
certificate here is specifically the set (F_k,a_k,U_j,G_(w,r)) used in the original
polynomial inequalities. It is not a certified optimum for the solver's raw X_VAR.
The solver's Y Gram blocks were used to construct the witness. Both numerical
X/Y snapshots, their coordinate maps and all exact transforms have been preserved
in a separate private archival backup; they are not needed for proof verification.
The snapshots serialize the MPFR256 sums of the five components, not the raw
five binary64 limbs.

Recorded numerical snapshots are iterations 112 (numerical convergence) and 115
(after affine projection). A separate original-coordinate verification process
read only the final rational witness and the polynomial construction, with
`repair=false`, and verified all identities and all 88 positive blocks.
Its historical receipt and log are included under validation/.

The portable core in src/ is retained byte-for-byte from that verified process.
The new release entry point adds hash, exact-size and complete block-shape checks.
Neither GPU numerics nor the production matrix exporter is part of its proof path.
The exported sampled A.txt file, sample points and congruences are therefore
unnecessary for this verification package. Their omission does not replace the
original problem definition: the exact construction is included in src/ and docs/.

No runtime absolute server paths, authentication material, solver binaries,
or unrelated experiments are required in the public artifact.
