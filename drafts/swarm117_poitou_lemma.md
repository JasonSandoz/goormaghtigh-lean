# swarm117 lane4 — the ONE Poitou/BDDF lemma owed (t10/t11/t12/C13)

Date: 2026-12-21. HEAD `acb792a`. Light only: this file only;
no Lean/GHA/git/CAS. Sources: `STATUS.md` headline (~12:15 PST),
`drafts/swarm108_poitou_primary_fetch.md`,
`drafts/swarm116_poitou_ratify_prep.md` (+ its named inputs
`swarm112_poitou_linkage_draft.md`, `swarm110_poitou_tier0.md`
as cited there). Pays nothing: `delta_paid=0 poitou_owed=1
grh=1` at all four fields; paid STRONG t9 only (1/11).

## Verdict: which "one named lemma"

STATUS: "Poitou primary fetch then discharge the one named
lemma (unlocks t10/t11/t12/C13 together)". That lemma is
**M1, the explicit-formula field `P ≤ A`** (swarm112 linkage
draft §4/§5.2: "M1 is the single explicit-formula theory
field"; swarm95 name `PoitouExplicitFormulaBound`; in-tree
shape `PoitouCeiling.ceiling` in `drafts/bddf_poitou_lemma.lean`).
It is **not** the bridge `delta_class_le_of_linkage`
(`link → checkBDDFMargin cert = true → deltaClass ≤ B`),
which is projection-only once its 26 named obligations
(K1–K3, D1–D5, R1–R2, W1–W6, F1–F4, F-dom, F-pole, M1/M2,
L5, R4) are fields. Conflating the two over-claims: M1 alone
pays no delta; M1 + ratified linkage + witness/quotient
discharge (steps 6–12) pays WEAK `deltaClass ≤ B` at the
four fields together, never `=0`, never cond2
de-conditioning, never GRH removal.

## Exact statement needed (M1, per field; template binding)

For each row below, with `K` the stem field (signature
`(1,(n-1)/2)`, `r1=1`), `Sfin` its explicit rational bad
primes (contains 2, 3; t12 contains 1677323 counted once),
`ClS = ClK / <S-prime classes>` (ordinary, not narrow),
`Hknown` = S-prime classes only (`cComp=0`),
`deltaClass = finrank (ZMod 2) (twoTorsion ClS)` (equality,
Nat form), `cert.B = B`, `cert.d = d = 2^(B+1)`:

> **M1.** Assume `B < deltaClass`, so a **chosen** elementary
> abelian 2-extension `L/K` of degree exactly `d` exists,
> unramified at all finite and infinite places, splitting
> completely every prime above `Sfin`, the real place, and
> every certified witness prime ideal `𝔭` (same `L`, same
> ideals as W1/W3/W4). Let `f = fAnalytic` be the plateau
> autocorrelation of the cert's `(M,g,h)` data
> (`f(x)=∫G(t)G(t+x)dt/∫G²`, `f(0)=1`, `f≥0`, `f̂≥0`, C¹
> piecewise-quadratic; `fStepRat` is only the cert-side lower
> bound). Then, with `P` the candidate's full split-prime
> sum (summand coefficient shape `4·mult·log p/(p^m+1)` at
> `f(m·log p)`, `p = Ideal.absNorm 𝔭`; any different
> candidate sum needs the named M2 identification lemma) and
> `A` pinned, not free:
>
> `P ≤ A := log|D_K| − n·(γ + log 4π) − r1
>            + ∫₀^∞ (1 − f(x))·H(x) dx + 4·(∫₀^∞ f)/d`,
> `H(x) = n/sinh x + r1/(1 + cosh x)`, `r1 = 1`
>
> i.e. `c0 = r1`, pole `= 4∫f/d`. Hypotheses matched
> field-by-field to the primary source: signature, f
> regularity/positivity actually owned (F3; strip positivity
> **not** owned), splitting strength verbatim (D5/W2),
> zeta/Gamma normalisation, `F = f/cosh(x/2)` substitution
> converted everywhere if the source is stated for `F` (F4).
> Any extra source hypothesis = new named field by
> amendment, never absorbed silently. Zero-discard
> (`Σ Re Φ(ρ) ≥ 0`) must be unconditional in the source
> (eq.(18) route, not eq.(19)); no GRH hypothesis in the
> type. Banned shapes: `P`/`A`/`f`/`ClS` free or unpinned,
> or M1 unfolding to `certWeightLower ≤ poitouCeilingUpper`
> / `deltaClass ≤ B` (circular, swarm112 §5.2).

Consumption (for scale, not part of M1): L5
`certWeightLower cert ≤ P`, M1 `P ≤ A`, R4
`A ≤ poitouCeilingUpper cert` contradict the checker's
strict margin `>0`, giving WEAK `deltaClass ≤ B`.

| Row | n | B | d=2^(B+1) | margin (banked, numeric only) |
|---|---|---|---|---|
| t10 | 19 | 5 | 64 | +9.544615 |
| t11 | 21 | 4 | 32 | +3.777349 |
| t12 | 23 | 2 | 8 | +2.183851 (tightest) |
| C13 | 25 | 8 | 512 | +8.647360 |

## Primary-source equations still owed

Naming (swarm108, verified): "BDDF" = **[BDF08]** Belabas–
Diaz y Diaz–Friedman, Math. Comp. 77 (2008) 1185–1197, DOI
10.1090/S0025-5718-07-02003-0; Miller = John C. Miller, Acta
Arith. 164 (2014) 381–397, DOI 10.4064/aa164-4-4; Hughes
2612.01388 is a Hexagon preprint (2026-12-12, AI-assisted,
not peer reviewed), **not arXiv**. swarm116 updates swarm108:
BDF08 author preprint (2005-12-05) read + journal
pp.1185–1187 spot-checked (match); **journal pp.1188–1197
UNVERIFIED** (AMS PDF 403, not bypassed; document-host OCR
ceiling p.1187; re-fetching those two sources ruled out).
Until closure cite "BDF08 author preprint 2005-12-05, journal
spot-checked pp.1185–1187 only"; `c0=r1`, pole `4∫f`, `H`,
Thm 5.1 unconditional are preprint-pinned modulo journal.

Still owed, verbatim with page/eq. locators:

1. **BDF08 eq.(3)** (journal): exact F-regularity hypotheses
   — continuous + weighted BV of `F` and `(F(0)−F(x))/x`, or
   C¹/C²/Schwartz? If C², plateau-autocorr (C¹) fails:
   mollification + re-score owed, P6 reprices, t12 margin at
   risk. Term-by-term diff vs repo transcription: pole
   coefficient `4∫₀^∞ F(x)cosh(x/2)dx`, `+log|D|`, `−nγ`,
   `−n log(8π)`, `−r1π/2`, prime coefficient
   `−2Σ log(Np)/Np^(m/2) F(m log Np)`, archimedean kernels
   `+r1∫(1−F)/(2cosh(x/2))`, `+n∫(1−F)/(2sinh(x/2))`,
   trivial-χ specialisation, Φ/zero-sum definition.
2. **BDF08 eqs.(16)/(18)–(21) + Thm 5.1 §5** (journal):
   numbering/constants/printed form; autocorrelation class
   for `f`, Fourier nonnegativity + strip width, licence for
   `F=f/cosh(x/2)`, eq.(20) printed with `−r1` +
   `r1/(1+cosh x)` + `n/sinh x` + `−n(γ+log 4π)` or not;
   Thm 5.1 unconditional vs small-generators GRH-conditional
   label split. **Eq.(21) weakest**: unverified even as
   preprint-printed (reconstruction from eq.(4)+(18), OCR
   cosh placement ambiguous) — visual read required, OCR
   alone does not close it.
3. **Miller §§4–5**: exact putative-`L/K` statement (degree
   `d`, split primes, divide by `d`); signature scope —
   title says totally real, so applicability at `(1,t−1)`
   must be checked, not assumed (else Miller = method
   precedent only, BDF08 general signature carries our case);
   test-function class vs BDF08 (18)–(19); any constant
   differing from the `A` above.
4. **Hughes Lemma verbatim**: `n=24, r1=2, d=11`
   specialisation, `−2` constant, `H = 24/sinh x +
   2/(1+cosh x)`, pole `(4∫f)/11`, f hypotheses, and which
   BDF08/Miller equations Hughes cites (pins repo eq.
   numbers secondarily). Preprint anchor only.
5. **Poitou original**: no repo citation exists; get it from
   BDF08's own reference for eq.(3), do not guess.

## Gates before M1 can be stated/discharged in Lean

- Main ratifies/overrides P1–P6 in one grep-able line
  (swarm116 template; absent as of swarm116) + journal
  closure A (visual read pp.1188–1197 from a legitimate
  copy) or B (explicit waiver, preprint provenance wording)
  + `: Prop` vs data-carrying shape. Lane 2
  (`PoitouLinkage.lean`, statement-only) blocked until then;
  P3/P6 overrides reprice before writing, never during.
- Jason owes nothing in this lane; downstream only: Tier-1
  named-theory fields as LTS basis (D4), step 10ii full
  explicit-formula formalisation vs 10i named lemma
  (default 10i), cap raises, R3 held. R6 deferred unless
  Poitou dies.

RESULT swarm117_poitou_lemma lemma=M1_explicit_formula_P_le_A_not_bridge delta_le_B_WEAK_only rows=t10_B5_d64,t11_B4_d32,t12_B2_d8,C13_B8_d512 margins=+9.544615,+3.777349,+2.183851,+8.647360 equations_owed=BDF08_journal_eq3_regularity,eq16_18-21_Thm5.1,eq21_visual,Miller_s4-5_signature,Hughes_lemma_verbatim,Poitou_original_via_BDF08_ref journal_pp1188-1197_UNVERIFIED ratification_P1-P6_absent delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: STATUS "the one named lemma" is ambiguous between
  M1 (`P≤A`, the analytic debt) and the bridge
  (`deltaClass≤B`, projection); the two have opposite proof
  costs, so the phrase invites both over- and under-pricing.
  Rule: STATUS/next-step lines name the field id (M1) and
  its statement shape, never "the lemma" alone.
- Trouble: swarm108 fetch sheet is partly superseded by
  swarm116 (preprint read, journal spot-check) but neither
  sheet carries a superseded-by banner, so eq. owed lists
  double-count. Rule: primary-source sheets get a dated
  "updated by" line when a later sheet changes fetch status.
- Measure: P1–P6 ratification line + journal A/B recorded,
  then lane 2 staffed; 0 further Poitou prep/audit sheets
  before one lands (per swarm116).
