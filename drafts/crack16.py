#!/usr/bin/env python3
"""Moonshot crack16: general-v cyclotomic orbit divisors.

Context (repo state 2026-12-21): H2 open, ~83/57% judgement.
crack4/crack13 found cyclotomic orbit divisors D_d=(u=Phi_d(y), v) in
J_t(Q) for three families (A: d|2t-1, v=1; B: d|2t-3, v=2y+1;
C: d|2t, 3|d, v=2y^{d/3}+1; f_t=4R_{2t}(y)-3, R_m=sum_{i<m} y^i),
with Selmer-kernel span{D0,orbit} = 3/5 (t17), 9/11 (t18), 3/6 (C19).
crack13's extended search only allowed binomial v=a*y^k+b, |a|,|b|<=4,
d<=160.  Missing span dimensions are 2,2,3 at the hard targets.

NEW CLAIM TESTED: there are further cyclotomic orbit divisors with
GENERAL rational v (deg v < phi(d)), i.e. Phi_d | v^2-f_t in Q[y],
equivalently alpha_d := f_t(zeta_d) is a square in Q(zeta_d)
(v = the representing polynomial of sqrt(alpha_d); Galois
equivariance is automatic for a polynomial v).  Such a D_d has
delta(D_d)=Phi_d(z) mod squares (phi(d) even, Phi_d palindromic;
d=2 handled by -z*Phi_2(z)), so its kernel coords are computable by
crack13's split-prime Legendre functionals, and it could fill the
missing span dimensions -- repricing Stoll cond1/cond2 (sigma rank =
span dim in crack13), Coleman annihilator dimension, and the
remaining-quotient Cassels-Tate question (gap 2 at t17/t18).

Exact screening (no CAS/heavy): if v exists and p = 1 mod d is prime,
r in F_p of exact order d, p not dividing denominators of v, then
f_t(r) = v(r)^2 in F_p, so Legendre(f_t(r)/p) != -1.  A single
(p,r) with Legendre = -1 is an exact kill witness for that d
(denominator caveat: v may be taken in Z[y] up to a rational square
factor?  NO -- see below; the screen is therefore run as follows:
v in Q[y], Phi_d monic, v^2-f_t = Phi_d * w with w in Q[y].
Clearing denominators: (Nv)^2 - N^2 f_t = Phi_d*(N^2 w), Nv in Z[y].
Mod p with p not | N: f_t(r) is a square in F_p.  For a FIXED d,
all but finitely many split primes p are usable; a kill witness at
one p could in principle be a denominator prime.  Hence a d is only
declared killed here after Legendre=-1 at >=3 distinct split primes
-- still not a proof for a hypothetical v with >=3 denominator
primes, so survivors/kills are labelled SCREENED, and any survivor
must be promoted by exact v reconstruction + exact division check
before it counts.  Conversely the known-family controls must survive
every prime, validating the screen direction.)

Range: d=2..360, first 16 split primes p=1 mod d per d.
Calibration: t=7,13 known families survive; mutation f_t+2 at t17
must kill the known d=3 (f=1 there, f+2=3, Legendre(3/p) varies).
Targets t=17,18,19.

PRE-REGISTERED KILL CRITERION: kill crack16 as a closure route if
  (K1) a known-family control is screened out (method invalid), or
  (K2) no NEW d survives screening at any target t17/t18/C19
       (general-v cyclotomic family exhausted in d<=360), or
  (K3) new survivors exist but exact v reconstruction fails for all,
       or every reconstructed D_d has coords inside the existing
       span{D0,orbit} (span does not grow).
Pass = new d + exact v with Phi_d | v^2-f_t verified by exact
division + coords outside existing span at >=1 target.
delta_paid=0 closes=0 regardless: coords are in the GRH-conditional
computed kernel; Mumford reduction when phi(d)>g, independence in
J(Q) tensor Q, saturation, cond2/Coleman wiring all owed.

Exact integer/modular arithmetic only.  No git, no Lean, no CAS/heavy.
Friction footer at end.
"""
import os
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crack13  # Slice, orbit_divisors, cyclotomic, f2_rank (no main on import)

DMAX = 360
NPRIMES = 16
KILL_WITNESSES = 3


def primes_upto(n):
    sieve = [True] * (n + 1)
    ps = []
    for i in range(2, n + 1):
        if sieve[i]:
            ps.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return ps


PRIMES = primes_upto(200000)


def prime_factors(n):
    out, m, p = [], n, 2
    while p * p <= m:
        if m % p == 0:
            out.append(p)
            while m % p == 0:
                m //= p
        p += 1 if p == 2 else 2
    if m > 1:
        out.append(m)
    return out


def f_mod(t, r, p, shift=0):
    """f_t(r) = 4*R_{2t}(r)-3, R_m=sum_{i<m} r^i (mod p), plus shift.
    f_t(0)=1, f_t(-1)=-3, f_t(1)=8t-3."""
    if r % p == 1:
        s = (2 * t) % p
    else:
        s = (pow(r, 2 * t, p) - 1) * pow(r - 1, -1, p) % p
    return (4 * s - 3 + shift) % p


def split_primes(d, count=NPRIMES):
    """First `count` primes p = 1 mod d (p > d automatically for d>=2,
    except p=d+1 prime cases where p does not divide d either)."""
    out = []
    for p in PRIMES:
        if (p - 1) % d == 0:
            out.append(p)
            if len(out) == count:
                return out
    return out


def element_of_order(d, p):
    """r in F_p^* of exact order d (requires d | p-1)."""
    facs = prime_factors(d)
    for h in range(2, p):
        r = pow(h, (p - 1) // d, p)
        if all(pow(r, d // q, p) != 1 for q in facs):
            return r
    raise AssertionError((d, p))


def screen(t, d, shift=0, nprimes=NPRIMES):
    """Returns (neg_witnesses, zero_count, primes_used).
    neg_witnesses: list of (p, r) with Legendre(f_t(r)+shift) = -1."""
    neg, zeros, used = [], 0, 0
    for p in split_primes(d, nprimes):
        r = element_of_order(d, p)
        # sanity: r is a root of Phi_d mod p when phi(d) small enough
        # to check cheaply via order (exact order d <=> Phi_d(r)=0 mod p
        # for p not | d, which holds since p = 1 mod d, p > d or p=d+1
        # with gcd(p,d)=1).
        val = f_mod(t, r, p, shift)
        used += 1
        if val == 0:
            zeros += 1
            continue
        if pow(val, (p - 1) // 2, p) == p - 1:
            neg.append((p, r))
            if len(neg) >= KILL_WITNESSES and shift == 0:
                # enough witnesses to declare screened-out; still
                # record only first KILL_WITNESSES for brevity
                pass
    return neg, zeros, used


def phi(n):
    out, m = n, n
    for q in prime_factors(n):
        out = out // q * (q - 1)
    return out


def _solve_complex(A, b):
    """Gaussian elimination, small dense complex system."""
    n = len(b)
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        if abs(M[piv][col]) < 1e-12:
            return None
        M[col], M[piv] = M[piv], M[col]
        for r in range(n):
            if r != col and M[r][col] != 0:
                factor = M[r][col] / M[col][col]
                M[r] = [x - factor * y for x, y in zip(M[r], M[col])]
    return [M[i][n] / M[i][i] for i in range(n)]


def _verify_v(t, d, v):
    """Exact check Phi_d | v^2 - f_t in Q[y]."""
    u = crack13.cyclotomic(d)
    f = crack13.f_coeffs(t)
    v2 = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            v2[i + j] += a * b
    diff = [Fraction(0)] * max(len(v2), len(f))
    for i in range(len(diff)):
        diff[i] = (v2[i] if i < len(v2) else Fraction(0)) - \
                  (Fraction(f[i]) if i < len(f) else Fraction(0))
    _, rem = crack13.poly_divmod(diff, u)
    return all(c == 0 for c in rem)


def try_exact_sqrt(t, d):
    """Attempt exact v in Q[y], deg<phi(d), v^2 = f_t mod Phi_d.

    Numeric guess + exact verification: roots zeta^k (k coprime to d),
    alpha_k = f_t(zeta^k); enumerate sqrt sign patterns modulo global
    flip (phi(d)<=12 only), interpolate v coefficients over C, round
    to rationals with denominator<=64, and accept ONLY if exact
    polynomial division Phi_d | v^2-f_t passes.  The numeric step is
    a guess generator; soundness rests entirely on the exact check.
    Returns v coeff list (Fractions, low->high) or None."""
    import cmath
    import math
    ph = phi(d)
    if ph > 12:
        print(f"  sqrt_reconstruction d={d} phi={ph}>12 skipped")
        return None
    ks = [k for k in range(1, d) if math.gcd(k, d) == 1]
    assert len(ks) == ph
    roots = [cmath.exp(2j * math.pi * k / d) for k in ks]
    # alpha_k = 4*R_{2t}(zeta^k)-3, exact geometric sum over C
    alphas = []
    for z in roots:
        s = sum(z ** i for i in range(2 * t))
        alphas.append(4 * s - 3)
    sqrts = [cmath.sqrt(a) for a in alphas]
    # Vandermonde rows [1, z, z^2, ..., z^{ph-1}]
    A = [[z ** j for j in range(ph)] for z in roots]
    for mask in range(1 << (ph - 1)):
        signs = [1] + [1 if (mask >> (i - 1)) & 1 else -1
                       for i in range(1, ph)]
        b = [s * w for s, w in zip(signs, sqrts)]
        coeffs = _solve_complex([row[:] for row in A], b[:])
        if coeffs is None:
            continue
        v = []
        ok = True
        for c in coeffs:
            if abs(c.imag) > 1e-6:
                ok = False
                break
            frac = Fraction(c.real).limit_denominator(64)
            if abs(float(frac) - c.real) > 1e-6:
                ok = False
                break
            v.append(frac)
        if ok and _verify_v(t, d, v):
            return v
    print(f"  sqrt_reconstruction d={d} no sign pattern verified")
    return None


def main():
    # --- self-tests ---
    # f_t(0)=1 (known point (0,1)); f_t(-1)=-3 for all t
    for t in (7, 13, 17, 18, 19):
        assert f_mod(t, 0, 101) == 1
        assert f_mod(t, 100, 101) == (-3) % 101
    # element_of_order sanity
    for d, p in ((3, 7), (6, 13), (12, 37), (34, 103)):
        r = element_of_order(d, p)
        assert pow(r, d, p) == 1
        assert all(pow(r, d // q, p) != 1 for q in prime_factors(d))
    print("self_test f_values=1 order_elements=1")

    # --- mutation control: f+2 at t17 must kill known d=3 ---
    neg, zeros, used = screen(17, 3, shift=2)
    mutation_ok = len(neg) >= KILL_WITNESSES
    print(f"mutation t=17 d=3 f+2 neg_witnesses={len(neg)} "
          f"first={neg[:1]} killed={int(mutation_ok)}")

    summary = {}
    controls_ok = mutation_ok
    for t in (7, 13, 17, 18, 19):
        known = {dv["d"] for dv in crack13.orbit_divisors(t)}
        survivors, screened_out, borderline = [], 0, []
        for d in range(2, DMAX + 1):
            neg, zeros, used = screen(t, d)
            if len(neg) >= KILL_WITNESSES:
                screened_out += 1
            elif neg:
                borderline.append((d, neg))
            else:
                survivors.append(d)
        # confirmation: survivors + borderline re-screened at 64 split
        # primes (denominator-prime caveat: a genuine v can only fail
        # at primes dividing its coefficient denominator)
        confirmed = []
        for d in survivors + [d for d, _ in borderline]:
            neg64, zeros64, used64 = screen(t, d, nprimes=64)
            print(f"  confirm t={t} d={d} neg64={len(neg64)} "
                  f"zeros64={zeros64} used64={used64}")
            if len(neg64) < KILL_WITNESSES:
                confirmed.append(d)
        survivors = confirmed
        known_survive = known.issubset(set(survivors))
        if not known_survive:
            controls_ok = False
        new = [d for d in survivors if d not in known]
        print(f"t={t} known_d={sorted(known)} known_survive="
              f"{int(known_survive)} survivors={survivors} "
              f"new_survivors={new} borderline={borderline} "
              f"screened_out={screened_out}/{DMAX - 1}")
        summary[t] = {"known": known, "new": new, "survivors": survivors}

    # --- promote new survivors at targets: exact v + coords + span ---
    span_grew = []
    for t in (17, 18, 19):
        new = summary[t]["new"]
        if not new:
            continue
        sl = crack13.Slice(t)
        # existing span coords
        coords = []
        sol, rank, bad, neq = sl.coords_of_delta([0, -1])
        assert sol is not None and bad == 0
        coords.append(sol)
        for dv in crack13.orbit_divisors(t):
            s_i, _, bad_i, _ = sl.coords_of_delta(dv["delta"])
            assert s_i is not None and bad_i == 0
            coords.append(s_i)
        base_span = crack13.f2_rank(coords)
        for d in new:
            v = try_exact_sqrt(t, d)
            ph = phi(d)
            if ph % 2 == 0:
                delta = crack13.cyclotomic(d)
            else:
                delta = [0] + [-c for c in crack13.cyclotomic(d)]
            sol_d, _, bad_d, neq_d = sl.coords_of_delta(delta)
            grew = (sol_d is not None
                    and crack13.f2_rank(coords + [sol_d]) > base_span)
            print(f"t={t} new_d={d} phi={ph} exact_v="
                  f"{v if v is not None else None} coords={sol_d} "
                  f"inconsistent={bad_d} base_span={base_span} "
                  f"ker={sl.ker} span_grows={int(grew)}")
            if v is not None and grew:
                span_grew.append((t, d))
                coords.append(sol_d)
                base_span += 1
        # sigma rank of enlarged span (cond1 shape: sigma injective
        # on span iff sigma_rank == span dim)
        ex = sl.export
        if "sigmaMatrix" in ex.get("stollSigma", {}):
            sigma = ex["stollSigma"]["sigmaMatrix"]
            if len(sigma[0]) == sl.ker:
                sig_vecs = [[sum(sigma[r][j] * c[j]
                                  for j in range(sl.ker)) % 2
                             for r in range(len(sigma))]
                            for c in coords]
                print(f"t={t} enlarged_span={crack13.f2_rank(coords)} "
                      f"sigma_rank={crack13.f2_rank(sig_vecs)} "
                      f"ker={sl.ker}")

    # --- pattern screen: is d=14/t19 part of a family? t=4..22 ---
    pattern = {}
    for t in range(4, 23):
        if t in summary:
            pattern[t] = summary[t]["new"]
            continue
        known = {dv["d"] for dv in crack13.orbit_divisors(t)}
        new = []
        for d in range(2, DMAX + 1):
            if d in known:
                continue
            neg, _, _ = screen(t, d)
            if len(neg) < KILL_WITNESSES:
                neg64, _, _ = screen(t, d, nprimes=64)
                if len(neg64) < KILL_WITNESSES:
                    new.append(d)
        pattern[t] = new
    print(f"pattern_new_survivors_t4_22={pattern}")
    # family explanation: d=14 survivor at t=5,12,19 (t=5 mod 7).
    # y primitive 14th root: sum_{i<14} y^i=0, so R_{2t}(y) depends
    # only on 2t mod 14; 2t=10 mod 14 iff t=5 mod 7, and then
    # v=1+2y^2+2y^4 satisfies Phi_14 | v^2-f_t exactly (verified
    # below incl. t=26, outside the screened range; mutation t=20
    # must fail).
    v14 = [Fraction(1), Fraction(0), Fraction(2), Fraction(0),
           Fraction(2), Fraction(0)]
    fam = {t: _verify_v(t, 14, v14) for t in (5, 12, 19, 26, 20)}
    print(f"family_d14_v_1_2y2_2y4 exact_division={fam}")
    assert fam == {5: True, 12: True, 19: True, 26: True, 20: False}

    targets_new = {t: summary[t]["new"] for t in (17, 18, 19)}
    kill = (not controls_ok) or (not span_grew)
    print(f"RESULT crack16 controls_ok={int(controls_ok)} "
          f"new_survivors_t17={targets_new[17]} "
          f"new_survivors_t18={targets_new[18]} "
          f"new_survivors_t19={targets_new[19]} "
          f"span_grew={span_grew} kill_as_closure={int(kill)} "
          f"delta_paid=0 closes=0 grh=1")
    print("Friction footer: crack13's extended orbit search restricted "
          "v to binomials a*y^k+b with |a|,|b|<=4, so 'no new orbit "
          "divisors' was only proved in that shape; general v is a "
          "square-class question for f_t(zeta_d) in Q(zeta_d), screened "
          "exactly by Legendre(f_t(r)/p) at split primes p=1 mod d. "
          "Rule: orbit-divisor exhaustion claims state the v shape "
          "(binomial vs general), d range, split-prime count, and "
          "denominator-witness count; a screened survivor is a "
          "candidate until exact v division and coords outside the "
          "existing span are exhibited, and phi(d)>g reduction plus "
          "independence/saturation remain owed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
