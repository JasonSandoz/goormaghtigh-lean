# Batch P P17 — Cyclotomic factorwise lock (M16.5 paper test + M16.1 statement)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download/CAS run
(memory tight). `delta_paid=0`, closes=0, GRH/certify labels unchanged.
Every external claim is a **lead**, not a fact. Sources:
`drafts/swarm97_theories_batch_p.md:82` (P17 row);
`drafts/theories/t16.md` §0 (dead list + audited factorwise statement),
§1 (traps), M16.1 (`t16.md:196-235`), M16.5 (`t16.md:328-350`);
P00 evidence discipline (`drafts/batchP_P00_comparator.md`): every
entry below is a file:line pointer, verbatim text, hand derivation, or
BLOCKED — nothing by reputation.

## Verdict (split, as pre-registered)

Kill criterion, verbatim (P17 row):

> Kill M16.5 if no exact transplant statement. Q kills pre-registered:
> M16.1 if product class achievable with positive density; M16.3 if no
> exponent anomaly; M16.2 if sector hits at random rate. M16.4 queued
> behind cond2, not dispatched.

**M16.5: KILL** — no exact transplant statement exists whose hypotheses
are derivable from the desk equation; the only writable statement adds
a `p`-th-power-ideal hypothesis that the known factor constraints do
not imply (countermodel shape in §1). **M16.1: PASS to Batch Q** — the
mod-3 half is already decided dead on paper (§2, no Q slot needed);
the exact mod-`λ⁴` product-class statement and incompatibility
criterion are frozen in §3 for Q to execute. `RESULT` below is `1`
because the row deliverable (kill + frozen Q statement) is complete
and M16.1 survives to Q — it does **not** mean M16.5 is alive.
M16.2/M16.3: not executed here; Q kills restated in §4. M16.4: queued
behind cond2, not dispatched. Dead list (bare sieve `p | Φ_d(y) ⇒
p = 1 mod d`, Jacobian factorisation, composite-`t` pullback,
Zsigmondy+Pell — `t16.md:9-20`) not revived.

## Ceiling / venue

**BYPASS-shaped, Branch A only** (P17 row), split by part.
M16.5 ceiling was "bypass BDDF at prime `t`" (`t16.md:348-350`) —
now 0, killed. M16.1 if Q finds zero admissible tuples at some
`t ∈ {6,8,9,12,16,18}`: kills that Branch A slice (`y = 0 mod 12`)
with a finite check over the 81-element ring `Z[ω]/(9)`, in-repo
unconditional for that slice and LTS-cheap if formalised
(`t16.md:233-235`); if tuples survive only on thinner `(y mod 36,
x mod 9)` classes, payoff is a new proved congruence for the sieve,
not a kill. It pays no `delta_class` (it bypasses the class group
for that slice, or does nothing), touches no Branch B curve
(C7/C13/C19) and no `t17` wall, and `delta_paid` stays 0 until a
Q result is composed and checked in-tree. LTS direct ceiling today:
0 — this file is a statement freeze, not a formalisation.

## 1. M16.5 Kummer transplant at `t = 13`: paper test, KILL

Setup as proposed (`t16.md:330-339`): `p = 13`, `Φ₁₃(y) | R₂₆(y)`,
`N_{Q(ζ₁₃)/Q}(y − ζ₁₃) = Φ₁₃(y)`, compositum `Q(ζ₁₃, ω)`, Kummer's
lemma (regular `p`, unit `≡` rational integer mod `p` ⇒ `p`-th power)
to force `y − ζ₁₃ = unit · β¹³`-shape. Three independent gaps, any
one fatal:

**(a) Premises unaudited at `t = 13`.** The repo-verified factorwise
statement (pairwise coprime `Φ_d(y)`, each an Eisenstein norm on a
solution) holds only for `t ∈ {6,8,9,12,16,18}`, i.e. `2t = 2^a 3^b`,
Branch A (`t16.md:26-33`). `t = 13` (`2t = 26`) is outside it, so
"pairwise-coprime to sibling factors" and "`Φ₁₃(y)` is an Eisenstein
norm" (`t16.md:334-335`) are asserted, not audited, at the test point.
The factor-3 trap (`t16.md:66-70`) is exactly the warning that these
do not transplant for free.

**(b) Kummer's lemma does not typecheck on our object, even granting
(a) and granting regularity of 13 arguendo** (regularity itself is an
external lead here — no in-tree pointer; per P00 it would be
`BLOCKED fetch-needed: class-number/regularity certificate for
Q(ζ₁₃)` if ever needed, and no import is proposed). Unit form:
`y − ζ₁₃` is not a unit (`N = Φ₁₃(y) > 1` for `y ≥ 2`). Ideal form:
consumes a `p`-th-power ideal, i.e. needs
`H₁₃ : (y − ζ₁₃) = 𝔟¹³` for some ideal `𝔟` (in `Q(ζ₁₃)` or the
compositum). Nothing in the desk equation produces `H₁₃` — this is
t16's own honest pricing (`t16.md:340-347`): "`Φ_p(y)` is a norm from
`Q(ω)`, not a `p`-th power in `Q(ζ_p)`; no step currently produces
the `p`-th-power ideal that Kummer's lemma consumes."

**(c) `H₁₃` is not implied by the known factor constraints —
countermodel shape (hand-checkable).** The constraints a solution
would impose on a prime `q | Φ₁₃(y)` are: `ord_q(y) = 13` (so
`q = 1 mod 13`, or `q = 13`) and, from the Eisenstein-norm side,
`q = 1 mod 3` (or `q = 3`, exponent of `q = 2 mod 3` even). Both are
conditions on `q` mod 39 / exponent parity — orthogonal to exponent
mod 13. Concretely `q = 79` is prime, `79 = 1 mod 39`, `(Z/79)^×` is
cyclic of order `78 = 6·13`, so elements of order 13 exist; lift one
to `y` with `y = 0 mod 12` (CRT, moduli coprime) and
`v₇₉(Φ₁₃(y)) = 1` (choose the lift mod `79²` off the unique Hensel
lift; `Φ₁₃` is separable mod 79 since `79 ≠ 13`). This `y` satisfies
every known factor constraint at `q` (`q = 1 mod lcm(3,13)`, first
power, norm-compatible) yet the prime ideal above 79 in `Q(ζ₁₃)`
dividing `(y − ζ₁₃)` occurs to exponent 1, not `0 mod 13`; adjoining
`ω` does not fix this (ramification index 1 above `q ≠ 3`, so
exponents are unchanged in the compositum). Hence `H₁₃` would have
to be assumed, not derived — and assuming it is assuming a
13th-power shape stronger than anything the equation gives. (This
`y` is not claimed to be a solution; it refutes the implication
"known constraints ⇒ `H₁₃`", which is the transplant step.)

Therefore no exact transplant statement with derivable hypotheses
exists. **M16.5 KILL**, per criterion. The FLT-regular formalisation
(`t16.md:128-142`) remains a formalisation-architecture template
only, never an applicable lemma here; do not re-staff M16.5 under a
different prime conductor without a derivation of the analogue of
`H_p` — that derivation, not regularity, is the missing step.

## 2. M16.1 mod-3 half: already dead on paper (no Q slot)

Notation (from `t16.md:196-210`): `t ∈ {6,8,9,12,16,18}`,
`D_t = {d > 1 : d | 2t}`, `τ = |D_t|`, Branch A `y = 0 mod 12`,
`y ≥ 12`, desk equation `x² + x + 1 = R_{2t}(y) = ∏_{d∈D_t} Φ_d(y)`,
`ω = e^{2πi/3}`, `λ = 1 − ω`. On a solution, `x − ω = ∏ α_d` in
`Z[ω]` with `N(α_d) = Φ_d(y)`, `α_d` pairwise coprime (audited
premises, `t16.md:26-33`; conditional on the equation — never assert
on non-solution slice points, `t16.md:71-77`). Normalise each `α_d`
*primary*: `α_d ≡ 2 mod 3` (possible since `3 ∤ Φ_d(y) = 1 mod 12`).

Two bookkeeping facts the Q statement must respect:

- **Global unit.** Renormalising each factor multiplies the product
  by a unit: `∏ α_d^{prim} = U·(x − ω)` for some `U ∈ μ₆`, not
  `= x − ω`. Any statement omitting `U` is false as stated.
- **Conjugation survives primary normalisation** (`2 mod 3` is
  real), so the sign pattern `s_d ∈ {±1}` (`α_d` vs `ᾱ_d`) is a real
  variable — but only visible beyond mod 3.

Mod 3: `∏ α_d^{prim} ≡ 2^τ (mod 3)`, and `x² + x + 1 ≡ ∏ Φ_d(y)
≡ 1 (mod 3)` forces `x ≡ 0` or `2 (mod 3)` (already known, no new
information). Both classes are achievable for both parities of `τ`,
with `U` then forced (units inject mod 3 — six distinct residues):
`x ≡ 0`: `U = −ω²` if `τ` even, `U = ω²` if `τ` odd
(check: `(−ω²)(−ω) = 1`, `ω²(−ω) = −1 ≡ 2`);
`x ≡ 2`: `U = ω` if `τ` even, `U = −ω` if `τ` odd
(check: `ω(2 − ω) = 1 + 3ω ≡ 1 (mod 3)`).
All `2^τ` sign patterns survive mod 3. So the product class is
achievable with positive density (every admissible `x mod 3`, every
sign pattern) at every `t`: **M16.1 dead at modulus 3**, exactly the
`t16.md:222-224` outcome. The one piece of structure worth carrying
to `λ⁴`: `U` is *forced* by `(τ parity, x mod 3)` — it is not a free
variable in the finer test. `τ` values: `t=6,9,16 → 5`; `t=8 → 4`;
`t=12 → 7`; `t=18 → 8` (divisor counts of `2t`, hand-checked).

## 3. M16.1 mod-`λ⁴` statement, frozen for Batch Q

`λ² = −3ω`, so `(λ⁴) = (9)` as ideals; work in `Z[ω]/(9)`
(81 elements), which is the canonical form of mod-`λ⁴`.
For `y₀ ∈ {0, 12, 24}` (the classes of `y = 0 mod 12` mod 36;
`Φ_d(y) mod 9` depends only on `y mod 9 ∈ {0,3,6}`) and `d ∈ D_t`,
define the admissible lift set

```
S(t,d,y₀) = { a ∈ Z[ω]/(9) : a ≡ 2 (mod 3),  N(a) ≡ Φ_d(y₀) (mod 9) }.
```

**Statement M16.1-λ⁴(t)** (the incompatibility claim Q tests):
for every `y₀ ∈ {0,12,24}`, every `(a_d) ∈ ∏_{d∈D_t} S(t,d,y₀)`,
every sign pattern `s ∈ {±1}^{D_t}` (`a^{+1} = a`, `a^{−1} = ā`),
and every `x ∈ Z/9` with `x mod 3 ∈ {0,2}` and
`x² + x + 1 ≡ ∏_{d∈D_t} Φ_d(y₀) (mod 9)`,

```
∏_{d∈D_t} a_d^{s_d}  ≠  U(τ, x mod 3) · (x − ω)   in Z[ω]/(9),
```

with `U` the forced unit from §2. This is a *necessary* condition
for a Branch A solution at `t` (actual `α_d mod 9` lie in `S`,
actual sign pattern and `x mod 9` satisfy the equation), so:

- **Payoff criterion:** M16.1-λ⁴(t) true for some `t` ⇒ no Branch A
  solution at that `t` (whole-slice kill). If `S(t,d,y₀) = ∅` for
  some `(d,y₀)`, report separately — that already kills the `y₀`
  class and is stronger than the product test.
- **Q kill criterion (pre-registered, exact form):** if for *every*
  `t ∈ {6,8,9,12,16,18}` at least one admissible tuple
  `(y₀, (a_d), s, x)` satisfies the equation, M16.1 is dead at
  `λ⁴` (finite modulus: one tuple = positive-density set of
  `(x mod 9, s)` classes, the `λ⁴` analogue of `t16.md:230-233`).
  Partial survival (tuples only on a strict subset of `(y₀, x mod 9)`
  classes, thinner than Branch A + `x mod 3 ∈ {0,2}`) is not a kill
  and not a payoff claim by itself: Q reports the exact surviving
  classes; parent prices whether the thinning is new.
- **Scope guard:** pairwise cubic-reciprocity constraints
  `(α_d/α_e)₃` are *not* in this statement. If the product class is
  achievable, M16.1 as stated is dead; a reciprocity refinement is a
  new moonshot needing its own statement, not a silent revival.
- **Q execution spec (light script, not run here):** enumerate
  `Z[ω]/(9)` (81 elts), filter `S(t,d,y₀)`, loop `y₀` (3) × sign
  patterns (≤ 2⁸) × `x` (9) per `t`; report tuple count and
  surviving `(y₀, x mod 9, s)` classes per `t`, RESULT + EXIT.
  Mutation controls, all must behave or the run is void:
  (i) dropping `a ≡ 2 (mod 3)` must produce satisfying tuples
  (else over-constrained/buggy); (ii) `x ≡ 1 (mod 3)` must yield
  zero tuples (norm mod 3); (iii) reducing any satisfying tuple
  mod 3 must reproduce the §2 forced-`U` table. Contrapositive
  shape only: never assert `N(α_d) = Φ_d(y)` on non-solution
  slice points (`t16.md:71-77`).

## 4. Restated Q kills (not executed in Batch P)

- M16.3: kill if no exponent anomaly vs random baseline in the
  `Φ_d(y)` prime-exponent census (`t16.md:284-295`); conditional
  spectral input cannot beat the existing spectral tail.
- M16.2: kill if sector hits at random rate (`t16.md:255-269`);
  dispatch only if M16.1-λ⁴ shows near-incompatibility
  (`t16.md:380-381`).
- M16.4: queued behind cond2, not dispatched (`t16.md:303-326,383`).

RESULT batchP_P17=1 verdict=KILL m16_5=KILL m16_1_mod3=KILL m16_1_lambda4=PASS_to_Q delta_paid=0

Friction footer: two traps in the source text would have silently
corrupted a naive dispatch — M16.5 asserts factorwise coprimality/norm
at `t = 13`, outside the audited `2t = 2^a3^b` set, and M16.1's
"product class" omits the global unit `U` created by primary
renormalisation (without `U` the mod-3 test looks spuriously
incompatible, since `2^τ` is rational mod 3 and `x − ω` is not).
Rule: every factorwise-lock brief must state (i) the audited `t` set
its premises cover, (ii) where the renormalisation unit goes, and
(iii) whether conjugation is fixed by the normalisation — before any
enumeration is staffed. Secondary: the P17 row bundles a kill (M16.5)
with a spec freeze (M16.1), so a single PASS/KILL verdict cannot
carry it; split verdict + `RESULT=1` for deliverable-complete was
used here, matching P07's split shape — rule: rows bundling kill +
freeze should pre-register the split RESULT form in the queue.
Memory-tight respected: queue row + t16 + P00 read, one write;
no git/Lean/heavy/GHA/download.
