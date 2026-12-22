# lane117-3 — t18 C-shape+A1 harvest, wave2 nodup_pi dispatched, all SIGTERM

Verdict: H2 OPEN, closes=0, delta_paid=0. Wave1 C-shape 8/8 PASS and
A1 4/4 PASS (assembly included, so wave3 direct chunks NOT dispatched).
Wave2 nodup_pi x8 dispatched exactly as lane116 and harvested: 0/8,
all 8 killed exit 143 (SIGTERM) at ~61–154s of Lean time, no
EXIT/elapsed line, no artifact. Nodup cost therefore still unmeasured;
this is the lane114/115 ~90s SIGTERM pattern, not a 720s timeout and
not a Lean error. No re-dispatch made (same-shape retry would likely
re-buy the kill; caps frozen).

RESULT lane117_t18c wave1_Cshape=8/8_EXIT0 wave1_A1=4/4_EXIT0_assembly_PASS wave1_B1-B7=7/7_EXIT0_identified wave2_nodup_pi=0/8_SIGTERM143 wave3_chunks=NOT_DISPATCHED delta_paid=0 closes=0 EXIT:1

## Wave1 harvest (ids 51148263484–51148574359, head b314a9f)

All 19 runs completed/success at head
`b314a9f0eae6c5510b9d923a23749f57119fcc8b`, identified by slot.log
target. Verification: artifact slot.log downloaded to /tmp and read
for b1–b5; remaining targets via `gh run view --log` tail, which
echoes slot.log (target/head/elapsed_seconds/EXIT). Note: Lean
slot.logs contain no `RESULT` token — acceptance here is
target+head+`EXIT:0`+elapsed, all present for every wave1 slot.
Artifacts kept in /tmp only (deleted after; each artifact is ~48MB
of banked drafts/*.log+*.json, see friction).

| target | run id | elapsed | EXIT |
|---|---|---|---|
| lane116_t18_b1 | 51148263484 | 7s | 0 |
| lane116_t18_b2 | 51148281493 | 7s | 0 |
| lane116_t18_b3 | 51148300400 | 7s | 0 |
| lane116_t18_b4 | 51148317350 | 6s | 0 |
| lane116_t18_b5 | 51148334583 | 7s | 0 |
| lane116_t18_b6 | 51148355443 | 4s | 0 |
| lane116_t18_b7 | 51148367489 | 7s | 0 |
| lane116_t18_c0_shape | 51148382244 | 6s | 0 |
| lane116_t18_c1_shape | 51148403205 | 6s | 0 |
| lane116_t18_c2_shape | 51148419423 | 5s | 0 |
| lane116_t18_c3_shape | 51148437301 | 4s | 0 |
| lane116_t18_c4_shape | 51148455847 | 4s | 0 |
| lane116_t18_c5_shape | 51148473355 | 5s | 0 |
| lane116_t18_c6_shape | 51148489254 | 6s | 0 |
| lane116_t18_c7_shape | 51148504584 | 6s | 0 |
| lane116_t18_a1_inv_eq | 51148525044 | 7s | 0 |
| lane116_t18_a1_inv_len | 51148539183 | 4s | 0 |
| lane116_t18_a1_mem_lemma | 51148556650 | 1s | 0 |
| lane116_t18_a1_assembly | 51148574359 | 9s | 0 |

A1 is DONE: inverse-witness route works end-to-end in Lean
(inv_eq/inv_len/mem_lemma/assembly all EXIT:0; assembly proves the
original span statement). Wave3 direct chunks
`lane116_t18_a1_chunk{0..7}` gated off permanently per lane116 —
do not dispatch. B1–B7 also all PASS (maxRecDepth fix confirmed);
reported here only as identified in the id range, ownership of B
integration is whichever lane holds it.

## Wave2 nodup_pi dispatch + harvest

Gate met (C0–C7 shape all EXIT:0), dispatched 2026-12-22T19:31:37Z–
19:32:06Z exactly as lane116: `gh workflow run heavy-slot.yml
--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean
-f target=drafts/lane116_t18_c{k}_nodup_pi.lean
-f inner_timeout_seconds=720 -f timeout_minutes=15`.
Remote head had moved b314a9f -> 35a99e1 (moonshots230-239 commit)
before dispatch; verified `git diff b314a9f 35a99e1` is empty for
all 8 nodup_pi files, and every run log shows head
`35a99e143533e9d8889a6bad90a02e38dd04128c` with the correct target.

| target | run id | Lean start (UTC) | killed (UTC) | Lean age | result |
|---|---|---|---|---|---|
| c0_nodup_pi | 51149924993 | 19:33:37 | 19:34:37 | ~61s | exit 143 SIGTERM |
| c1_nodup_pi | 51149939423 | 19:33:29 | 19:34:57 | ~88s | exit 143 SIGTERM |
| c2_nodup_pi | 51149954586 | 19:33:52 | 19:35:17 | ~85s | exit 143 SIGTERM |
| c3_nodup_pi | 51149966751 | 19:33:43 | 19:35:13 | ~90s | exit 143 SIGTERM |
| c4_nodup_pi | 51149977552 | 19:33:50 | 19:35:19 | ~89s | exit 143 SIGTERM |
| c5_nodup_pi | 51149993190 | 19:34:03 | 19:36:37 | ~154s | exit 143 SIGTERM |
| c6_nodup_pi | 51150012364 | 19:34:06 | 19:35:35 | ~89s | exit 143 SIGTERM |
| c7_nodup_pi | 51150026879 | 19:34:01 | 19:35:29 | ~88s | exit 143 SIGTERM |

Diagnosis: no Lean error, no EXIT/elapsed echo, no artifact
(`gh run download` c0: "no valid artifacts found") — the whole job
was SIGTERMed mid-`decide +kernel`, before the upload step. The
workflow itself has no ~90s timeout (inner 720, job 15min,
concurrency cancel-in-progress: false), so the kill is external to
the workflow: same signature lane116 warned about ("Do not cancel
nodup_pi or A1 slots at ~90s (lane114/115 SIGTERM pattern)").
Six of eight died at 85–90s of Lean age; c0 at 61s, c5 at 154s.
Whether `pi18_k.Nodup` by decide+kernel would finish inside 720s
remains unknown — no slot was allowed to find out.

Next step (main's call, not done here): either (a) re-dispatch
wave2 as protected slots with the canceller identified/stood down,
same caps; or (b) skip the decide entirely with lane116's priced
structural fix — rows are strictly sorted (Python-verified in
lane116), so adjacent-order / Nat-bitmask encoding should make
nodup cheap and immune to a ~90s kill. Option (b) also removes the
only unmeasured decide left in the t18 C group. Do not raise caps.

## Tallies

- t18 C-shape: 8/8 PASS. t18 A1: 4/4 PASS, assembly done.
- t18 B1–B7: 7/7 PASS (identified in range).
- t18 C nodup_pi: 0/8, all SIGTERM143, cost unmeasured.
- Wave3 A1 chunks: not dispatched (gate closed by assembly PASS).
- closes=0, delta_paid=0, H2 open.

## Friction footer

- Slowed by: (1) wave2 SIGTERM canceller — 8 slots bought, zero
  measurements, exactly the lane114/115 pattern lane116 flagged;
  whoever/whatever cancels ~90s slots needs identifying or a
  protected-slot list, otherwise every long decide is unmeasurable.
  (2) Artifact bloat: each heavy-slot artifact is ~48MB because the
  workflow copies all drafts/*.log+*.json into slot-out; downloading
  19 wave1 artifacts filled the 512MB /tmp (tee failed "No space
  left") before switching to `gh run view --log` grep, which is
  faster and sufficient for target/head/EXIT. (3) Head moved
  b314a9f -> 35a99e1 mid-lane; needed a diff check before dispatch.
- Guessed: that target+head+EXIT:0 in slot.log (no RESULT token for
  Lean kind) satisfies the RESULT+EXIT acceptance intent — if main
  disagrees, wave1 needs re-acceptance, but the evidence is strictly
  stronger than a RESULT line. That the SIGTERM is an external
  canceller rather than runner OOM (143 not 137, clustered ~88s,
  no time -v output survived to check RSS).
- Rule that would help: (1) harvest via `gh run view --log` grep
  first, artifact download only when slot.log body beyond
  target/head/EXIT is needed; (2) workflow should copy only
  slot.log (or slot-out should exclude banked drafts logs) so
  artifacts stay KB-scale; (3) protected-slot registry: dispatching
  lane records ids+targets in its report before polling (done here),
  and no lane/cron cancels a run it did not dispatch without
  leaving id/target/reason — third lane running this has bitten.
