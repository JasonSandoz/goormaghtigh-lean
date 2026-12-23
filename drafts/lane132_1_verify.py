#!/usr/bin/env python3
"""lane132_1: independent verification, C19 fake-Selmer = {0,D0}.

Claim (lane130a-267 / lane130f-292 / lane131_9): intersecting the
Bruin-Stoll aux-prime local-image conditions Lambda_p(c) in mu_p
over all 64 kernel coords c in F2^6 leaves exactly
{0, d0Coords=[1,0,1,0,0,0]}; drop primes {5,7,11,13,17,19,37,41,109},
greedy cover [17,109,7,19,41], p=7 kills the missing coset
c[4]^c[5]=1 (32/32, moonshot265), p=109 is the last drop (3->2).
This lane also reports what p=7 alone, p=109 alone and {7,109}
alone give (they do NOT by themselves give {0,D0} unless the
numbers say so).

Independent path: PARI/gp (exact pinned binary, never bare gp)
does ALL field arithmetic -- beta_j built exactly over Q as
prod amb_i^{KB[i][j]} mod g, g factored mod p by factormod,
Lambda bits = Legendre of polresultant(fac_i, beta_j mod p)
(= Norm_i(beta_j), fac monic), mu finite vectors = Legendre of
polresultant(fac_i, z*(y*z-1) mod p) directly (no closed-form
norm identity), Weierstrass disk (resultant 0 on the linear
factor, f(y)=0 mod p) bit = Legendre f'(y).  Prior lanes used
sympy factorisation + determinant norms / resultant norms /
closed-form mu identity in python; none of that code is reused.
Python here only parses gp output and does F2 survivor logic.
gp parse-fail-exits-0 trap: DONE sentinel + stderr "***" check
+ exact line counts asserted.

Definitions.  C19: X^2=f(y)=1+4y+...+4y^37, g(z)=z^37+4*sum_{i<37}
z^i (theta=1/z, K=Q[z]/(g)), delta(P)=y-theta=z*(y*z-1) mod
squares.  Export drafts/solve121_c19iso_export.json (isoUsed=0,
kerDim=kerDimUpper=6, GRH=1, certifyMode=0): beta_c representative
from ambientGeneratorCoeffs + kernelCert.kernelBasis.
At odd p not in S with g separable mod p and beta_j a unit above
p (all asserted per prime), delta(P)=beta_c mod squares forces
Lambda_p(c) in mu_p, mu_p = finite-disk vectors (y mod p with
f(y) square or 0; nonsquare f(y) => no Q_p point in that disk)
+ Weierstrass-disk vectors + infinity OVER-APPROX {0, (deg_i
mod 2)} (superset of true infinity image, so kills are sound;
0 and d0 survive genuinely via infinity / y=0 calibration).
Ceiling: coords presuppose GRH kernel identification /
delta_class at C19 (owed, paid at t9 only); {0,D0} restricts
point classes mod 2J(Q), closes=0, delta_paid=0, span 5/6.

Mutations: flip KB[6][4] (breaks p=7 kill 32->24; 9-prime
intersection still {0,d0}, other primes compensate); sign-flip
amb[6] const coeff (breaks calibration everywhere, p=7 kill
32->24, beta_0 non-unit above 19); drop p=109 / p=7 from covers;
known coset c[4]^c[5]=0 at p=7; functional c[3]^c[4]=1 at p=7;
prime 7->5 for missing coset.

RESULT template at end; EXIT:0 iff every assertion passes.
No git/Lean/commit; writes no files.
"""
import json
import os
import subprocess
import sys
import time
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
assert os.access(GP, os.X_OK), GP
N = 37
DROP = [5, 7, 11, 13, 17, 19, 37, 41, 109]
GREEDY = [17, 109, 7, 19, 41]
CLAIM_LAM7 = [[0, 0, 0, 0], [0, 1, 1, 0], [0, 1, 1, 0],
              [0, 1, 1, 0], [0, 0, 1, 1], [0, 0, 1, 1]]


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def gp_program(amb, kb, primes, label):
    """amb: 52x37 Fractions low->high; kb: 52x6 bits."""
    lines = ['g = z^37 + 4*sum(i=0,36,z^i);',
             'f = 1 + 4*sum(i=1,37,z^i);',
             'fp = deriv(f);']
    for i, row in enumerate(amb):
        terms = [f'({c.numerator}/{c.denominator})*z^{k}'
                 for k, c in enumerate(row) if c]
        lines.append(f'amb{i} = ' + ('+'.join(terms) if terms else '0') + ';')
    for j in range(6):
        facs = [f'amb{i}' for i in range(52) if kb[i][j]]
        prod = '*'.join(facs) if facs else '1'
        lines.append(f'beta{j} = lift(Mod({prod}, g));')
        lines.append(
            f'print("BETA {j} ", polresultant(g, beta{j}), " ", '
            f'vector(37,k,polcoeff(beta{j},k-1)));')
    lines.append(f'plist = [{",".join(map(str, primes))}];')
    lines.append(r'''
for(pi=1, #plist, p=plist[pi]; print("PRIME ", p);
  F = factormod(g, p); nf = matsize(F)[1];
  for(i=1, nf, fac = lift(lift(F[i,1]));
    print("FAC ", p, " ", i, " ", poldegree(fac), " ", F[i,2], " ",
      vector(poldegree(fac)+1,k,lift(polcoeff(fac,k-1)))));
  for(j=0, 5, bj = [beta0,beta1,beta2,beta3,beta4,beta5][j+1];
    for(i=1, nf, fac = lift(lift(F[i,1]));
      r = lift(polresultant(fac, Mod(bj, p)));
      print("LAM ", p, " ", j, " ", i, " ", r, " ", kronecker(r,p))));
  for(y=0, p-1, fv = lift(Mod(subst(f,z,y), p)); kf = kronecker(fv,p);
    if(kf >= 0, vec = vector(nf);
      for(i=1, nf, fac = lift(lift(F[i,1]));
        r = lift(polresultant(fac, Mod(z*(y*z-1), p)));
        if(r==0, vec[i] = 2 + (1-kronecker(lift(Mod(subst(fp,z,y),p)),p))/2,
                 vec[i] = (1-kronecker(r,p))/2));
      print("MU ", p, " ", y, " ", fv, " ", vec))));
''')
    lines.append(f'print("DONE {label}");')
    # function-wrap: gp stdin is line-oriented, bare multiline
    # for(...) is a syntax error (agents.md gp trap)
    return 'main()={\n' + '\n'.join(lines) + '\n};\nmain();\n'


def run_gp(amb, kb, primes, label):
    prog = gp_program(amb, kb, primes, label)
    t0 = time.time()
    cp = subprocess.run([GP, '-q'], input=prog, capture_output=True,
                        text=True, timeout=600)
    assert cp.returncode == 0, (label, cp.returncode, cp.stderr[:500])
    assert '***' not in cp.stderr and '***' not in cp.stdout, \
        (label, cp.stderr[:500])
    assert f'DONE {label}' in cp.stdout, (label, cp.stdout[-500:])
    data = {'beta_norm': {}, 'beta_coeffs': {}, 'primes': {}}
    for line in cp.stdout.splitlines():
        t = line.split()
        if not t:
            continue
        if t[0] == 'BETA':
            j = int(t[1])
            data['beta_norm'][j] = Fraction(t[2])
            coeffs = [Fraction(x) for x in ''.join(t[3:]).strip('[]').split(',')]
            assert len(coeffs) == 37
            data['beta_coeffs'][j] = coeffs
        elif t[0] == 'PRIME':
            data['primes'][int(t[1])] = {'facs': {}, 'lamval': {},
                                         'mu_raw': {}}
        elif t[0] == 'FAC':
            p, i, deg, exp = int(t[1]), int(t[2]), int(t[3]), int(t[4])
            coeffs = [int(x) for x in ''.join(t[5:]).strip('[]').split(',')]
            assert len(coeffs) == deg + 1 and coeffs[-1] == 1
            data['primes'][p]['facs'][i] = (deg, exp, coeffs)
        elif t[0] == 'LAM':
            p, j, i, r, k = (int(x) for x in t[1:6])
            data['primes'][p]['lamval'][(j, i)] = (r, k)
        elif t[0] == 'MU':
            p, y, fv = int(t[1]), int(t[2]), int(t[3])
            vec = [int(x) for x in ''.join(t[4:]).strip('[]').split(',')]
            data['primes'][p]['mu_raw'][y] = (fv, vec)
    assert sorted(data['primes']) == sorted(primes), label
    assert sorted(data['beta_norm']) == list(range(6)), label
    print(f'gp {label}: primes={primes} elapsed={time.time()-t0:.1f}s',
          flush=True)
    return data


def poly_mul_modp(a, b, p):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] = (out[i + j] + x * y) % p
    return out


def analyse(data, p, d0, check_calib=True):
    """Return dict: degs, lam cols, mu set, survivors list."""
    pr = data['primes'][p]
    idx = sorted(pr['facs'])
    degs, facs = [], []
    for i in idx:
        deg, exp, coeffs = pr['facs'][i]
        assert exp == 1, (p, i, 'ramified/repeated factor')
        degs.append(deg)
        facs.append(coeffs)
    assert sum(degs) == N
    prod = [1]
    for coeffs in facs:
        prod = poly_mul_modp(prod, coeffs, p)
    assert prod == [4] * N + [1], (p, 'factor product != g mod p')
    lam, lamvals = [], []
    for j in range(6):
        col, vals = [], []
        for i in idx:
            r, k = pr['lamval'][(j, i)]
            assert k in (-1, 1), (p, j, i, 'beta_j non-unit above p')
            assert (pow(r, (p - 1) // 2, p) == 1) == (k == 1)
            col.append(0 if k == 1 else 1)
            vals.append(r)
        lam.append(col)
        lamvals.append(vals)
    mu = set()
    mu0 = None
    for y, (fv, vec) in sorted(pr['mu_raw'].items()):
        out = []
        for i, v in enumerate(vec):
            if v >= 2:  # Weierstrass disk marker
                assert fv == 0 and degs[i] == 1, (p, y, i, v)
                out.append(v - 2)
            else:
                assert v in (0, 1)
                out.append(v)
        mu.add(tuple(out))
        if y == 0:
            mu0 = tuple(out)
    assert mu0 is not None  # f(0)=1 square, y=0 disk always present
    parity = tuple(d % 2 for d in degs)
    mu_over = mu | {tuple([0] * len(degs)), parity}  # infinity over-approx
    lam_of = lambda c: tuple(sum(lam[j][i] for j in range(6) if c[j]) % 2
                             for i in range(len(degs)))
    calib = (lam_of(d0) == mu0)
    if check_calib:
        assert calib, (p, lam_of(d0), mu0)
        assert tuple([0] * len(degs)) in mu_over
    surv = [c for c in
            ([(m >> j) & 1 for j in range(6)] for m in range(64))
            if lam_of(c) in mu_over]
    return {'degs': degs, 'lam': lam, 'lamvals': lamvals, 'mu': mu,
            'mu_over': mu_over, 'mu0': mu0, 'calib': calib,
            'lam_of': lam_of, 'surv': [tuple(c) for c in surv]}


def intersect(analyses, primes):
    surv = None
    for p in primes:
        s = set(analyses[p]['surv'])
        surv = s if surv is None else surv & s
    return sorted(surv)


def main():
    t0 = time.time()
    exp = json.load(open('drafts/solve121_c19iso_export.json'))
    assert exp['t'] == 19 and exp['kerDim'] == 6
    assert exp['kerDimUpper'] == 6 and exp['isoUsed'] == 0
    d0 = exp['d0Coords']
    assert d0 == [1, 0, 1, 0, 0, 0]
    S = set(exp['descentPrimes'])
    assert S == {2, 3, 433, 467, 22259, 393611657377,
                 362510470041896853815854444840444253302767198698173}
    kb = exp['kernelCert']['kernelBasis']
    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in exp['ambientGeneratorCoeffs']]
    assert len(kb) == len(amb) == 52 and all(len(r) == 37 for r in amb)
    left_inv = exp['kernelCert']['basisLeftInv']
    assert all(sum(left_inv[i][k] * kb[k][j] for k in range(52)) % 2
               == (1 if i == j else 0)
               for i in range(6) for j in range(6)), 'leftInv*KB != I'
    assert [sum(kb[i][j] * d0[j] for j in range(6)) % 2
            for i in range(52)] == [x % 2 for x in exp['d0']]
    print('export ties ok: kerDim=kerDimUpper=6 isoUsed=0 '
          'leftInv*KB=I KB*d0=d0vec', flush=True)

    used = [p for p in primes_upto(200) if p not in S]
    assert len(used) == 44 and all(p in used for p in DROP + GREEDY)
    data = run_gp(amb, kb, used, 'base')
    # exact beta sanity: Norm(beta_j)=1, denominators powers of 2
    assert all(data['beta_norm'][j] == 1 for j in range(6)), \
        data['beta_norm']
    dens = {c.denominator for j in range(6)
            for c in data['beta_coeffs'][j]}
    maxnum = max(len(str(abs(c.numerator))) for j in range(6)
                 for c in data['beta_coeffs'][j])
    print(f'beta exact over Q: Norm(beta_j)=1 all j, denoms={sorted(dens)}'
          f' max numerator digits={maxnum}', flush=True)

    A = {p: analyse(data, p, d0) for p in used}
    print(f'calibration Lambda_p(d0)=mu_p(y=0): {len(used)}/{len(used)}'
          ' primes <=200; beta_j unit + g separable at all', flush=True)

    # cumulative drops in increasing prime order
    surv, drops = None, []
    for p in used:
        new = set(A[p]['surv']) if surv is None else surv & set(A[p]['surv'])
        if surv is None or len(new) < len(surv):
            drops.append((p, len(surv) if surv else 64, len(new)))
        surv = new
    print(f'cumulative drops (p,before,after): {drops}', flush=True)
    print(f'survivors all p<=200: {sorted(surv)}', flush=True)

    sets = {'p7_only': [7], 'p109_only': [109], 'p7_p109': [7, 109],
            'greedy': GREEDY, 'drop9': DROP,
            'drop9_minus109': [p for p in DROP if p != 109],
            'greedy_minus7': [p for p in GREEDY if p != 7],
            'greedy_minus109': [p for p in GREEDY if p != 109],
            'all_le109': [p for p in used if p <= 109],
            'all_le200': used}
    res = {}
    for name, ps in sets.items():
        res[name] = intersect(A, ps)
        print(f'{name} primes={ps} survivors={len(res[name])} '
              f'{res[name]}', flush=True)
    greedy_cum, cur = [], None
    for p in GREEDY:
        cur = set(A[p]['surv']) if cur is None else cur & set(A[p]['surv'])
        greedy_cum.append((p, len(cur)))
    print(f'greedy cumulative: {greedy_cum}', flush=True)

    target = [(0, 0, 0, 0, 0, 0), tuple(d0)]
    for name in ('greedy', 'drop9', 'all_le109', 'all_le200'):
        assert res[name] == target, (name, res[name])

    # p=7 / p=109 detail vs prior claims
    a7, a109 = A[7], A[109]
    print(f'p7 degs={a7["degs"]} lam_cols={a7["lam"]} '
          f'|mu_finite|={len(a7["mu"])} |mu_over|={len(a7["mu_over"])} '
          f'mu_over={sorted(a7["mu_over"])}', flush=True)
    print(f'p109 degs={a109["degs"]} lam_cols={a109["lam"]} '
          f'|mu_finite|={len(a109["mu"])} |mu_over|={len(a109["mu_over"])}',
          flush=True)
    assert a7['degs'] == [1, 2, 16, 18] and a7['lam'] == CLAIM_LAM7
    assert a109['degs'] == [1, 1, 1, 4, 4, 6, 20]
    # deg-18 norm values at p7 (factor index 3), prior [4,1,4,1,5,5]
    deg18_vals = [a7['lamvals'][j][3] for j in range(6)]
    print(f'p7 deg18 norm values={deg18_vals}', flush=True)
    assert deg18_vals == [4, 1, 4, 1, 5, 5]

    def coset_kills(p, func):
        cs = [[(m >> j) & 1 for j in range(6)] for m in range(64)
              if func([(m >> j) & 1 for j in range(6)])]
        killed = sum(1 for c in cs if A[p]['lam_of'](c) not in A[p]['mu_over'])
        return killed, len(cs)

    miss7 = coset_kills(7, lambda c: c[4] ^ c[5])
    known7 = coset_kills(7, lambda c: not (c[4] ^ c[5]))
    func7 = coset_kills(7, lambda c: c[3] ^ c[4])
    miss5 = coset_kills(5, lambda c: c[4] ^ c[5])
    miss109 = coset_kills(109, lambda c: c[4] ^ c[5])
    print(f'missing coset kills p7={miss7} p109={miss109} p5={miss5}; '
          f'known coset kills p7={known7}; c3^c4=1 kills p7={func7}',
          flush=True)
    assert miss7 == (32, 32) and known7 == (0, 32)
    assert func7 == (16, 32) and miss5 == (8, 32)

    # --- mutations: rebuild in gp, expect break ---
    kb_mut = [row[:] for row in kb]
    kb_mut[6][4] ^= 1
    dmut = run_gp(amb, kb_mut, DROP, 'mut_kb64')
    Am = {p: analyse(dmut, p, d0, check_calib=False) for p in DROP}
    mut_kb_surv = intersect(Am, DROP)
    mut_kb_miss7 = sum(1 for m in range(64)
                       if ((m >> 4) & 1) ^ ((m >> 5) & 1)
                       and Am[7]['lam_of']([(m >> j) & 1 for j in range(6)])
                       not in Am[7]['mu_over'])
    print(f'MUT flip KB[6][4]: drop9 survivors={len(mut_kb_surv)} '
          f'{mut_kb_surv} missing kills p7={mut_kb_miss7}/32 '
          f'calib7={Am[7]["calib"]}', flush=True)
    # breaks the p=7 full kill (32->24); the 9-prime intersection
    # still lands on {0,d0} -- other primes compensate, recorded
    # honestly rather than asserted away
    assert mut_kb_miss7 == 24

    amb_mut = [[c for c in row] for row in amb]
    assert amb_mut[6][0] != 0
    amb_mut[6][0] = -amb_mut[6][0]
    dmut2 = run_gp(amb_mut, kb, DROP, 'mut_amb6sign')
    Am2, mut_amb_broken = {}, []
    for p in DROP:
        try:
            Am2[p] = analyse(dmut2, p, d0, check_calib=False)
        except AssertionError as e:  # e.g. beta_j non-unit above p
            mut_amb_broken.append((p, str(e)))
    mut_amb_surv = intersect(Am2, sorted(Am2)) if Am2 else []
    mut_amb_calib = [p for p in sorted(Am2) if Am2[p]['calib']]
    mut_amb_miss7 = sum(1 for m in range(64)
                        if ((m >> 4) & 1) ^ ((m >> 5) & 1)
                        and Am2[7]['lam_of']([(m >> j) & 1 for j in range(6)])
                        not in Am2[7]['mu_over'])
    print(f'MUT sign-flip amb[6] const: broken_primes={mut_amb_broken} '
          f'survivors_unbroken={len(mut_amb_surv)} {mut_amb_surv} '
          f'calib_ok_at={mut_amb_calib} missing_kills_p7={mut_amb_miss7}/32',
          flush=True)
    assert mut_amb_broken and mut_amb_miss7 < 32

    assert len(res['drop9_minus109']) == 3, res['drop9_minus109']
    assert len(res['greedy_minus7']) > 2 and len(res['greedy_minus109']) > 2
    print(f'MUT drop109: survivors={res["drop9_minus109"]}; '
          f'greedy-7: {len(res["greedy_minus7"])}; '
          f'greedy-109: {len(res["greedy_minus109"])}', flush=True)

    print(f'RESULT lane132_1_verify verdict=CONFIRMED '
          f'fakeSelmer_C19={{0,d0}} survivors_drop9=2 greedy=2 '
          f'all_le109=2 all_le200=2 p7_only={len(res["p7_only"])} '
          f'p109_only={len(res["p109_only"])} '
          f'p7_p109={len(res["p7_p109"])} missing_p7_killed=32/32 '
          f'calib_d0={len(used)}/{len(used)} mutations_break_p7=1 '
          f'span=5/6 delta_paid=0 closes=0 grh=1 '
          f'elapsed={time.time()-t0:.1f}s')
    print('EXIT:0')


if __name__ == '__main__':
    main()
