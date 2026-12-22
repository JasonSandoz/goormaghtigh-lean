# lane116 — Coleman fused emission audit: 1 Lean defect + binding defects found & fixed in scope copy (UNCHECKED)

Head `7a4d9f3`, lane115 uncommitted. Scope only
`drafts/lane116_coleman*`; no git, no local Lean, no dispatch
(target not on pushed ref, see below). Ceiling whole: H2 OPEN,
`true_ann=0`, promotions=0, t8 not closed, labels 11/11
presence only (rows 87–97 OPEN, row 98 owed), fused Lean
UNCHECKED, nothing uploadable. **No promotion claim.**

Artefacts: `lane116_coleman.py` (lane115 copy + fixes below),
`lane116_coleman_fused.lean.txt` (378 lines, sha256
`cdf94c94…ae51b`, emit + `--check` byte-identical EXIT:0;
`--finite-only --check` vs banked finite EXIT:0, finite body
byte-unchanged), `lane116_coleman_verify.py` 74/74 EXIT:0
(lane115 verifier still 47/47 on its own artefacts).

## Defects found in lane115, fixed in lane116 copy

1. **Lean compile defect (assembly proof).** `hfact` was proved
   by `rw [← hshape]; ring`, but after `rw [hvan] at hshape`
   the RHS of `hshape` is not syntactically present in the
   factored goal `y * (c1 + y*K + 3*K') = 0`, so the rewrite
   cannot fire. Fixed: `calc` through the unfolded shape
   expression (`ring` step, then `hshape.symm`).
2. **alpha0-unit not bound to the alpha row.** Finite
   `alpha0_unit : ¬3∣1` is a literal; mutating
   `alphaFull8[0]` 1→3 would not fail it (only the ortho dot,
   shift 22059 mod 3^10), contradicting its doc comment and
   exec mutation 5's stated binding. Finite body left
   byte-identical (no Check A re-owed); fused layer adds
   `alpha0_unit_bound` (`alphaFull8.head? = some 1 ∧
   alphaHol8.head? = some 1 ∧ ¬3∣1`, decide+kernel) and the
   `p0_gate_t8` field + `p0_gate_t8_finite` now carry the
   `alphaFull8.head? = some 1` conjunct.
3. **Labels/decisions unbound.** Six label fields are arbitrary
   `Prop` parameters (instantiable with an empty/trivial Prop
   outside this file; the scan cannot see it) and the five
   decisions appeared nowhere. Fix within shape: emission now
   carries `labelDigests8`, sha256 of all 11 adopted
   label/decision texts computed at emit time from
   `MAIN_LABELS`/`MAIN_DECISIONS`, verifier recomputes 11/11.
   Prose still not embedded (forbidden substrings); discharge
   still owed — digest binds provenance, not truth.
4. **Import scan evadable.** Line-exact `import Mathlib` check
   passed `import Mathlib -- x` / trailing space. Tightened:
   every import line must be exactly
   `import Mathlib.Tactic.Ring` or
   `import Mathlib.Tactic.Linarith`. Finite-mode scan unchanged.
5. **cond2 extraction self-agreeing.** Generator and lane115
   verifier both split bridge blocks at the first blank line,
   so a truncated block would verify against itself. Generator
   now guards bracket balance, theorem proof presence, and
   non-indented boundary; lane116 verifier extracts
   independently by next-top-level-declaration and confirms
   each of the 9 blocks unique in bridge + byte-present in
   fused. (No actual truncation: all 9 were complete.)
6. **Consumption honesty (documented, not fake-fixed).**
   `no_slice_point8_of_fused` consumes ONLY
   `annihilator_vanishes_of_stoll_t8` + `series_shape`
   (+ `hy2000`/`hmod`). Label fields, `p0_gate_t8`,
   `tail_beats`, `cond2_t8/excluded`, ortho shadow are
   provenance/gate records, not consumed; `series_shape`
   already assumes unit `c1` and the `(y*3)*K'` tail that the
   alpha0-unit polygon gate is meant to justify, so gateE/alpha0
   mutations cannot break the corollary, only finite/gate
   theorems. Now stated in emitted header + fused body;
   verifier asserts the non-consumption so a future change
   must update the docs. `value`/`coeffValRaw` remain
   uninterpreted parameters — nothing ties them to
   `alphaFull8`/`d0LogRow8` or actual coefficients; that
   binding is the labelled discharge / package layer, a main
   decision, not silently claimed here. `SlicePoint8` doc now
   explicit: `x : Nat`, no disk/centre field (c1 sign lives in
   labelled `series_shape`), `CurveSolA3 8` wiring separate.
   `fused_numerals` now references `rKnown8` instead of a bare
   literal 1.

## Polygon gate / alpha0-unit audit

Consistent with the adopted decision (`p0_gate_field_name`):
alpha0-unit disjunct only, c_e Newton polygon not computed and
not claimed, no j0 constructor/claim. That is by decision, not
a defect — but note defect 6: in the Lean shape the gate does
not justify `series_shape`; the implication gate⇒shape is
inside the labelled fields. Whether the alpha0-unit disjunct
mathematically suffices is label theory, not verified here.

## Residual Lean risks (unchecked, for Check B)

`omega` on `(3:Int)∣(y:Int)` from `y%12=0` and on Nat→Int cast
goals; `decide +kernel` on `¬3∣(-1)` and the new head?
conjunction; `coeffVal8_one … := rfl`; `mul_eq_zero` availability
under Ring/Linarith imports only; cond2 `decide +kernel` kernel
cost (same statements banked in bridge). Any failure =
fix-or-STOP at this shape, regenerate, never hand-edit output.

## GHA check dispatch: prepared, NOT-RUN

Not dispatched: lane116 artefacts are uncommitted and not on
the pushed ref (`7a4d9f3`); dispatching now would guard-refuse
or check wrong bytes. Post-commit sequence for main (under
Jason's commit/push approval): apply lane116 diff to
`gen_t8_promotion.py`, emit canonical target, commit+push, then

```
python3 drafts/gen_t8_promotion.py --out drafts/h2_coleman_t8_promotion.lean
python3 drafts/gen_t8_promotion.py --check --out drafts/h2_coleman_t8_promotion.lean
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/h2_coleman_t8_promotion.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log shows target + pushed head + `EXIT:0`
(lean kind emits no RESULT line; do not quote one). Finite
body unchanged from lane115, so Check A is owed only if main
has no banked finite Lean check at these bytes — if none,
dispatch `drafts/h2_coleman_t8_finite.lean` first, same form.
Only on Check B EXIT:0: axioms scratch (`#print axioms`, not in
emitted file) + exec §4.2 mutations 1–6 (+ gateE/vKnownDim/
deltaR/sign-swap), each target committed before its dispatch.

RESULT lane116_coleman audit_of=lane115 defects_found=6 defects_fixed_in_scope_copy=6 lean_defect_hfact_rw=1 alpha0_bound=1 label_digests=11/11 import_scan_tightened=1 cond2_indep_extract=9/9 consumption_documented=1 fused_lines=378 fused_sha256=cdf94c94 emit_check=OK finite_check=OK verify=74/74 gha_dispatch=NOT-RUN_target_not_on_pushed_ref lean_checked=0 package_terms=0 row98_owed=1 true_ann=0 promotions=0 closes=0 EXIT:0

## Friction footer
- Trouble: lane115 verifier shared the generator's extraction
  split, so its 47/47 could not catch truncation; likewise its
  alpha0 mutation check was arithmetic on the literal, not on
  the row. Rule: verifier extraction/mutation must be
  independent of the generator mechanism it checks. Measure:
  lane116 verifier 74/74 with next-decl extraction + head
  mutation arithmetic.
- Trouble: decorative-but-load-bearing-looking fields
  (gate/tail/labels) invite quoting the corollary as if the
  gate were consumed. Rule: every fused emission states its
  consumption set in the header; verifier asserts it.
- Guessed: calc fix compiles (no Lean run), omega dvd/cast
  behaviour, digest table acceptable to main as label binding.
  Not verified: Lean, label mathematics, alpha0-disjunct
  sufficiency, package layer, row 98.
