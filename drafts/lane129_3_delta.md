# lane129-3 delta consumption C13: fPole piece

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only, promotions=0 —
unmoved. fPole at C13 is now discharged modulo exactly two named
hypotheses (hIdent: poleIntegral = ∫_{Ioi 0} fStep C13, the
F2 identification; hAssembly: that integral equals its trapezoid
value 1115465/28428). All exact constants recomputed, the
trapezoid identity and pole algebra are in Lean, and the pointwise
inputs for hAssembly (affine pieces, tail zero) are proved in the
shard. Lean UNCHECKED; no commit/push/dispatch/local Lean this
lane. BDF08 journal waiver-vs-fetch NOT decided (Jason's).**
Head b456dad as briefed. Scope only `drafts/lane129_3_delta.*`.
Lane128 gamma/arch shards read, not duplicated; aPin/r1 not chosen
(aPin is a definition pin whose content is m1 matching, journal-
gated; r1 needs the C13 discriminant value, not in-tree as a
certified literal — fPole is the genuinely dischargeable piece).

## Mathematics (exact, recomputed)
certC13sub: M=195, g=plateau65, stepH=1/2, d=512.
- Σg = 8515 (= 2·Σ₁⁶⁴ + 67·65), R0 = 461955
  (= 2·Σ₁⁶⁴ i² + 67·65²), autocorr 1 = 461890 so
  1 − fRat 1 = 1/7107 (matches lane128_5).
- Trapezoid numerator: Σ_{k<195} (autocorr k + autocorr (k+1))
  = 72505225 = (Σg)². (General identity R0 + 2Σ_{k≥1} autocorr k,
  autocorr 195 = 0; here kernel-decided at the concrete plateau.)
- ∫₀^∞ fStep trapezoid value = (1/2)·72505225/(2·461955)
  = 1115465/28428 ≈ 39.238251020.
- poleTerm = 2·(1/2)·8515²/(512·461955) = 1115465/3638784
  ≈ 0.306548836 (matches lane128_3 pole), and
  (4/512)·(1115465/28428) = 1115465/3638784 exactly: fPole algebra.

## Artefact `drafts/lane129_3_delta.lean` (244 lines,
sha256 6e8f522d1bb60107d014ba5afd3339069b66ad76cc29ca83693016cd3e6efe4d,
sorry/admit/native_decide grep 0, 11 `#print axioms`)
Defs autocorr/R0/fRat/fStep/poleTerm copied verbatim in shape from
PoitouBDDFCert (as inlined in lane128_3); identification at
assembly by shape. Theorems:
- `autocorr_eq_zero_of_le`, `fStep_eq_affine_on_piece`
  ([k·h,(k+1)·h) affine interpolation, Nat.floor pinned),
  `fStep_eq_zero_of_ge` (x ≥ M·h) — pointwise inputs for hAssembly.
- `fPole_of_poleIntegral_eq` (generic pole algebra from
  poleIntegral = h(Σg)²/(2R0), R0,d ≠ 0).
- `sum_gC13`/`R0_gC13`/`trapNat_c13` by `decide +kernel`
  (trapNat = 196 autocorrelation sums over Fin 195 — the main
  slot-cost risk, isolated in one theorem).
- `trapValue_c13`, `poleTerm_c13` exact rationals above.
- `fPole_c13_of_integral_eq` (hIdent + hAssembly ⇒ fPole shape
  4·poleIntegral/512 = poleTerm 195 gC13 (1/2) 512) and
  `fPole_c13_of_trap` (generic-shape wiring for lane128_3's
  hfPole binder; cert scalars match by rfl at the literal).

## Mirror `drafts/lane129_3_delta.py` / `.log` EXIT:0
Exact Fraction recomputation of every constant above, affine-piece
and tail spot checks, mutations 8/8 rejected (plateau 64/66,
h=1, d=256, factor 2 not 4, pole numerator +1, trap omit last
piece, Σg +1), structural audit: import list exact, every import
already present in lane128_3_delta.lean or lane128_7_arch.lean
(exists on the pin), theorem inventory, no repo imports.

## What remains for fPole (exact)
1. hIdent: poleIntegral = ∫_{Ioi 0} fAnalytic with
   fAnalytic = fStep 195 gC13 (1/2) — F2 identification, owed
   (also feeds arch hHughes; do once, consume twice).
2. hAssembly: ∫_{Ioi 0} fStep = 1115465/28428 from the affine
   pieces + tail zero + trapValue_c13 (195 affine interval
   integrals on [0,195/2), endpoints null). Standard measure
   assembly; not attempted here to keep this shard's API risk
   in the pointwise/algebra layer only.
Plus aPin/r1/arch/m1/l5/fDom/witnessData for delta_paid.

## Dispatch card (coordinator, after commit/push lane129_3_delta.*)
```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane129_3_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
repo_deps: NONE (standalone; no `import drafts.*`, no other-lane
files needed on ref). Mathlib imports (7, audited vs lane128_3/
128_7 import lists, all on pin): Algebra.BigOperators.Fin,
Algebra.BigOperators.Group.Finset.Basic,
Algebra.BigOperators.Group.Finset.Interval,
MeasureTheory.Integral.Bochner.Set, Tactic.Linarith,
Tactic.NormNum, Tactic.Ring.
Acceptance: slot.log target/head match, EXIT:0, error grep 0,
11 axiom lines each exactly [propext, Classical.choice,
Quot.sound] or subset, sorryAx=0. Expected seconds–minutes;
risks isolated per theorem: trapNat_c13 decide+kernel cost
(196×Fin-195 sums), Nat.floor_eq_iff/le_div_iff₀ names in
fStep_eq_affine_on_piece, Nat.cast_sum/Finset.sum_div rewrites in
trapValue_c13, field_simp+ring in fPole_of_poleIntegral_eq.
On PASS: fPole reduced to hIdent+hAssembly at C13; delta_paid
stays t9 only.

RESULT lane129_3_delta piece=fPole_C13 trapNat=72505225 trapValue=1115465/28428 poleTerm=1115465/3638784 fPole_modulo=hIdent+hAssembly mutations=8/8 verifier_EXIT=0 lean_lines=244 sha256=6e8f522d lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief offered aPin/r1/fPole as interchangeable; they
  are not — aPin is a pin (content = journal-gated m1 matching),
  r1 has no certified disc literal in-tree, only fPole is a
  theorem. Rule: delta briefs label each remaining ingredient
  pin vs theorem vs missing-literal. Measure: next brief does.
- Trouble: full hAssembly (195 interval integrals) would have
  put the whole shard's pass/fail on guessed measure-API names
  with no local Lean. Split instead: pointwise affine/tail
  lemmas + exact trap value proved, assembly named as one
  hypothesis. Rule: unchecked shards isolate guessed-API steps
  as named hypotheses with proved pointwise inputs.
- What worked: trap numerator = (Σg)² made the C13 integral a
  single kernel decide + rational arithmetic, and pole float
  cross-checked lane128_3's 0.306548836 independently.
