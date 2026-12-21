# swarm95 replacement — t8 C2/C3 promotion pair, first-instance plan

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN.
Inputs: `drafts/swarm95_c2_discharge_spec.md` (governing spec,
esp. §§2–6), `drafts/coleman_t8_p3_gate_audit.md`,
`drafts/t8_promotion_queue_exact.md`. Values below are inherited
from those sheets; anything they leave to main is named as a
pin owed, not guessed here.

## 1. The instance, in one sentence (spec §4)

First instance owed = one concrete `SeriesShapeTail` (C2) +
`DiskSpec` (C3) pair at **t = 8, p = 3** (3 ∤ 8, Branch A),
row `alpha` of length `2 * (8 - 1) = 14` — the C1 row of the
same name, same row not merely same length —
`gateKind = alpha0Unit` on the `alpha0_hol_mod3 = 1` shape,
with `prec`, `truncLen`, `tailExp`, disk enumeration,
parameter, and row export pinned by main before dispatch, and
`Shape`/`Gate`/`CentreMatches`/`NotInfinity` concretely
defined (spec §3). The two halves share `t, p, Disk, slice,
diskOf, param` literally; a C2 on one disk assignment plus a
C3 on another is two partials, not a pair. Explicitly not
this instance: the p = 5 multi-disk same-row family (second,
not pilot), any j0-only or `alpha_j`-pattern gate (refuted /
insufficient — `GateKind` has no j0 constructor by design),
and any empty-slice or `True`-proposition term.

Inherited t8 pins (inputs, not discharge): Stage-1 row
`coleman_t8_p3_logD0_export_v2.json`, gate
`alpha0_hol_mod3=1`, export precision prec 10 / guard 15,
stable; cond2 prod PASS + verifier `ok=1`; label
unconditional (bnfcertify=1 class); finite layer already
emitted and checked, full promotion not started. Dimension
guard: Stage-1 `kernel_dim = 2g-1 = 13` (D0-log) ≠ Selmer
`kerDim = 3`; dimension counting never yields a gate row.
None of these pins is itself a C2/C3 field proof: a unit
leading coefficient, a disk table, a verifier PASS, and
cond2 production each pay only their named input part.

## 2. Identification sub-debts (the actual work)

Ordered; each fails independently, partial credit named
field by field. Until the identification lemmas bank, the
instance is labelled conditional/partial — a term over
abstract propositions is not the first instance.

### 2.1 Row identity and provenance (before any field)
- `alpha_length : alpha.length = 14`, and identity with the
  C1 row of the same name proved/named, not inferred from
  length. Row export pinned by artefact + sha256 in the
  discharge file header; generator-transcribed, no
  hand-copied row tables into Lean, byte-identical
  regeneration.
- Basis-factor / pivot audit of the landed row, and the
  exact-lift identification `α = ω₀ + c·ω₁₃`,
  `c ≡ 19980 (mod 3^10)`, if the true-Ann route is claimed
  (§4). Single-row fused certificate: no vacuous log fill,
  no two-row rank substitution.
- Provenance label stated in the claim sentence: Stage-1
  export vs true-annihilator, `isoUsed`, GRH/certify status
  of the C1 membership partner (t8: unconditional ambient).
  C2/C3 carry no GRH/B1/B2 debt themselves; the label is a
  property of the discharge and its C1 partner.

### 2.2 C2 — `SeriesShapeTail` at t8, p = 3
0. Bookkeeping proved, not assumed: `ht : 3 ≤ 8`,
   `hp : 2 ≤ 3` plus primality of 3 as named finite data,
   `alpha_length` (§2.1), `truncLen_ge : 2 ≤ truncLen`,
   `coeffs_length` at every disk. `prec` and `gateKind`
   occur in no field: tie `prec` to the coefficient/tail
   precision actually proved (export prec 10 / guard 15 is
   the candidate input, not automatically the structure's
   `prec` — main pins the relation) and `gateKind` to the
   gate actually proved, or both are decoration.
1. `shape : Shape` — concrete named definition, proved:
   integral coefficients in the pinned model / coordinate
   order / row normalisation at `prec`, basis and unit
   factor pinned, row → coefficients derivation pinned by
   artefact. An unnamed-basis coefficient list is not
   shape; `Shape = True` is a defect (spec §3).
2. `gate : Gate` at `gateKind = alpha0Unit` — concrete
   definition mentioning `coeffs`/`gateKind`, proved:
   leading coefficient a 3-adic unit after the pinned
   normalisation, i.e. the `alpha0_hol_mod3 = 1` datum
   identified with `coeffs`' leading term on the assigned
   disk, in the same normalisation as shape and tail.
   The finite gate row alone does not pay this: the
   identification of the exported `alpha0_hol` value with
   the structure's `coeffs` is the sub-debt. No silent
   weakening to j0, no nominal-valuation dominance quote.
3. `value_id` — `value s` pinned before discharge as the
   integer the C1 finite layer consumes, and proved equal
   to truncated series + tail on the assigned disk at the
   pinned parameter for every slice point. `value` defined
   as the truncated evaluation is §3 vacuity.
4. `tail_bound` — remainder beyond `truncLen` divisible by
   `3 ^ tailExp`, exact `tailExp ≥ 1` named (main pins;
   not in the input sheets — do not invent), proved for
   the actual Coleman remainder at `prec` with the
   `prec`/`truncLen`/`tailExp` relation shown. This is the
   field that stops unseen coefficients cancelling the
   unit lead: truncated list + unit lead + no tail bound
   = Stage-1 data, not C2. No numeral shopping: exponents
   fixed before, not fitted to whatever the export
   satisfies.

### 2.3 C3 — `DiskSpec` at t8, p = 3
1. `ht`, `hp` + primality as in §2.2.0.
2. `centre_matches` — reduction mod 3 defined (model,
   centre list, affine disks vs infinity disk distinct)
   and every slice point proved to reduce to the centre of
   its assigned disk, with the `#C(F_3)` checksum behind
   the enumeration. Reconciliation owed: the export's
   `gate_disks == ["known_y0_W1", "known_y0_W-1"]` are gate
   disks, not automatically the full residue-disk
   enumeration — main pins whether `Disk` is that pair or
   the full enumeration, and the checksum argument covers
   whichever is claimed. "No rational centre" is not
   "empty `Q_3` disk"; no disk dropped on that basis.
3. `not_infinity` — endgame slice points never assigned
   the infinity disk, proved separately (infinity has no
   affine centre to match).
4. `param_dvd : 3 ∣ param (diskOf s) s` on the slice, for
   the parameter pinned per disk by main (candidate shapes
   `y`, `y - y0`, `y - 2` per spec — the t8 choice is a pin
   owed, not stated in the inputs). A parameter chosen to
   make divisibility trivial is vacuity, not C3.
5. Slice coverage: `slice` is the actual endgame slice
   the consumer needs excluded, coverage argued not
   assumed; slice points tied to actual curve points
   (`CurvePoint` carries no curve equation — the discharge
   supplies the tie by name). Empty slice / `Disk = Unit`
   / constant `diskOf` / `param = tail = 0` jointly satisfy
   every field and are defects, not a discharge.

### 2.4 Cross-structure ties
Same `alpha` across any disks in the enumeration (row
identity is the consumer's `same_alpha` obligation);
`coeffs` tied to `alpha`, `value` tied to C1, normalisation
identical across shape/gate/tail. Nothing transfers in from
Branch B p = 3 or the p = 5 family, and nothing transfers
out to them.

## 3. Acceptance — RESULT/EXIT

Two different evidences, never conflated:

- **CAS/export inputs (only if main re-runs an export; the
  landed row needs no new slot by default).** Exporter
  RESULT line present — missing RESULT is failure
  regardless of exit code — of the exact form
  `RESULT exit=0 schema=coleman_d0/v2 t=8 p=3
  gate=alpha0_hol_mod3=1 kernel_dim=<n>
  alpha0_pass_rows=<k> prec=10 guard_prec=15 stable=1
  ortho=1 elapsed=<s>`, `EXIT:0`, `alpha0_pass_rows ≥ 1`;
  validator `--strict` `EXIT:0` with the PASS string
  (`FULL_STAGE1_EXPORT` shape — Stage-1 until membership
  promotion), `gate_disks`/`gate_status ==
  "PASS_ALPHA0_UNIT"`/`membership` contains `Stage-1`
  eyeball pins (validator gaps), sha256 in the same slot.
  Caps frozen: any re-export is one serialized CAS slot,
  cap 900s judgement (~30× t8's 29.08s anchor); expiry
  EXIT:124 / precision EXIT:4 = record + reprice, never
  silent extension (cap raises are Jason decisions).
  `gate=alpha0_hol_mod3=-1` / `alpha0_pass_rows=0`
  (NOT_CERTIFIED_FUNCTIONAL_ZERO) and `stable=0`
  (UNCERTIFIED_GUARD_DRIFT) route per the gate audit, not
  by switching prime or widening disks in-slot.
- **Lean discharge (the pair itself).** New file/target,
  not an edit rewriting the banked statement file
  (`drafts/theory_c2_disk.lean`, statement EXIT:0 run
  50855108386 at head `b78f8ee…`); if structures are
  imported/copied, the copy is diffed against that head
  and drift named. Pre-dispatch preflight greps verbatim:
  imports from closest checked sibling, no wholesale
  `import Mathlib`, zero `sorry|admit|axiom`, zero
  `native_decide|#print|set_option`, quotes comment-only,
  one namespace, friction footer, named head, sanity
  envelope stated before dispatch. Banking: slot.log
  `EXIT:0` at a named head is the evidence, never workflow
  conclusion; bank log + size + sha256 even on failure;
  no `RESULT` line is expected for lean kind — absence of
  RESULT is not failure and a RESULT-like line is not
  acceptance. Wall/RSS in the pre-stated envelope
  (statement file anchor: 1.26 s / ~1.70 GB; a
  near-instant tiny-RSS EXIT means wrong target/head — do
  not bank). Lean check serialized, main only.
- **Claim sentence** names, in one sentence: structure(s)
  (C2 / C3 / pair), t = 8, p = 3, `prec`/`truncLen`/
  `tailExp`, disk enumeration + assigned disk(s), row
  `alpha` (length 14) + export artefact/sha256, parameter,
  `gateKind = alpha0Unit`, sub-fields proved, concrete
  `Shape`/`Gate`/`CentreMatches`/`NotInfinity`
  definitions, Stage-1/true-Ann + GRH/`isoUsed`
  provenance, run id, head, sha256. Anything less is
  "statement elaborates" or "partial", never "C2/C3
  discharged at t8".

## 4. Ceilings — Stage-1 vs true-Ann

- This plan discharges nothing and moves no percentage.
  Quotable now, whole: "both halves landed, promotion
  owed" (Stage-1 row + cond2 on disk), i.e. "t8 Stage-1
  D0 row, α₀-unit gate PASS on known-pair disks,
  unconditional Selmer ambient (kerDim 3/5), prec 10/guard
  15 stable" — never "t8 closed", never true-Ann.
- A banked pair built on the Stage-1 row is labelled
  Stage-1 and must not be quoted as true-annihilator
  Coleman closure. True-Ann only when all five assembly
  parts close for t8 with labels stated (parts (i) Stage-1
  gate row and (iii) Stoll cond1/cond2 landed; promotion =
  (ii) + (iv) + (v): basis-factor/pivot audit, exact lift
  §2.1, theory labels S1a/S1b/S1c with B1/B2/C1/C2 values
  supplied by main, single-row fused certificate, Lean
  instantiation EXIT:0). Stage-1 exports, finite gate
  rows, disk tables, and verifier PASSes are inputs to a
  discharge, never a substitute for one.
- Even a banked t8 pair (Stage-1 or true-Ann) discharges
  C2+C3 at t8/p = 3/that disk/row/precision only: no
  transfer to other curves, primes, disks, rows, or the
  p = 5 family; slice ≠ global. It excludes no point by
  itself: exclusion additionally needs C1 vanishing
  (`value s = 0` at the same `value`/`alpha`), C3 centre
  match, and the gate arithmetic, each separately
  labelled; "curve closed" additionally needs bridge/LTS
  wiring outside this slot. Finite-data ceiling until
  wired: audited transcribed data not wired into the
  curve closes no curve.
- Until the pair banks, every C2/C3 consumer leaf stays
  conditional and quotes the structure + curve/prime/
  disk/row/`tailExp` it carries. A logged shape defect in
  this pilot reprices the later promotions before they
  start — that, or a banked pair, is the slot's exit;
  anything short leaves the ceiling exactly where it is.

Friction footer:
Trouble: t8 is the cleanest instance, so its landed halves
(Stage-1 row, `alpha0_hol_mod3=1`, cond2 PASS, checked
finite layer) invite quoting the promotion pair as nearly
done while zero C2/C3 instances exist, the structures are
vacuously inhabitable (`Shape = Gate = True`, empty slice,
`tailExp = 0`, `param = tail = 0`), gate disks invite
passing as the full disk enumeration, and export prec 10
invites passing as the structure's `prec` with `truncLen`/
`tailExp`/parameter silently filled from neighbouring
drafts. Rule: the pair is claimed only by the §3 one-
sentence form (t8, p = 3, alpha length 14, `alpha0Unit`,
pinned `prec`/`truncLen`/`tailExp`/disks/parameter/export,
concrete proposition definitions, Stage-1-vs-true-Ann
provenance) banked by slot.log EXIT:0 at a named head with
sha256; every pin the inputs leave open (`tailExp`,
`truncLen`, `Disk` vs gate disks, parameter, `prec` tie,
theory-label values) is named main-owed, never guessed,
and CAS RESULT evidence never substitutes for the Lean
EXIT:0 or vice versa. Measure: zero "t8 C2/C3 discharged /
true-Ann / closed" quotes without that sentence and
banking; zero banked instances failing spec §3 on audit;
zero pins in the discharge file without a named source.
