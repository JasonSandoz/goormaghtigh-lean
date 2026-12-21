# Next assembly wire apply — fields 6 → 7 → 4 (10 → 7)

Keep-going 5/10, 2026-12-21. No Lean/git/heavy CAS by
author. Source plan: `drafts/assembly_wire_only_exact.md`
(Route I inline for 6/7, Route II import for 4); this sheet
is the apply order under current venues: GHA heavy-slot
parallel per-target (15 GiB runners) + local VM balloon
(~1.8 GiB effective, MemAvailable ≪ B+D gate). Jason order:
R1.H2.R1 leaf H1 (Branch A) first; assembly wiring is
shared infrastructure, pays zero math debt, no % bump
(~81% unconditional / ~55% LTS judgement unchanged), H2
open, R3 held, nothing solved/uploadable from this alone.
Credits: Gemini (Google) Neon High; spectral OpenAI
openai/math d8a83e95f278 + Tariolle arXiv:2612.26449.

## Pre-state (grep-verified at writing)

- `h2_spectral_bridge_full.lean:3037` `structure
  BridgeInputs`, 10 fields: hg, closed_small_assembly,
  pronic_large_t, closed_mod4 (:3060), closed_small_t,
  prime_factor, exists_prime_two_mod_three, curve_A
  (≤19, never restate ≤21), curve_B, curve_B_small.
  Use sites: exists_prime :3155, prime_factor :3158,
  closed_mod4 :3319; `no_rawSol:3309`.
- Bridge imports OAI modules (:1-2, :10
  `OAI.NumberTheory.Beal.*`) + `h2_t20_t21_finite`,
  `h2_t22_y4096_ext` (oleans present at root). **GHA
  heavy-slot cannot check the bridge today**: workflow
  installs Lean v4.34.1 + Mathlib d13f23b7 only, no OAI
  closure. Bridge check venue = local serialized main-only
  under B+D gate, OR GHA after workflow gains OAI clone at
  d8a83e95f278 + 7-module build (separate approved push).
  Do not dispatch bridge to GHA and call the import failure
  a proof failure.
- Glue source `h2_bridge_glue.lean` EXIT:0 checked;
  its `BridgeGlueDraft.RawSol` is a distinct type from
  bridge `RawSol` — Route I inline copies, never defeq.
- Kill source `h2_y_mod4_eq2_kill.lean` (1967 lines),
  theorem :1938 repunit-form, olean absent, `#print
  axioms` :1964 rides import (repo-ok, LTS-strip).

## Apply order (main only; edits may land before checks)

1. **Field 6 prime_factor.** Add named imports only
   (`Mathlib.Data.ZMod.Basic`,
   `Mathlib.FieldTheory.Finite.Basic`; NormNum.Prime only
   if check demands). Inline `prime_dvd_x2x1` (glue:155-190
   verbatim, private) + `prime_factor_of_rawSol`
   (glue:192-194) before BridgeInputs; delete field+doc;
   use site :3158 drops `H.`. Copy verbatim to first
   green, then minimize imports; never wholesale Mathlib.
2. **Field 7 exists_prime_two_mod_three.** Import
   `Mathlib.Data.Nat.Factorization.Induction`; inline
   glue:224-245 verbatim; delete field+doc same patch;
   use site :3155 drops `H.`. If 6+7 both land, decide
   recorded: drop now-unused `(H :)` binder of
   `not_mod12_four:3151` + fix call :3326, or keep with
   linter note — never silent unused H.
3. **Field 4 closed_mod4.** GHA-parallel pre-step allowed:
   dispatch `kind=lean target=h2_y_mod4_eq2_kill.lean`
   (standalone Mathlib) to prove it checks at pin; that
   does NOT produce a repo olean — local serialized build
   of the olean still owed before bridge import resolves
   locally, unless GHA workflow learns `-o` + artifact
   return (approved workflow change). Then bridge:
   `import h2_y_mod4_eq2_kill`; inline conversion
   (`repunit` glue:47, `geom_identity` :103-109,
   `eq_repunit_of_mul` :123-131) +
   `closed_mod4_of_rawSol` per source sheet §4; delete
   field+doc; use site :3319 rewired. Repunit defeq
   (glue vs kill:59-60, both `∑ i ∈ range n, y^i`)
   verified at check; fallback `show`+`unfold` recorded,
   kill theorem never restated.
4. **Checks, serialized per file.** One bridge check per
   step (6+7 may share only with both deletions recorded
   against one EXIT:0 log+sha). Venue per pre-state:
   local B+D gate re-read at launch minute, or GHA once
   OAI closure is in workflow. Axioms scratch each step:
   `not_mod12_four` (6/7), `no_rawSol` (4) ⊆ {propext,
   Classical.choice, Quot.sound}, no sorryAx; remaining
   fields are hypotheses, not axioms.
5. **Docs same turn as final EXIT:0:** STATUS/plan/README/
   OBLIGATIONS + live status sheet: 10 → 7 fields
   (hg, closed_small_assembly, pronic_large_t,
   closed_small_t, curve_A, curve_B, curve_B_small),
   log path + sha quoted, labels whole. Commit/push only
   on Jason approval for that action.

## Acceptance / failure routing

- Accept step iff: field+doc deleted (grep: no shadow
  field remains), use site rewired, check EXIT:0 with
  log+sha, axioms scratch clean. Edits without EXIT:0 =
  applied-unchecked, never "discharged".
- Import-name failure = named-module gap, add and
  recheck; proof-body failure = stop, do not edit copied
  bodies to fit; OAI import failure on GHA = venue gap,
  not a result.
- After 4: assembly still owes hg packaging,
  closed_small_assembly file, pronic_large_t,
  closed_small_t, curve_A/B/B_small (Coleman true-Ann +
  δ_class) — wire steps close no curve, no leaf, no
  reduction; nothing to Left to Solve from this sheet.

## Do-not-write

- "Wire-only" for field 4 without naming repunit
  conversion + absent olean + riding `#print axioms`.
- Glue RawSol = bridge RawSol; fields discharged before
  EXIT:0; bridge GHA-checked (OAI absent); φ checked
  (in flight/failed SIGTERM, not landed); curve_A ≤21.

## Friction footer

- Trouble: venue changed mid-plan (GHA parallel landed,
  local balloon persists) while source sheet assumes
  local serialized checks; bridge's OAI imports silently
  exclude it from the new venue, so a naive dispatch
  burns a slot on import failure and misreads it as proof
  failure. Same class as paircheck GP EXIT:0-with-errors:
  venue/exit semantics differ per lane.
- Rule: every apply sheet names check venue per file with
  import-closure evidence (OAI/Mathlib/repo oleans) and
  acceptance = EXIT:0 log+sha+axioms in that venue;
  dispatch without closure evidence is returned unstaffed.
- Expected effect: patches land first-try or fail only on
  named import gaps; no slot burned on venue mismatch, no
  unchecked edit quoted as discharge.
