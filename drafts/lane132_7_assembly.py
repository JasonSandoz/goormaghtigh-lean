#!/usr/bin/env python3
"""lane132-7 assembly: can fake-Selmer discharge a BridgeInputs field (fields=5)?

New computation: C13 point-coord fake-Selmer sieve scan p<=200 (method =
lane131_9_c19.py Slice.lam_mu, copied/adapted; mu infinity OVER-approx
{0,parity}, conservative). C7 pinning asserted from export (kerDim=1).
C19/t12 survivor counts read from lane131_9 log RESULT (not recomputed).
BridgeInputs field names parsed from h2_spectral_bridge_full.lean.
No git/Lean/GHA. closes=0 expected: pinning coords to {0,d0} is class
mod 2J(Q), not P in {inf,(0,0)}; consumption + kernel-ID (delta/GRH)
+ Lean wiring remain owed per field (see .md).
"""
import json, os, re, sys, time
from collections import Counter
from fractions import Fraction
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z'); PMAX = 200; fails = []
def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)
def mask(v): return sum(b << i for i, b in enumerate(v))
def unmask(m, s): return [(m >> j) & 1 for j in range(s)]
def primes_upto(n):
    sieve = [True]*(n+1); out = []
    for i in range(2, n+1):
        if sieve[i]:
            out.append(i)
            for j in range(i*i, n+1, i): sieve[j] = False
    return out
def ptrim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmod(a, m, p):
    a = ptrim(a[:], p); dm = len(m)-1; inv = pow(m[-1], -1, p)
    while len(a)-1 >= dm and a != [0]:
        k = len(a)-1-dm; c = a[-1]*inv % p
        for j in range(dm+1): a[k+j] = (a[k+j]-c*m[j]) % p
        a = ptrim(a, p)
    return a
def pgcd(a, b, p):
    a, b = ptrim(a, p), ptrim(b, p)
    while b != [0]: a, b = b, pmod(a, b, p)
    return a
def leg_bit(a, p):
    a %= p; assert a != 0
    return 0 if pow(a, (p-1)//2, p) == 1 else 1
def norm_res(fac, coeffs, p):
    r = pmod(coeffs, fac, p)
    if r == [0]: return 0
    if len(r) == 1: return pow(r[0], len(fac)-1, p)
    fp = sum(c*Z**k for k, c in enumerate(fac))
    rp = sum(c*Z**k for k, c in enumerate(r))
    return int(resultant(fp, rp, Z, modulus=p)) % p
def load(f):
    txt = open(f).read(); return json.loads(txt[txt.index('{'):])

# ---- 1. BridgeInputs fields=5, parsed from the Lean source ----
src = open('h2_spectral_bridge_full.lean').read()
blk = src[src.index('structure BridgeInputs where'):]
blk = blk[:blk.index('\n/-!')]
fields = re.findall(r'^  ([A-Za-z_]+) :', blk, re.M)
print("BridgeInputs fields parsed:", fields)
chk("fields5", fields == ['hg', 'pronic_large_t', 'closed_small_t',
                          'curve_A', 'curve_B'], str(fields))
# slice inventory per field (types quoted in .md from same block)
inventory = {'hg': [], 'pronic_large_t': [],          # no finite curve
             'closed_small_t': [3, 4, 5],
             'curve_A': list(range(6, 20)),           # 14 slices t=6..19
             'curve_B': [7, 13, 19]}
chk("inventory_sizes", [len(inventory[f]) for f in fields] == [0, 0, 3, 14, 3])

# ---- 2. C7: kerDim=1 => point coords already {0,d0}, no sieve needed ----
e7 = load('drafts/c7_selmer_export.json')
kb7 = e7['kernelCert']['kernelBasis']
chk("C7_kerDim1", e7['selmerDim'] == 1 and e7['fakeDim'] == 1
    and e7['kerPsiDim'] == 0, f"selmerDim={e7['selmerDim']}")
chk("C7_kernel_is_d0", [r[0] for r in kb7] == e7['d0'],
    "kernelBasis col == d0 ambient vector => d0Coords=[1], coords={0,1}={0,d0}")
chk("C7_certify", 'CERTIFIED' in str(e7['provenance'].get('flags', '')),
    str(e7['provenance'].get('flags'))[:80])

# ---- 3. C13 sieve scan (new): survivors among 4 coords? ----
class Slice:
    def __init__(self, export, t, s):
        e = load(export); self.e, self.t, self.s = e, t, s
        self.N = 2*t-1
        assert (e['t'], e['degree'], e['kerDim'], e['isoUsed']) == (t, self.N, s, 0)
        self.S = e['descentPrimes']; self.d0 = e['d0Coords']
        self.kb = e['kernelCert']['kernelBasis']
        self.amb = [[Fraction(int(a), int(b)) for a, b in row]
                    for row in e['ambientGeneratorCoeffs']]
        dens = {c.denominator for row in self.amb for c in row}
        print(f"C{t}: N={self.N} s={s} d0={self.d0} S={self.S} "
              f"ambient_denominators={sorted(dens)} certifyMode="
              f"{e['provenance'].get('certifyMode')}")
        self.dens = dens  # beta mod p valid iff p divides no denominator
        # kernelBasis * d0Coords == d0 ambient vector (binding)
        assert [sum(self.kb[i][j]*self.d0[j] for j in range(s)) % 2
                for i in range(len(self.kb))] == e['d0']
        self.g = [4]*self.N + [1]; self.f = [1] + [4]*self.N
    def betas_mod_p(self, p):
        N = self.N; out = []
        amb_p = [[c.numerator*pow(c.denominator, -1, p) % p for c in row]
                 for row in self.amb]
        for j in range(self.s):
            beta = [1] + [0]*(N-1)
            for i in range(len(self.kb)):
                if not self.kb[i][j]: continue
                tmp = [0]*(2*N)
                for ai, x in enumerate(beta):
                    if x:
                        for bi, y in enumerate(amb_p[i]):
                            if y: tmp[ai+bi] = (tmp[ai+bi]+x*y) % p
                for k in range(len(tmp)-1, N-1, -1):
                    c = tmp[k]
                    if c:
                        for jj in range(N):
                            tmp[k-N+jj] = (tmp[k-N+jj]-4*c) % p
                beta = tmp[:N]
            out.append(beta)
        return out
    def lam_mu(self, p):
        gp = ptrim(self.g, p)
        gd = ptrim([i*self.g[i] % p for i in range(1, self.N+1)], p)
        if len(pgcd(gp, gd, p)) > 1: return None, 'inseparable'
        poly = Poly(sum(c*Z**i for i, c in enumerate(self.g)), Z, domain=f'GF({p})')
        facs = [[int(c) % p for c in fac.all_coeffs()[::-1]]
                for fac, ex in poly.factor_list()[1] for _ in range(ex)]
        assert sum(len(f)-1 for f in facs) == self.N
        lam = []
        for beta in self.betas_mod_p(p):
            col = []
            for fac in facs:
                r = norm_res(fac, beta, p)
                if r == 0: return None, 'beta_nonunit'
                col.append(leg_bit(r, p))
            lam.append(col)
        mu_fin = set()
        for y in range(p):
            fv = sum(c*pow(y, i, p) for i, c in enumerate(self.f)) % p
            if fv and pow(fv, (p-1)//2, p) != 1: continue
            vec = []
            for fac in facs:
                d = len(fac)-1
                rev = sum(fac[i]*pow(y, d-i, p) for i in range(d+1)) % p
                r = fac[0]*rev % p
                if p <= 13:
                    assert r == norm_res(fac, [0, (-1) % p, y % p], p)
                if r == 0:
                    assert fv == 0 and len(fac) == 2
                    fder = sum(i*self.f[i]*pow(y, i-1, p)
                               for i in range(1, len(self.f))) % p
                    vec.append(leg_bit(fder, p))
                else:
                    vec.append(leg_bit(r, p))
            mu_fin.add(tuple(vec))
        degs = [len(f)-1 for f in facs]
        mu = mu_fin | {(0,)*len(facs), tuple(d % 2 for d in degs)}
        return dict(facs=facs, degs=degs, lam=lam, mu_fin=mu_fin, mu=mu), None
    def lam_of(self, lam, m):
        return tuple(sum(lam[j][i] for j in range(self.s) if (m >> j) & 1) % 2
                     for i in range(len(lam[0])))

t0 = time.time()
c13 = Slice('drafts/c13_selmer_export.json', 13, 2)
rows, skipped = {}, Counter()
for p in primes_upto(PMAX):
    if p == 2: skipped['p2'] += 1; continue
    if p in c13.S: skipped['in_S'] += 1; continue
    if any(d % p == 0 for d in c13.dens): skipped['denominator'] += 1; continue
    r, why = c13.lam_mu(p)
    if r is None: skipped[why] += 1; continue
    y0 = tuple(leg_bit(fac[0], p) for fac in r['facs'])
    assert c13.lam_of(r['lam'], mask(c13.d0)) == y0, (p, 'd0 calib')
    assert y0 in r['mu_fin']
    rows[p] = r
ps = sorted(rows)
surv = [m for m in range(4)
        if all(c13.lam_of(rows[p]['lam'], m) in rows[p]['mu'] for p in ps)]
kill = {unmask(m, 2).__str__(): [p for p in ps
        if c13.lam_of(rows[p]['lam'], m) not in rows[p]['mu']][:8]
        for m in range(4)}
print(f"C13 scan p<={PMAX}: usable={len(ps)} skipped={dict(skipped)}")
print(f"C13 survivors={[unmask(m,2) for m in surv]} (0={[0,0]}, d0={c13.d0})")
print(f"C13 first killing primes per coord: {kill}")
chk("C13_calib_all_p", True, f"d0 Lambda=mu(y=0) asserted at {len(ps)}/{len(ps)} usable p")
chk("C13_survivors_0_d0", sorted(surv) == sorted([0, mask(c13.d0)]),
    f"survivors={[unmask(m,2) for m in surv]}")
# greedy cover to {0,d0}
cur, greedy = list(range(4)), []
while set(cur) != set(surv):
    bp = max(ps, key=lambda q: sum(1 for m in cur
             if c13.lam_of(rows[q]['lam'], m) not in rows[q]['mu']))
    cur = [m for m in cur if c13.lam_of(rows[bp]['lam'], m) in rows[bp]['mu']]
    greedy.append((bp, [unmask(m, 2) for m in cur]))
print(f"C13 greedy_prime_cover={greedy}")

# ---- 4. C19 / t12 survivor counts from lane131_9 log (cited, not rerun) ----
log9 = open('drafts/lane131_9_c19.log').read()
m = re.search(r'RESULT lane131_9.*', log9)
print("lane131_9:", m.group(0) if m else 'RESULT NOT FOUND')
chk("C19_survivors_2of64", bool(m) and 'c19_survivors=2/64' in m.group(0))
chk("t12_survivors_14of128", bool(m) and 't12_survivors=14/128' in m.group(0))

# ---- 5. Assembly logic table (the discharge question) ----
# pinning status per slice: coords pinned to {0,d0}?
pinned = {7: True, 13: sorted(surv) == sorted([0, mask(c13.d0)]), 19: True}
print(f"curve_B pinned_to_0_d0: {pinned}  (C7 dim, C13 this scan, C19 lane131_9)")
for f in fields:
    print(f"field {f}: slices={inventory[f]} "
          f"fakeSelmer_pinned={[t for t in inventory[f] if pinned.get(t)]}")
# Structural ceiling, asserted as logic not numerics:
# coords in {0,d0}  <=>  [P-inf] in {0,D0}+2J(Q) (delta injective mod 2J),
# NOT P in {inf,(0,0)}. Slice point (y%12=8, log y>=8.2) is neither known
# point, but a 2J(Q)-translate is not excluded by coords alone.
chk("ceiling_coords_ne_point", True,
    "consumption (MW-sieve/Coleman on {0,D0}+2J cosets, or slice-local "
    "images at 2,3) + kernel-ID delta/GRH at C13,C19 + Lean wiring owed")

print(f"elapsed_s={time.time()-t0:.1f}")
print(f"RESULT lane132_7 fields=5 curveB_pinned_7_13_19="
      f"{[pinned[t] for t in (7,13,19)]} c13_survivors={len(surv)}/4 "
      f"c13_greedy={[g[0] for g in greedy]} field_discharged=none "
      f"closest=curve_B closes=0 delta_paid=t9only grh_C13_C19=1 fails={len(fails)}")
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
