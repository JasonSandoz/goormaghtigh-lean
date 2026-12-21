# δ t10 Slot V — implementation / dispatch sheet

Date: 2026-12-21 (H2 swarm2 8/10). Scope: this file only.
No Lean/git/heavy CAS run to write it; writing it launches
nothing. Design authority: `drafts/t10_slot_v_design.md`
(§0–§5, numbers not re-derived here). If this sheet and the
design disagree on a pin, stop — do not dispatch off either.

## 0. Artefact existence (read at writing, re-read at dispatch)

- Script `drafts/t10_sgen_valuations.gp` exists, tracked,
  179 lines, sha256
  `ca681efd9e515f74344482605749b1d92de00aede808052df74e69473efb6217`.
  WRITTEN, NOT RUN (no `drafts/pari_*t10_sgen*` log exists).
- Export `drafts/t10_selmer_fast_v3.json` sha256
  `339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf`,
  matching the in-script runtime assert (externstr sha256sum,
  repo-root cwd required — GHA checkout satisfies this).
- Script shape verified by reading, not running: nf-only
  (nfinit + idealprimedec + idealval; no bnfinit/bnfcertify),
  function-wrapped `main();` at EOF, coeffs a0..a38 embedded
  verbatim with Python round-trip claimed at writing,
  deviation branch prints ker V basis bit-strings before
  RESULT, final line
  `RESULT t10_valuations rankV=… kerVdim=… permBlock=…
  unitValsZero=… decPinned=1`.
- Local MemAvailable ~342 MiB at writing: below variant-B
  gate (≥1024 MiB + SwapFree ≥512 MiB, Jason defaults
  2026-12-21). Local launch stays queued; GHA heavy-slot is
  the venue (15 GiB runner, per-target parallel concurrency
  since 832c958). Venue change supersedes the design's
  local exact-gp-path discipline only: runner gp is apt
  pari-gp, version logged in the install step, quoted with
  the RESULT (provenance rides the log; ≠ Sage-env 2.17.4).

## 1. Why this slot (quotable whole, from design §0–§1)

t10 Branch A: deg 19, thr 7, kerDim = kerDimUpper = 2
(isoUsed = 0), honest slack B = 5, δ_unit^hi = 0 landed
(`RESULT delta_unit t10 rank=10 dunit_hi=0 slack=5`,
`drafts/delta_unit_legendre_t10_20261220.log`). Remaining
debt exactly δ_class ≤ 5. GS bound d ≤ 8 conditional on
unproved 2-tower finiteness (same sentence as any quote),
shave-needed 3, dyadic rank-10 injection caps s ≤ 1 from
computed units — so expected Slot V outcome is the
pre-registered GS kill + S-unit identification discharge,
not progress toward δ_class ≤ 5. R2 order t16 → t15 → t10;
t16 dispatched 2026-12-21, t10 may dispatch in parallel on
GHA (independent target, separate runner) without leapfrog
concern — serial-lane discipline was local-memory, not
mathematical. Main decides dispatch minute.

## 2. Exact dispatch (GHA, cap frozen 300 s)

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=gp -f target=drafts/t10_sgen_valuations.gp \
  -f inner_timeout_seconds=300 -f timeout_minutes=30
```

- Inner timeout 300 = frozen cap; job timeout 30 is headroom
  only, never an inner-cap extension. EXIT:124 in slot.log =
  cap expiry, recorded, no same-bytes rerun at larger cap
  without fresh pre-registered decision.
- No env/args: script takes none; dispatch args must never
  override pins, S_fin order, or expected shape.
- Acceptance artefact is the uploaded `slot.log` (workflow
  also copies `drafts/*.log` into the artifact; this script
  writes stdout only, so slot.log is the log of record —
  fold it to `drafts/pari_20261221_t10_sgen_valuations.log`
  in the landing swarm, never overwrite an existing log).
- One dispatch for this target at a time (per-target
  concurrency group enforces; a second dispatch queues/
  cancels, it does not double-run).

## 3. Acceptance — conjunctive, RESULT-scored

PASS = all of: slot.log `EXIT:0`; export sha line equals
§0 pin; stages in order, no `stage FAIL`, no GP `***`
error; 29 dec lines (1 above 2, 28 odd) and 29 V-row
bit-strings of length 39; final line exactly:

```
RESULT t10_valuations rankV=29 kerVdim=10 permBlock=1 unitValsZero=1 decPinned=1
```

Missing RESULT = failure even on EXIT:0 (GP exits 0 after
syntax errors — measured 2026-12-21 paircheck). Parse from
slot.log, never from run conclusion alone (paircheck run
concluded success with no RESULT).

## 4. Outcomes (design §3, dispatch-side routing)

- **Expected RESULT** → S-unit identification discharged,
  ker V = computed units, GS Route A dead at t10 in
  writing (s ≤ 1 < 3; d ≤ 8 conditional on unproved
  2-tower finiteness). δ_class still unbounded, GRH label
  unchanged, cond2 row stays GRH-labelled. Record kill in
  `delta_class_queue_v3.md` t10 row + STATUS/OBLIGATIONS
  same swarm; no t10 Slot GS staffed; quotient certify
  remains Jason-gated, unattempted (design §4).
- **kerVdim > 10** → basis in log verbatim; stop, re-derive
  δ accounting before any quote; deviation is not
  automatically good news.
- **permBlock=0 / unitValsZero=0 / |S_K|≠29** → ambient
  defect; identification not discharged; diagnose against
  exporter, no hand-patched coeffs.
- **Timeout / no RESULT / GP error** → failure recorded;
  rerun needs named changed input + fresh decision, cap
  does not grow by queue pressure.

## 5. Bookkeeping on landing

Quote RESULT + EXIT verbatim with run URL, slot.log fold
path, script sha (§0), runner gp version, wall time;
update STATUS/OBLIGATIONS + queue t10 row; supersede
design sheet in place if numbers move, do not stack v2.
Slot never reported as "ran" unless START-equivalent
header + EXIT both in slot.log.

## Friction footer
- Trouble: design sheet (2026-12-20) says "script does not
  exist yet" and prescribes a local exact-gp-path launch;
  by 2026-12-21 the script exists tracked and the venue is
  GHA parallel — a dispatcher following the design literally
  either waits for a local gate that may never pass
  (balloon) or burns a slot discovering the script was
  ready. Expected outcome is a kill that reads like failure
  or, quoted bare, like progress.
- Rule: implementation sheets open with dated artefact
  existence (script/export sha re-hashed, log absent),
  name the venue + which design disciplines it supersedes
  (gp path/version only; cap, pins, acceptance unchanged),
  and pre-register the expected kill as landed-not-failed
  with the finiteness hypothesis attached to every GS
  number.
- Expected effect: one cap-300 GHA slot lands identification
  + GS kill (or a named deviation/defect), δ staffing moves
  to shave-1 fields and the Jason certify decision, and no
  run conclusion is ever quoted without its RESULT line.
