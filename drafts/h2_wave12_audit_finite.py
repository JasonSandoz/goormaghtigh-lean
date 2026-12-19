#!/usr/bin/env python3
"""Wave12 audit: if C19 (t=19, y%36=20) had unconditional y<1.4e17,
is finite elimination feasible?  Same question for C13 (t=13) if
q=1.74 spectral gave a bound.  No Lean.

Equation: x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}, y=36n+20.
X=2x+1  =>  X^2 = f_t(y) := 4*R_{2t}(y)-3 = 1+4*(y+...+y^{2t-1}).
Local sieve condition at prime p: f_t(y) is a QR mod p (incl. 0).
rho_p = #{a mod p : f_t(36a+20) QR mod p}/p.
For p not | 36 this equals #{y mod p: f_t(y) QR}/p (36 invertible).
"""
import math, time
import numpy as np

T0 = time.time()
BOUND = 1.4e17
NCLASS = BOUND / 36.0          # n-values, y=36n+20 < 1.4e17
print(f"bound y<{BOUND:.3g}; candidates in class y%36=20: N={NCLASS:.6g} "
      f"=2^{math.log2(NCLASS):.2f}; bits to kill to expect <1 survivor: "
      f"{math.log2(NCLASS):.2f}")

def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if sieve[i]:
            sieve[i*i::i] = b"\x00" * len(sieve[i*i::i])
    return [i for i in range(n + 1) if sieve[i]]

def rho_table(t, pmax):
    """rho_p for all primes p<=pmax, p not |36; also good-residue count."""
    out = {}
    for p in primes_upto(pmax):
        if p in (2, 3):
            continue
        y = np.arange(p, dtype=np.int64)
        # R = sum_{i=0}^{2t-1} y^i mod p, Horner-free recurrence
        R = np.ones(p, dtype=np.int64)
        term = np.ones(p, dtype=np.int64)
        for _ in range(1, 2 * t):
            term = term * y % p
            R = (R + term) % p
        f = (4 * R - 3) % p
        qr = np.zeros(p, dtype=bool)
        qr[(np.arange(p, dtype=np.int64) ** 2) % p] = True
        good = int(qr[f].sum())
        out[p] = (good, good / p)
    return out

for t in (19, 13):
    print(f"\n================ t={t} (deg f={2*t-1}, genus {t-1}) ================")
    tab = rho_table(t, 5000)
    ps = sorted(tab)
    print("rho_p, p<=53:", " ".join(f"{p}:{tab[p][0]}/{p}={tab[p][1]:.3f}"
                                   for p in ps if p <= 53))
    rhos = np.array([tab[p][1] for p in ps])
    print(f"p<=5000 ({len(ps)} primes): mean rho={rhos.mean():.4f} "
          f"sd={rhos.std():.4f} min={rhos.min():.4f} at p={ps[int(rhos.argmin())]} "
          f"max={rhos.max():.4f} at p={ps[int(rhos.argmax())]}")
    for lo, hi in [(5, 100), (100, 1000), (1000, 5000)]:
        sel = [tab[p][1] for p in ps if lo <= p < hi]
        print(f"  {lo}<=p<{hi}: mean rho={np.mean(sel):.4f} min={np.min(sel):.4f}")

    # --- Strategy A: primes in increasing order (segmented sieve) ---
    print("\n[A] primes in order: cumulative bits=-log2 prod rho, "
          "expected survivors N*prod rho (heuristic independence)")
    bits = 0.0
    for i, p in enumerate(ps):
        bits += -math.log2(tab[p][1])
        if p in (13, 29, 47, 71, 113, 167, 239, 337) or (bits > 62 and p < 400):
            print(f"  p<={p:4d} ({i+1:3d} primes) bits={bits:6.2f} "
                  f"E[surv]={NCLASS*2**-bits:.4g}")
        if p >= 337:
            break

    # --- Strategy B: smallest rho first (best per segmented-sieve pass) ---
    by_rho = sorted(ps, key=lambda p: tab[p][1])
    print("\n[B] smallest-rho primes p<=5000 (best bits per sieve pass):")
    print("  " + " ".join(f"{p}:{tab[p][1]:.3f}" for p in by_rho[:20]))
    bits = 0.0
    for i, p in enumerate(by_rho):
        bits += -math.log2(tab[p][1])
        if i + 1 in (10, 20, 30, 40, 50, 55, 60):
            print(f"  best {i+1:2d} primes (max p={max(by_rho[:i+1])}) "
                  f"bits={bits:.2f} E[surv]={NCLASS*2**-bits:.4g}")

    # --- Strategy C: efficiency bits/log2(period) (CRT class enumeration) ---
    # include 3-adic component: f QR mod 81, y=36n+20 has period 9 in n,
    # density 4/9 (verified in prime-power section below, both t).
    tab = dict(tab); tab[9] = (4, 4 / 9)   # key = period in n, not prime
    ps = sorted(tab)
    eff = {p: -math.log2(tab[p][1]) / math.log2(p) for p in ps}
    by_eff = sorted(ps, key=lambda p: -eff[p])
    print("\n[C] best efficiency bits/log2(p) (for CRT/covering certificates):")
    print("  " + " ".join(f"{p}:rho={tab[p][1]:.3f},eff={eff[p]:.3f}"
                          for p in by_eff[:15]))
    print(f"  max eff (period<=5000, incl 3-adic period 9): {eff[by_eff[0]]:.3f} "
          f"(period={by_eff[0]}); Weil cap p>5000: rho>=1/2-{t-1}/sqrt(p) "
          f"(S=sum chi(f), |S|<={2*t-2}sqrt(p)), eff cap there "
          f"{-math.log2(0.5-(t-1)/math.sqrt(5000))/math.log2(5000):.3f} and falling")
    print(f"  => any CRT/covering cert balanced at M~N has >= "
          f"N^(1-{eff[by_eff[0]]:.3f}) = {NCLASS**(1-eff[by_eff[0]]):.3g} classes "
          f"(even if every component matched the best efficiency)")
    # greedy by efficiency: track modulus M, surviving classes S=prod(rho p),
    # interval survivors L=N prod rho; peak of min(S,L)-ish tradeoff
    print("  greedy-by-efficiency prefixes (M=prod p, S=prod rho*p classes, "
          "L=N*prod rho):")
    logM = bits = 0.0
    best_peak = (1e300, None)
    for i, p in enumerate(by_eff):
        logM += math.log2(p); bits += -math.log2(tab[p][1])
        S = 2 ** (logM - bits); L = NCLASS * 2 ** -bits
        peak = max(S, L) if logM < math.log2(NCLASS) else L
        # certificate must enumerate classes while M<N (S of them) or
        # interval survivors L once M>=N; cost ~ max over the path, and the
        # cheapest stopping point balances S~L i.e. M~N
        if abs(logM - math.log2(NCLASS)) < 3 or i + 1 in (5, 10, 15, 20, 30, 40):
            print(f"    k={i+1:3d} last p={p:5d} log2M={logM:6.2f} bits={bits:6.2f} "
                  f"S={S:.4g} L={L:.4g}")
        if logM > math.log2(NCLASS) + 12:
            break
    # optimal balance: bits achievable with log2M = log2N at best efficiencies
    logM = bits = 0.0
    for p in by_eff:
        if logM + math.log2(p) > math.log2(NCLASS):
            break
        logM += math.log2(p); bits += -math.log2(tab[p][1])
    print(f"  balance point M~N: log2M={logM:.2f} bits={bits:.2f} "
          f"=> surviving classes S~L~{NCLASS*2**-bits:.4g} "
          f"(avg eff={bits/logM:.3f})")
    for cert in (1e6, 1e8, 1e10):
        # bound B (class count N=B/36) with N^{1-eff_avg} ~ cert, eff from above
        e = bits / logM
        Nmax = cert ** (1 / (1 - e))
        print(f"  cert size {cert:.0g} classes => max class count ~{Nmax:.3g} "
              f"=> y-bound ~{36*Nmax:.3g} (at avg eff {e:.3f})")

    # special factor primes: p=1 mod t, p=2 mod 3 kill Phi_t/Phi_2t roots
    spec = [p for p in ps if p % t == 1 and p % 3 == 2][:8]
    print(f"\n  factor primes p=1 mod {t}, p=2 mod 3 (Phi roots killed, "
          f"already inside rho_p): " +
          " ".join(f"{p}:rho={tab[p][1]:.3f}" for p in spec))

# --- prime powers / 2,3-adic (class fixes y mod 36; n varies) ---
print("\n================ prime powers (density in n) ================")
for t in (19, 13):
    for p, kmax in [(2, 10), (3, 7), (5, 4), (7, 4), (11, 3), (13, 3)]:
        line = []
        for k in range(1, kmax + 1):
            m = p ** k
            if m > 200000:
                break
            n = np.arange(m, dtype=np.int64)
            y = (36 * n + 20) % m
            R = np.ones(m, dtype=np.int64); term = np.ones(m, dtype=np.int64)
            for _ in range(1, 2 * t):
                term = term * y % m; R = (R + term) % m
            f = (4 * R - 3) % m
            qr = np.zeros(m, dtype=bool)
            qr[(np.arange(m, dtype=np.int64) ** 2) % m] = True
            line.append(f"{p}^{k}:{qr[f].mean():.4f}")
        print(f"t={t} p={p}: " + " ".join(line))

# --- empirical sieve on a sample interval, validate independence ---
print("\n================ empirical sieve (t=19) ================")
t = 19
tab = rho_table(t, 500)
order = sorted(tab)[:40]           # primes 5..173ish
for NSAMP in (20_000_000,):
    alive = np.ones(NSAMP, dtype=bool)
    bits = 0.0
    for i, p in enumerate(order):
        y = (36 * np.arange(p, dtype=np.int64) + 20) % p
        R = np.ones(p, dtype=np.int64); term = np.ones(p, dtype=np.int64)
        for _ in range(1, 2 * t):
            term = term * y % p; R = (R + term) % p
        f = (4 * R - 3) % p
        qr = np.zeros(p, dtype=bool)
        qr[(np.arange(p, dtype=np.int64) ** 2) % p] = True
        good = qr[f]
        # apply pattern
        reps = (NSAMP + p - 1) // p
        alive &= np.tile(good, reps)[:NSAMP]
        bits += -math.log2(tab[p][1])
        if i + 1 in (5, 10, 15, 20, 25, 30, 35, 40):
            print(f"  after {i+1:2d} primes (p<={p}): alive={int(alive.sum())} "
                  f"expected={NSAMP*2**-bits:.1f} bits={bits:.2f}")

# --- segmented-sieve throughput benchmark (numpy bool tile+AND) ---
print("\n================ throughput benchmark ================")
for NSAMP in (50_000_000,):
    alive = np.ones(NSAMP, dtype=bool)
    pat = np.tile(np.array([True, False, True, True, False]), NSAMP // 5 + 1)[:NSAMP]
    t1 = time.time()
    for _ in range(10):
        alive &= pat
    dt = time.time() - t1
    print(f"numpy bool AND: {NSAMP:.3g} cand x10 passes in {dt:.2f}s "
          f"=> {10*NSAMP/dt:.3g} cand-passes/s/core-ish (byte per candidate)")
    # bit-packed: uint64 AND
    words = np.ones(NSAMP // 64, dtype=np.uint64)
    patw = np.full(NSAMP // 64, 0xA5A5A5A5A5A5A5A5, dtype=np.uint64)
    t1 = time.time()
    for _ in range(20):
        words &= patw
    dt = time.time() - t1
    print(f"numpy uint64 AND: {NSAMP//64:.3g} words x20 in {dt:.2f}s "
          f"=> {20*(NSAMP//64)/dt:.3g} word-ops/s (memory-bound, in-cache-ish)")
    for passes in (40, 55):
        wops = NCLASS / 64 * passes
        print(f"  full sieve {passes} passes: {wops:.3g} 64-bit word-ops; "
              f"bitset {NCLASS/8:.3g} bytes = {NCLASS/8/1e12:.0f} TB if unsegmented")

# --- spectral q arithmetic: does q=1.74 bound t=13? t=19? ---
print("\n================ spectral slope vs t ================")
alpha = (4 / 3) ** (-1 / 8)
for q in (1.70, 1.74, 1.75):
    S = 2 * (alpha * math.sqrt(q) - 1) / (q - 1)
    rad = 2 * alpha * math.sqrt(q) / (q - 1)
    print(f"q={q}: S_+(q)={S:.6f} surplus over 2/3={S-2/3:.6f} rad={rad:.4f}")
    for t in (13, 18, 19, 20, 21, 22):
        # (S-2/3) t L <= (7/6 + rad/(2t-1)) L + constUB, constUB=2.35 (adapter)
        denom = (S - 2 / 3) * t - 7 / 6 - rad / (2 * t - 1)
        if denom > 0:
            print(f"   t={t}: denom={denom:.5f} log y<={2.35/denom:.2f} "
                  f"y<={math.exp(2.35/denom):.3g}")
        else:
            print(f"   t={t}: denom={denom:.5f} <=0  NO bound at any y")

print(f"\ntotal runtime {time.time()-T0:.1f}s")
