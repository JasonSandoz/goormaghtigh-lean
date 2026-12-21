#!/usr/bin/env python3
"""Price R2 (Slot V coord-0) and R6 (GRH-conditional fallback).

Sources: drafts/delta_class_alternatives_after_routeA.md S1-S2/R6,
drafts/finish_delta.md, landed Slot V RESULTs (C7/C13/C19/t10/t15/t16).
Ceiling: pricing only. R2 expected s=0 everywhere; all s<=2 fields
(C13/C19/t16/t15) already landed expected shape, so remaining R2 is
S-unit identification debt, NOT delta_class staffing. R6 is a Jason
decision deferred to delta-exhaustion / pre-R3. Nothing authorised.
delta_unit^hi=0 all GRH fields; debt is delta_class^hi<=B alone.
GS numbers conditional on unproved 2-tower finiteness, always.
"""
# field, t, B, d_GS(cond), log10|dK|, slotV landed RESULT (rankV,kerVdim) or None
FIELDS = [
    ("C13",13,8,9,45.71,(32,13)), ("C19",19,9,10,82.64,(33,19)),
    ("t16",16,8,10,66.34,(40,16)), ("t15",15,7,9,60.06,(23,15)),
    ("t10",10,5,8,35.48,(29,10)), ("t17",17,7,10,71.72,None),
    ("t11",11,4,8,40.43,None), ("t14",14,5,9,55.76,None),
    ("t18",18,4,10,77.16,None), ("t9",9,2,8,30.64,None),
    ("t12",12,2,9,45.46,None),
]
CAP = 300          # frozen Slot V cap s/field
WALL = 35          # observed GHA wall s (t15/t10/t16 ~32-36s)

def c_alone(t,B):
    # smallest relation shave c excluding d=B+1: (B+1)^2 >= 4(B+1+t-c)
    d=B+1
    return max(0, d+t-(d*d)//4 if (d*d)%4==0 else d+t-(d*d-1)//4)

def main():
    print("R2 Slot V coord-0: alpha in kerV, coord_P2=0, alpha>0, Legendre -1 odd p in S_K")
    print(f"{'field':5} {'B':>2} {'dGS*':>4} {'s=dGS-B':>7} {'c_alone':>7} {'log10|dK|':>9}  SlotV")
    remaining=[]; paying_open=[]
    for name,t,B,dgs,ld,landed in FIELDS:
        s=dgs-B; c=c_alone(t,B)
        state=f"LANDED rankV={landed[0]} kerVdim={landed[1]} s=0" if landed else "owed (identification)"
        if not landed: remaining.append(name)
        if s<=2 and not landed: paying_open.append(name)
        print(f"{name:5} {B:>2} {dgs:>4} {s:>7} {c:>7} {ld:>9}  {state}")
    print("  *dGS conditional on unproved 2-tower finiteness")
    assert paying_open==[], paying_open  # all s<=2 landed expected
    print(f"R2 remaining {remaining}: {len(remaining)} fields x cap{CAP}s = {len(remaining)*CAP}s cap,")
    print(f"  expected wall ~{len(remaining)*WALL}s at observed {WALL}s/field (parallel GHA: ~{WALL}s).")
    print("  Payoff expected delta_paid=0: surprise needs s>=3 (t17) to s>=7 (t12)")
    print("  independent coord-0 Legendre-(-1) vectors; kerV larger than unit span")
    print("  would first force delta accounting re-derivation, not a quote.")
    print("  Value = S-unit identification owed before summing delta halves. Do it")
    print("  as identification, never sell as delta_class progress. u0/sign<0 = defect-stop.")
    print()
    print("R6 GRH-conditional fallback (Jason decision, defer default):")
    print(f"  Conditional surface: {len(FIELDS)} fields { [f[0] for f in FIELDS] },")
    print("  tightest B=2 (t9,t12); unconditional already t4,t5,t6,C7,t8.")
    print("  Machine cost 0. Cost is statement strength + LTS risk: hypothesis named")
    print("  in statement/leaf, labels shrink only as fields close, R3 = last slot.")
    print("  Options: (a) hold R3 until delta lands [default], (b) spend R3 with")
    print("  provenance disclosure, (c) conditional-statement reduction if LTS allows.")
    print("  Trigger: delta-exhaustion (R2 identification done + R4 priced/declined)")
    print("  or pre-R3, whichever first. Deciding now buys nothing; deciding after")
    print("  spending R3 is too late. Rank-bound delta<=B never de-conditions sigma;")
    print("  R6 surface includes cond2 rows until delta=0 total per field.")
    print()
    print("Recommendation priced, not taken: finish R2 identification in parallel")
    print("(~35s wall), keep R6 deferred, next real delta decision is R4 certify")
    print("spend (see delta_r4d_pricing.py) or new mathematics.")
    print(f"RESULT delta_class_routes r2_remaining={len(remaining)} r2_cap_s={len(remaining)*CAP} "
          f"r2_expected_wall_s={len(remaining)*WALL} r2_paying_open=0 "
          f"r6_fields={len(FIELDS)} r6_machine_s=0 authorised=0 delta_paid=0")
    return 0

if __name__=="__main__":
    raise SystemExit(main())
