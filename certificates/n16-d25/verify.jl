# Read-only mathematical verification. No numerical solver, whitening, or repair.
using Nemo, LinearAlgebra, SHA, TOML
include(joinpath(@__DIR__, "src", "portable_exact_core.jl"))
const X = ExactThreePoint
const N = 16
const D = 25
const TARGET = QQ(146279, 20)
const EXPECTED_SHA = "6f24026309f249ec435868435d3ad6848a0c1507f7c65b9cbe89a56e63ce4d2a"
length(ARGS) <= 1 || error("usage: julia --project=. verify.jl [certificate.txt]")
path = isempty(ARGS) ? joinpath(@__DIR__, "data", "certificate.txt") : abspath(ARGS[1])
started = time()
@assert filesize(path) == 2382402980 "Unexpected witness size"
@assert bytes2hex(open(sha256, path)) == EXPECTED_SHA "Witness SHA256 mismatch"
println("ORIGINAL_COORDINATES_ONLY no_whitening=true no_repair=true"); flush(stdout)
mats = X.read_witness(path, N, D, TARGET)
@assert length(mats) == 94
for k in X.keys_for(D)
    s = k[1] == :F ? D+1-k[2] :
        k[1] == :a ? 1 :
        k[1] == :univariatesos ? D+2-k[2] :
        length(X.layout(D, k[2], k[3]))
    @assert size(mats[k]) == (s, s) ("Unexpected matrix shape", k)
end
X.identities(N, D, TARGET, mats; repair=false)
X.certify_pd(mats, D; prec=512, maxprec=4096)
@assert bytes2hex(open(sha256, path)) == EXPECTED_SHA "Witness changed during verification"
result = Dict("n"=>N, "d"=>D, "target"=>"146279/20", "integer_bound"=>7313,
    "certificate_sha256"=>EXPECTED_SHA, "exact_polynomial_identities"=>true,
    "rigorously_positive_blocks"=>94, "no_whitening"=>true, "no_repair"=>true,
    "julia_version"=>string(VERSION), "nemo_version"=>string(pkgversion(Nemo)),
    "seconds"=>time()-started)
mkpath(joinpath(@__DIR__, "artifacts"))
open(joinpath(@__DIR__, "artifacts", "verification.toml"), "w") do f
    TOML.print(f, result)
end
println("EXACT_N16_CERTIFICATE_VERIFIED B=146279/20=7313.95 integer_upper_bound=7313 blocks=94/94")
flush(stdout)
