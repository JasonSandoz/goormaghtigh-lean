# LTS lint / submission-readiness audit — R1.H2

Date: 2026-12-19. Branch head audited: `1c3418e` (plus untracked
`agents.md`, read and followed). Read-only audit: no Lean run, no repo
script run (`submission/build_package.py` read only), no push, no
submission. Counts below are textual grep counts (word-boundary regex
for tokens; line-initial `#` for #-commands; raw character count for
double-quote). Textual counts include comments/docstrings — see
"comment-token risk" below; a naive LTS lint may flag those too.

Rules applied: `agents.md` LTS section — single self-contained file
per PR, external repos cannot be imported; forbidden `sorry`,
`admit`, `axiom`, `native_decide`, `macro`, `syntax`, `elab`,
`attribute`, #-commands, any double-quote character; CI budget
30 min wall, about 7 GB RAM; max 3 reductions per problem; standard
axioms only (propext, Classical.choice, Quot.sound), verified from a
separate scratch check, never by #-commands in the submission file;
nothing pushed/submitted without Jason approval.

## Verdict

Nothing in this branch is submittable as an H2 solution or as a new
H2 reduction today, for structural reasons, not token reasons:

1. H2 is still OPEN (`STATUS.md:22`: finite curves Branch A
   t in {6..21}, Branch B t in {7,13,19}, closed_small 52-base gap,
   Zone 3 conditional; "No Left-to-Solve submission").
2. The only H2-shaped draft, 
   `drafts/lefttosolve/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.lean.txt`,
   is explicitly "DRAFT ONLY — NOT SUBMITTABLE" (line 1) and contains
   a code `sorry` at line 61. Its name also collides with the
   existing R1.H2.R2 reduction (see reduction count below).
3. The spectral tail that bounds t is not single-file embeddable:
   adapter 2,743 lines importing OAI modules, `hg` discharge closure
   798 OAI modules / 5,907,114 chars (`drafts/hg_discharge_plan.md:50`),
   at Lean v4.34.1 vs submission pin v4.33.1 (`README.md:130-131`,
   `submission/MANIFEST.md:53`). `drafts/lefttosolve/README.md:56-58`
   already calls embedding "infeasible as-is". That is a CI-budget
   failure before it is a lint failure: 5.9M chars of spectral proof
   in one file will not elaborate in 30 min / ~7 GB.
4. `submission/MANIFEST.md` describes a Round-9 package for other
   steps (R1.H3.R2, R1.H1.R2.H2.R1, R1.H1.R2.H2.R2), NOT H2, and the
   generated files are absent from this branch (`submission/`
   contains only `MANIFEST.md` and `build_package.py`; no
   `submission/*.lean`, no `submission/check/`). It is precedent for
   format, not a ready H2 artifact. Its verification claims
   (`MANIFEST.md:52-67`) are from another checkout/environment and
   must not be quoted as checks of this branch.

The cleanest lint surface in the repo is `lab/tree/` — those files
already satisfy every forbidden-token rule (table below). They are
copies of merged/upstream reduction files, i.e. the format template
for a future R3, not new submissions.

## Forbidden-token counts, candidate files

Columns: sorry / admit / axiom / native_decide / macro / syntax /
elab / attribute / #-commands (line-initial) / double-quote chars.
All counts textual, comments included.

| file | lines | bytes | sorry | admit | axiom | native_decide | macro | syntax | elab | attribute | #cmd | dquote |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| lab/tree/R1.lean | 64 | 3,203 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| lab/tree/R1.H2.R1.lean | 941 | 44,213 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| lab/tree/R1.H2.R2.lean | 148 | 6,115 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| lab/tree/proofs-R1.H2.R2.H1.lean | 46 | 2,188 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| drafts/lefttosolve/...R1.H2.R2.lean.txt | 63 | 2,978 | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| drafts/finite_curves_skeleton.lean.txt | 148 | 6,686 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 0 |
| h2_spectral_adapter.lean | 2,743 | 108,463 | 1 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | 22 | 0 |
| h2_spectral_adapter_v2.lean | 2,776 | 110,257 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 22 | 0 |
| h2_spectral_bridge_full.lean | 3,015 | 120,164 | 2 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | 22 | 0 |
| h2_spectral_hg_full.lean | 2,757 | 109,080 | 1 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | 25 | 0 |
| h2_t22_finite.lean | 150 | 6,736 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| h2_closed_small_52.lean | 1,745 | 63,368 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 |
| h2_y_mod4_eq2_kill.lean | 1,967 | 102,806 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 |
| h2_frontier_62_to_2000_rq.lean | 1,098 | 134,361 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 4 | 0 |
| ct_padic2_chabauty_exact3.lean | 195 | 8,137 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 0 |
| ct_uniform_unit_selmer.lean | 91 | 4,228 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 |
| ct_phi2_formal_group.lean | 128 | 5,748 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 0 |
| h2_n6_chabauty.lean | 316 | 14,052 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 0 |
| h2_n8_chabauty.lean | 231 | 10,132 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 0 |

Repo-wide context (103 `.lean` files, 107,887 lines): sorry 109 in
61 files, admit 0, axiom 16 in 7 files, native_decide 3 in 2 files,
macro/syntax/elab/attribute 0, line-initial #-commands 505,
double-quote 10 chars in 5 files. No file has wholesale
`import Mathlib` at line start in this branch — good for the
minimal-imports rule, but see build_package.py below, which
generates exactly that.

### Comment-token risk (important)

Most nonzero counts above are comments, not code:

- Spectral files: `sorry` at adapter:17 / v2:18 / bridge:18 /
  hg_full:20 and `axiom` at adapter:24-27,296 etc. are header prose
  ("No sorry; #print axioms ..."). The #-commands are real code:
  22-25 `#print axioms` lines at adapter:2717+, hg_full:2720+ —
  these must be stripped from any submission-bound copy and moved
  to a separate scratch check (agents.md rule).
- `h2_closed_small_52.lean:66,101`: both `native_decide` hits are
  comments stating it is NOT used (proof terms are
  `of_decide_eq_true`; 108 `decide +kernel` uses). Code-clean,
  text-dirty.
- `ct_*.lean`, `h2_y_mod4_eq2_kill.lean:27`,
  `drafts/finite_curves_skeleton.lean.txt:22,135`: `sorry` hits are
  prose. Skeleton #-commands at lines 144-146 are real.
- The one real code violation in the candidate set:
  `drafts/lefttosolve/...R1.H2.R2.lean.txt:61` (`sorry` in the glue
  skeleton; lines 1 and 21 are the warning comments).

Recommendation: treat the forbidden list as textual, comments
included, for any file destined for LTS. Do not rely on the LTS
lint being comment-aware; reword headers ("no placeholder proofs",
"standard-axiom check in scratch file") instead of naming the
tokens. This costs nothing and removes a whole class of lint
failure. The same applies to `attribute`: zero hits now, but
`@[...]` attribute syntax is also absent from lab/tree files
(0 occurrences) — keep it that way in submission files until the
lint's exact definition is confirmed, since "attribute" in the
brief may mean the command, the syntax, or both.

## Single-file / import audit

Allowed-shape imports seen in lab/tree (the template):

- `lab/tree/R1.lean:1` imports
  `FormalConjectures.Wikipedia.Goormaghtigh` (upstream statement
  module; root reduction only).
- `lab/tree/R1.H2.R1.lean:1` and `R1.H2.R2.lean:1` import
  `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1` (parent
  step module, supplied by LTS once R1 is merged) plus, for R1,
  15 specific Mathlib modules (lines 2-16). R2 imports nothing
  else — it is the leanest template: 148 lines, H1/H2 defs at
  lines 96/101, `theorem main : H1 → H2 → ...R1.H2` at line 106.
- `lab/tree/proofs-R1.H2.R2.H1.lean:1` imports the parent reduction
  module `OMAReductions..._R1_H2_R2` (leaf proof shape).

Not single-file as they stand (must be inlined or left as leaves):

- Spectral files import `OAI.NumberTheory.Beal.Cyclic.Global`,
  `.Local`, `OAI.NumberTheory.Beal.Jets.Cast` (all four copies),
  and hg_full additionally `SpectralBound.Inequality`,
  `Cyclic.LocalEstimate`, `Cyclic.Bridge` — external repo
  (openai/math), explicitly forbidden to import. Inlining is the
  798-module / 5.9M-char problem above.
- `h2_frontier_62_to_2000_rq.lean` imports four repo-local modules
  (`h2_free_kills`, `h2_real_quad_theory1`,
  `h2_small_unit_and_squares`, `h2_zone5_cuts_and_nagell`).
  Repo-wide, local-module imports are common (e.g.
  `h2_real_quad_theory1` imported by 9 files, `quad_ideal_bridge`
  by 8, `hensel_split` by 7, `h2_free_kills` by 6). Every such
  dependency must be concatenated into the submission file
  (assemble_check.py style) and re-linted as one file; the
  concatenation, not the source file, is the lint target.
- `h2_t22_finite.lean` and the `ct_*.lean` files import only
  specific Mathlib modules — closest to submission shape after
  lab/tree, modulo #-command stripping (ct files) and comment
  rewording.

## submission/build_package.py audit (read only, not run)

The script assembles the three MANIFEST files for other steps. As
an H2 submission tool it is not usable without rework:

1. Wrong root: `ROOT = ~/workspace/goormaghtigh` (line 7), not this
   repo (`goormaghtigh-lean`); outputs to `ROOT/submission`
   (lines 8-9). Running it here would read/write a different tree.
2. Missing inputs on this branch: it reads `lab/tree/R1.H3.R1.lean`
   (line 38) and scratch files `fencepost`, `gap2`, `pell1`,
   `chunk1`, `runge2` (lines 212, 285, 398); lab/tree on this
   branch contains only R1, R1.H2.R1, R1.H2.R2 and the R2.H1 proof.
   The MANIFEST verification (lint ok=true, checks at v4.33.1) was
   done in that other tree.
3. Generated headers use wholesale `import Mathlib` (lines 187,
   217, 290) plus the parent OMAReductions import. That violates
   the minimal-imports convention and is the worst choice for the
   30 min / 7 GB CI budget (full Mathlib import elaboration +
   memory), even if LTS lint permits it.
4. Its transform is not a lint: `scratch()` strips only lines
   starting `import Mathlib` and `#print axioms` (lines 16-19),
   rewrites `def`/`noncomputable def` to `private` (lines 20-21).
   It does not strip or flag other #-commands, `sorry`, `admit`,
   `axiom`, `native_decide`, `macro`, `syntax`, `elab`,
   `attribute`, double-quotes, or non-Mathlib imports; a forbidden
   token in a scratch piece flows straight into the output.
   Check stubs append `#print axioms ...main` (line 444) — correct
   for a scratch check, fatal if that file were submitted.
5. One good precedent: line 398 rewrites `coeff_monomial_apply` to
   `coeff_monomial` for the v4.33.1 submission pin — a reminder
   that every candidate must be checked at the submission pin, not
   only at v4.34.1. MANIFEST.md:63-64 records this exact rename
   breakage.

## Reduction count: R1 / R2 / R3

Per `drafts/lefttosolve/reduction_tree_map.md` (fetched 2026-12-18)
and lab/tree contents:

- Root reduction R1 (@tatashbar): leaves H1 (odd n), H2 (even n,
  this branch), H3 (both lengths at least 4). `lab/tree/R1.lean`
  H1/H2/H3 at lines 26/32/38, main at line 43.
- Step R1.H2 already has two reductions: R1.H2.R1 (@rickmanelius;
  leaves y%6=0 and y%18=2, both open; `lab/tree/R1.H2.R1.lean`,
  H1 line 63, H2 line 84, main line 762) and R1.H2.R2 (@danwahl;
  H1 n=4 PROVED, H2 n at least 6 open; `lab/tree/R1.H2.R2.lean`).
- Therefore a new H2 reduction is R1.H2.R3 — the third reduction
  of this step. Under the brief's "max 3 reductions per problem
  (R1, R2 exist; room for R3)" reading, R3 is allowed and is the
  last slot; there is no R4. Ambiguity to resolve before naming
  anything: agents.md says "max 3 reductions per problem", which
  read literally at root level is already exceeded by the existing
  tree (R1 plus reductions of H1/H2/H3). The operative reading
  must be per step, but confirm against current LTS lint/lease
  mechanics before spending the slot — MANIFEST.md:72-75 likewise
  flags R-number assignment and lease scope as unverified.
- Leaf count: 2-4 leaves, lint-enforced (`MANIFEST.md:8-9`;
  `drafts/lefttosolve/README.md` alternative-shape note). The
  planned R3 split (spectral tail / Branch A / Branch B /
  small-base) is 4 leaves — at the cap. Any fifth leaf (e.g.
  splitting Branch B into C7/C13/C19 separately) breaks the cap
  and must be folded into one Branch-B leaf or handled by a later
  reduction of that leaf.
- Naming collision to fix: the existing draft skeleton is named
  `...R1.H2.R2.lean.txt`, but R2 is taken by @danwahl's reduction.
  Rename any R3 draft accordingly so nobody submits under a taken
  id.

## CI budget implications (30 min, ~7 GB)

- Precedent timings are not comforting: MANIFEST.md:65-67 records
  12-21 min wall per check under CPU throttling (user+sys 3-4 min)
  for files of 237-1,294 lines at the v4.33.1 pin, memory not
  measured. A 4-leaf R3 whose main inlines repo closures
  (y mod 4 kill 1,967 lines; frontier 1,098 lines plus four local
  dependencies; closed_small 1,745 lines) is plausibly in the
  same or worse class before any spectral material.
- `decide` load is the memory/time risk to budget explicitly:
  `h2_frontier_62_to_2000_rq.lean` has 1,303 `decide +kernel`
  uses; `h2_closed_small_52.lean` 108 (and plan.md:95 records a
  decide OOM fix for closed_small_52 v2); `h2_t22_finite.lean`
  36 plain `decide`. Kernel `decide` is axiom-clean but its
  elaboration/kernel-check cost lands inside the same 30 min /
  7 GB envelope. Any R3 main that inlines frontier/closed_small
  must be timed and memory-measured as one file at the submission
  pin by the main agent (serialized check rule), not estimated
  from per-file logs.
- Spectral material is out of budget by orders of magnitude
  (798 modules, 5.9M chars, plus pin mismatch v4.34.1 vs
  v4.33.1). The tail can only enter LTS as a leaf hypothesis
  (labelled, genuine-piece risk noted in
  drafts/lefttosolve/README.md option (a)) or after upstreaming /
  porting the spectral library — not by inlining.
- Wholesale `import Mathlib` (build_package.py headers) should be
  banned in submission files on budget grounds alone; lab/tree
  R1.H2.R1's 15-module import list and R2's parent-only import are
  the model.

## Proposed lint checklist (run before any serialized Lean check)

For a candidate submission file F (single file, exact bytes to be
submitted):

1. Identity: filename is the LTS id (e.g.
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`); parent
   step and R-number confirmed unspent; lease scope confirmed;
   Jason approval recorded. Credits in header: @JasonSandoz,
   Gemini (Google) Neon High theorem guidance, OpenAI/Tariolle if
   spectral material is used.
2. Imports: only the parent `OMAReductions...` module (and, for a
   root file, the FormalConjectures statement module) plus
   specific `Mathlib.*` modules. No repo-local imports, no OAI
   imports, no wholesale `import Mathlib`, no `module` /
   `public import` headers unless LTS lint is known to accept
   them.
3. Forbidden tokens, textual, comments included: zero hits for
   word-boundary `sorry|admit|axiom|native_decide|macro|syntax|
   elab|attribute`, zero line-initial `#` commands, zero
   double-quote characters anywhere in the file. Also zero
   `@[` attribute syntax until lint definition is confirmed.
   Reword comments rather than naming tokens.
4. Shape: exactly one namespace matching the id; leaf defs
   `H1`..`Hk` with 2 at most k at most 4, each a `Prop` with
   concrete hypotheses (no bare-Prop fields); one
   `theorem main : H1 → ... → Hk → <parent step>` (or
   `theorem OMA.solution : <parent step>` for a proof). No other
   top-level `def H...` that could confuse leaf counting.
5. Honesty: every unproved ingredient is a leaf argument or a
   labelled hypothesis field; header states what is proved in
   file, what the leaves assume, and that no leaf is closed
   unless it is. Conditional computations labelled as such.
6. Budget pre-check: line/byte count, `decide` and
   `decide +kernel` counts, largest finite check identified;
   if decide count is in the hundreds, expect a dedicated
   timing/memory run. No file over ~1,500 lines or with
   spectral-scale content goes forward without a measured
   budget argument.
7. Pin check: file is checked at the submission pin
   (Lean v4.33.1 per MANIFEST) as well as repo pin v4.34.1;
   rename breakages (coeff_monomial precedent) fixed in the
   submission copy, not by editing repo files to the old pin.
8. Axiom check from a separate scratch file that imports/copies
   F and prints axioms of `main`/`OMA.solution`; result subset of
   {propext, Classical.choice, Quot.sound}; scratch file is never
   submitted. Check command, exit code, wall time, peak memory
   and log path recorded in STATUS.md by the main agent
   (serialized, one check at a time).
9. Duplication: diff leaf statements against existing R1/R2
   leaves (lab/tree) and open PRs; a reduction that restates an
   existing leaf without strengthening is not worth the R3 slot.

## Proposed lint script outline (not run; for main agent to adopt)

A small standalone script (new file, not a repo script edit),
pure text analysis, no Lean invocation, exit nonzero on any FAIL:

- Inputs: candidate path, expected id, parent module name.
- Checks, each printing PASS/FAIL with line numbers:
  a. filename matches id; file is a single `.lean` file.
  b. import allowlist: regex each `import` line; allow parent
     OMAReductions module + `Mathlib.` prefix; fail on
     `import Mathlib` alone, repo-local, OAI, or unknown roots.
  c. forbidden tokens: word-boundary regex over raw text
     (comments included) for the eight tokens; line-initial
     `#` scan; double-quote character count; `@[` count as WARN.
  d. shape: count `^def H[0-9]+ : Prop`, require 2-4; require
     exactly one `^theorem main` whose statement mentions each
     leaf and the parent step; require namespace line matches id.
  e. budget report (WARN thresholds): lines, bytes, `decide`
     count, `decide +kernel` count, longest line; warn over
     1,500 lines / 100 decide uses.
  f. header checks: credit lines present; no token-naming prose
     (covered by c); statement of what leaves assume present
     (manual checkbox, script only greps for a header block).
- Output: one-screen report suitable for pasting into STATUS.md;
  script itself contains no submission-file content and is never
  submitted.

## Bottom line for R3 planning

Token hygiene is already achievable (lab/tree proves the format;
candidate files need #-command stripping and comment rewording
only). The binding constraints are: (i) R3 is the last reduction
slot for H2 and 4 leaves is the cap, so leaf choice is
irreversible-ish and must be right; (ii) single-file inlining of
repo closures plus decide load must be measured against
30 min / 7 GB at the v4.33.1 pin before committing; (iii) the
spectral tail cannot be inlined and must be a leaf or wait for
upstreaming; (iv) build_package.py is not an H2 submission tool
in its current form (wrong root, missing inputs, wholesale
Mathlib import, no lint) and should not be run for R3 without
the rework above.
