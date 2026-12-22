# lane124-9 audit — no-mistakes check at head 03f0dea

Scope: claims for t15/t16 margins, t17 iso, C19 iso, saturation,
assembly fields, checked character-for-character against banked
slot.logs / RESULT lines in tree at `03f0deadc58242ab12ceedea30969e510191e923`.
No commit, no Lean, no dispatch. Verdict: **H2 OPEN, closes=0,
delta_paid t9 only; no headline claim below is false, but 6
quotable-form overclaims / stale folds flagged (F1–F6).**

## 1. t15/t16 margins — VERIFIED, with alpha + stale-fold flags

Exact log `drafts/lane118_delta_harness.log`:
```
RESULT lane118_delta_harness t15_complete=16/16 t15_records=78490
t15_W=44.676758 t15_margin_record_level=+2.488271 t16_complete=32/32
t16_records=412437 t16_W=49.022508 t16_margin_record_level=+2.216737
record_level_accepted_t15=1 record_level_accepted_t16=1 dupes=0
integrity_problems=0 alpha_reverified=0 delta_paid=0 poitou_owed=1
grh=1 closes=0
EXIT:0
```
Bank log `drafts/lane118_delta_bank.log` ends
`runs_ok=44 … alpha_in_extract=0 alpha_bound_by_slotlog_sha256=1
… delta_paid=0 closes=0` + `EXIT:0`; every shard RESULT_LINE
carries `skipped=0 … delta_paid=0 grh=1`, `exit_line=EXIT:0 ok=1`.

- **F1 (stale canonical, underclaim):** STATUS.md lane114-117 fold
  still headlines t15 `+2.4883` / t16 `+2.2167`, lane117 hybrid
  `+2.488294/+2.216736`, "record-level acceptance refused both —
  shard record logs not banked"; OBLIGATIONS.md:86 same. No
  `2.488271` anywhere in STATUS/README/OBLIGATIONS/plan.
  Lane118 supersedes that (record-level MET); canonical fold owed.
  Quote exact `+2.488271/+2.216737`, not the 4dp roundings, as exact.
- **F2 (overclaim if bare):** "exact-verified" alone overclaims.
  Acceptance is record-level `(p,r,e,W)` only:
  `alpha_in_extract=0 alpha_reverified=0`; alpha exactness is the
  earlier lane114/lane115-116 claim bound by slot.log sha256, alpha
  records for t15 4tail+5–15 and t16 0–31 are not in-repo.
  Margin ≠ paid: `delta_paid=0 poitou_owed=1 grh=1` in every log.

## 2. t17 iso — VERIFIED exact

`drafts/lane115_t17_slot.log` (kind=python,
target=drafts/t17_v4_dispatch.py, head=d1b629de…):
```
RESULT t17_selmer … kerDim=5 … kerDimUpper=5 … sigma_rank=35/35
cond1=1 … isoUsed=0 depUsed=0 exactCertAccepted=2 exactTests=72
… exactControlAccepted=7 … exactErrors=0 exactCap=400 exactCapHit=0
RESULT t17_v4_dispatch … finding=routeb_discharged kerDim=5
kerDimUpper=5 isoUsed=0 … exactTests=72 … exactCap=400
exactCapHit=0 … control=7/7 depUsed=0 GRH=1 closes=0
EXIT:0
```
Matches STATUS (run 51136831968, isoUsed 2→0, kerDimUpper 7→5).
Ceilings mandatory: `GRH=1`, certifyMode=0 in log; cap400 was set
but **not load-bearing** (72 < old cap 120) — never quote
"cap400 discharged it" as if the raise was needed.

## 3. C19 iso — VERIFIED exact, provenance split flag

`drafts/solve121_c19iso_full_slot.log` (kind=gp,
target=drafts/lane121_c19iso_exporter_v4.gp, head=b0d15f30…):
```
RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1
isoUsed=0 depUsed=0 exactCertAccepted=1 exactTests=105 exactMs=6940
exactControlTests=12 exactControlAccepted=12 exactErrors=0
exactCap=120 exactCapHit=0 GRH=1
EXIT:0
```
Toy slot.log likewise `pass=1 … exactTests=6` + `EXIT:0`.
Matches STATUS (51168049992, isoUsed 1→0, exactTests105<cap120,
cap400 moot/not used, GRH=1, span still 5/6 gap c5+c6=1).

- **F3:** `kerDimUpper 7→6`, `s=6`, span 18/18, verifier
  PASS 0err/3warn are **not in the slot.log**; they come from
  `solve121_c19iso_export.json` (kerDimUpper=6, isoUsed=0) +
  `solve121_c19iso_verify.log` (`RESULT … fails=0 state=discharged`
  + `EXIT:0`) + verifier log (`PASS (0 errors, 3 warnings)`,
  VERIFY_EXIT:0). Quote with that provenance, not "slot.log shows
  kerDimUpper=6". Cond2 row still carries stale isoUsed=1 label
  pending successor-spec relabel (STATUS says this; keep it).

## 4. Saturation — VERIFIED at Coleman ℓ, basis-Γ only; log flags

- moonshot244.log: C13 sat3=sat5=1, t15 sat3=sat5=1 (RESULT+EXIT:0);
  t12 sat3=sat5=1, **t17 sat5=0** (ell5_rank=4/5), t18 sat3=1
  sat5=0 rank5/11 (RESULT+EXIT:0); t17 ell5 supplement is a third
  run with only `stage t17 FINAL … ell5_rank=5/5 sat5=1` +
  `elapsed=408.2s EXIT:0`, **no RESULT line**.
- solve121_sat.log: C19 known-5 `sat3=1,sat5=0` rank5/5 ell3 /
  3/5 ell5, `fullGamma_claimC=NA_span5of6_isoUsed1`, RESULT+EXIT:0;
  t18 `sat3=1_m244,sat5=1(rank11/11)` hits 157,181,197,199,263,281,
  RESULT+EXIT:0. Note t18 sat3 is imported (`_m244`), not
  recomputed in that log.
- lane123_4_t18sat.log independently reproduces t18 5/11→11/11,
  hits `[157,181,197,199,263,281,283]` (283 redundant),
  `scan_complete=0` (early stop, not scanned to cap400),
  RESULT+EXIT:0 — but log also contains `SHELL_EXIT:137` (run1 OOM)
  and a sigterm run2; `elapsed=106.5s` is run3 only (md discloses).

- **F4 (log-backing gap):** STATUS/README/OBLIGATIONS/plan say
  "moonshot244 saturation LIVE 4/5 verified EXIT:0", but
  `lane122_moonshot244_verify.log` and `…_verify_t18.log` contain
  **no RESULT and no EXIT line at all** (truncated; lane123-4 md
  itself flags this). The EXIT:0 exists only in the verify .md's
  RESULT block. Claim is corroborated by moonshot244.log +
  solve121_sat + lane123_4, but "verified EXIT:0" must not be
  quoted as log-backed until a RESULT+EXIT log is banked.
- **F5 (scope):** "all five full-span slices Coleman-ℓ saturated"
  (C13 ℓ3, t12/t15/t18 ℓ5, t17 ℓ3) is exact **only** as:
  basis-only Γ, exact CAS/Python certificate, rank/finite-index
  still GRH-labelled Selmer identification, Lean/LTS transcription
  owed, promotions=0. C19 is **not** saturated at full Γ
  (known-5 sat3=1 only; solve121_sat's `isoUsed1` label is now
  stale post-C19-iso-discharge — do not quote it). Bare
  "saturation discharged / complete" without basis-Γ + C19-NA
  overclaims.

## 5. Assembly fields — fields=6 VERIFIED; fields=5 NOT yet

In-tree `h2_spectral_bridge_full.lean:3104` BridgeInputs fields,
exact: `hg, closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B` = **6** (verify log: `bridge_fields6=1`,
`curve_B_small_no_field=1`, RESULT+EXIT:0).
`drafts/lane123_7_assembly.slot.log`: kind=lean,
target=h2_spectral_bridge_full.lean, head=88b7b304… (not 03f0dea),
axioms `[propext, Classical.choice, Quot.sound]` throughout,
`elapsed_seconds: 50`, `EXIT:0`, **no RESULT token** (Lean-kind
slots emit none — acceptance is kind+target+head+EXIT+axioms).

- **F6 (stale + conditional):** (a) STATUS top line correctly says
  post-apply bridge 51175063366 EXIT:0 fields=6, but README/
  OBLIGATIONS/plan lane123-1 deltas and STATUS's own lane123-1
  section still say "post-apply bridge recheck owed" — superseded,
  fold owed. (b) `closed_small_assembly` artefact
  (drafts/lane123_7_assembly.lean, 784L) is Lean-unchecked;
  lane123_summary "fields 6→5 on slot" is conditional prep.
  Never quote fields=5 until its slot EXIT:0 + apply + bridge
  recheck. (c) Bridge doc-comment on closed_small_assembly
  ("h2_closed_small_assembly.lean absent; coverage 970/970
  script-verified only") is stale vs the 784L/323-branch draft —
  do not quote either number as checked coverage.

## Bottom line for coordinator fold

Quote whole: t15 +2.488271 / t16 +2.216737 record-level (p,r,e,W),
alpha sha-bound not in-repo, delta_paid=0/GRH=1; t17 iso 0,
kerDim=kerDimUpper=5, exactTests72, cap400 not load-bearing, GRH=1;
C19 iso 0, kerDim=6, exactTests105<cap120, GRH=1, span 5/6;
Coleman-ℓ saturation 5/5 full-span slices basis-Γ CAS-only,
C19 full-Γ NA, verify-log RESULT/EXIT missing (F4);
BridgeInputs fields=6, post-apply EXIT:0 at 88b7b30, fields=5
conditional on unchecked closed_small_assembly slot. closes=0.

RESULT lane124_audit head=03f0dea t15_margin=+2.488271_verified_alpha_caveat t16_margin=+2.216737_verified_alpha_caveat t17iso=verified_exactTests72_cap400_not_loadbearing_GRH1 c19iso=verified_exactTests105_cap120_GRH1_span5of6 saturation=coleman5of5_basisGamma_CASonly_C19fullNA_verifylog_no_RESULT_EXIT assembly_fields=6_verified_fields5_conditional_unchecked flags=F1_stale_delta_fold,F2_alpha_bare_exact,F3_c19_provenance_split,F4_sat_verify_log_truncated,F5_sat_scope_C19NA,F6_assembly_stale_owed closes=0 delta_paid=t9_only git=0 lean=0
EXIT:0

Friction footer: brief/headline state lags logs in both directions
(delta record-level MET un-folded; post-apply owed already
discharged); saturation verify .md carries an EXIT its logs lack.
Rule: every "verified EXIT:0" headline names a log file containing
that exact RESULT+EXIT; fold lane118 delta + lane123 assembly into
canonical files before quoting either direction. Guessed: nothing.
