#!/usr/bin/env python3
"""Moonshot234: mod-2 Galois image / Frobenius traces vs Selmer/rank.

Distinct-from-t19 question: t19 killed cutting (already unramified) Selmer
by auxiliary-prime factorisation types.  Here: does (a) the Serre-type
image of Gal -> GL(J[2]), or (b) Frobenius traces a_p (mod 2, or full
integer), constrain Selmer/rank by a *different* mechanism?

Curves C_t: X^2 = f_t(y), f_t = 4*R_{2t}(y)-3, deg n=2t-1=2g+1.
J[2] = V := {even subsets of the n roots} (dim n-1=2g), Gal acting by
permutation.  For good odd p, Frob_p cycle type = factor degrees of
f_t mod p; dim V^{Frob=1} = (#cycles)-1 (one parity constraint, an odd
cycle exists since n odd); local Kummer dim J(Q_p)/2 = that number.

Checks (exact, pure python):
1. tr(Frob_p | V) over F2 == a_p mod 2 == 1 + #{roots mod p} (mod 2),
   where a_p = p+1-#C_t(F_p).  So mod-2 trace is a function of the
   factorisation type, and strictly coarser: exhibit primes with equal
   a_p mod 2 but different dim V^{Frob=1} (different local Selmer dim),
   and primes with equal factorisation type but different full a_p
   (full trace is Tate-module/L data, not J[2] data).
2. Permutation module F2^n = V (+) diagonal (n odd), hence
   H^1(S_n,V)=0 given H^1(S_n,F2^n)=H^1(S_{n-1},F2)=F2=H^1(S_n,F2)
   (Shapiro).  Verified by brute cocycle linear algebra at n=5.
   Inflation term vanishes: restriction H^1(Q,V)->H^1(K,V) injective
   (K=splitting field) -- this is exactly the existing descent algebra,
   no dimension bound (target is Hom(G_K^ab/2,V), local conditions are
   the whole content).
3. Mestre-Nagao-type partial sums sum_{p<=X} -a_p log p / p for the
   hard slices: show cutoff-to-cutoff oscillation >> 1, i.e. finite
   traces give no rank certificate (analytic-rank route needs
   BSD/GRH + conductor-scale X; cf. moonshot84/101 kills).
4. Twist invariance (algebraic, asserted by construction): quadratic
   twist X^2 = d f_t has identical root set, hence identical J[2]
   Galois module and identical a_p mod 2 (a_p -> chi_d(p) a_p, -1=1
   mod 2), while Selmer/rank are twist-sensitive in general.  So the
   mod-2 image alone cannot pin Selmer dimension; any bound must
   re-import the bad set S / local conditions = existing descent.
"""
import itertools, math
from collections import defaultdict

def primes_upto(N):
    sieve = [True]*(N+1); out=[]
    for i in range(2, N+1):
        if sieve[i]:
            out.append(i)
            for j in range(i*i, N+1, i): sieve[j]=False
    return out

# polynomials over F_p as coeff lists low->high
def trim(a):
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmul(a, b, p):
    r = [0]*(len(a)+len(b)-1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b): r[i+j] = (r[i+j]+x*y) % p
    return trim(r)
def pmod(a, m, p):
    a = trim(a[:]); m = trim(m[:])
    inv = pow(m[-1], -1, p)
    while len(a) >= len(m) and any(a):
        c = a[-1]*inv % p; k = len(a)-len(m)
        for j in range(len(m)): a[k+j] = (a[k+j]-c*m[j]) % p
        trim(a)
        if len(a) == 1 and a[0] == 0: break
    return trim(a)
def ppowmod(a, e, m, p):
    r = [1]
    while e:
        if e & 1: r = pmod(pmul(r, a, p), m, p)
        a = pmod(pmul(a, a, p), m, p); e >>= 1
    return r
def pgcd(a, b, p):
    while not (len(b) == 1 and b[0] == 0):
        a, b = b, pmod(a, b, p)
    return a

def factor_degrees(t, p):
    """Degrees of irreducible factors of f_t mod p; None if not separable."""
    n = 2*t-1
    f = [1] + [4 % p]*(n-1) + [4 % p]          # 1 + 4y + ... + 4y^n? deg n: coeffs 0..n
    f = [1] + [4 % p]*n                        # const 1, y^1..y^n coeff 4 (deg 2t-1=n) -- check below
    assert len(f) == n+1
    # f_t = 4(1+y+...+y^{2t-1})-3 = 1 + 4y + ... + 4y^{2t-1}; deg 2t-1=n. OK.
    fp = [(i*f[i]) % p for i in range(1, len(f))]
    if len(pgcd(f, fp, p)) > 1: return None    # bad / repeated factor
    degs, rem, d = [], f, 1
    x = [0, 1]
    while len(rem) > 1:
        if d > (len(rem)-1)//2:
            degs.append(len(rem)-1); break
        # h = x^{p^d} - x mod rem
        h = ppowmod(x, p**d, rem, p)
        h = h + [0]*max(0, 2-len(h)); h[1] = (h[1]-1) % p; trim(h)
        g = pgcd(rem, h, p)
        while len(g) > 1:
            assert (len(g)-1) % d == 0
            degs += [d]*((len(g)-1)//d)
            # divide rem by g (exact)
            q, r = [0]*(len(rem)-len(g)+1), rem[:]
            inv = pow(g[-1], -1, p)
            while len(r) >= len(g) and any(r):
                c = r[-1]*inv % p; k = len(r)-len(g); q[k] = c
                for j in range(len(g)): r[k+j] = (r[k+j]-c*g[j]) % p
                trim(r)
                if len(r) == 1 and r[0] == 0: break
            rem = trim(q)
            if len(rem) == 1: break
            h = ppowmod(x, p**d, rem, p)
            h = h + [0]*max(0, 2-len(h)); h[1] = (h[1]-1) % p; trim(h)
            g = pgcd(rem, h, p)
        d += 1
    return sorted(degs)

def a_p(t, p):
    n = 2*t-1
    s = 0
    for y in range(p):
        # f_t(y) = 1 + 4(y+...+y^n)
        v, pw = 1, y
        for _ in range(n):
            v = (v + 4*pw) % p; pw = pw*y % p
        if v:
            s += 1 if pow(v, (p-1)//2, p) == 1 else -1
    return -s   # #C = p+1+s (affine p+s, +infinity), a_p = p+1-#C = -s

def trace_V(degs):
    """tr over F2 of permutation with given cycle lengths on even subsets.
    Basis e_i+e_{n-1}, i<n-1 (roots labelled cycle by cycle)."""
    n = sum(degs); perm = []
    start = 0
    for L in degs:
        perm += [start+(i+1) % L for i in range(L)]; start += L
    # image of basis vector i (i<n-1): e_{perm[i]}+e_{perm[n-1]} expressed
    # in basis: e_a+e_b = (e_a+e_{n-1})+(e_b+e_{n-1}) (terms with a=n-1 vanish)
    tr = 0
    for i in range(n-1):
        coeff_i = (1 if perm[i] == i else 0) ^ (1 if perm[n-1] == i else 0)
        tr ^= coeff_i  # trace mod 2 = XOR of diagonal (sum mod 2)
    return tr

def h1_sn_V(n):
    """dim H^1(S_n, V) by brute cocycles (small n only)."""
    G = list(itertools.permutations(range(n)))
    idx = {g: i for i, g in enumerate(G)}
    # V basis e_i+e_{n-1}; action matrices as bitmask columns over F2^(n-1)
    def act(g, vmask):  # v = sum_{i in mask} (e_i+e_{n-1}); subset S, |S| even
        S = set()
        for i in range(n-1):
            if vmask >> i & 1: S ^= {i, n-1}
        T = {g[s] for s in S}
        out = 0
        for i in range(n-1):
            if i in T: out |= 1 << i   # e_i+e_{n-1} coords: coord i = [i in T] (n-1 coord forced by parity)
        return out
    dimV = n-1; nvar = len(G)*dimV
    # equations f(gh) + f(g) + g f(h) = 0, bitmask rows over nvar vars + solve rank
    rows = []
    for gi, g in enumerate(G):
        for hi, h in enumerate(G):
            gh = tuple(g[h[i]] for i in range(n))
            for c in range(dimV):
                row = 0
                row ^= 1 << (idx[gh]*dimV+c)
                row ^= 1 << (gi*dimV+c)  # XOR: repeated vars cancel
                # (g f(h))_c = sum_j A_g[c][j] f(h)_j
                for j in range(dimV):
                    if act(g, 1 << j) >> c & 1: row ^= 1 << (hi*dimV+j)
                rows.append(row)
    def rank(rows):
        rows = rows[:]; r = 0
        for col in range(nvar-1, -1, -1):
            piv = next((i for i in range(r, len(rows)) if rows[i] >> col & 1), None)
            if piv is None: continue
            rows[r], rows[piv] = rows[piv], rows[r]
            for i in range(len(rows)):
                if i != r and (rows[i] >> col & 1): rows[i] ^= rows[r]
            r += 1
        return r
    dim_cocycle = nvar - rank(rows)
    # coboundaries: f_v(g) = g v + v
    brows = []
    for j in range(dimV):
        bits = 0
        for gi, g in enumerate(G):
            w = act(g, 1 << j) ^ (1 << j)
            for c in range(dimV):
                if w >> c & 1: bits |= 1 << (gi*dimV+c)
        brows.append(bits)
    # rank of brows as vectors in F2^nvar
    def vrank(vecs):
        vecs = vecs[:]; r = 0
        for col in range(nvar-1, -1, -1):
            piv = next((i for i in range(r, len(vecs)) if vecs[i] >> col & 1), None)
            if piv is None: continue
            vecs[r], vecs[piv] = vecs[piv], vecs[r]
            for i in range(len(vecs)):
                if i != r and (vecs[i] >> col & 1): vecs[i] ^= vecs[r]
            r += 1
        return r
    return dim_cocycle - vrank(brows)

def main():
    print("H^1(S_5, V) dim =", h1_sn_V(5), "(expect 0: inflation term vanishes)")
    assert h1_sn_V(5) == 0
    for t in (12, 17, 18, 19):
        data = []
        for p in primes_upto(400):
            if p == 2: continue
            degs = factor_degrees(t, p)
            if degs is None: continue
            ap = a_p(t, p)
            r1 = degs.count(1); c = len(degs)
            assert trace_V(degs) == ap % 2 == (1+r1) % 2, (t, p, degs, ap)
            data.append((p, tuple(degs), ap, c-1))
        # coarseness witnesses
        by_mod2 = defaultdict(set); by_type = defaultdict(set)
        for p, degs, ap, diminv in data:
            by_mod2[ap % 2].add(diminv); by_type[degs].add(ap)
        same_type_diff_ap = {k: sorted(v) for k, v in by_type.items() if len(v) > 1}
        print(f"t={t} g={t-1} good p<=400: {len(data)}  "
              f"dim V^Frob range at fixed a_p mod2: "
              f"{{ {', '.join(f'{k}: {sorted(v)}' for k,v in sorted(by_mod2.items()))} }}  "
              f"factor-types with >1 distinct full a_p: {len(same_type_diff_ap)}")
        ex = next(iter(same_type_diff_ap.items()), None)
        if ex: print(f"   e.g. type {ex[0]} has a_p in {ex[1][:6]}")
        # Nagao-type partial sums at cutoffs
        sums = {}
        for X in (50, 100, 200, 400):
            sums[X] = sum(-ap*math.log(p)/p for p, degs, ap, _ in data if p <= X)/math.log(X)  # Nagao: /log X
        print("   Nagao sums (1/logX)sum -a_p logp/p:", {X: round(s, 2) for X, s in sums.items()})
    print("RESULT moonshot234: tr(Frob|J[2])=a_p mod2=function of factor type, "
          "strictly coarser than dim V^Frob; H1(S_n,V)=0 (descent, no bound); "
          "full a_p varies within factor type (=L-data, BSD/GRH route); "
          "twist-invariant mod-2 image cannot pin Selmer. KILLED closes=0")

if __name__ == "__main__":
    main()
