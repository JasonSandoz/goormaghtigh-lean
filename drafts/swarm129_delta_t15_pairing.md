# swarm129 delta-t15-pairing — witness lane priced: truncate at p<=1e6, 16 shards

Date: 2026-12-22. Read `drafts/swarm128_delta_t15_envelope.md`
(measured, frozen B0=3e6) + t14 shard/verifier banked logs +
`t15_selmer_fast_v3.json`. One cheap exact computation (gp
factormod p<=1732, <1 s) for deg>=2 weight. No long CAS/GHA/
Lean/git. Caps frozen B0=3e6/cap900 envelope; no raise.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. This is pricing, not a certificate.

## Verdict: pairing is cheap — rho 0.8689 needs only p<=~5.3e5; dispatch p<=1e6

Envelope (actual_opt A=58, B_taper=60, B0=3e6): W_exclS=49.4730,
W_S(p=2,3)=6.1000125633, ceiling=48.2885, margin incl-S +7.2845,
rho_needed incl-S 0.8689. So certified non-S weight needed is
only ceiling - W_S = **42.1885**, i.e. 85.27% of the excl-S
envelope; allowable loss 7.2845, all of it in the non-S part.

Shape collapses as at t13/t14: export asserts computed
clgpOrder=1, clgpCyc=[], fuCount=14 (GRH, certifyMode=0), so
pairing = principal witnesses e=0, alpha with (alpha)=(p,z-r)
per degree-1 prime, exact-verified, no bnf trust in scoring.
t=15, n=29, B=7, d=256, threshold=12, kerDimUpper=5, slack=7,
index=49152=2^14*3, S_fin=[2,3,3559559,338336653,43188611737,
3606249139079]. Index primes {2,3} = the small S primes:
excluded from candidates AND rejected by verifier (Dedekind
invalid, double-count guard); big S primes all >1e6, absent
from the truncated range anyway.

Deg>=2 loss, exact: factormod(g30,p), p<=1732 (norm p^d<=3e6
forces p<=1732 for d>=2), gives exactly **147 ideals** with
norm<=3e6 — matches envelope ideals_exclS-deg1=217303-217156,
independent count check. Their weight at (58,60) is **0.5296**
(deg2 0.4564 + deg3 0.0732 + deg>=4 ~0.0000; 0.5233 at density
params). A degree-1-only producer forfeits exactly this; it is
already subtracted in the table below (checkpoint W minus
0.5296 — all 147 lie below p=1732, so the subtraction is the
same at every checkpoint >=1e5).

| pairing cutoff | deg1 cands | W_deg1 (58,60) | margin incl-S* | vs need 42.1885 |
|---|---|---|---|---|
| 1e5 | 9,588 | 35.6736 | -6.5149 | -6.5149 |
| 2.5e5 | 22,104 | 39.2826 | -2.9059 | -2.9059 |
| 5e5 | 41,621 | 41.9899 | -0.1986 | -0.1986 |
| **1e6** | **78,490** | **44.6746** | **+2.4861** | **+2.4861** |
| 2e6 | 149,167 | 47.3742 | +5.1857 | +5.1857 |
| 3e6 (full B0) | 217,156 | 48.9434 | +6.7549 | +6.7549 |

*margin = W_deg1 + W_S(6.1000) - ceiling(48.2885), assuming
every candidate pairs and verifies. Break-even cutoff by
log-interpolation 5e5->1e6 (slope 3.873/log-unit): p~5.3e5.
Full-range pairing to 3e6 buys +4.27 margin nobody needs at
2.8x the candidates; do not dispatch it. Cutoff 1e6 leaves
+2.49 buffer = 5.6% of W_deg1, absorbing producer skips /
verifier rejects (t14: skip=0, paired=candidates on all 32
shards; verifier rejected=0/unverified=0 on 348,145 records).
Even a (never-observed) 5% weight loss still passes.

## Cost model (t14 measured, scaled)

- Producer: t14 shards 10,188-14,165 cands in 101-159 s
  (7-16 ms/cand, n=27, bnfinit 3.6-4.3 s). t15 n=29, fu=14,
  logD=138.296 vs 128.388: price 10-25 ms/cand. 78,490 cands
  = 13-33 min serial gp; shard logs ~6-8 MB each (t14:
  5.7-7.8 MB per ~10-14k records).
- Verifier: trace-Newton 5.38 ms/rec at t14 (rerun_pass);
  price 7-10 ms/rec at n=29 => 9-13 min serial for 78,490,
  ~1 min per shard. `bddf_prime_witness.verify` is generic in
  t but index defaults only for t=12: pass `--t 15
  --index 49152` explicitly or every record is UNVERIFIED.
- Scorer: fold W_paired(58,60) + W_S=6.1000125633 - 48.2885,
  whole tuple quoted; never density params (32.5/32.5,
  ceiling 47.8360, rho 0.8851) mixed with actual-opt weights.

## Dispatch spec (next, main agent)

1. Write `drafts/bddf_t15_shards.py` porting `bddf_t14_shards.py`:
   assert export (t=15, n=29, threshold=12, kerDimUpper=5,
   index=49152, S_fin as above, clgpOrder=1, clgpCyc=[],
   fuCount=14); A=58, B_taper=60, ceiling=48.2885, cutoff
   B0_pair=1000000 (subset of frozen envelope B0=3e6, same f);
   skip p in {2,3}; abort shard if bnf clgp!=1/cyc!=[]/fu!=14;
   alpha=nfbasistoalg(bnf,res[2]) (res[2] alone unparseable);
   heartbeat/2000 primes; RESULT last, missing RESULT = fail.
   Toy-verify one small prime end-to-end before dispatch.
2. Emit 16 gp shards, p-width 62,500: shard k = (62500k,
   62500(k+1)], k=0..15 (~4.5-6.5k cands each, est. 1-3 min
   + bnfinit per shard). Caps: inner_timeout_seconds=900,
   timeout_minutes=30 per shard — >5x the priced cost, inside
   frozen cap900. Dispatch all 16 in parallel (per-target):
   `gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/bddf_t15_shard<k>.gp
   -f inner_timeout_seconds=900 -f timeout_minutes=30`
   (script+shards pushed first under standing H2 scope;
   wrong-ref runs are vacuous, require RESULT+EXIT in slot.log).
3. Verify per shard (cap900 each, parallel), dedupe (p,r),
   sum W_paired at (58,60) from verified records only —
   producer counts never score. Acceptance: verified margin
   incl-S >= +1.0 (priced +2.49). If margin in [0,+1) or
   negative (skip/reject rate far above t14's 0): extension
   shards (1e6,2e6] in 16 more width-62,500 shards, same caps,
   priced +2.70 weight — no new decision needed, still inside
   frozen B0=3e6. If bnfinit aborts (clgp!=1): STOP, pairing
   shape changes (non-principal e coords), reprice — do not
   force e=0.
4. On pass: t15 joins t10/t11/t12/C13/t14 as BDDF numeric gate
   closed incl-S; delta_paid stays 0 until Poitou
   formalisation/Lean consumption, grh=1, closes=0. No Jason
   decision owed for any of this; no cap raise anywhere.

RESULT swarm129_delta_t15_pairing priced=1 B0_env=3000000 A=58 B_taper=60 ceil=48.2885 W_exclS=49.4730 WS_p23=6.1000125633 margin_incl_env=+7.2845 rho_needed_incl=0.8689 need_nonS=42.1885 need_frac_excl=0.8527 clgp=1 fu=14 index=49152 shape=principal_e0 deg_ge2_count=147 deg_ge2_weight=0.5296 count_check_vs_envelope=1 breakeven_cutoff~530000 dispatch_cutoff=1000000 cands=78490 W_deg1_at_1e6=44.6746 margin_incl_priced=+2.4861 full_3e6_cands=217156 margin_full=+6.7549 dispatch_full=0 shards=16 width=62500 cap_inner=900 timeout_min=30 producer_ms_per_cand_priced=10-25 verifier_ms_per_rec_priced=7-10 extension_1e6_2e6_priced=+2.70_weight_if_margin_lt_+1 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 jason_decision_owed=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: rho_needed=0.8689 reads as "capture 87% of 217k
  ideals" and prices like a full-range campaign; the weight
  is log-concentrated (checkpoints), so 36% of candidates
  (p<=1e6) capture 90% of excl-S weight and pass with buffer.
  Rule: price pairing lanes from checkpoint W curves, not
  candidate counts; always state the break-even cutoff.
- Trouble: envelope W includes 147 deg>=2 ideals (0.5296) a
  degree-1 producer can never capture — at cutoff 5e5 that
  loss alone flips the sign (-0.1986). Rule: subtract exact
  deg>=2 weight before quoting any truncated-cutoff margin;
  count check 147=ideals-deg1 validates the enumeration.
- Trouble: verifier index default exists only for t=12;
  a t15 verify run without `--index 49152` returns all
  UNVERIFIED and looks like mass rejection. Rule: shard
  verifier commands carry (t,index) explicitly, asserted
  against the export, in the emitted command not the brief.
- Measure: next t15 delta artefact is bddf_t15_shards.py +
  16 shard RESULTs scored by verifier; 0 further pricing
  sheets for this lane.
