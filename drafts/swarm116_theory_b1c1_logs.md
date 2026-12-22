# swarm116 — theory B1/C1 banked Lean log audit

Light read-only audit 2026-12-21 ~15:30 PST. No dispatch/git/Lean/GHA
run here; this file is the only write. H2 OPEN; both targets are
statement-only, zero instances, discharge nothing either way.

## Verdict

- **No banked Lean log for B1 or C1 exists in the tree.** The only
  banked theory logs present are B2/C2 (below). So under the strict
  in-tree banked-log criterion (swarm116 LTS prep), **both B1 and C1
  are UNCHECKED-in-tree** — but their run outcomes are not unknown:
  `drafts/swarm94_b1c1_bank.md` transcribed both `slot.log`s with
  size+sha256 pins. Banking the verbatim logs is still owed; that
  transcription is the only evidence in-tree.
- **B1 `drafts/theory_b1_selmer.lean`: EXIT:0 recorded, log unbanked.**
  Run 50854335906, head `a8ca9815e1e880e978f1048ab76d58306eabb54f`,
  `timeout 900 lean -j1 -s65536 drafts/theory_b1_selmer.lean`,
  wall 0:01.40, max RSS 2278392 kB, no RESULT line (lean kind; EXIT
  is the acceptance line), slot.log 1760 B, sha256
  `c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a`
  (swarm94 §B1). Quotable as "B1 statement EXIT:0 at a8ca981, run
  50854335906, banking owed" — not as banked, and discharge
  (delta_class/B2a-rows) still owed everywhere.
- **C1 `drafts/theory_c1_coleman.lean`: EXIT:1 FAILED, UNCHECKED,
  log unbanked, fix still unapplied.** Run 50854345325, same head
  a8ca981, wall 0:00.24, max RSS 492268 kB, slot.log 8474 B, sha256
  `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`
  (swarm94 §C1). Root cause re-verified this audit: the file still
  has **0 `import` lines** (153 lines, 7103 B, sha256
  `fbc9321aca32f44d22d36254b5810ca377eb6c4f41df4a0b845bf43811ccb5b4`),
  so the swarm95 one-line fix (`import Mathlib.Tactic.Ring`, sibling
  C2-proven) has not landed and no redispatch is recorded. Never
  quote C1 as checked.
- B1 current file: 93 lines, 3916 B, sha256
  `6b80393e70764ddb2741d2022c1c555d4e887117b68665172067459c5a7745a9`,
  3 imports (lines 1–3). No sorry/admit/axiom text in B1 or C1
  (grep this audit). Whether current B1 bytes equal a8ca981 bytes
  was not verified here (no git in scope) — main confirms at banking.

## Exhaustive search (method + counts)

Searched the whole repo tree excluding `.git/`:

- Filenames `*theory_b1*` / `*theory_c1*`: only the two `.lean`
  sources themselves. No `banked_*theory_b1*`, no
  `banked_*theory_c1*`, no `*50854335906*`, no `*50854345325*` file.
- All 556 `*.log` files (incl. 70 `drafts/banked_20261221_*.log`
  and 32 `drafts/banked_t14_shard*/slot.log`): content grep for
  `theory_b1_selmer|theory_c1_coleman` = **0 hits** (also 0 in
  `*.txt`). No log in-tree has either target.
- Run ids `50854335906|50854345325` repo-wide: hits only in `.md`
  notes (`swarm93_assembly_lts.md`, `swarm94_b1c1_bank.md`,
  `swarm95_*`, `STATUS.md:150` still listing both as
  dispatched/in-flight at its fold) and `drafts/status_0911_fold.py`.
  No later B1/C1 run id is recorded anywhere in-tree.
- Contrast, banked and present: B2
  `drafts/banked_20261221_theory_b2_50855103096.log` EXIT:0 and C2
  `drafts/banked_20261221_theory_c2_50855108386.log` EXIT:0, both
  head b78f8eeb, `timeout 900 lean -j1 -s65536 <target>`, no RESULT
  line — the exact shape B1/C1 banking must match.

## Exact commands for main (not run here)

Cheapest first: bank the existing artefacts verbatim (serially,
never parallel `gh run download`), verify against swarm94 pins,
then fold. Only if an artefact is expired/unrecoverable, or the
file bytes have drifted from a8ca981, redispatch.

```sh
# 1. Bank B1 EXIT:0 + C1 EXIT:1 logs verbatim (failure evidence kept)
gh run download 50854335906 --repo JasonSandoz/goormaghtigh-lean -n heavy-slot-log -D /tmp/theory_b1_50854335906
gh run download 50854345325 --repo JasonSandoz/goormaghtigh-lean -n heavy-slot-log -D /tmp/theory_c1_50854345325
# expect slot.log 1760 B sha256 c5187f38…dac0a EXIT:0 (B1)
# expect slot.log 8474 B sha256 e7dda817…de3b8 EXIT:1 (C1)
cp /tmp/theory_b1_50854335906/slot.log drafts/banked_20261221_theory_b1_50854335906.log
cp /tmp/theory_c1_50854345325/slot.log drafts/banked_20261221_theory_c1_50854345325.log
grep -h '^EXIT:' drafts/banked_20261221_theory_b1_50854335906.log drafts/banked_20261221_theory_c1_50854345325.log
# expect EXIT:0 then EXIT:1; no RESULT line is normal for lean kind
```

C1 fix + redispatch (only after the one-line import lands and is
pushed on the R1.H2 branch; preflight
`grep -c '^import' drafts/theory_c1_coleman.lean` = 1, exactly
`import Mathlib.Tactic.Ring`, per `drafts/swarm95_c1_fix_spec.md`):

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/theory_c1_coleman.lean -f inner_timeout_seconds=900 -f timeout_minutes=60
# acceptance: slot.log EXIT:0 (no RESULT required), wall ~1s,
# max RSS ~1.7GB (C2-like; 0.24s/492MB = import not loaded, reject);
# bank verbatim as drafts/banked_20261221_theory_c1_<new_run_id>.log
# with size+sha256; keep the EXIT:1 log banked alongside.
```

B1 fallback redispatch (only if artefact banking fails or B1 bytes
drifted from a8ca981; otherwise redundant — B1 already EXIT:0):

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/theory_b1_selmer.lean -f inner_timeout_seconds=900 -f timeout_minutes=60
# acceptance: slot.log EXIT:0, bank as
# drafts/banked_20261221_theory_b1_<new_run_id>.log with size+sha256.
```

Either way, statement-checked pays zero math debt: B1 discharge
(delta_class/B2a-rows) and all C1 sub-debts remain owed; STATUS.md
fold must replace "dispatched/in flight" for both run ids with the
EXIT outcomes above.

Friction footer: swarm94 pinned both slot.logs by sha256 in
2026-12-21 ~09:46 PST explicitly so main could bank them, yet six
hours and ~20 swarms later neither log is in-tree and swarm116 had
to re-derive "no banked log found" from scratch — a sha-pinned
transcription silently reads as banked in later summaries
(swarm95_b1_discharge_spec even says "Banked:"). Smallest rule:
a run is "banked" only when `drafts/banked_*<run_id>*.log` exists
in-tree (grep the filename, not the prose); any sheet transcribing
an unbanked slot.log must carry "banking owed" in its headline
verdict line, and the next fold either banks it or re-lists it as
owed — never lets it age into assumed-banked.
