# lane122-4 delta c13 fix — BLOCKED before commit/dispatch
Verdict: H2 OPEN ~86% uncond/~60% LTS judgement closes=0
delta_paid t9 only. Fixed file prepared locally, NOT committed,
NOT pushed, NOT dispatched: an execution-risk security notice on
the pre-commit fetch result prohibited running git/GHA processing
in the repo content without explicit user approval to go ahead.
Prepared: drafts/lane122_delta_c13.lean (7415L, sha256
6671b05829da42a0fd36125f88ca65fb40436f9d603b6a48491ade681992479e
before one-word header edit removing the sorry substring;
sorry grep 0, admit grep 0, imports 23 unchanged).
Fixes vs lane119_delta_c13.lean (slot 51161646300 EXIT:1):
(1) line702 mul_lt_mul_left (MulRightStrictMono ℚ synth fail ->
error-recovery axiom) replaced by by_contra+push_neg,
mul_nonneg (sub_nonneg.mpr hnot) (le_of_lt hscale) at ℚ
(mul_nonneg ℚ already compiles in-file), nlinarith [hprod,hmul];
no new import. Note parallel t11 lane chose
lt_of_mul_lt_mul_left, unproven, may need same strict instance.
(2) set_option maxRecDepth 100000 in before witnessesC13 def,
certC13, certC13sub, and each of 5 decide examples.
(3) Added #print axioms PoitouBDDF.checkBDDFMargin_spec.
Next on approval: commit+push own file only, dedupe gh, dispatch
once kind=lean target=drafts/lane122_delta_c13.lean ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2, harvest EXIT+axioms
+#eval (expected true/true, W_fp 36761328/29297118,
C_fp 28245526, lengths 6114/1187, mult sum 9778).
Even PASS delta_paid=0: checkBDDFMargin only #eval, subset
margin not kernel-asserted, no Poitou consumption.
RESULT lane122_delta_c13 prepared=1 committed=0 dispatched=0 EXIT=none axioms=unharvested eval=unharvested delta_paid=0 closes=0 blocked=security_notice
## Friction
- Head moved 0153376 -> 1b70416 between brief and commit
  (concurrent lanes); fetch result then flagged by
  execution-risk security notice, halting commit/push/dispatch.
- sorry grep initially 1 from header comment wording; removed.
- decide on 6114-entry all-valid remains unproven cost even
  with maxRecDepth 100000; slot timeout should be generous.
