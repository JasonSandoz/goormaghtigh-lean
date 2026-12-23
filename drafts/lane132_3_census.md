# lane132-3 — fake-Selmer census, all slices t=3..19, fake vs known span

**Verdict first: census complete 17/17 slices (C7 added; lane130a
268 had 16). Exact `{0,d0}` at 12 slices; phantoms at
t5/t8/t12/t14/t18. Fake survivors lie inside the known span at
every slice except t14 (4/7 outside at p≤200, 3/5 at p≤500) —
t14 is the only slice where fake-Selmer does not pin point
coords into the known span. H2 OPEN, closes=0, delta_paid=t9
only, promotions=0, judgement ~86%/~60% unchanged.**
Exact test `drafts/lane132_3_census.py`, log
`drafts/lane132_3_census.log`, EXIT:0, ~41s. No commit/push,
no Lean/GHA/Magma.

## Method / definitions

- Fake survivors: kernel coords `c∈F2^s` with
  `Lambda_p(c)∈mu_p` at every used aux prime `p≤200`
  (Bruin–Stoll local image, lane130a/265 machinery; `mu_p`
  superset of true local point image, kills sound; d0
  calibration asserted at every used prime, 41–44 primes/slice,
  all pass). Phantom slices extended to `p≤500` (92–93 used).
- C7 (t=7) added by schema generalisation: older export has no
  top-level `degree/kerDim/d0Coords`; used `degree=2t−1=13`,
  `kerDim=len(kernelBasis[0])=1`, `d0Coords=stollSigma.d0Coords=[1]`,
  asserted `KB·d0Coords=d0`. Result trivially exact: s=1,
  survivors 2/2, no prime kills anything (nothing to kill).
- Known span: orbit-divisor span recomputed in-run
  (`orbit_coords.py` helpers: P2 local log + exported pairing
  matrix, divisor divisibility verified per family) plus banked
  producer upgrades beyond orbit: **t12 5/7→7/7** (moonshot239,
  independently verified `lane118_t12_verify`; lane131_9's
  `span_t12=5/7` and its 10/96 missing-coset count are stale —
  against the true known span t12 has no missing coset),
  t17 3/5→5/5, t18 9/11→11/11, C19 3/6→5/6 `={c:c4+c5=0}`
  (0-based; 1-based missing coset `c5+c6=1`). t9: orbit coords
  missing for d=3,5,9 (exported-kernel defect), local span 4/4;
  membership asserted only for `{0,d0}`.
- Ceiling: coords presuppose exported kernel identification
  (GRH-conditional where certifyResult=0; t16/t17 exports
  isoUsed=2 as exported, t17 iso discharged elsewhere);
  survivors=`{0,d0}` gives point-coord 2-divisibility modulo
  delta_class, not closure; phantom survival ≠ point existence.

## Table (p≤200 unless noted)

| t | s | known span (orbit) | survivors | exact | in known | phantoms (in known) | aff dim | p≤500 surv |
|---|---|---|---|---|---|---|---|---|
| 3 | 1 | 1/1 (1/1) | 2/2 | yes | 2 | 0 | 1 | — |
| 4 | 1 | 1/1 (1/1) | 2/2 | yes | 2 | 0 | 1 | — |
| 5 | 2 | 2/2 (2/2) | 3/4 | no | 3 | 1 (1) `(1,0)` | 2 | 3 |
| 6 | 3 | 3/3 (3/3) | 2/8 | yes | 2 | 0 | 1 | — |
| 7 | 1 | 1/1 (1/1) | 2/2 | yes | 2 | 0 | 1 | — |
| 8 | 3 | 3/3 (3/3) | 3/8 | no | 3 | 1 (1) `(0,1,1)` | 2 | 3 |
| 9 | 4 | 4/4 local (coords missing d=3,5,9) | 2/16 | yes | 2 | 0 | 1 | — |
| 10 | 2 | 1/2 (1/2) | 2/4 | yes | 2 | 0 | 1 | — |
| 11 | 4 | 3/4 (3/4) | 2/16 | yes | 2 | 0 | 1 | — |
| 12 | 7 | 7/7 (5/7) | 14/128 | no | 14 | 12 (12) | 5 | 8 |
| 13 | 2 | 2/2 (2/2) | 2/4 | yes | 2 | 0 | 1 | — |
| 14 | 6 | 4/6 (4/6) | 7/64 | no | **3** | 5 (**1**) | 5 | 5 (in known 2) |
| 15 | 5 | 5/5 (5/5) | 2/32 | yes | 2 | 0 | 1 | — |
| 16 | 3 | 1/3 (1/3) | 2/8 | yes | 2 | 0 | 1 | — |
| 17 | 5 | 5/5 (3/5) | 2/32 | yes | 2 | 0 | 1 | — |
| 18 | 11 | 11/11 (9/11) | 4/2048 | no | 4 | 2 (2) | 3 | 4 |
| 19 | 6 | 5/6 (3/6) | 2/64 | yes | 2 | 0 | 1 | — |

## Reading: fake vs known

1. **Span-gap slices where fake does the producer's job:**
   t10 (gap 1), t11 (gap 1), t16 (gap 2), C19 (gap 1) are all
   exact `{0,d0}` — fake-Selmer kills the entire missing coset
   space there, so point coords lie in the known span (indeed
   in `{0,d0}`) without the missing generators, modulo
   delta_class. C19 is the p=7 phenomenon of moonshot265;
   t10/t11/t16 are the same shape, cheaper (last drops at
   p=17/13/13).
2. **t14 is the exception:** known span 4/6 (orbit only, no
   banked producer upgrade), survivors 7 with 4 outside the
   known span; p≤500 (drop at p=281) leaves 5 survivors,
   3 outside. Fake-Selmer alone cannot pin t14 point coords
   into Γ; t14 genuinely needs producer generators (gap 2)
   or MW/Coleman/Stoll consumption. Contrast C19.
3. **Full-span phantom slices** t5/t8/t12/t18: phantoms are
   inside the known span by fullness; fake-Selmer cannot
   separate them from genuine Γ classes. p≤500 kills nothing
   at t5/t8/t18 (stable phantoms `(1,0)`, `(0,1,1)`, t18 pair
   `(0,1,0,1,1,0,0,1,1,0,0)`+d0-shift), but t12 drops
   14→8 (p=251,269) — more aux primes still pay at t12.
   Affine dims (t12/t14: 5) show survivor sets are far from
   affine subspaces of dim<aff; no linear fake-Selmer
   annihilator shortcut at those slices from this data.
4. Exactness is already attained at small primes everywhere
   exact (last drop ≤109, C19; ≤61 elsewhere): p≤200 budget
   is not load-bearing for the exact/phantom classification
   except t8's last drop at p=191 (4→3, still phantom).

Mutations: mu-component flip at C19 p=7 breaks d0 calibration;
mu=all-vectors at t5 p=5 kills nothing. Both asserted in-run.

```
RESULT lane132_3_census slices=17/17_t3..19_incl_C7 exact=[3, 4, 6, 7, 9, 10, 11, 13, 15, 16, 17, 19] phantom={5: 3, 8: 3, 12: 14, 14: 7, 18: 4} ext500={5: 3, 8: 3, 12: 8, 14: 5, 18: 4} outside_known={14: 4} known_span=t3:1/1,t4:1/1,t5:2/2,t6:3/3,t7:1/1,t8:3/3,t9:4/4,t10:1/2,t11:3/4,t12:7/7,t13:2/2,t14:4/6,t15:5/5,t16:1/3,t17:5/5,t18:11/11,t19:5/6 t12_span_corrected=7/7_not_5/7 delta_paid=t9_only promotions=0 closes=0 elapsed=40.7s
EXIT:0
```

## Friction

- Brief/memory census stale on t12 span (5/7 in lane131_9 and
  memory vs banked 7/7 moonshot239+lane118): any fake-vs-known
  comparison must re-derive known span from orbit+producer
  ledger, never quote a remembered span. Rule: span figures in
  briefs carry source+date or are recomputed in-lane.
- C7 schema drift (no degree/kerDim/d0Coords) is the only
  reason 268 excluded it; generalising three fallbacks +
  `KB·d0Coords=d0` assert closed the gap. Rule: census scripts
  assert schema fallbacks against redundant fields, don't skip
  slices silently.
- t9 membership cannot be tested against a kernel-coord basis
  (orbit coords missing d=3,5,9); reported as local-span 4/4
  with `{0,d0}`-only membership instead of forcing coords.
