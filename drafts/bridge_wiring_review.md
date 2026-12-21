# Bridge wiring patch — independent review

Date: 2026-12-19 ~22:28 PST. H2 swarm3 5/10. Reviewer: grep only,
no Lean, no git, no heavy CAS, no `.lean` edits.
Reviewed: `drafts/bridge_wiring_patch_ready.md` (swarm2 6/10)
against current `h2_spectral_bridge_full.lean` (3228 lines),
`h2_t20_t21_finite.lean` (744), `h2_t22_y4096_ext.lean` (160),
`h2_assembly_restatement.lean`, `h2_check.sh`, check logs.
Credit: Gemini (Google) Neon High, theorem guidance (per patch).

## Verdict

Patch is sound in design and almost all anchors/identifiers are
exact. Land it as ONE merged edit, but with the five corrections
below — two are literal-apply breakers (C1, C2), one is a broken
acceptance grep that would give false confidence (C3), one is a
likely first-check failure pre-registered with its fix (C4), one
is apply mechanics (C5). Everything else verified as claimed.

## Corrections (apply these deviations from the patch sheet)

### C1. Hunk 5b range deletes `rcases` — replace :3197 ONLY

Patch says replace :3196-3197, but :3196 is
`rcases hmod with h0 | h8` and the replacement text does not
re-include it. Literal application deletes the case split and
`h0`/`h8` go out of scope. Replace only :3197
(`· exact H.curve_A s h0 (by omega) ht22`, grep-unique) with the
5b block; keep :3196 verbatim. (5a is fine: its :3179-3180
replacement re-includes the `by_cases` line.)

### C2. Hunk 5d header range leaves the stale line behind

Second-namespace header is :2959-2977, not :2960-2977; :2959 is
`-- DRAFT v2 (UNCHECKED …`. Replacing from :2960 leaves exactly
the stale claim the edit exists to remove. Replace :2959-2977
(2978 blank, 2979 `namespace` untouched). In the same edit, the
"Minimal imports … only IntervalCases" comment (:2975-2977)
becomes false after Hunk 1 — rewrite it to name the two finite
imports. Likewise §5 case-tree comment is :3163-3175, not
:3165-3175 (:3163 `/-! ## 5`, :3164 blank); edit text lines
:3165-3175, keep the header line.

### C3. Acceptance greps in patch §3 are broken — use these

- Field-list regex `^  [a-z_]+ :` cannot match `closed_mod4`
  (digit), `curve_A`, `curve_B`, `curve_B_small` (capitals).
  Run on the current file it silently drops 4 of 9 fields, so
  post-patch it would "pass" even if a curve field were mangled.
  Use `grep -E '^  [a-zA-Z0-9_]+ :'`. Expected post-patch list,
  in order: `hg`, `closed_small_assembly`, `pronic_large_t`,
  `closed_mod4`, `closed_small_t`, `prime_factor`,
  `exists_prime_two_mod_three`, `curve_A`, `curve_B`,
  `curve_B_small` (10 fields).
- `grep "H.closed_small"` matches `H.closed_small_assembly` and
  `H.closed_small_t` — patch's "zero H.closed_small" expectation
  is unmeetable as written and invites a false-alarm edit. Use
  `grep -nE 'H\.closed_small( |[^_])'` (expect zero) plus
  `grep -n 'H\.closed_small_assembly\|H\.pronic_large_t'`
  (expect one use each, both in 5a).

### C4. `positivity` in `repunit_sum_eq_of_rawSol` likely fails

`(by positivity : (s.y : ℤ) - 1 ≠ 0)`: positivity does not use
the `hy1 : 1 < s.y` hypothesis for a cast-minus-one. Pre-register
the fix in place, one variable: replace with
`(ne_of_gt (by linarith [hy1] : (0 : ℤ) < (s.y : ℤ) - 1))`.
Rest of the glue audited clean against in-file precedent:
`heqZ` block is verbatim-pattern from `dvd_N_of_heq`
(:3074-3091), `hgeom`/`geom_sum_mul`/`linear_combination` from
`h2_free_aligned.lean:64` (exact pattern, cast-sum form),
`log_ge_of_gt_4096` from `log_y_of_sol` (:557-569;
`Real.log_le_log` arg order and `Real.log_two_gt_d9` verified;
12·0.6931471803 = 8.317… > 8.2, linarith closes). Remaining
glue risks are the patch's own triage rows (defeq of sum form
to each `repunit`, `exact_mod_cast hZ`) — both plausible-pass,
fallbacks adequate. Height applications: `(solOfRaw …).y/.t`
reduce definitionally (`solOfRaw` :3132-3134, positional
`⟨s.x, s.y, s.t, …⟩` into `Sol` :78-86), `h0`/`ht` defeq —
no `show` expected. Dispatch omegas all verified by hand:
5a (`t % 2520 = 1`, `3 ≤ t` ⊢ `2521 ≤ t`), 5b `ht_eq` and final
`omega` vs `h21`, 5c both (`t ≥ 6 ∧ t % 6 = 1` ⊢ `7 ≤ t`;
`ht22 ∧ t % 6 = 1` ⊢ `t ≤ 21`). 5b indentation (negative-case
tactics after the `ht19` bullet, no bullet) matches the
existing Branch B pattern :3198-3206 shape — expected to parse.

### C5. Apply bottom-up or by text anchor, not top-down by line

Patch says "apply in order; anchors are current line numbers" —
incompatible: Hunk 1 (+2) and Hunk 2 (+~9) shift Hunk 4's
anchors, Hunk 3 (+~85 lines, inserted at :3135) shifts Hunk 5.
Either apply in reverse order 5→4→3→2→1 (line anchors stay
valid), or apply by unique text anchor (verified grep-unique:
`import Mathlib.Tactic.IntervalCases`, `exact H.curve_A s h0`,
`exact H.closed_small s hsmall`, `rcases hmod with h0`,
`curve_B_small s h8 hlog`, `structure BridgeInputs`,
`def solOfRaw`). Re-grep anchors between hunks either way.
Minor anchor imprecisions, harmless if text-anchored:
`solOfRaw` ends :3134 (:3135 blank); Hunk 4c range :3058-3065
includes the blank :3065 — replacement has no trailing blank,
so keep/re-add one blank before `/-! ## 2` (:3066);
`pronic19` source is `h2_assembly_restatement.lean:33-35`
(def :33), patch cites :35-37 — list itself verbatim-identical,
19 bases, order checked.

## Verified as claimed (independent grep)

- Bridge anchors exact: `RawSol` :3001-3009, `BridgeInputs`
  :3019, `closed_small` :3027 (doc :3024-3026), `curve_A`
  :3051-3052 (doc :3047-3050), `curve_B` :3055-3057,
  `curve_B_small` :3062-3064 (doc :3058-3061), `solOfRaw`
  :3132, `branchA_t_le` :3143, `no_rawSol` :3177, dispatch
  sites :3179-3180 / :3197 / :3206, `conclusion_of_no_rawSol`
  :3218, imports end :11. Two namespace blocks, both
  `GoormaghtighH2Spectral` (:65-2958, :2979-3229); glue names
  (`pronic19`, `repunit_sum_eq_of_rawSol`, `log_ge_of_gt_4096`,
  `no_t20/21/22_of_rawSol`, `closed_small_assembly`,
  `pronic_large_t`) have zero hits in bridge — no collisions.
  Finite files keep names in own namespaces
  (`GoormaghtighH2T20T21Finite`, `GoormaghtighH2T22Ext`), not
  opened — import pollutes nothing; both `repunit` bodies
  verbatim `∑ i ∈ Finset.range n, y ^ i` (:18 / :55).
- Finite signatures exact: `no_t20_branchA` :291
  (`12 ≤ y`, `y < 1800000`, `% 12 = 0`, `repunit y 40`),
  `no_t21_branchA` :694 (12800, 42), `no_t22_branchA_y4096`
  :112 (`2000 < y`, `y ≤ 4096`, `repunit y 44`); implicit
  `{x y}` unify from the repunit argument. Height signatures
  :2882/:2908 and `t_le_21` :2855 take `(hg) (s : Sol)` as the
  glue assumes. Logs: bridge const202 v3 EXIT:0 89s, finite v5
  EXIT:0 101s, t22 ext EXIT:0 14s. No `native_decide`, no
  `sorry` in any of the three files (grep). No repo-root
  `*.olean`; `h2_closed_small_assembly.lean` /
  `h2_coleman_gate_bridge.lean` absent at root (a drafts copy
  of the latter exists — do not import it in this landing).
- `h2_check.sh` read in full: `LEAN_PATH` includes repo root,
  builds only OAI oleans (present), `timeout 3600 lean -j1
  -s65536`, log via `tee` (overwrites). Patch §1/§3 mechanics
  correct; two additions: (i) add `-R .` to the §1/§3 olean
  builds (mirrors h2_check's OAI loop; pins module names
  `h2_t20_t21_finite` etc. regardless of cwd assumptions) and
  fail-fast with a 2-line scratch `import h2_t20_t21_finite` /
  `import h2_t22_y4096_ext` check before touching the bridge —
  a module-name mistake then costs seconds, not a bridge check;
  (ii) never re-run `h2_check.sh` after appending axioms output
  to the same log (tee clobbers). Stale-olean guard: Lean
  import reads the olean, not the source — re-run the §1
  `sha256sum` after the bridge check and diff; a regenerated
  finite file between olean build and check would otherwise
  pass silently. `h2_t20_t21_finite.lean` is GENERATED
  (header) — regenerate, never hand-edit.
- No external consumers break: grep finds no `BridgeInputs`
  constructor/`no_rawSol` use in any other `.lean` (only
  comments in `h2_bridge_glue.lean`, `h2_assembly_restatement
  .lean`). Field-set change is contained in this file.
  `h2_bridge_glue.lean` is still DRAFT UNCHECKED with stale
  line refs (2864 vs actual ~3040) — its
  `prime_factor`/`exists_prime_two_mod_three` discharges are
  NOT part of this landing; fields stay, per patch.

## Double-apply traps (all confirmed live in repo)

1. `drafts/assembly_wiring_patch.md` §1-2: `curve_A ≤ 21` +
   Branch A branch dispatching only t=22. Superseded; landing
   any of it alongside Hunk 5 double-dispatches and re-labels
   proved t=20/21 as hypothesis.
2. `drafts/t20_t21_wiring.md` as a separate landing: merged
   into Hunks 3+5b; do not also apply.
3. `h2_assembly_restatement.lean` trailing comment (:105-114):
   `curve_A → 21`, add `t22_branchA`/`tail21_of_large` fields.
   Superseded by ≤19 + in-dispatch discharge; adding those
   fields re-labels proved facts (patch §2 Hunk 4 note correct).
   Its `RestatedInputs.pronic_large_t` doc says BHV-conditional
   — patch's repaired doc (BHV false as quantified, not wired)
   wins; do not copy the restatement doc text.
4. `h2_t22_y4096_ext.lean` header: stale UNCHECKED (log EXIT:0)
   AND instructs renaming to `GoormaghtighH2T22.no_t22_branchA`
   on integration. If correcting the header at landing, do NOT
   follow the rename — Hunk 3 calls
   `GoormaghtighH2T22Ext.no_t22_branchA_y4096`. Either leave
   header + note in STATUS, or fix header text only.
5. Re-running the patch on an already-patched file: Hunk 2/3
   inserts are not idempotent (duplicate `pronic19`/glue
   definitions). Guard before applying:
   `grep -c "def pronic19\|no_t20_of_rawSol" h2_spectral_bridge_full.lean`
   must be 0; if not, stop — landing already happened.
6. Docs-before-check: patch §5 wording discipline stands. No
   STATUS/OBLIGATIONS/README edit, no "t=20/21/22 closed"
   unqualified, until EXIT:0 + axioms clean.

## Exact landing sequence (main agent, serialized)

1. Quiesce swarm/heavy CAS; `free -h`. Guard grep (trap 5) = 0.
2. Patch §1 pre-flight with `-R .` added; sha256 both finite
   files into `drafts/check_20261219_bridge_wiring_oleans.log`;
   build both oleans; accept EXIT:0 twice, stop otherwise.
   Scratch-import fail-fast (C5/verified ii) before editing.
3. Apply hunks bottom-up 5→4→3→2→1 (or text-anchored any
   order), with corrections C1 (5b :3197 only), C2 (header
   :2959-2977 + imports comment; §5 comment text :3165-3175),
   C4 positivity fix in Hunk 3, blank line after Hunk 4c.
   Nothing else in the file changes; first-namespace
   `#print axioms` block (:2929-2954) untouched.
4. Pre-check greps: corrected field list (C3, 10 fields, order
   as listed); `H.curve_A` one use with `ht19`;
   `H.closed_small` zero (C3 regex); glue uses
   `no_t20/21/22_of_rawSol` one each in dispatch;
   `grep -n "s.t ≤ 21\|s.t ≤ 22" ` inside `BridgeInputs` —
   only `curve_B_small ≤ 21` remains, no `≤ 22` field.
5. `./h2_check.sh h2_spectral_bridge_full.lean
   drafts/check_20261219_bridge_wiring.log`; accept EXIT:0.
   On failure: patch §4 triage, one variable at a time, fix in
   place; do not raise timeouts, do not revert to ≤21.
6. Axioms scratch per patch §3 (bridge olean with `-R .`,
   append to same log, delete scratch). Accept only
   `propext`/`Classical.choice`/`Quot.sound` ×5. Re-sha256
   finite files, diff vs step 2.
7. Only now docs: STATUS/plan/README/OBLIGATIONS per patch §5
   (per-field rows, BHV false-as-stated/not-wired, sweep rows),
   wording exactly patch §5 proves/does-not-prove. Nothing
   committed/pushed/submitted without Jason approval.

## Friction footer

- Friction: the patch sheet was unusually careful, yet three
  of its five defects are the same species — ranges/regexes
  written from memory of the file rather than re-derived
  (`rcases` line swallowed by 5b range, header off by one at
  exactly the stale line, acceptance regex blind to capitals/
  digits, `H.closed_small` prefix-matching its own
  replacements). Each would either break the landing or,
  worse, certify it falsely.
- Rule (smallest fix): every patch sheet's replacement ranges
  must quote the first and last line being replaced (not just
  numbers), and every acceptance grep must be run against the
  pre-patch file with its expected pre-patch output recorded —
  a grep that cannot see `curve_A` today cannot certify it
  tomorrow.
- Expected effect: range/regex defects surface at authoring
  time for the cost of one grep; measure by next wiring sheet
  needing zero reviewer corrections of this species;
  keep/revise/prune at the next bridge RESULT-line change.
