# δ t15 Slot V — build/dispatch sheet (R2, second in order)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy
CAS run to write it; writing it launches nothing. Companion:
`drafts/t15_slot_v_design.md` (design, numbers redone there),
`drafts/delta_t16_slotv_exact.md` (t16 first in R2 order),
`drafts/finish_delta.md` (δ staffing). If pins here disagree
with the design sheet, stop — do not dispatch off either.

## 0. Artefact existence (re-hashed at writing)

- Script `drafts/t15_sgen_valuations.gp` EXISTS (design sheet
  said "does not exist yet" — superseded), 14,500 B,
  sha256 `814e0a862aa9cab0175f26747e4d1d64d385711a1572d9f67d34932259a2b5c4`.
  WRITTEN, NOT RUN (no t15 sgen log in drafts at writing).
- Export `drafts/t15_selmer_fast_v3.json` sha256
  `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3`
  (matches design pin), 68,306 B.
- Log name frozen: `drafts/pari_20261221_t15_sgen_valuations.log`
  (absent at writing; never overwrite, `test ! -e` locally;
  on GHA the artifact `slot.log` is the record, folded to
  this name by main on landing).

## 1. δ accounting, quotable whole

t15 Branch A: deg 29, signature (1,14), kerDim =
kerDimUpper = 5 (isoUsed = depUsed = 0), thr 12, honest
slack **B = 7**, ambientDim 38, |S_K| = 23 (1 above 2,
e = 29; 22 odd). δ_unit^hi = 0 landed
(`delta_unit_legendre_t15_20261220.log`, rank=15).
Remaining debt exactly **δ_class^hi ≤ 7**. clgpOrder 1 /
fuCount 14 are GRH-conditional export values (certify
never landed at t15), never quoted as certified.
d_GS = 9 conditional on unproved 2-tower finiteness —
quoted only with that hypothesis in the same sentence;
shave needed 2, only paying combo (c,s) = (0,2); (1,1)
does not pay at t15. Route A dead at every t in its
reciprocity form; R2 coord-0 is the live line, t15 second
after t16.

Pre-registered expectation: rankV=23, kerVdim=15 =
span{a0..a14}, permBlock=1, unitValsZero=1, dyadicRank=15.
That expected shape is a **kill** for (0,2) from computed
units (dyadic injection ⇒ s ≤ 1 < 2), plus S-unit
identification discharged and dec order pinned. It is not
δ_class progress and must not be quoted as such. A paying
surprise (kerVdim > 15, or dyadicRank < 15) forces δ
re-derivation before any quote.

## 2. Exact dispatch (GHA heavy-slot, parallel-safe)

Venue: GitHub Actions `heavy-slot.yml` (runner 15 GiB;
local balloon gate B+D does not apply on the runner —
gate precedence recorded here at dispatch, per friction
rule). Cap frozen **300 s** inner timeout; no extension
in-slot; expiry = "dyadic rank / ker V unmeasured", never
"cap binds" by default.

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=gp -f target=drafts/t15_sgen_valuations.gp \
  -f inner_timeout_seconds=300 -f timeout_minutes=30
```

Preconditions: script+export committed at the dispatched
head (verify sha256s above against `git show HEAD:...`
before dispatch); one dispatch per target (per-target
concurrency group); GP version on runner is apt pari-gp,
not Sage-env 2.17.4 — version from install step rides
the log, provenance quoted whole. No `bnfcertify`, no
`bnfinit` in script (nf only); if the script as committed
calls either, stop and fix the script scope first.

Local fallback (only if GHA unavailable and gate B passes
at launch minute, MemAvailable ≥1024 MiB + SwapFree
≥512 MiB, logged): design sheet §2 command verbatim with
the 20261221 log name. Never lower the gate or shrink
parisize to force a local launch.

## 3. Acceptance bundle (conjunctive)

PASS requires all of: run EXIT:0 **and** exact RESULT line
`RESULT t15_valuations rankV=<r> kerVdim=<38-r> permBlock=<0|1> unitValsZero=<0|1> dyadicRank=<r2> decPinned=1`
in slot.log (missing RESULT = failure even on EXIT:0 —
GP exits 0 on syntax error, measured 2026-12-21 paircheck);
stage lines V0–V3 with asserts (export sha, deg/sign/disc/
index, dec counts [1,4,4,5,5,4], |S_K|=23); elapsed +
peak RSS from `/usr/bin/time -v`; head sha in log header.
Main folds log to the frozen name + STATUS/plan/OBLIGATIONS
same turn; labels (GRH-conditional, Stage-1, finiteness
hypothesis) travel with every number.

## 4. Outcome tree

- **Expected (23/15/1/1/15):** identification discharged,
  dec order pinned, (0,2) dead from computed units; δ
  queue moves to t10 / R4 / R6 decision; t15 cond2 and
  Coleman debts unchanged, GRH label stays.
- **kerVdim > 15:** extra ker V vectors printed verbatim;
  STOP δ quotes, re-derive accounting (computed Cl[2]-dual
  candidates) before staffing GS.
- **dyadicRank < 15:** candidate count reopens; re-derive
  s cap before quoting; do not staff (★) search off the
  old cap.
- **Assert FAIL / no RESULT / EXIT:124:** slot unspent in
  substance; record verbatim, fix in script scope, fresh
  dispatch; cap never auto-extends.

## Friction footer

Design sheet said script "does not exist yet" while it
sat in drafts — artefact-existence + sha re-hash at sheet
writing is mandatory, stale existence claims misstaff
slots. Venue move (local gate B → GHA) must name the
superseded gate in the dispatch sheet itself, not in chat.
Expected-shape = kill must be pre-registered in the same
sheet that queues the slot, else "Slot V PASS" gets quoted
as δ progress. Next t15 δ artefact must be the Slot V
log, not another design sheet.
