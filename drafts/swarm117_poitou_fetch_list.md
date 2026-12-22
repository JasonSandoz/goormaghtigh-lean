# swarm117 lane13 — Poitou M1 exact fetch list + P1–P6 decisions owed

Date: 2026-12-21. Repo artefacts only; no web/Lean/GHA/git/CAS.
This file only. Inputs: `drafts/swarm117_poitou_lemma.md` (M1:
explicit-formula field `P ≤ A`, not the bridge),
`swarm116_poitou_ratify_prep.md`, `swarm112_delta_journal.md`,
`swarm110_bdf08_eq3.md`, `swarm110_miller_scope.md`,
`swarm109_hughes_lemma_verbatim.md`,
`swarm108_poitou_primary_fetch.md`. Pays nothing:
`delta_paid=0 poitou_owed=1 grh=1`; paid STRONG t9 only (1/11);
M1 + linkage pays at most WEAK `deltaClass ≤ B` at
t10/t11/t12/C13, never `=0`, never GRH removal.

## Correction to the swarm117 owed list (do not re-fetch)

swarm117 lists "Miller §§4–5" and "Hughes Lemma verbatim" as
still owed. In-repo they are already closed; only BDF08
journal text is a live fetch target:

- **Miller CLOSED** (`swarm110_miller_scope`): John C. Miller,
  Acta Arith. 164 (2014) 381–397, DOI 10.4064/aa164-4-4,
  §§4–5 read at pp.384–387. §4 p.384 quotes Poitou's formula
  at general signature (corroborates eq.(3) constants);
  §5 Lemma 5.1 is **totally real only** (`r1=n` baked into
  constants), Lemma 5.2 its GRH twin. Verdict: method
  precedent only at our `(1,t−1)`; no Miller constant,
  kernel, test function, or bound citable for M1. No fetch
  owed. (Caveat on file: formulas reconstructed from
  publisher text extraction, not verbatim.)
- **Hughes CLOSED** (`swarm109_hughes_lemma_verbatim`):
  Hexagon preprint 2612.01388v1 (2026-12-12, AI-assisted, not
  peer reviewed, not arXiv), §3 label `lem:ef` extracted from
  `main.tex`: `n=24, r1=2, d=11`, `−2` constant,
  `H = 24/sinh x + 2/(1+cosh x)`, pole `(4∫f)/11` in proof,
  f a specific step autocorrelation (support 75), internal
  cites BDF08 §5 eqs.(18),(20),(21) + Miller §§4–5 Lemma 5.1;
  eq.(3)/(16) not cited by Hughes. Only residual: Lemma
  number (inferred 3) and eq. numbers (ceiling inferred (2))
  unverified against rendered PDF — cosmetic, blocks nothing;
  fetch only if a page/number locator is ever quoted.
- **BDF08 preprint CLOSED modulo journal**
  (`swarm110_bdf08_eq3`): author preprint 2005-12-05 read;
  eq.(3)/(16)/(18)/(20) match repo constants (`c0=r1`, pole
  `4∫f`, `H=n/sinh x + r1/(1+cosh x)`, Thm 5.1 unconditional,
  zero-discard via eq.(18) not (19)); eq.(21) reconstruction
  only. Journal pp.1185–1187 spot-checked, match.

## Exact fetch targets (the whole live list)

One source: **[BDF08]** Belabas–Diaz y Diaz–Friedman, "Small
generators of the ideal class group", Math. Comp. 77 (2008),
no. 262, 1185–1197, DOI 10.1090/S0025-5718-07-02003-0 —
**journal pp.1188–1197, visual read from a legitimate copy**
(page images or verbatim anchors). Ruled out, do not retry:
AMS publisher PDF (HTTP 403, not bypassed) and document-host
OCR (ceiling p.1187). Exact journal page of each equation is
not in repo (all sit past p.1187) — record it at fetch, do
not guess it beforehand. Per item record: journal page,
verbatim form or "differs: …", checker, date.

1. **Eq.(3) + its F-hypotheses** (the paragraph(s) defining
   admissible `F`, and eq.(4) `Φ` definition if on the same
   spread): exact regularity — continuous + weighted BV of
   `F` and `(F(0)−F(x))/x` (exact weights/exponents), or
   C¹/C²/Schwartz? This is the single highest-value item:
   C² kills plateau-autocorrelation f (C¹) as-is →
   mollification + re-score, P6 reprices, t12 margin
   +2.183851 at risk; BV/C¹ → scored f passes. Term-by-term
   diff vs preprint/repo: pole `4δ_χ∫₀^∞ F(x)cosh(x/2)dx`,
   `F(0)[log|D_K| − nγ − n log(8π) − r1π/2]`, prime
   `−Σ (log Np)/Np^(m/2)·(χ(p)^m+χ(p)^(−m)) F(m log Np)`,
   archimedean `+r1∫(F(0)−F)/(2cosh(x/2))`,
   `+n∫(F(0)−F)/(2sinh(x/2))`, χ scope (unramified/general),
   zero-sum definition (ρ range, multiplicity, Re Φ vs Φ).
2. **§5 heading + Thm 5.1 + eq.(16)**: section title /
   unconditional label verbatim (vs Thm 1.1/2.1 GRH-conditional
   in §§1–2); f hypotheses (support `[0,log T]`, `f̂≥0`,
   `f(0)=1`, `F=f/cosh(x/2)` meets eq.(3)); eq.(16) constants
   `−n(γ+log 4π) − r1`, prime `4Σ log Np/(1+Np^m) f(m log Np)`,
   kernels `r1/(2cosh²(x/2))`, `n/sinh x`; confirm no pole
   term in (16) and no degree-`d`/split-prime/divide-by-`d`
   anywhere (pole/`d` is repo L-adaptation, must stay
   labelled as such in M1).
3. **Eqs.(18)–(21)** (proof of Thm 5.1; eq.(17) context line
   if needed to locate them): (18) `Re Φ(1+it)=f̂(t)≥0`
   incl. cosine-transform normalisation/factor-2 convention
   (OCR-unverified) + maximum-principle strip statement —
   this, not (19), is M1's zero-discard licence, must be
   unconditional in print; (19) confirm contradiction-context
   only (κ trivial on primes <T), not a free-standing
   inequality; (20) printed form with `4∫f`, `−r1`,
   `−n(γ+log 4π)`, `−4Σ log Np/(1+Np^m) f(m log Np)`,
   `r1/(1+cosh x)`-equivalent and `n/sinh x` kernels;
   **(21) visual read mandatory** — weakest item, unverified
   even as preprint-printed (reconstruction
   `Φ(ρ)=2∫₀^∞ f(x)cosh(x(ρ−1/2))/cosh(x/2)dx` from
   eq.(4)+(18), OCR cosh placement ambiguous); OCR text
   alone does not close (21).
4. **Bibliography entry for Poitou** as cited by BDF08 for
   eq.(3) (in pp.1188–1197 reference list; exact page not in
   repo): full citation verbatim. No repo citation exists;
   do not guess. Fetching Poitou's original itself is a
   separate, later decision — not on this list.

Closure alternatives (main's call, see below): A = the visual
read above; B = explicit waiver accepting preprint provenance
+ pp.1185–1187 spot-check, with citation wording "BDF08
author preprint 2005-12-05, journal version spot-checked
pp.1185–1187 only" wherever `c0`/pole/`H`/Thm 5.1 are quoted,
accepting the C²-repricing risk. Until A or B: journal eq.
numbers (3)/(16)/(18)–(21) are never quoted as
journal-verified; numbering identity 2005→2008 is assumed,
not checked (Hughes citing §5 (18)/(20)/(21) corroborates
existence/numbering only, not forms).

## P1–P6 ratification items main must decide

Absent as of swarm116/swarm117 (grep `drafts/swarm11*.md` +
STATUS: no ratification line). Main ratifies or overrides
**each** in one grep-able line; lane 2 (`PoitouLinkage.lean`,
statement-only) blocked until then. Recommended defaults
(swarm110 tier0 via swarm116), with override cost:

- **P1 target shape** — default: new separate
  `PoitouLinkage K B cert deltaClass` structure, fields
  LNK-K1..K3, D1..D5, R1..R2, W1..W6, F1..F4 + bridge lemma
  consuming it and `checkBDDFMargin cert = true`; frozen
  `PoitouBDDFHyp`/`PoitouBDDFCert.lean` untouched; no opaque
  Prop field unfolding to the conclusion. Override = whole
  shape redesign.
- **P2 cert bound tie** — default: LNK-D2 `cert.B = B`
  required field, `B` from table t10=5, t11=4, t12=2, C13=8
  (never kerDim slack); concrete certs must emit `cert.B`.
- **P3 degree** — default: `cert.d = 2^(B+1)` exactly
  (t12 d=8, t11 d=32, t10 d=64, C13 d=512); `L/K` a **chosen**
  elementary abelian 2-extension of degree exactly `d` from
  `B < deltaClass`, splitting S, real place, every witness
  prime (same `L`). Override reprices D3/D4, pole `1/d`, all
  margins — decide before writing, never during.
- **P4 S / delta_class definitions** — default: `S_fin`
  explicit `Finset Nat` rational bad primes per curve,
  always ∋ 2,3 (t12 ∋ 1677323 counted once; shard exclusion
  {2,3,131,1093} is not `S_fin`); `ClS = ClK/<S-prime
  classes>`, quotient map as data; `H_known` S-prime classes
  only, `cComp=0` as definition; `delta_class` Nat form
  `finrank (ZMod 2) (twoTorsion ClS) ≤ cComp + B`; ordinary
  not narrow class group, real place a splitting condition
  on `L` only.
- **P5 witness semantics** — default: `w.p = Ideal.absNorm 𝔭`;
  principal = `α ∈ 𝒪_K`, `(α) = 𝔭` as ideal identity
  (`alphaNorm = p` alone never "certified split"; splitting
  in `L` is LNK-W2, owed); sPaired `qN`: `β ∈ 𝒪_K`, integral
  `q`, `absNorm q = qN`, `(β)·q = 𝔭`, `[q] ∈ H_known` named
  field; `mult` = distinct prime ideals, disjoint, no double
  count; `w.m` matches `4·mult·log p/(p^m+1)`. Consequence
  main accepts: step-11 linkage is per-record existential
  data (148,992 records at t12); Tier-2 kernel α-identities
  vs Tier-1 labelled scorer field must be declared.
- **P6 f-route (b)** — default: `f_analytic` = plateau
  autocorrelation from cert `(M,g,h)` (`f(0)=1`, `f≥0`,
  `f̂≥0`, C¹ piecewise-quadratic); `fStepRat` cert-side lower
  bound only, owing domination L4, pole identity R2, Hughes
  bound R3(ii). Rejected: (a) `f_analytic=fStep`, (c)
  independent f. Override reprices before writing; journal
  eq.(3) demanding C² (fetch item 1) re-opens P6 regardless.

Same pass or explicitly deferred, also main-held:
(i) journal closure A (visual read pp.1188–1197) vs B
(explicit waiver) — and who owns the waiver risk, main vs
Jason, named in the line; (ii) structure `: Prop` vs
data-carrying shape (`witnessData` bundling; pick one, do
not mix); (iii) only then staff lane 2 + header-only fix to
`bddf_poitou_lemma.lean` (per-theorem GRH label, `c0=r1`,
eq.(18)-not-(19)). Template (swarm116, unfilled):

`P1-P6 ratified <date> per swarm110_poitou_tier0: P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown P6=route_b_plateau_fStep_lower_only; overrides: none/<list>; journal: A_visual_read/B_waiver_by_<main|Jason>; shape: Prop/data`

Jason owes nothing here; downstream only (not to be smuggled
into the line): Tier-1 named-theory fields as LTS basis,
step 10ii full formalisation vs 10i named lemma (default
10i), cap raises, R3 held.

RESULT swarm117_poitou_fetch_list fetch_live=BDF08_journal_pp1188-1197_visual_only items=eq3_F_regularity_C1C2BV,Thm5.1_eq16,eq18-21_eq21_visual,Poitou_bib_entry_via_BDF08 ruled_out=AMS403_retry,document_host_OCR_p1187_ceiling miller=CLOSED_swarm110_pp384-387_totally_real_only_method_precedent hughes=CLOSED_swarm109_S3_lem_ef_residual_PDF_numbering_cosmetic preprint=CLOSED_modulo_journal ratification_P1-P6=absent_main_must_ratify_or_override_each plus_journal_AB_plus_Prop_vs_data lane2_blocked delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: swarm117's owed list re-lists Miller/Hughes as
  owed although swarm109/110 closed them, because swarm117
  cited only swarm108+116 inputs; fetch lists double-count
  whenever a sheet's input set skips the closing lane.
  Rule: fetch/owed sheets grep `RESULT` lines for the named
  source across `drafts/swarm1*.md` before listing it owed,
  and mark closed items CLOSED-with-locator, not omitted.
- Trouble: exact journal page per equation is unknowable
  from repo (all past p.1187), so "exact fetch targets
  (pages/equations)" can only be exact at page-range +
  equation granularity pre-fetch. Rule: briefs ask for
  page-range/equation targets and require the fetcher to
  record per-equation pages; never let a lane invent them.
- Measure: ratification line (P1–P6 + journal A/B + shape)
  landed, then lane 2 staffed or journal fetch staffed with
  source access; 0 further Poitou prep/audit/fetch-list
  sheets before one lands.
