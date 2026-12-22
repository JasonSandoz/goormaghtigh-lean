# lane118 Lane4 — t17 split slots harvested: both EXIT:0, cond2 Lean row LANDED (ceiling whole)

Verdict: PASS, no fix/resplit/new dispatch needed. H2 OPEN,
closes=0, delta_paid unchanged (t9 only). Real progress: the t17
enlarged-Γ cond2 finite Lean row is now checked; it closes no
slice (Coleman logs/saturation/delta_class/GRH/assembly owed).

Head `f764d4b406b2361cab1b3f1150d7ca35d196ac98`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Writes only
`drafts/lane118_t17*`; no commit/push, no local Lean, caps frozen.

## Slots (coordinator chose the lane116 t17-only set, not the
## lane118 4-chunk set — do NOT dispatch the 4 chunks, duplicate)

| run | target (slot.log) | head | elapsed | EXIT |
|---|---|---|---|---|
| 51154123260 | `drafts/lane116_t17_only.lean` (187 lines, sha256 `dfc7126c…252e`) | f764d4b | 2s | EXIT:0 |
| 51154130775 | `drafts/lane116_t17_only_axioms.lean` (192 lines, sha256 `55e6f8f2…c897`) | f764d4b | 2s | EXIT:0 |

Both GHA conclusions `success` (~2m12s wall incl. setup).
Banked logs: `drafts/lane118_t17_slot_51154123260.log`
(sha256 `eb55874f…8dc2`), `drafts/lane118_t17_slot_51154130775.log`
(sha256 `5fc8b13a…cbd5`). Lean slots carry no RESULT token by
design (workflow writes kind/target/args/head + EXIT only);
acceptance is exact target+head+EXIT:0+axioms, all verified by
`drafts/lane118_t17_harvest.py` → `drafts/lane118_t17_harvest.log`,
EXIT:0 (asserts kind/head/targets/exact axiom pattern, refuses drift).

Axioms (corrects the 4×-none expectation in lane116 §5/lane118
manifest): `shape_t17_enlarged` none, `cond2_t17_im_eq_pi2Gamma_enlarged`
none, `span_gamma_t17_enlarged_eq_univ` [propext],
`cond1_t17_enlarged` [propext]. Standard axioms only, 4/4; the
propext pair is the combo/allCoeffs theorems. No sorry/error.

## t17 cond2 Lean row (quotable only whole)

Theorems checked `decide +kernel`, Init-only, in
`GoormaghtighH2StollCond2`: shape (sigmaCols 5×35, gammaCoords
5×5, pi2/im 32×35 Nodup), span 5/5 = univ, cond1, and headline
`cond2_t17_im_eq_pi2Gamma_enlarged : imSigma17 = pi2Gamma17Enlarged`
(32=32). Ceiling, never bare "t17 cond2=1": cond2 vacuous
enlarged-route, tag=im_eq_pi2Gamma_enlarged, q_computed=0, GRH=1,
certifyMode=certifyResult=0, isoUsed=0 (discharged GHA 51136831968),
kerDim=kerDimUpper=5, s=5, span 5/5, Stage-1 not true-annihilator.
Basis <D0,D3,D11,crack21_deg16,crack30_deg8>; Selmer sha256
`05e636f3…5829`, orbit artefact sha256 `663bfabb…6941` (file header).
S1c identification (cond2 for every q-set), Coleman logs of the
5 basis generators, saturation, delta_class/GRH removal and Lean
assembly remain owed. Monolith 6146-line shape stays dead
(51148214964/51148230432 SIGTERM 143, no verdict); the 187-line
split checked in 2s, so split-first is vindicated.

Coordinator next: fold this row into STATUS/OBLIGATIONS/plan
(t17 cond2 bridge row landed, split owed → done), commit banked
logs+this sheet; drop/ignore uncommitted lane118 4-chunk targets
(`lane118_t17_0*.lean`) — same theorems, dispatching them burns
slots for zero new evidence.

RESULT lane118_t17_harvest slots=2/2 success=2 targets=lane116_t17_only+lane116_t17_only_axioms head=f764d4b theorems=4/4 shape+span+cond1+cond2 axioms_none=2 axioms_propext_only=2 standard=4/4 result_token_absent=1_lean_by_design exit=0/0 cond2_row=LANDED_vacuous_enlarged_route GRH=1 certify=0/0 isoUsed=0 kerDim=kerDimUpper=5 span=5/5 pi2=im=32 q_computed=0 stage1_not_true_ann=1 closes=0 delta_paid_unchanged=1 dispatch_new=0 EXIT:0

Friction footer: (1) Whole-artifact `gh run download` pulled
10.7MB/run because heavy-slot.yml copies all `drafts/*.log|*.json`
into slot-out/; slot.log itself is ~2KB. Worse, catting the
extracted tree dumped ~96M chars (truncated). Rule: harvest
slot.log only — stream/extract just `heavy-slot-log/slot.log`,
never cat an artifact tree; consider workflow-side pruning of the
drafts copy (coordinator call, out of lane scope). (2) Two split
shapes coexisted and the brief named only run IDs; target identity
had to be recovered from slot.log, and lane118_t17.md still says
dispatch-owed for the unchosen set. Rule: dispatch briefs name
run+target pairs; when coordinator picks one split set, mark the
other superseded in its sheet same-turn (done below in
lane118_t17.md). (3) Axiom expectation 4×none was wrong (2×propext);
rule: predict axioms per-theorem (combo/allCoeffs ⇒ propext),
accept standard-only, don't fail a row on propext. Measure:
STATUS fold quotes row with ceiling, zero duplicate t17 slots.
