# Round 9 — Quantum Specialist: duplication audit, headline manifest, merge-cost check

Scope: the nine checked-clean scratch pieces Jay selected for reduction-submission
packaging. Method: grep/decl extraction over the nine files, the five main-tree files
in `lab/tree/` (`R1.lean` 64, `R1.H2.R1.lean` 927, `R1.H2.R2.lean` 148,
`R1.H3.R1.lean` 231, `proofs-R1.H2.R2.H1.lean` 46), and `research-record.md` (770).
No Lean checks run, no Lean files edited, per brief.

**Two evidence gaps, stated up front (they bound every "novel" verdict below):**

1. **PR #287307's code is not in the workspace.** Only its record description exists:
   "adds a 2-adic binary-lifting reduction of the Mersenne leaf (odd class mod 4
   forces n = 3 mod 4); unmerged" (`research-record.md:572–574`), targeting
   R1.H3.R1.H2 (`2^m − 1 = R_n(y)`, n ≥ 4). Verdicts vs the PR are therefore
   *by described scope only*: anything in H1/H2 is disjoint from it; the two H3
   pieces are checked against that description, not against its actual lemmas.
   A live diff against the PR is still owed before submission.
2. **The H1 reduction files are not in `lab/tree/`.** The record (ll. 313–320)
   reports R1.H1.R1 / R1.H1.R2 fetched earlier, proved leaves R1.H1.R1.H1 (63 lines,
   bookkeeping) and R1.H1.R2.H1 (484 lines, full Ramanujan–Nagell, y = 2 done), core
   leaf R1.H1.R2.H2 open (y ≥ 3, y < x, y ∣ x(x+1), n ≥ 5 odd). H1-piece verdicts
   rest on that record summary, not on re-grepping those files.

Line-count correction to the brief: `chunk1.lean` is **174** lines on disk (record's
173 is stale). Package total: **3,478 lines**, 165 declarations, 0 `sorry`/`admit`/`axiom`
in all nine files and all five tree files (grep-verified this round).

Gate map used for leaf relations (from tree files directly): R1 splits into
H1 (3 vs odd), H2 (3 vs even), H3 (both ≥ 4) — `R1.lean:26–41`. R1.H2.R1 leaves:
H1 = y ≡ 0 (mod 6), t ≥ 3, Jacobi mod 17/7/13/19/241 (`R1.H2.R1.lean:49–60`);
H2 = y ≡ 2 (mod 18), t ≡ 1 (mod 6), t ≥ 7 (`:70–81`). R1.H2.R2: H1 = n = 4
(**proved**, `proofs-R1.H2.R2.H1.lean`), H2 = even n ≥ 6. R1.H3.R1 leaves:
H1 = even–even odd bases, H2 = Mersenne x = 2, H3 = general odd (`R1.H3.R1.lean:135–159`).

---

## 1. Duplication audit, per piece

Keyword greps over `lab/tree/` (all five files): `257`, `65537`, `205`, `3277`,
`ZMod 5`, `fencepost`, `2 * n - 1`, `runge`, `ceiling`, `repunit x 5/7/9/11/13`,
`AbcNat`, `pell`, `Nat.gcd x y`, `2 * t + 3` — **zero hits each**. (`% 5` hits in
R1.H2.R1 are all `% 57`, ll. 688–696. `gap` hits are "gap between cubes" in the
(3,4) proof.) The tree's Jacobi moduli are exactly 17, 13, 21→7, 57→19, 241
(`jacobi_seventeen` :380, `jacobi_thirteen` :498, `jacobi_twentyone` :514,
`jacobi_fiftyseven` :629, `jacobi_241` :651), all via `jacobi_transfer` (:432,
square multiplier s = 4) / `jacobi_transfer'` (:556, general k).

| Piece | vs main tree (`lab/tree/`) | vs PR #287307 (described scope) | Verdict |
|---|---|---|---|
| chunk1 (174) | API overlaps tree API (see below); `case35`/`case37` absent — no fixed-odd-length classification anywhere in tree | H1, disjoint from Mersenne H3 leaf | **Novel headlines, overlapping API** |
| runge2 (1025) | No Runge/ceiling/central-binomial content in tree at all | H1, disjoint | **Novel** |
| pell1 (174) | No Pell/Le/gcd-divisibility content in tree | H1, disjoint | **Novel** (headline conditional) |
| abc2 (1012) | No rad/abc content in tree; but `case34` duplicates main's proved (3,4), and ~110 lines duplicate chunk1 internally | Global, disjoint in scope | **Novel conditional core; one subsumed lemma; internal duplication** |
| fencepost (379) | No (n, 2n−1) family in tree; R1.H3.R1 is monotonicity/parity/3-way split only | Both H3, but PR is Mersenne-base-2 2-adic narrowing; fencepost is all-bases length-pair exclusion — different statement, at most intersecting on the x = 2 slice | **Novel** (PR diff still owed) |
| h2mod5 (126) | Not stated in tree (no `ZMod 5`), **but implied by R1.H2.R1 leaf hypotheses**: prime divisors of x²+x+1 are 3 or ≡ 1 (mod 3) (`prime_dvd_x2x1` :166, leaf hyps :52/:73), and 5 is neither; both mod-5 cases force 5 ∣ x²+x+1. Record concurs: "h2mod5 exclusions subsumed by the package" (record:717) | H2, disjoint | **Subsumed** (true, unstated, but zero leaf value) |
| jacobi257 (178) | Moduli 257/65537 absent; generic `jacobi_pow_add_one` strictly extends tree's s = 4 transfer (a = 2 recovers tree's 17 — that corollary *is* tree content, the generic theorem is not) | H2, disjoint | **Novel**, overlapping mechanism |
| jacobi205 (175) | Moduli 205/3277 absent; same transfer mechanism as tree/jacobi257 | H2, disjoint | **Novel**, overlapping mechanism |
| gap2 (235) | No gap-two / bases-differ-by-2 content in tree; R1.H3.R1.H1 (even–even) carries no such exclusion | H3 even–even odd bases vs PR Mersenne x = 2: disjoint slices (gap2 bases ≥ 3 odd) | **Novel** |

Details and honest qualifications:

- **API overlap is real but shallow.** Tree R1.H2.R1 already has `repunit_succ`
  (:85), `repunit_add` (:89, = package `repunit_add_length`), `repunit_three` (:97),
  `repunit_succ'` (:102), `repunit_two_mul` (:109, statement differs: `repunit y (t+t)
  = (y+1)·repunit (y²) t` vs package `repunit b (2k) = repunit b k·(b^k+1)`),
  `repunit_mul` (:117, = package `repunit_mul_length`), `repunit_double` (:125).
  R1.H2.R2 has private `repunit_three/four/succ` (:26–39). So the package's repunit
  API adds nothing over main except names; it exists because scratch files define
  `repunit` locally. On submission against upstream `Goormaghtigh.repunit`, this API
  should be dropped in favour of the tree's, not re-submitted.
- **chunk1/runge2 vs the proved Ramanujan–Nagell leaf** (record-only evidence):
  R1.H1.R2.H1 settles y = 2 for all odd n. `case35` (x=2,y=5), `case37`, `case39`,
  `case311`, `case313` (x=2,y=90) quantify over *all* y ≥ 2 at fixed length, so they
  are not duplicates; only their y = 2 slices overlap RN content. Record agrees:
  "case35/case37 duplicate nothing but close no open leaf" (record:320).
- **abc2 `case34` is the one genuinely duplicated headline**: (3,4) impossibility is
  proved on main twice — `no_four` in R1.H2.R1 (:236) and the R1.H2.R2.H1 proof file.
  Inside abc2 it is load-bearing for the assembly, but as submission content it is
  a reproof and should be labelled as such (or replaced by citing main).
- **Jacobi pieces**: mechanism overlaps tree (`jacobi_transfer`/`jacobi_transfer'`
  already do square-multiplier transfer), but the four moduli and the t-congruence
  classes (t ≡ 1 mod 4/8/5/7) are new leaf hypotheses, not implied by existing ones
  (17/13/7/19/241 conditions do not entail them). Branch-narrowing only: record's
  CRT/Hensel witness shows congruence/Jacobi thinning provably cannot close H2
  (record:733–739) — that caveat must travel with the submission.
- **h2mod5**: keep-or-drop is a packaging call, but it must not be sold as new
  narrowing: anyone holding the R1.H2.R1 leaf hypotheses already has it. Its API
  block, however, is the shared source of the jacobi files' API (see §3).

## 2. Headline theorem manifest

Orientation note: chunk1/runge2/abc2 state fixed-length cases as
`repunit x m = repunit y 3` (x = long-length base); tree H1 is
`repunit x 3 = repunit y n`. Same content, roles swapped — packaging must say so.

| File (lines) | Headline theorems (exact statements, abbreviated) | Uncond. / conditional | Leaf relation — excludes/narrows; **no leaf closed by any piece** |
|---|---|---|---|
| chunk1.lean (174) | `case35` :72 — ∀ x y ≥ 2, repunit x 5 = repunit y 3 → x = 2 ∧ y = 5. `case37` :126 — repunit x 7 = repunit y 3 → False | Unconditional | H1 fragments: settles odd lengths 5, 7 completely; both H1 reductions quantify over all odd n, so this splits/narrows, closes nothing |
| runge2.lean (1025) | `runge_ceiling` :900 — k ≥ 2, x ≥ 2, repunit x (2k+1) = repunit y 3 → x ≤ rungeL k = 2^(2k−1) (`rungeL` :139). `case39` :994, `case311` :1004 — lengths 9, 11: False. `case313` :1014 — length 13 → x = 2 ∧ y = 90. (Support: `centralBinom_convolution`, `rungeD_pos/lt`, `no_solution_of_check` :926) | Unconditional (finite checks by `decide +kernel` inside proofs) | H1: per-fixed-odd-length effective finiteness for **every** k ≥ 2, completeness at 9/11/13. With chunk1, H1 residue is odd n ≥ 15 (record:516). Ceiling grows as 4^k — no bound on k, x = 2 always survives; closes no leaf |
| pell1.lean (174) | `pell_congruence` :17 — (y−1)X² − 4yY² = −3y−1, y ≥ 2, X > 0 odd, Y ≥ 1 → X ≡ ±1 (mod 2y). `dvd_or_dvd_succ_of_repunit_eq` :115 — y ≥ 2, k ≥ 1, repunit x 3 = repunit y (2k+1) → y ∣ x ∨ y ∣ x+1. `no_solution_of_le` :153 — same equation, y ≥ 3, y < x, k ≥ 2 → False | First two unconditional; third **conditional on `hle`**, Le's lemma as named hypothesis (exceptional ⇒ 1 < gcd x y ∧ ¬ y ∣ x), NOT proved | `dvd_or…` is exactly the y ∣ x(x+1) narrowing already in R1.H1.R2.H2's hypotheses (record:315) — reproved elementarily, not new narrowing. `no_solution_of_le` would close the H1 core leaf *modulo Le*; as packaged it closes nothing |
| abc2.lean (1012) | `conditional_bound` :957 — AbcNat 20 → ∃ B, all solutions (x,y ≥ 2, m,n ≥ 3, x ≠ y) have x,y,m,n ≤ B. `conditional_bound_of_abcReal` :1000 — same from standard real abc. `abcNat_of_abcReal` :141 bridge. `case34` :459 unconditional (but see §1: duplicates main). `case35` :247 = chunk1's | **Conditional on abc** (`AbcNat 20` :122 / `AbcReal` :130, both unproved, abc is open); bound B depends on unknown K — finiteness only, no classification | Global (all leaves at once) conditional finiteness. Desk-leaf value ~zero (record:546); certifies Jay's argument modulo the named hypothesis. Closes no leaf |
| fencepost.lean (379) | `fencepost` :330 — d ≥ 3, x,y ≥ 2 → repunit y (d+1) ≠ repunit x (2d+1). `fencepost_n` :369 — n ≥ 4 → repunit y n ≠ repunit x (2n−1) | Unconditional | H3 infinite family (4,7), (5,9), (6,11), … Lengths n, 2n−1 have opposite parity, so it is disjoint from R1.H3.R1.H1 (even–even) and cuts slices of H2/H3 leaves; stated in no leaf, closes none |
| h2mod5.lean (126) | `h2_mod5_neg_one` :74 — Even n, y % 5 = 4 → repunit x 3 ≠ repunit y n. `h2_mod5_one` :100 — 10 ∣ n, y % 5 = 1 → repunit x 3 ≠ repunit y n | Unconditional | H2 narrowing, but **subsumed** by R1.H2.R1 leaf hypotheses (§1). Zero incremental leaf value |
| jacobi257.lean (178) | `jacobi_pow_add_one` :111 — y even, a even ≠ 0, t % a = 1, x²+x+1 = repunit y (t+t) → jacobiSym (4y+1) (4^a+1) ≠ −1. `jacobi_257` :158 (t % 4 = 1), `jacobi_65537` :166 (t % 8 = 1) | Unconditional | H2 branch-narrowing: new Jacobi conditions for t ≡ 1 (mod 4/8), applicable to both R1.H2.R1 leaves (y even in both). Narrows residue classes of y; cannot close H2 (CRT witness) |
| jacobi205.lean (175) | `jacobi_205` :105 — y even, t % 5 = 1, x²+x+1 = repunit y (t+t) → jacobiSym (4y+1) 205 ≠ −1. `jacobi_3277` :137 — t % 7 = 1 → jacobiSym (4y+1) 3277 ≠ −1 | Unconditional | H2 branch-narrowing, same status as jacobi257 |
| gap2.lean (235) | `pell_no_exactly_one_dvd` :27 — no positive solution of tU² − (t+1)V² = −1 (t ≥ 1) has exactly one coordinate divisible by 2t+1. `gap_two_even_even` :158 — t,a,b ≥ 1 → repunit (2t+3) (2a) ≠ repunit (2t+1) (2b) | Unconditional | H3 even–even slice: odd bases differing by 2, even lengths (a,b ≥ 1 includes length 2, outside Goormaghtigh range; leaf-relevant at a,b ≥ 2). Density-zero slice of R1.H3.R1.H1; closes/splits no leaf. Odd–odd gap-two not attempted |

Summary of conditionality: exactly two headlines carry unproved hypotheses —
pell1's `no_solution_of_le` (Le) and abc2's `conditional_bound[_of_abcReal]` (abc).
Everything else is unconditional. **No piece closes any existing leaf**; the honest
packaging claim is "reduction fragments / branch narrowing / conditional closures,"
matching the record's own assessments.

## 3. Namespace / name-collision / merge cost

**Structure is uniform and merge-friendly at the syntactic level.** Every file is
exactly: `import Mathlib` (one import, no others), one namespace spanning the whole
file, `#print axioms` lines at the end. No `variable` commands anywhere.

| File | Namespace | `open` | Other |
|---|---|---|---|
| chunk1 | `GoormaghtighChunk1` (:8–174) | — | 2 `#print axioms` |
| runge2 | `GoormaghtighRunge` (:15–1025) | `open Finset Polynomial` :17 | 3× `set_option maxRecDepth 10000 in` (local, `in`-scoped); 8 `#print axioms` |
| pell1 | `GoormaghtighPell` (:10–174) | — | 3 `#print axioms` |
| abc2 | `GoormaghtighAbc` (:13–1012) | `open Finset` :15 | 7 `#print axioms` |
| fencepost | `GoormaghtighFencepost` (:11–379) | — | 2 `#print axioms` |
| h2mod5 | `GoormaghtighH2` (:9–126) | — | 3 `#print axioms` |
| jacobi257 | `GoormaghtighJacobi257` (:12–178) | — | 4 `#print axioms` |
| jacobi205 | `GoormaghtighJacobi205` (:11–175) | — | 2 `#print axioms` |
| gap2 | `GoormaghtighGapTwo` (:14–235) | — | 2 `#print axioms` |

- **Naive concatenation keeping namespaces: zero name collisions.** All nine
  namespaces are distinct, so all 165 declarations have distinct fully-qualified
  names. Mechanical edits only: 9 `import Mathlib` → 1; strip 33 `#print axioms`
  lines; verify the two `open` directives (runge2, abc2) don't leak past their
  namespace `end` in the submission toolchain (expected scoped, but this is a
  port-check item, not verified here — no Lean run per brief).
- **Flattening to one namespace: 15 duplicated unqualified names, 30 redundant
  declarations** (165 decls → 135 unique names). All duplicates have identical
  statements (binder-name differences only), so dedup is deletion, not reconciliation:
  - `repunit` ×9 — **every file defines it**, identical body
    `∑ i ∈ Finset.range digits, base ^ i` (chunk1:11, runge2:854, pell1:12,
    abc2:186, fencepost:13, h2mod5:11, jacobi257:14, jacobi205:13, gap2:16).
  - `repunit_add_length` ×5 (chunk1, abc2, h2mod5, jacobi257, jacobi205);
    `repunit_mul_length`, `repunit_dvd_of_dvd` ×3 each (h2mod5, jacobi257, jacobi205 —
    their API blocks are textually identical for the first ~32 lines);
    `no_square_between` ×3 (chunk1, runge2, abc2);
    `repunit_three` ×3 (chunk1, runge2, abc2);
    `sub_one_mul_repunit_add_one` ×3 (chunk1, abc2, gap2);
    `case35`, `lt_of_sq_lt_sq_of_nonneg`, `repunit_succ`, `repunit_succ'`,
    `repunit_five`, `repunit_seven`, `repunit_two_mul` ×2 each (chunk1 ⊂ abc2:
    abc2:186–296 is chunk1:11–121 verbatim except one comment block — abc2 literally
    contains chunk1's API + case35, ~110 duplicated lines);
    `jacobi_transfer_sq` ×2 (jacobi257:77, jacobi205:48 — identical statement+proof).
- **The real merge cost is semantic, not syntactic.** With namespaces kept, there are
  nine *different* `repunit` definitions; theorems about one are not directly usable
  about another (or about upstream `Goormaghtigh.repunit`) without unfolding.
  Submission packaging therefore wants one shared `repunit` (= upstream's) and one
  API block, deleting the other eight copies and re-pointing references — the
  duplicated-helper list above is exactly the deletion list. Estimated saving from
  full dedup: ~200+ lines (abc2⊃chunk1 ~110, jacobi/h2mod5 shared API+transfer ~65,
  tripled helpers ~30), before dropping API that main already has (§1).
- **Collision risk vs tree/upstream if merged into a reduction file:** unqualified
  package names also present in tree: `repunit_succ`, `repunit_succ'`, `repunit_three`,
  `repunit_two_mul` (R1.H2.R1), `repunit_four` (abc2:313 vs R1.H2.R2:30, private there).
  All sit inside distinct namespaces in both places, so no clash unless someone
  `open`s both namespaces — tree files do `open Goormaghtigh`, so a package-local
  `repunit` next to `open Goormaghtigh` is the one genuine ambiguity hazard.
  Renaming the local def or adopting upstream `Goormaghtigh.repunit` removes it.

## Bottom line for packaging

Novel vs main (grep-verified against `lab/tree/`): runge2, pell1, fencepost,
jacobi257, jacobi205, gap2 headlines, chunk1's case35/37, abc2's conditional core.
Subsumed/duplicated: h2mod5 (implied by leaf hypotheses), abc2's case34 (proved on
main), all repunit API (on main, sometimes under different names), abc2's embedded
copy of chunk1. Conditional headlines: exactly two (Le, abc) — hypotheses must stay
visible in any submission statement. No leaf is closed by anything in the package.
Owed before submission: live diff against PR #287307 (only its Mersenne-leaf scope
description was available here) and against the H1 reduction files (absent from
`lab/tree/`; H1 verdicts rest on the research record).
