# Witness format and basis order

`certificate.txt` is UTF-8/ASCII text, 1878908812 bytes, with SHA256
`525656e42d2e9adc60ed36dbf484275083f8529cb8f1ab208d50bbfbae0fa22b`.
The first line is `N18_D24_B163809//10_RATIONAL_CERTIFICATE`.

For each matrix there is a Julia tuple key line, an integer dimension line, and
dimension squared rational entries, **column-major**, one `numerator/denominator`
per line. Off-diagonal entries appear twice in the full symmetric matrix.
Every rational is interpreted exactly. End of file must follow the last matrix.

Matrix order:

1. `(:F, k)` for k=0,...,24, dimensions 25-k.
2. `(:a, k)` for k=0,...,48, each dimension 1.
3. `(:univariatesos, q)` for q=1,2, dimensions 25 and 24.
4. `(:trivariatesos, w, r)` in lexicographic (w,r) order,
   w=1,...,5 and r=1,2,3, with dimensions defined by `layout(24,w,r)`.

The univariate Gram basis is T_0,T_1,...,T_24 or T_0,...,T_23.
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
