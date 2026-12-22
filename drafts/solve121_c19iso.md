# solve121 (Lane7) — C19 iso DISCHARGED at frozen cap120 + cond2 pins unchanged

**Verdict: H2 OPEN, closes=0, but C19 isoUsed 1→0, kerDimUpper
7→6=kerDim, s=6 exact (GRH=1), v=2 span 18/18 certified.**
Cap400 was NOT used and is now moot for C19 (no Jason decision
owed on it): exactTests=105 < frozen default cap120, capHit=0.
Span of known generators still 5/6, gap c5+c6=1 — that, not iso,
now blocks enlarged-Γ emit / saturation A/B. GRH, delta_paid,
Coleman/saturation labels unchanged; discharge closes no leaf.

## Slots (correct ref, RESULT+EXIT in slot.log)

1. Toy (lane121 owed first GP run of exporter graft):
   `gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/lane121_c19iso_exporter_v4.gp
   -f env=C19V4_TOY=1 -f inner_timeout_seconds=120
   -f timeout_minutes=20` — run **51167788804**, head 20a83e2,
   `RESULT c19_v4_toy pass=1 r=[1, 0, 1, 0, 1, 1] tests=6
   prec=40 issquareQp0=0 exactTests=6` + `EXIT:0`
   (`solve121_c19iso_toy_slot.log`), identical to fast-v4 toy
   51161922372. Exporter blob 1e40250f… identical local↔ref
   (checked gh api at both dispatch heads).
2. Full exporter, **default cap120** (no C19V4_EXACT_CAP env;
   cap400 not authorised, not set), inner2400/to60 — run
   **51168049992**, head b0d15f3, elapsed 676s:
   `RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1
   g0ok=1 isoUsed=0 depUsed=0 exactCertAccepted=1 exactTests=105
   exactMs=6940 exactControlTests=12 exactControlAccepted=12
   exactErrors=0 exactCap=120 exactCapHit=0 GRH=1` + `EXIT:0`
   (`solve121_c19iso_full_slot.log`, harvested artifact slot.log).

Exact-test anatomy (105 exactDiag lines): controls 12/12 accept;
hensel_fail 92/92 reject (m3 81 + m4 11, Route A dead at C19 as
at t17 — baseline exactTests 90 after m3, 104 after m4); first
Route-B m5 candidate accepted: coeffs [-1,-1,0,-1,-1,1],
comps=[[5,1,5,0,[0,0,0,0,0,0]~]], span 17/18→18/18 at
tried=37. Pricing extrapolation (cap400 needed) was pessimistic
exactly as at t17 (72<120); swarm116 "cap120 truncates, not
recommended" is superseded by outcome — no truncation occurred.

## Export + verifier + drift (acceptance, swarm116 §4)

- Fresh export `solve121_c19iso_export.json` sha256
  28e615b4…b229 (pinned c19_selmer_export.json af8a7938…c3286
  NOT overwritten; coordinator decides pin succession).
- `generic_selmer_verifier.py` on it: **PASS 0 errors /
  3 warnings**, VERIFY_EXIT:0 (`solve121_c19iso_verifier.log`);
  witness families point=27 quadpair=2 divpoly=15 (iso=0),
  ALGEBRAIC-B2a iso warning GONE, kerDimNoIsoRows recomputed=6.
  Remaining warnings: GRH-conditional, fieldDisc cofactor,
  exporter-asserted square certs (exact-component included).
- Drift vs pinned (verify script, all PASS): stollSigma,
  testCoeffs, testLabels, d0, d0Coords [1,0,1,0,0,0], kerDim,
  ambientDim, kernelBasis, rowLabels IDENTICAL; only
  isoUsed 1→0, kerDimUpper 7→6, localMatrix row25 (iso row →
  exact m5 row), witness idx17 (iso → divpoly
  [-1,-1,0,-1,-1,1] exact-component), projComplement/
  leftKernelBasis consequents, provenance/timings.
- `solve121_c19iso_verify.py` EXIT:0, fails=0, state=discharged
  (`solve121_c19iso_verify.log`).

## cond2 consequence

Landed C19 cond2 production (`halving_c19_prod_v6_n200_20261220.log`:
`RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 |Y|=4
N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`,
EXIT:0) is **not displaced**: sigma/testCoeffs/d0Coords are
byte-identical in the iso0 export, so its halving pins carry
over unchanged; only the isoUsed label on that row is stale.
Per swarm116 §4 it is retired/relabelled only by a successor
spec (coordinator), never silently — until then quote cond2
whole: q_computed, GRH=1, s=6, iso now discharged separately.
No cond2 rerun needed on drift grounds. Enlarged-Γ cond2 /
saturation A/B now blocked only by closing generator (span
5/6, c5+c6=1); saturation spend gate = generator only.

Scope `drafts/solve121_c19iso*` only, no commit/push, no local
Lean, no Magma/R3, caps frozen (cap120 default used).

RESULT solve121_c19iso iso=DISCHARGED isoUsed_1to0 kerDimUpper_7to6 kerDim6 s6_exact_GRH1 span_v2_18of18 toy_run51167788804_RESULT_EXIT0 full_run51168049992_RESULT_EXIT0_elapsed676 exactTests105_cap120_capHit0 exactCertAccepted1_m5_coeffs_-1_-1_0_-1_-1_1 controls12of12 hensel_fail92of92_reject exactErrors0 sigma39of39_cond1_1 export_sha28e615b4 verifier_PASS_0err3warn_iso_warning_gone drift_sigma_testCoeffs_d0_identical cond2_qcomputed_pins_unchanged_relabel_successor_spec span_gen5of6_gap_c5plusc6_1 cap400_moot_not_used grh=1 delta_paid=0 closes=0 git=0 lean_local=0 EXIT:0

## Friction footer
- Slowed: /tmp 99% full broke artifact download again
  (gh-artifact zip); recovered with TMPDIR under drafts/ +
  extracted only slot.log/export, deleted the all-drafts dump.
  Remote head moved between toy/full dispatch; blob-identity
  check (1e40250f) needed each time. Background gh-watch
  completion arrived while run still in progress — status
  rechecked via gh run view before harvesting.
- Guessed: cap120 attempt against pricing "not recommended"
  (labelled truncation risk pre-registered in verify script);
  outcome accept at test 105. Nothing numeric guessed.
- Rule that would help: heavy-slot artifact should contain
  only slot.log + target outputs, not cp drafts/*.log|*.json
  (whole-drafts dump = /tmp blowup on every harvest);
  measure: next harvest downloads <5MB with no TMPDIR trick.
