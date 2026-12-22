#!/usr/bin/env python3
"""Lane129_8 pronic mirror: r=2 dispatch discharge, exact arithmetic.

Verifies:
- r=2 bases 72/272/992 are EXACTLY pronic19 bases with both sides
  prime powers (8=2^3,9=3^2; 16=2^4,17; 31,32=2^5); 4 sign patterns,
  aligned (+,+)/(-,-) vs k-split (+,-)/(-,+), no mixed patterns.
- Hensel roots cA mod k^(2t), cB mod (k+1)^(2t) at t=3 (M=6) by Newton;
  CRT-combined C: C=cA mod k^M, C=cB mod (k+1)^M, y^M | polyA(C),
  C=root0 mod y. Phi transfer identity; synthetic aligned gamma
  (phi(cA),phi(cB) both divisible) => y^M | phi(C,gamma) and conj form.
- t=1 boundary model signs (+,-) at r=2 bases; CONTROL: arbitrary x
  violates per-side dichotomy (norm/RawSol hypothesis load-bearing).
- Witnesses p|2k+1 non-Wieferich (17,3,3); y%3: 272,992 ->2 (t odd
  forced), 72->0 (even t untouched); pronic_inj numeric; 16 bases left.
- Dispatch conclusion shape tokens match lane128 hyp; names exist;
  transitive repo_deps complete + topological + tracked; fields=6;
  shard gates (no sorry/native_decide, axioms prints).
"""
import re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
fails = []
def gate(name, ok):
    print(f"{name}={1 if ok else 0}")
    if not ok: fails.append(name)

PRONIC19 = [72,132,156,240,272,380,420,552,600,756,812,992,1056,1260,1332,1560,1640,1892,1980]
KS = [8,11,12,15,16,19,20,23,24,27,28,31,32,35,36,39,40,43,44]
def prime_factors(n):
    out=set(); d=2
    while d*d<=n:
        while n%d==0: out.add(d); n//=d
        d+=1
    if n>1: out.add(n)
    return out
def is_pp(n): return len(prime_factors(n))==1
def is_prime(p): return p>=2 and all(p%d for d in range(2,int(p**0.5)+1))

both_pp=[(k,k*(k+1)) for k in KS if is_pp(k) and is_pp(k+1)]
print("both_sides_prime_power",both_pp)
gate("r2_exactly_both_pp", both_pp==[(8,72),(16,272),(31,992)])
gate("factorizations", 8==2**3 and 9==3**2 and 16==2**4 and is_prime(17)
     and is_prime(31) and 32==2**5)
r2=[y for y in PRONIC19 if len(prime_factors(y))==2]
gate("r2_bases", r2==[72,272,992] and len(PRONIC19)-3==16)
# patterns: signs per prime; k-side prime vs (k+1)-side prime distinct
pats=[(a,b) for a in "+-" for b in "+-"]
gate("patterns4_no_mixed", pats==[('+','+'),('+','-'),('-','+'),('-','-')]
     and all(len(prime_factors(k))==1 and len(prime_factors(k+1))==1
             and prime_factors(k)!=prime_factors(k+1) for k,_ in both_pp))
gate("pronic_inj_numeric", all(
    [k for k in range(0,200) if k*(k+1)==a*(a+1)]==[a] for a in (8,16,31)))
WIT=[(8,17),(16,3),(31,3)]
gate("witnesses_r2", all(is_prime(p) and (2*k+1)%p==0 and pow(2,p-1,p*p)!=1
     for k,p in WIT))
print("y_mod3",[(y,y%3) for y in (72,272,992)])
gate("mod3_split", 72%3==0 and 272%3==2 and 992%3==2)

def hensel(y,D,M):
    s=y*(3*y-2)//4; c=(y+2)//2; mod=D**M
    for _ in range(60):
        f=c*c-c+s; d=2*c-1
        c=(c-f*pow(d,-1,mod))%mod
    assert (c*c-c+s)%mod==0 and (c-(y+2)//2)%D==0
    return c
def crt(a1,m1,a2,m2):
    return a1+m1*(((a2-a1)*pow(m1,-1,m2))%m2)

ok=True; ok_ctrl=True; ok_t1=True
for k,y in both_pp:
    s=y*(3*y-2)//4; root0=(y+2)//2; M=6
    def polyA(c): return c*c-c+s
    def phi(c,g): return g[0]+c*g[1]
    cA=hensel(y,k,M); cB=hensel(y,k+1,M)
    C=crt(cA,k**M,cB,(k+1)**M)
    ok &= (C-cA)%k**M==0 and (C-cB)%(k+1)**M==0
    ok &= polyA(C)%y**M==0 and (C-root0)%y==0
    # phi transfer identity, arbitrary gamma
    g=(12345,7)
    ok &= phi(C,g)-phi(cA,g)==(C-cA)*g[1]
    ok &= phi(1-C,g)-phi(1-cA,g)==-(C-cA)*g[1]  # conjRoot, r=1
    # synthetic aligned gamma: gamma.y=1, phi(cA)=phi(cB)=0 mod sides
    gx=crt(-cA,k**M,-cB,(k+1)**M); ga=(gx,1)
    ok &= phi(cA,ga)%k**M==0 and phi(cB,ga)%(k+1)**M==0
    ok &= phi(C,ga)%y**M==0
    # synthetic aligned-conj gamma
    gx2=crt(-(1-cA),k**M,-(1-cB),(k+1)**M); gb=(gx2,1)
    ok &= phi(1-cA,gb)%k**M==0 and phi(1-cB,gb)%(k+1)**M==0
    ok &= phi(1-C,gb)%y**M==0
    # t=1 model x=k: signs (+,-) at precision 2
    cA2=hensel(y,k,2); cB2=hensel(y,k+1,2)
    g1=((y-1)*k+(y-2)//2,1)
    ok_t1 &= phi(cA2,g1)%k**2==0 and phi(1-cB2,g1)%(k+1)**2==0
    # control: some x violates side dichotomy (no RawSol norm)
    viol=0
    for x in range(0,500):
        gx_=( (y-1)*x+(y-2)//2, 1)  # gammaElt shape y even
        if phi(cA2,gx_)%k**2!=0 and phi(1-cA2,gx_)%k**2!=0: viol+=1
    print(f"control_violations k={k} count={viol}/500")
    ok_ctrl &= viol>0
gate("crt_aligned_combine_numeric_M6", ok)
gate("t1_model_signs_ksplit", ok_t1)
gate("control_norm_load_bearing", ok_ctrl)

# repo / shard gates
def read(p): return (ROOT/p).read_text(errors="ignore")
bridge=read("h2_spectral_bridge_full.lean")
i=bridge.find("structure BridgeInputs"); seg=bridge[i:i+6000]
gate("fields6_present", all(f in seg for f in
     ["hg :","closed_small_assembly :","pronic_large_t :","closed_small_t :",
      "curve_A :","curve_B :"]))

DEPS=["quad_ideal_bridge.lean","small_bases_3_4_7.lean","hensel_split.lean",
 "qadic_aligned_jay.lean","h2_free_kills.lean","h2_trackB_engine.lean",
 "h2_trackB_ruleB.lean","h2_pronic_universal.lean",
 "drafts/lane125_8_pronic.lean","drafts/lane127_8_pronic.lean",
 "drafts/lane128_8_pronic.lean"]
def module_file(mod):
    p=mod.replace(".","/")+".lean"
    return p if (ROOT/p).exists() else None
# transitive imports of lane129
seen=set(); stack=["drafts/lane129_8_pronic.lean"]
edges=[]
while stack:
    f=stack.pop()
    if f in seen: continue
    seen.add(f)
    for line in read(f).splitlines():
        m=re.match(r"import\s+(\S+)",line)
        if m and not m.group(1).startswith("Mathlib"):
            dep=module_file(m.group(1))
            edges.append((dep,f))
            if dep: stack.append(dep)
print("transitive_files",sorted(seen))
print("import_edges",edges)
gate("deps_complete", seen==set(DEPS)|{"drafts/lane129_8_pronic.lean"})
order={d:i for i,d in enumerate(DEPS+["drafts/lane129_8_pronic.lean"])}
gate("deps_topological_order", all(order[d]<order[f] for d,f in edges if d))
ls=subprocess.run(["git","ls-files"]+DEPS,cwd=ROOT,capture_output=True,text=True).stdout
gate("deps_all_tracked_on_ref", ls.count(".lean")==len(DEPS))
head=subprocess.run(["git","rev-parse","--short","HEAD"],cwd=ROOT,
                    capture_output=True,text=True).stdout.strip()
print("head",head)

corpus="".join(read(f) for f in DEPS)
names=["h2_gamma_split_at_prime","crt_lift","hensel_lift","hensel_unique",
 "dvd_phi_iff_of_congr","isCoprime_pow_polyDerivA","mul_dvd_of_isCoprime",
 "rawsol_quad","aligned_false","pm_of_ksplit","pm_of_conj_ksplit",
 "false_of_pm","odd_t_of_pronic19_mod3","PronicOrientationDispatchHyp",
 "pronic_restated_of_dispatch","PronicRawSol","pronic19","gammaElt",
 "polyA","root0","conjRoot","phi","Nat.cast_pow"]
missing=[n for n in names if n not in corpus]
print("missing_names",missing)
gate("names_exist", not missing)

sh=read("drafts/lane129_8_pronic.lean")
sh128=read("drafts/lane128_8_pronic.lean")
code=re.sub(r"/-.*?-/","",sh,flags=re.S)
code="\n".join(l for l in code.splitlines() if not l.strip().startswith("--"))
gate("shard_no_sorry_native", not re.search(r"\b(sorry|native_decide|admit)\b",code))
gate("shard_imports_lane128_only",
     [l for l in sh.splitlines() if l.startswith("import")]==
     ["import drafts.lane128_8_pronic"])
print("axioms_prints",sh.count("#print axioms"))
gate("shard_axioms_ge6", sh.count("#print axioms")>=6)
for tok in ["crt_combine_two_int","aligned_combine_false","side_split_prime_power",
            "dispatch_prime_power_sides","pronic_inj","dispatch_r2",
            "PronicOrientationDispatch16Hyp","dispatch_of_dispatch16",
            "pronic_restated_of_dispatch16","pronic_r2_odd_false",
            "pronic_272_992_false"]:
    gate(f"shard_has_{tok}", tok in sh)
# dispatch conclusion shape: same ∀-root tokens as lane128 hyp
for tok in ["∀ CA0 : ℤ","∀ CB0 : ℤ","phi (conjRoot (k * (k + 1)) CB0)",
            "phi (conjRoot (k * (k + 1)) CA0)"]:
    print(tok,"lane128",sh128.count(tok),"lane129",sh.count(tok))
    gate(f"shape_token_{tok[:12]}", sh.count(tok)>=4 and sh128.count(tok)>=1)

print("RESULT lane129_8_pronic mirror fails=",fails)
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
