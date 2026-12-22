#!/usr/bin/env python3
"""solve121 C19 gap: NEW v-first/pullback/a>=3/dense search.

State: C19 span 5/6, gap phi=c5+c6=1, isoUsed=1, kerDimUpper=7,
GRH=1, delta_paid=0, closes=0. deg17 w7|3| box exhausted 72/72
hits=0 (lane121); (16,8)|2| c0>0 is lane122's, not touched here.
Moonshot239 killed v=1+2w ternary degw<=8, 3+2w degw<=7,
pullback degw<=4 (phi deg2)/<=3 (y^3) at C19; 241 killed
5+2w degw<=7 and parity-flipped shapes. This lane stays in the
splitting shape v odd constant / even higher coeffs (241 salvage)
and searches the disjoint union of four NEW arms, C19 only:

  DENSE: v=1+2w, w_i in {-2..2}, deg w<=5, some |w_i|=2
         (height-2 dense w; 5^6-3^6 = 14896 raw)
  PULL:  v=1+2w(phi), phi in {y^2+y,y^2-y,y^2-1}, w ternary
         deg w in 5..6; phi=y^3, w ternary deg w in 4..5
         (3*(3^7-3^5)+(3^6-3^4) = 6480 raw)
  A79:   v=a+2w, a in {7,9}, w ternary deg w<=7 (13122 raw;
         a>=3 beyond 241's a=5)
  A3D8:  v=3+2w, w ternary, deg w exactly 8 (13122 raw;
         one degree beyond 239 arm B)

Dedupe within union; asserted disjoint from the full 239 union
and from 241's integer arms C5 (5+2w deg<=7) and T (v0=1,
ternary higher coeffs deg<=9); E (even v) disjoint by parity
(all v here have odd constant), H/H2 half-integer by integrality.
Factor v^2-f19 over Z in PARI GP (chunks of 4000 v, parisize
100M, RESULT token asserted per chunk, GP exit never trusted).
Every distinct irreducible factor u (deg<=36, u!=y; deg-37
irreducible / y^e*big cannot raise by div(X-v)=0 + phi(D0)=0,
as in 239) is exact-verified u | v^2-f19 by own integer
division and scored phi=c5+c6 via 239's annihilator functional
+ FastLocal; big factor (deg>18) phi by the div(X-v)=0 relation,
relation sum asserted when no big factor; direct
Slice.coords_of_beta validation on a sample incl. big factors;
every raising hit full-coords exact-verified + span recompute.
Kill = raising=0 kills exactly this union as c5+c6 producer.
No Lean, no git. delta_paid=0, closes=0 either way.

Result 2026-12-22: KILLED. Union 47576 (44 pullback v excluded
as already in 239), tested in 3 stride shards (argv shard
nshards), each EXIT:0 (119.2/98.7/86.8s); nontrivial
7127+7140+7134=21401 (matches the first unsharded run's GP
count, which timed out at 300s in scoring and banked nothing);
raising=0 in every shard, span 5/6->5/6. Per-shard distinct u
7131/7144/7138, of which small (deg<=18) are only the 4 known
(y, deg4, deg6 x2); the rest are deg30-36 big factors with
phi=0 by the div(X-v)=0 relation. See drafts/solve121_c19.md.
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
import moonshot239 as m239                   # noqa: E402

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
trim, compose = m239.trim, m239.compose
divides, v_mod_u = m239.divides, m239.v_mod_u


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def v_space():
    arms = {}
    dense = set()
    for w in itertools.product(range(-2, 3), repeat=6):
        if any(abs(c) == 2 for c in w):
            dense.add(tuple(trim([1] + [2 * c for c in w])))
    arms['DENSE'] = dense
    pull = set()
    for phi in ([0, 1, 1], [0, -1, 1], [-1, 0, 1]):
        for w in itertools.product((-1, 0, 1), repeat=7):
            if w[5] == 0 and w[6] == 0:
                continue
            pull.add(tuple(trim([1] + [2 * c for c in
                                       compose(list(w), phi)])))
    for w in itertools.product((-1, 0, 1), repeat=6):
        if w[4] == 0 and w[5] == 0:
            continue
        pull.add(tuple(trim([1] + [2 * c for c in
                                   compose(list(w), [0, 0, 0, 1])])))
    arms['PULL'] = pull
    a79 = set()
    for a in (7, 9):
        for w in itertools.product((-1, 0, 1), repeat=8):
            a79.add(tuple(trim([a] + [2 * c for c in w])))
    arms['A79'] = a79
    a3d8 = set()
    for w in itertools.product((-1, 0, 1), repeat=9):
        if w[8] != 0:
            a3d8.add(tuple(trim([3] + [2 * c for c in w])))
    arms['A3D8'] = a3d8
    union = set().union(*arms.values())
    # disjointness vs 239 union and 241 integer arms C5, T
    old239, _ = m239.v_space()
    c5 = {tuple(trim([5] + [2 * c for c in w]))
          for w in itertools.product((-1, 0, 1), repeat=8)}
    tarm = {tuple(trim([1] + list(w)))
            for w in itertools.product((-1, 0, 1), repeat=9)}
    # pullback compositions can collapse into the 239 space;
    # exclude every previously searched v explicitly
    excluded = union & (set(old239) | c5 | tarm)
    union -= excluded
    assert all(v[0] % 2 == 1 for v in union)
    counts = {k: len(s) for k, s in arms.items()}
    counts['excluded_old'] = len(excluded)
    counts['union'] = len(union)
    counts['overlap_raw_minus_union'] = sum(counts[k] for k in arms) \
        - len(union)
    return sorted(union), counts


def gp_factor_chunk(vs, offset):
    vecs = ',\n'.join('[' + ','.join(str(c) for c in v) + ']'
                       for v in vs)
    script = f"""
default(parisize,"100M");
main()={{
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
      print("GRP|",{offset}+idx-1);
      for(i=1,matsize(fac)[1],
        print("FAC|",{offset}+idx-1,"|",fac[i,2],"|",
              Vecrev(fac[i,1])));
    );
  );
  print("COUNT|",tested,"|",nontriv);
  print("RESULTGP solve121 done");
}}
main();
quit;
"""
    with tempfile.NamedTemporaryFile('w', suffix='.gp',
                                     delete=False) as fh:
        fh.write(script)
        path = fh.name
    try:
        proc = subprocess.run([GP, '-q', path], capture_output=True,
                              text=True, stdin=subprocess.DEVNULL,
                              timeout=240)
    finally:
        os.unlink(path)
    assert 'RESULTGP solve121 done' in proc.stdout, \
        proc.stdout[-2000:] + proc.stderr[-1000:]
    groups, count = {}, None
    for line in proc.stdout.splitlines():
        p = line.split('|')
        if p[0] == 'GRP':
            groups[int(p[1])] = []
        elif p[0] == 'FAC':
            coeffs = [int(x) for x in p[3].strip().strip('[]')
                      .split(',') if x.strip()]
            groups[int(p[1])].append((coeffs, int(p[2])))
        elif p[0] == 'COUNT':
            count = (int(p[1]), int(p[2]))
    assert count is not None and count[0] == len(vs), count
    return groups, count


def main():
    shard = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    nshards = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    assert 0 <= shard < nshards
    vs_all, counts = v_space()
    vs = vs_all[shard::nshards]     # stride: balances arms/triviality
    log(f'v space counts={counts} shard={shard}/{nshards} '
        f'shard_size={len(vs)} disjoint_239_241C5T=1')
    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert divides(u14, [1, 0, 2, 0, 2], 19)
    assert not divides(u14, [2, 0, 2, 0, 2], 19)
    assert divides(c33.CRACK20[0], c33.CRACK20[1], 19)

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    phis = m239.annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    func = m239.functional_of_phi(sl, phis[0])
    for loc in base_local:
        assert sum(x * y for x, y in zip(func, loc)) % 2 == 0
    fast = m239.FastLocal(sl)
    # controls: known hits score phi=0 by direct computation
    for u in (u14, c33.CRACK20[0]):
        loc = fast.coords(m239.beta_of_u_int(sl, u))
        assert sum(x * y for x, y in zip(func, loc)) % 2 == 0
    log('self_test phi=c5+c6 base_phi0=1 known_hits_phi0=1 '
        'mutation_killed=1')

    groups, tested, nontriv = {}, 0, 0
    for s in range(0, len(vs), 4000):
        g, c = gp_factor_chunk(vs[s:s + 4000], s)
        groups.update(g)
        tested += c[0]
        nontriv += c[1]
        log(f'gp chunk {s}..{s + c[0] - 1} nontriv_cum={nontriv}')
    assert tested == len(vs)

    known_u = {tuple([0, 1]), tuple(u14), tuple(c33.CRACK20[0])}
    for d in oc.orbit_families(19):
        known_u.add(tuple(oc.cyclo(d)))
    distinct, big_groups, rel_checked = {}, [], 0
    for idx, facs in sorted(groups.items()):
        v = list(vs[idx])
        assert sum((len(u) - 1) * e for u, e in facs) == 37
        big = [(u, e) for u, e in facs if len(u) - 1 > 18]
        assert len(big) <= 1 and all(e == 1 for _, e in big)
        phi_sum = 0
        for u, e in facs:
            if len(u) - 1 > 18:
                continue
            key = tuple(u)
            if key not in distinct:
                assert divides(u, v, 19), (u, v)
                if key in known_u:
                    pv = 0
                else:
                    loc = fast.coords(m239.beta_of_u_int(sl, u))
                    pv = sum(x * y for x, y in zip(func, loc)) % 2
                distinct[key] = (v, pv)
            if e % 2:
                phi_sum ^= distinct[key][1]
        if big:
            u_big = big[0][0]
            key = tuple(u_big)
            if key not in distinct:
                assert divides(u_big, v, 19), (u_big, v)
                distinct[key] = (v, phi_sum)
            else:
                assert distinct[key][1] == phi_sum, (u_big,)
            big_groups.append((v, u_big, phi_sum))
        else:
            assert phi_sum == 0, (v, phi_sum)
            rel_checked += 1
    sample = sorted(distinct)[:20] + \
        [tuple(u) for _, u, _ in big_groups[:10]]
    for key in sample:
        v, pv = distinct[key]
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(key))])
        assert ker is not None, (key, 'outside kernel')
        assert pv == (ker[4] + ker[5]) % 2, (key, pv, ker)
    log(f'scored distinct_u={len(distinct)} rel_checked={rel_checked} '
        f'big_groups={len(big_groups)} sample_direct_ok={len(sample)}')

    raising = [(u, v) for u, (v, pv) in distinct.items() if pv]
    hits = []
    for u, v in raising:
        assert divides(list(u), v, 19)
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(u))])
        assert ker is not None and (ker[4] + ker[5]) % 2 == 1
        hits.append((u, v_mod_u(v, list(u)), ker))
        print(f'HIT u={list(u)} v={v_mod_u(v, list(u))} '
              f'kernel_coords={ker} phi=1', flush=True)
    span_after = oc.f2_rank(base_kernel + [h[2] for h in hits]) \
        if hits else 5
    degs = {}
    for u in distinct:
        degs[len(u) - 1] = degs.get(len(u) - 1, 0) + 1
    log(f'factor_deg_hist={sorted(degs.items())}')
    print(f'RESULT solve121_c19 shard={shard}/{nshards} '
          f'union={counts["union"]} shard_size={len(vs)} '
          f'DENSE={counts["DENSE"]} PULL={counts["PULL"]} '
          f'A79={counts["A79"]} A3D8={counts["A3D8"]} '
          f'tested={tested} nontrivial={nontriv} '
          f'distinct_u={len(distinct)} raising={len(raising)} '
          f'span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
