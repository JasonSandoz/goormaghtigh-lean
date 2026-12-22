# swarm119 moonshot113 (swarm117 series) — Smith–Minkowski–Siegel mass formula / genus of quadratic forms for the missing generator / δ_class

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.
Stub was written first per brief, then filled. A killed moonshot is not
progress: H2 OPEN, closes=0, δ_paid unchanged, GRH labels whole.

## Idea

Encode the missing orbit-span generator (gap 1 at t12/t17/t18/C19) or the
δ_class defect as a representation problem for a quadratic form `Q`
(norm form of `K_t`, or a binary form attached to the relevant order).
The Smith–Minkowski–Siegel mass formula computes, purely from local
densities,

  Σ_{classes [Q'] in genus(Q)} 1/|Aut(Q')|  =  Π_p (local density at p),

and Siegel's theorem likewise gives the genus-averaged representation
numbers `r_genus(n) = Π_p β_p(n)`. Hope: if the local densities force
`r_genus(n) > 0` for the target `n` (e.g. `n = 1`, a unit / principal
generator), then a global representing element exists, paying δ_class
or producing the missing generator without saturation/Coleman.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md`, `drafts/theories/*.md`,
`drafts/theories2/*.md` for `mass formula|minkowski.siegel|genus of
quadratic|quadratic form genus`: 0 relevant hits (sole hit:
theories2/t17 "Minkowski/Siegel bounds" = geometry-of-numbers height
bound, different theorem). Not B1–B50 (no mass/genus-of-forms entry),
not moonshots 1–112: nearest neighbours are moonshot43 (lattice
sieving/CVP — search in a fixed lattice, no genus averaging),
moonshot59 (Kasteleyn/Arf — theta characteristics, not Siegel mass),
moonshot65 (Kudla theta lifting — automorphic cycles, not the
mass formula), moonshot90/93 (regulators). First candidates this lane
(tropical/Berkovich) were already killed in theories2 t01 / cited in
moonshots 20/46, so discarded before staffing.

## Cheap test (exact, python3, EXIT:0)

The flaw is structural and already visible in the smallest analogue:
mass/Siegel output is a **genus aggregate**, while the missing
generator / δ_class is a **principal-class** question. Local data
(Selmer conditions) determine the genus; the gap-1 / δ defect is
exactly the class-within-genus ambiguity. A genus with ≥2 classes is
a counterexample to the hoped implication.

Enumerated reduced primitive binary forms (exact integer arithmetic):

- D = −260: h = 8 classes:
  (1,0,65), (2,2,33), (3,±2,22), (5,0,13), (6,±2,11), (9,8,9).
- Genus characters at p ∈ {2,5,13} for the principal form (1,0,65):
  (+,+,+). For (9,8,9): a=9, 9≡1 mod 8 ⇒ χ₂=+1;
  (9/5)=+1, (9/13)=+1 ⇒ (+,+,+). **Same genus, distinct class**
  ((9,8,9) is reduced, a=9≠1, nonprincipal).
- Principal form represents 1; (9,8,9) has minimum 9
  (values 9x²+8xy+9y² ≥ 9 for (x,y)≠0), so `r_(9,8,9)(1)=0` while
  `r_principal(1)=2`. Yet both lie in the genus whose mass and
  Siegel-averaged representation numbers are fixed by local densities
  alone. Hence `r_genus(1)>0` cannot imply representation by the
  principal form — it is consistent with all the mass sitting on
  nonprincipal classes in the genus.

Control discriminants D ∈ {−84,−120,−132,−168,−180,−228} (h=4 each)
have principal genus of size 1, where the implication would hold —
confirming the obstruction is precisely genus size > 1, i.e. precisely
the un-paid class-group defect in H2, not a fixable constant.

Two further mismatches, either alone fatal:

1. **Indefiniteness/rank.** The `K_t` norm form is indefinite of rank
   ≥ 4 on the hard slices; Siegel mass then counts lattices in a
   genus (spinor genus subtleties included), still an aggregate over
   classes — it never names an element, a divisor, or Mumford
   coordinates. Producing the generator needs a point, not a weighted
   count of genera.
2. **Circularity.** The local densities are functions of exactly the
   local Selmer data already computed; the mass formula repackages
   them. Paying δ_class requires distinguishing principal from
   nonprincipal within the genus, which by the D=−260 example is
   information the local densities provably do not contain.

## Verdict: KILLED

Mass formula / genus theory cannot produce the missing generator or
pay δ_class: its output is invariant under replacing the principal
class by any other class in its genus (exact counterexample D=−260,
principal genus ⊇ {(1,0,65),(9,8,9)}), and that replacement is the
H2 gap itself. Do not re-staff as Siegel mass / genus averaging /
spinor-genus refinement (spinor genus only subdivides the aggregate;
the principal spinor genus can still contain multiple classes, same
argument). Live route remains orbit span gap-1 + saturation/Coleman
fusion and δ_class formalisation as already staffed.

RESULT swarm117_moonshot113 theory=smith_minkowski_siegel_mass_genus novel=1 counterexample_D=-260 principal_genus_size>=2 r_nonprincipal(1)=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0

## Friction footer

- Friction: first candidate (tropical/Berkovich) already killed in
  theories2 t01 and cited by moonshots 20/46/62; title-only scan of
  moonshots 1–112 missed it. Smallest fix: grep candidate keywords
  over theories/theories2 too, not just moonshot titles, before
  choosing — applied here for the mass-formula candidate (0 hits).
- Friction: genus-character code initially returned 0 for p | a
  (wrong representative); caught because principal-genus sizes looked
  degenerate, fixed by checking D=−260 characters by hand. Rule:
  verify one genus character triple manually before trusting the scan.
