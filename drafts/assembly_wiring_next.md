# Lean assembly wiring — next steps (field-by-field discharge order)

H2 swarm50 10/10, 2026-12-20. Author: **no Lean, no git, no CAS,
no commit/push/submit**; this file is the only file created.
Generator/cond2-bridge work is out of scope here (owned by
`drafts/next_slots_after_bridge54.md` slots 1–3) and is referenced
only as a predecessor gate. Main agent runs every check below,
serialized, one Lean at a time, swarm/heavy CAS quiesced
(~7.8 GiB RAM), minimal Mathlib imports only. Nothing committed,
pushed, or submitted without Jason approval.

Supersedes the *state* in `drafts/assembly_next.md`,
`drafts/assembly_wiring_ready.md`, `drafts/assembly_wiring_patch.md`
(all pre-landing) and the queue in
`drafts/lean_assembly_next_after_cond1.md` §1 Q1–Q4 (finite-layer
rows since landed). Patch text in those sheets is **not** live.

## 0. State re-verified this draft (grep/read, not memory)

- Bridge wiring **landed**: `h2_spectral_bridge_full.lean`
  `BridgeInputs` :3037, `pronic19` :3026, `no_rawSol` :3309,
  `conclusion_of_no_rawSol` :3368; check EXIT:0, 84s
  (`drafts/check_20261219_bridge_wiring.log`). Dispatch already
  discharges t=20/21 (height + `h2_t20_t21_finite.lean`) and t=22
  (finite y≤4096 + log split) in-file. Do not re-apply any
  pre-landing patch; never restate `curve_A` back to ≤21.
- `h2_coleman_gate_bridge.lean` (GateCert3) at root, EXIT:0, 6s
  (`drafts/check_20261219_gatecert3_root.log`); `shape`/`vanishes`
  are still labelled theory fields inside `GateCert3` :25, not
  discharged, and nothing in `BridgeInputs` consumes it yet.
- `h2_closed_small_assembly.lean` still **absent** (ls-verified).
- `h2_bridge_glue.lean` check EXIT:0, 6s
  (`drafts/check_20261219_h2_bridge_glue.log`) despite its header
  still saying "DRAFT, UNCHECKED" — header is stale, log wins.
  It proves, against a *copied* `RawSol`/`repunit`:
  `eq_repunit_of_rawSol` :142, `prime_factor_of_rawSol` :192,
  `exists_prime_two_mod_three` :224, `ht6_of_rawSol` :303.
  Its internal line refs (bridge_full:2864 etc.) predate the
  wiring landing; current fields are at :3037–3101.
- `h2_y_mod4_eq2_kill.lean:1938`
  `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible`
  `{x y t} (hy : 2 ≤ y) (hmod4 : y % 4 = 2) (ht : 2 ≤ t)
  (hsol : x^2+x+1 = repunit y (2*t)) : False`, LEAN-GREEN per
  repo; note `#print axioms` at :1964 (submission hygiene, W2).

## 1. Field inventory — what wiring still owes

`BridgeInputs` has exactly 10 fields; `no_rawSol` additionally
takes `ht6`. Wiring = discharging these one at a time, in the
order of §2. A field is deleted only in the same landing whose
check proves its replacement; until then it stays, labelled.

| field (line) | discharge source | readiness |
|---|---|---|
| `prime_factor` :3070 | glue `prime_factor_of_rawSol` | **ready** (W1) |
| `exists_prime_two_mod_three` :3075 | glue `exists_prime_two_mod_three` | **ready** (W1) |
| `ht6` (arg of `no_rawSol`) | glue `ht6_of_rawSol` | **ready** (W1) |
| `closed_mod4` :3060 | `h2_y_mod4_eq2_impossible` + repunit conversion | ready modulo import cost (W2) |
| `closed_small_assembly` :3047 | `h2_closed_small_assembly.lean` (absent; coverage 970/970 script-only) | blocked: hensel_split rename, olean topo order, 323-case cost (W3) |
| `pronic_large_t` :3056 | m=1 pronic bridge + checked non-Wieferich kill; **never BHV** (`BHVOddLehmerHyp` false as quantified, Q=0) | queue in `drafts/pronic_small_next.md` (W4) |
| `closed_small_t` :3064 | t∈{3,4,5}: t5 cond2=1 unconditional, t4 cond2 not run (vacuity screen first), t3 untouched (genus2 rank1) | partial (W5) |
| `curve_A` :3084, t∈[6,19] | per-curve Coleman true-Ann assembly; t8 first (unconditional, both halves landed, promotion owed) | theory-gated per slice (W6) |
| `curve_B` :3088, t∈{7,13,19} | GateCert3 shape/vanishes + cond2; C7 vacuous/calibration, C13 not certificate-grade (Q-verifier/adjudication owed, GRH), C19 GRH+iso kerDimUpper=7 | theory-gated per slice (W6) |
| `curve_B_small` :3095, log y<8.2, t≤21 | frontier-style finite check to y≲3641 **or** sharper tail from `curve_B` | decision gate (W7) |
| `hg` :3041 | upstream `global_of_spectral @Spectral.inequality localBridge` | construction-site only, last (W8) |

GRH/iso labels travel with every curve slice (unconditional
Branch A only t6/t8; Branch B only C7). Finite-layer/cond2
landings discharge **no** field by themselves.

## 2. Ordered wiring steps (one serialized check each, stop on first non-EXIT:0)

### W1. Glue integration — delete `prime_factor`, `exists_prime_two_mod_three`, `ht6` arg
Cheapest honest shrink; no CAS, no theory gate.
1. Copy the four glue proof bodies into
   `h2_spectral_bridge_full.lean` adapted to the real `RawSol`
   (delete glue's local `RawSol`/`repunit`; do **not** import
   `h2_bridge_glue` — duplicate-structure defeq trap, and the
   dependency would be circular once fields are deleted).
   Add only the Mathlib imports the bodies need, one by one.
2. Check bridge (accept EXIT:0). Then, separate check: delete
   the two fields, replace `H.prime_factor` /
   `H.exists_prime_two_mod_three` uses with the lemmas, drop
   the `ht6` argument from `no_rawSol` (supply `ht6_of_rawSol`
   internally at the Branch B sites), update
   `conclusion_of_no_rawSol` accordingly.
3. Acceptance greps: field count 10→8; `H.prime_factor`,
   `H.exists_prime_two_mod_three`, `(ht6 :` all zero hits;
   axioms scratch standard three only. Retire
   `h2_bridge_glue.lean` header in docs fold (do not delete the
   file without Jason approval — mark superseded).
   Fallback if a body breaks on real `RawSol`: fix in place,
   one lemma per check; never re-add a field to make it pass.

### W2. `closed_mod4` via the checked mod-4 kill
1. Pre-build olean for `h2_y_mod4_eq2_kill.lean` (sha256 pinned
   in log header, `-R .`, same LEAN_PATH pattern as the wiring
   landing); scratch-import fail-fast before touching the bridge.
   Its `repunit` must be defeq to the glue conversion's target —
   budget one `show`/`unfold`; if not defeq, stop and record,
   do not copy the 1967-line proof into the bridge.
2. Glue lemma `closed_mod4_of_rawSol` =
   `h2_y_mod4_eq2_impossible s.hy hmod (by omega : 2 ≤ s.t)
   (eq_repunit_of_rawSol s)`; check; then delete field +
   replace the one dispatch use; check again. Field count 8→7.
3. `#print axioms` at kill-file :1964: acceptable while it is
   only imported (runs at its own elaboration), but flag in
   OBLIGATIONS that any LTS submission copy strips it; `#`
   commands never enter submission files.

### W3. `closed_small_assembly` — assembly file first, field second
Order is hard: (a) hensel_split rename/fix → (b) dependency
oleans in topo order, sha-pinned → (c) generate
`h2_closed_small_assembly.lean`, check **standalone** EXIT:0
(323-case elaboration cost is the unknown; cap pre-registered
by main, expiry = record + reprice, never silent raise) →
(d) only then bridge imports it, deletes the field, supplies
`fun s hsmall => …closed_small_assembly s.hy hsmall s.ht
(eq_repunit_of_rawSol s)` at the dispatch site, and the
canonical `pronic19` moves to the assembly namespace (delete
bridge-local copy :3026 in the same landing — exactly one
definition at any time). Field count 7→6. Until (c) is green,
the field stays and no sheet may call small-base "closed".

### W4. `pronic_large_t` — labelled until the m=1 bridge lands
Follow `drafts/pronic_small_next.md` queue verbatim (hensel
extension → general-k bridge → u-order lemma → ClassEq format
gate → bulk certs → collapse survivors → wiring, incl. even-t
routing check). Wiring landing itself is mechanical: delete
field, supply proved lemma at the one dispatch use
(`no_rawSol` small-base branch), field count 6→5. BHV Q≠0
repair is claim hygiene only and is **never** the consumed
hypothesis; "closed modulo BHV" remains a banned phrase.

### W5. `closed_small_t` — split by t, shrink only on discharge
Current field covers t∈{3,4,5} (with 2000<y, 4∣y) as `s.t ≤ 5`.
As each slice's assembly checks (t5 first — cond2 done,
Coleman p5 export owed; t4 after vacuity screen; t3 last,
p13 MW-sieve+Coleman), restate the field to the *remaining
explicit set* (e.g. `s.t = 3 ∨ s.t = 4`), never a smaller
interval that re-includes a discharged t. Dispatch gains one
branch per discharged slice. Field deleted only when t3 lands.

### W6. `curve_A` / `curve_B` — one slice per landing, set restatement
Template slice first: t8 promotion (authority
`drafts/t8_promotion_queue_exact.md`; predecessor slot in
`next_slots_after_bridge54.md` §1), C7 calibration second.
**Design decision to take at the first slice, not later:**
`curve_A` is an interval [6,19], but slices discharge in
non-interval order (t8 before t6/t9…), so restate it at the
first discharge to explicit remaining-set membership
(`s.t ∈ ({6,9,10,…} : Finset ℕ)` or a disjunction — pick one
form and keep it; `curve_B` already is a disjunction, remove
one disjunct per slice). Each landing: slice theorem EXIT:0
standalone → dispatch branch → field restated to remaining set
→ bridge recheck → axioms scratch → docs same turn, labels
(GRH/iso/kerDimUpper, C13 not-certificate-grade) quoted with
the slice. No slice is "closed" before its own landing;
cond2/finite rows alone never shrink a field. t9 (cond1=0,
enlarged-Γ), t11/t15 (repricing/fork decisions), t16–t18
(iso/repriced lanes) enter only via their own queue sheets.

### W7. `curve_B_small` — decide route before staffing
Two routes, main/Jason decision recorded pre-launch:
(a) frontier-style finite computation extended to y≲3641
(cost unknown, generated file, sha-pinned, standalone check
first, then delete field); (b) sharper tail so `curve_B`
covers log y<8.2 (theory work, sizes with W6 Branch B slices).
Default: decide after C7/C13/C19 slice costs are known from
W6 — staffing (a) before that risks duplicating (b). Until
then field stays verbatim (≤21, `t % 6 = 1`).

### W8. `hg` + final constructor + leaf interface (last)
1. `hg` is supplied at construction from upstream spectral
   result; it is never "proved in the bridge". LTS theory
   fields B1/B2/C1/C2 are packaging blockers tracked separately.
2. When fields reach {`hg`} (or {`hg`} + explicitly labelled
   remainders, if Jason accepts a conditional statement):
   write the constructor supplying every discharged lemma,
   prove the leaf-shaped theorem from `conclusion_of_no_rawSol`
   (repunit x 3 = x^2+x+1 rewriting at the interface), check,
   axioms scratch (standard three only, no `sorryAx`/
   `Lean.ofReduceBool`), strip all `#` commands from any
   submission copy. R3 leaves H1–H4 unchanged; submission
   itself needs Jason approval.

## 3. Protocol for every step

- Pre-flight grep of the exact anchors/field list immediately
  before editing (line numbers above will drift); guard counts
  (field count before/after) recorded in the check log.
- One variable per serialized check; olean pre-builds sha-pinned;
  log = command + sha256 + EXIT + elapsed (+ mutations line
  where a finite layer is quoted); docs
  (STATUS/plan/README/OBLIGATIONS/agents.md) updated same turn
  as EXIT:0, never before; no % bump from wiring alone.
- Do-not-write until the named check is green: "field
  discharged" for any W-step not yet landed, "curve closed" /
  unqualified "true-Ann", "closed modulo BHV", any H2-closure
  or LTS-submittable claim from wiring progress.

## Friction footer

- Trouble: `h2_bridge_glue.lean` header says "DRAFT, UNCHECKED"
  and cites pre-landing line numbers, while its check log is
  EXIT:0 — a reader staffing from the header re-proves finished
  glue or patches wrong anchors. Rule: a file's header status
  line is updated in the same docs fold as its first green
  check log, and cross-file line refs are either re-grepped at
  quote time or written as symbol names only.
- Trouble: three generations of assembly sheets (pre-landing
  patches, cond1-era queue, bridge54-era slots) describe the
  same fields at different states; §1's table had to be rebuilt
  from the structure definition itself. Rule: this sheet's §1
  table is the single field inventory — update it in place on
  every W-landing (field count + readiness), older sheets get
  superseded-by pointers, never parallel edits.
- Guessed: W1/W2 before W3–W6 (cheap, ungated field shrink
  first; main may swap W2 behind W3 if import closure cost
  prices high); Finset-vs-disjunction form for `curve_A`
  restatement left to first W6 landing, but the
  interval-must-become-set decision is not optional.
- Expected effect: field count becomes the wiring progress
  metric (10→8→7→6→5→…), each step independently checkable and
  revertible, no proved slice ever re-labelled as a hypothesis.
