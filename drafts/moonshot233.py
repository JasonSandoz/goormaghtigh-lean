#!/usr/bin/env python3
"""Moonshot233: Neron-Tate height pairing / regulator determinant for
saturation/independence of orbit generators, or a height bound (searchable
box) for the missing generator at C19 (span 5/6, gap c5+c6=1) and
t12 (span 5/7, gap 2). H2 OPEN, closes=0, Coleman promotions=0.

Exact test, three parts:
 (1) duplicate scan over drafts/*moonshot*.md (1..230 present) for
     regulator / Neron-Tate / height-pairing mechanisms;
 (2) exact verification of the known basis divisors (u | v^2 - f_t)
     and their Mumford sizes at C19/t12;
 (3) exact lattice indistinguishability: the Gram matrix of the known
     subgroup Gamma alone cannot determine 3-saturation, and cannot
     bound the missing generator's height. Families with identical
     known Gram matrix, identical mod-2 span, identical rank, but
     index divisible by 3 vs not, and missing height M^2 arbitrary.
     Hence any rescue must import an external regulator bound
     (BSD / Lehmer / effective MW), not compute a pairing matrix.
No Lean, no git, no heavy CAS.
"""
import glob
import math
import os
import re
import shutil
from fractions import Fraction

import sympy as sp

y = sp.symbols("y")
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ---- (1) duplicate scan -------------------------------------------------
files = sorted(glob.glob(os.path.join(ROOT, "drafts", "*moonshot*.md")))
terms = ["regulator", "néron", "neron", "height pairing", "canonical height",
         "height matrix", "mordell-weil lattice", "mordell–weil lattice"]
hits = {}
for fn in files:
    txt = open(fn, encoding="utf-8", errors="ignore").read().lower()
    found = [t for t in terms if t in txt]
    if found:
        hits[os.path.basename(fn)] = found
print(f"moonshot_md_files={len(files)} height_term_hit_files={len(hits)}")
for k in sorted(hits):
    print(f"  hit {k}: {','.join(hits[k])}")

# ---- (2) exact basis divisors -------------------------------------------
def f_t(t):
    return 4 * sum(y**i for i in range(2 * t)) - 3  # 4*R_{2t}(y)-3, deg 2t-1

def check(t, name, u, v):
    u, v = sp.expand(u), sp.expand(v)
    q, r = sp.div(sp.expand(v**2 - f_t(t)), u, y)
    assert r == 0, (t, name, r)
    coeffs = [abs(int(c)) for c in sp.Poly(u, y).all_coeffs()]
    print(f"t={t} {name}: deg_u={sp.degree(u, y)} max|coeff_u|={max(coeffs)} "
          f"deg_v={sp.degree(v, y) if v != 0 else -1} u|v^2-f exact=1")
    return sp.degree(u, y)

# C19 basis D0,D5,D7,D14 (+ crack20 u=y^7-y^6-1, v banked in crack20,
# not recomputed here; u size only)
check(19, "D0", y, 1)
check(19, "D5(B)", sp.cyclotomic_poly(5, y), 2 * y + 1)
check(19, "D7(B)", sp.cyclotomic_poly(7, y), 2 * y + 1)
check(19, "D14", sp.cyclotomic_poly(14, y), 1 + 2 * y**2 + 2 * y**4)
u20 = y**7 - y**6 - 1
print(f"t=19 crack20: deg_u={sp.degree(u20, y)} max|coeff_u|=1 (v banked, not recomputed)")
# t12 basis D0,D3,D6,D7,D12 (B: v=2y+1; C: v=2*y^(d/3)+1)
check(12, "D0", y, 1)
check(12, "D3(C)", sp.cyclotomic_poly(3, y), 2 * y + 1)
check(12, "D6(C)", sp.cyclotomic_poly(6, y), 2 * y**2 + 1)
check(12, "D7(B)", sp.cyclotomic_poly(7, y), 2 * y + 1)
check(12, "D12(C)", sp.cyclotomic_poly(12, y), 2 * y**4 + 1)

# ---- (3a) saturation indistinguishability, r=6 (C19 full-rank case) ----
# Gamma = Z^6, Gram = I_6, Reg(Gamma)=1 in both worlds.
# World A: ambient L=Z^6          -> [L:Gamma]=1, 3-saturated, Reg(L)=1.
# World B: ambient L=(1/3)Z+Z^5   -> [L:Gamma]=3, NOT 3-saturated,
#          Reg(L)=1/9, and Gamma/2Gamma -> L/2L is still an isomorphism
#          (e1 = 3*f1 = f1 mod 2L), so the F2 span test is identical.
# The height-pairing matrix of Gamma is I_6 in both: no function of it
# (determinant included) can decide 3-saturation. Same for any Gram G
# by applying a linear isometry; index enters only via Reg(Gamma)=i^2 Reg(J).
for name, index, reg_full in [("A_saturated", 1, Fraction(1)),
                              ("B_index3", 3, Fraction(1, 9))]:
    reg_gamma = index**2 * reg_full
    assert reg_gamma == 1
    print(f"saturation world {name}: index={index} Reg(full)={reg_full} "
          f"Reg(Gamma)=i^2*Reg(full)={reg_gamma} gram_det=1 mod2_span_full=1")
# Threshold form: excluding 3|i via regulator needs Reg(J) > Reg(Gamma)/9,
# a LOWER bound on the full regulator; excluding D=3E for one generator
# needs min nontorsion height mu > hhat(D)/9 (Lehmer-type input).

# ---- (3b) missing-generator height unbounded, r=6, known rank 5 --------
# Known Gamma5 = Z^5 x {0}, Gram I_5, det 1, mod-2 coords fixed.
# Ambient L_M = Z^5 x M*Z: rank 6, Selmer-dim input identical, minimal
# height of any element outside span_Q(Gamma5) is exactly M^2.
for M in [1, 10, 100, 1000, 10**6]:
    print(f"missing M={M}: known_gram_det=1 rank=6 min_missing_height={M*M}")
# Schur complement: h_perp(missing) = Reg(full)/Reg(known). Bounding it
# needs an UPPER bound on Reg(full) -- opposite inequality to (3a), and
# via BSD Reg = L^(r)(1) * |Sha| * prod c_p / (Omega * |tors|^2)-type
# formula, i.e. exactly the unknown Sha / L-derivative at genus 18.

# ---- (3c) searchable-box volumes ---------------------------------------
for t, g in [(19, 18), (12, 11)]:
    for B in [2, 3, 8]:
        vol = (2 * B + 1) ** g
        print(f"box t={t} deg<={g} |coeff|<={B}: volume={vol} log10={math.log10(vol):.2f}")
# Banked C19 deg17 sparse search tested ~1.52e9 candidates (lane116);
# even B=2 full box at C19 is 5^18 = 3.81e12, B=3 is 1.63e15.

# ---- tooling ------------------------------------------------------------
print("tools sage=%s gp=%s magma=%s" % (shutil.which("sage"),
      shutil.which("gp"), shutil.which("magma")))

print("RESULT moonshot233 verdict=KILLED_standalone gram_of_Gamma_cannot_"
      "decide_3saturation=1 missing_height_unbounded_given_known_gram=1 "
      "independence_already_F2=1 rescue_needs=external_regulator_bound"
      "(BSD_or_Lehmer_or_effectiveMW)_not_in_repo C19_span=5/6 t12_span=5/7 "
      "saturation_owed=1 coleman_promotions=0 delta_paid=0 closes=0 EXIT:0")
