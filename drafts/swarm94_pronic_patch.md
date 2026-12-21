# swarm94 7/10 — pronic `Nat.prime_three` one-line patch + topo rerun acceptance

Scope: ONLY this sheet. Author ran no Lean/git/heavy/dispatch and did
NOT edit `h2_free_kills.lean`. Main agent applies the diff below by
hand, commits/pushes within standing H2 approval, then reruns topo.
Supersedes the apply step in `drafts/swarm90_pronic_error.md` §3 /
`drafts/swarm92_pronic_fix_state.md` / `drafts/swarm93_phi_pronic.md`
§2 (same fix; this sheet adds the diff + post-patch pin + acceptance).

## Pre-state (re-verified at writing, 2026-12-21)

- `h2_free_kills.lean` sha256
  `8830797dc12b81d26ce5009e4a80f71fbe5af42b984e5b3f7bcfedbd63718ece`
  (10767 B) — identical to the pin in all three banked pronic logs;
  latest `drafts/banked_20261221_pronic3_50856563133.log`:
  `RESULT pronic_topo upto=9 ok=4/9 fail=h2_free_kills`,
  `BUILD end h2_free_kills rc=1 elapsed=2.4s`, sole error
  `h2_free_kills.lean:96:58: error: unsolved goals ⊢ Nat.Prime 3`.
- Line 96 verbatim (in `not_prime_mod_three_eq_two_dvd_quad`, `hz1`
  branch; anchor string occurs exactly once in the file):

  ```lean
      have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
  ```

- Cause: minimal imports (`Mathlib.Data.Nat.Prime.Basic` at :2, no
  `Mathlib.Tactic.NormNum.Prime`) — plain `norm_num` lacks the
  primality extension, leaves `Nat.Prime 3` unsolved. All other
  `norm_num`s in the file are arithmetic and pass; leave them.
- sorryAx fallout is exactly the 2 downstream theorems
  `GoormaghtighH2Free.h2_not_mod_three_eq_one`,
  `GoormaghtighH2Free.h2_odd_t_of_mod_three_eq_two` (error recovery;
  no literal `sorry` in source). Other 5 axiom lines already clean.

Deviation from this pre-state at apply minute (sha or line differs)
= STOP, re-derive; never stack a second apply.

## The patch (exact, one line, diff-ready)

```diff
--- a/h2_free_kills.lean
+++ b/h2_free_kills.lean
@@ -93,6 +93,6 @@ theorem not_prime_mod_three_eq_two_dvd_quad {p x : ℕ} (hp : Nat.Prime p) (hp2 :
     have h3 : p ∣ 3 := (ZMod.natCast_eq_zero_iff 3 p).mp (by
       push_cast
       linear_combination hzeq)
-    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
+    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3
     omega
   have hz3 : z ^ 3 = 1 := by
```

- No new import: `Nat.prime_three : Nat.Prime 3` is already in scope
  via `Mathlib.Data.Nat.Prime.Basic` (:2). In-repo precedent, same
  idiom, already checked green (GHA 50852376977):
  `h2_y_mod4_eq2_kill.lean:130`
  `exact hq3 ((Nat.prime_dvd_prime_iff_eq hq Nat.prime_three).mp h3)`.
- Rejected: adding `import Mathlib.Tactic.NormNum.Prime` (heavier;
  violates import-only-what's-needed when a term lemma exists), and
  the cosmetic `haveI`→`have` at :83 (linter warning only; bundling
  it risks the `Fact p.Prime` instance — separate change if ever).
- Scope guard: identical `(by norm_num)` strings exist in
  concatenated copies (`h2_free_aligned.lean:153`,
  `h2_pronic_complete_bhv_check.lean:3629`,
  `h2_pronic_universal_check.lean:2696`, `*_check.lean` files).
  This patch touches `h2_free_kills.lean:96` ONLY — no repo-wide
  sed; copies regenerate/re-derive under their own lanes.
- Expected post-patch pin (computed from the exact replacement,
  +2 B): sha256
  `a206c2ad71d04b54c9a641340e1bde758953e254a3b8b6cd1bf28490f4c10894`
  (10769 B). Any other post sha = the applied edit is not this diff.

## Topo rerun (main only, after commit+push of the one line)

One-job GHA route (fresh runners share no dep oleans), per
`drafts/pronic_topo_dispatch.py` header; caps frozen
(`impl_pronic_topo.TOPO`: hensel_split 1800, all other core 900):

```sh
gh workflow run heavy-slot.yml --ref <pushed R1.H2 branch> \
  -f kind=python -f target=drafts/pronic_topo_dispatch.py \
  -f args="--run-slot" -f inner_timeout_seconds=10800 \
  -f timeout_minutes=240
```

Core 9 only: no `--include-composite` until core 9/9 green, never
`--include-bridge` (`h2_pronic_bridge.lean` absent). No cap raise
in-slot; expiry is a finding priced for Jason.

## Acceptance (conjunctive, parsed from banked slot.log)

Patch-level PASS (this fix landed) requires ALL of:

1. `pin h2_free_kills.lean sha256=a206c2ad…c10894` (full pin above);
   other 8 pins unchanged from pronic3 unless separately explained.
2. `BUILD end h2_free_kills rc=0` (cap=900) and no
   `h2_free_kills.lean:96` error / no `error:` in its BUILD block.
3. Both tainted axiom lines clear to standard-only:
   `h2_not_mod_three_eq_one` and `h2_odd_t_of_mod_three_eq_two`
   on `[propext, Classical.choice, Quot.sound]`; zero `sorryAx`
   anywhere in the log; other 5 free-kills lines stay clean.
4. `RESULT pronic_topo upto=9 ok=<k>/9 fail=<…>` with k ≥ 5
   (progression 0/9 → 3/9 → 4/9 → ≥5/9). If k = 5, next fail must
   be `h2_trackB_engine` (next in TOPO order) with its first error
   quoted — that is progress, not patch failure.

Topo-level PASS (separate, stronger) additionally requires
`RESULT pronic_topo upto=9 ok=9/9 fail=none` +
`RESULT pronic_topo_dispatch mode=run_slot ok=1 fail=none` +
EXIT:0 + head sha + lean version v4.34.1 in the banked log.
Missing RESULT = failure even at EXIT:0. Bank the log as
`drafts/banked_<date>_pronic4_<runid>.log` and fold
STATUS/plan/OBLIGATIONS/README same turn, superseding in place.

Ceiling: elaboration only. Even 9/9 discharges no `pronic_large_t`,
BHV stays labelled OPEN-PUBLISHED, closes no curve/leaf, moves no
H2 % by itself, nothing uploadable to Left to Solve from this lane.

## Friction footer

- FOLD: this is the fourth sheet (swarm90 → 92 → 93 → 94) naming
  the same unapplied one-line fix; each re-verification was cheap
  (sha pin) but the slot was not. Rule (now with teeth): main
  applies this diff + dispatches topo in the SAME turn it reads
  this sheet, or records a dated STOP; swarm95 must not staff a
  fifth pronic state-check — its only pronic artefact is the
  applied diff / pronic4 log / STOP.
- FOLD: identical `(by norm_num)` strings in concatenated copies
  invite a repo-wide sed that would silently widen a one-line
  patch. Rule: every apply-ready diff names its out-of-scope
  lookalikes explicitly (done above).
