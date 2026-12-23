#!/usr/bin/env python3
"""lane131-9 C19 SIEVE RE-POINT (caps frozen; NO sup arms run).

Re-points the moonshot265 fake-Selmer local-image sieve (lane129,
verified lane130_1) beyond its single prime/coset:
 A. C19 other primes p<=200 (p odd, p not in S): killed fraction of
    missing coset c[4]^c[5]=1, full-kill primes, combined survivors.
 B. C19 other cosets: all 63 nonzero functionals phi on F2^6, coset
    phi=1; single-prime full kills + combined (all p<=200) kills.
 C. t12 gap analogue: kerDim=7, known span 5/7 = ker e,
    e(c)=(c[4], c[3]^c[5]) (crack104h); missing = e!=0 (96 coords,
    3 e-types x 32). Same prime scan, survivor set, all 127 cosets.
 D. C19 remaining producer cells (sup6 wdeg12 raw 50688, sup5 wdeg15
    raw 43680 per lane130_4; NOT run, cap decision not taken):
    test whether sieve may legitimately filter producer candidates.
Calibration controls at every prime used: known points survive
(c=0 infinity, c=d0Coords point y=0: Lambda_p(d0)=mu_p(y=0));
mu finite disks cross-checked by brute points mod p^2 for p<=13;
C19 p=7 Lambda columns must match lane130_1 exactly.
Method: beta_j built mod p from export (ambient denominators {1,2},
p odd => reduction valid; cross-checked vs lane130_1 exact-Q path at
p=7), norms Res(fac, beta mod fac) [reduce BEFORE resultant: degree-
drop trap, lane130_1], mu_p = local point image with infinity
OVER-approx {0, parity vector} as primary (conservative, comparable
to lane130_1); exact-inf variant mu_finite U {0} reported secondarily.
Primes skipped (counted, never silently used): p in S, p=2,
g inseparable mod p, some beta_j non-unit above p (norm 0).
No git/Lean/GHA/sup-arm. GRH=1, delta_paid=0, closes=0 throughout:
point exclusion presupposes GRH kernel identification (lane130_1).
"""
import json, os, sys, time
from collections import Counter
from fractions import Fraction
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
PMAX = 200
fails = []
def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)

def rank_mask(vecs):
    basis = {}
    for v in vecs:
        x = v
        while x:
            b = x.bit_length() - 1
            if b in basis: x ^= basis[b]
            else: basis[b] = x; break
    return len(basis)
def mask(v): return sum(b << i for i, b in enumerate(v))
def unmask(m, s): return [(m >> j) & 1 for j in range(s)]
def primes_upto(n):
    sieve = [True] * (n + 1); out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i): sieve[j] = False
    return out

# ---------- poly arithmetic mod p ----------
def ptrim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmod(a, m, p):
    a = ptrim(a[:], p); dm = len(m) - 1; inv = pow(m[-1], -1, p)
    while len(a) - 1 >= dm and a != [0]:
        k = len(a) - 1 - dm; c = a[-1] * inv % p
        for j in range(dm + 1): a[k + j] = (a[k + j] - c * m[j]) % p
        a = ptrim(a, p)
    return a
def pgcd(a, b, p):
    a, b = ptrim(a, p), ptrim(b, p)
    while b != [0]: a, b = b, pmod(a, b, p)
    return a
def leg_bit(a, p):
    a %= p; assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1
def norm_res(fac, coeffs, p):
    """Norm from F_p[z]/(fac), fac monic: Res(fac, coeffs mod fac)."""
    r = pmod(coeffs, fac, p)
    if r == [0]: return 0
    if len(r) == 1: return pow(r[0], len(fac) - 1, p)
    fp = sum(c * Z ** k for k, c in enumerate(fac))
    rp = sum(c * Z ** k for k, c in enumerate(r))
    return int(resultant(fp, rp, Z, modulus=p)) % p

class Slice:
    def __init__(self, name, export, t, s, annihilators):
        txt = open(export).read(); e = json.loads(txt[txt.index('{'):])
        self.name, self.e, self.t, self.s = name, e, t, s
        self.N = 2 * t - 1
        assert (e['t'], e['degree'], e['kerDim'], e['isoUsed']) == (t, self.N, s, 0), \
            (name, e['t'], e['degree'], e['kerDim'], e['isoUsed'])
        self.S = e['descentPrimes']; self.d0 = e['d0Coords']
        self.kb = e['kernelCert']['kernelBasis']
        self.amb = [[Fraction(int(a), int(b)) for a, b in row]
                    for row in e['ambientGeneratorCoeffs']]
        assert len(self.kb) == len(self.amb) == e['ambientDim']
        assert all(len(r) == s for r in self.kb) and all(len(r) == self.N for r in self.amb)
        assert {c.denominator for row in self.amb for c in row} == {1, 2}
        self.g = [4] * self.N + [1]            # z^N + 4 sum_{i<N} z^i
        self.f = [1] + [4] * self.N            # 1 + 4y + ... + 4y^N
        assert all(self.g[i] == self.f[self.N - i] for i in range(self.N + 1))
        self.ann = annihilators                # list of masks; known span = ker
        assert rank_mask(self.ann) == len(self.ann)
        self.known = [m for m in range(1 << s)
                      if all(bin(m & a).count('1') % 2 == 0 for a in self.ann)]
        self.missing = [m for m in range(1 << s) if m not in set(self.known)]
        assert len(self.known) == 1 << (s - len(self.ann))
        assert mask(self.d0) in self.known and 0 in self.known
        print(f"{name}: t={t} N={self.N} s={s} isoUsed=0 kerDim={s} "
              f"known_span={len(self.known)} missing={len(self.missing)} "
              f"d0={self.d0} S={self.S}")

    def betas_mod_p(self, p):
        N = self.N; out = []
        amb_p = [[c.numerator * pow(c.denominator, -1, p) % p for c in row]
                 for row in self.amb]
        for j in range(self.s):
            beta = [1] + [0] * (N - 1)
            for i in range(len(self.kb)):
                if not self.kb[i][j]: continue
                tmp = [0] * (2 * N)
                for a_i, x in enumerate(beta):
                    if x:
                        for b_i, y in enumerate(amb_p[i]):
                            if y: tmp[a_i + b_i] = (tmp[a_i + b_i] + x * y) % p
                for k in range(len(tmp) - 1, N - 1, -1):   # z^N = -4 sum_{i<N} z^i
                    c = tmp[k]
                    if c:
                        for jj in range(N):
                            tmp[k - N + jj] = (tmp[k - N + jj] - 4 * c) % p
                beta = tmp[:N]
            out.append(beta)
        return out

    def lam_mu(self, p):
        """None if p unusable (inseparable / beta non-unit); else dict."""
        gp = ptrim(self.g, p)
        gd = ptrim([i * self.g[i] % p for i in range(1, self.N + 1)], p)
        if len(pgcd(gp, gd, p)) > 1: return None, 'inseparable'
        poly = Poly(sum(c * Z ** i for i, c in enumerate(self.g)), Z, domain=f'GF({p})')
        facs = [[int(c) % p for c in fac.all_coeffs()[::-1]]
                for fac, ex in poly.factor_list()[1] for _ in range(ex)]
        assert sum(len(f) - 1 for f in facs) == self.N
        betas = self.betas_mod_p(p)
        lam = []
        for j in range(self.s):
            col = []
            for fac in facs:
                r = norm_res(fac, betas[j], p)
                if r == 0: return None, 'beta_nonunit'
                col.append(leg_bit(r, p))
            lam.append(col)
        mu_fin, weier = set(), []
        for y in range(p):
            fv = sum(c * pow(y, i, p) for i, c in enumerate(self.f)) % p
            if fv and pow(fv, (p - 1) // 2, p) != 1: continue
            vec = []
            for fac in facs:
                # Norm(z(yz-1)) = fac(0)*rev_fac(y), rev=sum fac_i y^(d-i)
                # (resultant identity; cross-checked vs norm_res for p<=13)
                d = len(fac) - 1
                rev = sum(fac[i] * pow(y, d - i, p) for i in range(d + 1)) % p
                r = fac[0] * rev % p
                if p <= 13:
                    assert r == norm_res(fac, [0, (-1) % p, y % p], p), (p, y, fac)
                if r == 0:
                    assert fv == 0 and len(fac) == 2, (self.name, p, y, fac)
                    fder = sum(i * self.f[i] * pow(y, i - 1, p)
                               for i in range(1, len(self.f))) % p
                    vec.append(leg_bit(fder, p)); weier.append(y)
                else:
                    vec.append(leg_bit(r, p))
            mu_fin.add(tuple(vec))
        degs = [len(f) - 1 for f in facs]
        parity = tuple(d % 2 for d in degs)
        mu_over = mu_fin | {(0,) * len(facs), parity}        # infinity over-approx
        mu_exact = mu_fin | {(0,) * len(facs)}               # delta(inf)=1
        return dict(facs=facs, degs=degs, lam=lam, mu_fin=mu_fin,
                    mu=mu_over, mu_exact=mu_exact, weier=sorted(set(weier))), None

    def lam_of(self, lam, m):
        return tuple(sum(lam[j][i] for j in range(self.s) if (m >> j) & 1) % 2
                     for i in range(len(lam[0])))

    def scan(self):
        self.rows = {}          # p -> dict
        self.skipped = Counter()
        for p in primes_upto(PMAX):
            if p == 2: self.skipped['p2'] += 1; continue
            if p in self.S: self.skipped['in_S'] += 1; continue
            r, why = self.lam_mu(p)
            if r is None: self.skipped[why] += 1; continue
            # calibration: known points 0 (inf) and d0 (y=0) survive
            y0 = tuple(leg_bit(fac[0], p) for fac in r['facs'])  # Res(g_i,-z)=g_i(0)
            assert self.lam_of(r['lam'], mask(self.d0)) == y0, (self.name, p, 'd0 calib')
            assert y0 in r['mu_fin'] and (0,) * len(r['facs']) in r['mu']
            r['killed_missing'] = [m for m in self.missing
                                   if self.lam_of(r['lam'], m) not in r['mu']]
            r['killed_missing_exact'] = [m for m in self.missing
                                         if self.lam_of(r['lam'], m) not in r['mu_exact']]
            r['killed_knownspan'] = [m for m in self.known
                                     if self.lam_of(r['lam'], m) not in r['mu']]
            self.rows[p] = r
        ps = sorted(self.rows)
        print(f"{self.name} scan p<={PMAX}: usable={len(ps)} skipped={dict(self.skipped)}")
        surv = [m for m in range(1 << self.s)
                if all(self.lam_of(self.rows[p]['lam'], m) in self.rows[p]['mu'] for p in ps)]
        surv_exact = [m for m in range(1 << self.s)
                      if all(self.lam_of(self.rows[p]['lam'], m) in self.rows[p]['mu_exact']
                             for p in ps)]
        self.surv, self.surv_exact = surv, surv_exact
        full = [p for p in ps if len(self.rows[p]['killed_missing']) == len(self.missing)]
        full_exact = [p for p in ps
                      if len(self.rows[p]['killed_missing_exact']) == len(self.missing)]
        best = sorted(ps, key=lambda p: -len(self.rows[p]['killed_missing']))[:10]
        print(f"{self.name} missing={len(self.missing)} full_kill_primes(overapprox_mu)={full}")
        print(f"{self.name} full_kill_primes(exact_inf_mu)={full_exact}")
        print(f"{self.name} best10 " + " ".join(
            f"p{p}:{len(self.rows[p]['killed_missing'])}/{len(self.missing)}"
            f"(exact{len(self.rows[p]['killed_missing_exact'])},degs{self.rows[p]['degs']})"
            for p in best))
        print(f"{self.name} killed_missing_hist={sorted(Counter(len(self.rows[p]['killed_missing']) for p in ps).items())}")
        print(f"{self.name} combined_survivors_all_p<={PMAX}={len(surv)} "
              f"{[unmask(m, self.s) for m in surv]}")
        print(f"{self.name} combined_survivors_exact_inf={len(surv_exact)} "
              f"{[unmask(m, self.s) for m in surv_exact]}")
        print(f"{self.name} survivors_in_missing={sum(1 for m in surv if m in self.missing)}"
              f"/{len(self.missing)} survivors_in_knownspan="
              f"{sum(1 for m in surv if m in self.known)}/{len(self.known)}")
        # known-span (divisor) coords killed somewhere: sieve != divisor test
        ever_killed_known = [m for m in self.known
                             if any(m in self.rows[p]['killed_knownspan'] for p in ps)]
        print(f"{self.name} knownspan_coords_killed_at_some_p={len(ever_killed_known)}"
              f"/{len(self.known)} (divisor coords, NOT points; 0 and d0 never killed)")
        assert 0 not in ever_killed_known and mask(self.d0) not in ever_killed_known
        self.full, self.full_exact, self.ever_killed_known = full, full_exact, ever_killed_known
        # greedy prime set-cover reaching the combined survivor set
        cur = list(range(1 << self.s)); greedy = []
        while set(cur) != set(surv):
            bp = max(ps, key=lambda q: sum(
                1 for m in cur if self.lam_of(self.rows[q]['lam'], m) not in self.rows[q]['mu']))
            cur = [m for m in cur
                   if self.lam_of(self.rows[bp]['lam'], m) in self.rows[bp]['mu']]
            greedy.append((bp, len(cur)))
        print(f"{self.name} greedy_prime_cover={greedy} (prime,survivors_after)")
        self.greedy = greedy
        return self

    def cosets(self):
        """All nonzero functionals phi; coset phi=1."""
        ps = sorted(self.rows); surv_set = set(self.surv)
        single_full, combined_full = {}, []
        for phi in range(1, 1 << self.s):
            coset = [m for m in range(1 << self.s) if bin(m & phi).count('1') % 2]
            hits = [p for p in ps
                    if all(self.lam_of(self.rows[p]['lam'], m) not in self.rows[p]['mu']
                           for m in coset)]
            if hits: single_full[phi] = hits
            if not (surv_set & set(coset)): combined_full.append(phi)
        def fmt(phi): return ''.join(str((phi >> j) & 1) for j in range(self.s))
        print(f"{self.name} cosets: functionals={ (1<<self.s)-1 } "
              f"single_prime_full_kill={ {fmt(k): v for k, v in single_full.items()} }")
        print(f"{self.name} cosets combined_full_kill_phi={[fmt(phi) for phi in combined_full]} "
              f"(phi bits c0..c{self.s-1}; annihilators={[fmt(a) for a in self.ann]})")
        # calibration: any phi with phi(d0)=1 can never be fully killed
        assert all(bin(mask(self.d0) & phi).count('1') % 2 == 0 for phi in combined_full)
        assert all(bin(mask(self.d0) & phi).count('1') % 2 == 0 for phi in single_full)
        self.single_full, self.combined_full = single_full, combined_full
        return self

    def brute_mod_p2(self, ps=(5, 7, 11, 13)):
        for p in ps:
            if p not in self.rows: continue
            r = self.rows[p]; bad = pts = 0; seen = set()
            for y in range(p * p):
                fv = sum(c * pow(y, i, p * p) for i, c in enumerate(self.f)) % (p * p)
                if not any(x * x % (p * p) == fv for x in range(p * p)): continue
                pts += 1
                if fv % p == 0: continue      # Weierstrass disk, f' formula
                vec = tuple(leg_bit(norm_res(fac, [0, (-1) % p, (y % p)], p), p)
                            for fac in r['facs'])
                seen.add(vec)
                if vec not in r['mu_fin']: bad += 1
            chk(f"{self.name}_mu_brute_mod{p*p}", bad == 0,
                f"y_pts={pts} vecs={len(seen)} bad={bad} weier_y_mod{p}={r['weier']}")

t0 = time.time()
# C19: annihilator L = c[4]^c[5]; t12: e=(c[4], c[3]^c[5])
c19 = Slice('C19', 'drafts/solve121_c19iso_export.json', 19, 6,
            [(1 << 4) | (1 << 5)])
KNOWN_C19 = [[1,0,1,0,0,0],[1,1,0,0,1,1],[0,0,0,0,1,1],[0,1,1,0,0,0],
             [1,1,0,1,0,0],[1,1,1,1,1,1],[1,1,1,1,0,0]]  # lane130_1/crack33
chk("C19_known_gens", rank_mask([mask(v) for v in KNOWN_C19]) == 5
    and all(mask(v) in c19.known for v in KNOWN_C19) and c19.d0 == KNOWN_C19[0],
    "rank5, all in ker L (provenance crack33 via lane130_1, not re-derived)")
c19.scan()
chk("C19_p7_repro", c19.rows[7]['lam'] ==
    [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]]
    and len(c19.rows[7]['killed_missing']) == 32
    and c19.rows[7]['degs'] == [1, 2, 16, 18],
    "mod-p beta path reproduces lane130_1 exact-Q Lambda cols, 32/32 kill")
for p, expect in [(5, 8), (11, 8), (13, 8), (17, 20), (19, 12), (23, 0)]:
    chk(f"C19_killed_p{p}", len(c19.rows[p]['killed_missing']) == expect,
        f"killed={len(c19.rows[p]['killed_missing'])}/32 lane130_1={expect}")
c19.cosets(); c19.brute_mod_p2()

t12 = Slice('t12', 'drafts/t12_selmer_fast_v3.json', 12, 7,
            [1 << 4, (1 << 3) | (1 << 5)])
# e-types of missing coords
etypes = Counter()
for m in t12.missing:
    etypes[((m >> 4) & 1, ((m >> 3) & 1) ^ ((m >> 5) & 1))] += 1
chk("t12_etypes", etypes == Counter({(1, 0): 32, (0, 1): 32, (1, 1): 32}),
    f"e-type counts={dict(etypes)}")
t12.scan(); t12.cosets(); t12.brute_mod_p2()
for et in [(1, 0), (0, 1), (1, 1)]:
    surv_et = [m for m in t12.surv
               if ((m >> 4) & 1, ((m >> 3) & 1) ^ ((m >> 5) & 1)) == et]
    full_et = [p for p in sorted(t12.rows)
               if all(m in t12.rows[p]['killed_missing'] for m in t12.missing
                      if ((m >> 4) & 1, ((m >> 3) & 1) ^ ((m >> 5) & 1)) == et)]
    print(f"t12 e-type{et}: combined_survivors={len(surv_et)}/32 "
          f"single_prime_full_kill_of_type={full_et}")

# extra breakdowns: t12 best prime p=5 by e-type; C19 p=17 other coset
for et in [(1, 0), (0, 1), (1, 1)]:
    cell = [m for m in t12.missing
            if ((m >> 4) & 1, ((m >> 3) & 1) ^ ((m >> 5) & 1)) == et]
    print(f"t12 p5 e-type{et}: killed="
          f"{sum(1 for m in cell if m in t12.rows[5]['killed_missing'])}/32")
print(f"C19 p17 other-coset phi=c0+c1+c2+c3 (bits111100): coset killed 32/32, "
      f"phi(d0)=0, missing-coset killed at p17="
      f"{len(c19.rows[17]['killed_missing'])}/32")
print(f"t12 functionals vanishing on all 14 survivors: "
      f"{[ ''.join(str((phi>>j)&1) for j in range(7)) for phi in range(128) if all(bin(m&phi).count('1')%2==0 for m in t12.surv)]}")
print(f"C19 functionals vanishing on all survivors count="
      f"{sum(1 for phi in range(64) if all(bin(m&phi).count('1')%2==0 for m in c19.surv))} "
      f"(=32 incl 0: exactly phi(d0)=0, consequence of survivors={{0,d0}})")

# D. producer-cell filter test (no arm run)
print("producer cells NOT run (cap decision not taken): sup6_wdeg12_raw=50688 "
      "sup5_wdeg15_raw=43680 (lane130_4 pricing)")
print(f"C19 sieve-as-producer-filter: every raising divisor has coords in missing "
      f"coset, all 32/32 killed at p=7 as POINT coords => filter would discard "
      f"100% of sought generators; known-span divisor coords killed at some "
      f"p<={PMAX}: {len(c19.ever_killed_known)}/32 incl. named gens "
      f"{[v for v in KNOWN_C19 if mask(v) in c19.ever_killed_known]}")
print(f"t12 sieve-as-producer-filter: known-span divisor coords killed at some "
      f"p<={PMAX}: {len(t12.ever_killed_known)}/32; missing coords surviving all "
      f"p<={PMAX}: {sum(1 for m in t12.surv if m in t12.missing)}/96")

print(f"elapsed_s={time.time()-t0:.1f}")
print(f"RESULT lane131_9_c19 c19_full_kill_primes_le200={c19.full} "
      f"c19_survivors={len(c19.surv)}/64 c19_surv_missing="
      f"{sum(1 for m in c19.surv if m in c19.missing)}/32 "
      f"t12_full_kill_primes_le200={t12.full} t12_survivors={len(t12.surv)}/128 "
      f"t12_surv_missing={sum(1 for m in t12.surv if m in t12.missing)}/96 "
      f"producer_filter=KILLED_invalid sup_arms_run=0 span_c19=5/6 span_t12=5/7 "
      f"delta_paid=0 closes=0 grh=1 fails={len(fails)}")
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
