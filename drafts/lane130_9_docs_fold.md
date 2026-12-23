# lane130-9 DOCS FOLD owed — exact patch text for coordinator

Verdict: H2 NOT solved/closed, closes=0. Headline judgement
unchanged ~86% unconditional / ~60% LTS-submittable; no evidence
in this lane moves it. Real progress to fold: `closed_small_assembly`
DISCHARGED (51200947078 EXIT:0) and BridgeInputs 6->5 applied
in tree. NOT yet quotable as checked fields=5: post-apply bridge
slot 51204205704 is in lane130-2 harvest, still PENDING at writing.
Moonshot265 is an UNVERIFIED claim pending lane130-1 — fold only
as claim, never as LIVE/result. Lane128 delta/arch slots EXIT:1
are real Lean errors, fixes owed (lane130-3), no blind redispatch.
delta_paid=t9 only, promotions=0.

Scope: owned file only `drafts/lane130_9_docs_fold.md`. Coordinator
folds; this lane did not edit STATUS/OBLIGATIONS/plan/README/
agents.md, no git/commit/push/local-Lean. Branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head `ba7e9c1` per brief.

## Evidence checked in-tree (not brief alone)

- STATUS.md:1-24 already has lane129 fold: 51197619657 EXIT:1 sole
  parse error (set_option in doc comment), proof elaborated axioms
  std 3/3 sorryAx=0; redispatch 51200947078 EXIT:0 axioms std 3/3
  sorryAx=0 @f497984; apply landed 6->5
  (hg/pronic_large_t/closed_small_t/curve_A/curve_B); post-apply
  bridge pending; 51194952623 zombie NO-VERDICT cancelled; lane128
  delta/arch/t14/fusion/pronic EXIT:1 (gamma :122 type mismatch,
  C13 :11 parse, arch :291 mu synth).
- `h2_spectral_bridge_full.lean:3107` BridgeInputs in tree: hg,
  pronic_large_t, closed_small_t, curve_A, curve_B (5; no
  closed_small_assembly field).
- `drafts/lane130_2_harvest.md`: bridge 51204205704 + lane129 slots
  51203996586/51204008962/51204019283/51204030200/51204041058/
  51204053167/51204065246 — PENDING skeleton, no verdicts yet.
- `drafts/lane129_moonshot265.md` CLAIM: Bruin-Stoll fake-Selmer,
  p=7 kills 32/32 C19 missing coset c5+c6=1, GRH=1, span 5/6->5/6,
  delta_paid=0, closes=0, EXIT:0 CAS. `drafts/lane130_1_moonshot265_verify.md`:
  PENDING skeleton, "do not announce LIVE/dead until recompute +
  mutations done", claim commit a43f3d4 untrusted.
- `drafts/lane130_3_delta_arch_fix.md`: IN PROGRESS; error sites
  gamma `drafts/lane128_5_delta.lean:122`, C13
  `drafts/lane128_3_delta.lean:11`, arch `drafts/lane128_7_arch.lean:291`.

## Coordinator decision gate (apply ONE variant)

Variant A (now, bridge harvest pending): use hunks below verbatim
("fields=5 in tree, post-apply bridge check pending").
Variant B (only if lane130-2 harvests 51204205704 RESULT+EXIT:0,
sorryAx=0, target=h2_spectral_bridge_full.lean, head pinned):
replace every "post-apply bridge slot/check pending before quoting
fields=5 as checked" with "post-apply bridge 51204205704 EXIT:0,
fields=5 checked-quotable" and headline `fields=5`. If EXIT:1/
zombie: keep Variant A + record error/NO-VERDICT, fields stay
unquotable-as-checked; do not revert the discharge of
closed_small_assembly (separate target, already EXIT:0).

## 1. STATUS.md — replace lines 1-3 headline, insert after line 24

Anchor: current L1-3 `**Lane129 fold ... fields=6, promotions=0.**`
Replace L1-3 with:

```md
**Lane129+130 fold 2026-12-22 (head `ba7e9c1`; supersedes
below where conflict). H2 OPEN, closes=0, judgement
~86%/~60% unchanged, delta_paid t9 only, fields=5 in tree
(post-apply bridge check pending, see below), promotions=0.**
```

Insert after current L24 (`blind redispatch. Poitou journal Jason decision owed.**`), before blank L25:

```md
**Lane130 addendum 2026-12-22: moonshot265 (Bruin-Stoll
fake-Selmer, p=7 allegedly kills 32/32 C19 missing coset
c5+c6=1, GRH=1, span 5/6) is an UNVERIFIED CLAIM pending
lane130-1 independent recompute+mutations -- do not quote
LIVE, no span/delta/cond2 row moves on it. Lane128
delta/arch/t14/fusion/pronic EXIT:1 errors stand (gamma
lane128_5:122 type mismatch, C13 lane128_3:11 parse, arch
lane128_7:291 mu synth); fixes lane130-3, dedupe target+head
before any redispatch, no blind redispatch. Bridge harvest
51204205704 pending lane130-2; until RESULT+EXIT:0 fields=5
is in-tree only, not checked-quotable. Poitou journal
waiver-vs-fetch Jason decision still owed.**
```

## 2. OBLIGATIONS.md — insert before L17 dated delta

Anchor: L16 blank, L17 `Dated delta 2026-12-22 (lane124+125+126 fold...`.
Insert (this also backfills missing lane127-129 delta):

```md
Dated delta 2026-12-22 (lane129+130 fold, head `ba7e9c1`;
supersedes lane124+125+126 delta below where conflict):
H2 OPEN, closes=0, delta_paid t9 only, 86/60 judgement
unchanged, promotions=0. (i) Assembly: closed_small_assembly
DISCHARGED, 51200947078 EXIT:0 axioms std 3/3 sorryAx=0
@f497984 (51197619657 EXIT:1 was sole set_option-in-doc-comment
parse error, proof elaborated clean); apply landed BridgeInputs
6->5 in tree (hg/pronic_large_t/closed_small_t/curve_A/curve_B);
post-apply bridge 51204205704 harvest pending lane130-2, so
fields=5 not yet checked-quotable; no other field discharged,
closed_small_t row 16 OPEN unchanged. 51194952623 zombie
NO-VERDICT, not a FAIL. (ii) Moonshot265 C19 fake-Selmer p=7
32/32 missing-coset kill is UNVERIFIED CLAIM pending lane130-1;
span 5/6, gap c5+c6=1, GRH=1, no row moves. (iii) Lane128
delta/arch/t14/fusion/pronic slots EXIT:1 real Lean errors
(gamma :122, C13 :11, arch :291); delta/arch rows unmoved,
fixes lane130-3, no blind redispatch. Unchecked shards move
no row.
```

## 3. plan.md — insert after L1 title, before L3 lane123-1 fold

```md
## Execution fold 2026-12-22 (lane129+130, head `ba7e9c1`; supersedes below where conflicts)

Verdict: H2 OPEN, closes=0, nothing solved/uploadable;
judgement unchanged ~86% unconditional / ~60% LTS;
delta_paid t9 only, promotions=0. Real: closed_small_assembly
DISCHARGED 51200947078 EXIT:0 axioms std 3/3 sorryAx=0;
BridgeInputs 6->5 applied in tree (hg/pronic_large_t/
closed_small_t/curve_A/curve_B), post-apply bridge 51204205704
harvest pending lane130-2 -- fields=5 in-tree only until
RESULT+EXIT:0. Claim, not result: moonshot265 C19 fake-Selmer
p=7 32/32 missing-coset kill UNVERIFIED pending lane130-1
(span 5/6, GRH=1). Errors owed: lane128 delta/arch/t14/fusion/
pronic EXIT:1 (gamma :122 type mismatch, C13 :11 parse, arch
:291 mu synth), fixes lane130-3, dedupe target+head, no blind
redispatch. Queue: harvest bridge+lane129 slots; verify/kill
moonshot265; delta/arch fixes then dispatch; C19 gap/saturation/
Coleman fusion; delta linkage (Poitou journal Jason's); assembly
remaining 5 fields. Full fold: STATUS.md lane129+130.
```

## 4. README.md — insert after L16 credits, before L18 lane123-1 delta

```md
## Status delta 2026-12-22 (lane129+130 fold, head `ba7e9c1`)

H2 remains **OPEN**, closes=0, nothing solved/uploadable;
estimate ~86% unconditional / ~60% LTS (judgement, unchanged);
$\delta_{\mathrm{class}}$ paid at t9 only, promotions=0.
Real progress: `closed_small_assembly` discharged (GHA
51200947078 EXIT:0, standard axioms, sorryAx=0) and applied,
BridgeInputs 6->5 in tree (hg, pronic_large_t, closed_small_t,
curve_A, curve_B); post-apply bridge check (51204205704)
harvest pending, so fields=5 is not yet checked-quotable.
Moonshot265 (C19 fake-Selmer, p=7 allegedly excluding all 32
missing-coset classes, GRH-conditional, span still 5/6) is an
**unverified claim** pending independent verification
(lane130-1), not a result. Lane128 delta/arch shards failed
EXIT:1 with real Lean errors (gamma type mismatch, C13 parse,
arch mu synthesis); fixes owed, delta_paid unmoved. See
STATUS.md lane129+130 headline.
```

## 5. agents.md — insert new section after L23, before L25 `## Focus rule`

(Extends, does not duplicate: SIGTERM NO-VERDICT at L740-746 and
gh-log/TMPDIR at L755-759 already exist; below adds the four
lane129/130 specifics those sections lack.)

```md
## Lane129/130 friction rules (2026-12-22)

- set_option doc-comment trap: `set_option ... in` between a
  doc comment and its declaration is a parse error
  (`unexpected token 'set_option'; expected 'lemma'`,
  51197619657 :81:55) even though parser recovery may elaborate
  the proof clean (EXIT:1 + std axioms + sorryAx=0 is neither
  PASS nor math FAIL -- read the sole error). Rule: set_option-in
  goes ABOVE the doc comment; grep generated shards for
  doc-comment/set_option/decl adjacency before dispatch.
  Measure: zero sole-parse-error slots.
- Zombie != FAIL: a run whose steps completed but status stays
  in_progress with no log/artifact (51194952623) is NO-VERDICT,
  never FAIL/PASS and never evidence about its target; identify
  target only from guard-line/steps (e.g. skipped Install-OAI =>
  not assembly), quote nothing, coordinator cancels. Extends
  SIGTERM NO-VERDICT rule below. Measure: no zombie folded as
  an outcome.
- Dedupe slots by target+head: before dispatching, check live/
  recent runs for same target AND same head sha (plus kind/ref);
  a duplicate at same target+head is not dispatched, harvest the
  existing run instead. Same target at a new head, or after a
  fix commit, is a new slot and says so in the lane sheet.
  Measure: zero duplicate target+head dispatches per swarm.
- Harvest via `gh run view <id> --log | grep -E 'RESULT|EXIT|axioms|sorryAx'`
  (or `--log-failed`) FIRST; do not `gh run download` artifacts
  into /tmp (ENOSPC, bulk 100s of files) when the log grep
  settles RESULT+EXIT+axioms. Download only the named slot.log
  extract, TMPDIR under ~/workspace, delete bulk same turn.
  Measure: zero /tmp downloads, zero ENOSPC harvest failures.
```

## Stale contradictions flagged (coordinator: fix by hunks above, do not hand-edit piecemeal)

1. STATUS L3 `fields=6` contradicts STATUS L10-13 (6->5 in tree,
   pending check) — headline hunk fixes; every older fold below
   saying fields=6/7/8 is superseded-history, keep only under
   "supersedes below" banner.
2. OBLIGATIONS top delta is lane124+125+126 (fields=6); no
   lane127/128/129 delta — insert backfills; row 16 closed_small_t
   OPEN is still correct (discharged field was
   closed_small_assembly, a different field — do not touch row 16).
3. plan.md top fold lane123-1 and README top delta lane123-1 both
   quote BridgeInputs 7->6 / fields=6-era state as newest —
   inserts supersede; do not delete history.
4. agents.md top note is lane123-1; no set_option/zombie/dedupe/
   gh-grep specifics (only SIGTERM + TMPDIR precursors at
   L740-769) — new section extends, cross-ref not duplication.
5. Moonshot265 file self-labels "LIVE" — docs must override with
   UNVERIFIED pending lane130-1 until that lane lands; if lane130-1
   verifies, coordinator re-folds with its RESULT, span still 5/6,
   GRH=1, delta_paid=0 unless consumption proved.
6. Brief shorthand "BridgeInputs 6->5 (51200947078 EXIT:0)" must
   not be folded as "bridge checked fields=5": 51200947078 was the
   closed_small target; bridge check is 51204205704, pending.

RESULT lane130_9_docs_fold verdict=OPEN closes=0 fields=5_in_tree_pending_bridge_51204205704 moonshot265=UNVERIFIED_pending_lane130_1 lane128_delta_arch=EXIT1_fixes_owed pct=86/60_unchanged hunks=STATUS,OBLIGATIONS,plan,README,agents
EXIT:0

## Friction footer
- Trouble: brief shorthand conflated target EXIT:0 with bridge
  checked; in-tree STATUS + lane130-2 skeleton separated them.
  Rule proposed above (Variant A/B gate) + dedupe/gh-grep rules.
- Trouble: four docs at four different fold generations
  (STATUS lane129, OBLIGATIONS lane126, plan/README/agents
  lane123-1); checking anchors per file cost the lane. Rule:
  coordinator folds all five docs in one turn from one hunk set
  (this file) or records which docs were deliberately left stale.
- Guessed: nothing material; bridge verdict explicitly pending,
  moonshot265 explicitly unverified.
