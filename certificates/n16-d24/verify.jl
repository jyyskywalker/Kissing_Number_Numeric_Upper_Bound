# Read-only mathematical verification. No numerical solver, whitening, or repair.
using Nemo, LinearAlgebra, SHA, TOML
include(joinpath(@__DIR__, "src", "portable_exact_core.jl"))
const X = ExactThreePoint
const N = 16
const D = 24
const TARGET = QQ(73149, 10)
const EXPECTED_SHA = "a90aff41e869e699de680af1dc949a99cd934b9064237c860ac040afac4a4ad5"
length(ARGS) <= 1 || error("usage: julia --project=. verify.jl [certificate.txt]")
path = isempty(ARGS) ? joinpath(@__DIR__, "data", "certificate.txt") : abspath(ARGS[1])
started = time()
@assert filesize(path) == 1878463433 "Unexpected witness size"
@assert bytes2hex(open(sha256, path)) == EXPECTED_SHA "Witness SHA256 mismatch"
println("ORIGINAL_COORDINATES_ONLY no_whitening=true no_repair=true"); flush(stdout)
mats = X.read_witness(path, N, D, TARGET)
@assert length(mats) == 91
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
result = Dict("n"=>N, "d"=>D, "target"=>"73149/10", "integer_bound"=>7314,
    "certificate_sha256"=>EXPECTED_SHA, "exact_polynomial_identities"=>true,
    "rigorously_positive_blocks"=>91, "no_whitening"=>true, "no_repair"=>true,
    "julia_version"=>string(VERSION), "nemo_version"=>string(pkgversion(Nemo)),
    "seconds"=>time()-started)
mkpath(joinpath(@__DIR__, "artifacts"))
open(joinpath(@__DIR__, "artifacts", "verification.toml"), "w") do f
    TOML.print(f, result)
end
println("EXACT_N16_CERTIFICATE_VERIFIED B=73149/10=7314.90 integer_upper_bound=7314 blocks=91/91")
flush(stdout)
