# solve121 delta consumption (Lane2)

**Verdict: wiring fixed + exact-verified + dispatched; slot
CANCELLED as superseded (run 51168011512, head b0d15f3, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2). H2 OPEN, closes=0,
delta_paid=t9 only. Premise correction: Poitou subset Lean was
NOT PASS (lane122 slot 51165860718 EXIT:1, hC sorryAx); margins
t10-16 exact-met, subset margin +1.000858.**

## Fixes vs lane121_poitou (all 4 slot error classes)
1. :702 MulRightStrictMono: mul_lt_mul_left -> by_contra +
   mul_nonneg + nlinarith. NOTE lane122_delta_c13 hprod sign is
   flipped ((weight-ceil) with hnot: weight<=ceil); here
   (ceil-weight), sub_nonneg.mpr hnot typechecks by construction.
2. File-level `set_option maxRecDepth 100000` after imports
   (length/all examples had none).
3. Profiler/maxRecDepth `in` chains removed (doc-comment parse
   break :2056).
4. decide -> decide +kernel x6 (length/all/probes100,200,400/
   check_certT10sub): elaborator whnf stuck at
   `match checkBDDFMargin ..., false`; kernel defeq instead,
   no ofReduceBool expected.
5. #eval check/W_fp/C_fp/length/mult before check theorem:
   expected true/25549730/24500652/790/1222.

Gen: drafts/solve121_delta_gen.py (asserted transforms, EXIT:0,
out 2246L sha256 7de3b527...). Exact verify:
drafts/solve121_delta_verify.py EXIT:0, W=24.366500
ceil=23.365642 margin=+1.000858 W_fp=25549730 C_fp=24500652
fp_margin=1049078, take613 mutation rejected.
Committed+pushed b0d15f3 (own 6 files only).
Dispatched once: gh workflow run heavy-slot.yml --ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 kind=lean
target=drafts/solve121_delta.lean inner7200 timeout180
-> run 51168011512 headSha b0d15f3 (correct ref, guard passed).
Run-slot elapsed >16min (prior EXIT:1 Lean 9s): monolithic
decide+kernel probes+790 Rat/FP terms grinds. Parallel
lane122-1b chunked decide+kernel discharged hC in 114s
(slot 51170042640, check_certT10sub standard axioms, EXIT:1
only from 2 direction bugs since corrected in-tree), so this
run was cancelled as superseded/redundant; do not redispatch
monolithic form. Acceptance on harvest:
slot.log EXIT:0, #evals as above, 7 axiom lines standard
[propext,Classical.choice,Quot.sound], no sorryAx/ofReduceBool;
then hC discharged at certT10sub, delta_le_5/budget wiring
checked. delta_paid STILL 0: linkage fields/gamma/arch/m1 owed.
If kernel decide times out: next is List-mirror checker
(autocorr/R0/poleTerm Finset sums -> List.foldl, proved equal,
chunked per-100-witness lemmas), not native_decide.

RESULT solve121_delta run=51168011512 head=b0d15f3 target=drafts/solve121_delta.lean EXIT=cancelled_superseded_by_lane122_poitou_fix_hC_discharged margin_exact=+1.000858 fp_margin=1049078 delta_paid=0 closes=0

## Friction
- Brief shorthand "Poitou PASS" conflated adapter PASS with
  subset hC (never checked); trusting it would quote delta
  progress that does not exist. Rule (lane120): status carries
  subset_lean_checked + canonical_patched flags.
- c13 sign flip: copying a sibling lane fix verbatim imports
  its untested bug; sign-check by_contra fixes against hnot
  direction before dispatch.
- Gen asserts tripped on own header words (profiler/decide
  +kernel counts); assert on code forms, not substrings.
- decide+kernel cost unpriced: probes triple-pay witness
  evaluation before the real check; future priced subsets drop
  probes or chunk lemmas so partial progress banks.
