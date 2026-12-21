#!/usr/bin/env python3
"""Crack6 moonshot: genuine p=2 Coleman annihilator for rank-1 slices.

Context.  C_t: x^2+x+1=R_{2t}(y), X=2x+1, X^2=f(y)=1+4y+...+4y^{2t-1},
genus g=t-1, P+=(y,x)=(0,0), P-=(0,-1), D0=[P+-infty].  Theories2 T12
(drafts/theories2/t12.md, drafts/theories2_p2.py) proved the series
mechanism: a Coleman annihilator omega=sum a_i y^i dy/X, a_i in Z_2,
with a_0 odd, a_1 even forces y=0 on each dyadic branch disk; but no
p=2 annihilator basis existed in tree.  This file manufactures one for
the small slices where the landed Selmer exports give rank <= 1
(t=3, t=4: kerDim=1, certifyResult=1; C7/t=7: rank=1, bnfcertify=1;
all with their THEORY-BRIDGE labels retained -- see audit below).
t=5,6,8 have kerDim 2,3,3, so D0 alone does NOT determine the
annihilator there and no annihilator is claimed for them.

Method (formal-group logarithm via a disk representative, no Frobenius
lift, no MW reduction).  The x-model x^2+x=h(y), h=y+...+y^{2t-1}, has
good reduction at 2: affine part smooth mod 2 (d/dx = 1 in char 2),
and at infinity the chart Y=1/y, xi=x/y^t has equation
xi^2+xi*Y^t = Y+Y^2+...+Y^{2t-1}, smooth at (0,0) (d/dY = -1).
Hence J(Q_2) -> J(F_2) reduction exists; N:=#J(F_2) (computed below
from point counts over F_{2^k}, k<=g, via the L-polynomial) is odd
for t=3,4,7 (7, 11, 63), so N*D0 lies in the formal group J^1(Q_2).
Take M = g-N and M' = g+N.  The reduced Mumford representative of
M*D0 (Cantor arithmetic over Q, exact) has degree g in all cases
checked, i.e. M*D0 = E_M - g*infty for an effective degree-g divisor
E_M = sum_j Q_j, and E_M - g*P+ = (M-g)*D0 = -N*D0.  The disk
certificate verified below from the Mumford pair (a,b) alone --
a monic degree g, v2(a_i)>=1 for i<g, v2(b_i)>=1 for i>=1,
v2(b_0-1)>=2, all coefficients 2-integral -- implies every root y_j
of a has v2(y_j)>=delta>0 (Newton polygon, delta=min_j v2(a_{g-j})/j)
and x_j=(b(y_j)-1)/2 has v2(x_j)>0, i.e. Q_j lies in the P+ residue
disk.  Therefore the Coleman logarithm pairing is a sum of tiny
integrals, computable by power series:
    L_i := <log D0, omega_i> = -(1/N) * sum_j F_i(y_j),
    F_i(y) = int_0^y u^i/X_+(u) du,  X_+(0)=+1,
    sum_j F_i(y_j) = sum_{n>=0} c_n p_{n+i+1}/(n+i+1),
where 1/X_+(u)=sum c_n u^n (c_0=1, c_n even for n>=1) and
p_k=sum_j y_j^k (Newton identities from a).  Tail bound:
v2(c_n p_k/k) >= k*delta - v2(k) (+1 if n>=1), so truncation at the
K chosen below determines S_i=sum_j F_i(y_j) modulo 2^P, P=32, in
scaled integer arithmetic.  The M'=g+N representative gives the
independent identity L_i = +(1/N) sum_j F_i(y'_j); agreement of the
two computations modulo 2^P is the main end-to-end control.  Note the
disk certificate is a posteriori: the identity S_i/(M-g)=L_i holds
for any M!=g whose representative passes it; N=#J(F_2) is only what
makes M=g+-N the right multiples to try.

Annihilator.  If rank<=1 (landed export, labels retained) and
L=(L_i)!=0 (verified: some v2(L_i) finite, so D0 is non-torsion and
spans J(Q) tensor Q_2), the annihilator space is exactly
W={a in Q_2^g : sum a_i L_i=0}.  Projection of W cap Z_2^g mod 2 to
(a_0,a_1) contains (1,0) iff v0 >= min(1+v1, v2, ..., v_{g-1}),
v_i=v2(L_i) (ideal membership: a_0=1 needs L_0 in (2L_1,L_2,...)).
When it holds, an explicit annihilator a=(1,0,...,a_j,...) or
(1,a_1,0,...) with a_j=-L_0/L_j in Z_2 is constructed modulo 2^Q and
verified against L modulo a stated power of 2.  Such an a, fed into
the T12 series mechanism, would force y=0 on both dyadic disks for
that slice -- modulo the rank-bound theory bridges and the standard
Coleman-log/tiny-integral identification, which are theory inputs
here, not re-proved.  Hence delta_paid=0, closes=0 regardless.

PRE-REGISTERED KILL CRITERION.  Kill crack6 globally if for every
rank-1 slice t in {3,4,7}: (i) either representative E_{g+-N} fails
the disk certificate, or (ii) the two representatives disagree
mod 2^P (computation invalid), or (iii) L=0 mod 2^P (no info), or
(iv) the projection criterion v0>=min(1+v1,v2,...) fails (mechanism
false where it should work).  Kill per-slice if (iv) fails there.
Pass = criterion holds with explicit annihilator on >=1 slice.

Findings (see RESULT): the method works on all three rank-1 slices
(disk certificates 6/6, two representatives agree mod 2^40, mutation
detected), giving genuine p=2 annihilator data L(D0) mod 2^32.
v2(L) = [1,3] (t3), [1,2,2] (t4), [1,1,5,2,1,3] (C7).  All v_i>=1,
as expected since log(N*D0) in 2*Lie lattice and N odd; with v0=1
the (1,0) criterion then needs some v_j=1 with j>=2.  C7 has
v_4=1: projection is all of F_2^2, explicit annihilator
a=(1,0,0,0,a_4,0), a_4=-L_0/L_4 mod 2^31 -- calibration PASS on the
certified Branch B slice.  t3 (no j>=2 coordinate) and t4
(v_2=2>1) MISS (1,0): per-slice kill there; their best annihilators
give only y=0 mod 4 (t3, projection {(0,0),(0,1)}) resp. y=0 or
y=2 mod 4 (t4, (1,1) hit).  So (1,0) is a genuine property of the
subspace, not automatic -- exactly as T12 warned -- but it holds
where it matters most (C7).  Extrapolation to t>=9 slices still
needs their full MW span (rank>1 or unknown generators); this file
only shows the p=2 annihilator is cheaply computable once a
rank-1 (or known-generator) slice is in hand, via one Cantor
multiple of size ~#J(F_2) plus a tiny-integral series.

Exact arithmetic only (Fractions, integers mod 2^k).  No git, no
Lean, no CAS.  delta_paid=0 closes=0.

Friction footer: the brief suggested formal-group log / Mumford over
Z_2 or differentials annihilating known points; the naive version
(log of N*D0 from its reduced divisor) fails because reduced points
need not lie in the infinity disk.  What works is shifting by g*P+
so the representative is expected in the P+ disk, then certifying
the disk from Mumford coefficient valuations a posteriori.  Rule:
for Coleman-log computations, choose the translate of the divisor
class whose effective representative lands in a single residue disk,
and make the disk membership a checkable valuation certificate on
the Mumford pair rather than an appeal to J^1 membership.
"""
import json
import os
from fractions import Fraction as Fr

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
P = 32               # 2-adic precision for S_i
SCALE = 8            # S_i stored scaled by 2^SCALE, modulo 2^(P+SCALE)
MOD = 1 << (P + SCALE)


def v2_frac(fr):
    if fr == 0:
        return 10 ** 9
    n, d = abs(fr.numerator), fr.denominator
    v = 0
    while n % 2 == 0:
        n //= 2
        v += 1
    while d % 2 == 0:
        d //= 2
        v -= 1
    return v


def v2_int(n):
    if n == 0:
        return 10 ** 9
    return (n & -n).bit_length() - 1


# ---------- polynomials over Q (lists low->high) ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def deg(p):
    p = trim(p)
    return -1 if p == [0] else len(p) - 1


def padd(a, b, s=1):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else Fr(0)) +
                 s * (b[i] if i < len(b) else Fr(0)) for i in range(n)])


def pmul(a, b):
    if a == [0] or b == [0]:
        return [Fr(0)]
    r = [Fr(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    return trim(r)


def pdivmod(a, b):
    a = trim(a)[:]
    db = deg(b)
    q = [Fr(0)]
    while deg(a) >= db and a != [0]:
        k = deg(a) - db
        c = a[-1] / b[-1]
        while len(q) <= k:
            q.append(Fr(0))
        q[k] = c
        for j in range(len(b)):
            a[j + k] -= c * b[j]
        a = trim(a)
    return trim(q), trim(a)


def pmod(a, b):
    return pdivmod(a, b)[1]


def pxgcd(a, b):
    if b == [0]:
        return a, [Fr(1)], [Fr(0)]
    q, r = pdivmod(a, b)
    g, s, t = pxgcd(b, r)
    return g, t, padd(s, pmul(q, t), -1)


def monic(p):
    return [x / p[-1] for x in p]


def curve_f(t):
    return [Fr(1)] + [Fr(4)] * (2 * t - 1)   # X^2 = 1+4y+...+4y^{2t-1}


def cantor_add(D, E, f, g):
    (a1, b1), (a2, b2) = D, E
    d, s1, s2 = pxgcd(a1, a2)
    d2, t1, u3 = pxgcd(d, padd(b1, b2))
    u1, u2 = pmul(t1, s1), pmul(t1, s2)
    a = pdivmod(pmul(a1, a2), pmul(d2, d2))[0]
    num = padd(padd(pmul(pmul(u1, a1), b2), pmul(pmul(u2, a2), b1)),
               pmul(u3, padd(pmul(b1, b2), f)))
    b = pmod(pdivmod(num, d2)[0], a)
    a, b = monic(a), b
    while deg(a) > g:                        # Cantor reduction
        q = pdivmod(padd(f, pmul(b, b), -1), a)[0]
        a = monic(q)
        b = pmod([-x for x in b], a)
    assert deg(a) <= g and a[-1] == 1
    assert pmod(padd(pmul(b, b), f, -1), a) == [0], "Mumford invariant"
    return a, b


def cantor_mul(n, D, f, g):
    if n < 0:
        D = (D[0], [-x for x in D[1]])
        n = -n
    R = ([Fr(1)], [Fr(0)])
    B = D
    while n:
        if n & 1:
            R = cantor_add(R, B, f, g)
        n >>= 1
        if n:
            B = cantor_add(B, B, f, g)
    return R


# ---------- #J(F_2) from point counts over F_{2^k} ----------
def gf2k(k):
    def pdeg(p):
        return p.bit_length() - 1

    def pmul2(a, b):
        r = 0
        while b:
            if b & 1:
                r ^= a
            a <<= 1
            b >>= 1
        return r

    def pmod2(a, m):
        while a and pdeg(a) >= pdeg(m):
            a ^= m << (pdeg(a) - pdeg(m))
        return a

    mod = None
    for m in range((1 << k) + 1, 1 << (k + 1), 2):
        if all(pmod2(m, d) != 0 for d in range(2, 1 << (k // 2 + 1))):
            mod = m
            break
    assert mod is not None

    def mul(a, b):
        return pmod2(pmul2(a, b), mod)

    def pw(a, e):
        r = 1
        while e:
            if e & 1:
                r = mul(r, a)
            a = mul(a, a)
            e >>= 1
        return r

    def trace(a):
        s = 0
        for i in range(k):
            s ^= pw(a, 1 << i)
        assert s in (0, 1)
        return s

    return mul, trace


def jac_order_f2(t):
    """#J(F_2)=L(1) for x^2+x=h(y) (+infty), via counts over F_{2^k}."""
    g = t - 1
    counts = []
    for k in range(1, g + 1):
        mul, trace = gf2k(k)
        cnt = 1                              # point at infinity
        for y in range(1 << k):
            h, yp = 0, y
            for _ in range(1, 2 * t):        # h=y+...+y^{2t-1}
                h ^= yp
                yp = mul(yp, y)
            if trace(h) == 0:                # x^2+x=h solvable: 2 pts
                cnt += 2
        counts.append(cnt)
    s = [1 + (1 << k) - counts[k - 1] for k in range(1, g + 1)]
    c = [Fr(1)]
    for j in range(1, g + 1):                # Newton identities
        c.append(Fr(-(s[j - 1] + sum(c[i] * s[j - 1 - i]
                                      for i in range(1, j))), j))
    assert all(x.denominator == 1 for x in c), c
    full = [0] * (2 * g + 1)
    for j in range(g + 1):
        full[j] = int(c[j])
        full[2 * g - j] = (1 << (g - j)) * int(c[j])
    return sum(full), counts, full


# ---------- tiny-integral series ----------
def inv_x_coeffs(t, kmax):
    """c_n mod 2^(P+SCALE), 1/X_+(u)=sum c_n u^n, X_+^2=1+4h(u)."""
    mod9 = MOD << 1
    X = [0] * (kmax + 1)
    X[0] = 1
    for n in range(1, kmax + 1):
        rhs = (4 if n <= 2 * t - 1 else 0) - sum(
            X[j] * X[n - j] for j in range(1, n))
        rhs %= mod9
        assert rhs % 2 == 0, (t, n)          # X_n integral, even
        X[n] = (rhs // 2) % MOD
        assert X[n] % 2 == 0
    c = [0] * (kmax + 1)
    c[0] = 1
    for n in range(1, kmax + 1):
        c[n] = (-sum(X[j] * c[n - j] for j in range(1, n + 1))) % MOD
        assert c[n] % 2 == 0, (t, n)         # c_n even for n>=1
    return c


def frac_mod(fr):
    """2-integral Fraction -> int mod MOD (denominator odd)."""
    assert fr.denominator % 2 == 1, fr
    return (fr.numerator % MOD) * pow(fr.denominator % MOD, -1, MOD) % MOD


def power_sums(a, g, kmax):
    """p_k=sum y_j^k mod MOD for k=1..kmax, a monic degree g."""
    am = [frac_mod(x) for x in a]            # a[0..g], a[g]=1
    p = [0] * (kmax + 1)
    for k in range(1, kmax + 1):
        if k <= g:
            val = -sum(am[g - j] * p[k - j] for j in range(1, k)) \
                - k * am[g - k]
        else:
            val = -sum(am[g - j] * p[k - j] for j in range(1, g + 1))
        p[k] = val % MOD
    return p


def disk_certificate(a, b, g):
    """Returns delta>0 if E=sum Q_j lies in P+ disk, else None."""
    if deg(a) != g or a[-1] != 1 or deg(b) >= g:
        return None
    if any(v2_frac(a[i]) < 1 for i in range(g)):
        return None
    if any(v2_frac(b[i]) < 1 for i in range(1, len(b))):
        return None
    b0 = b[0] if b else Fr(0)
    if v2_frac(b0 - 1) < 2:
        return None
    delta = min(Fr(v2_frac(a[g - j]), j) for j in range(1, g + 1))
    assert delta > 0
    return delta


def tiny_integral_sums(t, a, g, delta):
    """S_i=sum_j F_i(y_j), i<g, as scaled ints mod MOD (value S_i*2^SCALE).

    Tail: term k=n+i+1 has v2 >= k*delta - v2(k) (+1 if n>=1);
    choose kmax so this is >= P for all k>kmax (k*delta-log2(k) is
    increasing once k>1/(delta ln2), checked numerically to kmax+4096
    and by the derivative bound beyond)."""
    kmax = 16
    while True:
        ok = all(Fr(k) * delta - (k.bit_length() - 1) >= P
                 for k in range(kmax + 1, kmax + 4097))
        if ok and kmax * float(delta) > 2:
            break
        kmax += 16
    c = inv_x_coeffs(t, kmax)
    p = power_sums(a, g, kmax)
    S = []
    for i in range(g):
        tot = 0
        for n in range(0, kmax - i):
            k = n + i + 1
            vk = v2_int(k)
            assert vk <= SCALE
            term = c[n] * p[k] % MOD
            term = term * pow(k >> vk, -1, MOD) % MOD
            tot = (tot + term * (1 << (SCALE - vk))) % MOD
        S.append(tot)
    return S, kmax


# ---------- export audit ----------
def load_export(fn):
    txt = open(os.path.join(ROOT, "drafts", fn)).read()
    return json.loads(txt[txt.index("{"):])


def audit_exports():
    print("== landed rank-bound audit (labels retained) ==")
    rows = {}
    for name, fn in (("t3", "t3_selmer_fast_v3.json"),
                     ("t4", "t4_selmer_fast_v3.json"),
                     ("t5", "t5_selmer_fast_v3.json"),
                     ("t6", "t6_selmer_fast_v3.json"),
                     ("C7", "c7_selmer_export.json"),
                     ("t8", "t8_selmer_fast_v3.json")):
        d = load_export(fn)
        prov = d.get("provenance", {})
        ker = d.get("kerDim", d.get("rank"))
        cert = prov.get("certifyResult", "bnfcertify=1 in flags"
                        if "bnfcertify=1" in prov.get("flags", "") else None)
        rows[name] = ker
        print(f"  {name}: t={d['t']} kerDim/rankBound={ker} certify={cert}"
              f" normalisation={d.get('normalisation', '')[:60]}...")
    assert rows["t3"] == rows["t4"] == rows["C7"] == 1
    assert rows["t5"] == 2 and rows["t6"] == 3 and rows["t8"] == 3
    print("  rank<=1 slices: t3,t4,C7 (annihilator determined by D0);"
          " t5/t6/t8 kerDim>1: D0 alone insufficient, none claimed")
    return rows


def analyse_slice(t):
    g = t - 1
    f = curve_f(t)
    D0 = ([Fr(0), Fr(1)], [Fr(1)])           # P+ - infty
    N, counts, Lpoly = jac_order_f2(t)
    print(f"== t={t} g={g} #C(F_2^k)={counts} L coeffs={Lpoly} "
          f"#J(F_2)={N} (odd: {N % 2 == 1}) ==")
    assert N % 2 == 1
    reps = {}
    for M in (g - N, g + N):
        a, b = cantor_mul(M, D0, f, g)
        delta = disk_certificate(a, b, g)
        print(f"  M={M}: deg a={deg(a)} v2(a)={[v2_frac(x) for x in a]}"
              f" v2(b)={[v2_frac(x) for x in b]}"
              f" v2(b0-1)={min(v2_frac(b[0] - 1), 99)} delta={delta}")
        assert delta is not None, f"disk certificate FAILS t={t} M={M}"
        S, kmax = tiny_integral_sums(t, a, g, delta)
        reps[M] = (a, b, S)
        print(f"    kmax={kmax} S_scaled mod 2^{P + SCALE}: "
              f"{[hex(s) for s in S]}")
    # cross-check: S_{g+N}/N == -S_{g-N}/N  <=>  S_+ + S_- == 0 mod MOD
    Sp, Sm = reps[g + N][2], reps[g - N][2]
    agree = all((Sp[i] + Sm[i]) % MOD == 0 for i in range(g))
    print(f"  two-representative agreement S_+ + S_- = 0 mod 2^{P + SCALE}:"
          f" {agree}")
    assert agree
    # mutation control: perturb a_{g-1} of the M=g-N representative by +2
    a, b, _ = reps[g - N]
    delta = disk_certificate(a, b, g)
    a_mut = a[:]
    a_mut[g - 1] += 2
    S_mut, _ = tiny_integral_sums(t, a_mut, g, delta)
    mut_detected = any((Sp[i] + S_mut[i]) % MOD != 0 for i in range(g))
    print(f"  mutation control (a_{{g-1}} += 2): disagreement detected:"
          f" {mut_detected}")
    assert mut_detected
    # L(D0) = -S_-/N; valuations from scaled S_- (N odd: v unchanged)
    vS = [min(v2_int(s), P + SCALE) for s in Sm]
    v = [x - SCALE for x in vS]              # v_i = v2(L_i), capped
    print(f"  v2(L_i(D0)) = {v}  (cap {P})")
    assert min(v) < P, "L(D0)=0 mod 2^P: no information"
    # projection criterion and image
    m_rest = min(v[2:]) if g > 2 else 10 ** 9
    crit10 = v[0] >= min(1 + v[1], m_rest)
    crit01 = v[1] >= min(1 + v[0], m_rest)
    crit11 = (v[0] >= m_rest or v[1] >= m_rest or v[0] == v[1])
    image = [(0, 0)] + ([(1, 0)] if crit10 else []) + \
        ([(0, 1)] if crit01 else []) + ([(1, 1)] if crit11 else [])
    print(f"  projection image in F_2^2: {image}  contains (1,0): {crit10}")
    # explicit annihilator when (1,0) is hit, from primitive scaled L
    ann = None
    if crit10:
        e = min(vS)                          # primitive scaling exponent
        U = [(s >> e) % (1 << (P + SCALE - e)) for s in Sm]
        prec = P + SCALE - e                 # U known mod 2^prec
        vu = [x - e for x in vS]
        # choose j attaining min(1+v1, v2..) <= v0
        cand = [(1 + vu[1], 1)] + [(vu[j], j) for j in range(2, g)]
        mj, j = min(cand)
        assert mj <= vu[0]
        if j == 1:
            # a1 = -U0/U1, even since v0>=1+v1; a=(1,a1,0..)
            q = P + SCALE - vS[0]
            a1 = (-(U[0] >> vu[0]) *
                  pow((U[1] >> vu[1]) % (1 << q), -1, 1 << q)
                  << (vu[0] - vu[1])) % (1 << q)
            avec = [1, a1] + [0] * (g - 2)
            assert a1 % 2 == 0
        else:
            q = P + SCALE - vS[0]
            aj = (-(U[0] >> vu[0]) *
                  pow((U[j] >> vu[j]) % (1 << q), -1, 1 << q)
                  << (vu[0] - vu[j])) % (1 << q)
            avec = [0] * g
            avec[0] = 1
            avec[j] = aj
        # verify sum a_i U_i = 0 to the precision the data supports
        tot = sum(avec[i] * U[i] for i in range(g)) % (1 << prec)
        ver = min(v2_int(tot), prec)
        ann = (avec, q, ver)
        print(f"  explicit annihilator a mod 2^{q}: {avec}")
        print(f"    a0 odd, a1 even; sum a_i L_i = 0 mod 2^{ver}"
              f" (primitive scaling, data precision 2^{prec})")
        assert ver >= q
    return {"t": t, "g": g, "N": N, "v": v, "crit10": crit10,
            "image": image, "ann": ann}


def main():
    audit_exports()
    # Cantor control: double-and-add vs repeated addition at t=3
    f3, g3 = curve_f(3), 2
    D0 = ([Fr(0), Fr(1)], [Fr(1)])
    R = ([Fr(1)], [Fr(0)])
    for n in range(1, 13):
        R = cantor_add(R, D0, f3, g3)
        assert R == cantor_mul(n, D0, f3, g3), n
    print("Cantor control: repeated addition == double-and-add, n=1..12 (t=3)")
    results = [analyse_slice(t) for t in (3, 4, 7)]
    passed = [r["t"] for r in results if r["crit10"]]
    killed = [r["t"] for r in results if not r["crit10"]]
    print(f"verdict: (1,0) in projection for t={passed}; "
          f"per-slice kill (criterion fails) for t={killed}")
    print("RESULT crack6_p2_annihilator "
          f"rank1_slices=3,4,7 jac_orders_f2="
          f"{','.join(str(r['N']) for r in results)} "
          f"disk_certificates=6/6 two_rep_agreement=1 mutation_detected=1 "
          f"v2_L=" + ";".join(
              f"t{r['t']}:{','.join(map(str, r['v']))}" for r in results) +
          f" proj_contains_10_t={','.join(map(str, passed)) or 'none'} "
          f"explicit_annihilator_t={','.join(map(str, passed)) or 'none'} "
          f"global_kill={int(not passed)} delta_paid=0 closes=0")
    print("EXIT:0")


if __name__ == "__main__":
    main()
