# swarm118 lane4 — Poitou: the ONE named lemma owed

Date: 2026-12-21. Write-early sheet, this file only. No Lean
check, no GHA, no git. Sources (existing drafts only):
`drafts/swarm117_poitou_lemma.md`,
`drafts/swarm117_poitou_corrected_check.md`,
`drafts/swarm95_poitou_lemma_spec.md`. State carried from
those sheets: BDDF numeric gate closes (margin > 0) at
t10/t11/t12/C13, but `delta_paid=0 poitou_owed=1 grh=1` at
all four; paid STRONG is t9 only (1/11). Nothing below pays
delta, removes GRH, or de-conditions cond2.

## The ONE named lemma: M1, explicit-formula bound `P ≤ A`

Not the bridge `delta_class_le_of_linkage`
(`link → checkBDDFMargin cert = true → deltaClass ≤ B`),
which is projection-only once its 26 named obligations
(K1–K3, D1–D5, R1–R2, W1–W6, F1–F4, F-dom, F-pole, M1/M2,
L5, R4) are fields. M1 is the single analytic theory field
inside that linkage (swarm95 name
`PoitouExplicitFormulaBound`; in-tree shape
`PoitouCeiling.ceiling`). M1 alone pays no delta; M1 +
ratified linkage + witness/quotient discharge pays WEAK
`deltaClass ≤ B` at the four fields together — never
`deltaClass = 0`, never cond2 de-conditioning, never GRH
removal. Only `delta_class = 0` would feed the Stoll
sigma / cond2 route; `delta_unit = 0` is already
established separately and is not re-proved here.

## Exact hypotheses / conclusion as transcribed

Per row, with `K` the stem field `Q[z]/(g_{2t}(z))`,
`g_{2t}(z) = z^(2t-1) + 4*(z^(2t-2)+...+1)`, degree
`n = 2t-1`, signature `(1,(n-1)/2)`, `r1 = 1`, exact
integer discriminant `d_K`; `Sfin` the explicit finite set
of rational bad primes (contains 2 and 3; at t12 contains
1677323, dropped from `W_REDUCED` and counted exactly once
via `W_S` — the shard exclusion set {2,3,131,1093} is not
`Sfin`); `ClK` the (ordinary, not narrow) ideal class
group, `ClS = ClK / <S-prime classes>` with the quotient
map part of the statement data; `Hknown` = S-prime classes
only, `cComp = 0` at all four rows (computed clgp trivial),
given by an explicit finite generating list of ideal
classes with representing ideals; `deltaClass =
finrank (ZMod 2) (twoTorsion ClS)` as a definition
equality in Nat form (not the bound `≤ cComp + B`);
`cert.B = B`, `cert.d = d = 2^(B+1)`; `cert.margin =
cert.W_cert_lb − cert.ceil_B` over exact rationals, with
`ceil_B` unfolding in Lean to the explicit-formula
threshold as a closed term in `n, d_K`, signature, `Sfin`,
`Hknown` data and `B` (an asserted equality to the scorer
value with no derivation is a labelled Tier-1 field, not
a proof). No opaque names: an uninterpreted `ceil` plus a
hypothesis `margin > 0 → deltaClass ≤ B` is circular and
rejected.

> **M1.** Assume `B < deltaClass`, so a **chosen**
> elementary abelian 2-extension `L/K` of degree exactly
> `d` exists, unramified at all finite and infinite
> places, splitting completely every prime above `Sfin`,
> the real place, and every certified witness prime ideal
> `𝔭` (same `L`, same ideals as W1/W3/W4; `w.p =
> Ideal.absNorm 𝔭`, `(α) = 𝔭`, `β/q` in `Hknown`,
> mult-disjoint, W2 splitting-in-`L` still owed as a
> statement-only Tier-2 witness obligation). Let
> `f = fAnalytic` be the plateau autocorrelation of the
> cert's `(M,g,h)` data (`f(x) = ∫G(t)G(t+x)dt/∫G²`,
> `f(0)=1`, `f ≥ 0`, `f̂ ≥ 0`, C¹ piecewise-quadratic;
> `fStepRat` is only the cert-side lower bound — route b,
> reopen if journal eq.(3) demands C², which would force
> mollification + re-score with the t12 margin at risk).
> Then, with `P` the candidate's full split-prime sum
> (summand coefficient shape `4·mult·log p/(p^m+1)` at
> `f(m·log p)`, `p = Ideal.absNorm 𝔭`; any different
> candidate sum needs the named M2 identification lemma)
> and `A` pinned, not free:
>
> `P ≤ A := log|D_K| − n·(γ + log 4π) − r1
>            + ∫₀^∞ (1 − f(x))·H(x) dx + 4·(∫₀^∞ f)/d`,
> `H(x) = n/sinh x + r1/(1 + cosh x)`, `r1 = 1`,
>
> i.e. `c0 = r1`, pole `= 4∫f/d`. Hypotheses matched
> field-by-field to the primary source: signature, f
> regularity/positivity actually owned (F3; strip
> positivity **not** owned), splitting strength verbatim
> (D5/W2), zeta/Gamma normalisation, `F = f/cosh(x/2)`
> substitution converted everywhere if the source is
> stated for `F` (F4). Any extra source hypothesis = new
> named field by amendment, never absorbed silently.
> Zero-discard (`Σ Re Φ(ρ) ≥ 0`) must be unconditional in
> the source (eq.(18) route, not eq.(19)); no GRH
> hypothesis in the type. Banned shapes: `P`/`A`/`f`/`ClS`
> free or unpinned, or M1 unfolding to
> `certWeightLower ≤ poitouCeilingUpper` / `deltaClass ≤ B`
> (circular).

Consumption (scale only, not part of M1): L5
`certWeightLower cert ≤ P`, M1 `P ≤ A`, R4
`A ≤ poitouCeilingUpper cert` contradict the checker's
strict margin `> 0`, giving WEAK `deltaClass ≤ B`. The
quotient accounting (ClS quotient by S-prime classes
inside `Hknown`; known generators account for exactly
`cComp` dimensions; quotient 2-rank to 2-torsion
dimension as a proved-or-named finite-abelian-group
identity) is a separate obligation, not absorbed into M1.
REDUCED alphas are principal-only witnesses
(sufficient-not-necessary): `W_cert_lb` is used only as a
lower bound; any step needing exact `W` is a defect.

| Row | n | B | d = 2^(B+1) | margin (banked, numeric only) |
|---|---|---|---|---|
| t10 | 19 | 5 | 64  | +9.544615 |
| t11 | 21 | 4 | 32  | +3.777349 |
| t12 | 23 | 2 | 8   | +2.183851 (tightest) |
| C13 | 25 | 8 | 512 | +8.647360 |

Honest `B` only (never kerDim-based slack). A proof at one
row instantiates no other row by analogy; per-row variation
is only the literal data (`Sfin`, `Hknown` gens, `cComp`,
`B`, cert). Unconditional fields t4, t5, C7, t6, t8 need
no instance.

## Lean statement skeleton (statement only, NOT checked)

Shape per swarm117 corrected check: separate
`PoitouLinkage` plus M1/M2, F-dom, F-pole, L5, R4 as
fields of (or named companions to) the linkage, frozen
cert untouched, single bundled witness existential (same
witnesses across W1..W6), `: Prop`. Names below are
placeholders for the definitions above; the logical shape
is binding. No `sorry`/`native_decide`/double-quote token
may appear in the carrying file; imports minimal, never
wholesale; tier and every theory field listed in the file
header; `#print axioms` banked with any future check
(main-only, serialized — this sheet authorises no check).

```lean
-- Tier declaration + theory-field list owed in header.
-- M1 is pinned P ≤ A (c0 = r1 = 1, pole 4∫f/d,
-- H = n/sinh x + r1/(1+cosh x)), never free, never
-- unfolding to deltaClass ≤ B.

structure PoitouM1 (curve : CurveData) (Sfin : Finset Nat)
    (Hknown : Subgroup (ClassGroup curve.K)) (B : Nat)
    (cert : BddfNumericCert curve Sfin Hknown B) : Prop where
  hS : Sfin = curve.SfinLiteral
  hH : Hknown = subgroupGeneratedBy curve.HknownGens
  hB : cert.B = B
  hd : cert.d = 2 ^ (B + 1)
  -- deltaClass is a definition equality, Nat form:
  -- deltaClass curve Sfin
  --   = finrank (ZMod 2) (twoTorsion (SClassGroup curve.K Sfin))
  hC : curve.cComp = 0
  m1 : B < deltaClass curve Sfin →
    ∃ L : ChosenUnramifiedExtension curve (2 ^ (B + 1)) Sfin cert,
      splitPrimeSum curve cert L ≤
        Real.log |curve.disc| - curve.n * (γ + Real.log (4 * π)) - 1
          + ∫ x in Set.Ioi 0, (1 - fAnalytic cert x) * H curve x
          + 4 * (∫ x in Set.Ioi 0, fAnalytic cert x) / (2 ^ (B + 1))
  -- H curve x = curve.n / Real.sinh x + 1 / (1 + Real.cosh x)
  -- splitPrimeSum summand shape 4 * mult * log p / (p ^ m + 1)
  --   at fAnalytic cert (m * log p), p = Ideal.absNorm 𝔭

theorem delta_class_le_of_bddf_margin
    (curve : CurveData) (Sfin : Finset Nat)
    (Hknown : Subgroup (ClassGroup curve.K)) (B : Nat)
    (cert : BddfNumericCert curve Sfin Hknown B)
    (link : PoitouLinkage curve Sfin Hknown B cert)
    -- link bundles K1-K3, D1-D5, R1-R2, W1-W6, F1-F4,
    -- F-dom, F-pole, M1 (above), M2, L5, R4, one
    -- existential, same witnesses across W1..W6
    (hMargin : 0 < cert.margin) :  -- strict; = 0 fails
    finrank (ZMod 2) (twoTorsion (SClassGroup curve.K Sfin)) ≤ B
```

The bridge theorem is projection/contradiction only
(L5 ∘ M1 ∘ R4 vs `hMargin`); all analytic content sits
in `m1`. If `m1`, the ceiling equality, alpha
verification, or the quotient identity is carried as an
unproved labelled field, the artefact is Tier 1
(repo-level only, not LTS-submittable); Tier-1-as-LTS-basis
is a Jason decision (D4), not an agent assumption.

## Still owed before M1 can be discharged

- Ratification paste: P1–P6 line **plus** its 3-sentence
  gloss (M1 pinning, same-witness clause, overrides scope)
  into STATUS + lane-2 header; line alone does not close
  F1/F5/F7. Overrides: none; journal and shape are
  separate axes.
- Journal closure: BDF08 (Belabas–Diaz y Diaz–Friedman,
  Math. Comp. 77 (2008) 1185–1197) pp.1188–1197 visual
  read from a legitimate copy (option A, pending) or
  explicit waiver with preprint provenance wording
  (option B). Until then cite author preprint 2005-12-05,
  journal spot-checked pp.1185–1187 only. Owed verbatim:
  eq.(3) F-regularity (C² would break plateau C¹),
  eqs.(16)/(18)–(21) + Thm 5.1, eq.(21) visual read (OCR
  alone does not close it), Miller §§4–5 signature scope
  at `(1,t−1)`, Hughes 2612.01388 Lemma verbatim
  (preprint anchor only, `r1=2` constant not ours),
  Poitou original via BDF08's own reference for eq.(3).
- Jason owes nothing in this lane; downstream only: D4
  Tier-1 LTS basis, named-lemma (10i, default) vs full
  explicit-formula formalisation (10ii), cap raises, R3
  held, R6 deferred unless Poitou dies.

RESULT swarm118_poitou_lemma lemma=M1_explicit_formula_P_le_A_not_bridge delta_le_B_WEAK_only rows=t10_B5_d64,t11_B4_d32,t12_B2_d8,C13_B8_d512 margins=+9.544615,+3.777349,+2.183851,+8.647360 skeleton=statement_only_unchecked delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: this is the third consecutive Poitou lemma sheet
  (swarm95 spec, swarm117 lemma, now swarm118) restating
  M1 because each swarm brief asks for it afresh; the
  statement has not changed, only the sheet number.
  Rule: briefs on a frozen statement point at the existing
  sheet and staff the next artefact (ratification paste,
  journal A, lane-2 statement file), not a re-transcription.
- Trouble: `P ≤ A` vs bridge ambiguity persists in brief
  wording ('the ONE named lemma'), inviting over/under-
  pricing. Rule: briefs name the field id (M1) and shape.
- Measure: ratification line + gloss pasted once, lane 2 +
  journal A staffed; 0 further Poitou lemma/spec sheets
  before one lands.
