# C7 M rank 14 audit (2026-12-19)

Scope: no Lean/git/heavy CAS. Evidence: `drafts/pari_20261219_c7_selmer_fast8.log`
(M rank=14, assert rank==17 fails), exporter `drafts/c7_selmer_export.gp`,
design `drafts/wall1_c7_selmer_pipeline.md` §5–6. Nothing committed.

## 1. Arithmetic of the deficit

- Ambient dim 18. Rows: norm 5 (rank 5, logged) + local
  6/2/2/3 = 13. Total 18 rows.
- Expected rank 17, ker 1 = `<d0>`: exactly one row dependence
  (global reciprocity/Poitou–Tate, pipeline §6).
- Observed rank 14, ker dim 4: **four** left dependencies, i.e.
  three more than reciprocity. Equivalently three independent
  ambient classes beyond `d0` pass every imposed row, or three
  imposed rows are linear combinations of the others.
- Per-place spans are *within-place* row ranks only
  (`rankrows` in the local loop). They do not measure overlap
  with norm rows or other places. Span targets met
  (6/2/2/3) is therefore compatible with global rank 14.
  The deficit is in cross-block overlap and/or in rows that
  are not genuine local conditions (see §2–3), not in
  within-place span.

## 2. Prime suspect: iso-completed rows are not Im δ_v

Log provenance of the 13 local rows:

| place | point rows | iso rows | target |
|---|---|---|---|
| v=2 | 3 (y0=0,2,5/4) | 3 | 6 |
| v=3 | **0** | **2** | 2 |
| v=17 | 2 (y0=0,1) | 0 | 2 |
| v=P | 3 (y0=1,-2,3) | 0 | 3 |

`isoCompleteCore` picks beta in the pool subject only to:
isotropy vs existing point betas, self-isotropy, and
orthogonality to `{-1,2,5}` (norm-square constraints,
`normIdx=[19,21,22]`). That is: beta lies in *some* maximal
isotropic subspace of `ker N_v` containing the point span.
Maximal isotropic ≠ `Im δ_v` in general: `Im δ_v` is one
maximal isotropic; when the point span is proper
(v=2: 3/6; v=3: 0/2), the completion is not unique and the
greedy nullspace choice has no reason to land in `Im δ_v`.
Consequences, both directions bad:

1. Iso rows need not be valid local conditions: a genuine
   Selmer class (in particular a rational point class beyond
   `d0`, if the pipeline's dim-1 claim were wrong) could be
   cut by them, and `d0 ∈ ker M` is only checked *after* the
   rank assert, so fast8 never verified it.
2. Iso rows are chosen row-increasing *within the place*
   only. Nothing prevents them lying in the span of norm
   rows + other places' rows. Five of thirteen local rows
   are iso rows; three excess dependencies can plausibly
   sit entirely among them (e.g. v=3's two iso rows plus
   one v=2 iso row in the global span of the rest).

So rank 14 does **not** currently refute dim Sel = 1, and
span targets met does **not** certify the local conditions.
The iso rows must be treated as ALGEBRAIC placeholders, not
B2a witnesses, until beta ∈ Im δ_v is proved per row
(point witness or divisor-class argument).

## 3. v=3 point span 0 is itself a red flag

Candidates at v=3 are plentiful: `f(y0)` a Q_3-square for
1499 of the integer candidates `|y0| ≤ 2000` (light Python
count, valuation parity + Legendre), starting
`y0 = 0, ±3, ±6, ±9, 11, 12, ...`. Point span 0/2 therefore
means every accepted candidate's row was zero (first row
must increase rank from 0 unless it is the zero row), i.e.

  `<a_j, beta_{y0}>_3 = 1` for all 18 ambient gens `a_j`
  and all tried point betas at v=3,

including `y0=0`, `beta = -1/z` (the D0 class). Two readings:

(a) **Ambient image at v=3 is contained in `Im δ_3`**
    (= its own orthogonal complement, maximal isotropic in
    `ker N_3`, dim 2). Then point rows at v=3 are genuinely
    zero functionals on the ambient space: the v=3 local
    condition imposes nothing beyond ambient+norm, and the
    two "rows" at v=3 should not exist as independent
    conditions. But then the dimension table (pipeline §5)
    overcounts: total independent conditions would be
    5 + 6 + 0 + 2 + 3 = 16 minus reciprocity = 15, still
    not 17 — so (a) alone cannot explain rank 14 either;
    it would mean expected rank 17 was wrong *and* one
    further dependence exists. Check: rank of ambient
    coord matrix at v=3 (`fastCoordGens[2]`, 6×18) and
    whether its column span is isotropic / contained in
    point-beta span. Note ambient gens include S-prime
    generators above 3 with odd valuation at one component
    (a8, a9, a10), whose local classes have odd valuation
    parity — containment in `Im δ_3 ⊂ ker N_3` would force
    specific norm/valuation relations; verify, don't assume.

(b) **Pairing/coords at v=3 are degenerate.** `coordOdd`
    unit coordinate is `(1 - kronecker(lift(norm(r)), p))/2`.
    This is the correct residue-field Legendre symbol
    (`norm(r)^{(p-1)/2} = r^{(p^f-1)/2}`), including even
    `f` — not the bug. But Gram calibration
    (`oddPrimeSetup`) only spot-checks via accepted point
    betas, and at v=3 **no point beta was ever accepted**,
    so v=3 has no `fast spot-check OK` line (v=2, 17, P do).
    A wrong uniformiser/Gram block at the f=6 primes above
    3 would produce exactly this signature: all point rows
    zero or dependent, iso completion filling span with
    meaningless rows. Discriminator: direct `nfhilbert`
    row for `y0=0` beta at v=3 vs `rowFast` row, entry by
    entry (18 symbols, one-off diagnostic, not per-candidate).

Reading (b) must be excluded before (a) is believed.

## 4. Where the three excess dependencies most likely sit

Ranked hypotheses, testable from one diagnostic rerun
printing block-cumulative ranks (norm → +v2 → +v3 → +v17
→ +P), left kernel basis (4 vectors, labelled by row
provenance), ker basis, and per-place ambient coord ranks.
The exporter already prints `cumrank` per row and `M`
(added after fast8; fast9 log shows a rerun in progress
that had not reached M at last check):

1. **v=3 block contributes 0–1, not 2** (iso rows in span
   of norm+v2, or zero/degenerate pairing per §3b).
   Predicted cumrank: 5, 11, 11–12, ...
2. **One v=2 iso row is globally dependent** (in span of
   norm + point rows + other places), the other two
   genuine. Reciprocity accounts for one dependence among
   genuine rows; iso rows have no reciprocity protection.
3. **Norm-row overlap**: a norm row (sign or v_p) equals a
   combination of local rows. For rational `c`,
   `prod_{P|v}(alpha,c)_P = (N alpha, c)_v`, so norm
   functionals are pairings against rational betas summed
   over places; if iso betas at some place happen to
   reproduce a rational-constant functional, that norm row
   becomes dependent. This is a mechanism for (1)/(2),
   not a separate count.
4. Genuine dim Sel = 4 (brief dim 1 wrong): only after
   1–3 excluded, i.e. all 13 local rows proved genuine
   (point/divisor witnesses, v=3 spot-check vs nfhilbert)
   and `d0 ∈ ker M` verified. Pipeline §6 diagnosis table
   already names this branch; do not enter it on iso rows.

## 5. Required diagnostics before next production claim

In one serialized rerun (fast path, ~15 s to M in fast8):

- Block cumranks and left-kernel basis with row labels
  (norm sign/2/3/17/P; local place + point-y0/iso tag).
- Ker basis (4 vectors) and `M*d0` (move the d0 assert
  before the rank assert so it is always reported).
- Per-place: rank of `fastCoordGens[vi]`; rank of point
  rows alone; rank of iso rows alone; overlap dims.
- v=3: direct nfhilbert row vs rowFast for y0=0 and y0=3
  betas (full 18 entries, not 3-entry spot-check).
- Acceptance unchanged: rank 17, ker `<d0>`, spans 6/2/2/3
  with every row's beta proved in Im δ_v. Iso rows without
  such proof downgrade the export flag; they do not count
  toward B2a.

## Friction footer

- Trouble: within-place span targets (6/2/2/3) were read as
  progress toward global rank 17, but span is measured
  per-place against itself; cross-block overlap and iso-row
  validity were invisible in the log. Five of thirteen rows
  changed provenance (point → iso) without the acceptance
  criteria changing.
- Rule: exporter logs block-cumulative rank + row
  provenance (point witness vs iso) at every place, and
  acceptance states how many rows are witness-backed;
  iso-completed rows are labelled ALGEBRAIC and never
  silently counted as local-condition witnesses. A place
  with point span 0 triggers a direct-nfhilbert row check
  before iso completion is allowed to fill it.
- Expected effect: rank deficits localise to a named block
  in the same log that reports them; no further CAS slot
  spent distinguishing span-met from conditions-proved.
