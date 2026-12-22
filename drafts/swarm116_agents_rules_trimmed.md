# swarm116 — trimmed paste-ready agents.md rules (4 rules, Rule 3 split)

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA by author.** Implements
`drafts/swarm116_agents_rules_review.md` trims on
`drafts/swarm116_agents_rule_drafts.md` (~25–30% cut by
cross-referencing discharged-kill :448–467, Heavy Acceptance
:608–613 / caps+dispatch :605–626, swarm8 :1075–1087 instead of
restating them). Anchors verified against current `agents.md`
(4,487 lines; `banked|territory|zero-import|queue stamp|
checked_against` grep 0). H2 OPEN; closes=0; moves no ceiling.

## Bottom-up apply order (pre-insertion line numbers)

Apply in this order so earlier anchors stay valid; re-grep anchor
text between hunks regardless (parallel lanes may have moved it):

1. **Hunk 3 — Rule 4:** Minimal imports, after audit bullet
   (:732–736), before LTS bullet (:737).
2. **Hunk 2 — Rules 1 + 3a:** Brief item 7, after discharged-kill
   paragraph ends (:467), before Supersession (:468). Paste both
   blocks contiguously, 3-space indent, Rule 1 first.
3. **Hunk 1 — Rule 2 + 3b:** Heavy-slot, Rule 2 as new bullet
   after Acceptance (:608–613), before Provenance (:614); then
   3b appended to Dispatch bullet (:622–626), incl. Rule 1
   cross-ref clause.
4. **Pointers (one line each, no copies):** Documentation rule
   (after :664, before :666 heading) → Rule 2 ladder; Brief
   item 7 check-prep mention → Rule 4. Ladder's single home is
   Rule 2; verdict definitions' single home is Rule 1.

Never 3 alone (stamp with nothing to stamp); never 2(b) without
Rule 1. Partial order if staged: 1+3a, then 2, then 4.
Estimated net: ~90–110 lines. If smaller is required, cut Rule 3a
header to `checked_against/as_of/grep_key` before cutting any
verdict definition.

---

## Hunk 2a — Rule 1, Territory grep (paste after :467, 3-space indent)

   Territory grep (swarm116): before any producer cell, half,
   subcell, or "deferred" remainder is queued/dispatched, grep
   its normalized territory key `(slice/curve, shape, deg,
   weight, coeff-profile, piece, count)` across all of
   `drafts/` — explicitly `*.py` docstrings/headers, not only
   `*.md` (also `*.log/*.txt/*.json/*.gp`). Same cite/re-grep
   discipline as discharged-kill grep above; this adds the key
   and surfaces — do not merge the two greps (route kills vs
   producer territory are different keys/verdicts). Key on
   territory, never crack/swarm label. List spelling variants
   first (e.g. `(16,6)`/`deg16`/`m=16`; `w6`/`weight 6`;
   `|3|`/`abs3`; `c0_pos`/`c0>0`; exact count ±commas — counts
   are the fastest cross-label join key), then a second
   RESULT-anchored pass (`RESULT|Result 20|EXIT:|tested=|hits=|
   raising`), reading every hit in context. Only an appended
   banked `Result <date> (EXIT:0, …)` with concrete
   `tested=/hits=/raising=` banks territory; a pre-registered
   plan/RESULT template does not. Grep complement piece and
   whole cell too: a sibling's `deferred_half=*` is generic
   script wording, never liveness. Classify **dead** (banked
   RESULT, exact key, `tested=` = piece count — do not queue),
   **live** (planning/deferral only, no banked RESULT for the
   exact piece, complement does not cover it), or
   **unquotable** (execution evidence, no banked RESULT/EXIT on
   disk — recover/land it first; neither dead nor safely live).
   Piece counts must sum to whole-cell count; mismatch = wrong
   key/profile/drift — stop, quote neither way. Measure: zero
   dead/unquotable pieces dispatched as live; a duplicate lane
   is logged with the missed file:line, not absorbed as
   "replication" unless authorised+named pre-launch.

## Hunk 2b — Rule 3a, Queue stamp (immediately after Rule 1)

   Queue stamp (swarm116): every queue note carries a header
   stamp, every ranked item a one-line stamp; unstamped =
   stale on its face. Header: `checked_against=drafts/**
   (*.py docstrings + *.md + *.log + *.txt + *.json + *.gp)`,
   `as_of=<full timestamp with timezone>` (never bare date),
   `grep_key=…`, `dispatcher_must_regrep_at_launch=1`,
   `stamp_expires=launch|next_swarm|newer_drafts_hit`. Per item
   only: `rank=N key="…" verdict=dead|live|unquotable
   grep_hits=<file:line,…|none> banked="tested=… hits=…
   EXIT:0 …"|none` (per-item `checked_as_of` only if checked
   at a different time than header). `grep_hits=none`/
   `banked=none` explicit — blank ≠ checked; `verdict=live`
   requires `banked=none` + recorded complement check.
   Writing-time ≠ launch-time: dispatcher re-runs Rule 1 grep
   at launch; a banked RESULT found there strikes the rank in
   place with citation, slot to next stamped-live item.
   Landed RESULT goes into script header/docstring or named
   note before swarm closes, stale "deferred" struck same fold
   (cf. stale-corrected-in-place / supersession). Measure:
   every ranked item stamped; every dispatch records launch
   re-grep.

## Hunk 1a — Rule 2, "Banked" (new bullet after :613)

- **Banked means on disk, named by kind (swarm116).** (Acceptance
  bullet above governs quoting RESULT/EXIT.) (a) **Log-banked:**
  verbatim `slot.log` (+`oai.log` where applicable) in-tree as
  `drafts/banked_*<run_id>*.log` (or named
  `drafts/banked_<target>/slot.log`), size/sha256 recorded;
  verify by grepping filename, not prose. Sha-pinned
  transcription = **run-unbanked**: quotable only as "<target>
  EXIT:<n> at <head>, run <id>, banking owed", "banking owed"
  in the sheet's headline verdict, next fold banks it or
  re-lists owed — never ages into assumed-banked. Failures
  bank too (EXIT:1 beside later EXIT:0). (b)
  **Territory-banked:** banked RESULT for exact territory key
  per Rule 1, wherever it lives, counts reconciled; header
  claims without it are unquotable (Rule 1), not banked/live.
  (c) **Not banked by association:** one target/piece/shard
  banks nothing else (not sibling half, fused↔interface,
  shards 1..31 for shard0, 1/12 as the split) — quote partial
  as n/N with denominator. Fold/status sheets quote per-target
  state from ledger ladder `specced / applied /
  committed-unrun / run-unbanked / banked` (run id+head+sha
  where run), never dispatch-count memory. Measure: every
  "banked" resolves to filename+grep in one step; zero
  run-unbanked quoted without "banking owed".

## Hunk 1b — Rule 3b, Dispatch pins (append to Dispatch bullet :622–626)

  Dispatch stamp deltas (swarm116; caps/committed-pushed/
  per-kind+target concurrency per bullets above): territory
  items carry Rule 1 verdict+stamp (Brief item 7); exactly one
  target per layer, retired/subsumed targets listed as
  do-not-dispatch not omitted; dispatch-set size quoted n/N
  where headline understates it (e.g. phi = 12, quote n/12,
  Rule 2(c)); per-file working-tree sha vs HEAD sha vs tracked
  state for target+imports/inputs — generic "committed/pushed"
  is not a stamp; local tracking-ref evidence labelled "local
  evidence" until main re-verifies remote head + `gh run list`
  dedupe (same kind+target) in dispatch turn. Measure: zero
  dispatches whose slot.log head lacks queued target sha.

## Hunk 3 — Rule 4, Zero-import citations (bullet after :736, before :737)

- **Zero-import claims are three claims (swarm116).** 0 `import`
  lines is not one property; any sheet calling a file
  zero-import/Prelude-clean/dispatchable-as-is greps+reports
  all three or states each grep-clean: (i) **tactic
  provenance** (Mathlib-only e.g. `rcases rintro obtain
  norm_num push_cast ring_nf linarith positivity aesop …` vs
  core — the grep, not this list, is the rule); (ii)
  **instance/notation supply** (`≤`/`<`/`*`/`-`/`+`, numerals,
  `ℕ`/`ℤ` needing `LE`/`OfNat`/`HSub` instances bare Prelude
  may not supply; cf. swarm8 trouble entry); (iii)
  **lemma/name provenance** (every dotted/capitalised name
  claimed core). Namespace ≠ provenance (Mathlib/Batteries
  declare into `Nat`): every "core" name carries core
  file:line from pinned toolchain (e.g.
  `Init/Prelude.lean:2004`) or is flagged unverified; a fix
  spec verifies every replacement name likewise and states
  which branch owns any equality/boundary case a
  swapped-argument core lemma forces. Greps comment/string-
  stripped, hits hand-checked in code not comment (naive grep
  false-positives on `group`/`ring`/`decide +kernel`).
  Fixing tactic alone ≠ Prelude-clean if (ii)/(iii) bite;
  name class+remedy per hit (minimal specific import, never
  wholesale, vs Prelude rewrite). Opposite provenance claims
  adjudicated in place per supersession; neither dispatchable
  until reconciled. Measure: three lists (or grep-clean per
  class) + one core citation per core-claimed name; zero
  zero-import dispatches failing on a name called clean.

## Pointers (Hunk 4, one line each)

- Documentation rule, after :664: `- Fold/status sheets quote
  banked state via Rule 2 ladder (Heavy-slot), not prose.`
- Brief item 7 check-prep: `Zero-import prep sheets: Rule 4
  three-list + per-name core citations (Minimal imports).`

## Prune trigger (append to Rule 2 bullet or adoption commit)

Review after 2 swarms (self-improving loop step 6): any
stamp/ladder field unused in both is deleted, not kept as
ceremony. Keep/revise/prune recorded next to each rule.

RESULT swarm116_agents_rules_trimmed audit_only=1 executed=0 rules=4 rule3_split=3a_brief7_3b_heavy_dispatch paste_ready=1 anchors=R4_after_l736 R1+3a_after_l467_before_l468 R2_after_l613 R3b_append_l622-626 pointers=documentation_after_l664_brief7_to_R4 apply_order_bottom_up=hunk3_hunk2_hunk1_pointers crossrefs=dischargedkill_l448-467_acceptance_l608-613_caps_dispatch_l605-626_swarm8_l1075-1087 prune_review_after_2_swarms=1 agents_md_edited=0 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: Brief item 7 has no sub-headings (~134 lines), so
  anchor check meant reading :448–467 whole; Documentation
  pointer anchor (:664) had to be located separately — review
  named the rule, not the line.
- Guessed: nothing factual; line estimates (~90–110 net) and
  trim % inherited from review, not a performed edit. Evidence
  (crack47/49, B1/C1, Q1–Q4, `Nat.le_or_lt`) taken from
  drafts/review, not re-derived.
- Rule that would help: these four adopted as above, plus
  "new Brief-item-7 sub-rule names insertion line + paragraph
  it cross-references" so drafts arrive pre-anchored. Measure:
  next swarm zero dead/unquotable lanes, every queue stamped
  + launch re-grep recorded, every "banked" → filename in one
  grep, zero-import sheets per-name core citations; prune
  review after 2 swarms.
