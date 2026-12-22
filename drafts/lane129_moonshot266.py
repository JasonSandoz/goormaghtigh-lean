#!/usr/bin/env python3
"""Moonshot266 (lane129) -- cross-slice correspondence pullback C19 -> C_s.

State (STATUS lane127+128 fold, head 8d69180 at brief): H2 OPEN,
closes=0, delta_paid=t9 only, BridgeInputs fields=6, promotions=0,
C19 span 5/6 gap c5+c6=1, isoUsed=0, kerDimUpper=6, GRH=1.
Moonshots through 256 killed (257 Teichmuller Coleman, 258 cubic-field
trace in flight at lane start); this lane is assigned 266, files
drafts/lane129_moonshot266.{py,md,log} only.  No commit/push/dispatch,
no local Lean, no Magma, caps frozen.

Mechanism (new): a nonconstant morphism C19 -> C_s (s<19) of the form
(y,X) |-> (phi(y), X*h(y)), phi=A/B in Q(y), exists iff
  f_s(phi(y)) / f_19(y)  is a square in Q(y),
f_t = 1+4y+...+4y^{2t-1}.  Pullback along such a map sends the known
(full-span at several s) divisor classes of J_s to J_19; a pullback
class with phi=c5+c6=1 would be the missing C19 generator.  This is
NOT 239's pullback arm (v=1+2w(phi(y)) inside C19, no map between
curves), NOT 252 automorphisms of C_t itself (s=19, phi Mobius), NOT
247 Richelot isogeny of J_t, NOT orbit divisors.  Grep
'correspondence|cross-slice|map C19' over drafts/moonshot*.md +
theories{,2}: only theories/t15 + theories2/t20 asides (correspondence
as a research project / differential check), no executed cross-slice
map search.

Necessary conditions used (exact, no false negatives):
(i) Degree/parity: deg f_s(phi)-37 even and >=0 in the sense below,
    so deg phi is odd; deg phi=3 needs 3(2s-1)>=37 i.e. s>=7;
    deg phi=5 needs s>=5.  Mobius phi (deg1) is impossible for s<19
    by degree alone (2s-1<=35<37) -- asserted, not searched.
(ii) Root divisibility: with F_s(A,B)=B^{2s-1} f_s(A/B) in Z[y],
    f_s(phi)/f_19 square in Q(y) implies every root theta of the
    separable f_19 is a root of F_s(A,B) of odd multiplicity, in
    particular f_19 | F_s(A,B) in Q[y]; f_19 monic => quotient in
    Z[y].  Hence for any prime p and theta in F_p with f_19(theta)=0
    mod p, F_s(A(theta),B(theta))=0 mod p.  This F_p-root filter is
    exact: failure at one root kills (phi,s) over Q.
(iii) Survivors get exact gcd(f_19,F_s(A,B)) over Z (sympy); a lift
    additionally needs F_s(A,B)*B^{2s-1}*f_19 to be a square in Q[y]
    up to constant (equivalent to the ratio being a square), checked
    by exact factorisation exponents.

Search space (pre-registered): phi=A/B normalised primitive,
  deg3: A coeffs in [-2,2]^4, B coeffs b0,b1,b2 in [-2,2], b3 in
        [0,2], max(degA,degB)=3; s=7..18.
  deg5: A coeffs in [-1,1]^6, B coeffs b0..b4 in [-1,1], b5 in
        [0,1], max(degA,degB)=5; s=5..18.
  named: Chebyshev T3=4y^3-3y, T5=16y^5-20y^3+5y (B=1), same s ranges.
8 exact F_p roots of f_19 (distinct primes p>1000, found and asserted
in-script) as filters.

PRE-REGISTERED GATE: LIVE (mechanism) iff some (phi,s), s<19, passes
exact gcd degree 37 AND the square-ratio check (pullback phi=c5+c6
scoring then owed; a lift alone does not close the gap).
KILLED for this phi space iff no exact lift.  Controls must pass or
the run is void (assert): phi=y,s=19 passes all roots, gcd deg 37,
square ratio=1; phi=y,s=18 fails the root filter; phi=y+1,s=19 fails;
mutating A=y to A=y+1 breaks f_19 | F_19(A,1).  delta_paid=0,
closes=0 either way.

Run: python3 drafts/lane129_moonshot266.py
"""
import itertools
import math
import os
import sys
import time

import numpy as np
import sympy as sp

T0 = time.time()
y = sp.symbols('y')


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def f_coeffs(t):
    """f_t coeffs low->high: 1, then 4,...,4 (deg 2t-1)."""
    return [1] + [4] * (2 * t - 1)


def poly_from_coeffs(c):
    return sum(int(ci) * y ** i for i, ci in enumerate(c))


def trim(c):
    c = list(c)
    while len(c) > 1 and c[-1] == 0:
        c.pop()
    return c


def deg(c):
    c = trim(c)
    return len(c) - 1 if any(c) else -1


def normalise(A, B):
    """Primitive (A,B) with sign canonical: first nonzero B coeff
    from the top positive (B nonzero required)."""
    A, B = trim(A), trim(B)
    if not any(B):
        return None
    g = 0
    for c in A + B:
        g = math.gcd(g, abs(c))
    if g > 1:
        A = [c // g for c in A]
        B = [c // g for c in B]
    for c in reversed(B):
        if c:
            if c < 0:
                A = [-c2 for c2 in A]
                B = [-c2 for c2 in B]
            break
    return tuple(A), tuple(B)


def phi_space():
    phis = {}  # (A,B) -> degree of phi
    # deg3, coeffs [-2,2]
    for A in itertools.product(range(-2, 3), repeat=4):
        for b012 in itertools.product(range(-2, 3), repeat=3):
            for b3 in range(0, 3):
                B = b012 + (b3,)
                if max(deg(A), deg(B)) != 3:
                    continue
                nb = normalise(A, B)
                if nb:
                    phis[nb] = 3
    n3 = len(phis)
    # deg5, ternary
    for A in itertools.product(range(-1, 2), repeat=6):
        for b04 in itertools.product(range(-1, 2), repeat=5):
            for b5 in range(0, 2):
                B = b04 + (b5,)
                if max(deg(A), deg(B)) != 5:
                    continue
                nb = normalise(A, B)
                if nb and nb not in phis:
                    phis[nb] = 5
    n5 = len(phis) - n3
    # named Chebyshev
    for A, d in [((0, -3, 0, 4), 3), ((0, 5, 0, -20, 0, 16), 5)]:
        nb = normalise(A, (1,))
        if nb not in phis:
            phis[nb] = d
    return phis, n3, n5


def find_roots(k=8, pmin=1000, pmax=4000):
    """Exact (p,theta), p prime >pmin, f_19(theta)=0 mod p, distinct p.
    (theta-1) f_19(theta) = 4 theta^38 - 3 theta - 1; scan with numpy
    modular exponentiation, then assert f_19(theta)=0 directly."""
    out = []
    for p in sp.primerange(pmin, pmax):
        p = int(p)
        th = np.arange(p, dtype=np.int64)
        # theta^38 mod p by squaring
        pw = np.ones(p, dtype=np.int64)
        base = th.copy()
        e = 38
        while e:
            if e & 1:
                pw = pw * base % p
            base = base * base % p
            e >>= 1
        vals = (4 * pw - 3 * th - 1) % p
        cand = [int(t) for t in np.nonzero(vals == 0)[0] if t != 1]
        for t in cand:
            # direct assertion f_19(t)=0 mod p
            s, pw2 = 0, 1
            for _ in range(37):
                pw2 = pw2 * t % p
                s = (s + pw2) % p
            if (1 + 4 * s) % p == 0:
                out.append((p, t))
                break
        if len(out) >= k:
            break
    assert len(out) == k, out
    return out


def eval_coeffs_mod(coeff_mat, theta, p):
    """coeff_mat (N,L) int64 -> values at theta mod p, shape (N,)."""
    vals = np.zeros(coeff_mat.shape[0], dtype=np.int64)
    pw = 1
    for i in range(coeff_mat.shape[1]):
        vals = (vals + coeff_mat[:, i] * pw) % p
        pw = pw * theta % p
    return vals


def root_pass_matrix(Amat, Bmat, theta, p, s_list):
    """(N,len(s_list)) bool: F_s(A(theta),B(theta))==0 mod p.
    B!=0: iff f_s(A/B)==0.  B==0: F_s=4A^{2s-1}, zero iff A==0."""
    Aval = eval_coeffs_mod(Amat, theta, p)
    Bval = eval_coeffs_mod(Bmat, theta, p)
    N = Amat.shape[0]
    out = np.zeros((N, len(s_list)), dtype=bool)
    nz = Bval != 0
    # modular inverses of Bval[nz] via Fermat (p prime, vectorised pow)
    inv = np.ones(N, dtype=np.int64)
    if nz.any():
        b = Bval[nz]
        # pow(b, p-2, p) elementwise by squaring
        res = np.ones_like(b)
        base = b.copy()
        e = p - 2
        while e:
            if e & 1:
                res = res * base % p
            base = base * base % p
            e >>= 1
        inv[nz] = res
    r = Aval * inv % p
    # cumulative f_s(r) for all s: f_s = 1+4*sum_{i=1}^{2s-1} r^i
    pw = np.ones(N, dtype=np.int64)
    cum = np.zeros(N, dtype=np.int64)
    s_index = {s: j for j, s in enumerate(s_list)}
    for i in range(1, 38):
        pw = pw * r % p
        cum = (cum + pw) % p
        if i % 2 == 1:
            s = (i + 1) // 2
            if s in s_index:
                out[:, s_index[s]] = (1 + 4 * cum) % p == 0
    # B==0 rows: pass iff A==0 (all s)
    out[~nz, :] = (Aval[~nz] == 0)[:, None]
    return out


def F_poly(A, B, s):
    """F_s(A,B) = B^{2s-1} f_s(A/B) as sympy Poly in y over ZZ."""
    Ap, Bp = poly_from_coeffs(A), poly_from_coeffs(B)
    n = 2 * s - 1
    expr = Bp ** n + sum(4 * Ap ** i * Bp ** (n - i) for i in range(1, n + 1))
    return sp.Poly(sp.expand(expr), y, domain='ZZ')


def exact_gcd_deg(A, B, s):
    f19 = sp.Poly(poly_from_coeffs(f_coeffs(19)), y, domain='ZZ')
    g = sp.gcd(f19, F_poly(A, B, s))
    return g.degree()


def square_ratio_ok(A, B, s):
    """f_s(A/B)/f_19 square in Q(y) iff F_s(A,B)*B^{2s-1}*f_19 is a
    square up to constant: all factor exponents even."""
    Bp = poly_from_coeffs(B)
    f19 = poly_from_coeffs(f_coeffs(19))
    expr = sp.expand(F_poly(A, B, s).as_expr() * Bp ** (2 * s - 1) * f19)
    _, facs = sp.factor_list(expr, y)
    return all(e % 2 == 0 for _, e in facs)


def main():
    # degree/parity pre-filter assertions
    assert 2 * 18 - 1 < 37, "Mobius phi impossible for s<19 by degree"
    assert 3 * (2 * 6 - 1) < 37 <= 3 * (2 * 7 - 1)
    assert 5 * (2 * 4 - 1) < 37 <= 5 * (2 * 5 - 1)

    roots = find_roots()
    log(f'roots f19 mod p: {roots}')

    # ---- controls (exact) ----
    # phi=y, s=19: passes roots, gcd deg 37, square ratio
    Amat = np.array([[0, 1]], dtype=np.int64)
    Bmat = np.array([[1]], dtype=np.int64)
    for (p, th) in roots:
        pm = root_pass_matrix(Amat, Bmat, th, p, [18, 19])
        assert pm[0, 1], f'control phi=y s=19 must pass root {(p, th)}'
    pm0 = root_pass_matrix(Amat, Bmat, roots[0][1], roots[0][0], [18])
    assert not pm0[0, 0], 'control phi=y s=18 must fail first root'
    assert exact_gcd_deg((0, 1), (1,), 19) == 37
    assert square_ratio_ok((0, 1), (1,), 19)
    # phi=y+1, s=19 fails root filter and gcd
    Amat2 = np.array([[1, 1]], dtype=np.int64)
    fails = [not root_pass_matrix(Amat2, Bmat, th, p, [19])[0, 0]
             for (p, th) in roots]
    assert any(fails), 'control phi=y+1 s=19 must fail some root'
    assert exact_gcd_deg((1, 1), (1,), 19) < 37, 'mutation must break divisibility'
    log('controls PASS: phi=y s=19 lift; phi=y s=18, phi=y+1 s=19 killed')

    phis, n3, n5 = phi_space()
    items = sorted(phis.items())  # [((A,B),d)]
    log(f'phi space: deg3={n3} deg5={n5} named=2 total={len(items)}')
    s_by_deg = {3: list(range(7, 19)), 5: list(range(5, 19))}
    all_s = list(range(5, 19))
    s_index = {s: j for j, s in enumerate(all_s)}

    # allowed (phi,s) mask by degree
    N = len(items)
    allowed = np.zeros((N, len(all_s)), dtype=bool)
    for i, (_, d) in enumerate(items):
        for s in s_by_deg[d]:
            allowed[i, s_index[s]] = True
    total_pairs = int(allowed.sum())
    log(f'(phi,s) pairs allowed by degree/parity: {total_pairs}')

    # pad coefficient matrices to length 6
    Amat = np.zeros((N, 6), dtype=np.int64)
    Bmat = np.zeros((N, 6), dtype=np.int64)
    for i, ((A, B), _) in enumerate(items):
        Amat[i, :len(A)] = A
        Bmat[i, :len(B)] = B

    alive = allowed.copy()
    for k, (p, th) in enumerate(roots):
        # chunk to bound memory
        new_alive = np.zeros_like(alive)
        for lo in range(0, N, 50000):
            hi = min(N, lo + 50000)
            pm = root_pass_matrix(Amat[lo:hi], Bmat[lo:hi], th, p, all_s)
            new_alive[lo:hi] = alive[lo:hi] & pm
        alive = new_alive
        log(f'after root {k} (p={p},theta={th}): alive pairs={int(alive.sum())}')
        if alive.sum() == 0:
            break

    survivors = [(items[i][0], all_s[j])
                 for i, j in zip(*np.nonzero(alive))]
    log(f'root-filter survivors: {len(survivors)}')
    lifts = []
    gcd_degs = []
    for (A, B), s in survivors:
        gd = exact_gcd_deg(A, B, s)
        gcd_degs.append(gd)
        log(f'  survivor A={A} B={B} s={s} exact gcd deg={gd}')
        if gd == 37 and square_ratio_ok(A, B, s):
            lifts.append((A, B, s))
            log(f'  EXACT LIFT A={A} B={B} s={s}')
    verdict = 'LIVE' if lifts else 'KILLED'
    print(f'RESULT lane129_moonshot266 phi_deg3={n3} phi_deg5={n5} '
          f'phi_total={len(items)} pairs={total_pairs} roots={len(roots)} '
          f'survivors={len(survivors)} lifts={len(lifts)} '
          f'span=5/6->5/6 verdict={verdict} isoUsed=0 kerDimUpper=6 '
          f'delta_paid=0 closes=0 grh=1')
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
