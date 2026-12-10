# Witness format and basis order

`certificate.txt` is UTF-8/ASCII text, 2382402980 bytes, with SHA256
`6f24026309f249ec435868435d3ad6848a0c1507f7c65b9cbe89a56e63ce4d2a`.
The first line is `N16_D25_B146279//20_RATIONAL_CERTIFICATE`.

For each matrix there is a Julia tuple key line, an integer dimension line, and
dimension squared rational entries, **column-major**, one `numerator/denominator`
per line. Off-diagonal entries appear twice in the full symmetric matrix.
Every rational is interpreted exactly. End of file must follow the last matrix.

Matrix order:

1. `(:F, k)` for k=0,...,25, dimensions 26-k.
2. `(:a, k)` for k=0,...,50, each dimension 1.
3. `(:univariatesos, q)` for q=1,2, dimensions 26 and 25.
4. `(:trivariatesos, w, r)` in lexicographic (w,r) order,
   w=1,...,5 and r=1,2,3, with dimensions defined by `layout(25,w,r)`.

The univariate Gram basis is T_0,T_1,...,T_25 or T_0,...,T_24.
For a trivariate Gram basis, the core loops as follows, in this exact nesting order:

* generators a and their degree ed: [0], [3], or [1,2], depending on r;
* z=0,...,d;
* k=0,...,floor(z/3);
* j=0,...,floor((z-3k)/2);
* set i=z-3k-2j;
* retain (a,i,j,k) if D_h[w]+2ed+2z<=2d.

Representation generator index a is one-based. The weighted monomial degree is
z=i+2j+3k. `block_inventory.json` lists all expected dimensions, entry counts
and original matrix keys independently derived by the release assembly script.
The verifier checks every dimension before evaluating the identities.

The gzip release asset is a lossless transport encoding. The decompressed witness
hash above, not a rounded decimal rendering or a solver snapshot, fixes the
mathematical object. Its positive definiteness is proved from enclosures of
these exact rationals with outward rounding, rather than ordinary floating-point
Cholesky. Insufficient precision or a failed factorization cannot count as success.
