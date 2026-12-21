# swarm89 8/10 — delta BDDF exact/shard at heads 2501fa6/bdb2b27

Scope ONLY this file: what BDDF exact/shard proves, delta_class impact,
labels. NO Lean/git/heavy/dispatch run by this agent; heads as briefed /
as recorded in extraction sheets, not git-verified here.
Sources: `drafts/delta_gha_0925.md` (shard cal @bdb2b27, FB t12
@2501fa6), `drafts/delta_fb_t9_result.md` (FB t9 @2501fa6),
`drafts/bddf_*.py` headers/RESULT templates, `drafts/delta_certify_shard.py`
+ `drafts/delta_shard_t9_{cal.gp,manifest.json,s00..s15.gp}`,
`drafts/swarm86_delta_all.md` (weak/strong ceiling).

## Verdict

**BDDF exact = exact ceiling + pricing, proves no delta_class bound yet.
Shard = calibration PASS + 16-shard partition emitted, Phase 1 not run.
FB-doubling STABLE at t9/t12. Everything delta_paid=0, GRH labels whole,
delta_class≤2 still open at both tight fields. Nothing closes.**

## 1. BDDF "exact" — what is exact, what is not

Exact (in-script, constants pinned):
- Ceiling shape (BDDF Math.Comp.77 (2008) §5 / Hughes 2612.01388 Lemma /
  Miller): putative delta_class>B gives unramified L/K, d=2^(B+1), and
  certified-split weight W ≤ log|D_K| − n(γ+log4π) − r1 + ∫(1−f)H
  + (4∫f)/d, H=n/sinh x + r1/(1+cosh x), r1=1 here. Contradiction iff
  **certified** W > ceiling. Explicit formula itself unconditional
  (autocorrelation f, zero sum discarded ≥0).
- Constant is **−r1=−1, not Hughes' −2** (his r1=2); using −2 lowers
  ceiling by 1 unjustified (`bddf_exact.py`, `bddf_hughes_constants.py`
  c0=r1, real-split required). Pasted-brief rd was 1.65–1.97× too small:
  exact rd t9=63.48, t12=94.70 from export fieldDisc. Honest
  B=threshold−kerDimUpper (t9/t12 B=2, d=8; t16 B=8, t17 B=7 — not
  kerDim-based 10/9). B0 quotes must carry (S/L ratio, shape, −r1,
  exact-vs-density) — `bddf_reconcile.py`: support-optimised S=√d·L
  vs literal S=L differ by orders of magnitude; t9 density price
  B0~2.7e3 (opt) vs S=L-restricted price, not interchangeable.

Not exact / not proved:
- W in `bddf_exact/all_exact/plateau/test_function` is a **density
  estimate** (r_p→1, rho scenarios 1/½/¼ unproved) or, in
  `bddf_actual_prime_sum_{t9,t12}` / `bddf_t9_production`, an actual
  degree-1 sum **assuming every ideal splits/certifies**
  (`all_split_assumed=1 witnesses_owed=1 certified=0`). Necessary-not-
  sufficient feasibility evidence only.
- t9 tent margin at B0=20000 is **negative even if all degree-1 ideals
  certify** (`bddf_t9_production.py` header) — larger B0 / optimised f /
  degree≥2 ideals needed; candidate count is not progress.
- No prime is certified: `bddf_t9_reduction.gp` emitted UNRUN
  (gp_run=0 template), principal-only reduction is sufficient-not-
  necessary, alpha witnesses owed (`bddf_prime_witness.py`, exact
  verifier prototype, exact_constants_owed=1), Poitou/BDDF Lean lemma
  owed (`bddf_lean_lemma.py`: STATEMENT ONLY, lean_checked=0).
- **No landed BDDF RESULT log exists** in drafts/*.md|*.log at writing
  (grep: zero `RESULT bddf*` outside .py/.gp templates — template hits
  in emitted .gp files are not runs). BDDF numbers are script-header
  claims, evidence grade below banked slot.log; do not quote a B0 as
  measured until a slot RESULT lands.

## 2. Shard + FB at the two heads — landed RESULTs

- Shard calibration, run 50857142544 @`bdb2b27`, EXIT:0:
  `RESULT delta_shard_t9 shard=0 lo=2 hi=200000 primes=17984
  tested=18472 skip=43314 e0=9206 e1=9266 bad=0 spot_ok=1 clgp=2 fu=8
  elapsed_ms=17302`. Proves: GP reimplementation of certify Phase-1
  primitive (bnfisprincipal e∈{0,1}, spot identity at p=2) runs clean
  on [2,200000), no bad prime there, ~0.96 ms/rational-prime —
  inside `delta_certify_shard.py` gates (≤4.3 ms parity, ≤1.0 ms 4×
  win) **on this small-p shard only**; per-prime cost at large p is
  unmeasured, do not extrapolate linearly (delta_gha_0925).
- 16-shard partition of [2, BOUND=47,685,028] emitted
  (`delta_shard_t9_s00..s15.gp` + manifest, delta_paid=0). Emitted ≠
  dispatched ≠ run: no shard≥1 RESULT, no phase1_shards_complete.
  Even complete union ≠ cert=1: Phase 2 owed; shard timeout =
  localised bad-prime range, not silent failure. Dispatch is
  main/Jason-gated (cap decision), not authorised by emission.
- FB-doubling @`2501fa6`: t9 run 50856883906 and t12 run 50856895105,
  both `verdict=STABLE clgp_seq constant hR_ratio_max=0 rungs=4
  delta_paid=0 grh=1 evidence_only=1` (t9 clgp=2 fu=8; t12 clgp=1
  fu=11). No missing-class signal at c≤2.4; stability is evidence,
  never a delta_class≤B proof. Rung cost ~3×/doubling at t12.

## 3. delta_class impact / labels (quote whole)

| label | value |
|---|---|
| fields | t9 (n=17, clgp 2, fu 8), t12 (n=23, clgp 1, fu 11); BDDF pricing t9–t19 |
| slack | B=2 both (tightest), d=8; delta_unit=0 already |
| delta_class | **≤2 OPEN both; delta_paid=0 in every artefact above** |
| GRH | GRH-conditional ambient, grh=1; BDDF ceiling unconditional ≠ field unconditional |
| evidence | shard cal + FB: banked slot.log RESULTs; BDDF exact: script headers/templates, no landed RESULT |
| ceiling if BDDF lands | delta_class≤B is WEAK: rank-bound leaf provisionally (B1/B2a injection owed), does **not** de-condition cond2 rows; only delta_class=0 (certify-class) feeds sigma (swarm86) |
| closes | nothing: no curve/leaf, nothing uploadable |

Next delta gate unchanged: Jason D1+D2 bundle (t9 certify/shard
dispatch decision + t10 quotient) or a BDDF production slot whose
acceptance is slot.log EXIT:0 + RESULT with certified W vs ceiling
and alpha-witness verification — pricing/calibration sheets pay 0.

## FOLD:
Friction: "exact" in BDDF filenames + RESULT templates inside emitted
.gp files + 16 shard files on disk all read as landed proof; in fact
exact=ceiling/constants only, W is density/all-split-assumed, shard
union is emitted-not-run, and the only landed RESULTs at
2501fa6/bdb2b27 are FB STABLE + shard calibration, both delta_paid=0.
Rule: BDDF/shard quoted only as (ceiling-exact / W-model-or-assumed /
certified=0 / delta_paid=0 / grh=1) with evidence grade (banked
slot.log vs script header vs emitted-unrun); grep RESULT hits in
.py/.gp templates never scored as runs; shard dispatch needs Jason
cap decision, emission authorises nothing. Measure: next delta
artefact is a gate log (certify Phase1+2, shard union RESULTs, or
BDDF certified-W>ceiling with witnesses), 0 new pricing/calibration
sheets; delta_class≤2 t9/t12 quoted open until then.
