#!/usr/bin/env python3
"""Moonshot239: non-Mumford v-first / covering-pullback divisor hunt
at C19 (span 5/6, missing c5+c6=1) and t12 (span 5/7, gap 2).

Context (repo state 2026-12-22): C_t: X^2 = f_t(y),
f_t = 1 + 4y + ... + 4y^(2t-1), genus g = t-1.  C19 computed
(GRH-conditional, isoUsed=1, kerDimUpper=7) 2-Selmer kernel
kerDim=6, known span (D0+orbit+D14+crack20) = 5 = ker(c5+c6)
(indices 4,5); t12 kerDim=7, known orbit+D0 span 5, gap 2.
Extensive Mumford-u boxes are killed (sparse/coeff<=3 u up to
deg17 w7 |3| cells, etc.).  This lane does NOT search a u box.

Angle / search space (exact, stated whole): fix v, factor
v^2 - f_t over Z (PARI factor, batch).  Every distinct irreducible
factor u (any exponent) satisfies u | v^2 - f_t, hence gives a
rational divisor class D_u with Mumford pair [u, v mod u] after
reduction; u itself is unrestricted (degree/coefficients are
whatever the factorisation produces -- resultant/norm-equation
side, not a Mumford box).  v ranges over the union of

  A: v = 1 + 2w, w in {-1,0,1}[y], deg w <= 8      (3^9 = 19683)
  B: v = 3 + 2w, w in {-1,0,1}[y], deg w <= 7      (3^8 = 6561)
  P: covering pullback v = 1 + 2w(phi(y)), w ternary,
     phi in {y^2+y, y^2-y, y^2-1} deg w <= 4 (243 each),
     phi = y^3, deg w <= 3 (81); deduped against A/B/each other.

v ~ -v is already quotiented: A is all |v(0)|=1, v == 1 mod 2
with (v-1)/2 ternary deg<=8 up to sign (w -> -w), B likewise
|v(0)|=3.  Known v shapes motivate the parity: orbit v = 1,
2y+1, 2y^k+1; D14 v = 1+2y^2+2y^4 (in A, positive control);
crack20/C25 v have odd constant and even higher coefficients.
Disjointness from banked v-first spaces: mumford_gap searched
sparse c*y^k+d (c=+-1,+-2), quadratics coeffs[-1,1], linears
[-3,3]; crack18 dense v deg<=4 coeffs[-3,3], half-integer
deg<=3, sparse trinomials k<=8; swarm112 R4 repunit partial
sums 2*R_k+c and interval sums; t12 lanes sparse c*y^k+d rings
plus cubic[-2,2]/quartic-ternary.  Dense ternary w of degree
5..8 (arm A) / 5..7 (arm B) and the pullback arm are outside
all of those (overlap is only the low-degree/sparse subset,
which serves as calibration).  No u-box is re-searched: a hit
u may have degree up to 2t-2 and arbitrary coefficients.

Scoring: delta(D_u) = (-1)^m u(theta), theta=1/z, via
mumford_gap.Slice / orbit_coords local square-class log at P2
+ exported pairing/sigma matrices.  Only the annihilator
functionals of the known span are needed per factor (C19:
phi=c5+c6; t12: 2-dim annihilator of orbit+D0 span); each phi
is realised as an exact F2-linear functional a.local_coords
(derived from Aamb/P/sigma, asserted against full kernel
coordinates on the base, known hits, a sample of scored
factors, and every raising candidate).  Factors of degree
<= g are scored directly (fast scaled-integer local log,
validated against Slice.coords_of_beta on a sample); the at
most one factor of degree > g (exponent 1, since 2(g+1) > 2t-1)
gets phi from div(X-v)=0: sum_i exp_i phi(D_{u_i}) = 0, with
direct-score validation on a sample of such big factors.
GP-trivial v (no factor of degree <= 2t-2 except u=y) cannot
raise: irreducible v^2-f is div(X-v)=0, and y^e * (irreducible
deg 2t-1-e) forces phi of the big factor to 0 by the same
relation (phi(D0)=0).  Every distinct scored u is exact-verified
u | v^2 - f_t over Z in Python (own division, not GP's word).

Kill criterion (pre-registered): no raising factor at C19
(phi=1) and none at t12 (annihilator vector != 0) kills THIS
v space as producer of a missing generator; absence proves
nothing about larger/dense v, half-integer v, or deg w > 8.
A raising hit is exact-verified (u, v mod u, kernel coords,
span recompute) and still owes iso discharge (C19 isoUsed=1),
saturation, Coleman fusion, delta_class.  delta_paid=0,
closes=0, GRH labels whole either way.  No git, no Lean.
GP is function-wrapped, stdin=DEVNULL, RESULT asserted;
GP exit code never trusted.

Result 2026-12-22 (EXIT:0, 59.2s, log drafts/moonshot239.log):
LIVE at t12, KILLED at C19 for this v space.  Union 26,996 v
(A 19,683 + B 6,561 + P_new 752) factored at both slices.
C19: nontrivial 20,480, distinct u 20,484, raising 0,
span 5/6 -> 5/6.  t12: nontrivial 21,181, distinct u 21,188,
raising 40 (phi types (1,0) and (1,1) both present),
span 5/7 -> 7/7 in the computed GRH-conditional kernel.
Smallest exact-verified hits (own division + full kernel
coords + span recompute, independently re-verified with sympy
remainder): u=Phi_14=[1,-1,1,-1,1,-1,1], v=[-1,0,-2,0,-2],
coords [1,0,0,0,1,1,1]; u=[1,2,2,1,1], v=[-5,-4,6,14],
coords [0,1,0,0,1,0,0]; together with orbit+D0 base rank
5 -> 7.  All 40 hits printed u+v+coords in the log.  Ceilings
whole: t12 span-full is inside the computed kernel only;
saturation, enlarged-Gamma cond2 row, Coleman fusion and
delta_class still owed; C19 unchanged (isoUsed=1,
kerDimUpper=7).  delta_paid=0, closes=0, GRH=1.  H2 open.

RESULT moonshot239 v_space_union=26996 A=19683 B=6561
P_new=752 t19_tested=26996 t19_nontrivial=20480
t19_distinct_u=20484 t19_raising=0 t19_span=5/6->5/6
t12_tested=26996 t12_nontrivial=21181 t12_distinct_u=21188
t12_raising=40 t12_span=5/7->7/7 verdict=LIVE isoUsed=1
kerDimUpper19=7 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: first GP run overflowed PARI stack on the
single embedded V literal (26,996 vectors); chunked embedding
(2,000/chunk) + parisize 200M fixed it, counts aggregated per
chunk and asserted against len(vs).  Full Slice coords cost
~80ms/u, unusable for ~20k distinct factors; annihilator
functional a.local_coords + fast scaled-integer local log
(validated vs Slice on sample, full coords on every raising
hit) brought scoring to ~3s/slice.  Rule: v-first lanes must
price distinct-factor scoring, not just factorisation, and
state the GP-trivial exclusion proof before skipping groups.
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
from mumford_gap import Slice                # noqa: E402

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
TARGETS = [19, 12]
T0 = time.time()


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


# ---------- v space ----------
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def poly_mul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    return trim(r)


def poly_add(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) +
                 (b[i] if i < len(b) else 0) for i in range(n)])


def compose(w, phi):
    r, pw = [0], [1]
    for c in w:
        if c:
            r = poly_add(r, [c * x for x in pw])
        pw = poly_mul(pw, phi)
    return r


def v_space():
    arm_a, arm_b, arm_p = set(), set(), set()
    for w in itertools.product((-1, 0, 1), repeat=9):
        arm_a.add(tuple(trim([1] + [2 * c for c in w])))
    for w in itertools.product((-1, 0, 1), repeat=8):
        arm_b.add(tuple(trim([3] + [2 * c for c in w])))
    phis = [([0, 1, 1], 4), ([0, -1, 1], 4), ([-1, 0, 1], 4),
            ([0, 0, 0, 1], 3)]
    for phi, dw in phis:
        for w in itertools.product((-1, 0, 1), repeat=dw + 1):
            v = compose(list(w), phi)
            arm_p.add(tuple(trim([1] + [2 * c for c in v])))
    assert len(arm_a) == 3 ** 9 and len(arm_b) == 3 ** 8, \
        (len(arm_a), len(arm_b))
    union = sorted(arm_a | arm_b | arm_p)
    counts = dict(A=len(arm_a), B=len(arm_b), P_raw=len(arm_p),
                  P_new=len(arm_p - arm_a - arm_b), union=len(union))
    return union, counts


# ---------- exact integer poly division / verification ----------
def divides(u, v, t):
    """u monic integer, v integer: u | v^2 - f_t over Z?"""
    f = [1] + [4] * (2 * t - 1)
    diff = [0] * max(2 * len(v) - 1, len(f))
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            diff[i + j] += a * b
    for i, c in enumerate(f):
        diff[i] -= c
    m = len(u) - 1
    a = diff[:]
    for k in range(len(a) - 1, m - 1, -1):
        c = a[k]
        if c:
            for i in range(m + 1):
                a[k - m + i] -= c * u[i]
    return all(x == 0 for x in a[:m])


def v_mod_u(v, u):
    m = len(u) - 1
    a = list(v) + [0] * max(0, m - len(v))
    for k in range(len(a) - 1, m - 1, -1):
        c = a[k]
        if c:
            for i in range(m + 1):
                a[k - m + i] -= c * u[i]
    return trim(a[:m]) if m else [0]


# ---------- F2 linear algebra ----------
def f2_solve_general(mat, rhs):
    """Particular solution of mat x = rhs over F2, or None."""
    rows = [list(r) + [b] for r, b in zip(mat, rhs)]
    ncols = len(mat[0]) if mat else 0
    piv, r = [], 0
    for c in range(ncols):
        p = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if p is None:
            continue
        rows[r], rows[p] = rows[p], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [x ^ y for x, y in zip(rows[i], rows[r])]
        piv.append(c)
        r += 1
    for row in rows:
        if not any(row[:ncols]) and row[ncols]:
            return None
    x = [0] * ncols
    for i, c in enumerate(piv):
        x[c] = rows[i][ncols]
    return x


def annihilator(base_kernel, ker):
    """Basis of {phi in F2^ker : phi(base)=0 for all base}."""
    # unknowns phi; equations sum_j phi_j c_j = 0 per base vector
    mat = [list(c) for c in base_kernel]
    rows = [list(r) for r in mat]
    piv, r = [], 0
    for c in range(ker):
        p = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if p is None:
            continue
        rows[r], rows[p] = rows[p], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [x ^ y for x, y in zip(rows[i], rows[r])]
        piv.append(c)
        r += 1
    free = [c for c in range(ker) if c not in piv]
    basis = []
    for fc in free:
        phi = [0] * ker
        phi[fc] = 1
        for i, pc in enumerate(piv):
            phi[pc] = rows[i][fc]
        basis.append(phi)
    for phi in basis:
        for c in base_kernel:
            assert sum(p * x for p, x in zip(phi, c)) % 2 == 0
    return basis


def functional_of_phi(sl, phi):
    """a with a.local_coords(beta) = phi(kernel_coords(beta))
    whenever beta is in the ambient span and its pairing vector
    is in the sigma column space.  Unknowns r (pairing side),
    a (local side): r.sigma = phi, a.Aamb = r.P."""
    ld, amb, ker = sl.local_dim, sl.amb_dim, sl.ker_dim
    mat, rhs = [], []
    for j in range(ker):                       # r . sigma[:,j] = phi[j]
        mat.append([sl.sigma_mat[i][j] for i in range(ld)] + [0] * ld)
        rhs.append(phi[j])
    for x in range(amb):                       # a.Aamb[:,x] + r.P[:,x] = 0
        mat.append([sl.pair_mat[i][x] for i in range(ld)] +
                   [sl.aamb[i][x] for i in range(ld)])
        rhs.append(0)
    sol = f2_solve_general(mat, rhs)
    assert sol is not None, 'functional derivation failed'
    return sol[ld:]


# ---------- fast local coords (scaled integers, validated) ----------
class FastLocal:
    """coords_of_poly for integer beta, via (coeffs, denom 2^k)
    arithmetic in K = Q[z]/(z^n + 4 sum_{i<n} z^i), n = 2t-1,
    cached pi powers.  Mirrors orbit_coords.LocalRing.coords_of_poly;
    validated against Slice.coords_of_beta in main."""

    def __init__(self, sl):
        self.sl, self.t, self.n = sl, sl.ring.t, sl.ring.n
        self.ring = sl.ring
        pi = ([0] * self.t + [1] + [0] * (self.n - self.t - 1), 1)
        # pi^{-1} from orbit_coords exact Fraction form
        inv_fr = oc.pi_inv_poly(self.t)
        k = max(c.denominator.bit_length() - 1 for c in inv_fr)
        assert all(c.denominator == (1 << (c.denominator.bit_length() - 1))
                   for c in inv_fr)
        pi_inv = ([int(c * (1 << k)) for c in inv_fr], k)
        self.pi_pow = {0: ([1] + [0] * (self.n - 1), 0)}
        for v in range(1, 80):
            self.pi_pow[v] = self.mul(self.pi_pow[v - 1], pi)
            self.pi_pow[-v] = self.mul(self.pi_pow[-(v - 1)], pi_inv)

    def mul(self, A, B):
        a, ka = A
        b, kb = B
        n = self.n
        p = [0] * (2 * n - 1)
        for i, x in enumerate(a):
            if x:
                for j, y in enumerate(b):
                    if y:
                        p[i + j] += x * y
        for kk in range(2 * n - 2, n - 1, -1):
            c = p[kk]
            if c:
                for i in range(n):
                    p[kk - n + i] -= 4 * c
        return p[:n], ka + kb

    def coords(self, beta):
        """beta: integer coeffs low->high in z.  Local coords list."""
        t, n, e = self.t, self.n, self.ring.e
        coeffs = list(beta) + [0] * max(0, n - len(beta))
        for kk in range(len(coeffs) - 1, n - 1, -1):
            c = coeffs[kk]
            if c:
                for i in range(n):
                    coeffs[kk - n + i] -= 4 * c
        coeffs = coeffs[:n]
        assert any(coeffs), 'beta = 0'
        vals = []
        for i, c in enumerate(coeffs):
            if c:
                basis_c = c if i < t else 2 * c
                v2 = (basis_c & -basis_c).bit_length() - 1
                vals.append(e * v2 + self.ring.r[i])
        v = min(vals)
        u, ku = self.mul((coeffs, 0), self.pi_pow[-v])
        u_vec = []
        for i, c in enumerate(u):
            bc = c if i < t else 2 * c
            assert bc == 0 or (bc % (1 << ku) == 0 if ku >= 0
                               else True), (i, bc, ku)
            val = bc >> ku if ku >= 0 else bc << (-ku)
            u_vec.append(val % 8)
        assert self.ring.valuation(u_vec) == 0
        return [v % 2] + self.ring.local_coords_unit(u_vec)


def beta_of_u_int(sl, u):
    beta = sl.beta_of_u([Fraction(c) for c in u])
    assert all(c.denominator == 1 for c in beta)
    return [int(c) for c in beta]


# ---------- GP batch factorisation ----------
def gp_factor(vs):
    # chunked embedding: one huge V literal overflows PARI stack
    chunks = []
    for s in range(0, len(vs), 2000):
        vecs = ',\n'.join('[' + ','.join(str(c) for c in v) + ']'
                           for v in vs[s:s + 2000])
        chunks.append(f"""
  V=[{vecs}];
  for(tt=1,2,
    t=if(tt==1,19,12);
    f=1+4*sum(i=1,2*t-1,y^i);
    tested=0; nontriv=0;
    for(idx=1,#V,
      vc=V[idx];
      v=sum(i=1,#vc,vc[i]*y^(i-1));
      fac=factor(v^2-f);
      tested++;
      nt=0;
      for(i=1,matsize(fac)[1],
        if(poldegree(fac[i,1])<=2*t-2 && fac[i,1]!=y, nt=1));
      if(nt,
        nontriv++;
        print("GRP|",t,"|",{s}+idx-1);
        for(i=1,matsize(fac)[1],
          print("FAC|",t,"|",{s}+idx-1,"|",fac[i,2],"|",
                Vecrev(fac[i,1])));
      );
    );
    print("COUNT|",t,"|",tested,"|",nontriv);
  );
""")
    script = ('default(parisize,"200M");\nmain()={' +
              ''.join(chunks) +
              '\n  print("RESULTGP moonshot239 done");\n}\n'
              'main();\nquit;\n')
    with tempfile.NamedTemporaryFile('w', suffix='.gp',
                                     delete=False) as fh:
        fh.write(script)
        path = fh.name
    try:
        proc = subprocess.run([GP, '-q', path], capture_output=True,
                              text=True, stdin=subprocess.DEVNULL,
                              timeout=280)
    finally:
        os.unlink(path)
    assert 'RESULTGP moonshot239 done' in proc.stdout, \
        proc.stdout[-2000:] + proc.stderr[-1000:]
    groups, counts = {}, {}
    for line in proc.stdout.splitlines():
        parts = line.split('|')
        if parts[0] == 'GRP':
            groups[(int(parts[1]), int(parts[2]))] = []
        elif parts[0] == 'FAC':
            coeffs = [int(x) for x in
                      parts[4].strip().strip('[]').split(',') if x.strip()]
            groups[(int(parts[1]), int(parts[2]))].append(
                (coeffs, int(parts[3])))
        elif parts[0] == 'COUNT':
            tt = int(parts[1])
            a, b = counts.get(tt, (0, 0))
            counts[tt] = (a + int(parts[2]), b + int(parts[3]))
    return groups, counts


def main():
    vs, counts = v_space()
    log(f'v space counts={counts}')
    # positive controls in-space / known
    v14 = (1, 0, 2, 0, 2)
    assert v14 in vs
    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert divides(u14, list(v14), 19)
    assert not divides(u14, [2, 0, 2, 0, 2], 19)   # mutation
    assert divides(c33.CRACK20[0], c33.CRACK20[1], 19)

    sl19, base19_local, base19_kernel = c33.build_base(19)
    sl12 = Slice(12)
    base12_kernel = [sl12.d0_coords] + sl12.orbit_kernel
    base12_local = [sl12.d0_local] + sl12.orbit_local
    assert (sl12.ker_dim, oc.f2_rank(base12_kernel)) == (7, 5)
    slices = {19: (sl19, base19_kernel, base19_local),
              12: (sl12, base12_kernel, base12_local)}
    phis, funcs, fast = {}, {}, {}
    for t, (sl, bk, bl) in slices.items():
        phis[t] = annihilator(bk, sl.ker_dim)
        funcs[t] = [functional_of_phi(sl, phi) for phi in phis[t]]
        fast[t] = FastLocal(sl)
        for a in funcs[t]:
            for loc in bl:
                assert sum(x * y for x, y in zip(a, loc)) % 2 == 0
    assert phis[19] == [[0, 0, 0, 0, 1, 1]], phis[19]
    assert len(phis[12]) == 2
    log(f'annihilators t19={phis[19]} t12={phis[12]}')

    # validate fast local coords + functionals vs full machinery
    import random
    rng = random.Random(239)
    for t, (sl, bk, bl) in slices.items():
        for _ in range(15):
            m = rng.randint(2, t - 1)
            u = [rng.randint(-3, 3) for _ in range(m)] + [1]
            if u[0] == 0:
                u[0] = 1
            beta = beta_of_u_int(sl, u)
            loc_fast = fast[t].coords(beta)
            loc, ker = sl.coords_of_beta([Fraction(c) for c in beta])
            assert loc_fast == loc, (t, u)
            if ker is not None:
                for phi, a in zip(phis[t], funcs[t]):
                    assert sum(x * y for x, y in zip(a, loc)) % 2 == \
                        sum(p * c for p, c in zip(phi, ker)) % 2
    log('self_test fast_local_eq_slice=1 functional_eq_phi=1 '
        'd14_in_space=1 mutation_killed=1')

    groups, gp_counts = gp_factor(vs)
    log(f'gp counts={gp_counts} groups={len(groups)}')
    for t in TARGETS:
        assert gp_counts[t][0] == len(vs)

    summary = {}
    for t in TARGETS:
        sl, bk, bl = slices[t]
        g = t - 1
        known_u = {tuple([0, 1])}
        for d in oc.orbit_families(t):
            known_u.add(tuple(oc.cyclo(d)))
        if t == 19:
            known_u.add(tuple(u14))
            known_u.add(tuple(c33.CRACK20[0]))
        # distinct factor u -> (first v, exp, phi-vector or None=big)
        distinct = {}
        big_groups = []
        rel_checked = 0
        for (tt, idx), facs in sorted(groups.items()):
            if tt != t:
                continue
            v = list(vs[idx])
            assert sum((len(u) - 1) * e for u, e in facs) == 2 * t - 1
            big = [(u, e) for u, e in facs if len(u) - 1 > g]
            assert len(big) <= 1 and all(e == 1 for _, e in big)
            phi_sum = [0] * len(phis[t])
            for u, e in facs:
                if len(u) - 1 > g:
                    continue
                key = tuple(u)
                if key not in distinct:
                    assert divides(u, v, t), (t, u, v)
                    if key in known_u:
                        pv = tuple([0] * len(phis[t]))
                    else:
                        loc = fast[t].coords(beta_of_u_int(sl, u))
                        pv = tuple(sum(x * y for x, y in zip(a, loc)) % 2
                                   for a in funcs[t])
                    distinct[key] = (v, e, pv)
                if e % 2:
                    pv = distinct[key][2]
                    phi_sum = [(s + p) % 2 for s, p in zip(phi_sum, pv)]
            if big:
                u_big, _ = big[0]
                key = tuple(u_big)
                if key not in distinct:
                    assert divides(u_big, v, t), (t, u_big, v)
                    distinct[key] = (v, 1, tuple(phi_sum))  # relation
                else:
                    # same big u from another v: phi must agree
                    assert distinct[key][2] == tuple(phi_sum), \
                        (t, u_big, distinct[key][2], phi_sum)
                big_groups.append((v, u_big, tuple(phi_sum)))
            else:
                assert all(s == 0 for s in phi_sum), (t, v, phi_sum)
                rel_checked += 1
        # direct-score validation: sample of distinct u (incl. big)
        sample = sorted(distinct)[:20] + \
            [tuple(u) for _, u, _ in big_groups[:10]]
        for key in sample:
            v, e, pv = distinct[key]
            loc, ker = sl.coords_of_beta(
                [Fraction(c) for c in beta_of_u_int(sl, list(key))])
            assert ker is not None, (t, key, 'outside kernel')
            expect = tuple(sum(p * c for p, c in zip(phi, ker)) % 2
                           for phi in phis[t])
            assert pv == expect, (t, key, pv, expect)
        raising = [(u, v, pv) for u, (v, e, pv) in distinct.items()
                   if any(pv)]
        # exact-verify every raising hit in full
        hit_records = []
        for u, v, pv in raising:
            assert divides(list(u), v, t)
            loc, ker = sl.coords_of_beta(
                [Fraction(c) for c in beta_of_u_int(sl, list(u))])
            assert ker is not None
            assert tuple(sum(p * c for p, c in zip(phi, ker)) % 2
                         for phi in phis[t]) == pv
            new_span = oc.f2_rank(bl + [loc])
            hit_records.append((u, v_mod_u(v, list(u)), ker, new_span))
            print(f'HIT t={t} u={list(u)} v={v_mod_u(v, list(u))} '
                  f'kernel_coords={ker} phi={pv} '
                  f'new_span={new_span}/{sl.ker_dim}', flush=True)
        span_after = oc.f2_rank(
            bk + [h[2] for h in hit_records]) if hit_records \
            else oc.f2_rank(bk)
        degs = {}
        for u in distinct:
            degs[len(u) - 1] = degs.get(len(u) - 1, 0) + 1
        summary[t] = dict(tested=gp_counts[t][0],
                          nontrivial=gp_counts[t][1],
                          distinct=len(distinct),
                          raising=len(raising),
                          span_before=oc.f2_rank(bk),
                          span_after=span_after, ker=sl.ker_dim,
                          rel_checked=rel_checked)
        log(f't={t} tested={gp_counts[t][0]} '
            f'nontrivial_v={gp_counts[t][1]} '
            f'distinct_u={len(distinct)} factor_deg_hist={degs} '
            f'raising={len(raising)} span={oc.f2_rank(bk)}/'
            f'{sl.ker_dim}->{span_after}/{sl.ker_dim}')

    live = summary[19]['raising'] + summary[12]['raising'] > 0
    print(f'RESULT moonshot239 v_space_union={len(vs)} '
          f'A={counts["A"]} B={counts["B"]} P_new={counts["P_new"]} '
          f't19_tested={summary[19]["tested"]} '
          f't19_nontrivial={summary[19]["nontrivial"]} '
          f't19_distinct_u={summary[19]["distinct"]} '
          f't19_raising={summary[19]["raising"]} '
          f't19_span={summary[19]["span_before"]}/6->'
          f'{summary[19]["span_after"]}/6 '
          f't12_tested={summary[12]["tested"]} '
          f't12_nontrivial={summary[12]["nontrivial"]} '
          f't12_distinct_u={summary[12]["distinct"]} '
          f't12_raising={summary[12]["raising"]} '
          f't12_span={summary[12]["span_before"]}/7->'
          f'{summary[12]["span_after"]}/7 '
          f'verdict={"LIVE" if live else "KILLED"} '
          f'isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
