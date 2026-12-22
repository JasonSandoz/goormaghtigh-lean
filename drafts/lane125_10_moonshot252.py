#!/usr/bin/env python3
"""Lane125_10 MOONSHOT252: mod-4 phi-steered coset v-first at C19.

NOTE numbering: drafts/moonshot252.{md,py} already exists (extra
automorphisms/Prym, KILLED); this lane was assigned 252 again.
Mechanism here is unrelated to that file.

Context: C19 X^2=f=1+4y+...+4y^37, genus 18, known span 5/6 in
computed kernel kerDim=6, missing phi=c5+c6=1 (lane124_2: isoUsed=0,
kerDim=kerDimUpper=6; crack33 base still prints isoUsed=1 from its
own bookkeeping -- span/phi are what this lane uses).

NEW MECHANISM (distinct from killed neighbours):
phi(D_u) is a purely 2-local functional a.local_coords(beta),
beta=(-1)^m u(theta) (moonshot239 machinery). Claim tested first:
phi(u) depends ONLY on u mod 4 (not mod 2). If true, phi of a
factor u of v^2-f, v=1+2w, i.e. u | (v^2-f)/4 = w^2+w-R,
R=y+...+y^37, is determined by u mod 4, and u mod 4 must divide
(w^2+w-R) mod 4 in (Z/4)[y]. So choose a pattern w0 mod 4 that is
STEERABLE: (w0^2+w0-R) mod 4 has a monic divisor pattern u0 mod 4
(deg 2..10, u0(0) odd) with phi(u0)=1. Then search only the coset
w = w0 + 4*w1 (w1 ternary deg<=6): any rational factor u == u0
(mod 4) automatically raises span 5/6 -> 6/6. A phi-BLOCKED pattern
(no such u0 deg<=10) is searched as control: prediction is its
small factors (deg<=10) all have phi=0 -- a falsifiable check of
the steering logic itself, independent of finding a generator.

Distinctness: 239/241/251 = unsteered v boxes (ternary / parity /
high-support), no pattern pre-selection by phi; 242 = Eisenstein
mod p^2 sieve on repunit side, no phi; 244 = mod-p saturation
(index), not construction; u-first producer cells = u coefficient
boxes, no phi pre-imposition; moonshot252 (existing) =
automorphisms. Nearest neighbour 241 (parity patterns mod 2):
phi is NOT determined mod 2 (tested), so mod-2 pattern choice
cannot steer; mod 4 is the first modulus that can.

Pre-registered: LIVE iff >=1 exact-verified factor u, deg<=18,
phi=1 in a steerable coset (then full coords + span recompute).
KILLED (for searched cosets) iff none. Either way delta_paid=0,
closes=0 unless LIVE and even then saturation/Coleman/delta owed.
Caps frozen, no Magma, no local Lean, no commit.
"""
import itertools
import os
import random
import re
import subprocess
import sys
import tempfile
import time
from collections import Counter, defaultdict
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))
import orbit_coords as oc                    # noqa: E402
import crack33 as c33                        # noqa: E402
import moonshot239 as m239                   # noqa: E402

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


# ---------- F2 / Z4 polynomial helpers (coeffs low->high) ----------
def pmul_mod(a, b, mod):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] = (r[i + j] + x * y) % mod
    return trim(r)


def pmod_monic(p, u, mod):
    """p mod u in (Z/mod)[y], u monic. Returns remainder coeffs."""
    m = len(u) - 1
    a = [c % mod for c in p] + [0] * max(0, m - len(p))
    for k in range(len(a) - 1, m - 1, -1):
        c = a[k] % mod
        if c:
            for i in range(m + 1):
                a[k - m + i] = (a[k - m + i] - c * u[i]) % mod
    return a[:m]


def gp_factor_mod2(polys):
    """polys: list of F2 coeff lists. Returns list of [(fac_coeffs,exp)]."""
    lines = []
    for idx, coeff in enumerate(polys):
        terms = '+'.join(f'y^{i}' if i > 1 else 'y'
                         for i, c in enumerate(coeff) if c) or '0'
        lines.append(
            f'fac=factor(Mod({terms},2));'
            f'for(i=1,matsize(fac)[1],'
            f'print("F2|{idx}|",fac[i,2],"|",'
            f'apply(c->lift(c),Vecrev(fac[i,1]))));')
    script = ('default(parisize,"200M");\n' + '\n'.join(lines) +
              '\nprint("DONEMOD2");\nquit;\n')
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
    assert 'DONEMOD2' in proc.stdout, proc.stdout[-1000:] + proc.stderr[-500:]
    out = [[] for _ in polys]
    for line in proc.stdout.splitlines():
        parts = line.split('|')
        if parts[0] != 'F2':
            continue
        coeffs = [int(x) for x in
                  parts[3].strip().strip('[]').split(',') if x.strip()]
        out[int(parts[1])].append((trim(coeffs), int(parts[2])))
    assert all(out)
    return out


def gp_factor19(vs):
    """Factor v^2-f19 over Z for each v; return {idx:[(u,exp)]},counts.
    Adapted from lane124_10_moonshot251.gp_factor19."""
    chunks = []
    for s in range(0, len(vs), 2000):
        vecs = ',\n'.join('[' + ','.join(str(c) for c in v) + ']'
                          for v in vs[s:s + 2000])
        chunks.append(f"""
  V=[{vecs}];
  f=1+4*sum(i=1,37,y^i);
  tested=0; nontriv=0;
  for(idx=1,#V,
    vc=V[idx];
    v=sum(i=1,#vc,vc[i]*y^(i-1));
    fac=factor(v^2-f);
    tested++;
    nt=0;
    for(i=1,matsize(fac)[1],
      if(poldegree(fac[i,1])<=36 && fac[i,1]!=y, nt=1));
    if(nt,
      nontriv++;
      print("GRP|",{s}+idx-1);
      for(i=1,matsize(fac)[1],
        print("FAC|",{s}+idx-1,"|",fac[i,2],"|",Vecrev(fac[i,1])));
    );
  );
  print("COUNT|",tested,"|",nontriv);
""")
    script = ('default(parisize,"200M");\nmain()={' + ''.join(chunks) +
              '\n  print("RESULTGP lane125_10 done");\n}\n'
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
    assert 'RESULTGP lane125_10 done' in proc.stdout, \
        proc.stdout[-2000:] + proc.stderr[-1000:]
    groups, tested, nontriv = {}, 0, 0
    for line in proc.stdout.splitlines():
        parts = line.split('|')
        if parts[0] == 'GRP':
            groups[int(parts[1])] = []
        elif parts[0] == 'FAC':
            coeffs = [int(x) for x in
                      parts[3].strip().strip('[]').split(',') if x.strip()]
            groups[int(parts[1])].append((coeffs, int(parts[2])))
        elif parts[0] == 'COUNT':
            tested += int(parts[1])
            nontriv += int(parts[2])
    return groups, tested, nontriv


def main():
    sl, base_local, base_kernel = c33.build_base(19)
    phis = m239.annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    assert oc.f2_rank(base_kernel) == 5 and sl.ker_dim == 6
    a = m239.functional_of_phi(sl, phis[0])
    fast = m239.FastLocal(sl)
    for loc in base_local:
        assert sum(x * y for x, y in zip(a, loc)) % 2 == 0

    def phi_raw(u):
        loc = fast.coords(m239.beta_of_u_int(sl, list(u)))
        return sum(x * y for x, y in zip(a, loc)) % 2

    # controls
    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert m239.divides(u14, [1, 0, 2, 0, 2], 19)
    assert not m239.divides(u14, [2, 0, 2, 0, 2], 19)   # mutation
    assert phi_raw([0, 1]) == 0 and phi_raw(u14) == 0
    assert phi_raw(oc.cyclo(37)) == 0
    log('controls phi=c5+c6 span=5/6 phi(y)=phi(D14)=phi(Phi37)=0')

    # ---- Stage 1: phi depends only on u mod 4 (exact checks) ----
    # exhaustive deg 2,3 over mod-8 reps: phi constant on mod-4 classes,
    # and NOT constant on mod-2 classes (steering needs mod 4).
    amb2 = amb4 = tot = 0
    for m in (2, 3):
        by2, by4 = defaultdict(set), defaultdict(set)
        for coeffs in itertools.product(range(8), repeat=m):
            p = phi_raw(list(coeffs) + [1])
            tot += 1
            by2[tuple(c % 2 for c in coeffs)].add(p)
            by4[tuple(c % 4 for c in coeffs)].add(p)
        amb2 += sum(len(v) > 1 for v in by2.values())
        amb4 += sum(len(v) > 1 for v in by4.values())
    assert amb4 == 0 and amb2 > 0, (amb2, amb4)
    rng = random.Random(252)
    inv_pairs = 0
    for _ in range(40):
        m = rng.randint(1, 18)
        u = [rng.randint(-5, 5) for _ in range(m)] + [1]
        if u[0] == 0:
            u[0] = 1
        h = [rng.randint(-3, 3) for _ in range(m)] + [0]
        u2 = [u[i] + 4 * h[i] for i in range(m + 1)]
        assert phi_raw(u) == phi_raw(u2), (u, u2)
        inv_pairs += 1
    log(f'stage1 phi_mod4_lemma exhaustive_m23={tot} amb_mod2={amb2} '
        f'amb_mod4=0 random_invariance_pairs={inv_pairs}')

    phi_cache = {}

    def phi_mod4(u):
        key = (len(u) - 1, tuple(c % 4 for c in u[:-1]))
        if key not in phi_cache:
            rep = [c % 4 for c in u[:-1]] + [1]
            phi_cache[key] = phi_raw(rep)
        return phi_cache[key]

    # cache agrees with raw on sample (lemma in action)
    for _ in range(10):
        m = rng.randint(2, 12)
        u = [rng.randint(-7, 7) for _ in range(m)] + [1]
        if u[0] == 0:
            u[0] = 3
        assert phi_mod4(u) == phi_raw(u)

    # ---- Stage 2: steerable vs blocked w0 patterns mod 4 ----
    R = [0] + [1] * 37                      # y+...+y^37
    patterns = [tuple(c) for c in itertools.product((0, 1), repeat=8)]
    rngp = random.Random(12510)
    seen = set(patterns)
    while len(patterns) < 512:
        w0 = tuple(rngp.randrange(4) for _ in range(8))
        if w0 not in seen:
            seen.add(w0)
            patterns.append(w0)

    def p0_mod(w0, mod):
        # w0^2 + w0 - R  (mod `mod`), coeffs low->high, length 38
        sq = pmul_mod(list(w0), list(w0), mod)
        out = [0] * 38
        for i in range(38):
            out[i] = ((sq[i] if i < len(sq) else 0)
                      + (w0[i] if i < 8 else 0) - R[i]) % mod
        return out

    facs2 = gp_factor_mod2([p0_mod(w0, 2) for w0 in patterns])
    # sanity: product of F2 factors == P0 mod 2 (sample 20)
    for idx in range(0, 512, 26):
        prod = [1]
        for fac, e in facs2[idx]:
            for _ in range(e):
                prod = pmul_mod(prod, fac, 2)
        assert prod == trim(p0_mod(patterns[idx], 2)), idx

    steer_info = []   # (n_phi1_patterns, min_deg_phi1, w0, examples)
    for idx, w0 in enumerate(patterns):
        p4 = p0_mod(w0, 4)
        # monic F2 divisors, deg 2..10, u(0) odd
        divs = {tuple([1])}
        for fac, e in facs2[idx]:
            new = set()
            pw = [1]
            for _ in range(e + 1):
                for d in divs:
                    new.add(tuple(pmul_mod(list(d), pw, 2)))
                pw = pmul_mod(pw, fac, 2)
            divs = new
        phi1 = []
        for d in divs:
            m = len(d) - 1
            if not (2 <= m <= 10) or d[0] % 2 == 0:
                continue
            # lifts u0 = d + 2*u1 (mod 4), u1 bits deg<m
            for bits in itertools.product((0, 1), repeat=m):
                u0 = [d[i] + 2 * bits[i] for i in range(m)] + [1]
                if all(c % 4 == 0 for c in pmod_monic(p4, u0, 4)):
                    if phi_mod4(u0) == 1:
                        phi1.append(tuple(u0))
        steer_info.append((len(phi1),
                           min((len(u) - 1 for u in phi1), default=99),
                           w0, phi1[:3]))
    n_steer = sum(1 for s in steer_info if s[0] > 0)
    n_block = 512 - n_steer
    log(f'stage2 patterns=512 steerable={n_steer} blocked={n_block} '
        f'phi_cache={len(phi_cache)}')
    for s in sorted(steer_info, key=lambda s: (-s[0], s[1]))[:6]:
        log(f'  steerable w0={s[2]} n_phi1_divpat={s[0]} '
            f'min_deg={s[1]} ex={s[3]}')

    # select: top-3 steerable with w0(0)=0 (forced-y subcoset exists),
    # top-1 steerable overall if different, 1 blocked control w0(0)=0.
    ranked = sorted(steer_info, key=lambda s: (-s[0], s[1], s[2]))
    selected, used = [], set()
    for s in ranked:
        if s[2][0] == 0 and s[0] > 0 and len(selected) < 3:
            selected.append(('steer', s))
            used.add(s[2])
    for s in ranked:
        if s[0] > 0 and s[2] not in used:
            selected.append(('steer', s))
            used.add(s[2])
            break
    for s in ranked:
        if s[0] == 0 and s[2][0] == 0:
            selected.append(('blocked-control', s))
            break
    assert len(selected) >= 2, selected
    log(f'selected={[(k, s[2], s[0]) for k, s in selected]}')

    # ---- Stage 3: coset searches w = w0 + 4 w1 ----
    # Arm A (dense step): 5 selected patterns, w1 ternary deg<=6,
    # w0 reps 0..3. Arm B (sparse step, added after Arm A showed
    # coefficient growth kills splitting; disclosed in .md):
    # top-24 steerable + 4 blocked patterns with w0(0)=0, balanced
    # reps wb in {-2,-1,0,1}, w1 ternary deg<=4.
    def balanced(w0):
        return tuple(c if c <= 1 else c - 4 for c in w0)

    arms = []
    for kind, s in selected:
        arms.append((f'A-{kind}', s[2], s[2], 6))
    steer0 = [s for s in ranked if s[0] > 0 and s[2][0] == 0][:24]
    block0 = [s for s in ranked if s[0] == 0 and s[2][0] == 0][:4]
    for s in steer0:
        arms.append(('B-steer', s[2], balanced(s[2]), 4))
    for s in block0:
        arms.append(('B-blocked-control', s[2], balanced(s[2]), 4))

    all_vs, meta = [], []
    for kind, w0, wb, dw1 in arms:
        cnt = excl = 0
        for w1 in itertools.product((-1, 0, 1), repeat=dw1 + 1):
            w = [wb[i] + 4 * (w1[i] if i <= dw1 else 0)
                 for i in range(8)]
            if all(c in (-1, 0, 1) for c in w):
                excl += 1      # inside 239 ternary space, already killed
                continue
            v = trim([1] + [2 * c for c in w])
            all_vs.append(tuple(v))
            meta.append((kind, w0))
            cnt += 1
        log(f'coset kind={kind} w0={w0} wb={wb} v={cnt} '
            f'excluded_239={excl}')
    # dedupe v across arms (keep first meta), count duplicates
    seen_v, vs_d, meta_d = set(), [], []
    for v, mt in zip(all_vs, meta):
        if v not in seen_v:
            seen_v.add(v)
            vs_d.append(v)
            meta_d.append(mt)
    log(f'coset union v={len(vs_d)} duplicates_removed='
        f'{len(all_vs) - len(vs_d)}')
    all_vs, meta = vs_d, meta_d
    groups, tested, nontriv = gp_factor19(all_vs)
    assert tested == len(all_vs)
    log(f'gp tested={tested} nontrivial={nontriv} groups={len(groups)}')

    distinct = {}      # u -> (v, phi, kind, w0)
    per_kind = Counter()
    small_hist = Counter()
    rel_checked = 0
    for idx, facs in sorted(groups.items()):
        v = list(all_vs[idx])
        kind, w0 = meta[idx]
        assert sum((len(u) - 1) * e for u, e in facs) == 37, (v, facs)
        phi_sum = 0
        for u, e in facs:
            if len(u) == 1 or u == [0, 1]:
                continue
            assert u[-1] == 1, ('nonmonic', u, v)
            key = tuple(u)
            if key not in distinct:
                assert m239.divides(u, v, 19), (u, v)
                distinct[key] = (v, phi_mod4(u), kind, w0)
                if len(u) - 1 <= 18:
                    small_hist[len(u) - 1] += 1
                    per_kind[(kind, 'small_distinct')] += 1
                    if phi_mod4(u) == 1:
                        per_kind[(kind, 'raising')] += 1
            if e % 2:
                phi_sum ^= distinct[key][1]
        # div(X-v)=0 relation: sum phi over all factors (incl y, phi=0)
        # must be 0 -- validates phi_mod4 scoring on every group.
        assert phi_sum == 0, (v, facs, phi_sum)
        rel_checked += 1

    raising = [(u, rec) for u, rec in distinct.items()
               if rec[1] == 1 and len(u) - 1 <= 18]
    raising_big = [(u, rec) for u, rec in distinct.items()
                   if rec[1] == 1 and len(u) - 1 > 18]
    blocked_small_phi1 = [(u, rec) for u, rec in distinct.items()
                          if 'blocked' in rec[2]
                          and rec[1] == 1 and len(u) - 1 <= 10]
    log(f'distinct_u={len(distinct)} small_deg_hist='
        f'{sorted(small_hist.items())} rel_checked={rel_checked} '
        f'raising_small={len(raising)} phi1_big={len(raising_big)} '
        f'blocked_small_phi1={len(blocked_small_phi1)}')
    for kind in sorted(set(k for k, _ in meta)):
        log(f'  kind {kind} small_distinct='
            f'{per_kind[(kind, "small_distinct")]} '
            f'raising={per_kind[(kind, "raising")]}')

    verdict = 'LIVE' if raising else 'KILLED'
    hit_records = []
    for u, (v, pv, kind, w0) in raising:
        assert m239.divides(list(u), v, 19)
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(u))])
        assert ker is not None
        assert sum(p * c for p, c in zip(phis[0], ker)) % 2 == 1
        assert oc.f2_rank(base_kernel + [ker]) == 6
        hit_records.append((u, v, ker, kind, w0))
        log(f'HIT u={list(u)} v={v} coords={ker} kind={kind} w0={w0}')

    span = '5/6->6/6' if raising else '5/6->5/6'
    log(f'RESULT lane125_10_moonshot252 patterns=512 steerable={n_steer} '
        f'blocked={n_block} cosets={len(arms)} tested={tested} '
        f'nontrivial={nontriv} distinct_u={len(distinct)} '
        f'raising={len(raising)} phi1_big={len(raising_big)} '
        f'blocked_small_phi1={len(blocked_small_phi1)} span={span} '
        f'verdict={verdict} delta_paid=0 closes=0 grh=1')
    log(f'EXIT:0 elapsed={time.time() - T0:.1f}s')


if __name__ == '__main__':
    main()
