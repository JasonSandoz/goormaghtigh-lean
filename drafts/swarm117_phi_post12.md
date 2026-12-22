# swarm117 lane14 — phi t10 post-12-greens checklist (banking / axioms / M1–M6)

Prep only: no dispatch, no Lean, no GHA, no git run by this lane.
Trigger state (drafts/swarm117_q3_repin.md): manifest 12/12 OK
(manifest sha256 `eae67f516f17d4e24188b3e7cf3b43ee9771872def418339ad356fb014d42a6b`),
banked 0/12, dispatch set = 12 cheap-first common, row2, row3,
row6, row9, row0, row1, row7, row8, row5, row4, assembly, caps
inner_timeout_seconds=600 / timeout_minutes=30 / oai=false,
ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Everything below
is what main produces **after** those 12 land; nothing here banks
anything by itself. Ceiling throughout: t10 phi finite layer,
piecewise; delta_class/GRH unmoved, closes=0.

## 0. Banking the 12 (same turn each run completes, failures too)

Per target, exact artefacts — a target is banked only when all
four exist:

1. `drafts/banked_<yyyymmdd>_phi_t10_<target>_<runid>.log` — the
   downloaded `heavy-slot-log` artifact `slot.log`, verbatim,
   unedited (12 files, `<target>` ∈ common,row0..row9,assembly).
   Failures/kills banked under the same name pattern; a missing
   artifact is recorded as such in the fold, never as green.
2. In that log: `EXIT:0` line, `elapsed_seconds`, peak RSS, head
   sha. kind=lean emits no `RESULT` line — acceptance triple is
   EXIT+RSS+head; run conclusion alone never banks.
3. Head sha in the log = the pushed head main dispatched from,
   and that head carries the target at its q3 manifest sha
   (common `cd791036…`, row4 `6b701ab6…`, assembly `ad4cde04…`,
   full table in q3 repin). Any head/sha mismatch = not banked,
   re-pin lane, do not quote.
4. One fold line per target in `drafts/swarm117_phi_banked12.md`
   (main creates at first completion): target, run id, head sha,
   file sha256, EXIT, elapsed, peak RSS. Plus a header re-running
   `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo
   root (12/12 OK) at fold time.

Partial outcomes: claim is "phi t10 split N/12 banked green
(targets …), rest owed" with the fold sheet cited. Only 12/12
EXIT:0 earns "phi t10 finite layer checked piecewise (12/12
files, manifest eae67f51…)". Never "bridge checked": no split
file contains unconditional `rows_ok` (assembly has only the
conditional `rows_ok_of`), and the un-split monolith is never
re-dispatched (q3; local EXIT:-9 OOM shape). Integrated
single-file confirmation, if ever wanted, is a separate
module/LTS-packaging step or a Jason decision — not a post-12
artefact.

## 1. Axioms scratches (after 12/12, before mutations)

Stale-artefact warning: `drafts/phi_axioms_scratch.lean` is a
monolith copy (prints `rows_ok`, which no split file has) —
do not dispatch it; it is the OOM shape. Build split scratches
instead: byte copy of the named split file + `#print axioms`
lines appended **after** `end GoormaghtighH2PhiT10`, fully
qualified; prints never enter the emitted split files. Record
each scratch sha256 in the fold sheet; commit+push (main,
standing scope) before dispatch; same caps/ref as §0
(inner 600 / timeout 30 / oai=false, one dispatch per target).

Required minimum (3 scratches, 10 prints — covers every distinct
theorem statement class; swarm112_phi_next named row_ok_4 /
rows_ok_of / ker_trivial_rows):

| Scratch file | Base (manifest sha) | `#print axioms GoormaghtighH2PhiT10.…` |
|---|---|---|
| `drafts/phi_t10_axioms/common_axioms.lean` | common `cd791036…` | inv_ok, ker_trivial, ker_trivial_rows, shape_ok, a0_row_ok, constants_ok |
| `drafts/phi_t10_axioms/row4_axioms.lean` | row4 `6b701ab6…` | row_ok_4 |
| `drafts/phi_t10_axioms/assembly_axioms.lean` | assembly `ad4cde04…` | inv_ok, ker_trivial_rows, rows_ok_of |

Theorem inventory verified this lane: common = inv_ok,
exists_of_mem_map, mem_map_of_mem, dotF_zero_left, dotF_xorF,
dotF_comboF, dotF_succ_one, dotF_succ_double,
eq_zero_of_dotF_units, ker_trivial, ker_trivial_rows, shape_ok,
a0_row_ok, constants_ok; row_i = same prefix minus
shape/a0/constants plus row_ok_i; assembly = same prefix plus
rows_ok_of. `sorry`/`native_decide`/`axiom` grep = 0 in all 12
(grep is not the proof; the prints are).

Acceptance per scratch: banked log
`drafts/banked_<yyyymmdd>_phi_t10_<common|row4|assembly>_axioms_<runid>.log`
with EXIT:0 + elapsed + RSS + head; every printed axiom set
⊆ {propext, Classical.choice, Quot.sound}; `sorryAx` anywhere =
FAIL, back to generator, no hand patch; per-theorem counts
(none/propext/choice/Quot) folded into the banked12 sheet.
Scope honesty: row_ok_i for i≠4 are not individually
axiom-printed by the minimum set — quote as "axioms printed for
common six + row_ok_4 + assembly three", never "all theorems
axioms-clean". That stronger claim needs 9 more scratches
`row<i>_axioms.lean` (one print each), same recipe; main decides
if the claim is wanted. Note row4_axioms re-runs the deg-17
decide — it is the expensive slot, budget it as such.

## 2. Mutations M1–M6, adapted to the split shape

Source card `drafts/phi_m1_m6_mutation_card.md` was written for
the monolith (3-site row literals, `rows_ok` co-failure). In the
split files the counts differ — verified this lane by literal
count per file. Mutated copies live at
`drafts/phi_t10_mutations/phi_m<N>.lean` (never overwrite a split
file), each with its `diff` against the base file pasted into its
log; commit+push + GHA dispatch (same caps/ref) is the default
venue (local serialized + mem gate per card §0 is the fallback).
Expected GHA outcome for M1–M5 is run failure with slot.log
`EXIT:1` **and** the pre-registered theorem named in the error —
EXIT:1 alone, or failure at another theorem, earns nothing.
Bank each as
`drafts/banked_<yyyymmdd>_phi_t10_m<N>_<runid>.log`; quote every
result with its binding label, never bare exit codes. Any
EXIT:0 (M5 excepted), EXIT:124/-9, or syntax error at the mutated
line = stop, named defect, matrix not green on a partial result.

| ID | Base file | Exact replacement (count asserted) | Binding / expected |
|---|---|---|---|
| M1 | row0.lean | `(5, [3, 3, 1], 620)` → `(5, [3, 3, 1], 621)`, count **2** (certRows + row_ok_0; monolith card said 3 — assembly's h0 site is NOT mutated, mutating assembly alone would still prove rows_ok_of) | `row_ok_0/symbolMask`: EXIT:1 at row_ok_0; inv_ok co-failure via certMasks may appear, does not substitute |
| M2 | row4.lean | `(7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637)` → `(7, [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], 637)`, count **2**, plus appended after `end`: `#eval GoormaghtighH2PhiT10.irreducible 7 [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]` (labelled extra diff hunk) | `row_ok_4/irreducible` only with the `#eval` printing `false` in the log; measured catcher is divisibility first (card §3) — otherwise quote `row_ok_4/divisibility` and flag for adjudication. EXIT:-9/124 here = inconclusive, not a binding |
| M3 | row<i>.lean (i from pre-check below) | `gcdFuel (h.length + 1) p a h` → `gcdFuel 1 p a h`, count **1** (present once in every split file) | `row_ok_<i>/gcd-fuel`: EXIT:1 at row_ok_i via fuel sentinel; i measured, not pre-registered |
| M4 | common.lean | `def invMasks : List Nat := [330, 585, 63, 193, 347, 65, 76, 969, 124, 242]` → same with `331` first, count **1** | `inv_ok`: EXIT:1 at inv_ok (cheapest mutation — no row decide in common); ker_trivial/ker_trivial_rows co-failures do not substitute |
| M5 | row<i>.lean (i from pre-check) | `[-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0]` → same with `-2` at z^10, count **1** | `row_ok_<i>/unitCoeffs2`: EXIT:1 at row_ok_i; pre-registered escape — if the pre-check shows no row detects it, record M5 non-binding with that evidence, do not shop a substitute coefficient in the same slot |
| M6a/b/c | generator (no Lean) | Card §2 verbatim: flipped log bit / selmer `ambientGeneratorCoeffs[1][0]` `"-1"`→`"0"` / generator copy token `sorry`, sentinel out-files in /tmp, `timeout 120` each | `generator-refusal/sha-pin` (a,b), `generator-refusal/token-scan` (c): each `M6_EXIT:2`, REFUSE line, sentinel sha256 before = after; one log `drafts/gen_phi_t10_m6_<yyyymmdd>.log`, `test ! -e` guard first |

M3/M5 pre-check artefact (do this before dispatching either):
first-failing row i is genuinely unknown, and dispatching
mutated rows cheap-first until one fails could burn up to 10
slots per mutation. `drafts/phi_mutation_check.py` (pure-Python
mirror) predicts i, but its pin is stale — `BRIDGE_SHA256_PIN`
e98d6cac… vs current `drafts/h2_phi_t10_bridge.lean` sha256
`a0665bf325fe5d1ade83bfada56b9782c021446449377972b2b0e860781f0992`
(measured this lane), so `--emit` refuses and check mode reports
pin_ok=0; its emit counts (M1/M2 = 3 sites) are also monolith
counts. Main either (a) re-pins the script to a0665bf3… and runs
check mode only, banking its `RESULT phi_mutation_check …` line
in `drafts/phi_mutation_check_<yyyymmdd>.log`, then dispatches
exactly one mutated row_i per M3/M5; or (b) skips the mirror and
dispatches cheap-first mutated rows, banking every EXIT:0 as
"row_i does not detect" evidence. (a) is one artefact vs up to
twenty slots. Prediction earns no binding — only the Lean
EXIT:1 at row_ok_i does.

M6 pins re-measured this lane: inputs unchanged
(`delta_unit_legendre_t10_20261220.log` 6f83fec2…,
`t10_selmer_fast_v3.json` 339fa5af… — both match card §0);
generator `drafts/gen_phi_bridge.py` now sha256
`0e9d187da155c9fbacf675ae5418ef55876a32b16ca8ffabc195e7f6293f8c26`
(post-split; card's 79f12dbd… is superseded — record 0e9d187d…
in the M6 log header, drift thereafter = stop); M6c old string
`t10 phi finite layer, generator emitted.` count = 1 in the
current generator, so card §2 M6c runs as written. No M6 log
exists in drafts/ yet — M6 is still owed whole, it does not
need the 12 greens and can run any time.

Order: M6 any time (no Lean); M1–M5 only after 12/12 green +
axioms (§1) — a mutation against a file whose unmutated check
is not banked green proves nothing. Suggested slot order
cheapest-first: M4 (common), M1 (row0), M3, M5 (predicted rows),
M2 (row4, deg-17, last).

## 3. Docs fold + claim after all of the above

Same turn as the last artefact lands, main folds into
STATUS.md / plan / README / OBLIGATIONS (per repo convention)
and the banked12 sheet: 12 banked lines, axioms counts,
M1–M6 per-binding outcomes (M2 catcher and M5 binding/non-binding
stated as measured), scratch/mutation file shas. Earned claim,
whole: "phi t10 finite layer checked piecewise 12/12 (manifest
eae67f51…), axioms printed <scope as §1> ⊆ standard, mutations
M1–M6 <outcomes with binding labels>; delta_class open at t10,
GRH unmoved, closes=0, zero submittable bytes from phi alone."
Mutations/axioms move no estimate by themselves. Scratch and
mutation files stay clearly named non-submission, or are deleted
in the same fold — never left ambiguous.

RESULT swarm117_phi_post12 trigger=12of12_EXIT0_banked banking_artefacts=12_slotlogs+fold_sheet_swarm117_phi_banked12 axioms_scratches_min=3_prints=10 stale_scratch=phi_axioms_scratch.lean_do_not_dispatch mutations_adapted=M1_row0_count2,M2_row4_count2+eval,M3_row_i_count1,M4_common_count1,M5_row_i_count1,M6_generator_no_lean m3m5_precheck=phi_mutation_check_pin_stale_e98d6cac_vs_a0665bf3 m6_pins=inputs_match_generator_0e9d187d_m6c_count1 integrated=not_monolith_redispatch closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Slowed by: every prior phi card (axioms, mutations, mirror
  script) is monolith-shaped — stale scratch printing a theorem
  no split file has, 3-site mutation counts that are 2 in the
  split, a sha pin two emits old — so this checklist is mostly
  translation, and each untranslated card is a wasted or
  misquoted slot waiting at post-12 time.
- Guessed: nothing about run outcomes; the 3-scratch axioms
  minimum is a scoping choice (swarm112's three named theorems
  extended to distinct statement classes), flagged with the
  exact extra artefacts the stronger claim needs, main
  adjudicates. M3/M5 first-failing rows left measured, not
  guessed.
- Rule that would help: when an emitted proof is split, its
  axioms scratch, mutation card counts, and mirror-script pin
  are re-emitted in the same commit as the split manifest —
  post-green checklists should be read off, not re-derived.
