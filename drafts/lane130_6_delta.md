# lane130-6 delta hIdent/hAssembly/m1

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only (1/11),
% unchanged ~86% unconditional / ~60% LTS (judgement).
hAssembly's computational content is now proved piece-by-piece
in Lean (per-piece trapezoid integral via FTC, closed-piece
affine formula) and reduced to ONE named sum identity hSum,
whose full adjacent-interval/tail proof is attempted in a
separate risk-isolated shard. hIdent is pinned exactly as
instantiation + F2 identification (not derivable from current
PoitouLinkage fields); its f2 obligations under
fAnalytic := fStep are proved. m1 untouched (BDF08 journal
gate, Jason's decision); exact weakened-m1 allowance at C13
computed. Lean UNCHECKED (no local Lean/commit/push/dispatch
in lane); python mirror EXIT:0.**
Head ba7e9c1, branch Goormaghtigh.goormaghtigh_conjecture.R1.H2.
Caps frozen, no R3/Magma.

## Coordination / owned files (named before editing)
Owned (new, this lane only; all untracked at ba7e9c1):
- `drafts/lane130_6_delta.md` (this report)
- `drafts/lane130_6_delta.lean` (394 lines, sha256 a1085be8…)
- `drafts/lane130_6_delta_assembly.lean` (275 lines, sha256 16d4c509…)
- `drafts/lane130_6_delta.py` + `.log` (mirror, EXIT:0)
NOT edited (lane130-3's three error sites, per its md):
`drafts/lane128_5_delta.lean` (gamma :122),
`drafts/lane128_3_delta.lean` (C13 :11 parse),
`drafts/lane128_7_arch.lean` (arch :291 mu-synth).
Also read-only: lane129_3_delta.*, PoitouLinkage.lean.

## Exact owed statements located
- hIdent/hAssembly: `drafts/lane129_3_delta.lean:206-215`
  `fPole_c13_of_integral_eq (poleIntegral : ℝ)
     (hIdent : poleIntegral =
       ∫ x in Set.Ioi (0:ℝ), fStep 195 gC13 (1/2) x)
     (hAssembly : (∫ x in Set.Ioi (0:ℝ), fStep 195 gC13 (1/2) x)
       = 1115465/28428) : 4*poleIntegral/512 = poleTerm …`
  (gC13 = plateau65, M=195, h=1/2, d=512; trap value
  1115465/28428, poleTerm 1115465/3638784, lane129_3 exact,
  recomputed in mirror.)
- m1: `drafts/PoitouLinkage.lean:230`
  `m1 : B < deltaClass → P ≤ A` — BDF08 explicit-formula field;
  comment :224-229: discharge is what the journal
  waiver-vs-fetch decision gates. No internal numeric content;
  NOT decided here.
- hIdent root cause: in PoitouLinkage, `poleIntegral` and
  `fAnalytic` are abstract parameters (:129-131); NO field pins
  poleIntegral = ∫ fAnalytic, and f2 (:195) is only
  `fAnalytic 0 = 1 ∧ ∀ x, 0 ≤ fAnalytic x`. So hIdent is not
  provable from linkage fields: it is (a) instantiation
  poleIntegral := ∫_{Ioi 0} fAnalytic plus (b) F2 identification
  fAnalytic = fStep on Ioi 0, OR instantiate fAnalytic := fStep
  outright (hIdent then rfl once poleIntegral is so pinned;
  f2 becomes the fStep facts below; m1 matching must then be
  for that fAnalytic — journal gate unchanged).

## Main shard `lane130_6_delta.lean` (14 theorems, 13 axiom prints)
Defs shape-copied from lane129_3; no repo imports, no
sorry/admit/native_decide (mirror-audited).
- `fStep_eq_affine_on_closed_piece`: affine formula on CLOSED
  [k·h,(k+1)·h] (lane129_3: half-open only; right endpoint
  both sides fRat(k+1)).
- `integral_fStep_piece`: ∫ over piece = h·(fRat k+fRat(k+1))/2
  via FTC, antiderivative a·x+(b−a)·((x/h−k)²·(h/2)).
  API risks isolated here: intervalIntegral.integral_congr,
  HasDerivAt.div_const/sub_const/pow/mul_const/const_mul/
  congr_deriv, Continuous.div_const,
  intervalIntegral.integral_eq_sub_of_hasDerivAt (pattern from
  bgk2_jay), ContinuousOn.intervalIntegrable.
- `sum_integral_fStep_piece`: sum of pieces = trapezoid sum.
- `hAssembly_c13_of_sum`: hAssembly from hSum (Ioi integral =
  sum of 195 piece integrals) + lane129_3 R0=461955,
  trapNat=72505225 as hypotheses (no duplicate kernel decide).
- `fPole_c13_of_hIdent`: fPole modulo hIdent ONLY, given hSum
  + exact constants (vs lane129_3 modulo hIdent+hAssembly).
- `hIdent_of_pointwise`: hIdent from pin + F2 pointwise
  identification on Ioi 0 (exact remaining content).
- `autocorr_zero`, `fRat_zero`, `fStep_zero_eq_one`,
  `fStep_nonneg`: f2 discharged under fAnalytic := fStep.
- `false_of_joint_budget` (labelled m1/arch shapes),
  `c13_m1_allowance`: epsA ≤ 12·archUpper
  (archUpper=350017/4441875) and epsM < 11116962729/194068480000
  (= margin 1051592/1048576 − 12·archUpper ≈ 0.05728) ⇒
  epsM+epsA < margin. Exact-arch version: epsM < margin.

## Assembly shard `lane130_6_delta_assembly.lean` (7 thms, 6 axiom prints)
Attempts hSum itself, generic M/g/h:
`integral_fStep_Ioi_eq_sum`, corollary `hSum_c13` in exactly
the shape `hAssembly_c13_of_sum` consumes. Route: piece
IntervalIntegrable by affine congr, induction
`integral_fStep_zero_to` (adjacent-interval additivity),
tail zero for x ≥ M·h, Ioc∪Ioi splitting of Ioi 0.
Separate target because it guesses more API names:
IntervalIntegrable.congr, intervalIntegrable_refl,
intervalIntegrable_iff_integrableOn_Ioc_of_le,
Set.Ioc_union_Ioi_eq_Ioi, integral_union, integrableOn_zero,
intervalIntegral.integral_of_le,
intervalIntegral.integral_add_adjacent_intervals.
Note: its `fStep_eq_zero_of_ge` fixes a latent bug in
lane129_3's version (rw of autocorr_eq_zero cannot match
inside folded fRat; here fRat=0 is proved first, then rw).
Flag for coordinator when lane129_3 is dispatched/fixed;
file not edited here (not owned).

## Mirror `lane130_6_delta.py/.log` EXIT:0
35/35 checks: C13 constants recomputed, general identity
Σ_{k<M}(autocorr k+autocorr(k+1)) = (Σg)² and per-piece FTC
value exact on 200 random cases, endpoint value, f2 spot
facts, m1 allowance arithmetic, mutations 8/8 rejected
(trap+1, plateau64, h=1, missing /2, allowance+1/1000,
margin+1, d=256, Σg+1), structural audit both shards.

## Dispatch-ready targets (coordinator)
Dedupe: both targets are new/untracked at ba7e9c1, so no
existing run contains them (run 51204205704 at ba7e9c1
predates these files); dedupe key = target + post-commit
head. Commit lane130_6_delta.* first, then:
```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane130_6_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane130_6_delta_assembly.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
repo_deps: NONE for both (standalone, Mathlib-only imports;
Pow.Deriv + Lebesgue.Basic + Bochner.Set already used on pin).
Acceptance per slot: slot.log target/head match, RESULT+EXIT:0,
error grep 0, axiom lines standard [propext, Classical.choice,
Quot.sound] or subset, sorryAx=0. Expected seconds–minutes
(no kernel decide in either file).
On both PASS: hAssembly discharged (modulo lane129_3's
trapNat/R0/Σg, themselves pending dispatch), fPole at C13
modulo hIdent only; delta_paid still t9 only until
hIdent/m1/l5/fDom/witnessData/arch land. On assembly FAIL:
main shard still stands; fix only the named API sites.

RESULT lane130_6_delta piece=hAssembly_pieces+hIdent_pin+m1_allowance trapValue=1115465/28428 m1_allowance_C13=11116962729/194068480000 mutations=8/8 verifier_EXIT=0 lean_lines=394+275 sha256=a1085be8,16d4c509 lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief grouped hIdent/hAssembly/m1 as if alike;
  they are three different kinds — hAssembly is a theorem
  (now piece-proved), hIdent is an instantiation/F2 pin
  (no linkage field states it), m1 is journal-gated.
  Rule: delta briefs label pin vs theorem vs journal gate
  (same rule lane129_3 proposed; still needed). Measure:
  next brief does.
- Trouble: lane129_3's tail lemma likely has a folded-def
  rw bug (autocorr inside fRat) that would fail its slot;
  caught by rewriting it here. Rule: when copying a lemma
  shape, re-derive rw targets against folded defs.
- What worked: splitting hSum into its own file keeps the
  guessed-API surface from sinking the FTC piece theorem;
  closed-piece affine (endpoint included) removes all
  a.e./null-endpoint reasoning from the piece integral.
