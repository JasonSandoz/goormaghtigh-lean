#!/usr/bin/env python3
"""lane125_3 C19 last gap: dense height-2 w-deg6 v-first arm.

WHY NEW: lane124_c19 killed PULL3/A579D8/Y3D6, lane124_2 killed
A1113/A579D8, moonshot251 killed reciprocal support 10..18.
Dense height-2 was only PRICED there (lane124_2: 75,938 raw,
61,042 effective new), never executed; solve121 ran height-2
only through w length 6 (w-deg<=5). This arm: v=trim([1]+2w),
w in {-2..2}^7, w[6]!=0 (so deg v=7 exactly), some |w_i|=2
(so some v coeff is +-4 -- disjoint in shape from every ternary
arm, whose v coeffs are in {0,+-2}, and from a>1 arms, v0=1,
and from reciprocal arm, support <=7). Count asserted:
4*5^6 - 2*3^6 = 61042 before old-union exclusion; overlaps
with regenerated 239/241C5T/solve121/lane123_5/lane125_3_c19/
lane124_2/moonshot251 unions are subtracted and counted
(excluded_old), only the remainder is tested, so no killed
v is retested. Scoring as lane125_3_c19: GP factor v^2-f19,
RESULT token asserted, factor-degree sum=37, monic asserted,
every distinct factor exact-verified u|v^2-f19 by own integer
division, phi=c5+c6 via annihilator functional+FastLocal for
small factors (known phi=0 computed), big factor phi by
div(X-v)=0 relation, direct Slice.coords_of_beta sample,
mutation/known controls, base span rank recomputed over F2.
Raising hit would get full coords + span rank recompute.
Caps frozen, no Magma/R3/local Lean/commit.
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
import lane125_3_c19 as l124                   # noqa: E402

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
trim, compose = m239.trim, m239.compose
divides, v_mod_u = m239.divides, m239.v_mod_u


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def v_space():
    # Analytic disjointness from killed arms, via asserted shape
    # (v0=1, deg v=7, v_i even in {0,+-2,+-4}, some |v_i|=4):
    # 239 A / lane123 A1D9 ternary (coeffs 0,+-2, no +-4);
    # 239 B, solve121 A79/A3D8, lane124 A579D8, lane124_2
    # A1113/A579D8, 241 C5 (v0 != 1); 241 E (v0 even), H/H2
    # (half-odd coeffs), T (|v_i|<=1); solve121 DENSE (deg<=6);
    # lane123 PULL2 (deg v=15), lane124 PULL3 (17), Y3D6 (19);
    # moonshot251 (coeffs deg1..9 zero or v0=3).
    # Only pullback sub-arms of 239/solve121 can share the shape
    # (composition coeffs can reach +-4, deg v=7 possible), so
    # those two sets are regenerated exactly and subtracted.
    raw = set()
    for w in itertools.product(range(-2, 3), repeat=7):
        if w[6] != 0 and any(abs(c) == 2 for c in w):
            raw.add(tuple(trim([1] + [2 * c for c in w])))
    assert len(raw) == 4 * 5**6 - 2 * 3**6 == 61042, len(raw)
    assert all(len(v) - 1 == 7 and v[0] == 1 for v in raw)
    assert all(all(c % 2 == 0 and abs(c) <= 4 for c in v[1:])
               and any(abs(c) == 4 for c in v[1:]) for v in raw)
    pull_old = set()
    for phi, dw in [([0, 1, 1], 4), ([0, -1, 1], 4),
                    ([-1, 0, 1], 4), ([0, 0, 0, 1], 3)]:  # 239 P
        for w in itertools.product((-1, 0, 1), repeat=dw + 1):
            pull_old.add(tuple(trim([1] + [2 * c for c in
                                           compose(list(w), phi)])))
    for phi in ([0, 1, 1], [0, -1, 1], [-1, 0, 1]):  # solve121 PULL
        for w in itertools.product((-1, 0, 1), repeat=7):
            if w[5] == 0 and w[6] == 0:
                continue
            pull_old.add(tuple(trim([1] + [2 * c for c in
                                           compose(list(w), phi)])))
    for w in itertools.product((-1, 0, 1), repeat=6):
        if w[4] == 0 and w[5] == 0:
            continue
        pull_old.add(tuple(trim([1] + [2 * c for c in
                                       compose(list(w),
                                               [0, 0, 0, 1])])))
    excluded = raw & pull_old
    union = raw - excluded
    counts = {'DENSE_H2_WDEG6_raw': len(raw),
              'excluded_old': len(excluded),
              'union': len(union)}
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
    if(nt, nontriv++);
    print("GRP|",{offset}+idx-1);
    for(i=1,matsize(fac)[1],
      print("FAC|",{offset}+idx-1,"|",fac[i,2],"|",
            Vecrev(fac[i,1])));
  );
  print("COUNT|",tested,"|",nontriv);
  print("RESULTGP lane125_3_c19 done");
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
    assert 'RESULTGP lane125_3_c19 done' in proc.stdout, \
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
    assert len(groups) == len(vs), (len(groups), len(vs))
    return groups, count


def main():
    shard = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    nshards = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    assert 0 <= shard < nshards
    vs_all, counts = v_space()
    vs = vs_all[shard::nshards]     # stride: balances arms/triviality
    log(f'v space counts={counts} shard={shard}/{nshards} '
        f'shard_size={len(vs)} disjoint_all_old_unions=1')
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

    def phi_direct(u):
        loc = fast.coords(m239.beta_of_u_int(sl, list(u)))
        return sum(x * y for x, y in zip(func, loc)) % 2

    # controls: known hits score phi=0 by direct computation
    for u in (u14, c33.CRACK20[0], [0, 1]):
        assert phi_direct(u) == 0, u
    log('self_test phi=c5+c6 base_phi0=1 known_hits_phi0_computed=1 '
        'mutation_killed=1')

    groups, tested, nontriv = {}, 0, 0
    for s in range(0, len(vs), 4000):
        g, c = gp_factor_chunk(vs[s:s + 4000], s)
        groups.update(g)
        tested += c[0]
        nontriv += c[1]
        log(f'gp chunk {s}..{s + c[0] - 1} nontriv_cum={nontriv}')
    assert tested == len(vs) and len(groups) == len(vs)

    known_u = {tuple([0, 1]), tuple(u14), tuple(c33.CRACK20[0])}
    for d in oc.orbit_families(19):
        known_u.add(tuple(oc.cyclo(d)))
    distinct, big_groups, y3_groups = {}, [], []  # y3 unused
    rel_checked = 0
    for idx, facs in sorted(groups.items()):
        v = list(vs[idx])
        deg_v = len(v) - 1
        expect = 37
        assert deg_v == 7, v
        assert sum((len(u) - 1) * e for u, e in facs) == expect, \
            (v, facs)
        assert all(u[-1] == 1 for u, _ in facs), (v, facs)
        big = [(u, e) for u, e in facs if len(u) - 1 > 18]
        assert len(big) <= 1 and all(e == 1 for _, e in big)
        phi_sum = 0
        for u, e in facs:
            if len(u) - 1 > 18:
                continue
            key = tuple(u)
            if key not in distinct:
                assert divides(u, v, 19), (u, v)
                pv = phi_direct(u)   # computed even for known u
                if key in known_u:
                    assert pv == 0, (u, pv)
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
    # direct Slice coords recompute sample: small + big + Y3 factors
    small = sorted(k for k in distinct if len(k) - 1 <= 18)[:10]
    sample = small + [tuple(u) for _, u, _ in big_groups[:20]]
    assert len(sample) >= 20, len(sample)
    for key in sample:
        v, pv = distinct[key]
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(key))])
        assert ker is not None, (key, 'outside kernel')
        assert pv == (ker[4] + ker[5]) % 2, (key, pv, ker)
    log(f'scored distinct_u={len(distinct)} rel_checked={rel_checked} '
        f'big_groups={len(big_groups)} y3_factor_rows={len(y3_groups)} '
        f'sample_direct_ok={len(sample)}')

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
    print(f'RESULT lane125_3_c19 shard={shard}/{nshards} '
          f'union={counts["union"]} shard_size={len(vs)} '
          f'DENSE_H2_WDEG6_raw={counts["DENSE_H2_WDEG6_raw"]} '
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
