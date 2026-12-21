# Batch P P20 — Coleman/Strassmann paper gates (t04 + t21, spec half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim is a **lead** until Batch R evidence. Sources:
`drafts/swarm97_theories_batch_p.md:85` (P20 row), `:100-113` (Batch R);
`drafts/batchP_P00_comparator.md` (template: pointer / verbatim /
`BLOCKED fetch-needed: <exact>` / `FAIL: <pointer>`, no reputation);
`drafts/theories/t04.md` (156 lines), `drafts/theories/t21.md`
(137 lines); local Mathlib tree greps below (pin identity itself
BLOCKED, see §4).

## Verdict

Kill criterion, quoted verbatim from the P20 row
(`swarm97_theories_batch_p.md:85`):

> Kill t21 route on paper if completeness instance absent at pin or
> API mismatch for non-unit leading coeff after scaling.

**Verdict: KILL t21 Moonshot A as stated; PASS the corrected spec
freeze for Batch R (t04 T2/T3/T4 + restricted-shape Strassmann).**
Two clauses, decided separately:

1. *Completeness clause — NOT triggered (local tree).* The exact
   instance Weierstrass preparation needs is present:
   `instance : IsAdicComplete (maximalIdeal ℤ_[p]) ℤ_[p]`
   (`~/workspace/mathlib4/Mathlib/NumberTheory/Padics/PadicIntegers.lean:539`),
   plus `CompleteSpace ℤ_[p]` (`:189`) and `IsLocalRing ℤ_[p]`
   (`:506`). `PowerSeries.exists_isWeierstrassFactorization`
   (`Mathlib/RingTheory/PowerSeries/WeierstrassPreparation.lean`,
   section variable `[IsAdicComplete (IsLocalRing.maximalIdeal A) A]`)
   requires only `hg : g.map (IsLocalRing.residue A) ≠ 0` and yields
   `∃ f h, g.IsWeierstrassFactorization f h`, where the structure
   (`:651-654`) is `isDistinguishedAt : f.IsDistinguishedAt I`,
   `isUnit : IsUnit h`, `eq_mul : g = f * h`. So the API exists and
   its hypotheses are satisfiable for `A = ℤ_[p]`.
2. *API-mismatch clause — TRIGGERED, in stronger form than priced.*
   t21 A claims (`theories/t21.md:48-53`): scale min valuation to 0,
   "Then F mod p has order exactly e, F is Weierstrass divisor,
   F = unit * distinguished polynomial degree e. Roots in Z_p are
   roots of polynomial => <= e." This is false as stated. The
   distinguished degree is the order of `F mod p`, i.e. the *first*
   index `j0` attaining the minimum valuation, not the *last* such
   index `e` (Strassmann's `e(F)=max{m : v_p(c_m)=min}`, t04:88).
   Counterexample is t21's own first toy: `F = 1 + t` over `ℤ_[p]`
   has `e = 1`, `F mod p` order `j0 = 0`, distinguished factor `1`,
   unit factor `1 + t` (unit as formal series, constant term 1) —
   yet `F(-1) = 0`, one root in `ℤ_[p]`, so "roots ≤ distinguished
   degree" would certify ≤ 0. Root cause, twofold: (a) `j0 ≠ e`
   whenever an earlier coefficient also attains the minimum — the
   j0-trap already recorded at t04:18-19; (b) formal-series unit
   does not imply nonvanishing under evaluation: evaluation at
   `t ∈ ℤ_[p]` is not defined for arbitrary `ℤ_[p]⟦t⟧`, and where
   it is defined (restricted series, coefficients → 0), a formal
   unit can still vanish (`1 + t` at `t = -1`). Weierstrass
   preparation alone therefore does **not** discharge C2 in
   general; it discharges exactly the *distinguished-shape*
   subcase `j0 = e` (all `c_i ∈ pℤ_[p]` for `i < e`, `c_e` a unit
   after scaling), and even there the root bound needs an
   evaluability/restricted-series lemma: if `F = f·h` with `h` a
   unit *in the restricted ring* (or `h(x) ≠ 0` proved directly
   from `h ≡ unit mod maximal ideal` plus coefficient decay), then
   roots of `F` are roots of the degree-`e` polynomial `f`.
   The non-unit-leading-coeff-after-scaling worry is real but
   secondary: scaling by `p^{-V}` (`V = min v_p(c_m) > 0`) leaves
   `ℤ_[p]`; the scaled series must be constructed coefficientwise
   (each `c_m / p^V ∈ ℤ_[p]` by minimality) and root-preservation
   under scaling stated for evaluable series, not assumed.

Consequence: Batch R must not staff "StrassmannZp.lean 150–300 LOC
from Weierstrass preparation" (`swarm97:107-108`) as a general C2
discharge. Staff instead, in order: (i) t04 M4.1 hand division
(~400 LOC, t04:83-92) as the general gate — it handles `j0 < e`
by the quotient step `e(F1) ≤ e(F) - 1`; or (ii) the
distinguished-shape corollary of preparation (est. 150–300 LOC
still, but only after the evaluability lemma is priced — that
lemma is t21 Moonshot B territory, 600–1000 LOC, t21:66-77, and
must not be smuggled in free). Which disks actually satisfy
`j0 = e` is a per-disk certificate question (known-point disks
`c0 = 0`, `c1` unit: yes; zero-point disks: check `v_p(c0) > V`),
to be answered from Stage-1 exports in Batch Q/R, not assumed here.

## Ceiling / venue

P20 row ceiling, verbatim (`swarm97:85`): "Zero delta (Wall 2):
true-annihilator promotion (t04) + C2 discharge all t, p≥3 (t21).
Necessary for any Coleman closure."

- **Kind: INDIRECT (spec freeze), both venues; pays nothing alone.**
  `delta_paid=0` until a Batch R build composes and checks in-tree.
- **In-repo ceiling if Batch R lands the corrected spec:** C2 gate
  discharged for every disk whose certificate verifies the gate
  hypotheses (general M4.1: all t, p ≥ 3; distinguished-shape
  corollary: only `j0 = e` disks). This is necessary, not
  sufficient, for Coleman closure: B1/B2/C1 (t04:20,26) and the
  true-annihilator promotion remain owed. No delta (Wall 1) is
  touched; GRH/certify labels per curve unchanged.
- **LTS ceiling:** same mathematics, single-file budget is the
  binding constraint (t04:143-145: 2.8–3.8k LOC + witness data,
  30min/7GB). M4.1 at ~400 LOC with minimal imports fits the
  budget shape; importing all of
  `RingTheory/PowerSeries/WeierstrassPreparation.lean` (906 lines
  locally, plus closure) for the corollary must be closure-priced
  in Batch R before any LTS claim — BLOCKED here (no build).
  Ceiling quoted without venue is a sheet defect (P00 Field 10).

## Frozen gate specs for Batch R

### t04 T2 — Strassmann gate mutations (t04:125-127)

Standalone file, core Lean + minimal imports. Acceptance is
mutation-based; each mutation must be a *named* test with expected
outcome recorded before the build:

1. `F = 1 + z` **rejected** as a ≤0-root certificate
   (normalisation trap, t04:91-92). Note this is the same series
   that kills t21 A above: any gate accepting it with bound 0 is
   unsound; bound 1 via general M4.1 is the correct accept.
2. j0-trap **rejected**: `p = 3, e = 2, V = 1`, `a2` unit, tie at
   `c_3 = 3a_2` (t04:18-19) — a gate reading only `j0` (first
   minimum index) or stopping checks at `m = e` must not certify;
   finite checks run over `m ∈ (e, M_tail(V,p)]`,
   `M_tail = floor((p-1)/(p-2)·V) + 1` (t04:18), so for
   `p=3, V=1`: `M_tail = 3`, check `m = 3` included.
3. α0-unit **accepted with empty check range**: `e = 1, V = 0`
   (t04:17) certifies ≤1 root with no tail checks; the test must
   assert the check range is literally empty, not merely pass.

Plus, added by this sheet (the t21 kill): mutation 4 —
distinguished-shape corollary, if staffed, must **reject**
`F = 1 + t` (j0=0 ≠ e=1) and **accept** `F = t² + 3t` at p=3
(see toys below); a corollary accepting both is the unsound t21 A.

### t04 T3 — coefficient-match target (t04:128-129)

M4.2 coefficients `w(s)`, `ω_j` matched mod `3^k` exactly against
the Sage Stage-1 export for t8 (certify-backed, kernel 13 per
t04:128). Frozen target: exact match, no tolerance; mismatch at
any coefficient is FAIL, not a precision negotiation. In-tree
artefacts exist by name (`drafts/coleman_t8_p3_logD0_export_v2.json`,
`drafts/coleman_t8_vknown_basis_v1.json` — ls-verified this run,
contents not audited). BLOCKED exact: which export file + `k` +
coefficient range constitute the T3 target must be pinned by the
Batch R brief from `drafts/swarm97_coleman_t8_vknown_basis_spec.md`;
this sheet does not choose between v1/v2 exports by reputation
(P00 Field 0).

### t04 T4 — Cantor order m at p=3 (t04:130-131)

For t7/t8/C13 disk classes: compute Cantor order `m` of
`[P̃] − [P0]` in `J(F_3)`, record `v_3(m)` and required precision
`p^{v_3(m)+2}` (t04:112). Pre-registered fallback (P20 row,
verbatim): "3∤m c0 tie at p=3 ⇒ switch disk p=5 or price precision
lift" — read with t04:141-143 ("m divisible by 3 and c0 valuation
tie ⇒ switch disk prime to p=5 … or accept precision lift cost
explicitly"); the row's `3∤m` is taken as a typo for the t04
condition `3 | m`, flagged here rather than silently corrected in
the quote. BLOCKED exact: the computation itself (Batch Q/R;
no CAS run this sheet).

### t21 StrassmannZp toys (t21:54-59), corrected expectations

1. `F = 1 + t`: general gate bound **1** (root `t = -1`);
   distinguished-shape corollary must **reject** (j0 ≠ e).
   Original t21 expectation (bound via degree-`e` distinguished
   polynomial) is the killed claim — do not restore it.
2. `F = t² + 3t`, `p = 3`: coeffs `c0=0, c1=3, c2=1`, `V=0`,
   `e = 2`, `j0 = 2` (c0, c1 ∈ 3ℤ_[3]), distinguished shape
   holds; bound **2** (roots `0, -3`); tie trap: a purported
   `c_3` term with `v_3(c_3) = 0` would move `e` to 3 — mutation
   declaring `e = 2` for `F + t³` must **fail**.
3. Mutation, general: `F` with `e` misdeclared (either direction)
   must fail (t21:57). Misdeclared-low is the soundness mutation;
   misdeclared-high is the sharpness mutation; both named in R.

### Distinguished/order API + completeness grep (done, local tree)

- Order API: `(g.map (IsLocalRing.residue A)).order.toNat` is the
  distinguished degree throughout
  `WeierstrassPreparation.lean` (e.g. `IsWeierstrassDivisionAt`
  degree bound, `:117`; `IsWeierstrassDivisorAt` def `:171-172`:
  `IsUnit (coeff (g.map (Ideal.Quotient.mk I)).order.toNat g)`;
  `IsWeierstrassDivisor.of_map_ne_zero`, `:182-185`). There is no
  API naming Strassmann's `e` (last minimum index); Batch R must
  define it and prove `j0 ≤ e` with equality iff distinguished
  shape — that lemma is the formal content of this kill.
- Completeness: present, pointers in Verdict §1. The
  `IsAdicComplete (maximalIdeal ℤ_[p]) ℤ_[p]` instance is exactly
  the section hypothesis of `exists_isWeierstrassFactorization`,
  so no instance search gap is expected; Batch R still verifies
  by elaboration (EXIT + axioms), not by this grep.
- Absent (t21:19, reaffirmed): no Strassmann, Coleman, or formal
  group logarithm in Mathlib; everything C2 is new code either way.

## Pre-registered fallbacks (P20 row, verbatim, with owners)

> t04 fallbacks pre-registered: Abel trace M4.3 >~1.5k LOC or
> abstract divisor theory ⇒ hypothesis-isolated B2; Delta_r>0
> single-row exports ⇒ re-export full basis, do not weaken C1;
> 3∤m c0 tie at p=3 ⇒ switch disk p=5 or price precision lift.

(Third clause: see T4 typo flag above; substance per t04:141-143.)
None of these forks is taken by this sheet; each triggers only on
its stated Batch Q/R evidence. R4/cap/R6 forks untouched.

## BLOCKED exact (not run, by light scope)

- BLOCKED fetch-needed/run-needed: Lean build of any gate file
  (Batch R, serialized local / per-target GHA; EXIT:0 + standard
  axioms `propext, Classical.choice, Quot.sound` per P00 Field 4).
- BLOCKED: pin identity of `~/workspace/mathlib4` vs Mathlib
  `d13f23b7` / Lean v4.34.1 — verifying needs git, forbidden this
  run; greps above are local-tree evidence, auditors re-verify at
  P00 Field 5 before Batch R staffing. If the local tree is not
  at pin, Verdict §1 (completeness present) downgrades to BLOCKED,
  but Verdict §2 (t21 A unsound) stands — it is mathematics, not
  pin-dependent.
- BLOCKED: T3 export choice + `k`; T4 Cantor computation; per-disk
  `j0 = e` census from Stage-1 exports; import-closure LOC of
  WeierstrassPreparation for LTS pricing.

RESULT batchP_P20=1 verdict=KILL_t21A_PASS_corrected_spec delta_paid=0

Friction footer: the P20 row priced the t21 risk as "API mismatch
for non-unit leading coeff after scaling", but the actual failure
is upstream of the API — t21 A's "order exactly e" conflates first
and last minimum index (j0 vs e), the same trap t04 had already
recorded for the gate itself; the two theory files were never
cross-checked against each other. Rule: when two theories share a
named trap (j0), each new claim touching it must state its j0/e
behaviour explicitly, and the cheapest toy (`F = 1 + t`) gets run
on paper against every route before staffing. Secondary friction:
P20 row's `3∤m` vs t04's `3 | m` — quoted verbatim and flagged,
not silently fixed; rule: verbatim quotes carry typo flags inline.
Memory-tight respected: ls + bounded greps/seds on two theory
files and two Mathlib files, one write; no git/Lean/heavy/GHA/
download.
