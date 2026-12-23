#!/usr/bin/env python3
"""Lane130e novel ideas 287-291. Equation X^2=f_t(y)=1+4(y+..+y^{2t-1}),
X=2x+1, x^2+x+1=R_{2t}(y), y even. closes=0 unless a slice dies.

287 Fake-Selmer local-image sieve at t12 (gap 2, span 5/7,
    e(c)=(c[4],c[3]^c[5]) per crack104h; 265 did C19 only).
    Missing classes e!=0: 96 of F2^7. Representative beta_c from
    t12_selmer_fast_v3.json (GRH=1, isoUsed=0, kerDim=7).
    LIVE if every missing class killed by some aux prime p<=200
    (no rational point outside known span, mod GRH kernel id);
    KILLED_AT_BUDGET if survivors remain. D0 calibration each prime.
288 Weil-complete local obstruction: affine F_p point for every
    prime p, t=3..22. Scan odd p<=4g^2 (g=t-1); p>4g^2 Weil gives
    #C(F_p)>=p+1-2g sqrt(p)>1, infinity is one point, so affine
    point exists. p=2: y even, f(0)=1. LIVE(negative) if scan finds
    affine point everywhere => no local obstruction at any prime,
    completing 267 (p<=43 prime powers). KILLED(=slice dead, huge)
    if some (t,p) has no affine point. Mutation f+1 must have empties.
289 Rational-point producer census: y=a/b, |a|<=80, 1<=b<=80,
    gcd=1, t=3..19, f_t(a/b) a rational square exactly.
    LIVE if a point with y!=0 found (new divisor producer);
    KILLED in box if only y=0. Mutation f+3 must find points (y=1,t=8: 64).
290 Gal(f_t)=S_{2t-1} for hard t=12,15,17,18 (269 did C19 only):
    Dedekind witnesses [2,odd,...] (power -> transposition) and
    irreducible mod p ((2t-1)-cycle, prime degree => primitive;
    Jordan => S). LIVE(negative: kills all intermediate-field
    trace producers at these slices) if witnesses p<=3000 each;
    KILLED_AT_BUDGET otherwise. Independent DDF recheck; mutation
    coeff 4->5 at t=12 must also yield witnesses (code not tuned).
291 Quaternion Brauer-Manin generators: for hyperelliptic
    X^2=f(y), standard Br generators (f_i(y),c) over Q-factors f_i
    of f; if f irreducible over Q the only one is (f,c)=(X^2,c)=0.
    LIVE(negative) if f_t irreducible over Q for all t=3..22;
    KILLED if some f_t reducible (then a generator may exist).
    Mutation: reducible same-degree poly must factor.
"""
import json, math, os, sys, time
from fractions import Fraction
import numpy as np
from sympy import Poly, symbols, factor_list, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
t_start = time.time()

def primes_upto(n):
    sieve = bytearray(b'\x01') * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            sieve[i*i::i] = b'\x00' * len(sieve[i*i::i])
    return out

def legendre_bit(a, p):
    a %= p
    assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1

# ---------- 287: fake-Selmer at t12 ----------
def poly_mod(a, mod, p):
    a = [x % p for x in a]; d = len(mod) - 1
    for k in range(len(a) - 1, d - 1, -1):
        c = a[k]
        if c:
            for j in range(d + 1):
                a[k - d + j] = (a[k - d + j] - c * mod[j]) % p
    return (a[:d] + [0] * d)[:d]

def poly_mul_mod(a, b, mod, p):
    d = len(mod) - 1; tmp = [0] * (2 * d)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    tmp[i + j] = (tmp[i + j] + x * y) % p
    return poly_mod(tmp, mod, p)

def norm_mod_factor(beta, fac, p):
    d = len(fac) - 1
    if d == 1:
        alpha = (-fac[0]) % p
        return sum(c * pow(alpha, i, p) for i, c in enumerate(beta)) % p
    b = poly_mod(beta, fac, p); cols = []
    cur = [1] + [0] * (d - 1)
    for _ in range(d):
        cols.append(poly_mul_mod(b, cur, fac, p))
        cur = poly_mul_mod(cur, [0, 1] + [0] * (d - 2), fac, p)
    mat = np.array([[cols[j][i] for j in range(d)] for i in range(d)], dtype=np.int64)
    det = 1
    for c in range(d):
        piv = next((i for i in range(c, d) if mat[i, c] % p), None)
        if piv is None:
            return 0
        if piv != c:
            mat[[c, piv]] = mat[[piv, c]]; det = -det
        pv = int(mat[c, c]) % p; det = det * pv % p
        mat[c] = mat[c] * pow(pv, -1, p) % p
        if c + 1 < d:
            mat[c + 1:] = (mat[c + 1:] - np.outer(mat[c + 1:, c].copy(), mat[c])) % p
    return det % p

def idea287(pmax=200):
    N = 23
    exp = json.load(open('drafts/t12_selmer_fast_v3.json'))
    assert exp['t'] == 12 and exp['kerDim'] == 7 and exp['isoUsed'] == 0
    S = set(exp['descentPrimes'])
    kb = exp['kernelCert']['kernelBasis']
    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in exp['ambientGeneratorCoeffs']]
    assert len(kb) == len(amb)
    d0 = exp['d0Coords']
    e = lambda c: (c[4], c[3] ^ c[5])
    assert e(d0) == (0, 0), d0
    left_inv = exp['kernelCert']['basisLeftInv']
    assert all(sum(left_inv[i][k] * kb[k][j] for k in range(len(kb))) % 2
               == (1 if i == j else 0) for i in range(7) for j in range(7))
    assert [sum(kb[i][j] * d0[j] for j in range(7)) % 2
            for i in range(len(kb))] == [x % 2 for x in exp['d0']]
    dens = {c.denominator for row in amb for c in row}
    g_coeffs = [4] * N + [1]
    g_poly = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z)
    f_coeffs = [1] + [4] * N
    missing = [[(m >> j) & 1 for j in range(7)] for m in range(128)
               if e([(m >> j) & 1 for j in range(7)]) != (0, 0)]
    assert len(missing) == 96
    alive = {tuple(c): None for c in missing}
    used = skipped = calib = 0
    mutation_checked = False
    for p in primes_upto(pmax):
        if p in S or p == 2 or any(d % p == 0 for d in dens):
            skipped += 1; continue
        fl = Poly(g_poly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs, ok = [], True
        for fac, ex in fl[1]:
            if ex != 1:
                ok = False; break
            facs.append([int(c) % p for c in fac.all_coeffs()[::-1]])
        if not ok or sum(len(f) - 1 for f in facs) != N:
            skipped += 1; continue
        amb_p = [[c.numerator * pow(c.denominator, -1, p) % p for c in row]
                 for row in amb]
        betas = []
        for j in range(7):
            beta = [1] + [0] * (N - 1)
            for i in range(len(kb)):
                if kb[i][j]:
                    beta = poly_mul_mod(beta, amb_p[i], g_coeffs, p)
            betas.append(beta)
        lam = []
        for j in range(7):
            col = []
            for fac in facs:
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    ok = False; break
                col.append(legendre_bit(nrm, p))
            if not ok:
                break
            lam.append(col)
        if not ok:
            skipped += 1; continue
        lam_of = lambda c: tuple(sum(lam[j][i] for j in range(7) if c[j]) % 2
                                 for i in range(len(facs)))
        degs = [len(f) - 1 for f in facs]
        mu = {tuple(s * (d % 2) for d in degs) for s in (0, 1)}
        for y in range(p):
            fv = sum(c * pow(y, i, p) for i, c in enumerate(f_coeffs)) % p
            if fv and pow(fv, (p - 1) // 2, p) != 1:
                continue
            vec = []
            for fac in facs:
                d = len(fac) - 1
                if y == 0:
                    nrm = fac[0] % p
                else:
                    yinv = pow(y, -1, p)
                    gi = sum(c * pow(yinv, i, p) for i, c in enumerate(fac)) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                if fv == 0 and d == 1 and nrm == 0:
                    fp = sum(i * f_coeffs[i] * pow(y, i - 1, p)
                             for i in range(1, len(f_coeffs))) % p
                    vec.append(legendre_bit(fp, p))
                else:
                    vec.append(legendre_bit(nrm, p))
            mu.add(tuple(vec))
        assert tuple(0 for _ in facs) in mu
        y0vec = tuple(legendre_bit(fac[0], p) for fac in facs)
        assert lam_of(d0) == y0vec, (p, lam_of(d0), y0vec)
        assert y0vec in mu
        calib += 1
        if not mutation_checked:
            mut = list(lam_of(d0)); mut[0] ^= 1
            assert tuple(mut) != y0vec
            mutation_checked = True
        if p <= 7:  # independent resultant recomputation
            for j in range(7):
                bp = sum(c * Z ** i for i, c in enumerate(betas[j]))
                for i, fac in enumerate(facs):
                    fp_ = sum(c * Z ** k for k, c in enumerate(fac))
                    r = int(resultant(fp_, bp, Z, modulus=p)) % p
                    assert legendre_bit(r, p) == lam[j][i], (p, j, i)
        used += 1
        for c in alive:
            if alive[c] is None and lam_of(list(c)) not in mu:
                alive[c] = p
    survivors = [list(c) for c, v in alive.items() if v is None]
    by_e = {}
    for c in missing:
        by_e.setdefault(str(e(c)), [0, 0])
        by_e[str(e(c))][0] += 1
        by_e[str(e(c))][1] += alive[tuple(c)] is not None
    verdict = 'LIVE' if not survivors else 'KILLED_AT_BUDGET'
    print(f"287 t12 fake-Selmer pmax={pmax} used={used} skipped={skipped} "
          f"calib={calib}/{used} missing=96 killed={96-len(survivors)} "
          f"by_e(total,killed)={by_e} survivors={survivors[:8]}"
          f"{'...' if len(survivors)>8 else ''} verdict={verdict}", flush=True)
    return verdict

# ---------- 288: Weil-complete local obstruction ----------
def f_val_mod(t, y, p, shift=0):
    if y == 1:
        return (1 + 4 * (2 * t - 1) + shift) % p
    # 1 + 4y(y^{2t-2}-1)/(y-1)
    return (1 + shift + 4 * y * (pow(y, 2 * t - 2, p) - 1)
            * pow(y - 1, -1, p)) % p

def idea288():
    empty, tested = [], 0
    for t in range(3, 23):
        g = t - 1
        for p in primes_upto(4 * g * g):
            if p == 2:
                continue
            tested += 1
            ok = False
            for y in range(p):
                fv = f_val_mod(t, y, p)
                if fv == 0 or pow(fv, (p - 1) // 2, p) == 1:
                    ok = True; break
            if not ok:
                empty.append((t, p))
    # mutation f+1, small range, must discriminate
    mut_empty = 0
    for t in range(3, 23):
        for p in primes_upto(200):
            if p == 2:
                continue
            if not any((lambda fv: fv == 0 or pow(fv, (p-1)//2, p) == 1)(
                    f_val_mod(t, y, p, shift=1)) for y in range(p)):
                mut_empty += 1
    # independent direct Horner check, sample
    for t, p in [(19, 1297), (12, 461), (22, 1741)]:
        direct = any((lambda fv: fv == 0 or pow(fv, (p-1)//2, p) == 1)(
            sum((1 if i == 0 else 4) * pow(y, i, p)
                for i in range(2 * t)) % p) for y in range(p))
        fast = any((lambda fv: fv == 0 or pow(fv, (p-1)//2, p) == 1)(
            f_val_mod(t, y, p)) for y in range(p))
        assert direct == fast
    verdict = 'LIVE_NEGATIVE_NO_LOCAL_OBSTRUCTION' if not empty else 'SLICE_DEAD'
    print(f"288 tested={tested} empty={empty} mutation_f+1_empty={mut_empty} "
          f"horner_check=PASS verdict={verdict}", flush=True)
    return verdict

# ---------- 289: rational point census ----------
def idea289():
    hits, mut_hits = [], []
    for t in range(3, 20):
        deg = 2 * t - 1
        for b in range(1, 81):
            bpow = [b ** i for i in range(deg + 1)]
            for a in range(-80, 81):
                if math.gcd(a, b) != 1:
                    continue
                # N = b^deg + 4 sum_{i=1}^{deg} a^i b^{deg-i}; f=N/b^deg
                N = bpow[deg]
                ap = 1
                for i in range(1, deg + 1):
                    ap *= a
                    N += 4 * ap * bpow[deg - i]
                for shift, acc in ((0, hits), (3, mut_hits)):
                    v = (N + shift * bpow[deg]) * bpow[deg]
                    if v >= 0:
                        r = math.isqrt(v)
                        if r * r == v:
                            acc.append((t, a, b))
    nontrivial = [h for h in hits if h[1] != 0]
    verdict = 'LIVE' if nontrivial else 'KILLED_IN_BOX'
    print(f"289 hits={hits} nontrivial={nontrivial} "
          f"mutation_f+3_hits={len(mut_hits)} verdict={verdict}", flush=True)
    return verdict

# ---------- 290: Gal(f_t)=S_{2t-1} hard slices ----------
def factor_degrees_mod(coeff, deg, p):
    """coeff: constant term; poly coeff+4y+..+4y^deg (or 5s if coeff!=1
    handled by caller passing full list). Returns sorted degrees or
    None if not squarefree mod p."""
    poly = Poly(sum(c * Z ** i for i, c in enumerate(coeff)), Z, domain=f'GF({p})')
    fl = poly.factor_list()
    if any(e != 1 for _, e in fl[1]):
        return None
    return sorted(f.degree() for f, _ in fl[1])

def ddf_degrees(coeff, p):
    """Independent distinct-degree factorisation, own code mod p.
    coeff low->high monic. Returns sorted factor degrees."""
    def modmul(a, b, mod):
        tmp = [0] * (2 * len(mod))
        for i, x in enumerate(a):
            if x:
                for j, y in enumerate(b):
                    if y:
                        tmp[i + j] = (tmp[i + j] + x * y) % p
        return poly_mod(tmp, mod, p)
    def modpow(a, e, mod):
        r = [1] + [0] * (len(mod) - 2)
        while e:
            if e & 1:
                r = modmul(r, a, mod)
            a = modmul(a, a, mod); e >>= 1
        return r
    def polygcd(a, b):
        a = [x % p for x in a]; b = [x % p for x in b]
        while a and a[-1] == 0: a.pop()
        while b and b[-1] == 0: b.pop()
        while any(b):
            # a mod b (b not nec monic: scale)
            inv = pow(b[-1], -1, p)
            bm = [x * inv % p for x in b]
            r = poly_mod(a + [0] * max(0, len(bm) - len(a)), bm, p) \
                if len(a) >= len(bm) else a[:]
            a, b = b, r
            while b and b[-1] == 0:
                b.pop()
        return a
    f = coeff[:]
    degs = []
    xpow = [0, 1]  # z^{p^0}
    d = 1
    while len(f) - 1 >= 2 * d:
        xpow = modpow(xpow, p, f)          # z^{p^d} mod f
        g = polygcd(f, [(xpow[i] if i < len(xpow) else 0)
                        - (1 if i == 1 else 0) for i in range(len(f) - 1)])
        gd = len(g) - 1
        if gd > 0:
            assert gd % d == 0
            degs += [d] * (gd // d)
            # f //= g (exact, monic-ish: use sympy-free long division)
            inv = pow(g[-1], -1, p)
            gm = [x * inv % p for x in g]
            q = [0] * (len(f) - gd)
            r = f[:]
            for k in range(len(f) - 1, gd - 1, -1):
                c = r[k] % p
                q[k - gd] = c
                for j in range(gd + 1):
                    r[k - gd + j] = (r[k - gd + j] - c * gm[j]) % p
            f = q
            xpow = poly_mod(xpow, f, p) if len(f) > 2 else xpow
        d += 1
    if len(f) - 1 > 0:
        degs.append(len(f) - 1)
    return sorted(degs)

def gal_witnesses(coeff, pmax=3000):
    deg = len(coeff) - 1
    transp = cycle = None
    for p in primes_upto(pmax):
        if coeff[-1] % p == 0:
            continue
        degs = factor_degrees_mod(coeff, deg, p)
        if degs is None:
            continue
        if cycle is None and degs == [deg]:
            cycle = (p, degs)
        if transp is None and degs.count(2) == 1 and \
                all(d % 2 == 1 for d in degs if d != 2):
            transp = (p, degs)
        if transp and cycle:
            break
    return transp, cycle

def idea290():
    results = {}
    for t in (12, 15, 17, 18):
        deg = 2 * t - 1
        coeff = [1] + [4] * deg
        transp, cycle = gal_witnesses(coeff)
        assert transp and cycle, (t, transp, cycle)
        # independent DDF recheck; monic-normalise: divide by 4 mod p
        for p, degs in (transp, cycle):
            inv4 = pow(4, -1, p)
            monic = [c * inv4 % p for c in coeff]
            monic[-1] = 1
            assert ddf_degrees(monic, p) == degs, (t, p)
        results[t] = (transp, cycle)
        print(f"290 t={t} deg={deg} transp={transp} cycle={cycle} "
              f"ddf_recheck=MATCH", flush=True)
    mut = gal_witnesses([1] + [5] * 23)
    assert mut[0] and mut[1]
    print(f"290 mutation_coeff5_t12={mut} verdict=LIVE_NEGATIVE_S", flush=True)
    return 'LIVE_NEGATIVE_S'

# ---------- 291: Brauer quaternion generators ----------
def idea291():
    reducible = []
    for t in range(3, 23):
        deg = 2 * t - 1
        f = Poly(1 + 4 * sum(Z ** i for i in range(1, deg + 1)), Z)
        fl = factor_list(f.as_expr(), Z)
        if len(fl[1]) != 1 or fl[1][0][1] != 1:
            reducible.append((t, fl))
    # mutation: reducible same degree as t=12
    mut = (1 + 2 * Z) * (1 + 4 * sum(Z ** i for i in range(1, 23)))
    mfl = factor_list(mut.expand(), Z)
    assert len(mfl[1]) >= 2
    verdict = 'LIVE_NEGATIVE_NO_QUAT_GENERATOR' if not reducible else 'KILLED'
    print(f"291 irreducible_t=3..22 reducible={reducible} "
          f"mutation_factors={len(mfl[1])} verdict={verdict}", flush=True)
    return verdict

if __name__ == '__main__':
    v287 = idea287(pmax=int(sys.argv[1]) if len(sys.argv)>1 else 200)
    v288 = idea288()
    v289 = idea289()
    v290 = idea290()
    v291 = idea291()
    print(f"RESULT lane130e 287={v287} 288={v288} 289={v289} 290={v290} "
          f"291={v291} closes=0 delta_paid=t9_only promotions=0 "
          f"elapsed={time.time()-t_start:.1f}s")
    print("EXIT:0")
