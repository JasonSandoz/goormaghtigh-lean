# swarm128 t12 sign-off card — ONE decision for main (sign or decline)

Date: 2026-12-22. FAST card only: no full run/GHA/git/Lean.
H2 OPEN, t12 span **5/7 gap 2**, GRH=1, `delta_paid=0`,
`closes=0`, caps frozen, `signed=0`, dispatched=0. Payoff
ceiling even on success: enlarged-Γ cond2 vacuity / S1b
retirement only — not t12 closure, delta_class, Coleman,
saturation, or H2. Two verified raising hits of **distinct**
nonzero `e=(c[4],c[3]^c[5])` types needed for 7/7; one type
⇒ 6/7. Spec: `drafts/swarm117_t12_dispatch_spec.md` §5
(sha256 `381fcb7b…9458f1`, fold applied swarm125).

## Decision requested (main only; no Jason decision, no cap raise)

Sign R1–R10 **as written** (E1+E2 accepted), or decline
E1 and/or E2 and take the pure-A R9 / V2 R10 alternate text
+ token swaps from `drafts/swarm117_t12_f5_fixed.md` §3
**before** signing — not after. Canonical sign line
(placeholders deliberately refused by pilot gate):

```
t12 sign-off: R1-R10 as written E1 backstop450 accepted E2 peak10 accepted H1/H2 folded nits-D applied signed:<main> <date/time>
```

## What signing ratifies (one line each; §5 is normative)

- **R1** P4 segment RESULT counters cover exactly the
  completed-v segment interval; identities asserted;
  `complete_shard` = this segment reached shard end only,
  shard completeness is merge-only.
- **R2** P1–P3 resumed run = segment, `counters_scope=segment`,
  lane-base-anchored coords; `tested=segment_end_exclusive−
  lane_base` (never summed); merge only over partitioning
  segments, gap/overlap blocks the claim.
- **R3** Non-segment RESULT fields exhaustive (P1–P3 list;
  P4 M3 list + `log_asserts_ok` + `elapsed_s`/`overrun_s`;
  P4 abort fields iff `stop=cap_abort`); nothing else may
  appear. Legacy excess fields already removed (swarm126).
- **R4** Dedup first-occurrence segment-local; cross-segment/
  shard duplicates resolve at merge by exact `u`, owner =
  P1–P3 predicate else lowest global v; banked `e` types are
  stop state, never re-enter counters; v/−v = one divisor.
- **R5** `census_v0_status` per-segment, merged from P4a
  ordinal-0 CENSUS records (complete>cap_abort>incomplete>
  not_reached); exact dp_count or token `NA` (never 0/−1,
  no arithmetic); second `outcome=complete` aborts merge.
- **R6** Hard-kill merge from PROGRESS only (P1–P3 block
  intervals partition contiguously, `raw_next` ties; P4 per-v
  lines, no blocks/`raw_next`); no RESULT field invented;
  no PROGRESS = nothing counted.
- **R7** P3b always sign-sharded (2×153,433, 2×300s aggregate
  cap); screen-rate trigger deleted; P3b null needs both
  shards complete at merge.
- **R8** `block_size=8192` pinned header constant, blocks
  never mix degrees, mid-block interruption counts 0 and
  re-runs on resume; changing it = new sign-off.
- **R9 / E1** 300s = start-deadline (monotonic, calibration
  included, no re-zeroing); in-flight unit counts iff it
  completes; `elapsed_s`/`overrun_s=max(0,elapsed_s−300)`;
  `stop=deadline` only for normal exhaustion. **E1:**
  external 450s process-group backstop bounds occupancy
  only, grants no counted work; wrapper writes exact-field
  `wrapper_kill` (not a RESULT, no counters/`log_asserts_ok`).
- **R10 / E2** Each HIT spawns independent verifier
  immediately (peak 10), dedup by exact `u` before spawn
  (`also_refs`/merge aliases), one at a time second-distinct-
  `e` first, hard 300s group kill, no 450s extension, no
  retry; timeout/crash ⇒ `wrapper_unverified`, never
  rejected-by-timeout, banks nothing, dispatch does not
  auto-resume; only verifier `confirmed` passes quote gate.
- **H1** Verifier `coords`/`e_type` present iff coords stage
  reached (`coords_mismatch`/`e_zero`/`rank_crosscheck`/
  confirmed), absent otherwise, never NA/invented.
- **H2** Verifier computational inputs `u,v,candidate_ref`,
  pinned export sha256 only; producer coords (comparison
  target after recomputation), P4 owner/factor/`v_mod`,
  `also_refs` are pass-through metadata only.
- **Nits-D** (i) R10 `overrun_s` "normally 0", formula
  governs at boundary; (ii) `wrapper_kill` field pinned
  `lane` (=shard id for P4, no separate `shard`);
  (iii) V2 no-spawn qualifier N/A under E2, carry if V2
  chosen; (iv) §4 no-edit (covered elsewhere).

Signing also ratifies implementer judgement pins, or amend
first: verifier `reject_reason=outside_ambient` extension
token, `also_refs=[]` form, verifier exit 0 with RESULT /
2-no-RESULT on refusal, P4 pass-through required iff ref
starts `P4` or any P4 field supplied; wrapper exit codes
(0/producer/124 backstop/3 unverified/2 refusal/128+signum),
`elapsed_s` at record emission after reap, 5s TERM grace,
spawn-epoch backstop, `--verifier-manual` alternative.

## fold_ok blockers NOW (swarm123 B1–B7 + residuals)

- B1 signature (incl. E1/E2): **OPEN — this card.** Only
  substantive blocker left.
- B2 dispatch fold: cleared (swarm125, R1–R10+H1/H2+nits-D
  in spec §5/§1/§2/§4/§6/RESULT token, grep-verified).
- B3 E1 wrapper: cleared as code (swarm125; now
  `t12_p2_wrapper.py` sha256 `5533a046…0b3a`, self-test
  21/21 EXIT:0 after swarm127 coords pass-through).
- B4/B5/B6 pilot fields/flush/`qr_mask(0)`/log asserts:
  cleared (swarm124; pilot sha256 `442ad1cd…64f5`,
  self-test EXIT:0); B5-residual legacy non-R3 fields
  removed, no waiver (swarm126).
- B7 nits-D text: cleared (swarm125).
- Verifier: exists (swarm126/127, `t12_hit_verifier.py`
  sha256 `69a80dfb…9995`, self-test 30/30 EXIT:0; producer
  coords now forwarded as H2 comparison target only,
  trailing-zero parse bug fixed, `coords_mismatch` fires
  through real hook; `e_type` never forwarded).
- Residual, non-blocking if main accepts: (a) re-run
  swarm123 grep audit post-sign (swarm125 condition);
  (b) spec header prose still says "E1 wrapper not yet
  built" — stale, fix with the signed-token update;
  (c) first real segment RESULT/HIT still unexercised
  (code-inspected + self-tests only; no raising hit known,
  every known generator `e=(0,0)`); (d) real 450s/300s
  waits untested by design.

**`fold_ok=1` iff:** main signs above (or signs after
pure-A/V2 swaps) + grep re-audit passes + header/`signed`
token updated. Until then: do not dispatch.

## Dispatch command (P2 first slot, after fold_ok=1 only)

```bash
cd ~/workspace/goormaghtigh-lean && python3 drafts/t12_p2_wrapper.py \
  --run --start-index 0 --log drafts/t12_p2_pilot_run.log \
  --verifier-cmd 'python3 drafts/t12_hit_verifier.py {u} {v} {candidate_ref} {sha256}' \
  --ratification 't12 sign-off: R1-R10 as written E1 backstop450 accepted E2 peak10 accepted H1/H2 folded nits-D applied signed:<main> <date/time>'; echo EXIT:$?
```

Log path does not exist yet (wrapper refuses existing log,
EXIT:2 — never mix segments). Report RESULT/`wrapper_kill`/
verifier lines verbatim with EXIT; a HIT banks nothing
until verifier `confirmed`; unverified returns to main.

RESULT swarm128_t12_signoff_card decision=main_sign_R1_R10_as_written_or_decline_E1E2_pureA_V2_first E1=backstop450 E2=peak10 H1H2=folded nitsD=applied fold_ok=0 blockers_now=B1_signature_only_plus_grep_reaudit_stale_header B2_B3_B4_B5_B6_B7=cleared verifier=30of30 wrapper=21of21 pilot_self_test=EXIT0 signed=0 dispatched=0 span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 full_run=0 EXIT:0

## Friction footer

- Slowed by: blocker state had to be re-derived across
  swarm123–127 (parallel lanes left stale "B3 remains /
  wrapper not built" prose in swarm126 legacy note and the
  spec header after swarm125/127 cleared it); pinned shas
  re-checked by `sha256sum` instead of trusting prose.
- Guessed: judgement pins bundled into the signature
  (flagged "amend first" if main disagrees) rather than
  listed as separate decisions, to keep this one decision;
  grep re-audit + header fix classed residual, not blockers,
  per swarm125's fold_ok condition.
- Rule that would help: when a lane clears a named blocker,
  it edits the spec header/blocker list in the same lane
  (or queues the exact line), so sign-off state is readable
  from one file instead of reconstructed across six.
