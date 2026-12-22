# swarm116 — draft agents.md rules (territory grep, banked, queue stamp, zero-import citations)

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA by author.** Paste-ready rule text for main to
adopt (or prune) at integration, per the self-improving loop
(observe → log → smallest rule → apply → measure). Each rule names
trigger, required action, evidence, and measure. H2 OPEN; closes=0.

Sources: `drafts/swarm116_territory_grep_rule.md`,
`drafts/swarm116_c19_live_queue.md` + `swarm116_c19_queue_recheck.md`,
`drafts/swarm116_theory_b1c1_logs.md`,
`drafts/swarm116_zero_import_grep.md`,
`drafts/swarm116_nat_le_or_lt_adjudicate.md`,
`drafts/swarm116_rcases_fix_spec.md`,
`drafts/swarm116_dispatch_queue.md` / `swarm116_queue_preconditions.md`,
`drafts/swarm116_apply_order_risks.md`. Existing agents.md anchors:
discharged-kill grep (Brief checklist, ~l.448), Heavy-slot rule,
Minimal imports rule. These drafts extend, not duplicate, those.

---

## Rule 1 — Territory grep (producer cells)

**Proposed insertion:** Brief checklist, immediately after the
discharged-kill grep paragraph; cross-reference from Heavy-slot rule.

> **Territory grep (swarm116).** Before any producer cell, half,
> subcell, or "deferred" remainder is queued or dispatched, grep its
> normalized territory key
> `(slice/curve, shape, deg, weight, coeff-profile, piece, count)`
> across **all** of `drafts/` — explicitly including `drafts/*.py`
> docstrings/headers, not only `*.md` notes (also `*.log/*.txt/
> *.json/*.gp`). Key on territory, never on crack/swarm label: same
> territory under another crack number is the same territory; same
> `(deg,w)` under another profile/piece is different territory.
> List spelling variants before searching (e.g. `(16,6)`/`deg16`/
> `m=16`; `w6`/`weight 6`; `|3|`/`abs3`; `c0_pos`/`c0>0`/
> `executed_half=pos`; exact count with and without commas — counts
> are the fastest cross-label join key), then run a second
> RESULT-anchored pass (`RESULT|Result 20|EXIT:|tested=|hits=|
> raising`) and read every candidate hit in context. Only an
> appended banked `Result <date> (EXIT:0, …)` block with concrete
> `tested=/hits=/raising=` banks territory; a pre-registered plan/
> RESULT template in the same docstring does not. Also grep the
> complement piece and the whole cell: a sibling run's
> `deferred_half=*` field is generic script wording, never evidence
> of liveness. Classify each piece **dead** (banked RESULT, exact
> key, `tested=` = piece count — do not queue; cite file:line +
> tested/hits/EXIT), **live** (planning/deferral mentions only, no
> banked RESULT for the exact piece, complement does not cover it),
> or **unquotable** (execution evidence without banked RESULT/EXIT
> on disk — recover/land the RESULT first; neither dead nor safely
> live). Piece counts must sum to the whole-cell count; a mismatch
> means wrong key/profile/drift — stop, do not quote either way.
> Measure: zero already-dead or unquotable pieces dispatched as live
> lanes; any duplicate lane is logged with the missed file:line,
> not absorbed as "replication" unless replication was authorised
> and named before launch.

Evidence: `swarm116_c19_live_queue.md` ranked crack47 `(16,6)`
`|3|` c0>0 (63,903,840) and crack49 `(16,7)` `|2|` c0>0
(40,680,640) live after itself correcting three stale ledger
entries; both banked RESULTs sat in `drafts/crack47.py` /
`drafts/crack49.py` docstrings, invisible to a `*.md`-only grep
(territory rule §5). Dispatching either re-tests dead territory
for zero new coverage. Ceilings unchanged: C19 span 5/6,
delta_paid=0, closes=0, GRH=1.

## Rule 2 — "Banked" definition (one word, three states — disambiguate)

**Proposed insertion:** Heavy-slot rule (log banking) with a
one-line pointer from Brief checklist; state ladder also used by
fold/status sheets.

> **Banked means on disk, named by kind (swarm116).** "Banked" is
> overloaded; every use must say which kind, and none is quotable
> beyond its kind:
> (a) **Log-banked** (GHA/Lean/CAS slot): the verbatim `slot.log`
> (plus `oai.log` where applicable) exists in-tree as
> `drafts/banked_*<run_id>*.log` (or the named
> `drafts/banked_<target>/slot.log`), with RESULT (where the kind
> emits one) + `EXIT:` grepped from that file and size/sha256
> recorded. Verify by grepping the filename, not the prose. A
> sha-pinned transcription in a note is **run-unbanked**: quotable
> only as "<target> EXIT:<n> at <head>, run <id>, banking owed",
> the transcribing sheet carries "banking owed" in its headline
> verdict line, and the next fold either banks the log or re-lists
> it as owed — it never ages into assumed-banked. Failures bank
> too (an EXIT:1 log is evidence; keep it beside any later EXIT:0).
> (b) **Territory-banked** (producer search): a banked RESULT for
> the exact territory key per Rule 1, wherever it lives (`.py`
> docstring, `.md` note, log), counts reconciled. Header claims
> ("executed", "deferred", prior-run prose) without that RESULT
> are **unquotable**, not banked and not live.
> (c) **Not banked by association:** a banked log for one target/
> piece/shard banks nothing else — not the sibling half, not the
> fused file for the interface file (or vice versa), not shards
> 1..31 for shard0, not 1/12 of a split as the split. Quote
> partial banking as n/N with the denominator.
> Status/fold sheets quote state from a ledger using the ladder
> `specced / applied / committed-unrun / run-unbanked / banked`
> (per target, with run id + head + sha where run), never from
> memory of dispatch counts. Measure: every "banked" claim in the
> next fold resolves to a filename + RESULT/EXIT grep in one step;
> zero run-unbanked items quoted without "banking owed".

Evidence: B1/C1 slot.logs were sha-pinned in
`drafts/swarm94_b1c1_bank.md` (~09:46 PST) explicitly for banking;
~6h and ~20 swarms later neither log is in-tree, swarm116
re-derived "no banked log found" from scratch, and a later sheet
already read the transcription as "Banked:"
(`swarm116_theory_b1c1_logs.md` friction). B1 is EXIT:0
run-unbanked (run 50854335906), C1 EXIT:1 run-unbanked
(run 50854345325) — opposite verdicts, same banking debt, both
invisible to prose grep. Territory side: crack97 cell7 "looked
executed" from a script header with no banked RESULT
(`swarm116_crack97_coverage.md`); t14 producers 32/32 log-banked
while the verifier remained owed — producer banking must not read
as verifier banking (`swarm116_bddf_t14_prep.md`,
`swarm116_dispatch_queue.md` Q4).

## Rule 3 — Queue stamp (checked-against, expires at launch)

**Proposed insertion:** Brief checklist, with Rule 1 (same
paragraph block); applies to producer queues and dispatch queues.

> **Queue stamp (swarm116).** Every queue note carries a header
> stamp and every ranked item a one-line stamp; a queue without
> stamps is stale on its face. Header:
> `checked_against=drafts/** (*.py docstrings/headers + *.md +
> *.log + *.txt + *.json + *.gp)`, `as_of=<full timestamp with
> timezone>` (never a bare date — parallel lanes land within
> minutes), `grep_key=…`, `dispatcher_must_regrep_at_launch=1`,
> `stamp_expires=launch|next_swarm|newer_drafts_hit`. Per item:
> `rank=N key="…" verdict=dead|live|unquotable
> grep_hits=<file:line,…|none> banked="tested=… hits=… EXIT:0 …"|none
> checked_as_of=… regrep_at_launch=1`. `grep_hits=none` and
> `banked=none` must be explicit — a blank field is
> indistinguishable from "not checked"; `verdict=live` requires
> `banked=none` **and** a recorded complement-piece check. A
> queue-writing-time check is not a launch-time check: the
> dispatcher re-runs the Rule 1 grep for the item's key at launch
> and updates `checked_as_of`; if the re-grep finds a banked
> RESULT, the lane does not launch, the rank is struck in place
> with the citation, and the slot goes to the next stamped-live
> item. For dispatch queues the stamp additionally pins, per item:
> exactly one target per layer (retired/subsumed targets listed as
> do-not-dispatch, not omitted), dispatch-set size where a sheet
> headline understates it (e.g. phi = 12, quoted n/12), ONE cap
> per target (precedents labelled as precedents), and per-file
> working-tree sha vs HEAD sha vs tracked state for target +
> imports/inputs — "committed/pushed" generically is not a stamp,
> and local tracking-ref evidence is labelled "local evidence"
> until main re-verifies remote head + `gh run list` dedupe
> (same kind+target) in the dispatch turn. When a lane lands, its
> RESULT goes into the script header/docstring or a named note
> before the swarm closes and any now-stale "deferred" wording is
> struck in the same fold, so the next grep cannot invert which
> piece remains. Measure: every ranked item in the next queue
> carries a stamp; every dispatch records its launch-time re-grep;
> zero dispatches whose slot.log head lacks the queued target sha.

Evidence: crack47/crack49 above (queue correct at writing would
still have needed launch re-grep; the live queue was already
stale on arrival). Dispatch side: six swarm116 sheets each carried
a dispatch-ready command, two targeting the same enlarged layer
(77 vs 81) and phi reading as 1 dispatch where evidence says 12;
caps for the same slot differed across sheets (600 vs 1800)
(`swarm116_dispatch_queue.md` friction). Q1–Q4 split 2-ready/
2-not under a generic "committed/pushed" claim, and Q4's patched
file existed at the right sha only in the working tree — dispatch
at HEAD would silently run unpatched code
(`swarm116_queue_preconditions.md` friction).

## Rule 4 — Zero-import citations (three provenances, cited per name)

**Proposed insertion:** Minimal imports rule, as a new bullet
block; cross-reference from Brief checklist for check-prep sheets.

> **Zero-import claims are three claims (swarm116).** A file with
> 0 `import` lines is not one property. Any sheet calling a queued
> file zero-import / Prelude-clean / dispatchable-as-is must grep
> and report all three, or state each grep-clean:
> (i) **tactic provenance** — Mathlib-only tactics (`rcases
> rintro obtain norm_num norm_cast push_cast ring_nf field_simp
> linarith nlinarith positivity aesop fin_cases interval_cases
> linear_combination …`) vs core tactics;
> (ii) **instance/notation supply** — `≤`/`<`/`*`/`-`/`+`,
> numerals, `ℕ`/`ℤ` and similar constructs that need
> `LE`/`OfNat`/`HSub`-class instances a bare Prelude may not
> supply;
> (iii) **lemma/name provenance** — every dotted/capitalised name
> claimed core.
> Namespace is not provenance (Mathlib/Batteries also declare into
> `Nat`): every name quoted as "core" carries a **core file:line
> citation from the pinned toolchain sources** (e.g.
> `Init/Prelude.lean:2004`), or is flagged unverified; a fix spec
> verifies **every** name in its replacement the same way, tactic
> and lemmas, and states which branch owns any equality/boundary
> case a swapped-argument core lemma forces. Greps are
> comment/string-stripped and every quoted hit hand-checked with a
> line number in code, not comment (naive grep false-positives on
> `group` the variable, `ring` the prose word, `+` in
> `decide +kernel`). Fixing only the tactic does not make a file
> Prelude-clean if (ii) or (iii) still bites; the sheet names
> which class each hit is and the chosen remedy per class
> (minimal specific import — never wholesale — vs Prelude-discipline
> rewrite). When two sheets assert opposite provenance for the
> same name, the later sheet cross-references and adjudicates
> in place; neither is dispatchable until reconciled. Measure:
> prep sheet carries the three lists (or explicit grep-clean per
> class) and one core citation per name claimed core; zero
> zero-import dispatches failing on a name/construct the sheet
> called clean.

Evidence: `drafts/ColemanTrueAnnihilator.lean` (0 imports) has
`rcases` at :313 **and** non-core `Nat.le_or_lt` on the same line,
plus `3 ≤ t`-style instance risk at :63 that may fail before
:313 — the zero-import grep classified `Nat.*` as core by shape
and was wrong on exactly the name a follow-up fix was about to
retain (`swarm116_zero_import_grep.md` §1,
`swarm116_nat_le_or_lt_adjudicate.md`: no `Nat.le_or_lt` in
v4.34.1 core `src/`; core dichotomy is `Nat.lt_or_ge`,
`Init/Prelude.lean:2004`; the other two names cite cleanly,
`Init/Data/Nat/Basic.lean:751,215`). `theory_c1_coleman.lean` is
tactic-clean yet EXIT:1 on instance synthesis alone. The enlarged
bridge (`decide +kernel` ×81, constructor patterns, no numeral
patterns) is the Prelude-discipline exemplar. Two swarm116 sheets
asserted opposite facts about `Nat.le_or_lt` with no
cross-reference; dispatching from the wrong sheet buys an EXIT:1.

---

## Adoption notes for main

- Rules 1+3 are one mechanism (grep + stamp); adopt together or
  the stamp has nothing to stamp. Rule 2's ladder is the
  vocabulary Rules 1/3 stamps quote (`banked=` field, verdicts).
  Rule 4 is independent (Minimal imports).
- Until adopted, queue/check-prep briefs should paste the Rule 3
  stamp format and Rule 4 three-list requirement verbatim.
- Prune/merge check at adoption: discharged-kill grep (existing)
  covers route/literature kills; Rule 1 covers producer territory
  — keep both, cross-referenced, do not merge into one vague grep.
- First-use measure (next swarm): stamped queue + launch re-greps
  recorded; fold quotes banked state from ledger with filenames;
  zero-import prep sheets carry per-name core citations. Report
  outcome next to each rule per self-improving loop step 5.

RESULT swarm116_agents_rule_drafts audit_only=1 executed=0 rules_drafted=4 territory_grep=key_(slice,shape,deg,w,profile,piece,count)_all_drafts_incl_py_docstrings banked_def=log_banked_vs_territory_banked_vs_not_by_association_ladder_specced_applied_committed-unrun_run-unbanked_banked queue_stamp=checked_against+as_of_tz+per_item_verdict_hits_banked+regrep_at_launch+per_file_wt_vs_HEAD_sha zero_import_citations=three_classes_tactic_instance_lemma_per_name_core_file_line agents_md_edited=0 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: "banked" had no single definition to cite — the same
  word covered verbatim slot.logs, docstring RESULTs, sha-pinned
  transcriptions, and producer territory, so Rule 2 had to split
  kinds before Rules 1/3 could quote it unambiguously. Territory
  and queue-stamp evidence overlapped heavily (one mechanism, two
  brief items); kept as separate rules only because dispatch
  queues need the stamp even where no territory is involved.
- Guessed: insertion points (line anchors from current agents.md
  headings/discharged-kill paragraph) and stamp/ladder field names
  are proposals, not yet observed in a live queue/fold — first use
  should confirm they survive contact with a real dispatch and be
  pruned if they cost more than the duplicate lanes they prevent.
  No verdicts guessed: crack47/crack49, B1/C1, Q1–Q4, and
  `Nat.le_or_lt` facts are taken from the cited swarm116 sheets
  with counts/citations reconciled there.
- Rule that would help: these four, adopted by integration (author
  had no agents.md edit scope) so briefs cite them by name.
  Measure: next swarm — zero duplicate/dead lanes, every queue
  item stamped + launch re-grep recorded, every "banked" claim
  resolving to a filename, zero-import sheets citing core
  file:line per name.
