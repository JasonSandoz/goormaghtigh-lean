# swarm78 2/10 — t3 probe GHA dispatch card (exact requeue)

Date: 2026-12-21. Author ran NO Lean / heavy CAS / dispatch; this card
is the exact instruction for the main agent (sole dispatcher). Nothing
here authorizes commit/push/submit — push needs Jason approval for
that push. Sources: `drafts/smallt_t3_probe_ready.gp` (66 lines,
sha256 `9bc5314a5e6ce72ebef7b44e3fa2d553106ad7b4f808acb0630df92a11d03103`),
`drafts/swarm77_smallt_t3_audit.md` (verdict READY, gate B cap300),
`drafts/r1h1_gha_queue.md` §queue-3 (requeue slot), workflow
`.github/workflows/heavy-slot.yml`.

## 1. What / why

t3 G1 field probe, deg-5 `g=x^5+4(x^4+x^3+x^2+x+1)`: nfinit disc/zk,
idealprimedec at p=2,3,23 with [e,f], bnfinit(g,1) clgp/fu. First GHA
attempt run `50846493139` was cancelled by a newer dispatch
(concurrency group `heavy-slot` keeps only one pending run); this is
the requeue, queue position 3 in `r1h1_gha_queue.md` — dispatch only
when slots 1–2 (φ t10 lean, t9 paircheck gp) are finished and their
artefacts downloaded. Closes nothing by itself; PASS unlocks G2 fast
Selmer cap900 (expected FAIL_ker_above_threshold, kerDim=1, slack=−1
pre-registered; no Exact-3/Stoll at t3).

## 2. Pre-flight (all must hold; any failure = do not dispatch)

1. **Pushed target.** `drafts/smallt_t3_probe_ready.gp` at the pushed
   head of branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2` with
   sha256 above. If the local file differs or is unpushed: STOP —
   commit/push only with Jason approval for that push; never dispatch
   hoping checkout sees the local copy (it sees the pushed head only).
2. **No-overwrite.** `drafts/pari_20261219_t3_field_probe1.log` absent
   locally (verified absent 2026-12-21 at card writing; re-check at
   dispatch minute). If present: STOP, read it — it is the artefact,
   never clobber or re-run over it.
3. **Slot free.** No `heavy-slot` run running or pending:
   `gh run list --workflow heavy-slot.yml --limit 5` shows none
   in_progress/queued, and run `50846493139` is completed/cancelled
   (`gh run view 50846493139`). One dispatch at a time, always:
   dispatch → watch to completion → download artefact → next slot.
   Batch dispatch is what ate the first attempt.
4. **parisize decision closed by GHA.** Audit §3.1 (parisize
   2,000,000,000 B ≈1907 MiB vs local gate-B floor 1024 MiB) does not
   apply on the runner (15 GiB): this is audit option (a) by venue.
   Do NOT edit the .gp (no parisize lowering, no other change) — the
   sha256 above is the dispatched artefact. Local gate B+D
   (MemAvailable/SwapFree) is likewise moot on GHA; the workflow's
   Machine report (`free -h`, head sha) is the gate reading of record.
5. **Cap frozen.** Probe cap is 300s of slot runtime (see §4.2);
   `timeout_minutes=30` below is the *job* timeout (apt install +
   checkout included), not a cap raise. No in-slot extension, ever.

## 3. Exact dispatch (main agent only, copy verbatim)

```bash
cd ~/workspace/goormaghtigh-lean
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=gp \
  -f target=drafts/smallt_t3_probe_ready.gp \
  -f timeout_minutes=30
# args omitted on purpose (default ""); gp mode runs:
#   /usr/bin/time -v gp -q drafts/smallt_t3_probe_ready.gp
gh run list --workflow heavy-slot.yml --limit 3   # capture the new run id
gh run watch <RUN_ID> --exit-status               # to completion, no parallel dispatch
gh run download <RUN_ID> -n heavy-slot-log -D /tmp/t3-probe-<RUN_ID>
test ! -e drafts/pari_20261219_t3_field_probe1.log \
  && cp /tmp/t3-probe-<RUN_ID>/slot.log drafts/pari_20261219_t3_field_probe1.log
grep -E 'kind:|target:|head:|START|HEARTBEAT|disc=|dec |clgp=|RESULT|elapsed_seconds|EXIT:' \
  drafts/pari_20261219_t3_field_probe1.log
```

Record run id + EXIT in `drafts/r1h1_gha_queue.md` slot 3 and fold
outcome into live status sheet (+ STATUS/plan/OBLIGATIONS if
material) same turn, quoting log path, head sha, and gp version from
the log (runner apt GP ≠ Sage-env 2.17.4 — provenance rides the log;
certify=1 cite remains `drafts/pari_20261219_t3_certify_toy2.log`,
never toy1, do not rerun certify).

## 4. Acceptance criteria (ALL required before G2 Selmer)

1. Artefact `slot.log` retrieved; header `kind: gp`,
   `target: drafts/smallt_t3_probe_ready.gp`, head sha = pushed head
   carrying the §2.1 sha256; `EXIT:0` present (missing EXIT =
   interrupted/cancelled, not PASS) and `RESULT t3_field_probe`
   present (missing RESULT = failure even on EXIT:0).
2. `elapsed_seconds` ≤ 300 (cap300; expected seconds-scale, certify
   precedent total_ms=24). Elapsed >300 = cap breach: record as
   finding, do not accept, do not extend or silently requeue.
3. RESULT fields: `disc=1430784` (=2^8·3^5·23) with `disc_ok=1`;
   `clgp_order=1`; `fu_count=2`; `n2=1`; `n3`/`n23` transcribed
   verbatim from RESULT (G2 amb=3+n2+n3+n23 = 4+n3+n23 iff n2=1;
   targets=[2,n3−1,n23−1]; amb/targets ONLY from this log).
4. Manual judgements written down, not eyeballed (audit §3.4):
   `zk=` matches {1,z,z²,z³/2,z⁴/2} up to a recorded basis change;
   `fu=` matches u1=−3−z, u2=(−2−4z−4z²−z³)/2 up to recorded unit
   equivalence. START + 4 HEARTBEATs + three `dec p=` lines present.
5. Labels ride every quoted number: bnfinit default GRH-rigorous
   until certify; certify=1 in toy2, merged in-export only at
   schema-v2. No number from this probe is unconditional on its own.

## 5. Failure / abort routing

- Cancelled again (newer dispatch) → record run id, requeue behind
  the cancelling slot; never dispatch a second copy while one is
  pending. Two cancellations = escalate queue discipline, not caps.
- EXIT≠0 / missing RESULT → failure; read log for GP error
  (HEARTBEATs localise nfinit vs bnfinit stage). No rerun without a
  changed hypothesis; any .gp edit = new sha256 + re-audit note.
- Job timeout (30m) → record as expiry finding; cap300 already
  breached long before — never raise timeout_minutes to "fix" it.
- Kill (mathematical): hK>1 (`clgp_order≠1`), disc/basis mismatch,
  or `n2≠1` → stop, re-examine Selmer ambient + rank-1 claim; do NOT
  run G2 exporter on guessed amb/targets.
- PASS → queue G2 fast Selmer cap900 as its own serial slot
  (`smallt_t3_exact.md` §2 step 2); this card authorizes nothing
  beyond the probe dispatch.

## Friction footer

- Trouble: first t3 dispatch (run 50846493139) was silently cancelled
  by a later dispatch — concurrency group `heavy-slot`
  (`cancel-in-progress: false`) still drops the *pending* run, which
  reads as "queued" until it vanishes. Rule (already in
  `r1h1_gha_queue.md`, restated on every card): dispatch → watch →
  download → next; a card must name the run it supersedes/requeues
  and require slot-free verification (§2.3) before firing. Measure:
  zero further cancelled slots; every queue entry carries run id +
  EXIT.
- Trouble: cap300 (probe) vs `timeout_minutes=30` (job) vs local
  gate-B floor (1024 MiB) vs parisize (1907 MiB) are four numbers
  from three sheets; on GHA two are moot and one is easily misread
  as a cap raise. Rule: dispatch cards state venue, which gates are
  moot there, and the runtime cap separately from job timeout
  (§2.4–2.5, §4.2). Measure: next card needs no audit cross-ref to
  decide accept/reject.
- Guessed: runner apt GP version and seconds-scale runtime
  (extrapolated from certify 24ms under gp 2.17.4); both are logged
  per run and acceptance does not depend on either matching.
