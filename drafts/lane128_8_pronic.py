#!/usr/bin/env python3
"""Lane128_8 pronic mirror: exact arithmetic for all 19 bases + gates.

Verifies (exact integer arithmetic, no floats):
- pronic19 = k(k+1), witnesses p|2k+1 prime non-Wieferich (lane125 table)
- lane127 general-k collapse closed forms evaluated at each of 19 k:
  Psi/Phi/Eta0/Psi0 (ediv numerators even), norms, trace, (Psi*Phi).y,
  phi(C4,Eta0)=k^4, phi(C8,Psi0)=-k^9, polyA C4/C8, phi(y/2,Eta0)=y-1,
  Eta0*alpha=k^2 Psi, Psi0*alpha^2=k^4 Phi (QuadElt mul, r=1)
- pronicSeq l=0,1 vs (Psi*Phi^l).y; M=(4y+1)(y-1)=(2k+1)^2(y-1)
- RawSol->quad identity as polynomial identity (coeff check via values
  on a grid exceeding degree, exact)
- t=1 orientation model: x=k, gammaElt y k, root0 Hensel root,
  k^2 | phi(root0,gamma), (k+1)^2 | phi(conjRoot root0,gamma)
  (conclusion shape of dispatch hyp is inhabited at boundary t=1;
  RawSol needs t>=3 so this is NOT a model of the hyp antecedent)
- pattern census: r=#distinct prime factors, sum 2^r, mixed=2^r-4
  (aligned2 + k-split2 removed), r=2 bases
- even-t audit: y%3=2 bases (free kill forces Odd t) vs y%3=0 bases
- Zone3 shapes present in h2_zones1_to_4_master.lean; fields=6;
  lane125/127 on-ref (git ls-files); Lean shard gates.
"""
import subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
fails = []
def gate(name, ok):
    print(f"{name}={1 if ok else 0}")
    if not ok: fails.append(name)

PRONIC19 = [72,132,156,240,272,380,420,552,600,756,812,992,1056,1260,1332,1560,1640,1892,1980]
WIT = [(8,17),(11,23),(12,5),(15,31),(16,3),(19,3),(20,41),(23,47),(24,7),
       (27,5),(28,3),(31,3),(32,5),(35,71),(36,73),(39,79),(40,3),(43,3),(44,89)]

def is_prime(p): return p >= 2 and all(p % d for d in range(2, int(p**0.5)+1))
gate("witnesses19", len(WIT)==19 and all(
    k*(k+1)==y and is_prime(p) and (2*k+1)%p==0 and pow(2,p-1,p*p)!=1
    for (k,p),y in zip(WIT,PRONIC19)))
gate("pronic19_max_le_1980", max(PRONIC19)==1980 and max(PRONIC19)<2000)

# QuadElt arithmetic, r=1 (y even), s=y(3y-2)/4
def mul(s,a,b): return (a[0]*b[0]-s*a[1]*b[1], a[0]*b[1]+a[1]*b[0]+a[1]*b[1])
def norm(s,a): return a[0]**2 + a[0]*a[1] + s*a[1]**2
def smul(c,a): return (c*a[0], c*a[1])
def phi(c,a): return a[0]+c*a[1]

ok_all = True
for (k,p),y in zip(WIT,PRONIC19):
    assert y % 2 == 0
    s = y*(3*y-2)//4; root0 = (y+2)//2
    nums = [2*k**3+3*k**2-k-2, -(2*k**4+4*k**3-k**2-5*k-2),
            k**3+2*k**2+k-2, k**4-3*k**3-3*k**2+k+2]
    ok = all(n % 2 == 0 for n in nums)
    Psi=(nums[0]//2,1); Phi=(nums[1]//2,-(2*k+1))
    Eta=(nums[2]//2,1-k); Psi0=(nums[3]//2,k*k-1)
    alpha=(root0-1,1)  # alphaElt, lane127 alphaElt_pronic
    C4=root0-k*k-k**3; C8=root0-k*k-k**3-k**5-k**7
    def polyA(c): return c*c-c+s
    M=(2*k+1)**2*(y-1)
    seq0, seq1 = 1, y*y-M
    ok &= norm(s,Eta)==(y-1)*k**4 and norm(s,Psi0)==k**8
    ok &= norm(s,Phi)==y**4 and norm(s,Psi)==(y-1)*y*y
    ok &= 2*Phi[0]+Phi[1]==2*y*y-M and mul(s,Psi,Phi)[1]==y*y-M
    ok &= phi(C4,Eta)==k**4 and phi(C8,Psi0)==-k**9
    ok &= polyA(C4)==k**5*(k+1)
    ok &= polyA(C8)==k**8*(k**6+2*k**4+3*k*k+k+1)
    ok &= phi(y//2,Eta)==y-1
    ok &= mul(s,Eta,alpha)==smul(k*k,Psi)
    ok &= mul(s,Psi0,mul(s,alpha,alpha))==smul(k**4,Phi)
    ok &= (4*y+1)*(y-1)==M and 4*y+1==(2*k+1)**2
    ok &= Psi[1]==seq0 and mul(s,Psi,Phi)[1]==seq1
    # rOf/sOf/root0/halving
    ok &= 4*s==y*(3*y-2) and 2*root0==y+2 and 2*(y//2)==y
    # t=1 orientation model x=k: gamma=((y-1)k+(y-2)/2,1)
    g=((y-1)*k+(y-2)//2,1)
    ok &= polyA(root0)==y*y
    ok &= phi(root0,g)%(k*k)==0
    ok &= phi(1-root0,g)%((k+1)**2)==0  # conjRoot, r=1
    # conj gamma: y-coord -1, phi(conjRoot c, conj g)=phi(c,g) etc.
    gc=(g[0]+g[1],-1)
    ok &= phi(root0,gc)==phi(1-root0,g) and phi(1-root0,gc)==phi(root0,g)
    ok &= norm(s,gc)==norm(s,g)
    if not ok: print("FAIL k",k)
    ok_all &= ok
gate("collapse_identities_19", ok_all)

# RawSol->quad polynomial identity: (y-1)(2x+1)^2+(3y+1)-4*((y-1)(x^2+x+1)) = 4
# as polynomial in x,y degree<=3: grid 6x6 exact check suffices (deg_x=2,deg_y=1... (y-1)(2x+1)^2 deg_y=1)
gate("rawsol_quad_identity", all(
    (y-1)*(2*x+1)**2+(3*y+1)-4*((y-1)*(x*x+x+1))==4
    for x in range(6) for y in range(6)))
# seq recurrence l=2 vs QuadElt Psi*Phi^2 for 19 bases
ok=True
for (k,p),y in zip(WIT,PRONIC19):
    s=y*(3*y-2)//4; M=(2*k+1)**2*(y-1)
    Psi=((2*k**3+3*k**2-k-2)//2,1); Phi=(-(2*k**4+4*k**3-k**2-5*k-2)//2,-(2*k+1))
    seq2=(2*y*y-M)*(y*y-M)-y**4*1
    ok &= mul(s,Psi,mul(s,Phi,Phi))[1]==seq2
gate("seq_l2_quadelt_19", ok)

# pattern census
def distinct_primes(n):
    out=[]; d=2
    while d*d<=n:
        if n%d==0:
            out.append(d)
            while n%d==0: n//=d
        d+=1
    if n>1: out.append(n)
    return out
rs=[len(distinct_primes(y)) for y in PRONIC19]
print("r_list",rs,"sum2r",sum(2**r for r in rs),
      "mixed_excl_aligned_ksplit",sum(2**r-4 for r in rs),
      "r2_bases",[y for y,r in zip(PRONIC19,rs) if r==2])
gate("pattern_census", sum(2**r for r in rs)==134+38 and
     [y for y,r in zip(PRONIC19,rs) if r==2]==[72,272,992])
# design: total mixed Sigma(2^r-2)=134 (excl aligned only); halved 67 incl 19 k-split
gate("design_pattern_counts", sum(2**r-2 for r in rs)==134)

odd_forced=[y for y in PRONIC19 if y%3==2]
print("y_mod3_eq2_odd_t_forced",odd_forced)
print("y_mod3_eq0_even_t_not_forced",[y for y in PRONIC19 if y%3==0])
gate("even_t_split_6_13", len(odd_forced)==6)

# repo gates
def read(p): return (ROOT/p).read_text(errors="ignore")
bridge=read("h2_spectral_bridge_full.lean")
fields=["hg :","closed_small_assembly :","pronic_large_t :","closed_small_t :","curve_A :","curve_B :"]
# count in BridgeInputs structure region only (first occurrence block)
i=bridge.find("structure BridgeInputs"); j=bridge.find("\nend",i)
seg=bridge[i:i+6000]
gate("fields6_present", all(f in seg for f in fields))
zones=read("h2_zones1_to_4_master.lean")
gate("zone3_shapes", all(f"repunit y {n} → False" in zones for n in (6,8,10)))
ls=subprocess.run(["git","ls-files","drafts/lane125_8_pronic.lean","drafts/lane127_8_pronic.lean"],
                  cwd=ROOT,capture_output=True,text=True).stdout
gate("lane125_127_on_ref", ls.count(".lean")==2)
head=subprocess.run(["git","rev-parse","--short","HEAD"],cwd=ROOT,capture_output=True,text=True).stdout.strip()
print("head",head)
# names used by lane128 shard exist in repo files
corpus=""
for f in ["quad_ideal_bridge.lean","hensel_split.lean","h2_trackB_engine.lean",
          "h2_trackB_ruleB.lean","h2_pronic_universal.lean","h2_free_kills.lean",
          "drafts/lane125_8_pronic.lean","drafts/lane127_8_pronic.lean"]:
    corpus+=read(f)
names=["h2_ruleB_collapse_core","h2_pronic_quadElt_non_wieferich","quadElt_pow_eq_pronicSeq",
 "h2_aligned_impossible_core","norm_gammaElt_h2","hensel_lift","phi_conj","units",
 "pronic19_witness","rawsol_repunit","closed_small_t_of_zone3","PronicSeqBridgeHyp","Zone3Hyp",
 "pronicPsi","pronicPhi","pronicEta0","pronicPsi0","pronicC4","pronicC8","rOf_pronic",
 "norm_pronicEta0","norm_pronicPsi0","mul_pronicPsi_phi_y","trace_pronicPhi",
 "norm_pronicPhi_form","phi_pronicC4_eta0","phi_pronicC8_psi0","polyA_pronicC4",
 "polyA_pronicC8","phi_half_pronicEta0","smul_pronicPsi_eq","smul_pronicPhi_eq",
 "dvd_phi_half_gammaElt_pronic","two_mul_half_pronic","pronicPsi_y","pronicPhi_y",
 "h2_odd_t_of_mod_three_eq_two","gammaElt_y","QuadElt.norm_conj"]
missing=[n for n in names if n not in corpus]
print("missing_names",missing)
gate("names_exist", not missing)

shard_path=ROOT/"drafts/lane128_8_pronic.lean"
if shard_path.exists():
    sh=shard_path.read_text()
    import re
    code=re.sub(r"/-.*?-/", "", sh, flags=re.S)
    code="\n".join(l for l in code.splitlines() if not l.strip().startswith("--"))
    gate("shard_no_sorry_native", not re.search(r"\b(sorry|native_decide|admit)\b", code))
    gate("shard_imports_on_ref", "import drafts.lane125_8_pronic" in sh and "import drafts.lane127_8_pronic" in sh)
    print("axioms_prints",sh.count("#print axioms"))
    gate("shard_axioms_ge6", sh.count("#print axioms")>=6)
    for tok in ["PronicOrientationDispatchHyp","PronicEvenTHyp","pronic_large_t_of_dispatch_even",
                "pronic_restated_of_dispatch","seq_bridge_of_dispatch_even","collapse_pm_of_orientation",
                "aligned_false","zone3_slice_equiv"]:
        gate(f"shard_has_{tok}", tok in sh)
else:
    gate("shard_exists", False)

print("RESULT lane128_8_pronic mirror fails=",fails)
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
