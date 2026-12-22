# swarm118 lane7 — BDDF t14: exact threshold/slack + cheapest bounded probe

Date: 2026-12-21. Write-early, drafts-only; no Lean/GHA/git/long CAS
run here. Sources: `drafts/bddf_t14_shards.py` header,
`drafts/bddf_plateau_actual_t14_large.py` header,
`drafts/swarm116_bddf_t14_prep.md`,
`drafts/swarm116_bddf_t14_verifier_wrapper_spec.md`,
`drafts/swarm117_delta_next.md`, `drafts/swarm117_t14_wrapper_check.md`;
wrapper/banked-verify absence re-checked by `ls` this lane.
Labels whole: `delta_paid=0 poitou_owed=1 grh=1 closes=0`.
Caps frozen: cap900/slot, `timeout_minutes=30`, B0=5,000,000;
cap>900 / B0>5e6 / re-shard = named Jason decision, not taken here.

## Exact t14 threshold / slack needed

Field: t=14, n=27, r1=1, `kerDimUpper=6`, `threshold=11`,
honest slack `B=5` (= threshold − kerDimUpper), forbidden
unramified degree `d=2^(B+1)=64`, index 8192=2^13,
rd=116.18, log|D_K|=128.3879, computed clgp trivial (order 1,
cyc []), fu=13 (GRH, `drafts/t14_selmer_fast_v3.json`).
Target: `delta_class(t14) <= B = 5` (OPEN). BDDF numeric gate
for that bound, plateau A=B_taper=32.5, B0=5,000,000:

- Ceiling (exact): **W <= 45.9673**.
- Actual-envelope W excl-S: **45.8967**, margin **−0.0706**
  (fails excl-S; S gain is load-bearing, unlike t10/t11/C13).
- Expected incl-S-odd: W_S gain **3.0125** (odd S ideals p=3,487
  at this B0, lower bound; p=2 and S>B0 omitted), margin
  **+2.9419**, `rho_needed=0.9403` of the incl-S envelope.
- Pass condition (scored, not producer counts): exact-verified
  `W_paired_plateau + W_S > 45.9673`, i.e. at the priced W_S,
  `W_paired_plateau > 42.9548`; excl-S alone would need
  `W_paired_plateau > 45.9673`, already priced −0.0706 short.
  Every margin quote must carry (A=32.5, B_taper=32.5,
  B0=5000000, S-inclusion); −0.0706/+2.9419 are priced envelope
  numbers, **not quotable margins** until 32/32 verified
  pass=1 rejected=0 + W_S scorer land. Even then t14 is
  numeric-only: Poitou gate (incl. debt 3, quotient/H_known,
  because S is load-bearing) still owed before any delta is
  paid; no GRH label moves.

## State: producer spent, verifier is the only owed numeric step

Producer campaign is **banked 32/32, never re-dispatch**:
32 gp shards partition (0,5e6] width 156250, all slot.logs
EXIT:0, one RESULT each, head `8a6863179cb196c0f37ea887881f290c98a3f7b3`,
paired=348145, skipped=0, 99–161s/shard (inside cap900).
No shard-scale verifier RESULT exists (shard0 local calibration
killed EXIT:124 at 300s pre-patch; only ≤5-record self-tests
pass). W_S scorer also owed, gated on the verifier fold.

## Cheapest bounded probe (exactly one slot; BLOCKED in this lane)

Blocked verdict for this lane: the probe cannot run from here —
wrapper `drafts/bddf_t14_verify_shard0.py` and
`drafts/banked_t14_verify_shard0/` are still absent (re-checked),
and creating/committing/pushing/dispatching is main-only
(no git/GHA in this lane). Nothing else is owed before it:
patched verifier `drafts/bddf_t14_shards.py` (sha256
`9aac97cb…4701`), imports `bddf_plateau.py`/`bddf_prime_witness.py`,
and `t14_selmer_fast_v3.json` are tracked-clean; the only commit
gap is wrapper (new) + untracked `drafts/banked_t14_shard0/slot.log`
(8,147,629 bytes, paired=14165, EXIT:0).

Main sequence (verbatim spec in swarm116 wrapper sheet):
1. Create `drafts/bddf_t14_verify_shard0.py` from that sheet's
   single python fence; hash-check **16 lines / 544 bytes /
   sha256 `a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e`**
   (hardcoded shard0 log, B0=5000000, progress_every=10, no args).
2. Commit + push wrapper + `drafts/banked_t14_shard0/slot.log`
   on ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`; record head.
3. Exactly one dispatch, caps frozen:

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
```

Records=14165; completion needs ≤63.5 ms/rec. Pre-registered
branches (read from banked slot.log, precedence D-common, C, A, B;
full criteria in swarm116 wrapper spec): **A** EXIT:0 pass=1
verified=14165 rejected=0 ⇒ price shards 1..31 as distinct
wrappers, each predicted ≤720s, then W_S scorer. **B** (expected)
EXIT:124 + PROGRESS rate, rejected=unverified=0 ⇒ successful
calibration; stop, reprice (optimise / sub-shard chunk / Jason
cap decision), no cap raise, no partial W. **C** rejected or
unverified >0 (overrides A/B) ⇒ stop, diagnose that record.
**D** head/target/args mismatch or no PROGRESS ⇒ void, discard.
No branch moves `delta_paid/poitou_owed/grh` or closes anything;
shards 1..31 are not dispatched until the branch is read, and
the 32 producer gp shards are never re-dispatched.

RESULT swarm118_bddf_t14 t14_n27_kerDimUpper6_threshold11_B5_d64_delta_class_le5_open ceiling45.9673_A_Btaper32.5_B0_5000000 Wactual_exclS45.8967_margin-0.0706 inclSodd_expected+2.9419_WS3.0125_rho_needed0.9403 pass_needs_Wpaired_plus_WS_gt45.9673_Wpaired_gt42.9548_at_priced_WS producer_banked32of32_paired348145_skipped0_redispatch0 verifier_shardscale_RESULT0 cheapest_probe=1_shard0_verify_kind_python_inner900_min30_oai_false_ref_R1H2_records14165_complete_needs_le63.5ms_per_rec blocked_in_lane=wrapper_missing_plus_shard0_log_untracked_main_create_hashcheck_commit_push_first wrapper_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e caps_frozen=1 cap_or_B0_raise=Jason delta_paid=0 poitou_owed=1 grh=1 closes=0 dispatched=0
EXIT:0

## Friction footer
- Trouble: lane brief ("BDDF numeric next t14") still reads as if
  a producer/numeric campaign is next, although swarm116/117
  already banked the producer 32/32 and priced the single
  shard0 verifier calibration as the only live step — this lane's
  only new fact is the negative re-check (wrapper + verify-banked
  dir still absent). Rule: BDDF-next lane briefs must state the
  last banked artefact + owed step (here: "producer spent,
  verifier shard0 owed, wrapper missing") so lanes diff state
  instead of re-deriving threshold/margin tables.
- Trouble: t14's excl-S margin is negative (−0.0706) while
  incl-S is +2.9419; quoting either without the S-inclusion
  label misprices the lane by 3.0125 and hides Poitou debt 3.
  Rule: every t14 margin quote carries (A, B_taper, B0,
  S-inclusion) and "priced, unscored" until verifier + W_S
  scorer RESULTs land (applied above).
- Measure: next t14 artefact = wrapper file at sha
  `a1c6ecf8…962e` + one banked shard0 calibration slot.log with
  branch letter A/B/C/D; 0 further t14 threshold/pricing sheets
  and 0 producer re-dispatch until it lands.
