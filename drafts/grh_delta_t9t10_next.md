# GRH δ ≤ slack — t9 (slack 2) / t10 (slack 5): exact next computations

Date 2026-12-20 ~02:13 PST (swarm20 10/10). Scope: this file only.
No Lean, no git, no heavy CAS run by this agent; nothing
committed/pushed. Proposed runs are for the main agent's serialised
slots (light Python first, one heavy CAS at a time).

Inputs: `drafts/t9_selmer_fast_v3.json` + `drafts/pari_20261220_t9_selmer_v3.log`,
`drafts/t10_selmer_fast_v3.json` + `drafts/pari_20261220_t10_selmer_v3.log`
(both EXIT:0, verify EXIT:0), `drafts/grh_delta_c13_t9.md` (budgets),
`drafts/delta_unit_results.md` (φ calibration + C13 spec),
`drafts/delta_unit_legendre_c13_20261220.log` (C13 φ landed),
`drafts/certify_one.gp`, certify/diag logs cited below.

## 0. Measured state (do not upgrade)

δ = δ_class + δ_unit; rank-bound route closes iff proved
δ_class^hi + δ_unit^hi ≤ slack, slack = (t−3) − kerDim, provisional
until computed-ambient injection (bridge B1/B2a). Slack absorption
never closes the σ/Stoll route (needs δ = 0 or cond1/cond2 immunity).

| field | deg | kerDim/thr | slack | ambient | computed clgp | index | certify on record | σ (computed ambient) |
|---|---|---|---|---|---|---|---|---|
| t9  | 17 | 4/6 | **2** | 32 | order 2, fu 8 | 256 = 2^8 | full EXIT:124 @900s; quotient EXIT:124 @900s; diag EXIT:124 (generation check still passing primes, last `passing p = 12502027 / 47685028`) | cond1=0, kerSigmaDim=1 |
| t10 | 19 | 2/7 | **5** | 39 | trivial, fu 9 | 512 = 2^9 | full EXIT:124 @900s; quotient **unattempted** | cond1=1, kerSigmaDim=0 |

Both halves of δ are unbounded on record at both fields
(`OPEN-UNBOUNDED` rank-bound). Two warnings the v3 exports force:

- **t9 σ is not cond1-clean even before GRH**: v3 `cond1=0`,
  `kerSigmaDim=1`. Any sheet quoting "all σ cond1=1" is stale for
  t9. δ ≤ 2 would close only the rank-bound route at t9; σ needs
  its own repair regardless of δ.
- **t10 cond1=1 is computed-ambient only.** δ > 0 can break it;
  slack 5 alone gives no cond1 immunity.

Class-dimension form (computed dim Cl[2] = 1 at t9, 0 at t10):
closure needs dim Cl_S(K)[2]_true ≤ 3 − δ_unit^hi (t9),
≤ 5 − δ_unit^hi (t10). GS arithmetic (signature (1,t−1),
r − d ≤ t, conditional on unproved 2-tower finiteness) gives
d ≤ 8 at both fields — a shave of ≥5 (t9) / ≥3 (t10) would be
needed, vs the exactly-1 shave designed at C13. **Do not staff a
GS slot for t9/t10** unless a candidate-space computation first
shows a shave that large is even possible; GS is not the class
route here (unlike C13, where δ_unit = 0 already landed by φ
rank 13, pmax_used=19).

## 1. Step 1 (light, first): φ loader patch — separate scope, exact spec

Prerequisite patch to `drafts/delta_unit_legendre.py` (not done
here; script's `--fields` currently has no t9/t10). Add production
fields `t9`, `t10` mirroring the C13 loader, coefficients
`ambientGeneratorCoeffs[0..t−1]` from the v3 JSONs above
(length-17 / length-19 ascending `[num, den]` string pairs,
a0 = −1, a1..a_{t−1} = bnf.fu). Provenance asserts before any row:

- t9: t=9, deg=17, index=256, `fieldDisc=4411600840645067192929970356224`,
  descentPrimes=[2,3,71,131,9311,32939,548201], kerDim=4,
  threshold=6, slack=2, ambientDim=32, fuCount=8, clgpOrder=2.
- t10: t=10, deg=19, index=512,
  `fieldDisc=-305001524786371789870011466344300544`,
  descentPrimes=[2,3,3253,346501,17594986063,58665747109],
  kerDim=2, threshold=7, slack=5, ambientDim=39, fuCount=9,
  clgpOrder=1.
- Both: a0 = −1 vector; exact norms of a0..a_{t−1} all ±1;
  `disc(g) = fieldDisc · index²` exact; denominator set of
  a0..a_{t−1} exactly {1,2} (verified by reading the JSONs for
  this sheet); `provenance.certifyMode=0`. Unlike C13, these
  exports **do** carry fuCount/clgpOrder — assert them, but only
  as GRH-conditional provenance; the φ bound needs neither.
- Production flag: `--positive-only` required, as for C13;
  controls are a separate capped decision, not bundled.

## 2. Step 2 (light): φ positive runs — the unit half

Pre-registered, in this order (t10 first: slack 5 forgives a
partial rank; t9 second). Cap 300s wall each, `Pmax=2000`,
primes ascending; exclusions collapse to p=2 (index, denominators)
and p=3 (S_fin) — every other odd prime ≤ 2000 is eligible, since
index is a power of 2 at both fields. Greedy rank-increasing rows,
stop at rank t or p > 2000; kept `(p, h, bits)` rows re-verified
in-script are the evidence; missing RESULT = failure even on EXIT:0.

```sh
cd ~/workspace/goormaghtigh-lean
test ! -e drafts/delta_unit_legendre_t10_20261220.log && \
timeout 300 python3 drafts/delta_unit_legendre.py \
    --fields t10 --pmax 2000 --positive-only \
    > drafts/delta_unit_legendre_t10_20261220.log 2>&1; echo EXIT:$?
test ! -e drafts/delta_unit_legendre_t9_20261220.log && \
timeout 300 python3 drafts/delta_unit_legendre.py \
    --fields t9 --pmax 2000 --positive-only \
    > drafts/delta_unit_legendre_t9_20261220.log 2>&1; echo EXIT:$?
```

Expected RESULT shapes (δ_unit ≤ t − rank φ; rank < t is an upper
bound only, never evidence δ_unit > 0):

```
RESULT delta_unit t10 rank=<r> t=10 dunit_hi=<10-r> rows=<n> pmax_used=<p> GRH_class=open slack=5
RESULT delta_unit t9  rank=<r> t=9  dunit_hi=<9-r>  rows=<n> pmax_used=<p> GRH_class=open slack=2
```

Budget read-out (class budget = slack − δ_unit^hi):

| outcome | t9 (slack 2) | t10 (slack 5) |
|---|---|---|
| rank = t (expected; C13 finished at p≤19) | δ_unit=0, class budget 2 (dim Cl_S[2] ≤ 3) | δ_unit=0, class budget 5 (dim Cl_S[2] ≤ 5) |
| rank = t−1 | δ_unit≤1, class budget 1 | δ_unit≤1, class budget 4 |
| rank = t−2 | δ_unit≤2, class budget 0 — closes only if δ_class=0 proved | δ_unit≤2, class budget 3 |
| rank ≤ t−3 | δ_unit^hi ≥ 3 > slack: φ alone cannot close; stall protocol below | rank 5 ⇒ budget 0; rank ≤4 dead alone |

Stall protocol (either field): one pre-registered Pmax extension
(new cap + log name fixed before running), then direct square
tests `X² − a` on kernel combinations in the main CAS slot, cap
per combination. Never a certify rerun, never a silent cap
extension. If a proved missing unit is adjoined, recompute
ambient/kerDim/slack before re-quoting any budget.

## 3. Step 3 (main CAS slot, nf-only): S-unit identification artefact V

Unit-only δ_unit equals the ambient S-unit defect only given
S-generator valuation exactness. One capped run per field
(cap 300s each, serialised, never overwriting an existing log):
`nfinit(g)`, `idealprimedec` over descentPrimes, emit the
valuation-parity matrix V with its dec order in the same log.

- t9: assert |S_K| = 23 (= ambientDim 32 − t 9); V is 23 × 32;
  a0..a8 valuation 0 at all 23 primes; a9..a31 block a permutation
  matrix. Log `drafts/pari_20261220_t9_sgen_valuations.log`.
- t10: assert |S_K| = 29 (= 39 − 10); V is 29 × 39;
  a0..a9 valuation 0 at all 29 primes; a10..a38 block a
  permutation matrix. Log `drafts/pari_20261220_t10_sgen_valuations.log`.

If either stalls or the block is not a permutation: fallback is φ
on all ambient columns (32 / 39), δ_S-unit ≤ ambientDim − rank.
Until V or the fallback lands, quote "δ_unit (units) ≤ t − r;
S-unit identification owed", with δ_class status, slack, and route
in the same sentence.

## 4. Step 4: class half — asymmetric, do not symmetrise

- **t10 quotient is the only live certify slot in this pair, and
  it is gated, not queued.** `bnfcertify(bnf,1)` = 1 ⇒ δ_class=0,
  leaving δ_unit ≤ 5 — which Step 2 is expected to pay in full.
  But t9 quotient expired @900s at log10|d_K| ≈ 30.7 and t10 is
  larger (≈35.5); the t9 diag shows the time going into the
  generation check (`passing p` up to 12.5M of a 47.6M bound at
  expiry), so a quotient slot is a machine-commitment decision
  for Jason with cap + log name registered before launch, e.g.
  `T=10 MODE=quotient timeout <cap> gp -q drafts/certify_one.gp
  > drafts/pari_<date>_t10_quotient1.log` via `certify_one.gp`
  only (clgp/fu asserts built in). No cap is authorised by this
  sheet. If it expires: record, stop, class half stays unbounded;
  closure then needs a non-certify bound dim Cl_S[2] ≤ 5 − δ_unit^hi.
- **t9: no certify slot.** Full, quotient, and diag all expired;
  pre-registered no-rerun under current caps. With δ_unit = 0
  (Step 2 expected), t9 needs dim Cl_S[2]_true ≤ 3 from a
  non-certify method — the tightest class budget in the t9–t12
  set. Its value until then is as the diagnostic field, not a
  closure candidate. Do not quote "slack 2" without "δ_class
  unbounded, both certify routes expired".
- Killed for both, do not re-staff: blind full-certify reruns,
  regulator/Minkowski/analytic/genus bounds, GS slot (§0),
  Magma (no licence).

## 5. Order and acceptance

Order: Step 1 loader → Step 2 t10 φ → Step 2 t9 φ → Step 3 V
(t10, then t9) → Step 4 decision (Jason) on t10 quotient.
Steps 1–2 are light Python and should not wait for a CAS slot;
Step 3 is the only CAS work this sheet queues outright.

A field closes (rank-bound, provisional on B1/B2a) exactly when a
single sentence can carry: δ_unit^hi from φ rows + V (or ambient
φ), δ_class^hi from quotient=1 or a named class bound, sum ≤
slack (2 / 5), route named, σ status stated separately (t9
cond1=0 owed regardless; t10 cond1 computed-ambient only).
Anything less is a half-result and moves no GRH label.

## Friction footer

- Trouble: t9's v3 export quietly breaks the standing "all σ
  cond1=1" summary (cond1=0, kerSigmaDim=1) while its slack 2
  invites δ-route closure language for the whole field; t9/t10
  exports carry fuCount/clgpOrder that C13's lacked, so copying
  the C13 loader asserts verbatim either crashes or asserts
  nothing where data exists; GS d ≤ 8 at both fields looks
  C13-like but needs shaves of 5/3, not 1.
- Rule: every δ sheet re-reads the current v3 RESULT lines
  (kerDim, slack, cond1) before quoting budgets, and states σ
  status beside slack; loader asserts are written per-field from
  the actual export schema; GS numbers travel with the shave
  size they would need at that field's slack.
- Expected effect: two 300s pure-Python runs either set
  δ_unit = 0 at both fields (isolating δ_class ≤ 2 / ≤ 5 as the
  sole GRH debt, rank-bound) or bound it inside slack; no
  certify cap is spent or extended on spec, and t9's σ debt is
  not papered over by a δ close.
