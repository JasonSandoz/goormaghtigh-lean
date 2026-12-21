# C13 Shafarevich c ≥ 2 — can literature prove it? (R1)

Date 2026-12-20 (H2 swarm66 2/10). Scope: this file only.
No Lean, no git, no CAS; nothing committed/pushed/submitted.
Question (R1): C13 is the only field where a relation shave
alone could pay the δ_class budget — can *literature* prove
Shafarevich c ≥ 2 there? Guards: the G_S trap and
Hajir–Maire splitting (G_S^T). Pre-registered kill: c = 1.

Companions: `drafts/route_b_literature.md` (swarm54, Route B
killed as a correction term — this sheet re-audits that
verdict under the two named guards and does not overturn
it), `drafts/delta_class_queue_v3.md` §1 (shave arithmetic),
`drafts/route_a_death_consequences.md` §2/§4 (Route A s = 0
a priori at every t; c-alone thresholds),
`drafts/finiteness_threshold_lit.md` (finiteness killed as
a citation).

## 0. Verdict

**No. No literature theorem proves c ≥ 2 at C13, and none
proves c ≥ 1 either.** The exact Shafarevich bound at C13
is r − d ≤ 13 with no harvestable correction term.
c ≥ 2 is equivalent in content to a field-specific tower
property — Minkowski rank λ ≥ 2, i.e. a ≥ 2-dimensional
universal-norm subspace of the 13-dimensional unit space
E_K (Hajir–Maire–Ramakrishna) — for which no cited theorem
gives a mechanism at this field and heuristics predict
the opposite (λ = 0, bound sharp). The two most tempting
false sources of a shave both fail the guards:

- **G_S trap (§3):** every formula with local terms
  (dyadic/infinite H² sums, |S| terms, S-unit ranks)
  bounds Def(G_S) for S ≠ ∅, where d(G_S) ≠ d(Cl[2]).
  Importing its number as r − d for G_∅ is a group
  substitution, not a refinement.
- **Hajir–Maire splitting (§4):** the split-tower group
  G_S^T (ramified outside S, split at T) satisfies
  r − d ≤ r₁ + r₂ − 1 + δ + |T| — splitting *adds* |T|
  to the deficiency bound, it does not subtract it.
  Cutting/splitting machinery proves infinitude of
  quotients; run backwards it shaves nothing off G_∅.

**Pre-registered kill (binding):** if the best citable
outcome is c = 1 (r − d ≤ 12), that is a **kill, not
half a shave**: d = 9 survives GS (81 < 4·21 = 84), it
does not stack with Route A (s = 0 a priori, swarm65),
and it must not be quoted as progress toward δ_class ≤ 8.
Same kill if c ≥ 2 is obtained only for G_S, G_S^T, the
wild group, the narrow tower, odd p, or under ζ_p ∉ K
hypotheses — all are different groups/hypotheses from
C13 at p = 2. δ_class at C13 remains unbounded on this
route; GRH label unchanged.

## 1. Why C13 is the only relation-shave-paying field

C13: deg 25, signature (1,12), t = 13, honest slack
B = 8, δ_unit^hi = 0 landed, so rank-bound closure needs
δ_class^hi ≤ 8. Shafarevich: r − d ≤ r₁ + r₂ − 1 + 1
= 13 (d = dim Cl_K[2]). **Conditional on unproved
2-tower finiteness** (same-sentence rule, always), GS
d² < 4r ≤ 4(d + 13) gives d ≤ 9 — one over budget.
Relation shave c (r − d ≤ 13 − c) pays alone iff
d = 9 dies: 81 ≮ 4(9 + 13 − c) = 88 − 4c, i.e. c ≥ 2
(c = 2: 81 ≮ 80, d ≤ 8; c = 1: 81 < 84, d = 9 lives).

Every other GRH-conditional field needs c-alone
λ ≥ 4 (C19) up to λ ≥ 16 (t18) with Route A dead
(`route_a_death_consequences.md` §2 table) — recorded
dead for queue purposes. C13 c ≥ 2 is therefore the
sole relation-shave question worth a literature audit,
and also the ceiling of what it could ever buy: even
if proved, δ_class ≤ 8 would hold only **conditional
on unproved 2-tower finiteness**, rank-bound leaf only,
provisional on B1/B2a injection, σ/Stoll untouched
(needs δ = 0 or immunity), GRH label not removed.

## 2. Exact statements (the whole literature content)

Notation: G_∅ = Gal(K_∅/K), maximal unramified pro-2
extension; d = dim H¹(G_∅, F₂) = dim Cl_K[2],
r = dim H²(G_∅, F₂), Def = r − d (HMR sign convention).

1. **Shafarevich–Koch.** 0 ≤ Def(G_∅) ≤ dim_{F₂}
   O_K^×/(O_K^×)² = r₁ + r₂ − 1 + δ, δ = 1 iff
   ζ₂ = −1 ∈ K. At C13: 12 + 1 = **13**, exactly.
   Sources: Shafarevich, IHÉS 18 (1964), Thms 1+5
   (formula (18′) as corrected — printed version omits
   the unit-rank term); Koch, *Galois Theory of
   p-Extensions*, Satz 11.5/11.8; Mayer, Tatra Mt.
   Math. Publ. 64 (2015), Thm 5.1 (corrected statement,
   S = ∅ split on ζ_p ∈ K), Ex. 5.1 (p = 2 sharpness:
   Def attains the bound, so no uniform c ≥ 1 exists
   even before asking c ≥ 2).
2. **Golod–Shafarevich (Vinberg–Gaschütz).** Finite
   nontrivial pro-2 G ⇒ r > d²/4. This is the only
   step converting Def into a d bound, and it is
   exactly where finiteness enters.
3. **Wingberg / HMR.** Def(G_∅) = dim E_K /
   N_{K_∅/K}E_{K_∅} (universal norms), and with
   Minkowski rank λ (limiting number of independent
   free F₂[H_n]-summands in tower-layer units,
   non-increasing in n) and β = dim of units becoming
   squares in the tower:
   13 − λ − β ≤ Def(G_∅) ≤ 13 − λ.
   Hence c ≥ 2 ⟸ λ ≥ 2 (sufficient via upper bound),
   and c ≥ 2 ⟺ universal-norm subspace has dim ≥ 2.
   β enters only the *lower* bound; large β never
   shaves the upper bound. The exact formula
   Def = dim(O_K^×) − λ is stated under ζ_p ∉ K or
   β = 0 — **not available at p = 2** (ζ₂ ∈ K always);
   quoting it at C13 without the β caveat is a
   hypothesis error, though it would still need λ.
   Source: Hajir–Maire–Ramakrishna, Ann. Inst. Fourier
   (online 2025-02-05), Thm A/2.9, Cor. 1.8–1.9.
4. **Sharpness / heuristics.** HMR record the
   Shafarevich–Koch bound is "almost always" sharp
   (Liu–Wood–Zureick-Brown heuristics): expected
   λ = 0, Def = 13 at a generic field. Known
   non-sharp examples (Def = 0, λ up to 7) are
   *constructed* — base change / compositum structure
   with identified tower — not a signature class.
   C13 has no such structure on record. Maximal
   Def = 13, if anything, points toward infinitude
   (finite + Def 13 forces d ≥ 10), opposite to the
   direction δ_class ≤ 8 needs.

Candidate correction terms, each audited and empty:
μ₄ ⊄ K (δ tests ζ₂, not ζ₄; +1 is essential and sharp
at p = 2); one real place / unit-signature surjectivity
(already counted in r₁ + r₂ − 1 = 12; sign data govern
narrow-vs-ordinary d, and Cl⁺ = Cl at r₁ = 1 anyway);
one dyadic prime e = 25, f = 1 (no local term exists
at S = ∅ — see §3); genus/ambiguous classes (non-Galois
odd-degree K, documented trap); computed clgp trivial
/ dyadic unit rank 13 / δ_unit = 0 (base-field data;
λ and universal norms are properties of units in
*unramified extensions*, i.e. of the unknown tower).

## 3. Guard 1 — the G_S trap

Three distinct groups wear similar formulas; only the
first is ours.

- **G_∅ (ours):** unramified everywhere,
  d = dim Cl[2], Def ≤ 13. No local terms.
- **Wild G_S, S ⊇ {v | 2∞}:** global duality gives an
  *exact* Def formula with local H²/Euler-characteristic
  terms over dyadic and infinite places. It can produce
  numbers ≤ 11-looking — for a group whose d(G_S)
  includes the S-unit space (at C13 the Selmer S_K has
  32 primes, ambient 45-dim) and whose finiteness is
  false in general (Z₂-extensions). HMR state this
  contrast explicitly: wild = exact formula via
  duality, tame/unramified = no such tool. Any
  "r − d ≤ 10 via dyadic + infinite correction" is
  this substitution until the cited d is shown to be
  d(Cl[2]). It never is.
- **Tame G_S, S away from 2∞:** Shafarevich form
  Def(G_S) ≤ r₁ + r₂ − 1 + δ_{S} with δ_S = 1 only if
  S = ∅ and ζ_p ∈ K — allowing ramification *removes*
  the +1 but simultaneously changes d to the ray-class
  rank d(G_S) ≥ d. Reading "r − d ≤ 12" off the tame
  formula and applying it to G_∅ is precisely the
  c = 1 mirage: the 12 belongs to a bigger group.
  Likewise S-tower GS bounds relations from below for
  infinitude criteria; it never bounds d(Cl[2]) above.

Check applied to every candidate citation: name the
group, name its d, check S = ∅ and p = 2 before the
number is allowed near C13. No audited source passes
with a number below 13.

## 4. Guard 2 — Hajir–Maire splitting (G_S^T / cutting)

Hajir–Maire machinery studies G_S^T: maximal pro-2
extension unramified outside S with all places of T
split completely (S, T disjoint, tame). The
Shafarevich bound there (Hajir–Maire, *Invariant
factors*, Prop. 1.4; HM tamely-ramified towers Thm 2
form) is

  0 ≤ r(G_S^T) − d(G_S^T) ≤ r₁ + r₂ − 1 + δ + |T|.

The sign is **+|T|**: imposing splitting is imposing
Frobenius = 1 at each 𝔭 ∈ T, i.e. adding relations to
a quotient of G_S; deficiency allowance grows. This is
why the machinery proves *infinitude* — choose T with
Frobenius in the Frattini subgroup (cutting towers,
HMR 2019), pay |T| extra relations, and GS still wins
if d is large. Three misreadings, all killed:

1. **"Split primes shave relations."** Backwards.
   A prime splitting in some layer is a Frobenius
   condition on a quotient, not a relation removed
   from G_∅. Subtracting |T| from 13 to reach ≤ 11
   (two split primes!) is the exact sign error this
   guard exists to block. No T is chosen for C13 in
   any case, and G_∅ itself has T = ∅ by definition.
2. **"Splitting gives Minkowski units, hence λ."**
   HMR Lemma 1.11: k tame primes splitting completely
   in a tower layer F/K with d(G_{F,S}) = d(G_{F,∅})
   force t_G ≥ k Minkowski units *at that layer*.
   But t_n ↓ λ: a finite-layer t_n ≥ 2 is necessary,
   never sufficient, for λ ≥ 2; norm images shrink,
   so finite-layer universal-norm dimension ≥ 2
   bounds Def from *below* (HMR Cor. 1.9), the wrong
   direction. Finite layers can only kill Route B
   (t_n ≤ 1 ⇒ λ ≤ 1 ⇒ c ≤ 1 ⇒ pre-registered kill),
   never pay it. And no layer of the C13 tower is
   computed on record to even start this.
3. **"Tamely ramified tower bounds transfer."**
   HM discriminant bounds cap root discriminants of
   infinite (tame/split) towers — infinitude
   constructions, already killed as a finiteness
   citation in `finiteness_threshold_lit.md`. They
   say nothing about Def(G_∅) at a fixed field.

Gras–Munnier / governing-field relation detection
(HMR §2.2) is the same story from the other side: it
*constructs* the d + (13 − λ − β) relations, i.e.
proves the lower bound on Def. Literature relation
constructions push Def up toward 13, not down to 11.

## 5. Pre-registered kill criteria and revival

Kill (any one, recorded as kill, not partial progress):

- Best citable bound is c = 1 (r − d ≤ 12): d = 9
  survives, no stacking with Route A (s = 0), stop.
  Do not re-staff hoping c = 1 "combines" with
  anything on record — the only combos that paid
  needed s ≥ 1, dead a priori at every t.
- c ≥ 2 only for G_S / G_S^T / wild / narrow / odd p /
  ζ_p ∉ K: group-or-hypothesis substitution, stop.
- Finite-layer evidence t_n ≤ 1 or norm-image dim ≤ 1
  at any tower layer: c ≤ 1 proved, Route B dead
  permanently (stronger than this sheet's verdict).
- Any λ ≥ 2 claim from signature, μ₄, dyadic, sign,
  genus, or split-prime counting alone: refuted in
  advance by Mayer Ex. 5.1 sharpness (§2.1) and the
  +|T| sign (§4).

Revive only on: (a) a cited theorem giving λ ≥ 2 /
universal-norm dim ≥ 2 for a class provably containing
the C13 field, hypotheses checked line by line; (b) a
structural identification of (part of) the C13 tower
(base-change/compositum/finite-with-group) from which
Def ≤ 11 is computed; or (c) a proof that two
independent classes in E_K are norms from *every*
layer. None exists on record; (a)–(c) are research
results about this tower, not literature lookups, and
even then the payoff is δ_class ≤ 8 conditional on
unproved 2-tower finiteness (§1 ceilings).

**Queue consequence:** C13 δ_class rests on Jason-gated
certify, immunity, Route A′ coord-0 contingency, or a
new method — not on Shafarevich literature. Remove
"c ≥ 2 literature check" from open items permanently;
this sheet + `route_b_literature.md` are the record.
No other field reopens: c-alone λ ≥ 4…16 stays dead.

## Sources

- I. R. Shafarevich, *Extensions with prescribed
  ramification points*, Publ. Math. IHÉS 18 (1964),
  71–95, Thms 1, 5, 6 (corrected (18′) per Mayer).
- H. Koch, *Galois Theory of p-Extensions*, Springer
  2002, Satz 11.5, 11.8.
- D. C. Mayer, *New number fields with known p-class
  tower*, Tatra Mt. Math. Publ. 64 (2015), 21–57,
  Thm 5.1, Ex. 5.1.
- F. Hajir, C. Maire, *Tamely ramified towers and
  discriminant bounds for number fields*, Thms 1–3;
  *On the invariant factors of class groups in towers
  of number fields*, Canad. J. Math. 70 (2018),
  Prop. 1.4 (G_S^T bound, +|T|).
  http://ia803109.us.archive.org/24/items/arxiv-1511.09026/1511.09026.pdf
- F. Hajir, C. Maire, R. Ramakrishna, *Deficiency of
  p-class tower groups and Minkowski units*, Ann.
  Inst. Fourier, online 2025-02-05, Thm A/2.9,
  Cor. 1.8–1.9, Lemma 1.11, §3.6.
  https://members.femto-st.fr/christian-maire/sites/members.christian-maire/files/content/fichiers/aif_hmr_mu.pdf
- Neukirch–Schmidt–Wingberg, *Cohomology of Number
  Fields*, Thm 8.8.1 (Wingberg), Cor. 10.7.7.
- E. S. Golod, I. R. Shafarevich (1964);
  Vinberg–Gaschütz refinement r > d²/4.

## Friction footer

- Trouble: C13 sits exactly one shave from paying
  (d_GS = 9 vs B = 8, conditional on unproved
  2-tower finiteness), which makes every nearby
  formula look like the missing −2: the tame G_S
  bound literally prints 12, wild formulas print
  local corrections, and Hajir–Maire splitting
  invites "two split primes = c = 2" — while the
  actual signs/groups are G_S ≠ G_∅ and +|T|, and
  c = 1 itself pays nothing. Route B has now
  consumed two literature slots (swarm54, this one)
  on the same absence of mechanism.
- Rule: any future c claim must be written as
  "λ ≥ c / universal-norm dim ≥ c for G_∅ at p = 2"
  with group, d, S, T, and ζ_p hypotheses named in
  the same sentence; c = 1 outcomes are recorded as
  kills on arrival; split-prime and local-term
  formulas are presumed G_S/G_S^T substitutions
  until the cited d is shown to be d(Cl[2]).
- Expected effect: Shafarevich literature stops
  being re-staffed at C13 (and a fortiori elsewhere,
  λ ≥ 4…16); δ_class effort stays on certify
  (Jason-gated), immunity, and Route A′; if a tower
  layer is ever computed, t_n ≤ 1 is banked as the
  permanent Route B kill it is, not as near-progress.
