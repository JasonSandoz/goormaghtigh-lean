# Route B literature check — relation shave c ≥ 2 (C13 focus)

Date 2026-12-20 (H2 swarm54 5/10). Scope: this file only. No Lean,
no git, no CAS run; nothing committed/pushed/submitted. Literature
check requested by `drafts/gs_delta_class_c13_exec.md` §3.2 and
`drafts/delta_class_queue_v3.md` §4(d). Companion arithmetic:
`drafts/delta_class_queue_v3.md` §1 (shave table), C13 sheet §0.

**Verdict up front: Route B is not a correction term.** The exact
Shafarevich bound for C13 is r − d ≤ 13 with no further
signature/root-of-unity/dyadic correction to harvest. A relation
shave c ≥ 2 (r − d ≤ 11) is *equivalent in content* to the tower
group having non-maximal deficiency, which by Hajir–Maire–
Ramakrishna is controlled by Minkowski units / universal norms in
the tower — a field-specific property that heuristics say is
usually absent (deficiency maximal). No cited theorem gives
c ≥ 1, let alone c ≥ 2, from signature (1,12), μ₂ ⊂ K, μ₄ ⊄ K,
one dyadic prime, or unit signatures. Do not staff Route B as a
literature lookup again; staff it only if someone produces a
λ ≥ 2 / universal-norm certificate (kill criteria §5).

## 1. Exact statements

Notation: K number field, signature (r₁, r₂), G = Gal(K_∅/K) the
maximal unramified pro-2 extension (finite places; the convention
of the companion sheets, d = dim Cl_K[2]), d = dim H¹(G, F₂)
(generator rank), r = dim H²(G, F₂) (relation rank),
Def(G) := r − d (HMR sign convention).

**Shafarevich (corrected), Koch.** For prime p, S a finite set of
places away from p, G_S the maximal pro-p extension unramified
outside S:

  0 ≤ r(G_S) − d(G_S) ≤ r₁ + r₂ − 1 + θ_{K,S},

where θ_{K,S} = 1 if S = ∅ and ζ_p ∈ K, else 0. Equivalently
Def ≤ dim_{F_p} O_K^×/(O_K^×)^p = r₁ + r₂ − 1 + δ, δ = 1 iff
ζ_p ∈ K. Sources: Shafarevich, *Extensions with prescribed
ramification points*, Publ. IHÉS 18 (1964), Thms 1+5 (formula
(18′) as corrected — the printed formula omits the unit rank r,
a known misprint); Koch, *Galois Theory of p-Extensions*,
Springer 2002, Satz 11.5 + 11.8; Mayer, *New number fields with
known p-class tower*, Tatra Mt. Math. Publ. 64 (2015), 21–57,
Thm 5.1 (corrected Shafarevich, S = ∅ case split on ζ_p ∈ k) and
Ex. 5.1; Hajir–Maire, *Tamely ramified towers and discriminant
bounds*, Thm 2; NSW Cor. 10.7.7 (tame-S form
d(G_S) = |S| − d(O_K^×) + d(V_S/(K^×)^p)).

**Golod–Shafarevich (Vinberg–Gaschütz form).** Nontrivial finite
p-group G: r > d²/4, i.e. d² < 4r. (Original GS: r > (d−1)²/4;
the d²/4 form is the Vinberg–Gaschütz refinement used on record.)

**Deficiency = universal norms (Wingberg; HMR Cor. 1.8).**

  Def(G_∅) = dim_{F_p} E_K / N_{K_∅/K} E_{K_∅},

E_K = F_p ⊗ O_K^×, N the intersection over finite Galois layers
F/K in the tower of the norm images N_{F/K}(E_F) (for F large
enough, Def = dim E_K/N_{F/K}E_F). Source: Wingberg, via NSW
Thm 8.8.1; Hajir–Maire–Ramakrishna, *Deficiency of p-class tower
groups and Minkowski units*, Ann. Inst. Fourier (online
2025-02-05), §1.2, Cor. 1.8–1.9.

**Minkowski-unit refinement (HMR Thm A / Thm 2.9).** Let λ be the
Minkowski rank: for layers K_n of the tower with groups H_n,
t_n = number of independent free F_p[H_n]-summands
(Minkowski units) in E_{K_n}; t_n is non-increasing, λ = lim t_n.
Let β = dim (O_K^× ∩ (O_{K_∅}^×)^p)/(O_K^×)^p if ζ_p ∈ K, else 0
(units becoming p-th powers in the tower). Then

  d(O_K^×) − λ − β ≤ Def(G_∅) ≤ d(O_K^×) − λ.

Upper bound is Wingberg/universal norms; exact Def =
d(O_K^×) − λ if β = 0 (in particular if ζ_p ∉ K — **not** our
case at p = 2). HMR also record: Shafarevich–Koch bound is
"almost always" sharp (Liu–Wood–Zureick-Brown heuristics), with
first examples of infinite G_∅, Def = 0, large unit rank in the
other direction (base-change constructions, §3.6: λ = 7).

## 2. C13 arithmetic (recomputed, matches sheets)

K = C13 field: deg 25, signature (1,12), unit rank
r₁+r₂−1 = 12, μ₂ ⊂ K (δ = θ = 1), μ₄ ⊄ K (odd degree).
d(O_K^×) = 12 + 1 = 13. Shafarevich: **r − d ≤ 13** exactly as
on record; there is no second correction term. Finite tower ⇒
d² < 4r ≤ 4(d+13) ⇒ d ≤ 9 (conditional on unproved 2-tower
finiteness, same-sentence rule as always). Budget B = 8.

Route B c means r − d ≤ 13 − c. c = 1: d² < 4(d+12), d = 9
survives (81 < 84) — arithmetically useless, does not stack with
Route A (already on record). c ≥ 2: d² < 4(d+11), d = 9 dies
(81 ≮ 80), d ≤ 8. By §1, c ≥ 2 ⟺ Def ≤ 11 ⟺ (sufficient, via
HMR upper bound) **λ ≥ 2**, and exactly ⟺ universal-norm
subspace N_{K_∅/K}E_{K_∅} ⊆ E_K has dimension ≥ 2 (E_K is
13-dimensional). That is the whole content of Route B; there is
no cheaper formulation.

Other fields, same translation (unit dim = t, Def ≤ t − λ):
t16 combo (c,s) = (1,1) needs λ ≥ 1; t10/t17 (2,2) needs
λ ≥ 2; C19 c ≥ 4 alone needs λ ≥ 4; t11/t14 c = 3 needs λ ≥ 3.
All are non-maximal-deficiency claims, increasing implausibility
with λ.

## 3. Why the hoped-for corrections do not exist

- **μ₄ ⊄ K:** irrelevant. δ/θ tests ζ_p = ζ₂ = −1 ∈ K, which
  holds in every number field. The +1 is essential at p = 2,
  S = ∅ (Hajir–Maire Thm 2; Mayer Ex. 5.1 gives p = 2 fields
  where Def attains r+1 exactly, so the bound with +1 is sharp
  and cannot be uniformly improved even by c = 1).
- **One real place / unit signature surjectivity:** already
  counted. The 12 = r₁+r₂−1 is the Dirichlet rank; sign data
  govern narrow-vs-ordinary class group (which changes d, the
  generator side, under a different tower convention), not a
  further relation-rank subtraction. Certifying a negative
  computed unit (C13 sheet §3.2) buys nothing here — that
  deliverable is discharged as *moot*, not owed.
- **One dyadic prime (e = 25, f = 1):** no local term in
  Shafarevich at S = ∅. Formulas with local H² sums over dyadic
  + infinite places bound G_S for S ⊇ {v | 2∞} (wild case,
  global duality, exact Def formula) — that is the G_S trap
  already flagged: d(G_S) ≠ d(Cl[2]), and its deficiency says
  nothing about r − d for G_∅. Do not import.
- **β (units becoming squares in the tower):** enters only the
  *lower* bound Def ≥ 13 − λ − β. Large β weakens lower bounds;
  it never shaves the upper bound. (β > 0 is Route-A-flavoured:
  K(√u) unramified for a unit u. It is not Route B fuel.)
- **Finite-layer snapshots point the wrong way.** t_n ↓ λ, so
  t_n ≥ 2 at some layer is necessary, not sufficient, for
  λ ≥ 2; norm images shrink, so dim N_{F/K}E_F ≥ 2 at a finite
  layer does not bound Def above (HMR Cor. 1.9 gives Def ≥
  dim E_K/N_{F/K}E_F, a lower bound). Conversely finite layers
  *can kill* Route B: t_n ≤ 1 at any layer ⇒ λ ≤ 1 ⇒ c ≤ 1;
  dim N_{F/K}E_F ≤ 1 ⇒ Def ≥ 12 ⇒ c ≤ 1.
- **Minkowski units ≠ Minkowski bound.** The killed
  "Minkowski/analytic/regulator" routes in the queue sheets are
  discriminant/class-number bounds; HMR Minkowski units are a
  different object. This check does not reopen the killed route.

## 4. Applicability to C13 specifically

Nothing in the C13 data on record (deg 25, signature (1,12),
computed clgp trivial GRH-conditionally, dyadic rank of computed
units 13, δ_unit = 0) bears on λ or universal norms: those are
properties of units in *unramified extensions* of K, i.e. of the
unknown tower itself. Known λ ≥ 2 examples are structural
(base change from a smaller field with known tower, compositum
tricks, finite tower with identified group). C13 has no such
structure on record, and LWZ heuristics predict λ = 0 / Def = 13
maximal. If Def = 13 and the tower were finite, GS would force
d ≥ 10 > 9 — i.e. maximal deficiency is evidence *for*
infinitude, the opposite direction from what δ_class ≤ 8 needs.
Route B success would therefore be a surprising theorem about
this specific tower, not a citation.

Note the logical shape if it ever landed: c ≥ 2 gives
δ_class ≤ 8 only *conditional on 2-tower finiteness* (GS step),
same honesty gate as Route A; it does not remove the GRH label,
does not touch σ (needs δ = 0/immunity), rank-bound provisional
on B1/B2a. Identical claim ceiling to Route A success.

## 5. Kill criteria / what would revive Route B

Route B at C13 is **dead as a literature item** (this file is the
record). Revive only on one of:

1. A cited theorem giving λ ≥ 2, or dim universal norms ≥ 2,
   for a class of fields provably containing the C13 field
   (hypotheses checked, not signature-only — §3 shows
   signature-only is impossible by sharpness examples).
2. A structural identification of (part of) the C13 tower
   (e.g. base-change/compositum presentation, finite tower with
   group identified) from which Def ≤ 11 is computed.
3. A proof that two independent classes in E_K are norms from
   every layer — must address all layers; a finite-layer norm
   computation alone is explicitly insufficient (§3).

Kill-confirming evidence (any one closes c ≥ 2 permanently):
t_n ≤ 1 at any computed layer; dim N_{F/K}E_F ≤ 1 at any finite
Galois layer F/K in the tower; a proof λ ≤ 1. None is currently
on record either — Route B is dead by absence of mechanism +
adverse heuristics, not by disproof. c = 1 (λ ≥ 1) is likewise
unsupported and arithmetically useless at C13 anyway; at t16
(λ ≥ 1 for the (1,1) combo) it is the same absence-of-mechanism
situation, one unit cheaper.

**Queue consequence:** δ_class at C13 rests on Route A
(S-quotient shave, Slot V/GS) or non-GS routes (quotient
certify, Jason-gated; immunity; new method). Remove "Route B
c ≥ 2 literature check" from open items; C19 c ≥ 4 and
t11/t14 c = 3 were already recorded as no-mechanism and this
check confirms that status with the λ translation.

## Sources

- I. R. Shafarevich, *Extensions with prescribed ramification
  points*, Publ. Math. IHÉS 18 (1964), 71–95, Thms 1, 5, 6
  (formula (18′) corrected in Mayer below).
- H. Koch, *Galois Theory of p-Extensions*, Springer, 2002,
  Satz 11.5, 11.8 (also Thm 11.3, B_S injection).
- D. C. Mayer, *New number fields with known p-class tower*,
  Tatra Mt. Math. Publ. 64 (2015), 21–57, §5 Thm 5.1, Ex. 5.1.
  https://www.mat.savba.sk/ojs/index.php/TATRA/article/downloadSuppFile/382/32
- F. Hajir, C. Maire, *Tamely ramified towers and discriminant
  bounds for number fields*, Thms 1–3 (GS, Shafarevich with
  θ_{K,T}, criterion).
- F. Hajir, C. Maire, R. Ramakrishna, *Deficiency of p-class
  tower groups and Minkowski units*, Ann. Inst. Fourier,
  online 2025-02-05, Thm A/2.9, Cor. 1.8–1.9, Thm B, §3.6.
  https://members.femto-st.fr/christian-maire/sites/members.christian-maire/files/content/fichiers/aif_hmr_mu.pdf
- Neukirch–Schmidt–Wingberg, *Cohomology of Number Fields*,
  Thm 8.8.1 (Wingberg), Cor. 10.7.7.
- E. S. Golod, I. R. Shafarevich (1964); Vinberg–Gaschütz
  refinement r > d²/4 (see e.g. McLeman, *A Golod-Shafarevich
  equality and p-tower groups*, J. Number Theory 129 (2009),
  2808–2819).

## Friction footer

- Trouble: "relation shave c" in the queue sheets reads like a
  constant waiting in a reference book (correction terms for
  real places / μ₄ / dyadic prime), which invites repeated
  literature slots; in fact c = λ is a tower property with
  adverse heuristics, and the two finite computations one might
  naturally run (layer Minkowski count, layer norm image) bound
  c from the wrong side — they can kill Route B but never pay it.
- Rule: any future Route B mention must be written as
  "λ ≥ c / universal norms dim ≥ c" with the HMR citation and
  the wrong-direction warning for finite layers; signature-only
  improvement claims are refuted in advance by Mayer Ex. 5.1
  sharpness; G_S (wild) deficiency formulas never quoted for
  G_∅.
- Expected effect: Route B stops consuming literature slots at
  every field (C13 c≥2, C19 c≥4, t11/t14 c=3, t16 c=1 all
  translated to λ claims with no mechanism); δ_class effort
  concentrates on Route A Slot V/GS and Jason-gated certify;
  if a layer computation ever shows t_n ≤ 1 it is recorded as
  a Route B kill, not as progress toward δ_class.
