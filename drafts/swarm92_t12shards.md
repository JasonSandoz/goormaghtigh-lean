# swarm92 t12 shards — runs 50859041304..50859153137

Method: light `gh run list/view --log` only, RESULT/target/EXIT lines
extracted (REDUCED alpha lines not re-verified here). No Lean/git/heavy/
dispatch. All 15 runs in range: workflow `heavy-slot`, kind=gp,
status=completed, conclusion=success, EXIT:0, `delta_paid=0 grh=1`.

## Runs (sorted by shard; dispatch order was 1,10,11,…,15,2,…,9)

| shard | run | target | (lo,hi] | primes | cand=reduced | skipped |
|---|---|---|---|---|---|---|
| 1 | 50859041304 | drafts/bddf_t12_prod_shard1.gp | (125000,250000] | 10310 | 10198 | 0 |
| 2 | 50859100746 | drafts/bddf_t12_prod_shard2.gp | (250000,375000] | 9860 | 9942 | 0 |
| 3 | 50859109588 | drafts/bddf_t12_prod_shard3.gp | (375000,500000] | 9634 | 9628 | 0 |
| 4 | 50859116416 | drafts/bddf_t12_prod_shard4.gp | (500000,625000] | 9448 | 9562 | 0 |
| 5 | 50859123149 | drafts/bddf_t12_prod_shard5.gp | (625000,750000] | 9252 | 9364 | 0 |
| 6 | 50859131135 | drafts/bddf_t12_prod_shard6.gp | (750000,875000] | 9210 | 9082 | 0 |
| 7 | 50859137698 | drafts/bddf_t12_prod_shard7.gp | (875000,1000000] | 9050 | 9077 | 0 |
| 8 | 50859145843 | drafts/bddf_t12_prod_shard8.gp | (1000000,1125000] | 9021 | 8863 | 0 |
| 9 | 50859153137 | drafts/bddf_t12_prod_shard9.gp | (1125000,1250000] | 8950 | 8826 | 0 |
| 10 | 50859050440 | drafts/bddf_t12_prod_shard10.gp | (1250000,1375000] | 8844 | 8853 | 0 |
| 11 | 50859057753 | drafts/bddf_t12_prod_shard11.gp | (1375000,1500000] | 8842 | 8902 | 0 |
| 12 | 50859065622 | drafts/bddf_t12_prod_shard12.gp | (1500000,1625000] | 8730 | 8860 | 0 |
| 13 | 50859074393 | drafts/bddf_t12_prod_shard13.gp | (1625000,1750000] | 8723 | 8665 | 0 |
| 14 | 50859083047 | drafts/bddf_t12_prod_shard14.gp | (1750000,1875000] | 8683 | 8784 | 0 |
| 15 | 50859092293 | drafts/bddf_t12_prod_shard15.gp | (1875000,2000000] | 8642 | 8751 | 0 |

Each RESULT verbatim pattern:
`RESULT bddf_t12_production_gp shard=K lo=… hi=… primes=… candidates=…
reduced=<same> skipped=0 elapsed_ms=… delta_paid=0 grh=1`
(elapsed 32–56 s/shard). Non-ABORT RESULT implies the script's
`bnfinit` gate passed (clgp=1, fu=11; abort branch prints ABORT instead).

## Union coverage — INCOMPLETE by exactly shard 0

- 15 runs = shards **1–15**, each once, no duplicates/overlaps.
- Union = primes in **(125000, 2000000]**, contiguous, no internal gap.
  Cross-check: Σprimes = 137199 = π(2000000)−π(125000) = 148933−11734
  exactly. Σcandidates = Σreduced = 137357, Σskipped = 0.
- **Missing: shard 0, (0,125000]** (`drafts/bddf_t12_prod_shard0.gp`
  exists; expected counted primes π(125000)−4 excluded {2,3,131,1093}
  = 11730). So this range alone does NOT cover the planned B0=2e6 /
  16-shard union (0,2000000]. Whether shard 0 was run outside this
  range is out of scope here — parent must not claim full coverage
  from these 15 runs alone.
- Caveat inside coverage: shard scripts exclude only {2,3,131,1093};
  S_fin prime 1677323 (in shard 13's range, listed in
  `drafts/bddf_t12_production.py` S_FIN) was **not** excluded by the
  .gp, so if it produced a degree-1 candidate it is inside the
  8665 — aggregator must drop/justify it before any W sum.

## Vacuity

- Not vacuous as enumeration: ~8.6–10.2k candidates/shard, prime
  counts match π exactly in aggregate, real REDUCED alpha records
  emitted (spot-seen in shard 1 log tail).
- **Vacuous as a principality test:** given the asserted clgp=1
  (GRH-conditional bnfinit), every ideal is principal, so
  reduced=candidates / skipped=0 is forced, not evidence. The only
  non-vacuous payload is the alpha witnesses themselves.
- Hence `delta_paid=0 grh=1` is the correct label: nothing here pays
  delta_class≤2 until (a) shard 0 is accounted for, (b) every alpha
  passes exact witness verification (norm=p, alpha∈(p,z−r),
  integrality — GP output alone certifies nothing, per
  bddf_t12_production.py), (c) 1677323 handled, and (d) certified W
  sum exceeds the BDDF ceiling. Some shard-1 alphas have very large
  coefficients (unreduced generators), so witness verification must
  not assume small alpha.

## Friction
FOLD: run IDs in range ≠ shard order and count is 15 not 16 — always
map run→target from log `target:` line and check shard set against
planned 0..15 before claiming union coverage; RESULT-only greps hide
the missing shard 0. Also `gh run view --log` per run is slow
(~3 s × 15, huge REDUCED lines) — grep RESULT/target/EXIT in-pipe.
