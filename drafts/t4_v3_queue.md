# t4 v3 uniformity re-export — exact queue (swarm12 4/10)

Status: **QUEUED, not run.** No `drafts/t4_selmer_fast_v3.gp/.json`
exists yet. Main agent only, serialized, one heavy CAS at a time;
nothing committed/pushed/submitted without Jason approval. This
sheet is the queue entry that discharges plan.md order item 2's
remaining half (t5 v3 landed 2026-12-20; t4 still owed) and
OBLIGATIONS row 38 / §11 P1 ("no t4 v3 yet").

## 0. Why still owed when kerDim=1, s=1 already

Mathematically nothing is missing; provenance/uniformity is:

- t4 v2 (`drafts/pari_20261219_t4_selmer_v2.log` RESULT +
  `drafts/t4_v2_verify.log` PASS, VERIFY_EXIT:0) already has
  rank=13, kerDim=1=threshold, slack=0, kerDimUpper=1,
  Md0ok=1, **kerEqD0=1**, certifyMode=2/certifyResult=1
  (external `drafts/pari_20261219_t4_certify2.log`, cert=1),
  sigma_rank=9/9, cond1=1, g0ok=1, isoUsed=0, depUsed=0.
  Ker bound is unconditional; that does not change.
- But v2 sigma was computed wrt `Bmat=<d0>` by construction
  (exporter header "Sigma wrt Bmat=<d0>; cond1 canonical only
  if ker=<d0>", call site passes `matrix(14,1,i,j,d0[i])`,
  provenance flag "…wrt <d0>, canonical only if ker=<d0>").
  s=1 matches kerDim=1 **only because ker=⟨d0⟩ happens to
  hold** (kerEqD0=1, kernelBasis 14×1 = d0 column,
  d0Coords=[1], sigmaMatrix 9×1). The v2 artifact itself
  never asserts sigma was taken on the full kernel basis —
  a reader/verifier must chain kerEqD0 to rescue cond1.
- Every sibling now carries the uniform full-basis form:
  t5 v3 (s=2), t6/t8 v3 (s=3), C19 (s=6), all
  "Sigma wrt Bmat=full kernel basis (s=kerDim); cond1
  canonical", and the generic verifier asserts
  sigmaCols=kerDim. t4 is the last v2-shaped sigma in the
  set. Until v3 lands, STATUS/plan/OBLIGATIONS must keep
  "t4 σ uniformity re-export owed / cond1 quotable only
  trivially" — quoting t4 cond1/cond2 off v2 without the
  kerEqD0 caveat is exactly the swarm10 s=1 blocker wording
  failure, even though here it is numerically harmless.
- Expected v3 delta is therefore **provenance-only**: since
  kerBasis column = d0 exactly and d0coordsSig=[1], Bmat is
  the identical 14×1 matrix, so sigmaMatrix (9×1),
  sigma_rank=9/9, cond1, and every numeric field should
  reproduce v2 exactly. Only provenance script/sha256/date,
  the sigmaPairing flag text, and the generated header/call
  site change (schema string stays `t4-selmer-fast-v2`,
  schemaVersion=2 — cf. t5/t6 v3 JSONs). Any numeric
  difference vs v2 is a stop-and-diagnose event, not a
  result to quote.

## 1. Generate (light; no CAS slot)

`drafts/make_exporter.py` is already patched to full-basis
(header line, `d0coordsSig` solve + span assert, call site
`sigStageFast(..., kerBasis, d0, d0coordsSig)`, provenance
flag). Regenerate with the v2 header's exact parameters,
only the output name changed v2→v3 (mirrors t5 v2→v3):

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 4 14 '[2, 3, 23, 282809]' \
  '[3, 3, 2, 1]' '[[-1, 2, 5], [-1, 3], [5, 23], [3, 282809]]' \
  drafts/t4_selmer_fast_v3.gp --schema2 --certify-mode 2 \
  --certify-result 1 \
  --certify-log drafts/pari_20261219_t4_certify2.log \
  --branch zone3 --expected-ker 1
```

Do not hand-patch the generated `.gp` (regeneration
overwrites); fix `make_exporter.py` instead.

Pre-run gates (all must hold before taking the CAS slot):

1. Header: "Sigma wrt Bmat=full kernel basis (s=kerDim);
   cond1 canonical." and JSON path
   `drafts/t4_selmer_fast_v3.json`; verify line names
   `--expect-t 4 --expect-primes 2,3,23,282809` + v3 JSON.
2. Call site passes `kerBasis, d0, d0coordsSig` with the
   `d0 not in span of kernel basis` assert; no remaining
   `matrix(14,1,i,j,d0[i])` sigma call; provenance flag
   reads "wrt full kernel basis s=kerDim".
3. Stale-constant grep audit on the generated file
   (13/17/18/28, old primes, `t4_selmer_fast_v2` strings —
   the only tolerated v2 strings are schema
   `t4-selmer-fast-v2` and the certify-log name
   `pari_20261219_t4_certify2.log`). Note: generated header
   run-line log name is stale template text
   (`pari_20261219_t4_selmer_fast1.log`) — ignore it, use
   §2's log name; do not overwrite the v1/v2 logs.
4. `diff drafts/t4_selmer_fast_v2.gp drafts/t4_selmer_fast_v3.gp`
   confined to: header name/paths/sigma line, sigma call
   site (+d0coordsSig block), sha256sum target, provenance
   script/flag, JSON rm/write path, RESULT json= path.
   Anything else = stop, exporter drift.

## 2. Run (one heavy CAS slot, cap 900s — same cap as v2/t5 v3)

```sh
cd ~/workspace/goormaghtigh-lean
{ echo "START t4 v3 full-kerBasis export cap900 $(date -u +%FT%TZ)"; \
  sha256sum drafts/t4_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t4_selmer_v3.log
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
  gp -q drafts/t4_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t4_selmer_v3.log 2>&1; echo EXIT:$? \
  >> drafts/pari_20261220_t4_selmer_v3.log
```

(If run on a later date, date the log filename accordingly;
never reuse/overwrite `pari_20261219_t4_selmer_v2.log` or
`..._fast1.log`. v2 wall time was seconds-scale, so 900s is
headroom, not an expectation — EXIT:124 = expiry/failure,
do not silently extend the cap.)

Acceptance gates (all required; GP exits 0 on syntax error,
so EXIT:0 alone is never sufficient):

- `EXIT:0` **and** RESULT line present **and**
  `drafts/t4_selmer_fast_v3.json` present.
- RESULT exactly:
  `RESULT t4_selmer schemaVersion=2 rank=13 kerDim=1 threshold=1 slack=0 kerDimUpper=1 gate=PASS_threshold Md0ok=1 kerEqD0=1 certOk=1 certifyMode=2 certifyResult=1 sigma_rank=9/9 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t4_selmer_fast_v3.json`
- Log shows `certifyMode=2 certifyResult=1` merged from
  external certify2 log (not rerun in-script),
  `modelBadPrimes=[2, 23, 282809] omittedModelBadPrimes=[]`,
  `minimalS size=10 rank=9 kerDim=1`, spans 3/3, 3/3, 2/2,
  1/1 at v=2,3,23,282809, `sigmaFast rankAug=9/9 … cond1=1
  g0ok=1`.
- Numeric-identity gate vs v2 (§0): diff v3 JSON against
  `drafts/t4_selmer_fast_v2.json` — differences only in
  provenance (script/sha256/date/flags). Any other field
  moving (M, kernelBasis, sigmaMatrix, witnesses, …) =
  FAIL, diagnose before quoting anything.

## 3. Verify (light; same slot, after §2)

```sh
cd ~/workspace/goormaghtigh-lean
{ sha256sum drafts/t4_selmer_fast_v3.gp drafts/t4_selmer_fast_v3.json; \
  python3 drafts/generic_selmer_verifier.py --canonical \
    --expect-t 4 --expect-primes 2,3,23,282809 \
    drafts/t4_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t4_v3_verify.log 2>&1
```

Acceptance: `PASS (0 errors, 1 warnings)`, `VERIFY_EXIT:0`,
notes `certify flag: CERTIFIED (mode=2, result=1)`,
`t=4 ambientDim=14 rank(M)=13 kerDim=1 threshold=1`,
`stollSigma sigmaCols=1 kerDim=1 s=1`, witness families
point=8, quadpair=1; the single warning is the standing
quadpair square-in-extension audit note (exporter-asserted;
verifier: shape + norm-square + bounded Hensel only) —
recorded, not a PASS blocker, same as v2/t5 v3. `--canonical`
additionally requires certifyMode=2, certifyResult=1,
expectedKerDim=kerDim, omittedModelBadPrimes=[].

## 4. On PASS — wording unlocked / fold-in owed

- t4 cond1 becomes quotable in the same uniform form as
  t5/t6/t8 v3 ("full-basis s=kerDim=1, cond1=1"), no
  kerEqD0 caveat chain; cond2/halving preconditions on
  sigma shape are then uniform across t4–t8 (halving itself
  still separately gated/repriced — v3 alone is no cond2
  claim, and at s=1 cond2 remains the trivial d0-line case).
- Main-agent md fold-in (not this sheet): STATUS.md,
  plan.md order item 2 → discharged, OBLIGATIONS row 38 +
  §11 P1 t4 lines, README if it carries the caveat; cite
  `drafts/pari_20261220_t4_selmer_v3.log` RESULT +
  `drafts/t4_v3_verify.log` PASS. Keep v2 log/JSON as
  provenance; do not delete.
- On any FAIL gate: quote nothing new; v2 ker bound +
  unconditional status stand unchanged, uniformity debt
  stays open, record failure mode in status sheet.

## Friction footer

- Slowed: "owed" reason is scattered (status_2217 blocker,
  plan item 2 delta, OBLIGATIONS row 38/§11, v2 header);
  no single sheet said provenance-only. This file is that
  sheet — future uniformity queues should state numeric-
  identity expectation up front.
- Guessed: nothing numeric; expected RESULT/verify lines
  copied from v2 log + t5 v3 pattern, labelled expected,
  not results. Log date in §2 assumes 2026-12-20 run.
- Rule: when s already equals kerDim trivially, say
  "uniformity/provenance re-export, numeric identity gate
  vs prior JSON" in the queue title line so it is never
  mistaken for new mathematics or skipped as done.
