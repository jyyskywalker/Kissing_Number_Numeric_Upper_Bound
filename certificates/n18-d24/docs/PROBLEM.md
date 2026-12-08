# Original rational three-point problem

The dimension is n=18, the maximum inner product is c=1/2, and d=24.
The variables below are in their original polynomial coordinates. No whitening
matrix or numerical sample is part of this problem definition.

There are symmetric matrices F_k of size d+1-k for k=0,...,d, nonnegative
scalars a_k for k=0,...,2d, two univariate Gram matrices of sizes d+1,d,
and fifteen symmetry-reduced trivariate Gram matrices. Each scalar is stored
as a 1-by-1 matrix, giving 91 matrices altogether.

## Three-point polynomial

Let A=(1-u²)(1-v²) and H=t-uv. Define Q_0=1, Q_1=H and

    Q_k = ((2k+n-5) H Q_(k-1) - (k-1) A Q_(k-2)) / (k+n-4).

First form

    K(u,v,t) = sum_(k=0)^d Q_k(u,v,t)
                   sum_(i,j=0)^(d-k) (F_k)_(i+1,j+1) u^i v^j.

Then F is its symmetric average. Because each F_k is symmetric, the three
permutations used in the code equal the full six-permutation average.
The coefficient of u^i v^j t^k contributes one third to each of
(i,j,k), (j,k,i), (k,j,i). This is the three-point zonal-matrix formulation,
with normalized Gegenbauer polynomials in dimension n-1.

## Univariate identity

Let P_0^(n)=1, P_1^(n)=w and

    P_k^(n)(w) = ((2k+n-4) w P_(k-1)^(n)(w)
                   - (k-1) P_(k-2)^(n)(w)) / (k+n-3).

Let T_i be the Chebyshev polynomials, and z_r=(T_0,...,T_r)^T.
The first identity is

    1 + sum_(k=0)^(2d) a_k P_k^(n)(w) + 3 F(w,w,1)
      + z_d(w)^T U_0 z_d(w)
      + (w+1)(1/2-w) z_(d-1)(w)^T U_1 z_(d-1)(w) = 0.

This is an equality of complete polynomials over QQ, not equality at selected points.

## Trivariate SOS identity

Use e1=u+v+t, e2=uv+vt+tu, e3=uvt with weights 1,2,3 respectively.
Put q_x=(x+1)(1/2-x). The five nonnegative domain weights are

    h_1=1,
    h_2=q_u+q_v+q_t,
    h_3=q_u q_v+q_v q_t+q_t q_u,
    h_4=q_u q_v q_t,
    h_5=1+2uvt-u²-v²-t².

They are nonnegative when -1<=u,v,t<=1/2 and the triple Gram matrix is PSD.
Their total degrees are D_h=(0,2,4,6,3). The irreducible representations are
trivial, sign and standard, with generator degrees (0), (3), (1,2).
Their invariant norm matrices are

    N_trivial = [1],
    N_sign = [e1² e2² - 4e2³ - 4e1³ e3 - 27e3² + 18e1 e2 e3],
    N_standard = [[2e1²-6e2, -e1 e2+9e3],
                  [-e1 e2+9e3, 2e2²-6e1 e3]].

The sign norm is (u-v)²(v-t)²(t-u)². For g=(2u-v-t,2vt-ut-uv)^T and
h=(v-t,ut-uv)^T, N_standard=(g g^T+3h h^T)/2. Thus these are Gram norms;
contracting them with a PSD matrix gives a nonnegative polynomial for all real triples.

For each weight and representation, the basis rows are indexed by (a,i,j,k)
with monomial e1^i e2^j e3^k attached to generator a, subject to

    D_h + 2 degree(generator_a) + 2i + 4j + 6k <= 2d.

The exact row order is defined by `layout` in the core and detailed in FORMAT.md.
For a Gram matrix G indexed by these rows, set

    S_(h,r) = sum_(p,q) G_(p,q) m_p m_q (N_r)_(a_p,a_q).

The second exact identity is

    F(u,v,t) + sum_(h=1)^5 h_h(u,v,t) sum_r S_(h,r)(u,v,t) = 0.

The checker reduces symmetric polynomials exactly to QQ[e1,e2,e3]. The elementary
symmetric polynomials are algebraically independent, so zero in this ring means
the full symmetric polynomial is zero, not merely its values on sample points.

## Objective and theorem

All F_k, U_j and G_(h,r) are PSD, and a_k>=0. The target equality is

    B = 1 + sum_(k=0)^(2d) a_k + sum_(i,j) (F_0)_(i,j)
      = 163809/10.

The three-point bound theorem (§6.1 of Leijenhorst–de Laat 2024, following
Bachoc–Vallentin) then bounds the size of any code of maximum inner product 1/2
by B. One way to see the counting step is that the zonal-matrix positivity gives
sum_(x,y,z in C) F(<x,y>,<x,z>,<y,z>)>=0. For three distinct points the SOS
identity gives F<=0. The terms with two coincident points are bounded by the
univariate identity; Gegenbauer positivity and a_k>=0 control the pair sums.
For M=|C| this gives 0<=M(B-M), hence M<=B. Finally floor(163809/10)=16380.

The certificate need not optimize this SDP. Feasibility with this exact B suffices.
This release verifies the full rational model above; it does not assert a
byte-for-byte comparison with a particular official floating-point SDP export.
