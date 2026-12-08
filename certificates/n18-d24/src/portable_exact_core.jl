module ExactThreePoint
using Nemo,LinearAlgebra,SHA
const QQT=QQFieldElem
logline(x...)=(println(x...);flush(stdout))
parseq(s)=begin a=split(replace(strip(s),"//"=>"/"),'/');QQ(parse(BigInt,a[1]),length(a)==2 ? parse(BigInt,a[2]) : BigInt(1)) end
keys_for(d)=vcat([(:F,k) for k=0:d],[(:a,k) for k=0:2d],[(:univariatesos,k) for k=1:2],[(:trivariatesos,w,e) for w=1:5 for e=1:3 if [0,2,4,6,3][w]+2*[0,3,2][e]<=2d])
layout(d,w,e)=[(a,z-3k-2j,j,k) for (a,ed) in enumerate([[0],[3],[1,2]][e]) for z=0:d for k=0:div(z,3) for j=0:div(z-3k,2) if [0,2,4,6,3][w]+2ed+2z<=2d]
function ctx(d)
 R,(u,v,t)=polynomial_ring(QQ,[:u,:v,:t]);E,(x,y,z)=polynomial_ring(QQ,[:e1,:e2,:e3]);W,w=polynomial_ring(QQ,:w)
 cheb=[W(1),w];for k=2:d;push!(cheb,2w*cheb[end]-cheb[end-1]);end
 q=[(a+1)*(QQ(1,2)-a) for a in (u,v,t)]
 rawweights=[R(1),sum(q),q[1]*q[2]+q[2]*q[3]+q[3]*q[1],prod(q),1+2u*v*t-u^2-v^2-t^2]
 weights=[invariant_form(f,E,(u,v,t);verbose=false) for f in rawweights]
 norms=[Dict((1,1)=>E(1)),Dict((1,1)=>x^2*y^2-4y^3-4x^3*z-27z^2+18x*y*z),Dict((1,1)=>2x^2-6y,(1,2)=>-x*y+9z,(2,2)=>2y^2-6x*z)]
 (;R,u,v,t,E,x,y,z,W,w,cheb,weights,norms)
end
function asdict(f)
 Dict(Tuple(Int.(e))=>c for (c,e) in zip(coefficients(f),exponent_vectors(f)))
end
function polyfrom(D,R)
 g=gens(R);sum((c*prod(g[i]^e[i] for i=1:3) for (e,c) in D if !iszero(c));init=R(0))
end
function invariant_form(f,E,uvt;verbose=true)
 u,v,t=uvt;e1=u+v+t;e2=u*v+v*t+t*u;e3=u*v*t;x,y,z=gens(E)
 D=asdict(f);out=E(0);steps=0
 while !isempty(D)
  a,b,c=maximum(keys(D));@assert a>=b>=c "Polynomial is not S3 invariant"
  coeff=D[(a,b,c)];ex=(a-b,b-c,c);out+=coeff*x^ex[1]*y^ex[2]*z^ex[3]
  expand=e1^ex[1]*e2^ex[2]*e3^ex[3]
  for (q,e) in zip(coefficients(expand),exponent_vectors(expand))
   k=Tuple(Int.(e));val=get(D,k,QQ(0))-coeff*q
   if iszero(val);delete!(D,k);else;D[k]=val;end
  end
  steps+=1
  verbose && steps%500==0 && logline("EXACT_INVARIANT_REDUCTION ",steps," remaining_terms=",length(D))
 end
 out
end
function kernel(c,n,d,mats)
 (;R,u,v,t,E)=c
 A=(1-u^2)*(1-v^2);B=t-u*v;Q=[R(1),B]
 for k=2:d;push!(Q,inv(QQ(k+n-4))*((2k+n-5)*B*Q[end]-(k-1)*A*Q[end-1]));end
 H=R(0)
 for k=0:d
  M=mats[(:F,k)];s=size(M,1);@assert s==d+1-k
  P=sum((M[i,j]*u^(i-1)*v^(j-1) for i=1:s for j=1:s);init=R(0))
  H+=Q[k+1]*P
 end
 D=Dict{NTuple{3,Int},QQT}()
 for (e,a) in asdict(H)
  i,j,k=e
  for f in [(i,j,k),(j,k,i),(k,j,i)];D[f]=get(D,f,QQ(0))+a//QQ(3);end
 end
 F=polyfrom(D,R);logline("EXACT_KERNEL_CONSTRUCTED terms=",length(F))
 F,invariant_form(F,E,(u,v,t))
end
function gram_poly(c,M,desc,e)
 groups=Dict{Tuple{Int,Int},Dict{NTuple{3,Int},QQT}}()
 for i=1:length(desc),j=i:length(desc)
  iszero(M[i,j]) && continue
  a,ip,jp,kp=desc[i];b,iq,jq,kq=desc[j];key=minmax(a,b)
  D=get!(groups,key,Dict{NTuple{3,Int},QQT}());ex=(ip+iq,jp+jq,kp+kq)
  D[ex]=get(D,ex,QQ(0))+(i==j ? 1 : 2)*M[i,j]
 end
 sum((polyfrom(D,c.E)*c.norms[e][ab] for (ab,D) in groups);init=c.E(0))
end
function sos_poly(c,d,mats)
 S=c.E(0)
 for w=1:5,e=1:3
  key=(:trivariatesos,w,e);haskey(mats,key) || continue
  S+=c.weights[w]*gram_poly(c,mats[key],layout(d,w,e),e)
  logline("EXACT_SOS_POLYNOMIAL ",key)
 end
 S
end
function univariate(c,n,d,mats,F)
 (;W,w,cheb)=c;gegen=[W(1),w]
 for k=2:2d;push!(gegen,inv(QQ(k+n-3))*((2k+n-4)*w*gegen[end]-(k-1)*gegen[end-1]));end
 # Substitute (w,w,1) exactly via coefficient accumulation.
 fw=sum((a*w^(e[1]+e[2]) for (e,a) in asdict(F));init=W(0))
 s=W(1)+3fw+sum((mats[(:a,k)][1,1]*gegen[k+1] for k=0:2d);init=W(0))
 for q=1:2
  M=mats[(:univariatesos,q)];z=sum(((i==j ? 1 : 2)*M[i,j]*cheb[i]*cheb[j] for i=1:size(M,1) for j=i:size(M,2));init=W(0))
  s+=(q==1 ? W(1) : (w+1)*(QQ(1,2)-w))*z
 end
 s
end
objective(d,mats)=QQ(1)+sum(mats[(:a,k)][1,1] for k=0:2d)+sum(mats[(:F,0)])
function repair_univariate!(c,d,mats,residual)
 M=mats[(:univariatesos,1)];r=-residual;cheb=[c.W(1),c.w]
 for k=2:2d;push!(cheb,2c.w*cheb[end]-cheb[end-1]);end
 coeffs=fill(QQ(0),2d+1)
 for k=2d:-1:0
  a=coeff(r,k)//coeff(cheb[k+1],k);coeffs[k+1]=a;r-=a*cheb[k+1]
 end
 @assert iszero(r)
 for k=2d:-1:0
  a=coeffs[k+1];iszero(a) && continue
  if k<=d
   i=1;j=k+1;delta=a//QQ(k==0 ? 1 : 2)
  else
   i=d+1;j=k-d+1;delta=a*(i==j ? 2 : 1);low=abs((i-1)-(j-1));coeffs[low+1]-=a
  end
  M[i,j]+=delta;i!=j && (M[j,i]+=delta)
 end
 logline("EXACT_UNIVARIATE_REPAIR_DONE")
end
function repair_trivariate!(c,d,mats,residual)
 desc=layout(d,1,1);cover=Dict{NTuple{3,Int},Tuple{Int,Int}}()
 for i=1:length(desc),j=i:length(desc)
  a=desc[i];b=desc[j];get!(cover,(a[2]+b[2],a[3]+b[3],a[4]+b[4]),(i,j))
 end
 allmons=[(i,j,k) for k=0:div(2d,3) for j=0:div(2d-3k,2) for i=0:2d-3k-2j]
 missing=sort!(setdiff(allmons,collect(keys(cover))));r=residual
 logline("STRUCTURED_PROJECTION rows=",length(allmons)," trivial_missing=",length(missing))
 if !isempty(missing)
  std=layout(d,1,3);choices=[];basis=Dict{Int,Vector{QQT}}();cols=Vector{Vector{QQT}}();monoms=Dict(m=>i for (i,m) in enumerate(missing))
  for i=1:length(std),j=i:length(std)
   ai,x1,y1,z1=std[i];aj,x2,y2,z2=std[j];p=(i==j ? 1 : 2)*c.norms[3][minmax(ai,aj)]*c.x^(x1+x2)*c.y^(y1+y2)*c.z^(z1+z2)
   vec=fill(QQ(0),length(missing))
   for (ex,a) in asdict(p);haskey(monoms,ex) && (vec[monoms[ex]]=a);end
   v=copy(vec)
   for q in sort!(collect(keys(basis)));!iszero(v[q]) && (v-=v[q]*basis[q]);end
   pivot=findfirst(!iszero,v)
   isnothing(pivot) && continue
   basis[pivot]=v./v[pivot];push!(choices,(i,j,p));push!(cols,vec)
   length(choices)==length(missing) && break
  end
  @assert length(choices)==length(missing) "Structured invariant right inverse not full rank"
  A=matrix(QQ,length(missing),length(missing),[cols[j][i] for i=1:length(missing) for j=1:length(missing)])
  rd=asdict(r);b=matrix(QQ,length(missing),1,[-get(rd,m,QQ(0)) for m in missing]);z=inv(A)*b;M=mats[(:trivariatesos,1,3)]
  for k=1:length(choices);i,j,p=choices[k];a=z[k,1];M[i,j]+=a;i!=j && (M[j,i]+=a);r+=a*p;end
 end
 M=mats[(:trivariatesos,1,1)]
 for (ex,a) in asdict(r)
  @assert haskey(cover,ex);i,j=cover[ex];delta=-a//QQ(i==j ? 1 : 2);M[i,j]+=delta;i!=j && (M[j,i]+=delta)
 end
 logline("EXACT_TRIVARIATE_REPAIR_DONE")
end
function read_witness(path,n,d,B)
 mats=Dict{Any,Matrix{QQT}}();ks=keys_for(d)
 open(path) do f
  @assert readline(f)=="N$(n)_D$(d)_B$(B)_RATIONAL_CERTIFICATE"
  for k in ks
   @assert readline(f)==repr(k);s=parse(Int,readline(f));M=Matrix{QQT}(undef,s,s)
   for j=1:s,i=1:s;M[i,j]=parseq(readline(f));end
   @assert issymmetric(M);mats[k]=M
  end
  @assert eof(f)
 end;mats
end
function write_witness(path,n,d,B,mats)
 open(path*".tmp","w") do f
  println(f,"N$(n)_D$(d)_B$(B)_RATIONAL_CERTIFICATE")
  for k in keys_for(d);M=mats[k];println(f,repr(k));println(f,size(M,1));for x in M;println(f,numerator(x),"/",denominator(x));end;end
 end;mv(path*".tmp",path;force=true)
end
function identities(n,d,B,mats;repair=false)
 c=ctx(d);F,FE=kernel(c,n,d,mats)
 if repair
  mats[(:a,0)][1,1]+=B-objective(d,mats)
  repair_univariate!(c,d,mats,univariate(c,n,d,mats,F))
  repair_trivariate!(c,d,mats,FE+sos_poly(c,d,mats))
 end
 @assert objective(d,mats)==B
 @assert iszero(univariate(c,n,d,mats,F)) "Full univariate polynomial identity fails"
 @assert iszero(FE+sos_poly(c,d,mats)) "Full trivariate polynomial identity fails"
 logline("FULL_EXACT_IDENTITIES_ZERO target=",B)
end
# Exact rational entries are enclosed with outward-rounded Arb balls.
# Nemo/Arb Cholesky succeeds only when strict positivity is established.
function checkpd_cholesky(A;FF=QQ,prec=512,maxprec=4096)
 @assert FF==QQ && issymmetric(A)
 while prec<=maxprec
  F=ArbField(prec);B=matrix(F,F.(A))
  try
   cholesky(B);return true
  catch
  end
  prec*=2
 end
 false
end
function certify_pd(mats,d;prec=512,maxprec=4096)
 ks=keys_for(d)
 for (i,k) in enumerate(ks)
  M=mats[k];@assert issymmetric(M)
  @assert checkpd_cholesky(M;FF=QQ,prec=prec,maxprec=maxprec) (k,"Rigorous Arb Cholesky could not certify PD")
  logline("RIGOROUS_PD_BLOCK ",i,"/",length(ks)," ",repr(k)," dim=",size(M,1))
 end
end
end
