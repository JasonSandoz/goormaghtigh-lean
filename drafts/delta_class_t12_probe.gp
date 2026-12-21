\\ delta_class_t12_probe.gp -- t12 delta_class coord-0 probe (nf-only).
\\ Scope: R2 contingency only. t12 B=2 tightest, s_needed=7 (GS,
\\ conditional on unproved 2-tower finiteness): even a coord-0
\\ witness pays NOTHING alone toward delta_class<=2. Route A dead
\\ (shave=0), narrow vacuous; paying line is coord_P2=0, alpha>0,
\\ Legendre -1 at odd p in S_K. Expected: ker(coord|units)=0,
\\ i.e. only trivial coord-0 unit combo; that is identification,
\\ not delta progress. Surprise ker>0: combos+inert counts printed
\\ verbatim, stop-and-rederive before any quote.
\\ nf-only: nfinit/idealprimedec/idealval/nfnorm/nfmodpr; no class-group calls,
\\ no class group, no Hilbert calls. Dyadic coords+gram embedded
\\ from t12_selmer_fast_v3.json localRowsFast (sha pinned below,
\\ rechecked at runtime); unit coeffs a0..a11 from same export.
\\ Per-row assignments; ends quit;. Toy: T12P_TOY=1.
default(parisize, 500000000);
default(realprecision, 100);
T0=gettime();
heartbeat(m)=print("heartbeat ",m," total_ms=",gettime()-T0);
fail(m)={print("FAIL ",m);error(m);};
assert(c,m)=if(!c,fail(m));
main()={
print("START delta_class_t12_probe gp_version=",version());
sha=externstr("sha256sum drafts/t12_selmer_fast_v3.json 2>/dev/null | cut -c1-64");
assert(#sha>=1,"run from repo root");
assert(sha[1]=="b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01","export sha drift");
g=x^23+4*sum(i=0,22,x^i);
nf=nfinit(g);
assert(nf.sign==[1,11],"sign");
assert(nf.disc==-2859857208793113001143831148670056952575819776,"disc");
assert(nf.index==2048,"index");
Sfin=[2,3,131,1093,1677323,30156950740058633];
SK=[];
for(i=1,#Sfin,SK=concat(SK,idealprimedec(nf,Sfin[i])));
assert(#SK==27,"|SK|!=27");
oddSK=select(pr->pr.p!=2,SK);
assert(#oddSK==26,"oddSK!=26");
heartbeat("dec_done");
coeffs=vector(12);
coeffs[1]=[-1/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1];
coeffs[2]=[1/1, 1/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 3/2, 1/2, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1, 0/1];
coeffs[3]=[-3/1, -1/1, 3/1, 4/1, 1/1, -3/1, -4/1, -1/1, 3/1, 4/1, 1/1, -3/1, -4/1, -1/1, 3/1, 4/1, 1/1, -3/1, -4/1, -1/1, 3/1, 4/1, 1/1];
coeffs[4]=[-1/1, 0/1, -3/1, -4/1, -7/1, -8/1, -8/1, -8/1, -5/1, -4/1, -1/1, 0/1, 0/1, 0/1, -3/1, -4/1, -7/1, -8/1, -8/1, -8/1, -5/1, -4/1, -1/1];
coeffs[5]=[1/1, 0/1, 0/1, 0/1, 3/1, 4/1, 4/1, 4/1, 7/1, 8/1, 8/1, 8/1, 8/1, 8/1, 8/1, 8/1, 5/1, 4/1, 4/1, 4/1, 1/1, 0/1, 0/1];
coeffs[6]=[-9/1, -31/1, -63/1, -54/1, -30/1, -3/1, -11/1, -37/1, -62/1, -53/1, -21/1, -3/1, -27/2, -48/1, -119/2, -48/1, -31/2, -6/1, -18/1, -52/1, -59/1, -89/2, -10/1];
coeffs[7]=[1/1, -8/1, -6/1, -19/1, -30/1, -23/1, -35/1, -40/1, -40/1, -40/1, -34/1, -41/1, -32/1, -41/2, -45/2, -27/2, -17/2, -1/2, 5/1, 0/1, 17/2, 9/1, 2/1];
coeffs[8]=[23/1, 19/1, 17/1, 9/1, 27/1, 16/1, 13/1, 17/1, 18/1, 15/1, 17/1, 21/1, 13/1, 22/1, 31/2, 15/1, 23/2, 53/2, 25/2, 33/2, 37/2, 24/1, 13/2];
coeffs[9]=[23/1, -16/1, -1/1, 20/1, -8/1, -1/1, 11/1, -5/1, 7/1, 4/1, -16/1, 11/1, 1/1, -45/2, 5/1, 1/1, -16/1, -1/2, -3/1, -15/2, 7/1, -15/2, -7/2];
coeffs[10]=[1377/1, 1356/1, 55/1, -1208/1, -1057/1, 314/1, 1451/1, 1166/1, -255/1, -1252/1, -840/1, 595/1, 2969/2, 909/1, -991/2, -2541/2, -1135/2, 823/1, 2919/2, 645/1, -1439/2, -2403/2, -311/1];
coeffs[11]=[-111/1, -64/1, -373/1, -27/1, -90/1, -36/1, -195/1, -247/1, 16/1, -99/1, -22/1, -310/1, -128/1, -105/2, -159/2, -128/1, -295/1, -40/1, -155/2, -41/2, -449/2, -377/2, -75/2];
coeffs[12]=[-141/1, -58/1, -67/1, -123/1, 104/1, -24/1, -252/1, 22/1, -18/1, -200/1, 119/1, 12/1, -289/1, 7/2, 33/2, -158/1, 54/1, -16/1, -385/2, -57/1, -59/2, -59/2, -13/2];
C=matrix(25,12);
for(j=1,12,C[1,j]=[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,12,C[2,j]=[0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0][j]);
for(j=1,12,C[3,j]=[0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 1][j]);
for(j=1,12,C[4,j]=[0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 0, 0][j]);
for(j=1,12,C[5,j]=[0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1][j]);
for(j=1,12,C[6,j]=[0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0][j]);
for(j=1,12,C[7,j]=[0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1][j]);
for(j=1,12,C[8,j]=[0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0][j]);
for(j=1,12,C[9,j]=[0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 1][j]);
for(j=1,12,C[10,j]=[0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0][j]);
for(j=1,12,C[11,j]=[0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 1][j]);
for(j=1,12,C[12,j]=[0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0][j]);
for(j=1,12,C[13,j]=[1, 0, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0][j]);
for(j=1,12,C[14,j]=[0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1][j]);
for(j=1,12,C[15,j]=[0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1][j]);
for(j=1,12,C[16,j]=[0, 1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0][j]);
for(j=1,12,C[17,j]=[0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1][j]);
for(j=1,12,C[18,j]=[0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0][j]);
for(j=1,12,C[19,j]=[0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1][j]);
for(j=1,12,C[20,j]=[0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 1, 1][j]);
for(j=1,12,C[21,j]=[0, 0, 1, 1, 0, 1, 1, 0, 0, 0, 1, 0][j]);
for(j=1,12,C[22,j]=[0, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0][j]);
for(j=1,12,C[23,j]=[0, 1, 1, 1, 1, 0, 1, 0, 0, 1, 1, 0][j]);
for(j=1,12,C[24,j]=[0, 1, 0, 1, 0, 1, 1, 1, 0, 0, 0, 1][j]);
for(j=1,12,C[25,j]=[0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 0][j]);
Gram=matrix(25,25);
for(j=1,25,Gram[1,j]=[0, 1, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 1][j]);
for(j=1,25,Gram[2,j]=[1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 1, 0, 0, 0][j]);
for(j=1,25,Gram[3,j]=[1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0, 1, 0][j]);
for(j=1,25,Gram[4,j]=[1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[5,j]=[0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 0, 1, 1, 0][j]);
for(j=1,25,Gram[6,j]=[1, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0][j]);
for(j=1,25,Gram[7,j]=[0, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0][j]);
for(j=1,25,Gram[8,j]=[1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 1, 0][j]);
for(j=1,25,Gram[9,j]=[0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0][j]);
for(j=1,25,Gram[10,j]=[0, 0, 0, 1, 1, 0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0][j]);
for(j=1,25,Gram[11,j]=[0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 1, 1, 1, 0][j]);
for(j=1,25,Gram[12,j]=[1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0][j]);
for(j=1,25,Gram[13,j]=[0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[14,j]=[1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[15,j]=[1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[16,j]=[1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[17,j]=[1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[18,j]=[0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[19,j]=[0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[20,j]=[0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[21,j]=[1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[22,j]=[1, 1, 1, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[23,j]=[0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[24,j]=[0, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);
for(j=1,25,Gram[25,j]=[1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][j]);

assert(matsize(C)==[25,12],"C shape");
\\ Gram is the dyadic Hilbert pairing: symmetric, NOT alternating.
\\ (a,a)=(a,-1) need not vanish; zero-diag assert was false.
\\ Exact diag pinned from export gram2 (verified byte-equal rows):
gramDiag=[0,0,0,1,0,1,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0];
for(i=1,25,assert(Gram[i,i]==gramDiag[i],Str("gram diag ",i));for(j=1,25,assert(Gram[i,j]==Gram[j,i],"gram sym")));
gens=vector(12,j,Mod(sum(i=0,22,coeffs[j][i+1]*x^i),g));
root=polrootsreal(g)[1];
for(j=1,12,assert(abs(nfnorm(nf,gens[j]))==1,Str("a",j-1," norm!=+-1")));
for(j=1,12,for(i=1,27,assert(idealval(nf,gens[j],SK[i])==0,Str("a",j-1," val!=0 at SK",i))));
heartbeat("units_verified");
rankC=matrank(Mod(C,2));
kerC=matker(Mod(C,2));
kerDim=12-rankC;
print("coord rankC=",rankC," kerCoordDim=",kerDim);
assert(kerDim<=16,"kerCoordDim>16 enumeration cap, deviation stop");
witness=0; inertMax=0; combos=2^kerDim;
for(mask=0,combos-1,
 bits=vector(12);
 for(k=1,kerDim,if(bittest(mask,k-1),for(j=1,12,bits[j]=(bits[j]+lift(kerC[j,k]))%2)));
 alpha=Mod(1,g);
 for(j=1,12,if(bits[j],alpha=alpha*gens[j]));
 sgn=sign(subst(lift(alpha),x,root));
 inert=0;
 for(i=1,#oddSK,pr=oddSK[i];y=nfmodpr(nf,alpha,pr);if(y^((idealnorm(nf,pr)-1)/2)!=1,inert++));
 if(mask>0,print("coord0 mask=",mask," bits=",strjoin(vector(12,j,Str(bits[j]))," ")," sign=",sgn," inertOdd=",inert));
 if(mask>0&&sgn>0&&inert>0,witness++);
 inertMax=max(inertMax,inert);
);
print("RESULT delta_class_t12_probe rankC=",rankC," kerCoordDim=",kerDim," combos=",combos," witness=",witness," inertMax=",inertMax," s_needed=7 pays=0");
};
if(getenv("T12P_TOY")=="1",print("RESULT delta_class_t12_probe_toy definitions_load=1 nf_only=1"),main());
quit;

