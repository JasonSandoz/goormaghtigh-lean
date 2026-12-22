# swarm112 — saturation next step across enlarged slices t15/C13/t18/t17/C19

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS run by author; this
file is the only write. Sources: `swarm110_saturation_pricing.md`
(A/B/C split, R3/R5 routes — not re-derived here),
`swarm103_orbit_cond2_integration.md`, `swarm112_t17_iso_next.md`,
`swarm112_t18_enlarged_preflight.md`, `swarm112_c19_theory.md`.
No Magma (no licence). H2 OPEN; `delta_paid=0`, `closes=0`.
Prices = judgement in swarm slots (1 slot ≈ one light subagent run),
caps frozen, not time guarantees.

## 0. Headline

**Cheapest next step = a C13 pilot of the 3-saturation route (R3
local log-lattice primitivity), preceded by one shared
torsion+ledger slot. Total ceiling 2 slots + 1 CAS slot. Spend
nothing on t17/C19 saturation until their iso gates discharge, and
nothing on t15/t18 until the C13 pilot returns a verdict.**
Rationale: 2-saturation (claim B) is already free-given-Selmer-id
at every span-full slice (swarm110 §2) — there is nothing to buy
there. The only purchasable saturation content is claim C
(3-saturation / Coleman log primitivity), and C13 is its cheapest
testbed by an order of magnitude: s=2 basis {D0,D5}, D0's p=3 log
already exported (`coleman_t13_p3_logD0_export.json`, prec10), so
the pilot owes exactly one new basis log (D5) plus the
integral-lattice normalisation design that swarm110 flagged as
"the whole content". If the normalisation cannot be pinned, or the
local index is divisible by 3, we learn R3 is dead/inconclusive for
the price of the smallest slice instead of s=11 at t18.

## 1. Slice state (supersedes swarm110 §1 where noted)

| slice | span (computed kernel) | iso / kerUpper | GRH | saturation A (rank) / B (2-sat) | C (3-sat) |
|---|---|---|---|---|---|
| C13 | **2/2** {D0,D5} | isoUsed=0, upper 2 | 1, + omitted [269] debt | free given Selmer-id (GRH+[269]-labelled) | UNKNOWN (R5) |
| t15 | **5/5** {D0,D3,D6,D9,D15} | isoUsed=0, upper 5 | 1 | free given Selmer-id (GRH-labelled) | UNKNOWN (R5) |
| t18 | **11/11** (crack24 closed it; swarm110's 10/11 superseded) | isoUsed=0, upper 11 | 1 | free given Selmer-id (GRH-labelled); independent verifier still owed (`independent_verifier_owed=1`) | UNKNOWN (R5) |
| t17 | **5/5 in computed kernel** (crack30 x4=1 hit; swarm110's 4/5 superseded) | **isoUsed=2, upper 7 — ISO-GATED** | 1 | **not even conditionally bought**: true s may be 7, span-full may be span-deficient | UNKNOWN; do not price until iso=0 |
| C19 | 5/6, missing c5+c6=1 | **isoUsed=1, upper 7 — ISO-GATED** | 1 | not bought (gap 1 + iso) | UNKNOWN; do not price until closing gen + iso=0 |

Standing rules carried whole: cond2 vacuity needs none of A–C, so
no cond2 row waits on this file; saturation is consumed only by
Coleman fusion / true-annihilator primitivity; no bare "saturated"
anywhere — the swarm110 §5 sentence ("2-saturation via span-full +
Selmer identification (GRH-labelled; iso status per slice);
3-saturation UNKNOWN (R5)") rides every claim until §2 lands.

## 2. The priced next step (in order; each step gates the next)

### Step 0 — shared torsion convention + saturation ledger (1 light slot, 0–1 CAS)

Pin `J(Q)_tors` (or state saturation in `J(Q)/tors` explicitly) for
the five slices by reduction mod two good primes, or cite an
existing export if one pins it (none cited in sources read);
write the per-slice ledger row (basis named basis-only, A/B/C
status verbatim per §1) into the S1c text. Price: 1 light slot;
CAS only if no export pins torsion, then 1 light CAS slot total
across all five slices (swarm110 §2 estimate). Ceiling: if torsion
is not pinned by two-prime reduction in that slot, record
`tors: UNPINNED` and stop — do not escalate to a torsion
computation project; A/B wording already survives via the
`J(Q)/tors` formulation.

### Step 1 — C13 R3 design slot (1 light slot, 0 CAS) ★ the real gate

Design only, no computation: (i) normalised integral basis of the
dual of `H^0(X,Ω¹)` / formal-group lattice at p=3 for the C13
curve, with the normalisation proved, not asserted; (ii) exact
statement "elementary divisors of the Γ-log lattice prime to 3 ⇒
global 3-saturation", with hypotheses listed (basis-only Γ={D0,D5},
torsion convention from Step 0, α₀-unit/`c_e` Newton gate
discipline for the D5 log — never j0); (iii) pre-registered
verdict tokens: `sat3_C13=1` / `inconclusive_local_index_div3` /
`design_failed`. Kill criterion K-design: if the integral-lattice
normalisation cannot be pinned to a checkable statement within
this one slot, R3 is dead as priced — fall back to R5 everywhere,
do not run Step 2, do not re-price R3 larger without a Jason/main
decision. A primitivity check against an unnormalised basis proves
nothing and must not be run for morale.

### Step 2 — C13 R3 pilot run (1 CAS slot, only if Step 1 passes)

Compute log(D5) at p=3 (log(D0) already exported, prec10 — reuse
only if its normalisation matches Step 1's; otherwise recompute
both inside the same slot), form the 2-column log lattice,
elementary divisors vs the Step-1 integral basis. Ceilings, frozen:
prec ≤ 12 (existing prec10/12 precedent; no prec escalation),
existing frozen CAS timeouts, no cap raise, no Magma, one run —
an inconclusive result is a result, not a rerun trigger.
Kill/inconclusive criterion K-pilot (pre-registered, swarm110 §4):
local index divisible by 3 ⇒ **inconclusive, not a disproof** of
3-saturation; verdict `inconclusive_local_index_div3`, fall back
to R5 at C13, and — pricing kill — **do not fan R3 out to
t15/t18** on the back of an inconclusive pilot; fan-out then needs
a fresh decision with the pilot data in hand. Success
(`sat3_C13=1`) buys: C13 Coleman rows primitive mod 3
unconditionally-on-saturation (GRH/[269] labels on A/B unchanged),
plus a validated template whose marginal price at other slices is
then just their basis logs.

## 3. What is explicitly NOT next (priced deferrals)

- **t15 R3**: deferred until pilot verdict. Marginal price after a
  successful pilot: 1 CAS slot (5 basis logs, none exported yet)
  reusing Step-1 normalisation pattern. Before the pilot it risks
  5 logs against an unvalidated normalisation — dominated.
- **t18 R3**: deferred last. s=11 basis logs is the largest log
  bill, and the independent verifier for the enlarged artefact is
  owed before saturation spend on top of it. Marginal price after
  pilot + verifier: 1–2 CAS slots (11 logs). Any t18 saturation
  claim before `independent_verifier_owed=0` is producer-asserted;
  reject at brief stage.
- **t17 / C19**: saturation spend = 0 until isoUsed=0 (t17: diag
  branch first, swarm112_t17_iso_next; C19: closing generator +
  iso). If true s jumps (t17→7, C19→7), basis, span and any log
  lattice computed now are scrap. Their saturation rows stay
  exactly as §1 until then; C19's landed q_computed cond2 row is
  not displaced by any of this.
- **R2 height-regulator / R4 full MW saturation / Sel^(3)**:
  dead/infeasible per swarm110 §4, unchanged. **R1-style "span
  argument gives 3-saturation"**: wrong on its face, reject.
- **delta_class / GRH removal** is the dominant cost of A+B and is
  *not* saturation work; nothing here prices, blocks, or is
  stranded by it. When it lands at a slice, A+B upgrade
  automatically.

## 4. Ceilings summary (hard stops, no silent extension)

Total authorised-by-this-pricing envelope: Step 0 (1 light +
≤1 CAS) + Step 1 (1 light) + Step 2 (≤1 CAS, gated) = **≤2 light
+ ≤2 CAS slots, prec ≤12, caps frozen, no rerun on inconclusive,
no fan-out past C13 without pilot success or a fresh decision.**
Any of {prec >12, second pilot run, t15/t18 log computation,
t17/C19 saturation spend pre-iso, cap raise} is a new decision
for Jason/main, named as such — not a continuation. Success
ceiling honestly stated: even `sat3_C13=1` closes no slice, no
leaf, no Branch; it retires one conditional in C13 Coleman fusion
and validates the template. `closes=0` either way.

RESULT swarm112_saturation_next slices=C13:2/2,t15:5/5,t18:11/11,t17:5/5_iso_gated(isoUsed=2,upper7),C19:5/6_iso_gated(isoUsed=1,upper7) B_2sat=free_given_selmer_id_at_spanfull C_3sat=UNKNOWN_R5_all next=step0_torsion_ledger(1light+<=1CAS)>step1_C13_R3_design(1light,K-design)>step2_C13_pilot_D5log(1CAS,prec<=12,K-pilot) defer=t15/t18_until_pilot_verdict,t17/C19_until_iso0 ceilings=2light+2CAS,no_rerun_inconclusive,no_fanout magma=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: swarm110's slice table was already stale at two
  slices (t17 4/5→5/5 via crack30, t18 10/11→11/11 via crack24);
  the current state had to be reassembled from three swarm112
  files before pricing meant anything. "Saturation owed" in the
  brief also still spans claims A/B/C plus unit-saturation
  (`saturation.py`) — the swarm110 tagging rule is not yet being
  followed in briefs.
- Guessed: all slot prices (judgement from swarm110 precedents, no
  runs); that log(D0) prec10 export's normalisation will match
  Step 1's (if not, Step 2 recomputes both logs in-slot — priced
  in); that two-prime reduction pins torsion cheaply at genus
  12–18 (Step 0 ceiling covers failure).
- Rule that would help: briefs quoting a span fraction cite the
  producing artefact + iso/cert labels and date it, since span
  state now moves faster than the pricing notes that consume it;
  and every "saturation" brief tags A/B/C at first use (swarm110
  rule, re-issued).
