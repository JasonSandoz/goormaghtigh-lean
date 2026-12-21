# Assembly wire-only exact — fields 4/6/7 patch plan

Swarm75 replacement, 2026-12-21. No Lean/git/heavy CAS/commit
by author; main agent only, serialized, memory gate re-read at
launch minute. Source: `drafts/assembly_fields_next_exact.md`
(step 1: wire 6,7,4 in that order; 10 → 7 fields, no math
debt paid). Grep-verified at write time against
`h2_spectral_bridge_full.lean` (BridgeInputs:3037, fields
3060/3070/3075, use sites 3155/3158/3319), `h2_bridge_glue.lean`
(311 lines, EXIT:0 `drafts/check_20261219_h2_bridge_glue.log`),
`h2_y_mod4_eq2_kill.lean` (1967 lines, axioms
[propext, Classical.choice, Quot.sound] in
`h2_y_mod4_eq2_kill_check.log`). Credit: Gemini (Google) Neon
High; spectral OpenAI openai/math d8a83e95f278 + Tariolle
arXiv:2612.26449.

## The trap first: two different RawSol types

`h2_bridge_glue.lean:50` defines `BridgeGlueDraft.RawSol`,
field-for-field identical to bridge `RawSol:3012` (x y t hx hy
ht hy_even heq, heq multiplied form) but a **distinct type**.
So `prime_factor_of_rawSol` (glue:192) does NOT apply to a
bridge `RawSol` by defeq. Two legal routes per field, pick
once, do not mix:

- **Route I (inline, recommended for 6/7):** copy the small
  proof bodies into bridge second namespace
  (`GoormaghtighH2Spectral`, reopened :2990) before
  BridgeInputs. No new import of glue, no duplicate RawSol.
- **Route II (import + convert):** `import h2_bridge_glue`,
  build its olean first (absent at write time; only
  t20_t21/t22 oleans exist), and at each use site construct
  `⟨s.x, s.y, s.t, s.hx, s.hy, s.ht, s.hy_even, s.heq⟩ :
  BridgeGlueDraft.RawSol`. Works, but permanently imports a
  draft-named namespace + duplicate structure into the bridge.

Field 4 needs Route II for the kill file itself either way
(1967 lines; inlining is not wire-only), plus a repunit-form
conversion the field statement hides — see §4.

## Step 6 — prime_factor (bridge:3070-3071)

Field: `∀ s : RawSol, ∀ p : ℕ, p.Prime → p ∣ s.x^2+s.x+1 →
p = 3 ∨ p % 3 = 1`. Sole use: `H.prime_factor s p hp hpN`
at :3158 in `not_mod12_four:3151`.

Patch (Route I):
1. Imports: add only what glue:35-42 lists that bridge
   :1-13 lacks and the copied body needs — expected
   `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`
   (bridge already has NormNum, IntervalCases; verify
   `ZMod.pow_card_sub_one_eq_one` / `ZMod.natCast_eq_zero_iff`
   resolve, add `Mathlib.Tactic.NormNum.Prime` only if the
   check demands it). Copy verbatim to first green, then
   minimize; never wholesale Mathlib.
2. Insert before BridgeInputs (after `pronic19:3027`):
   `private lemma prime_dvd_x2x1` copied verbatim glue:155-190
   (R3:150-185 origin; keep private, name free in bridge —
   grep: no `prime_dvd` in bridge at write time), then
   ```lean
   theorem prime_factor_of_rawSol (s : RawSol) (p : ℕ)
       (hp : p.Prime) (h : p ∣ s.x ^ 2 + s.x + 1) :
       p = 3 ∨ p % 3 = 1 :=
     prime_dvd_x2x1 s.x p hp h
   ```
   (glue:192-194 verbatim; now bridge RawSol).
3. Delete field + its doc comment (:3065-3071). Do not
   shadow: no `prime_factor` field may remain.
4. Use site :3158: `H.prime_factor s p hp hpN` →
   `prime_factor_of_rawSol s p hp hpN`.
5. Serialized check (main only, gate re-read): bridge
   EXIT:0, log + sha recorded same turn; axioms scratch for
   `not_mod12_four` ⊆ {propext, Classical.choice, Quot.sound}.
   Acceptance: 10 → 9 fields. Failure routing: unresolved
   ZMod names = import gap (add named module, recheck);
   anything else = stop, do not edit proof body to fit.

## Step 7 — exists_prime_two_mod_three (bridge:3075-3076)

Field: `∀ n : ℕ, 1 < n → n % 3 = 2 → ∃ p : ℕ, p.Prime ∧
p ∣ n ∧ p % 3 = 2`. Sole use: `H.exists_prime_two_mod_three
(s.y + 1) (by omega) (by omega)` at :3155. No RawSol, so
this one is genuinely wire-only under either route.

Patch (Route I, same slot as step 6 or immediately after):
1. Import: `Mathlib.Data.Nat.Factorization.Induction`
   (glue:36) for `Nat.recOnMul` — bridge has only
   `Mathlib.Data.Nat.Factorization.Basic` (:3); do not assume
   Basic re-exports the induction principle, check decides.
2. Insert before BridgeInputs: theorem copied verbatim
   glue:224-245, name `exists_prime_two_mod_three` (free in
   bridge once field deleted; while field exists the name is
   `BridgeInputs.exists_prime_two_mod_three`, no clash, but
   delete field in same patch to avoid a shadowed reading).
   Skip glue's `dvd_x2x1_mod_three:196-214` — not needed here.
3. Delete field + doc comment (:3072-3076).
4. Use site :3155: drop `H.` prefix, arguments unchanged.
5. Serialized check + axioms scratch for `not_mod12_four`
   as step 6. Acceptance: 9 → 8 fields; `not_mod12_four`
   then depends on BridgeInputs only through its `(H :)`
   binder — if both 6/7 land, main may drop that binder and
   fix call site :3326 in the same patch, or leave binder
   (unused-variable linter) — decide at patch time, record
   which; do not leave a silent unused H.

## Step 4 — closed_mod4 (bridge:3060) — wire + conversion

Field: `∀ s : RawSol, s.y % 4 = 2 → False`. Sole use:
`H.closed_mod4 s hmod4` at :3319 in `no_rawSol:3309`.
Source theorem is NOT in field shape:
`GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible`
(kill:1938-1940) takes `{x y t} (hy : 2 ≤ y) (hmod4 :
y % 4 = 2) (ht : 2 ≤ t) (hsol : x^2+x+1 = repunit y (2*t))`
— repunit form, where bridge RawSol.heq is multiplied form.
The conversion is the owed glue, not optional:

Patch:
1. Build `h2_y_mod4_eq2_kill.olean` first, serialized,
   main only (absent at write time; 1967 lines, 22 imports
   kill:1-22 — budget accordingly, gate re-read). Note
   kill:1964 `#print axioms` rides the import: fine for
   repo bridge, forbidden in any LTS copy — flag in patch
   header, strip only in submission copy, never edit kill
   file in this slot.
2. Bridge imports: add `import h2_y_mod4_eq2_kill` beside
   :12-13 finite-cert imports. Its Mathlib imports come
   transitively; add none directly unless check demands.
3. Conversion lemma, insert before BridgeInputs (Route I
   copy from glue, namespaced repunit to avoid collision —
   bridge has no `repunit` def at write time, grep-verified):
   `def repunit` glue:47, `geom_identity` glue:103-109,
   `eq_repunit_of_mul` glue:123-131, then
   ```lean
   theorem closed_mod4_of_rawSol (s : RawSol)
       (hmod4 : s.y % 4 = 2) : False :=
     GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible
       s.hy hmod4 (by omega : 2 ≤ s.t)
       (eq_repunit_of_mul s.hy s.heq)
   ```
   Defeq point to verify at check: glue `repunit` and
   `GoormaghtighH2YMod4Eq2.repunit` (kill:59-60) are both
   `∑ i ∈ Finset.range n, y ^ i`; `exact`-level defeq
   should unfold both. If it does not, insert
   `show s.x^2+s.x+1 = GoormaghtighH2YMod4Eq2.repunit s.y
   (2*s.t)` + `unfold repunit GoormaghtighH2YMod4Eq2.repunit`
   — record which form checked; do not restate kill theorem.
   `s.ht : 3 ≤ s.t` gives `2 ≤ s.t` by omega; hy_even unused
   (kill derives Even from hmod4) — expected, not a gap.
4. Delete field + doc comment (:3058-3060).
5. Use site :3319: `H.closed_mod4 s hmod4` →
   `closed_mod4_of_rawSol s hmod4`.
6. Serialized check + axioms scratch for `no_rawSol`
   ⊆ {propext, Classical.choice, Quot.sound} modulo
   remaining fields (hg etc. are hypotheses, so scratch
   must show no sorryAx; field hypotheses do not appear as
   axioms). Acceptance: 8 → 7 fields.

## Order, acceptance, do-not-write

Order 6 → 7 → 4, one serialized check per step (6+7 may
share a slot only if main records both field deletions
against one EXIT:0 log + sha; default separate). After all
three: BridgeInputs = 7 fields (hg, closed_small_assembly,
pronic_large_t, closed_small_t, curve_A, curve_B,
curve_B_small); update STATUS/plan/README/OBLIGATIONS +
status sheet same turn as final EXIT:0, quote log + sha.
This pays zero math debt: no % bump (estimate stays
~81%/55% judgement), H2 still open, curve_A stays ≤19,
no commit/push/submit without Jason approval, R3 held.
Do not write: fields "discharged" before check EXIT:0;
closed_mod4 "wire-only" without naming the repunit
conversion; glue RawSol = bridge RawSol; φ Lean-checked
(split emitted, unchecked, monolith OOM EXIT:-9).

## Friction footer

- Trouble: source sheet calls 4/6/7 uniformly "wire only",
  but 6 hides a duplicate-RawSol type mismatch and 4 hides
  a multiplied→repunit conversion + absent olean + riding
  `#print axioms`; a patch written from the sheet alone
  fails at first check or, worse, shadows fields.
- Rule: every wire-only claim names source theorem
  signature vs field signature side by side, type identity
  of shared structures, olean existence, and conversion
  lemmas owed; "wire only" without those four is returned
  unstaffed.
- Expected effect: patch applies first-try or fails only on
  named import gaps; no silent shadow, no conversion debt
  discovered mid-slot.
