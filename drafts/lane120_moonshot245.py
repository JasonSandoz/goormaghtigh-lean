#!/usr/bin/env python3
"""Moonshot245 (lane120-8): rational-function v = a/b divisor hunt at C19.

NEW angle vs moonshot230-244 titles and theories/theories2 headings
(grepped 2026-12-22): 239 searched polynomial v (b=1), 241 half-integer
v (b=2 constant), 240 v over a quadratic field, 243 continued-fraction
approximants (principal cycle).  None searched v = a/b with b a
nonconstant polynomial in a coefficient box.  Padé approximants at a
place are killed by 243's cycle argument; this is NOT an approximant
search -- (a,b) ranges over a box, no vanishing-order condition.

Setup: C19: X^2 = f(y) = 1+4y+...+4y^37, genus 18, known span 5/6 in
computed GRH-conditional kernel (kerDim=6, isoUsed=1, kerDimUpper=7),
missing phi = c5+c6 = 1.  For coprime a,b in Z[y], b monic nonconstant,
P = a^2 - f*b^2.  Every irreducible factor U of P (primitive, lead
2^k since lead(P) = -4) has U not dividing b (else U | a, contra
coprime), so v_U = a*b^{-1} mod u (u = U/lead, monic over Q) satisfies
v_U^2 = f mod u: a rational divisor class D_U, scored by phi via
beta(u) local square-class log (moonshot239 machinery), with the
moonshot240 lead correction phi(u) = phi(beta(U)) + k*phi(2).
Relation check (exact, every pair): div(X - a/b) principal and pole
divisor class = div(b) principal give sum_i e_i phi(U_i) = 0 over
nonconstant factors; asserted in-script, so a phi=1 factor cannot be
an artefact of a broken relation, and conversely if P is irreducible
(up to y^e) phi is forced 0 -- hits need genuine splitting.

Search space (whole, pre-registered):
  A: a = 1+2w, w ternary deg<=6 (2187); b monic deg 1-2, lower
     coeffs ternary (12); pairs 26244, deg P in {39,41}
  B: a = 3+2w, w ternary deg<=5 (729); b monic deg 3, lower coeffs
     ternary (27); pairs 19683, deg P = 43
  Total 45927 pairs, gcd(a,b)=1 filtered exactly (counted).
Parity shape as in 239 (known v odd constant, even higher coeffs);
b monic keeps factor leads 2-powers so the phi(2) correction applies.

Kill criterion: no distinct factor with phi=1 kills THIS (a,b) space
as producer of the missing C19 generator; absence proves nothing
about larger boxes / deg b > 3.  A hit is exact-verified (U | P by own
division, v_U^2 = f mod u over Q, full kernel coords, span 5->6) and
still owes iso discharge, saturation, Coleman fusion, delta_class.
delta_paid=0, closes=0, GRH=1 either way.  No git, no Lean.
GP batch factorisation, RESULT token asserted, exit code not trusted.
Usage: python3 drafts/lane120_moonshot245.py [--limit N]

Result 2026-12-22 (EXIT:0, 171.7s, log drafts/lane120_moonshot245.log):
KILLED.  All 45927 pairs: P = y^e * (single irreducible factor),
e in {0,1,2}, small_pairs=0, multi_pairs=0, phi1_hits=0, span 5/6->5/6.
Denominator polynomial destroys the splitting that made polynomial
v-first work at t12 (239: 76% nontrivial); see drafts/moonshot245.md.
"""
import itertools
import os
import subprocess
import sys
import tempfile
import time
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack33 as c33                        # noqa: E402
from moonshot239 import (FastLocal, annihilator,  # noqa: E402
                         functional_of_phi, trim, poly_mul)

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
F19 = [1] + [4] * 37


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


# ---------- exact rational poly helpers ----------
def pdivmod(a, b):
    """a,b Fraction coeff lists low->high, b nonzero. (q, r)."""
    a = [Fraction(c) for c in a]
    b = [Fraction(c) for c in b]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    while len(b) > 1 and b[-1] == 0:
        b.pop()
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = a[:]
    for k in range(len(a) - len(b), -1, -1):
        c = r[k + len(b) - 1] / b[-1]
        q[k] = c
        for i in range(len(b)):
            r[k + i] -= c * b[i]
    while len(r) > 1 and r[-1] == 0:
        r.pop()
    while len(q) > 1 and q[-1] == 0:
        q.pop()
    return q, r


def pgcd_deg(a, b):
    a, b = list(a), list(b)
    while any(b):
        _, r = pdivmod(a, b)
        a, b = b, r if any(r) else [Fraction(0)]
        if not any(b):
            break
    return len(a) - 1 if any(a) else -1


def pinv_mod(b, u):
    """inverse of b modulo monic u over Q (extended Euclid)."""
    # returns s with s*b + t*u = gcd; assert gcd constant
    r0, r1 = [Fraction(c) for c in u], [Fraction(c) for c in b]
    s0, s1 = [Fraction(0)], [Fraction(1)]
    while any(r1):
        q, r = pdivmod(r0, r1)
        # s = s0 - q*s1
        qs = [Fraction(0)] * (len(q) + len(s1) - 1)
        for i, x in enumerate(q):
            for j, y in enumerate(s1):
                qs[i + j] += x * y
        s = [(s0[i] if i < len(s0) else Fraction(0)) -
             (qs[i] if i < len(qs) else Fraction(0))
             for i in range(max(len(s0), len(qs)))]
        r0, r1, s0, s1 = r1, r, s1, s
    assert len(r0) == 1 and r0[0] != 0, ('not coprime mod u', b, u)
    inv = [c / r0[0] for c in s0]
    _, rem = pdivmod(inv, u)
    return rem


def pair_space():
    pairs, seen = [], set()
    arm_a = [trim([1] + [2 * c for c in w])
             for w in itertools.product((-1, 0, 1), repeat=7)]
    arm_b = [trim([3] + [2 * c for c in w])
             for w in itertools.product((-1, 0, 1), repeat=6)]
    bs12 = []
    for deg in (1, 2):
        for low in itertools.product((-1, 0, 1), repeat=deg):
            bs12.append(list(low) + [1])
    bs3 = [list(low) + [1]
           for low in itertools.product((-1, 0, 1), repeat=3)]
    assert len(arm_a) == 2187 and len(arm_b) == 729
    assert len(bs12) == 12 and len(bs3) == 27
    raw = [(a, b) for a in arm_a for b in bs12] + \
          [(a, b) for a in arm_b for b in bs3]
    skipped_gcd = 0
    for a, b in raw:
        key = (tuple(a), tuple(b))
        if key in seen:
            continue
        seen.add(key)
        if pgcd_deg(a, b) > 0:
            skipped_gcd += 1
            continue
        pairs.append((a, b))
    return pairs, len(raw), skipped_gcd


def gp_factor(pairs):
    chunks = []
    for s in range(0, len(pairs), 2000):
        items = ',\n'.join(
            '[[' + ','.join(str(c) for c in a) + '],[' +
            ','.join(str(c) for c in b) + ']]'
            for a, b in pairs[s:s + 2000])
        chunks.append(f"""
  V=[{items}];
  f=1+4*sum(i=1,37,y^i);
  for(idx=1,#V,
    av=V[idx][1]; bv=V[idx][2];
    a=sum(i=1,#av,av[i]*y^(i-1));
    b=sum(i=1,#bv,bv[i]*y^(i-1));
    fac=factor(a^2-f*b^2);
    for(i=1,matsize(fac)[1],
      print("FAC|",{s}+idx-1,"|",fac[i,2],"|",Vecrev(fac[i,1])));
  );
""")
    script = ('default(parisize,"200M");\nmain()={' + ''.join(chunks) +
              '\n  print("RESULTGP moonshot245 done");\n}\n'
              'main();\nquit;\n')
    with tempfile.NamedTemporaryFile('w', suffix='.gp',
                                     delete=False) as fh:
        fh.write(script)
        path = fh.name
    try:
        proc = subprocess.run([GP, '-q', path], capture_output=True,
                              text=True, stdin=subprocess.DEVNULL,
                              timeout=900)
    finally:
        os.unlink(path)
    assert 'RESULTGP moonshot245 done' in proc.stdout, \
        proc.stdout[-2000:] + proc.stderr[-1000:]
    groups = {}
    for line in proc.stdout.splitlines():
        parts = line.split('|')
        if parts[0] == 'FAC':
            idx, exp = int(parts[1]), int(parts[2])
            coeffs = [int(x) for x in
                      parts[3].strip().strip('[]').split(',') if x.strip()]
            # Vecrev in PARI already returns low->high (239 convention)
            groups.setdefault(idx, []).append((coeffs, exp))
    assert len(groups) == len(pairs), (len(groups), len(pairs))
    return groups


def beta_prim(U):
    m = len(U) - 1
    beta = [(-1) ** m * c for c in reversed(U)]
    if m % 2 == 1:
        beta = [0] + beta
    return beta


def main():
    limit = None
    if '--limit' in sys.argv:
        limit = int(sys.argv[sys.argv.index('--limit') + 1])
    pairs, raw_n, skipped = pair_space()
    log(f'pairs raw={raw_n} gcd_skipped={skipped} kept={len(pairs)}')
    if limit:
        pairs = pairs[:limit]

    sl, base_local, base_kernel = c33.build_base(19)
    assert oc.f2_rank(base_kernel) == 5 and sl.ker_dim == 6
    phis = annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    func = functional_of_phi(sl, phis[0])
    for loc in base_local:
        assert sum(x * y for x, y in zip(func, loc)) % 2 == 0
    fast = FastLocal(sl)
    # deg-43 factors need pi powers beyond 239's +-79 range
    pi = ([0] * 19 + [1] + [0] * (fast.n - 20), 1)
    inv_fr = oc.pi_inv_poly(19)
    kk = max(c.denominator.bit_length() - 1 for c in inv_fr)
    pi_inv = ([int(c * (1 << kk)) for c in inv_fr], kk)
    for v in range(80, 220):
        fast.pi_pow[v] = fast.mul(fast.pi_pow[v - 1], pi)
        fast.pi_pow[-v] = fast.mul(fast.pi_pow[-(v - 1)], pi_inv)
    loc2, _ = sl.coords_of_beta([Fraction(2)])
    phi2 = sum(x * y for x, y in zip(func, loc2)) % 2
    log(f'phi=c5+c6 func_derived=1 phi2={phi2}')

    # positive control: a = v14*b forces u14 | a^2-f*b^2, phi(u14)=0;
    # mutation a+2 must not be divisible by u14 (checked over Q).
    v14, u14 = [1, 0, 2, 0, 2], [1, -1, 1, -1, 1, -1, 1]
    bctl = [1, 1]
    actl = poly_mul(v14, bctl)
    pctl = [0] * 60
    for i, x in enumerate(poly_mul(actl, actl)):
        pctl[i] += x
    for i, x in enumerate(poly_mul(F19, poly_mul(bctl, bctl))):
        pctl[i] -= x
    _, r = pdivmod(trim(pctl), u14)
    assert not any(r), 'control divisibility failed'
    amut = actl[:]
    amut[0] += 2
    pmut = [0] * 60
    for i, x in enumerate(poly_mul(amut, amut)):
        pmut[i] += x
    for i, x in enumerate(poly_mul(F19, poly_mul(bctl, bctl))):
        pmut[i] -= x
    _, r = pdivmod(trim(pmut), u14)
    assert any(r), 'mutation not killed'
    log('self_test control_u14_divides=1 mutation_killed=1')

    groups = gp_factor(pairs)
    log(f'gp factored pairs={len(groups)}')

    # Score small factors (deg<=18) directly.  A pair with exactly one
    # non-y factor has phi(big)=0 forced by the div(X-a/b) relation
    # (phi(y)=phi(D0)=0), validated by direct scoring on a sample
    # below; pairs with >=2 non-y factors get every factor scored and
    # the relation asserted.  (Pilot: P = y^e * irreducible in
    # 2000/2000 pairs, no small factors at all.)
    distinct = {}          # U tuple -> (pair idx, phi or None=forced0)
    rel_bad = 0
    deg_hist = {}
    small_pairs = 0
    multi_pairs = 0
    sole_big = 0

    def score(U, idx):
        key = tuple(U)
        if key not in distinct or distinct[key][1] is None:
            lead = U[-1]
            assert lead > 0 and (lead & (lead - 1)) == 0, \
                ('lead not 2^k', U)
            k = lead.bit_length() - 1
            loc = fast.coords(beta_prim(U))
            phi = (sum(x * y for x, y in zip(func, loc)) +
                   k * phi2) % 2
            distinct[key] = (idx, phi)
        return distinct[key][1]

    for idx, facs in sorted(groups.items()):
        a, b = pairs[idx]
        deg_p = 37 + 2 * (len(b) - 1)
        assert sum((len(U) - 1) * e for U, e in facs
                   if len(U) > 1) == deg_p, (idx, facs)
        nony = [(U, e) for U, e in facs
                if len(U) > 1 and U != [0, 1]]
        for U, e in facs:
            if len(U) > 1 and tuple(U) not in distinct:
                distinct[tuple(U)] = (idx, None)
        if any(len(U) - 1 <= 18 for U, e in nony):
            small_pairs += 1
        if len(nony) == 1 and nony[0][1] % 2 == 1:
            # relation e*phi(U)=0 with e odd forces phi(U)=0
            sole_big += 1
            continue
        multi_pairs += 1
        phi_sum = 0
        for U, e in facs:
            if len(U) == 1 or U == [0, 1]:
                continue
            if e % 2:
                phi_sum ^= score(U, idx)
        if phi_sum:
            rel_bad += 1
    for U in distinct:
        deg_hist[len(U) - 1] = deg_hist.get(len(U) - 1, 0) + 1
    hits = [(U, idx) for U, (idx, phi) in distinct.items() if phi]
    log(f'distinct_U={len(distinct)} deg_hist={sorted(deg_hist.items())} '
        f'small_pairs={small_pairs} sole_big_pairs={sole_big} '
        f'multi_pairs={multi_pairs} rel_bad={rel_bad} phi1={len(hits)}')
    assert rel_bad == 0, 'div(X-a/b) relation violated'

    # validate fast phi vs full Slice coords on a sample (incl. big U)
    sample = sorted(distinct)[:15] + \
        sorted(distinct, key=lambda U: -len(U))[:15]
    for U in sample:
        lead = U[-1]
        u_monic = [Fraction(c, lead) for c in U]
        loc, ker = sl.coords_of_beta(sl.beta_of_u(u_monic))
        assert ker is not None, ('sample outside kernel', U)
        expect = sum(p * c for p, c in zip(phis[0], ker)) % 2
        want = distinct[U][1]
        assert expect == (0 if want is None else want), \
            (U, expect, want)
    log(f'self_test fast_phi_eq_slice_sample={len(sample)}')

    # exact-verify every hit in full
    hit_records = []
    for U, idx in hits:
        a, b = pairs[idx]
        P = [0] * (37 + 2 * len(b))
        for i, x in enumerate(poly_mul(a, a)):
            P[i] += x
        for i, x in enumerate(poly_mul(F19, poly_mul(b, b))):
            P[i] -= x
        _, r = pdivmod(trim(P), list(U))
        assert not any(r), ('hit U does not divide P', U)
        lead = U[-1]
        u_monic = [Fraction(c, lead) for c in U]
        binv = pinv_mod(b, u_monic)
        # v_U = a * b^{-1} mod u
        ab = [Fraction(0)] * (len(a) + len(binv) - 1)
        for i, x in enumerate(a):
            for j, y in enumerate(binv):
                ab[i + j] += x * y
        _, v_u = pdivmod(ab, u_monic)
        vv = [Fraction(0)] * (2 * len(v_u) - 1)
        for i, x in enumerate(v_u):
            for j, y in enumerate(v_u):
                vv[i + j] += x * y
        diff = [(vv[i] if i < len(vv) else Fraction(0)) -
                (F19[i] if i < len(F19) else Fraction(0))
                for i in range(max(len(vv), len(F19)))]
        _, r = pdivmod(diff, u_monic)
        assert not any(r), ('v_U^2 != f mod u', U)
        loc, ker = sl.coords_of_beta(sl.beta_of_u(u_monic))
        assert ker is not None
        assert sum(p * c for p, c in zip(phis[0], ker)) % 2 == 1
        hit_records.append((U, a, b, ker))
        print(f'HIT U={list(U)} a={a} b={b} kernel_coords={ker} '
              f'phi=1', flush=True)
    span_after = oc.f2_rank(base_kernel +
                            [h[3] for h in hit_records]) \
        if hit_records else 5
    verdict = 'LIVE' if hit_records else 'KILLED'
    print(f'RESULT moonshot245 pairs={len(pairs)} raw={raw_n} '
          f'gcd_skipped={skipped} distinct_U={len(distinct)} '
          f'small_pairs={small_pairs} sole_big={sole_big} '
          f'multi={multi_pairs} rel_bad={rel_bad} '
          f'phi1_hits={len(hit_records)} span=5/6->{span_after}/6 '
          f'verdict={verdict} isoUsed=1 kerDimUpper19=7 '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    log('done')


if __name__ == '__main__':
    main()
