# swarm79 4/10 — W1 landing: missing pieces + exact snippet edits (no apply)

2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch,
and NO edit applied to the snippet or target by this agent — §2 is
copy-ready text for whoever main assigns the pre-slot edit to.
Basis: `drafts/swarm78_w1_complete.md` (verdict: content-complete,
not dispatch-ready, not landed), re-verified this run by grep/sha
only: snippet `drafts/w1_checka_snippet.lean` 319 lines sha256
`c8ae53a4…6048`, target `h2_spectral_bridge_full.lean`
`72dc569a…c39c`, glue `h2_bridge_glue.lean` `0ca38491…e47b` —
all unchanged. No `drafts/check_*assembly_w1*.log` exists.
Target anchors re-read: `RawSol` :3012 (`heq` :3020), `pronic19`
:3026-3028, section comment :3029, `BridgeInputs` :3037,
`prime_factor` field :3070-3071, `exists_prime_two_mod_three`
field :3075-3076, `no_rawSol` :3309-3310 (`ht6` hyp :3310).

## 1. Missing pieces to land W1 (dispatch order)

Nothing mathematical/declarational is missing (swarm78). Missing,
in order — 1–2 snippet edits (§2, before the serialized slot),
3–7 main-only launch conditions, 8 the closing evidence:

1. **Delimit the insert block** in the snippet (edit E1). Header
   :10-11 says "Insert this whole block" but insertable code is
   :91-319; :1-90 is audit header and must not land. Add explicit
   INSERT BELOW/ABOVE markers + the short provenance comment that
   *does* land. Until then main does comment surgery in-slot.
2. **Fix 4 stale `bridge_full:` line refs** in section comments
   (edits E2–E5): snippet :148, :167, :233, :261. Drop the numbers,
   keep names — see §2 note: re-basing to today's numbers is
   self-defeating, the insert itself shifts every target line
   below :3028 by the block length (~242 lines), so any landed
   number for `BridgeInputs`/`no_rawSol` is stale on arrival.
3. **Gate call recorded before any target edit**: A-vs-B decision
   in the log header (gate §3.1.1, `drafts/w1_gate_call_20261221.md`).
   Check A leaves all 10 `BridgeInputs` fields untouched;
   field/ht6 deletion is Check B, never combined with A.
4. **Memory gate PASS at the launch minute** — the binding
   blocker. Gate B: MemAvailable ≥1024 MiB AND SwapFree ≥512 MiB,
   bare-PASS-defer rider, re-read before EACH check A–D, never
   lowered to fit. This run's snapshot (swarm running, NOT a
   launch reading): MemAvailable 998,904 kB (~975 MiB, still
   under gate B), SwapFree 1,048,180 kB. Improved from swarm78's
   ~178 MiB but still fails; needs quiesced swarm/heavy CAS and
   a launch-minute re-read with real margin.
5. **Preflight re-pins by main**: target/glue sha256 vs header
   above, `BridgeInputs` field-count grep = 10,
   `test -x ~/.elan/bin/lean` (bare `lean` EXIT:127 trap; 4.34.1),
   oleans present (`h2_t20_t21_finite.olean`,
   `h2_t22_y4096_ext.olean`; missing/stale = separate pre-slot,
   W1 does not rebuild), `test ! -e
   drafts/check_20261221_assembly_w1_glue.log` (never overwrite;
   new attempt = new log name). Also re-pin snippet sha AFTER
   edits E1–E5 land in it — the `c8ae53a4…` pin above is pre-edit.
6. **Serialized Check A** (main only, one Lean at a time): copy
   strictly between the E1 markers into target after `pronic19`
   ends :3028, before section comment :3029, blank line each
   side, inside `GoormaghtighH2Spectral` (`RawSol` :3012 in
   scope); then `timeout 900 ~/.elan/bin/lean -j1 -s65536
   h2_spectral_bridge_full.lean` with pinned LEAN_PATH (verbatim
   command + START-header fields + peak-RSS wrapper: swarm77 §3),
   log `drafts/check_20261221_assembly_w1_glue.log` ending wall /
   peak RSS / `EXIT:<n>`. Missing RESULT/EXIT line = failure
   even on process exit 0.
7. **Imports, evidence-driven only**: snippet has none (correct).
   Which of the six candidates
   (`Mathlib.Algebra.BigOperators.Group.Finset.Basic`,
   `Mathlib.Data.Nat.Factorization.Induction`,
   `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
   `Mathlib.Tactic.NormNum.Prime`, `Mathlib.Tactic.Ring`) are
   needed is unknown until Check A; add only on
   unknown-identifier failure, one per re-check, new log name,
   never wholesale Mathlib, never `h2_bridge_glue`. Contingency,
   not a known gap; pre-adding violates minimal-imports.
8. **Post-check evidence chain** (all currently absent): Check A
   EXIT:0 log → Check B (field/ht6 deletion + use-site rewrite,
   separate slot) → Check C `#print axioms` scratch (never
   landed; expect ⊆ {propext, Classical.choice, Quot.sound}) →
   Check D per gate. Then md updates (STATUS/plan/README/
   OBLIGATIONS) recording W1 landed-but-Check-B-pending state.
   W1 closes no curve, no branch, not H2; 8 fields after Check B
   stay labelled obligations. Nothing committed/pushed/submitted
   without Jason approval.

Explicitly NOT missing: any declaration, proof body, helper,
public statement, or argument (16 decls, verbatim-mod-`private`
from glue; swarm77/78). A Check A body failure against target
`RawSol` would be a new finding, fixed one lemma per check
(gate §4) — not evidence the snippet was a skeleton.

## 2. Exact snippet edits (apply to `drafts/w1_checka_snippet.lean` only)

All five are comment-only; no declaration/statement/body token
changes. Apply E1–E5 in one pre-slot edit, then re-pin sha256 and
record it in the Check A log header (item 5). Line numbers below
are pre-edit (sha `c8ae53a4…6048`); apply E2–E5 first or E1 first,
either way the quoted old-strings are unique in the file
(verified by grep this run: each `bridge_full:` ref occurs once).

### E1 — delimit insert block + landing provenance

(a) Replace header lines 10–11:

```
-- comment at :3029 / `structure BridgeInputs` at :3037. Insert
-- this whole block there (with a blank line before and after);
```

with:

```
-- comment at :3029 / `structure BridgeInputs` at :3037. Insert
-- ONLY the text strictly between the INSERT BELOW / INSERT
-- ABOVE markers below (blank line before and after in target);
-- this audit header (lines above INSERT BELOW) does not land.
```

(b) Insert immediately before line 91
(`/-- Local repunit, Finset-sum form matching Goormaghtigh.repunit. -/`):

```
-- ===== INSERT BELOW: copy from the next line =====
/-! ## W1 glue closure (Check A)

Bodies verbatim from `h2_bridge_glue.lean` (sha256
0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b),
adapted from the checked R3 file
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`;
visibility-only adaptations (`private` on `repunit`,
`eq_repunit_of_mul`, `eq_repunit_of_rawSol`,
`ht6_and_y36_of_rawSol`). Credit: Gemini (Google) Neon High,
theorem guidance. -/

```

(c) Append after line 319 (end of file, `ht6_of_rawSol` body):

```
-- ===== INSERT ABOVE: copy up to the previous line =====
```

Copy rule for main: target receives exactly the lines strictly
between the two marker lines — i.e. the provenance block in (b)
plus snippet :91-319 (with E2–E5 applied) — nothing else.

### E2 — snippet :148 (section comment above `eq_repunit_of_mul`)

Old: `The conversion owed at bridge_full:2811-2818. Cancellation of the`
New: `The conversion owed at the `RawSol.heq` interface above.`
     `Cancellation of the`
(i.e. two lines; keep following line `positive factor y - 1
against the geometric identity. -/` unchanged. Name-only: the
`RawSol`/`heq` anchor sits above the insert point so its number
would survive, but names survive every future insert too.)

### E3 — snippet :167 (above `prime_dvd_x2x1`)

Old: `Discharges BridgeInputs.prime_factor, bridge_full:2864-2865. -/`
New: `Discharges the `BridgeInputs.prime_factor` field below. -/`

### E4 — snippet :232-233 (above `exists_prime_two_mod_three`)

Old:
```
Discharges BridgeInputs.exists_prime_two_mod_three,
bridge_full:2869-2870. Same Nat.recOnMul pattern as
```
New:
```
Discharges the `BridgeInputs.exists_prime_two_mod_three` field
below. Same Nat.recOnMul pattern as
```

### E5 — snippet :261 (above `ht6_and_y36_of_rawSol`)

Old: `Discharges the ht6 hypothesis of no_rawSol, bridge_full:3001-3002,`
New: `Discharges the `ht6` hypothesis of `no_rawSol` below,`
(following lines `and gives the Branch B normalization…` unchanged.)

Note on E3–E5 vs swarm78's "re-base or drop": drop is strictly
better here. Pre-insert anchors are `prime_factor` :3070-3071,
`exists_prime_two_mod_three` :3075-3076, `no_rawSol` :3309 —
all below the :3028 insert point, so landing those numbers
makes them wrong by ~+242 lines the moment Check A inserts.
If main prefers numbers anyway, they must be post-insert
(pre-insert + inserted-line-count), computed at insert time,
not copied from this sheet.

### Post-edit verification (grep/sha only, no Lean)

- `grep -c 'bridge_full:' drafts/w1_checka_snippet.lean` → 0.
- `grep -n 'INSERT BELOW\|INSERT ABOVE'` → exactly 2 hits,
  bracketing provenance + 16 declarations.
- Declaration count unchanged (16), zero
  `sorry|axiom|native_decide|admit|^import` hits.
- New sha256 recorded; snippet still labelled not-standalone /
  not Lean-checked in target context until Check A log exists.

## Friction footer

- Slowed by: little. swarm78 already enumerated the missing
  pieces; this slot's work was turning items 1–2 into exact
  old/new strings and re-verifying pins/anchors. One real
  judgement: E3–E5 drop numbers instead of re-basing (swarm78
  allowed either) because the insert shifts the very lines the
  refs point at — re-basing pre-insert numbers lands stale refs
  by construction.
- Guessed: nothing load-bearing. Unmeasured, labelled: inserted
  block length (~242 lines = 229 code lines :91-319 + 11
  provenance lines + 2 target blank lines; E2/E4 each add one
  net line inside the 229, so treat 242 as ±2 until applied), which candidate imports Check A needs, Class-M peak
  RSS, whether 1024 MiB suffices, when MemAvailable clears gate
  B under quiesce (975 MiB under swarm load is not a launch
  reading).
- Rule that would help: landed comments reference declarations
  by name, never by `file:line` — line refs into the same file
  rot on the very insert that lands them (this is the third
  swarm slot spent on these 4 refs: swarm77 flagged, swarm78
  re-flagged, swarm79 drafted the fix; E1–E5 still unapplied).
  Apply comment-only snippet fixes in the same slot that
  identifies them when scope allows, or explicitly assign the
  apply slot — otherwise audits accumulate faster than edits.
  Measure: slots spent re-flagging known comment defects.
