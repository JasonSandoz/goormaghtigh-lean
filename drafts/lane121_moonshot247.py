#!/usr/bin/env python3
"""Moonshot247 -- Richelot/Goepel pair-partition (2^g)-isogeny descent screen.

C_t: X^2 = f_t(y) = 1+4y+...+4y^(2t-1), genus g=t-1.  Weierstrass
points W = roots of f_t plus infinity, |W| = 2t, infinity rational.
J[2] = even subsets of W modulo complement; Weil pairing
<S,T> = |S cap T| mod 2.

Mechanism: a partition of W into t pairs spans (the pairs themselves)
a maximal isotropic subgroup of J[2] (dim t-1 = g, disjoint pairs
pair to 0, only relation is sum of all pairs = W = 0).  Same for
(t-1) pairs + 2 singletons.  If Galois permutes the blocks, the
subgroup is Q-rational and gives a (2^g)-isogeny descent of
Richelot type (classical at g=2), i.e. the isogeny-Selmer-ratio
route of theories2/t13 candidate (i), bypassing delta_class.
t13 only checked f irreducible over Q for t=3..9 and called the
naive form dead; irreducibility does NOT kill a Galois-permuted
pair partition (transitive group preserving a block system), and
no moonshot <=246 tested it (grep Richelot/Goepel over
drafts/moonshot*.md, theories, theories2: only t13 candidate list).
Distinct from 245 (v=a/b divisor hunt), 246 (q-saturation),
234 (mod-2 Galois image), 231 (2-adic commutant).

Screen (necessary condition, exact): let tau be the involution of
the pairing (fixed-point-free, or 2 fixed points = singletons).
Frobenius sigma at a good prime ell preserves the partition iff
sigma*tau = tau*sigma.  Tau permutes sigma-cycles of equal length.
A self-mapped cycle of length L: tau acts as a rotation by k with
2k = 0 mod L.  L odd => k=0 => tau = id on that cycle.
  - fixed-point-free tau: impossible for any odd L, so odd-L cycles
    are paired by tau: count_L(sigma) even for all odd L.
  - 2-fixed tau: odd L>=3 self-mapped gives >=3 tau-fixed points,
    impossible, so count_L even for odd L>=3.  Tau-fixed set F,
    |F|=2, is sigma-stable: sigma fixes both points of F (two
    1-cycles) or swaps them (one 2-cycle); remaining 1-cycles are
    paired, so count_1 even.  (Infinity is a 1-cycle, so count_1>=1,
    hence count_1>=2 automatically when even.)
So BOTH types require: count_L(sigma on W) even for every odd L,
where sigma's cycle type = factor degrees of f_t mod ell plus one
extra 1-cycle (infinity).  Good ell: f_t separable mod ell
(no repeated factor), so Frobenius cycle type = factor degrees.

Pre-registered criterion: slices t in MAIN = 12,13,15,17,18,19
(246's slice set; C19 = t19).  LIVE iff some main slice passes the
screen at every good ell <= 500; KILLED iff every main slice has a
violating witness ell <= 500.  Kill scope: pair-partition Goepel
type only -- arbitrary maximal isotropic subgroups of J[2] and
other isogenies are not excluded.  Secondary exact check: f_t
irreducible over Q (PARI factor) for main slices, which kills
rational 2-torsion / rational theta characteristic (stable subset
S, |S|=t, infinity in S forces a rational factor of degree t-1)
but not the permuted partition.

Independent checks in-run:
  (a) brute force: all sigma fixing point 0 in S_6 and S_8, all
      tau of both types; (exists commuting tau) iff odd-cycle
      condition, asserted for every sigma.
  (b) synthetic positive/mutation: random tau + sigma in its
      centraliser passes; a single (2t-1)-cycle + infinity fails.
  (c) factor degrees mod ell cross-checked PARI vs sympy for
      ell in {7,11,13} at t=17,19.
No Lean, no commit, no Magma.
"""
import itertools
import os
import random
import subprocess
import sys
import time
from collections import Counter

GP = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
MAIN = [12, 13, 15, 17, 18, 19]
EXTRA = [10, 11, 14, 16]
BOUND = 500


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def odd_cycle_ok(cycle_lengths):
    c = Counter(cycle_lengths)
    return all(v % 2 == 0 for L, v in c.items() if L % 2 == 1)


def cycle_lengths(perm):
    seen = [False] * len(perm)
    out = []
    for i in range(len(perm)):
        if not seen[i]:
            j, L = i, 0
            while not seen[j]:
                seen[j] = True
                j = perm[j]
                L += 1
            out.append(L)
    return out


def taus(n, nfixed):
    """All involutions on range(n) with exactly nfixed fixed points."""
    if nfixed == n:
        yield tuple(range(n))
        return
    # choose fixed set, pair up the rest
    for fixed in itertools.combinations(range(n), nfixed):
        rest = [i for i in range(n) if i not in fixed]
        yield from _pairings(n, fixed, rest)


def _pairings(n, fixed, rest):
    if not rest:
        tau = list(range(n))
        yield tuple(tau)
        return
    a = rest[0]
    for k in range(1, len(rest)):
        b = rest[k]
        others = rest[1:k] + rest[k + 1:]
        for tau in _pairings(n, fixed, others):
            tau = list(tau)
            tau[a], tau[b] = b, a
            yield tuple(tau)


def compose(p, q):
    return tuple(p[q[i]] for i in range(len(p)))


def brute_check(n):
    """sigma fixes 0 (infinity). exists commuting tau (either type)
    iff odd-cycle condition.  Note: with sigma(0)=0, count_1>=1."""
    tau_list = list(taus(n, 0)) + list(taus(n, 2))
    checked = 0
    for rest in itertools.permutations(range(1, n)):
        sigma = (0,) + rest
        exists = any(compose(sigma, tau) == compose(tau, sigma)
                     for tau in tau_list)
        ok = odd_cycle_ok(cycle_lengths(sigma))
        assert exists == ok, (n, sigma, exists, ok)
        checked += 1
    return checked


def synthetic_check():
    rng = random.Random(247)
    for t in MAIN:
        n = 2 * t
        pts = list(range(1, n))
        rng.shuffle(pts)
        tau = list(range(n))
        # pair up points 1..n-1 plus 0 with pts[0]... need tau on all:
        # pair (0, pts[0]), then consecutive pairs of the rest
        pairs = [(0, pts[0])] + [(pts[i], pts[i + 1])
                                  for i in range(1, n - 1, 2)]
        assert len(pairs) == t
        for a, b in pairs:
            tau[a], tau[b] = b, a
        # sigma in centraliser: permute pairs, optionally flip each;
        # force sigma(0)=0 by fixing pair 0 and not flipping it
        order = list(range(1, t))
        rng.shuffle(order)
        order = [0] + order
        sigma = [0] * n
        for idx, pidx in enumerate(order):
            a, b = pairs[pidx]
            c, d = pairs[idx]
            flip = rng.random() < 0.5 and idx != 0
            sigma[a], sigma[b] = (d, c) if flip else (c, d)
        assert sigma[0] == 0
        assert compose(tuple(sigma), tuple(tau)) == \
            compose(tuple(tau), tuple(sigma))
        assert odd_cycle_ok(cycle_lengths(sigma)), (t, sigma)
        # mutation: one big cycle on roots + infinity fixed -> fails
        mut = [0] + list(range(2, n)) + [1]
        assert not odd_cycle_ok(cycle_lengths(mut))
    return len(MAIN)


def pari_factor_degrees(t, ells):
    """For each ell: (degrees with multiplicity, separable?) via PARI.
    Also factorisation over Q.  One gp process per slice."""
    f = "1+" + "+".join(f"4*x^{i}" for i in range(1, 2 * t))
    lines = [f"f={f};"]
    lines.append('print("Q ", matsize(factor(f))[1]);')
    for ell in ells:
        lines.append(
            f'{{F=factor(f*Mod(1,{ell})); '
            f'print("{ell} ", concat(vector(matsize(F)[1],i,'
            f'poldegree(lift(F[i,1]))), vector(matsize(F)[1],i,F[i,2])));}}')
    inp = "\n".join(lines) + "\n"
    out = subprocess.run([GP, "-q"], input=inp, capture_output=True,
                         text=True, timeout=600)
    assert out.returncode == 0, out.stderr
    res = {}
    q_nfactors = None
    for line in out.stdout.strip().splitlines():
        parts = line.split()
        if parts[0] == "Q":
            q_nfactors = int(parts[1])
            continue
        ell = int(parts[0])
        vec = line[line.index("[") + 1:line.index("]")]
        nums = [int(x) for x in vec.split(",") if x.strip()]
        degs, exps = nums[:len(nums) // 2], nums[len(nums) // 2:]
        assert len(degs) == len(exps)
        res[ell] = (degs, exps)
    assert q_nfactors is not None and len(res) == len(ells), out.stdout
    return q_nfactors, res


def sympy_degrees(t, ell):
    from sympy import Poly, symbols
    y = symbols("y")
    f = Poly(1 + sum(4 * y ** i for i in range(1, 2 * t)), y, modulus=ell)
    _, facs = f.factor_list()
    return sorted(g.degree() for g, e in facs for _ in range(e))


def main():
    t0 = time.time()
    n6 = brute_check(6)
    n8 = brute_check(8)
    print(f"brute S6 sigma_checked={n6} S8 sigma_checked={n8} "
          f"exists_tau_iff_odd_cycle_condition=1")
    nsyn = synthetic_check()
    print(f"synthetic centraliser_pass+mutation_fail slices={nsyn}")

    ells = [e for e in primes_upto(BOUND) if e != 2]  # f = 1 mod 2
    witnesses = {}
    for t in MAIN + EXTRA:
        qnf, res = pari_factor_degrees(t, ells)
        witness = None
        ngood = 0
        for ell in ells:
            degs, exps = res[ell]
            assert sum(d * e for d, e in zip(degs, exps)) == 2 * t - 1, \
                (t, ell, degs, exps)
            if any(e > 1 for e in exps):
                continue  # bad ell (ell | disc f), Frobenius undefined
            ngood += 1
            cycles = degs + [1]  # infinity
            if not odd_cycle_ok(cycles):
                witness = (ell, sorted(cycles, reverse=True))
                break
        witnesses[t] = witness
        print(f"t={t} genus={t-1} Q_factors={qnf} good_ell_scanned="
              f"{ngood} witness={witness}")
        sys.stdout.flush()

    # cross-check PARI vs sympy factor degrees
    for t in (17, 19):
        _, res = pari_factor_degrees(t, [7, 11, 13])
        for ell in (7, 11, 13):
            degs, exps = res[ell]
            pari = sorted(d for d, e in zip(degs, exps) for _ in range(e))
            assert pari == sympy_degrees(t, ell), (t, ell)
    print("crosscheck pari_vs_sympy t=17,19 ell=7,11,13 ok=1")

    killed = [t for t in MAIN if witnesses[t] is not None]
    verdict = "KILLED" if len(killed) == len(MAIN) else "LIVE"
    print(f"RESULT moonshot247 verdict={verdict} "
          f"main_killed={len(killed)}/{len(MAIN)} "
          f"witness_ell={ {t: witnesses[t][0] for t in MAIN if witnesses[t]} } "
          f"extra_killed={sum(1 for t in EXTRA if witnesses[t])}/{len(EXTRA)} "
          f"bound={BOUND} delta_paid=0 closes=0 grh=1")
    print(f"EXIT:0 elapsed={time.time()-t0:.1f}s")


if __name__ == "__main__":
    main()
