# swarm110 — saturation pricing at the gap-1 slices t17 / t18 / C19 (+ t12)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run by author;
read `swarm103_orbit_cond2_integration.md`, `swarm108_t17/t18_c19`
feasibility notes, `mw_generators_rank_gt1.md` §4. No Magma anywhere
below (no licence). H2 OPEN; `delta_paid=0`, `closes=0`. All prices
are judgement in swarm slots, caps frozen, not time guarantees.

## 0. Headline

**A closing generator buys span-full in the computed kernel and
(conditionally) cond2 vacuity. It does not by itself buy saturation.**
Saturation splits into three claims that must not be conflated, with
very different prices:

| claim | what it is | bought by closing gen? | price beyond it |
|---|---|---|---|
| A. finite index / rank `r = s` | `Γ_enlarged` spans `J(Q)⊗Q` | only modulo Selmer identification | GRH/`delta_class` + iso discharge (existing lanes, dominant) |
| B. 2-saturation | index `[J(Q)/tors : Γ]` odd; no `D∉Γ` with `2D∈Γ` | yes, *given* A-grade identification | same identification; no new computation |
| C. 3-saturation / log primitivity | index prime to 3; Coleman rows primitive mod 3, `ortho_mod` at full prec | **no — span test is blind to odd divisibility** | separate route (§4 R3/R5); the only genuinely new obligation |

And the scheduling consequence: **cond2 vacuity needs none of A–C.**
Do not block the enlarged-Γ cond2 row on saturation. Saturation is
owed only where Coleman fusion / true-annihilator primitivity
consumes `Γ_enlarged` logs (`mw_generators` §4, swarm105 §3 item 3:
"3-saturation is not claimed, matters for Coleman log primitivity,
not cond2").

## 1. Slice state (gap 1 each; labels whole)

| slice | span | missing test | iso / kerUpper | other debt |
|---|---|---|---|---|
| t17 | 4/5 | closing coords `x4=1` | `isoUsed=2`, upper 7 | GRH (`certify=0`), omitted `[]`; basis incl. crack21 deg-16 (=g) hit, coords `[1,1,0,0,1]` reverified |
| t18 | 10/11 | `c11=1` | `isoUsed=0`, upper 11 | GRH, omitted `[]`; crack21 `(u,v)` record missing (u+coords only), deg-15 coords transcription mismatch unadjudicated |
| C19 | 5/6 | `c5+c6=1` | `isoUsed=1`, upper 7 | GRH; cond2 already landed via `q_computed` row — enlarged route only retires S1b dependence, must not displace it |
| t12 | 6/7 (per brief; **not reverified in this slot**) | not screened here | not quoted here — verify from export before any claim | cond2 already landed GRH-conditional; BDDF/Poitou numeric gate closes, formalisation owed |

Every span number is relative to the GRH-conditional computed
(fake) Selmer kernel. At t17/C19 span-full inside the computed
kernel could still be span-deficient against the true kernel
(upper 7 vs computed 5/6) until the iso row is discharged.

## 2. Why B is (conditionally) free, and C is not

Given (i) basis coords span `F2^s`, (ii) computed kernel = true
`Sel^(2)`, (iii) `δ`-formula/σ-identification (S1a): `δ(Γ)` spans
`Sel^(2) ⊇ δ(J(Q))`, and `δ` injective on `J(Q)/2J(Q)`, so
`Γ + 2J(Q) = J(Q)`. F2-independent `δ`-images give `r ≥ s`; Selmer
gives `r ≤ s`; hence `r = s`, `Sha[2]=0`, index finite, and
`J(Q)/Γ = 2·(J(Q)/Γ)` forces the index odd. That is A+B in one
argument — but it is a **theory-field argument**, not a finite
`decide`: the Lean finite layer certifies coords/span/`π2=im σ`
only; the implication span-full + Selmer-id ⇒ rank/index-odd must
be stated and carried as a labelled obligation (S1a/S1c family),
never folded into the finite row's headline.

Blindness to C: if the closing generator is `3D'` for some
`D'∈J(Q)`, or any basis element is odd-divisible, every F2 coord
is unchanged. Span-full is exactly compatible with index divisible
by 3, 5, …. Coleman consequence (`mw_generators` §4): a row
primitive mod 3 against `Γ`-logs may annihilate `log J(Q)` only
after dividing by `3^{v3(index)}`; `ortho_mod` at prec needs
`v3(index)=0`, or prec reduced, or rows scaled (killing the lead
gate if the lead coefficient dies mod 3). Annihilator *span* over
`Q3` needs only A; exported congruences need C.

Also owed under any route, cheap but mandatory:

- **Torsion convention.** State saturation in `J(Q)/tors` or include
  torsion in `Γ`; do not silently assume `tors=0`. Price: reduction
  mod two good primes via PARI/Sage, 1 light CAS slot total across
  slices, or cite an existing export if one pins it (none cited in
  the notes read here).
- **Basis-only `Γ` definition** (swarm103 §3.3 pattern): name the
  `s` basis generators; non-basis orbit divisors with `φ(d)>g`
  (e.g. t17 D31, `φ=30>16`) stay relation checks, else Mumford
  reduction debt is imported for zero gain. If the *closing*
  generator itself has `deg u > g`, its class is fine for span/δ
  but Coleman logs owe a reduction step — price that into the hit
  record, don't discover it at log time.
- **Hit record discipline**: `(u, v, coords)` with exact
  `u | v²−f`, `w·coords=1` for the slice's missing functional,
  independent recomputation, mutations. t18's missing `v` and
  deg-15 mismatch are the standing counterexample.

## 3. What saturation proof needs beyond the closing generator (checklist)

1. Hit record + independent verifier artefact (per §2; swarm103 §4
   pattern — producer asserts are not a verifier). *1 light coding
   slot per slice, minutes-scale runs.*
2. Iso discharge at t17/C19 (t17 Route A priced in swarm108 at
   ≤63 tests, 1 CAS slot, serialises with halving lane; C19
   analogous, unpriced — do not assume same cost). t18/t12: confirm
   `isoUsed=0` from the pinned export in the verifier artefact.
3. Selmer identification: GRH removal is the existing
   `delta_class` lane (BDDF/Poitou formalisation for t12; t17/t18/
   C19 still open there). **This is the dominant cost of A+B and it
   is not priced here** — saturation adds nothing to it, and until
   it lands A+B are GRH-labelled, full stop. No bare "saturated".
4. Theory-field statement: span-full + Selmer-id ⇒ `r=s`,
   `Sha[2]=0`, index odd, with S1a (σ=localisation, pairing
   provenance) and S1c (`Γ := Γ_enlarged`, basis named, saturation
   status verbatim) riding it. *1 light drafting slot, shared
   across slices; Lean wiring is the existing bridge lane.*
5. For C only: one of R3/R5 below. Nothing in 1–4 touches it.

## 4. Priced routes for C (3-saturation), no Magma

- **R5 — accept UNKNOWN, export conditional (cheapest, recommended
  default).** `index_3_part: UNKNOWN` in provenance; Coleman rows
  exported with lead gate explicitly conditional on 3-saturation in
  the C1 header; never primitivise per-generator logs without
  recording scaling. Price: **0 CAS, 0 slots** beyond schema text
  already specified in `mw_generators` §6. Cost is honesty, not
  computation: fusion claims stay conditional until R3 lands.
  Correct default while cond2 (which needs no saturation) is the
  critical path.
- **R3 — local log-lattice primitivity at p=3 (only credible
  positive route).** If the `Γ`-log lattice is saturated in the
  integral log lattice of `J(Q3)` at 3 (elementary divisors prime
  to 3, against a normalised integral basis of the dual of
  `H^0(X,Ω¹)` / formal-group lattice), then global 3-saturation
  follows — local saturation is stronger than global. Reuses the
  Coleman log machinery and the α₀-unit/`c_e` Newton gate
  discipline (never j0). Price: *1 design slot* (integral-lattice
  normalisation is the whole content; a primitivity check against
  an unnormalised basis proves nothing) *+ 1 CAS slot per slice*
  once basis logs exist. Kill/inconclusive criterion, stated in
  advance: local index divisible by 3 is **inconclusive, not a
  disproof** — fall back to R5, do not escalate precision hoping
  it resolves. Risk: basis logs for `s=11` at t18 are themselves
  owed Coleman work; R3 cannot precede them.
- **R1 — descent-image (this is §2; listed to prevent double
  staffing).** Gives B only. Any proposal claiming 3-saturation
  "by the same span argument" is wrong on its face; reject at
  brief stage.
- **R2 — height-regulator index bound. Dead as proof, do not
  staff.** Canonical heights + regulator lower bounds at genus
  16–18, `r=5..11`, no Magma height machinery: the analytic-index
  notes (swarm104, t9) already show <1-bit index resolution is out
  of reach at far smaller genus. At most a *paper kill-note* if
  someone proposes it; height-det ≠ 0 as an independence
  certificate is also dominated by the δ-coords already in hand.
- **R4 — full MW saturation algorithm (index prime bound +
  ℓ-descent per prime) / Sel^(3) homogeneous spaces. Infeasible
  here.** Implementing Stoll/Siksek saturation or 3-coverings at
  genus 16–18 without Magma is a research project, not a slot;
  full saturation (all ℓ) is also more than any consumer needs —
  only ℓ=3 (Coleman prime) and ℓ=2 (free via R1) are ever read.
  Price: *1 paper slot to record the kill* if it keeps being
  proposed; otherwise 0.

## 5. Recommended sequence

1. Closing-generator hunts + iso discharge proceed as already
   queued (swarm108 §3/§4); saturation adds no gate to them.
2. On a closing hit: verifier artefact + basis-only S1c text with
   saturation status stated as "2-saturation via span-full +
   Selmer identification (GRH-labelled; iso status per slice);
   3-saturation UNKNOWN (R5)" — that sentence, whole, every time.
3. Coleman fusion at a slice is the trigger to price R3 for that
   slice only, after its basis logs exist. Until then R5.
4. `delta_class` landing at a slice upgrades A+B to unconditional
   automatically; no saturation-specific work is stranded by
   waiting.

Nothing here closes a slice or H2; no generator was found, no
saturation computed, in this slot.

RESULT swarm110_saturation_pricing slices=t17:4/5,t18:10/11,C19:5/6,t12:6/7(unreverified) closing_gen_buys=span_full+cond2_vacuity_conditional saturation_A_rank=selmer_id_gated saturation_B_2sat=free_given_id saturation_C_3sat=not_bought routes=R5_unknown_default,R3_local_log_lattice,R2_dead,R4_infeasible magma=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: "saturation" is used in the drafts for at least three
  different claims (span-full, 2-saturation, Coleman primitivity)
  and for unit/relation saturation in the `delta_class` lane;
  pricing required separating them before any number meant
  anything. t12's 6/7 could not be reverified from the notes read
  in a light slot and is flagged as such rather than quoted.
- Guessed: all slot prices (judgement from swarm103/108 precedents,
  no runs); R3's feasibility hinges on the integral-lattice
  normalisation design, which does not exist yet — it is priced as
  a design slot precisely because the check is meaningless without
  it.
- Rule that would help: every brief/draft using "saturation" tags
  which claim (A rank / B 2-sat / C p-sat at named p / unit /
  relation) at first use, and span fractions in briefs cite the
  producing script + coords + iso/cert labels — the swarm108
  friction, still recurring at t12 here.
