# swarm92 9/10 — pronic Nat.prime_three fix / topo rerun state

Checked 2026-12-21 ~09:36 PST. Read-only; no Lean/git/heavy/dispatch.

## Verdict: fix NOT applied; no topo rerun since pronic3

- `h2_free_kills.lean:96` still reads verbatim:
  ```lean
  have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
  ```
  `grep prime_three h2_free_kills.lean` → no hits. (Line 117 `(by norm_num)`
  for `0 < 3` is arithmetic, passes, leave alone.)
- File sha256 `8830797dc12b81d26ce5009e4a80f71fbe5af42b984e5b3f7bcfedbd63718ece`
  — identical to the pin in all three banked pronic logs
  (`drafts/swarm90_pronic_error.md`); mtime 2026-12-19 18:16 UTC, untouched.
- Proposed fix (swarm90 §3, still pending): replace `(by norm_num)` at :96
  with term lemma `Nat.prime_three` — no new import needed; plain `norm_num`
  lacks the primality extension under this file's minimal imports, leaving
  `⊢ Nat.Prime 3` unsolved (the file's only error).

## Topo rerun state

- Latest banked topo log is still `drafts/banked_20261221_pronic3_50856563133.log`
  (2026-12-21 17:27 UTC): `RESULT pronic_topo upto=9 ok=4/9 fail=h2_free_kills`,
  `h2_free_kills rc=1 elapsed=2.4s`; qadic clean (4/4 standard axioms).
  No pronic4 / newer topo log exists in `drafts/`; no swarm91/92 note
  mentions `prime_three` or a rerun.
- Progression: pronic ok=0/9 (quad_ideal_bridge) → pronic2 ok=3/9
  (qadic_aligned_jay) → pronic3 ok=4/9 (h2_free_kills). Next 5 files
  (upto=9) unreached.
- sorryAx fallout remains exactly 2 theorems downstream of :96:
  `h2_not_mod_three_eq_one`, `h2_odd_t_of_mod_three_eq_two`
  (error-recovery sorryAx; no literal `sorry` in source).

## Next step (main-agent serialized Lean only)

1. Apply one-line edit at `h2_free_kills.lean:96`: `(by norm_num)` → `Nat.prime_three`.
2. Rerun pronic topo dispatch (banked run-slot route); expect ok≥5/9 or next
   file's first error. Do not claim h2_free_kills clean until that log shows
   rc=0 + both theorems above on `[propext, Classical.choice, Quot.sound]`.

## Friction footer

- FOLD: swarm90 already diagnosed this exactly; two swarm generations
  (91/92) later the one-line fix is still unapplied and topo unrerun —
  diagnosis without an owner/edit slot decays. Rule: a swarm note naming a
  single-line fix must name the applying agent/slot in the same note, or
  the next swarm re-derives state instead of advancing it (this file).
- Slowed by: nothing technical — sha-pin comparison made state check trivial.
