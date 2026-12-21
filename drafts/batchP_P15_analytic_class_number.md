# Batch P P15 — Analytic class number (t24 E + paper thresholds for A/B/C)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run
(BLOCKED exact per brief); no numeric run here — all numbers below are
pre-registered Batch Q thresholds, not results. `delta_paid=0`,
closes=0, GRH/certify labels unchanged. Sources:
`drafts/swarm97_theories_batch_p.md` P15 row; `drafts/theories/t24.md`
(A §3 lines 73–108, B 110–125, C 127–149, E 166–177, gates §4);
`drafts/batchP_P00_comparator.md` template. External analytic claims
(Louboutin, Garcia–Lee, Stark floors) are **leads** until Q quotes
them with constants; the Mathlib interface below is in-tree evidence.

## Verdict

Kill criterion, quoted verbatim from the P15 row:

> Kill E if interface absent at pin or regulator mismatch. Q kills
> pre-registered: A if extrapolated X>10^12 or tail pricing fails
> t9/t12; B if h_K bound ratio >2^{B+1} at t12 (need <8); C if census
> product at B0≤10^8 does not separate.

**Verdict: PASS (E survives to Batch R; A/B/C survive only as
pre-registered Q kills, unpriced).** Neither E clause triggers:
the residue interface is present in the Mathlib checkout recorded
in-tree as pin `d13f23b7` (evidence below), and the regulator
definition matches the standard determinant normalisation on paper.
PASS is never delta payment (P00 Field 10); A/B/C get no PASS here —
their clauses are numeric and Batch P forbids the run.

## Ceiling / venue

**PAY strong form, in-repo only, low prior; LTS 0 direct.**
If a κ_K interval is ever tight, `h_K = κ_K·√|D_K|/(2^{r2}π^{r2}R_K)`
(t24:14,76) with computed R_K pins h_K itself, hence
`h_K < 2^{B+1}` forces `dim Cl/2Cl ≤ B` — delta_class paid in strong
form, independent of BDDF/Poitou M1/M3/M4 (t24:106–108). Prior is
poor: Euler tail is Mertens-slow, X plausibly astronomical
(swarm97 P15 ceiling; t24:84–89). E alone is INDIRECT packaging:
a checked `h_K·R_K = κ_K·√|D_K|/(2π)^{r2}` interface (t24:168–172)
that a future interval plugs into; it pays nothing alone.
LTS: 0 direct for A/B/C (numeric certificate + regulator-index +
Lean consumption all still owed, t24:192–193) and for E until
DedekindZeta.lean import closure vs single-file rules is priced
(t24:176–177) — not priced here. `delta_paid` stays 0.

## E audit (P00 fields, evidence-filled)

0. **Evidence rule.** Inventory: swarm97 P15 row; t24 (above);
   P00 template; greps/reads of `~/workspace/mathlib4/Mathlib/
   NumberTheory/NumberField/DedekindZeta.lean` and
   `.../Units/Regulator.lean`; pin records
   `drafts/check_env_plan.md:16` + `drafts/gatecert3_check_plan.md:66`.
   No external file read, no fetch.
1. **Statement identity.** Present at the recorded pin checkout:
   `NumberField.dedekindZeta` (DedekindZeta.lean:49, LSeries of
   ideal-count coefficients), `dedekindZeta_residue` (:56–58)
   `= (2^nrRealPlaces · (2π)^nrComplexPlaces · regulator ·
   classNumber)/(torsionOrder · √|discr|)`, and
   `tendsto_sub_one_mul_dedekindZeta_nhdsGT` (:77–78):
   `(s−1)·ζ_K(s) → residue` as `s→1⁺` over ℝ. This is exactly
   t24's κ_K (t24:11–14) with r1=1, w=2 specialisation owed at
   instantiation, not in the interface. Known gaps, unchanged
   (t24:40–43): no Euler product / explicit tail, no analytic
   continuation or functional equation, no explicit error terms —
   so E gives the identity, never the interval.
2. **Quantifier/hypotheses.** `variable (K) [Field K] [NumberField K]`
   (DedekindZeta.lean:35); no hidden GRH/class-number/signature
   hypothesis in the three signatures above. Coverage: K_t and
   (for C) L both instantiate as number fields; disc formula,
   r1=1, w=2 are our instantiation obligations (Batch R), as is
   `classNumber`/`discr` identification with our h_K/|D_K|.
3. **Non-vacuity/traps.** Residue is proved positive
   (`dedekindZeta_residue_pos`, :65) — not a vacuous/zero
   definition. Named traps for R: (a) real-limit residue vs
   complex residue — same value, but any Euler-product tail
   argument must bridge from Re s>1 product to this limit, gap
   2.1(a); (b) normalisation factors `2^{r1}`, `√n`, `w`
   (t24:184–186) — pinned numerically against t9 in Q, below;
   (c) `torsionOrder` vs w_K=2 must be discharged, not assumed.
4. **Axioms.** BLOCKED run-needed: no `#print axioms` run (no-Lean
   brief). Whitelist propext/Classical.choice/Quot.sound applies
   at Batch R instantiation; no axioms claim made here.
5. **Pin diff.** Toolchain file in checkout reads
   `leanprover/lean4:v4.34.1` (matches ours). Checkout identity as
   Mathlib `d13f23b7` rests on in-tree records
   (check_env_plan.md:16, gatecert3_check_plan.md:66); HEAD
   re-verification is BLOCKED exact (no-git brief) — R must
   re-verify rev before building on this PASS. Note t24's source
   link was a different rev (a3a10db, t24:45); the interface's
   presence here is established by the local grep, not that link.
6. **Licence/credit.** DedekindZeta.lean:2–4: Copyright 2025
   Xavier Roblot, Apache 2.0. Mathlib-internal use; credit stands.
7. **Closure size.** BLOCKED (not counted; light scope).
   Imports at DedekindZeta.lean:8–10 include
   `NumberField.Ideal.Asymptotics` — closure is plausibly large;
   LTS single-file extractability unpriced (see Ceiling).
8. **Comparator.** N/A — Mathlib-internal interface, no
   challenge/solution split. P00 reminder stands: kernel accept
   of the residue theorem ≠ our instantiation means h_K·R_K
   (Fields 1–3 + t9 normalisation pin are that audit).
9. **Kill criterion applied (E).** Interface absent at pin: not
   triggered (Field 1 pointers; pin caveat Field 5). Regulator
   mismatch: not triggered on paper — `regulator :=
   ZLattice.covolume (unitLattice K)` (Regulator.lean:266), with
   `regulator_eq_det` (:303–307): `|det(mult w · log w(u_i))|`
   over all infinite places but one, fundSystem units — the
   standard regulator determinant, mult-weighted (complex places
   count 2). This is the normalisation the class number formula
   consumes; whether PARI `reg` numbers in our logs use the same
   convention is a numeric check, pre-registered for Q below,
   not assumed. A/B/C clauses: pre-registered, next section.
10. **Ceiling + venue.** Above: PAY-possible in-repo (A/B/C),
    INDIRECT (E), LTS 0 direct. Verdict PASS to Q/R.
11. **Sign-off.** No field filled by reputation; entries are
    pointers, verbatim signatures, or BLOCKED.

## Pre-registered Batch Q thresholds (exact; no run here)

Shared inputs Q must print first (t24 §4 gates): B_t table
(t9=2, t12=2, t14=5, t15=7, t16=8, t17=7, t18=4, C19=9; t24:5);
computed h_K odd part per t — **if h_computed ≥ 2^{B+1} via odd
factor at some t, the size argument is dead at that t** (residue
cannot separate the 2-part, t24:181–183) and A/B stop there.
κ_true from hR ground truth (t9: h=2, certify=1; t12: computed
clgp=1, R≈8.8947716976483e13 lead, t24:49–51) via
`drafts/delta_hR_residue.py` (exists in-tree; t9 hR ratio 1.002
lead). Regulator normalisation pin: Mathlib-convention R vs PARI
`reg` at t9 must agree to ratio 1 within printed numeric
tolerance; any ratio ≠1 must be named as an explicit factor
(2^{r1}/√n/w candidates, t24:184–186) or E's instantiation is
blocked until explained. Heuristic Mertens tails are evidence,
never certificate (t24:187–188); Garcia–Lee constants quoted
with (n, log|D|) dependence, never O(1).

- **A (residue interval).** Q computes at t9 and t12: κ_true,
  Euler partial κ_partial(X) at X=2e6 from existing splitting
  census (t12: 148,992 degree-1 primes lead, t24:52–54),
  `log(κ_true/κ_partial)` tail, decay rate vs Garcia–Lee bound.
  **Kill A if** extrapolated X for κ factor <2 exceeds 10^12
  (swarm97 clause), or required log X exceeds witness B0=2e6 by
  >10× with no reuse (t24:88–89), or the *certified* Garcia–Lee
  tail bound (not heuristic) cannot certify κ factor
  `< 2^{B+1}/h_computed` at t9/t12 — at B=2 that is factor <4
  at t9 (h=2) and <8 at t12 (h=1); separating h=1 from h≥8
  needs factor <8/5 (t24:86–88). Garcia–Lee Mertens pricing
  then extends to t14–t19: print (n, log|D_K|), certified κ
  factor, and X needed for factor 2 per t; **kill A at any t
  where X_needed > 10^12 or certified factor ≥ 2^{B_t+1}/
  h_computed(t)**. Ideal-counting (A(ii)) and Friedman/Hecke
  (A(iii)) variants inherit the same factor thresholds; A(iii)
  is Poitou M2 in disguise and must not be staffed as a shortcut
  (t24:95–101).
- **B (sharpened Louboutin).** Q prints κ_true vs Louboutin bound
  `(e·log|D_K|/(2(n−1)))^{n−1}` (t24:16) at t9 and t12, with and
  without exact small-prime Π_K factor to B0=2e6. **Kill B if**
  `κ_bound/κ_true > 2^{B+1}` at t12, i.e. ratio ≥8 (B=2; need
  κ_bound < 8·κ_true since h=1, t24:118–120); t9 calibration
  ratio printed beside it (bound alone never quoted, t24
  friction rule). Prior: dead — bound ~e^42 at t12 vs κ_true
  presumably O(1)–O(100) (t24:122–124, lead). Exact-Euler-factor
  variants are A(i) restated, not a B revival (t24:124–125).
- **C (Brauer–Siegel L/K).** Q prints, per t in {t12, t14, t15,
  t16, t17} (t17 expected dead, BDDF deficit 36.3 lead,
  t24:144–145; live cases t14–t16): d=2^{B_t+1} (8, 64, 256,
  512, 256), `log(κ_L/κ_K)` implied by split-prime census
  product to B0, Stark/Garcia–Lee floor for the L(1,χ) product
  with explicit constants and exceptional-zero case split
  stated (t24:132–135,189–191), and tail uncertainty.
  **Kill C if** census product at feasible B0≤10^8 does not
  exceed the floor by margin > tail uncertainty (swarm97:
  "does not separate"). Even if alive, C shares debts: Euler
  product of dedekindZeta (gap 2.1(a)) + existence of L (M1
  CFT) — cross-check value only, not a shortcut (t24:146–149).
- **E (Batch R gate, for completeness).** Statement-only Lean
  file, minimal imports, serialized check; kill at R if pin rev
  re-verification fails, axioms exceed whitelist, or t9
  normalisation pin above fails. Closure LOC counted then;
  LTS verdict only from that count.

RESULT batchP_P15=1 verdict=PASS delta_paid=0

Friction footer: the row's grep target (Mathlib at pin) is not in
the repo tree — no `.lake/packages/mathlib` under
goormaghtigh-lean; the pin checkout lives at `~/workspace/mathlib4`
and is identified as `d13f23b7` only by in-tree plan records, with
HEAD re-verification BLOCKED by the no-git brief. Rule: Batch P
rows grepping "at pin" should name the checkout path and accept
record-based pin identity, or explicitly authorise the one-line
rev check; otherwise every such row carries the same Field-5
caveat. Second friction: t24 prices A/B/C against h_computed and
κ_true values that are leads in prose (R_t12, census counts, hR
ratio) — Q's first print must re-derive them from logs/census
before any threshold comparison, or the kills compare against
unverified inputs. Memory-tight respected: bounded greps/reads of
queue, t24, P00, two Mathlib files; one write; no
git/Lean/heavy/GHA/download, no numeric run.
