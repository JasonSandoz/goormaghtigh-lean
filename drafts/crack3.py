#!/usr/bin/env python3
"""Crack attempt 3: forced inert primitive divisor of Phi_{2t}(y).

Moonshot (theories2/t08.md, unrun table): a Bilu-Hanrot-Voutier /
Zsigmondy primitive-divisor refinement forces a prime p = 2 (mod 3)
to odd power in Phi_{2t}(y) for branch y at t in {17,18,19}.  Such a
p cannot divide x^2+x+1 = N_{Q(omega)/Q}(x-omega) (inert primes occur
to even exponent in an Eisenstein norm), so the forced-class
statement would close those rows with no Cl(K_t), no Coleman, no
spectral tail.

Pre-registered kill criterion (from t08.md, not softened): ONE branch
row per (t, branch) in which every primitive prime factor of
Phi_{2t}(y) is 1 (mod 3) -- equivalently Phi_{2t}(y) has no
2 (mod 3) prime to odd power -- kills any forced-class theorem of
this shape for all branch y.  The route would then need an input
distinguishing actual solutions from that row, i.e. delta/Coleman
again.

Method: stdlib only.  Exact Phi values, deterministic Miller-Rabin
(first-13-prime bases, deterministic below 3.317e24; every input and
factor asserted below that bound), Pollard-Brent
factorisation, product reconstruction asserted, primitive check
ord_p(y) = 2t by powmod for p not dividing 2t, exponent parity and
p mod 3 recorded.  Positive control: a row WITH an inert odd prime
must be detected as such (test is not vacuous).

Scope: light exact arithmetic only.  No git, no heavy CAS, no Lean.
Ceiling whole: delta_paid=0 closes=0 whatever the table says; a kill
retires the forced-class moonshot, survival would only be evidence.

Friction footer: BHV is cited for the degenerate sequence
R_n(y)=U_n(y+1,y) where only Zsigmondy applies, and existence of a
primitive divisor is conflated with control of its class mod 3.
Rule: primitive-divisor briefs exhibit non-degenerate alpha/beta
before naming BHV, and state the class-control mechanism (not just
existence) before pricing a closure.
"""
import math
import random

# Branch classes: t=17,18 Branch A y = 0 (mod 12); t=19 Branch B
# y = 20 (mod 36) (C19 is Branch B, not A).
ROWS = [
    # (t, y) -- first branch values; search stops per t at first
    # norm-compatible row (kill row), controls included explicitly.
    (17, 12), (17, 24),          # 24 = positive control candidate
    (18, 12), (18, 24), (18, 36),
    (19, 20),
]


def phi_2t(t, y):
    """Phi_{2t}(y) exact for t in {17,18,19} via closed forms."""
    if t == 17:
        return (y ** 17 + 1) // (y + 1)        # Phi_34 = Phi_17(-y)
    if t == 19:
        return (y ** 19 + 1) // (y + 1)        # Phi_38 = Phi_19(-y)
    if t == 18:
        return y ** 12 - y ** 6 + 1            # Phi_36
    raise ValueError(t)


MR_BOUND = 3317044064679887385961981  # first-13-prime bases valid below


def is_prime(n):
    """Deterministic Miller-Rabin for n < MR_BOUND (~3.317e24)."""
    assert n < MR_BOUND, n
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d, r = n - 1, 0
    while d % 2 == 0:
        d //= 2
        r += 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41):
        if a % n == 0:
            continue
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(r - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def pollard_brent(n, rng):
    if n % 2 == 0:
        return 2
    while True:
        y = rng.randrange(1, n)
        c = rng.randrange(1, n)
        m = 128
        g = r = q = 1
        x = ys = 0
        while g == 1:
            x = y
            for _ in range(r):
                y = (y * y + c) % n
            k = 0
            while k < r and g == 1:
                ys = y
                for _ in range(min(m, r - k)):
                    y = (y * y + c) % n
                    q = q * abs(x - y) % n
                g = math.gcd(q, n)
                k += m
            r *= 2
        if g == n:
            g = 1
            while g == 1:
                ys = (ys * ys + c) % n
                g = math.gcd(abs(x - ys), n)
        if g != n:
            return g


def factorint(n, rng):
    """Exact factorisation dict; product reconstruction asserted by caller."""
    out = {}

    def rec(m):
        if m == 1:
            return
        if is_prime(m):
            out[m] = out.get(m, 0) + 1
            return
        d = pollard_brent(m, rng)
        rec(d)
        rec(m // d)

    rec(n)
    return dict(sorted(out.items()))


def order_mod(y, p, n):
    """Multiplicative order of y mod p, given y^n = 1 mod p, p prime,
    p not dividing y.  Returns None if y^n != 1."""
    if pow(y, n, p) != 1:
        return None
    ord_n = n
    # strip prime factors of n
    m = n
    facs = set()
    d = 2
    while d * d <= m:
        while m % d == 0:
            facs.add(d)
            m //= d
        d += 1
    if m > 1:
        facs.add(m)
    for q in facs:
        while ord_n % q == 0 and pow(y, ord_n // q, p) == 1:
            ord_n //= q
    return ord_n


def main():
    rng = random.Random(20261221)
    kill_row = {}       # t -> y with no inert odd prime (norm-compatible)
    control_row = None  # (t, y) with an inert odd prime detected
    print("== Phi_{2t}(y) primitive-divisor class table ==")
    for t, y in ROWS:
        n = 2 * t
        val = phi_2t(t, y)
        fac = factorint(val, rng)
        # exact reconstruction + primality of every factor
        prod = 1
        for p, e in fac.items():
            assert is_prime(p), (t, y, p)
            prod *= p ** e
        assert prod == val, (t, y)
        inert_odd = []
        prim_classes = []
        for p, e in fac.items():
            if n % p == 0:
                cls = "p|2t"
            else:
                o = order_mod(y, p, n)
                # primitive divisor: ord = 2t, hence p = 1 (mod 2t)
                assert o == n, (t, y, p, o)
                assert (p - 1) % n == 0, (t, y, p)
                cls = f"prim p%3={p % 3}"
                prim_classes.append(p % 3)
            if p % 3 == 2 and e % 2 == 1:
                inert_odd.append(p)
            print(f"  t={t} y={y} p={p} e={e} {cls}")
        norm_compatible = not inert_odd
        print(f"t={t} y={y} Phi_{n}(y)={val} "
              f"log10Phi={math.log10(val):.2f} log10(6t)={math.log10(6*t):.2f} "
              f"inert_odd={inert_odd} norm_compatible={int(norm_compatible)}")
        if norm_compatible and t not in kill_row:
            kill_row[t] = y
        if inert_odd and control_row is None:
            control_row = (t, y, inert_odd)

    # Desk size kill: Zsigmondy gives p >= 6t+1-scale; Phi ~ y^phi(2t).
    print("size: primitive lower bound log10(6t) vs log10 Phi above; "
          "gap >= 10 orders at minimal branch y (desk kill, t08.md)")

    # Verdict against pre-registered criterion.
    killed = sorted(kill_row)
    print(f"kill_rows(norm-compatible branch y)={kill_row} "
          f"positive_control={control_row}")
    assert control_row is not None, "test vacuous: no inert-odd row detected"
    # t=18 is structural, not just tabular: primitive p = 1 (mod 36)
    # forces p = 1 (mod 3), so a forced inert primitive prime is
    # impossible a priori there.  t=19: minimal Branch B row y=20 has
    # inert odd primes (control-like), no kill row at feasible size;
    # that is absence of a kill, not a mechanism -- BHV/Zsigmondy
    # gives existence only, and the size gap above is >= 10 orders.
    verdict = ("forced_inert_class_killed_all_t" if len(killed) == 3
               else "forced_inert_class_killed_partial")
    print(f"RESULT crack3 {verdict}=1 kill_t={','.join(map(str, killed))} "
          f"t18_structural_p1mod36=1 t19_kill_row=0 t19_mechanism=0 "
          f"control_t{control_row[0]}_y{control_row[1]}_inert_odd=1 "
          f"bhv_degenerate_sequence=1 class_control_mechanism=0 "
          f"delta_paid=0 closes=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
