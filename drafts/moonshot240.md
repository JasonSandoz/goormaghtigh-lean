# Moonshot240 — quadratic-v norm/trace divisors at C19

Verdict: **KILLED** for the searched space, with a structural reason
(exact test script embedded below, run from `/tmp`, EXIT:0; 82.0s
uncached GP factorisation, 37.4s with the script's `/tmp` GP cache).
Not progress: H2 OPEN, C19 span 5/6 (gap `c5+c6=1`, isoUsed=1,
kerDimUpper=7, GRH=1), `delta_paid=0, closes=0`. No commit/push, no
local Lean; only this file written in the repo.

## Distinctness

Moonshot239 (LIVE at t12, KILLED at C19) searched rational
`v in Z[y]`, factoring `v^2-f_t` over Z. Grep of `drafts/*.md`,
`drafts/theories{,2}/` for norm/trace/Galois-orbit divisors found no
quadratic-field v-first lane (only unrelated "norm-image Gram" /
existential-divisor asides). This lane is the base-change version:
`v` over a quadratic field, conjugate-pair factors traced to Q.

## The idea, and why it could have worked

`C19: X^2 = f(y) = 1+4y+...+4y^37`, genus 18, known span
`W = ker(phi)`, `phi(c)=c5+c6`, dim 5/6 in the computed
GRH-conditional kernel. Take squarefree `d`, `K=Q(sqrt d)`,
`v = a + sqrt(d) b`, `a,b in Z[y]`. Write

```
v^2 - f = A + sqrt(d) B,  A = a^2 + d b^2 - f,  B = 2ab,
P = Norm_{K/Q}(v^2-f) = A^2 - d B^2  in Z[y],  deg 74, lead 16.
```

An irreducible Z-factor `U` of `P` is of exactly two types:

1. **Rational type:** `U | A` and `U | B`, i.e. `U | v^2-f` already
   in `K[y]` with `U` rational. Then `U` divides both `v^2-f` and
   its conjugate with equal multiplicity, so its exponent in `P`
   is even (asserted in-script, never violated), and its trace
   contribution to `phi` is `2e*phi(U) = 0`.
2. **Norm type:** `U = Norm(u)`, `u | v^2-f` in `K[y]`, `u`
   non-rational, `u'` its conjugate dividing `v'^2-f`. Then
   `D_u + D_{u'}` is a rational divisor class with Mumford form
   `[U_monic, V]`, `V = a + b*s`, `s = A/B mod U`, `s^2 = d mod U`,
   `V^2 = f mod U` (construction exact-checked in-script on any
   hit; none occurred). Its `phi` is scored from
   `beta(U_monic)` via moonshot239's annihilator functional +
   FastLocal, with the primitive-factor correction
   `phi(U_monic) = phi(beta(U_prim)) + k*phi(2)`, `lead(U_prim)=2^k`
   (`phi(2)=1` measured), validated against full
   `Slice.coords_of_beta` kernel coords on a 15-U sample.

`phi(U)=1` for a norm-type `U` would give the missing C19
generator. Nothing forces `phi(U)=0` for an individual norm factor
in general: `delta(D_u+D_{u'}) = Norm_{K/Q}(delta_K(D_u))` is not
a square in the descent field merely by being a norm.

## Search space (stated whole) and result

```
d in {-3,-1,2,3,5,6};  a = 1+2w, w ternary, deg w <= 3  (81);
b ternary, deg b <= 2, b != 0, sign-canonical b ~ -b    (13);
cases = 6*81*13 = 6318.  P factored over Z by PARI GP in
1000-case chunks, RESULT asserted, GP exit code not trusted.
```

```
RESULT moonshot240 cases=6318 ds=[-3, -1, 2, 3, 5, 6] adeg=3 bdeg=2 norm_fac=6318 rational_fac=1944 distinct_U=6318 phi1_distinct=0 hit_instances=0 verified_hits=0 rel_bad=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1
EXIT:0
```

Factorisation pattern in **every** case: `P = y^{2e} * U` with
`e in {0,1,2}` (`y^2`: 1782 cases, `y^4`: 162, no `y`: 4374) and
a **single** norm-type factor `U` of degree 72/70/74 respectively
(`norm_deg_hist=[((70,1),162),((72,1),1782),((74,1),4374)]`).
I.e. `v^2-f` over `K` is `y^e` times one irreducible factor:
generic quadratic `v` does not split over `K` at all in this space.

## Structural kill

With exactly one norm-type factor, `phi(U)=0` is forced, not
unlucky: `div(X-v) + div(X-v')` is principal, so the `phi`-sum
over all factor orbits is 0 (`rel_bad=0` in-script); rational-type
factors contribute 0 by even exponent, leaving `phi(U)=0`. A hit
needs `v^2-f` reducible over `K` into at least two non-rational
factor orbits — equivalently a genuine small divisor over `K`,
which is the same difficulty as the original divisor hunt, now
over `K`. Base-changing `v` to a quadratic field buys no
splitting: the rational-v mechanism of moonshot239 (small factors
of `v^2-f` over Z) does not transfer, because over `K` the
polynomial stays irreducible apart from the forced `y^e`
(`a(0)=1, b(0)=0` cases). Salvage: none for C19 span; the
type dichotomy + even-exponent assertion + `phi(2)` correction
are reusable if a future lane ever produces a `K`-divisor by
other means. Absence here proves nothing about `v` with
`deg a > 3`, larger `d`, or `v` engineered to split over `K`
(e.g. `v` congruent to a prescribed `v0 mod u0` for a known
`K`-divisor `[u0,v0]` — but producing `[u0,v0]` is the whole
problem again).

## Test script (exact, as run from /tmp; imports repo drafts machinery)

```python
#!/usr/bin/env python3
"""Moonshot240: quadratic-v norm (trace) divisors at C19.
v=a+sqrt(d)b, a,b in Z[y]; P=Norm_{Q(sqrt d)/Q}(v^2-f19)=A^2-dB^2,
A=a^2+db^2-f, B=2ab.  Irreducible Z-factor U of P not dividing both
A,B is Norm(u), u|v^2-f over Q(sqrt d), u non-rational; D_u+D_{u'}
is a rational divisor class, Mumford [U_monic,V], V=a+b*s,
s=A/B mod U, s^2=d mod U, V^2=f mod U (exact-checked on hits).
Rational-type factors (U|A and U|B) must occur with even exponent
in P and contribute phi=0.  phi=c5+c6 annihilator of known 5/6 span.
Fast phi: FastLocal on primitive factor beta + k*phi(2), lead=2^k,
validated vs Slice.coords_of_beta on sample + every hit.
"""
import itertools, os, subprocess, sys, tempfile, time
from collections import Counter
from fractions import Fraction
REPO = os.path.expanduser('~/workspace/goormaghtigh-lean')
os.chdir(REPO); sys.path.insert(0, REPO + '/drafts')
import moonshot239 as m239, crack33 as c33, orbit_coords as oc
GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
def log(m): print(f'[{time.time()-T0:7.1f}s] {m}', flush=True)
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def mul(a, b):
    r = [0]*(len(a)+len(b)-1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b): r[i+j] += x*y
    return trim(r)
def add(a, b, s=1):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + s*(b[i] if i < len(b) else 0) for i in range(n)])
def scal(a, c): return trim([c*x for x in a])
def divides_monic(u, A):
    a = list(A) + [0]*max(0, len(u)-len(A)); m = len(u)-1
    for k in range(len(a)-1, m-1, -1):
        c = a[k]
        if c:
            for i in range(m+1): a[k-m+i] -= c*u[i]
    return all(x == 0 for x in a[:m])
# rational poly mod monic U (Fraction coeffs)
def mod_poly(p, U):
    a = [Fraction(x) for x in p]; m = len(U)-1
    a += [Fraction(0)]*max(0, m-len(a))
    for k in range(len(a)-1, m-1, -1):
        c = a[k]
        if c:
            for i in range(m+1): a[k-m+i] -= c*U[i]
    return trim(a[:m]) if m else [Fraction(0)]
def mul_mod(p, q, U): return mod_poly(mul(p, q), U)
def inv_mod(p, U):
    # extended Eucldiean over Q[y], U irreducible, p not 0 mod U
    def deg(a): return len(trim(a))-1 if any(trim(a)) else -1
    def divmod_p(a, b):
        a = [Fraction(x) for x in a]; db = deg(b); q = [Fraction(0)]*max(1, deg(a)-db+1)
        while deg(a) >= db and any(a):
            k = deg(a)-db; c = a[deg(a)]/b[db]
            if k >= len(q): q += [Fraction(0)]*(k-len(q)+1)
            q[k] += c
            for i in range(db+1):
                if k+i >= len(a): a += [Fraction(0)]*(k+i-len(a)+1)
                a[k+i] -= c*b[i]
            a = trim(a)
        return trim(q), trim(a)
    old_r, r = [Fraction(x) for x in p], list(U)
    old_s, s = [Fraction(1)], [Fraction(0)]
    while any(r):
        q, rem = divmod_p(old_r, r)
        old_r, r = r, rem
        old_s, s = s, add(old_s, mul(q, s), -1)
    assert deg(old_r) == 0, ('not invertible', p, U, old_r)
    return mod_poly(scal(old_s, Fraction(1, 1)/old_r[0]), U)
def gcd_deg(p, q):
    # deg gcd over Q via sympy-free Euclid
    def deg(a): return len(trim(a))-1 if any(trim(a)) else -1
    a, b = [Fraction(x) for x in p], [Fraction(x) for x in q]
    while any(b):
        r = mod_poly(a, [x/b[-1] for x in b]) if deg(b) >= 1 else [Fraction(0)]
        a, b = b, r
    return deg(a)

def main():
    ds = [int(x) for x in sys.argv[1].split(',')] if len(sys.argv) > 1 else [-3,-1,2,3,5,6]
    adeg = int(sys.argv[2]) if len(sys.argv) > 2 else 3
    bdeg = int(sys.argv[3]) if len(sys.argv) > 3 else 2
    t = 19; f = [1] + [4]*(2*t-1)
    cases = []
    for d in ds:
        for w in itertools.product((-1,0,1), repeat=adeg+1):
            a = trim([1] + [2*c for c in w])
            for bb in itertools.product((-1,0,1), repeat=bdeg+1):
                if all(c == 0 for c in bb): continue
                if next(c for c in bb if c) < 0: continue  # b~-b
                b = trim(list(bb))
                A = add(add(mul(a,a), scal(mul(b,b), d)), f, -1)
                B = scal(mul(a,b), 2)
                P = add(mul(A,A), scal(mul(B,B), d), -1)
                assert len(P)-1 == 74 and P[-1] == 16
                cases.append((d,a,b,A,B,P))
    log(f'cases={len(cases)} ds={ds} adeg<={adeg} bdeg<={bdeg}')
    import pickle, hashlib
    cache = f'/tmp/m240/gp_{hashlib.md5(repr((ds,adeg,bdeg)).encode()).hexdigest()}.pkl'
    groups = pickle.load(open(cache,'rb')) if os.path.exists(cache) else {}
    for s in range(0, len(cases), 1000) if not groups else []:
        chunk = cases[s:s+1000]
        vecs = ',\n'.join('['+','.join(str(c) for c in P)+']' for *_, P in chunk)
        script = (f'default(parisize,"200M");\nmain()={{\nV=[{vecs}];\n'
                  f'for(idx=1,#V, vc=V[idx]; p=sum(i=1,#vc,vc[i]*y^(i-1)); '
                  f'fac=factor(p); print("GRP|",{s}+idx-1); '
                  f'for(i=1,matsize(fac)[1], print("FAC|",{s}+idx-1,"|",fac[i,2],"|",Vecrev(fac[i,1]))););\n'
                  f'print("RESULTGP moonshot240 done");\n}}\nmain();\nquit;\n')
        with tempfile.NamedTemporaryFile('w', suffix='.gp', delete=False) as fh:
            fh.write(script); path = fh.name
        try:
            proc = subprocess.run([GP,'-q',path], capture_output=True, text=True,
                                  stdin=subprocess.DEVNULL, timeout=280)
        finally: os.unlink(path)
        assert 'RESULTGP moonshot240 done' in proc.stdout, proc.stdout[-1000:]+proc.stderr[-1000:]
        for line in proc.stdout.splitlines():
            p = line.split('|')
            if p[0] == 'GRP': groups[int(p[1])] = []
            elif p[0] == 'FAC':
                groups[int(p[1])].append(([int(x) for x in p[3].strip().strip('[]').split(',') if x.strip()], int(p[2])))
        log(f'gp chunk {s} done groups={len(groups)}')
    if not os.path.exists(cache): pickle.dump(groups, open(cache,'wb'))
    assert len(groups) == len(cases)
    sl, bl, bk = c33.build_base(19)
    phis = m239.annihilator(bk, sl.ker_dim)
    assert phis == [[0,0,0,0,1,1]]
    func = m239.functional_of_phi(sl, phis[0]); fast = m239.FastLocal(sl)
    for v in range(80, 700):  # beta deg<=74 needs larger pi powers than 239
        fast.pi_pow[v] = fast.mul(fast.pi_pow[v-1], fast.pi_pow[1])
        fast.pi_pow[-v] = fast.mul(fast.pi_pow[-(v-1)], fast.pi_pow[-1])
    # phi(2): local coords of beta=[2]
    loc2, _ = sl.coords_of_beta([Fraction(2)])
    phi2 = sum(x*y for x,y in zip(func, loc2)) % 2
    def phi_of_prim(u):
        m = len(u)-1; lead = u[-1]
        assert lead > 0 and (lead & (lead-1)) == 0, ('lead not 2^k', u)
        k = lead.bit_length()-1
        beta = [((-1)**m)*c for c in reversed(u)]
        if m % 2 == 1: beta = [0] + beta
        loc = fast.coords(beta)
        return (sum(x*y for x,y in zip(func, loc)) + k*phi2) % 2
    cnt = Counter(); distinct = {}; rel_bad = 0; hit_inst = []; deg_hist = Counter()
    for idx, (d,a,b,A,B,P) in enumerate(cases):
        facs = groups[idx]
        assert sum((len(u)-1)*e for u,e in facs if len(u) > 1) == 74
        phi_sum = 0
        for u, e in facs:
            if len(u) == 1: continue
            um = [Fraction(c, u[-1]) for c in u]
            # rational-type test: U_monic | A and | B over Q (monic division, Fraction)
            def div_frac(U, Aq):
                r = mod_poly([Fraction(x) for x in Aq], U)
                return all(x == 0 for x in r)
            if div_frac(um, A) and div_frac(um, B):
                cnt['rational_fac'] += 1
                assert e % 2 == 0, ('rational factor odd exponent', idx, u, e)
                continue
            cnt['norm_fac'] += 1; deg_hist[(len(u)-1, e)] += 1
            key = tuple(um)
            if key not in distinct:
                distinct[key] = (phi_of_prim(u), d, a, b, u)
            pv = distinct[key][0]
            if e % 2:
                phi_sum ^= pv
                if pv: hit_inst.append((key, d, a, b, e))
        if phi_sum: rel_bad += 1
    log(f'norm_deg_hist={sorted(deg_hist.items())}')
    log(f'cnt={dict(cnt)} distinct_U={len(distinct)} phi1={sum(v[0] for v in distinct.values())} rel_bad={rel_bad} hit_instances={len(hit_inst)} phi2={phi2}')
    # validate fast phi vs Slice on sample of distinct U
    sample = sorted(distinct, key=lambda k: (len(k), [str(x) for x in k]))[:15]
    for key in sample:
        loc, ker = sl.coords_of_beta(sl.beta_of_u(list(key)))
        assert ker is not None, ('sample outside kernel', key)
        assert (ker[4]+ker[5]) % 2 == distinct[key][0], (key, ker, distinct[key])
    log('self_test fast_phi_eq_slice_sample=1 rational_even_exp=1')
    # exact-verify smallest hits: V=a+b*A/B mod U, V^2=f mod U, kernel coords, span
    hits = sorted({h[0]: h for h in hit_inst}.values(), key=lambda h: (len(h[0]), [str(x) for x in h[0]]))
    verified = []
    for key, d, a, b, e in hits[:10]:
        U = list(key); case = next(c for c in cases if c[0]==d and c[1]==a and c[2]==b)
        _,_,_,A,B,_ = case
        s = mul_mod(mod_poly(A, U), inv_mod(mod_poly(B, U), U), U)
        assert mul_mod(s, s, U) == [Fraction(d)], ('s^2!=d', U, s)
        V = mod_poly(add([Fraction(x) for x in a], mul([Fraction(x) for x in b], s)), U)
        assert mod_poly(add(mul(V,V), [Fraction(x) for x in f], -1), U) == [Fraction(0)], ('V^2!=f mod U', U, V)
        assert gcd_deg(U, [U[i]*i for i in range(1, len(U))]) == 0, ('U not separable', U)
        loc, ker = sl.coords_of_beta(sl.beta_of_u(U))
        assert ker is not None and (ker[4]+ker[5]) % 2 == 1
        new_span = oc.f2_rank(bk + [ker])
        verified.append((U, V, ker, new_span, d, a, b))
        print(f'HIT d={d} a={a} b={b} U={[str(x) for x in U]} V={[str(x) for x in V]} kernel_coords={ker} new_span={new_span}/6', flush=True)
    verdict = 'LIVE' if verified else 'KILLED'
    print(f'RESULT moonshot240 cases={len(cases)} ds={ds} adeg={adeg} bdeg={bdeg} '
          f'norm_fac={cnt["norm_fac"]} rational_fac={cnt["rational_fac"]} distinct_U={len(distinct)} '
          f'phi1_distinct={sum(v[0] for v in distinct.values())} hit_instances={len(hit_inst)} '
          f'verified_hits={len(verified)} rel_bad={rel_bad} span=5/6->{6 if verified else 5}/6 '
          f'verdict={verdict} isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time()-T0:.1f}s')
    return 0
if __name__ == '__main__':
    sys.exit(main())
```

Friction footer: (1) GP factorisation of deg-74 norm polynomials
is the cost (~7ms/case chunked; one 6318-case run 82s) — the
script caches GP factorisations in `/tmp` keyed by search-space
parameters so scoring bugs do not re-pay it; rule: cache
factorisation before debugging scoring. (2) Primitive Z-factors
of `P` are non-monic (lead `2^k | 16`), so moonshot239's
`beta_of_u_int` asserts; fix is the `k*phi(2)` correction above,
validated vs Slice. (3) FastLocal `pi_pow` only reached ±79 in
moonshot239; deg-74 `beta` needs valuation range to ~222, so the
script extends `pi_pow` to ±699 before scoring. (4) Full
`Slice.coords_of_beta` scoring of ~6k distinct `U` is far too
slow (~80ms each); FastLocal + sample/hit validation is required,
as in 239.
