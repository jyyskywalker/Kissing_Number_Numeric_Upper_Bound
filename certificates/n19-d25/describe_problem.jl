# Construct the original exact polynomial model without reading the witness.
using Nemo, TOML
include(joinpath(@__DIR__, "src", "portable_exact_core.jl"))
const X = ExactThreePoint
const D = 25
c = X.ctx(D)
blocks = []
for k in X.keys_for(D)
    s = k[1] == :F ? D+1-k[2] : k[1] == :a ? 1 :
        k[1] == :univariatesos ? D+2-k[2] : length(X.layout(D,k[2],k[3]))
    push!(blocks, Dict("key"=>repr(k), "dimension"=>s))
end
@assert length(blocks) == 94
println("n=19 cos(theta)=1/2 d=25 polynomial/SOS total degree<=50")
println("Target B=487459/20. Original unwhitened polynomial identities: docs/PROBLEM.md")
for (i, w) in enumerate(c.weights); println("weight ", i, " = ", w); end
for b in blocks; println(b["key"], " ", b["dimension"], "x", b["dimension"]); end
if !isempty(ARGS)
    length(ARGS) == 1 || error("usage: describe_problem.jl [output.toml]")
    ispath(ARGS[1]) && error("Refusing to overwrite an existing descriptor")
    open(ARGS[1], "w") do f
        TOML.print(f, Dict("n"=>19,"d"=>D,"target"=>"487459/20","blocks"=>blocks))
    end
end
