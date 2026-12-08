# Mathematical controls for the original polynomial construction and positivity gate.
using Test, Nemo, LinearAlgebra
include(joinpath(@__DIR__,"src","portable_exact_core.jl"))
const X=ExactThreePoint
@testset "original model algebra and rigorous PD gate" begin
    c=X.ctx(8); (;R,u,v,t,E,x,y,z)=c
    subst(f)=evaluate(f,[u+v+t,u*v+v*t+t*u,u*v*t])
    @test subst(c.norms[2][(1,1)])==(u-v)^2*(v-t)^2*(t-u)^2
    g=[2u-v-t,2v*t-u*t-u*v]; h=[v-t,u*t-u*v]
    for i=1:2,j=i:2
        @test subst(c.norms[3][(i,j)])==(g[i]*g[j]+3h[i]*h[j])*QQ(1,2)
    end
    @test length(X.keys_for(24))==91
    @test length(X.layout(24,1,3))>length(X.layout(24,1,1))
    @test X.checkpd_cholesky([QQ(2) QQ(1); QQ(1) QQ(2)];maxprec=512)
    @test !X.checkpd_cholesky([QQ(1) QQ(0); QQ(0) QQ(-1)];maxprec=512)
    @test !X.checkpd_cholesky([QQ(1) QQ(1); QQ(1) QQ(1)];maxprec=512)
    bad=Dict{Any,Matrix{QQFieldElem}}()
    for k in X.keys_for(8)
        s=k[1]==:F ? 9-k[2] : k[1]==:a ? 1 : k[1]==:univariatesos ? 10-k[2] : length(X.layout(8,k[2],k[3]))
        bad[k]=fill(QQ(0),s,s)
    end
    # B=1 holds, but the constant +1 univariate identity must reject zero matrices.
    @test_throws AssertionError X.identities(18,8,QQ(1),bad;repair=false)
end
