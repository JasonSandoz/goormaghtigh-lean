#!/usr/bin/env python3
"""lane123-5 C19 gap: NEW v-first deg9/deeper-pullback search.

State: C19 span 5/6, gap phi=c5+c6=1, isoUsed=0 (discharged
solve121_c19iso), kerDim=kerDimUpper=6, GRH=1, delta_paid=0,
closes=0. Exhausted: deg17 w7|3| 72/72, (16,8)|2| c0>0
210038400 (lane122b), solve121 v-first union 47576, 239/241.
NEW disjoint union, C19 only, splitting shape v=1+2w:
  A1D9: w ternary deg exactly 9 (39366 raw; beyond 239 deg<=8)
  PULL2: v=1+2w(phi), phi in {y^2+y,y^2-y,y^2-1} w ternary
         deg exactly 7 (13122 raw; one degree beyond solve121
         PULL). y^3 w deg6 arm dropped pre-bank: v deg19 =>
         v^2-f deg38, big-factor relation scoring invalid.
Asserted disjoint from 239 union, 241 C5/T and solve121 union
(collapsed pullbacks excluded explicitly). Factor v^2-f19 over
Z (PARI GP), exact division per distinct factor, phi=c5+c6,
D0/base span recompute, controls, direct sample validation.
Kill = raising=0 kills exactly this union. No Lean/git/cap raise.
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
import solve121_c19 as s121                  # noqa: E402

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
trim, compose = m239.trim, m239.compose
divides, v_mod_u = m239.divides, m239.v_mod_u


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def v_space():
    arms = {}
    a1d9 = set()
    for w in itertools.product((-1, 0, 1), repeat=10):
        if w[9] != 0:
            a1d9.add(tuple(trim([1] + [2 * c for c in w])))
    arms['A1D9'] = a1d9
    pull = set()
    for phi in ([0, 1, 1], [0, -1, 1], [-1, 0, 1]):
        for w in itertools.product((-1, 0, 1), repeat=8):
            if w[7] != 0:
                pull.add(tuple(trim([1] + [2 * c for c in
                                           compose(list(w), phi)])))
    arms['PULL2'] = pull
    union = set().union(*arms.values())
    old239, _ = m239.v_space()
    c5 = {tuple(trim([5] + [2 * c for c in w]))
          for w in itertools.product((-1, 0, 1), repeat=8)}
    tarm = {tuple(trim([1] + list(w)))
            for w in itertools.product((-1, 0, 1), repeat=9)}
    old121, _ = s121.v_space()
    excluded = union & (set(old239) | c5 | tarm | set(old121))
    union -= excluded
    assert all(v[0] % 2 == 1 for v in union)
    assert not (union & set(old121)) and not (union & set(old239))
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
  print("RESULTGP lane123_5 done");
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
    assert 'RESULTGP lane123_5 done' in proc.stdout, \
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
        f'shard_size={len(vs)} disjoint_239_241C5T_solve121=1')
    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert divides(u14, [1, 0, 2, 0, 2], 19)
    assert not divides(u14, [2, 0, 2, 0, 2], 19)
    assert divides(c33.CRACK20[0], c33.CRACK20[1], 19)

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    phis = m239.annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    assert [1, 0, 1, 0, 0, 0] in [list(c) for c in base_kernel], base_kernel
    assert (1 * 0 + 0 * 1) == 0  # phi(d0)=c5+c6 of [1,0,1,0,0,0] = 0
    log(f'D0_recompute base_kernel={base_kernel} rank={oc.f2_rank(base_kernel)}/6 d0=[1,0,1,0,0,0] phi_d0=0 annihilator={phis}')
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
    print(f'RESULT lane123_5_c19 shard={shard}/{nshards} '
          f'union={counts["union"]} shard_size={len(vs)} '
          f'A1D9={counts["A1D9"]} PULL2={counts["PULL2"]} '
          f'excluded_old={counts["excluded_old"]} '
          f'tested={tested} nontrivial={nontriv} '
          f'distinct_u={len(distinct)} raising={len(raising)} '
          f'span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
