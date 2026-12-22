# swarm116 fold2 — exact replacement wording for the 3 review fixes

Source: `drafts/swarm116_status_fold2_review.md` verdict
apply_after_3_wording_fixes. Target:
`drafts/swarm116_status_fold2_draft.md` (main applies; this lane
edited nothing else — no STATUS, git, Lean, GHA). Each FIND block
is verbatim from fold2; replace with the REPLACE block verbatim.
No number, ceiling, or decision changes: closes=0, delta_paid=0,
grh=1, no % movement, both cap400s still owed unbundled.

## Fix 1 — t18 axioms parallel overstated; caps are precedent_main_confirms

Why: `swarm116_t18_next.md` RESULT says
`caps=inner1800_min60_oai_false_precedent_main_confirms` and
`next=main_lean_slot+parallel_axioms_scratch_spec`; its body:
"Axioms harness for the 81-theorem file — owed after EXIT:0 and
not yet built: the file has no `#print axioms`. One light lane
writes the scratch/spec only (no dispatch)". Fold2 presents the
caps as fixed and the axioms scratch as simply "in parallel".

FIND:
```
Next
t18 lane is main-held: one Lean slot on the canonical
81-theorem enlarged bridge
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
sha256 afa126388405…c6d7e, inner1800/min60/oai=false,
correct ref mandatory, acceptance = slot.log head=pushed
head + EXIT:0 + RSS jointly with the verifier RESULT;
axioms scratch for the 81-file in parallel; the older
```

REPLACE:
```
Next
t18 lane is main-held: one Lean slot on the canonical
81-theorem enlarged bridge
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
sha256 afa126388405…c6d7e, caps inner1800/min60/oai=false
by precedent, main to confirm (RESULT:
caps=inner1800_min60_oai_false_precedent_main_confirms — not
settled; a cap raise needs Jason), correct ref mandatory,
acceptance = slot.log head=pushed head + EXIT:0 + RSS jointly
with the verifier RESULT; axioms scratch/spec for the 81-file
may be written in parallel (spec only, no dispatch), but the
axioms harness itself is owed after that slot's EXIT:0 and is
not yet built (the file has no `#print axioms`); the older
```

## Fix 2 — crack97 RESULT attribution; crack70 ledger-dependence

Why: `swarm116_crack97_full_partition.md` is an audit sheet with
no RESULT line of its own — per-cell RESULTs live in the cell
sheets. `swarm116_crack70_cell2.md` alone lists the other 35
cells as deferred; 36/36 completeness rests on the 36 cell
sheets (swarm112–116, cells 0–35) via the ledger. Fold2's own
RESULT `exhausted=…36of36…` inherits both, so it is amended in
2c to carry the same attribution.

### 2a crack70

FIND:
```
crack70 deg12 w9 coeffs −3..3 |3| present
36/36 cells, box 1,619,566,080, last hole cell2 (−3,−1)
RESULT crack70 … executed_cell=2 tested=46189440 hits=0
raising_hits=0 t19_span=5/6->5/6
kill_executed_cell_as_producer=1, EXIT:0
(`drafts/swarm116_crack70_cell2.md`,
`drafts/swarm116_moonshot_ledger.md`);
```

REPLACE:
```
crack70 deg12 w9 coeffs −3..3 |3| present
36/36 cells per ledger (cells 0–35 banked in the 36 cell
sheets swarm112–116; the cell2 sheet alone lists the other
35 as deferred, so completeness is a ledger/cell-sheet claim,
not a cell2 RESULT claim), box 1,619,566,080, last hole
cell2 (−3,−1) RESULT crack70 … executed_cell=2
tested=46189440 hits=0 raising_hits=0 t19_span=5/6->5/6
kill_executed_cell_as_producer=1, EXIT:0
(`drafts/swarm116_crack70_cell2.md` for cell2;
`drafts/swarm116_moonshot_ledger.md` L14–21 + the
swarm112–116 crack70 cell sheets for 36/36);
```

### 2b crack97

FIND:
```
crack97 deg16 w7
|3| present 36/36 cells, box 1,319,077,760, every cell
verbatim RESULT hits=0 raising_hits=0
kill_subcell<N>_as_producer=1 + EXIT:0 — cells 0–6 quoted
as crack81, 7–35 as crack97, cell7 and cell28 now banked,
superseding the cells-7/28-open coverage note
(`drafts/swarm116_crack97_full_partition.md`);
```

REPLACE:
```
crack97 deg16 w7
|3| present 36/36 cells, box 1,319,077,760, every cell
verbatim RESULT hits=0 raising_hits=0
kill_subcell<N>_as_producer=1 + EXIT:0 in its own cell sheet
— cells 0–6 quoted as crack81, 7–35 as crack97, cell7 and
cell28 now banked, superseding the cells-7/28-open coverage
note (audit of the cell sheets:
`drafts/swarm116_crack97_full_partition.md`, which has no
RESULT line of its own; cite the per-cell sheets for any
single cell's RESULT);
```

### 2c fold2 RESULT line inherits 2a/2b

FIND:
```
exhausted=crack70_deg12w9_36of36,crack97_deg16w7_36of36_cells0to6_crack81,crack100_101_deg14w7_cell452255232_nominal12of12
```

REPLACE:
```
exhausted=crack70_deg12w9_36of36_per_ledger_cell_sheets,crack97_deg16w7_36of36_cells0to6_crack81_audit_of_cell_sheets,crack100_101_deg14w7_cell452255232_nominal12of12
```

## Fix 3 — C19 pricing predates step0; caps unchanged

Why: `swarm116_c19_iso_pricing.md` RESULT carries
`step0=…if_verified_s_in_5_6_not_5_6_7` — it assumed step0,
which item (3) now verifies. Fold2 merges them silently; a
reader of pricing alone re-derives s ∈ {5,6,7}. Also toy120/
verifier300 are body-only caps in pricing (its RESULT omits
them), so quote them as body caps.

FIND:
```
(b) C19 iso Route B:
one GHA heavy slot, baseline 92 m3/m4
uncertifiedIndependent + 12 controls = 104 exact tests,
then m5 (972) before m6 (2916), exact cap400, caps frozen
otherwise (toy120/exporter1800/verifier300/inner2400/
timeout60), kill = cap400 exhausted (capHit=0, controls
12/12) with 0 accepts; truncated capHit=1 proves nothing;
jason=cap400_dispatch, dispatch_by_author=0, grh=1,
delta_paid=0, closes=0, EXIT:0
(`drafts/swarm116_c19_iso_pricing.md`).
```

REPLACE:
```
(b) C19 iso Route B:
one GHA heavy slot, baseline 92 m3/m4
uncertifiedIndependent + 12 controls = 104 exact tests,
then m5 (972) before m6 (2916), exact cap400, caps frozen
otherwise (exporter1800/inner2400/timeout60 per pricing
RESULT; toy120/verifier300 are body-only caps in that sheet),
kill = cap400 exhausted (capHit=0, controls 12/12) with
0 accepts; truncated capHit=1 proves nothing;
jason=cap400_dispatch, dispatch_by_author=0, grh=1,
delta_paid=0, closes=0, EXIT:0
(`drafts/swarm116_c19_iso_pricing.md`). Note the pricing
sheet predates step0 — its RESULT prices Route B conditional
on step0 verifying (step0=…if_verified_s_in_5_6_not_5_6_7);
item (3) now verifies step0, so s ∈ {5,6} stands and the
priced caps/baseline/kill rule are unchanged — do not
re-derive s ∈ {5,6,7} from the pricing sheet alone.
```

## Citation-only add-on from the review body (not a 4th fix)

C19 span 17/18, c5+c6=1, span 5/6 in item (3) come from the
pricing sheet body, which fold2 cites only for cap400. In
item (3), after "known span still 5/6 in the computed kernel
with closing test c5+c6=1." append:
`(span 17/18, c5+c6=1, span 5/6: `drafts/swarm116_c19_iso_pricing.md` body.)`

Not rechecked here (review minor): fold-1 phi t10 0/11
"stands unchanged"; STATUS 12:15 timestamp.

RESULT swarm116_fold2_fixes fixes=3_exact_find_replace fix1=t18_axioms_spec_parallel_harness_after_exit0_caps_precedent_main_confirms fix2=crack70_per_ledger_cell_sheets+crack97_audit_of_cell_sheets+result_token_amended fix3=c19_pricing_predates_step0_now_verified_caps_unchanged_toy120_verifier300_body_caps citation_addon=c19_span_pricing_body status_edited=0 fold2_edited=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: a review that names fixes in prose still leaves main
  to re-derive the exact sentences, risking a second drift
  round. Rule: every "apply after N wording fixes" review ships
  (or is followed by) verbatim FIND→REPLACE blocks against the
  fold draft, FIND copied character-for-character including
  line wraps. Measure: main applies by substitution only, zero
  rewording decisions at fold time.
- Guessed: nothing; FIND blocks copied from fold2 as read,
  replacement facts quoted from t18_next / crack70_cell2 /
  crack97_full_partition / c19_iso_pricing / ledger as cited.
  No recomputation, Lean, GHA, or git in this lane.
