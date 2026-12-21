# swarm95 — C13 dim-3 downstream reopen playbook

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/
downloads by author, no CAS run, nothing dispatched by
this file. This is the ordered playbook for the dim-3
branch of `drafts/swarm95_c13_final_acceptance.md` §4:
it executes only if that slot printed, fresh, exactly

```
RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=0 ker_true=3 ok=1
RESULT c13_269_relaxed STOP dimSel=3 exported_kerDim=2
EXIT:1
```

with explicit `ξ = γ·a` in the artefact. Until/unless
those lines are on record this file authorises nothing
and changes no label: ceiling `dim Sel_L ∈ {2,3}` given
GRH + B2a, `[269]`, `delta_paid=0`, `poitou_owed=1`,
`grh=1` stand. After dim-3 STOP: `dim Sel_L = 3` modulo
GRH + B2a, exported kerDim 2 wrong, `ξ` an explicit
extra Selmer element; all labels above survive, `[269]`
undischarged. H2 OPEN. Execution of every step below is
main/Jason's call, in the order given; a step does not
start until the prior step's acceptance lines are on
record, and no step may be quoted as standing while its
predecessor is open.

## 0. Entry gate — verify the dim-3 result itself

Before any downstream edit, main records in the reopen
log header, machine-checked, all of:

```
DECISION c13_dim3_reopen final_acceptance_artefact_sha256=<full sha256>
DECISION c13_dim3_reopen export_sha256=<full sha256> c0_artefact_sha256=<full sha256> gamma_artefact_sha256=<full sha256>
DECISION c13_dim3_reopen xi_support=<46-coord support> a_support=<45-coord support>
```

plus the two §4 RESULT lines + `EXIT:1` copied verbatim
from the final-acceptance terminal output, and `ξ`
explicit as an element (support of `a`, `γ`
coefficients as consumed — never support alone).
Sha re-verification of all four artefacts opens the
log. Any missing/placeholder/mismatched pin, stale line,
or `ξ` not explicit = STOP `reason=input_pin` +
`EXIT:1`, no downstream step starts, dim-3 result
neither confirmed nor reverted — it is unauditable
until pins are supplied. Forbidden at entry and
throughout: retrying final acceptance with a different
`γ`/column to hunt `star_extra=1`, reverting or
relabelling the STOP, "check failed / inconclusive"
(it decided), any `bnfcertify`/`bnfsunit` escalation
(`EXIT:124 @3600s` stands), Dedekind at 269,
power-basis reduction mod 269. Caps frozen: each step
below names its cap in its own brief before running;
this playbook sets and raises none; timeout at a named
cap = `reason=timeout` + `EXIT:124`, cost class, never
converted, no retry at a higher cap in-step.

## 1. Exported C13 row — kerDim 2 → 3 (first, blocks all)

Reopen: exported row kerDim 2, representatives
`α₀ = a₀a₂`, `α₁ = a₆a₁₀a₁₁`, `Sel_L = ker M` — all
stale. New kernel basis `⟨α₀, α₁, ξ⟩`, `ξ = γ·a`
explicit, from `M_true` 46×46 (acceptance §2: `γ`
column last, (★) row included, kernel basis recorded
explicitly, not by subtraction).

Order within step: (a) audit sweep — list every
artefact/draft/bridge row quoting C13 kerDim 2 or
`Sel_L = ker M`, each marked stale-pending-repair, none
silently edited yet; (b) re-export or metadata-repair
decision recorded by main (export byte content changes
if `ξ` enters the row — this is not the dim-2
metadata-only A2 path; any re-export carries
field-by-field diff against the pinned export, new
`export_sha256` recorded, old sha retained as
superseded, never overwritten in citations);
(c) `omittedModelBadPrimes == [269]` record corrected
to dim-3 STOP state — `[269]` not discharged, no
Option A discharge citation may stand.

Acceptance, all required before step 2 starts:

```
RESULT c13_dim3_row kerDim=3 reps=alpha0,alpha1,xi xi_explicit=1 stale_quotes_audited=<n> ok=1
RESULT c13_dim3_row export_sha256=<full sha256> diff_recorded=1 omitted_269=discharged_no ok=1
EXIT:0
```

Ceiling after: C13 row states dim 3 modulo GRH + B2a;
σ/cond2/Slot V/Poitou/assembly still stale (steps
2–5), none quotable as standing. Forbidden: "kerDim 2
stands", "`dim Sel_L = 3` unconditionally", dropping
GRH/B2a/`delta_paid=0`/`poitou_owed=1`/`grh=1`.

## 2. σ / cond2 for C13 — re-derive against dim-3 kernel

Reopen: every σ/cond2 statement instantiated against
the dim-2 kernel. Which survive with `ξ` adjoined is
undecided until re-derived; none quoted as standing
from §0 until this step's acceptance prints.

Order: (a) inventory — each C13 σ/cond2 artefact,
theorem, and verifier gate, with the kernel input it
consumed (kerDim, representatives, export sha);
(b) per statement, decide on record: survives verbatim
(proof independent of kernel dim — show the dependency
audit), survives with `ξ` row/column adjoined
(re-derive: σ evaluated on `ξ`, cond2 checked on the
full `⟨α₀, α₁, ξ⟩`), or falls (statement false or
vacuous at dim 3 — record the failing line, do not
patch silently); (c) mutations/negative controls
re-run against the dim-3 instantiation wherever the
dim-2 gate relied on them (a control that passed at
dim 2 is not evidence at dim 3); (d) bridge/header
rows updated only after (a)–(c), citing the step-1
export sha.

Acceptance:

```
RESULT c13_dim3_sigma_cond2 inventoried=<n> survive=<n> readjoined=<n> fall=<n> xi_checked=1 controls_rerun=1 ok=1
EXIT:0
```

with per-statement disposition list in the artefact.
Any statement left `undecided` blocks step 3 quoting
it; it does not block step 3's own inventory. Ceiling:
σ/cond2 standing only as re-derived at dim 3, modulo
GRH + B2a; a fallen statement is a named loss for
main's re-price (§6), never absorbed by relabelling.
Forbidden: quoting any pre-reopen σ/cond2 line as
current, cond2 vacuity claims carried from dim 2.

## 3. Slot V for C13 — reopen on changed input kernel

Reopen: Slot V on record (`rankV=32/kerVdim=13`) was
computed against the dim-2 kernel; its input changed
dimension, so both numbers are stale until recomputed
or proven kernel-dim-independent.

Order: (a) dependency audit — does Slot V consume
kerDim/representatives directly, or only ambient data?
Record the answer with the input list; independence
must be shown, not asserted. (b) If dependent:
recompute against `⟨α₀, α₁, ξ⟩` under a named frozen
cap, same row/column conventions as the on-record run,
explicit kernel basis recorded; compare `rankV`/
`kerVdim` old vs new field-by-field. (c) If the
recompute hits its cap: `EXIT:124`, Slot V stays
stale-open, steps 4–5 may inventory but not consume
Slot V numbers.

Acceptance (exactly one of):

```
RESULT c13_dim3_slotv rankV=<n> kerVdim=<n> kernel=dim3 explicit_basis=1 ok=1
RESULT c13_dim3_slotv independent_of_kerdim=1 audit_recorded=1 ok=1
EXIT:0
```

Ceiling: Slot V quotable only in its dim-3 (or
audited-independent) form; old `32/13` retained solely
as superseded citation. Forbidden: mixing old rankV
with new kerVdim or vice versa, threshold claims
("kerDim under threshold") re-asserted before this
step prints.

## 4. Poitou instantiation for C13 — dim-3 Selmer group

Reopen: owed BDDF row (`poitou_owed=1`, unchanged)
now meets a dim-3 Selmer group; no instantiation
built on kerDim 2 may be presented as current.

Order: (a) inventory Poitou drafts/rows citing C13,
mark each with the kernel it assumed; (b) re-instantiate
against `⟨α₀, α₁, ξ⟩` — the extra generator `ξ` gets
its own row entries, explicitly, not by dimension
counting; (c) check the instantiation's internal
consistency controls at dim 3 (rank/kernel arithmetic
recomputed from the explicit basis, negative controls
failing correctly); (d) labels carried verbatim: GRH,
B2a, `delta_paid=0`, `grh=1`; `poitou_owed` flips only
if the re-instantiation itself discharges the row
under its own acceptance — this playbook does not
pre-discharge it.

Acceptance:

```
RESULT c13_dim3_poitou dimSel=3 xi_row_explicit=1 controls_ok=1 poitou_owed=<0|1> ok=1
EXIT:0
```

Ceiling: Poitou row current only as dim-3
instantiation modulo GRH + B2a; no unconditional
presentation on surviving labels. Forbidden: Poitou
row quoted from kerDim-2 draft, `poitou_owed=0`
without the discharge lines of its own slot.

## 5. H2 assembly consumers — unblock last, re-price first

Blocked from §0 until steps 1–4 acceptance lines all
print: halving counts, kernel-dimension thresholds,
LTS packaging fields citing C13, and any assembly step
consuming C13 dim-2. No partial unblock: a consumer
needing only step 1 still waits for main's re-price
naming it explicitly.

Order: (a) consumer inventory — every assembly/
halving/threshold/LTS field citing C13 kerDim 2,
`Sel_L = ker M`, old Slot V numbers, or Option A
`[269]` discharge; (b) main re-prices (headline %
unconditional / % LTS judgement, leaf order) with
dim-3 C13, fallen σ/cond2 statements (§2), and new
Slot V numbers (§3) as inputs — recorded before any
consumer is edited; (c) consumers repaired in
dependency order (thresholds → halving counts →
assembly wiring → LTS fields), each citing the
step-1 export sha and the acceptance line it consumes;
(d) md files (STATUS/plan/README/OBLIGATIONS/agents.md
per repo convention) updated in the same change set,
stale dim-2 claims removed, not annotated-and-kept.

Acceptance:

```
RESULT c13_dim3_assembly consumers_audited=<n> repaired=<n> repriced=1 md_updated=1 ok=1
EXIT:0
```

Ceiling after: H2 assembly current with dim-3 C13
modulo GRH + B2a + surviving labels; `[269]` still
undischarged unless a separate slot discharges it —
dim-3 reopen never discharges `[269]` by itself.
Forbidden: assembly progress claimed beyond the
repaired consumers, LTS fields citing superseded
shas/numbers, headline % carried from pre-dim-3
without the §5(b) re-price on record.

## 6. Stop conditions and ceilings — stated once

Any step: missing acceptance line, duplicated terminal
line, traceback, control passing when it must fail (or
vice versa), stale line carried from a prior run, or
label dropped in a claim line = that step STOPs with
exactly one

```
RESULT c13_dim3_<row|sigma_cond2|slotv|poitou|assembly> STOP reason=<input_pin|audit_incomplete|control_fail|timeout>
EXIT:1
```

(timeout: same STOP + `EXIT:124`); later steps do not
start, earlier steps' acceptance stands only for what
it printed, and the reopen returns to main/Jason —
never escalated, retried at a higher cap, or
reinterpreted in-step. A fallen σ/cond2 statement or
worsened Slot V number is a result to re-price, not a
STOP, provided it is recorded with its failing line.

Ceilings: before §0 verifies, pre-slot ceiling
(`dim Sel_L ∈ {2,3}`, all labels) — this file alone
decides nothing. After §0, before step 1: dim-3 result
on record, every downstream C13 artefact stale. After
each step, only that step's ceiling (§§1–5) is added;
nothing in any step removes GRH/B2a dependence, pays
delta, discharges `[269]`, or discharges the Poitou
row except §4's own acceptance. Full reopen complete
only when §§1–5 acceptance sets have all printed
fresh in order.

FOLD: dim-3 reopen runs only on the fresh §4 STOP
lines + explicit `ξ`, pins verified by sha (§0), then
strictly in order — exported row kerDim 2→3 with
stale-quote audit, re-export diff, `[269]` corrected
to undischarged (§1); σ/cond2 inventoried and each
statement survive/re-adjoin/fall with `ξ` checked and
controls re-run (§2); Slot V audited for kernel-dim
dependence and recomputed or proven independent,
old `rankV=32/kerVdim=13` superseded (§3); Poitou
re-instantiated at dim 3 with explicit `ξ` row,
`poitou_owed` flipping only on its own discharge
(§4); assembly consumers inventoried, main re-prices
before any edit, thresholds→halving→wiring→LTS
repaired, md updated (§5) — each step gated on the
prior step's RESULT/EXIT acceptance, caps frozen and
named per brief, GRH/B2a/`delta_paid=0`/`grh=1`
surviving throughout, `[269]` never discharged by
reopen itself.

Friction footer:
- Trouble: dim-3 is the branch nobody pre-wrote
  consumers for, so the failure mode is partial repair
  — row updated to kerDim 3 while σ/cond2, Slot V
  `32/13`, Poitou, or an LTS field still silently
  quotes dim-2 inputs, and the mixture reads as a
  coherent dim-3 state that no single artefact
  supports.
- Smallest fixing rule: strict step order with
  printed acceptance gating the next step, stale-quote
  inventory before any edit at each step, every repair
  citing the step-1 export sha, and assembly unblocked
  only after a recorded re-price — no consumer edited
  on the strength of an earlier step alone.
- Measure: reopen log shows §0 pins + verbatim dim-3
  lines, then §§1–5 acceptance sets fresh and in
  order with matching `EXIT:0` (or one named STOP +
  `EXIT:1/124` and nothing downstream started),
  per-statement σ/cond2 dispositions, old-vs-new Slot
  V numbers, explicit `ξ` row in Poitou, and md files
  free of dim-2 C13 claims; any dim-3 claim quoting a
  step whose acceptance has not printed means the
  playbook was not followed and the claim is void.
