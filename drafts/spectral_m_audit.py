#!/usr/bin/env python3
"""Spectral height M_t audit t=17,18,19. DELTA ONLY, audit, delta_paid=0.

Master (checked hg): F(t)*L <= C, L=log y,
F(t)=(S-2/3)t-7/6-R/(2t-1), S=0.73639967, R=3.40306633,
C=2.02 Branch A (t17,t18), C=2.35 Branch B (C19, y=20 mod36).
M_t=C/F(t) if F>0 else inf (no finite height bound from this shape).
Targets: Lean wheel single-file log y<=24.8, 64-shard <=29.0.
Local lift 12|y (Delta_loc>=2ln2+ln3=2.485) is NOT a free C
subtraction: C=2.02/2.35 already is the assembled constant; even
C->0 cannot bound L when F<=0. Priced as hypothetical anyway.
"""
import math
S,R=0.73639967,3.40306633
def F(t): return (S-2/3)*t-7/6-R/(2*t-1)
rows={17:(2.02,'A'),18:(2.02,'A'),19:(2.35,'B')}
for t,(C,br) in rows.items():
    f=F(t); M=C/f if f>0 else math.inf
    print(f"t={t} branch={br} F={f:+.5f} C={C} M={M:.2f} "
          f"F_needed_24.8={C/24.8:.5f} F_needed_29={C/29:.5f} "
          f"F_gap_29={C/29-f:+.5f} slope_gap_29={(C/29-f)/t:+.5f}")
    # hypothetical local-lift C subtraction (upper bound on benefit)
    for dl in (2.485,4.094):
        print(f"  hyp_C_minus_{dl}: M={(C-dl)/f if f>0 else math.inf:.2f} (C-dl={C-dl:.3f})")
assert F(17)<0 and F(18)<0 and F(19)>0
assert abs(2.35/F(19)-35.45)<0.1
print("RESULT spectral_m_audit M17=inf M18=inf M19=35.45 "
      "target24.8=0 target29=0 local_lift_closes=0 delta_paid=0 grh=1")
print("EXIT:0")
