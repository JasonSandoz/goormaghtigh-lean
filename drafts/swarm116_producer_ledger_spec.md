# swarm116 — producer ledger spec: one row per slice (anti-stale-brief)

Light audit only: read STATUS.md head + swarm110/112/116 sheets named
below. No execution/git/Lean/GHA/CAS; this note is the only write.
H2 OPEN ~84% unconditional / ~58% LTS (judgement, STATUS 12:15 PST);
`delta_paid=0 closes=0` on every row below unless stated. This is a
**spec**: it creates no ledger and changes no slice state. Main owns
instantiation and every fold.

## 0. Why: the stale-brief failures this kills (all live examples)

1. **Span moved, brief didn't.** STATUS 12:15 says t17 4/5, t18 10/11,
   enlarged-Γ NO at t18. Superseded: t17 5/5 in computed kernel
   (crack30, swarm112), t18 11/11 + verifier 136/136 (crack24,
   swarm111/112; `swarm116_t18_next.md`). Yet same-swarm sheets
   (`swarm116_next_critical.md` §9, `swarm116_enlarged_axioms_prep.md`)
   still briefed t18 as gap-1 / enlarged-NO. A gap-1 producer brief
   for t18 today is pure waste.
2. **Span asserted, never verified.** t12 "6/7" is a brief transcription
   (swarm110: "not reverified"); `mumford_gap.py` header recomputes
   5/7 and no 6th-generator `(u,v,coords)` record exists on disk
   (`swarm116_t12_gap_next.md` §0). Briefing producers against an
   unrecorded missing functional `w` staffs a hunt with no screen.
3. **Killed territory under a predecessor label.** C19 deg16 w7 |3|
   cells 0–6 are banked as crack81, not crack97; deg15 cells 0–7 as
   crack75, not crack85. Globbing one label re-opens killed cells
   (`swarm116_crack97_coverage.md`, `swarm116_c19_next_territory.md`).
4. **Complementary halves folded singly.** crack100/101 each name the
   other half "deferred"; quoting either alone manufactures a phantom
   open subcell (deg14 cell is in fact exhausted, 452,255,232).
5. **Nominal ≠ quotable.** C19 deg14 "12/12" rests on crack74/84/92
   with no in-file Result; crack97.py header claimed cell7 executed
   while its only attempt was EXIT:1. Header/script existence is not
   a kill; only RESULT+EXIT:0 with `tested` = cell size is.
6. **Iso ceiling dropped in transit.** t17 "span-full 5/5" and C19
   "5/6" are inside possibly-deficient kernels (`isoUsed=2/1`,
   `kerDimUpper=7/7`). A brief quoting span without isoUsed/upper
   in the same breath overstates what a hit buys (t17: nothing
   raising is even definable until iso moves; producer = hedge only).

## 1. Artefact definition

- Canonical file (main creates): `drafts/producer_ledger.tsv`
  (tab-separated, one header + **exactly one row per slice**, no
  slice twice, no slice missing from the registry in §3) plus
  append-only `drafts/producer_ledger_history.log` (one line per
  row change: `date swarm slice field old->new evidence`).
- TSV, not prose: briefs paste a row verbatim; a checker (§5) parses
  it. Killed territories live **inside** the row as `;`-separated
  partition tokens (§2), never as extra rows — one row per slice is
  the invariant that makes "paste the row" a complete brief header.
- Row identity = `slice` alone. Basis/export changes bump
  `row_version`; they never fork a second row.

## 2. Columns (order frozen; `UNKNOWN` is a value, blank is a defect)

| # | column | rule |
|---|---|---|
| 1 | `slice` | `t3,t4,t5,C7,t6,t8,t9,t10,t11,t12,C13,t14,t15,t16,t17,t18,C19` |
| 2 | `branch` | A / B |
| 3 | `export` | pinned Selmer JSON path |
| 4 | `export_sha256` | full hash of col 3; `UNKNOWN` blocks producer briefs |
| 5 | `kerDim` | computed-kernel dim `s` |
| 6 | `isoUsed` | iso rows consumed; `>0` ⇒ kernel possibly deficient |
| 7 | `kerDimUpper` | must equal `kerDim+isoUsed` (checker-enforced); **the only quotable s when isoUsed>0** |
| 8 | `grh_certify` | e.g. `grh=1,certify=0` / `grh=0,certify=1` / `grh=1+omitted[269]` |
| 9 | `span` | `num/kerDim` in computed kernel, or `UNKNOWN`, or `n/a` (slice not in orbit-producer programme) |
| 10 | `span_status` | `full` / `gap1` / `gap2` / `unverified` / `iso_gated_full` / `n/a` |
| 11 | `missing_w` | annihilator functional a hit must satisfy (e.g. `c5+c6=1`), `none` if full, `UNRECORDED` if gap claimed without it |
| 12 | `basis` | named basis generators (basis-only Γ); coords pinned by hash in evidence, not pasted |
| 13 | `producer_need` | `none` / `closing` / `hedge_only` / `diagnostic_first` / `forbidden_iso` / `filler_only` |
| 14 | `killed_territories` | `;`-tokens, grammar below; `none_recorded` if empty |
| 15 | `next_territory` | single cheapest unkilled partition/cell, or `none` |
| 16 | `evidence` | `file:RESULT…EXIT:0` / run id for cols 5–14; a sheet citing a run is not the run |
| 17 | `supersedes` | prior value + sheet it retires (e.g. `span 10/11 swarm110/STATUS12:15`) |
| 18 | `row_version,updated` | int, date+swarm of last fold |
| 19 | `ceilings` | `delta_paid=… closes=…` + slice tags (`tag=im_eq_pi2Gamma_enlarged`, Stage-1, …) |

Killed-territory token grammar (territory-keyed, **label-agnostic**):

```
deg<D>_w<W>_c<lo>..<hi>[_abs<K>present][_c0=<v>][_cell<i>|_cells<a>-<b>]:<done>/<total>@<tested>:<quotable|nominal>:<evidence-labels>
e.g. deg16_w7_c-3..3_abs3present:36/36@1319077760:quotable:crack81+crack97
     deg14_w7_c-3..3_abs3present_c0=+1:2/2@73032964:quotable:crack100+crack101
     deg12_w9_c-3..3_abs3present:35/36@1573376640:quotable:crack70(except cell2)
```

A token is `quotable` only if every cell has RESULT+EXIT:0 and
`tested` sums to the exact partition size; else `nominal` with the
missing-Result labels named. `deferred`, timeout, EXIT≠0, and
script-exists are **not** kills and never enter col 14.

## 3. Seed snapshot (main transcribes + pins hashes; verify before use)

Span/iso from swarm112 §1 + swarm116 sheets; kerDim from STATUS
Selmer table. `span=n/a` = no orbit-producer claim on record —
producer briefs for such slices are forbidden until a D0-style
recompute row lands (t12 pattern). Do not quote this seed as the
ledger; it is the transcription source, hashes still owed.

| slice | kerDim | isoUsed | upper | span | status / need | killed (summary tokens) |
|---|---|---|---|---|---|---|
| t3 | 1 | UNKNOWN | UNKNOWN | n/a | diagnostic_first | none_recorded |
| t4 | 1 | 0 | 1 | n/a | none (certify=1) | none_recorded |
| t5 | 2 | 0 | 2 | n/a | none (certify=1) | none_recorded |
| C7 | 1 | 0 | 1 | n/a | none (certify=1) | none_recorded |
| t6 | 3 | 0 | 3 | n/a | none (certify=1) | none_recorded |
| t8 | 3 | 0 | 3 | n/a | none (certify=1; Coleman labels owed, not producer) | none_recorded |
| t9 | 4 | 0 | 4 | n/a | none (delta STRONG paid, certify=1) | none_recorded |
| t10 | 2 | 0 | 2 | n/a | none | none_recorded |
| t11 | 4 | 0 | 4 | n/a | none | none_recorded |
| t12 | 7 | 0 | 7 | 6/7 claimed, 5/7 recomputed | **unverified / diagnostic_first (D0)**; `missing_w=UNRECORDED`; cond2 already landed, filler_only after D0 | mumford boxes disputed (BOX2/3/4/5=200/16/8/3 vs crack19 quote 120/8/5/no-deg5): token `nominal` until D0 adjudicates |
| C13 | 2 | 0 | 2 | 2/2 {D0,D5} | full / none; grh=1+omitted[269] | none_recorded |
| t14 | 6 | 0 | 6 | n/a | none | none_recorded |
| t15 | 5 | 0 | 5 | 5/5 {D0,D3,D6,D9,D15} | full / none | none_recorded |
| t16 | 3 | 2 | 5 | enlarged span 1/3 | iso_gated / forbidden_iso (structurally enlarged-NO; iso-then-halving lane) | none_recorded |
| t17 | 5 | 2 | 7 | 5/5 computed kernel | **iso_gated_full / hedge_only**; Route B cap120→400 = Jason decision owed; diag 50900521298 genuine_routeA_closed | ternary deg5..16; sparse w≤3\|c\|≤3+w4ternary; deg13..16 w4..6 some\|2\|, w≤6 \|3\|-present, w7deg13 some\|2\|; deg5..12 w5..8 some\|2\| (crack19/20/21/23/26/28/29/30/31) |
| t18 | 11 | 0 | 11 | 11/11 (crack24 c11=1) | full / **none — gap-1 briefs forbidden**; next = enlarged Lean slot + axioms, verifier DONE 136/136 | producer closed by hit, not exhaustion |
| C19 | 6 | 1 | 7 | 5/6, w=`c5+c6=1` | gap1+iso_gated / closing (hit still owes iso+saturation+Coleman+delta) | deg16w7\|3\| 36/36 quotable; deg15w7\|3\| complete; deg14w7\|3\| nominal 12/12; deg12w9\|3\| 35/36 (cell2=(-3,-1) open, next_territory); ternary/sparse/coeff-2/3 + cyclotomic per swarm112_c19_theory §0 |

## 4. Brief gate (the anti-stale mechanism; agents.md candidate rule)

Every producer/diagnostic brief MUST, in its first lines:

1. Paste the slice's ledger row **verbatim** + `row_version` +
   ledger file sha256 at spawn. No row ⇒ no producer lane.
2. State the lane's territory token and prove disjointness against
   col 14 tokens (by partition predicate, not by crack label) and
   against `next_territory` if another lane holds it.
3. Quote span only as `span num/kerDim, isoUsed=…, kerDimUpper=…,
   grh_certify=…` in one sentence (extends existing cond1 rule).
4. Reject-at-brief conditions (main checks before spawn):
   `producer_need=none|forbidden_iso` with a closing-hunt scope;
   `span_status=unverified` or `missing_w=UNRECORDED` with producer
   (non-diagnostic) scope; territory intersecting a `quotable`
   killed token; `export_sha256=UNKNOWN`; row_version older than
   the last history-log entry for that slice.
5. Pre-register kill criterion in token terms: `hits=0` kills
   exactly the executed cell(s), named by `(deg,w,coeffs,cell)`;
   timeout = inconclusive, never a kill; a hit record is
   `(u,v,coords,w·coords,export_sha256,labels)` with exact
   `u|v²−f` — u+coords only (t18 crack21 precedent) is a candidate,
   not progress.

## 5. Update protocol + checker (main-held, light)

- Producer lanes never edit the ledger. Their RESULT proposes a row
  diff (`slice field old->new evidence`) in the sheet footer; main
  folds row + history line atomically, bumps `row_version`, and
  folds complementary halves **together** (crack100/101 rule) —
  a half-fold that leaves a phantom `deferred` is a fold defect.
- Supersession is explicit: col 17 names the retired value/sheet;
  STATUS headline span fractions must match ledger cols 9–10 or
  STATUS is stale by definition (fold ledger first, then STATUS).
- Checker (one light python slot, no CAS): exactly the 17 registry
  slices once each; no blank cells; `kerDimUpper=kerDim+isoUsed`;
  `span num ≤ kerDim`; `full ⇒ missing_w=none, producer_need∈
  {none,hedge_only}`; `gap* ⇒ missing_w≠none`; every `quotable`
  token has `done=total` or named exception cells and tested-sum
  arithmetic; `nominal` tokens name missing-Result labels;
  history log replays seed→current. RESULT line + EXIT:0 or the
  ledger is not briefable-from.
- Cap discipline unchanged: ledger records caps in evidence where a
  kill depended on them; nothing here authorises any cap raise
  (t17 Route B 400 remains Jason's), dispatch, or Lean/GHA run.

## 6. What this buys / does not buy

Buys: one paste-able, checker-validated truth per slice; stale
span/iso/killed-territory briefs become mechanically rejectable
before spawn instead of discovered after a wasted lane. Does not
buy: any span raise, iso discharge, saturation, Coleman, delta, or
% movement — `closes=0 delta_paid=0` until the underlying lanes land.

RESULT swarm116_producer_ledger_spec artefact=drafts/producer_ledger.tsv+history.log rows=17_one_per_slice cols=19 killed_token=territory_keyed_label_agnostic brief_gate=paste_row+version+sha256,reject_if_need_none/unverified/no_w/killed_overlap seed=t17:5/5_iso2_upper7_hedge,t18:11/11_none,C19:5/6_iso1_upper7_closing,t12:unverified_diagnostic_first,t16:iso2_forbidden checker=arithmetic+completeness+replay delta_paid=0 closes=0 EXIT:0

Friction footer: seed transcription had to reconcile three vintages
(STATUS 12:15 spans, swarm110 gap-1 table, swarm112/116 superseding
sheets) with no single source — exactly the defect specified
against; t3 isoUsed and all export sha256 pins are not in the sheets
read, hence UNKNOWN rather than invented. Killed-territory tokens for
t17/C19 summarise sheet prose, not re-derived cell arithmetic;
main's instantiation slot must expand them to exact tested sums or
mark them nominal. No git/Lean/GHA/CAS; this note only.
