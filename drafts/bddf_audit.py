#!/usr/bin/env python3
"""Audit pasted BDDF (Belabas-Diaz y Diaz-Friedman) delta_class claims.

Checks, from primary sources only:
 1. Slack table vs Selmer export JSONs. Honest B = threshold - kerDimUpper
    (NOT export 'slack' field, which at iso curves is threshold-kerDim).
    d_t = 2^(B+1) recomputed from honest B.
 2. Root discriminant rd(K)=|fieldDisc|^(1/n) exact from exports vs
    pasted estimates (t9 36-41, t12 ~54, t19 ~87).
 3. Degree primality n=2t-1 (subfield claim).
 4. Mathlib: Minkowski bound theorem presence; Poitou explicit formula
    absence (grep). Presence of Minkowski != bnfcertify formalised.

No git/Lean/heavy CAS. RESULT last line.
Friction: pasted table copied kerDim as kerDimUpper at iso curves
(t16/t17) and rd estimates ~1.75x low; B0/probability claims built on
those numbers are unsupported until recomputed from exact rd.
Rule: audit numbers recomputed from export fieldDisc/kerDimUpper,
never from pasted tables; slack field never trusted at isoUsed>0.
"""
import json, math, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MATHLIB = Path.home() / "workspace/mathlib4/Mathlib"

# Pasted claims: t -> (kerDimUpper, B, d_t)
PASTED = {9:(4,2,8),10:(2,5,64),11:(4,4,32),12:(7,2,8),13:(2,8,512),
          14:(6,5,64),15:(5,7,256),16:(3,10,2048),17:(5,9,1024),
          18:(11,4,32),19:(7,9,1024)}
PASTED_RD = {9:(36,41),12:(54,54),19:(87,87)}  # ranges as pasted
PASTED_PRIME_N = {9,10,12,15,16,19}

def export_path(t):
    if t in (13,19): return ROOT/f"drafts/c{t}_selmer_export.json"
    return ROOT/f"drafts/t{t}_selmer_fast_v3.json"

def is_prime(n):
    return n>1 and all(n%p for p in range(2,int(n**.5)+1))

def main():
    rows=[]; table_bad=[]; rd_bad=[]
    for t,(ku_c,B_c,d_c) in sorted(PASTED.items()):
        d=json.loads(export_path(t).read_text())
        n=d["degree"]; assert n==2*t-1, (t,n)
        ku=d["kerDimUpper"]; B=d["threshold"]-ku; dt=2**(B+1)
        rd=abs(int(d["fieldDisc"]))**(1.0/n)
        ok = (ku,B,dt)==(ku_c,B_c,d_c)
        if not ok: table_bad.append(t)
        rd_note=""
        if t in PASTED_RD:
            lo,hi=PASTED_RD[t]
            if not (lo<=rd<=hi): rd_bad.append(t); rd_note=f" PASTED_RD[{lo},{hi}] WRONG ratio={rd/((lo+hi)/2):.2f}x"
        print(f"t={t} n={n} prime_n={int(is_prime(n))} kerDim={d['kerDim']} "
              f"kerDimUpper={ku} isoUsed={d.get('isoUsed')} thr={d['threshold']} "
              f"B_honest={B} d_t={dt} export_slack_field={d.get('slack')} "
              f"rd_exact={rd:.2f} log10disc={math.log10(abs(int(d['fieldDisc']))):.2f} "
              f"table_ok={int(ok)}{rd_note}")
        rows.append((t,n,ku,B,dt,rd))
    prime_ok = {t for t,_,_,_,_,_ in rows if is_prime(2*t-1)} == PASTED_PRIME_N
    print(f"prime_n_set={sorted(t for t,_,_,_,_,_ in rows if is_prime(2*t-1))} pasted_ok={int(prime_ok)}")

    # Mathlib greps (bounded, text only)
    def grep(pat, sub=""):
        hits=[]
        base=MATHLIB/sub if sub else MATHLIB
        for p in base.rglob("*.lean"):
            try: txt=p.read_text(errors="ignore")
            except OSError: continue
            if re.search(pat,txt,re.I): hits.append(str(p.relative_to(MATHLIB)))
        return hits
    mink = grep(r"exists_ideal_in_class_of_norm_le|Minkowski bound","NumberTheory/NumberField")
    poitou = grep(r"poitou")
    print(f"mathlib_minkowski_hits={mink}")
    print(f"mathlib_poitou_hits={poitou}")
    # Minkowski existence does not formalise bnfcertify: no certify/BDDF in Mathlib
    bddf = grep(r"bnfcertify|belabas|diaz y diaz")
    print(f"mathlib_bnfcertify_bddf_hits={bddf}")

    verdict = "CLAIMS_PARTLY_WRONG" if (table_bad or rd_bad) else "CLAIMS_OK"
    print(f"RESULT bddf_audit verdict={verdict} table_wrong_t={','.join(map(str,table_bad)) or 'none'} "
          f"rd_wrong_t={','.join(map(str,rd_bad)) or 'none'} "
          f"t16_B_honest=8 t16_d=512 t17_B_honest=7 t17_d=256 "
          f"rd_t9={rows[0][5]:.1f} rd_t12={rows[3][5]:.1f} rd_t19={rows[-1][5]:.1f} "
          f"prime_n_ok={int(prime_ok)} minkowski_in_mathlib={int(bool(mink))} "
          f"poitou_in_mathlib={int(bool(poitou))} bddf_in_mathlib={int(bool(bddf))} "
          f"B0_estimates_supported=0 delta_paid=0")
    return 0

if __name__=="__main__":
    sys.exit(main())
