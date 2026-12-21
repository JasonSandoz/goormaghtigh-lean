# R5 re-derivation candidates — paper kills with arithmetic / revival criteria

Date: 2026-12-20 (H2 swarm69 5/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Paper sheet only — it authorises
no slot, no cap change, no install. "R5" here is only the
re-derivation candidate list in
`drafts/delta_class_alternatives_after_routeA.md` §R5 /
`plan.md` R5 — not the halving residual R5, not risk-register
R5. If a newer RESULT line contradicts a row here, the RESULT
line wins.

Sources (single arithmetic source, cited not recomputed
where they disagree): `drafts/delta_class_alternatives_after_routeA.md`
§0–§1, §R5 (B / d_GS / s / c-alone table);
`drafts/delta_class_queue_v3.md` §0–§3 (B, root discs,
computed clgp, non-GS assessment);
`drafts/delta_class_gs_shaving.md` §0–§3 (C13 S_K, ambient,
(★), killed list); `drafts/c13_shafarevich_c2_lit.md` §2–§5
(Def formulas, G_S trap, Hajir–Maire +|T|);
`drafts/finiteness_threshold_lit.md` §0–§2 (Odlyzko
thresholds); `drafts/grh_removal_plan.md` §4–§5
(Minkowski/analytic/genus/regulator kills);
`drafts/wall1_ker_bound_routes.md` Routes 2/3/5 (Bach,
Minkowski, genus trap).

## 0. Verdict — all six killed on paper; none staffed

| # | candidate | verdict | arithmetic core | revival needs (one line) |
|---|---|---|---|---|
| 1 | enlarge / change / shrink S | **kill** | gain e ≤ m new ideals, margin change e − k, e unproved = (★) witness | proved e > k with whole δ′/B′/σ re-derivation |
| 2 | S-tower / splitting GS | **kill** | Def ≤ t + \|T\|, bound monotone worse in \|T\|; wild d ⊇ S-units, tower infinite | cited Def bound for G_∅ itself below t − c, c from §1 |
| 3 | 2-part via small prime ideals (φ-dual) | **kill** | GRH Bach cap 6·10⁴–4.4·10⁵ circular; uncond. Minkowski cap 10^9.8–10^28.3 | cited unconditional feasible generation / least-inert bound |
| 4 | unramified-quadratic enumeration from ambient | **kill** | found characters lower-bound d; missing subspace has codim exactly δ_class | independent completeness certificate (= certify-class) or (★) α = R2 |
| 5 | subfield / norm tricks | **kill** | n = 2t−1 odd ⇒ any subfield extension odd degree ⇒ 2-part splits, relative part uncontrolled | proved subfield **and** cited relative 2-class bound ≤ budget |
| 6 | genus/ambiguous, Minkowski, analytic h_K | **kill** | genus bounds a quotient/subgroup, not Cl[2]; caps above; need h_K < 2^{B+1} ≤ 1024 vs √\|d_K\| ≥ 10^15.3 | cited theorem bounding dim Cl_S[2] itself, constants evaluated here |

Expected deliverable of R5 was a recorded kill; this sheet is
that record. No candidate below earns a CAS slot, a literature
slot beyond the revival citation itself, or a Jason ask.
Live δ_class routes remain R1–R4/R6 as ranked in the
alternatives sheet; nothing here reopens or re-ranks them.

## 1. Common arithmetic every candidate must beat

δ_unit^hi = 0 at all 11 GRH-conditional fields (φ rank = t),
so the rank-bound close per field is exactly δ_class^hi ≤ B,
B = honest slack (threshold − kerDimUpper), zero headroom.
GS bound d_GS (d = dim Cl_K[2], **conditional on unproved
2-tower finiteness** in every quote) exceeds B everywhere;
s = d_GS − B is the shave a candidate must manufacture, and
c-alone is the relation shave needed with s = 0 (Route A dead
a priori at every t; coord-0 contingency is R2, not R5):

| field | t | deg 2t−1 | B | d_GS (cond.) | s needed | c alone | log10\|d_K\| | root disc |
|---|---|---|---|---|---|---|---|---|
| C13 | 13 | 25 | 8 | 9 | 1 | 2 | 45.71 | 67.36 |
| C19 | 19 | 37 | 9 | 10 | 1 | 4 | 82.64 | 171.25 |
| t16 | 16 | 31 | 8 | 10 | 2 | 5 | 66.34 | 138.01 |
| t15 | 15 | 29 | 7 | 9 | 2 | 7 | 60.06 | 117.78 |
| t10 | 10 | 19 | 5 | 8 | 3 | 7 | 35.48 | 73.72 |
| t17 | 17 | 33 | 7 | 10 | 3 | 9 | 71.72 | 149.03 |
| t11 | 11 | 21 | 4 | 8 | 4 | 10 | 40.43 | 84.14 |
| t14 | 14 | 27 | 5 | 9 | 4 | 11 | 55.76 | 116.18 |
| t18 | 18 | 35 | 4 | 10 | 6 | 17 | 77.16 | 160.12 |
| t9 | 9 | 17 | 2 | 8 | 6 | 10 | 30.64 | 63.48 |
| t12 | 12 | 23 | 2 | 9 | 7 | 13 | 45.46 | 94.70 |

Ceilings binding every candidate: a δ_class ≤ B close is
rank-bound only, PROVISIONAL until bridge B1/B2a, and never
de-conditions a cond2/σ row (σ needs δ = 0 total or
cond1/cond2 immunity). S-unit identification is owed per
field before δ halves sum. t9 flag stands: computed clgp
[2], so δ_class accounting there must be re-derived before
any t9 number is quoted (shave ≥ 5 under any accounting).
A candidate that only reproduces a GRH-conditional number is
strictly weaker than the computed clgp already on record and
is not progress.

## 2. Enlarge / change / shrink S — kill (wash, gain is (★))

**Claim.** Add primes to S so Cl_S shrinks enough that
δ_class ≤ B, or change/shrink S to move B favourably.

**Arithmetic.** Let S′ = S ∪ T, m = |T_K| new prime *ideals*
(one rational prime can add many: C13 has |S_K| = 32 ideals
over 6 rational primes, ambient 45 = t + |S_K|). Then
Cl_{S′} = Cl_S / ⟨[𝔭] : 𝔭 ∈ T_K⟩, and quotienting by m
generators drops dim Cl_{S′}[2] = dim Cl_{S′}/2Cl_{S′} by
e with **0 ≤ e ≤ m**. Simultaneously the S-unit ambient
grows by exactly m (dim K(S,2) = t + |S_K| + dim Cl_S[2]
from 1 → O_{K,S}^×/(O_{K,S}^×)² → K(S,2) → Cl_S[2] → 1, so
true ambient changes by m − e ≥ 0), local rows at the new
primes are added, and kerDimUpper moves by some k ≥ 0 in
the honest accounting, so B′ = B − k at fixed threshold t−3.
Margin change is exactly

  (B′ − δ′_class) − (B − δ_class) = e − k.

Paper arithmetic bounds e ≤ m and says nothing positive:
e ≥ 1 for a chosen 𝔭 is precisely "[𝔭] ∉ 2Cl_S", certified
only by an unramified-quadratic character α with Legendre
−1 at 𝔭 — statement (★), i.e. the R2 coord-0 witness, not
an S-enlargement. Choosing 𝔭 from the computed (GRH) class
group gives e_computed = 0 (computed Cl_S is already
trivial at these fields); the true e is exactly the
true-vs-computed gap δ_class measures. Asserting e ≥ 1 by
fiat is assuming δ. To pay a field outright needs net
e − k ≥ s from §1 (1 at C13/C19 up to 7 at t12) *and* a
whole re-derivation: new |S_K|/ambient/dec order, kerDim/
threshold, D0, cond1/cond2 σ rows at the new primes (σ
matrix grows; existing prod rows do not transfer), S-unit
identification, δ_unit re-proof at S′. Shrinking S is the
same wash with signs reversed (Cl_S grows by the removed
classes, ambient/ker shrink), and removing a bad/ramified
prime additionally invalidates the descent local conditions
S exists to impose. Changing S = enlarge + shrink; no term
escapes e − k.

**Kill.** Expected wash confirmed arithmetically: maximum
gain m is paid for by m ambient dimensions, realised gain
e is unproved and equivalent to (★). Do not staff an
enlarged-S export as δ_class work. (Enlarged-S *audits* for
exporter correctness, e.g. the C13 269 audit, are a
different, already-queued purpose and claim no δ gain.)

**Revival criterion.** A one-page derivation naming T, m,
and a *proved* e (via exhibited α as in R2, or a cited
theorem) with e − k ≥ s for a named field, k from a
recomputed kerDimUpper′/threshold′ stated in the same
derivation, plus σ/cond row revalidation plan. If the proof
of e is an α, it is R2 and inherits R2's finiteness
conditionality; it does not revive S-enlargement as such.

## 3. S-tower / splitting GS — kill (sign and group both wrong)

**Claim.** Apply Golod–Shafarevich to G_S (ramified only in
S) or G_S^T (split at T) to get a better relation bound
than Shafarevich r − d ≤ t for G_∅, hence d ≤ B.

**Arithmetic.** Three groups, three different d's
(c13_shafarevich_c2_lit §3–§4, generalised):

- *Splitting:* Def(G_S^T) = r − d ≤ r₁ + r₂ − 1 + δ + |T|
  = t + |T|. The sign is **+|T|**: splitting imposes
  Frobenius = 1, adding relations. GS (finite tower) then
  gives d_T² < 4(d_T + t + |T|), a bound *monotone
  non-decreasing in |T|*, equal at T = ∅ to d_GS which
  already exceeds B by s = 1–7. At C13 with T = S_K
  (|T| = 32): Def ≤ 45, d_S ≤ 15 (15² = 225 < 4·60 = 240;
  16² = 256 ≮ 244) — strictly worse than d ≤ 9. Any actual
  gain must come from the quotient drop e = d − d_T, which
  is (★) again (§2), not from GS. Subtracting |T| from t to
  reach c ≥ 2 at C13 ("two split primes shave two
  relations") is the exact sign error on record.
- *Tame G_S* (S away from 2∞): Def(G_S) ≤ t − 1 looks like
  c = 1, but d(G_S) ≥ d is the ray-class rank, a bigger
  group; and c = 1 pays nowhere alone anyway (§1, c-alone
  ≥ 2, and c = 1 is a pre-registered kill, not half a
  shave).
- *Wild G_S* (S ⊇ {v | 2∞}, our S): d(G_S) includes the
  S-unit space, dim t + |S_K| (45 at C13) before any class
  contribution, local H² terms give an exact Def for that
  group, and finiteness is false in general (ℤ₂-extensions
  ramified at 2). GS there bounds relations from below —
  infinitude criteria — never d(Cl[2]) above. Finiteness
  cannot be rescued by root discriminants: unconditional
  Odlyzko threshold ≈ 23–24 and even GRH threshold ≈ 47–49
  sit below every root disc in §1 (63.48–171.25).

**Kill.** No S/T variant improves on Def(G_∅) ≤ t for the
group whose d is dim Cl[2]; the variants either worsen the
bound (+|T|), change the group (tame/wild), or lose
finiteness. Hajir–Maire cutting/splitting machinery proves
infinitude of quotients; run backwards it shaves nothing.

**Revival criterion.** A cited theorem bounding Def(G_∅)
itself — S = ∅, p = 2, ζ₂ ∈ K, signature (1, t−1) checked
line by line — by t − c with c at least the §1 c-alone
value for a named field (c ≥ 2 only at C13 is even a
literature-shaped ask; c ≥ 5 elsewhere is a new theorem),
equivalently Minkowski rank λ ≥ c / universal-norm subspace
dim ≥ c for that field. Any bound stated for G_S, G_S^T,
wild, narrow, or odd p is a group substitution and stays
killed. Even revived, payoff is δ_class ≤ B conditional on
unproved 2-tower finiteness, rank-bound only.

## 4. 2-part via small prime ideals (φ-dual) — kill (bound circular or astronomical)

**Claim.** Prime ideals of small norm span Cl/2Cl (dual:
every unramified quadratic character is detected by
Frobenius at a small prime), so enumerating small primes
and their relations bounds dim Cl[2] ≤ B.

**Arithmetic.** Finding prime classes spanning an
f-dimensional subspace of Cl/2Cl proves d ≥ f — a *lower*
bound. The upper bound needs a completeness theorem:
generation of Cl by prime ideals of norm ≤ X, equivalently
a least-inert-prime / effective Chebotarev bound for every
unramified quadratic (in a Hilbert class field of unknown
2-rank d, so the Chebotarev group itself is part of the
unknown). The two bounds on record:

- *GRH (Bach):* X = 12 (ln|d_K|)², i.e. ≈ 6.0·10⁴ (t9,
  ln|d_K| = 70.6) to ≈ 4.4·10⁵ (C19, ln|d_K| = 190.3);
  C13 ≈ 1.33·10⁵, t10 ≈ 8.0·10⁴ on record.
  Grenié–Molteni constant 4.01 improves this ~3×, still
  GRH. Circular here in the strong sense: GRH already
  gives the computed clgp (trivial, δ_class = 0
  conditional), so a GRH-conditional φ-dual bound is
  strictly weaker than what is on record and removes no
  label.
- *Unconditional (Minkowski):* every class has an ideal of
  norm ≤ (n!/nⁿ)(4/π)^{t−1}√|d_K|, log₁₀ of the cap =
  9.79 (t9) rising to 14.36 (C13), 28.32 (C19) — the
  10¹⁴–10²⁸ caps on record (polynomial-discriminant
  versions are worse). A factor base / prime enumeration
  to norm 10^9.8, let alone 10^28, in degree 17–37 is not
  a computation; Zimmert improves the constant, not the
  exponential in ln|d_K|. Unconditional effective
  Chebotarev least-prime bounds are larger still.

So the feasible cap is exactly the circular one, and the
unconditional cap is 5–23 orders of magnitude past feasible
enumeration. There is no intermediate cited bound on record.

**Kill.** Do not staff small-prime enumeration as a δ_class
upper bound at any field. (Small primes as *auxiliary
conditions* cutting an already-explicit candidate space are
a finisher on top of a presentation, wall1 Route 4 — not a
standalone route, and the candidate space is δ itself, §5.)

**Revival criterion.** A cited *unconditional* explicit
generation or least-inert-prime bound X(K) with constants
evaluated at our n, signature, ln|d_K|, landing at a
feasible norm cap (staffing gate: X ≤ 10⁶ and a priced
relation-certification plan in degree 2t−1, main-held serial
slot, cap pre-registered), plus the spanning-to-d ≤ B
derivation with f ≤ B pre-registered (f > B kills the rank
bound instead). A GRH bound, however small, does not revive.

## 5. Unramified-quadratic enumeration from ambient — kill (circular, wrong direction)

**Claim.** Enumerate unramified quadratics K(√α) from the
computed ambient; if only ≤ B independent characters appear,
δ_class ≤ B.

**Arithmetic.** Characters found span a subspace of
Hom(Cl[2], F₂) (resp. Cl_S), so f found proves d ≥ f, never
d ≤ anything. Saturation — "no more characters exist" — is
the whole content: from
1 → O_{K,S}^×/(O_{K,S}^×)² → K(S,2) → Cl_S[2] → 1,
the true ambient exceeds the computed ambient by exactly
dim Cl_S[2]_true − dim Cl_S[2]_computed = δ_class (given
δ_unit^hi = 0 and S-unit identification). A missing α has
(α) = 𝔞² with [𝔞] ∈ Cl_S[2] nontrivial: it is not in the
computed S-unit span *because* its class is the missing
datum. Enumerating the computed ambient therefore explores
a subspace of codimension exactly δ_class and cannot bound
its own codimension. Concretely at C13: candidate α lie in
ker V (expected unit span, dim 13), dyadic condition forces
coord in the 1-dim unramified line ⟨u0⟩ or 0, Route A
(u0-line) is dead at every t by the sign/product-formula
adjudication, and coord-0 α > 0 with Legendre −1 at an odd
𝔭 ∈ S_K is the R2 contingency — each such α gives shave
s += 1 against the GS bound d_GS (conditional on finiteness),
already counted in R2 with s-needed from §1. Outside that
mechanism, enumeration output is a lower bound on d: f > B
would *kill* the rank-bound leaf, f ≤ B proves nothing.

**Kill.** As an upper-bound route it is circular (saturation
≡ δ_class = f) and as a shave route it is R2, already
staffed as a pre-registered contingency of Slot V. Do not
staff a second enumeration under an R5 name.

**Revival criterion.** An independent completeness
certificate for the character space that does not assume
the computed class group — in practice quotient/full
certify (R4, Jason-gated) or an immunity proof (R3). A
found (★) α revives nothing here; it is scored under R2
with finiteness conditionality in the same sentence.

## 6. Subfield / norm tricks — kill (odd degree splits the 2-part)

**Claim.** Bound Cl_K[2] via a subfield F ⊂ K, norm maps,
or Galois-closure/resolvent structure, where F is smaller
and certifiable.

**Arithmetic.** n = deg K = 2t−1 is odd at every field
(17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37), so there is no
quadratic subfield, and any subfield F has both [F:ℚ] and
[K:F] odd (possible only where n composite: t11 n = 21,
C13 n = 25, t14 n = 27, t17 n = 33, t18 n = 35 — and stem
fields with full symmetric Galois group, the expected case
on record, have no subfields at all, point stabiliser being
maximal in S_n). Even granting a subfield: extension and
norm on class groups satisfy N ∘ j = [K:F] = odd ≡ 1
(mod 2), so j: Cl_F[2] → Cl_K[2] is split injective and

  dim Cl_K[2] = dim Cl_F[2] + dim (relative 2-part),

where the relative part (ker N on 2-torsion, up to the
split summand) is uncontrolled by F. Norm tricks thus
*lower*-bound d by the subfield contribution and leave
exactly a same-type relative δ_class problem; they cannot
upper-bound d by a certifiable smaller field. The quadratic
resolvent ℚ(√d_K) lives in the Galois closure, not in K,
and genus/ambiguous classes there are §7's trap. A small
Galois group (Frobenius, dihedral, …) with a structure
theorem for Cl[2] would be a different claim, with no
evidence on record and a Galois-group computation as its
entry ticket.

**Kill.** No subfield is known, the expected Galois group
forbids one, and odd-degree norm arithmetic structurally
cannot pay an upper bound. Do not queue a Galois-group
computation on spec.

**Revival criterion.** Both halves, in order: (a) a cited
mechanism needing a specific subfield/structure, with the
subfield or Galois group then verified (that verification
is a priced CAS design check, not paper); and (b) a cited
relative bound dim ker(N: Cl_K[2] → Cl_F[2]) ≤ B −
dim Cl_F[2] with Cl_F certified unconditionally. Half (a)
alone revives nothing.

## 7. Genus/ambiguous, Minkowski, analytic h_K — kill (documented traps, caps evaluated)

**Genus/ambiguous.** Quadratic genus theory (2-rank =
#ramified − 1; ≤ 6 ramified rational primes on record would
temptingly give ≤ 5) is for quadratic fields. K/ℚ is
non-Galois odd-degree: Chevalley's ambiguous class number
formula needs a cyclic prime-degree extension L/K, Rédei
matrices control relative-quadratic 4-ranks, and Fröhlich's
genus group is a *quotient* of Cl_K — it describes/lower-
bounds part of the class group, never upper-bounds Cl_K[2].
Fields with few ramified primes and large 2-rank exist
(class towers; Shafarevich Def = t is sharp, Mayer Ex. 5.1),
so no theorem dim Cl_K[2] ≤ f(#ramified) with f(6) ≤ B is
available. Correct use is bookkeeping only: genus/ambiguous
classes are generated by ramified prime ideals and already
die in Cl_S when S ⊇ ramified primes — they are not a shave
still to collect. Relative-quadratic transfer L = K(√d)
composes to multiplication by 2 = 0 on 2-torsion, losing
exactly the needed information.

**Minkowski/Zimmert generation.** Same caps as §4:
log₁₀ Minkowski cap 9.79 (t9) → 14.36 (C13) → 28.32 (C19)
from the field discriminant, worse from the polynomial
discriminant. Certified generation at that scale is the
documented infeasible route; it is also what bnfcertify is
already failing to do past log₁₀|d_K| = 25.9 (t8 success;
t9 30.64 expired), so Minkowski arithmetic re-derives the
R4 cliff, not a way around it. Regulator/Zimmert variant:
R_true = R_computed / index with R_computed = 1.98·10¹³
(C13), 7.53·10²⁶ (C19) against tiny universal lower bounds
at unit rank 12/18 — bounds the index by an astronomically
useless number (and δ_unit = 0 already settled the unit
half by φ, a sharper tool).

**Analytic h_K.** Paying via class number needs
v₂(h_K) ≤ B, for which h_K < 2^{B+1} is sufficient:
h_K < 8 (B = 2) up to h_K < 1024 (B = 9). Against that,
√|d_K| = 10^{15.32} (t9) to 10^{41.32} (C19), and analytic
upper bounds (Louboutin/Odlyzko type) are documented dead
ends at root discriminants 63–171: the regulator
cancellation that could make h_K small is precisely the
computed-regulator/index data, i.e. GRH-conditional input
or δ itself. Odlyzko discriminant bounds give finiteness
thresholds ≈ 23–24 unconditional / ≈ 47–49 GRH, below every
root disc in §1, so they do not even de-condition GS.
Asymptotic h_K ≪ |d_K|^{1/2}(log|d_K|)^{n−1} statements are
12–38 orders of magnitude from h_K < 2^{B+1} at these
fields; quoting one without evaluated constants is the trap.

**Kill.** All three stay killed; do not re-propose in any
swarm brief. Genus classes in S are bookkeeping, Minkowski
caps re-derive the certify cliff, analytic bounds miss the
target by orders of magnitude with circular inputs.

**Revival criterion.** A cited theorem bounding
dim Cl_S[2] *itself* (not a quotient, ambiguous subgroup,
or genus group) in terms of ramification/unit data with
hypotheses verified for signature (1, t−1), non-Galois
odd degree — or an explicit unconditional bound
v₂(h_K) ≤ B / generation cap X ≤ 10⁶ with constants
evaluated at the named field's n, root disc, ln|d_K|.
Asymptotics, quadratic-field formulas, and GRH constants
do not revive.

## 8. Revival gate (applies to every candidate above)

No R5 candidate gets a slot, a literature hunt beyond
producing the revival citation, or a Jason ask until a
one-page derivation is on record showing, for a named field:

1. the exact group bounded (Cl_S[2] / Cl[2] / Def(G_∅)),
   with S, p = 2, signature, and hypotheses checked;
2. arithmetic against §1: net margin gain ≥ s, or
   δ_class^hi ≤ B directly, or c ≥ c-alone — with B′/δ′
   re-derived whole if S moves, and σ/cond rows addressed;
3. every hypothesis named in the claim sentence (GRH,
   2-tower finiteness, B1/B2a provisional, rank-bound only);
   a GRH-conditional or finiteness-conditional number is
   labelled as such and never quoted as label removal;
4. if CAS is then needed: exact script/log/cap pre-registered,
   main-held, one heavy CAS at a time, missing RESULT =
   failure, no silent cap extension, certify asks to Jason
   as a priced menu (R4 rules unchanged).

Absent that page, the recorded outcome is the kill in §0,
and queue effort stays on R1–R4/R6.

## Friction footer

- Trouble: R5 candidates keep reappearing under new names
  (enlarged-S audit, auxiliary primes, genus shave, split-
  prime shave) after being killed in at least four sheets
  (queue v3 §3, shaving §3.3, grh_removal_plan §5, wall1
  Routes 3/5), because each kill lives in a different file
  from the brief that re-proposes it; "R5" also names two
  unrelated things (halving residual, risk register),
  inviting merged scopes. The wash/circularity in §§2/5 is
  especially easy to re-miss: e ≤ m and codim = δ_class
  look like progress until the margin arithmetic is written.
- Rule: R5 briefs cite this sheet's §0 table and must name
  which revival criterion they claim to meet, with the
  one-page derivation (§8) attached, before any slot is
  discussed; disambiguate R5 at first use in every brief;
  sibling sheets cite the §1 arithmetic table rather than
  recomputing s/c (the t14/t18 c-alone disagreement on
  record came from recomputation).
- Expected effect: no slot is spent re-deriving a wash,
  a sign error (+|T|), a circular saturation, or a
  Minkowski cap; δ_class effort stays on R1–R4/R6, and any
  genuine revival arrives as a cited theorem with evaluated
  constants, priced before it is staffed.
