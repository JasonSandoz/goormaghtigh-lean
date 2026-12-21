# swarm109 — t15/t16 BDDF actual-envelope pricing (light, no CAS run)

Date: 2026-12-21. Scope honoured: no git/Lean/heavy/GHA/CAS run;
pure-Python ceiling/pi arithmetic + banked calibrations only.
Sources: `drafts/swarm108_delta_decisions_update.md` §2,
`drafts/bddf_plateau_actual_t15_t16.py` (UNRUN — no actual-margin
RESULT for t15/t16 exists on record), `drafts/bddf_t14_shards.py`,
`drafts/bddf_t12_production.py`, `drafts/delta_t12_certified.md`,
`drafts/t{15,16}_selmer_fast_v3.json` (asserted in the envelope
script). Labels whole: delta_class<=B OPEN both, delta_paid=0,
grh=1, certified=0, closes nothing. This sheet authorises no slot
and raises no cap/B0.

## 1. What is exact, what is density, what is estimated

| | t15 | t16 |
|---|---|---|
| n, kerDimUpper/threshold | 29, 5/12 | 31, 5/13 (kerDim=3, isoUsed=2; honest B uses upper) |
| honest slack B, d=2^(B+1) | 7, 256 | 8, 512 |
| rd, log\|D_K\| | 117.78, 138.2965 | 138.01, 152.7470 |
| index | 49152=2^14·3 | 32768=2^15 |
| clgp (GRH), fu | 1, 14 | 1, 15 |
| S_fin | 2,3,3559559,338336653,43188611737,3606249139079 | 2,3,7,101,107,8651143,3093114177462977494686107993820441047204845537 |
| density B0 (A=B_taper=32.5, grid edge) | 2.83e5 — **density, not a price** | 2.51e6 — **density, not a price** |
| envelope-script default B0 | 3e6 (10.6× density) | 6e6 (2.4× density) |
| pi(B0) exact (sieve) | 216816 | 412849 |
| ceiling at A=B_taper=32.5 (exact constants, -r1=-1) | **47.8360** (D0=47.1575, h_int=0.0691, pole=0.6094) | **55.7699** (D0=55.3915, h_int=0.0737, pole=0.3047) |
| ceiling at wide A=60,B_taper=55 | 48.2495 (pole 1.0688) | 55.9507 (pole 0.5344) |

Density was 6–300× optimistic at t9/t12 (swarm108); the density
B0s above must never be quoted as slot prices. The only quotable
margin is an actual `W_all/margin/rho_needed` RESULT at stated
(B0, A, B_taper, S-inclusion) from the envelope script or a
verified pairing campaign. None exists yet for t15/t16 — that
measurement is the gate, exactly as swarm108 priced it.

## 2. Calibrated expectation at defaults (estimate, NOT a RESULT)

Nearest-neighbour calibration is t14 (n=27, rd=116.18, closest
field to t15): actual excl-S W_all=45.8967 at B0=5e6,
A=B_taper=32.5, ceiling 45.9673, margin **-0.0706**, incl-S-odd
**+2.9419** (S gain 3.0125, load-bearing), rho_needed=0.9403
incl-S. W_all is to first order a function of L=log B0 and shape
(slope dW/dL ≈ 4·f(L) ≈ 3.5 at these L), with a field-dependent
Mertens shift of order ±1–2 (density-model residual was -8.4 at
C13/B0=1e5 to -12.3 at t14/B0=5e6, so density margins overstate
actual margins by roughly that much; do not use them).

Transferring t14's actual W_all by slope only:

- **t15, B0=3e6** (L=14.914 vs t14 15.425): W_all ≈ 45.90 −
  3.57·0.511 ≈ **44.1 ± 1.5**, ceiling 47.836 ⇒ excl-S margin
  ≈ **-3.8 ± 1.5**, rho_needed ≈ 1.09. Script incl-S-odd gain
  at 3e6 is **exactly 0**: odd S primes ≤3e6 are only p=3, which
  the script omits (3 | index, Dedekind invalid), and the next
  S prime 3559559 > B0 (its per-ideal weight would be ~1e-5
  anyway). So unlike t14, t15 gets **no S rescue inside the
  envelope script at default B0**; headline = incl-S-odd.
  True S weight above p=2,3 (omitted, skip-safe) is the only
  S upside and is uncomputed (see §4).
- **t16, B0=6e6** (L=15.607): W_all ≈ 45.90 + 3.54·0.182 ≈
  **46.5 ± 1.5** (rd=138 shift likely adverse, so centre may be
  optimistic), ceiling 55.770 ⇒ excl-S margin ≈ **-9.2 ± 1.5**,
  rho_needed ≈ 1.20. Script incl-S-odd adds ideals above
  p=3,7,101,107 (8651143 > B0; p=2 omitted). Per degree-1 ideal,
  all-m weight at A=B_taper=32.5: p=3: 1.772, p=7: 1.151,
  p=101: 0.181, p=107: 0.173 (higher-degree ideals add less).
  Even a t14-sized S gain (~3) leaves incl-S margin ≈ -6;
  S is not load-bearing enough to rescue t16 at 6e6.

Pre-registered reading (so the measurement cannot be spun):
margin<0 at default B0 kills a pairing dispatch **at that B0**
for every certified subset (W_all is the upper envelope);
rho_needed>1 is impossible to meet by witnesses. Estimated
crossings by slope extrapolation (labelled, ±factor ~1.5):
t15 excl-S B0 ≈ 3e6·e^(3.8/3.57) ≈ **8–9e6**; t16 excl-S
B0 ≈ 6e6·e^(9.2/3.54) ≈ **8e7**, incl-S perhaps 3–5e7.
Both crossings are **beyond frozen B0** ⇒ a Jason decision with
this pricing attached, never a silent B0 raise. t15 is the only
one of the pair within one modest B0 step of feasibility; t16
at any B0 ≤6e6 is priced dead by this calibration, pending the
actual measurement contradicting it.

## 3. Shard counts and cap900 feasibility (if/when margin ≥ 0)

Pairing shape is t11/t12/C13/t14's: computed clgp trivial ⇒
principal witnesses e=0, (alpha)=(p,z-r), exact alpha verification
afterwards; candidates ≈ pi(B0) (degree-1 count averages 1/prime;
t12 measured 148992 candidates / 148929 primes). Only measured
unit cost on record: t12 (n=23) bnfisprincipal **37ms/ideal**,
bnfinit 8.6s; t14 was priced at the same 37ms (~400s/shard,
32 shards, B0=5e6). Degree 29/31 cost is unmeasured — sensitivity:

| ms/candidate | t15 total (216816 cand) | t15 /32 shards | t16 total (412849 cand) | t16 /64 shards |
|---|---|---|---|---|
| 37 (t12 measured) | 8022s | 251s | 15275s | 239s |
| 60 | 13009s | 407s | 24771s | 387s |
| 90 | 19513s | 610s | 37156s | 581s |
| 120 | 26018s | 813s | 49542s | 774s |

Recommended emit shape (equal width 93750, mirroring t14):
**t15: 32 shards × (0,3e6]; t16: 64 shards × (0,6e6]**.
Cap900/shard is feasible with headroom up to ~90ms/candidate
(≤610s principal work + bnfinit/factor/heartbeat overhead);
at 120ms it is borderline (774–813s before overhead) and the
correct response is more shards, not a cap raise. 16/32-shard
shapes are NOT cap900-safe above ~60ms (t16/32 = 774s at 60ms,
1161s at 90ms) — do not copy t12's 16 or t14's 32 blindly.
At the estimated t15 crossing B0≈8.7e6 (pi≈5.9e5), 64 shards
at 60ms ≈ 550s/shard — still cap900-feasible, but B0>3e6 is a
Jason decision. At t16 crossing scale (B0≥3e7, pi≥1.86e6)
the campaign is ≥186 shards at 60ms/600s-target — a large-B0
campaign decision, not a frozen-cap slot; price it only from
an actual slope RESULT.

Envelope measurement itself: one slot per t at frozen cap900
(main-dispatched; hybrid factormod p≤sqrt(B0) + polrootsmod
above, per script header). Risk: the script prints RESULTs
only after full enumeration, so a cap900 timeout yields no
checkpoint slope — see generator owed (c).

## 4. Generator owed (nothing emitted by this sheet)

No `bddf_t15_*`/`bddf_t16_*` pairing generator or shards exist.
Owed, in order:
(a) **Actual-envelope RESULTs first** (main, frozen caps):
    `bddf_plateau_actual_t15_t16.py --t 15` / `--t 16` at
    defaults, scored as (B0, A, B_taper, S-inclusion, W_all,
    ceiling, margin, rho_needed, slope_last, extrap_cross_B0).
    Dispatch pairing shards only if incl-S margin ≥ 0 at a
    B0 Jason has approved; margin in (-2,0) reprices one B0
    step; margin ≤ -5 defers the field (new method / R6
    trigger discussion), per §2 estimates t16 is the likely
    defer and t15 the likely one-step reprice.
(b) **Pairing generator** `bddf_t15_t16_shards.py` in t14 shape,
    parameterised (t, B0, nshard): parisize 2e9 before bnfinit;
    assert clgp=1, cyc=[], fu=14 (t15) / 15 (t16) else ABORT
    RESULT; skip S_fin primes ≤B0 (t15: 2,3; t16: 2,3,7,101,107
    at defaults — double-count guard, S weight scored separately);
    Dedekind guard p ∤ index (t15 p=3 excluded by S-skip already;
    t16 index 2-power, all odd p valid); idealprimedec match
    (p,z-r); bnfisprincipal(bnf,pr,1); alpha=nfbasistoalg power-
    basis Mod form; PAIRED/SKIP records, heartbeat every 2000
    primes, RESULT last, missing RESULT = slot failure.
    Refuse-overwrite emit; partition of (0,B0] asserted.
(c) **Envelope-script hardening before dispatch**: stream
    checkpoint RESULTs during enumeration (or split by B0 range)
    so a cap900 expiry still returns a slope; currently
    timeout = no data. Also fix f at the actual_opt params in
    the certificate path (grid-chosen f is pricing, not proof).
(d) **Exact S weight**: compute W_S via idealprimedec for ALL
    S primes incl. p=2 (both t) and p=3 at t15 (index-divisible,
    Dedekind-invalid in script), labelled lower bound (huge S
    primes omitted, terms ≥0). t14's gain was 3.0125 and
    load-bearing; t15's omitted p=2,3 weight is its only S
    upside and must be a number, not a hope, before any
    B0-step decision. Poitou debt 3 (quotient/H_known) remains
    on the critical path whenever S gain is load-bearing.
(e) **Verifier/scorer wiring**: `bddf_prime_witness.verify`
    with index=49152 (t15) / 32768 (t16) passed explicitly
    (unknown index = UNVERIFIED, never passed); dedupe (p,r)
    across shards; margin quoted only as verified W + W_S_lb
    vs ceiling at fixed (A,B_taper), S-inclusion whole.
    Pure-Python verify is ~0.57s/record (t12) ⇒ GP batch
    verification shape required at 2–4e5 records.

## 5. Decision summary

- No Jason decision owed to *measure*: envelope slots at frozen
  cap900/default B0 are main-dispatchable per swarm108.
- Jason decision owed before: any pairing dispatch at
  B0>3e6 (t15) / B0>6e6 (t16), cap>900/shard, or a t16
  large-B0 campaign. Default on silence: do not run.
- Expected outcome on calibration: t15 margin ≈ -3.8 excl-S
  (= incl-S-odd in-script), crossing ~8–9e6, 64-shard cap900
  campaign priceable; t16 margin ≈ -9.2 excl-S, ~-6 incl-S,
  crossing ≥3e7, defer unless measurement refutes calibration.
  Estimates pay nothing: delta_paid=0, grh=1 either way until
  verified W > ceiling **and** the Poitou gate discharges.

RESULT swarm109_t15_t16_bddf_envelope t15_B7_d256_ceil47.8360_B0default3e6_pi216816_est_margin_exclS-3.8_inclSodd_gain0_cross~8.7e6_shards32_cap900_ok_to90ms t16_B8_d512_ceil55.7699_B0default6e6_pi412849_est_margin_exclS-9.2_cross>=3e7_shards64_cap900_ok_to90ms density_B0_2.83e5_2.51e6_not_a_price generator_owed=1 actual_RESULT_owed=1 delta_paid=0 grh=1
EXIT:0

## Friction footer

- Trouble: density B0 (2.83e5/2.51e6) and script-default B0
  (3e6/6e6) sit side by side and both read as prices; neither
  is — density is 6–300× optimistic and defaults are unmeasured,
  with calibrated margins ≈ -3.8/-9.2, i.e. defaults likely
  kill rather than enable a dispatch. Rule: quote t15/t16 only
  as (ceiling-exact / margin-estimated-from-t14 / actual-RESULT-
  owed / delta_paid=0); a B0 number without a margin RESULT
  attached is not a price.
- Trouble: t14's S gain (+3.0125) silently transfers in
  intuition to siblings, but t15's in-script incl-S-odd gain at
  3e6 is exactly 0 (p=3 index-omitted, next S prime >B0) and
  t16's is bounded by small per-ideal weights. Rule: every
  BDDF sheet computes the S-gain ceiling from S_fin∩(0,B0]
  explicitly before calling S load-bearing or negligible.
- Trouble: shard counts copied from t12 (16) / t14 (32) break
  cap900 at degree 29/31 if unit cost rises past ~60ms, and
  37ms is measured only at n=23. Rule: shard count priced from
  pi(B0) × ms-sensitivity table with ≥90ms headroom, never by
  sibling analogy.
- Measure: next t15/t16 artefact is an actual-envelope RESULT
  (margin/rho/slope) or the exact W_S number; 0 further pricing
  sheets until one lands.
