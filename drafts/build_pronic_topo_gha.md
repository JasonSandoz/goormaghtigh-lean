# Pronic topo build on GHA — exact dispatch card (swarm next 8/10)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run
by author. Sources: `drafts/pronic_hensel_exact.md` (patch/checklist
owner), `drafts/pronic_general_k_exact.md`, `.github/workflows/heavy-slot.yml`
(read at writing), import greps re-run at writing.

## 0. Verdict

**Not dispatchable as a single `kind=lean` slot, and not dispatchable
as 9 parallel slots.** Two independent blockers:

1. **Patch not applied.** At writing: no `hensel_split.lean`, no
   `h2_pronic_bridge.lean`, no `.h2build/` — rename (patch B),
   qadic import edits (B2–B4), and BHV `Q ≠ 0` (patch C) are all
   still unapplied per `pronic_hensel_exact.md` §1/§3/§4. Any GHA
   check of an importer today fails `unknown package hensel_split`
   deterministically; that failure proves nothing about the proofs.
2. **No dep-olean building in the workflow.** `heavy-slot.yml`
   `kind=lean` runs one `lean -j1 -s65536 <target>` with
   `LEAN_PATH=$GITHUB_WORKSPACE:mathlib…`. Local modules
   (`quad_ideal_bridge`, `hensel_split`, …) have no `.olean` in the
   checkout (only `h2_t20_t21_finite.olean`,
   `h2_t22_y4096_ext.olean` are committed), and each dispatch is a
   fresh runner — oleans built in one slot do not survive to the
   next. Parallel per-target dispatch (2026-12-21 concurrency change)
   therefore cannot build a topo chain: every importer slot would
   fail on missing dep oleans, in parallel, expensively.

Fix is one wrapper + one workflow kind, both main/Jason-push gated
(§3). Until then this card is prep, not a launch licence.

## 1. Topo order (import-grep verified at writing)

Leaves first; each step adds exactly one module over already-built
deps for clean failure attribution (same order as
`pronic_hensel_exact.md` §5, do not skip to `h2_trackB_closed`):

| # | Module | Local imports (grep) | Note |
|---|---|---|---|
| 1 | `quad_ideal_bridge` | — | leaf; isolates pin issues |
| 2 | `hensel_split` (post-rename) | `quad_ideal_bridge` (B1 uncomment :12) | 2050 lines, expected long pole |
| 3 | `small_bases_3_4_7` | — | leaf |
| 4 | `qadic_aligned_jay` | small_bases, quad, hensel (:11-13) | skeleton `qadic_aligned` never built |
| 5 | `h2_free_kills` | — (grep: no local imports shown) | verify at apply time |
| 6 | `h2_trackB_engine` | quad, hensel, free_kills (:7-9) | |
| 7 | `h2_trackB_ruleB` | quad, hensel, qadic_aligned→jay (B4), free_kills, engine (:8-12) | first edited-qadic importer |
| 8 | `h2_trackB_helpers` | quad, hensel, free_kills, engine, ruleB (:9-13) | |
| 9 | `h2_trackB_closed` | quad, hensel, free_kills, engine, ruleB, helpers (:6-11) | assembly prerequisite milestone only |
| 10 | `composite_helpers` | small_bases, quad, hensel, qadic→jay (:5-8) | decide cost is the risk |
| 11 | `composite_certs` | quad, hensel, qadic→jay, composite_helpers (:3-6) | |
| 12 | `h2_pronic_bridge` | (from `drafts/pronic_general_k_bridge.lean.txt`, 555 lines) | only after 1–9 green |

`sorry` grep at writing: `hensel_split_full` 0, `quad_ideal_bridge` 0,
`h2_trackB_closed` 1 (string occurrence — main must confirm
comment vs tactic at apply time; a real `sorry` voids any
"solved/checked" quote for step 9 and must be named in the log fold).

## 2. Prerequisites before any dispatch (main, in order)

- [ ] Apply patch B + B2–B4 + text refs exactly as
      `pronic_hensel_exact.md` §3 (plain `mv`, no shim). Patch A
      (h2_check extension) is **not** needed for the GHA route —
      the wrapper in §3 replaces it; do not apply both and then
      attribute failures across two harnesses.
- [ ] Apply patch C (BHV `Q ≠ 0`, §4 there) in the same push or a
      named separate one; BHV check itself is a later slot, not
      part of this topo build.
- [ ] `cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean`
      only when step 12 is actually staffed; committing it earlier
      invites a doomed dispatch.
- [ ] Push to R1.H2 with Jason approval for that push (defaults-go
      is not push approval; workflow file also needs the H1
      default-branch copy updated if §3 changes it).

## 3. Wrapper spec (new files, main installs)

`drafts/build_pronic_topo.py` (python, stdlib only), run inside one
GHA job so oleans persist across steps:

- Refuses (rc 2, `REFUSE …`) if `hensel_split.lean` absent, if any
  of the 3 qadic importers still says `import qadic_aligned`, or if
  `lean --version` is not v4.34.1. Preflight prints sha256 of every
  module in §1 — pins ride the log, drift = stop, no silent rebuild
  of different bytes.
- For each module in §1 order (arg `--upto N`, default 9;
  `--include-composite` adds 10–11; `--include-bridge` adds 12):
  `timeout <cap> lean -j1 -s65536 -R . -o <module>.olean <module>.lean`
  with `LEAN_PATH=$GITHUB_WORKSPACE:mathlib…` inherited from the
  workflow step. Per-module caps frozen in the wrapper (suggest:
  hensel 1800, composite_certs 1800, others 900; caps are main's
  to set at install, never extended in-slot). Heartbeat line per
  module start/end with elapsed + peak RSS via `/usr/bin/time -v`.
- Stop on first failure; print `RESULT pronic_topo upto=<n> ok=<k>/<n> fail=<module|none>`
  as the last line, exit = failing module's rc (124 on inner
  timeout). Missing RESULT = failure even at EXIT:0 (GP lesson,
  applies to wrappers too).
- Copies its log + per-module tails into `slot-out/` (workflow
  already uploads `slot-out/` and `drafts/*.log`; oleans are
  evidence of nothing once the runner dies — do not upload them,
  the log's EXIT/elapsed/RSS/sha lines are the artefact).

Workflow change (same approved push, both branches): add
`kind=lean-python` — install Lean+Mathlib cache exactly as
`kind=lean`, then run `python3 -u <target> <args>` under the
existing inner-timeout/env plumbing. Do **not** overload
`kind=python` (apt GP only, no Lean) or `kind=lean` (single file).

## 4. Exact dispatch (only after §2+§3 land and are pushed)

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean-python -f target=drafts/build_pronic_topo.py \
  -f args="--upto 9" -f timeout_minutes=120
```

One dispatch, watched to completion, artifact downloaded before any
follow-up (`--include-composite`, then `--include-bridge` as
separate slots so a composite decide blowup cannot mask a green
1–9). Concurrency group is per kind+target, so this serializes
against itself only; do not dispatch other Lean slots that import
these modules until the topo log is folded — they would fail on
missing oleans and pollute the record.

## 5. Acceptance / what PASS does not finish

PASS bundle, all same slot: workflow EXIT:0 + `RESULT pronic_topo
upto=9 ok=9/9 fail=none` in `slot.log` + per-module sha256/elapsed/
peak-RSS lines + head sha = pushed head. Then main folds log into
STATUS/plan/OBLIGATIONS same turn, quoting labels whole.

PASS proves: the 9 modules elaborate at Lean v4.34.1/Mathlib
d13f23b7 with local deps built in topo order. It does **not**
discharge `pronic_large_t`, close any curve, prove orientation
dispatch, or move H2 % by itself — it is the assembly prerequisite
that makes general-k bridge + Track B checks possible. Axioms
scratch check is a separate later slot; never add `#print axioms`
to submission-shaped files.

Failure routing: step 1 fail = pin/toolchain; step 2
`QuadElt`/`IdealCert` unknown = B1 missed; step 7 open-namespace
fail = B2–B4 missed; proof-internal failure = concatenation-era
drift — log first error verbatim in STATUS, do not patch proofs
inside the build slot. EXIT:124 = cap expiry, recorded as expiry,
no in-slot cap extension; reprice is a Jason/main decision.

## Friction footer

- Friction: topo chains were queued as if parallel per-target GHA
  dispatch generalises to dependent modules; it does not — fresh
  runners share no oleans, so dependency order must live inside one
  job. Rule: any multi-module Lean build brief must name where dep
  oleans are built and where they persist, or it is returned
  unstaffed.
- Friction: patch-not-applied state (rename/qadic/BHV) keeps being
  rediscovered per sheet. Rule: build/dispatch cards open with a
  dated artefact-existence check (`ls` + import grep) before any
  dispatch command; next pronic artefact must be the applied patch
  push or the topo log, not another design sheet.
- Friction: two harnesses (h2_check extension vs GHA wrapper) for
  one build invites attribution confusion. Rule: one build, one
  harness, named in the card; the other is explicitly not applied.
