# swarm112 — Coleman true-annihilator assembly: state / next cheapest step

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS run by author;
this file is the only write. Sources read: `STATUS.md` (12:15
headline), `drafts/swarm108_coleman_t8_promotion_audit.md`,
`drafts/swarm109_coleman_mpin.py` (header RESULT),
`drafts/swarm110_coleman_labels_draft.md`,
`drafts/swarm110_coleman_rknown.md`,
`drafts/swarm93_coleman_next.md`,
`drafts/swarm112_saturation_next.md`,
`drafts/swarm112_c13_R3_design.md`, and the `MAIN_LABELS` /
`MAIN_DECISIONS` block of `drafts/gen_t8_promotion.py:150-164`
(re-read this slot: all 11 entries still `None`).
Prices = judgement in slots (1 slot ≈ one light subagent run,
or one main serialized action where stated); caps frozen;
not time guarantees. H2 OPEN.

## 0. Headline

**The Coleman assembly is not compute-blocked; it is
main-text-blocked at exactly one point, and that point is
already drafted.** Cheapest next step overall: main adopts
(or edits, or dated-STOPs) the 11 paste-ready label texts in
`swarm110_coleman_labels_draft.md` §1 into
`gen_t8_promotion.py:150-164`, folds in the `rKnown=1`
disposition from `swarm110_coleman_rknown.md` §3 in the same
edit, adds the OBLIGATIONS rows, and runs the light check.
Price: 1 main slot (minutes of editing) + 1 light check.
Acceptance is a number flipping, not a sheet:
`coleman_t8_promotion.py` RESULT
`lean_fused_ready=1 labels_missing=0`.
Everything else Coleman-shaped is either behind that flip
(fused emission, serialized Lean, axioms, mutations) or
parallel-but-not-critical (Tier C artefact landing).
No further Coleman design/label/count sheet should be
staffed before the flip or a dated STOP: swarm108 said so,
swarm110 collapsed the menu to one pick per slot to remove
the last excuse, and a third sheet would re-derive the same
blocker (swarm93→108→110 pattern).

## 1. Assembly state (ceilings whole)

- **Promotions / true-annihilator / Coleman-closed = 0.**
  `true_ann=0`, `delta_paid=0`, t8 not closed, H2 open,
  nothing uploadable to Left to Solve from Coleman.
- **t8 is the pilot and the closest row** (unconditional
  ambient, bnfcertify=1, isoUsed=0 — lends nothing to GRH
  neighbours): Stage-1 D0 row banked, α₀-unit gate PASS on
  known-pair disks `known_y0_W±1`, slice y≡0 mod 12,
  prec10/guard15 stable, kernel_dim=13 ≠ Selmer kerDim=3,
  cond2 prod N=1280/1290 finite layer only, shadow
  c=19980 mod 3^10 only, vKnownDim=6/jetRank=1 data modulo
  shadow=exact identification. Slice-true-Ann holds modulo
  labelled theory fields only. `lean_fused_ready=0`,
  **`labels_missing=11` blocks fused promotion first**
  (STATUS 12:15; re-verified at source this slot — the 11
  `None`s are still in the generator).
- **Gate 2 is nearly cleared, which is what makes gate 1
  binding:** swarm109 landed the m-pin (m=374, consumed
  classes only, ord_D0 mod 3, mutations m±1 fail as
  required, #C₈(F₃)=6 trap fails, swarm99 validator+harness
  embedded durably, RESULT … EXIT:0). Remaining gate-2
  remainders: (i) `rKnown=1` citation/disposition —
  swarm110 verdict: no standalone Lean proof of D0≠0 /
  rank≥1 exists or is needed *provided* main adopts the
  folded disposition (content already carried by the
  LogKernel identification + C1 promotion labels; bare
  "D0≠0" is insufficient, non-torsion / ℓ≠0 is the form
  consumed); if main rejects folding, rKnown stays
  main-owed and must not be emitted by assertion, with the
  exact separate-field statement priced in swarm110 §5
  (1 extra artefact + its check). (ii) coeffVal dummy-0
  labelling rides the discharge header. Neither remainder
  is one of the 11 labels; both are main-adoption items,
  foldable into the same edit as gate 1 at zero extra slots.
- **Other curves:** Stage-1 exports 10/16 artefact-counted /
  4/16 in-tree (in-tree JSONs still exactly C7/C13/C19/t8 —
  re-listed this slot, unchanged since swarm93); Tier C
  five (t5/t6 poly, t11/t14 prec12, t12) plus t10 Tier-A
  JSON still unlanded, validator v2 in-tree and sufficient
  (`--strict`, prints `stage1=1 true_ann=0` — a validator
  PASS is never a true-Ann quote). Cond2 halves present for
  t5/t6 (certify-backed) and t11/t12/t14 (GRH-conditional,
  Stage-1 not true-annihilator). Replication of the t8
  fused shape to these rows waits on the t8 template: a
  shape defect found after replication multiplies, so
  promoting t6/t10/etc. ahead of t8 is explicitly not next
  (swarm108).
- **Interface:** `drafts/ColemanTrueAnnihilator.lean` still
  UNCHECKED; its check is part of the gate-4 serialized
  slot, and any interface byte change re-owes it.

## 2. Priced next steps, in order (each gates the next)

### Step A — main label adoption (1 main slot + 1 light check) ★ cheapest, binding

Paste swarm110 §1 over `gen_t8_promotion.py:150-164`,
editing any of the 11 DECISION lines main disagrees with
(edit-both-or-neither pairs are flagged in the texts:
S1a↔b1_b2_disposition, S1c↔fused statement,
shape↔lead_spec_source); fold swarm110-rknown §3 into the
discharge header + OBLIGATIONS row in the same edit; one
OBLIGATIONS row per labelled field, cited by name in the
fused field doc comment. Then the light check.
**Acceptance:** RESULT flips to
`lean_fused_ready=1 labels_missing=0`, pins unchanged.
**Ceiling:** adoption moves exactly that one number and no
ceiling — `true_ann` stays 0 until Steps B–E pass.
**Kill / STOP criterion:** any label main judges unstatable
gets a dated STOP naming that label (swarm108 gate 1), not
a paraphrase and not another options sheet; if main neither
adopts/edits nor STOPs within the next Coleman slot, the
correct next artefact is that STOP list, and Coleman swarm
slots stop being staffed until it exists. A RESULT that
does not flip after adoption = adoption incomplete (a
`None` survived or a pin moved): fix in-slot, do not
proceed to emission on a partial flip.

### Step B — fused emission (1 light coding slot, only after A flips)

Implement `emit_fused()` per swarm108 gate 3:
refuse-to-emit asserts before any write, `--check`
byte-identical, single length-14 fused row, two
TrueAnnihilatorPackage terms (one per gate disk, lead
signs c1=+1/−1 — one package for both disks is a
misquote), 15 Prop parameters each a concrete named
definition, minimal Mathlib imports, no
sorry/admit/axiom/native_decide/#-commands.
**Kill criteria:** any `:= True` / trivial / empty-slice
Prop, bare mod-3^10 congruence field, c_e/j0 claim, second
normalisation, or hand-copied table in the emission =
shape defect, stop and reprice; emission that succeeds
only by weakening a Step-A label voids Step A.

### Step C — serialized Lean check, Check B (1 main serialized slot; GHA heavy-slot per-target is the standing alternative)

Main only locally (swarm quiesced, mem gate logged at
launch minute) or the approved per-target GHA slot;
log header file/sha256/Lean 4.34.1/UTC/free; interface
file check included. **Acceptance:** EXIT:0 + RESULT in
the artefact. **Kill criteria:** missing EXIT/RESULT =
unchecked (phi-t10 precedent), never "probably fine";
EXIT≠0 = fix-or-STOP at this shape, no silent retry of an
identical shape, no prec/guard raise as a workaround
(caps frozen; a raise is a Jason/main decision).

### Step D — axiom gate + binding mutations (1 light slot, scratch only)

`#print axioms` on both package terms + both consumption
corollaries, EXIT:0; then the swarm108 gate-6 mutation set
(six finite: 19980→19981/→49707/→11880,
d0LogRow8[13] 44465→44466, alpha[0] 1→3, length-7
truncation dot; plus gateE 1→2, vKnownDim:=13,
deltaR:=0, disk lead-sign swap), original sha unchanged,
per-mutation results quoted. **Kill criteria:** sorryAx,
ofReduceBool, unexpected Classical.choice/Quot.sound, or a
labelled field appearing in an axiom list (hypothesis in
wrong shape) = STOP; any mutation with MUT_EXIT:0 = logged
shape defect, reprice, never silently drop the mutation.

### Step E — ceiling move + docs fold (same turn as D passes)

Only after A–D: "t8 slice promotion banked, modulo
labelled theory fields [named]" — still not "t8 closed"
(C3/assembly corollary, curve_A wiring, S1a/S1c bridge
identification, assembly fields remain separate consumers).
`delta_paid` moves only for delta actually discharged by a
banked proof, quoted with its label. STATUS/plan/README/
OBLIGATIONS/agents.md superseded in place same turn.
Nothing committed/pushed/submitted beyond Jason's standing
H2 approval scope; R3/cap raises need Jason.

### Parallel, not critical — Tier C landing (1 light slot per bundle, artefact access permitting)

Land t12+t5 first (shas in hand: `6c05ad93…0067d`,
`1f2e9941…58147`; +t10 Tier-A JSON `013e34e5…b5e0` if
access allows), then t11+t14 (sha from artefact first,
K=12 consumer check), t6 last (v1 scalar-c0 → v2 dict-c0
adapter owed first, code-only, can start without artefact
access; never run validator v2 blind on t6). Per row:
copy → sha256 verify → `validator --strict` RESULT →
binding mutation rejected → land JSON + RESULT/sha.
**Kill criteria:** sha mismatch = artefact ≠ banked run,
stop, never validate a substitute JSON under the banked
run id; validator FAIL demotes that row's tier only
(exporter run stays banked, Stage-1 count stays 10);
missing RESULT = failure. This lane is independent of
Step A and may run beside it, but it moves no ceiling and
must not be quoted as promotion progress: promotions stay
0 until the t8 template lands, however many Tier C rows
validate. If artefact access is the blocker, name the
owner — this backlog has sat at 5 across swarm90→93→112
for want of a landing-slot owner, and another recount
sheet is a kill-criterion failure of staffing, not work.

## 3. C13 R3 K-design kill — staffing consequence

`swarm112_c13_R3_design.md` fired K-design: the priced
3-saturation pilot tested primitivity in the wrong lattice
(`L`, normalised integral dual basis) instead of
`Λ = log J(Q₃)`, and on existing data `log D0 ∈ 3L`
already forces the guaranteed-inconclusive verdict
`inconclusive_local_index_div3` regardless of any D5 log.
**Consequence for staffing: the C13 saturation pilot is
not staffed.** Step 2 of `swarm112_saturation_next.md`
(1 CAS slot, log D5, prec ≤ 12) does not run, no agent is
assigned to it, and the freed CAS slot is not re-spent on
a re-priced R3, a t15/t18 fan-out, or a "morale" D5 log —
re-pricing R3 in any form (the corrected Λ-test needs
J(F₃) arithmetic at genus 12, lifts, Néron pin: a scoping
problem, not a CAS slot) needs a fresh Jason/main decision
with the design sheet in hand. Fallback is R5 at C13
(`sat3_C13=UNKNOWN`), tors UNPINNED at all five slices,
statements in J(Q)/tors.
Two non-consequences, to prevent cross-lane leakage:
(i) the K-design kill does **not** block Step A above —
t8's S1c saturation content is a labelled theory field in
the fused package, not a computed saturation claim, and
its adoption neither needs nor gets support from C13;
(ii) conversely, Step A succeeding would not resurrect
the pilot or discharge any slice's 3-saturation: Coleman
fusion primitivity at C13/t15/t18/t17/C19 stays
conditional (R5) until a separately-decided Λ-test or
equivalent lands. Do not let a t8 promotion headline be
quoted as saturation progress on the enlarged slices.

## 4. Explicitly not next

- Another Coleman label/design/count sheet before the
  Step-A flip or dated STOP (see §0).
- New Coleman exports while Tier-C backlog > 0 unless
  bundle-shaped in-slot (swarm90 rule); C19 conforming
  re-export (50855187022 EXIT:1, precision 11<12) is owed
  but off this critical path; t9 Coleman (cond1=0,
  rescue-blocked) not staffed here.
- Raising prec/guard, re-running validator v2 / Stage-1
  exports already PASS (true_ann=0 by construction),
  applying the build step-1 factual-labels diff before
  gate 1 lands (buys header text, re-owes Check A at a new
  sha, buys no promotion).
- The C13 saturation pilot, in any re-labelled form (§3).
- Promoting any non-t8 row ahead of the t8 template.

## 5. Ceilings summary (hard stops, no silent extension)

Critical path envelope: Step A (1 main + 1 light check) →
B (1 light) → C (1 serialized main / 1 GHA heavy slot) →
D (1 light) → E (docs, same turn) = **≤3 light + 1 main
adoption + 1 serialized check**, caps frozen, prec/guard
unchanged, no Magma. Parallel Tier-C landing ≤1 light
slot per bundle, ceiling-neutral. Any of {prec/guard
raise, second emission shape after a Step-B kill without
reprice, Lean retry of an identical failed shape,
non-t8 promotion ahead of template, R3 re-price} is a new
Jason/main decision, named as such. Success ceiling
honestly stated: even A–E all passing banks one slice
promotion modulo named labelled fields; it closes no
curve, no leaf, no Branch, and `delta_paid` moves only as
§2E states. `closes=0` either way until assembly consumes
it.

RESULT swarm112_coleman_next state=true_ann=0,delta_paid=0,promotions=0,lean_fused_ready=0,labels_missing=11(verified_at_gen_t8_promotion.py:150-164),stage1=10artefact/4intree,tierC_unlanded=5+t10json gate2=m_pin_landed_m374_swarm109,rKnown_folded_disposition_proposal_swarm110,harness_embedded next=A_main_adopt_11_labels+rKnown_fold(1main+1lightcheck,accept=lean_fused_ready=1_labels_missing=0_or_dated_STOP)>B_emit_fused(1light)>C_serialized_Lean_CheckB(1main_or_GHA)>D_axioms+mutations(1light)>E_docs_same_turn parallel=tierC_land_t12+t5(+t10)>t11+t14>t6_adapter ceiling_neutral kill=unstatable_label_dated_STOP,no_flip_no_emission,vacuous_Prop,missing_EXIT_unchecked,sorryAx_or_mutation_pass_STOP,sha_mismatch_stop_no_substitute c13_R3=K-design_kill,saturation_pilot_NOT_staffed,step2_do_not_run,no_fanout,reprice_needs_fresh_decision,R5_fallback,sat3_C13=UNKNOWN,does_not_block_t8_labels ceilings=3light+1main+1serialized,caps_frozen,no_prec_raise magma=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the binding Coleman blocker has been re-derived
  by swarm93, swarm108, and swarm110 in three successive
  sheets while the 11 `None`s sat unchanged in the
  generator; each sheet was correct and none moved the
  number, because the blocker is a main-owned text adoption
  that swarm slots cannot perform. Rule applied here: the
  next Coleman artefact is the adoption flip or a dated
  STOP, and this sheet pre-registers that staffing Coleman
  design slots before either exists is waste; measure =
  `labels_missing` in the next RESULT that quotes it, not
  sheet count.
- Trouble: two different "saturation" objects (t8 S1c
  labelled field vs C13 computed 3-saturation) share a word
  across lanes, so the C13 K-design kill could be misread
  as blocking t8 labels, or a t8 promotion misread as
  saturation progress. Rule applied: §3 states both
  non-consequences explicitly; any future headline quoting
  one lane must carry the other's ceiling in the same
  sentence.
- Guessed: slot prices (judgement, caps frozen, not time
  guarantees); that artefact access for Tier C landing is
  obtainable by a named owner (if not, that lane's price is
  "blocked on access", not 1 slot). Measured: read/grep
  only — STATUS headline, swarm93/108/109/110/112 sheets,
  generator label block, in-tree export JSON listing. Not
  verified: anything requiring a run (no script, Lean, GHA,
  or CAS executed this slot); `labels_missing=11` verified
  at source text, not by executing the promotion check.
