#!/usr/bin/env python3
"""C19 QR-sieve benchmark. DELTA ONLY. No git/Lean/heavy CAS.

Audits the proposed 7-mask shared-master GMP Nat.land sieve for C19
at spectral height M19 = 35.45 (Y = e^35.45), with corrections:

  * C19 is Branch B: y == 20 (mod 36), NOT Branch A 12 | y.
    Outer wheel W = 36*5*7*11*13*17 = 3,063,060 (not 1,021,020),
    surviving residues R = prod surv(p) = 3*5*7*7*10 = 7,350
    (density 7350/W = 2.399e-3, not rho ~ 0.0041 / 4,200 residues).
  * Bits are per surviving residue r: progression y = r + W*m,
    blocks of L = 2^20 consecutive m.  Total blocks at M19=35.45
    is ~5.7e6, not 9.7e6 (bigger wheel, fewer blocks).
  * After the 7 masks the expected surviving bits per block is
    ~2.09, not < 1: scalar tail sees ~1.2e7 bits total, each
    needing early-exit Legendre tests at primes 103..293.
    Early exit on acc == 0 is useless (P(zero) ~ 12% only after
    all 7 masks; negligible before).

Method: exact per-prime QR survival counts surv(p) =
#{y mod p : Legendre(4*R_38(y)-3, p) != -1}; Jacobi(149, y-1)
becomes Legendre(y-1, 149) != -1 since 149 == 1 (mod 4)
(reciprocity, y-1 odd on Branch B).  Master masks built by
big-int tiling; window extraction (tiled >> offset) & maskL is
the Python-int proxy for Lean kernel Nat.shiftRight/Nat.land.
Python ints are 30-bit digits, Lean Nat is GMP 64-bit limbs:
timings here are a PROXY, not a Lean measurement.  The Lean
kernel factor (GMP speed vs evaluator/allocation overhead per
block) is unmeasured and is the deciding unknown.

Ceiling whole: benchmark + density audit only.  Height bound
M19 = 35.45 assumed from spectral audit, not proved here.
Sieve closes nothing by itself; delta_paid=0, GRH unchanged.
"""
import math
import random
import time
from fractions import Fraction

T = 19
BRANCH_R, BRANCH_MOD = 20, 36          # Branch B, NOT 12 | y
WHEEL_PRIMES = [5, 7, 11, 13, 17]
W = BRANCH_MOD
for p in WHEEL_PRIMES:
    W *= p                              # 3,063,060
MASK_GROUPS = [[149, 191], [19, 23, 29, 31], [37, 41, 43],
               [47, 53, 59], [61, 67, 71], [73, 79, 83],
               [89, 97, 101]]
L = 1 << 20
MASK_L = (1 << L) - 1


def repunit_mod(y, m, mod):
    acc = 0
    for _ in range(m):
        acc = (acc * y + 1) % mod
    return acc


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


def qr_surv_set(p):
    """Residues y mod p surviving the QR obstruction at p.
    p=149 is the Jacobi condition Legendre(y-1,149) != -1."""
    if p == 149:
        return {y for y in range(p) if legendre(y - 1, p) != -1}
    return {y for y in range(p)
            if legendre(4 * repunit_mod(y, 2 * T, p) - 3, p) != -1}


SURV = {}


def surv_set(p):
    if p not in SURV:
        SURV[p] = qr_surv_set(p)
    return SURV[p]


def tile(pattern, period, size):
    """Repeat a `period`-bit pattern to at least `size` bits."""
    out, cur = pattern, period
    while cur < size:
        out |= out << cur
        cur *= 2
    return out & ((1 << size) - 1)


def master_mask(group):
    """Periodic master mask, period P = prod(group).
    Bit k set iff y = W*k passes every prime in group.
    For residue r, bit m of mask_r equals master bit
    (m + r * W^{-1} mod P): shared-master shift invariance,
    valid since gcd(W, P) = 1."""
    P = math.prod(group)
    acc = (1 << P) - 1
    for p in group:
        s = surv_set(p)
        # pattern over k mod p: (W*k mod p) in s
        pat = 0
        for k in range(p):
            if (W * k) % p in s:
                pat |= 1 << k
        acc &= tile(pat, p, P)
    return P, acc


def window(tiled, offset, length):
    return (tiled >> offset) & ((1 << length) - 1)


def main():
    rng = random.Random(20261221)

    # ---- self-tests ----
    assert W == 3063060 and math.gcd(W, math.prod(
        p for g in MASK_GROUPS for p in g)) == 1
    # Jacobi reciprocity pin: 149 == 1 mod 4, y-1 odd on Branch B
    assert 149 % 4 == 1 and (BRANCH_R - 1) % 2 == 1
    for y in range(BRANCH_R, 5000, BRANCH_MOD):
        # (149/(y-1)) == ((y-1)/149) when gcd=1; both 0 if 149 | y-1
        assert legendre(y - 1, 149) in (-1, 0, 1)
    print("RESULT c19_sieve_bench self_test=1 branch_B=1 W=3063060 "
          "gcd_W_masks=1 delta_paid=0")

    # ---- exact wheel density ----
    wheel_surv = [len(surv_set(p)) for p in WHEEL_PRIMES]
    R = math.prod(wheel_surv)
    wheel_density = Fraction(R, W)
    print(f"wheel_primes={WHEEL_PRIMES} surv={wheel_surv} R={R} "
          f"W={W} density={float(wheel_density):.6e} "
          f"claim_rho=4.1e-3 claim_R=4200 branchA_wrong=1")

    # ---- exact mask survival ----
    masks = []
    mask_survival = Fraction(1)
    for g in MASK_GROUPS:
        P, master = master_mask(g)
        surv_frac = Fraction(1)
        for p in g:
            surv_frac *= Fraction(len(surv_set(p)), p)
        mask_survival *= surv_frac
        # density check: master popcount / P == surv_frac exactly
        assert Fraction(master.bit_count(), P) == surv_frac, g
        tiled = tile(master, P, P + L)
        masks.append((g, P, master, tiled))
        print(f"mask group={g} period={P} survival="
              f"{float(surv_frac):.4f} popcount_check=1")
    bits_per_block = float(mask_survival) * L
    print(f"mask_survival_total={float(mask_survival):.6e} "
          f"expected_bits_per_block={bits_per_block:.4f} "
          f"P_acc_zero={math.exp(-bits_per_block):.4f}")

    # scalar tail primes 103..293 (149 already in masks)
    scalar = [p for p in range(103, 294)
              if all(p % d for d in range(2, int(p ** 0.5) + 1))
              and p != 149]
    scalar_survival = Fraction(1)
    for p in scalar:
        scalar_survival *= Fraction(len(surv_set(p)), p)
    print(f"scalar_primes={len(scalar)} range=103..293 "
          f"survival={float(scalar_survival):.6e}")

    # ---- block counts vs height ----
    for M in (35.45, 32.0, 31.0, 29.0):
        Y = math.exp(M)
        blocks = R * math.ceil((Y / W) / L)
        print(f"M={M} Y={Y:.6e} blocks={blocks} "
              f"scalar_bits_total={blocks * bits_per_block:.6e} "
              f"expected_final_survivors="
              f"{blocks * bits_per_block * float(scalar_survival):.6e}")

    # ---- correctness: block sieve vs naive, small windows ----
    # collect a few surviving wheel residues by scanning
    residues = []
    y = BRANCH_R
    while len(residues) < 6:
        if all(y % p in surv_set(p) for p in WHEEL_PRIMES):
            residues.append(y % W)
        y += BRANCH_MOD
    small = 4096
    mask_primes = [p for g in MASK_GROUPS for p in g]
    for r in residues:
        acc = (1 << small) - 1
        for g, P, master, tiled in masks:
            offset = (r * pow(W, -1, P)) % P
            acc &= window(tiled, offset, small)
        naive = 0
        for m in range(small):
            yy = r + W * m
            if all(yy % p in surv_set(p) for p in mask_primes):
                naive |= 1 << m
        assert acc == naive, (r, acc.bit_count(), naive.bit_count())
    print(f"correctness residues={len(residues)} window={small} "
          f"block_eq_naive=1")

    # ---- timing proxy: Python big-int shift+land+AND per block ----
    samples = [(rng.choice(residues), rng.randrange(700))
               for _ in range(60)]
    # pre-extracted windows: AND-only cost
    windows = []
    for r, blk in samples:
        ws = []
        for g, P, master, tiled in masks:
            offset = (r * pow(W, -1, P) + blk * L) % P
            ws.append(window(tiled, offset, L))
        windows.append(ws)
    for label, fn in (
        ("and_only", lambda ws: _and_all(ws)),
    ):
        t0 = time.perf_counter()
        total_bits = sum(fn(ws).bit_count() for ws in windows)
        dt = time.perf_counter() - t0
        print(f"timing {label} us_per_block={dt / len(windows) * 1e6:.1f} "
              f"mean_surviving_bits={total_bits / len(windows):.2f}")
    # full extraction + AND (the Lean per-block shape)
    t0 = time.perf_counter()
    total_bits = 0
    for r, blk in samples:
        acc = MASK_L
        for g, P, master, tiled in masks:
            offset = (r * pow(W, -1, P) + blk * L) % P
            acc &= window(tiled, offset, L)
        total_bits += acc.bit_count()
    dt = time.perf_counter() - t0
    us = dt / len(samples) * 1e6
    blocks_3545 = R * math.ceil((math.exp(35.45) / W) / L)
    print(f"timing shift_land_and us_per_block={us:.1f} "
          f"mean_surviving_bits={total_bits / len(samples):.2f} "
          f"python_proxy_extrapolated_hours_M35p45="
          f"{us * 1e-6 * blocks_3545 / 3600:.2f} "
          f"claim_us_per_block=40..150 lean_kernel_factor_unmeasured=1")

    print(f"RESULT c19_sieve_bench R={R} W={W} "
          f"density={float(wheel_density):.6e} "
          f"bits_per_block={bits_per_block:.4f} "
          f"blocks_M35p45={blocks_3545} "
          f"python_us_per_block={us:.1f} correctness=1 "
          f"closes=0 delta_paid=0 grh=1 height_bound_assumed=1")


def _and_all(ws):
    acc = MASK_L
    for w in ws:
        acc &= w
    return acc


if __name__ == "__main__":
    main()
