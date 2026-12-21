# δ_class ≤ slack after Route A death — alternatives, ranked

Date: 2026-12-20 (H2 swarm65 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Paper/planning sheet only — it
authorises no run, no cap change, and no install by itself.
If a newer RESULT line contradicts a row here, the RESULT
line wins and this sheet is superseded in place, not stacked.

Sources: `drafts/gs_sign_adjudication.md` (Route A death,
stronger form), `drafts/delta_class_queue_v3.md` (B table,
GS arithmetic, non-GS assessment), `drafts/grh_removal_v2.md`
§0/§4 (certify cliff, ceilings), `drafts/delta_class_gs_shaving.md`
§0–§3 (Route A/B definitions, killed list),
`drafts/certify_ladder_scripts.md` (certify_one, diag mode),
φ RESULT lines in `drafts/delta_unit_legendre_*_20261220.log`.

## 0. Premise correction — the death is not odd-t only

The brief for this sheet said "Route A death at odd t",
leaving even-t GS and a narrow-class line as live
alternatives. `gs_sign_adjudication.md` §2–§3 supersedes
that framing, and this sheet follows the adjudication:

- **Route A (u0-line candidate) is dead at every t, both
  branches.** (i) square ideal + (iii) coord_{P2}(α) = u0
  is inconsistent for any α ∈ K× in this family, because
  P2 is principal ((a_t) = P2, N(a_t) = (−1)^t·2) and the
  two product-formula pairings (α, −1) and (α, a_t) demand
  incompatible signs at odd t, and demand a_t < 0 at even
  t where a_t > 0. Even-t fields (t10, t12, t14, t16, t18)
  get **no** Route A escape; the t16 (1,1) and t15 (0,2)
  combos are dead with it (adjudication §4).
- **The narrow line is vacuous, twice over.** r1 = 1 ⇒
  Cl⁺ = Cl (every principal ideal is narrow-principal via
  −1), and α < 0 with (i) + coord ∈ {0, u0} is impossible
  anyway (pairing with −1). There is no narrow shave to
  collect, at any field, and "shave=0 reason=sign" in any
  future run is a defect signal, not a datum.
- **The only paying candidate line is coord = 0, α > 0**
  (sign then automatic), Legendre −1 at some odd 𝔭 ∈ S_K:
  an explicit unramified quadratic from computed ambient
  data. That is §2 route R2 below — a contingency of
  Slot V, not a staffed expectation.
- (★) itself ([𝔭] ∉ 2Cl for some 𝔭 ∈ S_K) is **not**
  disproved. What died is exhibiting its witness from the
  computed unit span on the u0 line. A true coord-0 witness
  is class-group information of exactly the kind δ_class
  measures.

Standing ceilings, unchanged and binding on every route
below: δ_unit^hi = 0 at all 11 GRH-conditional fields
(φ rank = t, EXIT:0), so the rank-bound close per field is
exactly δ_class^hi ≤ B, B = honest slack, zero headroom
beyond B. Any such close is rank-bound only, PROVISIONAL
until bridge B1/B2a; it never de-conditions a cond2 prod
row (σ needs δ = 0 total or cond1/cond2 immunity). Every
GS-derived number is **conditional on unproved 2-tower
finiteness** and must carry that hypothesis in the same
sentence; GS trades GRH for a named hypothesis, it does
not remove the GRH label. S-unit identification (Slot V)
is owed per field before δ_unit = 0 and any δ_class half
can be summed in one claim. Killed routes stay killed
(Minkowski/analytic/genus, S-tower GS, Magma — no licence;
queue v3 §0/§3, shaving §3.3): reopening one needs new
mathematics cited, not a slot.

## 1. The arithmetic every alternative must beat

B, GS bound d_GS (conditional on finiteness), shave needed
s = d_GS − B, and relation shave c needed **alone** now
that s from Route A = 0 a priori (c from excluding
d = B+1: (B+1)² ≥ 4(B+1+t−c); queue v3 §1 table extended):

| field | t | B | d_GS (cond.) | s needed | c alone needed | log10\|d_K\| |
|---|---|---|---|---|---|---|
| C13 | 13 | 8 | 9 | 1 | **2** | 45.71 |
| C19 | 19 | 9 | 10 | 1 | 4 | 82.64 |
| t16 | 16 | 8 | 10 | 2 | 5 | 66.34 |
| t15 | 15 | 7 | 9 | 2 | 7 | 60.06 |
| t10 | 10 | 5 | 8 | 3 | 7 | 35.48 |
| t17 | 17 | 7 | 10 | 3 | 9 | 71.72 |
| t11 | 11 | 4 | 8 | 4 | 10 | 40.43 |
| t14 | 14 | 5 | 9 | 4 | 11 | 55.76 |
| t18 | 18 | 4 | 10 | 6 | 17 | 77.16 |
| t9 | 9 | 2 | 8 | 6 | 10 | 30.64 |
| t12 | 12 | 2 | 9 | 7 | 13 | 45.46 |

Read-off: relation-shave-only pays at C13 (c ≥ 2) and
nowhere else with any known mechanism (C19 c ≥ 4 already
recorded dead; c ≥ 5 is not a literature search, it is a
new theorem). Coord-0 shave s pays only where s ≤ 2 is
even conceivable (C13, C19, t16, t15) and only if ker V
is unexpectedly large. Everywhere else δ_class moves
only via δ_class = 0 outright (certify-class), an
immunity bypass of the σ route, or a genuinely new
method. t9 accounting flag stands (computed clgp [2];
re-derive δ_class definition there before quoting).

Naming warning: "Route B" below means GS relation shave
(shaving §0B) unless stated. It is **not** Coleman
generator-search Route B; do not let the shared name
merge their queues or budgets.

## 2. Routes, ranked by cost/payoff

Cost = agent/machine time to a decision-grade answer.
Payoff = fields whose δ_class (or σ bypass) it can
actually move, discounted by conditionality. Ranked:

### R1. Literature pack: relation shave c ≥ 2 at C13 + finiteness thresholds + 2-part software check (paper, parallel, no CAS)

Three half-day paper checks, swarm-parallel, no heavy
slot, no Jason decision needed to *read*:

1. **Shafarevich refinement, C13 only.** Pull the exact
   statement in use (Koch/Neukirch, theorem number) and
   recompute correction terms for K: signature (1,12),
   μ2 ⊂ K, μ4 ⊄ K, one dyadic prime (e = 25, f = 1),
   unit signature map surjective (certifiable from one
   computed negative unit — computed units are true
   units), P2 principal. Needed r − d ≤ 11. Pre-registered
   readings: c = 1 (r − d ≤ 12) is arithmetically useless
   alone and no longer stacks with Route A (s = 0), so
   c = 1 = kill, recorded as such, not "half a shave";
   c ≥ 2 ⇒ δ_class ≤ 8 at C13 **conditional on unproved
   2-tower finiteness**, rank-bound only. Guard the known
   trap: any r − d ≤ 10 via local H² sums is almost
   certainly the G_S bound with d(G_S) ≠ d(Cl[2])
   substituted — check which group the cited d belongs
   to before staffing (shaving §3.2). Also check
   Hajir–Maire-style splitting-condition variants on
   paper before citing them: imposing S-splitting raises
   the relation side, and with |S_K| = 32 at C13 the
   arithmetic must be shown, not gestured at; expected
   kill, but a cited kill is the deliverable either way.
2. **Tower-finiteness thresholds.** Exact unconditional
   Odlyzko/Martinet root-discriminant bound for infinite
   2-towers at r1/n = 1/(2t−1), cited statement +
   hypotheses, evaluated at t9 (63.48), C13 (67.36),
   t10 (73.72) — the only fields within plausible range.
   Expected kill (companion sheets record C13 as
   infinite-tower territory); GRH-conditional Odlyzko is
   circular, never progress. Ceiling: finiteness alone
   closes nothing (d_GS > B everywhere); it only
   de-conditions a shave already landed. Its value is
   replacing folklore with a cited number so R1.1/R2
   outcomes can be quoted honestly.
3. **2-part-only / proof-mode software check.** Does any
   available-without-Magma system (Hecke.jl/Oscar, KASH)
   certify the 2-part of Cl or Cl_S, or class group with
   proof, at degree 17–37 without Minkowski-scale
   generation? Standing record: proof options rest on
   the same generation check (grh_removal_plan §5);
   half-hour literature check legitimate, install+run
   without it is not, and install itself is Jason's call.
   A cited "no" closes the software branch cleanly; a
   cited "yes, with bound X" re-prices R4.

Payoff: R1.1 is the only route that can move any field's
δ_class on paper alone (C13, conditional). R1.2/R1.3 are
kill-confirmation that stops re-proposal. Cheapest
decision-grade work available; do first, in parallel.

### R2. Slot V per field with coord-0 contingency pre-registered (light CAS, serial, cap 300s each)

The surviving candidate line (§0): α ∈ ker V,
coord_{P2}(α) = 0, α nontrivial, Legendre −1 at some odd
𝔭 ∈ S_K. Slot V is owed anyway per field for S-unit
identification before any δ sum can be claimed, so the
marginal cost of the contingency is the enumeration
design, not the slot. C13/C19 Slot V already landed as
expected (rankV = 32/33, kerVdim = 13/19); remaining
fields t9–t18 (minus certified) each need their own
dec/V artefact, constants redone per field, none
transplanted.

Pre-register before any run: expected ker V = unit span
+ S-prime principal gens with dyadic injection ⇒ coord-0
set = {1}, s = 0, nothing pays — that is the expected
outcome and it is still a landed S-unit identification,
not a failure. Paying outcome requires ker V strictly
larger than expected; each independent coord-0 α with a
Legendre −1 gives s += 1 toward §1's s-needed column
(only C13/C19 s = 1, t16/t15 s = 2 are within reach of a
small surprise), and the resulting bound is still
**conditional on unproved 2-tower finiteness**. Any
extra ker V vector also forces re-derivation of the
δ_class accounting before any quote (queue v3 §1 cap 1),
and a "solvable u0" or "sign < 0" outcome anywhere is a
coord/gram defect-stop (adjudication §5), material for
the v = 2 Selmer rows, never a shave.

Order: t16, t15 (s = 2, only fields where a surprise
pays beyond C13/C19), then t10 (smallest remaining,
feeds R4 pricing), then the rest as S-unit debt only —
t11/t14/t17/t18/t9/t12 Slot V is identification work,
explicitly not δ_class staffing, and must not be sold
as such. One heavy CAS at a time, main-held, log contract
per queue v3 §4 (missing RESULT = failure even on
EXIT:0, `test ! -e` guard, no `bnfcertify`).

### R3. cond1/cond2 immunity (theory, bypasses δ_class for the σ route)

δ_class ≤ B only ever closes the rank-bound leaf. The
σ/Stoll route needs δ = 0 total **or** a per-field
cond1/cond2 immunity proof — and immunity, if proved,
makes δ_class moot for that field's σ closure regardless
of B. This is the only listed route whose payoff is not
capped by §1 arithmetic and not conditional on tower
finiteness. Cost is theory time, unpriced on current
record (no design sheet prices it per field); first step
is a paper scoping: what exactly must be shown immune,
for which fields cond2 prod rows already exist (t12, t14
GRH-labelled; C19/t10/t11 Stage-1), and whether one
argument covers a family or each field is bespoke.
Rank below R1/R2 only because cost is unknown until
scoped; if scoping shows a family argument, it jumps
the queue. Do not staff per-field immunity attempts
before the scoping sheet exists.

### R4. Certify, Jason-gated — priced menu, no silent extension

Measured cliff (grh_removal_v2 §0): full certify success
≤ log10|d_K| 25.9 (t8); t9 full+quotient+diag EXIT:124
(900/900/600s, 30.64); t10–t12 full EXIT:124 @900s;
C13 full+quotient EXIT:124 @3600s (45.71), pre-registered
no-rerun. Expiry logs carry START/clgp only — no stage
evidence inside certify — so "try longer" is currently
blind. **No cap grows without Jason's explicit
machine-commitment decision**, cap + log name
pre-registered, `certify_one.gp` only, stage prints
mandatory, t9 (smallest expired field) diagnostic before
any production field. Options to put to Jason, priced:

- **R4a. Do nothing (default).** δ_class stays unbounded
  past t8; GRH labels stand field-by-field; effort goes
  to R1–R3. Cost 0. This is the standing position until
  Jason decides otherwise — not a stall, a decision
  already on record.
- **R4b. t9 diagnostic first (the only certify spend
  this sheet recommends asking about).** `T=9 MODE=diag`
  (debug stage prints), cap 600s, fresh log name,
  main-held, mem-gated. Buys stage evidence: which stage
  eats the cap, or the recorded fact that 600s produces
  no stage output (itself evidence a longer blind run
  buys nothing observable). Pays no field by itself
  (t9 B = 2, σ repair owed regardless); its value is
  pricing every longer run honestly. Note t9 diag
  already expired once @600s on record — Jason should
  be told that; a repeat is only worth it if the new
  run's stage-print/heartbeat discipline differs from
  the expired one, stated in the ask.
- **R4c. Longer t9 quotient/full (cap Jason sets, e.g.
  3600s = 1 machine-hour, or 7200s = 2).** Only after
  R4b says what the hour buys. Quotient =1 ⇒ δ_class = 0
  at t9 (with computed clgp [2] accounting re-derived);
  full =1 ⇒ δ = 0. Either closes t9's δ debt outright
  (σ repair still separate). Probability: unquotable
  from current logs — no stage evidence, success cliff
  is 4.7 log10 units below t9 — present it as buying a
  chance, not an expectation. Serial heavy slot is
  blocked for the full cap; that opportunity cost is
  part of the price.
- **R4d. t10 quotient, unattempted target.** t10 full
  expired @900s; quotient never attempted (35.48, B = 5,
  smallest s ≥ 3 field). A quotient slot at cap 900s is
  a new target, not a cap extension — but standing rule
  is t9 diagnostic before production fields, so this
  needs Jason to waive or reorder that rule explicitly,
  in the same decision. Quotient =1 ⇒ δ_class = 0 at
  t10, the only outcome class that also feeds σ.
  Cliff evidence says unlikely; it is still the cheapest
  δ_class = 0 test in the queue (queue v3 §3).
- **R4e. C13 (or larger) longer rerun — not
  recommended.** C13 full+quotient already burned
  3600s ×2 with a pre-registered no-rerun; deg 25,
  log10|d_K| 45.71 is ~20 units past the success cliff.
  Any ask here must name cap (multi-hour), what R4b
  evidence justifies it, and that it overrides the
  no-rerun registration. t14+ certify (never attempted,
  log10|d_K| ≥ 55.76) is strictly worse value; do not
  menu it.
- **R4f. Hecke/KASH install.** Jason decision, gated on
  R1.3 returning a cited proof mode beating
  Minkowski-scale generation. No install on spec.

Every R4 run: exact gp path, `</dev/null`, START with
pid/avail/memGate/script sha/cap, signal trap writing
EXIT, per-stage heartbeat, `test ! -e` log guard,
missing RESULT = failure. A timeout is recorded and the
field stays GRH-labelled; it never auto-escalates to a
bigger cap.

### R5. Re-derivation candidates — paper kills unless arithmetic shown

Each needs a one-page arithmetic derivation before any
slot; expected outcome is a recorded kill:

- **Enlarge/change S.** Adding primes to S shrinks Cl_S
  but grows the ambient and moves kerDim/threshold;
  δ_class accounting must be re-derived whole. Staff
  only if the derivation shows B strictly improves net
  of ambient growth — shaving by fiat paid back in
  kerDim is the expected wash.
- **S-tower / splitting GS.** Killed on record (S_K
  large, G_S generator rank includes the S-unit space,
  no finiteness reason; GS there bounds relations from
  below). R1.1's Hajir–Maire check is the only reopening
  path, and it must show relation-side arithmetic.
- **2-part via small prime ideals (φ-dual).** Needs
  least-inert-prime / effective Chebotarev bounds;
  unconditional bounds astronomically infeasible, GRH
  bounds circular. Killed (queue v3 §3); reopening
  needs a cited explicit bound with feasible norm cap.
- **Unramified-quadratic enumeration from ambient.**
  Gives lower bounds on d, never the upper bound
  δ_class needs; saturation is δ itself. Circular —
  it is R2's candidate space, already counted.
- **Subfield/norm tricks.** Stem fields deg 2t−1,
  expected full symmetric Galois group, no subfields.
  Not queued without a cited mechanism.
- **Genus/ambiguous, Minkowski, analytic h_K.**
  Documented traps/kills at these root discriminants
  (67–171); genus classes in S are bookkeeping, not a
  bound. Do not re-propose.

### R6. Fallback: GRH-conditional H2, labelled (Jason decision)

If δ_class lands nowhere: H2 shipped GRH-conditional
with the hypothesis named in statement/leaf, per-field
labels shrinking only as fields actually close, R3 leaf
shapes unchanged. Options (hold R3 / spend R3 with
provenance disclosure / conditional-statement reduction
if LTS rules allow) are Jason's, and R3 is the last
slot, so decide before spending it (grh_removal_plan
§6). Partial progress still counts: every field closed
by R1–R4 shrinks the conditional surface to named
fields. This sheet does not recommend for or against;
it prices the alternatives so the decision is informed.

## 3. Recommended sequence

1. **Now, parallel paper (no CAS, no Jason ask):** R1.1
   (C13 c ≥ 2), R1.2 (finiteness thresholds), R1.3
   (2-part software), R3 scoping sheet. Each lands as
   cited statement or cited kill.
2. **Serial light CAS in heavy-slot gaps:** R2 Slot V
   t16 → t15 → t10 with coord-0 contingency
   pre-registered; remaining fields as S-unit debt.
   Calibration-only GS script run (adjudication §5b,
   ~32s at C13, forced shave=0 pre-registered) only if
   main wants dyadic coord/gram pinned for v = 2 rows —
   scored as defect-audit, never as a δ slot.
3. **Jason decision, solicited with this sheet:** R4
   menu (default R4a; ask is R4b diagnostic and/or R4d
   waiver, caps and log names named in the ask), R4f
   gated on R1.3, R6 timing vs R3 spend.
4. **Only on a landed surprise:** coord-0 s ≥ 1, c ≥ 2,
   or quotient =1 ⇒ fold STATUS/plan/README/OBLIGATIONS
   + queue v3 row same turn, claim sentence carrying
   route (rank-bound vs σ), B1/B2a provisional, and —
   for any GS number — conditional on unproved 2-tower
   finiteness, in the same sentence.

Acceptance for any δ_class claim from these routes:
RESULT line cited (never a filename), δ_class^hi against
B with δ_unit^hi = 0 φ RESULT cited, S-unit
identification landed for that field, hypotheses named
in the claim sentence, labels shrunk field-by-field
only.

## Friction footer

- Trouble: the brief itself carried the superseded
  framing ("death at odd t", even-t GS and narrow as
  live alternatives) one swarm after the adjudication
  killed Route A at every t and the narrow line with
  it; mirror/queue sheets keep presenting predetermined
  shave=0 outcomes as near-misses, c = 1 as half a
  shave, and expired certify caps as invitations to
  "one more try" with no stage evidence to price the
  try. "Route B" also names two unrelated routes (GS
  relation shave vs Coleman generator search), inviting
  merged queues.
- Rule: alternatives sheets open by restating the
  strongest current adjudication and explicitly retiring
  the framing they were briefed under when it is stale;
  every route states s/c needed from §1 arithmetic
  before staffing, c = 1 and sign-branch outcomes are
  pre-registered as kill/defect, certify asks go to
  Jason as a priced menu with caps, log names, and the
  t9-diagnostic-first rule named (waiver explicit if
  sought), and GS-vs-Coleman Route B is disambiguated
  at first use in every sheet.
- Expected effect: no slot is spent rediscovering
  shave = 0 at even t or hunting a narrow shave that
  cannot exist; C13 c ≥ 2 literature and Slot V coord-0
  contingency are the only staffed δ_class attacks,
  immunity gets scoped before it is staffed, and any
  certify machine-hour is Jason's informed purchase —
  stage evidence first — rather than queue pressure
  extending a cap by inches.
