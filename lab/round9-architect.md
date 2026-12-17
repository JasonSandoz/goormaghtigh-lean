# Round 9 — Proof Architect: reduction submission package assembly plan

Phase B. Inspection only: no Lean files edited, no Lean checks run. All counts
below are from grep/wc on the files as they stand 2026-12-16, logs read as-is.

## 0. Headline findings

1. **The package cannot be one reduction file.** The nine files span four
   different parents in the tree (H1/Yuan core, H2 even-length, H3 both-long,
   and a global abc-conditional bound). The reduction format (from
   `lab/tree/*.lean` + `agent.txt`) is: one file per step, importing the
   parent reduction module `OMAReductions.R_<...>` (plus `Mathlib` if needed,
   as `R1.H2.R1.lean` does), namespace `OMA.R_<...>_R<k>`, `def H1..Hk : Prop`
   (2–4 hypotheses per the brief), and
   `theorem main : H1 → … → <parent step type>`. A single file mixing H1/H2/H3
   fragments has no parent step for `main` to conclude. **Plan: up to four
   reduction files** (§2), each self-contained; the shared repunit API is
   duplicated per file because sibling-reduction imports are not in evidence
   in the tree files (only parent-module imports are).
2. **Checker hygiene is already nearly perfect.** Every file: `import Mathlib`
   only, 0 double-quote characters, 0 `sorry`, 0 `native_decide`, no
   macro/syntax/elab/notation/attribute/`axiom` declarations, no `private`.
   The *only* banned constructs present are the `#print axioms` lines
   (33 total), which must be stripped. `set_option maxRecDepth 10000 in`
   (runge2, ×3) is explicitly sanctioned by `agent.txt` ("decide …
   (set_option maxRecDepth N in, if needed)") — keep.
3. **One bridge lemma is owed in every file:** scratch `repunit` is a local
   definition, *not* `Goormaghtigh.repunit`. The bodies are character-identical
   to upstream (`∑ i ∈ Finset.range digits, base ^ i`, per `agent.txt`), so
   the bridge is `theorem repunit_eq : repunit b d = Goormaghtigh.repunit b d := rfl`
   (or just state the H's and `main` in scratch `repunit` and convert once).
   This is the only genuinely new proof content in assembly; everything else
   is cut/paste/rename. It has not been Lean-checked in that form — budget it
   into check #1.
4. **Port direction is favourable.** Scratch pin v4.37.0-rc1 is *newer* than
   submission pin v4.33.1. The deprecations visible in the logs
   (`push_neg` → `push Not`, `if_pos`/`if_neg` → `ite_eq_left`/`ite_eq_right`)
   are deprecations *introduced after* v4.33.1: the old names in our files are
   the correct names at the submission pin. **Do not apply the log-suggested
   renames** — `push Not` / `ite_eq_left` would likely *break* the port.
5. **No v4.33.1 Mathlib build exists on this machine** (§3), so a port-check
   first needs a Mathlib cache fetch. Exact commands given; coordinator runs.

## 1. Per-file inspection

All files: line 1 `import Mathlib`, single namespace, `end <ns>` last line,
0 double-quotes, 0 sorry, 0 native_decide. Axiom status is from the existing
`.log` files (not re-verified by me; logs show exactly
`[propext, Classical.choice, Quot.sound]` for every `#print axioms` headline).

| file | lines | namespace | open | #print axioms (strip) | decide | norm_num / omega | headlines |
|---|---|---|---|---|---|---|---|
| chunk1.lean | 174 | GoormaghtighChunk1 | — | 2 (L171–172) | 0 | 9 / 4 | case35, case37 |
| runge2.lean | 1025 | GoormaghtighRunge | Finset Polynomial | 8 (L273–274, 1018–1023) | 3 plain (L216,227,228, tiny `Nat.choose`) + 5 `decide +kernel` (L316, 957, 978, 984, 990) | 17 / 62 | runge_ceiling, case39, case311, case313 (+ centralBinom_convolution, no_solution_m13_of_check, rungeD_pos/lt) |
| pell1.lean | 174 | GoormaghtighPell | — | 3 (L170–172) | 1 plain (L85, trivial) | 0 / 8 | pell_congruence, dvd_or_dvd_succ_of_repunit_eq, no_solution_of_le (conditional on Le hypothesis `hle`) |
| abc2.lean | 1012 | GoormaghtighAbc | Finset | 7 (L182–183, 1006–1010) | 0 | 23 / 144 | case34, case1_bound, case2_bound, conditional_bound, conditional_bound_of_abcReal (conditional on `AbcNat 20` / `AbcReal`) |
| fencepost.lean | 379 | GoormaghtighFencepost | — | 2 (L376–377) | 0 | 6 / 23 | fencepost, fencepost_n |
| h2mod5.lean | 126 | GoormaghtighH2 | — | 3 (L122–124) | 3 plain (L69 ZMod 5 ∀-check, L84, L116; all tiny) | 3 / 1 | repunit_mul_length, h2_mod5_neg_one, h2_mod5_one |
| jacobi257.lean | 178 | GoormaghtighJacobi257 | — | 4 (L173–176) | 4 plain `by decide` (L161,169; small numerals) | 3 / 4 | jacobi_transfer_sq, jacobi_pow_add_one, jacobi_257, jacobi_65537 |
| jacobi205.lean | 175 | GoormaghtighJacobi205 | — | 2 (L172–173) | 2 plain `by decide` (L128,164) | 2 / 6 | jacobi_205, jacobi_3277 |
| gap2.lean | 235 | GoormaghtighGapTwo | — | 2 (L232–233) | 0 | 2 / 11 | pell_no_exactly_one_dvd, gap_two_even_even |

Total: **3478 lines**, 33 `#print axioms` lines to strip. (Brief said chunk1
173; actual 174.) No file imports anything besides Mathlib — in particular no
TauCeti import anywhere, so "Mathlib-only" is satisfied as-is. Warnings in
logs are cosmetic (unused simp args/tactics, deprecations noted above); no
errors, no sorry in any log.

Notes per file:
- **runge2** is the only file with `set_option` (maxRecDepth, ×3, guarding the
  three finite checks) and the only checker-time risk (§4). Its `repunit` def
  sits at L854, late in the file; the Runge machinery above it is
  repunit-free.
- **abc2** already contains a copy of chunk1's API + `case35` (see §2), so
  chunk1 is not needed alongside abc2.
- **h2mod5** is subsumed (Round 8 audit) as mathematics, but its
  `repunit_mul_length`/`repunit_dvd_of_dvd` API is the same API jacobi257/205
  carry; include the file's exclusions only if the H2 reduction wants the
  mod-5 narrowing stated — it costs 126 lines and adds no risk. My
  recommendation: include, since the H2 file is small anyway and the
  narrowing is real, but label it subsumed-by-R1-package in the header so
  reviewers are not misled about novelty.
- **pell1 / abc2 headlines are conditional** (`hle`, `AbcNat 20`). In
  reduction format this is a feature: the condition becomes an `H` def. It
  must never be stated unconditionally in headers.

## 2. Merge plan: four reduction files

### Duplicate definitions (measured, block-hash comparison)

`repunit` is defined in **all nine files with the identical body**
`∑ i ∈ Finset.range digits, base ^ i` (runge2 wraps it over two lines;
pell1's block hash differs only because a doc comment follows). No conflict:
one copy per assembled file, verbatim.

Duplicated lemmas (same name; identical body unless noted):
- `repunit_add_length` ×5 (chunk1, abc2 — one variant; h2mod5, jacobi257,
  jacobi205 — another variant; both 8 lines, same statement)
- `repunit_mul_length`, `repunit_dvd_of_dvd` ×3 each (h2mod5, jacobi257,
  jacobi205; `repunit_dvd_of_dvd` bodies differ slightly, 5/8/9 lines)
- `sub_one_mul_repunit_add_one` ×3 (chunk1 = abc2 identical; gap2 variant)
- `repunit_three` ×3 (chunk1 = abc2; runge2 variant), `no_square_between` ×3
  (chunk1 = abc2 identical; runge2 longer variant, 18 vs 10 lines)
- chunk1 ⊂ abc2 almost entirely: `repunit_succ`, `repunit_succ'`,
  `repunit_five`, `repunit_seven`, `repunit_two_mul`,
  `lt_of_sq_lt_sq_of_nonneg`, `case35` (abc2's copy is longer — 65 vs 54
  lines incl. spacing/doc; statement same). abc2 lacks only `case37`.
- `jacobi_transfer_sq` ×2 (jacobi257 34 lines, jacobi205 33 lines — near
  identical, keep jacobi257's, check jacobi205's uses typecheck against it;
  this is a real merge edit, budget for it).

### Namespace strategy (minimal-edit)

Per file: replace the scratch namespace line with
`namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_<...>` matching the
parent step, keep every declaration name and body **verbatim** inside it
(tree files do exactly this; helpers need not be `private` — R1.H2.R1 leaves
most non-private). Do not rename lemmas during assembly: renaming is where
port errors breed. Add at the end, before `end`: the `repunit_eq` bridge
(if H's are stated with `Goormaghtigh.repunit`), `def H1..Hk`, and
`theorem main`. Header comment in tree style: reduction id, parent step,
credit line, honest summary of what is proved vs hypothesised. No
double-quotes anywhere in headers (current files have none — keep it that
way; watch apostrophes are fine, quotes are not).

Where two scratch files merge into one reduction file, their namespaces
differ, so either (a) nest both namespaces inside the OMA namespace and
qualify cross-references in `main`, or (b) flatten into one namespace and
delete duplicate decls. (b) is cleaner for reviewers and shorter; the
deletions are exactly the duplicates listed above. Risk: a deleted
"duplicate" whose body variant was load-bearing (e.g. runge2's longer
`no_square_between`). Mitigation: keep the *longer/more general* variant,
delete the other, and let check #1 arbitrate. Order of sections within a
file: header → imports (parent module, then Mathlib) → namespace → repunit
API (once) → file bodies in dependency order → bridge → H defs → main → end.

### The four files

**File A — H1/Yuan core** (parent: R1.H1.R2.H2, the y≥3 odd-n leaf).
Contents: pell1 (174) + runge2 (1025) + chunk1's `case37` only (~50 lines;
case35/API already… no — runge2+pell1 do not contain case35; include chunk1
whole and dedupe against runge2's `repunit_three`/`no_square_between`).
Reduction shape: H1 = Le's lemma split as two hypotheses if the 2–4 rule is
enforced (H1: `1 < Nat.gcd x y`, H2: `¬ y ∣ x`, in leaf variables), or one
H = `hle` verbatim. `main` = `no_solution_of_le` + case analysis; runge2's
case35/37/39/311/313 and `runge_ceiling` go in as proved narrowing
(fixed-n exclusions) — honestly, they are not needed by `main` if Le is
hypothesised for all k≥2. Architect's call: either (i) state H-Le only for
k≥7 (n≥15) so the Runge/chunk1 cases genuinely discharge n ∈ {5,7,9,11,13}
in `main` — this makes every included line load-bearing and the reduction
strictly stronger; or (ii) drop runge2/chunk1 from File A and file them
separately. I recommend (i): it is the only shape where the package's
largest file earns its place. Estimated size: ~174+1025+174 − ~40 dup/print
+ ~60 header/H/main ≈ **1390 lines**.

**File B — abc-conditional finiteness** (parent: root or R1.H3; coordinator
to confirm which step accepts a conditional bound — this is a desk-format
question, not a Lean one). Contents: abc2 alone (1012 − 7 print + ~50
header/H/main ≈ **1055 lines**). H1 = `AbcNat 20` (or `AbcReal`), H2 = the
finite search below `conditional_bound`'s bound. Honest flag: H2 as stated
is not feasibly dischargeable by `decide` (bound is astronomically large);
the file's value is certifying Jay's argument modulo abc, and the header
must say so. If the desk rejects known-open hypotheses as reduction H's,
this file does not submit — fallback is a DONE note with the code.

**File C — H2 Jacobi/mod-5 narrowing** (parent: R1.H2.R1.H1 and/or .H2 —
the two open even-n leaves; possibly one file per leaf, sharing the body).
Contents: jacobi257 (178) + jacobi205 (175) + h2mod5 (126), dedupe API
(~35 lines) and one `jacobi_transfer_sq` (~33) → ~410 + ~60 header/H/main
≈ **470 lines**. Shape: new H = old leaf statement *plus* the proved extra
constraints (jacobi_257/65537/205/3277 ≠ −1 in the relevant t-classes,
mod-5 exclusions); `main` derives the constraints from the leaf hypotheses
and applies H. This is a genuine (if modest) narrowing; header must state
the Round 7/8 verdict that congruence/Jacobi thinning alone cannot close H2.

**File D — H3 fragment exclusions** (parent: R1.H3.R1.H1 even-even leaf for
gap2; fencepost lengths (n, 2n−1) straddle parity classes, so fencepost
attaches to whichever H3 leaf the coordinator targets, or both).
Contents: fencepost (379) + gap2 (235), dedupe `repunit` +
`sub_one_mul_repunit_add_one` variant (~10) → ~600 + ~60 ≈ **660 lines**.
Shape: as File C — H = leaf + exclusion constraints, `main` applies.
Phase A odd-odd gap-two, if it lands, slots into File D after gap2
(its API needs are the same repunit def; add its lines to the estimate).

**Totals:** ~3575 lines across four files (vs 3478 scratch; duplication of
API across files roughly cancels dedupe within files). A hypothetical
single file would be ~3450 lines but has no valid `main` — rejected.
If the desk allows only one submission at a time, priority order by
load-bearing-ness: A, C, D, B.

## 3. Toolchain port risks (v4.37.0-rc1 → v4.33.1)

### Pins found locally (exact)
- Scratch: `~/workspace/que-audit/repos/TauCeti/lean-toolchain` =
  `leanprover/lean4:v4.37.0-rc1`; its Mathlib package pin is the same.
- Submission: `~/workspace/que-audit/repos/formal-conjectures/lean-toolchain`
  = `leanprover/lean4:v4.33.1` (matches the record's "v4.33.1-era").
  `~/workspace/open-math-agents/` itself has **no** `lean-toolchain` (it is
  the website repo); the pin lives in its formal-conjectures clone.
- Installed elan toolchains: **both** `leanprover--lean4---v4.33.1` and
  `leanprover--lean4---v4.37.0-rc1` are present in `~/.elan/toolchains/`.
- **No Mathlib build at v4.33.1 exists locally**: the formal-conjectures
  clones have no `.lake/packages/mathlib`, and no `Mathlib.olean` was found
  under `~/workspace` at search depth 6. The v4.33.1 Lean binary alone
  cannot check `import Mathlib` files. A cache fetch is required before any
  port-check.

### Logged drifts (research-record.md) vs what's actually in the files
Record lines 111–113, 298, 451–452, 548: "name drift vs submission pin is a
budgeted port-check risk"; logged names: `Nat.dvd_sub`, `le_or_gt`,
add_lt_add orientation, coeff_monomial form, sum_image f/g swap; runge1's
antidiagonal/negOnePow names flagged as drift-prone kind. Grep of the nine
package files:
- `Nat.dvd_sub`: abc2 L480, L486 (2 uses). Signature/orientation is the risk,
  not existence.
- `le_or_gt`: abc2 L969 (1 use).
- `add_lt_add` / `add_lt_add_left`: fencepost L107, abc2 L344 — orientation
  risk as logged.
- `coeff_monomial_apply`: runge2 L454, 467, 673 (3 uses).
- `Finset.sum_image` with named `(g := …)`: runge2 L538 (1 use) — the logged
  f/g-swap risk lives here.
- antidiagonal: runge2 ×8 (`mem_antidiagonal`,
  `Finset.Nat.sum_antidiagonal_eq_sum_range_succ` L122, 555);
  negOnePow: runge2 L61 (comment), `Int.cast_negOnePow` L72.
- `Ring.choose` API: runge2 L24–86 (`Ring.choose_zero_right`,
  `Ring.choose_neg`, `Ring.choose_natCast`, `Ring.add_choose_eq`) — a
  comparatively young Mathlib API; treat as drift-prone.
- `jacobiSym`: 33 uses across jacobi257/205. Also used in tree file
  R1.H2.R1 (`jacobiSym (4*y+1) 241`), which is on main at the submission
  pin — so the name and basic API demonstrably exist at v4.33.1. Lower risk.
- `Nat.primeFactors` API: abc2 L23–107 (`primeFactors_pow`,
  `prod_primeFactors_dvd`, `primeFactors_mono`,
  `prod_primeFactors_gcd_mul_prod_primeFactors_mul`). Mature API, low risk.
- `geom_sum_succ`, `geom_sum_mul_add`, `geom_sum_mul`: chunk1/abc2/pell1/
  runge2, 8 uses. Mature, low risk.
- **Reverse-drift trap (most important):** `push_neg` ×14 and
  `if_pos`/`if_neg` ×34 are deprecated at v4.37.0-rc1 (logs suggest
  `push Not`, `ite_eq_left/right`). At v4.33.1 the old names are current.
  Applying the log suggestions during assembly would *introduce* port
  failures. Assembly rule: **no name modernisation, verbatim bodies.**

I could not grep-verify name existence at v4.33.1: there is no Mathlib
source at that pin on disk (see above). Existence claims above rest on the
tree files (jacobiSym) and API maturity, not verification. The port-check
is the verification.

### Port-check specification (coordinator runs; ≤4 Phase B checks)
One-time setup (network; not a Lean check of our files): in a scratch lake
project pinned to the submission toolchain with Mathlib at the matching
revision, fetch the build cache — e.g. clone formal-conjectures at the
submission commit and run `lake exe cache get` inside it, or create a fresh
project with `lean-toolchain` = `leanprover/lean4:v4.33.1`, require mathlib
at the v4.33.1 tag, `lake update` + `lake exe cache get`. (One of the local
clones' contents was flagged by an execution-risk check in my session; I did
not run, build, or import anything from it, and the coordinator/Jay should
decide which tree to build in.)
Then, per assembled file, from that project's root:
`lake env lean <path-to-assembled-file>.lean`
with output to a log; grep the log for `error` and `sorry` independently
(Jay's standing rule), and confirm the only warnings are cosmetic.
Suggested allocation of the 4 checks: (1) File A (largest, contains the
decide+kernel checks and the bridge lemma pattern), (2) File B (abc2,
`Nat.dvd_sub`/`le_or_gt` live here), (3) Files C+D bodies concatenated in
one scratch check if the desk format allows pre-checking that way, else C,
(4) reserve for the first repair round. If File A passes at v4.33.1, the
bridge-lemma pattern and decide+kernel behaviour are both validated for the
rest.

## 4. Checker-time risk points

- **runge2 `decide +kernel` finite checks** (the real risk): `check_m9`
  x∈[2,128], `check_m11` x∈[2,512], `check_m13` x∈[3,2048], each evaluating
  `Nat.sqrt (discrOdd k x)^2 ≠ discrOdd k x` in the kernel, plus L316
  (base case) and L957 (`discrOdd 6 2 = 181^2`). Prior benchmark (record):
  plain `decide` failed on repunit unfolding; `decide +kernel` proved the
  m=13 range [3,512] in a ~12s check. The submitted `check_m13` range is
  4× wider ([3,2048]) and `discrOdd 6 x` grows with x, so budget
  order-of-a-minute for the three checks together, kernel re-check included
  (`decide +kernel` proof terms are re-evaluated by the kernel — that cost
  is inside the same elaboration, not extra). Against a ~30 min budget this
  is comfortable *if* kernel evaluation speed at v4.33.1 is comparable;
  that is exactly what port-check #1 measures. Mitigation if slow: the
  checks are already isolated at the end of runge2 (L974–992) precisely so
  they can be split or replaced by the modular filter; do not restructure
  pre-emptively.
- **Everything else is light.** No `native_decide`. Plain `decide` uses are
  all tiny (Nat.choose values, ZMod 5 ∀-check over 5 elements, small
  numerals). No numeral ≥ 10^7 appears anywhere. `norm_num` ≤23 lines/file,
  `omega` ≤144 (abc2) — ordinary elaboration load. Polynomial coefficient
  machinery in runge2 (L348–760) is the largest non-decide elaboration cost;
  it checked clean in scratch within the session budgets.
- **Import cost:** `import Mathlib` (whole library) in every file, as in
  tree file R1.H2.R1. Checker presumably has Mathlib prebuilt; memory for
  full Mathlib import is the main 7GB consideration, and it is the same
  cost the tree files already pay. Narrowing imports is possible in
  principle but is a needless edit risk — do not.
- **Serial size:** largest single file ~1390 lines (File A). At even a
  pessimistic sustained 5 lines/sec that is under 5 minutes plus decide
  time. The 30-min budget is not the binding constraint; the port is.

## 5. Assembly checklist (for whoever builds the files)

1. Strip all 33 `#print axioms` lines; grep assembled files for
   `"`, `sorry`, `native_decide`, `#` at line start.
2. Verbatim bodies; no name modernisation (`push_neg`, `if_pos` stay).
3. One `repunit` def per file; delete duplicates per §2, keeping the
   longer variant where they differ (`no_square_between` from runge2,
   `jacobi_transfer_sq` from jacobi257).
4. Add bridge `repunit = Goormaghtigh.repunit` by `rfl`; state H's in
   upstream `Goormaghtigh.repunit` so `main`'s type matches the parent step.
5. Headers: reduction id, parent, credit, proved-vs-hypothesised summary,
   conditionality of Le/abc in plain words, no double-quotes.
6. Port-check at v4.33.1 per §3 before any submission claim; grep logs
   independently; report warnings honestly.
7. Open desk-format questions for coordinator/Jay: (a) does File B's
   abc hypothesis fit reduction rules; (b) one H vs split H for Le in
   File A; (c) which H3 leaf(s) fencepost attaches to; (d) whether C is
   one file or two (per H2 leaf).
