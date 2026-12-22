#!/usr/bin/env python3
"""Moonshot244 -- reduction-mod-p ell-saturation of enlarged Gamma.

NEW route (not swarm110 R1 descent / R2 height / R3 Coleman log
lattice / R4 MW saturation / R5 UNKNOWN): for a prime ell and good
reduction primes p (p = ell allowed), reduction gives

    Gamma/ell*Gamma  ->  prod_p J(F_p)/ell*J(F_p).

If this map is injective for the named basis generators of Gamma
(basis-only Gamma, swarm110 S1c convention), then
Gamma cap ell*J(Q) = ell*Gamma: ell-saturation, i.e. index prime
to ell in the saturation sense, and the basis is Z-independent.
Proof: gamma = sum n_i gamma_i = ell*D, D in J(Q), reduces to
ell*Dbar at every good p, so e = n mod ell is in the kernel;
injectivity forces e = 0.  This is exactly the unit residue-symbol
argument (delta_unit_odd_saturation) transported to J(Q), with
J(F_p)/ell*J(F_p) in place of mu_ell.  Coleman consumers: ell=3 at
C13/t17, ell=5 at t12/t15/t18 (branchA pipelines); both ell=3,5 are
tested at every slice.  Saturation is unconditional (no Selmer /
GRH input); finite index / rank equality still needs the GRH-
labelled Selmer identification, delta_class is untouched.

Exact test per (slice, p, ell), ell | N = #J(F_p) (PARI
hyperellcharpoly, exact path pinned below; cross-checked by point
count #X(F_p) = p+1+coeff_{2g-1} and N*R = 0 calibration):
  k = v_ell(N), m = N/ell^k.  a(gamma) = m*gamma_bar lies in the
  ell-Sylow A_ell of J(F_p), and gamma_bar in ell*J(F_p) iff
  a(gamma) in ell*A_ell (the prime-to-ell part is ell-divisible).
  A_ell is generated explicitly: random rational divisors (F_p
  points and F_{p^2} conjugate pairs), projected by m, subgroup
  closure; generation is CERTIFIED by |H| = ell^k, so H = A_ell,
  no trust in randomness.  Coordinates of a(gamma_i) in the
  F_ell-vector space H/ell*H are computed by coset enumeration.
  Rank of all coordinate rows across p = s proves injectivity.
Mumford/Cantor arithmetic mod p is own exact code, calibrated by
the A/B orbit relations D0+sum_A D_d = 0, 3*D0+sum_B D_d = 0 in
J(F_p) and by exact division u | v^2-f_t over Z for every basis
generator.  Controls: ell*gamma_1 has coordinate 0, 2*gamma_1 has
coordinate 2*coord(gamma_1) (ell=3,5 test must not flag doubling).
Primes with k too large for enumeration, u not separable mod p, or
H-generation failure are skipped and recorded, never counted.

Basis provenance (span-full in computed kernel, GRH-labelled):
C13 {D0,D5}, t15 {D0,D3,D6,D9,D15} (swarm103/orbit_cond2);
t12 {D0,D3,D6,D7,D12} (crack104h) + moonshot239 Phi14 and
u=[1,2,2,1,1] hits; t17 {D0,D3,D11} + crack21 + crack30 hits;
t18 greedy orbit {D0,D3,D5,D6,D7,D9,D11,D12,D18} + crack21 +
crack24 hits.  Orbit D_d: u=Phi_d, v=1 (d|2t-1), v=2y+1
(d|2t-3), v=2y^(d/3)+1 (d|2t, 3|d); D0: u=y, v=1, point (0,1).
Family reps are unique (B/C overlap only at d=3, 3|t, where the
two v coincide).  Curve C_t: X^2 = f_t(y) = 1+4y+...+4y^(2t-1),
genus g=t-1.

Usage: python3 drafts/moonshot244.py [slice ...] [--pmax N]
No commit, no Lean.  RESULT line is the acceptance token.
"""
import random
import subprocess
import sys
import time

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
ELLS = (3, 5)
KCAP = {3: 7, 5: 5}          # |H| = ell^k enumeration cap
PMAX_DEFAULT = 127

# ---------- polynomials over F_p (low->high, trimmed, [] = 0) ----------
def trim(a, p):
    a = [x % p for x in a]
    while a and a[-1] == 0:
        a.pop()
    return a

def padd(a, b, p):
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(max(len(a), len(b)))], p)

def psub(a, b, p):
    return trim([(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0)
                 for i in range(max(len(a), len(b)))], p)

def pmul(a, b, p):
    if not a or not b:
        return []
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                r[i + j] = (r[i + j] + x * y) % p
    return trim(r, p)

def pdivmod(a, b, p):
    a = trim(a, p); b = trim(b, p)
    assert b
    q = [0] * max(0, len(a) - len(b) + 1)
    inv = pow(b[-1], -1, p)
    while a and len(a) >= len(b):
        c = a[-1] * inv % p
        d = len(a) - len(b)
        q[d] = c
        a = psub(a, pmul([0] * d + [c], b, p), p)
    return trim(q, p), a

def pmod(a, b, p):
    return pdivmod(a, b, p)[1]

def monic(a, p):
    if not a:
        return a
    inv = pow(a[-1], -1, p)
    return trim([x * inv for x in a], p)

def xgcd(a, b, p):
    """(d, s, t), d monic, d = s*a + t*b over F_p."""
    if not b:
        inv = pow(a[-1], -1, p)
        return monic(a, p), trim([inv], p), []
    r0, r1 = a, b
    s0, s1 = [1], []
    t0, t1 = [], [1]
    while r1:
        q, r = pdivmod(r0, r1, p)
        r0, r1 = r1, r
        s0, s1 = s1, psub(s0, pmul(q, s1, p), p)
        t0, t1 = t1, psub(t0, pmul(q, t1, p), p)
    inv = pow(r0[-1], -1, p)
    return (monic(r0, p), trim([x * inv for x in s0], p),
            trim([x * inv for x in t0], p))

# ---------- Jacobian of C_t over F_p, Mumford (u, v), Cantor ----------
ZERO = ((1,), ())

class Jac:
    def __init__(self, t, p):
        self.t, self.p, self.g = t, p, t - 1
        self.f = trim([1] + [4] * (2 * t - 1), p)

    def norm(self, D):
        u, v = D
        u = monic(list(u), self.p)
        v = pmod(list(v), u, self.p) if len(u) > 1 else []
        return (tuple(u), tuple(v))

    def check(self, D):
        u, v = [list(x) for x in D]
        assert u and u[-1] == 1 and len(u) - 1 <= self.g, D
        assert pmod(psub(pmul(v, v, self.p), self.f, self.p), u, self.p) == []
        return True

    def add(self, D1, D2):
        p = self.p
        u1, v1 = [list(x) for x in D1]
        u2, v2 = [list(x) for x in D2]
        d1, e1, e2 = xgcd(u1, u2, p)
        d, c1, c2 = xgcd(d1, padd(v1, v2, p), p)
        s1, s2, s3 = pmul(c1, e1, p), pmul(c1, e2, p), c2
        u = pdivmod(pmul(u1, u2, p), pmul(d, d, p), p)[0]
        num = padd(padd(pmul(pmul(s1, u1, p), v2, p),
                        pmul(pmul(s2, u2, p), v1, p), p),
                   pmul(s3, padd(pmul(v1, v2, p), self.f, p), p), p)
        v = pmod(pdivmod(num, d, p)[0], u, p)
        while len(u) - 1 > self.g:      # Cantor reduction
            u = monic(pdivmod(psub(self.f, pmul(v, v, p), p), u, p)[0], p)
            v = pmod([-x for x in v], u, p) if len(u) > 1 else []
        return self.norm((u, v))

    def neg(self, D):
        u, v = D
        return self.norm((list(u), [-x for x in v]))

    def muln(self, D, n):
        if n < 0:
            return self.muln(self.neg(D), -n)
        R, B = ZERO, D
        while n:
            if n & 1:
                R = self.add(R, B)
            B = self.add(B, B)
            n >>= 1
        return R

    def rational_divisors(self):
        """Degree-1 (F_p points) and degree-2 (F_{p^2} conjugate
        pair) rational divisor classes, as Mumford pairs."""
        p, out = self.p, []
        squares = {}
        for y in range(p):
            squares.setdefault(y * y % p, y)
        for x in range(p):
            fv = sum(c * pow(x, i, p) for i, c in enumerate(self.f)) % p
            if fv in squares:
                out.append((((-x) % p, 1), (squares[fv],)))
        # F_{p^2} = F_p[theta]/(theta^2-nr), element (a,b)=a+b*theta
        nr = next(a for a in range(2, p) if pow(a, (p - 1) // 2, p) == p - 1)
        def fmul(A, B):
            return ((A[0] * B[0] + A[1] * B[1] * nr) % p,
                    (A[0] * B[1] + A[1] * B[0]) % p)
        sq2 = {}
        for a in range(p):
            for b in range(p):
                sq2.setdefault(fmul((a, b), (a, b)), (a, b))
        for a in range(p):
            for b in range(1, (p - 1) // 2 + 1):   # conj. reps b>0
                x = (a, b)
                fv, xp = (0, 0), (1, 0)
                for c in self.f:
                    fv = ((fv[0] + c * xp[0]) % p, (fv[1] + c * xp[1]) % p)
                    xp = fmul(xp, x)
                if fv not in sq2:
                    continue
                cy, dy = sq2[fv]                    # y = cy + dy*theta
                alpha = dy * pow(b, -1, p) % p
                beta = (cy - alpha * a) % p
                u = ((a * a - b * b * nr) % p, (-2 * a) % p, 1)
                out.append((u, (beta, alpha)))
        for D in out:
            self.check(self.norm(D))
        return [self.norm(D) for D in out]

    def rand_div(self, rng, divs):
        R = ZERO
        for _ in range(self.g // 2 + 1):
            R = self.add(R, rng.choice(divs))
        return R

# ---------- integer polynomials / cyclotomic ----------
def mul_int(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    while r and r[-1] == 0:
        r.pop()
    return r

def divmod_int(a, b):
    a = a[:]
    q = [0] * max(0, len(a) - len(b) + 1)
    while a and len(a) >= len(b):
        assert a[-1] % b[-1] == 0
        c = a[-1] // b[-1]
        d = len(a) - len(b)
        q[d] = c
        for j in range(len(b)):
            a[d + j] -= c * b[j]
        while a and a[-1] == 0:
            a.pop()
    return q, a

def cyclo(d):
    def mobius(n):
        r, q = 1, 2
        while q * q <= n:
            if n % q == 0:
                n //= q
                r = -r
                if n % q == 0:
                    return 0
            q += 1
        return -r if n > 1 else r
    num, den = [1], [1]
    for e in range(1, d + 1):
        if d % e == 0:
            poly = [0] * (e + 1)
            poly[0], poly[e] = -1, 1
            if mobius(d // e) == 1:
                num = mul_int(num, poly)
            elif mobius(d // e) == -1:
                den = mul_int(den, poly)
    q, r = divmod_int(num, den)
    assert not r
    return q

def orbit(t, d):
    if (2 * t - 1) % d == 0:
        v = [1]
    elif (2 * t - 3) % d == 0:
        v = [1, 2]
    else:
        assert (2 * t) % d == 0 and d % 3 == 0, (t, d)
        v = [1] + [0] * (d // 3 - 1) + [2]
    return (f"D{d}", cyclo(d), v)

def D0():
    return ("D0", [0, 1], [1])

SLICES = {
    "C13": (13, 3, [D0(), orbit(13, 5)]),
    "t12": (12, 5, [D0(), orbit(12, 3), orbit(12, 6), orbit(12, 7),
                    orbit(12, 12),
                    ("Phi14", [1, -1, 1, -1, 1, -1, 1], [-1, 0, -2, 0, -2]),
                    ("m239", [1, 2, 2, 1, 1], [-5, -4, 6, 14])]),
    "t15": (15, 5, [D0(), orbit(15, 3), orbit(15, 6), orbit(15, 9),
                    orbit(15, 15)]),
    "t17": (17, 3, [D0(), orbit(17, 3), orbit(17, 11),
                    ("crack21", [1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1,
                                 1, 1, -1, -1, 1],
                     [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2,
                      -2, -4]),
                    ("crack30", [1, -1, -2, 1, 2, 0, -1, 0, 1],
                     [5, -4, -10, 10, 16, 0, -8, -6])]),
    "t18": (18, 5, [D0(), orbit(18, 3), orbit(18, 5), orbit(18, 6),
                    orbit(18, 7), orbit(18, 9), orbit(18, 11),
                    orbit(18, 12), orbit(18, 18),
                    ("crack21", [1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0,
                                 0, 1],
                     [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]),
                    ("crack24", [1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1,
                                 -1, 1],
                     [7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2])]),
}

# ---------- F_ell linear algebra ----------
def fell_rank(rows, ncol, ell):
    basis, rank = {}, 0
    for row in rows:
        v = [x % ell for x in row]
        for i in range(ncol):
            if v[i]:
                if i in basis:
                    fac = v[i] * pow(basis[i][i], -1, ell) % ell
                    v = [(a - fac * b) % ell for a, b in zip(v, basis[i])]
                else:
                    basis[i] = v
                    rank += 1
                    break
    return rank

def quotient_coords(J, H, ell, a_list):
    """Coordinates in H/ell*H (F_ell-vector space) of a_list in H.
    Returns (coords, r, lookup) with lookup(a) for further a in H."""
    ellH = {J.muln(x, ell) for x in H}
    coset, reps = {}, []
    for x in H:
        if x not in coset:
            cid = len(reps)
            reps.append(x)
            for y in ellH:
                coset[J.add(x, y)] = cid
    r = 0
    while ell ** r < len(reps):
        r += 1
    assert ell ** r == len(reps), (len(reps), ell)
    span = {coset[ZERO]: (0,) * r}
    gens = []
    for x in reps:
        if coset[x] in span:
            continue
        gens.append(x)
        newspan = dict(span)
        cur = ZERO
        for e in range(1, ell):
            cur = J.add(cur, x)
            for cid, vec in span.items():
                c2 = coset[J.add(cur, reps[cid])]
                v = list(vec)
                v[len(gens) - 1] = e
                newspan[c2] = tuple(v)
        span = newspan
        if len(gens) == r:
            break
    assert len(span) == len(reps)
    lookup = lambda a: span[coset[a]]   # noqa: E731
    return [lookup(a) for a in a_list], r, lookup

# ---------- PARI #J(F_p) ----------
def gp_N(t, p):
    """(N, c) with N=#J(F_p), c=coeff_{2g-1} of Frobenius charpoly
    (so #X(F_p)=p+1+c), or None if bad reduction at p."""
    script = (
        "default(parisize, 64000000);\n"
        "scan(t,p)={\n"
        "  my(f=1+4*sum(i=1,2*t-1,y^i));\n"
        "  my(fm=Mod(f,p));\n"
        "  if(poldegree(gcd(fm,deriv(fm)))>0, print(\"BAD\"); return);\n"
        "  my(L=hyperellcharpoly(fm));\n"
        "  print(subst(L,x,1),\" \",polcoeff(L,2*t-3,x));\n"
        "};\n"
        f"scan({t},{p});\nquit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=300)
    lines = [ln.split() for ln in out.stdout.splitlines() if ln.split()]
    assert lines, (t, p, out.stdout, out.stderr)
    if lines[-1] == ["BAD"]:
        return None
    return int(lines[-1][0]), int(lines[-1][1])

def gp_stream(t, pmax):
    """Yield (p, N, c) or (p, None, None) for primes 3<=p<=pmax,
    one GP process, terminated by caller closing the generator."""
    script = (
        "default(parisize, 64000000);\n"
        "scan(t,pmax)={\n"
        "  my(f=1+4*sum(i=1,2*t-1,y^i));\n"
        "  forprime(p=3,pmax,\n"
        "    my(fm=Mod(f,p));\n"
        "    if(poldegree(gcd(fm,deriv(fm)))>0, print(p,\" BAD\"); next);\n"
        "    my(L=hyperellcharpoly(fm));\n"
        "    print(p,\" \",subst(L,x,1),\" \",polcoeff(L,2*t-3,x));\n"
        "  );\n"
        "};\n"
        f"scan({t},{pmax});\nquit;\n")
    proc = subprocess.Popen([GP, "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(script)
    proc.stdin.close()
    try:
        for line in proc.stdout:
            parts = line.split()
            if len(parts) == 2 and parts[1] == "BAD":
                yield int(parts[0]), None, None
            elif len(parts) == 3:
                yield int(parts[0]), int(parts[1]), int(parts[2])
    finally:
        proc.terminate()


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out

def reduce_gen(J, u, v):
    """Basis generator mod p, or None if u not separable mod p."""
    p = J.p
    um = trim(u, p)
    deriv = trim([i * um[i] for i in range(1, len(um))], p)
    if len(xgcd(um, deriv, p)[0]) > 1:
        return None
    D = J.norm((um, pmod(trim(v, p), um, p)))
    J.check(D)
    return D

def calibrate_relations(t):
    """A/B orbit relations in J(F_p) at first usable p in 5,7,11,13."""
    for p in (5, 7, 11, 13):
        if gp_N(t, p) is None:
            continue
        J = Jac(t, p)
        def red(d):
            name, u, v = orbit(t, d)
            um = trim(u, p)
            if len(xgcd(um, trim([i * um[i] for i in range(1, len(um))],
                                 p), p)[0]) > 1:
                return None
            return J.add(J.norm((um, pmod(trim(v, p), um, p))), ZERO)
        d0 = reduce_gen(J, [0, 1], [1])
        relA = [d for d in range(2, 2 * t) if (2 * t - 1) % d == 0]
        relB = [d for d in range(2, 2 * t) if (2 * t - 3) % d == 0]
        parts = [red(d) for d in relA + relB]
        if d0 is None or any(x is None for x in parts):
            continue
        S = d0
        for d in relA:
            S = J.add(S, red(d))
        assert S == ZERO, ("relA", t, p, S)
        S = J.muln(d0, 3)
        for d in relB:
            S = J.add(S, red(d))
        assert S == ZERO, ("relB", t, p, S)
        return p
    raise AssertionError(f"no calibration prime t={t}")

def solve(name, pmax, ells=ELLS):
    t, coleman_ell, gens = SLICES[name]
    s = len(gens)
    f_int = [1] + [4] * (2 * t - 1)
    for gname, u, v in gens:      # exact u | v^2 - f_t over Z
        assert u[-1] == 1 and len(u) - 1 <= t - 1, (name, gname)
        num = mul_int(v, v)
        num = [(num[i] if i < len(num) else 0) -
               (f_int[i] if i < len(f_int) else 0)
               for i in range(max(len(num), len(f_int)))]
        while num and num[-1] == 0:
            num.pop()
        assert divmod_int(num, u)[1] == [], (name, gname)
    calib_p = calibrate_relations(t)
    print(f"stage {name} t={t} s={s} coleman_ell={coleman_ell} "
          f"gens={[g[0] for g in gens]} calib_p={calib_p} "
          f"relations_AB=0 exact_division=1", flush=True)
    rows = {ell: [] for ell in ells}
    used = {ell: [] for ell in ells}
    skipped = []
    controlled = set()
    stream = gp_stream(t, pmax)
    for p, N, c in stream:
        if all(fell_rank(rows[ell], s, ell) == s for ell in ells):
            break
        if N is None:
            skipped.append(f"{p}:bad")
            continue
        J = Jac(t, p)
        # point-count cross-check of charpoly
        npts = 0
        squares = {y * y % p for y in range(p)}
        for x in range(p):
            fv = sum(cf * pow(x, i, p) for i, cf in enumerate(J.f)) % p
            npts += 2 if fv in squares and fv else (1 if fv == 0 else 0)
        assert npts + 1 == p + 1 + c, (name, p, npts, c)  # +1 = infinity
        Ds = [reduce_gen(J, u, v) for _, u, v in gens]
        if any(D is None for D in Ds):
            skipped.append(f"{p}:u_nonsep")
            continue
        divs = None
        for ell in ells:
            if fell_rank(rows[ell], s, ell) == s:
                continue
            k, m = 0, N
            while m % ell == 0:
                m //= ell
                k += 1
            if k == 0:
                continue
            if k > KCAP[ell]:
                skipped.append(f"{p}:ell{ell}_k{k}_cap")
                continue
            if divs is None:
                divs = J.rational_divisors()
            rng = random.Random(100000 * t + 1000 * p + ell)
            H, trials = {ZERO}, 0
            while len(H) < ell ** k and trials < 300:
                trials += 1
                a = J.muln(J.rand_div(rng, divs), m)
                if a in H:
                    continue
                cur, new = ZERO, set(H)
                while True:
                    cur = J.add(cur, a)
                    if cur in H:
                        break
                    for x in H:
                        new.add(J.add(cur, x))
                H = new
            if len(H) != ell ** k:
                skipped.append(f"{p}:ell{ell}_Hgen_{len(H)}/{ell**k}")
                continue
            a_list = [J.muln(D, m) for D in Ds]
            assert all(a in H for a in a_list), (name, p, ell)
            coords, r, lookup = quotient_coords(J, H, ell, a_list)
            if ell not in controlled:      # controls, once per ell
                controlled.add(ell)
                assert lookup(J.muln(a_list[0], ell)) == (0,) * r
                assert lookup(J.muln(a_list[0], 2)) == tuple(
                    2 * x % ell for x in coords[0])
                R = J.rand_div(rng, divs)
                assert J.muln(R, N) == ZERO, (name, p, "N*R")
            rows[ell] += [[coords[i][j] for i in range(s)]
                          for j in range(r)]
            used[ell].append(p)
            print(f"row {name} p={p} ell={ell} k={k} r={r} "
                  f"trials={trials} rank={fell_rank(rows[ell], s, ell)}/{s} "
                  f"coords={coords}", flush=True)
    ranks = {ell: fell_rank(rows[ell], s, ell) for ell in ells}
    print(f"stage {name} FINAL s={s} "
          + " ".join(f"ell{ell}_rank={ranks[ell]}/{s} "
                     f"sat{ell}={int(ranks[ell] == s)} "
                     f"primes{ell}={used[ell]}" for ell in ells)
          + f" skipped={skipped}", flush=True)
    return ranks, s, coleman_ell

def main(argv):
    pmax = PMAX_DEFAULT
    ells = ELLS
    names = []
    it = iter(argv)
    for a in it:
        if a == "--pmax":
            pmax = int(next(it))
        elif a == "--ells":
            ells = tuple(int(x) for x in next(it).split(","))
        else:
            names.append(a)
    names = names or ["C13", "t12", "t15", "t17", "t18"]
    t0 = time.time()
    summary = []
    for name in names:
        ranks, s, coleman_ell = solve(name, pmax, ells)
        summary.append(
            f"{name}:s{s},"
            + ",".join(f"sat{ell}={int(ranks[ell] == s)}" for ell in ells)
            + f",coleman_ell={coleman_ell},"
            f"coleman_sat={int(ranks.get(coleman_ell, 0) == s)}")
    print(f"RESULT moonshot244 {' '.join(summary)} "
          f"pmax={pmax} elapsed={time.time() - t0:.1f}s "
          f"delta_paid=0 closes=0 GRH_selmer_id=unchanged")
    print("EXIT:0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
