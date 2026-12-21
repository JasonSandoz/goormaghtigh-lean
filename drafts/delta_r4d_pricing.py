#!/usr/bin/env python3
"""Price R4d (and R4c) from the R4b t9 certify-diag expiry.

Evidence (drafts/r4b_result.md, GHA 50850919084, slot.log):
  T=9 MODE=diag, inner cap 600s, EXIT:124, no RESULT, no cert.
  PHASE 1 prime bound 47,685,028; last passing p = 37,131,307 (77.87%),
  2267 passing-p lines, no bad prime in tested range, peak RSS ~26MB,
  single-core CPU-bound. bnfinit 130ms, clgp=2, fu=8 (tentative/GRH).
Prior local diag: 12,502,027/47,685,028 = 26.2% at cap600.

Ceiling: pricing only. R4d/R4c are Jason decisions, NOT authorised here.
Phase 2 (units) cost is unmeasured; every total below is a lower bound
plus an explicit Phase-2 sensitivity term. Nothing here pays
delta_class<=2 (t9 slack B=2), repairs cond1=0, or closes a leaf.
"""
from fractions import Fraction

BOUND = 47_685_028
REACHED = 37_131_307
CAP = 600
PRIOR_REACHED = 12_502_027  # local diag, same bound/cap

def main() -> int:
    frac = Fraction(REACHED, BOUND)
    assert abs(float(frac) - 0.7787) < 5e-4, frac
    rate = REACHED / CAP                      # p-units/s, endpoint-inferred
    remaining = BOUND - REACHED
    phase1_total = BOUND / rate
    phase1_more = remaining / rate
    prior_rate = PRIOR_REACHED / CAP
    speedup = rate / prior_rate
    print(f"R4b t9 diag: {REACHED}/{BOUND} = {100*float(frac):.2f}% at cap{CAP} EXIT:124")
    print(f"  rate={rate:,.0f} p-units/s (prior local {prior_rate:,.0f}, x{speedup:.2f} venue/CPU)")
    print(f"  remaining={remaining:,}  Phase1 more~{phase1_more:.0f}s  Phase1 total~{phase1_total:.0f}s (linear)")
    print("  caveat: endpoint rate only, no heartbeat; curvature unmeasured;")
    print("          bad prime in final 22.13% would change outcome, not price much.")
    print()
    print("R4c longer t9 (Jason cap decision): cap -> Phase1 headroom for Phase2")
    for cap in (900, 1200, 1800, 3600, 7200):
        head = cap - phase1_total
        verdict = "Phase1 not cleared" if head < 0 else f"Phase2 budget {head:.0f}s = {head/phase1_total:.2f}x Phase1"
        print(f"  cap{cap:5d}s ({cap/3600:.2f}h): {verdict}")
    print("  Reading: cap900 clears Phase1 with only ~129s for Phase2 (fragile);")
    print("  cap1800 tolerates Phase2 up to ~1.34x Phase1; cap3600 up to ~3.67x.")
    print("  Quotient=1 or full=1 => delta_class=0 at t9 (clgp[2] accounting")
    print("  re-derived); sigma/cond1 repair still separate. Success probability")
    print("  unquotable: Phase2 cost + bad-prime tail both unmeasured.")
    print()
    print("R4d t10 quotient cap900 (unattempted; full expired @900s; B=5,")
    print("  log10|d_K|=35.48 vs t9 ~30.7, cliff success <=25.9):")
    print("  No t10 Phase-1 bound/rate on record, so R4b rate does NOT price R4d")
    print("  directly. Illustrative only: IF t10 bound were k x t9 bound at same")
    print("  rate, Phase1 alone would take:")
    for k in (1, 2, 5, 10, 30):
        print(f"    k={k:2d}: ~{k*phase1_total:.0f}s Phase1 {'(>cap900)' if k*phase1_total > 900 else '(<cap900)'}")
    print("  Quotient=1 => delta_class=0 at t10, feeds sigma; cheapest such test")
    print("  in queue, cliff evidence says unlikely. Needs Jason waiver/reorder")
    print("  of 't9 diagnostic before production fields' (now satisfied: R4b")
    print("  reported) plus explicit authorisation. NOT authorised by this script.")
    print()
    print("Recommendation priced, not taken: R4c cap1800 GHA (30min) dominates")
    print("cap900 (Phase2-fragile) and cap3600 (2x cost, unmeasured need);")
    print("R4d cap900 in parallel on GHA is cheap optionality. Both Jason-gated.")
    print(f"RESULT delta_r4d_pricing r4b_frac={float(frac):.4f} rate={rate:.0f} "
          f"phase1_total_s={phase1_total:.0f} phase1_more_s={phase1_more:.0f} "
          f"speedup={speedup:.2f} authorised=0 delta_paid=0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
