# swarm130 delta-t16-pairing — witness lane priced: full B0=6e6, 32 shards, no truncation

Date: 2026-12-22. Read `drafts/swarm129_delta_t16_envelope.md`
(measured, frozen B0=6e6, rho_needed=0.9485) +
`drafts/swarm129_delta_t15_pairing.md` (method) +
`t16_selmer_fast_v3.json` + envelope log checkpoints. One cheap
exact computation (gp factormod p<=2449, <1 s) for deg>=2
weight. No long CAS/GHA/Lean/git. Caps frozen B0=6e6/cap900;
no raise. Labels whole: delta_paid=0, poitou_owed=1, grh=1,
certified=0, closes=0. This is pricing, not a certificate.

## Verdict: tight lane — dispatch the FULL 6e6 range; break-even ~3.4e6, buffer only at 6e6

Envelope (actual params A=65, B_taper=60, B0=6e6):
W_exclS=49.8466, W_S(all)=9.1879288114, ceiling=55.9937,
margin incl-all-S +3.0407, rho_needed=0.9485. Certified
non-S weight needed is ceiling - W_S = **46.8058**, i.e.
**93.90% of the excl-S envelope** (t15: 85.27%); allowable
loss 3.0407, all of it in the non-S part. Unlike t15, the
log-concentration does not rescue truncation: most of the
allowance is eaten by the deg>=2 forfeiture (below) and the
checkpoint curve crosses need only at p~3.4e6.

Shape collapses as at t13/t14/t15: export asserts computed
clgpOrder=1, clgpCyc=[], fuCount=15 (GRH, certifyMode=0), so
pairing = principal witnesses e=0, alpha with (alpha)=(p,z-r)
per degree-1 prime, exact-verified, no bnf trust in scoring.
t=16, n=31, B=8, d=512, threshold=13, kerDimUpper=5,
slack=10, isoUsed=2, index=32768=2^15,
S_fin=[2,3,7,101,107,8651143,
3093114177462977494686107993820441047204845537]. Only p=2
divides index; small S primes {2,3,7,101,107} excluded from
candidates (their weight is in W_S; including them would
double-count), 8651143>B0 absent from range anyway.

Deg>=2 loss, exact: factormod(g32,p), p<=2449 (norm p^d<=6e6
forces p<=2449 for d>=2), non-S, gives exactly **190 ideals**
(deg2 171, deg3 11, deg4 7, deg5 1) — matches envelope
ideals_exclS-deg1=412627-412437, independent count check.
Weight at (65,60) is **0.8240** (deg2 0.7526 + deg3 0.0150 +
deg4 0.0463 + deg5 0.0102; 0.8147 at density params). A
degree-1-only producer forfeits this: 27% of the total
allowable loss before a single skip/reject. Checkpoint W is
norm-truncated (`checkpoint_w` in the envelope script), so
the subtraction at cutoff C is deg>=2 weight with norm<=C
(0.8146@1e5 rising to 0.8240@6e6 — nearly all of it is
already forfeited at 1e5, small norms carry the weight).

| pairing cutoff | deg1 cands | W_deg1 (65,60) | margin incl-all-S* |
|---|---|---|---|
| 1e5 | 9,592 | 33.1213 | -13.6845 |
| 2.5e5 | 22,022 | 36.7022 | -10.1035 |
| 5e5 | 41,444 | 39.3911 | -7.4146 |
| 1e6 | 78,407 | 42.0854 | -4.7204 |
| 2e6 | 149,066 | 44.7849 | -2.0208 |
| 3e6 | 216,904 | 46.3545 | -0.4513 |
| **6e6 (full B0)** | **412,437** | **49.0226** | **+2.2168** |

*margin = W_deg1 + W_S(9.1879288114) - ceiling(55.9937),
assuming every candidate pairs and verifies; W_deg1 =
checkpoint W minus exact deg>=2 weight norm<=cutoff;
candidate counts are envelope deg1_excl at checkpoints.
Break-even cutoff by log-interpolation (slope 3.849/log-unit,
3e6->6e6): p~3.37e6. Interpolated (unmeasured) margins:
4e6 +0.66, 4.5e6 +1.11, 5e6 +1.51. A truncated dispatch at
4.5e6 saves ~25% of candidates but leaves buffer 2.3% of
W_deg1 against skip/reject — not worth it: dispatch full
6e6, buffer +2.2168 = 4.52% of W_deg1. That absorbs a
weight loss rate up to 4.5% (t14 observed skip=0,
paired=candidates on all 32 shards; verifier
rejected=0/unverified=0 on 348,145 records), but there is
**no in-cap extension beyond 6e6** if it fails — see below.
Density params are not a fallback: full-range deg1-only at
(32.5,32.5) gives 47.2744+9.1606-55.7699=+0.6651; the
(65,60) params are load-bearing for the buffer, never mix
density weights/ceiling with actual-param weights.

## Cost model (t14 measured, t15 priced, scaled)

- Producer: t14 shards 10,188-14,165 cands in 101-159 s
  (7-16 ms/cand, n=27, bnfinit 3.6-4.3 s); t15 priced
  10-25 ms/cand at n=29. t16 n=31, fu=15, logD=152.747:
  price 12-30 ms/cand. 412,437 cands = 82-206 min serial
  gp; shard logs ~7-10 MB each (t14: 5.7-7.8 MB per
  ~10-14k records, alpha coeffs now 31 vs 27), ~250 MB
  total across 32 shards — check artifact retention before
  dispatch, producer logs are the witness record.
- Verifier: trace-Newton 5.38 ms/rec at t14; t15 priced
  7-10 ms/rec at n=29; price 8-12 ms/rec at n=31 =>
  55-82 min serial for 412,437, ~2-3 min per shard.
  `bddf_prime_witness.verify` is generic in t but index
  defaults only for t=12: pass `--t 16 --index 32768`
  explicitly or every record is UNVERIFIED.
- Scorer: fold W_paired(65,60) + W_S=9.1879288114 - 55.9937,
  whole tuple quoted with (A,B_taper,B0,S-inclusion);
  excl-S and incl-S-odd margins quoted alongside per
  swarm129 (p=2 weight 2.1185190109 is inside W_S(all)).

## Dispatch spec (next, main agent)

1. Write `drafts/bddf_t16_shards.py` porting
   `bddf_t14_shards.py`: assert export (t=16, n=31,
   threshold=13, kerDimUpper=5, index=32768, S_fin as
   above, clgpOrder=1, clgpCyc=[], fuCount=15); A=65,
   B_taper=60, ceiling=55.9937, cutoff B0_pair=6000000
   (= frozen envelope B0, same f); skip p in {2,3,7,101,107};
   abort shard if bnf clgp!=1/cyc!=[]/fu!=15;
   alpha=nfbasistoalg(bnf,res[2]) (res[2] alone unparseable);
   heartbeat/2000 primes; RESULT last, missing RESULT =
   fail. Toy-verify one small prime end-to-end before
   dispatch.
2. Emit 32 gp shards, p-width 187,500: shard k =
   (187500k, 187500(k+1)], k=0..31 (~11-17k cands each,
   mean 12,889; priced 155-387 s + bnfinit per shard).
   Caps: inner_timeout_seconds=900, timeout_minutes=30
   per shard — cap900 absorbs up to ~65 ms/cand, >2x the
   priced high end, inside frozen cap900. Dispatch all 32
   in parallel (per-target): `gh workflow run
   heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/bddf_t16_shard<k>.gp
   -f inner_timeout_seconds=900 -f timeout_minutes=30`
   (script+shards pushed first under standing H2 scope;
   wrong-ref runs are vacuous, require RESULT+EXIT in
   slot.log).
3. Verify per shard (cap900 each, parallel), dedupe (p,r),
   sum W_paired at (65,60) from verified records only —
   producer counts never score. Acceptance: verified
   margin incl-all-S >= +1.0 (priced +2.2168). If margin
   in [0,+1): gate still passes numerically; report buffer
   honestly, no extension exists inside frozen B0. If
   margin <0 (skip/reject weight loss >4.5%, vs t14's 0%):
   STOP — remaining in-B0 recovery is a deg>=2 producer
   (+0.8240 max, shape change: non-degree-1 prime ideals,
   reprice first); beyond that is B0>6e6, a Jason cap
   decision, sized from slope 3.849. Do not silently
   extend. If bnfinit aborts (clgp!=1): STOP, pairing
   shape changes (non-principal e coords), reprice — do
   not force e=0.
4. On pass: t16 joins t10/t11/t12/C13/t14 (and t15 if its
   lane lands) as BDDF numeric gate closed incl-all-S;
   delta_paid stays 0 until Poitou formalisation/Lean
   consumption, grh=1, closes=0. No Jason decision owed
   for this dispatch; no cap raise anywhere. Note t16
   cond2 production is separately owed (memory) — this
   lane is delta_class only, do not conflate.

RESULT swarm130_delta_t16_pairing priced=1 B0_env=6000000 A=65 B_taper=60 ceil=55.9937 W_exclS=49.8466 WS_all=9.1879288114 margin_incl_env=+3.0407 rho_needed_incl=0.9485 need_nonS=46.8058 need_frac_excl=0.9390 clgp=1 fu=15 index=32768 shape=principal_e0 deg_ge2_count=190 deg_ge2_weight=0.8240 count_check_vs_envelope=1 breakeven_cutoff~3370000 dispatch_cutoff=6000000_full cands=412437 W_deg1_at_6e6=49.0226 margin_incl_priced=+2.2168 buffer_frac=0.0452 margin_at_3e6=-0.4513 density_fallback_margin=+0.6651 shards=32 width=187500 cap_inner=900 timeout_min=30 producer_ms_per_cand_priced=12-30 verifier_ms_per_rec_priced=8-12 extension_beyond_B0=none_degge2_producer_+0.8240_or_jason_B0_raise delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 jason_decision_owed=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: rho 0.9485 vs t15's 0.8689 is not a small
  tightening — it flips the dispatch shape from "truncate
  at 1/3 of B0" to "full range, no extension headroom".
  Rule: quote need_frac_excl and buffer_frac with every
  rho; rho alone hides which regime the lane is in.
- Trouble: deg>=2 forfeiture 0.8240 is 27% of t16's total
  allowable loss (t15: 0.5296 of 7.2845 = 7%) and is
  almost fully incurred by cutoff 1e5 (0.8146) because
  small norms carry the weight — truncation cannot dodge
  it. Rule: deg>=2 weight is a fixed tax on deg1-only
  producers; subtract norm<=C exact weight at every
  checkpoint (checkpoint_w is norm-truncated, not
  prime-truncated — verified in script, t15 sheet's
  constant-subtraction shortcut was t15-specific luck).
- Trouble: verifier index default exists only for t=12
  (t15 friction, repeated): t16 verify without
  `--index 32768` returns all UNVERIFIED. Rule stands:
  (t,index) explicit in emitted verifier commands.
- Measure: next t16 delta artefact is bddf_t16_shards.py +
  32 shard RESULTs scored by verifier; 0 further pricing
  sheets for this lane. If verified margin <0, the priced
  recovery order is deg>=2 producer, then Jason B0 raise.
