#!/usr/bin/env python3
"""Lane130g moonshots 297-301. H2 OPEN closes=0 either way.

297 MW-sieve coset-density feasibility for consuming 265 at C19:
    survival fraction of residue disks under Lambda_l(known span),
    aux primes l<=300; product density. LIVE_FEASIBLE iff product
    <1e-3 with known disks (y=0,inf) surviving every l; else KILLED.
298 Binomial u-first producer at C19: u=y^k+c, k<=18, |c|<=2000,
    f mod u square in Q[y]/(u)? Screen mod p<=500 root residues.
    (Gal(f17/f18) dropped: lane130e #290 did it in parallel.)
    LIVE iff survivor; else KILLED in box.
299 Multiplicative cyclotomic orbit producer at C19: y=r*zeta_d,
    r in Q height<=30, phi(d)<=18, f(y) square in Q(zeta_d)?
    Screen: embeddings mod p (p=1 mod d). LIVE iff non-calibration
    survivor; else KILLED in searched space.
300 Phi19/Phi38 prime-divisor squeeze audit: allowable prime sets
    (1 mod19 / 1 mod38, plus 19; inert p even exponent) + census y even<=200. Squeeze
    claim: B,C composite for all even y>=4. KILLED by prime example.
301 Cyclotomic-unit orbit producer: y=+-zeta_d^a (1-zeta_d)^e,
    d prime<=37, e in +-1,+-2. Same embedding screen as 299.
No git/Lean/Magma. sympy only for factor mod p (297) and isprime (300).
"""
import json, math, os, time
from fractions import Fraction
from math import gcd

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
T0 = time.time()

def primes_upto(n):
    s = [True]*(n+1); out = []
    for i in range(2, n+1):
        if s[i]:
            out.append(i)
            for j in range(i*i, n+1, i): s[j] = False
    return out

def leg_bit(a, p):
    a %= p; assert a
    return 0 if pow(a, (p-1)//2, p) == 1 else 1

# ---------- poly mod p helpers (low->high) ----------
def pmul(a, b, mod, p):
    d = len(mod)-1; tmp = [0]*(2*d)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y: tmp[i+j] = (tmp[i+j]+x*y) % p
    for k in range(len(tmp)-1, d-1, -1):
        c = tmp[k] % p
        if c:
            for j in range(d+1): tmp[k-d+j] = (tmp[k-d+j]-c*mod[j]) % p
    return [(tmp[i] % p) for i in range(d)]

def norm_fac(beta, fac, p):
    d = len(fac)-1
    # reduce beta mod fac
    b = beta[:]
    for k in range(len(b)-1, d-1, -1):
        c = b[k] % p
        if c:
            for j in range(d+1):
                if k-d+j < len(b): b[k-d+j] = (b[k-d+j]-c*fac[j]) % p
    b = [(b[i] % p) if i < len(b) else 0 for i in range(d)]
    cols = []; cur = [1]+[0]*(d-1)
    for _ in range(d):
        cols.append(pmul(b, cur, fac, p))
        cur = pmul(cur, [0, 1]+[0]*(d-2) if d > 1 else [0], fac, p) if d > 1 else cur
    mat = [[cols[j][i] for j in range(d)] for i in range(d)]
    det = 1
    for c in range(d):
        piv = next((i for i in range(c, d) if mat[i][c] % p), None)
        if piv is None: return 0
        if piv != c: mat[c], mat[piv] = mat[piv], mat[c]; det = -det
        pv = mat[c][c] % p; det = det*pv % p; inv = pow(pv, -1, p)
        mat[c] = [x*inv % p for x in mat[c]]
        for i in range(c+1, d):
            f = mat[i][c] % p
            if f: mat[i] = [(mat[i][j]-f*mat[c][j]) % p for j in range(d)]
    return det % p

# ---------- 297 ----------
def idea297():
    from sympy import Poly, symbols
    Z = symbols('z'); N = 37
    exp = json.load(open('drafts/solve121_c19iso_export.json'))
    assert exp['kerDim'] == 6 and exp['isoUsed'] == 0 and exp['kerDimUpper'] == 6
    kb = exp['kernelCert']['kernelBasis']
    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in exp['ambientGeneratorCoeffs']]
    dens = {c.denominator for row in amb for c in row}
    S = {2, 3, 433, 467, 22259, 393611657377,
         362510470041896853815854444840444253302767198698173}
    g = [4]*N+[1]; f = [1]+[4]*N
    gpoly = Poly(sum(c*Z**i for i, c in enumerate(g)), Z)
    known = [m for m in range(64) if not (((m >> 4) & 1) ^ ((m >> 5) & 1))]
    missing = [m for m in range(64) if ((m >> 4) & 1) ^ ((m >> 5) & 1)]
    assert len(known) == len(missing) == 32
    prod = 1.0; prod_missing = 1.0; used = 0; surv = []
    known_disk_ok = 0; miss_killed_at_7 = None
    for p in primes_upto(300):
        if p in S or any(d % p == 0 for d in dens): continue
        fl = Poly(gpoly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs = []; ok = True
        for fac, e in fl[1]:
            if e != 1: ok = False; break
            facs.append([int(c) % p for c in fac.all_coeffs()[::-1]])
        if not ok: continue
        amb_p = [[c.numerator*pow(c.denominator, -1, p) % p for c in row] for row in amb]
        lam = []
        for j in range(6):
            beta = [1]+[0]*(N-1)
            for i in range(52):
                if kb[i][j]: beta = pmul(beta, amb_p[i], g, p)
            col = []
            for fac in facs:
                nrm = norm_fac(beta, fac, p)
                if nrm == 0: ok = False; break
                col.append(leg_bit(nrm, p))
            if not ok: break
            lam.append(col)
        if not ok: continue
        def lam_of(m):
            return tuple(sum(lam[j][i] for j in range(6) if (m >> j) & 1) % 2
                         for i in range(len(facs)))
        lam_known = {lam_of(m) for m in known}
        lam_miss = {lam_of(m) for m in missing}
        # mu disks
        disks = []  # (label, mu tuple)
        for y in range(p):
            fy = sum(f[i]*pow(y, i, p) for i in range(N+1)) % p
            if fy and pow(fy, (p-1)//2, p) != 1: continue
            mu = []
            for fac in facs:
                d = len(fac)-1
                if y == 0:
                    val = fac[0]  # y^d g_i(0) g_i(1/y) -> g_i(0)*[lead coeff of reciprocal]=fac[0]*1
                    # delta=-theta=-1/z; norm over factor: prod(-1/root)= (-1)^d/fac[0]... use formula limit:
                    val = pow(fac[0], -1, p)  # prod(-1/z_j)=1/g_i(0)
                else:
                    gi_yinv = sum(fac[i]*pow(y, -i, p) for i in range(d+1)) % p
                    val = pow(y, d, p)*fac[0]*gi_yinv % p
                if val == 0:
                    # Weierstrass disk: linear factor z-1/y, bit=Legendre f'(y)
                    assert d == 1 and fy == 0
                    fpy = sum(i*f[i]*pow(y, i-1, p) for i in range(1, N+1)) % p
                    mu.append(leg_bit(fpy, p))
                else:
                    mu.append(leg_bit(val, p))
            disks.append((y, tuple(mu)))
        disks.append(('inf', tuple(0 for _ in facs)))  # s=0 branch; s=1 below
        disks.append(('inf1', tuple((len(fac)-1) % 2 for fac in facs)))
        # calibration: y=0 disk mu == Lambda(d0), d0Coords=[1,0,1,0,0,0]=0b000101=5
        mu0 = dict(disks)[0]
        assert mu0 == lam_of(5), (p, mu0, lam_of(5))
        assert mu0 in lam_known and tuple(0 for _ in facs) in lam_known
        known_disk_ok += 1
        s_frac = sum(1 for _, mu in disks if mu in lam_known)/len(disks)
        m_frac = sum(1 for _, mu in disks if mu in lam_miss)/len(disks)
        prod *= s_frac; prod_missing *= m_frac
        surv.append((p, len(disks), round(s_frac, 4)))
        used += 1
        if p == 7:
            miss_killed_at_7 = sum(1 for m in missing
                                   if lam_of(m) not in {mu for _, mu in disks})
    print(f"297 used={used} known_disk_ok={known_disk_ok}/{used} "
          f"prod_survival={prod:.3e} prod_missing={prod_missing:.3e} "
          f"miss_killed_at_7={miss_killed_at_7}/32")
    print("297 surv_first12", surv[:12])
    verdict = "LIVE_FEASIBLE" if prod < 1e-3 else "KILLED"
    print(f"297 verdict={verdict}")
    return verdict, prod, used

# ---------- 298: distinct-degree factorisation mod p ----------
def poly_mod_p(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a

def pdeg(a): return len(a)-1 if any(a) else -1

def pmul_raw(a, b, p):
    r = [0]*(len(a)+len(b)-1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y: r[i+j] = (r[i+j]+x*y) % p
    return poly_mod_p(r, p)

def pmod(a, m, p):
    a = poly_mod_p(a[:], p); dm = pdeg(m); inv = pow(m[-1], -1, p)
    while pdeg(a) >= dm and any(a):
        k = pdeg(a)-dm; c = a[-1]*inv % p
        for j in range(dm+1): a[k+j] = (a[k+j]-c*m[j]) % p
        a = poly_mod_p(a, p)
    return a

def pgcd(a, b, p):
    while any(b):
        a, b = b, pmod(a, b, p)
    if any(a):
        inv = pow(a[-1], -1, p); a = [x*inv % p for x in a]
    return a

def ppowmod(base, e, m, p):
    r = [1]; b = pmod(base, m, p)
    while e:
        if e & 1: r = pmod(pmul_raw(r, b, p), m, p)
        b = pmod(pmul_raw(b, b, p), m, p); e >>= 1
    return r

def factor_degrees(coeffs, p):
    """Degrees of irreducible factors of monic coeffs mod p; None if not squarefree."""
    f = poly_mod_p(coeffs, p); n = pdeg(f)
    # derivative
    der = poly_mod_p([i*coeffs[i] for i in range(1, len(coeffs))], p)
    if pdeg(pgcd(f, der, p)) > 0: return None
    degs = []; rem = f; d = 1
    x = [0, 1]
    while pdeg(rem) >= 2*d:
        # x^{p^d} mod rem by iterated Frobenius
        h = x
        for _ in range(d): h = ppowmod(h, p, rem, p)
        g = pgcd(rem, poly_mod_p([h[0]-0] + h[1:], p) if False else
                 poly_mod_p([(h[i] if i < len(h) else 0) - (1 if i == 1 else 0)
                             for i in range(max(len(h), 2))], p), p)
        if pdeg(g) > 0:
            assert pdeg(g) % d == 0
            degs += [d]*(pdeg(g)//d)
            # divide rem by g
            q, r = [], rem[:]
            inv = pow(g[-1], -1, p)
            while pdeg(r) >= pdeg(g) and any(r):
                k = pdeg(r)-pdeg(g); c = r[-1]*inv % p
                while len(q) <= k: q.append(0)
                q[k] = c
                for j in range(pdeg(g)+1): r[k+j] = (r[k+j]-c*g[j]) % p
                r = poly_mod_p(r, p)
            assert not any(r)
            rem = poly_mod_p(q, p)
        d += 1
    if pdeg(rem) > 0: degs.append(pdeg(rem))
    assert sum(degs) == n, (degs, n)
    return sorted(degs)

def isolable_transposition(degs):
    # a 2-cycle and all other cycle lengths odd => power by odd lcm kills others
    return degs.count(2) == 1 and all(d % 2 == 1 for d in degs if d != 2)

def isolable_prime_cycle(degs, n):
    for ell in degs:
        if ell > n//2 and ell <= n-3 and all(ell % q for q in range(2, int(ell**0.5)+1)):
            return ell
    return None

def idea298():
    # u=y^k+c, hit iff alpha=f mod u is a square in Q[y]/(u)
    # (then (u,v), v^2=alpha, is a Mumford divisor, deg k<=18).
    # Screen: prime p, root r of u mod p => f(r) square mod p.
    # For each (p,k): marked residues c = -r^k mod p with f(r) nonsquare.
    marked = {}
    for p in primes_upto(500):
        if p == 2: continue
        nonsq = [r for r in range(p)
                 if (fv := f_val_mod(r, p)) and pow(fv, (p-1)//2, p) != 1]
        for k in range(1, 19):
            marked[(p, k)] = {(-pow(r, k, p)) % p for r in nonsq}
    survivors = []
    for k in range(1, 19):
        for c in range(-2000, 2001):
            if c == 0: continue
            if all(c % p not in marked[(p, k)]
                   for p in primes_upto(500) if p != 2):
                survivors.append((k, c))
    print(f"298 tested={18*4000} survivors={survivors}")
    # calibration: u=y (k=1,c=0 excluded) f mod y =1 square; screen logic:
    # c=0,k=1: root r=0, f(0)=1 square, so 0 not marked at any p
    assert all(0 not in marked[(p, 1)] for p in primes_upto(500) if p != 2)
    # mutation: coeff 4->5, u=y-1 (root1): f5(1)=1+5*37=186; check some p kills
    mut = [p for p in primes_upto(100) if p > 2 and pow(186 % p, (p-1)//2, p) == p-1]
    print(f"298 calib_u=y_ok=1 mutation_f5_at_root1_kill_primes={mut[:5]}")
    verdict = "LIVE_CANDIDATE" if survivors else "KILLED"
    print(f"298 verdict={verdict}")
    return verdict

# ---------- 299/301 embedding screen ----------
def f_val_mod(y, p):
    # f(y)=1+4(y+...+y^37) mod p
    s = 0; pw = y % p
    for _ in range(37):
        s = (s+pw) % p; pw = pw*y % p
    return (1+4*s) % p

def prim_root_mod(p, d):
    # element of order d in F_p^*, p=1 mod d
    for a in range(2, p):
        g = pow(a, (p-1)//d, p)
        if g != 1 and all(pow(g, d//q, p) != 1 for q in set(prime_factors(d))):
            return g
    raise AssertionError

def prime_factors(n):
    out = []; d = 2
    while d*d <= n:
        while n % d == 0: out.append(d); n //= d
        d += 1
    if n > 1: out.append(n)
    return out

def screen_primes(d, count=10):
    out = []; p = 2
    while len(out) < count:
        p += 1
        if (p-1) % d == 0 and all(p % q for q in range(2, int(p**0.5)+1)) and p > 37:
            out.append(p)
    return out

def square_screen(yfun, d, primes):
    """yfun(zeta,p)->y mod p for each embedding zeta=g^k, k coprime d.
    Return False if some embedding f(y) nonsquare nonzero; True if survives."""
    for p in primes:
        if d == 1:
            y = yfun(1, p); fv = f_val_mod(y, p)
            if fv and pow(fv, (p-1)//2, p) != 1: return False
            continue
        g = prim_root_mod(p, d)
        for k in range(1, d+1):
            if gcd(k, d) != 1: continue
            y = yfun(pow(g, k, p), p)
            if y is None: continue
            fv = f_val_mod(y, p)
            if fv == 0: continue
            if pow(fv, (p-1)//2, p) != 1: return False
    return True

def phi(n): return sum(1 for k in range(1, n+1) if gcd(k, n) == 1)

def idea299():
    ds = [d for d in range(1, 61) if phi(d) <= 18]
    rs = [Fraction(a, b) for b in range(1, 31) for a in range(-30, 31)
          if a and gcd(abs(a), b) == 1]
    survivors = []; tested = 0
    for d in ds:
        primes = screen_primes(d) if d > 1 else [41, 43, 47]
        for r in rs:
            if any(r.denominator % p == 0 for p in primes): continue
            tested += 1
            def yfun(z, p, r=r):
                return r.numerator*pow(r.denominator, -1, p) % p * z % p
            if square_screen(yfun, d, primes):
                survivors.append((d, str(r)))
    # exact check survivors: d<=2 rational square; d>2 factor X^2-f(y)
    from sympy import symbols, exp, I, pi, Poly, factor_list
    X = symbols('X'); exact = []
    for d, rstr in survivors:
        r = Fraction(rstr)
        if d <= 2:
            y = r if d == 1 else -r
            fv = 1+4*sum(y**i for i in range(1, 38))
            ok = fv >= 0 and int(fv.numerator**0.5)**2 == fv.numerator \
                and int(fv.denominator**0.5)**2 == fv.denominator
            # fix isqrt rounding
            import math as _m
            ok = fv >= 0 and _m.isqrt(fv.numerator)**2 == fv.numerator \
                and _m.isqrt(fv.denominator)**2 == fv.denominator
        else:
            z = exp(2*I*pi/d); y = Rational(r.numerator, r.denominator)*z \
                if False else (r.numerator/r.denominator)*z
            from sympy import Rational as _R
            y = _R(r.numerator, r.denominator)*z
            fv = 1+4*sum(y**i for i in range(1, 38))
            fl = factor_list(Poly(X**2-fv, X, extension=z))[1]
            ok = any(fac.degree() == 1 for fac, _ in fl)
        if ok: exact.append((d, rstr))
    orbit = [(d, r) for d, r in exact if abs(Fraction(r)) == 1]
    noncalib = [(d, r) for d, r in exact if abs(Fraction(r)) != 1]
    print(f"299 screen_survivors={len(survivors)} exact={exact} orbit_r_pm1={orbit}")
    verdict = "LIVE_CANDIDATE" if noncalib else "KILLED"
    print(f"299 verdict={verdict}")
    return verdict

def idea301():
    survivors = []; tested = 0
    for d in [q for q in primes_upto(37) if q >= 3]:
        primes = screen_primes(d)
        for e in (-2, -1, 1, 2):
            for a in range(d-1):
                for sgn in (1, -1):
                    tested += 1
                    def yfun(z, p, e=e, a=a, sgn=sgn):
                        base = (1-z) % p
                        if base == 0: return None
                        v = pow(base, e, p) if e > 0 else pow(pow(base, -e, p), -1, p)
                        return sgn*pow(z, a, p)*v % p
                    if square_screen(yfun, d, primes):
                        survivors.append((d, e, a, sgn))
    print(f"301 tested={tested} screen_survivors={survivors}")
    from sympy import symbols, exp, I, pi, Poly, factor_list
    X = symbols('X'); exact = []
    for d, e, a, sgn in survivors:
        z = exp(2*I*pi/d); y = sgn*z**a*(1-z)**e
        fv = 1+4*sum(y**i for i in range(1, 38))
        fl = factor_list(Poly(X**2-fv, X, extension=z))[1]
        if any(fac.degree() == 1 for fac, _ in fl):
            # y rational => trace divisor principal (div(Y-y)), degenerate
            from sympy import minimal_polynomial, symbols as _s
            _t = _s('t'); mp = Poly(minimal_polynomial(y, _t), _t)
            exact.append((d, e, a, sgn, 'principal_y_rational' if mp.degree() == 1 else 'genuine'))
    print(f"301 exact={exact}")
    survivors = [x for x in exact if x[4] == 'genuine']
    verdict = "LIVE_CANDIDATE" if survivors else "KILLED"
    print(f"301 verdict={verdict}")
    return verdict

# ---------- 300 ----------
def idea300():
    from sympy import isprime
    def Phi19(y): return sum(y**i for i in range(19))
    def Phi38(y): return sum((-y)**i for i in range(19))
    trial = primes_upto(100000)
    bad_allow = []; prime_examples = []; inert_excluded = set()
    for y in range(2, 201, 2):
        for name, val, mod in [('B', Phi19(y), 19), ('C', Phi38(y), 38)]:
            v = val
            for q in trial:
                if q*q > v: break
                if v % q == 0:
                    e = 0
                    while v % q == 0: v //= q; e += 1
                    # q!=19 => order condition q=1 mod mod; inert q=2 mod3
                    # must occur with even exponent (Eisenstein norm, factor
                    # separately coprime to other factors up to 19)
                    if q != 19 and q % mod != 1: bad_allow.append((y, name, q, e))
                    if q % 3 == 2 and e % 2: inert_excluded.add(y)
            if v > 1 and v < 10**12 and isprime(v):
                if v != 19 and v % mod != 1: bad_allow.append((y, name, v, 1))
                if v % 3 == 2: inert_excluded.add(y)
            if y >= 4 and isprime(val):
                prime_examples.append((y, name, val))
    # LTE spot checks
    lte = []
    for y in range(20, 400, 2):
        if (y-1) % 19 == 0:
            v = Phi19(y); c = 0
            while v % 19 == 0: v //= 19; c += 1
            yy = y-1; c2 = 0
            while yy % 19 == 0: yy //= 19; c2 += 1
            lte.append((y, c, 1)); assert c == 1  # v19(Phi19(y))=1 if y=1 mod19 (LTE)
    # mutation Phi18 prime divisors outside allowable set
    mut = []
    for y in range(2, 50, 2):
        v = y*y-y+1  # Phi6? use Phi18(y)=y^6-y^3+1
        v = y**6-y**3+1
        for q in trial:
            if q*q > v: break
            if v % q == 0 and q != 19 and q % 57 != 1: mut.append((y, q)); break
    assert all(Phi19(y) % 3 == 1 and Phi38(y) % 3 == 1 for y in range(2, 201, 2))
    print(f"300 order_violations={bad_allow} inert_excluded_y={len(inert_excluded)}/100 "
          f"prime_examples_y>=4={[(y,n) for y,n,_ in prime_examples]}")
    print(f"300 lte_checks={lte} mutation_Phi18_outside={mut[:5]}")
    print(f"300 y2 B={Phi19(2)} prime={isprime(Phi19(2))} C={Phi38(2)} prime={isprime(Phi38(2))}")
    verdict = "KILLED" if prime_examples else "LIVE_SQUEEZE"
    print(f"300 verdict={verdict}")
    return verdict

if __name__ == '__main__':
    import sys
    if len(sys.argv) > 1:
        print(globals()['idea'+sys.argv[1]]()); raise SystemExit
    v297 = idea297(); v298 = idea298(); v299 = idea299()
    v300 = idea300(); v301 = idea301()
    print(f"RESULT lane130g 297={v297[0]} prod={v297[1]:.3e} 298={v298} "
          f"299={v299} 300={v300} 301={v301} closes=0 delta_paid=t9_only "
          f"spanC19=5/6 promotions=0 elapsed={time.time()-T0:.1f}s EXIT:0")
