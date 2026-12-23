# lane132_2 — theory audit: does fake-Selmer coset restriction replace the sixth generator in Stoll cond2/sieve?

Head `acb7a26`. Scope ONLY theory audit. No commit, no Lean, no heavy CAS.
Artefacts audited: `drafts/lane129_moonshot265.md`,
`drafts/lane130_1_moonshot265_verify.md`, `drafts/lane130f_moonshots292_296.md`
(292), `drafts/lane131_3_m265.md` (R3/R5 statement-only),
`drafts/lane131_9_c19.md`, `drafts/bruin_stoll_fake_selmer.md`,
`drafts/stoll_bypass_design.md`, `drafts/design_delta_class_fix.md`,
STATUS lane131/lane130/lane123 folds. Check script
`drafts/lane132_2_theory.py`, log `drafts/lane132_2_theory.log`, EXIT:0,
21 checks (finite logic + counterexamples; beta/Lambda not recomputed —
lane130_1/131_3 already did, by two other paths).

## Verdict first

**Split verdict — "cond2/sieve" conflates three different consumptions,
and the answer differs by which one is meant. closes=0, span 5/6,
delta_paid=0 at C19, GRH=1 throughout.**

1. **MW-sieve coset consumption: YES, legitimately replaces the sixth
   generator — conditionally.** If the hypotheses in §4 hold (in
   particular `delta_total = 0`, i.e. GRH kernel identification, not
   merely `delta_class ≤ B`), then every rational point satisfies
   `[P−∞] ∈ Γ_known + 2J(Q)` (p=7 alone), and in fact
   `[P−∞] ∈ {0,D0} + 2J(Q)` (5-prime cover lane131_9 / 9 drop primes
   lane130f-292). A sieve only needs this explicit finite coset
   containment: reductions land in the computable set
   `Γ_ℓ + 2J(F_ℓ)` (resp. `{0,D0}_ℓ + 2J(F_ℓ)`) at every good ℓ,
   with no sixth generator, no finite-index certificate, and **no
   saturation of Γ_known**. This is exactly the step that
   "cond1-at-Γ fails by dimension 5<6" was blocking, and the fake-Selmer
   restriction is a valid substitute for that step.
2. **Stoll Thm 2.1 cond1/cond2 as actually consumed in this repo
   (Γ=⟨D0⟩, p=2): NO replacement needed and none provided.** The sixth
   generator was never an input there: C19 export has s=kerDim=6,
   kerSigmaDim=0, cond1=1 (solve121 export, isoUsed=0,
   kerDimUpper=6), and cond2 finite layer already discharged
   (prod N=200, cond2=1, GRH=1; STATUS/OBLIGATIONS), modulo the
   S1a/S1b/S1c identification labels. The p=7 point exclusion says
   nothing about cond2's q-set (2-adic halves, not rational points),
   so it neither discharges nor strengthens cond2. Quoting
   fake-Selmer as "cond2 replacement" would be a category error.
3. **Coleman annihilator vanishing / rank / saturation: NO.**
   Coset containment `P ∈ Γ+2J(Q)` does not imply an annihilator row
   α (α|_log Γ = 0) vanishes at P: `α(log P) = 2α(log Q)`, Q unknown.
   Saturation of Γ_known does not repair this (§3 counterexample:
   Γ=0 is saturated). Nor does it bound rank ≤5 or produce/saturate
   a sixth generator: a rank-6 J(Q) whose sixth generator has
   missing-coset coords is fully consistent with the sieve (that
   divisor is sieve-killed *as a point*, lane131_9 §D — producer
   filter KILLED). Coleman promotion still needs sixth generator +
   saturation/index, OR Stoll saturation conclusion for ⟨D0⟩, OR an
   actual auxiliary-prime sieve computation excluding the Coleman
   disks using the cosets in (1) — which has not been run.

So: the sixth generator is **dispensable for sieve-shaped closure,
indispensable (or Stoll-substituted) for Coleman-shaped closure, and
was never needed for cond2-shaped closure**. Any fold line must say
which shape it means; bare "fake-Selmer replaces sixth generator"
is false as stated, bare "does not replace" undersells (1).

## 1. What the artefacts actually claim

C19: `X²=f(y)=1+4y+…+4y³⁷`, genus 18, `g(z)=z³⁷f(1/z)`,
S=[2,3,433,467,22259,393611657377,362510470041896853815854444840444253302767198698173],
7∉S. Exported kernel coords c∈F2⁶ (s=kerDim=kerDimUpper=6, isoUsed=0
after solve121, GRH=1, certifyMode=0), explicit representatives
β_c from ambient S-unit generators + kernelBasis. Known divisor coords
span V=ker L, L(c)=c5+c6 (1-indexed; bits b4,b5), dim V=5, span 5/6,
gap = missing coset L=1 (32 classes). Provenance of known coords:
crack33 (D0+orbit+D14+crack20), rank-5/L=0 rechecked, generator
provenance itself not re-derived in lanes 129–131.

Moonshot265: g mod 7 factor degrees [1,2,16,18], separable, β_j units
above 7, Λ₇ columns
`[[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]]`,
μ₇={(0,0,0,0),(0,1,1,0),(1,1,0,0)} (+∞ over-approx (1,0,0,0);
disk residues {0,1,2,5,6} per lane131_3 correction). Separator:
Λ₇(c)[deg18]=L(c) for all 64 c, μ₇ deg18-component always 0.
Missing coset killed 32/32 at p=7; known coset killed 0/32
(mutation control); calibration Λ₇(d0Coords)=(0,1,1,0)=μ₇(y=0),
d0Coords=[1,0,1,0,0,0]. Stronger: survivors over p≤200 exactly
{0,d0} (lane131_9, greedy cover [17,109,7,19,41]; lane130f-292
9 drop primes). t12 analogue only partial: survivors 14/128,
10/96 missing survive p≤200 — coset restriction to known span
**fails** there; only an explicit 14-coset list is available (§5).

Naming collision (bruin_stoll_fake_selmer.md §0) is load-bearing:
repo `Sel_fake` = S-unit subgroup `U_S` cut by local conditions,
`Sel_fake ⊆ Sel⁽²⁾(J/Q)`, `dim Sel = dim Sel_fake + dim ker ψ`,
`ker ψ ⊆ Cl_S(K)[2]` — **smaller** than true Selmer. Bruin–Stoll
`Sel_fake⁽²⁾(C/Q)` = set of locally solvable two-covers, computed in
full `K(S,2)` ambient — robust to ker ψ. Moonshot265 computes
local images inside the repo object; it inherits the repo object's
completeness debt. It is not the BS computation proper until
Cl_S(K)[2] representatives are added to the ambient or ker ψ=0 is
certified.

## 2. The valid implication (sieve shape), with proof skeleton

Assume §4 hypotheses H1–H6. Let Γ=Γ_known ⊂ J(Q) generated by the
known divisors, δ:J(Q)/2J(Q)→Sel⁽²⁾ descent, π:J(Q)→J(Q)/2J(Q).

- Point P ⇒ δ(π[P−∞]) = μ(P)=y(P)−θ mod squares (normalisation H5),
  and by kernel identification (H1) equals β_c for a unique
  c∈F2⁶.
- Localisation at 7: Λ₇(c)=μ₇(P)∈μ₇(C(Q₇)) (H6: factorisation,
  irreducibility of deg-18 factor, β_j norms, μ₇ completeness incl.
  Weierstrass/infinity disks). Deg-18 component gives L(c)=0,
  i.e. c∈V=ker L.
- V = δ(π(Γ)) (H4: known span = ker L, rank 5, provenance).
  δ injective (H3: J(Q)[2]=0) ⇒ π[P−∞]∈π(Γ) ⇒
  **[P−∞] ∈ Γ + 2J(Q)**. Same argument with the 5-prime cover
  gives π[P−∞]∈{0,π(D0)}, i.e. `[P−∞]∈{0,D0}+2J(Q)`.
- Sieve step: for any good ℓ, reduction is a homomorphism, so
  `red_ℓ[P−∞] ∈ Γ_ℓ + 2J(F_ℓ)` (image of 2J(Q) ⊆ 2J(F_ℓ);
  containment, not equality, is all that is used — check script
  (d)). Both sets are computable from known generators alone:
  Γ_ℓ from explicit divisors, 2J(F_ℓ) from finite J(F_ℓ).
  Hence any residue disk / slice subset at ℓ whose i-image is
  disjoint from `Γ_ℓ+2J(F_ℓ)` contains no rational point; more
  generally the allowed i(C(F_ℓ)) classes are cut to
  `i(C(F_ℓ)) ∩ (Γ_ℓ+2J(F_ℓ))`, to be combined with Coleman disks /
  slice congruences by the usual MW-sieve CRT machinery.

Why sixth generator normally appears, and why it is not needed here:
classical MW sieve assumes Γ finite index in J(Q) so J(Q)/Γ is a
finite coset list. Here the finite list lives one level down, in
J(Q)/2J(Q): point classes are confined to 32 (resp. 2) explicit
cosets of 2J(Q). Finite index of Γ itself is irrelevant to the
containment. **Saturation is likewise irrelevant**: no statement
`nP∈Γ ⇒ P∈Γ` is used; the 2J(Q) ambiguity is carried explicitly
into the sieve target set instead of being quotiented away.
That is the precise sense in which lane130f's "no saturation of Γ
needed for the coset restriction" is correct.

What this does **not** do by itself: close C19. A sieve computation
still has to show the Branch-B slice / Coleman disks are
incompatible with the cosets at some set of ℓ (or the δ-coordinate
sieve at further primes — which is the same fake-Selmer machinery
continued). Existence of the coset restriction ≠ executed sieve.

## 3. The invalid implications (cond2 q-set, Coleman, rank)

**Stoll cond2.** Thm 2.1 (stoll_bypass_design.md §1): Γ⊂J(Q),
X⊂C(Q₂), (1) ker σ⊆δ(π(Γ)), (2) q(i(X)+Γ)∩im σ⊆π₂(Γ) ⇒
i(C(Q)∩X)⊆Γ̄ (saturation). Repo consumption: Γ=⟨D0⟩.
cond1 finite: kerSigmaDim=0⊆⟨d0⟩, cond1=1, s=6. cond2 finite:
prod cond2=1 (GRH/identification labels). Sixth generator absent
from both. Fake-Selmer cannot substitute for (2) in any Γ variant:
q(i(X)+Γ) consists of π₂(Q), Q∈J(Q₂), 2ⁿQ∈i(X)+Γ — purely local
halves. μ₇ exclusion constrains rational points only; a missing-coset
Selmer class c (σ(c)≠0 since kerSigmaDim=0, σ injective on F2⁶)
lying in q(i(X)+Γ_known) would falsify cond2-at-Γ_known while every
rational point still satisfies L(c(P))=0. Abstract counterexample
in check script (c2): point coords {0,d0}, q-set containing a
missing class, cond2-at-Γ fails. Conversely enlarging Γ=⟨D0⟩→Γ_known
enlarges both sides of (2) (q-set and π₂(Γ)); cond2-at-Γ_known is a
new halving computation, not a corollary of cond2-at-⟨D0⟩ or of p=7.
Note also Stoll's conclusion is saturation Γ̄, strictly stronger
than Γ+2J(Q) in the log direction and weaker in others — the two
containments must not be conflated in Lean field names (lane131_3
`ConsumptionHypotheses.sieve_excludes_owed` correctly keeps this
owed; its `gamma_identification_owed` is H1+H3+H4 below).

**Coleman.** Annihilator α with α|_log Γ_known=0, P=γ+2Q ⇒
F_α(P)-series value α(log P)=2α(log Q). At Coleman prime 3, factor
2 is a unit: no valuation contradiction from a unit-lead gate.
Counterexample (script c1): J=Z, Γ=0 — saturated — P=2∈Γ+2J,
α=id annihilates Γ, α(P)=2≠0. Hence: coset restriction +
saturation(Γ_known) ⇏ Coleman vanishing. Repairs, each a real extra
input: (i) sixth generator making Γ rank 6 = Selmer dim, plus
saturation/index so log Γ spans log J(Q)⊗Q₃ (known-5 sat3=1,
STATUS lane123, is saturation of the wrong-rank group — necessary
bookkeeping, not promotion; promotions=0 stands); (ii) Stoll
saturation conclusion nP∈⟨D0⟩, giving α(log P)=0 over Q₃ for
α annihilating log D0 directly — fake-Selmer redundant on this
route; (iii) executed coset sieve excluding the disks (shape 1);
(iv) a 2-adic Coleman variant where factor 2 beats the lead gate —
not the repo p=3 setup, would need its own gate arithmetic
(cf. bruin_stoll_fake_selmer.md §1 factor-2 warning).

**Rank / producer.** Point-class restriction is not a generating-set
statement. J(Q) rank 6 with sixth generator in missing coset,
Γ_known rank 5, all C(Q) classes in {0,D0}+2J(Q): consistent.
Producer search therefore remains relevant for Coleman/saturation
and rank determination, and sieve kills must never filter producer
candidates (lane131_9 §D: 30/32 known-span divisor coords killed at
some p≤200; only points 0,d0 survive — divisor coords are expected
to die). Sup-arm cap decision is untouched by this audit.

## 4. Exact hypotheses (what must be quoted with any use)

- **H1 Kernel identification / delta_total=0 (GRH).**
  δ(π[P−∞]) lies in exported repo Sel_fake kernel with coords c,
  β_c=δ(P) mod squares. Bundles: S-unit ambient completeness
  (delta_unit=0) **and** class part delta_class=0, i.e.
  ker ψ=0 / Cl_S(K)[2] contribution exactly as computed (trivial).
  Current status: GRH-conditional bnfinit, certifyMode=0,
  bnfcertify never run at C19, delta_paid=0 at C19 (paid t9 only).
  **Slack does not suffice**: delta_class≤B with B>0 (rank-bound
  form, design_delta_class_fix.md §0) leaves room for one extra
  Selmer class carrying a point outside F2⁶ coords — coset
  restriction is then simply unproved (script c4). Only
  delta_total=0, or enlarging ambient to K(S,2) with Cl_S[2]
  representatives and re-running Λ/μ on the enlarged coord space
  (BS proper), de-conditions it. Iso row is **not** an extra
  hypothesis anymore: solve121 discharged iso, isoUsed=0,
  kerDimUpper=6=kerDim, β/Λ unchanged vs old export (lane130_1).
- **H2 GRH label travels.** Every conclusion in §2 is GRH-conditional
  until H1 is certified (bnfcertify quotient/full, or Poitou/BDDF
  delta_class=0 formalised and consumed at C19 — currently owed,
  exact W_S gives C19 no rescue per STATUS). No span/delta_paid/
  cond2 row moves on fake-Selmer alone.
- **H3 δ injective:** J(Q)[2]=0 (odd-degree model; repo asserts via
  factorisation/Gal). Without it conclusion weakens to
  P∈Γ+2J(Q)+ker δ-torsion cosets; sieve target must add those.
- **H4 Span identification:** known coords span exactly ker L
  (rank 5, all L=0, d0∈span; provenance crack33). Finite part
  checked; rank/span equality + generator provenance owed in Lean
  (lane131_3 `span5of6_eq_kerL_owed`). For {0,d0} form, H4 is
  replaced by d0Coords identification only — strictly less debt.
- **H5 Normalisation:** μ(P)=y−θ, δ(D0)=−z, β_c representatives,
  ambient denominators {1,2}; calibration Λ_p(d0)=μ_p(0) at used
  primes is the finite guard (44/44 p≤200 lane129; p=7 lane130_1).
- **H6 Local necessity at used primes:** g separable mod p, p∉S,
  β_j unit above p, factorisation + irreducibility (deg-18 at p=7),
  μ_p completeness: finite disks, Weierstrass disk f′-bit,
  infinity disk parity (β unit ⇒ even valuation). p=7 single-prime
  form needs only deg-18 component; {0,d0} form needs full Λ/μ at
  the 5–9 cover primes. Lean finite core emitted lane131_3,
  unchecked, R3/R5 statement-only.
- **Saturation: not a hypothesis of §2.** Required only for
  Coleman-shaped consumption (§3), where coset restriction is
  insufficient even with it. Do not list saturation as owed for
  the sieve re-point; do not claim sieve re-point discharges it.

## 5. Consequences / next steps priced

- Lean consumption field should be stated sieve-shaped:
  `point_mem_gamma_add_twoJ` (or `{0,D0}` form) from H1–H6 finite
  checks, then a separate `sieve_excludes` field whose finite
  content is an actual ℓ-sieve computation against
  Γ_ℓ+2J(F_ℓ) / slice disks. Fusing them into one "cond2" field
  would hide exactly the gap this audit found.
- Cheapest decisive computation: MW sieve on {0,D0}+2J cosets
  against Branch-B slice (y≡20 mod 36) / Coleman p=3 disks —
  if it excludes, C19 closes modulo H1–H6 without sixth generator
  and without Coleman promotion; if it does not, sixth generator
  search remains the Coleman route and fake-Selmer has bought
  coset restriction only. Either outcome is citable; neither is
  in tree yet.
- t12: 14-coset list is sieve-usable in δ-coordinates (Λ_ℓ of the
  14 survivor classes vs μ_ℓ), but J(F_ℓ)-group sieve needs coset
  representatives in J(Q), which missing survivors lack. Quote
  t12 as partial restriction, never known-span restriction.
- Producer/sup arms: unchanged, unfiltered by sieve (lane131_9 §D).

RESULT lane132_2 verdict=SPLIT sieve_replacement=YES_conditional_H1_H6
stoll_cond2_replacement=NO_not_needed_not_provided coleman_replacement=NO
rank_replacement=NO saturation_needed_for_sieve=0 delta_needed=total0_not_slack
grh=1 span=5/6 delta_paid=0 closes=0 checks=21 EXIT:0

## Friction footer
- Slowed: "cond2/sieve" in brief conflates Stoll cond2 (Γ=⟨D0⟩,
  already finite-discharged, sixth generator never an input),
  cond1-at-Γ_known dimension failure, and MW-sieve consumption;
  disentangling required stoll_bypass_design + export kerSigmaDim
  read, not just fake-Selmer artefacts. Also three-way fake-Selmer
  naming collision (repo U_S subgroup vs true Selmer vs BS cover
  set) — robustness-to-ker-ψ claims only hold for BS/K(S,2) object.
- Guessed: nothing numeric; J(Q)[2]=0 and known-span provenance
  taken as labelled hypotheses H3/H4, not re-derived; whether an
  executed {0,D0}-coset sieve actually excludes Branch-B disks is
  unknown (not run in this lane, priced in §5).
- Rule that would help: every brief/fold mentioning sixth generator,
  cond1/cond2, or fake-Selmer names the consumption shape
  (Stoll-⟨D0⟩ / sieve-coset / Coleman-annihilator) and Γ explicitly
  in the same sentence, plus delta form (total=0 vs ≤B slack).
  Measure: next fold line on C19 carries shape+Γ+delta-form, and
  no "replaces sixth generator" claim appears unqualified.
