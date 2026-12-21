# swarm99 — Coleman t8 `vKnownDim` basis+jet artefact: RESULT

Spec: `drafts/swarm97_coleman_t8_vknown_basis_spec.md` ONLY.
Scope obeyed: no git/Lean/heavy/GHA; light python3 only.

**Ceiling unchanged: `true_ann = 0`, `delta_paid = 0`.** Stage-1
D0-only row; promotion owed; t8 not closed; H2 open. This artefact
discharges at most the data half of C1 `full_basis` /
`jet_rank_computed`, modulo the swarm97 §2 identification label
(exported ℓ is a mod-3^10 shadow of the exact log row; exported =
3^1·true, common scalar cancels; shadow=exact identification owed
once at swarm96 `LogKernel`/`KnownPointC0`, not proved here).

## Landed

- `drafts/gen_t8_vknown_basis.py` — reads only
  `drafts/coleman_t8_p3_logD0_export_v2.json`; refuse-to-emit
  asserts all fire before any write (source sha256, t/p/genus/
  basis/gate_disks/prec pins, ℓ + valuation table, unique pivot,
  per-coefficient integrality, per-row residual, deleted-column
  minor = I₆, jet formula + rank, side conditions); `--check`
  regenerates in memory, byte-identical or exit nonzero; sorted
  keys, fixed formatting, no network/Sage/PARI/randomness.
  §1 definition + §3 jet convention (c₁ = ±a₀) recorded in the
  artefact `definition`/`jet_definition` header fields as ratified
  via parent brief swarm99 (swarm97 §6 item 1 — main to confirm
  that recording counts as its ratification).
- `drafts/coleman_t8_vknown_basis_v1.json` — schema
  `coleman_vknown/v1`, exactly the 27 fields of swarm97 §4, no
  alpha row / cond2 fields / m. sha256
  `3cd522e1d0ba949a9cd2db57af0dc949d9cf0fb9f75bc2f072308068020b1d8c`,
  4250 bytes. Source sha256
  `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`
  (= swarm97 §2 pin).

## Numbers (generator-derived, never hand-typed)

- ℓ = `[40554, 34263, 33471, 34884, 1944, 19251, 12744]`,
  valuations `[3, 6, 2, 3, 5, 3, 3]`, unique pivot j\* = 2.
- Basis order `[0, 1, 3, 4, 5, 6]`, b_j = e_j − (ℓ_j/ℓ₂)e₂,
  integral, column-2 reps mod 3^8 (`coeff_prec = 8`):
  `[[1,0,4254,0,0,0,0], [0,1,4293,0,0,0,0], [0,0,1248,1,0,0,0],
  [0,0,1593,0,1,0,0], [0,0,4020,0,0,1,0], [0,0,1695,0,0,0,1]]`.
  Per-row residuals b_j·ℓ_exported mod 3^10: `[0,0,0,0,0,0]`.
- **`vKnownDim = 6`** (= g − rKnown; `hvKnown 6<=7`, promotion
  `1+2<6`). Deleted-column-2 minor = I₆; completeness sentence in
  `rank_certificate`.
- Jet rows from formula c₁ = ±a₀: `known_y0_W1: [1,0,0,0,0,0]`,
  `known_y0_W-1: [-1,0,0,0,0,0]`; **`jetRank = 1`** at both disks
  (`hjet 1<=1`). Not the Stage-1 `alpha0_hol_pass_rows = 1`
  statistic; named gate row ∉ V_known (dot 40554), alpha0 gate is
  C2, not this artefact.

## Run log (RESULT / EXIT)

```
EMITTED coleman_t8_vknown_basis_v1.json sha256=3cd522e1...020b1d8c bytes=4250
{"ell_valuations": [3,6,2,3,5,3,3], "jetRank": 1, "pivot": 2,
 "residuals_mod_3^10": [0,0,0,0,0,0], "vKnownDim": 6, ...}
EXIT:0
CHECK PASS byte-identical sha256=3cd522e1...020b1d8c
CHECK_EXIT:0
```

Independent validator (swarm97 §6 item 3; separate code path,
exact-rational recomputation, no generator import; scratch copy
`/tmp/swarm99_validator.py`, not landed — task scope was the three
files above; main may land it per the
`coleman_t8_p3_validator.py` pattern):

```
RECOMPUTE_PASS valuations/pivot/basis/jet/dim all match
VALIDATOR_PASS sha pinned
VALIDATOR_EXIT:0
```

## Mutations (swarm97 §6 item 4; scratch copies, originals unchanged)

Harness `/tmp/swarm99_mutations.py`, each mutation through the
independent validator as a subprocess. 19/19 as expected,
MUTATIONS_EXIT:0; original shas unchanged after the run.

- baseline: MUT_EXIT:0 (RECOMPUTE_PASS + VALIDATOR_PASS)
- pivot 2→0: MUT_EXIT:1 (claimed pivot 0 non-integral coefficients)
- ℓ₂ 33471→33472: MUT_EXIT:1 (valuation table [3,6,0,3,5,3,3])
- ℓ₂→0: MUT_EXIT:1 (valuation table [3,6,None,3,5,3,3]; the
  "ℓ = 0, dim 7" trap caught, not accommodated)
- drop b₆ (dim 5): MUT_EXIT:1 (basis shape/completeness, despite
  3 < 5)
- add seventh row e₂: MUT_EXIT:1 (shape/completeness;
  e₂·ℓ = 33471 ≢ 0 also holds)
- `kernel_basis_hol_mod` first 6: MUT_EXIT:1 (row 0 orthogonality
  dot=40554 mod 3^10)
- `kernel_basis_hol_mod` all 13: MUT_EXIT:1 (shape/completeness)
- named row alphaHol8 as basis row: MUT_EXIT:1 (orthogonality
  dot=40554)
- vKnownDim 6→13 / 6→7 / 6→3: MUT_EXIT:1 each (recomputed 6)
- jet sign swap between disks: MUT_EXIT:1 (formula recomputation)
- jet rows → all zeros: MUT_EXIT:1 (formula recomputation)
- jetRank 1→0 / 1→2: MUT_EXIT:1 each (recomputed 1)
- basis_factor reapplied to ℓ before construction: MUT_EXIT:1
  (row 0 orthogonality dot=15876 mod 3^10 vs unmodified source)
- coeff_prec 8→10: MUT_EXIT:1 (recomputed 8)
- `D0_log_scaling_exponent` 1→2 (scratch source): MUT_EXIT:1 with
  both halves — RECOMPUTE_PASS (common scalar cancels) +
  SHA_FAIL (source sha ≠ pin). Scaling is a label, not data.

## Labels (travel whole, swarm97 §5)

Stage-1 D0-only until cond2/Route-B promotion · V_known = H⁰
annihilator of known class D0 only (not of J(Q); true annihilator
is a labelled-theory codimension-≤2 subspace, not computed here) ·
vKnownDim = 6 = g − rKnown under the §1 definition and §2
identification label · coeff_prec 8, residual mod 3^10, source
prec 10/guard 15 not borrowed · basis integral, pivot j\* = 2 ·
jetRank = 1 per disk, c₁ = ±a₀ convention as header states ·
named gate row ∉ V_known holomorphically (dot 40554), alpha0 gate
is C2, not this artefact · slice y ≡ 0 mod 12, disks known_y0_W±1
only · unconditional ambient (certify = 1) lends nothing ·
`true_ann = 0`, `delta_paid = 0`.

## Owed / not done in this slot

- swarm97 §6 item 6 docs (STATUS/plan/README/OBLIGATIONS/agents.md
  t8/C1 row): not touched — task scope was the three files above;
  main to supersede in place same turn as integration.
- Validator + mutation harness live in /tmp only (scope); landing
  them durably is main's call.
- swarm96 §6 items 1–6 still owed entire before either ceiling
  number moves (m pin, label text, fused emission, serialized
  Lean check, axiom gate, package mutations). Nothing
  committed/pushed/submitted.

RESULT: PASS — generator + artefact landed, --check byte-identical,
validator EXIT:0, mutations 19/19, vKnownDim=6, jetRank=1,
true_ann=0, delta_paid=0.
EXIT:0

Friction footer:
- Trouble: validator first fired ℓ₂ mutations on artefact/source
  ell-mismatch rather than the spec-named valuation/pivot-unit
  assert — a must-fail for the wrong reason would have hidden a
  missing trap check; also §6.3/§6.4 validator+mutations have no
  landed home within a 3-file brief, so they sit in /tmp.
- Rule: order validator asserts so the spec-named trap fires first
  (valuation table before cross-file equality), quote the firing
  assert per mutation, and briefs for spec'd artefacts should name
  a landed path for validator/harness or accept /tmp + quoted log.
- Status: artefact landed and checked as above; blockers are main
  ratification confirmation, docs supersession, and swarm96 §6
  remainder; `true_ann = 0`, `delta_paid = 0`, closes no curve.
