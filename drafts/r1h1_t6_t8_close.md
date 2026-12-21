# R1.H1-first 2/10 — t6/t8 unconditional closure path (cond2 + Coleman)

Scope: this file only. No Lean/git/heavy CAS/commit by author.
Sources: `finish_coleman.md`, `finish_delta.md`,
`coleman_t8_promotion_exact.md`, `coleman_t8_labels_fill.md`
(2026-12-21). Landed RESULT/EXIT logs win over this sheet.
H2 OPEN; neither t6 nor t8 is closed. These are the two cleanest
Branch A curves: both unconditional, so closure here needs no
GRH/δ_class work — only Coleman true-Ann assembly + Lean wiring.
That is why they go first in a one-reduction-at-a-time order:
t8 is the promotion template, t6 is its first consumer.

## State (quotable whole, labels attached)

### t8 — template, furthest along
- Selmer: rank25 kerDim3, threshold t−3=5, cond1=1 genuine (v3),
  isoUsed=0 depUsed=0. **bnfcertify=1: unconditional, δ=0.**
- cond2: prod N=1280/1290, cond2=1, Q-verifier ok=1.
  Driver label GRH=unknown travels with the number; the
  certify-backed unconditional status is a separate fact, do not
  merge them into one unlabelled claim.
- Coleman Stage-1: export `coleman_t8_p3_logD0_export_v2.json`
  prec10/guard15, kernel_dim=13, gate=alpha0_hol_mod3=1
  (α₀-unit disjunct; c_e polygon not needed; j0 never used).
  One row gates both P₀ disks; a0=1 normalisation.
- Finite Lean layer: `h2_coleman_t8_finite.lean` EXIT:0
  (sha ba005bcd…), cond2 bridge rows in 69-thm bridge EXIT:0 +
  axioms EXIT:0.
- Owed: exact lift α=ω₀+c·ω₁₃, c=−L₀/L₁₃ (shadow c≡19980
  mod 3^10, designed-not-discharged, never quoted exact),
  theory labels L1/L3/S1a/S1b/S1c/B1/B2/C1/C2 disposition,
  fused single-row cert emit, serialized Lean check + axioms +
  mutations 1–6 binding. Promotions/true-Ann/Coleman-closed
  count = 0 until all of that lands.

### t6 — first consumer, one export behind
- Selmer: rank13 kerDim3 = threshold t−3=3, **zero slack**,
  cond1=1 genuine (v3), isoUsed=0 depUsed=1 (one budgeted
  reciprocity dependence — label travels). **bnfcertify=1:
  unconditional, δ=0** (slack 0 needed δ=0 exactly; certify
  delivered it).
- cond2: prod N=610, cond2=1 depth4 |Y|=4 constancy mod4,
  Q-verifier ok=1, unconditional.
- Coleman: **no Stage-1 export exists.** 3∣t so p=5 multi-disk
  route (not t8's p=3): one row must gate ALL unknown disks,
  gate-intersection dimension inside D0 kernel reported before
  naming a row; empty intersection → backup-prime decision,
  never per-disk rows. Ramified disk present; no backup prime
  identified. Exporter does not exist: validator
  (`coleman_t6_validator.py`) + spec (`coleman_t6_exporter_spec.md`)
  + schema `coleman_d0/v2` decision precede coding.
- Finite Lean: cond2 bridge rows landed (69-thm bridge);
  no Coleman finite layer yet.

## Closure path (serial, one heavy slot at a time)

1. **t8 promotion first** (template; no second promotion shape
   staffed before it lands or exits with a logged shape defect):
   re-pin/hash inputs at consumption (drift = STOP) →
   basis_factor/pivot audit → P₀ gate certification on the
   lifted row (re-verified after lift, not inherited) → exact
   lift with shadow discipline → theory labels with OBLIGATIONS
   rows → fused cert via `gen_t8_promotion.py`,
   generator-transcribed, minimal Mathlib imports → serialized
   Lean check (main only; GitHub Actions heavy-slot now
   available, runner 15 GiB — local balloon gate no longer
   blocks, but serialization rule unchanged) EXIT:0 + standard
   axioms + mutations 1–6 → docs same turn.
   Exit: "t8 true-Ann-on-the-slice, unconditional, labels …"
   quotable whole, or shape defect repricing t6 before staffing.
2. **t6 Stage-1 export** on the t8 template, p=5 variant:
   schema decision → exporter (parametrised, not t8-hardcoded)
   → one CAS slot (GHA gp/python mode; record GP version,
   apt GP ≠ Sage-env 2.17.4) cap 900s judgement, expiry =
   record + reprice, no silent extension → validator --strict
   + pins + sha256 same slot, gate= field with intersection
   dimension up front or it did not happen.
3. **t6 promotion** mirroring t8 steps, depUsed=1 and zero-slack
   labels in every claim; gate row re-verified after exact lift.
4. **Wiring:** t6/t8 slices into assembly `curve_A ≤19`
   dispatch as proved slices (not relabelled hypotheses);
   OBLIGATIONS rows discharged with log+sha pointers;
   STATUS/plan/README/agents.md same turn. Nothing
   committed/pushed/submitted without Jason approval for that
   action (GHA workflow setup approval was for that setup).

## Acceptance (per curve, all required)

Named gate row + `gate=` field + value; exact lift with shadow
discipline; cond1/cond2 membership with provenance labels whole;
theory labels dispositioned (no finite check discharges a
label); Lean EXIT:0 + standard axioms (propext/Classical.choice/
Quot.sound only) + binding mutations; docs updated same turn.
Anything less is reported by part name only — no "t6/t8 closed",
no % bump from a single half, Stage-1 ≠ true-Ann.

## Do-not list

- No j0 shorthand anywhere (refuted at m=1); α₀-unit or c_e
  Newton polygon only, t6 p=5 intersection dimension first.
- No label dropped/imported across curves: t6 depUsed=1,
  zero slack; t8 GRH=unknown driver label vs certify fact.
- No hand-edited JSON / hand-copied row tables; generator
  transcription only. No Lean by swarm; one heavy slot at a
  time even on GHA (concurrency group enforces; do not bypass).
- No silent cap extension on EXIT:4/124; longer runs are
  Jason decisions. No Magma routes (no licence).

## Friction footer

- Trouble: t6/t8 state is scattered across ≥6 sheets
  (finish_coleman, promotion_exact, labels_fill, t6 spec/exec,
  bridge queue) with overlapping sequencing; the live risk is
  staffing t6 export before t8 template lands, or quoting t8
  finite-layer EXIT:0 as closure. Rule: this sheet is the one
  live t6/t8 closure sheet, superseded in place; state counts
  updated same turn as any RESULT; older sheets get
  superseded-by pointers, not edits. Measure: zero t6 slots
  staffed pre-t8-exit; zero closure claims without the full
  acceptance bundle.
- Trouble: memory-gate language in source sheets ("MemAvailable
  ≥1024 MiB at launch") is stale since GHA heavy-slot landed
  2026-12-21 (balloon 6.15 GiB local; runner 14 GiB available).
  Rule: slot cards name the execution venue (local vs GHA) and
  its gate in the launch line; local-gate text on a GHA slot
  (or vice versa) marks the card stale. Measure: next three
  slot cards carry venue+gate; zero slots held on a gate that
  does not apply to their venue.
- Guessed: nothing measured by author; counts/shas/labels
  inherited from sources above at writing, stale on next
  landing (t8 promotion / φ GHA result first).
