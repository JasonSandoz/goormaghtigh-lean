# LTS single-file packaging plan — R3 leaves H1–H4

Date: 2026-12-19. Status: plan only, uncommitted, nothing submitted,
no Lean run for this draft. Sources: `STATUS.md`, `agents.md`,
`drafts/lts_lint_audit.md`, and direct line/byte/decide counts of the
files named below (grep/wc, this session; decide counts are textual
occurrences, comments included). R3 glue:
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`,
312 lines / 12,256 bytes, leaves H1–H4 at lines 62/68/75/82,
`theorem main` line 207, glue checked EXIT:0 in 7s at repo pin
v4.34.1 with parent stubbed (STATUS). R3 is the last reduction slot;
4 leaves is the cap. Jason approval required before any submission;
work stays uncommitted until both walls finish.


## Update 2026-12-19 18:49 PST — supersedes stale state below

Bridge 10/10 slice: packaging only. No Lean/git/CAS run for this
update; counts are wc/grep and RESULT lines already in logs.
Nothing committed/submitted; Jason approval still required, and
the uncommitted-until-both-walls rule still governs.

### What changed since the plan below was written

- Selmer/Stoll data now exists and is no longer the packaging
  unknown it was in sections 3-4: Branch B C7 kerDim 1
  unconditional (bnfcertify=1), C13 kerDim 2, C19 kerDim 6,
  all sigma full rank and cond1=1; Branch A t6 ker3, t8 ker3,
  t9 ker4, t10 ker2, t11 ker4, all sigma full rank cond1=1.
  C13/C19 and Branch A exports are GRH-labelled where bnfinit
  was used without certification; C13 full and quotient
  bnfcertify both EXIT:124, so no GRH flag upgrade is available
  for packaging headers. Remaining Selmer slices at this
  timestamp: t12/14/15/16/17/18 (t14 in flight in the parent
  queue; do not quote a result until its RESULT line lands).
- t20/21 Branch A: height bounds plus finite certificate are
  checked separately (finite file now 744 lines / 39,149 bytes);
  assembly wiring into curve_A is still pending, and the field
  must restate to t<=19, never t<=21, so proved slices are not
  re-labelled as hypotheses (drafts/assembly_wiring_ready.md).
- Coleman: Stage-1 gate rows pass t7/13/19, but true-Ann
  intersection is still owed everywhere. The P0 gate is
  corrected: alpha_0 a p-adic unit, or an exported c_e
  Newton-polygon/unique-minimum check; j0 patterns alone are
  insufficient and must not be packaged as a gate
  (drafts/user_thm1_p0_audit.md). GateCert3 ready draft exists
  (drafts/gatecert3_lean_ready.md) with shape/vanishes still
  theory fields, necessary-not-sufficient rows only.
- Checked bridge-layer inventory (lines/bytes, wc this update):
  selmer kernel cert 154/6,611; Coleman exact3 319/13,026;
  p3 bridge 314/13,029; p5 bridge 510/21,405; Branch A p3
  bridge 511/20,940; bridge glue 311/11,251; Branch B certs
  406/17,645; C7 certs 358/16,356; assembly restatement
  114/5,104; valuation kill 299/13,256; t22 ext 160/7,679.
  These are interface/finite layers with labelled fields, not
  closed curve proofs; their sum (~3,200 lines) is a floor for
  shared machinery if concatenated naively, before per-curve
  data. Deduplication across the three Coleman bridges is
  therefore a packaging prerequisite, not an optimisation.

### Packaging decisions now forced

1. Do not spend R3 until leaf shapes are frozen against the
   assembly resting point: curve_A t<=19 field, closed_small
   split into closed_small_assembly + pronic_large_t fields,
   curve_B_small bound. R3 leaves H1-H4 as written remain the
   shape; any H2/H3/H4 sub-split is a later reduction of that
   leaf step, never a fifth R3 leaf.
2. H2/H3 proof files cannot be sized from Selmer RESULT lines.
   The first end-to-end closed curve in repo form is still the
   calibration artifact: it must report lines/bytes, decide and
   kernel-decide counts, largest matrix identity, data-table
   bytes per curve, and serialized check time/memory at repo
   pin before any per-curve extrapolation is quoted. Until
   then sections 3-4 ranges stand as estimates only.
3. Data-table format decision, to make once and reuse: compact
   numeral arrays plus decide+kernel matrix identities for F2
   kernel/Selmer certificates; Coleman rows as named primitive
   rows with finite gate checks (alpha_0 unit or c_e polygon
   data), never j0 pattern claims; provenance header per file
   naming tool/version/GRH flag exactly as in the export log.
   A table whose GRH flag is conditional cannot enter a file
   whose header claims unconditional closure.
4. H4 remains the decide-budget risk (frontier 1,303 kernel
   decides in the audit below); decide-compression measurement
   gates the H4 single-file vs H4-reduction decision, and that
   decision should precede R3 submission because leaf shape
   freezes then.
5. H1 remains unpackagable by concatenation (798-module OAI
   closure); it stays an open leaf or waits for upstreaming.
   No packaging work should be staffed on inlining it.

### Order from here

1. Walls/assembly first: remaining Selmer slices, true-Ann
   Coleman assembly, t20/21 + t22 + closed_small wiring to the
   fields-kept resting point, pronic bridge.
2. First closed curve end-to-end in repo form; measure it;
   replace section 3-4 estimates with that calibration.
3. R3 glue header/import/pin/lint pass (section 1, 6, 7, 9);
   submit only with Jason approval.
4. Leaf files in measured-budget order; sub-reduction decisions
   for H2/H3/H4 from measurements, before their slots are spent.
5. Every candidate: lint checklist section 7, both-pin checks,
   scratch axiom check, credits section 8, sha256 bound to the
   STATUS log entry.

## 0. Packaging shape

Five separate single-file PRs, in dependency order:

1. R3 reduction file (glue only, leaves as hypotheses).
2. Leaf proof H1, H2, H3, H4 — each one file importing only the
   merged R3 parent module (`OMAReductions..._R1_H2_R3`) plus
   specific `Mathlib.*` modules, ending in the leaf statement
   (shape precedent `lab/tree/proofs-R1.H2.R2.H1.lean`, 46 lines).
   No repo-local imports, no OAI imports, no wholesale
   `import Mathlib` (agents.md minimal-imports + LTS rules).
3. Every file: forbidden tokens zero textually, comments included
   (`sorry|admit|axiom|native_decide|macro|syntax|elab|attribute`,
   line-initial `#`, any double-quote, `@[` until lint definition
   confirmed); standard axioms only, verified from a separate
   scratch file never submitted; CI budget 30 min / ~7 GB each.

Budget calibration (from lts_lint_audit): precedent files of
237–1,294 lines took 12–21 min wall under CPU throttling at
v4.33.1 (user+sys 3–4 min, memory unmeasured). Treat ~1,300 lines /
~130 KB / a few hundred kernel decides as the soft ceiling per
file until a measured v4.33.1 run on our own candidate says
otherwise. Anything above needs a measured budget argument before
the slot is spent, not after.

## 1. R3 glue file — ready-shaped, cheapest

- Size: 312 lines / 12.3 KB. Imports: parent
  `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1` + 15
  specific Mathlib modules (Tactic.NormNum[.Prime], Ring, Linarith,
  Positivity, LinearCombination, IntervalCases, BigOperators
  Finset Basic/Ring, Nat.Prime.Basic, Nat.GCD.Basic, ZMod.Basic,
  LegendreSymbol.JacobiSymbol, Nat.ModEq, Int.GCD) — copied
  verbatim from adapted source per trouble-log rule; minimize after
  first green at submission pin, recheck serially.
- Decide load: 2 textual occurrences, 0 `decide +kernel`. Negligible.
- CI estimate: minutes, dominated by import elaboration. The 7s
  v4.34.1 stubbed check is not a CI estimate; measure at v4.33.1.
- Header must be rewritten before submission: current header says
  UNCHECKED (stale), names no forbidden tokens (good), credits
  present (good). State leaves assumed, none closed by this file.

## 2. H1 (spectral tail, t≥23) — not packageable as a proof today

- Repo proof: `h2_spectral_hg_full.lean` 2,801 lines / 110.8 KB
  plus the 798-module OAI closure (~5.9M chars, lts_lint_audit).
  Adapter copies (2.7–3.0k lines) prove the tail only modulo
  labelled `hg`; inlining adapter alone does not close H1.
- Verdict: orders of magnitude over 30 min / 7 GB, external imports
  forbidden, pin mismatch v4.34.1 vs v4.33.1. Do not attempt
  concatenation.
- Options, in order: (a) leave H1 as an open leaf after R3 lands —
  honest, spends nothing; (b) upstream/port the spectral library
  into Mathlib or the LTS tree so H1 imports it (multi-month,
  outside this repo); (c) a genuinely shorter tail proof (Map-R /
  D12 routes are conditional per STATUS, not a packaging fix).
- If (b) ever lands: H1 file itself is a thin wrapper, est.
  100–300 lines, imports = parent + spectral module + few Mathlib
  modules, decide load ~0. Credits: Gemini Neon High + OpenAI
  (openai/math `d8a83e95f278`) + Tariolle (arXiv:2612.26449),
  mandatory in header (agents.md).

## 3. H2 (Branch A, y%12=0, 6≤t≤22) — proof does not exist yet

- Existing piece: `h2_t22_finite.lean` 150 lines / 6.7 KB,
  6 Mathlib imports, 36 plain `decide`, 0 kernel — packages
  trivially, but covers only t=22 (and R3 H2 still states t≤22;
  wiring t=22 elimination into the leaf proof is part of H2 work).
- t∈{6..21}: 16 curves, no per-t Lean file, no rank/Selmer data in
  repo (STATUS). One H2 proof file must contain all 16 curves —
  the leaf cannot be split further without another reduction of
  H2 itself (allowed later as a reduction of the leaf step, not
  as extra R3 leaves).
- Size estimate if Wall-2 certificate route works per curve:
  shared cert machinery ~400 lines (general-t draft is 404 lines /
  17.5 KB, unchecked) + per-curve data tables. Data volume is the
  unknown: integral basis (degree 2t−1 up to 43), fundamental
  units with large coefficients, F2 local matrices, Coleman
  annihilator rows. Planning range 2,000–6,000 lines total —
  over soft ceiling; likely needs a reduction of H2 by t-parity
  or t-range first, or data compression (rows as `decide +kernel`
  checked matrix identities, coefficients in compact numeral
  lists, no prose). Decide budget: cap at ~200 kernel decides of
  matrix-identity size ≤64×64 over ZMod 2; anything larger must
  be timed before committing to the shape.
- Do not start packaging until at least one Branch A curve is
  closed end-to-end in repo form; extrapolate from that file's
  measured size/time, not from this estimate.

## 4. H3 (Branch B, y%36=20, t∈{7,13,19}) — walls first, then data

- Existing pieces: `h2_c7_certs.lean` 358 lines / 16.4 KB,
  7 imports, 5 decide occurrences (4 kernel), checked 9s,
  uninstantiated. General-t draft 404 lines. ct_* cores:
  padic2 195, phi2 128, uniform unit Selmer 91 lines — all need
  #-command stripping and comment rewording for LTS shape.
- Field data now computed (STATUS walls swarm + PARI logs): C7
  h_K=1 certified; C13/C19 class groups trivial GRH-conditional
  pending bnfcertify. Packaging consequence: if certification
  lands, H3 data is field/unit/S-unit/local-matrix/Coleman tables
  for 3 curves, no class-group presentation tables.
- Size estimate: shared machinery 600–900 lines (certs + F2 kernel
  cert + Coleman bridge finite layer) + per-curve data
  300–1,500 lines each, dominated by unit coefficients and local
  matrices at degree 13/25/37. Planning range 1,500–4,000 lines /
  80–250 KB. At/over soft ceiling: plan from the start for
  (i) data as compact numeral arrays checked by `decide +kernel`
  identities, (ii) sharing one general-t assembly across the three
  curves, (iii) if still over, a reduction of H3 into per-t leaves
  (C7/C13/C19) — that is a reduction of the H3 step, does not
  break the R3 4-leaf cap.
- Decide budget: F2 kernel cert = 3 matrix identities per curve
  (wall2_selmer_bridge_design); Coleman finite layer = annihilator
  orthogonality + minor determinant per curve. Cap planning at
  ~50 kernel decides total, largest matrix identity timed in repo
  before packaging. Point-count decides (C7 layer) are trivial.
- GRH discipline: any table whose provenance is bnfinit without
  bnfcertify is labelled GRH-conditional in header and STATUS;
  H3 is not claimed closed on GRH data without Jason decision.

## 5. H4 (y%4=2 ∨ y≤2000 ∨ t≤5) — exists in pieces, over budget naive

Component inventory (lines / bytes / decide occurrences):

| piece | lines | bytes | decide | kernel |
|---|---:|---:|---:|---:|
| h2_y_mod4_eq2_kill.lean | 1,967 | 102.8K | 10 | 0 |
| h2_frontier_62_to_2000_rq.lean | 1,098 | 134.4K | 1,303 | 1,303 |
| frontier deps (4 local modules) | 2,956 | 144.4K | 22 | 0 |
| h2_closed_small_52.lean | 1,745 | 63.4K | 238 | 108 |
| naive total | 7,766 | 445K | 1,573 | 1,411 |

- Naive concatenation is ~6x the soft ceiling and decide load is
  the binding constraint: frontier alone has 1,303
  `decide +kernel` occurrences. Kernel decide is axiom-clean but
  elaboration + kernel checking lands in the same 30 min / 7 GB.
  closed_small_52 already had a decide OOM fix in its history
  (lts_lint_audit). Plain `decide` (t22: 36) is cheaper per call
  but still kernel-checked at the end; do not assume swapping
  `decide +kernel`→`decide` saves the budget without measuring.
- Also H4 is not assembled: y≤2000 dispatch, closed_small_52
  pronic bases vs t≤22, Zone 3 t≤5 closure, statement-matching
  y%4=2 kill into leaf shape are open wiring (STATUS). Packaging
  estimate is meaningless until the dispatch theorem exists in
  repo form.
- Packaging plan once assembled, in order:
  1. Deduplicate: frontier deps and y_mod4 kill share repunit /
     quadratic-residue lemmas; extract one copy. Target −20–30%.
  2. Decide compression: batch per-base finite checks into single
     `decide +kernel` over a list predicate (one kernel reduction
     per batch, not per base); replace decide with explicit
     `of_decide_eq_true` terms only where measured faster.
     Budget gate: frontier batch form timed in repo; if 1,303
     decides cannot drop under ~10 min / ~4 GB locally, H4 needs
     a reduction of its own step (split y≤2000 from y%4=2 / t≤5)
     before any LTS attempt.
  3. Import minimization after first green concatenation:
     y_mod4 kill alone lists 22 Mathlib imports; union across
     pieces must be audited per agents.md, unused removed,
     serialized recheck.
  4. Realistic target: 3,000–4,500 lines after dedup — still over
     soft ceiling, so H4-as-one-file is a measured-budget gamble;
     H4 reduction split is the fallback and should be decided
     before R3 is submitted, since leaf shape is then fixed.
- Credits: Gemini Neon High; OpenAI/Tariolle only if spectral
  t≤22 bound is used inside H4 (pronic closure against t≤22 does
  use it — credit then mandatory).

## 6. Submission pin v4.33.1 port risks

Repo pin v4.34.1 / Mathlib `d13f23b7`; submission pin Lean
v4.33.1 (STATUS, MANIFEST). Every candidate file is checked at
both pins; fixes go in the submission copy, repo files stay at
repo pin. Known/expected breakage classes:

- Lemma renames between Mathlib revs (precedent:
  `coeff_monomial_apply` → `coeff_monomial`, MANIFEST). Grep
  candidate files for recently-renamed identifiers before the
  pin check; each rename is a one-line submission-copy fix.
- Tactic behaviour drift: `norm_num` extensions, `interval_cases`,
  `zify`, `positivity`, `linarith` preprocessing, `decide +kernel`
  syntax/semantics, `Finset.sum_range_succ` form. R3 glue uses
  several of these; its 7s green is v4.34.1-only evidence.
- Module moves: e.g. `Polynomial.discr` location
  (`Mathlib.RingTheory.Polynomial.Resultant.Basic` at repo pin,
  needed by h2_c7_certs), Selmer group module path, finrank API.
  Import lists are pin-specific; re-audit at v4.33.1.
- `module` / `public import` headers and other new-syntax files
  must not enter submission copies unless LTS lint accepts them.
- Parent module availability: leaf proofs import the merged R3
  module; until R3 merges, pin checks use a stub with exact leaf
  statements (as R3 glue check did) and are labelled stubbed.
- Process: main agent runs serialized pin checks, one file at a
  time, logs command/exit/elapsed/peak memory; a file is
  packaging-ready only with green logs at both pins.

## 7. Lint checklist (per candidate file, before any Lean check)

1. Identity: filename = LTS id; parent step + R-number unspent;
   Jason approval recorded; credits in header (section 8).
2. Imports: parent OMAReductions module + specific Mathlib.*
   only; no local/OAI/wholesale imports; import list audited,
   every import justified.
3. Forbidden tokens textual, comments included: zero
   sorry/admit/axiom/native_decide/macro/syntax/elab/attribute,
   zero line-initial `#`, zero double-quote chars, zero `@[`.
   Reword headers; never name the tokens in prose.
4. Shape: one namespace matching id; reduction files have
   2–4 `def Hk : Prop` leaves + one `theorem main`; proof files
   have the single leaf theorem; no bare-Prop fields, no extra
   top-level H-defs.
5. Honesty: header states proved-in-file vs assumed leaves;
   GRH/conditional data labelled; no leaf claimed closed unless
   its proof file is green at both pins.
6. Budget: lines/bytes/decide counts recorded; over soft ceiling
   (~1,300 lines / ~130 KB / ~200 kernel decides) requires
   measured local timing/memory at v4.33.1 attached.
7. Axioms: separate scratch check, subset of
   {propext, Classical.choice, Quot.sound}; scratch never
   submitted; log path in STATUS.

## 8. Credits per file

- All files: Gemini (Google) Neon High, theorem guidance
  (agents.md credit convention). Author @JasonSandoz.
- H1, and any file using the spectral tail (incl. H4 pronic
  closure if it cites t≤22): additionally OpenAI
  (openai/math `d8a83e95f278`, formalized cyclic spectral
  inequality) and Tariolle (arXiv:2612.26449).
- H3/H2 data tables: name computation tool + version + flags in
  header (e.g. PARI/gp 2.15.4, bnfcertify result, GRH flag) —
  provenance, per trouble-log rule; tool credit is not a
  substitute for the certificate checks in file.
- No credit line may contain a double-quote character.

## 9. Lint script spec (for main agent to adopt; not written here)

Pure text analysis, no Lean invocation, single new script file
(e.g. `drafts/lts_lint.py`), exit 0 pass / 1 fail / 2 usage error.

- Inputs: candidate path; `--id` expected LTS id; `--parent`
  expected parent module; `--kind reduction|proof`;
  `--soft-lines/--soft-bytes/--soft-kernel-decides` thresholds
  (defaults 1300 / 130000 / 200); `--json` machine output.
- Checks, each PASS/FAIL/WARN with line numbers:
  a. filename matches id; single `.lean` file; UTF-8, no BOM,
     no tab/CR surprises (WARN).
  b. imports: regex `^import (\S+)`; allowlist parent module +
     `Mathlib.` prefix; FAIL wholesale `import Mathlib`,
     repo-local, OAI, unknown roots; WARN duplicate imports;
     report import count + list for minimal-import audit.
  c. forbidden tokens over raw text, comments included:
     word-boundary sorry|admit|axiom|native_decide|macro|syntax|
     elab|attribute; line-initial `#`; double-quote count;
     `@[` count FAIL until lint definition confirmed.
  d. shape: count `^def H[0-9]+ : Prop` (reduction: 2–4; proof:
     0 new leaves); exactly one `^theorem main` (reduction)
     mentioning every leaf + parent step, or the leaf theorem
     (proof); namespace line matches id; FAIL extra H-defs.
  e. budget report: lines, bytes, decide occurrences,
     `decide +kernel` occurrences, longest line, largest numeral
     literal digit count (data-table proxy); WARN over soft
     thresholds, FAIL over hard 30-min proxy if main agent sets
     one from measured runs.
  f. header: credit lines present (Gemini always; OpenAI +
     Tariolle if `--spectral` flag); provenance line present if
     `--data` flag; honesty statement present (grep header block,
     manual checkbox in output).
  g. hash: sha256 of exact bytes printed, so STATUS log entries
     bind to the linted artifact.
- Output: one-screen human report + optional JSON
  {file, sha256, checks:[{name,status,lines}], budget:{...}};
  suitable to paste into STATUS. Script contains no submission
  content, is never submitted, and must verify every external
  binary it calls exists before first use (trouble-log rule) —
  stdlib-only Python avoids the issue.
- Companion scratch generator (separate, optional): emits the
  axiom-check scratch file importing the candidate and printing
  axioms of main/leaf theorem; output path forced outside the
  submission directory, filename suffixed `_axcheck`, so it
  cannot be submitted by accident.

## 10. Order of operations

1. Finish walls (Jason decision: uncommitted until then).
2. R3 glue: header rewrite, import minimization, v4.33.1 pin
   check, lint script run; submit R3 only with Jason approval.
3. H4 assembly in repo, decide-compression measurement, decide
   H4-single-file vs H4-reduction split before R3 submission if
   possible (leaf shape fixed at R3).
4. H3 per-curve data + machinery in repo, measured size/time per
   curve; H3 split decision from measurements.
5. H2: one Branch A curve end-to-end first; packaging estimate
   replaced by measurement.
6. H1: open leaf until spectral upstreaming exists; no
   concatenation attempt.

## Friction footer

- Slowed by: H2/H3 proof sizes are estimates, not measurements —
  no closed curve file exists to extrapolate from; H4 components
  overlap in unknown ways until assembly exists. Prior audit
  (drafts/lts_lint_audit.md) already covered lint/checklist
  ground; this plan reuses it rather than redoing it, per
  disjoint-scope rule.
- Guessed: soft ceiling (~1,300 lines / 200 kernel decides) from
  MANIFEST precedent timings in the audit, not from a measured
  v4.33.1 run of our files; per-curve data-table sizes for
  H2/H3; decide-compression gains for frontier.
- Rule that would help: packaging briefs should state which
  numbers must be measured vs estimated and name the calibration
  file (here: MANIFEST precedent via lts_lint_audit), so agents
  label estimates against a named baseline instead of inventing
  thresholds. Candidate for agents.md trouble log.

- Update friction (18:49): the plan went stale within hours
  because Selmer state moved faster than the packaging doc;
  sections 3-4 still say no data exists. Rule: packaging plans
  carry a dated superseding update at the top whenever a RESULT
  line lands that changes a leaf's data status, and stale
  sections are labelled estimates rather than silently edited,
  so calibration history stays visible.
