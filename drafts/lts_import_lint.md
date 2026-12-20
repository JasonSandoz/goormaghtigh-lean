# LTS import lint — H2 bridges (9/10)

Date: 2026-12-19. Scope: import/token lint only; no Lean run, no git.
Rules: single self-contained LTS file; only parent
`OMAReductions.*` plus specific `Mathlib.*` imports; no wholesale
`import Mathlib`, no repo-local imports, no external-repo imports;
forbidden textually (comments included): `sorry`, `admit`, `axiom`,
`native_decide`, `macro`, `syntax`, `elab`, `attribute`, line-initial
`#`-commands, double-quote characters. CI budget 30 min / ~7 GB;
submission pin Lean v4.33.1 vs repo v4.34.1 (port check still owed).
Minimal-imports rule: import only what is needed from Mathlib.

## Current bridge import table (textual audit, this session)

| file | lines | imports | non-Mathlib imports | forbidden tokens | `#` lines | `"` | decide |
|---|---:|---:|---|---:|---:|---:|---:|
| reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean | 312 | 16 | parent OMAReductions (allowed) | 0 | 0 | 0 | 2 |
| h2_bridge_glue.lean | 311 | 8 | none | 0 | 0 | 0 | 1 |
| h2_coleman_branchA_p3_bridge.lean | 511 | 4 | none | 0 | 0 | 0 | 3 |
| h2_coleman_exact3_bridge.lean | 319 | 6 | none | 0 | 0 | 0 | 3 |
| h2_coleman_p3_bridge.lean | 314 | 4 | none | 0 | 0 | 0 | 3 |
| h2_coleman_p5_bridge.lean | 510 | 4 | none | 0 | 0 | 0 | 3 |
| h2_assembly_restatement.lean | 114 | 1 | none | 0 | 0 | 0 | 1 |
| h2_c7_certs.lean | 358 | 7 | none | 0 | 0 | 0 | 5 |
| h2_selmer_kernel_cert.lean | 154 | 6 | none | 0 | 0 | 0 | 5 |
| h2_branchB_certs.lean | 406 | 7 | none | 0 | 0 | 0 | 4 |
| h2_spectral_bridge_full.lean | 3229 | 11 | 3 OAI modules (FAIL) | sorry/axiom in header prose | 27 | 0 | 1 |

Verdict: every non-spectral bridge is already LTS-shaped on imports
and tokens. The spectral bridge is the sole import failure:
`OAI.NumberTheory.Beal.Cyclic.Global`, `.Local`, `.Jets.Cast` are
external-repo imports, forbidden in LTS; inlining is the 798-module
closure problem, so spectral stays a labelled leaf hypothesis, never
an import in a submission file. Its 27 `#` lines (`#print axioms`
checks) and header prose naming forbidden tokens must also be
stripped/reworded in any submission-bound copy; axiom checks belong
in a separate scratch file.

## Import lists (exact, for concatenation planning)

- R3 reduction (16): parent + NormNum, NormNum.Prime, Ring,
  Linarith, Positivity, LinearCombination, IntervalCases,
  BigOperators.Group.Finset.Basic, BigOperators.Ring.Finset,
  Nat.Prime.Basic, Nat.GCD.Basic, ZMod.Basic, JacobiSymbol,
  Nat.ModEq, Int.GCD. Minimisation to 10 already audited in
  `drafts/r3_import_audit.md` (batch 1 zero-use removals; batch 2
  JacobiSymbol out / FieldTheory.Finite.Basic in for
  `ZMod.pow_card_sub_one_eq_one`; batch 3 transitive tests).
  Not yet applied/rechecked — do not quote 10 as green.
- Bridge glue (8): BigOperators.Group.Finset.Basic,
  Nat.Factorization.Induction, ZMod.Basic, FieldTheory.Finite.Basic,
  IntervalCases, NormNum, NormNum.Prime, Ring. This is the model
  post-minimisation shape: exact defining modules, no bundles.
- Coleman p3 / p5 / BranchA-p3 (4 each): NormNum, Ring, Linarith,
  BigOperators.Group.Finset.Basic.
- Coleman exact3 (6): above 4 + Algebra.Order.Ring.Abs,
  Algebra.Ring.Parity.
- C7 certs / BranchB certs (7 each): NormNum, Ring, Linarith,
  BigOperators.Group.Finset.Basic, Polynomial.Degree.Defs,
  ZMod.Basic, Polynomial.Resultant.Basic.
- Selmer kernel cert (6): Algebra.Field.ZMod,
  LinearAlgebra.Dimension.Constructions, .Finrank, Data.Matrix.Mul,
  LinearAlgebra.Matrix.Notation, .ToLin.
- Assembly restatement (1): Algebra.Ring.Parity.

Union over non-spectral bridges: 21 distinct Mathlib modules. A
concatenated LTS leaf should import the union once, deduplicated,
then minimise by serialized recheck batches — never wholesale
`import Mathlib` (budget + minimal-imports rule), and never by
restoring a bundle when a transitive identifier breaks: add its
exact defining module (R3 JacobiSymbol lesson).

## Lint procedure (run on exact submission bytes, before Lean)

1. Imports: every `^import` line matches parent
   `OMAReductions.*` or `Mathlib..+`; fail on bare
   `import Mathlib`, repo-local names, `OAI.*`, `module` /
   `public import` headers unless LTS lint is confirmed to accept.
2. Tokens: word-boundary grep over raw text, comments included,
   for the eight forbidden tokens; zero line-initial `#`; zero
   double-quote characters; zero `@[` until attribute-syntax
   status is confirmed. Reword headers instead of naming tokens.
3. Budget report: lines/bytes, `decide` count (bridge files are
   1-5 each, trivial; frontier/closed_small-scale decide loads are
   the risk, not bridges), largest finite check named.
4. Pin: check at v4.33.1 submission pin as well as repo v4.34.1;
   module renames fixed in submission copy only.
5. Axioms: scratch-file `#print axioms main`, result subset of
   {propext, Classical.choice, Quot.sound}; scratch never submitted.
6. Credits header: JasonSandoz; Gemini (Google) Neon High theorem
   guidance; OpenAI/Tariolle only if spectral material is used.
   R3 is the last reduction slot; nothing submitted without Jason
   approval; everything uncommitted until both walls finished.

## Friction footer
Trouble: spectral header prose + `#print axioms` lines make a
code-clean file text-dirty, and R3's copied-verbatim import list
still carries 6 zero-use modules plus a transitive-identifier trap
(JacobiSymbol). Rule: lint is textual on exact submission bytes,
comments included; import minimisation proceeds in rechecked
batches adding exact defining modules, never bundles; external
imports are a leaf-hypothesis decision, not a lint fix.
