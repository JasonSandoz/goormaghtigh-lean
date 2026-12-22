#!/usr/bin/env python3
"""t12 R10 HIT verifier (swarm126): independent exact recomputation.

Spec: drafts/swarm117_t12_dispatch_spec.md R10 + H1/H2 (folded
swarm125), wrapper contract drafts/swarm125_t12_wrapper.md.
H2 OPEN, span 5/7 gap 2, GRH=1, delta_paid=0, closes=0, caps frozen.

H2 input contract: computational inputs are u, v, candidate_ref and
the pinned export sha256 ONLY (positional args, or env T12_U /
T12_V / T12_CANDIDATE_REF / T12_SHA256 as the wrapper hook sets).
Producer coords (--producer-coords / T12_PRODUCER_COORDS), also_refs
(--also-refs / T12_ALSO_REFS) and P4 owner_lane/factor_subset/v_mod
(--owner-lane/--factor-subset/--v-mod, env T12_OWNER_LANE/
T12_FACTOR_SUBSET/T12_V_MOD) are pass-through metadata, never inputs
to the recomputation; producer coords are consulted only after the
coords are recomputed. No producer code is imported (no t12_p2_pilot,
crack19, mumford_gap, orbit_coords): polynomial arithmetic, the dyadic
local square-class log, F2 linear algebra and the export parse are
reimplemented here so a producer coords-path bug cannot reproduce
itself. The mathematics is the pinned one: t=12, f12 coeffs
[1]+[4]*23, delta = (-1)^m u(theta), theta=1/z, i.e. beta =
(-1)^m rev(u) times z if m odd; local coords at P2 in R2/8R2
(pi=z^12/2, basis z^i i<12 and pi z^i i<11, pi^2=1+3*sum_{j<23} z^j,
g=z^23+4*sum_{i<23} z^i); ambient solve Aamb a = local, pairing
P a, kernel solve sigma c = P a, all over F2 from the pinned export
drafts/t12_selmer_fast_v3.json (sha256 asserted on raw bytes, and
the supplied sha must equal the pin). Base {D0,D3,D6,D7,D12} coords
pinned below, rank 5; screen e(c)=(c[4], c[3]^c[5]).

Checks in section-6 order: monic, 1<=deg_u<=11, c0!=0, squarefree,
deg_v<deg_u, exact u | v^2-f12 over Q, coords recomputed (kernel
None => outside_ambient), producer-coords match, e!=0, rank
cross-check (e!=(0,0)) == (rank(base+[c])==6). One RESULT line,
R10 fields exactly, in R10 order; coords/e_type present iff the
coords stage was reached (H1: coords_mismatch, e_zero,
rank_crosscheck, confirmed), absent otherwise, never invented.
also_refs empty prints as also_refs=[] (judgement pin); u/v/coords
print compact, no spaces. Exit 0 whenever a RESULT is emitted
(confirmed or rejected); exit 2 with NO RESULT on input/integrity
refusal (bad parse, sha mismatch, incomplete P4 pass-through,
calibration failure) so the wrapper authors wrapper_unverified
rather than a verdict being invented. Hard 300s cap is the
wrapper's (R10); no cap override exists here. Span is recomputed
(rank base / rank base+[c]) as part of the cross-check and asserted
in log_asserts_ok; R10's exact field list has no span field, so
none is emitted.

Judgement pins for main to ratify: reject_reason=outside_ambient
(R10's list has no token for kernel None; coords/e_type absent per
H1 since no coords exist), also_refs=[] empty form, exit codes
above, P4 pass-through required iff candidate_ref starts with P4
or any P4 field is supplied. Since swarm127 the wrapper hook
forwards producer coords as T12_PRODUCER_COORDS (comparison
target only), so coords_mismatch fires through the hook; main
may also supply --producer-coords directly.

Default mode is --self-test only (known gens + mutations +
labelled synthetic confirmed/rank/outside cases via test-only
overrides the CLI cannot set). No denominator run, no GHA, no git.
"""
import argparse
import hashlib
import json
import math
import os
import re
import sys
import time
from fractions import Fraction

T_START = time.monotonic()
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXPORT = os.path.join(REPO, 'drafts', 't12_selmer_fast_v3.json')
EXPORT_SHA256 = ('b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195'
                 '261d9915a1c21fb01')
T, N = 12, 23                      # slice, e = 2t-1 = deg g
F12 = [Fraction(1)] + [Fraction(4)] * 23
BASE = {'D0': [0, 0, 0, 1, 0, 1, 0], 'D3': [0, 1, 0, 0, 0, 0, 1],
        'D6': [1, 0, 0, 0, 0, 0, 0], 'D7': [1, 0, 1, 1, 0, 1, 1],
        'D12': [0, 1, 0, 0, 0, 0, 0]}
NAMED = dict(BASE, D21=[1, 1, 1, 0, 0, 0, 0], D23=[0, 0, 0, 1, 0, 1, 0],
             D24=[0, 0, 1, 0, 0, 0, 0])


# ---------- exact polynomials over Q, coeffs low -> high ----------
def trim(p):
    p = [Fraction(c) for c in p]
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p or [Fraction(0)]


def deg(p):
    p = trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1


def poly_mul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return trim(out)


def poly_rem(a, b):
    """Remainder of a modulo b over Q (b nonzero)."""
    a, b = trim(a), trim(b)
    assert deg(b) >= 0
    while deg(a) >= deg(b) and deg(a) >= 0:
        k, c = deg(a) - deg(b), a[-1] / b[-1]
        a = trim([a[i] - (c * b[i - k] if 0 <= i - k < len(b) else 0)
                  for i in range(len(a))])
    return a


def poly_gcd_deg(a, b):
    while deg(b) >= 0:
        a, b = b, poly_rem(a, b)
    return deg(a)


def cyclo(d):
    if d == 1:
        return [Fraction(-1), Fraction(1)]
    num = [Fraction(-1)] + [Fraction(0)] * (d - 1) + [Fraction(1)]
    for e in range(1, d):
        if d % e == 0:
            # exact division by monic cyclo(e)
            q = [Fraction(0)] * (len(num) - len(cyclo(e)) + 1)
            rem = num[:]
            div = cyclo(e)
            for i in range(len(q) - 1, -1, -1):
                q[i] = rem[i + len(div) - 1]
                for j in range(len(div)):
                    rem[i + j] -= q[i] * div[j]
            assert all(x == 0 for x in rem)
            num = trim(q)
    return num


# ---------- F2 linear algebra ----------
def f2_rank(vecs):
    mat = [v[:] for v in vecs if any(v)]
    rank = 0
    for c in range(len(mat[0]) if mat else 0):
        piv = next((i for i in range(rank, len(mat)) if mat[i][c]), None)
        if piv is None:
            continue
        mat[rank], mat[piv] = mat[piv], mat[rank]
        for i in range(len(mat)):
            if i != rank and mat[i][c]:
                mat[i] = [x ^ y for x, y in zip(mat[i], mat[rank])]
        rank += 1
    return rank


def f2_solve(mat, rhs):
    """Particular solution of mat x = rhs over F2, or None."""
    rows, cols = len(mat), len(mat[0])
    aug = [row[:] + [rhs[i]] for i, row in enumerate(mat)]
    piv_cols, r0 = [], 0
    for c in range(cols):
        piv = next((i for i in range(r0, rows) if aug[i][c]), None)
        if piv is None:
            continue
        aug[r0], aug[piv] = aug[piv], aug[r0]
        for i in range(rows):
            if i != r0 and aug[i][c]:
                aug[i] = [x ^ y for x, y in zip(aug[i], aug[r0])]
        piv_cols.append(c)
        r0 += 1
        if r0 == rows:
            break
    if any(all(aug[i][c] == 0 for c in range(cols)) and aug[i][cols]
           for i in range(rows)):
        return None
    x = [0] * cols
    for i, c in enumerate(piv_cols):
        x[c] = aug[i][cols]
    assert [sum(mat[i][j] * x[j] for j in range(cols)) % 2
            for i in range(rows)] == list(rhs)
    return x


def mat_vec(mat, vec):
    return [sum(row[j] * vec[j] for j in range(len(vec))) % 2
            for row in mat]


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(len(b))) % 2
             for j in range(len(b[0]))] for i in range(len(a))]


# ---------- dyadic local ring A = R2/8R2, t=12 ----------
def mod_g(a):
    a = [Fraction(c) for c in a] + [Fraction(0)] * max(0, N - len(a))
    for k in range(len(a) - 1, N - 1, -1):
        if a[k]:
            for i in range(N):
                a[k - N + i] -= 4 * a[k]
            a[k] = Fraction(0)
    return a[:N]


def mul_mod_g(a, b):
    prod = [Fraction(0)] * (2 * N - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            prod[i + j] += x * y
    return mod_g(prod)


def pow_mod_g(a, k):
    r = [Fraction(1)] + [Fraction(0)] * (N - 1)
    base = mod_g(a)
    while k:
        if k & 1:
            r = mul_mod_g(r, base)
        base = mul_mod_g(base, base)
        k >>= 1
    return r


def v2_frac(x):
    x = Fraction(x)
    assert x != 0
    v, num, den = 0, abs(x.numerator), x.denominator
    while num % 2 == 0:
        num //= 2
        v += 1
    while den % 2 == 0:
        den //= 2
        v -= 1
    return v


class LocalRing:
    """R2 basis z^i (i<12), pi z^i (i<11), pi=z^12/2, arithmetic mod 8."""

    def __init__(self):
        self.r = [2 * i if i < T else 1 + 2 * (i - T) for i in range(N)]
        assert sorted(self.r) == list(range(N))
        self._mono, self._inv, self._pi_pow = {}, {}, {}
        self.sparse = [[[(i, c) for i, c in enumerate(
            self._basis_mul(j, k)) if c] for k in range(N)]
            for j in range(N)]
        self.one = [1] + [0] * (N - 1)
        self.pi = [0] * N
        self.pi[T] = 1
        z = [0, 1] + [0] * (N - 2)
        assert self.pow(z, T) == [2 * x % 8 for x in self.pi]
        assert self.add(self.pow(z, N), self.scale(
            4, self.sum([self.pow(z, i) for i in range(N)]))) == [0] * N
        assert self.mul(self.pi, self.pi) == self.add(self.one, self.scale(
            3, self.sum([self.pow(z, i) for i in range(N)])))

    def _mono_vec(self, a, k, coeff):
        coeff %= 8
        if coeff == 0:
            return [0] * N
        key = (a, k, coeff)
        if key in self._mono:
            return self._mono[key][:]
        if a >= 2:                       # pi^2 = 1 + 3 sum z^j
            out = self._mono_vec(a - 2, k, coeff)
            for j in range(N):
                out = self.add(out, self._mono_vec(a - 2, k + j, 3 * coeff))
        elif a == 1:
            if k < T - 1:
                out = [0] * N
                out[T + k] = coeff
            elif k == T - 1:             # pi z^11 = -2 sum z^j
                out = [0] * N
                for j in range(N):
                    out = self.add(out, self._mono_vec(0, j, -2 * coeff))
            else:
                out = self._mono_vec(2, k - T, 2 * coeff)
        elif k < T:
            out = [0] * N
            out[k] = coeff
        elif k == T:
            out = [0] * N
            out[T] = 2 * coeff % 8
        else:
            out = self._mono_vec(1, k - T, 2 * coeff)
        self._mono[key] = out[:]
        return out

    def _basis_mul(self, j, k):
        aj, ij = (0, j) if j < T else (1, j - T)
        ak, ik = (0, k) if k < T else (1, k - T)
        return self._mono_vec(aj + ak, ij + ik, 1)

    def add(self, x, y):
        return [(a + b) % 8 for a, b in zip(x, y)]

    def sub(self, x, y):
        return [(a - b) % 8 for a, b in zip(x, y)]

    def scale(self, c, x):
        return [c * a % 8 for a in x]

    def sum(self, xs):
        out = [0] * N
        for x in xs:
            out = self.add(out, x)
        return out

    def mul(self, x, y):
        out = [0] * N
        for j in range(N):
            if x[j] % 8:
                for k in range(N):
                    if y[k] % 8:
                        c = x[j] * y[k] % 8
                        for i, tc in self.sparse[j][k]:
                            out[i] = (out[i] + c * tc) % 8
        return out

    def pow(self, x, k):
        r, base = self.one[:], x[:]
        while k:
            if k & 1:
                r = self.mul(r, base)
            base = self.mul(base, base)
            k >>= 1
        return r

    def valuation(self, x):
        best = 3 * N
        for i, c in enumerate(x):
            if c % 8:
                v = 0 if c % 2 else (1 if c % 4 else 2)
                best = min(best, N * v + self.r[i])
        return best

    def pi_pow(self, i):
        if i not in self._pi_pow:
            self._pi_pow[i] = self.pow(self.pi, i)
        return self._pi_pow[i]

    def inv_unit(self, u):
        key = tuple(u)
        if key in self._inv:
            return self._inv[key][:]
        cols = []
        for k in range(N):
            ek = [1 if i == k else 0 for i in range(N)]
            cols.append([v % 2 for v in self.mul(u, ek)])
        mat = [[cols[k][i] for k in range(N)] + [1 if i == 0 else 0]
               for i in range(N)]
        piv_row, r0 = {}, 0
        for c in range(N):
            piv = next((i for i in range(r0, N) if mat[i][c]), None)
            assert piv is not None, 'not a unit in A'
            mat[r0], mat[piv] = mat[piv], mat[r0]
            for i in range(N):
                if i != r0 and mat[i][c]:
                    mat[i] = [x ^ y for x, y in zip(mat[i], mat[r0])]
            piv_row[c] = r0
            r0 += 1
        inv = [mat[piv_row[c]][N] for c in range(N)]
        for _ in range(2):               # Newton: inv*(2-u*inv) mod 8
            inv = self.mul(inv, self.sub(self.scale(2, self.one),
                                         self.mul(u, inv)))
        assert self.mul(u, inv) == self.one
        self._inv[key] = inv[:]
        return inv

    def local_coords_unit(self, u):
        coords, u = {}, u[:]
        assert self.valuation(u) == 0
        for i in range(1, 2 * N + 1):
            vw = self.valuation(self.sub(u, self.one))
            if vw > i:
                continue
            assert vw == i, (i, vw)
            if i < 2 * N and i % 2 == 1:
                u = self.mul(u, self.inv_unit(
                    self.add(self.one, self.pi_pow(i))))
                coords[i] = 1
            elif i < 2 * N:
                s = self.add(self.one, self.pi_pow(i // 2))
                u = self.mul(u, self.inv_unit(self.mul(s, s)))
            else:
                u = self.mul(u, self.inv_unit(self.scale(5, self.one)))
                coords['5'] = 1
        assert self.valuation(self.sub(u, self.one)) > 2 * N
        return [coords.get(i, 0) for i in range(1, 2 * N, 2)] + \
            [coords.get('5', 0)]

    def coords_of_poly(self, coeffs):
        """Local square-class coords, length 25: [pi]+odd i<46+[5]."""
        coeffs = mod_g(coeffs)
        basis = [coeffs[i] if i < T else 2 * coeffs[i] for i in range(N)]
        vals = [(N * v2_frac(basis[i]) + self.r[i], i)
                for i in range(N) if basis[i] != 0]
        assert vals, 'alpha = 0'
        v = min(vals)[0]
        pi_poly = [Fraction(0)] * N
        pi_poly[T] = Fraction(1, 2)
        zinv = [Fraction(-1)] * (N - 1) + [Fraction(-1, 4)]
        pi_inv = [2 * c for c in pow_mod_g(zinv, T)]
        factor = pow_mod_g(pi_inv, v) if v >= 0 else pow_mod_g(pi_poly, -v)
        u_poly = mul_mod_g(coeffs, factor)
        u_vec = []
        for i in range(N):
            c = u_poly[i] if i < T else 2 * u_poly[i]
            if c == 0:
                u_vec.append(0)
            else:
                assert v2_frac(c) >= 0 and c.denominator % 2 == 1
                u_vec.append(c.numerator * pow(c.denominator, -1, 8) % 8)
        assert self.valuation(u_vec) == 0
        return [v % 2] + self.local_coords_unit(u_vec)


# ---------- pinned export context + calibration ----------
class Context:
    def __init__(self, supplied_sha):
        raw = open(EXPORT, 'rb').read()
        digest = hashlib.sha256(raw).hexdigest()
        if supplied_sha != EXPORT_SHA256 or digest != EXPORT_SHA256:
            raise ValueError(f'sha_mismatch supplied={supplied_sha} '
                             f'file={digest} pinned={EXPORT_SHA256}')
        e = json.loads(raw[raw.index(b'{'):])
        assert e['t'] == 12 and e['kerDim'] == 7
        assert e['kerDimUpper'] == 7 and e['isoUsed'] == 0
        assert e['omittedModelBadPrimes'] == []
        sigma = e['stollSigma']
        self.pair = sigma['sigmaPairingMatrix']
        self.sigma = sigma['sigmaMatrix']
        kernel_basis = e.get('kernelBasis') or \
            e['kernelCert']['kernelBasis']
        assert mat_mul(self.pair, kernel_basis) == self.sigma
        assert (e.get('d0Coords') or sigma['d0Coords']) == BASE['D0']
        self.ring = LocalRing()
        ambient = [[Fraction(int(a), int(b)) for a, b in row]
                   for row in e['ambientGeneratorCoeffs']]
        amb_coords = [self.ring.coords_of_poly(g) for g in ambient]
        self.aamb = [[amb_coords[j][i] for j in range(len(ambient))]
                     for i in range(N + 2)]
        self.base = [BASE[k] for k in ('D0', 'D3', 'D6', 'D7', 'D12')]
        assert f2_rank(self.base) == 5
        # calibration: 8 named gens, coords + e=0 + dependencies
        got = {'D0': self.coords_of_beta([Fraction(0), Fraction(-1)])}
        for d in (3, 6, 7, 12, 21, 23, 24):
            got[f'D{d}'] = self.coords_of_u(cyclo(d))
        for name, want in NAMED.items():
            assert got[name] == want, (name, got[name], want)
            assert e_type(got[name]) == (0, 0)
        xor = lambda *vs: [sum(v[i] for v in vs) % 2 for i in range(7)]
        assert got['D21'] == xor(got['D0'], got['D3'], got['D7'])
        assert got['D23'] == got['D0']
        assert got['D24'] == xor(got['D0'], got['D3'], got['D6'],
                                 got['D7'], got['D12'])

    def coords_of_beta(self, beta):
        local = self.ring.coords_of_poly(beta)
        sol = f2_solve(self.aamb, local)
        if sol is None:
            return None                  # outside ambient span
        return f2_solve(self.sigma, mat_vec(self.pair, sol))

    def coords_of_u(self, u):
        m = deg(u)
        beta = [(-1) ** m * c for c in reversed(trim(u))]
        if m % 2 == 1:
            beta = [Fraction(0)] + beta
        return self.coords_of_beta(beta)


def e_type(c):
    return (c[4], c[3] ^ c[5])


# ---------- input parsing (H2 computational inputs only) ----------
def parse_coeffs(s, name):
    s = s.strip()
    if not (s.startswith('[') and s.endswith(']')):
        raise ValueError(f'{name}_not_coeff_list')
    body = s[1:-1].strip()
    if not body:
        raise ValueError(f'{name}_empty')
    out = []
    for tok in re.findall(r'Fraction\([^)]*\)|[^,]+', body):
        tok = tok.strip()
        m = re.fullmatch(r'Fraction\((-?\d+)(?:\s*,\s*(\d+))?\)', tok)
        if m:
            out.append(Fraction(int(m.group(1)), int(m.group(2) or 1)))
        elif re.fullmatch(r'-?\d+(/\d+)?', tok):
            out.append(Fraction(tok))
        else:
            raise ValueError(f'{name}_bad_coeff_{tok}')
    return trim(out)


def parse_producer_coords(s):
    """Exactly 7 bits, NO poly trim: trailing zeros are coords.

    (swarm127: routing this through parse_coeffs trimmed e.g.
    [0,1,0,0,0,0,0] to length 2 and refused -- every producer
    coords vector ending in 0 would have gone unverified once
    the wrapper started forwarding T12_PRODUCER_COORDS.)"""
    s = s.strip()
    if not (s.startswith('[') and s.endswith(']')):
        raise ValueError('producer_coords_not_7_bits')
    toks = [t.strip() for t in s[1:-1].split(',')]
    if len(toks) != 7 or any(t not in ('0', '1') for t in toks):
        raise ValueError('producer_coords_not_7_bits')
    return [int(t) for t in toks]


def fmt_coeffs(p):
    return '[' + ','.join(str(c.numerator) if c.denominator == 1
                          else f'{c.numerator}/{c.denominator}'
                          for c in trim(p)) + ']'


def verify(ctx, u, v, candidate_ref, also_refs=(), producer_coords=None,
           p4=None, _coords_override='unset', _base_override=None):
    """Returns the exact R10 RESULT line. Overrides are test-only."""
    u, v = trim(u), trim(v)
    du = deg(u)
    verdict, reason, coords = 'confirmed', None, None

    def reject(r, c=None):
        return 'rejected', r, c

    if du < 0 or u[-1] != 1:
        verdict, reason, coords = reject('not_monic')
    elif not 1 <= du <= 11:
        verdict, reason, coords = reject('deg_u_range')
    elif u[0] == 0:
        verdict, reason, coords = reject('c0_zero')
    elif poly_gcd_deg(u, [i * u[i] for i in range(1, len(u))]) > 0:
        verdict, reason, coords = reject('not_squarefree')
    elif deg(v) >= du:
        verdict, reason, coords = reject('deg_v_range')
    elif deg(poly_rem([a - b for a, b in zip(
            poly_mul(v, v) + [Fraction(0)] * 24, F12 + [Fraction(0)] * 24)],
            u)) >= 0:
        verdict, reason, coords = reject('not_divisor')
    else:
        coords = ctx.coords_of_u(u) if _coords_override == 'unset' \
            else _coords_override
        if coords is None:
            verdict, reason, coords = reject('outside_ambient')
        elif producer_coords is not None and \
                list(producer_coords) != list(coords):
            verdict, reason = 'rejected', 'coords_mismatch'
        elif e_type(coords) == (0, 0):
            verdict, reason = 'rejected', 'e_zero'
        else:
            base = _base_override if _base_override is not None else ctx.base
            span = f2_rank(base + [list(coords)])
            if (e_type(coords) != (0, 0)) != (span == 6):
                verdict, reason = 'rejected', 'rank_crosscheck'
    # log asserts: field presence (H1) + span/e consistency recomputed
    coords_stage = reason in (None, 'coords_mismatch', 'e_zero',
                              'rank_crosscheck')
    assert coords_stage == (coords is not None), (reason, coords)
    if coords is not None:
        assert len(coords) == 7 and all(c in (0, 1) for c in coords)
        base = _base_override if _base_override is not None else ctx.base
        assert f2_rank(base) == 5
        assert (e_type(coords) != (0, 0)) == \
            (f2_rank(base + [list(coords)]) == 6) or \
            reason == 'rank_crosscheck'
    elapsed = math.ceil(time.monotonic() - T_START)
    fields = ['RESULT', 'lane=verifier', f'candidate_ref={candidate_ref}',
              'also_refs=' + (','.join(also_refs) if also_refs else '[]'),
              f'u={fmt_coeffs(u)}', f'v={fmt_coeffs(v)}']
    if coords is not None:
        fields += ['coords=[' + ','.join(str(c) for c in coords) + ']',
                   f'e_type=({e_type(coords)[0]},{e_type(coords)[1]})']
    fields += [f'deg_u={du}', f'reduction_debt={1 if du == 11 else 0}',
               f'export_sha256={EXPORT_SHA256}', f'verdict={verdict}']
    if reason is not None:
        fields.append(f'reject_reason={reason}')
    fields += [f'elapsed_s={elapsed}',
               f'overrun_s={max(0, elapsed - 300)}',
               'GRH=1', 'delta_paid=0', 'closes=0', 'log_asserts_ok=1']
    if p4 is not None:
        fields += [f'owner_lane={p4[0]}', f'factor_subset={p4[1]}',
                   f'v_mod={p4[2]}']
    return ' '.join(fields)


def self_test():
    ctx = Context(EXPORT_SHA256)
    checks = []

    def check(name, cond):
        checks.append(name)
        assert cond, name

    def fields(line):
        return dict(tok.split('=', 1) for tok in line.split()[1:]
                    if '=' in tok)

    # known gens through the full verifier: e=0 => rejected/e_zero,
    # coords exactly the pinned named coords, span stays 5/7
    gens = [(3, [1, 2]), (6, [-1, 2]), (7, [1, 2]),
            (12, [-1, 0, 2]), (24, [-1, 0, 0, 0, 2])]
    for d, v in gens:
        line = verify(ctx, cyclo(d), [Fraction(c) for c in v], f'P2:{d}')
        f = fields(line)
        check(f'gen_D{d}_e_zero', f['verdict'] == 'rejected' and
              f['reject_reason'] == 'e_zero' and
              f['coords'] == '[' + ','.join(map(str, NAMED[f'D{d}'])) + ']' and
              f['e_type'] == '(0,0)' and f['also_refs'] == '[]' and
              f['log_asserts_ok'] == '1')
        check(f'gen_D{d}_span5', f2_rank(ctx.base + [NAMED[f'D{d}']]) == 5)
    # D0/D21/D23 calibration already asserted in Context (deg/c0 put
    # them outside HIT range); range/c0 rejects carry no coords (H1)
    f = fields(verify(ctx, cyclo(21), [Fraction(1)], 'P2:21'))
    check('D21_deg_range_no_coords', f['reject_reason'] == 'deg_u_range'
          and 'coords' not in f and 'e_type' not in f)
    f = fields(verify(ctx, [Fraction(0), Fraction(1)], [Fraction(1)],
                      'P2:0'))
    check('D0_c0_zero_no_coords', f['reject_reason'] == 'c0_zero'
          and 'coords' not in f)
    # mutations, one per reject_reason, in check order
    phi7 = cyclo(7)
    cases = [
        ('not_monic', [2 * c for c in phi7], [Fraction(1), Fraction(2)]),
        ('not_squarefree', [Fraction(1), Fraction(-2), Fraction(1)],
         [Fraction(1)]),
        ('deg_v_range', phi7, [Fraction(0)] * 6 + [Fraction(1)]),
        ('not_divisor', phi7, [Fraction(1)]),
    ]
    for reason, u, v in cases:
        f = fields(verify(ctx, u, v, 'P2:99'))
        check(reason, f['verdict'] == 'rejected' and
              f['reject_reason'] == reason and 'coords' not in f)
    f = fields(verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P2:7',
                      producer_coords=[0] * 7))
    check('coords_mismatch', f['reject_reason'] == 'coords_mismatch' and
          f['coords'] == '[1,0,1,1,0,1,1]')
    f = fields(verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P2:7',
                      producer_coords=NAMED['D7']))
    check('coords_match_then_e_zero', f['reject_reason'] == 'e_zero')
    # labelled synthetic: no raising hit is known (gap 2), so the
    # confirmed / rank / outside paths use test-only coords overrides
    raising = [0, 0, 0, 0, 1, 0, 0]      # e=(1,0), outside base span
    assert e_type(raising) == (1, 0)
    assert f2_rank(ctx.base + [raising]) == 6
    line = verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P2:7',
                  also_refs=('P3a:5',), _coords_override=raising)
    f = fields(line)
    check('synthetic_confirmed', f['verdict'] == 'confirmed' and
          'reject_reason' not in f and f['e_type'] == '(1,0)' and
          f['also_refs'] == 'P3a:5' and f['deg_u'] == '6' and
          f['reduction_debt'] == '0')
    f = fields(verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P2:7',
                      _coords_override=None))
    check('synthetic_outside_ambient',
          f['reject_reason'] == 'outside_ambient' and 'coords' not in f)
    bad_base = ctx.base[:-1] + [raising]  # rank 5, contains raising
    assert f2_rank(bad_base) == 5
    f = fields(verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P2:7',
                      _coords_override=raising, _base_override=bad_base))
    check('synthetic_rank_crosscheck',
          f['reject_reason'] == 'rank_crosscheck' and 'coords' in f)
    # P4 pass-through emitted iff supplied; parse round-trip incl.
    # Fraction v coeffs; sha refusal
    f = fields(verify(ctx, phi7, [Fraction(1), Fraction(2)], 'P4a:48',
                      p4=('P1', 'subset7', '[1,2]')))
    check('p4_passthrough', f['owner_lane'] == 'P1' and
          f['factor_subset'] == 'subset7' and f['v_mod'] == '[1,2]')
    check('parse_fraction_v', parse_coeffs('[Fraction(1, 2),-3]', 'v')
          == [Fraction(1, 2), Fraction(-3)])
    check('parse_ratio_v', parse_coeffs('[1/2, 2]', 'v')
          == [Fraction(1, 2), Fraction(2)])
    try:
        Context('0' * 64)
        check('sha_refusal', False)
    except ValueError:
        check('sha_refusal', True)
    check('parse_producer_coords_trailing_zeros',
          parse_producer_coords('[0, 1, 0, 0, 0, 0, 0]')
          == [0, 1, 0, 0, 0, 0, 0]
          and parse_producer_coords('[0,0,0,0,0,0,0]') == [0] * 7)
    try:
        parse_producer_coords('[0,1]')
        check('parse_producer_coords_rejects_short', False)
    except ValueError:
        check('parse_producer_coords_rejects_short', True)
    # swarm127: wrapper env contract -- H2 inputs + producer coords
    # arrive only via T12_* env (no positional/--producer-coords);
    # wrong producer coords must fire coords_mismatch, right ones
    # e_zero, with coords recomputed (literal strings pinned)
    import contextlib
    import io
    env_keys = ('T12_U', 'T12_V', 'T12_CANDIDATE_REF', 'T12_SHA256',
                'T12_PRODUCER_COORDS', 'T12_ALSO_REFS')
    saved = {k: os.environ.get(k) for k in env_keys}
    try:
        os.environ.update(
            T12_U='[1,1,1,1,1,1,1]', T12_V='[1,2]',
            T12_CANDIDATE_REF='P2:7', T12_SHA256=EXPORT_SHA256,
            T12_PRODUCER_COORDS='[0,0,0,0,0,0,0]', T12_ALSO_REFS='')
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = main([])
        f = fields(buf.getvalue().strip())
        check('env_producer_coords_mismatch',
              rc == 0 and f['reject_reason'] == 'coords_mismatch' and
              f['coords'] == '[1,0,1,1,0,1,1]')
        os.environ['T12_PRODUCER_COORDS'] = '[1,0,1,1,0,1,1]'
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = main([])
        f = fields(buf.getvalue().strip())
        check('env_producer_coords_match_e_zero',
              rc == 0 and f['reject_reason'] == 'e_zero' and
              f['coords'] == '[1,0,1,1,0,1,1]')
        os.environ['T12_PRODUCER_COORDS'] = ''  # absent: no compare
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = main([])
        f = fields(buf.getvalue().strip())
        check('env_producer_coords_empty_no_compare',
              rc == 0 and f['reject_reason'] == 'e_zero')
    finally:
        for k, val in saved.items():
            if val is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = val
    elapsed = math.ceil(time.monotonic() - T_START)
    print(f'SELF_TEST t12_hit_verifier checks={len(checks)}/{len(checks)} '
          f'named_gens_coords_e0=8 base_span=5/7 kerDim=7 '
          f'gen_verifier_e_zero=5 reject_reasons_covered='
          f'not_monic,deg_u_range,c0_zero,not_squarefree,deg_v_range,'
          f'not_divisor,coords_mismatch,e_zero,rank_crosscheck,'
          f'outside_ambient synthetic_confirmed_labelled=1 '
          f'H2_inputs_only=1 producer_imports=0 sha256={EXPORT_SHA256} '
          f'elapsed_s={elapsed} full_run=0 GRH=1 delta_paid=0 '
          f'closes=0 EXIT:0', flush=True)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('--self-test', action='store_true')
    ap.add_argument('u', nargs='?', default=os.environ.get('T12_U'))
    ap.add_argument('v', nargs='?', default=os.environ.get('T12_V'))
    ap.add_argument('candidate_ref', nargs='?',
                    default=os.environ.get('T12_CANDIDATE_REF'))
    ap.add_argument('sha256', nargs='?',
                    default=os.environ.get('T12_SHA256'))
    ap.add_argument('--also-refs',
                    default=os.environ.get('T12_ALSO_REFS', ''))
    ap.add_argument('--producer-coords',
                    default=os.environ.get('T12_PRODUCER_COORDS'))
    ap.add_argument('--owner-lane',
                    default=os.environ.get('T12_OWNER_LANE'))
    ap.add_argument('--factor-subset',
                    default=os.environ.get('T12_FACTOR_SUBSET'))
    ap.add_argument('--v-mod', default=os.environ.get('T12_V_MOD'))
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    try:
        if not all([a.u, a.v, a.candidate_ref, a.sha256]):
            raise ValueError('missing_H2_inputs_u_v_candidate_ref_sha256')
        if any(ch.isspace() for ch in a.candidate_ref):
            raise ValueError('candidate_ref_has_space')
        u = parse_coeffs(a.u, 'u')
        v = parse_coeffs(a.v, 'v')
        producer = None
        if a.producer_coords:
            producer = parse_producer_coords(a.producer_coords)
        p4_vals = [a.owner_lane, a.factor_subset, a.v_mod]
        p4 = None
        if a.candidate_ref.startswith('P4') or any(p4_vals):
            if not all(p4_vals) or any(
                    any(ch.isspace() for ch in x) for x in p4_vals):
                raise ValueError('p4_passthrough_incomplete_or_spaced')
            p4 = tuple(p4_vals)
        ctx = Context(a.sha256)
        line = verify(ctx, u, v, a.candidate_ref,
                      also_refs=tuple(x for x in
                                      a.also_refs.split(',') if x),
                      producer_coords=producer, p4=p4)
    except (ValueError, AssertionError, OSError, KeyError) as exc:
        # no RESULT: wrapper authors wrapper_unverified (fail closed)
        print(f'REFUSED t12_hit_verifier reason={exc} EXIT:2', flush=True)
        return 2
    print(line, flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
