#!/usr/bin/env python3
"""Moonshot263: height-support dual v-first arm at C19.

Novel idea: every killed v-first arm trades support/degree at
BOUNDED height (ternary |v_i|<=2 sup2..6 wdeg11..17 lane128/129,
dense height-2 |v_i|<=4, moonshot239/241/245/251/252 all
|v_i|<=4 or v0!=1).  The dual corner -- minimal support,
large height -- is unsearched: v = 1 + 2c*y^k, k=1..18,
3<=|c|<=2000 (executed arm; first attempt
|c|<=10000 timed out EXIT:124 under shared load, no verdict), so w=c*y^k has support exactly 1 and
|v_k|>=6 (disjoint by height from every |v_i|<=4 arm, by
v0=1 from a>1 arms, by support from sup>=2 sparse arms;
|c|<=2 excluded precisely to keep disjointness crisp).
Count 18*2*1998 = 71928 v, asserted.  Pricing: GP bench
2000 factorisations of v^2-f19 in 1.93s (~1ms each) =>
~72s uncontended; cell CPU cap ~1.5 cores makes many
shards useless under parallel-lane load (10000 arm, 6
shards, EXIT:124 at 280s), so executed arm is |c|<=2000.
GP prints only nontrivial factorisations (any factor of
degree 2..18, any exponent >1, or >2 factors; generic shape
is y * irreducible-deg36, phi=0 by div(X-v)=0 relation).
Every printed factor is exact-verified u | v^2-f19 by own
integer division and scored phi=c5+c6 via annihilator
functional + FastLocal (known hits computed, not assumed);
big factor (deg>18) phi by the relation; direct
Slice.coords_of_beta recompute on every distinct small u
and on any raising hit (full coords + span rank before any
6/6 claim).  Base span 5/6, annihilator [[0,0,0,0,1,1]],
D0 phi=0 recomputed exact in-run; negative controls:
mutated v breaks u14 divisibility, mutated annihilator
[0,0,0,0,1,0] nonzero on a base row.
Kill criterion (pre-registered): raising=0 kills support-1
w, 3<=|c|<=2000 (executed arm; first attempt
|c|<=10000 timed out EXIT:124 under shared load, no verdict), k=1..18 as producer of the missing C19
generator; says nothing about |c|>2000, support>=2 at
large height, or k>=19 (deg v^2>=38 regime).  A raising hit
still owes saturation/Coleman/delta_class; closes=0 either
way, delta_paid=0, GRH=1, isoUsed=0, kerDimUpper=6.
No commit/push/dispatch, no local Lean, no Magma.
Usage: lane129_moonshot263.py [cmax] [nshards]  (smoke: 60 2)
"""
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
divides, v_mod_u = m239.divides, m239.v_mod_u
CMIN = 3


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def gp_shard(ks, cmax):
    klist = ','.join(str(k) for k in ks)
    script = f"""
default(parisize,"100M");
main()={{
  f=1+4*sum(i=1,37,y^i);
  tested=0; nontriv=0;
  foreach([{klist}],k,
    for(c=-{cmax},{cmax},
      if(abs(c)<{CMIN}, next);
      v=1+2*c*y^k;
      fac=factor(v^2-f);
      tested++;
      nt=0;
      for(i=1,matsize(fac)[1],
        d=poldegree(fac[i,1]);
        if((d>=2 && d<=18) || fac[i,2]>1, nt=1));
      if(matsize(fac)[1]>2, nt=1);
      if(nt, nontriv++);
      if(nt, print("GRP|",k,"|",c));
      for(i=1,matsize(fac)[1],
        if(nt, print("FAC|",k,"|",c,"|",fac[i,2],"|",Vecrev(fac[i,1]))));
    );
  );
  print("COUNT|",tested,"|",nontriv);
  print("RESULTGP moonshot263 done");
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
                              timeout=280)
    finally:
        os.unlink(path)
    assert 'RESULTGP moonshot263 done' in proc.stdout, \
        proc.stdout[-2000:] + proc.stderr[-1000:]
    groups, count = {}, None
    for line in proc.stdout.splitlines():
        p = line.split('|')
        if p[0] == 'GRP':
            groups[(int(p[1]), int(p[2]))] = []
        elif p[0] == 'FAC':
            coeffs = [int(x) for x in p[4].strip().strip('[]')
                      .split(',') if x.strip()]
            groups[(int(p[1]), int(p[2]))].append((coeffs, int(p[3])))
        elif p[0] == 'COUNT':
            count = (int(p[1]), int(p[2]))
    assert count is not None and count[1] == len(groups), count
    return groups, count


def main():
    cmax = int(sys.argv[1]) if len(sys.argv) > 1 else 2000
    nshards = int(sys.argv[2]) if len(sys.argv) > 2 else 2
    assert cmax >= CMIN and 1 <= nshards <= 18
    expect = 18 * 2 * (cmax - CMIN + 1)
    log(f'arm v=1+2c*y^k k=1..18 {CMIN}<=|c|<={cmax} '
        f'expect={expect} shards={nshards} disjoint_height>=6')

    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert divides(u14, [1, 0, 2, 0, 2], 19)
    assert not divides(u14, [2, 0, 2, 0, 2], 19)
    assert divides(c33.CRACK20[0], c33.CRACK20[1], 19)

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    phis = m239.annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    assert [1, 0, 1, 0, 0, 0] in [list(c) for c in base_kernel]
    log(f'D0_recompute base_kernel={base_kernel} '
        f'rank={oc.f2_rank(base_kernel)}/6 d0=[1,0,1,0,0,0] '
        f'phi_d0=0 annihilator={phis}')
    func = m239.functional_of_phi(sl, phis[0])
    for loc in base_local:
        assert sum(x * y for x, y in zip(func, loc)) % 2 == 0
    fast = m239.FastLocal(sl)

    def phi_direct(u):
        loc = fast.coords(m239.beta_of_u_int(sl, list(u)))
        return sum(x * y for x, y in zip(func, loc)) % 2

    for u in (u14, c33.CRACK20[0], [0, 1]):
        assert phi_direct(u) == 0, u
    mut_phi = [0, 0, 0, 0, 1, 0]
    assert any(sum(a * b for a, b in zip(mut_phi, row)) % 2
               for row in base_kernel), 'mutation not binding'
    log('negative_control known_hits_phi0_computed=1 '
        'mutation_killed=1 mutation_annihilator_binding=1')

    # launch GP shards in parallel via subprocess pool of gp_shard
    # (sequential here would waste the pricing; use threads, GP is
    # the CPU work and releases the GIL in subprocess wait)
    from concurrent.futures import ThreadPoolExecutor
    shard_ks = [[k for k in range(1, 19) if (k - 1) % nshards == s]
                for s in range(nshards)]
    groups, tested, nontriv = {}, 0, 0
    with ThreadPoolExecutor(max_workers=nshards) as ex:
        for g, c in ex.map(lambda ks: gp_shard(ks, cmax), shard_ks):
            groups.update(g)
            tested += c[0]
            nontriv += c[1]
    assert tested == expect, (tested, expect)
    assert nontriv == len(groups)
    log(f'gp done tested={tested} nontrivial={nontriv}')

    known_u = {tuple([0, 1]), tuple(u14), tuple(c33.CRACK20[0])}
    for d in oc.orbit_families(19):
        known_u.add(tuple(oc.cyclo(d)))
    distinct = {}
    for (k, c), facs in sorted(groups.items()):
        v = [0] * (k + 1)
        v[0] = 1
        v[k] = 2 * c
        assert sum((len(u) - 1) * e for u, e in facs) == 37, (k, c, facs)
        assert all(u[-1] == 1 for u, _ in facs), (k, c, facs)
        big = [(u, e) for u, e in facs if len(u) - 1 > 18]
        assert len(big) <= 1 and all(e == 1 for _, e in big)
        phi_sum = 0
        for u, e in facs:
            if len(u) - 1 > 18:
                continue
            key = tuple(u)
            if key not in distinct:
                assert divides(u, v, 19), (u, v)
                pv = phi_direct(u)
                if key in known_u:
                    assert pv == 0, (u, pv)
                distinct[key] = (v, pv)
            if e % 2:
                phi_sum ^= distinct[key][1]
        if big:
            key = tuple(big[0][0])
            if key not in distinct:
                assert divides(big[0][0], v, 19), (big[0][0], v)
                distinct[key] = (v, phi_sum)
            else:
                assert distinct[key][1] == phi_sum, key
        else:
            assert phi_sum == 0, (k, c, phi_sum)

    # direct coords recompute on every distinct small u
    small = sorted(u for u in distinct if len(u) - 1 <= 18)
    for key in small:
        v, pv = distinct[key]
        loc, ker = sl.coords_of_beta(
            [Fraction(x) for x in m239.beta_of_u_int(sl, list(key))])
        assert ker is not None, (key, 'outside kernel')
        assert pv == (ker[4] + ker[5]) % 2, (key, pv, ker)
    log(f'scored distinct_u={len(distinct)} small_u={len(small)} '
        f'direct_coords_ok={len(small)}')

    raising = [(u, v) for u, (v, pv) in distinct.items() if pv]
    hits = []
    for u, v in raising:
        assert divides(list(u), v, 19)
        loc, ker = sl.coords_of_beta(
            [Fraction(x) for x in m239.beta_of_u_int(sl, list(u))])
        assert ker is not None and (ker[4] + ker[5]) % 2 == 1
        hits.append((u, v_mod_u(v, list(u)), ker))
        print(f'HIT u={list(u)} v={v_mod_u(v, list(u))} '
              f'kernel_coords={ker} phi=1', flush=True)
    span_after = oc.f2_rank(base_kernel + [h[2] for h in hits]) \
        if hits else 5
    degs = {}
    for u in distinct:
        degs[len(u) - 1] = degs.get(len(u) - 1, 0) + 1
    log(f'nontriv_factor_deg_hist={sorted(degs.items())}')
    print(f'RESULT moonshot263 arm=monomial_v_sup1_height '
          f'k=1..18 c_abs={CMIN}..{cmax} tested={tested} '
          f'nontrivial={nontriv} distinct_u={len(distinct)} '
          f'raising={len(raising)} span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
