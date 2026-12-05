include(joinpath(@__DIR__,"portable_exact_core.jl"));using .ExactThreePoint,Nemo,SHA
const X=ExactThreePoint;const N=12;const D=23;const B=QQ(33873,25)
path=joinpath(@__DIR__,"certificate.txt")
@assert bytes2hex(open(sha256,path))=="8258a231df514f8f6949c068b676aedb1952e593ac251d3e5a7862bc4e3570a5"
println("ORIGINAL_COORDINATES_ONLY no_whitening=true no_repair=true");flush(stdout)
mats=X.read_witness(path,N,D,B)
X.identities(N,D,B,mats;repair=false)
X.certify_pd(mats,D;prec=512,maxprec=4096)
println("ORIGINAL_COORDINATE_RECHECK_PASSED B=33873/25 integer_upper_bound=1354");flush(stdout)
