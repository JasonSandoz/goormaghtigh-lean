#!/usr/bin/env python3
"""lane123-4 t18 ell=5 saturation scan, primes 131<=p<=400 (frozen cap).

Continuation priced in moonshot244.md / lane122_moonshot244_verify.md:
t18 basis-only Gamma (11 gens, moonshot244.SLICES), ell=5 rank 5/11
at p=[17,47,53,61,79] (rows verbatim from
lane122_moonshot244_verify_t18.log, embedded below, rank re-derived).
Scan p=131..400 for further rows of Gamma/5Gamma -> J(F_p)/5J(F_p);
rank 11/11 proves Gamma cap 5J(Q) = 5Gamma (reduction argument,
moonshot244), else exact kernel dim/basis of all rows bounds what
remains. Caps frozen: p<=400, KCAP[5]=5, parisize 256MB, GP timeout
300s/prime, H-gen trials <=600 (failure = skip). No F_{p^5} arm.

Exact checks per hit prime (lane122 verifier strength): point-count
cross-check of charpoly coeff, N*R=0 x3 random R, assoc/inverse spot
checks, H certified |H|=5^k, coords controls (5a, 2a, a_i+a_j all
i,j), exact u|v^2-f over Z + u squarefree for gens. Rank by exact elimination
(fell_rank vs RREF kernel dim; span closure only at rank<=6). Cantor arithmetic
and gp_N imported from moonshot244 (audited lane122).

Usage: PYTHONDONTWRITEBYTECODE=1 timeout 2400 python3 -u \
  drafts/lane123_4_t18sat.py [--workers 3]
"""
import random
import sys
import time
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, "drafts")
import moonshot244 as M  # noqa: E402

ELL = 5
PMIN, PMAX = 131, 400          # frozen cap
KCAP = M.KCAP[ELL]             # 5, moonshot244.py:65
TRIALS_CAP = 600               # lane122 verifier
DEADLINE_S = 2100              # stop launching batches after this
# Resume after OOM kill (SHELL_EXIT:137) in batch 281/283/293 of the
# first run: verified progress below is verbatim from
# lane123_4_t18sat.log (hits with coords, misses, rank 10/11).
# First run scanned GP primes 131..277 (179 bad), rank 5->10.
PRIOR_HITS = {
    157: [(3,), (0,), (1,), (0,), (0,), (1,), (1,), (3,), (1,), (1,), (4,)],
    181: [(1,), (0,), (0,), (4,), (2,), (1,), (4,), (4,), (0,), (3,), (2,)],
    197: [(1,), (0,), (0,), (3,), (4,), (0,), (2,), (1,), (2,), (1,), (1,)],
    199: [(0,), (2,), (1,), (2,), (3,), (0,), (3,), (0,), (4,), (2,), (2,)],
    263: [(3,), (3,), (0,), (2,), (4,), (2,), (3,), (3,), (0,), (2,), (4,)],
}
PRIOR_SCANNED = [131, 137, 139, 149, 151, 157, 163, 167, 173, 181,
                 191, 193, 197, 199, 211, 223, 227, 229, 233, 239,
                 241, 251, 257, 263, 269, 271, 277]
RESUME_FROM = 281

# baseline ell=5 rows verbatim, lane122_moonshot244_verify_t18.log
BASELINE = {
    17: [(1,), (2,), (1,), (0,), (1,), (2,), (4,), (1,), (0,), (1,), (0,)],
    47: [(1,), (3,), (4,), (4,), (0,), (1,), (1,), (1,), (1,), (1,), (3,)],
    53: [(0,), (0,), (1,), (1,), (3,), (0,), (3,), (4,), (1,), (0,), (2,)],
    61: [(1,), (3,), (3,), (4,), (1,), (4,), (2,), (0,), (1,), (2,), (0,)],
    79: [(3,), (0,), (0,), (1,), (0,), (3,), (0,), (1,), (1,), (4,), (0,)],
}


def primes_in(lo, hi):
    sieve = [True] * (hi + 1)
    out = []
    for i in range(2, hi + 1):
        if sieve[i]:
            if i >= lo:
                out.append(i)
            for j in range(i * i, hi + 1, i):
                sieve[j] = False
    return out


def span_closure_rank(cols, ell):
    span = {tuple(0 for _ in cols[0])} if cols else {()}
    for c in cols:
        if c in span:
            continue
        new, cur = set(span), tuple(0 for _ in c)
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


def rank_of(rows, s):
    # Exact elimination twice: moonshot244.fell_rank (forward pivot
    # basis) cross-checked against s - dim kernel (RREF nullspace,
    # kernel_basis asserts orthogonality to every row).
    # NOTE: span-closure rank (lane122 verifier) enumerates
    # 5^rank column-span elements: fine at rank<=6, OOM at rank
    # 10-11 (5^10..5^11 tuples) -- that was run 1's SHELL_EXIT:137
    # after rank reached 10/11 at p=263, on the next hit's rank
    # recomputation. span_closure_rank retained only as a bounded
    # check at baseline rank 5 (5^5=3125).
    r = M.fell_rank(rows, s, ELL)
    assert r == s - len(kernel_basis(rows, s)), (r, rows)
    if r <= 6:
        cols = [tuple(row[i] for row in rows) for i in range(s)]
        assert span_closure_rank(cols, ELL) == r
    return r


def kernel_basis(rows, s):
    """Exact nullspace basis over F_ELL of rows (each len s)."""
    mat = [[x % ELL for x in row] for row in rows]
    pivots, r = [], 0
    for c in range(s):
        piv = next((i for i in range(r, len(mat)) if mat[i][c]), None)
        if piv is None:
            continue
        mat[r], mat[piv] = mat[piv], mat[r]
        inv = pow(mat[r][c], -1, ELL)
        mat[r] = [x * inv % ELL for x in mat[r]]
        for i in range(len(mat)):
            if i != r and mat[i][c]:
                fac = mat[i][c]
                mat[i] = [(a - fac * b) % ELL
                          for a, b in zip(mat[i], mat[r])]
        pivots.append(c)
        r += 1
        if r == len(mat):
            break
    basis = []
    for free in range(s):
        if free in pivots:
            continue
        vec = [0] * s
        vec[free] = 1
        for i, pc in enumerate(pivots):
            vec[pc] = (-mat[i][free]) % ELL
        assert all(sum(a * b for a, b in zip(row, vec)) % ELL == 0
                   for row in rows)
        basis.append(tuple(vec))
    return basis


def check_gens(t, gens):
    f_int = [1] + [4] * (2 * t - 1)
    for gname, u, v in gens:
        assert u[-1] == 1 and len(u) - 1 <= t - 1, gname
        num = M.mul_int(v, v)
        num = [(num[i] if i < len(num) else 0)
               - (f_int[i] if i < len(f_int) else 0)
               for i in range(max(len(num), len(f_int)))]
        while num and num[-1] == 0:
            num.pop()
        assert M.divmod_int(num, u)[1] == [], (gname, "u|v^2-f")
        p = 1000003
        um = M.trim(u, p)
        deriv = M.trim([i * um[i] for i in range(1, len(um))], p)
        assert len(M.xgcd(um, deriv, p)[0]) == 1, (gname, "sqfree")


def gp_one(args):
    t, p = args
    t0 = time.time()
    got = M.gp_N(t, p)          # parisize 256MB, timeout 300s inside
    return p, got, time.time() - t0


def hit_coords(t, gens, p, N, c):
    """Exact coords for a hit prime; returns (k, r, trials, coords)
    or ('skip', reason)."""
    s = len(gens)
    J = M.Jac(t, p)
    squares = {y * y % p for y in range(p)}
    npts = 0
    for x in range(p):
        fv = sum(cf * pow(x, i, p) for i, cf in enumerate(J.f)) % p
        npts += 2 if fv in squares and fv else (1 if fv == 0 else 0)
    assert npts == p + c, (p, "point count", npts, c)
    Ds = [M.reduce_gen(J, u, v) for _, u, v in gens]
    assert all(D is not None for D in Ds), (p, "u_nonsep")
    k, m = 0, N
    while m % ELL == 0:
        m //= ELL
        k += 1
    assert k >= 1
    if k > KCAP:
        return ("skip", f"{p}:ell5_k{k}_cap")
    divs = J.rational_divisors()
    rng = random.Random(1234000 + p)    # fresh seed, pinned
    for _ in range(3):
        R = J.rand_div(rng, divs)
        assert J.muln(R, N) == M.ZERO, (p, "N*R")
    A, B, Cc = (J.rand_div(rng, divs) for _ in range(3))
    assert J.add(J.add(A, B), Cc) == J.add(A, J.add(B, Cc))
    assert J.add(J.add(A, B), J.neg(B)) == A
    # Bounded closure: a=m*R lies in A_5, |A_5|=5^k, so the coset
    # walk cur=j*a must hit H within 5^k steps and |new|<=5^k.
    # (Unbounded walk is the suspected OOM mechanism of run 1 at
    # p=281 batch: python RSS 4GB, SHELL_EXIT:137. Bound + reseed;
    # randomness untrusted, |H|=5^k remains the certificate.)
    H, trials = {M.ZERO}, 0
    for attempt in range(3):
        if len(H) == ELL ** k:
            break
        rng = random.Random(1234000 + p + 7919 * attempt)
        H = {M.ZERO}
        bad_walk = False
        while len(H) < ELL ** k and trials < TRIALS_CAP and not bad_walk:
            trials += 1
            a = J.muln(J.rand_div(rng, divs), m)
            if a in H:
                continue
            cur, new = M.ZERO, set(H)
            for _step in range(ELL ** k + 1):
                cur = J.add(cur, a)
                if cur in H:
                    break
                for x in H:
                    new.add(J.add(cur, x))
                if len(new) > ELL ** k:
                    bad_walk = True
                    break
            else:
                bad_walk = True
            if not bad_walk:
                H = new
        if bad_walk:
            print(f"warn p={p} Hclosure_bound attempt={attempt} "
                  f"trials={trials} reseeding", flush=True)
            H = {M.ZERO}
    if len(H) != ELL ** k:
        return ("skip", f"{p}:ell5_Hgen_{len(H)}/{ELL**k}")
    a_list = [J.muln(D, m) for D in Ds]
    assert all(a in H for a in a_list), p
    coords, r, lookup = M.quotient_coords(J, H, ELL, a_list)
    for i in range(s):
        assert lookup(J.muln(a_list[i], ELL)) == (0,) * r
        assert lookup(J.muln(a_list[i], 2)) == tuple(
            2 * x % ELL for x in coords[i])
        for j in range(s):
            assert lookup(J.add(a_list[i], a_list[j])) == tuple(
                (x + y) % ELL for x, y in zip(coords[i], coords[j]))
    return k, r, trials, coords


def main(argv):
    workers = 3
    if "--workers" in argv:
        workers = int(argv[argv.index("--workers") + 1])
    t0 = time.time()
    t, coleman_ell, gens = M.SLICES["t18"]
    s = len(gens)
    assert coleman_ell == ELL and s == 11
    check_gens(t, gens)
    rows = [[coords[i][0] for i in range(s)]
            for coords in BASELINE.values()]
    rank_before = rank_of(rows, s)
    assert rank_before == 5
    rows += [[coords[i][0] for i in range(s)]
             for coords in PRIOR_HITS.values()]
    print(f"stage t18 ell=5 baseline_rank={rank_before}/{s} "
          f"baseline_primes={sorted(BASELINE)} gens="
          f"{[g[0] for g in gens]} exact_division=1 sqfree=1 "
          f"cap_p=[{PMIN},{PMAX}] kcap={KCAP} workers={workers}",
          flush=True)
    rank = rank_of(rows, s)
    print(f"stage t18 ell=5 resume_from_p={RESUME_FROM} "
          f"rank_resume={rank}/{s} prior_hits={sorted(PRIOR_HITS)} "
          f"prior_scanned={PRIOR_SCANNED}", flush=True)
    assert rank == 10
    hits, skipped = [], ["179:bad"]
    scanned, pin = list(PRIOR_SCANNED), 131
    todo = []
    for p in primes_in(RESUME_FROM, PMAX):
        J = M.Jac(t, p)
        deriv = M.trim([i * J.f[i] for i in range(1, len(J.f))], p)
        if len(M.xgcd(J.f, deriv, p)[0]) > 1:
            skipped.append(f"{p}:bad")
            print(f"skip p={p} reason=bad_reduction", flush=True)
            continue
        if any(M.reduce_gen(J, u, v) is None for _, u, v in gens):
            skipped.append(f"{p}:u_nonsep")
            print(f"skip p={p} reason=u_nonsep", flush=True)
            continue
        todo.append(p)
    complete = True
    idx = 0
    while idx < len(todo) and rank < s:
        if time.time() - t0 > DEADLINE_S:
            complete = False
            print(f"deadline {DEADLINE_S}s reached at p={todo[idx]} "
                  f"rank={rank}/{s}; stopping launches", flush=True)
            break
        batch = todo[idx:idx + workers]
        idx += len(batch)
        with ThreadPoolExecutor(max_workers=workers) as ex:
            results = sorted(ex.map(gp_one, [(t, p) for p in batch]))
        for p, got, dt in results:
            scanned.append(p)
            if got is None:
                skipped.append(f"{p}:bad_gp")
                print(f"skip p={p} reason=bad_gp gp_s={dt:.1f}",
                      flush=True)
                continue
            N, c = got
            if N % ELL != 0:
                if pin is None:
                    pin = p     # good p!=5, 5∤N => J(Q)[5]=0
                print(f"miss p={p} Nmod5={N % ELL} c={c} "
                      f"gp_s={dt:.1f} rank={rank}/{s}", flush=True)
                continue
            print(f"gp p={p} N={N} c={c} gp_s={dt:.1f}", flush=True)
            out = hit_coords(t, gens, p, N, c)
            if out[0] == "skip":
                skipped.append(out[1])
                print(f"skip p={p} reason={out[1]} gp_s={dt:.1f}",
                      flush=True)
                continue
            k, r, trials, coords = out
            hits.append(p)
            rank_prev = rank
            rows += [[coords[i][j] for i in range(s)]
                     for j in range(r)]
            rank = rank_of(rows, s)
            print(f"hit p={p} ell=5 k={k} r={r} trials={trials} "
                  f"gp_s={dt:.1f} rank_before={rank_prev}/{s} "
                  f"rank_after={rank}/{s} coords={coords}", flush=True)
    kb = kernel_basis(rows, s)
    assert len(kb) == s - rank
    sat5 = int(rank == s)
    print(f"stage t18 FINAL ell5_rank={rank}/{s} sat5={sat5} "
          f"rank_before_scan={rank_before}/{s} "
          f"hits={sorted(PRIOR_HITS) + hits} "
          f"scanned_gp={scanned} skipped={skipped} "
          f"scan_complete_to_cap={int(complete and idx >= len(todo))} "
          f"torsion_pin_p={pin} kernel_dim={len(kb)} "
          f"kernel_basis={kb}", flush=True)
    print(f"RESULT lane123_4_t18sat t18:s{s},ell5_rank_before="
          f"{rank_before}/{s},ell5_rank_after={rank}/{s},sat5={sat5},"
          f"coleman_sat={sat5},hits={sorted(PRIOR_HITS) + hits},"
          f"kernel_dim={len(kb)},"
          f"torsion5_pinned={int(pin is not None)},"
          f"cap_pmax={PMAX},scan_complete="
          f"{int(complete and idx >= len(todo))} "
          f"elapsed={time.time() - t0:.1f}s delta_paid=0 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
