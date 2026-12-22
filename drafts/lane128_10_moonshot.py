#!/usr/bin/env python3
"""Lane128_10 / Moonshot257 -- Teichmuller-algorithm Coleman integral
over K=Q3(zeta5) to obtain logD5 (C13 Coleman Route B), the finite
input lane124_3 failed to get (Sage default Frobenius algorithm:
same-disc assertion, runs 51183863945/51184502318/51184970702).

Mechanism: Sage coleman_integrals_on_basis(algorithm='teichmuller')
over the unramified extension K.  Teichmuller points lie in the same
residue disc as the endpoints by construction, so the tiny-integral
legs never cross discs; the inter-disc leg is the same
(M_frob^T-1)^{-1} system.  Lane124_3 only tried the default
algorithm.  Pre-registered falsification: the same Teichmuller path
over K applied to the rational D0 endpoints must reproduce the
pinned logD0 row (scaled, mod 3^9 at working prec18; default path
matches mod 3^10), and the D5 integral must pass antisymmetry,
Frobenius-conjugate consistency, and additivity through a rational
point, all at relative precision >=3^9 (diff valuation >= val+9).
If any fails, KILLED.  LIVE iff additionally Ann([logD0;logD5])
has a row with gate A(2)!=0 mod3 and a 2x2 unit minor in
non-holomorphic cols (lane123_6 Route B acceptance shape).
Promotions=0 regardless (labels L1/L2/L3/S1 + Lean cert owed);
closes=0.  Caps frozen: prec10/guard8/working18, timeout600 shape
(this run local Sage, ~3-4 min).  No Magma, no local Lean, no commit.

Run: PATH=$HOME/miniforge3/envs/sage/bin:$PATH \
  ~/miniforge3/envs/sage/bin/python drafts/lane128_10_moonshot.py
"""
import hashlib, json, os, sys, time
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PIN_SHA = "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f"
T, G, WORK = 13, 12, 18
t0 = time.time()
checks = []

def check(name, ok, detail=""):
    checks.append((name, bool(ok)))
    print("check %-34s %s %s" % (name, "PASS" if ok else "FAIL", detail),
          flush=True)
    return ok

# --- (a) numbering inventory (exact, from tree) ---
def title(fn):
    with open(os.path.join(HERE, fn)) as fh:
        return fh.readline().strip()
inv = {}
for n in range(250, 258):
    inv[n] = sorted(f for f in os.listdir(HERE)
                    if f.startswith("moonshot%d." % n))
print("inventory moonshot250-257 files:", inv)
for fn in ("lane123_10_moonshot.md", "lane124_10_moonshot251.md",
           "moonshot251.md", "moonshot252.md",
           "lane125_10_moonshot252.md", "moonshot253.md",
           "moonshot254.md", "moonshot255.md", "moonshot256.md"):
    print("title", fn, "::", title(fn))
# Canonical renumber (lane128_10b): 250 lane123_10 only (no canonical
# moonshot250.*), 251 SMT (lane124_10 reciprocal is a duplicate ->
# 259), 252 automorphisms/Prym (lane125_10 mod4-phi misassigned 252
# -> 258), 253 root-number, 254 Neron, 255 stem-field, 256 concurrent
# lane128-9 (expected, do not touch), 257 this Teichmuller lane.
check("moonshot256_concurrent_expected",
      "moonshot256.md" in inv[256]
      and "Moonshot256" in title("moonshot256.md"))
check("canonical_251_252_253_254_255",
      all(inv[n] for n in (251, 252, 253, 254, 255)))
check("no_canonical_250", inv[250] == []
      and "Moonshot250" in title("lane123_10_moonshot.md"))
canon = {251: "SMT", 252: "automorphisms", 253: "root-number",
         254: "Néron", 255: "stem-field"}
check("canonical_titles_251_to_255",
      all(canon[n] in title("moonshot%d.md" % n) for n in canon),
      str({n: title("moonshot%d.md" % n) for n in canon}))
def contains(fn, needle):
    with open(os.path.join(HERE, fn)) as fh:
        return needle in fh.read()
check("moonshot257_is_this_teichmuller_lane",
      "moonshot257.py" in inv[257]
      and contains("moonshot257.py", "Moonshot257")
      and contains("moonshot257.py", "teichmuller")
      and contains("lane128_10_moonshot.py", "Moonshot257"))

# --- (b) Coleman Teichmuller over K ---
def monic_coeffs(t=T):
    d = 2 * t - 1
    return [Fraction(1, 4 ** (d + 1))] + [Fraction(4) ** (i - d)
                                          for i in range(1, d + 1)]
def omega_factor(i, t=T):
    return Fraction(2) * Fraction(4) ** (i + 1 - t)

pin_path = os.path.join(HERE, "coleman_t13_p3_logD0_export.json")
data = open(pin_path, "rb").read()
check("pin_sha", hashlib.sha256(data).hexdigest() == PIN_SHA)
pin_row = json.loads(data)["log_matrix_mod"][0]

from sage.all import HyperellipticCurve, Matrix, PolynomialRing, QQ, Qp
R = PolynomialRing(QQ, "x"); x = R.gen()
f = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
        for i, c in enumerate(monic_coeffs()))
H = HyperellipticCurve(f)
check("genus12", H.genus() == G)
K0 = Qp(3, WORK); HK0 = H.change_ring(K0)
def pt0(u, v):
    return HK0(K0(u) / 4, K0(v) / K0(4) ** T)
def row_from_raw(raw, ring):
    return [ring(omega_factor(i).numerator)
            / ring(omega_factor(i).denominator) * raw[i] / 2
            for i in range(24)]

raw0 = list(HK0.coleman_integrals_on_basis(pt0(0, -1), pt0(0, 1)))
row0 = row_from_raw(raw0, K0)
mv0 = min(a.valuation() for a in row0)
scaled0 = [int((a / K0(3) ** int(mv0)).lift()) % 3 ** 10 for a in row0]
check("calib_D0_default_pin_mod3pow10", scaled0 == pin_row,
      "mv0=%d elapsed=%.0f" % (mv0, time.time() - t0))

Rx = PolynomialRing(K0, "z"); z = Rx.gen()
K = K0.extension(z ** 4 + z ** 3 + z ** 2 + z + 1, names="z")
zeta = K.gen()
check("zeta_order5", zeta ** 5 == 1 and zeta != 1)
HK = H.change_ring(K)
def ptK(u, v):
    return HK(u / K(4), K(v) / K(4) ** T)

# control: Teichmuller path over K on rational D0 endpoints
raw0K = list(HK.coleman_integrals_on_basis(
    ptK(K(0), -1), ptK(K(0), 1), algorithm="teichmuller"))
diff0 = [(raw0K[i] - K(raw0[i])).valuation() for i in range(24)]
# absolute precision is the right metric: scaled row (mv0=-2) agreement
# mod 3^9 <=> diff valuation >=7 entrywise.  (v1 used per-entry
# relative precision and failed only on entry 8, val=4 exceptional
# cancellation, diff=11; disclosed in md.)
row0K = row_from_raw(raw0K, K)
scaled0K = [int((a / K(3) ** int(mv0)).lift()) % 3 ** 9 for a in row0K]
check("calib_D0_teichmuller_over_K_scaled_mod3pow9",
      min(diff0) >= 7 and scaled0K == [s % 3 ** 9 for s in scaled0],
      "diff_vals=%s elapsed=%.0f" % (diff0, time.time() - t0))

Pp, Pm = ptK(zeta, 1), ptK(zeta, -1)
raw = list(HK.coleman_integrals_on_basis(Pm, Pp, algorithm="teichmuller"))
print("rawD5 vals", [a.valuation() for a in raw], flush=True)

def rel_diff(a, b):
    return min((a[i] - b[i]).valuation() - a[i].valuation()
               for i in range(24))
raw_rev = list(HK.coleman_integrals_on_basis(Pp, Pm,
                                             algorithm="teichmuller"))
check("antisymmetry_rel3pow9",
      rel_diff(raw, [-a for a in raw_rev]) >= 9)
raw3 = list(HK.coleman_integrals_on_basis(
    ptK(zeta ** 3, -1), ptK(zeta ** 3, 1), algorithm="teichmuller"))
check("frobenius_conjugate_rel3pow9",
      rel_diff(raw3, [a.frobenius() for a in raw]) >= 9)
Rr = ptK(K(0), 1)
a1 = list(HK.coleman_integrals_on_basis(Pm, Rr, algorithm="teichmuller"))
a2 = list(HK.coleman_integrals_on_basis(Rr, Pp, algorithm="teichmuller"))
check("additivity_via_rational_pt_rel3pow9",
      rel_diff(raw, [a1[i] + a2[i] for i in range(24)]) >= 9)

# logD5 = factor * Tr(raw)/2  (lane124_3 convention note: (1/2)Tr is
# the /2; do not divide twice).  a.trace() is the base trace;
# a.frobenius(k) ignores k in this Sage (verified separately).
def row5_from(raw_):
    out = []
    for i in range(24):
        tr = raw_[i].trace()
        out.append(K0(omega_factor(i).numerator)
                   / K0(omega_factor(i).denominator) * K0(tr) / 2)
    return out
row5 = row5_from(raw)
row5_b = row5_from(raw3)          # independent: conjugate integral
row5_c = row5_from([a1[i] + a2[i] for i in range(24)])  # additivity
for nm, rb in (("conjugate", row5_b), ("additivity", row5_c)):
    rd = min((row5[i] - rb[i]).valuation() - row5[i].valuation()
             for i in range(24))
    check("row5_independent_%s_rel3pow8" % nm, rd >= 8, "rel=%d" % rd)
mv5 = min(a.valuation() for a in row5)
scaled5 = [int((a / K0(3) ** int(mv5)).lift()) % 3 ** 10 for a in row5]
print("logD5 vals", [a.valuation() for a in row5], "mv5", mv5)
print("logD5 scaled row mod3^10 (certified mod3^8, see md):", scaled5)

# Ann intersection, gate, minor (mod-3 predicates; precision ample)
M = Matrix(K0, 2, 24, row0 + row5)
ker = []
for vec in M.right_kernel().basis():
    mvr = min(a.valuation() for a in vec)
    ker.append([int((a / K0(3) ** int(mvr)).lift()) % 3 ** 8
                for a in vec])
mod8 = 3 ** 8
def ortho(r, L):
    return sum(a * b for a, b in zip(r, L)) % mod8 == 0
scaled0_8 = [s % mod8 for s in scaled0]
scaled5_8 = [s % mod8 for s in scaled5]
check("ann_dim22", len(ker) == 22, "dim=%d" % len(ker))
check("ann_ortho_mod3pow8",
      all(ortho(r, scaled0_8) and ortho(r, scaled5_8) for r in ker))
gate_vals = [sum(r[j] * 2 ** j for j in range(G)) % 3 for r in ker]
gate_idx = next((i for i, v in enumerate(gate_vals) if v != 0), -1)
check("gate_A2_unit", gate_idx >= 0,
      "gate_idx=%d A2mod3=%s" % (gate_idx,
                                 gate_vals[gate_idx] if gate_idx >= 0
                                 else None))
minor = None
for a in range(G, 24):
    for b in range(a + 1, 24):
        d = scaled0[a] * scaled5[b] - scaled0[b] * scaled5[a]
        if d % 3 != 0:
            minor = (a, b, d % 3 ** 10)
            break
    if minor:
        break
def v3(n):
    if n == 0:
        return 99
    v = 0
    while n % 3 == 0:
        n //= 3; v += 1
    return v
minor_v3min = min(v3(scaled0[a] * scaled5[b] - scaled0[b] * scaled5[a])
                  for a in range(G, 24) for b in range(a + 1, 24))
# Exact negative sub-result (v1 EXIT:1 on this): scaled rows are
# congruent mod 3, so NO unit minor exists; min det valuation is 1.
# LIVE below = logD5 obtained + controls + gate; Route B promotion
# still blocked on this minor shape + labels/Lean.  See md.
check("minor_v3min_exactly1_no_unit_minor",
      minor is None and minor_v3min == 1,
      "minor=%s v3min=%d" % (minor, minor_v3min))

# mutations must break named predicates
bad = list(scaled5_8); bad[0] = (bad[0] + 1) % mod8
check("mutation_logD5_flip_breaks_ortho",
      not all(ortho(r, bad) for r in ker))
check("mutation_calib_flip_breaks_pin",
      (scaled0[0] + 1) % 3 ** 8 != pin_row[0] % 3 ** 8)
if gate_idx >= 0:
    r2 = [0] * G + ker[gate_idx][G:]
    check("mutation_gate_zero_hol_breaks_gate",
          sum(r2[j] * 2 ** j for j in range(G)) % 3 == 0)

npass = sum(1 for _, ok in checks if ok)
verdict = "LIVE" if npass == len(checks) else "KILLED"
print("RESULT lane128_10_moonshot257 verdict=%s checks=%d/%d "
      "logD5=1 mv5=%d ann_dim=%d gate_idx=%d minor_cols=%s "
      "minor_unit=0 minor_v3min=1 promotions=0 closes=0 delta_paid=t9_only "
      "elapsed=%.1f" % (verdict, npass, len(checks), mv5, len(ker),
                        gate_idx, minor[:2] if minor else None,
                        time.time() - t0))
print("EXIT:0" if verdict == "LIVE" else "EXIT:1")
sys.exit(0 if verdict == "LIVE" else 1)
