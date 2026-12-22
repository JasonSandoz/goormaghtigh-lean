#!/usr/bin/env python3
"""Solve121 (Lane4) -- extend moonshot244 saturation to t18 (ell=5,
rank 5/11 at p<=127) and C19 (known-5 subgroup, Coleman ell=3).

Moonshot244 proved basis-only Gamma ell-saturation at C13/t12/t15/t17
(Coleman ell), t18 sat3=1 but sat5 rank 5/11 (primes 17,47,53,61,79),
C19 not staffed (span 5/6, isoUsed=1).  This lane:

  C19: Gamma_known = <D0, D5, D7, D14, crack20> (the landed span-5
  subgroup; swarm116_c19_saturation_next).  Test ell=3 (Coleman) and
  ell=5 saturation of THIS subgroup by the same reduction-mod-p
  injectivity test.  Ceiling, whole: even on PASS this does NOT
  discharge claim C for a full C19 Gamma (no sixth generator, s in
  {6,7} iso-gated); a closing generator enlarges Gamma and saturation
  must be redone.  It does prove Z-independence + ell-primitivity of
  the known five, unconditionally.
    D5: u=Phi5, v=2y+1 (5 | 2t-3=35); D7: u=Phi7, v=2y+1 (7|35);
    D14: u=Phi14, v=1+2y^2+2y^4 (swarm116); crack20: u=y^7-y^6-1,
    v reconstructed exact (PARI nfeltissquare + nfbasistoalg) and
    verified by exact division u | v^2-f_19 in-script, as for every
    generator.  Torsion convention as moonshot244 (statement is
    torsion-free).

  t18: ell=5 only.  Seed rows recomputed at p in {17,47,53,61,79}
  individually (moonshot244 log kept ranks, not coords -- friction),
  verifying rank 5/11, then scan primes p>127 ascending in chunks
  (2 GP workers) until rank 11/11 or pmax/budget cap.  Per-prime GP
  hyperellcharpoly is the cost; hit rate ~1/5, r=1 expected.
  F_{p^5} arm priced in moonshot244 is DEAD (proved here, not run):
  at seed primes k=v5(#J(F_p))=1, k5=v5(#J(F_{p^5}))=2 (GP
  resultant(L,x^5-1)=prod_i(1-alpha_i^5), p=17,47,53 checked).
  But #J(F_{p^5}) = N*M, M=prod_i(1+alpha_i+...+alpha_i^4),
  v5(M)=k5-k=1, so the F_{p^5} projection of an F_p-rational
  generator is a_i^(q) = (N5/25)D_i = (M/5)*((N/5)D_i) with M/5 a
  5-unit and (N/5)D_i of order | 5: the F_{p^5} coordinate row is a
  unit scalar multiple of the F_p row (or zero if H1 <= 5H).  Same
  for any r=5^e; r prime to 5 is trace-equal to r=1.  Extension
  fields give no new saturation functionals for rational generators
  at the same p -- scanning new primes is the only arm.  (Checked
  also: u_nonsep primes p=5,7,11,23 at t18 have 5 not | #J(F_p) or
  bad reduction, GP scan p<=127, so no representative-shift rescue
  there either.)

Method, calibration, controls, skip tokens: exactly moonshot244
(imported machinery: Jac/Cantor, quotient_coords, fell_rank, orbit,
reduce_gen; exact u|v^2-f_t over Z per generator; point-count
cross-check #X(F_p)=p+1+c; controls ell*gamma1 coord 0, 2*gamma1
coord doubled, N*R=0 once per ell).  Skipped primes never counted.
Saturation is unconditional; rank/GRH Selmer identification, cond2,
Coleman assembly, delta_class untouched.  No commit, no Lean.

Usage: python3 drafts/solve121_sat.py C19 [--pmax N]
       python3 drafts/solve121_sat.py t18 [--pmax N] [--budget S]
RESULT line is the acceptance token.
"""
import os
import random
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__))))
import moonshot244 as m244  # noqa: E402

GP = m244.GP
KCAP = m244.KCAP

CRACK20_V = [-29, -24, -18, -14, -10, -8, -34]  # PARI nfbasistoalg

C19_GENS = [
    m244.D0(),
    m244.orbit(19, 5),
    m244.orbit(19, 7),
    ("D14", m244.cyclo(14), [1, 0, 2, 0, 2]),
    ("crack20", [-1, 0, 0, 0, 0, 0, -1, 1], CRACK20_V),
]
T18_SEED = [17, 47, 53, 61, 79]


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def gp_N_timed(t, p, timeout=600):
    """(N, c, elapsed) or (None, None, elapsed) if bad reduction."""
    t0 = time.time()
    script = (
        "default(parisize, 268435456);\n"
        "scan(t,p)={\n"
        "  my(f=1+4*sum(i=1,2*t-1,y^i));\n"
        "  my(fm=Mod(f,p));\n"
        "  if(poldegree(gcd(fm,deriv(fm)))>0, print(\"BAD\"); return);\n"
        "  my(L=hyperellcharpoly(fm));\n"
        "  print(subst(L,x,1),\" \",polcoeff(L,2*t-3,x));\n"
        "};\n"
        f"scan({t},{p});\nquit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=timeout)
    lines = [ln.split() for ln in out.stdout.splitlines() if ln.split()]
    assert lines, (t, p, out.stdout, out.stderr)
    if lines[-1] == ["BAD"]:
        return None, None, time.time() - t0
    return int(lines[-1][0]), int(lines[-1][1]), time.time() - t0


def exact_check(t, gens):
    f_int = [1] + [4] * (2 * t - 1)
    for gname, u, v in gens:
        assert v is not None, (gname, "v missing")
        assert u[-1] == 1 and len(u) - 1 <= t - 1, (gname, u)
        num = m244.mul_int(v, v)
        num = [(num[i] if i < len(num) else 0) -
               (f_int[i] if i < len(f_int) else 0)
               for i in range(max(len(num), len(f_int)))]
        while num and num[-1] == 0:
            num.pop()
        assert m244.divmod_int(num, u)[1] == [], (t, gname)
    return True


def process_prime(name, t, gens, p, N, c, ells, rows, used, skipped,
                  controlled):
    """One prime, moonshot244 row extraction. Mutates rows/used/etc."""
    s = len(gens)
    if N is None:
        skipped.append(f"{p}:bad")
        return
    J = m244.Jac(t, p)
    npts = 0
    squares = {y * y % p for y in range(p)}
    for x in range(p):
        fv = sum(cf * pow(x, i, p) for i, cf in enumerate(J.f)) % p
        npts += 2 if fv in squares and fv else (1 if fv == 0 else 0)
    assert npts + 1 == p + 1 + c, (name, p, npts, c)
    Ds = [m244.reduce_gen(J, u, v) for _, u, v in gens]
    if any(D is None for D in Ds):
        skipped.append(f"{p}:u_nonsep")
        return
    divs = None
    for ell in ells:
        if m244.fell_rank(rows[ell], s, ell) == s:
            continue
        k, m = 0, N
        while m % ell == 0:
            m //= ell
            k += 1
        if k == 0:
            continue
        if k > KCAP[ell]:
            skipped.append(f"{p}:ell{ell}_k{k}_cap")
            continue
        if divs is None:
            divs = J.rational_divisors()
        rng = random.Random(100000 * t + 1000 * p + ell)
        H, trials = {m244.ZERO}, 0
        while len(H) < ell ** k and trials < 300:
            trials += 1
            a = J.muln(J.rand_div(rng, divs), m)
            if a in H:
                continue
            cur, new = m244.ZERO, set(H)
            while True:
                cur = J.add(cur, a)
                if cur in H:
                    break
                for x in H:
                    new.add(J.add(cur, x))
            H = new
        if len(H) != ell ** k:
            skipped.append(f"{p}:ell{ell}_Hgen_{len(H)}/{ell**k}")
            continue
        a_list = [J.muln(D, m) for D in Ds]
        assert all(a in H for a in a_list), (name, p, ell)
        coords, r, lookup = m244.quotient_coords(J, H, ell, a_list)
        if ell not in controlled:
            controlled.add(ell)
            assert lookup(J.muln(a_list[0], ell)) == (0,) * r
            assert lookup(J.muln(a_list[0], 2)) == tuple(
                2 * x % ell for x in coords[0])
            R = J.rand_div(rng, divs)
            assert J.muln(R, N) == m244.ZERO, (name, p, "N*R")
        rows[ell] += [[coords[i][j] for i in range(s)] for j in range(r)]
        used[ell].append(p)
        print(f"row {name} p={p} ell={ell} k={k} r={r} trials={trials} "
              f"rank={m244.fell_rank(rows[ell], s, ell)}/{s} "
              f"coords={coords}", flush=True)


def run_c19(pmax):
    t, gens, ells = 19, C19_GENS, (3, 5)
    s = len(gens)
    exact_check(t, gens)
    calib = m244.calibrate_relations(t)
    print(f"stage C19 t=19 s={s} known5 coleman_ell=3 "
          f"gens={[g[0] for g in gens]} calib_p={calib} "
          f"relations_AB=0 exact_division=1", flush=True)
    rows = {ell: [] for ell in ells}
    used = {ell: [] for ell in ells}
    skipped, controlled = [], set()
    for p in primes_upto(pmax):
        if p < 3:
            continue
        if m244.fell_rank(rows[3], s, 3) == s and (
                m244.fell_rank(rows[5], s, 5) == s or p > 67):
            break
        N, c, el = gp_N_timed(t, p)
        hit = N is not None and (N % 3 == 0 or N % 5 == 0)
        print(f"gp C19 p={p} elapsed={el:.1f}s hit35={int(hit)}",
              flush=True)
        process_prime("C19", t, gens, p, N, c, ells, rows, used,
                      skipped, controlled)
    ranks = {ell: m244.fell_rank(rows[ell], s, ell) for ell in ells}
    print(f"stage C19 FINAL s={s} "
          + " ".join(f"ell{ell}_rank={ranks[ell]}/{s} "
                     f"sat{ell}={int(ranks[ell] == s)} "
                     f"primes{ell}={used[ell]}" for ell in ells)
          + f" skipped={skipped}", flush=True)
    return (f"C19known5:s{s},sat3={int(ranks[3] == s)},"
            f"sat5={int(ranks[5] == s)},coleman_ell=3,"
            f"coleman_sat_known5={int(ranks[3] == s)},"
            f"fullGamma_claimC=NA_span5of6_isoUsed1")


def _gp_worker(args):
    t, p = args
    N, c, el = gp_N_timed(t, p)
    return p, N, c, el


def run_t18(pmax, budget):
    t, coleman_ell, gens = m244.SLICES["t18"]
    s, ells = len(gens), (5,)
    exact_check(t, gens)
    calib = m244.calibrate_relations(t)
    print(f"stage t18 t=18 s={s} coleman_ell=5 "
          f"gens={[g[0] for g in gens]} calib_p={calib} "
          f"relations_AB=0 exact_division=1", flush=True)
    rows, used = {5: []}, {5: []}
    skipped, controlled = [], set()
    t0 = time.time()
    for p in T18_SEED:  # seed recompute, individual GP calls
        N, c, el = gp_N_timed(t, p)
        print(f"gp t18 seed p={p} elapsed={el:.1f}s", flush=True)
        assert N is not None and N % 5 == 0, (p, N)
        process_prime("t18", t, gens, p, N, c, ells, rows, used,
                      skipped, controlled)
    seed_rank = m244.fell_rank(rows[5], s, 5)
    print(f"stage t18 SEED rank5={seed_rank}/{s} expect5 "
          f"match={int(seed_rank == 5)}", flush=True)
    assert seed_rank == 5, seed_rank
    scan = [p for p in primes_upto(pmax) if p > 127]
    chunk = 6
    with ProcessPoolExecutor(max_workers=2) as ex:
        for i in range(0, len(scan), chunk):
            if m244.fell_rank(rows[5], s, 5) == s:
                break
            if time.time() - t0 > budget:
                print(f"stage t18 BUDGET stop elapsed="
                      f"{time.time() - t0:.0f}s budget={budget}s",
                      flush=True)
                break
            batch = scan[i:i + chunk]
            results = sorted(ex.map(_gp_worker, [(t, p) for p in batch]))
            for p, N, c, el in results:
                hit = N is not None and N % 5 == 0
                print(f"gp t18 p={p} elapsed={el:.1f}s hit5={int(hit)}",
                      flush=True)
                process_prime("t18", t, gens, p, N, c, ells, rows, used,
                              skipped, controlled)
    rank = m244.fell_rank(rows[5], s, 5)
    print(f"stage t18 FINAL s={s} ell5_rank={rank}/{s} "
          f"sat5={int(rank == s)} primes5={used[5]} "
          f"skipped={skipped}", flush=True)
    return (f"t18:s{s},sat3=1_m244,sat5={int(rank == s)}(rank{rank}/{s}),"
            f"coleman_ell=5,coleman_sat={int(rank == s)}")


def main(argv):
    pmax, budget, names = 307, 1500, []
    it = iter(argv)
    for a in it:
        if a == "--pmax":
            pmax = int(next(it))
        elif a == "--budget":
            budget = int(next(it))
        else:
            names.append(a)
    names = names or ["C19", "t18"]
    t0 = time.time()
    summary = []
    for name in names:
        if name == "C19":
            summary.append(run_c19(min(pmax, 127) if pmax != 307 else 127))
        elif name == "t18":
            summary.append(run_t18(pmax, budget))
        else:
            raise SystemExit(f"unknown slice {name}")
    print(f"RESULT solve121_sat {' '.join(summary)} "
          f"elapsed={time.time() - t0:.1f}s delta_paid=0 closes=0 "
          f"GRH_selmer_id=unchanged")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
