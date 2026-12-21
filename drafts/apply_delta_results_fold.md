# apply: δ Slot V results fold (t16 PASS, t15 landed, t10 dispatched)

Date 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by
author. Leaf: R1.H2.R1.H1 (Branch A) δ accounting; H2 OPEN,
~81% unconditional / ~55% LTS (judgement, unchanged by Slot V).

## 1. Artefacts to fold (main, same turn as each landing)

| slot | run | state | RESULT (quote whole, from slot.log artefact) |
|---|---|---|---|
| δ t16 Slot V | GHA 50851319589 | PASS, EXIT:0, 0.5s, peak RSS 27 MiB, gate B+D pass (avail 14319 MiB, swapFree 3071 MiB, balloon 0), gp=/usr/bin/gp (apt version ≠ Sage 2.17.4, provenance in log) | `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1` |
| δ t15 Slot V | GHA 50851564083 | success (35s); RESULT line to be copied verbatim from artefact — do not infer from run conclusion | expected shape `RESULT t15_valuations rankV=<r> kerVdim=<38-r> permBlock=<0|1> unitValsZero=<0|1> dyadicRank=<r2> decPinned=1` (build_delta_t15_slotv.md) |
| δ t10 Slot V | GHA 50851706711 | dispatched, cap300 frozen | pending; acceptance per impl_delta_t10_slotv.md |

First t16 dispatch 50850933151 refused rc99 (missing
`--main-agent-held`) — record as void, not a gate failure.

## 2. What PASS means (ceilings, quote with numbers)

- t16: s=0 identification landed exactly as pre-registered
  (rankV=40, kerVdim=16). Pays **nothing** toward δ_class.
  t16 remains GRH-conditional, kerDim=3 / kerDimUpper=5,
  isoUsed=2, δ_unit=0, δ_class unbounded, slack B=8 (honest).
- t15: expected outcome pre-registered as a **kill** for the
  (0,2) shave from computed units, not δ progress
  (build_delta_t15_slotv.md). B=7, δ_unit=0, debt δ_class≤7,
  d_GS=9 only with unproved 2-tower finiteness in same sentence.
  Classify by RESULT values, never wrapper/run rc.
- t10: B=5, shave-needed 3 vs s≤1 cap; expected GS kill +
  S-unit identification. Missing RESULT = failure (GP EXIT:0 on
  syntax error precedent).
- GRH removal still turns on δ_class≤slack alone everywhere;
  tightest t9/t12 B=2. Route A dead, immunity dead, R6 deferred.
  No GRH label changes from any Slot V result.

## 3. Fold checklist (main)

1. Download artefacts; copy RESULT/EXIT/elapsed/peak-RSS/head-sha/
   gp-version lines verbatim into STATUS.md top fold,
   drafts/status_2217.md (supersede in place), plan.md,
   OBLIGATIONS.md δ rows, README if it quotes δ state.
2. Replace every "written not run / no log" t16/t15 line with the
   landed RESULT + run id; grep for stale phrases after fold.
3. t10: fold on landing with same bundle; until then mark
   dispatched-not-landed, never PASS.
4. Next δ order unchanged: R4b t9 diag pricing → t12 Slot V →
   R6 only at δ-exhaustion/pre-R3 trigger (Jason decision).
   Caps frozen; no cap escalation on tightest-B.
5. Commit fold with next authorised commit; report hash.

## Friction footer

- Friction: Slot V results landed on GHA while sheets still said
  "written not run" and local gate never passes (balloon) —
  stale-state sheets stacked behind a venue change.
- Rule: every dispatch sheet names venue + run id placeholder;
  landing fold (RESULT verbatim + stale-phrase grep) is part of
  the same slot, not a later swarm. Expected-kill/identification
  outcomes quoted with ceiling in the same sentence as the number.
- Measure: prep:gate ratio; next δ artefact must be a gate log
  (R4b/t12), not another fold sheet.
