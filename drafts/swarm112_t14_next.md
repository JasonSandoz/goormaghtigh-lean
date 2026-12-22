# t14 next cheapest step (swarm112, EXECUTE light)

Date: 2026-12-21. Scope: this file only. No git/Lean/GHA/CAS
run by author; banked logs read only. H2 OPEN; t14 alone
closes no curve/leaf/revision, nothing uploadable.

## State, quotable whole (labels ride every number)

t14 Branch A: deg-27 field g28=x^27+4(x^26+...+1), r1=1,
kerDimUpper=6, threshold 11, honest slack B=5, d=2^(B+1)=64,
index 8192, S_fin=[2,3,487,48779677,172948729,
125247914016097,1659235422904441], clgp trivial computed
(GRH; `drafts/bddf_t14_shards.py` header,
`drafts/t14_selmer_fast_v3.json`). cond2=1 banked:
`RESULT stoll_q_verifier t=14 s=6 rankSigma=6 cond2=1
claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0
(`drafts/stoll_q_t14_prod_v7_verify_20261220.log`) —
GRH-conditional, Stage-1 not true-annihilator. Coleman
Stage-1 prec12 banked EXIT:0, alpha0-unit gate, kernel_dim=25,
stable=1 ortho=1 (`banked_20261221_coleman_t14p12_50856555637.log`);
promotions=0, true-Ann owed. delta_unit=0; delta_class<=5
OPEN, delta_paid=0, poitou_owed=1, grh=1.

**BDDF shards now 32/32 banked** (supersedes
`swarm112_delta_next.md` "t14 row excluded (shards
unbanked)" and swarm110's 0-7): every
`drafts/banked_t14_shard<K>/slot.log`, K=0..31, carries
exactly one `RESULT bddf_t14_pairing_gp shard=<K> lo/hi`
matching the swarm109 partition of (0,5e6] (width 156250),
`EXIT:0`, no ABORT, skipped=0, paired=candidates.
Totals (producer counts, never scored): primes=348510,
candidates=paired=348145, skipped=0; elapsed_ms/shard
99431..161353 (sum 4081270), far inside frozen cap900.
Logs ~5.6-7.8MB/shard. NOT yet done: exact verifier fold,
W_S/ceiling scorer, head/target-line audit vs dispatched
head (parent, needs run-id record), any margin quote.
Producer success != margin: no W_paired_plateau exists yet.

## Next cheapest step: verifier calibration, then fold

Zero new code, zero GHA, zero Jason decision. Two stages,
second gated on first (348145 exact deg-27 norm checks in
pure Python is the one unpriced cost; do not launch the
full fold blind):

1. **Calibrate on shard0 alone** (14165 records, largest):
   `python3 drafts/bddf_t14_shards.py --verify-log drafts/banked_t14_shard0/slot.log`
   under a parent-set wall ceiling (suggest 900s, the frozen
   per-shard cap reused as a ceiling, not a raise). Record
   wall time + RESULT. Extrapolated full-fold cost =
   shard0_time x (348145/14165 = 24.58). If extrapolation
   exceeds ~2h local, reprice venue (GHA kind=python slot
   over banked logs, or per-shard parallel verify) before
   running — venue switch is parent pricing, not a cap raise.
2. **Full fold** (only if stage 1 pass=1, rejected=0):
   `python3 drafts/bddf_t14_shards.py --verify-log drafts/banked_t14_shard*/slot.log`
   then W_S scorer per swarm110 §1/§3: recompute
   W_S_odd_lb from the 9 odd S ideals (p=3,487), expected
   3.0085746244 at A=B_taper=32.5 — do NOT hardcode priced
   3.0125; resolve the flagged 0.0039 discrepancy in the
   scorer RESULT. Quote both margins labelled
   (A=B_taper=32.5, B0=5e6, S-inclusion):
   margin_excl_S = W - 45.9673 (headline, expected <=-0.0706
   by construction), margin_incl_S_odd = W + W_S_odd_lb
   - 45.9673, rho_deg1 = W/45.8967.

Priced: stage 1 = 1 main/light lane, <=900s ceiling;
stage 2 = 1 lane at extrapolated cost (unknown until
stage 1, labelled estimate) + ~30min scorer/fold writing.
Alternatives rejected: re-dispatch shards (32/32 already
EXIT:0, paired=candidates — pure waste); B0>5e6 campaign
(named Jason decision, unneeded unless fold fails incl-S);
Poitou Lean consumption first (needed to *pay* delta, but
the numeric fold is cheaper and gates whether t14 joins
t10/t11/t12/C13 numeric-only row at all); Coleman Tier-C
landing for t14 (parallel lane, swarm112_coleman_next
order t12+t5(+t10) > t11+t14 — not t14-critical-path).

## Ceilings (frozen; expiry is a finding, never raised in-lane)

- Shards (spent, banked): B0=5,000,000, 32 shards cap900/shard,
  timeout_minutes=30; realised max 161.4s/shard.
- Plateau/ceiling: A=B_taper=32.5, ceiling=45.9673,
  priced excl-S envelope W_all=45.8967, B=5, d=64.
- Verifier calibration ceiling 900s shard0; full fold only
  at extrapolated price approved by parent. No B0 raise, no
  re-shard, no plateau retune on a shortfall — each is a
  named Jason decision.
- Labels frozen through fold: delta_paid=0 poitou_owed=1
  grh=1 closes=0; incl-S gain load-bearing (Poitou debt 3,
  L=Cl_S quotient) unlike t10/t11/C13 excl-S rows.

## Kill / reject criteria (pre-registered, swarm109/110)

STOP, no margin quote, diagnose first if any of:
- verifier rejected>0 or unverified>0, dupes beyond
  shard-boundary expectation, or any S_fin prime in records
  (double-count: S weight enters only via W_S);
- margin_excl_S > 0 (impossible by construction:
  W<=45.8967<45.9673) = bug or S double-count, void+rescore;
- W_S recomputation != 3.0085746244 beyond rounding, or
  ideal (f,e) multisets / sum e*f=27 mismatch (p=3:
  (1,1),(2,1),(6,1)x4; p=487: (1,2),(1,1),(2,1),(22,1));
  counting e=2 ideal twice (+0.0498) is the named trap;
- head/target line in any slot.log != dispatched head/target
  (wrong-ref run, discard that shard, campaign partial);
- stage-1 calibration EXIT!=0 / no RESULT / timeout at 900s:
  fold venue repriced, never silently extended.

Outcome tiers at 32/32 verified:
- incl-S >0 iff W>42.9587 iff rho_deg1>0.9360: t14 joins
  numeric-only set (expected incl-S ~+2.9380 at envelope,
  unattainable rho_deg1=1 since shards pair deg-1 only);
  delta_class<=5 still unpaid until Poitou explicit formula
  in Lean + quotient/H_known accounting (debt 3 critical) +
  certified scorer. Then t14 row enters PoitouLinkage
  per-field literals (swarm112_delta_next step 4).
- incl-S <=0: plateau at B0=5e6 dead for t14 per swarm108
  pre-registration; B0>5e6 / cap raise = Jason decision
  priced from realised rho/slope. No silent rerun.
- Either way: no GRH label moves, cond2/Coleman state
  unchanged, nothing uploads on this fold alone.

## RESULT

RESULT swarm112_t14_next state=kerDimUpper6_B5_d64_cond2=1_GRH_coleman_stage1_prec12_promotions0_delta_class_le5_open shards=32of32_banked_EXIT0_paired348145_skipped0_elapsed99-161s_each verifier_fold_owed=1 margin_quotable=0 next_cheapest=verify_shard0_calibration_cap900_then_full_fold_plus_WS_scorer price=1lane_calib+extrapolated_fold_zero_GHA_Jason ceilings=B0_5e6_A32.5_ceiling45.9673_WS_odd_lb3.0085746244 kill=rejected_or_unverified_gt0,exclS_positive,WS_mismatch,head_mismatch,inclS_le0_plateau_dead_B0_raise_Jason delta_paid=0 poitou_owed=1 grh=1 closes=0 run_by_author=0
EXIT:0

## Friction footer

- Trouble: swarm112_delta_next (same swarm) still says t14
  shards unbanked while 32/32 slot.logs sit in drafts/ —
  parallel lanes read stale state and misprice the queue.
  Rule: before writing "unbanked/owed" for any campaign,
  ls the banked_* dirs in the same turn; fold shard
  RESULT/EXIT totals into STATUS the turn they complete.
- Trouble: verifier fold cost for 348k records is priced
  nowhere; swarm109/110 assume it as a free step after
  banking. Rule: every producer campaign prices its
  verifier/scorer fold (records x per-record cost, one-shard
  calibration) in the dispatch card.
- Measure: next t14 artefact is the shard0 calibration
  RESULT + wall time, then one full-fold verifier RESULT +
  scorer RESULT resolving the 0.0039; 0 further t14
  pricing/prep sheets until those land.
