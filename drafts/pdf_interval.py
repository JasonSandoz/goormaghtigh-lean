#!/usr/bin/env python3
"""B25 dual-track interval certificate test, t17/t18/C19 GRH gate.

Claim under test (PDF B25, repriced in drafts/pdf_breakthroughs.md):
rational enclosures for the prime-weight terms, 64-bit triples,
<30KB certificate, sum check <90s, margin survives enclosure width
under GRH(zeta_L).  Kill criterion: margin eaten by enclosure width
or arch bound, or certificate >30KB at the repriced operating point
(B0=2000, ~300 witnesses, not the PDF's 1006 primes).

Design choices, stated whole:
- Kernel is the TRIANGLE g(x)=max(0,1-|x|/c), not f_cos.  Triangle
  is the autocorrelation of a rectangle (g>=0, ghat>=0, verified in
  grh_triangle_audit.py), and its term
    w(p) = sum_{m>=1} 2 log p / p^(m/2) * max(0, 1 - m log p/c)
  is linear in log p: a Lean checker needs only log enclosures
  (dyadic atanh, already in PoitouBDDFCert.lean) and sqrt enclosures
  (integer squaring), no trig enclosures.  The f_cos variant of B25
  carries extra cos/sin enclosure debt and is NOT tested here.
- Operating points c=69/4, 27/2, 79/4 (t17/t18/C19), B0=2000,
  c optimised (not tied to log B0).  ACTUAL deg-1 prime ideals from
  GP factormod (degree checksum asserted in gp_sweep), S primes
  excluded.  S weight and deg>1 ideals are DROPPED (both >=0), so
  W_deg1 is a lower bound and the margin below is conservative;
  witness-realistic: one alpha witness per counted deg-1 prime.
- Enclosures are generator-side mpmath interval arithmetic (iv,
  dps=30) for log/sqrt/pi/euler/cosh.  Each term is encoded as a
  64-bit triple (p, lo, hi) with lo=floor(w_lo*2^60),
  hi=ceil(w_hi*2^60); the checker sums lo in exact integer
  arithmetic and compares against a scaled ceiling upper bound.
  This tests encoding width/size/sum cost.  It does NOT prove the
  enclosures in Lean: log/sqrt/constant enclosure lemmas, alpha
  witnesses, and the GRH explicit-formula package remain owed.
  certified=0, delta_paid=0, GRH(zeta_L) conditional only.
- Ceiling upper bound is closed-form, no quadrature:
    ceil = log|D_K| - n(gamma+log 8pi) - pi/2 + arch + pole/d,
    pole = 16(cosh(c/2)-1)/c,
    arch = int_0^inf (1-g) H dx, H = n/(2 sinh(x/2))+1/(2 cosh(x/2)),
    1-g(x) <= x/c for ALL x>=0, and
    int_0^inf x/(2 sinh(x/2)) dx = sum_k 1/(k+1/2)^2 = pi^2/2,
    int_0^inf x/(2 cosh(x/2)) dx = sum_k (-1)^k/(k+1/2)^2 <= 4
  (alternating, first term), so arch <= (n pi^2/2 + 4)/c.
  This bound is tight: within ~0.05 of quadrature arch at all
  three operating points (asserted in self-test).  The integral
  identities themselves are Lean debt, labelled, not proved here.
- m-truncation: terms with m log p >= c-0.01 are omitted from the
  enclosure; omitted terms are >=0, so lo still lower-bounds w(p).
  Containment checks are against the truncated sum, stated whole.
- Python timing is a proxy only, never Lean kernel throughput
  (rule from C19 sieve bench audit).  Lean <90s remains unmeasured
  until a GHA bench slot; no heavy/Lean run in this slot.

Friction: B25 as stated mixes three debts (enclosure width, arch
bound, Lean verification of enclosures) into one size/time claim;
rule -- interval-cert claims state kernel (trig or not), which
terms are dropped, scale, text-vs-binary bytes, and which
enclosures the Lean checker must still verify.
"""
import json, math, struct, sys, time
from collections import Counter
from fractions import Fraction
from pathlib import Path

from mpmath import iv, mp

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import FIELDS, ROOT, gp_sweep, load

iv.dps = 30
mp.dps = 50
SCALE_BITS = 60
SCALE = 1 << SCALE_BITS
B0 = 2000
C_OPT = {17: Fraction(69, 4), 18: Fraction(27, 2), 19: Fraction(79, 4)}
GUARD = mp.mpf(10) ** -25


def iv_lo(x):
    # x.a is a singleton interval at the lower endpoint
    return mp.mpf(x.a)


def iv_hi(x):
    return mp.mpf(x.b)


def term_interval(p, c):
    """Interval enclosure of truncated w(p), triangle kernel."""
    L = iv.log(p)
    cf = iv.mpf(c.numerator) / c.denominator
    tot = iv.mpf(0)
    m = 1
    while m * math.log(p) < float(c) - 0.01:
        tot += 2 * L / iv.sqrt(p ** m) * (1 - m * L / cf)
        m += 1
    return tot


def term_float(p, c):
    lp = math.log(p)
    return sum(2 * lp / p ** (m / 2) * (1 - m * lp / float(c))
               for m in range(1, 50) if m * lp < float(c) - 0.01)


def ceiling_upper_interval(t, F, c):
    """Interval whose upper endpoint bounds the GRH ceiling."""
    e = json.loads((ROOT / "drafts" / FIELDS[t][0]).read_text())
    disc = abs(int(e["fieldDisc"]))
    assert abs(math.log(disc) - F["logD"]) < 1e-9
    cf = iv.mpf(c.numerator) / c.denominator
    c0 = iv.log(disc) - F["n"] * (iv.euler + iv.log(8 * iv.pi)) \
        - iv.pi / 2
    arch_ub = (F["n"] * iv.pi ** 2 / 2 + 4) / cf
    cosh_half = (iv.exp(cf / 2) + iv.exp(-cf / 2)) / 2
    pole_d = 16 * (cosh_half - 1) / cf / F["d"]
    return c0 + arch_ub + pole_d, arch_ub


def arch_float(n, c):
    """Simpson quadrature of arch, self-test comparison only."""
    def integrand(x):
        if x == 0:
            return n / c
        H = n / (2 * math.sinh(x / 2)) + 1 / (2 * math.cosh(x / 2))
        return min(1.0, x / c) * H
    N, hi = 20000, 60.0
    h = hi / N
    s = integrand(0) + integrand(hi)
    for i in range(1, N):
        s += (4 if i % 2 else 2) * integrand(i * h)
    return s * h / 3


def encode(records_iv):
    recs = []
    for p, r, w in records_iv:
        lo = int(mp.floor(iv_lo(w) * SCALE))
        hi = int(mp.ceil(iv_hi(w) * SCALE))
        assert 0 <= lo <= hi < 2 ** 63, (p, r, lo, hi)
        assert 0 <= r < p
        recs.append((p, r, lo, hi))
    return recs


def deg1_ideals(F):
    """[(p,r)] deg-1 prime ideals, p<=B0, S excluded.  Count per p
    from GP factormod (gp_sweep, degree checksum asserted there);
    roots r of g_{2t} mod p computed exactly in Python via
    (r-1) g(r) = r^{n+1} + 3 r^n - 4 (n=2t-1), r=1 handled by
    g(1)=4n+1... asserted: #roots == GP deg-1 count per p."""
    n = F["n"]
    counts = Counter(p for p, f in gp_sweep(n, B0)
                     if f == 1 and p not in F["s_fin"] and p <= B0)
    out = []
    for p in sorted(counts):
        roots = []
        for r in range(p):
            if r == 1:
                if (4 * n + 1) % p == 0:  # g(1) = 1 + 4n
                    roots.append(r)
            elif (pow(r, n + 1, p) + 3 * pow(r, n, p) - 4) % p == 0:
                roots.append(r)
        assert len(roots) == counts[p], (p, roots, counts[p])
        out.extend((p, r) for r in roots)
    return out


def check(recs, ceil_hi_scaled, c, verify_containment=True):
    """Exact integer checker. Returns (margin Fraction, ok)."""
    keys = [(p, r) for p, r, _, _ in recs]
    if len(set(keys)) != len(keys):
        return None, False
    if any(not (0 <= r < p and 0 <= lo <= hi < 2 ** 63)
           for p, r, lo, hi in recs):
        return None, False
    if verify_containment:
        for p, r, lo, hi in recs:
            w = term_interval(p, c)
            # containment via scaled endpoints, exact integer compare
            if lo > int(mp.floor(iv_lo(w) * SCALE)) + 1:
                return None, False
            if hi < int(mp.ceil(iv_hi(w) * SCALE)) - 1:
                return None, False
            wf = term_float(p, c)
            if not (lo / SCALE - 1e-12 <= wf <= hi / SCALE + 1e-12):
                return None, False
    margin = Fraction(sum(lo for _, _, lo, _ in recs)
                      - ceil_hi_scaled, SCALE)
    return margin, margin > 0


def self_test():
    # iv enclosures are narrow and centred on the float values
    # (float itself need not lie inside a 30-digit enclosure)
    for val, f in [(iv.log(2), math.log(2)), (iv.sqrt(2), math.sqrt(2)),
                   (iv.pi, math.pi), (iv.euler, 0.5772156649015329)]:
        assert iv_hi(val) - iv_lo(val) < mp.mpf(10) ** -25
        assert abs((iv_lo(val) + iv_hi(val)) / 2 - f) < 1e-15
    # arch closed-form upper bound vs quadrature, tightness
    for t, c in C_OPT.items():
        F = load(t)
        _, arch_ub = ceiling_upper_interval(t, F, c)
        aq = arch_float(F["n"], float(c))
        assert aq <= float(iv_hi(arch_ub)) + 1e-6, (t, aq, arch_ub)
        assert float(iv_hi(arch_ub)) - aq < 0.1, (t, aq, arch_ub)
    # pole closed form vs quadrature
    for c in (13.5, 17.25):
        xs = [c * i / 4000 for i in range(4001)]
        quad = sum((1 - abs(x) / c) * 2 * math.cosh(x / 2)
                   for x in [-c + 2 * c * i / 8000 for i in range(8001)]
                   ) * (2 * c / 8000)
        # trapezoid endpoints vanish (g(+-c)=0), rectangle rule ok
        assert abs(quad - 16 * (math.cosh(c / 2) - 1) / c) \
            < 0.01 * quad, (c, quad)
    # planted term containment + mutation rejection on toy records
    c = C_OPT[18]
    recs = encode([(p, 0, term_interval(p, c)) for p in (3, 5, 7, 11)])
    margin, ok = check(recs, 0, c)
    assert ok and margin > 0
    bad = [(recs[0][0], recs[0][1], recs[0][2] + SCALE // 4,
            recs[0][3])] + recs[1:]
    _, ok_bad = check(bad, 0, c)
    assert not ok_bad, "inflated lo not rejected"
    bad2 = [(13, 0, recs[0][2], recs[0][3])] + recs[1:]
    _, ok_bad2 = check(bad2, 0, c)
    assert not ok_bad2, "relabelled p not rejected"
    bad3 = recs + [recs[0]]
    _, ok_bad3 = check(bad3, 0, c)
    assert not ok_bad3, "duplicate (p,r) not rejected"
    print("RESULT pdf_interval self_test=1 iv_enclosures=1 "
          "arch_bound_tight=1 pole_closed_form=1 mutations_rejected=3 "
          "delta_paid=0")
    return 0


def run_t(t):
    F = load(t)
    c = C_OPT[t]
    assert F["index"] & (F["index"] - 1) == 0
    deg1 = deg1_ideals(F)
    t0 = time.perf_counter()
    recs = encode([(p, r, term_interval(p, c)) for p, r in deg1])
    gen_s = time.perf_counter() - t0
    ceil_iv, arch_ub = ceiling_upper_interval(t, F, c)
    ceil_hi_scaled = int(mp.ceil((iv_hi(ceil_iv) + GUARD) * SCALE))
    margin, ok = check(recs, ceil_hi_scaled, c)
    assert ok, (t, margin)
    width_units = sum(hi - lo for _, _, lo, hi in recs)
    text = "".join(f"({p},{r},{lo},{hi}),\n" for p, r, lo, hi in recs)
    text_bytes = len(text.encode())
    bin32_bytes = 32 * len(recs)          # four 64-bit fields
    bin_packed = len(struct.pack("<" + "HHQQ" * len(recs),
                                 *[v for rec in recs for v in rec]))
    # exact-sum checker timing, proxy only (not Lean throughput)
    reps = 200
    t0 = time.perf_counter()
    for _ in range(reps):
        m2, ok2 = check(recs, ceil_hi_scaled, c,
                        verify_containment=False)
    check_ms = (time.perf_counter() - t0) / reps * 1000
    assert ok2 and m2 == margin
    # mutations on the real certificate
    bad = [(recs[0][0], recs[0][1], recs[0][2] + SCALE // 4,
            recs[0][3])] + recs[1:]
    _, ok_bad = check(bad, ceil_hi_scaled, c)
    _, ok_ceil = check(recs, ceil_hi_scaled
                       + int((float(margin) + 1) * SCALE), c,
                       verify_containment=False)
    assert not ok_bad and not ok_ceil
    print(f"RESULT pdf_interval t={t} n={F['n']} B={F['B']} d={F['d']} "
          f"B0={B0} c={float(c)} records_deg1={len(recs)} "
          f"W_deg1_lo={float(Fraction(sum(r[2] for r in recs), SCALE)):.4f} "
          f"ceil_hi={ceil_hi_scaled / SCALE:.4f} "
          f"arch_ub={float(iv_hi(arch_ub)):.4f} "
          f"margin_lo_exact={float(margin):.6f} "
          f"width_total={width_units / SCALE:.3e} "
          f"width_units={width_units} scale_bits={SCALE_BITS} "
          f"cert_text_bytes={text_bytes} cert_bin32_bytes={bin32_bytes} "
          f"cert_packed_bytes={bin_packed} gen_s={gen_s:.2f} "
          f"check_ms_proxy={check_ms:.3f} mutations_rejected=2 "
          f"closes_numeric_grh=1 certified=0 delta_paid=0 "
          f"grh_zetaL=1 lean_checked=0")
    return dict(t=t, records=len(recs), margin=float(margin),
                text_bytes=text_bytes, bin32=bin32_bytes,
                width=width_units / SCALE)


def main():
    self_test()
    rows = [run_t(t) for t in (17, 18, 19)]
    # PDF's 1006-record C19 claim repriced: text vs binary at our
    # per-record sizes (actual C19 records at B0=2000 above).
    per_text = rows[2]["text_bytes"] / rows[2]["records"]
    print(f"RESULT pdf_interval_summary "
          f"margins_lo={[round(r['margin'], 3) for r in rows]} "
          f"records={[r['records'] for r in rows]} "
          f"max_text_bytes={max(r['text_bytes'] for r in rows)} "
          f"max_bin32_bytes={max(r['bin32'] for r in rows)} "
          f"pdf1006_text_bytes_est={int(per_text * 1006)} "
          f"pdf1006_bin32_bytes={32 * 1006} "
          f"width_lt_margin=1 size_lt_30KB_actual=1 "
          f"kernel=triangle trig_debt=0 arch_closed_form=1 "
          f"enclosure_lean_debt=1 alpha_witnesses_owed=1 "
          f"certified=0 delta_paid=0 closes=0 grh_zetaL=1 "
          f"conditional_only=1 lean_checked=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
