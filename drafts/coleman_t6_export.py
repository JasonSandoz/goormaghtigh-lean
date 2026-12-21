#!/usr/bin/env python3
"""Sage Coleman D0 exporter: Branch A t=6, p=5.

Tuple: t=6, p=5 (3|t so p=3 bad), genus g=5, kerDim=3=thr
zero slack, unconditional (bnfcertify=1), cond2=1 s=3.
Gate disks all 3 affine #C6(F5)=3: known (0,+-1), ramified (1,0).
One row: alpha0 unit AND (c0 unit OR polygon v5(c0)=1+A(1)=0 mod5;
GHA 50855159344 c0 functional vanishes mod5, polygon is live), never j0.
Stage-1 necessary-not-sufficient; closes nothing.
Consumer drafts/coleman_t6_validator.py --strict (v1 scalar c0).

Usage:
  python3 drafts/coleman_t6_export.py --self-test
  PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 \
    ~/miniforge3/envs/sage/bin/python drafts/coleman_t6_export.py --probe-endpoint
  PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
    ~/miniforge3/envs/sage/bin/python drafts/coleman_t6_export.py \
    --prec 10 --guard-prec 15 --internal-guard 8 \
    --out drafts/coleman_t6_p5_logD0_export.json
"""
import argparse, itertools, json, os, sys, time
from fractions import Fraction
T,P,G=6,5,5
KERDIM,THR=3,3
PROVENANCE="unconditional (bnfcertify=1); kerDim=3 = thr=3 zero slack; cond1=1 cond2=1 s=3 Stage-1 not true-Ann"
DEFAULT_OUT="drafts/coleman_t6_p5_logD0_export.json"

def g_coeffs(t=T):
    c=[4]*(2*t); c[0]-=3; return c
def poly_eval(c,x):
    o=0
    for a in reversed(c): o=o*x+a
    return o
def disks(t=T,p=P):
    g=g_coeffs(t); out=[]
    for y in range(p):
        gy=sum(c*y**i for i,c in enumerate(g))%p
        for w in range(p):
            if w*w%p==gy:
                out.append({"y_mod_p":y,"W_mod_p":w,"ramified":w==0,
                            "known":y==0 and w in (1,p-1)})
    return out
def monic_coeffs(t=T):
    d=2*t-1
    return [Fraction(1,4**(d+1))]+[Fraction(4)**(i-d) for i in range(1,d+1)]
def omega_factor(t,i): return Fraction(2)*Fraction(4)**(i+1-t)
def basis_factors(t=T):
    return [[omega_factor(t,i).numerator,omega_factor(t,i).denominator]
            for i in range(2*(t-1))]
def scaling_exponent(mv): return max(0,-int(mv))
def hensel_r(Kc):
    mod=P**Kc; g=g_coeffs(); gp=[i*c for i,c in enumerate(g)][1:]; r=1
    for _ in range(Kc+2):
        r=(r-poly_eval(g,r)*pow(poly_eval(gp,r)%mod,-1,mod))%mod
    assert poly_eval(g,r)%mod==0 and r%P==1 and poly_eval(gp,r)%P==4
    return r

def intersection_search(basis_rows,c0_mod5):
    d=len(basis_rows); assert len(c0_mod5)==d
    M=[[basis_rows[i][0]%P for i in range(d)]+[1],
       [c0_mod5[i]%P for i in range(d)]+[1]]
    piv=[]; row=0
    for col in range(d):
        sel=next((i for i in range(row,2) if M[i][col]%P),None)
        if sel is None: continue
        M[row],M[sel]=M[sel],M[row]
        inv=pow(M[row][col],-1,P); M[row]=[x*inv%P for x in M[row]]
        for i in range(2):
            if i!=row and M[i][col]%P:
                f=M[i][col]; M[i]=[(x-f*y)%P for x,y in zip(M[i],M[row])]
        piv.append(col); row+=1
        if row==2: break
    for i in range(2):
        if all(M[i][c]%P==0 for c in range(d)) and M[i][d]%P:
            return {"found":False,
                    "alpha0_functional_zero":all(r[0]%P==0 for r in basis_rows),
                    "c0_functional_zero":all(c%P==0 for c in c0_mod5)}
    coeffs=[0]*d
    for i,col in enumerate(piv): coeffs[col]=M[i][d]%P
    assert sum(coeffs[i]*basis_rows[i][0] for i in range(d))%P==1
    assert sum(coeffs[i]*c0_mod5[i] for i in range(d))%P==1
    return {"found":True,"coeffs_mod5":coeffs}

def vp5(n):
    n=abs(int(n)); v=0
    if n==0: return None
    while n%P==0: n//=P; v+=1
    return v

def polygon_search(basis_rows,c0_mod,prec):
    """Ramified-disk Newton polygon fallback: combo mod 5,
    alpha_0=1 mod 5, A(1)=0 mod 5 (A=sum alpha_j y^j, centre
    r=1 mod 5), v5(c0)=1. Then d1=2A(r)/g'(r) has v5>=1,
    higher odd terms v5>=e>=3 on disk (u=W in 5Z5), so
    F_alpha exact valuation 1 on ramified disk: no zero.
    GHA 50855159344: c0 functional vanishes mod 5 identically
    (per-row v5(c0)>=1), c0-unit impossible; polygon is gate."""
    d=len(basis_rows); mod=P**prec
    for combo in itertools.product(range(P),repeat=d):
        alpha=[sum(combo[i]*basis_rows[i][j] for i in range(d))%mod
               for j in range(G)]
        if alpha[0]%P!=1: continue
        if sum(alpha)%P!=0: continue
        c0=sum(combo[i]*c0_mod[i] for i in range(d))%mod
        if vp5(c0)==1:
            return {"found":True,"coeffs_mod5":list(combo),
                    "gate_kind":"c0-polygon-v1"}
    return {"found":False,"gate_kind":"c0-polygon-v1"}

def match_guard(primary_full,primary_c0,guard_full,guard_c0,coeffs,prec,guard_prec):
    """Match each primary basis row to unused guard row scaled by unit
    congruent mod 5^prec (full row); scale c0 same. Unit is a full
    5-adic unit determined from a unit entry, NOT just F_5 rep
    (guard rows may differ by 1+5k). Return guard combo
    (alpha_full_guard reps mod 5^guard_prec, c0_guard) or None."""
    mod=P**prec; gmod=P**guard_prec; used=set(); matched=[]
    for i,row in enumerate(primary_full):
        found=None
        for j,grow in enumerate(guard_full):
            if j in used: continue
            for k in range(2*G):
                if row[k]%P and grow[k]%P:
                    scale=row[k]*pow(grow[k]%mod,-1,mod)%mod
                    # lift scale to mod 5^guard_prec rep (same int)
                    if all((scale*grow[m]-row[m])%mod==0 for m in range(2*G)):
                        found=(j,scale)
                    break
            if found: break
        if not found: return None
        used.add(found[0]); matched.append(found)
    alpha=[sum(coeffs[i]*matched[i][1]*guard_full[matched[i][0]][k]
               for i in range(len(coeffs)))%gmod for k in range(2*G)]
    c0=sum(coeffs[i]*matched[i][1]*guard_c0[matched[i][0]]
           for i in range(len(coeffs)))%gmod
    # congruence sanity vs primary combo
    p_alpha=[sum(coeffs[i]*primary_full[i][k] for i in range(len(coeffs)))%mod
             for k in range(2*G)]
    p_c0=sum(coeffs[i]*primary_c0[i] for i in range(len(coeffs)))%mod
    if any((alpha[k]-p_alpha[k])%mod for k in range(2*G)) or (c0-p_c0)%mod:
        return None
    return alpha,c0,matched

def build_export(prec,guard_prec,internal_guard,sage_version,primary,guard):
    kernel=primary["kernel_full_mod"]; hol=[r[:G] for r in kernel]
    c0s=primary["kernel_basis_c0_mod"]; mod=P**prec
    ortho=all(sum(r[j]*primary["log_row_mod"][j] for j in range(2*G))%mod==0
              for r in kernel)
    inter=intersection_search(hol,[c%P for c in c0s])
    gate_kind="c0-unit"
    if not inter["found"]:
        inter=polygon_search(kernel,c0s,prec)
        gate_kind="c0-polygon-v1"
    if not inter["found"]:
        named=None; stable=False
        status="NOT_CERTIFIED_INTERSECTION_EMPTY"
    else:
        coeffs=inter["coeffs_mod5"]
        alpha_full=[sum(coeffs[i]*kernel[i][k] for i in range(len(kernel)))%mod
                    for k in range(2*G)]
        c0=sum(coeffs[i]*c0s[i] for i in range(len(kernel)))%mod
        m=match_guard(kernel,c0s,guard["kernel_full_mod"],
                      guard["kernel_basis_c0_mod"],coeffs,prec,guard_prec)
        stable=m is not None
        named={"alpha_hol":alpha_full[:G],"alpha_full":alpha_full,
               "alpha_hol_guard":(m[0][:G] if stable else None),
               "alpha_full_guard":(m[0] if stable else None),
               "c0":c0,"c0_guard":(m[1] if stable else None),
               "mode":"mod","K":prec,"combo_coeffs":coeffs,
               "gate_kind":gate_kind,
               "normalisation":("alpha_0 = c0 = 1 mod 5"
                                if gate_kind=="c0-unit" else
                                "alpha_0 = 1 mod 5, A(1)=0 mod 5, v5(c0)=1"),
               "guard_match":(m[2] if stable else None)}
        status=(("PASS_ALPHA0_UNIT_C0_UNIT" if gate_kind=="c0-unit"
                 else "PASS_ALPHA0_C0_POLYGON_V1")
                if stable else "UNCERTIFIED_GUARD_DRIFT")
    return {
      "schema":"coleman_branchA_t6_p5/v1",
      "schema_note":"validator-native v1 scalar c0 + additive v2 metadata; contract v2 dict-c0 deviation logged",
      "t":T,"p":P,"genus":G,"branch":"A","slice":"y = 0 mod 12",
      "model":"W^2 = g_6(y) = 4*R_12(y)-3, W=2x+1",
      "basis":"omega_j = y^j dy/W, j=0..9 full, holomorphic first 5",
      "basis_factor":basis_factors(),
      "known_points_yW":[[0,1],[0,-1],"inf"],
      "disks":disks(),
      "gate_disks":["known_y0_W1","known_y0_W-1","ramified_y1_W0"],
      "gate":"alpha0-unit+c0-unit-or-polygon-v1",
      "basepoint":"D0 desk (0,0) = (y,W)=(0,1); P*=(r,0), r=1 mod 5 Hensel root g_6(r)=0",
      "prec":prec,"guard_prec":guard_prec,"internal_guard":internal_guard,
      "sage_version":sage_version,
      "selmer":{"kerDim":KERDIM,"threshold":THR,"provenance":PROVENANCE,
                "log_pointer":"drafts/pari_20261219_t6_selmer_fast2.log",
                "certify_log_pointer":"drafts/pari_20261219_t6_certify.log"},
      "D0_log_row_mod":primary["log_row_mod"],
      "D0_log_scaling_exponent":scaling_exponent(primary["min_valuation"]),
      "D0_log_min_valuation":int(primary["min_valuation"]),
      "kernel_basis_full_mod":kernel,"kernel_basis_hol_mod":hol,
      "kernel_basis_c0_mod":c0s,"kernel_dim":len(kernel),
      "alpha0_mod5_per_basis_row":[r[0]%P for r in hol],
      "c0_mod5_per_basis_row":[c%P for c in c0s],
      "intersection":inter,"ortho_mod_ok":ortho,
      "named_gate_row":named,"gate_status":status,"guard_stable":stable,
      "membership":"Stage-1 D0-only until cond2/Route-B promotion; gate pass necessary-not-sufficient",
    }
def export_ok(e):
    return e["named_gate_row"] is not None and e["guard_stable"] and e["ortho_mod_ok"]

def padic_to_int_mod(a,prec):
    if a.valuation()<0:
        raise ValueError("negative-valuation entry reached export")
    try: return int(a.lift())%(P**prec)
    except Exception: return int(a)%(P**prec)

def compute_at_prec(H,Qp,prec,internal_guard,probe_only=False):
    prec_int=prec+internal_guard; K=Qp(P,prec_int); HK=H.change_ring(K)
    def pt(u,v): return HK(K(u)/4,K(2*v+1)/K(4)**T)
    r=hensel_r(prec_int); pstar=HK(K(r)/4,K(0))
    raw_c0=list(HK.coleman_integrals_on_basis(pt(0,0),pstar))
    assert len(raw_c0)==2*G
    I=[K(omega_factor(T,i).numerator)/K(omega_factor(T,i).denominator)*raw_c0[i]
       for i in range(G)]
    if probe_only:
        return {"c0_integral_valuations":[int(a.valuation()) for a in I],
                "r_mod":r}
    raw=list(HK.coleman_integrals_on_basis(pt(0,-1),pt(0,0)))
    assert len(raw)==2*G
    row=[K(omega_factor(T,i).numerator)/K(omega_factor(T,i).denominator)*raw[i]/2
         for i in range(2*G)]
    vals=[a.valuation() for a in row]
    if all(v>=prec_int-1 for v in vals):
        raise ValueError("D0 log row 0 to precision")
    mv=int(min(vals)); s=scaling_exponent(mv)
    log_row=[a*K(P)**int(s) for a in row]
    from sage.all import Matrix
    M=Matrix(K,1,2*G,log_row); kernel=[]; c0s=[]
    for vec in M.right_kernel().basis():
        mvr=int(min(a.valuation() for a in vec))
        vec=[a/K(P)**int(mvr) for a in vec]
        reps=[padic_to_int_mod(a,prec) for a in vec]
        kernel.append(reps)
        c0=sum(K(reps[j])*I[j] for j in range(G))
        c0s.append(padic_to_int_mod(c0,prec))
    return {"log_row_mod":[padic_to_int_mod(a,prec) for a in log_row],
            "min_valuation":mv,"kernel_full_mod":kernel,
            "kernel_basis_c0_mod":c0s}

def main(argv=None):
    ap=argparse.ArgumentParser()
    ap.add_argument("--prec",type=int,default=10)
    ap.add_argument("--guard-prec",type=int,default=15)
    ap.add_argument("--internal-guard",type=int,default=8)
    ap.add_argument("--out",default=DEFAULT_OUT)
    ap.add_argument("--self-test",action="store_true")
    ap.add_argument("--probe-endpoint",action="store_true")
    args=ap.parse_args(argv); t0=time.time()
    if args.self_test: return self_test()
    if not(args.guard_prec>args.prec>=1) or args.internal_guard<0:
        print("RESULT exit=2 bad_prec=1"); return 2
    if not args.probe_endpoint and os.path.exists(args.out):
        print("RESULT exit=2 out_exists=1"); return 2
    try:
        from sage.all import HyperellipticCurve,PolynomialRing,QQ,Qp
        from sage.version import version as sage_version
    except Exception as e:
        print(f"Sage missing (PATH/gap?): {type(e).__name__}: {e}")
        print("RESULT exit=2 sage=missing"); return 2
    R=PolynomialRing(QQ,"x"); x=R.gen(); coeffs=monic_coeffs()
    f=sum(QQ(c.numerator)/QQ(c.denominator)*x**i for i,c in enumerate(coeffs))
    H=HyperellipticCurve(f); assert H.genus()==G and f.is_monic()
    try:
        if args.probe_endpoint:
            pr=compute_at_prec(H,Qp,4,args.internal_guard,probe_only=True)
            print(pr)
            print(f"RESULT exit=0 t=6 p=5 probe_endpoint=1 vals={pr['c0_integral_valuations']} elapsed={time.time()-t0:.2f}")
            return 0
        primary=compute_at_prec(H,Qp,args.prec,args.internal_guard)
        print(f"prec={args.prec} kernel_dim={len(primary['kernel_full_mod'])} mv={primary['min_valuation']}")
        guard=compute_at_prec(H,Qp,args.guard_prec,args.internal_guard)
        print(f"guard_prec={args.guard_prec} kernel_dim={len(guard['kernel_full_mod'])}")
    except Exception as e:
        print(f"coleman failed: {type(e).__name__}: {e}")
        print("RESULT exit=1 gate=coleman"); return 1
    exp=build_export(args.prec,args.guard_prec,args.internal_guard,
                     str(sage_version),primary,guard)
    with open(args.out,"w") as fh: json.dump(exp,fh,indent=2)
    ok=export_ok(exp)
    print(f"RESULT exit={0 if ok else 1} t=6 p=5 gate=alpha0_unit+c0_unit "
          f"kernel_dim={exp['kernel_dim']} prec={args.prec} guard_prec={args.guard_prec} "
          f"stable={int(exp['guard_stable'])} ortho={int(exp['ortho_mod_ok'])} "
          f"status={exp['gate_status']} elapsed={time.time()-t0:.2f}")
    return 0 if ok else 1

def _has_j0(o):
    if isinstance(o,dict): return any("j0" in str(k).lower() or _has_j0(v) for k,v in o.items())
    if isinstance(o,list): return any(_has_j0(v) for v in o)
    return False
def self_test():
    assert [(d["y_mod_p"],d["W_mod_p"]) for d in disks()]==[(0,1),(0,4),(1,0)]
    coeffs=monic_coeffs(); assert coeffs[-1]==1 and len(coeffs)==12
    for u,v in ((0,0),(0,-1)):
        X,V=Fraction(u,4),Fraction(2*v+1,4**T)
        assert V*V==sum(coeffs[i]*X**i for i in range(len(coeffs)))
    assert all(n%P and d%P for n,d in basis_factors())
    r=hensel_r(6); assert r%5==1 and poly_eval(g_coeffs(),r)%5**6==0
    assert [scaling_exponent(m) for m in (-2,0,3)]==[2,0,0]
    # intersection found/empty
    assert intersection_search([[1,0,0,0,0],[0,1,0,0,0]],[0,1])["coeffs_mod5"]==[1,1]
    assert not intersection_search([[1,0,0,0,0]],[0])["found"]
    # synthetic export: kernel e0,e1; c0 0,1; log e2; guard rows scaled 2,3 (+5^prec)
    prec=2; mod=P**prec
    kernel=[[1]+[0]*9,[0,1]+[0]*8]
    primary={"log_row_mod":[0,0,1]+[0]*7,"min_valuation":-1,
             "kernel_full_mod":kernel,"kernel_basis_c0_mod":[0,1]}
    guard={"kernel_full_mod":[[2]+[0]*9,[0,3]+[0]*8],
           "kernel_basis_c0_mod":[0,3]}
    exp=build_export(prec,3,8,"synthetic",primary,guard)
    assert export_ok(exp) and not _has_j0(exp)
    assert exp["named_gate_row"]["alpha_hol"][0]%P==1
    assert exp["named_gate_row"]["c0"]%P==1
    assert exp["named_gate_row"]["combo_coeffs"]==[1,1]
    assert exp["D0_log_scaling_exponent"]==1
    # drift: guard row differs mod 5^prec under all units
    guard2={"kernel_full_mod":[[1,1]+[0]*8,[0,1]+[0]*8],
            "kernel_basis_c0_mod":[0,1]}
    exp2=build_export(prec,3,8,"synthetic",primary,guard2)
    assert not exp2["guard_stable"] and not export_ok(exp2)
    # empty intersection evidence
    primary3=dict(primary,kernel_basis_c0_mod=[0,0])
    exp3=build_export(prec,3,8,"synthetic",primary3,guard)
    assert exp3["named_gate_row"] is None
    # polygon shape (real GHA 50855159344 pattern)
    pbasis=[[1]+[0]*9,[0,0,0,1]+[0]*6]
    psel=polygon_search(pbasis,[5,10],3)
    assert psel["found"] and psel["coeffs_mod5"]==[1,4]
    assert not polygon_search(pbasis,[25,0],3)["found"]
    # guard unit 1+5k (not an F_5 rep) must match
    gm=match_guard([[1]+[0]*9],[5],[[6]+[0]*9],[30],[1],2,3)
    assert gm is not None and gm[0][0]%25==1 and gm[1]%25==5
    print("self-test disks/monic/factors/Hensel/intersection/guard-match-unit/drift/empty OK")
    print("RESULT exit=0 self_test=1"); return 0
if __name__=="__main__": sys.exit(main())
# Friction: p5 third ramified disk + scalar-c0 schema are non-mechanical
# t8 port deltas; endpoint D0->P* unobserved, probe first. Measure by
# probe RESULT + validator --strict, 0 new sheets.
