# swarm123 — Assembly next: BridgeInputs 8 fields, step 4 blocked

2026-12-22 ~03:14 PST. FAST audit, read-only except this file.
No Lean/GHA/git by author. H2 OPEN; wiring moves no % and pays
no leaf. Head `3204691` (bank t18 bridge slot failure).

## Verified on disk this slot (unchanged since swarm118)

- `h2_spectral_bridge_full.lean` sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  — identical pin to swarm116/117/118 despite head moving
  `acb792a → 3204691`; target untouched by intervening commits.
- `structure BridgeInputs` :3103, exactly **8 fields**: `hg`
  :3107, `closed_small_assembly` :3113, `pronic_large_t` :3122,
  `closed_mod4` :3126, `closed_small_t` :3130, `curve_A`,
  `curve_B`, `curve_B_small`.
- Steps 6 (`prime_factor`) + 7 (`exists_prime_two_mod_three`):
  applied in-file, **unchecked** — no banked bridge slot.log at
  this sha (no `drafts/banked_*bridge*` for this target; the t18
  banked log is a different target). Do not re-apply, do not
  quote 10 fields, do not call 6/7 discharged.
- Step 4 `closed_mod4`: **unapplied** — field :3126 present,
  sole use `exact H.closed_mod4 s hmod4` :3374, no
  `closed_mod4_of_rawSol`, no kill import. Supplier exists and
  is checked elsewhere (`h2_y_mod4_eq2_impossible`,
  `h2_y_mod4_eq2_kill.lean:1938`, GHA 50852376977 EXIT:0);
  applier `drafts/assembly_step4_apply.py` dry-run verified
  swarm116/118 (8→7, out sha `4e3ea054…17b1c4c`).
- Both step-4 blockers still live: (1) no 8-field green gate
  banked (Q2 never dispatched/banked); (2) kill-olean venue
  absent — `h2_y_mod4_eq2_kill.olean` not on disk and
  `repo_deps` count in `.github/workflows/heavy-slot.yml` = 0
  (re-grepped this slot), so a step-4 bridge check would fail
  at the kill import in GHA and exceeds local ~1.85GiB host.
  Venue patch specced exact in
  `drafts/swarm116_assembly_venue_prep.md` (opt-in `repo_deps`
  input + build step, default empty = current behaviour).
- No other field is wire-only: `hg` supplier elsewhere but
  798-module closure, wire last; `closed_small_assembly` file
  absent on disk; `pronic_large_t` no supplier (BHV false as
  quantified); `closed_small_t`/`curve_A`/`curve_B` partial
  finite-layer data only, no supplier theorem;
  `curve_B_small` no supplier. Full table:
  `drafts/swarm118_assembly_audit.md`.

## Exact next wiring step (not gated on any Jason decision)

**Main dispatches Q2, the 8-field bridge gate check, at current
head.** Caps frozen as sheeted (inner 3600 / job 180, `oai=true`);
no cap raise, no R3, no Jason pick involved. Pre-dispatch, in
the dispatch turn: re-verify target sha `0b7fda05…98e25a`
(STOP otherwise), fresh `gh run list` dedupe (any queued/running
lean+`h2_spectral_bridge_full.lean` = wait, never re-dispatch),
record actual head (`3204691` or later — valid provided target
sha unchanged; swarm117's `acb792a` head pin is superseded,
inputs/acceptance unchanged).

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh run list --workflow heavy-slot.yml --limit 50   # dedupe: no in-flight lean+bridge
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (pre-registered, `drafts/swarm117_q2_truncation_amended.md`):
conjunctive — 7× OAI EXIT:0 + 7 sha OK + target EXIT:0 in
`slot.log` + RSS + head match. Only shape 0 banks the 8-field
gate (recording steps 6+7 checked against this sha); job-kill/
truncation shapes are void for Q2, fields stay 8-unbanked, no
same-shape retry or cap raise without Jason. Do **not** pass
`-f repo_deps=…` on Q2 — that input does not exist yet.

Then, in order, still no Jason gate: (a) land the venue
`repo_deps` workflow patch per swarm116 prep (own commit,
default-empty, re-price nothing); (b) only after Q2 green folds
**and** venue exists, apply step 4
(`python3 drafts/assembly_step4_apply.py [--apply]`, expect out
sha `4e3ea054…17b1c4c`), commit/push within standing scope,
re-dispatch same shape with
`-f repo_deps=h2_y_mod4_eq2_kill.lean`; acceptance RESULT+EXIT:0,
axioms scratch no sorryAx, fields=7; update
STATUS/plan/README/OBLIGATIONS same turn. Stacking step 4 onto
an unchecked 6+7 (apply-then-check 6+7+4) is a waiver main must
record explicitly — not the default, not assumed here.

After 7 fields the next assembly item is field 2
(`closed_small_assembly` standalone file), then 3, 5, 8/9, 10,
`hg` last — no reordering math-debt fields under a wiring label.

## Do-not-write

10 fields; 6/7 discharged pre-gate; step 4 "ready to apply"
without gate+venue; Q2 dispatched/banked (it is neither);
`acb792a` as expected Q2 head; assembly done / % bump from
wiring; curve_A ≤21; closed_small as False.

RESULT swarm123_assembly_next fields=8 step6_7=applied_unchecked step4=unapplied_blocked_gate_plus_venue target_sha=0b7fda05_unchanged head=3204691 Q2=undispatched_unbanked repo_deps=absent next=main_dispatch_Q2_caps_frozen jason_gate=none closes=0 H2_open EXIT:0

## Friction footer

- Trouble: assembly state has now been re-audited at swarm110,
  112, 116, 117, 118 and 123 with zero on-disk change — the
  bottleneck is not prep, it is that Q2 (a single main dispatch)
  and the venue workflow commit keep not landing while audit
  lanes re-verify the same sha. Each re-audit also risks quoting
  a stale head pin (`850d710` → `acb792a` → `3204691`).
- Rule: no further assembly audit lane until either Q2 is
  dispatched or the venue patch lands; briefs state target sha
  (stable) and treat head as record-at-dispatch, never as a pin
  to re-verify in a lane. If Q2 is still undispatched next
  swarm, main either dispatches it or records why not in
  STATUS — silence is the friction.
- Expected effect: next assembly artefact is a banked slot.log
  or a workflow diff, not another audit sheet.
