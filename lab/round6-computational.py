#!/usr/bin/env python3
"""
Round 6 computational sanity / benchmarking for Goormaghtigh.
Dr. Leo Park, Computational Mathematician.

IMPORTANT: computation here is sanity/benchmarking, never proof.
Exact integer arithmetic (Python int / isqrt) for finite ranges;
timing and kernel-cost extrapolation are estimates only.
No Lean checks are run.
"""
from math import isqrt, gcd, log2
from statistics import median, mean
import random
import time

random.seed(20261215)


def discr_odd(k, x):
    """4*sum_{i<2k+1} x^i - 3.  m=2k+1; square iff R_m(x)=R_3(t) form."""
    # Horner: sum_{i=0}^{2k} x^i
    s = 0
    for _ in range(2 * k + 1):
        s = s * x + 1
    return 4 * s - 3


def repunit(m, x):
    s = 0
    for _ in range(m):
        s = s * x + 1
    return s


def is_square(n):
    t = isqrt(n)
    return t * t == n, t


def qr_set(p):
    return {(a * a) % p for a in range(p)}


def primes_upto(n):
    sieve = [True] * (n + 1)
    sieve[0:2] = [False, False]
    for i in range(2, isqrt(n) + 1):
        if sieve[i]:
            sieve[i * i :: i] = [False] * len(sieve[i * i :: i])
    return [i for i, ok in enumerate(sieve) if ok]


def timed(fn, reps):
    times = []
    out = None
    for _ in range(reps):
        t0 = time.perf_counter()
        out = fn()
        times.append(time.perf_counter() - t0)
    return out, median(times), min(times), max(times)


print("=" * 78)
print("ROUND 6 COMPUTATIONAL -- sanity/benchmarking only, NOT proof")
print("=" * 78)

# ----------------------------------------------------------------------
print("\n[2] RUNGE FINITE-CHECK RANGES (uniform threshold x <= 2^(2k-1))")
ranges = [(4, 2, 128), (5, 2, 512), (6, 3, 2048)]
range_data = {}
for k, lo, hi in ranges:
    vals = []
    squares = []
    for x in range(lo, hi + 1):
        d = discr_odd(k, x)
        sq, t = is_square(d)
        vals.append((x, d, t))
        if sq:
            squares.append((x, t, d))
    bits = [d.bit_length() for _, d, _ in vals]
    sqrt_bits = [t.bit_length() for _, _, t in vals]
    range_data[k] = vals
    print(
        f"k={k} m={2*k+1} x in [{lo},{hi}] count={hi-lo+1} "
        f"squares={[(x,t) for x,t,_ in squares]} "
        f"discr bits min={min(bits)} mean={mean(bits):.2f} max={max(bits)} "
        f"sqrt bits max={max(sqrt_bits)} "
        f"sum_bits={sum(bits)} sum_bits^2={sum(b*b for b in bits)}"
    )
    print(f"    discr(k,{hi}) = {vals[-1][1]}")
    assert squares == [], (k, squares)

# x=2, k=6 is the known solution; also x=2 for k=4,5 for completeness
for k in (4, 5, 6):
    d = discr_odd(k, 2)
    sq, t = is_square(d)
    print(f"check x=2 k={k} m={2*k+1}: discr={d} square={sq} root={t}")
assert discr_odd(6, 2) == 181**2 == 32761
# R_13(2)=8191=R_3(90); (2*90+1)=181
assert repunit(13, 2) == 8191 == repunit(3, 90)

# Bench13 datum comparison: k=6, x=3..512, 510 values, ~12 s kernel
bench_vals = [(x, discr_odd(6, x)) for x in range(3, 513)]
bench_bits = [d.bit_length() for _, d in bench_vals]
new_vals = range_data[6]
new_bits = [d.bit_length() for _, d, _ in new_vals]
print("\nKernel-cost scaling from bench13 datum (510 values, ~12 s kernel,")
print("whole file 19.2 s vs 6.8 s import baseline, per coordinator record):")
print(
    f"bench k=6 x=3..512: count=510 bits mean={mean(bench_bits):.2f} "
    f"max={max(bench_bits)} sum_bits={sum(bench_bits)} "
    f"sum_bits^2={sum(b*b for b in bench_bits)}"
)
print(
    f"new   k=6 x=3..2048: count=2046 bits mean={mean(new_bits):.2f} "
    f"max={max(new_bits)} sum_bits={sum(new_bits)} "
    f"sum_bits^2={sum(b*b for b in new_bits)}"
)
print(f"count ratio            = {2046/510:.4f}")
print(f"max-bits ratio         = {max(new_bits)/max(bench_bits):.4f} "
      f"({max(new_bits)} vs {max(bench_bits)}; discr ~4*x^12, so ~2^134 at x=2048,")
print("                         not 2^132 -- 2^132 is x^12 itself; bit_length 135)")
print(f"sum-bits ratio         = {sum(new_bits)/sum(bench_bits):.4f}")
print(f"sum-bits^2 ratio       = "
      f"{sum(b*b for b in new_bits)/sum(b*b for b in bench_bits):.4f}")
for label, ratio in [
    ("count only (overhead-dominated)", 2046 / 510),
    ("count x max-bits (linear in bits)", (2046 / 510) * max(new_bits) / max(bench_bits)),
    ("sum-bits", sum(new_bits) / sum(bench_bits)),
    ("sum-bits^2 (quadratic bignum)", sum(b*b for b in new_bits) / sum(b*b for b in bench_bits)),
    ("count x max-bits^2", (2046 / 510) * (max(new_bits) / max(bench_bits)) ** 2),
]:
    print(f"  model {label:38s} ratio={ratio:.3f}  est kernel = {12*ratio:.1f} s")
print("  even 10x the largest model above is < 12 min, under a 30-min limit;")
print("  formulation change (not arithmetic) is the residual risk.")
print("  k=4 [2,128] (127 values, 9 terms): count-scaled est "
      f"{12*127/510:.1f} s, term-adjusted {12*127/510*9/13:.1f} s")
print("  k=5 [2,512] (511 values, 11 terms): count-scaled est "
      f"{12*511/510:.1f} s, term-adjusted {12*511/510*11/13:.1f} s")
print("  all three checks together: roughly 60-90 s kernel by these models.")
print("  NOTE discrOdd is a Finset.sum and the predicate mentions it twice")
print("  (sqrt(discr)^2 != discr); bench13 had the same shape, so scaling")
print("  already includes that. Keep maxRecDepth headroom (bench used 10000;")
print("  list length 2046 vs 510).")

# Python timing proxy: direct isqrt sweep, Horner included
print("\nPython isqrt-loop timing proxy (median of reps; Horner+isqrt+square):")
for k, lo, hi in ranges:
    reps = 200 if hi <= 128 else (50 if hi <= 512 else 20)
    def sweep(k=k, lo=lo, hi=hi):
        c = 0
        for x in range(lo, hi + 1):
            d = discr_odd(k, x)
            t = isqrt(d)
            if t * t == d:
                c += 1
        return c
    out, med, mn, mx = timed(sweep, reps)
    print(
        f"k={k} [{lo},{hi}] reps={reps} squares={out} "
        f"median sweep={med*1e3:.3f} ms  per-x={med/(hi-lo+1)*1e6:.2f} us "
        f"(min {mn*1e3:.3f} ms, max {mx*1e3:.3f} ms)"
    )
# bench range in Python for scale comparison
def sweep_bench():
    c = 0
    for x in range(3, 513):
        d = discr_odd(6, x)
        t = isqrt(d)
        if t * t == d:
            c += 1
    return c
out, med, mn, mx = timed(sweep_bench, 50)
print(f"bench k=6 [3,512] Python median sweep={med*1e3:.3f} ms per-x={med/510*1e6:.2f} us")
print("Python is ~4 orders of magnitude faster per x than the 12 s/510 kernel")
print("datum (~23.5 ms/x kernel), i.e. kernel cost is unfolding overhead,")
print("not bignum arithmetic at these sizes.")

# Modular prefilter survivor counts
print("\nModular prefilter survivor counts (discr mod p is a QR incl. 0):")
old_primes = [3, 5, 7, 11, 13]
new_primes = [17, 19, 23, 29, 31]
for k, lo, hi in ranges:
    xs = list(range(lo, hi + 1))
    ds = [discr_odd(k, x) for x in xs]
    for label, plist in [("old 3,5,7,11,13", old_primes), ("new 17,19,23,29,31", new_primes)]:
        surv = list(range(len(xs)))
        steps = []
        for p in plist:
            qr = qr_set(p)
            surv = [i for i in surv if ds[i] % p in qr]
            steps.append(f"mod{p}:{len(surv)}")
        print(
            f"k={k} [{lo},{hi}] n={len(xs)} {label}: cumulative survivors "
            + " ".join(steps)
            + f"  final {len(surv)}/{len(xs)} = {100*len(surv)/len(xs):.2f}% survive, "
            f"{100*(1-len(surv)/len(xs)):.2f}% eliminated"
        )
    # individual new primes
    indiv = []
    for p in new_primes:
        qr = qr_set(p)
        s = sum(1 for d in ds if d % p in qr)
        indiv.append(f"p={p}:{s}")
    print(f"    individual survivors: {' '.join(indiv)}")

# Best single prime <= 500 for each range; greedy small set for k=6
print("\nBest single-prime prefilters (primes <= 500), survivor count:")
for k, lo, hi in ranges:
    ds = [discr_odd(k, x) for x in range(lo, hi + 1)]
    scored = []
    for p in primes_upto(500):
        if p == 2:
            continue
        qr = qr_set(p)
        # discr mod p depends only on x mod p; direct count is fine here
        s = sum(1 for d in ds if d % p in qr)
        scored.append((s, p))
    scored.sort()
    print(f"k={k}: best 8 (survivors, p) = {scored[:8]}  out of {len(ds)}")

print("\nGreedy prime set for k=6 [3,2048] (primes <= 200, sequential):")
ds6 = [discr_odd(6, x) for x in range(3, 2049)]
surv_idx = list(range(len(ds6)))
chosen = []
for _ in range(6):
    best = None
    for p in primes_upto(200):
        if p == 2 or p in chosen:
            continue
        qr = qr_set(p)
        s = sum(1 for i in surv_idx if ds6[i] % p in qr)
        if best is None or s < best[0]:
            best = (s, p)
    chosen.append(best[1])
    qr = qr_set(best[1])
    surv_idx = [i for i in surv_idx if ds6[i] % best[1] in qr]
    print(f"  add p={best[1]}: survivors={len(surv_idx)}/{len(ds6)} "
          f"({100*len(surv_idx)/len(ds6):.2f}%)")
print(f"  greedy set order: {chosen}")

# Python timing: mod-first prefilter (x mod p, Horner mod p, short-circuit)
print("\nPython mod-first prefilter timing proxy (17,19,23,29,31 sequential,")
print("survivors then get full isqrt; compare direct sweep above):")
for k, lo, hi in ranges:
    qrs = {p: qr_set(p) for p in new_primes}
    def sweep_pref(k=k, lo=lo, hi=hi, qrs=qrs):
        surv = 0
        squares = 0
        for x in range(lo, hi + 1):
            ok = True
            for p in new_primes:
                r = x % p
                s = 0
                for _ in range(2 * k + 1):
                    s = (s * r + 1) % p
                if (4 * s - 3) % p not in qrs[p]:
                    ok = False
                    break
            if ok:
                surv += 1
                d = discr_odd(k, x)
                t = isqrt(d)
                if t * t == d:
                    squares += 1
        return surv, squares
    reps = 200 if hi <= 128 else (50 if hi <= 512 else 20)
    out, med, mn, mx = timed(sweep_pref, reps)
    print(
        f"k={k} [{lo},{hi}] survivors={out[0]} squares={out[1]} "
        f"median sweep={med*1e3:.3f} ms per-x={med/(hi-lo+1)*1e6:.2f} us"
    )

# ----------------------------------------------------------------------
print("\n[3] ABC CONSTANTS UNDER AbcNat CONVENTION c^q <= K * rad^(q+1)")
print("Single existential K (NOT K^q).  Premises as in Rounds 3-5:")
print("Case 1 (n>=4,q=20): rad*y^(n-3) < c*x ; rad < x^2*y^3 ; x^n < 2*y^(n-1)")
print("Case 2 (n=3,m>=6,q=12): rad*u < 4*x^2*C ; rad < 3*x^3*u (sharp, g|4 route)")
print("                        u^2 > 3*x^(m-1) ; cheap variant rad < 6*x^3*u")

# Exponent identities
for n in range(4, 200):
    assert 20 * (n - 3) - 3 == 20 * n - 63  # after cancelling y^3, pre-raise form
    assert n * (20 * n - 63) - 22 * (n - 1) == 20 * n * n - 85 * n + 22
    assert 20 * n * n - 85 * n + 22 == n * (20 * n - 85) + 22
assert 20 * 16 - 85 * 4 + 22 == 2
for m in range(6, 200):
    assert 11 * (m - 1) - 54 == 11 * m - 65
assert 11 * 6 - 65 == 1
print("exponent identities verified n=4..199, m=6..199:")
print("  Case1 final exponent 20n^2-85n+22 = n(20n-85)+22; n=4 gives 2")
print("  Case2 final exponent 11(m-1)-54 = 11m-65; m=6 gives 1")

print("\nCase 1 chain, single K:")
print("  (c x)^20 > rad^20 y^(20n-60);  (c x)^20 <= K x^20 rad^21")
print("  => y^(20n-60) < K x^20 rad < K x^22 y^3   [rad < x^2 y^3]")
print("  => y^(20n-63) < K x^22")
print("  raise to n, x^n < 2 y^(n-1):")
print("  => y^(n(20n-63)) < K^n 2^22 y^(22n-22)")
print("  => y^(20n^2-85n+22) < 2^22 * K^n          [EXACT, single K]")
print("  n=4:   y^2 < 2^22 * K^4                   [K^q form was 2^22 K^80]")
print("  n>=5:  strip y^22>=1: y^(n(20n-85)) < 2^22 K^n")
print("         => y^(20n-85) < 22 K               [sharp integer constant;")
print("            architect's 32K is valid but crude; 21K is FALSE in general]")
# 22 optimal: (22K)^n > 2^22 K^n for n>=5; 21 fails: counterexample below
for n in range(5, 50):
    assert 22**n > 2**22
# t=2101, K=100, n=5: t > 21K but t^5 < 2^22 K^5
assert 2101 > 21 * 100 and 2101**5 < 2**22 * 100**5
print("         check: 22^n > 2^22 for n>=5; counterexample to 21K:")
print("         K=100, t=2101>21K, t^5 < 2^22 K^5 (exact ints).")
print("         K^q form was y^(20n-85) < 2^22 K^20 -- do not mix conventions.")
print(f"  numeric constants: 2^22 = {2**22}")

print("\nCase 2 chain, single K, sharp rad < 3 x^3 u:")
print("  (rad u)^12 < (4 x^2 C)^12 <= 4^12 x^24 K rad^13")
print("  => u^12 < 4^12 K x^24 rad < 3*4^12 K x^27 u")
print("  => u^11 < 3*4^12*K*x^27")
print("  square, u^2 > 3 x^(m-1) => 3^11 x^(11m-11) < 9*4^24 K^2 x^54")
print("  => 3^11 x^(11m-65) < 9*4^24 K^2")
print("  => 3^9 * x^(11m-65) < 4^24 * K^2          [EXACT, single K]")
print("     K^q form was 3^9 x^(11m-65) < (4K)^24 = 4^24 K^24.")
print("     Architect's x^(11m-65) < 9*4^24 K^2 is valid but drops 3^11;")
print("     exact form above is stronger by factor 9*3^9 = 177147.")
assert 9 * 3**9 == 177147
print(f"  numeric constants: 4^12={4**12}, 4^24={4**24}, 3^9={3**9}")
print("  cheap variant rad < 6 x^3 u (skip g|4 / mod-4 split):")
print("  => u^11 < 6*4^12 K x^27 => 3^9 x^(11m-65) < 4^25 K^2")
print(f"     4^25={4**25}; only 4x worse than sharp, still K^2.")

# Random premise-satisfying instances, single-K conclusions
rng = random.Random(20261215)
# Construct premise instances with K chosen exactly large enough for the
# abc bound (K is existentially quantified; tight K is the honest test).
cnt1 = 0
while cnt1 < 20000:
    n = rng.randint(4, 9)
    y = rng.randint(3, 30)
    x = rng.randint(2, max(2, y - 1))
    if not x**n < 2 * y ** (n - 1):
        continue
    rad = rng.randint(1, x * x * y**3 - 1)
    c = rad * y ** (n - 3) // x + rng.randint(1, 5)
    K = -(-(c**20) // rad**21)  # ceil(c^20 / rad^21), tight
    assert rad * y ** (n - 3) < c * x and c**20 <= K * rad**21
    assert y ** (20 * n * n - 85 * n + 22) < 2**22 * K**n, (n, y, x, rad, K, c)
    if n == 4:
        assert y * y < 2**22 * K**4
    else:
        assert y ** (20 * n - 85) < 22 * K
    cnt1 += 1
print(f"\nCase1 random premise instances verified (tight K): {cnt1}")

cnt2 = 0
while cnt2 < 20000:
    m = rng.randint(6, 12)
    x = rng.randint(2, 30)
    u = isqrt(3 * x ** (m - 1)) + rng.randint(1, 1000)
    assert u * u > 3 * x ** (m - 1)
    rad = rng.randint(1, 3 * x**3 * u - 1)
    C = rad * u // (4 * x * x) + rng.randint(1, 5)
    K = -(-(C**12) // rad**13)  # ceil(C^12 / rad^13), tight
    assert rad * u < 4 * x * x * C and C**12 <= K * rad**13
    assert u**11 < 3 * 4**12 * K * x**27
    assert 3**9 * x ** (11 * m - 65) < 4**24 * K * K, (m, x, u, rad, K, C)
    cnt2 += 1
print(f"Case2 random premise instances verified (tight K): {cnt2}")

print("\nq=20 implies q=12, SAME K:")
print("  Claim: K>=1, rad>=1, c>=1, c^20 <= K rad^21  =>  c^12 <= K rad^13.")
print("  Proof: suppose c^12 > K rad^13. Use lcm exponents 60=3*20=5*12:")
print("  (c^20)^3 <= K^3 rad^63 and (c^12)^5 > K^5 rad^65, both c^60,")
print("  => K^5 rad^65 < K^3 rad^63 => K^2 rad^2 < 1, contra K,rad>=1.")
print("  FLAG: K>=1 is essential. K=0 makes AbcNat 20 itself impossible")
print("  (apply to a+b=c triple, e.g. 1+1=2: 2^20 <= 0 false), so in Lean")
print("  extract K>=1 first; the bare inequality implication is false at K=0")
print("  (c=rad=1: 1<=0 false antecedent -- vacuous; but c^12<=K rad^13")
print("  conclusion form needs the K from a true AbcNat 20, which forces K>=1).")
# brute check
bad = 0
checked = 0
for K in range(1, 30):
    for rad in range(1, 200):
        # c^20 <= K rad^21 bounds c; scan c up to rad^2 safely for small rad
        cmax = int((K * rad**21) ** (1 / 20)) + 2
        for c in range(1, cmax + 1):
            if c**20 <= K * rad**21:
                checked += 1
                if not c**12 <= K * rad**13:
                    bad += 1
print(f"  brute: K=1..29, rad=1..199, premise-satisfying c checked={checked}, "
      f"counterexamples={bad}")
assert bad == 0
# general monotonicity sanity q'<q
for q in range(2, 25):
    for qp in range(1, q):
        # proof via lcm exponents works when K,rad>=1; numeric spot check
        for K, rad, c in [(1, 2, 2), (3, 10, 7), (5, 100, 50)]:
            if c**q <= K * rad ** (q + 1):
                assert c**qp <= K * rad ** (qp + 1), (q, qp, K, rad, c)
print("  spot-checked AbcNat q => AbcNat q' (q'<q) same K on sample triples.")

# ----------------------------------------------------------------------
print("\n[4] LE SPECIAL-CASE DATA (sanity only)")
print("Le/He notation: R_3(x) = R_n(y), n odd >3, x>y>1; exceptional =")
print("solution other than (x,y,n)=(5,2,5),(90,2,13). Le: exceptional =>")
print("gcd(x,y)>1 AND y does not divide x.")
for (x, y, n) in [(5, 2, 5), (90, 2, 13)]:
    assert repunit(3, x) == repunit(n, y)
    print(f"  known solution x={x} y={y} n={n}: gcd={gcd(x,y)} "
          f"y|x={x % y == 0} x mod y={x % y} -- violates exactly one Le clause")
print("  (5,2,5): gcd=1 fails clause 1, 2∤5 ok. (90,2,13): gcd=2 ok, 2|90 fails clause 2.")

# Exact discriminant search, wider than Runge ranges
print("\nExact discriminant search discr=4*R_n(y)-3 square? (y = small base)")
for n, ymax in [(5, 200000), (7, 200000), (9, 50000), (11, 50000), (13, 50000),
                (15, 5000), (17, 5000), (19, 5000), (21, 5000), (23, 5000), (25, 5000)]:
    k = (n - 1) // 2
    sols = []
    for y in range(2, ymax + 1):
        d = discr_odd(k, y)
        t = isqrt(d)
        if t * t == d:
            sols.append((y, (t - 1) // 2))
    print(f"  n={n} y=2..{ymax}: solutions (y,x)={sols}")
# y=2, odd n up to 999: discr = 2^(n+2)-7
sols2 = []
for n in range(5, 1000, 2):
    d = 4 * repunit(n, 2) - 3
    t = isqrt(d)
    if t * t == d:
        sols2.append((n, t))
print(f"  y=2, odd n=5..999: square discr at (n,root)={sols2}")

# Near-solutions: nearest x to R_3(x)=R_n(y), residuals and Le-clause stats
print("\nNear-solutions: x_near = round((sqrt(discr)-1)/2), residual")
print("R_3(x_near)-R_n(y); stats over y ranges (exact solutions excluded")
print("from Le-clause stats, counted separately):")
all_near = []
for n, ymax in [(5, 2048), (7, 2048), (9, 2048), (11, 2048), (13, 2048),
                (15, 512), (17, 512), (19, 512), (21, 512), (23, 512), (25, 512)]:
    k = (n - 1) // 2
    exact = 0
    le_both = 0
    gcd_gt1 = 0
    y_dvd_x = 0
    x_mod_0_or_m1 = 0
    total = 0
    best = []
    for y in range(2, ymax + 1):
        d = discr_odd(k, y)
        t = isqrt(d)
        # nearest odd root candidate: t or t+1, adjust parity to odd (2x+1)
        cands = []
        for tt in (t - 2, t - 1, t, t + 1, t + 2):
            if tt >= 3 and tt % 2 == 1:
                cands.append(tt)
        tt = min(cands, key=lambda v: abs(v * v - d))
        x = (tt - 1) // 2
        resid = repunit(3, x) - repunit(n, y)  # = (tt^2-d)/4
        assert 4 * resid == tt * tt - d
        rel = abs(resid) / repunit(n, y)
        best.append((rel, y, x, resid))
        all_near.append((rel, n, y, x, resid))
        if resid == 0:
            exact += 1
            continue
        total += 1
        if gcd(x, y) > 1:
            gcd_gt1 += 1
        if x % y == 0:
            y_dvd_x += 1
        if gcd(x, y) > 1 and x % y != 0:
            le_both += 1
        if x % y in (0, y - 1):
            x_mod_0_or_m1 += 1
    best.sort()
    print(
        f"  n={n} y=2..{ymax}: exact={exact} near-total={total} "
        f"gcd>1:{gcd_gt1} ({100*gcd_gt1/total:.1f}%) "
        f"y|x:{y_dvd_x} ({100*y_dvd_x/total:.2f}%) "
        f"Le-both:{le_both} ({100*le_both/total:.1f}%) "
        f"x=0/-1 mod y:{x_mod_0_or_m1} ({100*x_mod_0_or_m1/total:.2f}%)"
    )
    print(f"    closest near (rel,y,x,resid): "
          + "; ".join(f"({r:.3e},{y},{x},{res})" for r, y, x, res in best[:3]))
all_near.sort()
print("  closest near-solutions overall (rel,n,y,x,resid), exact excluded:")
shown = 0
for rel, n, y, x, resid in all_near:
    if resid == 0:
        continue
    print(f"    rel={rel:.3e} n={n} y={y} x={x} resid={resid} "
          f"gcd={gcd(x,y)} y|x={x % y == 0} x mod y={x % y}")
    shown += 1
    if shown >= 10:
        break
print("  Reading: near-misses routinely satisfy BOTH Le clauses and")
print("  routinely have x not 0/-1 mod y -- near-miss data neither supports")
print("  nor undermines Le; only exact solutions are constrained. Sanity only.")

# Pell near-solutions: (y-1)X^2 - 4yY^2 = -3y-1, X=2x+1, Y arbitrary
print("\nPell-equation solutions (Y arbitrary, NOT necessarily y^k):")
print("(y-1)(2x+1)^2 - 4yY^2 = -3y-1, y=2..100, X odd <= 50000.")
pell_total = 0
pell_examples = []
bad_mod = 0
for y in range(2, 101):
    sols_y = []
    for X in range(3, 50001, 2):
        num = (y - 1) * X * X + 3 * y + 1
        den = 4 * y
        if num % den:
            continue
        Y2 = num // den
        Y = isqrt(Y2)
        if Y * Y == Y2 and Y >= 1:
            x = (X - 1) // 2
            sols_y.append((x, Y))
            pell_total += 1
            if x % y not in (0, y - 1):
                bad_mod += 1
            assert gcd(x, y) in (1, y)
    if sols_y:
        pell_examples.append((y, sols_y[:6], len(sols_y)))
print(f"  total Pell solutions in box: {pell_total}; x mod y not in {{0,y-1}}: {bad_mod}")
for y, ex, cnt in pell_examples[:15]:
    print(f"  y={y}: count={cnt} first (x,Y)={ex} "
          f"x mod y={[x % y for x, _ in ex]} gcd={[gcd(x, y) for x, _ in ex]}")
print("  Every Pell solution has gcd(x,y) in {1,y} (x=0 or -1 mod y), so")
print("  NO Pell solution satisfies both Le clauses -- exactly the Yuan/He")
print("  contradiction shape. Exact repunit solutions are Pell solutions")
print("  with Y=y^k; Le says exceptional ones would need 1<gcd<y, impossible")
print("  under Pell congruence. Data illustrate; descent/Pell argument proves.")

print("\nALL ASSERTIONS PASSED")
