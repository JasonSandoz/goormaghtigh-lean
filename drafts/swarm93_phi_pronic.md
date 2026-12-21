# swarm93 7/10 — phi t10 Lean-check + pronic prime_three/topo state

Checked 2026-12-21 ~09:41 PST. Read-only; NO Lean/git/heavy/dispatch.
Scope ONLY this file.

FOLD: both items are UNCHANGED since swarm83 (phi) / swarm92
(pronic) — phi t10 still Lean-UNCHECKED with re-shape spec
unapplied, pronic one-line fix still unapplied and topo not
rerun. No %/label movement from either. Both are now pure
owner-slot debt, not diagnosis debt: exact next checks below
need one implementer + main-serialized slots, not another
state re-derivation.

## 1. Phi t10 — per-row split, Lean-unchecked, do not retry OOM shape

Disk-verified this sheet (sha pins identical to swarm83):
- `drafts/h2_phi_t10_bridge.lean` sha256 `e98d6cac…da053`
  (22781 B / 644 lines, generator `--check` byte-identical
  PASS per `drafts/gen_phi_t10_split_20261220.log`).
  Emitted ≠ checked. Ten `row_ok_i` cheap-first
  2,3,6,9,0,1,7,8,5,4; `rows_ok` by simp assembly; no decide
  on `certRows.all`; import-free.
- `drafts/gen_phi_bridge.py` sha256 `5d2bbc60…dbdf7` —
  exactly the pre-patch sha in swarm80. Grep: no `--shape`,
  no diag/row4staged. Swarm79/80 re-shape NOT applied.
- `.github/workflows/heavy-slot.yml:146` lean line still
  buffered `/usr/bin/time -v $TO lean -j1 -s65536 target
  >>"$LOG" 2>&1` (no tee/PIPESTATUS streaming). Tee hunk
  NOT applied. No `drafts/*phi*diag*|*cheap*|*row4*` files.

Run ledger (all inconclusive, none quotable as a check;
detail in swarm83_phi_state.md):
- Local monolith (superseded sha): OOM EXIT:-9, 73s, peak
  RSS 6,014,260 kB. **Never retry that shape** (local or
  GHA un-reshaped full file).
- Local per-row split: START-only log, no EXIT
  (`check_20261220_phi_t10_split.log`, MemAvailable below
  2 GiB gate). Interrupted, not passed/failed.
- GHA 50845845193: SIGTERM exit 143, ~228s lean, no log
  tail. Timeout-vs-cancel undecidable; row_ok_4 (deg-17,
  p=7, last, decide +kernel) suspect is a guess, unproven.
- GHA 50847253259: VOID, 0 artifacts, zero diagnostic
  bytes; identity (phi vs unknown target) still conflicted
  across sheets — consequence identical either way: check
  owed whole. No newer phi run/sheet on disk supersedes it;
  `apply_phi_axioms_card.md` Gate 0 ("apply when
  50847253259 lands") can never fire as written — usable
  only after a real EXIT:0.

### Exact next checks (in order, main-serialized)
1. Main folds VOID + identity (dispatcher one-liner or
   explicit unknown) and stuck-job terminal/cancel decision;
   one-heavy-slot discipline (queue_v3).
2. ONE implementer applies swarm80 hunks (generator
   `--shape` + workflow tee streaming); `--shape full`
   byte-identity gate vs `e98d6cac…da053` FIRST; static
   audit + checker mutation flips; canonical file never
   hand-edited.
3. Prep landed at Jason-approved pushed head; dispatch
   record same minute (run/kind/target/args/head/cap/
   timeout_minutes).
4. Dispatch diag-cheap/cheap first, then row4staged —
   `timeout_minutes ≥60`, never ~5, never un-reshaped full.
   Acceptance = banked slot.log EXIT:0 + elapsed + peak
   RSS + head sha, never run conclusion alone. If
   row_ok_4 alone still fails: sub-split into staged
   irreducible/modPoly/ten symbolBit decides (swarm79);
   `native_decide` diagnostic only (ofReduceBool, not LTS).
5. Only after both EXIT:0: axioms scratch (apply_phi_
   axioms_card bundle, re-grep inventory) + M1–M6
   mutations, serial slots.
Ceiling: t10 finite layer only; delta_class open (slack 5);
GRH label unmoved; zero submittable bytes until
check+axioms+mutations+docs fold pass whole.

## 2. Pronic — Nat.prime_three fix NOT applied, topo NOT rerun

Disk-verified this sheet (identical to swarm92):
- `h2_free_kills.lean:96` still verbatim
  `have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3`;
  `grep -c prime_three` = 0. Sha256 `8830797d…8ece`,
  identical to pin in all three banked pronic logs.
  (Line 117 `(by norm_num)` for `0 < 3` passes; leave.)
- Fix (swarm90 §3, pending): `(by norm_num)` at :96 →
  term lemma `Nat.prime_three`; no new import. Plain
  norm_num lacks primality extension under minimal
  imports, leaving `⊢ Nat.Prime 3` unsolved — file's
  only error.
- Latest topo log still
  `drafts/banked_20261221_pronic3_50856563133.log`:
  `RESULT pronic_topo upto=9 ok=4/9 fail=h2_free_kills`,
  rc=1 elapsed=2.4s; qadic clean. No pronic4/newer log.
  Progression 0/9 → 3/9 → 4/9; next 5 files unreached.
- sorryAx fallout exactly 2 theorems downstream of :96:
  `h2_not_mod_three_eq_one`,
  `h2_odd_t_of_mod_three_eq_two` (error-recovery; no
  literal `sorry` in source).

### Exact next checks (main-agent serialized Lean only)
1. Apply one-line edit :96 `(by norm_num)` →
   `Nat.prime_three`.
2. Rerun pronic topo dispatch (banked run-slot route);
   expect ok≥5/9 or next file's first error. Do not claim
   h2_free_kills clean until log shows rc=0 + both
   theorems on `[propext, Classical.choice, Quot.sound]`.

## Friction footer
- FOLD: swarm79/80 (phi) and swarm90 (pronic) already
  specified both fixes apply-ready; swarm83→93 and
  90→92→93 generations later neither is applied — every
  swarm re-derives state (this file included) instead of
  advancing. Rule (restated from swarm92, now two cases):
  a note naming an apply-ready fix must name the applying
  agent/slot in the same note, and the next swarm brief
  must carry that slot as an assignment, not a re-check.
- Slowed by: nothing technical — sha-pin comparison made
  both state checks trivial; the cost is swarm slots
  spent confirming no movement.
