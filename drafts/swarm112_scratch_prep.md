# swarm112 — axioms scratch construction checklist for main

Date: 2026-12-21. Light lane only: NO git/Lean/GHA/CAS run here,
scratch NOT created, nothing dispatched; this file is the only
write. Source spec: `drafts/swarm112_axioms_harness.md` (option A
one-slot scratch recommended; option B queue2-literal two slots —
construction below is identical either way, only timing differs).
Queue context: `drafts/swarm112_dispatch_queue2.md` item 1.

## Pins verified read-only this lane

- Body: `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
  sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`,
  5,968 lines, 1,157,405 bytes, ends `-/` + newline, 81 `theorem`s,
  0 `#print axioms` lines.
- Harness: `drafts/swarm112_axioms_harness.md`
  sha256 `c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86`,
  exactly 81 lines matching `^#print axioms GoormaghtighH2StollCond2\.`.
- Print-block names = theorem names exactly: same set, same source
  order, 0 duplicates (machine-checked this lane).
- Scratch `drafts/cond2_enlarged_t18_axioms_scratch.lean` does NOT
  exist yet (verified this lane).
- **Predicted scratch sha256** (body bytes + 81 print lines appended
  verbatim at EOF, no blank separator, newline after last line;
  computed in-memory, scratch not written):
  `badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a`
  Predicted size: 6,049 lines, 1,161,963 bytes (block = 4,558 bytes).
  This pin is the point of this sheet: main records/compares it
  instead of recording whatever sha happens to result.

Ceiling unchanged whatever the slot returns: tag
`im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, `q_computed=0`,
`delta_paid=0`, `closes=0`; never bare "cond2=1", not PASS until
Lean EXIT:0 + axioms acceptance in the harness spec is green.

## Checklist for main (execute in order; STOP means do not dispatch)

```bash
cd ~/workspace/goormaghtigh-lean

# 0. Decide option A (scratch is the item-1 target, recommended)
#    vs B (plain body first, scratch second); confirm cap
#    1800/60 explicitly (queue2 leaves it unpinned — precedent,
#    not a frozen cap). Record both choices in the dispatch note.

# 1. Source + harness pins. STOP on any mismatch.
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
#    expect afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e
sha256sum drafts/swarm112_axioms_harness.md
#    expect c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86
wc -l -c drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
#    expect 5968 1157405
grep -c '^theorem ' drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
#    expect 81
grep -c '^#print axioms GoormaghtighH2StollCond2\.' drafts/swarm112_axioms_harness.md
#    expect 81

# 2. Scratch must not pre-exist. STOP if it does: do not append to
#    it (double-append / stale-body risk) and do not overwrite
#    blindly — inspect its sha first; only a byte-exact
#    badac5ae… scratch may be reused, anything else is rebuilt
#    from step 3 after main consciously removes it.
test ! -e drafts/cond2_enlarged_t18_axioms_scratch.lean

# 3. Construct: copy, then append the print block extracted
#    verbatim from the harness (no hand transcription, no blank
#    separator line, nothing after the block).
cp drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
   drafts/cond2_enlarged_t18_axioms_scratch.lean
grep '^#print axioms GoormaghtighH2StollCond2\.' \
     drafts/swarm112_axioms_harness.md \
  >> drafts/cond2_enlarged_t18_axioms_scratch.lean
#    (Manual heredoc paste of the harness block is acceptable
#    only if step 4 yields the identical predicted sha.)

# 4. Scratch pin. STOP on any mismatch — investigate whitespace/
#    ordering; never just record the differing sha and proceed.
sha256sum drafts/cond2_enlarged_t18_axioms_scratch.lean
#    expect badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a
wc -l -c drafts/cond2_enlarged_t18_axioms_scratch.lean
#    expect 6049 1161963
grep -c '^#print axioms' drafts/cond2_enlarged_t18_axioms_scratch.lean
#    expect 81

# 5. Body-preservation diff. STOP unless exactly this shape:
#    header `5968a5969,6049` followed by 81 `>` print lines,
#    0 removed/changed lines.
diff drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
     drafts/cond2_enlarged_t18_axioms_scratch.lean

# 6. Name check, order-sensitive (stronger than set equality).
#    STOP on any output.
diff <(grep -oP '^theorem \K[A-Za-z0-9_]+' \
        drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean) \
     <(grep -oP '^#print axioms GoormaghtighH2StollCond2\.\K[A-Za-z0-9_]+' \
        drafts/cond2_enlarged_t18_axioms_scratch.lean)

# 7. Commit/push scratch on the ref (main-held; GHA sees the ref,
#    not the working tree), record pushed head, then verify the
#    pushed blob itself. STOP if either sha differs.
git show <pushed_head>:drafts/cond2_enlarged_t18_axioms_scratch.lean \
  | sha256sum
#    expect badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a
git show <pushed_head>:drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
  | sha256sum
#    expect afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e

# 8. Dispatch only now, per harness spec (option A shown):
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_t18_axioms_scratch.lean \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
#    --ref mandatory (wrong-ref run is vacuous); caps as confirmed
#    in step 0, frozen thereafter. OOM/timeout ⇒ pre-registered
#    split per-theorem/per-row, never retry same shape.
```

Placement invariants: block goes after EOF (i.e. after
`end GoormaghtighH2StollCond2` and trailing friction comments;
fully-qualified names make that valid). Never insert inside the
namespace, never put `#print axioms` in the bridge/submission
file itself, never hand-edit the generated body. If construction
fails any step, rebuild from step 3 — do not patch the scratch.

## Sha-recording template (fill into dispatch note before dispatch)

```
option=A|B  cap=1800/60_confirmed_by_main=yes
body=drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
body_sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e
harness=drafts/swarm112_axioms_harness.md
harness_sha256=c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86
scratch=drafts/cond2_enlarged_t18_axioms_scratch.lean
scratch_sha256_predicted=badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a
scratch_sha256_actual=<must equal predicted, else STOP>
scratch_lines=6049 scratch_bytes=1161963 print_lines=81
diff_shape=5968a5969,6049 added=81 removed=0 changed=0
name_order_diff=empty
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
pushed_head=<main fills>  pushed_scratch_sha256=<must equal predicted>
run_id=<after dispatch>  slot_log_banked=<path, after run>
```

## STOP invariants (summary — any one blocks dispatch)

1. Body or harness sha ≠ pin above (regenerated/edited source:
   re-derive the whole sheet, do not reuse predicted scratch sha).
2. Scratch pre-exists with sha ≠ `badac5ae…`, or construction
   appends to anything but a fresh copy of the pinned body.
3. Scratch sha/lines/bytes ≠ predicted, print count ≠ 81.
4. Diff shows any removed/changed body line, or additions other
   than the 81 print lines at EOF.
5. Name-order diff non-empty (typo, omission, duplicate, reorder).
6. Pushed-head blob sha ≠ predicted (working-tree-only scratch,
   wrong ref, or stale head — GHA would elaborate other bytes).
7. Cap not explicitly confirmed by main, or dispatch target/ref
   differs from template (option B: plain-body slot first, this
   checklist then gates the second slot unchanged).
8. Any urge to hand-fix a red result in the scratch: acceptance
   failures (`sorryAx`, `Lean.ofReduceBool`, other axiom, count/
   name mismatch, missing EXIT:0/head/target in slot.log) return
   the body to the generator per harness spec; predicted profile
   63 none / 18 `[propext]`, deviations named, subset
   {propext, Classical.choice, Quot.sound} governs.

RESULT swarm112_scratch_prep body_sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e harness_sha256=c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86 scratch_predicted_sha256=badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a scratch_lines=6049 scratch_bytes=1161963 print_lines=81 name_order_match=1 scratch_created=0 dispatched=0 lean_run=0 gha_run=0 git_run=0 cas_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: harness recipe said "record this sha" for a scratch
  whose bytes are fully determined by two pinned inputs — recording
  whatever results cannot catch a blank-line/double-append slip,
  comparing against a precomputed pin can. Rule: whenever a
  scratch is a deterministic function of pinned files, the spec
  ships the predicted sha/size and construction STOPs on mismatch.
- Slowed by: print block existed only as prose to copy; extraction
  by anchored grep from the pinned harness is verbatim by
  construction and self-counting (81). Rule: generated check
  blocks in specs get a machine-extraction command, heredoc paste
  only as sha-checked fallback.
- Measure: main's construction either hits `badac5ae…` first try
  (checklist worked, one slot under option A) or STOPs pre-dispatch
  (checklist also worked — the failure it exists to catch); a
  dispatched slot on non-pinned bytes = rule failed.
