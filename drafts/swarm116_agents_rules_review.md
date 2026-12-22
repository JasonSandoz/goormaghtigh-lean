# swarm116 — review of 4 draft agents.md rules (overlap / prune / anchors)

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA by author.** Reviewed:
`drafts/swarm116_agents_rule_drafts.md` (Rules 1 territory grep,
2 banked, 3 queue stamp, 4 zero-import citations) against current
`agents.md` (4,487 lines). H2 OPEN; closes=0; this lane moves no
ceiling.

## Verdict in one line

Adopt all four in substance — none duplicates an existing rule
(`banked`, `territory`, `zero-import`, `Prelude`, `queue stamp`,
`checked_against` all grep 0 in agents.md) — but **do not paste
verbatim**: trim ~25–30% by cross-referencing the three existing
anchors below instead of restating them, and split Rule 3 across
two anchors. Partial adoption order if main must stage it:
1+3a together first, then 2, then 4 (independent); never 3 alone
(stamp with nothing to stamp), never 2(b) without 1 (it is defined
by reference to Rule 1).

## Existing anchors the drafts extend (verified line numbers)

- **Discharged-kill grep, agents.md:448–467** (Brief checklist
  item 7): grep `drafts/` + STATUS/plan/OBLIGATIONS before
  staffing, cite every hit file:line, queue item carries
  discharged-by grep (date + hit / explicit no-hit) on the same
  line, integration re-greps before next swarm.
- **Heavy-slot rule, agents.md:592–630**: Acceptance = artefact
  bundle, quote `slot.log` EXIT/RESULT/head sha (:608–613);
  caps travel, never extended in-slot (:605–607); dispatch
  requires target committed/pushed (:622–626); fold same turn
  (:627–630).
- **Minimal imports rule, agents.md:716–738**, plus trouble-log
  swarm8 entry :1075–1087 (finite-`decide` drafts name the import
  providing notation/numeral instances; `OfNat ℕ 0` not synthesised
  with no imports beyond Init).
- Also relevant: Brief item 6 (:138ff, exact log paths, missing
  RESULT = failure, verifier PASS with no saved log = unverified),
  Documentation rule STATUS `as-of:` header (:660–664),
  supersession banner (:468–489), self-improving loop
  keep/revise/prune (:702–706).

## Rule 1 — Territory grep: KEEP, trim generic grep boilerplate

- **Genuinely new:** normalized territory key
  `(slice, shape, deg, weight, profile, piece, count)`, keying on
  territory not crack label, `*.py` docstrings as first-class
  evidence (spot-checked: banked counts sit in `drafts/crack47.py`
  :50/:60 and `drafts/crack49.py` :39/:49, invisible to `*.md`-only
  grep — evidence claim holds), spelling-variant list, count as
  join key, RESULT-anchored second pass, complement/whole-cell
  grep, `deferred_half=*` is not liveness, dead/live/unquotable
  trichotomy, piece counts sum to whole cell.
- **Overlap to prune:** "cite file:line", "integration re-greps",
  "queue item carries grep result" restate discharged-kill
  :448–467. Replace with one cross-reference sentence ("same
  cite/re-grep discipline as discharged-kill grep above; this
  paragraph adds the territory key and surfaces"). Do **not**
  merge the two greps into one vague grep (draft's adoption note
  is right): route-name kills vs producer territory are different
  keys, different verdicts.
- **Anchor (exact):** Brief item 7, **after :467** (end of
  discharged-kill paragraph), **before :468** (Supersession).
  Draft says "~l.448" — that is the paragraph *start*; inserting
  there splits nothing but buries the order. Indent 3 spaces to
  match item-7 sub-paragraphs; drop the blockquote formatting.
  Cross-reference from Heavy-slot: one clause in the Dispatch
  bullet (:622), not a second copy.

## Rule 2 — Banked definition: KEEP, this is the vocabulary rule

- **Genuinely new:** the word itself is undefined in agents.md
  (grep `banked` = 0) yet load-bearing in every fold. New content:
  log-banked filename convention `drafts/banked_*<run_id>*.log`
  (already de facto practice — `drafts/banked_20261221_*.log`
  exist — rule codifies, not invents), run-unbanked quotable form
  + "banking owed" in headline verdict, failures bank too,
  not-banked-by-association / quote n/N, and the state ladder
  `specced / applied / committed-unrun / run-unbanked / banked`.
- **Overlap to prune:** (a)'s "quote RESULT + EXIT from the log"
  restates Heavy Acceptance :608–613 and Brief item 6; (b) restates
  Rule 1's dead/unquotable definitions. Compress (a) to filename +
  size/sha256 + run-unbanked discipline with "(Acceptance bullet
  above governs quoting)"; compress (b) to one sentence pointing
  at Rule 1. Keep (c) and the ladder whole — they are the rule.
- **Anchor (exact):** Heavy-slot, as a new bullet **after
  Acceptance (:608–613)**, before Provenance (:614). One-line
  pointers only from Brief item 7 (after Rules 1+3a) and
  Documentation rule (fold sheets quote ladder state) — do not
  copy the ladder into three places; it will drift. Ladder's
  single home is this bullet.

## Rule 3 — Queue stamp: KEEP but SPLIT 3a/3b, heaviest prune

- **Genuinely new:** stamp field format, explicit `grep_hits=none`
  / `banked=none` (blank ≠ checked), full timestamp with timezone
  (stronger than Documentation `as-of:` :660), launch-time re-grep
  with strike-in-place + slot to next stamped-live item, per-file
  working-tree sha vs HEAD sha vs tracked state.
- **Overlap to prune (most of the four):**
  - Queue-item-carries-grep + integration re-grep = discharged-kill
    :456–462. Cross-reference; keep only stamp format + launch
    expiry, which are new.
  - Dispatch pins (one target per layer, ONE cap, committed/pushed)
    restate Heavy :605–607 (caps) and :622–626 (committed/pushed,
    per kind+target concurrency :603–604). Keep only the deltas:
    retired targets listed as do-not-dispatch, dispatch-set size
    n/N (phi=12), per-file wt-vs-HEAD sha, "local evidence" label
    until remote re-verified.
  - Header `dispatcher_must_regrep_at_launch=1` +
    `stamp_expires=…` + per-item `regrep_at_launch=1` +
    per-item `checked_as_of` is the same fact 3–4 times. Keep
    header fields; per-item keep only
    `rank/key/verdict/grep_hits/banked`. Per-item
    `checked_as_of` only when an item was checked at a different
    time than the header.
  - Closing sentence (RESULT into script header, strike stale
    "deferred" same fold) overlaps Documentation stale-corrected-
    in-place (:643–644) + supersession :468–489: keep as one
    sentence, cross-referenced, because the *script-header* locus
    is new.
- **Anchors (exact, split):**
  - **3a queue stamp:** Brief item 7, immediately after Rule 1
    (i.e. still before :468 Supersession). Rules 1+3a are one
    mechanism and must read contiguously.
  - **3b dispatch pins:** Heavy-slot Dispatch bullet (:622–626),
    appended to that bullet — dispatcher reads Heavy-slot at
    dispatch time, not Brief item 7. Putting 3b in Brief item 7
    (draft's plan) both bloats item 7 (already :418–551, the
    longest checklist item) and hides it from its user.

## Rule 4 — Zero-import citations: KEEP, independent, light trim

- **Genuinely new:** three-class split (tactic / instance-notation
  / lemma provenance), namespace ≠ provenance, per-name core
  file:line citation from pinned toolchain, comment/string-stripped
  greps with hand-checked hits, boundary-branch ownership when a
  swapped-argument core lemma replaces a Mathlib one. No existing
  rule covers zero-import/Prelude claims (grep = 0).
- **Overlap to prune:** class (ii) partially restates swarm8
  trouble entry :1075–1087 (name the import providing
  notation/numeral instances) — cross-reference it as the
  precedent instead of re-deriving; tactic list can shrink to
  ~8 examples + "etc." (list maintenance is a drift risk; the
  grep, not the list, is the rule). Final adjudication clause
  (two sheets, opposite provenance) restates supersession
  :468–489 — one cross-referencing sentence.
- **Anchor (exact):** Minimal imports, new bullet **after the
  audit bullet (:732–736)**, before the LTS bullet (:737) — or
  equivalently appended after :738; former reads better (audit →
  zero-import audit → LTS). One-line pointer from Brief item 7
  for check-prep sheets, per draft.

## Cross-rule overlap (internal)

- Rule 1 dead/live/unquotable = Rule 2(b) = Rule 3 `verdict=`
  field: define once (Rule 1), reference twice. Draft currently
  defines ~1.5 times.
- Rule 2(c) n/N = Rule 3 dispatch-set n/N: same discipline,
  two loci; keep both mentions, one definition (Rule 2c).
- All four measures are concrete and checkable next swarm
  (zero dead lanes dispatched; every "banked" resolves to a
  filename; every queue item stamped + launch re-grep recorded;
  zero-import sheets cite core file:line per name) — satisfies
  self-improving loop step 3/5 (:691–701). Add explicit prune
  trigger per step 6 (:702–704): review after 2 swarms; any
  stamp/ladder field unused in both is deleted, not kept as
  ceremony. Draft's friction footer already flags this risk;
  make it a dated obligation in the inserted text.

## Insertion map for main (one edit, four hunks, apply in this order)

1. Heavy-slot after :613 — Rule 2 bullet (trimmed) + 3b appended
   to Dispatch bullet :622–626 + Rule 1 cross-ref clause there.
2. Brief item 7 after :467, before :468 — Rule 1 then Rule 3a,
   3-space indent, cross-refs to discharged-kill above and
   Rule 2 ladder.
3. Minimal imports after :736, before :737 — Rule 4 bullet
   (trimmed), cross-ref swarm8 :1075–1087.
4. One-line pointers: Documentation rule → Rule 2 ladder;
   Brief item 7 → Rule 4. No other copies.
Line numbers are pre-insertion; apply bottom-up (hunk 3, then 2,
then 1) or re-grep anchors between hunks. Estimated net addition
after trims: ~90–110 lines on 4,487 — acceptable only because
each rule replaces prose currently re-derived per swarm; if main
wants smaller, cut Rule 3 header to 3 fields
(`checked_against/as_of/grep_key`) before cutting any verdict
definition.

RESULT swarm116_agents_rules_review audit_only=1 executed=0 rules_reviewed=4 verdict=adopt_all_4_trimmed_split_rule3 overlap=none_duplicate_banked_territory_zeroimport_queue_stamp_grep0_in_agents anchors=R1+3a_brief7_after_l467_before_l468 R2_heavy_after_l613 R3b_heavy_dispatch_l622-626 R4_minimal_imports_after_l736_before_l737 prune=crossref_dischargedkill_l448-467_heavy_acceptance_l608-613_caps_dispatch_l605-626_swarm8_l1075-1087_dedupe_stamp_fields agents_md_edited=0 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: Brief item 7 is one ~134-line item (:418–551) with
  sub-rules as run-on paragraphs and no sub-headings, so anchor
  verification meant reading it whole; draft's "~l.448" anchor
  pointed at a paragraph start, not the insertion point (:468).
- Guessed: trim percentage (~25–30%) and net line estimate are
  judgement from overlap mapping, not a performed edit; evidence
  facts (crack47/49, B1/C1, Q1–Q4, `Nat.le_or_lt`) taken from the
  draft/cited sheets, spot-checked only for crack47/49 counts and
  `banked_*` filename practice. No verdicts guessed.
- Rule that would help: these four adopted with the split/trim
  above, plus a standing "new Brief-item-7 sub-rule names its
  insertion line and the existing paragraph it cross-references"
  convention, so the next rule draft arrives pre-anchored.
  Measure: next swarm — zero dead/unquotable lanes dispatched,
  every queue item stamped with launch re-grep recorded, every
  "banked" claim resolving to a filename in one grep, zero-import
  sheets carrying per-name core citations; prune review after
  2 swarms.
