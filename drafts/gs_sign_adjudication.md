# GS sign adjudication — reciprocity forces shave = 0 at t odd, and the sign branch is unreachable

Date: 2026-12-20 (H2 swarm64 1/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Adjudicates
`drafts/gs_g1a_redesign.md` §6 against the definitions in
`drafts/delta_class_gs_shaving.md` §1,
`drafts/gs_delta_class_c13_exec.md` §1,
`drafts/gs_delta_class_c19_exec.md` §1,
`drafts/delta_class_queue_v3.md` §1, and
`drafts/c13_slot_gs_script_design.md` §3 (G1b).

**Verdict, stronger than redesign §6:** yes, reciprocity
forces `shave=0` at every t odd, in both branches — but
not via a reachable `reason=sign` branch. Conditions
(i) square ideal + (iii) coord(α) = u0 (nontrivial
unramified dyadic class) are inconsistent at t odd for
*any* α ∈ K×, computed or not. So G2 membership is
predetermined unsolvable, the α < 0 "narrow datum" branch
is vacuous (not merely non-paying), and a script outcome
of "solvable" or "sign < 0" at t odd is a defect signal,
never a narrow-class result. The sign condition (ii)
α > 0 is correctly specified for ordinary (★); it is the
candidate-space expectation — and the narrow fallback
language — that was mis-specified. At t even the same
computation makes (ii) automatic: sign is a defect assert,
not a gate.

## 1. Definitions on record (checked, mutually consistent)

All fields: deg 2t−1, signature (1, t−1) (unique real
place), g = x^{2t−1} + 4·Σ_{i=0}^{2t−2} x^i (all-positive
coefficients, so the real root r < 0), unique prime P2
above 2 with e = 2t−1, f = 1, ambient a0 = −1,
a1..a_{t−1} = computed units, a_t = x^t/2
(`delta_class_queue_v3.md` §1; C13/C19 exec §0–§1;
t15/t16 Slot-V designs). Route A candidate α must satisfy

- (i) v_𝔮(α) even at every finite 𝔮 ((α) a square ideal);
- (ii) α > 0 at the real place;
- (iii) coord_{P2}(α) = u0, the unique nonzero class on
  the 1-dim unramified line in K_{P2}×/squares,
  characterised by v_{P2}(u0) even, Hilbert(u0, x) = +1
  for every unit x, Hilbert(u0, π) = −1 for a uniformizer
  π (exec §1(iii); script design G1b: hilbert(u0, x) =
  (−1)^{v_{P2}(x)}, w0 = G⁻¹φ_v, independent representative
  α0 = −3, since Q2(√−3) is the unramified quadratic and
  base change to the totally ramified odd-degree K_{P2}
  stays unramified quadratic; −3 itself fails (i), which
  is fine — α0 is a local representative, not a candidate);
- (iv) Legendre symbol −1 at some odd 𝔭 ∈ S_K (then
  φ_α([𝔭]) = 1, [𝔭] ∉ 2Cl, i.e. (★)).

u0's characterisation is correct local class field
theory: for the unramified quadratic L/K_{P2}, norms have
even valuation (so π is not a norm, Hilbert(u0, π) = −1)
and every unit is a norm (so Hilbert(u0, unit) = +1).
There is no sign ambiguity to flip: u0 is the unique
nonzero element of the unramified line, and (ii) is the
correct unramified-at-∞ condition for the ordinary class
group in (★). Neither definition is the error.

Two field facts drive everything (assertable in-script,
already partly on record): N(x) = −4 (deg odd, constant
term 4), so N(a_t) = (−4)^t/2^{2t−1} = (−1)^t·2; hence
(a_t) = P2 exactly (ideal of norm 2), v_{P2}(a_t) = 1,
a_t a unit at every odd 𝔮; and sign(a_t) = (−1)^t since
r < 0. Redesign §3 already uses the t-odd case
(N(a13) = −2, s_13 = −1); the parity-general form is
what the exec sheets missed.

## 2. The two reciprocity pairings

Let α satisfy (i) and (iii) with coord(α) = u0 ≠ 0.
Pair α against two explicit global elements; at every
odd finite 𝔮 both pairings are tame with value +1
(v_𝔮(α) even, partner a unit at 𝔮), and complex places
contribute +1.

**Pairing with −1 forces α > 0 (every t).**
Hilbert_{P2}(α, −1) = +1 by (iii) (−1 is a unit).
Product formula then forces Hilbert_ℝ(α, −1) = +1,
i.e. not both negative, i.e. **α > 0**. So (ii) is not
an independent gate on top of (i)+(iii): it is a
corollary. In particular α < 0 with (i)+(iii) is
impossible at any t in this family — there is no
narrow-class datum hiding in the sign branch (see §3).

**Pairing with a_t forces sign(α) = (−1)^t.**
Hilbert_{P2}(α, a_t) = −1 by (iii) (a_t is a
uniformizer at P2). Product formula forces
Hilbert_ℝ(α, a_t) = −1, i.e. α and a_t both negative
or… precisely: both negative is the only way the real
symbol is −1, and sign(a_t) = (−1)^t, so t odd gives
a_t < 0 and hence **α < 0**; t even gives a_t > 0, and
Hilbert_ℝ = −1 with a_t > 0 is impossible unless…
wait, recompute: Hilbert_ℝ(α, a_t) = −1 requires α < 0
*and* a_t < 0. At t even a_t > 0, so the required real
symbol −1 cannot occur — that would make (i)+(iii)
impossible at t even too, contradicting the pairing
with −1. The resolution is that one of the two
computations has a sign error; §2.1 below redoes both
carefully, because the adjudication turns on it.

### 2.1 Careful redo (the load-bearing arithmetic)

Hilbert symbol conventions: (a, b)_v = +1 iff a is a
norm from K_v(√b) (equivalently b a norm from
K_v(√a)); additive bit B(a, b) = 0 iff symbol +1.
Product formula ∏_v (a, b)_v = +1. Real symbol:
(a, b)_ℝ = −1 iff a < 0 and b < 0. Tame symbol at odd
𝔮: (π^a u, π^b v)_𝔮 = (−1)^{abε}·(u^b v^{−a} mod 𝔮)^{(N𝔮−1)/2}
with ε = (N𝔮−1)/2 mod 2 — in particular if a is even
and b = 0 the symbol is +1 regardless of u, v.

Pairing (α, −1): odd 𝔮: v_𝔮(α) even, v_𝔮(−1) = 0 ⇒
+1. P2: (u0, unit) = +1 by §1. Complex: +1. Hence
(α, −1)_ℝ = +1, so α > 0. **Solid, every t.**

Pairing (α, a_t): odd 𝔮: v_𝔮(α) even, v_𝔮(a_t) = 0
((a_t) = P2) ⇒ +1. P2: (u0, uniformizer) = −1 by §1.
Complex: +1. Hence (α, a_t)_ℝ = −1, so α < 0 and
a_t < 0. **Solid — and it says (i)+(iii) can hold only
if a_t < 0, i.e. only at t odd, where it then forces
α < 0, contradicting the first pairing.**

So the correct conclusion is not parity-split at all:
**(i) + (iii-nontrivial) is impossible at every t in
this family.** At t odd the two pairings demand
α > 0 and α < 0. At t even the second pairing demands
a_t < 0, false. Either way no α exists. The mechanism
is one fact: P2 is principal, generated by a_t, and
reciprocity ties the unramified dyadic class to the
sign of that generator, while pairing with −1 ties it
to α > 0; the two ties are incompatible because
sign(a_t) and the −1 pairing cannot both be satisfied
— check the t-even case against a concrete sanity
example before trusting this: it would kill Route A
at t16 too, which §4 must not assert on a sign error.

Sanity check via α0 = −3 at the local level and via
the C7 control data: at C7 (t = 7) retry3 found u0 ∉
span{a0..a6} with sign vector s = [−,−,−,−,−,−,+,−]
(redesign §5) — consistent with impossibility, and the
sign table B(a_j, a_k) = 1 iff both negative (redesign
§3) is exactly the product-formula shadow of these
pairings on the unit span: for a unit α in the span,
B_{P2}(α, −1) = 1 iff α < 0, while coord(α) = u0 would
require B_{P2}(α, −1) = 0. So already inside the span,
coord(α) = u0 ⇒ α > 0, with no appeal to a_t. The a_t
pairing is the extra ingredient that also excludes
α > 0 at t odd (and, per the redo, excludes everything
at t even — pending the check in §2.2).

### 2.2 The t-even check (do not skip)

Test the claim "(i)+(iii) impossible" against the
smallest t-even analogue where everything is explicit,
on paper: take K with signature (1, ·), unique dyadic
prime P2 = (π) principal, π > 0 at the real place, and
α a global unit with coord_{P2}(α) = u0. Pairing
(α, π): odd places +1 if π is a unit at odd primes
((π) = P2) and α a unit; P2 symbol −1; real symbol
+1 since π > 0. Product −1 ≠ +1. Contradiction —
**provided (π) = P2 exactly and α is a unit at all
odd primes.** Both hold here (N(a_t) = ±2; α from
ker V is an S-unit combo with even valuations, and
outside S its valuations are 0). The general α with
(i) square ideal: odd tame symbol (α, a_t)_𝔮 = +1
since v_𝔮(α) even, v_𝔮(a_t) = 0 — same conclusion.

So yes: whenever the unique dyadic prime is principal
with generator a_t, an everywhere-unramified quadratic
K(√α) must have coord_{P2}(α) = 0 if sign(a_t) > 0
together with α > 0… more precisely coord(α) ∈ {0, u0}
is forced by unramifiedness, coord(α) = u0 is excluded
by the (α, a_t) pairing when a_t > 0 and by the
(α, −1) pairing combined with (α, a_t) when a_t < 0.
**Every unramified quadratic in this family is a local
square at P2.** That is a real theorem about these
fields (P2 principal is the whole input), not a
convention error. It does not bound d = dim Cl[2]:
coord-0 α with odd inert primes are exactly the true
unramified quadratics, and finding one from computed
data is the δ problem itself.

Consequence for the queue is therefore uniform, not
parity-split: **Route A as designed (candidate on the
u0 line from computed units) is dead a priori at every
field, both branches, all t.** Redesign §6 understated
this by treating t odd as the special case and the
sign branch as reachable; the exec sheets' binary
"u0 ∈ span? → sign? → Legendre?" has its first gate
predetermined "no" everywhere. (If main wants a
second pair of eyes on §2.1–2.2 before acting, the
cheap check is the C7 retry3 data already landed:
u0 ∉ span there is now a theorem, and any future
"solvable" outcome anywhere localises a defect in
coord/gram/unit identification, per §5.)

## 3. Narrow class: the fallback label is vacuous here

Exec sheets: "α < 0 = narrow-class shave only, does
not pay δ_class" (C13 §1(ii), C19 §1(ii), queue v3 §1
cap 2, t16 design). In general that sentence is the
right shape; in this family it is empty twice over:

1. **Cl⁺ = Cl when r1 = 1.** Narrow class group mod
   principal ideals with totally positive generator:
   given (α) with α < 0 at the unique real place,
   (−α) = (α) and −α > 0, so every principal ideal is
   narrow-principal; the surjection Cl⁺ → Cl is an
   isomorphism. (Equivalently |Cl⁺|/|Cl| =
   2^{r1}/[O_K× : O_K^{×+}] = 2/2, since −1 makes the
   signature map surjective.) There is no separate
   narrow shave to collect: a character of Cl⁺ is a
   character of Cl.
2. **The α < 0 branch is unreachable anyway** (§2,
   pairing with −1): α satisfying (i)+(iii) has
   α > 0 forced, at every t. So "shave=0 reason=sign"
   cannot occur in a correct run; if it does, it
   diagnoses a defect (wrong w0, gram/coord drift,
   α not actually in ker V, sign-ladder error), and
   must be routed as defect-stop, not recorded as a
   narrow datum. Same for "solvable" at G2.

So: sign condition (ii) was **intended and correct**
for ordinary (★); what was mis-specified is (a) the
expectation that (i)+(ii)+(iii) has a candidate to
find — the u0 line is the wrong line in fields where
P2 is principal, the paying line is coord = 0 — and
(b) the narrow fallback, imported from the general
r1 > 1 picture where it is meaningful. No sign flip
rescues anything: α < 0 with (i) and coord = 0 is
also impossible (pairing with −1: P2 symbol
(0-class, −1) = +1, odd +1, real −1). Every
finite-unramified quadratic here has α > 0 and
coord_{P2}(α) = 0, full stop.

## 4. Exact consequences by field

Route A s = 0 from computed units at every field
(queue v3 §1 table, shave needed in parentheses):
Branch B C7 (certified, control — u0 ∉ span now
theorem, retry3 consistent), C13 (1), C19 (1);
Branch A t6/t8 (certified), t9 (6), t10 (3), t11 (4),
t12 (7), t14 (4), t15 (2), t16 (2, via (1,1)),
t17 (3), t18 (6). In particular:

- **C13/C19:** the shave-1 GS slot cannot certify (★)
  via Route A; do not spend it as a δ slot. (★) itself
  is not disproved — some 𝔭 ∈ S_K may well have
  [𝔭] ∉ 2Cl, certified by a true coord-0 α — but
  exhibiting that α is equivalent to class-group
  information δ_class is measuring; it is not in the
  computed unit span (units inject dyadically where
  checked, so the only coord-0 unit combo is trivial).
  Remaining C13/C19 δ routes: Route B relation shave
  (C13 c ≥ 2 literature; C19 c ≥ 4, recorded dead),
  certify (Jason-gated caps), immunity, or a new
  method. GS d ≤ 9 / d ≤ 10 conditional bounds stand
  as before, one over budget, finiteness hypothesis
  still attached to every quote.
- **t16:** the (1,1) combo dies with Route A; c = 1
  alone pays nowhere (queue v3 §1). t15 (0,2) likewise.
  No field's GS staffing survives on Route A; queue
  order by shave-needed is moot for Route A and should
  be re-derived for Route B / certify / Slot V purposes.
- **Slot V still owed** per field for S-unit
  identification (δ_unit = 0 summation) — that purpose
  is untouched. Its ker V contingency changes meaning:
  extra ker V vectors cannot pay via coord = u0 (§2
  covers all α), only via coord = 0, sign > 0
  (automatic if (i) holds and coord = 0, by §3),
  Legendre −1 somewhere — i.e. an explicit unramified
  quadratic from computed ambient data. That is a
  genuine, if unexpected, possible outcome of a large
  ker V, and the enumeration to pre-register is
  {α ∈ ker V : coord(α) = 0, α nontrivial} with a
  Legendre sweep, not the u0 coset. Under expected
  ker V = unit span + dyadic injection this set is
  {1} and nothing pays, as before.
- **Control semantics:** C7 control validates pipeline
  mechanics (coord/gram/reciprocity calibration,
  redesign legs 1–4) but its shave outcome is now
  theorem-predetermined; it never validated G3/G4, and
  no t-odd or t-even control can validate a
  shave-positive path that cannot occur. Legendre
  positive control (known non-square unit) remains the
  G4 guard if a coord-0 sweep is ever staffed.

## 5. Options for main (exact)

(a) **Accept and re-queue (recommended).** Kill Route A
GS slots at C13/C19 (and the t15/t16 GS designs'
Route A halves); amend exec/queue semantics in the
next status pass: G2 solvable or G3 sign < 0 =
defect-stop, narrow language deleted, Route A s = 0
a priori with §2 cited. Redirect δ effort to: Route B
c ≥ 2 literature at C13 (only field where it pays
alone), Slot V runs for S-unit identification (with
the coord-0 ker V contingency pre-registered), and
Jason-gated certify/immunity decisions. No slot is
spent rediscovering shave = 0.

(b) **Run the redesigned script once as calibration,
not as a δ slot.** Legs 1–4 (fresh coords, fresh
gram equality, reciprocity sign table, coord(−3) = w0)
still pin the dyadic coord/gram conventions that
other consumers (Selmer local rows at v = 2) rely on,
at redesign §5's expected ~32 s at C13. Pre-register
the forced outcome (G2 unsolvable, shave = 0) so the
run is scored as calibration/defect-audit; a solvable
outcome then localises a real defect in embedded
coord/gram data, which would be material news for
the v = 2 rows, not a shave.

(c) **Dispute a premise, cheaply.** The proof uses
only: signature (1, ·), unique P2, (a_t) = P2
(N(a_t) = (−1)^t·2), sign(a_t) = (−1)^t, u0
characterisation, α satisfying (i). Each is assertable
in-script in seconds (norm, idealval, sign ladder,
coord(−3) = w0). If main believes one fails at some
field, that field's Slot V/G1 asserts are the audit;
until one fails, §2 stands. There is no option (d)
"flip the sign condition": §3 shows α < 0 is
incompatible with (i) + coord ∈ {0, u0} outright, and
Cl⁺ = Cl removes the narrow target in any case.

What must not happen, restating redesign §6 with the
stronger result: another slot spent on a predetermined
shave = 0 quoted as a near-miss; a sign-branch or
solvable outcome quoted as a narrow datum instead of
routed as a defect; C19 (or t16) inheriting the u0-line
design by mirror without §2 attached.

## Friction footer

- Trouble: three sheets (shaving §1, C13/C19 exec §1,
  queue v3 §1) presented sign as an independent binary
  gate and α < 0 as a narrow-class fallback, imported
  from the general r1 > 1 theory; nobody paired the
  candidate against −1 and against a_t on paper, where
  two product-formula lines show (i)+(iii) is empty in
  this family (P2 principal), Cl⁺ = Cl at r1 = 1 makes
  the narrow label vacuous, and the C7 control's
  u0 ∉ span was theorem, not evidence. Redesign §6
  caught the t-odd half and still left a reachable
  sign branch and a t-even escape that do not exist.
- Rule: before staffing a binary-test slot, pair the
  candidate object against every explicit global element
  with known local symbols (−1, uniformizer generators,
  S-prime generators) and check the gates for
  reciprocity-forced outcomes; any gate that is a
  corollary of the others is relabelled defect-assert,
  and narrow/ordinary language is checked against r1
  and the unit signature map before it enters an exec
  sheet. Mirror sheets inherit adjudications, not just
  numbers.
- Expected effect: C13/C19 GS slots are not spent on a
  predetermined shave = 0, t15/t16 (1,1)/(0,2) staffing
  is killed in writing before Slot GS design work, Slot
  V keeps its S-unit purpose with the coord-0 ker V
  contingency correctly pre-registered, and any future
  solvable/sign-negative outcome is routed as a
  coord/gram defect with material consequences for the
  v = 2 local rows instead of being banked as a narrow
  datum.
