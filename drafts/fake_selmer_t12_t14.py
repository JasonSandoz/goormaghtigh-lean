#!/usr/bin/env python3
"""Targeted extended Bruin-Stoll fake-Selmer sieve (3000 < p <= 15000) for
the last two phantom slices in curve_A with >2 survivors:
  - t = 14 (s = 6, 1 phantom left after p <= 3000, dropped 5 -> 3 at p = 1499)
  - t = 12 (s = 7, 5 phantoms left after p <= 3000, dropped 8 -> 7 at p = 677)

Reuses exact GF(p) Cantor-Zassenhaus + d0 calibration from fake_selmer_ext3000.py.
Stops each slice immediately once surv == {0, d0}.
"""
import json
import os
import sys
import time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, 'drafts'))
import fake_selmer_ext3000 as fs  # noqa: E402

MAX_P = 15000


def run_targeted(t, prev_data):
    t0 = time.time()
    entry = prev_data[str(t)]
    sl = fs.Slice(fs.EXPORTS[t])
    s = sl.s
    d0 = sl.d0_mask
    assert d0 == entry['d0Mask']
    surv = set(entry['survivors'])
    prev_max_p = entry['maxP']
    cover = list(entry['cover'])
    drops = list(entry['drops'])
    new_certs = []
    tested = 0
    print(f"=== t={t} starting from surv={len(surv)} ({sorted(surv)}), d0={d0}, p>{prev_max_p} ===",
          flush=True)
    for p in fs.primes_upto(MAX_P):
        if p <= prev_max_p:
            continue
        cert = sl.cert_at_p(p)
        if cert is None:
            continue
        tested += 1
        mu_set = set(cert['mu'])
        lc = cert['lamCols']
        before = len(surv)
        surv = {c for c in surv if fs.lam_eval(lc, c, s) in mu_set}
        after = len(surv)
        if after < before:
            drops.append([p, before, after])
            new_certs.append(cert)
            cover.append(cert)
            print(f"  t={t} DROP at p={p}: {before} -> {after}, surv={sorted(surv)} "
                  f"(elapsed={time.time() - t0:.1f}s)", flush=True)
            if surv == {0, d0}:
                print(f"  t={t} EXACT {{0, d0}} REACHED at p={p}!", flush=True)
                break
        if tested % 250 == 0:
            print(f"  t={t} progress: p={p}, tested={tested}, surv={len(surv)} "
                  f"({time.time() - t0:.1f}s)", flush=True)
    exact = (surv == {0, d0})
    elapsed = time.time() - t0
    print(f"DONE t={t}: exact={exact}, surv={len(surv)} ({sorted(surv)}), "
          f"tested={tested}, new_drops={len(new_certs)}, elapsed={elapsed:.1f}s", flush=True)
    return {
        't': t, 's': s, 'd0Mask': d0, 'maxP': MAX_P if not exact else drops[-1][0],
        'testedBeyond3000': tested, 'survivors': sorted(surv), 'exact': exact,
        'drops': drops, 'cover': cover, 'newCerts': new_certs,
    }


def main():
    prev_path = os.path.join(REPO, 'drafts/fake_selmer_ext3000.json')
    prev_data = json.load(open(prev_path))
    out = {}
    for t in (14, 12):
        out[str(t)] = run_targeted(t, prev_data)
    out_path = os.path.join(REPO, 'drafts/fake_selmer_t12_t14.json')
    with open(out_path, 'w') as f:
        json.dump(out, f, indent=2)
    print(f"Wrote {out_path}", flush=True)


if __name__ == '__main__':
    main()
