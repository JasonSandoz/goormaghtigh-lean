#!/usr/bin/env python3
"""lane122-7 independent verification of moonshot244 saturation claim.

Targeted recomputation only (no new moonshot): for every (slice, ell,
prime) listed in drafts/moonshot244.log, recompute the coordinate rows
from scratch in a fresh process, with checks stronger than the original:
  * exact u | v^2 - f_t over Z, u monic, deg v < deg u <= g,
    u squarefree over Q (separable mod 1000003; monic => a repeated
    factor over Z would stay repeated mod any prime);
  * #X(F_p) point-count cross-check of the PARI charpoly coefficient;
  * N * R = 0 for 3 random R in J(F_p) at EVERY counted prime
    (original: once per ell), plus associativity spot check;
  * H (ell-Sylow) regenerated with a DIFFERENT seed, certified
    |H| = ell^k, a_i = m*gamma_i in H;
  * controls at every prime: coords(ell*a_i)=0, coords(2*a_i)=
    2*coords(a_i), coords(a_i+a_j)=coords(a_i)+coords(a_j);
  * rank by span-closure of the columns in F_ell^R (independent of
    moonshot244.fell_rank, which is cross-checked against it).
Plus torsion pin the original skipped: for each slice and ell in
{3,5}, a good prime p != ell with ell not | #J(F_p) (then reduction
mod p, injective on prime-to-p torsion, gives J(Q)[ell] = 0, so
Gamma cap ell*J(Q) = ell*Gamma upgrades to saturation in J(Q)/tors
and, given rank equality, index prime to ell).

Cantor arithmetic and gp_N are imported from moonshot244 (audited in
the .md); everything else is recomputed here.
Usage: TMPDIR=~/workspace PYTHONDONTWRITEBYTECODE=1 \
  python3 drafts/lane122_moonshot244_verify.py
"""
import random
import sys
import time

sys.path.insert(0, "drafts")
import moonshot244 as M  # noqa: E402

# primes per (slice, ell) exactly as listed in moonshot244.log
USED = {
    "C13": {3: [7, 19], 5: [59, 67]},
    "t12": {3: [5, 17, 47, 53, 59, 61, 79],
            5: [11, 17, 23, 29, 79, 97, 109]},
    "t15": {3: [11, 19, 23, 37], 5: [19, 29, 37, 47, 71]},
    "t17": {3: [5, 19, 29, 31, 37, 47],
            5: [5, 61, 83, 107, 109, 139, 167]},
    "t18": {3: [13, 29, 31, 41, 43, 53, 59, 67, 71, 79, 83, 89],
            5: [17, 47, 53, 61, 79]},
}
EXPECT_RANK = {  # (slice, ell) -> rank claimed in moonshot244.md/log
    ("C13", 3): 2, ("C13", 5): 2,
    ("t12", 3): 7, ("t12", 5): 7,
    ("t15", 3): 5, ("t15", 5): 5,
    ("t17", 3): 5, ("t17", 5): 5,
    ("t18", 3): 11, ("t18", 5): 5,
}


def span_closure_rank(cols, ell):
    """Rank of columns over F_ell via |span| = ell^rank (no elimination)."""
    span = {tuple(0 for _ in cols[0])} if cols else {()}
    for c in cols:
        if c in span:
            continue
        new = set(span)
        cur = tuple(0 for _ in c)
        for _ in range(1, ell):
            cur = tuple((a + b) % ell for a, b in zip(cur, c))
            for v in span:
                new.add(tuple((a + b) % ell for a, b in zip(cur, v)))
        span = new
    r = 0
    while ell ** r < len(span):
        r += 1
    assert ell ** r == len(span)
    return r


def check_gens(name, t, gens):
    f_int = [1] + [4] * (2 * t - 1)
    for gname, u, v in gens:
        assert u[-1] == 1 and len(u) - 1 <= t - 1, (name, gname)
        # v may be unreduced (orbit family); class is (u, v mod u)
        num = M.mul_int(v, v)
        num = [(num[i] if i < len(num) else 0)
               - (f_int[i] if i < len(f_int) else 0)
               for i in range(max(len(num), len(f_int)))]
        while num and num[-1] == 0:
            num.pop()
        assert M.divmod_int(num, u)[1] == [], (name, gname, "u|v^2-f")
        p = 1000003
        um = M.trim(u, p)
        deriv = M.trim([i * um[i] for i in range(1, len(um))], p)
        assert len(M.xgcd(um, deriv, p)[0]) == 1, (name, gname, "sqfree")


def main():
    t0 = time.time()
    results = {}
    names = sys.argv[1:] or list(M.SLICES)
    for name in names:
        t, coleman_ell, gens = M.SLICES[name]
        s = len(gens)
        check_gens(name, t, gens)
        primes = sorted(set(USED[name][3]) | set(USED[name][5]))
        rows = {3: [], 5: []}
        for p in primes:
            got = M.gp_N(t, p)
            assert got is not None, (name, p, "claimed prime is bad")
            N, c = got
            J = M.Jac(t, p)
            squares = {y * y % p for y in range(p)}
            npts = 0
            for x in range(p):
                fv = sum(cf * pow(x, i, p)
                         for i, cf in enumerate(J.f)) % p
                npts += 2 if fv in squares and fv else (1 if fv == 0 else 0)
            assert npts == p + c, (name, p, "point count", npts, c)
            Ds = [M.reduce_gen(J, u, v) for _, u, v in gens]
            assert all(D is not None for D in Ds), (name, p, "u_nonsep")
            divs = J.rational_divisors()
            rng = random.Random(777000111 + 1000 * t + p)  # new seed
            for _ in range(3):
                R = J.rand_div(rng, divs)
                assert J.muln(R, N) == M.ZERO, (name, p, "N*R")
            A, B, Cc = (J.rand_div(rng, divs) for _ in range(3))
            assert J.add(J.add(A, B), Cc) == J.add(A, J.add(B, Cc))
            assert J.add(J.add(A, B), J.neg(B)) == A
            for ell in (3, 5):
                if p not in USED[name][ell]:
                    continue
                k, m = 0, N
                while m % ell == 0:
                    m //= ell
                    k += 1
                assert k >= 1, (name, p, ell, "ell does not divide N")
                H, trials = {M.ZERO}, 0
                while len(H) < ell ** k and trials < 600:
                    trials += 1
                    a = J.muln(J.rand_div(rng, divs), m)
                    if a in H:
                        continue
                    cur, new = M.ZERO, set(H)
                    while True:
                        cur = J.add(cur, a)
                        if cur in H:
                            break
                        for x in H:
                            new.add(J.add(cur, x))
                    H = new
                assert len(H) == ell ** k, (name, p, ell, "Hgen", len(H))
                a_list = [J.muln(D, m) for D in Ds]
                assert all(a in H for a in a_list), (name, p, ell)
                coords, r, lookup = M.quotient_coords(J, H, ell, a_list)
                for i in range(s):  # controls at every prime
                    assert lookup(J.muln(a_list[i], ell)) == (0,) * r
                    assert lookup(J.muln(a_list[i], 2)) == tuple(
                        2 * x % ell for x in coords[i])
                for i in range(s):
                    for j in range(s):
                        assert lookup(J.add(a_list[i], a_list[j])) == tuple(
                            (x + y) % ell
                            for x, y in zip(coords[i], coords[j]))
                rows[ell] += [[coords[i][j] for i in range(s)]
                              for j in range(r)]
                print(f"row {name} p={p} ell={ell} k={k} r={r} "
                      f"trials={trials} coords={coords}", flush=True)
        for ell in (3, 5):
            cols = [tuple(row[i] for row in rows[ell]) for i in range(s)]
            rank = span_closure_rank(cols, ell)
            assert rank == M.fell_rank(rows[ell], s, ell), (name, ell)
            results[(name, ell)] = rank
            print(f"stage {name} ell={ell} rank={rank}/{s} "
                  f"expect={EXPECT_RANK[(name, ell)]} "
                  f"match={int(rank == EXPECT_RANK[(name, ell)])}",
                  flush=True)
            assert rank == EXPECT_RANK[(name, ell)], (name, ell, rank)
        # torsion pin: good p != ell with ell not | #J(F_p)
        for ell in (3, 5):
            pin = None
            for p in (5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
                if p == ell:
                    continue
                got = M.gp_N(t, p)
                if got is not None and got[0] % ell != 0:
                    pin = p
                    break
            print(f"torsion {name} ell={ell} pin_p={pin} "
                  f"J(Q)[{ell}]=0:{int(pin is not None)}", flush=True)
            assert pin is not None, (name, ell, "no torsion pin")
    summ = " ".join(
        f"{n}:s{len(M.SLICES[n][2])},sat3={int(results[(n, 3)] == len(M.SLICES[n][2]))}"
        f",sat5={int(results[(n, 5)] == len(M.SLICES[n][2]))}"
        f",coleman_ell={M.SLICES[n][1]}"
        f",coleman_sat={int(results[(n, M.SLICES[n][1])] == len(M.SLICES[n][2]))}"
        for n in names)
    print(f"RESULT lane122_moonshot244_verify {summ} "
          f"t18_ell5_rank={results.get(('t18', 5), 'NA')}/11 "
          f"tors_ell_pinned=1 elapsed={time.time() - t0:.1f}s "
          f"delta_paid=0 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
