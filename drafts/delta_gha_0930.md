# Delta GHA extraction 09:30 PST 2026-12-21

Scope: delta_class t9 only (B=2). Scored from artefact `slot.log` only
(bundle carries ~377 stale sibling logs/json — ignored). No git/Lean.

## 1. BDDF t9 reduction run 50857863325 — BUG, reduced=0 is false

- Run completed/success, branch R1.H2, head `8722ace11f6eabbe2c7b856b4d4270c8da2f3230`,
  target `drafts/bddf_t9_reduction.gp`, GP `[2,17,3]`, EXIT:0,
  elapsed_seconds=4, peak RSS 23648 kB, slot.log sha256
  `f4c8f985487b73509fa134a2c1958e1afc0e6e3a839ccc5c9529bc0d5230a5fa`, 2384 lines.
- Verbatim RESULT:
  `RESULT bddf_t9_reduction_gp candidates=2341 reduced=0 skipped=2341 B0=20000 delta_paid=0 grh=1`
- **That reduced=0 is a comparison bug, not a finding.** GP line 16 tests
  `res[1]==vector(#res[1])`; `res[1]` from `bnfisprincipal` is a column
  vector (`[0]~`), `vector(1)` is a row vector (`[0]`) — never equal in GP,
  so every candidate fell through to SKIP `why=not_principal`.
- Recount from the SKIP records themselves: **e=[0]~ : 1158** (principal —
  these ARE reductions, alpha just never printed), **e=[1]~ : 1183**
  (non-principal, generator class of clgp=[2]). 1158+1183=2341=candidates.
  Principal fraction rho_principal = 1158/2341 = 0.4947 at B0=20000,
  consistent with clgp=2 (half of degree-1 prime ideals principal).
- Ceiling: no alpha witnesses were emitted, so nothing is certified yet;
  delta_paid=0, GRH label retained. Fix is one character class:
  compare `res[1]==vector(#res[1])~` (or `res[1][1]==0` for clgp=[2]),
  re-dispatch same target; acceptance = REDUCED records with alpha +
  independent alpha verification (bddf_prime_witness.py), reduced weight
  recomputed from records. Note principal-only is sufficient-not-necessary:
  e=[1] ideals may still reduce into G_S+2Cl_S if the known subgroup
  contains the generator class — priced separately, not by this run.

## 2. t9 certify Phase-1 shards s00–s15 — ALL 16 SUCCESS, bad=0

Head `0553fb83eeb4b9dc750e6a7b032e25ac516d0e67` all shards, kind=gp,
cap600/shard, all completed/success by 17:32:53Z (09:32 PST),
every EXIT:0, spot_ok=1, clgp=2, fu=8, bad=0, peak RSS 21296–21912 kB.

| shard | run | lo | hi | primes | tested | e0 | e1 | elapsed_ms | slot.log sha256[:12] |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 50857917212 | 2 | 2444299 | 179288 | 179739 | 90161 | 89578 | 116761 | b7db7c2c9f1a |
| 1 | 50857929896 | 2444300 | 5158362 | 179447 | 179566 | 89623 | 89943 | 157580 | 2d3a7b4d900b |
| 2 | 50857943804 | 5158363 | 7973350 | 179372 | 179299 | 89428 | 89871 | 194225 | 15fb5a6aaa90 |
| 3 | 50857952177 | 7973351 | 10853720 | 179379 | 179324 | 89868 | 89456 | 195038 | 538d582a6f10 |
| 4 | 50857961142 | 10853721 | 13782632 | 179371 | 179082 | 89403 | 89679 | 161975 | b990f4a49426 |
| 5 | 50857969694 | 13782633 | 16750185 | 179371 | 178892 | 89591 | 89301 | 172150 | b1f473268f39 |
| 6 | 50857981457 | 16750186 | 19749843 | 179444 | 179392 | 89962 | 89430 | 199258 | 437c4ddc4f88 |
| 7 | 50857990800 | 19749844 | 22776964 | 179385 | 178963 | 89707 | 89256 | 200224 | abc6f0504a58 |
| 8 | 50858002195 | 22776965 | 25828083 | 179391 | 179578 | 89780 | 89798 | 158942 | 0b134b4c63f7 |
| 9 | 50858012559 | 25828084 | 28900509 | 179443 | 178790 | 89277 | 89513 | 133034 | 1d3b4fd82aa8 |
| 10 | 50858021899 | 28900510 | 31992095 | 179448 | 179758 | 90057 | 89701 | 138557 | f4f43ff1db3a |
| 11 | 50858032028 | 31992096 | 35101088 | 179197 | 179179 | 89440 | 89739 | 205716 | bd52729b3179 |
| 12 | 50858043141 | 35101089 | 38226026 | 179459 | 179981 | 89696 | 90285 | 160518 | d1d4451a4676 |
| 13 | 50858054041 | 38226027 | 41365677 | 179604 | 179886 | 89901 | 89985 | 160928 | 3788cf8c4088 |
| 14 | 50858063156 | 41365678 | 44518982 | 179202 | 179497 | 89823 | 89674 | 214977 | e1a6c64d8f0c |
| 15 | 50858072405 | 44518983 | 47685028 | 179553 | 179185 | 89494 | 89691 | 166447 | 0fa5bf900186 |

Totals (recomputed): primes=2870354, tested=2870111, skip=7002912,
e0=1435211, e1=1434900, e0+e1=tested exactly every shard,
e0 fraction 0.50005, sum elapsed_ms=2736330, max shard 215.0s (cap600).
Ranges are contiguous and partition [2, 47685028] (Zimmert bound) with
no gap/overlap (hi+1 = next lo throughout).

Reading, ceiling whole: every tested degree-1 prime ideal of norm
<= 47,685,028 returned a class coordinate in the computed group
(clgp=[2], e in {0,1} split ~50/50), bad=0, no hang/timeout localising
a bad prime. This is Phase-1-complete shape only:
`phase1_shards_complete=1 phase2_owed=1 delta_paid=0` per the shard
aggregator design — shard union is NOT cert=1, delta_class(t9)<=2 is
still open, GRH label retained, closes nothing. Next artefacts:
aggregator verdict on these 16 RESULTs, then Phase-2 (unit/relation
side) or the cap1800 single-run certify verdict, whichever lands first;
and the one-line reduction fix + re-dispatch above.

Friction footer: row-vs-column vector comparison in emitted GP silently
zeroed a whole reduction batch while EXIT:0/RESULT looked well-formed —
caught only by recounting e=[0] in SKIP records. Rule: emitted GP
principal tests compare `res[1]` against a column (`vector(n)~`) and
ship a toy principal prime (known e=0) asserted REDUCED before dispatch;
extraction always recounts record classes against RESULT counts.
Artefact bundles again carried hundreds of stale siblings; slot.log
alone scored, scratch downloads deleted same turn.
