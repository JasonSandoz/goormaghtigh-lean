# lane118-10 — STATUS/README/OBLIGATIONS fold audit vs banked lane117

**Verdict: H2 OPEN, closes=0, delta_paid=0 outside t9,
~86% unconditional / ~60% LTS judgement unchanged. Nothing
solved/uploadable. The lane114+115+116+117 fold is now
COMMITTED in canonical STATUS/README/OBLIGATIONS/plan at
head `f764d4b` (parent `40163f3`, the lane117 bank) and is
materially faithful to `drafts/lane117_coordinator.md`:
no lane117 fact is contradicted, stale lane117_status
numbers (C19 52/72, t12 union 1,208, nodup undispatched)
are absent from all three headlines. Remaining items are
(1) small omissions (nodup run ids, wave3 gating), (2) two
wordings that were already overtaken when committed —
t12 7/7 stated without its lane117 "not verified here"
caveat, Coleman "Lean UNCHECKED / dispatch NOT-RUN"
superseded by GHA 51151868211 EXIT:0 — and (3) canonical
lag vs the `f764d4b` commit message itself (t12 cond2
vacuous, Poitou consumption, moonshots 240-242 claimed in
the message, absent from the headlines). Patch hunks below
fix (1)+(2); (3) is coordinator's next fold, not audited
here.**

Scope: this file only. Canonical files NOT edited, no
commit/push, no local Lean, caps frozen. This draft
supersedes the earlier same-name draft (19:45Z, head
`40163f3`, WT-uncommitted fold, t12 CLAIM pending) and its
`lane118_status.py`/`.log` anchor check — do not apply
that version; its hunks no longer match and its t12
downgrade is overtaken (see D1). Sources: lane117
coordinator + lane117_{assembly,c19,coleman,delta,t12,
t17poitou,t18b,t18c}.md verdicts; canonical headlines at
`f764d4b` (STATUS ll.8-101, README delta ll.18-47,
OBLIGATIONS delta ll.17-53, plan fold); GHA inventory
below (queried 2026-12-22 ~19:53Z).

## Fold audit table (lane117 banked fact -> canonical)

| fact (lane117) | STATUS | README | OBLIGATIONS |
|---|---|---|---|
| H2 OPEN, closes=0, delta_paid=0 outside t9, ~86/~60 | yes | yes | yes (no %) |
| t17 bridge 51148214964 + axioms 51148230432 SIGTERM 143, no slot.log/artifact, no verdict, 6146-line monolith, split owed | yes, ids | partial: "bridge slots SIGTERMed", no ids | yes, ids |
| Poitou adapter 51148246381 EXIT:0, axioms 3x standard, delta_paid=0 | yes | yes, no id | yes, no id |
| t18 wave1 19/19 EXIT:0 (B1-B7, C0-C7 shape, A1 x4, B0 earlier) | yes | yes | yes |
| t18 wave2 nodup_pi 0/8 SIGTERM 143 ~61-154s, cost unmeasured, no redispatch | yes, no run ids, no canceller in (6) | yes, terse | yes, terse |
| t18 wave3 chunks gated off (A1 passed) | **missing** | missing | missing |
| external ~90s canceller pattern (10 slots) | only in Next | missing | missing |
| C19 cells 25+32 killed EXIT:0 hits=0, 56/72 half-lanes, span 5/6 gap c5+c6=1, next 26+33, isoUsed=1/kerDimUpper=7/GRH=1 | yes | yes | yes |
| C19 canonical fold script apply-ready, lane115 folded, lane116+117 logs missing, not run | yes | missing | partial |
| t12 ring d=+/-10: 89 new killed EXIT:0, union 1,297, span then 5/7, superseded as producer | yes | missing | missing |
| moonshot239 t12 7/7 claim, **NOT verified in lane117** | stated LIVE/exact-verified, caveat dropped (D1) | same | same |
| Coleman t8 byte-identical cdf94c94, verify 74/74 EXIT:0, canonical not on ref, dispatch NOT-RUN, promotions=0 | yes as of lane117; **stale post-lane117 (D2)** | partial, stale | yes as of lane117; stale |
| Poitou t10 literal 5,934 entries exact EXIT:0; frozen margin False by 51.165, ceiling omits -n(gamma+log4pi)-r1; corrected +8.887; fix+checker owed; delta_paid=0 | yes | yes, terse (no 5,934/51.165) | yes, terse |
| Assembly venue/step4 patches apply-ready EXIT:0, venue unlanded, smoke NOT dispatched, fields 8, steps6/7 log absent | yes | yes, terse | yes, terse |
| Delta harness EXIT:0 t15 +2.488294 hybrid, t16 +2.216736; record-level acceptance refused both, shard logs unbanked | yes | margins only | yes, terse |
| lane117_status superseded wholesale | yes explicit | implicit | implicit |

README/OBLIGATIONS terseness is summary, not contradiction;
only wave3 + nodup ids are worth adding, and only to STATUS.

## Discrepancies / staleness (coordinator action)

D1. **t12 7/7 caveat dropped.** Lane117 coordinator:
"claimed t12 span 7/7 LIVE — owned by moonshot coordinator,
NOT verified here". Canonical headlines state it as settled
("exact-verified"). Post-lane117, sibling
`drafts/lane118_t12_verify.md` (untracked at audit time,
not audited here) reports independent verification LIVE,
40/40 raising factors, GRH-conditional kernel, EXIT:0.
Coordinator: either cite that verify in the headline
(hunk H2) when folding lane118, or restore CLAIM/PENDING
wording. Do not leave it sourced to lane117/moonshot239
alone. Ceiling either way: GRH-conditional kernel only;
banking/saturation/cond2 row/Coleman/delta owed, closes=0.

D2. **Coleman UNCHECKED/NOT-RUN stale.** GHA 51151868211
(2026-12-22T19:40Z, head `40163f3`, target
`drafts/lane117_coleman_t8_promotion.lean`, kind lean)
completed success, slot EXIT:0 — after lane117 banked and
before `f764d4b` committed the fold saying "Lean UNCHECKED,
dispatch NOT-RUN" (STATUS (5), README, OBLIGATIONS (i)).
Fused file is now Lean-checked at that head; promotions=0,
true_ann=0, rows 87-97 OPEN, row 98, canonical landing,
axioms/mutations/package terms still owed — no promotion
claim follows. Hunk H3.

D3. **Canonical lag vs own commit message.** `f764d4b`
message claims "t12 cond2 vacuous, Coleman fused PASS,
Poitou consumption, moonshots240-242 killed"; headlines
contain none of 240-242 / t12-cond2-vacuous / Poitou
consumption (grep 19:53Z). Next fold must land those facts
with ceilings or correct the record; until then STATUS
headline (fold at `40163f3`) is the quotable state, not
the commit message. Sibling lane118 drafts in tree
(t12_verify, c19 60/72, t17 split, t18 nodup code, poitou,
coleman, delta bank, assembly) likewise supersede several
"Next:" items — not audited in this lane, fold separately.

D4. Minor: headline says fold "at head `40163f3`" but was
committed as `f764d4b`; harmless if next fold re-dates.
OBLIGATIONS (iv) "t12 7/7 via moonshot239" same D1 issue.

## GHA recent-runs inventory (RESULT/EXIT failures)

Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
heavy-slot only, queried ~19:53Z. Last 100 runs
(17:49-19:51Z): 67 success, 23 failure, 8 cancelled,
2 in_progress at query (a 3rd, 51154402659, queued/
in_progress 19:53Z, head `f764d4b`; also 51154123260,
51154130775 in_progress at `f764d4b` — no RESULT/EXIT yet,
do not quote). Lean slots carry no RESULT token;
acceptance = slot.log target+head+EXIT.

Recent failures (since lane117 base, all SIGTERM 143,
no slot EXIT: line, no artifact, NO VERDICT — not math
FAILs; log tails checked for representatives):

- 51147822971 (19:21Z, head `5c75c58`,
  `drafts/lane115_t18_c0_nodup_pi.lean`): exit 143 after
  ~77s slot time. Earlier nodup_pi pilot — i.e. nodup_pi
  SIGTERM count is wave2 0/8 plus this pilot, canonical
  "0/8" is wave2-scoped and correct as stated.
- 51148214964 / 51148230432 (19:23Z, head `b314a9f`,
  lane116_t17_bridge / _axioms): 143, ~146s / ~97s slot
  time, no EXIT, no axioms output. Banked lane117.
- 51149924993, 51149939423, 51149954586, 51149966751,
  51149977552, 51149993190, 51150012364, 51150026879
  (19:31-19:32Z, head `35a99e1`, lane116_t18_c{0..7}
  _nodup_pi): 8/8 failure, 143 pattern, banked lane117.
- No other failures after 19:32Z. Latest completed run:
  51151868211 Coleman fused EXIT:0 (D2). Wave1 t18 +
  Poitou adapter successes 51148246381-51148574359
  (19:23-19:25Z) consistent with 19/19 + adapter banked.

Older failures in the 100 (pre-lane117, for completeness,
not re-audited): 51140605459, 51137979097, 51137998462,
51136856974, 51136872751, 51136890587, 51136923693,
51127805215, 51127830063, 51127836359, 51127843947,
51128056882 (failure) and 51141781788, 51137130905,
51128239221, 51127981998, 51127824900, 51127819464,
51127812573, 51127775382 (cancelled). Coordinator should
not re-quote any without slot.log RESULT/EXIT binding.

## Apply-ready hunks (STATUS.md headline at f764d4b only)

H1 t18 wave2/3 + ids. Old:
```
C0-C7 nodup_pi: 0/8, all SIGTERM 143 (~61-154s, no slot.log)
-- NO VERDICT, cost unmeasured, no same-shape redispatch;
bridge not integrated/quoted as one theorem, delta_paid=0.
```
New:
```
C0-C7 nodup_pi: 0/8, runs 51149924993..51150026879, all
SIGTERM 143 (~61-154s, no slot.log; earlier c0 pilot
51147822971 also 143), external ~90s canceller pattern
-- NO VERDICT, cost unmeasured, no redispatch, caps frozen.
Wave 3 chunks gated off (A1 passed). Bridge not
integrated/quoted as one theorem, delta_paid=0.
```

H2 t12 sourcing (apply only with lane118 verify fold;
else restore CLAIM/PENDING). Old:
```
5/7->7/7 full in the computed GRH-conditional kernel
(exact-verified, EXIT:0, `drafts/moonshot239.md`; smallest hits
```
New:
```
5/7->7/7 full in the computed GRH-conditional kernel
(moonshot239 claim, independently verified lane118-1
EXIT:0, `drafts/lane118_t12_verify.md`; smallest hits
```
Same fix in README ("exact-verified" -> "independently
verified lane118-1") and OBLIGATIONS (iv).

H3 Coleman stale wording. STATUS old:
```
emit+check byte-identical EXIT:0, verify 74/74, Lean
UNCHECKED, canonical target not on pushed ref, dispatch
NOT-RUN, package_terms=0 (cert layer only). Main landing +
Lean check + axioms + mutations owed; no promotion claim.
```
New:
```
emit+check byte-identical EXIT:0, verify 74/74; fused file
Lean-checked EXIT:0 (GHA 51151868211, head 40163f3, target
drafts/lane117_coleman_t8_promotion.lean; no RESULT token,
Lean slot), canonical target not on pushed ref,
package_terms=0 (cert layer only). Main landing + axioms +
mutations owed; promotions=0, no promotion claim.
```
Mirror in README ("fused emission scope-copy,
Lean-unchecked" -> "fused file Lean-checked EXIT:0
51151868211, scope-copy") and OBLIGATIONS (i) ("Lean
UNCHECKED, canonical target not on ref, dispatch NOT-RUN"
-> "Lean-checked EXIT:0 51151868211 at 40163f3, canonical
target not on ref"; "main landing + Lean check + axioms"
-> "main landing + axioms").

No-change (verified present, do not re-fold): everything
else in the audit table; stale 52/72 and union 1,208 absent
from all three headlines (anchor grep 19:53Z).

Friction footer: head moved twice under this lane
(40163f3 -> f764d4b mid-audit; earlier same-name draft
invalidated); GHA state changes minute-to-minute (3 runs
in flight at f764d4b, targets not yet quotable); commit
message ahead of canonical headlines (D3) invites
over-quoting. Rule: status folds re-date to the committing
head, cite verify artefacts for span-full claims, and
never let a commit message claim facts the headline has
not folded with ceilings.
