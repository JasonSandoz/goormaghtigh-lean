# swarm116 lane 3 — Coleman t8 labels: adoption prep (audit only)

Date: 2026-12-21. Light read-only audit; this note is the only write.
No gen-file edit, git, Lean, GHA, or CAS. H2 OPEN, `true_ann=0`,
promotions=0, t8 not closed. Nothing here adopts a label: adoption
is main's act, and until it happens every text below is a proposal.

## 1. Verified current state (re-measured this slot)

- HEAD `850d710`. `drafts/gen_t8_promotion.py` (sha256
  `5acbd8f1…117b`, 668 lines) lines **150–164** hold exactly 11
  `None`s (AST-verified): `MAIN_LABELS` 150–157 = `L1, L3, S1a, S1b,
  S1c, shape` (6); `MAIN_DECISIONS` 158–164 =
  `b1_b2_disposition, fused_field_name_statement,
  p0_gate_field_name, build_mechanism, lead_spec_source` (5).
- Light check run read-only (`PYTHONDONTWRITEBYTECODE=1 python3
  drafts/coleman_t8_promotion.py`), EXIT:0:
  `RESULT coleman_t8_promotion t=8 gate=alpha0-unit alpha0_hol_mod3=1
  kernel_dim=13 gate_pass_rows=1 ortho_mod_3pow10=1 s=3 cond1=1
  cond2=1 pi2=1 unconditional=1 isoUsed=0
  promoted_slice_modulo_theory=1 lean_fused_ready=0
  labels_missing=11`, ceiling line as printed (slice-true-Ann modulo
  labelled theory; closes no curve/leaf; nothing uploadable).
- How the flip is computed (`drafts/coleman_t8_promotion.py`):
  `missing_main_labels()` (AST, no import) counts `None` values in
  the two dicts; `lean_fused_ready = not missing`. So filling all 11
  with non-`None` values flips `lean_fused_ready=1
  labels_missing=0` mechanically — the RESULT measures presence,
  not correctness of the texts. Main review is the real gate.

## 2. The 11 texts: source and exact insertion point

Source: `drafts/swarm110_coleman_labels_draft.md` (sha256
`4c4d13c7…24f0`) §1, paste block lines **41–214** (fence 40/215),
decision marks §2 lines 217–294. Verified this slot: the block
compiles, defines exactly the 11 keys above in the same order, every
value a non-empty string (lengths 424–1233 chars). Insertion:
replace `gen_t8_promotion.py:150–164` wholesale with lines 41–214
of the draft (174 lines replacing 15; everything below shifts +159).

| # | Key | Draft §2 decision | Edit-both-or-neither partner |
|---|-----|-------------------|------------------------------|
| 1 | `L1` | single full label (L1-A) | coordinate fix, §3 below |
| 2 | `L3` | separate full label (L3-A) | — |
| 3 | `S1a` | full text, dispositions named inline | `b1_b2_disposition` |
| 4 | `S1b` | single label, tag `q_computed`, N=1280/1290 inside | — |
| 5 | `S1c` | saturation+vanishing both labelled (S1c-A) | `fused_field_name_statement` (F-stmt-1) |
| 6 | `shape` | full C2/C3 pins, C3 shrink-to-lemma preferred | `lead_spec_source` |
| 7 | `b1_b2_disposition` | B1 not-owed + B2a absorbed + B2b/B3 N/A-this-leaf | `S1a` |
| 8 | `fused_field_name_statement` | `annihilator_vanishes_of_stoll_t8`, F-stmt-1 | `S1c` |
| 9 | `p0_gate_field_name` | `p0_gate_t8`, α₀-unit disjunct, own OBLIGATIONS row | `shape` (a₀=1 normalisation) |
| 10 | `build_mechanism` | standalone copy, no cross-file import | — |
| 11 | `lead_spec_source` | BranchA p3 bridge `lead_spec` | `shape` |

`lead_spec` verify-at-adoption check (draft decision 11) done this
slot: `h2_coleman_branchA_p3_bridge.lean:235–241` still reads
per-disk `∃ r, … getD 0 = 0 ∧ ¬ 3 ∣ getD 1` for
`zeroZero ∨ zeroNegOne` — matches the pasted text's claim
(c₀=0, ¬3∣c₁; exact signs ±1 are the theory pin in `shape`).

## 3. One required edit before verbatim paste: L1 coordinates

`drafts/swarm110_coleman_rknown.md` (sha256 `4a74d2eb…baac`) §2
flags that L1's `D0 = [(0,1) - infinity]` is the Coleman `(y,W)`
centre; read in desk `(x,y)` coordinates that is a different,
wrong divisor (desk form `[(0,0) − ∞]`, i.e. `[(1,0) − ∞]` for
`X=2x+1`). Main should spell the coordinate system in L1 at
adoption rather than paste verbatim. This is the only internal
inconsistency found between the label draft and the rKnown sheet;
S1c's non-torsion assumption and rKnown's `ℓ≠0` form are
consistent provided rKnown is not cited *from* S1c (circular,
rKnown §2).

## 4. rKnown fold-in: what goes where

Source: `swarm110_coleman_rknown.md` §3 — citation text lines
108–132, OBLIGATIONS row lines 137–145. Disposition: folded, no
separate `rank_ge_one` field; content carried by LogKernel
identification + C1 promotion labels; bare `D0≠0` insufficient
(torsion), S1c circular. Insertion-point caveat: the citation's
stated home is the fused emission's discharge header, which does
not exist until lane 4 implements `emit_fused()`. So in the lane-3
edit main can only (a) add the OBLIGATIONS row and (b) record the
adoption (dated line naming rKnown §3 as adopted, to be pasted
into the header at emission). Quoting rKnown as "folded into the
header" before lane 4 would be a misquote. Also foldable same
edit: coeffVal dummy-0 labelling (swarm112 §1 gate-2 remainder
(ii)) — same header caveat.

## 5. OBLIGATIONS rows owed

Grep this slot: `OBLIGATIONS.md` contains **no** row yet for
`rKnown`, `annihilator_vanishes_of_stoll_t8`, `p0_gate_t8`, or any
of the 11 keys. Owed at adoption: one row per labelled field,
cited by name in the fused field doc comment (swarm110 adoption
protocol step 2), plus the rKnown row (§4) and `p0_gate_t8`'s own
row (inside its pasted text). Ambiguity main must resolve in the
edit: whether `build_mechanism`/`lead_spec_source` (decisions, not
theory fields) get rows or are recorded as decisions only — the
sheets say "per labelled field" without enumerating. Exact
insertion point in OBLIGATIONS.md is main's choice; no anchor is
pre-registered in the sheets.

## 6. Traps the flip does not clear (evidence still owed after)

1. **`emit_fused()` still refuses unconditionally.**
   `gen_t8_promotion.py:543–564`: after computing `missing`, it
   calls `refuse("fused-not-staffed", …)` with no branch on
   `missing` being empty. Filling the 11 changes the refusal
   message to an empty owed list; it does not emit. Implementation
   is lane 4, gated on this flip.
2. **Selftest goes stale-red.** `coleman_t8_promotion.py:276–277`
   asserts `lean_not_ready_labels` (`not lean_fused_ready and
   len(missing) >= 1`); after adoption `--selftest` fails by
   design. Header lines 14/19/40–42 ("entries set to None",
   `lean_fused_ready=0`) likewise go stale. Updating those is part
   of the adoption edit or its immediate follow-up — a red
   selftest after the flip is expected-stale, not a regression,
   but must not be left quotable either way.
3. **Adoption record.** A dated, grep-able line (STATUS or the
   generator header) stating adopt/edit/STOP per label, the L1
   coordinate fix, and the rKnown disposition. Without it the
   pasted texts remain proposals that happen to sit in the file.
4. **Re-run evidence:** light check RESULT flipping to
   `lean_fused_ready=1 labels_missing=0` with pins unchanged
   (the 18 PINS in gen lines 77–114 do not include the generator
   itself, so the paste cannot drift a pin; `verify_pins` runs
   only on generator invocation, lane 4). Any label judged
   unstatable gets a dated STOP naming it, not a paraphrase
   (swarm112 step A kill criterion).
5. Ceiling after a clean flip, whole: `labels_missing=0` and
   nothing else moves — `true_ann=0`, promotions=0, slice y≡0
   mod 12, shadow c=19980 mod 3¹⁰ only, t8 not closed, H2 open,
   nothing uploadable. Fused emission, serialized Lean check,
   axioms, mutations remain lane 4 in order.

## Friction footer

- Trouble: three artefacts describe the same gate with three
  different failure modes (generator refuses unconditionally,
  promotion check flips mechanically on presence, selftest
  asserts not-ready), so "labels adopted" can simultaneously read
  as ready, refused, and red depending on which is quoted. Rule:
  the adoption edit names all three in one commit-sized step —
  paste + RESULT flip quoted + selftest/header updated or
  explicitly dated-stale; measure = next RESULT quoting
  `labels_missing` also quotes selftest state.
- Trouble: rKnown/coeffVal "fold into the discharge header" was
  scheduled into lane 3, but the header is a lane-4 artefact that
  does not exist yet, so the fold-in as written is unexecutable
  in lane 3. Rule: fold-in instructions name an existing file and
  line anchor, or are recorded as adoption-now/paste-at-emission
  with the OBLIGATIONS row as the lane-3 artefact.
- Guessed: nothing numeric. Measured: AST key/None count, paste
  block compile + key/length check, light-check RESULT EXIT:0,
  lead_spec statement, OBLIGATIONS grep (empty), emit_fused and
  selftest source. Not verified: mathematical correctness of the
  11 texts (main's review is the gate; this audit checked
  consistency, keys, and insertion points only).
