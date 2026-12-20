# STATUS append sheet 2026-12-19 12:50 PST

Append verbatim to STATUS.md after the 11:52 PST update and the
12:13 PST append block (drafts/status_append_1213.md — if that
sheet has not been applied yet, apply it first; this block assumes
it). STATUS.md itself untouched by this sheet.

## Append block

```markdown
## Update 2026-12-19 12:50 PST
- t=20/21 finite certificate GENERATED, check RUNNING, not yet
  green: h2_t20_t21_finite.lean (741 lines, generator
  drafts/gen_t20_t21_finite.py + manifest
  drafts/gen_t20_t21_finite.manifest.json; t=20 bound 1800000,
  step 2460, sieve primes 5/11/41/17/23, 19 survivors, 78
  decides; t=21 bound 12800, step 12, sieve primes 29/17/59/47,
  24 survivors, 90 decides; witness primes <=53). Serialized
  check launched 12:50 PST under timeout 900
  (drafts/check_20261219_t20_t21_finite.log, header only at
  launch, memory already 7.3/7.8 GiB used). No EXIT recorded
  yet: t=20/21 Branch A are NOT closed until EXIT:0 lands in
  that log. On EXIT:0, combined with checked constA=202/100
  height bounds (t20 y<1800000, t21 y<12800), t=20/21 Branch A
  close outright and C70 ECM / degree-41 bnfinit stay parked
  permanently; on timeout/failure they revive per
  drafts/cas_queue_reorder_1137.md. Do not cite the Python
  sweep or the manifest as discharge.
- C7 Selmer export: beta-span failure DIAGNOSED as candidate
  restriction bug, not mathematics (drafts/c7_beta_span_diagnosis.md):
  target span 6 = dim Im delta_2; the valuation!=0 filter in
  the local loop discards every fractional candidate (infinity
  disk family, v2(f(y0))=-24), leaving only even integers,
  which span 2/6. Patch designed in drafts/c7_export_v2_patch.md
  (exporter backed up as drafts/c7_selmer_export_v1.gp.bak).
  Reruns v2/v3 (drafts/pari_20261219_c7_selmer_v2.log,
  pari_20261219_c7_selmer_v3.log) reproduce field+certify
  (bnfcertify=1, index 64, S-classgroup trivial, norm rank 5)
  but neither log contains a RESULT line, a Selmer matrix,
  kerDim, sigma rank or cond1; v3 still shows v=2 beta span
  2/6 at log end and d0 differs from v1/v2
  ([0,1,0,0,0,1,1,0,...] vs [1,1,0,0,0,1,1,0,...]) with no
  recorded explanation. No gp process running at 12:50 PST.
  C7 s=1 is still NOT computed; do not quote d0 fragments.
  Next: reconcile v3 d0 change + span, rerun patched exporter
  serialized with RESULT/EXIT recorded, verifier same slot.
- Idealstar cross-check apply sheet drafted
  (drafts/idealstar_c7_apply.md), not yet applied/run; nfhilbert
  pairing remains primary, idealstar is cross-check only.
- C13/C19 unchanged: GRH-CONDITIONAL (full bnfcertify EXIT:124
  at 11:52), quotient certify after C13 export; Coleman
  general-t gate argument Jason-supplied, local audit + Sage
  log D0 (g=12,18) + exported alpha rows still owed.
- H2 still OPEN. Everything uncommitted; nothing pushed/submitted
  (Jason: leave uncommitted until both walls finished).
```

## In-place corrections owed in STATUS body (pointers, not rewrites)

- All pointers from drafts/status_append_1213.md still owed if
  not yet applied (Selmer "no matrix yet", C13 certify "running",
  lead gate "neither passed nor failed", t=20 ECM gate).
- 11:52 update bullet "Sweep cert next" — superseded: certificate
  generated, check running under timeout 900 from 12:50; pointer
  to 12:50 update.
- 11:52 update bullet "Q1 C7 Selmer export launched" — superseded:
  ran, failed beta span, diagnosed, v2/v3 reruns incomplete
  without RESULT; pointer to 12:13/12:50 updates.

## Do-not-write list

- No "t=20/21 closed" until finite-certificate log shows EXIT:0.
- No "C7 Selmer s=1" / kerDim / cond1 — no run has produced a
  matrix; v3 d0 change unexplained.
- No unconditional C13/C19 h_K; no locally-verified C13/C19
  Coleman gate.

## Friction footer

- Trouble: two CAS reruns (v2/v3) left logs with no RESULT/EXIT
  and an unexplained d0 change, while a memory-heavy Lean check
  (7.3/7.8 GiB at launch) started with the CAS state unresolved;
  STATUS append sheets (12:13) also sat unapplied while new
  updates accumulated, so append order itself became ambiguous.
- Rule: every CAS/Lean launch records timeout, expiry clock-time
  and expected RESULT/EXIT token in STATUS at launch (not on
  completion); a log without RESULT/EXIT is labelled INCOMPLETE
  same turn and never quoted for fragments; append sheets state
  their prerequisite sheet and are applied before the next sheet
  is drafted. Pre-flight memory check before serialized Lean
  when used >6 GiB.
- Expected effect: no orphan logs, no fragment-quoting, STATUS
  append order never in doubt; check outcomes route immediately
  (close t=20/21 vs revive ECM/bnfinit) instead of waiting on
  log archaeology.
