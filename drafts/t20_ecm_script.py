#!/usr/bin/env python3
"""t=20 Gate C70: ECM factorisation of the disc(g40) cofactor.

Friction header (agents.md self-improving loop):
- Slowed by: C70 unsplit blocks S / |S_K| / matrix size for
  t=20 (drafts/branchA_t20_pipeline.md section 1); Pollard rho
  already failed at 90s and plain sympy factorint hung >120s
  on the t20 disc, so neither is retried here. SymPy's
  factorint(use_ecm=True) wrapper does not expose B1/B2/curve
  counts, which the pipeline requires in the log so a timeout
  still yields a citable smallest-factor bound; hence direct
  staged sympy.ntheory.ecm calls with every stage logged.
- Guessed: stage schedule below (B1/B2/curves) and SymPy ECM
  throughput at 70 digits are unmeasured; t17 precedent split
  a 63-digit odd part in ~125s, C70 is 7 digits larger. If the
  smallest factor is ~35 digits this may not split in 1800s --
  that outcome is pre-registered (park t=20), not a failure
  of the script. Stage timings in the log calibrate any rerun.
- Rule that would help: disc-cofactor ECM (timeboxed, params
  logged) is a named gate in every field-data brief where disc
  is not fully factored; Pollard failure triggers ECM in the
  same brief. ECM scripts ship --dry-run (constant/digit/
  small-factor checks, no ECM) so the main agent can validate
  before spending the serialized CAS slot.

Usage (main agent, serialized CAS, one heavy job at a time):
  python3 -u drafts/t20_ecm_script.py --dry-run
  timeout 1800 python3 -u drafts/t20_ecm_script.py \
    > drafts/ecm_20261219_t20_c70.log 2>&1; echo EXIT:$?

Exit 0 = fully factored and product re-verified.
Exit 2 = unsplit/partial within budget (RESULT line states
         residual cofactor + stages completed; park t=20).
External timeout kill leaves stage lines flushed in the log.
"""

import argparse
import json
import sys
import time

C70 = 4987458368620855930264968946860906647446105228817981743262763923459333
DISC_KNOWN = "disc(g40) = -2^76 * 11135027 * C70"

# (B1, B2, max_curve) stages, escalating. Seeds derived per
# stage/cofactor so a rerun with the same schedule reproduces.
STAGES = [
    (2_000, 200_000, 50),
    (11_000, 1_100_000, 50),
    (50_000, 5_000_000, 30),
    (250_000, 25_000_000, 10),
    (1_000_000, 100_000_000, 5),
]


def log(**kw):
    print(json.dumps(kw), flush=True)


def small_factor_check(n, bound=1_000_000):
    """Trial-divide by primes <= bound (sieve). Dry-run only."""
    sieve = bytearray(b"\x01") * (bound + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(bound**0.5) + 1):
        if sieve[i]:
            sieve[i * i :: i] = b"\x00" * len(sieve[i * i :: i])
    return [p for p in range(2, bound + 1) if sieve[p] and n % p == 0]


def dry_run():
    import sympy

    log(event="dry_run", sympy=sympy.__version__, disc=DISC_KNOWN,
        c70=str(C70), digits=len(str(C70)), mod3=C70 % 3,
        isprime=bool(sympy.isprime(C70)),
        small_factors_le_1e6=small_factor_check(C70),
        stages=STAGES)
    assert len(str(C70)) == 70 and C70 % 3 == 2
    assert not sympy.isprime(C70)
    print("RESULT dry_run=PASS ecm=not_run", flush=True)
    return 0


def split_one(n, deadline, seed_base):
    """ECM stages on composite n. Return set of factors found
    (may be {n} if unsplit), logging each stage."""
    from sympy.ntheory import ecm

    for idx, (b1, b2, curves) in enumerate(STAGES):
        if time.time() >= deadline:
            log(event="budget_exhausted", residual=str(n),
                residual_digits=len(str(n)), stage=idx)
            return {n}
        t0 = time.time()
        log(event="stage_start", n=str(n), digits=len(str(n)),
            stage=idx, B1=b1, B2=b2, max_curve=curves,
            seed=seed_base + idx)
        try:
            facs = ecm(n, B1=b1, B2=b2, max_curve=curves,
                       seed=seed_base + idx)
        except Exception as exc:  # keep log citable, try next stage
            log(event="stage_error", stage=idx, error=repr(exc),
                seconds=round(time.time() - t0, 2))
            continue
        log(event="stage_done", stage=idx,
            seconds=round(time.time() - t0, 2),
            factors=sorted(str(f) for f in facs))
        if facs and facs != {n}:
            return facs
    return {n}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--budget", type=float, default=1700.0,
                    help="soft seconds budget (external timeout 1800)")
    args = ap.parse_args()
    if args.dry_run:
        return dry_run()

    import sympy

    t_start = time.time()
    deadline = t_start + args.budget
    log(event="start", sympy=sympy.__version__, disc=DISC_KNOWN,
        c70=str(C70), budget=args.budget, stages=STAGES)

    # Work queue of composite cofactors; primes accumulate with
    # multiplicity so a squared factor is detected, not hidden.
    queue = [C70]
    primes = []
    seed_base = 20261219
    while queue:
        n = queue.pop()
        if n == 1:
            continue
        if sympy.isprime(n):
            primes.append(n)
            continue
        facs = split_one(n, deadline, seed_base)
        seed_base += 100
        if facs == {n}:
            queue.append(n)
            break
        # ecm returns a set; recover multiplicities by division.
        residual = n
        for f in sorted(facs):
            while residual % f == 0:
                queue.append(f)
                residual //= f
        if residual > 1:
            queue.append(residual)

    primes.sort()
    product = 1
    for p in primes:
        product *= p
    residual = C70 // product if product and C70 % product == 0 else None
    complete = residual == 1 and not queue
    squared = sorted({p for p in primes if primes.count(p) > 1})
    log(event="finish", seconds=round(time.time() - t_start, 2),
        complete=complete,
        prime_factors=[str(p) for p in primes],
        factor_digits=[len(str(p)) for p in primes],
        squared_factors=[str(p) for p in squared],
        residual=str(residual) if residual else None,
        residual_digits=len(str(residual)) if residual else None,
        queued=[str(q) for q in queue])
    if complete:
        # Pre-registered pipeline outcomes: exponents all 1 ->
        # S writable, r = len(primes); squared -> index-ambiguous
        # prime, Dedekind invalid until nfinit (pipeline sec.1).
        print(f"RESULT status=FACTORED r={len(set(primes))} "
              f"squared={len(squared)} "
              f"factors={','.join(str(p) for p in primes)}",
              flush=True)
        return 0
    print(f"RESULT status=UNSPLIT residual_digits="
          f"{len(str(residual)) if residual else '?'} "
          f"primes_found={len(primes)} park_t20=1", flush=True)
    return 2


if __name__ == "__main__":
    sys.exit(main())
