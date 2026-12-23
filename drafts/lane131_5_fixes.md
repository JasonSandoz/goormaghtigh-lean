# lane131_5 DEFECT FIXES (lane129_3 / lane127_8 / gamma x2)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only, fields unchanged,
promotions=0 — no verdict moves; all four defect groups are
proof-script/dispatch defects, not mathematics. Corrected code is in
`drafts/lane131_5_fixes.patch` (6 files, 27 edits, `git apply
--check` clean at head 58a1236); no other lane's files edited, no
commit, no local Lean/GHA this lane. Patched shards remain
Lean-UNCHECKED until coordinator applies + dispatches (cards
below). Mirror `lane131_5_fixes.py/.log` EXIT:0, 65/65 checks.**
Defect sources: lane130_2 harvest (GHA 51203996586 lane129_3 EXIT:1;
51204053167 lane129_8 dep lane127_8 EXIT:1), lane128_1 harvest
(51192373520 lane127_8 deps-stage), lane130_3 (gamma copies flagged).

## (a) lane129_3_delta.lean — EXIT:1, 4 reported errors + sorryAx

- `:209/:211 synthInstanceFailed` (root): `∫ x in Set.Ioi 0, …`
  needs the `MeasureSpace ℝ` (Lebesgue volume) instance for the μ
  autoparam; imports had Bochner.Set but no Lebesgue. Fix: add
  `import Mathlib.MeasureTheory.Measure.Lebesgue.Basic` (same fix
  as lane128_7_arch in lane130_3; lane130_6 already carries it).
- `:243 unknown constant fPole_c13_of_integral_eq`: **cascade, not
  a typo** — the theorem exists at :207 (mirror-checked); it never
  entered the environment because its statement failed at :209/:211.
  Harvest's "wrong name" diagnosis is wrong; no rename.
- `:166 unsolved goals`: `sum_gC13_sq` proof was `rw [sum_gC13]`
  alone, leaving `8515^2 = 72505225`. Fix: append `norm_num`
  (8515²=72505225 exact, mirror-checked).
- sorryAx in `fStep_eq_affine_on_piece`/`fStep_eq_zero_of_ge`:
  `unfold fStep; simp only […]` over the let-bound definition, and
  tail `rw [autocorr_eq_zero_of_le …]` targeting autocorr inside
  folded `fRat` (lane130_6's diagnosis). Fix: both proofs replaced
  by the `show`-form (defeq let-unfolding) from lane130_6 /
  lane130_6_assembly, tail proving `fRat … = 0` first, then rw.
  Statements byte-identical (mirror-checked theorem/def lines).

## (b) lane127_8_pronic — dependency defect, two layers

1. **Dispatch card**: `lane127_8_pronic.md` repo_deps omitted
   `small_bases_3_4_7.lean`. Transitive closure of its imports
   (mirror-computed): h2_pronic_universal→h2_trackB_ruleB→
   qadic_aligned_jay→small_bases_3_4_7 (+quad_ideal_bridge,
   hensel_split, h2_free_kills, h2_trackB_engine). That omission
   killed 51192373520 at deps stage. Patch inserts
   `small_bases_3_4_7.lean` after `quad_ideal_bridge.lean`
   (topo order already used by lane128_8/lane129_8 cards — so this
   layer was known-fixed downstream, still broken in lane127_8's
   own card; now patched at source).
2. **Shard as dep** (51204053167, target lane129_8 never ran):
   - `rw` pattern-not-found :147/:158 (`pronicEta0_y`/`pronicPsi0_y`),
     :169 (`pronicPsi_y`), :255/:276 (smul `_y` rewrites): pattern
     `(pronicX k).y` is absent while the element is folded inside
     `QuadElt.norm/mul/smul`. Fix: `dsimp only [QuadElt.norm/mul]`
     **before** the `_y` rw; in the smul `QuadElt.ext` bullets, rw
     only the `_y` whose projection occurs in that component
     (x: eta0/psi0 only; y: both), after dsimp.
   - Unsolved :339/:342 (`ha'`/`hb'` in hcop): `rw [ha]` rewrites
     `k` also inside `Nat.gcd k (k+1)` on the RHS. Fix:
     `exact_mod_cast ha` / `exact_mod_cast hb`.
   - No-goals :364: `rw [polyA_pronicC8]` already closes
     `k^8·w = k^(8*1)·w` by rfl; trailing `ring` removed.
   - Generator `lane127_8_pronic.py` templates carry every one of
     these defects (its md claims byte-identical regeneration), so
     the patch fixes the templates identically — otherwise a rerun
     regresses the .lean.

## (c) gamma exp_one_gt_d9 — lane126_2:143, lane127_2:5083

Both still have `≤ Real.exp 1 := le_of_lt Real.exp_one_gt_d9`
against the fraction `27182818283/10000000000`, while
`Real.exp_one_gt_d9` is stated with decimal literal `2.7182818283`
(OfScientific, not defeq) — the exact defect lane130_3 fixed in
lane128_5/lane128_3 and flagged in these two files. Fix is the
identical bridge (fraction = decimal exactly, mirror-checked):
```lean
  have hexp1 : (27182818283 / 10000000000 : ℝ)
      ≤ Real.exp 1 :=
    le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)
```
`lane127_2_delta.py` copies the lane126_2 body verbatim, so fixing
lane126_2 also fixes regeneration; patch fixes both .lean files
directly so neither needs a regen to dispatch. Siblings
lane128_3/lane128_5 already fixed in tree (mirror-checked) — not
re-patched. No other copies: grep `exp_one_gt_d9` over drafts/*.lean
shows only these sites + the two fixed siblings.

## Verdict impact

None. Every edit is proof-script, import, generator-template or
dispatch-card only; all theorem/def statement lines in the four
patched .lean files are unchanged (mirror-checked), no
sorry/admit/native_decide introduced. If the patched shards pass
their slots: lane129_3 fPole-C13 becomes checked modulo
hIdent+hAssembly (delta_paid stays t9 only), lane127_8 orientation
consumer becomes checked (pronic_large_t stays LABELLED, fields
unchanged), gamma halves in lane126_2/lane127_2 become checked
(delta_paid unmoved). Cosmetic w.r.t. closes/delta/fields/
promotions; load-bearing only for unblocking those slots/deps.

## Coordinator: apply + dispatch

```sh
git apply drafts/lane131_5_fixes.patch   # then commit (coordinator)
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_3_delta.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane127_8_pronic.lean -f repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean hensel_split.lean qadic_aligned_jay.lean h2_free_kills.lean h2_trackB_engine.lean h2_trackB_ruleB.lean h2_pronic_universal.lean" -f inner_timeout_seconds=1800 -f timeout_minutes=90
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane126_2_delta.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
(lane127_2 monolith only if still wanted; lane128_5 gamma shard
supersedes its gamma half.) Acceptance per slot: target/head match,
EXIT:0, error grep 0, sorryAx=0, axiom lines standard-only
(lane129_3 x11, lane127_8 x6). Residual first-check risks, masked
until now: lane129_3 trapNat decide+kernel cost + masked
`fPole_c13_of_integral_eq` norm_num cast; lane127_8 dsimp
projection forms vs hscaled atom matching + linarith (generator
coefficients mirror-verified in lane127_8, shapes now exposed in
the order hscaled assumes).

RESULT lane131_5_fixes patch=6files/27edits git_apply_check=1 a=lane129_3(lebesgue_import+affine/tail_show_form+sum_sq_norm_num;243=cascade_not_typo) b=lane127_8(dsimp_before_rw_x5+exact_mod_cast_x2+drop_no_goals_ring+deps_card_small_bases+generator_templates) c=gamma_norm_num_bridge(lane126_2:143,lane127_2:5083) checks=65/65 verdict_change=none closes=0 delta_paid=t9_only fields_unchanged promotions=0 lean_checked=pending_apply_dispatch
EXIT:0

## Friction footer
- Trouble: brief named defects by lane shorthand only ("lane129_3
  delta defect", "lane127_8 dependency defect"); locating the actual
  error sites required mining lane130_2/lane128_1/lane130_3
  harvests. Rule (repeat of lane130_3's): fix briefs carry target
  path + run id + error lines per site.
- Trouble: harvest misdiagnosed lane129_3:243 as a wrong name; it
  is a cascade of the :209/:211 synth failure. Rule: unknown-
  constant at `#print axioms` = check whether the declaration's own
  statement elaborated before renaming anything.
- Trouble: same copied-block defect pattern again — gamma block in
  4 files, pronic rw-order in .lean + generator templates, deps
  card fixed downstream but not at source. Rule: patch source +
  generator + every copy in one patch, or the next regen/dispatch
  reintroduces it (done here; grep-verified no further copies).
- What worked: anchor-unique in-memory edits + `git apply --check`
  + statement-line invariance gave a coordinator-ready patch
  without touching other lanes' files in the shared tree.
