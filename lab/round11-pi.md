# Round 11 — PI allocation + sequencing plan

Principal Investigator, Seven-Agent Lab. No Lean checks run for this report;
coordinator implements, serially, CPU throttled (Round 9 precedent:
12–21 min wall/check). **Total budget: 8 checks. Jay hold: SUBMIT NOTHING**
(File 1 is PR #303817; Files 2/3 packaged and clear, stay packaged).

Notation (Jay, canonical): `R_M(a) = R_N(b)`, a smaller base/longer length M,
b larger base/shorter length N; solutions (a,b,M,N) = (2,5,5,3), (2,90,13,3).
H1: N=3, M odd. H2: N=3, M even. H3: M,N ≥ 4. Desk trap unchanged: H1/H2
files x=b, y=a, n=M (flipped); H3 files x=a, y=b, m=M, n=N (same as Jay).
Every brief below must carry its letters; a flipped import has already
killed one round's work (Round 8 filters) and subsumed two roadmap items
(Banwait a=2 done on main; a=s²+1 = `not_square` on main).

## Verified state this plan builds on (not re-litigated)

- DeepMind PR #102 H1 closure: **FALSE**. H1 leaf `R1.H1.R2.H2`
  (a≥3, a<b, M odd ≥5, a∣b(b+1)) is open; Le 2002 text still unobtained;
  conditional-on-Le Pell chunk proved in scratch. Files 2/3 do not
  double-file anything.
- BGK a≤39 is **§5.1**, not Prop. 2.1 (which bounds only Λ): margin
  3–12%, m₀≥96 killed by Prop. 3.3, m₀≤95 finite check with exceptions
  m₀=4 (M=9, our case39) and m₀=18 (M=37, a=40). No Baker/BHV/Magma for
  a≤39; residual 37 bases a∈[3,39] finished in BGK only by Magma elliptic
  integral points. Cost estimates **diverge**: Outside 600–1000 lines /
  6–10 checks vs Architect 1150–2050 / 22–38 (crude a≤64/100 redesign
  trades constants pain for more residual bases).
- Congruence/Jacobi thinning has a **0% H2 ceiling** (CRT/Hensel witness
  every fixed t, Round 8, re-audited). Anything below that is secretly
  thinning inherits the ceiling and is priced at zero leaf value.
- The five fronts below originate in Jay's Gemini thread
  (`jay-gemini-notes-digest.md`): **claims, not verified mathematics.**
  That thread already contains admitted errata (μ-gate formula impossible
  by Dirichlet; dropped a^m₀ factor; swapped Padé degrees). Trust level:
  audit-first, Lean-second, for every item. No check is spent "to see".

## Ranking by leaf value per check

Leaf value = how much an open leaf (`R1.H1.R2.H2`, `R1.H2.R1.H1` branch A
a≡0 mod 6, `R1.H2.R1.H2` branch B a≡2 mod 18, H3 leaves) is narrowed,
per Lean check spent *this budget*. Paper/computational gates cost
0 checks and therefore rank first when decision-critical.

| Rank | Front | Checks this budget | Leaf value if it lands |
|---|---|---|---|
| 1 | (3) BGK d=2 paper gate + Strategist mechanism audit | 0 (+1 conditional spike) | Decision on the only M-independent H1 bound (a≤39 ⇒ 37 fixed bases); resolves 6–10 vs 22–38 cost divergence before Jay commits multi-sprint |
| 2 | (1) H2 descents a=t², a=t²−1 — audit, then Lean | 3 (gated) | Two infinite parametric families excluded from H2 branches; leaf hypotheses a≠t², a≠t²−1 |
| 3 | (2) H2 orbit classification a≤1000 + certificates | 2 (gated) | Every obstructed a≤1000 in branches A/B excluded for all M, if certificates are sound exclusions and not thinning |
| 4 | (5) Baker-gated leaves documentation | 0 | No leaf narrowed; prevents re-proposal, keeps conditional claims honest. Cheap, capped |
| 5 | (4) Bugeaud–Laurent Sprint 1 (QuadVal+TruncLogExp) | 0 (Hensel script audit only) | Nothing excluded until all 5 modules land (12–18 checks, Gemini est.); single base a=12 |

Rationale for the two judgement calls: (3) outranks (1) despite landing
nothing in Lean, because it is free and it gates the largest future spend;
(4) ranks last despite being "real progress" because Sprint 1 alone
excludes no base, closes no leaf, and its payoff is 2+ sprints out —
exactly the profile that starves gated items under an 8-check budget.

## Front-by-front: gate, kill criteria, odds

### (3) BGK d=2 paper gate + Strategist mechanism audit — 0 checks

Work: (i) crude-constant redesign (target a≤64 or a≤100) with the §5.1
margin recomputed exactly — does relaxing 39→64/100 actually delete the
tight constants (Prop. 3.2/3.3, |δ|<0.031), or merely move them?
(ii) tail formula + Q₁-odd samples verified numerically; (iii) Strategist
mechanism audit: corrected mechanism is *divisibility raising the nonzero
lower bound* (not irrationality measure <2 — Dirichlet-killed), bounds
a≳6.8^N exclusion with 4^N floor, residual a<36^N Baker-gated; audit must
re-derive with the a^m₀ factor restored and Padé degrees unswapped, and
confirm tight constant 8 / flat 16 at N=5 (Q=8b²+4b+3) independently.
(iv) Named hardest-3-steps list with line/check estimates that adjudicates
Outside vs Architect — specifically Lemma 3.1 nonvanishing (2-adic
valuation, not determinant), Nesterenko–Shorey/Chudnovsky integrality
specialised to d=2, Bauer–Bennett Lemma 4.1.

Kill criteria: crude redesign still needs the 3–12% margin machinery
(i.e. no constants pain actually saved); Strategist mechanism fails
re-derivation or collapses to BGK §5.1 restated; hardest-step estimate
confirms ≥22 checks with no chunkable intermediate leaf-strengthening —
then BGK is a Jay decision for a dedicated multi-sprint, not this budget,
and the 1 conditional spike check (below) is not spent.
Odds: paper gate passes (viable crude route + mechanism confirmed)
55–70% (PI, = Round 10 Gate 1 odds). a≤39 formalised *within this
8-check budget*: <15% — do not promise it. Within 22–38 checks over two
sprints: 40–60% (Skeptic) vs Outside's 6–10-check optimism; dissent
recorded, spike adjudicates.

### (1) H2 descents a=t² and a=t²−1 — audit first, then ≤3 checks

Context the audit must respect: Round 10 Gate 4 already scoped a=t²
(RD family, D=a−1=t²−1): seed-orbit classification is the gate, no
uniform finite seed list was found; Outside sketched seed forced
α₀=2t+√(t²−1) + 2 named orbits + Lucas LTE gap
v_p(Z_j) ≤ v_p(j+1)+C, 350–600 lines, ~60% completable; Skeptic <2% as
stated, 5–10% as probe. Gemini now claims *elementary SL₂(ℤ)-descent*
closing both a=t² and a=t²−1 (D=t²−2). That claim, if true, bypasses the
seed-orbit gate — which is precisely why it needs adversarial audit
before Lean: Pure + Skeptic re-derive both descents on paper, check seed
completeness, parity/branch landing (H2 forces a even: a=t² ⇒ t even and
branch survival forces t≡0 mod 6; a=t²−1 ⇒ t odd, survival 3∤t
(a≡0 mod 6, branch A; 3∣t gives a≡8 mod 18, already dead) —
the live slices are thin but infinite; a descent that only kills
already-dead residue classes is worth zero), and non-subsumption vs
`R1.H2.R1` (927 lines; grep translated, `not_square` precedent).

Kill criteria: descent needs quadratic-ring LTE or seed list not provably
complete (reverts to Round 10 Gate 4 pricing — no Lean this budget);
contradiction only on a congruence subclass of t (thinning ceiling, 0%);
either family already excluded by branch conditions on its live slice.
Sequencing inside the front: a=t² first (prior scoping exists), a=t²−1
only if a=t² lands within its checks — shared descent infrastructure is
the hypothesis being tested, and the second family is its cheapest test.
Odds: audit confirms elementary descent for ≥1 family 35–50% (PI);
both families 20–35%. Dissent: Skeptic's Round 10 <2%/5–10% stands until
the audit produces a seed-complete paper proof; Gemini errata elsewhere
justify the discount. If audit passes, Lean landing within 3 checks
60–75% (descent precedents: Pell chunk, gap-two — both landed, both
needed repair checks).

### (2) H2 orbit classification a≤1000 + certificates — script first, ≤2 checks

Claim: per-base test via Pell orbit mod a² separates obstructed bases
(a=6) from lifting bases (a=12, where a²∣X hypothesis is falsified:
orbit X₂₀ divisible by 288, higher p-adic lifting). Branch-relevant
population: a≤1000 with a≡0 mod 6 or a≡2 mod 18 (~221 values).
Gate, in order: (i) soundness theorem on paper — an "obstructed"
certificate must *exclude that a for all even M*, via a proved implication
from orbit-mod-a² data to `R_M(a) ≠ b²+b+1`; controls a=6 (obstructed)
and a=12 (lifting) must classify correctly; (ii) script classification
of the ~221 values with exact arithmetic, obstructed fraction reported;
(iii) only then Lean: 1 check generic soundness lemma, 1 check batch
certificates (`decide +kernel` on pre-bounded data, m=13 precedent).

Kill criteria: certificates give only zero-run/valuation constraints
with no exclusion (digest itself warns congruences/valuations give no
upper bound — if that is all this is, it is thinning, 0% ceiling, record
as data, spend 0 checks); obstructed fraction of branch population <25%
(not worth batch formalisation); soundness proof needs the same
quadratic-ring LTE as (1)/(4) (then it queues behind whichever of those
builds it). Odds: script classification completes 80%+ (cheap exact
arithmetic); certificates are sound exclusions for a substantial fraction
40–60% (PI — the a=6/a=12 distinction is real, its *strength* is the
question); Lean batch within 2 checks given soundness 50%.

### (5) Baker-gated leaves documentation — 0 checks, capped effort

One document, no Lean: the honest residual map. H1: 37 bases a∈[3,39]
post-BGK (Magma elliptic integral points in BGK §5.5.1; h=1 subset
{5,8,33,37} only plausible template targets), Le 2002 gate. H2: lifting
bases (a=12 type) need Bugeaud–Laurent two-p-adic-logs index bound;
congruence ceiling. H3: gcd(M−1,N−1)=1 core, residual a<36^N, Mersenne
leaf untouched by BGK. Each entry: what theorem would close it, why it is
not in Mathlib, what we proved instead. Kill criterion: none — but cap
at one agent-pass; documentation that grows into a survey is stealing
from (3)/(1) audits. Odds: lands 95%. Value is negative-space: it is the
document that stops the next roadmap re-proposing Banwait/a=s²+1/Jacobi.

### (4) Bugeaud–Laurent Sprint 1 — Hensel audit only, 0 Lean checks

Blueprint (Gemini): 5 modules QuadVal, TruncLogExp, Bezout2D, InterpDet,
Base12 (a=12, p=3, D=11, |n|<7.5·10⁶, 15 base-3 digits), v4.33.1, no
Padic imports, no LLL; 3 sprints, 12–18 checks, 75–85% compile odds
(Gemini est. — discount: our chunks have consistently needed repair
checks, and abc2/gap2odd both ended a budget one fix short). Sprint 1
(QuadVal+TruncLogExp) excludes nothing by itself. This budget buys only
the free part: independent verification of the Hensel script (named
off-by-one risk) and the |n| bound arithmetic, by Computational, exact
rationals, a=12 controls. Kill criteria for any future Lean: Hensel
script wrong in a way that changes digit count/bound; bound |n|<7.5·10⁶
not reproduced; orbit classification (2) shows a=12 is not pivotal
(e.g. many lifting bases, each needing its own Base-a module — then BL
is a per-base programme priced like BGK's 37 bases, and Jay decides).
Odds: Hensel audit clean 60–75%; Sprint 1 compiles within 2 checks if
started 40–55% (PI vs Gemini 75–85% for the whole build — dissent
recorded); a=12 closed this budget <5%. Promotion rule: BL Lean gets
checks only from (1) dying at audit, max 2, QuadVal only, with the
understanding it is infrastructure spend, not leaf value.

## Sequencing and the 8 checks

Phase 0 — paper/computational, parallel agents, 0 checks, all gates:
(3) BGK crude redesign + Strategist audit; (1) descent audit (Pure +
Skeptic, adversarial); (2) orbit soundness + classification script;
(4) Hensel verification; (5) Baker-gated doc (single pass). Phase 0 ends
with PASS/FAIL per gate against the kill criteria above — "promising"
is not an outcome.

Phase 1 — Lean, serial, gated, 8 checks allocated as:
- Checks 1–3: (1) a=t² descent (check 3 is its repair allowance; if
  a=t² lands in ≤2, check 3 starts a=t²−1). Only on audit PASS.
- Checks 4–5: (2) orbit soundness lemma, then batch certificates.
  Only on soundness PASS with obstructed fraction ≥25%.
- Check 6: (3) BGK spike — hardest single step only (Lemma 3.1 2-adic
  nonvanishing or Q₁ lower bound, d=2 specialised), to adjudicate
  6–10 vs 22–38. Only on paper-gate PASS. A spike that lands clean
  re-prices BGK for Jay; a spike that drowns kills the 6–10 estimate.
- Checks 7–8: reserve. History (Runge 4, fencepost 6, abc2 one-short,
  gap2odd interrupted/unverified) says unreserved budgets end with
  unverified fixes. Reserve spends only on: repair of a gated item
  already in flight, a=t²−1 completion, or — if (1) died at audit —
  BL QuadVal (max 2, per promotion rule). Reserve never starts a new
  front in the last check.

Reallocation triggers, decided now so they are not negotiated mid-budget:
(1) audit FAIL ⇒ its 3 checks go 2 to BL QuadVal + 1 to reserve (not to
more Jacobi moduli — thinning, deleted). (2) soundness FAIL ⇒ its
2 checks go to reserve/a=t²−1. (3) paper FAIL ⇒ check 6 to reserve;
BGK recorded as literature, H1 reverts to Le-acquisition gate. All three
FAIL ⇒ honest report to Jay: H2 has no live non-congruence candidate
except BL infrastructure, H1 gate is Le, and the remaining budget is
better held than spent.

## Odds summary (dissent recorded)

Full solve <1% (Skeptic <0.1%), unchanged — nothing here closes a leaf.
At least one new leaf-strengthening landed this budget (descent family or
orbit batch): PI 45–60%; Skeptic, by Round 10 pricing of the descent and
the thinning ceiling, ≤25% — the disagreement is entirely about whether
Gemini's descent and orbit claims survive audit, and Phase 0 settles it
for free. BGK decision-grade paper gate: 55–70%. BL a=12 this budget:
<5%. Documentation: 95%. Top risks, in order: unverified-claim creep
(Gemini errata are documented; every front above is audit-gated for this
reason), orientation flips at the H2/H3 boundary, duplication vs the
927-line `R1.H2.R1`, and check-budget drift — small diagnosed slips do
not silently extend the 8.
