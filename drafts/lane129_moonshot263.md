# Moonshot263 — height–support dual (monomial v, large height) at C19: KILLED

Verdict: **KILLED** for the executed arm, and stronger than the
pre-registered criterion: **nontrivial=0/71,928** — monomial `v`
never splits `v²−f₁₉` beyond the forced `y` factor at all.
Not progress: H2 OPEN, closes=0, C19 span **5/6 → 5/6**, gap
`c5+c6=1` still missing, `isoUsed=0, kerDimUpper=6, delta_paid=0,
GRH=1`. Exact test `drafts/lane129_moonshot263.py` (sha256
`82a5e011…`), log `drafts/lane129_moonshot263.log` (sha256
`39546293…`), EXIT:0, 80.7s. Head `8d69180` at brief, `f497984`
at end (shared tree moved; disjoint scope, no reset). No
commit/push/dispatch, no local Lean, no Magma; scope only
`drafts/lane129_moonshot263.*`.

## Novel idea

Every killed v-first arm trades support/degree at **bounded
height**: ternary `|v_i|≤2` sparse sup2..6 wdeg11..17
(lane128/129), dense height-2 `|v_i|≤4`, moonshot239/241/245/
251/252 all `|v_i|≤4` or `v0≠1`. The dual corner — minimal
support, large height — was unsearched (grep `monomial` over
moonshot2*/lane12* .md: only an unrelated moonshot238 aside).
Arm: `v = 1 + 2c·y^k`, `k=1..18`, `3≤|c|≤2000`, i.e.
`w=c·y^k` support exactly 1, `|v_k|≥6`. Disjoint by height
from every `|v_i|≤4` arm, by `v0=1` from a>1 arms, by support
from sup≥2 sparse arms; `|c|≤2` excluded to keep disjointness
crisp. Count `18·2·1998 = 71,928`, asserted in-script.

## Method / exact verification

Smoke first (`cmax=60`, 2,088 v, EXIT:0, nontrivial=0). GP
factor `v²−f₁₉` in 2 shards by k, RESULTGP token asserted
(never GP exit); GP prints only nontrivial factorisations
(factor degree 2..18, exponent >1, or >2 factors — generic
shape `y ·` irreducible deg36, φ=0 by div(X−v)=0 relation).
Any printed factor would be exact-verified `u | v²−f₁₉` by own
integer division, scored φ=c5+c6 via annihilator functional +
FastLocal, direct `Slice.coords_of_beta` recompute on every
distinct small u, full coords + span rank on any raising hit —
none occurred, so that machinery was exercised only on
controls. Base recomputed exact in-run: base_kernel rank 5/6,
annihilator `[[0,0,0,0,1,1]]`, D0=`[1,0,1,0,0,0]` φ=0 (crack33
import banner stale `isoUsed=1/kerDimUpper=7`; RESULT uses
discharged 0/6). Negative controls asserted: mutated v breaks
u14 divisibility, mutated annihilator `[0,0,0,0,1,0]` nonzero
on a base row, known hits (u14, crack20, y) score φ=0 by direct
computation.

## Result

```
RESULT moonshot263 arm=monomial_v_sup1_height k=1..18 c_abs=3..2000 tested=71928 nontrivial=0 distinct_u=0 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=80.7s
```

Kill applies to exactly this arm. It says nothing about
`|c|>2000`, support≥2 at large height, or `k≥19`
(deg v²≥38 regime). Observation for the ledger: unlike the
sparse ternary arms (which always split off the known
deg4/6 factors), monomial v at height ≥6 produced **zero**
extra splitting in 71,928 cases — support-1 height is a dead
corner, not merely a φ=0 one. Next height-dual step, if any,
is support-2 with one large coefficient, not more monomial
height.

## Friction footer

- Trouble: first attempt `|c|≤10000`, 6 GP shards, timed out
  EXIT:124 at 280s under parallel-lane load (uncontended bench
  was ~1ms/factorisation, 2,000 in 1.93s; cell CPU cap ~1.5
  cores makes shard parallelism near-useless when other lanes
  run). No verdict from that attempt; executed arm resized to
  `|c|≤2000`, 2 shards, EXIT:0 in 80.7s. Also GP `for(k=[...])`
  over a list mis-parses (error surfaced at `Vecrev`, misleading);
  `foreach([...],k,...)` is the correct form.
- Guessed: arm choice (height–support dual over cubic-trace
  extension of moonshot256) and `|c|≤2000` resize — judgement,
  stated; counts/disjointness/base/controls all asserted in-run.
- Rule that would help: price GP factor arms at contended rate
  (~2–3ms/factorisation, ≤2 shards) not bench rate; territory
  ledger add `monomial v sup1 k1..18 |c|3..2000 union71928
  nontrivial0 KILLED`.
