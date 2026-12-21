#!/usr/bin/env python3
"""Coleman t7 (C7, Branch B) instance verifier, p=3.

Executable conjunction for the t7 slice, recomputed from landed bytes:
Stage-1 logD0 export (kernel_dim=11, gate A(2) mod3=1) + Stoll cond2
export (s=1, kerSigmaDim=0, cond2 vacuous/q-computed) + F3 disk table.
Ceiling whole: promoted_slice_modulo_theory only; Stage-1 D0-only,
saturation NOT certified, formal-log discharge fields owed, closes no
curve/leaf, delta_paid=0. t7 ambient unconditional (bnfcertify=1)
lends nothing to GRH neighbours. Gate is A(2)-mod3, not alpha0-unit;
j0 unused. RESULT required; mutations must reject.
Friction: bare promoted conflates slice vs fused Lean; fields name
strength separately. Root domain/disk table asserted, never assumed.
"""
import copy, hashlib, json, os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.dirname(HERE)
PINS={"drafts/coleman_t7_p3_logD0_export.json":"02a8a69115c52bb171e7f0158dd01a93877ec4a8eaff234e561b036a02d4701b",
"drafts/stoll_q_c7_export.json":"b8e14a1b2bda2cc58ced16288846b0c02fc3fd9bad7fb0cd7623e00752e656f3"}
class Refuse(Exception): pass
def check(g,c,d=""):
    if not c: raise Refuse(f"{g} {d}")
def load(rel):
    raw=open(os.path.join(ROOT,rel),"rb").read()
    check("pin:"+rel,hashlib.sha256(raw).hexdigest()==PINS[rel],"sha drift STOP")
    return json.loads(raw)
def rank_fp(rows,p):
    a=[[x%p for x in r] for r in rows]; rank=0
    for c in range(len(a[0]) if a else 0):
        piv=next((i for i in range(rank,len(a)) if a[i][c]),None)
        if piv is None: continue
        a[rank],a[piv]=a[piv],a[rank]; inv=pow(a[rank][c],-1,p)
        a[rank]=[x*inv%p for x in a[rank]]
        for i in range(len(a)):
            if i!=rank and a[i][c]:
                f=a[i][c]; a[i]=[(x-f*y)%p for x,y in zip(a[i],a[rank])]
        rank+=1
    return rank
def f_t(y,t=7): return 4*sum(y**i for i in range(2*t))-3
def verify(col,sto):
    check("t",col["t"]==7 and col["p"]==3 and col["genus"]==6 and col["nbasis"]==12)
    check("prec",col["prec"]==10 and col["guard"]==8)
    # F3 disks: f(0)=1 square, f(1)=53=2 nonsquare, f(-1)=-3=0 Weierstrass
    check("disks",(f_t(0),f_t(1),f_t(-1))==(1,53,-3))
    check("disks_mod3",[f_t(y)%3 for y in (0,1,2)]==[1,2,0])
    check("good_p3",7%3!=0)
    M=3**10; log=col["log_matrix_mod"][0]
    check("log_len",len(log)==12)
    rows=col["annihilator_rows_mod"]
    check("kernel",col["kernel_dim"]==11 and len(rows)==11)
    check("ortho",all(sum(a*b for a,b in zip(r,log))%M==0 for r in rows))
    check("ortho_flag",col["ortho_mod_ok"] is True)
    check("rank_mod3",rank_fp(rows,3)==11==col["row_span_rank_mod3"])
    g=col["gate_row"]
    check("gate",g["index"]==0 and g["coeffs_mod"]==rows[0]
          and g["A_full_mod3"]==1 and g["A_hol_mod3"]==1 and g["primitive_ok"])
    check("a2",col["A_full_pass_rows"]==11 and col["A_hol_pass_rows"]==6
          and sum(s["A_hol_mod3"]!=0 for s in col["a2_screen"])==6)
    check("minor",col["minor"]=={"rows":[0,1],"cols":[0,1],"det_mod":1})
    check("provenance","Stage-1 D0-only" in col["provenance"]
          and "saturation NOT certified" in col["provenance"])
    sig=sto["sigma"]
    check("stoll_cond2",sto["cond2"] is True and sto["cond2_excluded_in_Y"]==[])
    check("stoll_sigma",sig["kerSigmaDim"]==0 and len(sig["imSigmaBasis"])==1)
    check("stoll_branch",sto["header"]["branch"]=="B")
    return {"s":1,"kernel_dim":11,"gate":"A(2)-mod3:1","disks_F3":4,
            "zero_point_disks":0,"promoted_slice_modulo_theory":1,
            "lean_fused_ready":0,"closes":0,"delta_paid":0}
def main():
    col=load("drafts/coleman_t7_p3_logD0_export.json")
    sto=load("drafts/stoll_q_c7_export.json")
    r=verify(col,sto)
    # mutations
    muts=0
    for fn in [lambda m:m["gate_row"].__setitem__("A_full_mod3",0),
               lambda m:m["annihilator_rows_mod"][0].__setitem__(0,2),
               lambda m:m.__setitem__("kernel_dim",10)]:
        m=copy.deepcopy(col); fn(m)
        try: verify(m,sto)
        except Refuse: muts+=1
    m=copy.deepcopy(sto); m["cond2"]=False
    try: verify(col,m)
    except Refuse: muts+=1
    check("mutations",muts==4,f"{muts}/4")
    print("RESULT coleman_t7_instance t=7 p=3 genus=6 s=1 kernel_dim=11 "
          "gate=A(2)-mod3:1 disks_F3=4 zero_point_disks=0 ortho=1 rank_mod3=11 "
          "cond2=1 mutations_rejected=4 promoted_slice_modulo_theory=1 "
          "lean_fused_ready=0 closes=0 delta_paid=0 grh_ambient=0")
    return 0
if __name__=="__main__":
    try: sys.exit(main())
    except Refuse as e:
        print(f"RESULT coleman_t7_instance REFUSED {e} closes=0 delta_paid=0"); sys.exit(1)
