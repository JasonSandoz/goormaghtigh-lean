# swarm116 — Q1–Q4 queue preconditions (local audit)

Date: 2026-12-21. Light read-only audit of
`drafts/swarm116_dispatch_queue.md` Q1–Q4; this note is the only write.
No git writes/dispatch/Lean/GHA/CAS (git read only). H2 OPEN, closes=0,
delta_paid=0; nothing below is dispatched or banked by this lane.

## Pushed-state evidence available locally (all Q)

- Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`;
  HEAD = `850d7101c2459149b9d47b394e498366632b617b`
  (`t17 iso diag slot prep, getwalltime fixes t16/t17`).
- Local remote-tracking ref
  `origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2` = same
  `850d7101…`, `HEAD...@{u}` = 0 ahead / 0 behind. So every file whose
  working-tree sha = HEAD sha below is, on local evidence, already on
  the pushed ref. Caveat: this lane did not fetch (`.git/FETCH_HEAD`
  mtime Dec 21 17:03) and did not run `gh` — main must re-verify the
  remote head + `gh run list` dedupe (same kind+target) before any
  dispatch, per the queue's universal preconditions.
- Working tree is broadly dirty (many untracked drafts, deleted
  `__pycache__`); only the per-file states below matter. A commit for
  Q1/Q4 must be path-scoped, never `git add -A`.

## Q1 — t18 81 axioms scratch: NOT dispatch-ready (build + commit owed)

| File | Exists | sha256 (working tree) | In HEAD/pushed ref? |
|---|---|---|---|
| `drafts/cond2_enlarged_t18_axioms_scratch.lean` (target) | NO | — | no |
| `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` (source) | yes, 1,157,405 B | `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e` = queue's `afa12638…d7e` ✓ | NO — untracked (`??`) |
| `drafts/swarm112_axioms_harness.md` (81-print block) | yes | `c0ef26ecac248db3…` (full: see below) | NO — untracked (`??`) |

Source sanity: 81 `^theorem` lines, no `^import` (self-contained, so
the scratch needs no other repo file on the ref). Harness states the
81-print block at its §"Print block (all 81; copy verbatim)".

Main commit list (Q1): build scratch verbatim per queue (copy source +
81 prints, preflight count/diff/name-set), then commit+push at minimum
`drafts/cond2_enlarged_t18_axioms_scratch.lean`; provenance-strong
option also commits source + harness (both currently untracked, so a
later rebuild/audit otherwise has no ref anchor). Record new pushed
head; dedupe; dispatch 1800/60, oai=false.

## Q2 — assembly 8-field bridge: dispatch-ready modulo dedupe/head

| File | Exists | sha256 | In HEAD/pushed ref? |
|---|---|---|---|
| `h2_spectral_bridge_full.lean` (target) | yes | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` = queue's `0b7fda05…98e25a` ✓ | YES — tracked, clean, HEAD sha identical |
| `h2_t20_t21_finite.lean` (local import) | yes | `15395e74dc4212d8…` | YES — tracked, clean |
| `h2_t22_y4096_ext.lean` (local import) | yes | `261ab2baff8586ff…` | YES — tracked, clean |
| `h2_y_mod4_eq2_kill.lean` (optional repo_deps piggyback) | yes | `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3` | YES — tracked, clean |
| `h2_eisenstein_inert_locks.lean` (optional smoke) | yes | `f863d33d2f1ebffc…` | YES — tracked, clean |
| `.github/workflows/heavy-slot.yml` | yes | `86bad47dbe03f732…` | YES — tracked, clean; NO `repo_deps` input/step present |

Main commit list (Q2): none for the plain 8-field dispatch
(3600/180, oai=true) — target+local imports already on pushed ref
`850d7101…`. The optional piggyback is NOT available as-is: venue
workflow commit (repo_deps input+step, alone, YAML-checked) is still
owed before `-f repo_deps=…` can be passed. Dedupe + head record
still owed (main-held, not checked here).

## Q3 — phi t10 split, 12 targets: dispatch-ready modulo dedupe/head

`sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo root:
12/12 OK, EXIT:0. All 13 files (12 targets + MANIFEST) tracked, clean,
HEAD sha = working-tree sha — i.e. already on pushed ref `850d7101…`.
No `^import` in any target. Manifest shas (verified):

- common `cd791036c44d88f4…`, row0 `3b1b9f0405506c83…`,
  row1 `a9dcdff08ca61b51…`, row2 `30f007c0c0d9b2e2…`,
  row3 `d775882c46831ec4…`, row4 `6b701ab67c85795a…`,
  row5 `3d4ab317b8ddfe35…`, row6 `403bb35359e1d571…`,
  row7 `846ee15feddf4ce0…`, row8 `a07773114fac5c3c…`,
  row9 `79f1ba850fe0cb74…`,
  assembly `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`
  (= queue's `ad4cde04…d3ec1` ✓); MANIFEST itself `eae67f516f17d4e2…`.

Main commit list (Q3): none. Dispatch set stays 12 (banked 0/12 on
repo evidence) in queue order, 600/30 each, oai=false, one per
target; dedupe per target + head record owed.

## Q4 — BDDF t14 verifier shard0: NOT dispatch-ready (create + commit owed)

| File | Exists | sha256 (working tree) | In HEAD/pushed ref? |
|---|---|---|---|
| `drafts/bddf_t14_verify_shard0.py` (target wrapper) | NO | must be `a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e` (16 lines, 544 B, per wrapper spec) | no |
| `drafts/bddf_t14_shards.py` (patched) | yes | `9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701` = queue's `9aac97cb…4701` ✓ | NO at this sha — tracked but MODIFIED (` M`); HEAD version sha `398aa9e8d4d7ac09…` ≠ patched |
| `drafts/bddf_plateau.py` (import) | yes | `1b34c350b4e9be3c…` | YES — tracked, clean |
| `drafts/bddf_prime_witness.py` (import) | yes | `7eddd4eda3b6bee6…` | YES — tracked, clean |
| `drafts/t14_selmer_fast_v3.json` | yes | `c98391f18d8e17e0…` | YES — tracked, clean |
| `drafts/banked_t14_shard0/slot.log` (producer log) | yes, 8,147,629 B | `f4c33b4387870997…` | NO — untracked (`?? drafts/banked_t14_shard0/`) |
| `drafts/swarm116_bddf_t14_verifier_wrapper_spec.md` | yes | `7481a2957a614fdb…` | NO — untracked |

Producer log content check: tail carries
`RESULT bddf_t14_pairing_gp shard=0 lo=0 hi=156250 primes=14373
candidates=14165 paired=14165 skipped=0 B0=5000000 … delta_paid=0
grh=1` and `EXIT:0` ✓ (matches queue precondition). Note the other
31 `drafts/banked_t14_shard*/` dirs are also untracked — Q4 needs
only shard0's log on the ref; committing all 32 is a main choice,
not a Q4 precondition.

Main commit list (Q4): create wrapper verbatim from spec +
hash-check `a1c6ecf8…962e`, then commit+push exactly:
`drafts/bddf_t14_verify_shard0.py`,
`drafts/bddf_t14_shards.py` (patched sha above — dispatching at
current HEAD would run the unpatched `398aa9e8…` version),
`drafts/banked_t14_shard0/slot.log`. Imports + JSON already pushed.
Then dedupe, record head, exactly one dispatch 900/30, args/env
empty, oai=false.

## Consolidated main commit list

1. Q2 + Q3: no commit needed — dispatchable at current pushed head
   `850d7101…` after remote-head re-verify + dedupe. (Optional Q2
   piggyback additionally needs the venue workflow commit first.)
2. Q1: build scratch; commit scratch (ideally + source + harness).
3. Q4: create wrapper; commit wrapper + patched `bddf_t14_shards.py`
   + `banked_t14_shard0/slot.log`.
4. Sequencing caution: Q1/Q4 commits move the pushed head; Q2/Q3
   slot.log `head:` will then be the newer head — still valid
   (their file shas unchanged), but record which head each dispatch
   used. Path-scoped adds only (tree broadly dirty).
5. Still main-held for every Q: fresh remote-head check, `gh run
   list` dedupe, caps frozen as queued, bank slot.log same turn.

Full harness sha (Q1): `drafts/swarm112_axioms_harness.md`
sha256 prefix `c0ef26ecac248db3` (prefix only recorded this lane).

RESULT swarm116_queue_preconditions head=850d7101_upstream_equal_0_0 Q1_scratch_absent_source_afa12638_untracked Q2_bridge_0b7fda05_pushed_clean_venue_repo_deps_absent Q3_phi12_manifest_OK_pushed_clean Q4_wrapper_absent_shards_9aac97cb_modified_unpushed_shard0log_untracked_paired14165_EXIT0 imports_json_pushed main_commits=Q1_scratch_plus_provenance,Q4_wrapper_shards_log Q2Q3_commit_none dispatched=0 lean_run=0 git_write=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: queue says "target committed/pushed" generically, but the
  four Q items split 2-ready/2-not, and Q4's patched file exists at
  the right sha only in the working tree (HEAD carries a different
  sha) — dispatching Q4 at today's head would silently run unpatched
  code, the exact vacuous-run failure the queue warns about for
  wrong-ref. Rule: every queue note carries a per-file
  wt-sha vs HEAD-sha vs tracked table (this note's shape) before
  main dispatches. Measure: zero dispatches whose slot.log head
  lacks the queued target sha.
- Trouble: pushed-state evidence here is local-tracking-ref only
  (no fetch/gh allowed in-lane), so "pushed" is one step stale by
  construction. Rule: light audits label it "local evidence" and
  main re-verifies remote head + dedupe in the dispatch turn —
  never quote this note as proof of remote state.
