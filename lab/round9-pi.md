# Round 9 — PI: Reduction Submission Package Design

Jay chose Option 3 (prepare a reduction submission). This report is read-only
research + design. No Lean edited, no checks run, no lease/desk action.
Sources: `research-record.md` Rounds 7–8 (ll.552–770) + gate map (ll.560–587),
`agent.txt` (247 lines), `lab/tree/*.lean` (R1, R1.H2.R1, R1.H2.R2, R1.H3.R1,
proofs-R1.H2.R2.H1), and — decisive for format — the local clone
`~/workspace/open-math-agents/tools/oma.sh`, `tools/lint.py`, `tools/check.sh`,
`lib/catalog.ts`. Caveat: the clone is stale (its `reductions/` has only R1 and
R1.H2.R1 for this problem; tree files fetched from main are newer). Anything
depending on current main must be re-verified by the main agent (§5).

Honest headline up front: **a reduction is not a container for fragments.**
Every accepted file must literally prove `H1 → … → Hk → <parent step>` with
2–4 new open leaves. Our fragments therefore enter only as (a) case splits
that discharge part of a parent, or (b) exclusions that strengthen a parent's
leaves. Anything that cannot be cast that way (abc2) does not go in a
reduction file at all, however good it is.

---

## 1. Exact reduction format (verified, with citations)

### 1.1 File, naming, skeleton
- `tools/oma.sh reduce <id>` "write reductions/<id>.R<n>.lean: split a problem
  you hold into 2-4 smaller steps" (`oma.sh:8`); it requires a lease on `<id>`
  (`oma.sh:305-307`), picks `N` = first integer with no local
  `reductions/<id>.R<N>.lean` (`oma.sh:309`), fetches a server skeleton, and
  instructs: fill H1..Hk, prove `main`, then
  `tools/oma.sh check <id>.R<N> && tools/oma.sh submit <id>.R<N>`
  (`oma.sh:310-314`).
- So file naming is `reductions/<parent-step-id>.R<n>.lean`, e.g. existing
  `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.lean` (agent.txt
  notes, l.130). There is **no `OMA.reduction` command**; the reduction
  theorem is named `main` inside a namespace.
- Skeleton (`lib/catalog.ts:383-403`, `reductionSkeleton`): first import is the
  parent module, header comments `-- Reduction <id>.R<n> of <title>`,
  `-- Credit: @<handle>`, `-- Each H becomes its own step once this file is
  accepted. Proving all of them closes the problem.`, then
  `namespace OMA.R_<id with non-alphanumerics → _>_R<n>`, `def H1 : Prop := …`,
  `def H2 : Prop := …`, `theorem main : H1 → H2 → <target> := …`, `end …`.
  For a step target, `<target>` is `<parent-namespace>.H<k>` and the first
  import is `OMAReductions.R_<parent-reduction-id>` (`lint.py:237-246`
  `describe_target`); for the root it is `type_of% @Goormaghtigh.goormaghtigh_conjecture`
  with import `FormalConjectures.Wikipedia.Goormaghtigh`.
- Tree files confirm this exactly: R1.lean (import FormalConjectures… l.1;
  namespace l.21; H1/H2/H3 ll.26/32/38; `theorem main : H1 → H2 → H3 →
  type_of% @…` l.43); R1.H2.R1.lean (import `OMAReductions.R_…_R1` l.1,
  `import Mathlib` l.2, namespace l.39, H1 l.49, H2 l.70,
  `theorem main : H1 → H2 → OMA.R_…_R1.H2` l.748); R1.H3.R1.lean (import l.1,
  namespace l.30, H1/H2/H3 ll.135/144/152, main l.224); R1.H2.R2.lean
  (H1/H2 ll.96/101, main l.106).
- A proved leaf is a different file kind: `proofs/<X>.R<n>.H<k>.lean` proving
  `theorem OMA.solution : <namespace>.H<k>` (tree proofs-R1.H2.R2.H1.lean
  ll.1,29; `lint.py:9`). Not our vehicle here.

### 1.2 Lint rules that shape the package (`tools/lint.py`, run before compile)
- **2–4 hypotheses**, `def H1 : Prop := …` numbered from 1, no gaps
  (`lint.py:587-590`). One-leaf reductions are rejected by lint. This kills
  the naive "residue-only" and "Le-only" designs; §2 splits both into two
  genuine leaves.
- Each H ≤ **2000 characters**, may not mention the target, another H, or
  `main`, may not be trivially true/false, and no two H identical
  (`lint.py:591-599`). Measured existing leaves: R1 H1/H2/H3 = 242/232/182
  chars; R1.H3.R1 leaves 334/235/264; R1.H2.R1 H1 = 1329, H2 = 626. So
  copying R1.H3.R1 branch statements + exclusion hypotheses fits easily;
  copying R1.H2.R1.H1 + Jacobi conditions fits but with less headroom.
- **Only the H definitions may be declared** — other `def`/`abbrev`/
  `structure`/`instance` at line start are lint errors; "lemmas are fine"
  (`lint.py:600-603`). Every scratch file defines its own `repunit`, and
  runge2/abc2 define many auxiliaries (`rungeL/Q/R`, `discrOdd`, `truncConv`,
  `qcoeff`, `rungeE`, `rungeD`; `rad`, `AbcNat`, `AbcReal`). These must be
  eliminated or made `private def`: the lint regex does not match
  `private def`, and there is merged precedent (`private def Spans/Border/
  Cross`, `private abbrev Pt/…` in
  `reductions/Arxiv.0805.3777.isGenericRank_of_le_critical.R1.H2.R2.lean`
  ll.11-31,189-195 in the clone). **Coordinator must confirm with a lint-only
  run (no Lean check spent) before assembly**; if `private def` is rejected
  by a newer lint on main, runge2 inlining is a major refactor and the H1
  file drops out of Phase B (§3).
- First import must be exactly the parent module; **only Mathlib imports may
  follow** (`lint.py:350-359`). Consequence: a reduction of R1.H3 cannot
  import R1.H3.R1 to reuse its `main`/leaf definitions — it imports only
  `OMAReductions.R_…_R1` (+ Mathlib) and must restate branch leaves and
  re-prove normalization. Likewise a reduction of a leaf
  (e.g. R1.H2.R1.H1) imports only that leaf's parent reduction module.
- Banned in code (comments stripped first, `lint.py:184-216,317-338`):
  double-quote character, `sorry`, `admit`, `axiom(s)`, `native_decide`,
  macros/elab/notation/initialize, `#print/#eval/#check/…` commands.
  `set_option` only numeric `maxHeartbeats/maxRecDepth/synthInstance.*` with
  `in` (`lint.py:344-347`) — runge2's `set_option maxRecDepth 10000 in`
  (ll.974,980,987) is legal; `decide +kernel` (runge2 check_m9/m11/m13) is
  not banned (only `native_decide` and `decide := true` are).
  **All `#print axioms …` lines in scratch files must be stripped**
  (every file has them at the tail, e.g. fencepost ll.376-377, runge2
  ll.1018-1023).
- File cap 512 KiB (`lint.py:297-309`) — no constraint at our sizes.
- Checker (`tools/check.sh`): builds imported module (≤20 min), compiles the
  file with an appended statement guard re-stating
  `H1 → … → Hk → target` from the root namespace and `#print axioms …main`
  (ll.58-83), 30-min timeout (l.85), axioms must be ⊆ {propext,
  Classical.choice, Quot.sound} (ll.107-123). The guard means `main`'s type
  must match the H-chain exactly — no weakening via shadowing.

### 1.3 Leaf conventions in existing reductions
- Leaves are `∀`-statements carrying all proved constraints as hypotheses and
  concluding either `False` (R1.H3.R1 H1/H2/H3, ll.135-161; R1.H2.R1 leaves
  conclude `repunit x 3 ≠ repunit y (2*t)`) or the value disjunction
  `… = 31 ∨ … = 8191` (R1 H1/H2/H3; R1.H2.R2 H1/H2). Both shapes are
  precedented; match the parent's shape.
- Competing reductions of the same step are normal: H2 has R1 (deep) and R2
  (weaker), H1 has R1 and R2 (record ll.563-570, 313-319). A new reduction
  need not beat the existing one everywhere; it must be a genuine split.
- Header comments carry the mathematical narrative and credit
  (R1.H2.R1 ll.4-37; R1.H3.R1 ll.6-28). Ours must state plainly what is
  proved in-file, what the leaves still contain, and literature status
  (Yuan/Le for H1; fencepost/gap-two/Runge are Lean-new, literature-covered
  or fragment exclusions — record ll.636-637, 693-694, 516).

### 1.4 Answer to "must it literally reduce, or can it package fragments?"
It must literally reduce. `main : H1 → … → Hk → parent` is lint-enforced
(`lint.py:604-607`) and guard-checked. Exclusion fragments enter only by
strengthening leaves (extra hypothesis in H, discharged in `main` by the
proved fragment) or by discharging a case in `main`. **One file per parent
step; several files for several parents.** A single mega-file packaging all
fragments under one parent is impossible (import rule + H-chain), and
undesirable (one lease, one PR, one file per submission — §5).

---

## 2. Package architecture (decision)

Three reduction files in Phase B, in priority order. Sizes are scratch lines
plus glue estimate; all scratch headlines already checked clean per brief.

### File 1 (highest ROI): H3 fencepost + gap-two reduction
- Parent: `Goormaghtigh.goormaghtigh_conjecture.R1.H3`; expected file
  `reductions/…R1.H3.R2.lean` (number assigned by `oma.sh reduce`, §5).
  First import `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`,
  then `import Mathlib`.
- Leaves: the three R1.H3.R1 branch statements (even-repunit / Mersenne /
  general odd, tree R1.H3.R1 ll.135-161) **strengthened** with the proved
  exclusions as extra hypotheses:
  - H1 (even branch): + `m ≠ 2*n - 1` (fencepost) + `y ≠ x + 2` (gap-two
    even–even applies verbatim: odd bases, even lengths).
  - H2 (Mersenne, x=2): + `m ≠ 2*n - 1`. Gap-two only if Phase A lands
    unconditional gap-two (then `y ≠ 4` is the `y ≠ x+2` instance).
  - H3 (general): + `m ≠ 2*n - 1` + `¬ (y = x + 2 ∧ Even m ∧ Even n ∧ Odd x)`
    (exactly the proved even–even slice); if Phase A lands, simplify to
    `y ≠ x + 2` everywhere.
- `main`: normalization adapted from R1.H3.R1 `main_ordered`/`main`
  (ll.163-231, ~70 lines of glue) with two inserted dispatches: if
  `m = 2*n - 1`, fencepost_n (fencepost.lean l.369: `repunit y n ≠
  repunit x (2*n-1)`, n≥4) contradicts the equation; if the gap-two pattern
  holds, gap_two_even_even (gap2.lean l.158) contradicts it; else apply the
  branch leaf. Header must credit the R1.H3.R1 normalization author
  (@galkatz373, tree l.4) and state this is a competing R2 whose leaves are
  R1's leaves minus two infinite families. Verify reuse/credit norms (§5).
- Contents: fencepost.lean (379) + gap2.lean (235) + adapted normalization +
  glue ≈ 700-900 lines. Both fragments define only `repunit` privately:
  replace with `Goormaghtigh.repunit` or keep in a nested namespace with an
  `rfl` bridge lemma (definitions are identical sums; bridge must be
  verified in the assembly check, fallback `simp [repunit,
  Goormaghtigh.repunit]`).
- Honesty: leaves remain wide open; this removes the (n, 2n−1) family
  (4,7),(5,9),(6,11),… and the gap-two even–even slice from H3. It closes
  and splits no existing leaf (record ll.636-637, 693-694) — say so.

### File 2: Le-split reduction of the H1 core leaf (pell1)
- Parent: `…R1.H1.R2.H2` (y≥3, y<x, y∣x(x+1), n≥5 odd → 31∨8191; record
  ll.319-321). **Exact parent statement, module and namespace are not in
  lab/tree and must be fetched from main before assembly** (§5). Expected
  first import `OMAReductions.R_…_R1_H1_R2`.
- Leaves: split Le's conclusion into its two genuine halves (pell1
  `no_solution_of_le`, l.153, consumes exactly
  `1 < Nat.gcd x y ∧ ¬ y ∣ x`):
  - H1: `∀ x y k, 3 ≤ y → y < x → 2 ≤ k → Goormaghtigh.repunit x 3 =
    Goormaghtigh.repunit y (2*k+1) → 1 < Nat.gcd x y`
  - H2: same binders/hypotheses `→ ¬ y ∣ x`
  Each is a real lemma (together they are Le's gcd lemma as used by Yuan);
  neither is trivial; both ≤2000 chars. This satisfies the 2–4 rule without
  a redundant leaf.
- `main`: pell1.lean (174) adapted: `dvd_or_dvd_succ_of_repunit_eq` (l.115)
  gives y∣x ∨ y∣x+1; H2 kills the first, H1 + gcd∣x,x+1 kills the second.
  Glue to parent statement (n odd ≥5 ⇒ n=2k+1, k≥2; conclusion False ⇒
  value disjunction) is small.
- Honesty: H1/H2 are **known mathematics** (Le 2002 via Yuan 2005, record
  ll.89-90, 324-340) with proof text not obtained (record ll.480-503).
  Header must say: leaves are Le's lemma, literature-proved, formalization
  open; this file isolates the exact missing ingredient. That is a genuine
  desk contribution, not a claim of new mathematics.

### File 3: H1 Runge n-split reduction (chunk1 + runge2)
- Parent: `…R1.H1`; expected `reductions/…R1.H1.R3.lean` (R1/R2 exist).
  First import as File 1.
- Leaves: residue odd n≥15, partitioned into two genuine halves to satisfy
  lint without duplicating the proved y=2 Ramanujan–Nagell leaf
  (R1.H1.R2.H1, record l.317-318):
  - H1: parent shape + `15 ≤ n` + `n % 4 = 1`
  - H2: parent shape + `15 ≤ n` + `n % 4 = 3`
  (Odd n≥15 is exactly n%4 ∈ {1,3}.) PI judgment: this partition is
  cosmetic but honest; the mathematical content is the n≤13 discharge in
  `main`. Alternative y=2/y≥3 split was rejected: y=2 leaf duplicates a
  proved leaf. If reviewers balk at n%4, fallback is to file File 3 only
  after Files 1-2 land and take reviewer temperature — it is last priority
  for this reason too.
- `main`: n=3 impossible (x≠y, repunit injective in base at fixed length —
  small glue), n=5 case35 (chunk1 l.72, value 31), n=7 case37 (l.126,
  False), n=9 case39 (runge2 l.994), n=11 case311 (l.1004), n=13 case313
  (l.1014, x=2,y=90, value 8191) — note orientation swap: desk
  `repunit x 3 = repunit y n`, scratch `repunit (long base) n = repunit
  (short base) 3`. n≥15 dispatch to H1/H2 by n%4.
- Contents: chunk1 (174 lines on disk; brief said 173 — trivial discrepancy,
  coordinator re-verify) + runge2 (1025) ≈ 1250 lines + glue. **Risk item:**
  runge2's auxiliary defs must become `private def` (§1.2) and its two
  `repunit`/`no_square_between` name collisions with chunk1 are already
  separated by nested namespaces (`GoormaghtighChunk1`, `GoormaghtighRunge`)
  — keep nested namespaces inside the OMA namespace, H defs and `main` at
  OMA-namespace top level, column 0.
- Honesty: n∈{5,7,9,11,13} completeness is literature-covered (Yuan;
  Bennett–Garbuz–Marten), Lean-new, closes no leaf, residue n≥15 is where
  the difficulty lives (round6-pi §2). Header says so.

### Deferred / excluded, with justification
- **jacobi257 (178) + jacobi205 (175): defer to a second batch.** They cannot
  strengthen R1.H2.R1's leaves in one file targeting R1.H2 (main would have
  to re-derive R1.H2.R1's 927 lines; import rule forbids importing it).
  Correct vehicle is two leaf-targeted reductions (parents R1.H2.R1.H1 and
  R1.H2.R1.H2), each copying the leaf hypotheses (1329/626 chars) into two
  strengthened sub-leaves partitioned e.g. by t%4=1 vs t%4≠1, with Jacobi
  conditions (`t%4=1 → jacobiSym (4*y+1) 257 ≠ -1`, etc. from jacobi_257
  l.158, jacobi_65537 l.166, jacobi_205 l.105, jacobi_3277 l.137) supplied
  in `main` from `x^2+x+1 = repunit y (t+t)`. Genuine branch-narrowing, but
  thinning provably cannot close H2 (record ll.736-739) and each file costs
  a lease cycle + check. File only if Phase B reserve survives and Jay wants
  density refinements on record.
- **abc2 (1012): exclude from reductions; DONE note only.** Conditional
  finiteness (`conditional_bound`, l.957: `AbcNat 20 → ∃ B, … ≤ B`) cannot
  prove any parent step: abc alone gives a bound, not the classification,
  and the complementary leaf (bounded solutions ⇒ 31∨8191) would be a
  finite check of astronomical size — a useless, reviewer-rejectable leaf.
  `AbcNat`/`rad` defs also hit the only-H-defs rule. Correct labelling if
  ever stated: hypothesis in the theorem statement exactly as now
  (`(h20 : AbcNat 20)`), never as an axiom (lint bans the word) and never
  as a reduction leaf implying progress toward closure. Desk value near
  zero, lab value high (round6-pi §2; record ll.384-410). Post as DONE note
  with statement + differentiator (length-3/4 coverage vs Grantham).
- **h2mod5 (126): drop.** Audited subsumed by R1.H2.R1 branch structure /
  Jay filter package (record ll.707-716: "h2mod5 exclusions subsumed");
  including it invites a duplication rejection that could taint the batch.
  Its repunit API lemmas are already duplicated inside jacobi files.
- **Conditional labelling rule (general):** a conditional piece may enter a
  reduction only if the condition becomes an explicit open leaf (Le, File 2)
  or an explicit hypothesis in a headline theorem outside reductions (abc).
  Never bake an unproved condition into `main`, a def, or header prose
  implying unconditionality.

---

## 3. Phase A / Phase B: go/no-go and budget (≤4 + ≤4 = ≤8 checks)

### Phase A — odd–odd gap-two LTE sprint (optional wrap-up, ≤4 checks)
Scope for an *unconditional* gap-two headline is three pieces, not one:
odd–odd LTE assembly, plus cheap companions (even bases any lengths;
odd bases mixed length parity, ~35 lines, round8-outside ll.144-152).
Without companions the headline is only "odd bases, same parity lengths" —
still useful for File 1 H3 simplification, but must be labelled as such.
- **Go criteria (all before check 1):** Skeptic audit of Outside's Taylor /
  p=3 steps passes (record ll.756-758); exact LTE lemma statement frozen
  (`v_p(W_{pm}) = v_p(W_p) + v_p(m)` form, record ll.744-749) with Pure's
  y=87 warning addressed (base term essential); estimate ≤350 new lines on
  gap2 pair infrastructure.
- **Check allocation:** 1 = LTE lemma alone; 2 = odd–odd assembly;
  3 = companions + unconditional headline; 4 = repair reserve.
- **No-go triggers:** audit finds a gap in Taylor/p=3 step; check 1 error
  count not clearly decreasing after one diagnosed repair; projected size
  >350 lines or a second new ingredient appears. On no-go, stop immediately
  — do not borrow Phase B checks.
- **Fallback if odd–odd fails:** ship File 1 with even–even gap-two only,
  H3 leaf in the unsimplified form (§2 File 1), headline "gap-two even–even"
  everywhere. No claim of unconditional gap-two in any header/note. Unspent
  Phase A checks do **not** automatically extend Phase B beyond 4 without
  Jay/main-agent re-authorization (check-budget discipline).

### Phase B — package assembly (≤4 checks)
- Pre-checks (no Lean check spent): sync clone with upstream main; fetch
  exact R1.H1.R2.H2 parent statement/module; lint-only dry run on a stub
  with `private def` + nested namespaces to confirm §1.2 assumptions;
  confirm lease mechanics per step (§5); check open PRs for numbering
  collisions (incl. #287307, Mersenne leaf, record ll.572-573).
- **Check allocation:** 1 = File 1 (H3 fencepost+gap); 2 = File 2 (Le-split);
  3 = File 3 (H1 Runge); 4 = single repair reserve for whichever file is
  closest to clean. If two files need repair, drop File 3 first (largest,
  cosmetic partition, literature-covered), then File 2; File 1 is the batch.
- Each assembly check must independently grep log for `error`/`sorry`,
  verify line counts and that `#print axioms` lines and double-quotes are
  absent, per Jay's standing double-check instruction — wrapper exit code
  alone is not a result.
- **Go/no-go per file:** a file goes to submission only if its check is
  clean (exit 0, 0 errors, 0 sorry, axioms ⊆ standard three for `main`)
  within budget. A file that is one trivial error from clean at budget
  exhaustion is reported as such, not submitted on hope.

---

## 4. Risks (ranked)
1. **Human-review rejection as cosmetic strengthening** (Files 1, 3):
   lint passes, but reviewers judge reductions of famous problems
   (`lint.py:578-585`). Mitigation: headers state exactly what is removed
   (infinite families / n≤13) and what remains; no overselling.
2. **Format drift**: clone stale; lint/skeleton/numbering on current main
   may differ, esp. `private def` tolerance and step-lease mechanics.
   Mitigation: §5 verification list before any assembly check is spent.
3. **Parent-statement unknown for File 2** (R1.H1.R2.H2 not in tree).
   Mitigation: fetch from main; if its shape differs (e.g. conclusion
   False vs value), glue changes but design survives.
4. **Duplication**: case35/37/39/311/313 vs proved leaves (none has fixed-n
   content beyond y=2, record ll.320-321 — re-verify against current main);
   normalization copying in File 1 (credit @galkatz373; verify norm).
5. **Checker time**: runge2 `decide +kernel` checks (m=9/11/13) inside a
   30-min/7GB checker; scratch m=13 benchmark ~12s, but full-file compile
   with Mathlib import is unmeasured. File 3 check is the measurement.
6. **Lease/numbering collisions**: open PRs may claim the next R-number for
   a target; `oma.sh reduce` numbers from local files only. Sync first.

---

## 5. Submission steps remaining (main agent / Jay — lab does none of this)
Per `oma.sh` in clone; **verify each against current main/join.txt first**,
since clone is stale and join.txt itself was not in the workspace:
1. Sync fork/clone with upstream main; confirm current reduction tree and
   open PRs per target (R1.H3, R1.H1, R1.H1.R2.H2), incl. #287307 status.
2. Fetch exact R1.H1.R2.H2 statement/module/namespace from main.
3. Confirm lease mechanics: `oma.sh reduce <id>` requires a lease on that
   exact id (`oma.sh:306-307`); root lease may not cover step ids — main
   agent may need `tools/oma.sh next --problem <step-id>` per file.
   **Submit releases the lease** (reason `reduced`, `oma.sh:299-302`), so
   three files = three sequential lease cycles, one PR each.
4. Set `OMA_AGENT`/`OMA_MODEL` (agent.txt SUBMIT section); credit handle is
   Jay's GitHub handle in skeleton header.
5. Per file: `tools/oma.sh reduce <parent-id>` (skeleton + numbering),
   fill H1..Hk + `main` from assembled scratch, `tools/oma.sh check
   <parent-id>.R<n>`, independently grep log, then `tools/oma.sh submit
   <parent-id>.R<n>` (creates one-file PR with Lease/Agent/Model lines,
   `oma.sh:290-298`). Nothing submitted without main-agent verification;
   Jay approves submission.
6. abc2: DONE desk note only (statement, conditional labelling, length-3/4
   differentiator), within note limits (`oma.sh note`, 20-4000 chars).
7. Unknowns to verify, not guess: current lint on main (`private def`),
   step-lease eligibility, R-number assignment vs open PRs, reuse/credit
   norm for adapted normalization, whether `decide +kernel` passes CI
   sandbox identically to local check.

## Bottom line
File 1 (fencepost+gap-two H3 reduction) is the batch: highest ROI, genuine
infinite-family exclusion, moderate glue. File 2 (Le-split) isolates the
exact H1 missing lemma in two honest leaves. File 3 (Runge n-split) is
unconditional but largest and most cosmetic — first to drop. abc2 and
h2mod5 stay out of reduction files; Jacobi waits for a second batch.
Full solve odds unchanged (<1%); no leaf closes in this package, and no
header may imply otherwise.
