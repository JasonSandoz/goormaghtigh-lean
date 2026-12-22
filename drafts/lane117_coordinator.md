# lane117 coordinator summary

2026-12-22. Base b314a9f; head moved mid-lane to 35a99e1
(moonshot230-239 commit, incl. claimed t12 span 7/7 LIVE — owned by
moonshot coordinator, NOT verified here; lane117_t12 5/7 ring result
may be superseded by it). H2 OPEN, closes=0, delta_paid=0 outside t9,
~86% unconditional / ~60% LTS judgement unchanged pending moonshot
t12 verification. Lean slots carry no RESULT token; acceptance =
slot.log target+head+EXIT.

- t17 bridge 51148214964 + axioms 51148230432: SIGTERM 143, no
  slot.log/artifact, no verdict (6146-line monolith, do not retry
  same shape; emit t17-only/per-row split). Poitou adapter
  51148246381 EXIT:0, axioms 3x standard; delta_paid=0.
- t18 wave1 19/19 EXIT:0 (B1-B7, C0-C7 shape, A1 x4 incl assembly;
  B0 earlier). Wave2 nodup_pi x8 dispatched (51149924993..
  51150026879) all SIGTERM 143 ~61-154s, 0/8, cost unmeasured;
  external ~90s canceller pattern; no redispatch, caps frozen.
  Wave3 chunks gated off (A1 passed).
- C19 cells25+32 killed EXIT:0 hits=0, 56/72 half-lanes, span 5/6
  gap c5+c6=1, next 26+33; canonical fold script apply-ready
  (lane115 already folded; lane116+117 missing).
- t12 d=+-10 ring 89 new (not 90) killed EXIT:0, union 1297,
  span 5/7 in this lane's screen (see moonshot caveat above).
- Coleman t8 promotion emitted byte-identical cdf94c94, verify
  74/74 EXIT:0, canonical target not on ref, dispatch NOT-RUN,
  promotions=0.
- Poitou BDDFCertData t10 literal emitted (5934 entries), exact
  verify EXIT:0; frozen checkBDDFMargin=False by 51.165 (ceiling
  omits -n(gamma+log4pi)-r1); corrected margin +8.887; ceiling fix
  + fixed-point checker redesign owed; delta_paid=0.
- Assembly venue/step4 split patches apply-ready EXIT:0 checks,
  venue unlanded so smoke NOT dispatched; steps6/7-green log absent.
- Status fold apply-ready (lane117_status.md, anchors 10/10 at
  b314a9f) but its C19 52/72, t12 union1208, nodup undispatched
  numbers are superseded by this summary/lane files above.
- Delta harness single code path EXIT:0: t15 margin +2.488294
  hybrid, t16 +2.216736 summary; record-level acceptance refused
  both (shard record logs not banked in-repo).

Friction footer: ~90s SIGTERM canceller killed 10 slots this lane
(t17 x2, nodup_pi x8) with no artifacts; /tmp 512MB filled by 48MB
slot artifacts (stream slot.log only); head moved mid-lane.
Rule: protected-slot list / identify canceller before redispatch;
harvest via gh run view --log grep; bank shard slot.logs same turn
as margin claims; price next ring after banking current.
