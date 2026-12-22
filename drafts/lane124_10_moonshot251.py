#!/usr/bin/env python3
"""Moonshot251 (lane124_10): reciprocal-model (infinity) v-first
divisor hunt at C19.

Distinctness: moonshots thru 250 killed/live list checked
(lane123_summary + titles 230-250). 239 v-first searched
v=1+2w / 3+2w with deg w<=8/7 (support at 0); 240 quadratic-field
v; 241 parity-flipped/ternary/half-integer deg<=9; 245 rational
v=a/b. None searches the reciprocal-model shape below.

Idea: C19: X^2=f(y)=1+4y+...+4y^37, genus 18, known span 5/6 in
computed (GRH-conditional) kernel, missing phi=c5+c6=1.
Reciprocal model z=1/y, W=X*z^19: W^2 = z*f*(z),
f*(z)=4+4z+...+4z^36+z^37 (exact identity asserted below).
Orbit divisors have v=1 in y-coords, i.e. v*=z^19 in reciprocal
coords: the natural small perturbation at infinity is
v* = z^19 + 2*z*w*(z), deg w*<=8, which pulls back to
v = 1 + 2w(y) with w supported in degrees 10..18 (dense ternary),
a space disjoint from 239/241 (support <=9) except w=0.
Arm B: v=3+2w, w ternary supported 11..18 (v*=3z^19+2z^2 w*).
Every irreducible factor u of v^2-f gives a rational divisor
class; scored by phi=c5+c6 via 239's exact annihilator functional
(imported machinery, validated vs full Slice coords on sample +
every hit). Pre-registered: LIVE iff >=1 raising factor (phi=1),
else KILLED for this space. delta_paid=0, closes=0 either way
unless hit, and even then iso/saturation/Coleman/delta owed.
"""
import itertools
import os
import random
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


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def pmul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)


def reciprocal_identity():
    # f(y)=1+4y+...+4y^37 ; f*(z)=z^37 f(1/z)=4+...+4z^36+z^37
    f = [1] + [4] * 37
    fstar = list(reversed(f))
    assert fstar == [4] * 37 + [1]
    # W=X z^19, z=1/y: W^2 = z^38 f(1/z) = z * f*(z), as Laurent
    # identity: z^38 f(1/z) coefficients (in z) = reversed f shifted
    lhs = [0] + fstar            # z*f*(z)
    rhs = list(reversed(f + [0]))  # z^38 f(1/z): coeff z^k = f_{38-k}
    # f padded to deg38 with 0: reversed gives [0,4,...,4,1] = z f*
    assert lhs == rhs, (lhs, rhs)
    # orbit v=1 pulls back: v* = z^19 * 1 = z^19;
    # v=1+2w, supp w in 10..18  <=>  v*=z^19+2 z^{19}w(1/z),
    # 19-deg range: z^{1}..z^{9} perturbation, i.e. v*=z^19+2z w*(z)
    for supp in range(10, 19):
        assert 1 <= 19 - supp <= 9
    return True


def v_space():
    arm_a, arm_b = set(), set()
    for w in itertools.product((-1, 0, 1), repeat=9):   # supp 10..18
        v = [1] + [0] * 9 + [2 * c for c in w]
        arm_a.add(tuple(trim(v)))
    for w in itertools.product((-1, 0, 1), repeat=8):   # supp 11..18
        v = [3] + [0] * 10 + [2 * c for c in w]
        arm_b.add(tuple(trim(v)))
    assert len(arm_a) == 3 ** 9 and len(arm_b) == 3 ** 8
    # disjoint from 239 (deg w<=8, i.e. v coeffs vanish above deg 8
    # except const 1/3 arms) and 241 (deg<=9): every nonconstant
    # member here has a nonzero coeff in deg>=10 or is 1/3 const,
    # and coeffs in deg 1..9 are all zero.
    for v in arm_a | arm_b:
        assert all(c == 0 for c in v[1:10]), v
    union = sorted(arm_a | arm_b)
    return union, dict(A=len(arm_a), B=len(arm_b), union=len(union))


def gp_factor19(vs):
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
              '\n  print("RESULTGP moonshot251 done");\n}\n'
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
    assert 'RESULTGP moonshot251 done' in proc.stdout, \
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
    assert reciprocal_identity()
    vs, counts = v_space()
    log(f'v space counts={counts} reciprocal_identity=1')
    # controls: v=1 in space, u=Phi37 | 1-f ; D14 external control
    assert (1,) in vs and (3,) in vs
    u37 = oc.cyclo(37)
    assert m239.divides(u37, [1], 19)
    u14 = [1, -1, 1, -1, 1, -1, 1]
    assert m239.divides(u14, [1, 0, 2, 0, 2], 19)
    assert not m239.divides(u14, [2, 0, 2, 0, 2], 19)

    sl, base_local, base_kernel = c33.build_base(19)
    phis = m239.annihilator(base_kernel, sl.ker_dim)
    assert phis == [[0, 0, 0, 0, 1, 1]], phis
    funcs = [m239.functional_of_phi(sl, phi) for phi in phis]
    fast = m239.FastLocal(sl)
    for a in funcs:
        for loc in base_local:
            assert sum(x * y for x, y in zip(a, loc)) % 2 == 0
    # phi(D14)=0, phi(Phi37)=0 via fast local
    for u in (u14, u37):
        loc = fast.coords(m239.beta_of_u_int(sl, u))
        assert sum(x * y for x, y in zip(funcs[0], loc)) % 2 == 0
    # validate fast vs full on random sample
    rng = random.Random(251)
    for _ in range(15):
        m = rng.randint(2, 18)
        u = [rng.randint(-3, 3) for _ in range(m)] + [1]
        if u[0] == 0:
            u[0] = 1
        beta = m239.beta_of_u_int(sl, u)
        loc_fast = fast.coords(beta)
        loc, ker = sl.coords_of_beta([Fraction(c) for c in beta])
        assert loc_fast == loc
        if ker is not None:
            assert sum(x * y for x, y in zip(funcs[0], loc)) % 2 == \
                sum(p * c for p, c in zip(phis[0], ker)) % 2
    log('self_test phi=c5+c6 base_span=5/6 controls=1 fast_eq_slice=1')

    groups, tested, nontriv = gp_factor19(vs)
    assert tested == len(vs)
    log(f'gp tested={tested} nontrivial={nontriv} groups={len(groups)}')

    g = 18
    known_u = {tuple([0, 1]), tuple(u14), tuple(c33.CRACK20[0])}
    for d in oc.orbit_families(19):
        known_u.add(tuple(oc.cyclo(d)))
    distinct, big_groups, rel_checked = {}, [], 0
    for idx, facs in sorted(groups.items()):
        v = list(vs[idx])
        # v^2-f = 4*(...) or (9-f) for arm B const 3: deg 37 always
        # (deg v<=18), GP constant factor has degree 0.
        assert sum((len(u) - 1) * e for u, e in facs) == 37, (v, facs)
        big = [(u, e) for u, e in facs if len(u) - 1 > g]
        assert len(big) <= 1 and all(e == 1 for _, e in big)
        phi_sum = 0
        for u, e in facs:
            if len(u) - 1 > g or len(u) == 1:
                continue
            key = tuple(u)
            if key not in distinct:
                assert u[-1] == 1, ('nonmonic factor', u, v)
                assert m239.divides(u, v, 19), (u, v)
                if key in known_u:
                    pv = 0
                else:
                    loc = fast.coords(m239.beta_of_u_int(sl, u))
                    pv = sum(x * y for x, y in zip(funcs[0], loc)) % 2
                distinct[key] = (v, pv)
            if e % 2:
                phi_sum ^= distinct[key][1]
        if big:
            u_big = big[0][0]
            key = tuple(u_big)
            if key not in distinct:
                assert u_big[-1] == 1
                assert m239.divides(u_big, v, 19)
                distinct[key] = (v, phi_sum)
            else:
                assert distinct[key][1] == phi_sum
            big_groups.append((v, u_big, phi_sum))
        else:
            assert phi_sum == 0, (v, phi_sum)
            rel_checked += 1

    sample = sorted(distinct)[:20] + [tuple(u) for _, u, _ in big_groups[:10]]
    for key in sample:
        v, pv = distinct[key]
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(key))])
        assert ker is not None
        assert pv == sum(p * c for p, c in zip(phis[0], ker)) % 2

    raising = [(u, v) for u, (v, pv) in distinct.items() if pv]
    hit_records = []
    for u, v in raising:
        assert m239.divides(list(u), v, 19)
        loc, ker = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, list(u))])
        assert ker is not None
        assert sum(p * c for p, c in zip(phis[0], ker)) % 2 == 1
        hit_records.append((u, m239.v_mod_u(v, list(u)), ker))
        print(f'HIT u={list(u)} v={m239.v_mod_u(v, list(u))} '
              f'kernel_coords={ker} phi=1', flush=True)
    span_after = oc.f2_rank(base_kernel + [h[2] for h in hit_records]) \
        if hit_records else oc.f2_rank(base_kernel)
    degs = {}
    for u in distinct:
        degs[len(u) - 1] = degs.get(len(u) - 1, 0) + 1
    log(f'distinct_u={len(distinct)} factor_deg_hist={sorted(degs.items())} '
        f'raising={len(raising)} rel_checked={rel_checked} '
        f'span=5/6->{span_after}/6')
    verdict = 'LIVE' if raising else 'KILLED'
    print(f'RESULT moonshot251 armA={counts["A"]} armB={counts["B"]} '
          f'union={counts["union"]} tested={tested} nontrivial={nontriv} '
          f'distinct_u={len(distinct)} raising={len(raising)} '
          f'span=5/6->{span_after}/6 verdict={verdict} '
          f'isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
