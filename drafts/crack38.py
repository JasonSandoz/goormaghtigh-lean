#!/usr/bin/env python3
"""Moonshot crack38: C19 coeff-3 Mumford u weight8, deferred cells
(11,8) and (12,8) from crack35, via a compiled C root screen.

Context (2026-12-21): H2 open.  C19 span 5/6 is the remaining
gap-1 slice, missing functional c5+c6=1 (indices 4,5, isoUsed=1,
kerDimUpper=7, GRH labels whole) in the computed
GRH-conditional-ambient 2-Selmer kernel.  Dead at C19: ternary
u deg5..g exhaustive, sparse w<=4 |c|<=3 (crack20), coeff-2
deg5..12 w5..8 |2|-present (crack30, no hit), w9/w10 coeff-2
(crack32/34), coeff-3 deg5..12 w5..6 (crack33), coeff-3 w7
deg7..12 (crack37, 208,733,184 tested, 0 hits), coeff-3 w8
deg8..10 (crack35 executed cells).  crack35 deferred exactly
(11,8) 193,689,600 and (12,8) 532,646,400 under its 260s guard
at numpy rate 0.60-0.81M/s.  This slot staffs those two cells:
monic u, deg m=11..12, weight w=8 exactly, lower coeffs in
{-3,-2,-1,0,1,2,3}, c_0!=0, at least one |c_i|=3.  Disjoint
from every executed cell above by (m,w,|3|-present).

Method: (1) simple-bad-root screen, primes 5..101 (crack33
ROOT_PRIMES), implemented in embedded C (gcc -O3, compiled to
/tmp at run time) with early exit.  Screen is the STRONG form:
kill if u mod p has a simple root r with f_19(r) a nonzero
non-residue (multiple bad roots allowed).  Sound for separable
u | v^2-f_19 over Q, v rational: clearing denominators d,
u | (dv)^2-d^2 f in Z[y] (u monic); a simple root r mod p
forces (dv)(r)^2=d^2 f(r) mod p, impossible if p not | d
(non-residue times square), and if p | d then u | (dv)^2 mod p
forces even multiplicity at r, contradicting simple.  This is
strictly stronger than crack33/35's screen (which kept a row
with both a simple and a multiple bad root), so root-survivor
counts are not comparable to crack35's; tested counts are.
(2) Norm-QR screen primes 101..149 (crack19 batch determinant,
via crack33.norm_screen).  (3) Exact Norm + square test,
separability, crack19.reconstruct_v_exact, own exact division
u | v^2-f_19 asserted for every hit (crack35 code verbatim).
(4) Scoring vs C19 base D0+orbit+D14+crack20 (coords
[1,1,1,1,1,1], raising iff c5+c6=1); base span/functional
asserted, every hit printed u+v+coords (non-raising too).

Pricing: (11,8)=C(10,7)*(6^8-4^8)=120*1,614,080=193,689,600;
(12,8)=C(11,7)*1,614,080=330*1,614,080=532,646,400; total
726,336,000.  C screen runs in position-set chunks (10 sets =
16,140,800 candidates per chunk); before each chunk after the
first, project elapsed + 1.25*chunk/rate; chunks projected
past 570s are deferred and named in RESULT by (m, pos_index
range), never silently dropped.  argv `19 m pos_start pos_count`
reruns a chunk range alone, unguarded.

Self-tests: python strong-screen mirror vs brute simple-root
condition on random in-box rows; known C19 hits survive strong
screen + norm screen (D14, crack20, crack25 u); an evenly spaced
sample (<=64/chunk) of C survivor rows rechecked against
the python strong screen;
batch determinant vs exact norm random in-box rows; mutation
f_17+2y at Phi_11 norm 683 nonsquare; per-chunk tested count
asserted vs closed form.

Kill criterion (pre-registered): no raising hit in executed
chunks kills exactly the executed sub-box as producer of the
missing C19 generator; absence proves nothing about deferred
chunks, w>=9 with |3|, |c|>=4, deg13..g, or dense boxes.  A
raising hit still owes iso discharge (isoUsed=1) before any
cond2 row, independence in J(Q)(x)Q, saturation, Coleman
true-annihilator, delta_class.  delta_paid=0 closes=0 either
way, GRH labels whole.  Light only: C screen + numpy + exact
arithmetic; PARI only inside reconstruct_v_exact on
exact-norm passers.  No git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 480.6s): NO HIT AT ALL in the
full box -- both crack35-deferred cells executed, deferred=[];
C19 span stays 5/6, c5+c6=1 still missing; kill criterion met
for deg11..12 w8 with some |c|=3 (coeffs -3..3) as producer.
Totals: tested=726,336,000, root_survivors=46,495 (strong
screen), norm_survivors=75, exact_norm_pass=32, hits=0,
raising=0, ramified_square=24, ramified_other=8.  Per degree
(tested/root/norm/hits): m11 193689600/12333/15/0, m12 532646400/34162/60/0.  Base
span/functional asserted (D0+orbit+D14+crack20, all c5+c6=0,
isoUsed=1, kerDimUpper=7); per-chunk counts asserted vs
closed form; self-tests passed (known hits survive strong
screen, strong=brute, batch det=exact norm, mutation norm
683, sampled C survivors rechecked in python).  Coeff-3
deg<=12 is now dead through w8; remaining C19 producer
territory: w>=9 with |3| deg<=12, |c|>=4, deg13..g, dense
boxes.  iso/saturation/Coleman/delta_class still owed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack38 c19_deg11_12_w8_abs3_present=1
full_box=726336000 deferred=[] tested=726336000
root_survivors=46495 norm_survivors=75 exact_norm_pass=32
hits=0 raising_hits=0 ramified_square=24 ramified_other=8
t19_span=5/6->5/6 kill_executed_subbox_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: (1) crack35 deferred these cells at numpy
0.60-0.81M/s; embedded C strong screen ran 0.87-2.35M/s per
chunk under swarm contention and finished the full 726M box
in 480.6s -- for w>=9 coeff-3 cells, price the C screen, not
numpy.  (2) First full run was killed by its own verification:
rechecking every C survivor against the pure-python screen
cost ~50s/chunk, dwarfing the C screen; sampled recheck
(<=64/chunk) plus shape/count asserts is the right guard.
(3) Strong screen (simple bad root kills even with a multiple
bad root elsewhere) is sound by denominator clearing and
strictly stronger than crack33/35; root-survivor counts are
not comparable across the two screens.
"""
import itertools
import os
import subprocess
import sys
import time
from fractions import Fraction
from math import comb

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import crack33 as c33                       # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

W = 8
CELLS = [(11, 8), (12, 8)]
CHUNK_SETS = 10
TIME_BUDGET = 570.0
box_count = c33.box_count

C_SRC = r"""
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int primes[] = {5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97,101};
#define NP 24
static int bad[NP][101], nbad[NP];
static int powm[NP][13][101], dpowm[NP][13][101];
static int ipowmod(int r,int e,int p){int a=1;while(e--){a=a*r%p;}return a;}
static signed char cf[1679616][8];
static int alive[1679616];
static int slow_[1296][101], shigh[1296][101];
int main(int argc,char**argv){
  int m=atoi(argv[1]), start=atoi(argv[2]), count=atoi(argv[3]);
  for(int pi=0;pi<NP;pi++){int p=primes[pi];nbad[pi]=0;
    for(int r=0;r<p;r++){
      int s=0; for(int i=0;i<38;i++) s=(s+ipowmod(r,i,p))%p;
      int fv=((4*s-3)%p+p)%p;
      if(fv!=0 && ipowmod(fv,(p-1)/2,p)!=1) bad[pi][nbad[pi]++]=r;
    }
    for(int i=0;i<=m;i++) for(int k=0;k<nbad[pi];k++){int r=bad[pi][k];
      powm[pi][i][k]=ipowmod(r,i,p);
      dpowm[pi][i][k]= i? (i*ipowmod(r,i-1,p))%p : 0;
    }
  }
  static const int vals[6]={-3,-2,-1,1,2,3};
  int ncand=0;
  for(long code=0;code<1679616L;code++){
    long x=code; int has3=0;
    for(int j=0;j<8;j++){cf[code][j]=vals[x%6]; if(cf[code][j]==3||cf[code][j]==-3)has3=1; x/=6;}
    if(has3) alive[ncand++]=(int)code;
  }
  long setidx=-1, tested=0, surv=0;
  int idx[8]; idx[0]=0;
  for(int a=1;a<m;a++)for(int b=a+1;b<m;b++)for(int c=b+1;c<m;c++)
  for(int d=c+1;d<m;d++)for(int e=d+1;e<m;e++)for(int f=e+1;f<m;f++)
  for(int g=f+1;g<m;g++){
    setidx++;
    if(setidx<start) continue;
    if(setidx>=start+count) goto done;
    idx[1]=a;idx[2]=b;idx[3]=c;idx[4]=d;idx[5]=e;idx[6]=f;idx[7]=g;
    tested+=ncand;
    static int cur[1679616];
    memcpy(cur,alive,ncand*sizeof(int));
    int ncur=ncand;
    for(int pi=0;pi<NP && ncur>0;pi++){int p=primes[pi], nb=nbad[pi];
      for(int t=0;t<1296;t++){
        long x=t; int c4[4];
        for(int j=0;j<4;j++){c4[j]=vals[x%6];x/=6;}
        for(int k=0;k<nb;k++){
          int s=0; for(int j=0;j<4;j++) s+=c4[j]*powm[pi][idx[j]][k];
          slow_[t][k]=s;
          s=0; for(int j=0;j<4;j++) s+=c4[j]*powm[pi][idx[j+4]][k];
          shigh[t][k]=s;
        }
      }
      int nnext=0;
      for(int i=0;i<ncur;i++){int code=cur[i];
        int lo=code%1296, hi=code/1296, alive1=1;
        for(int k=0;k<nb;k++){
          int v=powm[pi][m][k]+slow_[lo][k]+shigh[hi][k];
          if(((v%p)+p)%p!=0) continue;
          int dv=dpowm[pi][m][k];
          for(int j=0;j<8;j++) dv+=cf[code][j]*dpowm[pi][idx[j]][k];
          if(((dv%p)+p)%p!=0){alive1=0;break;}
        }
        if(alive1) cur[nnext++]=code;
      }
      ncur=nnext;
    }
    for(int i=0;i<ncur;i++){int code=cur[i]; surv++;
      int dense[12]={0};
      for(int j=0;j<8;j++) dense[idx[j]]=cf[code][j];
      for(int t=0;t<m;t++) printf("%d%c",dense[t], t+1<m?' ':'\n');
    }
  }
  done:
  fprintf(stderr,"tested=%ld survivors=%ld\n",tested,surv);
  return 0;
}
"""


def strong_pass(row, primes):
    """Python mirror of the C screen on a dense lower-coeff row."""
    m = len(row)
    u = list(map(int, row)) + [1]
    for p in primes:
        for r in c33.bad_residues(19, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(u)) % p == 0:
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(u) if i) % p != 0:
                    return False
    return True


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    counts = {m: box_count(m, W) for m, _ in CELLS}
    assert counts == {11: 193689600, 12: 532646400}, counts
    nsets = {m: comb(m - 1, W - 1) for m, _ in CELLS}
    assert nsets == {11: 120, 12: 330}, nsets
    per_set = 6 ** W - 4 ** W
    assert per_set == 1614080
    print(f'price cells={counts} total={sum(counts.values())} '
          f'position_sets={nsets} per_set={per_set}', flush=True)

    # chunks: (m, pos_start, pos_count)
    if len(sys.argv) == 5:
        t, m, ps, pc = (int(a) for a in sys.argv[1:])
        assert t == 19 and m in counts and 0 <= ps < nsets[m] \
            and 1 <= pc and ps + pc <= nsets[m]
        chunks = [(m, ps, pc)]
        guarded = False
    else:
        assert len(sys.argv) == 1, sys.argv
        chunks = []
        for m, _ in CELLS:
            for ps in range(0, nsets[m], CHUNK_SETS):
                chunks.append((m, ps, min(CHUNK_SETS, nsets[m] - ps)))
        guarded = True

    # compile C screen
    cpath = '/tmp/crack38_screen.c'
    bpath = '/tmp/crack38_screen'
    with open(cpath, 'w') as fh:
        fh.write(C_SRC)
    subprocess.run(['gcc', '-O3', '-march=native', '-o', bpath, cpath],
                   check=True)
    print(f'compiled C screen elapsed={time.time() - t0:.1f}s',
          flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    # self-tests
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        assert strong_pass(u[:-1], c33.ROOT_PRIMES), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.norm_screen(19, row)) == 1, u
    A8 = c33.assignments(W)
    assert len(A8) == per_set
    for m in (11, 12):
        for _ in range(30):
            pos = sorted(rng.choice(np.arange(1, m), size=W - 1,
                                    replace=False))
            row = np.zeros(m, dtype=np.int8)
            row[[0] + list(pos)] = A8[rng.integers(len(A8))]
            # strong_pass must agree with brute simple-root check
            expect = True
            u = list(map(int, row)) + [1]
            for p in c33.ROOT_PRIMES:
                for r in c33.bad_residues(19, p):
                    if sum(c * pow(r, i, p)
                           for i, c in enumerate(u)) % p == 0 and \
                       sum(i * c * pow(r, i - 1, p)
                           for i, c in enumerate(u) if i) % p != 0:
                        expect = False
            assert strong_pass(row, c33.ROOT_PRIMES) == expect
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=W - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(19, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(
                    remainder_mod_monic(19, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test known_hits_survive_strong=1 strong_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    rate = None
    for m, ps, pc in chunks:
        expect = pc * per_set
        if guarded and rate:
            proj = (time.time() - t0) + 1.25 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((m, ps, pc))
                print(f'  DEFER m={m} pos={ps}..{ps + pc - 1} '
                      f'count={expect} projected={proj:.0f}s '
                      f'budget={TIME_BUDGET:.0f}s', flush=True)
                continue
        cell_t0 = time.time()
        out = subprocess.run([bpath, str(m), str(ps), str(pc)],
                             capture_output=True, text=True, check=True)
        meta = dict(kv.split('=') for kv in out.stderr.split())
        seen, root_len = int(meta['tested']), int(meta['survivors'])
        assert seen == expect, (m, ps, seen, expect)
        rows = [list(map(int, ln.split()))
                for ln in out.stdout.splitlines() if ln.strip()]
        assert len(rows) == root_len, (len(rows), root_len)
        for row in rows:
            assert len(row) == m and row[0] != 0
            assert sum(1 for c in row if c) == W
            assert any(abs(c) == 3 for c in row)
        # C-vs-python screen agreement on an evenly spaced sample
        # (full recheck of ~1k survivors/chunk in pure python was
        # the bottleneck, ~50s/chunk under contention)
        if rows:
            step = max(1, len(rows) // 64)
            for row in rows[::step][:64]:
                assert strong_pass(row, c33.ROOT_PRIMES), row
        coeffs = (np.array(rows, dtype=np.int8) if rows
                  else np.empty((0, m), dtype=np.int8))
        coeffs = c33.norm_screen(19, coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            u = list(map(int, row)) + [1]
            wpoly = remainder_mod_monic(19, u)
            if all(x == 0 for x in wpoly):
                ramified.append(u)
                continue
            nrm = norm_in_algebra(wpoly, u)
            if nrm == 0:
                ramified.append(u)
                continue
            if is_square_int(nrm) is None:
                continue
            tot['norm_pass'] += 1
            from sympy import Poly, symbols, gcd as poly_gcd
            from sympy import factor_list
            y = symbols('y')
            up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
            if poly_gcd(up, up.diff()).degree() > 0:
                fac = factor_list(up.as_expr())[1]
                if all(e % 2 == 0 for _, e in fac):
                    _, kernel = sl.coords_of_beta(
                        sl.beta_of_u([Fraction(c) for c in u]))
                    assert kernel is None or cfg['gap'](kernel) == 0, \
                        (u, kernel)
                    ramified_square += 1
                else:
                    ramified.append(u)
                continue
            for v in crack19.reconstruct_v_exact(19, u, wpoly):
                assert c33.verify_hit(19, u, v), (u, v)
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else cfg['gap'](kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == cfg['ker']), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit m={m} w={W} u={u} v={v} '
                      f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                      f'new_span={new_span}/{cfg["ker"]}', flush=True)
        executed.append((m, ps, pc))
        rate = seen / max(time.time() - cell_t0, 1e-9)
        print(f'  chunk m={m} pos={ps}..{ps + pc - 1} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'rate={rate:.0f}/s elapsed={time.time() - t0:.1f}s',
              flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack38 c19_deg11_12_w8_abs3_present=1 '
          f'full_box={sum(counts.values())} executed={executed} '
          f'deferred={deferred} tested={tot["tested"]} '
          f'root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_executed_subbox_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: crack35 deferred (11,8)/(12,8) at numpy '
          'rate; embedded C strong screen (simple bad root kills '
          'even with a multiple bad root elsewhere -- sound by '
          'denominator clearing, strictly stronger than crack33/35) '
          'with position-set chunk guard, deferred chunks named in '
          'RESULT with rerun argv `19 m pos_start pos_count`, never '
          'silently dropped; root-survivor counts not comparable to '
          'crack35 weak screen; u+v+coords recorded for non-raising '
          'hits; raising hit still iso-gated (C19 isoUsed=1) plus '
          'saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
