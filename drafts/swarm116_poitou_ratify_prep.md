# swarm116 lane 1 — Poitou P1–P6 ratification prep (audit, not ratification)

Date: 2026-12-21. Light read-only audit of
`drafts/swarm116_next_critical.md` lane 1 and its named inputs
(`swarm110_poitou_tier0.md`, `swarm112_delta_next.md`,
`swarm112_delta_journal.md`, `swarm112_poitou_linkage_draft.md` §0).
This file is the only write; no git/Lean/GHA/dispatch/CAS.
**Nothing here ratifies anything.** Grep of `drafts/swarm11*.md` +
`STATUS.md` this run: no P1–P6 ratification line exists.
Ceiling unchanged: t10/t11/t12/C13 numeric-only (margins
+9.544615/+3.777349/+2.183851/+8.647360, scorer 4/4),
`delta_paid=0 poitou_owed=1 grh=1`; paid STRONG t9 only (1/11);
WEAK only (`delta_class <= B`, never `=0`, never cond2
de-conditioning, never GRH removal). Lane 2 (`PoitouLinkage.lean`)
must not start until the ratification line below is filled by main.

## P1–P6 recommended decisions (swarm110_poitou_tier0, unratified)

- **P1 target shape:** new separate `PoitouLinkage K B cert
  deltaClass` structure carrying LNK-K1..K3, D1..D5, R1..R2,
  W1..W6, F1..F4 as named fields + bridge lemma consuming it and
  `checkBDDFMargin cert = true`; do **not** edit frozen
  `PoitouBDDFHyp`/`PoitouBDDFCert.lean`; no opaque Prop field
  unfolding to the conclusion. Override cost: whole shape redesign,
  swarm98/99 line refs stale.
- **P2 cert bound tie:** LNK-D2 `cert.B = B` is a required field,
  `B` from the honest table (t10 5, t11 4, t12 2, C13 8; never
  kerDim slack). `cert.B` is currently unused in the cert file;
  without the equality cert and Prop can quote different bounds.
  Concrete-cert production must emit `cert.B` from the table.
- **P3 degree:** `cert.d = 2^(B+1)` exactly per field (t12 d=8,
  t11 d=32, t10 d=64, C13 d=512 — all banked margins already use
  this); `L/K` is a **chosen** elementary abelian 2-extension of
  degree exactly `d` (quotient obtained from `B < deltaClass`),
  not the full degree-`2^deltaClass` extension, splitting S, the
  real place, and every witness prime (same `L`). Override
  reprices D3/D4, pole term (`1/d`), and all margins — t12
  +2.183851 dies for `d` smaller by factor ≳2 at pole scale.
- **P4 S / delta_class definitions:** `S_fin` = explicit `Finset
  Nat` of rational bad primes per curve, always containing 2 and
  3 (t12 must contain 1677323 counted once via W_S; shard
  exclusion set {2,3,131,1093} is not `S_fin`); `ClS = ClK /
  <S-prime classes>` with quotient map as data; `H_known` =
  S-prime classes only at t10/t11/t12/C13 (`cComp = 0`, trivial
  computed clgp, as definition not hypothesis); `delta_class`
  Nat form only (`finrank (ZMod 2) (twoTorsion ClS) <= cComp +
  B`, no Int subtraction/opaque ceil); real place (r1=1) is a
  splitting condition on `L` only — ordinary, not narrow, class
  group; a=0 real-split fallback pricing stays Tier 2 step 6
  (all four margins >1 survive it numerically). Rejected: S as
  prime ideals, narrow class group, dyadic places excluded.
- **P5 witness semantics:** `w.p = Ideal.absNorm 𝔭` (ideal norm,
  not rational prime below); principal = `α ∈ 𝒪_K` with ideal
  identity `(α) = 𝔭` (checker `alphaNorm = p` alone never quoted
  as "certified split"; splitting in `L` is LNK-W2, owed);
  sPaired `qN` = `β ∈ 𝒪_K`, integral ideal `q`, `absNorm q =
  qN`, `(β) * q = 𝔭`, with `[q] ∈ H_known` as a named field so
  `[𝔭]` dies in ClS / splits under the same `L`; `mult` =
  distinct prime ideals represented, entries disjoint, no double
  count; `w.m` = explicit-formula exponent matching
  `4 * mult * log p / (p^m + 1)` shape. Consequence: step-11
  witness linkage is per-record existential data (148,992
  records at t12); Tier-2 kernel α-identities vs Tier-1 labelled
  scorer field must be declared.
- **P6 f-route (b):** `f_analytic` = plateau autocorrelation from
  the same `(M, g, h)` data (`f(x) = ∫G(t)G(t+x)dt / ∫G²`,
  f(0)=1, f ≥ 0, f̂ ≥ 0, C1 piecewise-quadratic — the scored f);
  `fStep`/`fStepRat` is only the cert-side lower-bound device,
  owing domination (L4), pole identity `4∫f/d = 2h(Σg)²/(d·R0)`
  (R2), Hughes bound for `f_analytic` (R3(ii)). Rejected: (a)
  `f_analytic = fStep` (C0; needs eq.(3) admissibility + margin
  re-derivation, neither true), (c) independent f (uncharged
  dominations t12 cannot afford). Tier 0 step 3 f-regularity is
  banked modulo journal eq.(3) wording; if journal eq.(3)
  demands C², route (b) re-opens before Lean spend.

## BDF08 journal gap (Tier 0 step 2, pp.1188–1197)

BDF08 = Math. Comp. 77 (2008), no. 262, 1185–1197. Read so far:
author preprint 2005-12-05 (equations OCR-reconstructed,
cross-checked internally) + journal copy pp.1185–1187 only via
document-host OCR (title/authors/abstract, received 2005-12-05,
Thm 1.1, eq.(2) constants 2.468n+1.832r1 / 1.9n+.785r1, §2
sketch — no discrepancy); AMS publisher PDF returned HTTP 403,
not retried/bypassed; no journal PDF/text in repo. Still
**journal-UNVERIFIED**, all past p.1187:

- eq.(3): exact F-regularity hypotheses — open question is
  whether it requires more than F continuous + weighted BV of F
  and `(F(0)−F(x))/x`, in particular C¹ or C². If C²/Schwartz,
  plateau-autocorr (C¹) fails as-is: mollification + re-score
  owed, margins move (reprices P6). If BV/C¹, scored f passes.
- eq.(16)/(20) + Thm 5.1 (§5): numbering, constants, printed
  form, unconditional label unchecked. Preprint pins `c0 = r1`,
  pole `= 4∫f`, `H = n/sinh + r1/(1+cosh)`, Thm 5.1
  unconditional, zero-discard via eq.(18) not (19) are
  primary-pinned **modulo journal check** only.
- eq.(21): weakest — unverified even as preprint-printed
  (reconstruction forced by eq.(4)+(18), OCR cosh placement
  ambiguous); Hughes citing "eq.(21)" corroborates numbering
  existence, not form. OCR alone does not close it; visual read
  required.

Citation discipline until closure: "BDF08 author preprint
2005-12-05, journal version spot-checked pp.1185–1187 only"
wherever c0/pole/H/Thm 5.1 are quoted; do not quote journal
eq. numbers as journal-verified; stale `bddf_poitou_lemma.lean`
header fix (per-theorem GRH label, c0=r1, eq.(18)-not-(19))
owed in the lane-2 pass. Gap does not block the statement-only
linkage file (F-fields named/owed) but blocks quoting journal
forms, step 8/9 pricing if eq.(3) demands C², any
mollification/re-score decision, and label flips. Re-fetching
the same AMS/document-host sources is ruled out (403 / p.1187
ceiling, two attempts).

## What main must ratify (one recorded line; blocks lane 2)

Main ratifies or overrides **each** of P1–P6 in one grep-able
line (in `drafts/swarm11*` or STATUS), e.g. fill-in template —
not filled here:

`P1-P6 ratified <date> per swarm110_poitou_tier0: P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown P6=route_b_plateau_fStep_lower_only; overrides: none/<list>`

Overrides to P3 or P6 reprice lane 2 before it is written,
never during; P1 override redesigns the whole shape. Also
main-held, same pass or explicitly deferred: (i) journal
closure choice — A: visual read of pp.1188–1197 from a
legitimate copy (eq.(3) regularity verbatim, eq.(16)/(20)
constants, eq.(21) form, §5/Thm 5.1 label; page images or
verbatim anchors), or B: explicit waiver accepting preprint
provenance + pp.1185–1187 spot-check with the citation wording
above; (ii) structure `: Prop` vs data-carrying shape
(linkage draft §3.2 — `witnessData` bundling; record choice,
do not mix); (iii) only then staff lane 2 (~200–280-line
statement-only `drafts/PoitouLinkage.lean`, abstract `ClS`, no
`SClassGroup` definition, WEAK only) + header-only fix to
`bddf_poitou_lemma.lean`, then serialized/GHA check dispatched
by main on `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
with RESULT+EXIT in slot.log.

## What Jason must decide (not main, not this lane)

Nothing in lane 1 itself needs Jason: P1–P6 ratification and
journal A/B are parent/main decisions per swarm110/112, and
lane 2 is priced at zero GHA/CAS cap (~3 light lanes + 1
serialized check). Jason decisions sit downstream and must not
be smuggled into the ratification line: Tier-1 named-theory
fields as an LTS submission basis (D4; linkage draft §2 —
header must state not LTS-submittable as-is until he decides),
step 10ii full explicit-formula formalisation vs 10i named
lemma (research-scale), any cap raise, and R3 (held). If main
instead wants Jason to own the journal waiver (accepting C²
repricing risk) or a P3/P6 override, that is a fresh Jason
question to pose explicitly — silence defaults to do-not-staff
lane 2, per swarm112_delta_next.

RESULT swarm116_poitou_ratify_prep P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_cComp0_ordinary_Nat P5=w.p=absNorm_ideal_identities_q_in_Hknown P6=route_b_plateau_fStep_lower_only ratification_line=absent_grep_swarm11_STATUS journal=BDF08_pp1185-1187_match_pp1188-1197_UNVERIFIED_eq3_C1C2_open_eq16_Thm5.1_eq21_reconstruction_only closure=main_visual_read_or_explicit_waiver main_owes=one_line_P1-P6_ratify_or_override_plus_journal_AB_plus_Prop_vs_data_shape jason_owes=nothing_lane1_downstream_D4_Tier1_LTS_step10ii_caps_R3 lane2_blocked_until_ratification delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: lane 1 is itself the fourth Poitou sheet circling a
  gate no swarm lane can clear (swarm112_delta_next banned
  further pricing/audit sheets before the ratification line);
  this prep is justified only as the fill-in template main
  signs. Rule: next delta artefact is the filled ratification
  line or journal A/B decision; no swarm117 Poitou prep/audit
  lane before one lands.
- Trouble: "parent" in swarm110/112 vs "main" in swarm116 vs
  Jason is ambiguous in the source sheets for the journal
  waiver. Rule: ratification line names who decided each item
  (main vs Jason) so waiver risk ownership is grep-able.
- Measure: ratification line landed + journal A/B recorded,
  then lane 2 staffed; 0 Lean/GHA spent before both.
