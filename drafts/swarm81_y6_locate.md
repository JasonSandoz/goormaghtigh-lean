# swarm81 7/10 — Y6 locate-on-main plan + port checklist

Date: 2026-12-21. Scope: this file only. No Lean/git/fetch/push/heavy/
dispatch run for this sheet. Parent: `drafts/swarm80_yuan_y5y6.md` §0–1
(Y6 = Y6a micro-lemma + Y6b port of the 484-line R1.H1.R2.H1 proof,
absent from this tree), `drafts/swarm79_yuan_y0.md` (Y0 defeq,
expected-not-checked), `drafts/swarm78_yuan_r1h1_outline.md` §3 row Y6.
R1.H1 unproved-hypothesis list unchanged: {Y7 Le lemma, Y6b-unported}.
This sheet discharges nothing; it is the executable locate plan so the
agent holding fetch/main access does not re-search or reconstruct.
All repo claims below are from files read/grepped this run; nothing
fetched, nothing re-checked in Lean.

## 0. Headline: two files to locate, not one; predicted shape pinned

1. **Proof file**: upstream `proofs/R1.H1.R2.H1.lean`, 484 lines,
   @mjkang-estrella (`research-record.md:834`, LTS sync 2026-12-16).
   In-tree citations name it `lab/tree/proofs-R1.H1.R2.H1.lean`
   (`lab/trackC-bridge-design.md:19`, "reuse as-is") — that is the
   *local mirror name*, not the upstream path. Search upstream under
   `proofs/`, mirror locally under `lab/tree/proofs-…` if main so
   chooses; do not search upstream for the `lab/tree/` path.
2. **Statement file**: upstream `reductions/R1.H1.R2.lean`, 98 lines
   (`research-record.md:831`), defining the leaf `H1`/`H2` defs and
   `theorem main : H1 → H2 → …R1.H1` stitching n=5→31, n=13→8191
   (trackC:22-23). It was fetched before ("Parent statement fetched
   from main (lab/tree/R1.H1.R2.lean)", `research-record.md:790`;
   `submission/MANIFEST.md:36`) but is **also absent now** (§2).
   Y6b port needs the def verbatim; fetching the proof alone leaves
   `OMA.solution`'s type unstated in-tree.
3. **Predicted shape (sibling precedent, NOT yet verified for Y6b)**:
   the one proofs-file present, `lab/tree/proofs-R1.H2.R2.H1.lean`
   (46 lines), is exactly: line 1
   `import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R2`,
   a doc header, `private lemma`s, then
   `theorem OMA.solution : OMA.R_…_R1_H2_R2.H1`. Its statement def
   lives in `lab/tree/R1.H2.R2.lean:96-98` (namespace
   `OMA.R_…_R1_H2_R2`, `def H1`, `def H2`, `theorem main` :106).
   Expect Y6b analogously: import
   `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2`,
   `theorem OMA.solution : OMA.R_…_R1_H1_R2.H1`, def in
   `R1.H1.R2.lean` under namespace `OMA.R_…_R1_H1_R2`. Treat every
   segment as a search key to confirm byte-for-byte, never as fact
   to write into code before the fetch lands.

## 1. Exact artefact + statement (copy, do not paraphrase)

- Leaf R1.H1.R2.H1 (y=2 case), PROVED upstream (tree map fetched
  2026-12-18, `drafts/lefttosolve/reduction_tree_map.md:16`):
  `∀ x n, 3≤x → 5≤n → Odd n → n≠5 → n≠13 → x²+x+1 = 2^n-1 → False`.
  This False form is the Y6 target (swarm80 §0.1); swarm78's
  `(x=5∧k=2)∨(x=90∧k=6)` identification form is superseded — do
  not reprove or restate to it.
- Provenance: "a=2 Ramanujan–Nagell", "full Ramanujan–Nagell
  formalization" (`research-record.md:317-318`, trackC:18).
  Desk-flipped letters: x=b (length-3 base), n=M, a=2 implicit
  (trackC:21) — check binder meaning on locate, not just types.
- Banwait 2026 RN port is a duplicate route for Y6 (value = H2 a=2
  + template; budget 0, `research-record.md:822`,
  `jay-roadmap-pade-banwait-h2.md:35-36`). Do not staff it for Y6.

## 2. Absence re-verified this run (2026-12-21)

- `ls lab/tree/` = exactly 4 files: `R1.lean`, `R1.H2.R1.lean`,
  `R1.H2.R2.lean`, `proofs-R1.H2.R2.H1.lean`. Neither
  `proofs-R1.H1.R2.H1.lean` nor `R1.H1.R2.lean` present.
- Contrast `research-record.md:831`: on 2026-12-16 `lab/tree` was
  "refreshed (11 files, 2616 lines)" including R1.H1.R2 (98) and
  proofs-R1.H1.R2.H1 (484, "now in tree dir", :834). So both files
  *were* mirrored and this checkout/branch has since lost/pruned
  them — locate is a re-fetch of known artefacts, not a discovery
  problem. (Why pruned: not determined this run; do not speculate
  in STATUS. Main may know — ask, don't archaeology via git here:
  git is out of scope for this sheet.)
- Grep for `R1.H1.R2.H1|mjkang` across `*.md`: only citations
  (tree map:16, trackC:19-20, jay-roadmap:35, research-record
  :24/:317/:822/:834, r1h1_acceptance:34/:84, swarm78/80). No
  vendored copy, no statement text beyond tree-map one-liner.
- Importability: `FormalConjectures`/`OMAReductions` files are
  "not checkable in this environment" (`drafts/check_env_plan.md:263`,
  listing the 4 lab/tree files). Even after fetch, Y6b as-is will
  not check here; port (§4) is mandatory, import is not an option.

## 3. Locate sequence (main / Jason-approved fetch only)

Gate: fetch is an external read against upstream main; this sheet
does not authorise it. Main runs it under standing approval or asks
Jason; nothing here is commit/push/submit (all remain Jason-gated).

1. [ ] Upstream repo: `lefttosolve2/open-math-agents`
       (`research-record.md:831`). Precedent method: `gh api contents`
       per file (:313, "PI fetched 9 reduction files from main via
       gh api contents") and `gh api trees` enumeration (:831).
       Prefer contents-fetch of the two named paths over a clone.
2. [ ] Fetch `proofs/R1.H1.R2.H1.lean` AND `reductions/R1.H1.R2.lean`
       at the same ref. Record verbatim: ref/branch, commit sha,
       fetch date, byte size, line count (expect 484 / 98; any
       mismatch = upstream moved since 2026-12-16 — report the
       delta, do not silently adopt), sha256 of each file.
3. [ ] If either path 404s: enumerate tree (`gh api trees`) and
       search keys `R1.H1.R2`, `mjkang`, `OMA.solution` +
       `Ramanujan` before concluding removal; a rename keeps Y6b
       alive, a deletion reopens swarm80 §1.3 (reprove = L).
       Record which outcome; 404 alone proves neither.
4. [ ] Land mirrors where main directs (precedent: `lab/tree/`
       with `proofs-` prefix for proofs files, plain name for
       reductions). Do not edit mirrors; port works on a copy (§4)
       so the mirror stays a byte-exact witness of upstream.
5. [ ] Same-turn doc fold: STATUS/OBLIGATIONS note "Y6b located
       @<sha>, unported" — located ≠ ported ≠ checked; the three
       states get three separate words everywhere (see §6).

## 4. Port checklist (after §3; copy, never mirror-edit)

Target shape: plain theorem in the R1.H1 assembly file (Y11),
Mathlib-only specific imports, single-file LTS shape per
`drafts/r1h1_acceptance.md` items 4–5. Proposed name:
`y_two_false` (swarm80 Y6b); statement restated from the located
def, e.g. expected:
`theorem y_two_false (x n : ℕ) (hx : 3 ≤ x) (hn : 5 ≤ n)
  (ho : Odd n) (h5 : n ≠ 5) (h13 : n ≠ 13)
  (heq : x ^ 2 + x + 1 = 2 ^ n - 1) : False`
— final binder/explicitness copied from def, not from this sketch.

- [ ] **Statement byte-shape**: binder order; `3≤x` not `2≤x`;
      hypothesis order (Odd before/after n≠5?); `x²+x+1` vs
      `x^2+x+1` (same term, note it); **`2^n-1` in ℕ vs ℤ** —
      decides Y6a's rewrite target (§5); any `repunit` in the def
      (tree map says none — confirm; if present, Y0 defeq enters
      Y6b too and swarm79 option A/B must be fixed first).
- [ ] **Import strip**: delete the `OMAReductions.…` import (and
      any `FormalConjectures.…`); the sibling proof carries *only*
      that import, Mathlib arriving transitively — so expect to
      add specific Mathlib imports from scratch. Discover them in
      the serialized main-only slot, one run per iteration, log
      each; never wholesale `import Mathlib` in the ported file
      (acceptance item 5; scratch concatenation checks do not
      count as the port checking, cf. check_env_plan:300-302).
- [ ] **Dependency class**: grep proof body for names outside
      Mathlib/core (upstream helper lemmas from the reduction
      file? `Goormaghtigh.repunit` lemmas?). Each such name is
      either inlined (copy its proof from R1.H1.R2.lean mirror)
      or a port blocker to report. Budget: S if Mathlib-only
      modulo imports, M if helpers must be extracted (swarm80 §1.2).
- [ ] **Lint scan** (acceptance item 4): no
      sorry/admit/axiom/native_decide/macro/syntax/elab/attribute,
      no `#`-commands, no double-quote characters in ported file.
      Count lines after pruning header/`#print`/comments vs 484;
      `private lemma` precedent is fine (sibling proof, and
      research-record:780 "private def allowed (precedent on main)").
- [ ] **Toolchain drift**: upstream pin unknown; ours Lean v4.34.1 /
      Mathlib d13f23b7 (acceptance item 2). Rename-class breakage
      is precedented (`coeff_monomial_apply → coeff_monomial`,
      research-record:797-798). Fix renames only; any proof-term
      surgery beyond renames/imports = report before continuing,
      it changes the credit/provenance story.
- [ ] **Axioms**: scratch `#print axioms y_two_false` ⊆
      {propext, Classical.choice, Quot.sound}, in the one
      serialized main-only slot; batch with Y0 (swarm79 §3) + Y6a
      if all ready — one run, one log, sha recorded.
- [ ] **Credit**: header credits @mjkang-estrella (proof),
      @danwahl (R1.H1.R2 reduction, tree map:15), Ramanujan–Nagell
      provenance; Yuan 2005 + Gemini Neon High credits belong to
      the Y11/Y12 bundle (acceptance item 7), not duplicated here.

## 5. Consumption wiring (Y6a + Y6b → Y11, no-gap)

Y11 y=2 case inputs (swarm80 §1.1): x≥3 (Y9 `y<x`, y=2), n≥5,
Odd n, `repunit x 3 = repunit 2 n`; goal value `=31 ∨ =8191`.

- [ ] **Y6a** (S, in-repo, not yet written): `repunit 2 n = 2^n - 1`
      over upstream repunit (Y0 option A) — geometric sum /
      `Finset.geom_sum_eq` / induction; Nat subtraction side
      condition n≥1 discharged by n≥5. If §4 finds Y6b's equation
      is over ℤ, Y6a restates with cast; do not write Y6a before
      that checkbox is answered.
- [ ] LHS via Y1 `repunit_three` (upstream copy
      `lab/tree/R1.H2.R2.lean:26`, swarm79 §5): `x²+x+1`.
- [ ] n=5: RHS 31; n=13: RHS 8191 (`decide`/`norm_num` on
      `2^5-1`/`2^13-1`); x never identified. Parent reduction's
      `main` already stitches exactly this (trackC:22-23) — copy
      its case split shape if §3 fetched it, don't reinvent.
- [ ] n∉{5,13}: `y_two_false` applies directly; hypotheses match
      exactly (3≤x ✓, 5≤n ✓, Odd n ✓). No gap, no extra lemma.

## 6. Failure branches + quote discipline

- Fetch 404 + tree search empty ⇒ Y6b upstream-deleted: swarm80
  §1.3 governs (fixed-M chunk1/runge2 cases do not cover
  fixed-base/all-n; reprove is Ramanujan–Nagell L; Banwait port
  re-prices from budget-0 to a Jason decision). Report, don't staff.
- Located but statement weaker/different (e.g. `2≤x` with extra
  side condition, ℤ equation, n≠5,13 replaced by value form):
  Y11 wiring re-derives from actual def; swarm80 §1.1 no-gap
  claim is void until re-checked against the real shape.
- Located, port blocked on non-Mathlib helpers: Y6 stays
  {located, unported}; R1.H1 list stays {Y7, Y6b-unported}.
- Until port + serialized EXIT:0 + axioms log exist: never
  "Y6 done / y=2 done / one lemma away" (retracted already,
  swarm78 §3, swarm80 §0.3 — `r1h1_lean_assembly.md`'s {Le}-only
  list remains wrong). Quote triple: {located?, ported?, checked?}.

## 7. FOLD + friction

FOLD: Y6 locate plan ready (swarm81): re-fetch proofs/R1.H1.R2.H1.lean (484, @mjkang-estrella) + reductions/R1.H1.R2.lean (98) from lefttosolve2/open-math-agents main (both mirrored 2026-12-16, both absent in this checkout — lab/tree has 4 files), record ref/sha/sha256, then port to plain Mathlib-only `y_two_false` per §4 checklist + Y6a; R1.H1 debt stays {Y7 Le, Y6b-unported} until port checks in serialized slot.

- Friction: two naming systems for one file (upstream
  `proofs/R1.H1.R2.H1.lean` vs mirror `lab/tree/proofs-…`) plus
  "on main / reuse as-is / now in tree dir" citations surviving
  the files' disappearance from the tree — every sheet since
  2026-12-16 could quote Y6 as in-hand. Also the statement def
  lives in a second file nobody cited as owed; proof-only fetch
  would have stranded `OMA.solution` typeless.
- Rule: any "on main / in tree" claim names upstream path +
  mirror path + ref/sha + `ls`-verified date in this checkout,
  and lists statement-file and proof-file as separate artefacts;
  located/ported/checked are three distinct status words, never
  collapsed.
- Measure: Y6 closes only with §3 records (sha, 484/98 or delta)
  + §4 all ticked + serialized check/axioms log; next R1.H1
  sheet quotes the {located, ported, checked} triple or not at all.
- This sheet: skeleton written first, then filled; no Lean/git/
  fetch/push/heavy CAS/dispatch; predicted Y6b shape (§0.3) is
  sibling-precedent inference, labelled as such, not evidence.
