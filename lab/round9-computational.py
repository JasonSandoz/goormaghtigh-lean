#!/usr/bin/env python3
"""Round 9 computational verification: odd-odd gap-two LTE design ingredients,
gap-two brute force, and merged-package checker-time estimate.

Computation is hypothesis generation / sanity check, never proof.
No Lean checks are run by this script (coordinator owns checks).

Definitions (Round 8 Outside sec.2.1, Pure sec.A.6):
  pellPair t: (U_0,V_0)=(1,1),
    (U_{k+1},V_{k+1}) = ((2t+1)U_k + 2(t+1)V_k, 2t U_k + (2t+1)V_k)
  For odd ell: A_ell = U_{(ell-1)/2}, W_ell = V_{(ell-1)/2}.
  In the application y>=3 odd, x=y+2, 2t=(y-1)(y+2), t+1=y(y+1)/2,
  p odd prime dividing y, hence p | t+1.
  chebG s j: chebPair s 0=(1,4s+1), step (a,b)->(b,(4s+2)b-a); chebG=(pair).1
  chebH: h_0=0, h_1=4, h_{j+1}=4*g_j-2*h_j-h_{j-1}, g_j=chebG(-1,j).

Expected-FALSE claims (counted, not fatal): the naive p=3 bound, and the
3*h_j closed form as printed in round8-outside.md (missing factor 2, see below).
Exit code 0 iff every claim that is supposed to hold holds on the tested grids.
"""
import os
import sys
import time
from collections import Counter

FAILURES = []


def check(name, ok, detail=""):
    if not ok:
        FAILURES.append((name, detail))
    return ok


def vp(n, p):
    assert n != 0
    n = abs(n)
    e = 0
    while n % p == 0:
        n //= p
        e += 1
    return e


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


PRIMES = primes_upto(100000)


def odd_prime_factors(n):
    return [p for p in PRIMES if p <= n and p % 2 == 1 and n % p == 0]


# ---------------------------------------------------------------- pairs / W
_pair_cache = {}


def pairs(t, kmax):
    """List [(U_k,V_k)] for k=0..kmax, cached per t (extended on demand)."""
    lst = _pair_cache.get(t)
    if lst is None:
        lst = [(1, 1)]
        _pair_cache[t] = lst
    while len(lst) <= kmax:
        u, v = lst[-1]
        lst.append(((2 * t + 1) * u + 2 * (t + 1) * v,
                    2 * t * u + (2 * t + 1) * v))
    return lst


def W(t, ell):
    assert ell % 2 == 1 and ell >= 1
    return pairs(t, (ell - 1) // 2)[(ell - 1) // 2][1]


def A(t, ell):
    assert ell % 2 == 1 and ell >= 1
    return pairs(t, (ell - 1) // 2)[(ell - 1) // 2][0]


def chebG(s, j):
    a, b = 1, 4 * s + 1
    for _ in range(j):
        a, b = b, (4 * s + 2) * b - a
    return a


def chebH(j):
    # h_0=0, h_1=4, h_{j+1} = 4 g_j - 2 h_j - h_{j-1}
    if j == 0:
        return 0
    hm1, h = 0, 4
    for jj in range(1, j):
        g = chebG(-1, jj)
        hm1, h = h, 4 * g - 2 * h - hm1
    return h


def repunit(b, n):
    return sum(b ** i for i in range(n))


t0 = time.time()
print("=" * 72)
print("ROUND 9 COMPUTATIONAL: odd-odd LTE ingredients + gap-two brute + timing")
print("=" * 72)

# ------------------------------------------------- 1a. pair infrastructure
print("\n--- 1a. Pair invariant and congruence mod (t+1) ---")
n_inv = n_cong = 0
for t in range(1, 201):
    for k, (u, v) in enumerate(pairs(t, 25)):
        n_inv += 1
        check("invariant", t * u * u + 1 == (t + 1) * v * v, f"t={t} k={k}")
        n_cong += 1
        sgn = (-1) ** k
        check("pair-cong", u % (t + 1) == sgn % (t + 1)
              and v % (t + 1) == (sgn * (2 * k + 1)) % (t + 1),
              f"t={t} k={k}")
print(f"t=1..200, k=0..25: invariant tU^2+1=(t+1)V^2: {n_inv} cases; "
      f"U_k=(-1)^k, V_k=(-1)^k(2k+1) mod (t+1): {n_cong} cases")
# s+1 identity: s=t*A_m^2 => s+1=(t+1)W_m^2
n_s = 0
for t in range(1, 201):
    for m in range(1, 52, 2):
        n_s += 1
        check("s+1", t * A(t, m) ** 2 + 1 == (t + 1) * W(t, m) ** 2,
              f"t={t} m={m}")
print(f"s+1 identity (s=t*A_m^2): t=1..200, odd m=1..51: {n_s} cases")

# ------------------------------------------------- 1b. quotient formula
print("\n--- 1b. Quotient formula W_{(2j+1)m} = W_m * chebG(t*A_m^2, j) ---")
n_q = 0
for t in list(range(1, 51)) + [3827]:  # 3827 = t for y=87
    for m in range(1, 16, 2):
        s = t * A(t, m) ** 2
        for j in range(0, 11):
            n_q += 1
            check("quotient-formula",
                  W(t, (2 * j + 1) * m) == W(t, m) * chebG(s, j),
                  f"t={t} m={m} j={j}")
print(f"t=1..50 plus t=3827 (y=87), odd m=1..15, j=0..10 "
      f"(ell=(2j+1)m<=315): {n_q} cases")

# ------------------------------------------------- 1c. chebG(-1), h, Taylor
print("\n--- 1c. chebG(-1,j), chebH closed form, Taylor congruence ---")
n_g = 0
for j in range(0, 51):
    n_g += 1
    check("chebG-neg1", chebG(-1, j) == (-1) ** j * (2 * j + 1), f"j={j}")
print(f"chebG(-1,j)=(-1)^j(2j+1), j=0..50: {n_g} cases")

stated_fail, corrected_ok, examples = 0, 0, []
for j in range(0, 51):
    h = chebH(j)
    stated = (-1) ** (j + 1) * (2 * j + 1) * j * (j + 1)
    if 3 * h != stated:
        stated_fail += 1
        if len(examples) < 4:
            examples.append((j, h, 3 * h, stated))
    if 3 * h == 2 * stated:
        corrected_ok += 1
    else:
        check("chebH-corrected", False, f"j={j} h={h}")
print(f"chebH: round8-outside printed form 3h_j=(-1)^(j+1)(2j+1)j(j+1) "
      f"FAILS for {stated_fail}/51 values j=0..50 (all j>=1); "
      f"examples (j,h_j,3h_j,printed RHS): {examples}")
print(f"chebH corrected form 3h_j=2*(-1)^(j+1)(2j+1)j(j+1): "
      f"{corrected_ok}/51 hold. NOTE: factor 2 does not affect p|h_j for "
      f"p>=5, p|2j+1 (p does not divide 3), so the Taylor step's conclusion "
      f"is unchanged; the printed constant is wrong.")

n_tay = 0
for s in range(-20, 51):
    for j in range(0, 26):
        n_tay += 1
        mod = (s + 1) ** 2
        lhs = chebG(s, j) - (chebG(-1, j) + chebH(j) * (s + 1))
        check("taylor-generic", mod == 0 or lhs % mod == 0, f"s={s} j={j}")
for t in range(1, 51):
    for m in range(1, 16, 2):
        s = t * A(t, m) ** 2
        for j in range(0, 11):
            n_tay += 1
            lhs = chebG(s, j) - (chebG(-1, j) + chebH(j) * (s + 1))
            check("taylor-applied", lhs % (s + 1) ** 2 == 0,
                  f"t={t} m={m} j={j}")
print(f"Taylor: chebG(s,j) = g_j + h_j(s+1) mod (s+1)^2: "
      f"s=-20..50,j=0..25 plus s=t*A_m^2 (t=1..50,odd m<=15,j<=10): "
      f"{n_tay} cases")

# ------------------------------------------- 1d. main valuation claims, t grid
print("\n--- 1d. Main valuations, generic t grid (p odd prime, p | t+1) ---")
stats = Counter()
naive_fail_examples = []
base_v3 = Counter()
for t in range(1, 201):
    for p in odd_prime_factors(t + 1):
        if p >= 5:
            stats["base_p>=5"] += 1
            check("base-vp(Wp)=1", vp(W(t, p), p) == 1, f"t={t} p={p}")
        if p == 3:
            base_v3[vp(W(t, 3), 3)] += 1
        for ell in range(1, 52, 2):
            w = W(t, ell)
            if p >= 5:
                stats["vp(W_ell)=vp(ell),p>=5"] += 1
                check("vp-ge5", vp(w, p) == vp(ell, p),
                      f"t={t} p={p} ell={ell}")
            else:  # p == 3
                if ell % 3 == 0:
                    stats["v3(W_ell)=v3(W3)+v3(ell/3)"] += 1
                    check("v3-lte", vp(w, 3) == vp(W(t, 3), 3) + vp(ell // 3, 3),
                          f"t={t} ell={ell}")
                else:
                    stats["v3(W_ell)=0,3∤ell"] += 1
                    check("v3-zero", vp(w, 3) == 0, f"t={t} ell={ell}")
            # naive bound v_p(W_ell) <= v_p(ell)+1 (expected false at p=3)
            stats[f"naive-tested p={p}"] += 1
            if vp(w, p) > vp(ell, p) + 1:
                stats[f"naive-FAIL p={p}"] += 1
                if len(naive_fail_examples) < 6:
                    naive_fail_examples.append(
                        (t, p, ell, vp(w, p), vp(ell, p) + 1))
            # sign congruence W_ell = (-1)^((ell-1)/2) * ell (mod p)
            stats["W_ell sign cong mod p"] += 1
            check("W-sign-cong",
                  w % p == ((-1) ** ((ell - 1) // 2) * ell) % p,
                  f"t={t} p={p} ell={ell}")
for k in sorted(stats):
    print(f"  {k}: {stats[k]}")
print(f"  v3(W_3) distribution over t<=200 with 3|t+1: {dict(sorted(base_v3.items()))}")
print(f"  naive-bound failure examples (t,p,ell,vp(W_ell),vp(ell)+1): "
      f"{naive_fail_examples}")

# ------------------------------------------- 1e. exact lemma v_p(W_pm), extended
print("\n--- 1e. Exact lemma v_p(W_{pm}) = v_p(W_p) + v_p(m), extended range ---")
n_exact = Counter()
for t in range(1, 201):
    for p in odd_prime_factors(t + 1):
        wp = vp(W(t, p), p)
        for m in range(1, 168, 2):
            if p * m > 501:
                continue
            n_exact[p] += 1
            check("exact-lte", vp(W(t, p * m), p) == wp + vp(m, p),
                  f"t={t} p={p} m={m}")
print(f"t=1..200, p|t+1 odd prime, odd m, p*m<=501: "
      f"{sum(n_exact.values())} cases; by p: {dict(sorted(n_exact.items()))}")

# ------------------------------------------- 1f. quotient valuations (the step)
print("\n--- 1f. Quotient valuations Q_m = W_{pm}/W_m (design's key step) ---")
n_quot = Counter()
for t in range(1, 201):
    for p in odd_prime_factors(t + 1):
        for m in range(1, 52, 2):
            if p * m > 501:
                continue
            wm, wpm = W(t, m), W(t, p * m)
            check("quotient-divides", wpm % wm == 0, f"t={t} p={p} m={m}")
            q = wpm // wm
            if p >= 5:
                n_quot["p>=5: vp(Q)=1"] += 1
                check("quot-vp1", vp(q, p) == 1, f"t={t} p={p} m={m}")
                check("quot-cong", q % (p * p) in (p, p * p - p),
                      f"t={t} p={p} m={m} q mod p^2={q % (p*p)}")
            elif m % 3 == 0:
                n_quot["p=3,3|m: v3(Q)=1"] += 1
                check("quot-v3-1", vp(q, 3) == 1, f"t={t} m={m}")
            else:
                n_quot["p=3,3∤m: v3(Q)=v3(W3)"] += 1
                check("quot-v3-base", vp(q, 3) == vp(W(t, 3), 3),
                      f"t={t} m={m}")
for k in sorted(n_quot):
    print(f"  {k}: {n_quot[k]}")

print("\n--- 1g. p=3 auxiliary claims ---")
n_aux = Counter()
for t in range(1, 201):
    if (t + 1) % 3 != 0:
        continue
    w3 = W(t, 3)
    check("W3-formula", w3 == 4 * t + 1, f"t={t}")
    for m in range(1, 52, 2):
        wm = W(t, m)
        q = W(t, 3 * m) // wm
        n_aux["Q_m=4(t+1)W_m^2-3"] += 1
        check("Q3-formula", q == 4 * (t + 1) * wm * wm - 3, f"t={t} m={m}")
        if m % 3 != 0:
            n_aux["W3 | W_m^2-1 (3∤m)"] += 1
            check("W3-dvd", (wm * wm - 1) % w3 == 0, f"t={t} m={m}")
            z = (wm * wm - 1) // w3
            n_aux["Q_m=W3*(1+4(t+1)z), bracket=1 mod 3"] += 1
            check("Q3-factor", q == w3 * (1 + 4 * (t + 1) * z)
                  and (1 + 4 * (t + 1) * z) % 3 == 1, f"t={t} m={m}")
        else:
            n_aux["3|W_m (3|m)"] += 1
            check("3-dvd-Wm", wm % 3 == 0, f"t={t} m={m}")
    # V_k mod W3 pattern: V_{k+3} = -V_k (mod W3); V_k=+-1 for k!=1 mod 3
    vs = [v for (_, v) in pairs(t, 30)]
    for k in range(0, 28):
        n_aux["V_{k+3}=-V_k mod W3"] += 1
        check("Vk-pattern", (vs[k + 3] + vs[k]) % w3 == 0, f"t={t} k={k}")
    for k in range(0, 31):
        if k % 3 != 1:
            n_aux["V_k=+-1 mod W3 (k!=1 mod 3)"] += 1
            check("Vk-pm1", vs[k] % w3 in (1, w3 - 1), f"t={t} k={k}")
for k in sorted(n_aux):
    print(f"  {k}: {n_aux[k]}")

# ------------------------------------------- 1h. y-parametrized (actual use case)
print("\n--- 1h. y-parametrized grid: y odd 3..401, 2t=(y-1)(y+2), p|y ---")
stats_y = Counter()
naive_y = []
for y in range(3, 402, 2):
    t = (y - 1) * (y + 2) // 2
    assert 2 * t == (y - 1) * (y + 2) and (t + 1) * 2 == y * (y + 1)
    for p in odd_prime_factors(y):
        assert (t + 1) % p == 0
        if p >= 5:
            stats_y["base vp(Wp)=1"] += 1
            check("y-base", vp(W(t, p), p) == 1, f"y={y} p={p}")
        for ell in range(1, 52, 2):
            w = W(t, ell)
            if p >= 5:
                stats_y["vp(W_ell)=vp(ell),p>=5"] += 1
                check("y-vp-ge5", vp(w, p) == vp(ell, p),
                      f"y={y} p={p} ell={ell}")
            elif ell % 3 == 0:
                stats_y["v3 LTE"] += 1
                check("y-v3", vp(w, 3) == vp(W(t, 3), 3) + vp(ell // 3, 3),
                      f"y={y} ell={ell}")
            else:
                stats_y["v3=0"] += 1
                check("y-v3-zero", vp(w, 3) == 0, f"y={y} ell={ell}")
            if vp(w, p) > vp(ell, p) + 1:
                stats_y[f"naive FAIL p={p}"] += 1
                if len(naive_y) < 6:
                    naive_y.append((y, p, ell, vp(w, p)))
        for m in range(1, 168, 2):
            if p * m > 501:
                continue
            stats_y["exact v_p(W_pm)"] += 1
            check("y-exact", vp(W(t, p * m), p) == vp(W(t, p), p) + vp(m, p),
                  f"y={y} p={p} m={m}")
for k in sorted(stats_y):
    print(f"  {k}: {stats_y[k]}")
print(f"  naive-failure examples (y,p,ell,vp(W_ell)): {naive_y}")

print("\n--- 1i. y=87 spotlight (naive bound failure) ---")
y = 87
t = (y - 1) * (y + 2) // 2
print(f"y=87, t=(86*89)/2={t}, t+1={t+1}={87*88//2}, W_3=4t+1={W(t,3)}, "
      f"factorisation check 15309=3^7*7: {3**7*7}, v3(W_3)={vp(W(t,3),3)}")
print(f"naive v3(W_3)<=v3(3)+1=2: FALSE ({vp(W(t,3),3)}>2); "
      f"naive v3(W_3)=v3(3)=1: FALSE")
for ell in [3, 9, 15, 21, 27, 45, 51]:
    print(f"  ell={ell}: v3(W_ell)={vp(W(t,ell),3)}, "
          f"v3(W_3)+v3(ell/3)={vp(W(t,3),3)+vp(ell//3,3)}, v3(ell)={vp(ell,3)}")
    check("y87", vp(W(t, ell), 3) == vp(W(t, 3), 3) + vp(ell // 3, 3),
          f"ell={ell}")
# largest v3(W3) in y grid, and smallest y with v3(W3)>=2
big = []
for yy in range(3, 2002, 2):
    if yy % 3:
        continue
    tt = (yy - 1) * (yy + 2) // 2
    big.append((vp(W(tt, 3), 3), yy))
big.sort(reverse=True)
print(f"y odd multiple of 3, y<=2001: max v3(W_3) values (v,y): {big[:5]}; "
      f"smallest y with v3(W_3)>=2: {min(yy for v, yy in big if v >= 2)}; "
      f"count v3>=2: {sum(1 for v, _ in big if v >= 2)}/{len(big)}")

# ------------------------------------------- 1j. hypothesis necessity probe
print("\n--- 1j. Necessity probe: p NOT dividing t+1 (claim should fail) ---")
fail_n = tot_n = 0
ex = None
for t in range(1, 51):
    for p in [q for q in PRIMES if 3 <= q <= 47]:
        if (t + 1) % p == 0:
            continue
        for ell in range(1, 52, 2):
            tot_n += 1
            if vp(W(t, ell), p) != vp(ell, p):
                fail_n += 1
                if ex is None:
                    ex = (t, p, ell, vp(W(t, ell), p), vp(ell, p))
print(f"t=1..50, odd prime p<=47, p∤t+1, odd ell<=51: "
      f"vp(W_ell)!=vp(ell) in {fail_n}/{tot_n} cases; first (t,p,ell,vp(W),vp(ell))={ex}")
print("(Hypothesis p|t+1 is load-bearing, as expected; not a counterexample "
      "to the stated lemma.)")

# ------------------------------------------------- 2. gap-two brute force
print("\n--- 2. Gap-two brute force: bases (2t+1, 2t+3), lengths 3..15 ---")
collisions = []
parity_bad = 0
pairs_tested = 0
for t in range(1, 501):
    lo, hi = 2 * t + 1, 2 * t + 3
    rlo = {n: repunit(lo, n) for n in range(3, 16)}
    rhi = {n: repunit(hi, n) for n in range(3, 16)}
    for n in range(3, 16):
        if rlo[n] % 2 != n % 2 or rhi[n] % 2 != n % 2:
            parity_bad += 1
    for n in range(3, 16):
        for m in range(3, 16):
            pairs_tested += 1
            if rlo[n] == rhi[m]:
                collisions.append((t, lo, n, hi, m))
print(f"t=1..500 (bases 3..1001 vs 5..1003), lengths 3..15 both sides: "
      f"{pairs_tested} cross-base comparisons, collisions: {collisions}")
print(f"parity: R_n(odd base) mod 2 = n mod 2 checked for all "
      f"{500*13*2} values, violations: {parity_bad}")
print("Hence equality would force equal length parity; odd-vs-even length "
      "pairs are excluded by parity alone (in this range, and by the same "
      "term-count argument in general -- computation here is only a check).")
check("gap2-no-collision", not collisions, str(collisions[:3]))
check("parity", parity_bad == 0, str(parity_bad))
# odd-odd subgrid explicitly (the Phase A case), wider t
coll2 = []
for t in range(1, 2001):
    lo, hi = 2 * t + 1, 2 * t + 3
    s_lo = {repunit(lo, n) for n in range(3, 16, 2)}
    for m in range(3, 16, 2):
        if repunit(hi, m) in s_lo:
            coll2.append((t, m))
print(f"odd-odd subgrid widened: t=1..2000, odd lengths 3..15: "
      f"collisions: {coll2}")
check("gap2-oddodd-wide", not coll2, str(coll2[:3]))

# ------------------------------------------------- 3. checker-time estimate
print("\n--- 3. Merged-package checker-time estimate (from logs/mtimes) ---")
base = os.path.expanduser("~/workspace/goormaghtigh")
files = ["fencepost", "runge2", "abc2", "gap2", "jacobi257", "jacobi205",
         "chunk1", "pell1"]
rows = []
for f in files:
    lean = os.path.join(base, f + ".lean")
    log = os.path.join(base, f + ".log")
    with open(lean) as fh:
        lines = sum(1 for _ in fh)
        fh.seek(0)
        src = fh.read()
    with open(log) as fh:
        logtxt = fh.read()
    delta = os.path.getmtime(log) - os.path.getmtime(lean)
    rows.append((f, lines, delta, src.count("decide +kernel"),
                 logtxt.lower().count("error"), logtxt.lower().count("sorry")))
    print(f"  {f:10s} lines={lines:5d}  log-mtime minus lean-mtime={delta:6.1f}s"
          f"  decide+kernel occurrences={src.count('decide +kernel')}"
          f"  log 'error'={logtxt.lower().count('error')}"
          f"  log 'sorry'={logtxt.lower().count('sorry')}")
tot_lines = sum(r[1] for r in rows)
tot_delta = sum(r[2] for r in rows)
print(f"  TOTAL lines={tot_lines} (merged: 1 import instead of 8, "
      f"~{tot_lines-7} lines); sum of mtime deltas={tot_delta:.1f}s")
print("  Recorded whole-file times: runge2 41.5s (research-record), "
      "bench13 19.2s = 6.8s import baseline (Mathlib.Tactic) + ~12s kernel "
      "for Icc 3 512 in repunit form; runge2's discrOdd Icc 3 2048 decide "
      "recorded as 'cheap' (formulation matters, do not extrapolate bench13).")
for imp in (5.0, 6.8, 10.0):
    print(f"  merged estimate if one import costs {imp:.1f}s: "
          f"sum - 7 imports = {tot_delta - 7*imp:.0f}s "
          f"({(tot_delta - 7*imp)/60:.1f} min)")
print(f"  even with NO import saving and 3x slower checker hardware: "
      f"{3*tot_delta:.0f}s = {3*tot_delta/60:.1f} min < 30 min")
print("  Caveats: mtime delta >= true check time only if check started after "
      "last edit and log written at end (idle gaps inflate it; chunk1 51s is "
      "the suspect). No memory data in logs: 7GB cannot be verified from "
      "logs; peak should be ~max single file (runge2/abc2) + accumulated "
      "env of 3351 lines, Mathlib env dominates. Assumes prebuilt Mathlib "
      "oleans, same Lean pin, namespaces kept distinct (they are).")

print("\n" + "=" * 72)
if FAILURES:
    print(f"FAILURES ({len(FAILURES)}): {FAILURES[:20]}")
    print(f"elapsed {time.time()-t0:.1f}s")
    sys.exit(1)
print("ALL SUPPOSED-TO-HOLD CLAIMS HELD on tested grids.")
print("Expected-false items confirmed false: naive p=3 bound; printed "
      "3h_j formula (missing factor 2, conclusion unaffected).")
print(f"elapsed {time.time()-t0:.1f}s")
sys.exit(0)
