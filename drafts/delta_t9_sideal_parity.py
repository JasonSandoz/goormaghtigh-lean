#!/usr/bin/env python3
"""Route2a S-ideal parity counter, t9. NO heavy CAS.

Math: K=Q[z]/(z^17+4(z^16+...+1)), deg17, Branch A, B9=slack=2,
need delta_class<=2 (delta_unit=0 already). Ambient K(S,2) dim32
= S-ideal parity part (sum targets=24 prime ideals above
S=[2,3,71,131,9311,32939,548201]) + unit part fuCount=8.
A parity pattern is resolved if (a) explicit alpha witness
(alpha)=s*a^2 (ambient generators / D0=-z), or (b) killed by a
local obstruction row (norm + loc rows of localMatrix).
Patterns surviving ALL obstruction rows = ker(localMatrix),
dim=kerDim=4. Quotient by resolved D0 line: unresolved=3.
3 > B9=2 => Route2a as-is does NOT pay; need >=1 more explicit
alpha witness in ker, or 1 more independent obstruction row,
to reach unresolved<=2. Ceiling: counting only, GRH label whole,
delta_class NOT proved <=2 by this script.
"""
import json, sys, hashlib, copy
PATH="drafts/t9_selmer_fast_v3.json"; B9=2
def rank_kernel(M):
    M=[row[:] for row in M]; n=len(M[0]); piv=[]; r=0
    for c in range(n):
        p=next((i for i in range(r,len(M)) if M[i][c]),None)
        if p is None: continue
        M[r],M[p]=M[p],M[r]
        for i in range(len(M)):
            if i!=r and M[i][c]: M[i]=[a^b for a,b in zip(M[i],M[r])]
        piv.append(c); r+=1
    free=[c for c in range(n) if c not in piv]; ker=[]
    for f in free:
        v=[0]*n; v[f]=1
        for i,c in enumerate(piv): v[c]=M[i][f]
        ker.append(v)
    return len(piv),ker
def analyse(d):
    assert d["t"]==9 and d["degree"]==17 and d["slack"]==B9
    M=d["localMatrix"]; amb=d["ambientDim"]
    assert len(M)==amb and all(len(r)==amb for r in M)
    assert set(x for r in M for x in r)<={0,1}
    sideal=sum(d["targets"]); units=d["fuCount"]
    assert sideal+units==amb, (sideal,units,amb)
    assert len(d["ambientGeneratorCoeffs"])==amb  # alpha witnesses
    rank,ker=rank_kernel(M)
    assert amb-rank==d["kerDim"]==len(ker)
    # exported kernelBasis (32x4, column-major) lies in ker, independent
    kb=[[d["kernelBasis"][i][j] for i in range(amb)] for j in range(d["kerDim"])]
    for v in kb: assert all(sum(a*b for a,b in zip(r,v))%2==0 for r in M)
    assert rank_kernel(kb)[0]==d["kerDim"]
    d0=d["d0"]; assert any(d0)
    assert all(sum(a*b for a,b in zip(r,d0))%2==0 for r in M)  # D0 resolved alpha
    unresolved=d["kerDim"]-1  # quotient ker by D0 line
    return dict(amb=amb,sideal=sideal,units=units,rank=rank,ker=d["kerDim"],
                unresolved=unresolved,pays=int(unresolved<=B9),
                need=max(0,unresolved-B9))
def main():
    raw=open(PATH,'rb').read(); d=json.loads(raw); a=analyse(d)
    if "--self-test" in sys.argv:
        muts=0
        for fn in [lambda x: x["localMatrix"][0].__setitem__(0,x["localMatrix"][0][0]^1),
                   lambda x: x.__setitem__("d0",[0]*32),
                   lambda x: x.__setitem__("slack",3),
                   lambda x: x.__setitem__("targets",[8,1,3,5,3,1,2])]:
            m=copy.deepcopy(d)
            try: fn(m); analyse(m)
            except AssertionError: muts+=1
        assert muts==4, muts
        print(f"RESULT delta_t9_sideal_parity selftest=1 mutations_rejected={muts}")
    print(f"RESULT delta_t9_sideal_parity t=9 deg=17 ambient={a['amb']} "
          f"sideal_parity={a['sideal']} units={a['units']} rank={a['rank']} "
          f"kerDim={a['ker']} d0_resolved=1 unresolved={a['unresolved']} "
          f"B9={B9} pays={a['pays']} need_more_witnesses_or_rows={a['need']} "
          f"grh=1 delta_class_proved=0 sha256={hashlib.sha256(raw).hexdigest()[:12]}")
    return 0
if __name__=="__main__": sys.exit(main())
# Friction: export has no explicit S-ideal valuation matrix for ambient
# generators, so parity resolution counted via obstruction-row kernel
# quotient D0, not per-ideal (alpha)=s*a^2 verification. Rule: exporter
# v4 must emit idealParityMatrix (24 x ambient) so alpha witnesses are
# checked per S-ideal, not inferred. Measure: next artefact = that
# matrix + unresolved recomputed, 0 new parity sheets.
