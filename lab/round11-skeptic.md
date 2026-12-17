# Round 11 — Adversarial Skeptic: Gemini claims audit

Cast role: Dr. Ruth Varga (Skeptic). No Lean checks run, nothing submitted.
Sources read: `jay-gemini-notes-digest.md` (35 lines), `research-record.md`
(840 lines, incl. Round 10 + LTS sync), `lab/tree/R1.H2.R1.lean`,
`lab/round10-{pure,outside,skeptic,architect}.md`, `jay-roadmap-pade-banwait-h2.md`.
All numerics below recomputed by me in Python (exact integer arithmetic);
they are sanity evidence, not proofs.

## 0. Standing objection: there is nothing here to audit but slogans

The digest is one line per claim. No Gemini proof text, no exact statement,
no quantifiers, no hypotheses are in our files for items (1)–(5). This is the
same channel that produced the false "DeepMind PR #102 closes H1" and the
retracted "a ≥ 65" cutoff. Base rate for this source on checkable claims is
therefore demonstrably bad, and every item below starts at "unverified
assertion", not "proof sketch". My verdicts attack the claims *as stated in
the digest* plus the nearest lab reconstruction. If Gemini has actual proofs,
they must be pasted in full, with exact statements, before any check budget
is spent. Odds below are my dissent-explicit estimates; where the lab record
already has odds, I say whether Gemini's material moves them (it does not).

Notation: Jay orientation `R_M(a) = R_N(b)`, a = smaller base. H2: N=3,
M=2k even, k≥2. Then X=2a^k, u=2b+1 satisfy

  X² − (a−1)u² = 3a+1,   X = 2a^k.                                    (*)

Desk/tree letters are flipped (tree y = a). Tree H2 leaves (R1.H2.R1.lean
H1/H2 defs): branch A a≡0 mod 6, a≥6, k≥3; branch B a≡2 mod 18, a≥20,
k≡1 mod 6, ¬IsSquare(a−1). `not_square` (line 272) already kills a=s²+1.

---

## 1. a=t² and a=t²−1 "elementary SL2(Z) descents" — NOT ESTABLISHED

**Verdict: reject as stated. Odds the Gemini argument as described is a
complete proof: a=t² ≤15%, a=t²−1 ≤10%. Odds the families are killable by
the lab's existing probe route: a=t² ~50–60% (Outside's estimate, unchanged),
a=t²−1 unknown, ≤30% this sprint.**

### 1.1 What a descent can and cannot do

Multiplying α=X+u√(a−1) by ε⁻¹ (ε = norm-1 unit, matrix in SL2(Z)) is
bookkeeping: it moves a putative solution to a seed representative
α₀ ∈ [√(3a+1), ε√(3a+1)). It proves nothing by itself. The entire content is
(i) seed classification uniform in t, and (ii) excluding X_r = 2a^k along
the orbit — a Lucas-sequence exponential Diophantine step. Any "elementary
descent" that does not visibly contain an LTE-strength valuation lemma
(v_p(Z_j) ≤ v_p(j+1)+C at ramified p∣t, Outside round10 §3.2 step 4, named
there as "the one real lemma") has a gap exactly there. Congruence rotation
mod t only forces t ∣ j+1; size only forces j<k; neither contradicts
Z_j=t^{2k−1}. If Gemini's descent terminates at a smaller solution of the
*same shape* (smaller k), that is a claim needing the divisibility
X' = 2a^{k'} exactly, not mod anything — I see no mechanism for that, and
the digest does not state one. This is the standard failure mode: descent on
the Pell orbit confused with descent on the exponent.

### 1.2 Hidden hypotheses / traps, a=t²

- **Leaf relevance is far thinner than "family closed".** a=t² in branch A
  needs t≡0 mod 6 (a even, 3∣a); branch B needs t²≡2 mod 18, impossible.
  So the leaf-visible family is t∈{6,12,18,…}, a∈{36,144,324,…}. A proof
  for all t≥2 is fine mathematically but ~all its cases are already dead by
  parity/mod-3 on main. Conversely a proof that silently assumes t even or
  3∣t is not a proof for all t — check which was claimed.
- **Seed forcing is not uniform-clean.** Outside's forcing leaves three
  orbits: main seed (2t,1), its conjugate (t²+1,t), and the endpoint orbit
  Y₀²=3t²+1 (Y₀=0-type representative α₀=√(3t²+1), X₀,Y₀>0 fails there).
  Extra seed pairs exist for general t (t=11: (38,3),(58,5) in addition);
  they are excluded only by the mod-t divisibility, which must be applied
  *before* seed enumeration, in the right order. I verified seeds for
  t=6,12,18,24 are exactly {(2t,1),(t²+1,t)} — consistent, not a proof.
- **Order vs maximal order.** D=t²−1 is rarely squarefree; ε=t+√D is a unit
  of the order Z[√D], and orbit arguments must stay in that order. Using
  the field fundamental unit of Q(√D) can map α out of Z[√D] (half-integer
  seeds), silently dropping orbits. Any Gemini argument that says "the
  fundamental unit" without specifying the order is suspect.
- **p=2 in the LTE step** is the known hard case (Outside: max excess
  v₂(Z_j)−v₂(j+1)=7 at t=10,j=51). t≡0 mod 6 in the leaf means p=2 and p=3
  are both in play. A descent treating only odd p does not close the leaf
  family.

### 1.3 a=t²−1 is worse, and the digest hides it

- D=t²−2, ε=(t²−1)+t√D ≈ 2t² (not ≈2t as for a=t²). Seed bound
  Y₀ ≲ √3·t², i.e. O(a), not O(t): seed forcing by size alone leaves
  O(t) possibilities a priori. Mod t the descent matrix is ≡ −I, so the
  mod-t rotation that powers the a=t² argument gives *nothing*. The useful
  congruence is mod a (X_{r+1}≡−tu_r, u_{r+1}≡tX_r mod a), a different
  argument that must be supplied, not assumed by analogy.
- Leaf-visible cases: a even ⇒ t odd; branch A ⇒ t≡±1 mod 6; branch B
  a≡2 mod 18 ⇒ t²≡3 mod 18, impossible. t≡3 mod 6 gives a≡8 mod 18,
  already dead. So again only branch A, t∈{5,7,11,13,…} minus mod-3.
- My seed enumeration: t=5 (a=24) seeds {(21,4),(44,9)}; t=7 (a=48),
  t=13,17,19: **no seeds at all** — norm equation insoluble, family dead
  for those t but for a *local-obstruction* reason that needs a uniform
  proof; t=11 (a=120) seeds {(19,0),(100,9),(219,20)} including the
  endpoint Y₀=0 orbit. A uniform "descent" that does not explain the
  t=7 vs t=11 dichotomy is not uniform. Endpoint orbit (19,0) is exactly
  the case a careless X₀,Y₀>0 seed claim drops.

### 1.4 Duplication

Not duplication of `not_square` (that is a=s²+1, D a square, disjoint) and
not of gap-two (H3, both lengths even; here N=3). Real overlap is
infrastructure: gap2odd's ramified LTE patterns. Value if proved: density-
zero slice of branch A only; closes no leaf, splits no leaf (leaf quantifies
over all a≡0 mod 6). Price it as a fragment, not progress on H2 closure.
H2 closure odds unchanged: <0.5%.

**Demand before any budget:** full proof text; exact statement (t range,
k range, parity/mod-3 assumptions); the valuation lemma stated separately;
endpoint and conjugate orbits handled explicitly; order specified.

---

## 2. a=12 witness + orbit classification — LOGIC GAP AS STATED

**Verdict: the a=6 obstruction is real (I verified it); the classification
logic as described is incomplete; the a=12 "witness" claim contains a
sign/wording error or is vacuous. Odds a per-base mod-a² certificate
programme as described correctly classifies a≤1000: ≤25% without the fixes
below. Odds it moves a leaf: ~0% (fixed bases, leaf is ∀a).**

### 2.1 What is actually true (recomputed)

- a=6: D=5, norm 19, order unit ε=9+4√5, seeds exactly (8,3),(12,5)
  (conjugate pair, X-sequences reverse each other). X_r mod 36 cycles
  [8,24,28,12] / [12,28,24,8], period 4, never 0. Since k≥2 forces
  36∣X=2·6^k, **a=6 is genuinely excluded in H2**, by both orbits. Good —
  but note a=6,k≥3 is the smallest branch-A case; this kills one base.
- a=12: D=11, norm 37, ε=10+3√11, seeds exactly (9,2),(24,7) (conjugate
  pair). Seed (24,7) orbit: X₂₀ divisible by 288=2·12², indeed
  v₂(X₂₀)=5, v₃(X₂₀)=3. So no mod-144 obstruction. Also X_r is *odd* for
  many r (seed (9,2): X₀=9,X₂=3111,…): parity alone kills half the indices.

### 2.2 The wording/sign problem

Digest: "a=12 witness falsifies a²|X hypothesis". But a²∣X is *forced* by
X=2a^k, k≥2 — it is a necessary condition, not a falsifiable hypothesis.
What X₂₀ falsifies is the *obstruction* "a²∤X_r for all r". If the Gemini
thread anywhere stated the hypothesis with the divisibility the wrong way
round, every downstream "obstructed vs lifting" label is potentially
inverted. Audit the labels, not just the arithmetic. This is the third
sign/direction-class error from this source (cf. dropped a^{m₀}, swapped
Padé degrees, §3).

### 2.3 Does an obstructed certificate exclude solutions, or one orbit?

Only if **all** of the following hold; the digest establishes none:

1. **Seed completeness in the right order.** Representatives
   α₀∈[√(3a+1), ε√(3a+1)) with α₀∈Z[√(a−1)], ε the norm-1 fundamental
   unit *of that order*. Failure modes: (a) ε a proper power of the true
   unit ⇒ interval too wide, extra seeds — harmless for exclusion if all
   checked, fatal for "classification" counts; (b) ε the field unit when
   D≡1 mod 4 (maximal order bigger) ⇒ representatives can be half-integers
   and integer-seed enumeration **misses orbits**. Concrete: a=6, D=5,
   field norm-1 unit φ²=(3+√5)/2≈2.618 vs order unit 9+4√5≈17.94.
   α=8+3√5 divided by φ² is ≈5.618, in the representative interval
   [√19, φ²√19) but not an integer seed. Anyone who enumerated integer
   seeds with the field ε for a=6 checked an incomplete list and got the
   right answer by luck (the two integer seeds happen to cover both
   conjugate orbits). For a≤1000, every a with a≡2 mod 4 (D≡1 mod 4) has
   this trap. (c) Endpoint seed Y₀=0 (e.g. a=8: (5,0); a=120 above) dropped
   by an X₀,Y₀>0 assumption — that orbit contains u>0 points and must be
   checked.
2. **Full period, both directions.** X_r mod a² is periodic in r∈Z with
   period = order of the descent matrix mod a². Checking r=0..R for some
   ad-hoc R, or r≥0 only from a non-representative seed, excludes nothing.
   (Conjugate seed = negative direction; checking both conjugate seeds
   r≥0 is equivalent — but that equivalence must be invoked, not assumed.)
3. **k≥2 is load-bearing.** Mod-a² obstruction excludes M=2k, k≥2 only.
   Fine for H2, but a certificate quoted for "a=6 impossible" without the
   k range overclaims (M=2 is the trivial length; also N=3,M odd is H1,
   different equation shape, X=2a^{m₀} with m₀=1 gives a²∤X legitimately).

### 2.4 "Per-base test a≤1000 via orbit mod a²" — infeasible as stated

- ε for D=a−1≤999 reaches **3.3×10³⁷** (D=661; also D=541: 7.4×10³⁶,
  D=421: 7.8×10³³ — recomputed via continued fractions). Seed bound
  Y₀≲ε·√3, so seed enumeration by scanning Y is astronomically impossible
  for those a, and the period mod a², while ≤ ~a⁴, is not the bottleneck —
  *finding the seeds* is. A real programme needs seed-finding via
  continued fractions / reduced forms, plus a Lean-checkable certificate
  that is not "decide over the period" (period up to ~10⁶ with big-integer
  matrix entries will not kernel-check; and a certificate listing seeds
  must also certify *completeness*, which is the hard direction).
- "Lifting" bases are not classified by one witness: X₂₀ divisible by 288
  shows the mod-a² test fails; it does not show solutions exist, nor that
  higher lifting is simultaneous in all primes. For a=12 a solution needs
  v₂(X)=2k+1 and v₃(X)=k *simultaneously with the same k*. At r=20:
  v₂=5, v₃=3, but k=3 demands v₂=7 — already incompatible. My scan
  r<5000 (seed (24,7)): indices with v₃≥2 and v₂≥2v₃+1 exist (r=68:
  v₂=6,v₃=2; r=164: v₂=9,v₃=4; …) so no cheap simultaneous-valuation
  contradiction either. "p-adic lifting higher" for one p at a time is
  exactly what LTE along arithmetic progressions always gives; it is not
  evidence toward a solution and not a classification.
- Congruences give zero-run constraints, no upper bound: agreed, and that
  concession guts the programme's leaf value. Obstructed bases are killed
  one at a time; lifting bases each need §4 machinery. a≤1000 is an
  arbitrary finite slice of an unbounded leaf.

**Demand:** seed-completeness proof per certificate (order, ε minimality,
endpoint), period bound proved not sampled, labels re-audited for the
divisibility-direction error, and a costed plan for D with ε>10³⁰.

---

## 3. BGK crude redesign + Strategist 6.8^N / 4^N — CONSTANTS UNTRUSTED

**Verdict: crude redesign is sound in principle (Architect's, pre-Gemini);
Strategist constants as stated are unverified and probably mis-scoped.
Odds 6.8^N is correct as a general d=2 bound with the stated meaning: ≤20%.
Odds crude BGK (target a≤64/100, N=3) closes on paper: 60–70% — but that
was already the lab position; Gemini adds no verified margin.**

### 3.1 The mechanism is BGK's, and the errata are not cosmetic

"Divisibility raising nonzero lower bound" is BGK Lemma 3.1 / Prop 3.2
(determinant divisible by a^{m₀}, parity/ord₂ nonvanishing). The initial
μ-gate formula (irrationality measure <2) was impossible by Dirichlet —
that the thread produced it at all is a competence signal. The two admitted
errata are each exponential, not constant-factor: dropping a^{m₀} changes
the determinant lower bound by a^{m₀}; swapping Padé degrees changes the
m₁/m₀ ratio that the whole optimization (m₁=⌈2m₀/7⌉, α≤9/2) rests on.
Constants derived *before* those corrections are void; constants derived
after must be re-derived in front of us. "Q=8b²+4b+3, tight 8 / flat 16 at
N=5" I can verify: it is C(2,2)=2^{2+v₂(2!)}=8 times the truncated series
b²+b/2+3/8. That checks — and it is also just BGK §2 arithmetic, not new
margin.

### 3.2 6.8^N and 4^N do not survive contact with known cases

- If N is the short length and d=2: N=3 gives exclusion a≥314, but BGK
  §5.1 already gives a≤39. 6.8^N is then not tight, not new, and the
  claimed "4^N floor" (=64 at N=3) is **false as a floor for the method**,
  since BGK's own Padé argument beats it at N=3. If N means something else
  (n₀? m₀? M?), the statement as digested is meaningless until defined.
  Either way: do not quote.
- Against BGK Thm 1 (a<36^N general d; a<6^{2N}=36^N at d=2), 6.8^N claims
  an improvement by (36/6.8)^N — an enormous, parameter-optimization-level
  claim requiring the full §4-style derivation with the corrected degrees.
  For N=4 (d=3) BGK refined gives a≤84 vs 6.8⁴=2138; N=5: a≤719 vs
  6.8⁵=14539. So even if true, 6.8^N is weaker than published refined
  bounds at every small N where we could use it, and unproved at large N
  where it would matter. Residual "a<36^N open in literature, Baker-gated"
  conflates two things: 36^N is BGK's *proved* Padé bound; what is
  Baker-gated is bounding M (hence finiteness/classification) for fixed N,
  and the per-a finisher. State it that way or not at all.

### 3.3 Margin erosion in the crude redesign — where it actually leaks

BGK §5.1 margin is thin where it matters: Prop 3.3 bound at m₀=96 gives
a<38.73 vs threshold 40 (~3%); asymptotic limit ≈35.8 (~12%). Recomputed
erosion: multiplying the |Q₁| upper bound by a crude factor C moves the
m₀=96 bound to 40.06 (C=10), 41.44 (C=100), 47.45 (C=10⁶); the crossing
m₀ where bound <40 moves right accordingly, but for target B=100 even
C=10⁶ is absorbed for m₀≥~30. **So crude constants are safe for large m₀
and leak exactly at small m₀** — the Prop 3.4 range, where BGK already has
exceptions (m₀=4: a≤108; m₀=18: a=40). Crude redesign ⇒ exception list
grows: more (a,M) pairs with a up to B′>B and M=2m₀+1 up to the new
crossing. Those pairs need discharge: Runge covers M≤13 only; beyond that
each exception is a discriminant check (fine computationally, but in Lean
it is decide+kernel over a range of a for each M, or leafed — Architect
component H). Small-case leaks to enumerate explicitly before Lean:
M=5 (case35, done), M=7,9,11,13 (Runge, done), then every m₀ below the
crude crossing. Also the δ-smallness gate: Architect C1 warns crude tail
bounds lose the saddle factor and δ may not be <1/2-ish at a=B; raising
m₁/m₀ to compensate changes α and re-opens the Q₁ upper bound. The redesign
is a coupled system; "crude constants" is not a free lunch, it is a
re-optimization that Pure/Computational must verify numerically end-to-end
*before* Lean (Architect gate G1, still open).

**Demand:** definition of N in 6.8^N/4^N; derivation with corrected degrees
and a^{m₀} present; crude-redesign exception list computed exactly;
δ bound at a=B verified, not assumed.

---

## 4. Bugeaud–Laurent blueprint — NOT ON THE CRITICAL PATH

**Verdict: even if every module compiled, this closes a=12 (one fixed base)
and moves no leaf. Odds blueprint as described (5 modules, no Padic imports,
no LLL, 12–18 checks) actually delivers a proved a=12 exclusion: ≤10%.
Gemini's 75–85% compile odds are fantasy against lab base rates (runge2:
1025 lines, 4 checks after design; BGK estimate 1150–2050 lines/22–38
checks; abc2 left one error from clean after 8).**

### 4.1 Critical-path analysis

H2 leaf is ∀a (branch A/B). Closing a=12 is a fragment of the same kind as
a=6 (§2) but at Baker/Strassmann cost instead of period-4 cost. It becomes
critical-path only if (a) BGK-style bound reduces H2 to finitely many a —
it does not, gcd(M−1,2)=1 kills BGK in H2 — or (b) the template
generalizes uniformly to all lifting a, which it does not: each a has its
own D, ε, seed set, splitting behaviour, and constants; §2.4 shows ε alone
varies over 37 orders of magnitude for a≤1000. QuadVal+TruncLogExp are
infrastructure for a *per-a* p-adic analytic argument. Infrastructure for a
non-critical path is not critical path. The actual H2 critical path remains:
structural non-congruence input (none known), or H1 via Le/BGK. Dissent
explicit: budget for this blueprint before Le acquisition or BGK G1 gate is
misallocation.

### 4.2 The mathematics is mislabelled, and the bound is suspicious

- Bugeaud–Laurent is a lower bound for linear forms in p-adic logarithms —
  a deep theorem. A blueprint with "no LLL" and elementary TruncLogExp is
  not formalizing Bugeaud–Laurent; it is presumably doing Skolem/Strassmann:
  X_r along an arithmetic progression is p-adic analytic in r, zeros in Z_p
  are finite and separated. That gives finiteness per progression, and a
  digit-tree search that terminates *if* coefficient valuations bound the
  zero count/separation. Conflating the two names hides which theorem
  carries the bound.
- **|n|<7.5×10⁶**: derivation absent. Raw Baker-type bounds for such
  equations are typically astronomically larger; bounds this small usually
  come *after* LLL reduction — which the blueprint explicitly excludes.
  Contradiction to resolve: either the bound comes from Strassmann
  coefficient valuations (then show the coefficient computation) or from
  LLL (then "no LLL" is false) or it is invented. Also undefined: is n the
  orbit index r, the exponent k, or b? r≈k·log(12)/log(ε)≈0.83k, so the
  distinction is a constant factor — but a blueprint must say.
- **15 base-3 digits**: 3¹⁴=4.78×10⁶ < 7.5×10⁶ < 3¹⁵=1.43×10⁷, so 15 digits
  (positions 0–14) is arithmetically consistent with |n|<7.5×10⁶. But digit
  checking via Hensel tree is not O(log M_max) unless lifts are unique.
  **Hensel off-by-one / branching:** lifting a root mod 3^s to mod 3^{s+1}
  is unique iff derivative ≢0 mod 3. Here p=3 divides a, ε=10+3√11≡1 mod 3
  in the ring, the analytic function's derivative at a root can vanish
  mod 3, and then a node has 0 or 3 children. Tree size can blow up or,
  worse, a uniqueness-assuming search *misses branches and "proves"
  exclusion falsely*. This is the single most dangerous step in the
  blueprint: it can produce a wrong proof, not just a failed one. Every
  node needs derivative valuation recorded; termination needs the
  Strassmann bound, not the digit count.
- **QuadVal normalization trap:** D=11, p=3: Legendre (11/3)=(2/3)=−1, so 3
  is **inert** in Q(√11); prime above 3 has residue field F₉, and
  v₃(N(x))=2·v_𝔭(x) under the normalized extension valuation. Log/exp
  convergence radii (v>0 for log, v>1/(p−1)=1/2 for exp) and truncation
  error bounds differ by the factor 2 depending on normalization. A
  QuadVal module that does not pin normalization will be off by exactly
  the kind of factor that invalidates a separation bound. ε−1=9+3√11
  =3(3+√11), N(3+√11)=−2, so v₃(ε−1)=1 exactly — log ε converges, fine;
  but seed α₀ factors and the analytic parametrization r↦α₀ε^r need the
  same care at p=2 as well (solution needs v₂ and v₃ simultaneously, §2.4;
  a p=3-only argument must still exclude via v₃ alone: v₃(X_r)=k with
  X_r≈ε^r growth — that is the actual equation to solve, state it).

### 4.3 Formalization reality

"No Padic imports" means building p-adic analysis (valuation, log/exp
series, Strassmann) from scratch in the submission pin v4.33.1 — that is
the project, not a shortcut. 3 sprints/12–18 checks for that plus
Bezout2D/InterpDet/Base12 assembly is not credible; lab history says
analytic formalizations overrun (Round 10 Skeptic: BGK 15–30% one sprint).
75–85% compile odds: rejected.

**Demand:** name the theorem actually used; derive |n| bound in writing;
Hensel tree with derivative valuations and branching accounted; valuation
normalization pinned; statement of exactly which leaf/fragment this
discharges (answer: none).

---

## 5. Baker-gated leaf statements — HAND-WAVED AS DIGESTED

**Verdict: as stated in the digest ("document two Baker-gated leaves"),
these are not statements. A Baker-gated leaf is only useful if it is exact
enough that (a) main's reduction can consume it, (b) a future Baker
formalization could discharge it without re-negotiating quantifiers, and
(c) small cases/solutions are correctly included or excluded. Odds the
Gemini versions meet that bar without rewrite: ≤20%.**

Exact forms I would accept (Jay orientation; translate to tree letters
before any file):

1. **H1 residual (BGK + finisher):** ∀ a b M, 3≤a≤39 → 5≤M → Odd M →
   R_M(a)=R_3(b) → False. (a=2 excluded: solutions (2,5,5),(2,90,13) live
   there and are already on main; M=5,7,9,11,13 already Runge-discharged
   for all a, so the genuinely gated part is M≥15 — say so, or the leaf
   double-counts proved work.) Note BGK §5.5.1 finishes this via Magma
   elliptic integral points, not Baker per se; calling it "Baker-gated"
   mislabels the finisher and could misdirect a formalization attempt.
2. **H2 lifting bases:** ∀ a b k, a∈S → 2≤k → R_{2k}(a)=R_3(b) → False,
   where S must be an *explicitly defined* set (e.g. a≤1000 ∧ ¬obstructed(a)
   with obstructed defined via complete seed/period certificate, §2.3).
   As digested, S is undefined, "lifting" is undefined, and the leaf would
   be neither provable nor consumable. Also this leaf, even proved, does
   not close H2 (a unbounded) — it must be documented as a fragment.
3. **H3 gcd≥2 residual:** ∀ a b M N, 4≤N<M → d=gcd(M−1,N−1)≥2 → a<36^N →
   R_M(a)=R_N(b) → (classification). The bound a<36^N is *proved* (BGK
   Thm 1); the gated content is bounding M / per-a finisher. A leaf that
   puts a<36^N on the gated side understates what is known; a leaf without
   N fixed is not finite and Baker does not apply uniformly in N.

Common hand-wave failure modes to check in Gemini text: missing a≥2/b>a;
M,N parity or ≥ ranges dropped; solutions (31,8191) not excluded where
they live; "for sufficiently large" without effective constant (Baker
gives effective, so demand the constant or admit it is not Baker);
dependence of bound on a or N suppressed.

---

## 6. Summary odds and dissent

| Item | Claim as digested | Skeptic odds claim is correct/complete | Leaf movement if true |
|---|---|---|---|
| 1a a=t² descent | elementary, closes family | ≤15% complete as described; ~55% via lab probe+LTE | none (branch-A fragment, t≡0 mod 6) |
| 1b a=t²−1 descent | elementary, closes family | ≤10% | none (branch-A fragment) |
| 2 orbit classification a≤1000 | obstructed/lifting via mod a² | ≤25% as described (seed/order/ε traps); a=6 obstruction itself verified | none (fixed bases) |
| 3 Strategist 6.8^N/4^N | exclusion/floor | ≤20%; 4^N floor false at N=3 under natural reading | unclear until N defined |
| 3′ BGK crude redesign | a≤64/100 cheaper | 60–70% on paper (lab's own plan, G1 gate open) | real: H1 leaf a≤B |
| 4 Bugeaud–Laurent blueprint | 5 modules, 75–85%, \|n\|<7.5e6 | ≤10% delivers a=12; compile odds rejected | none |
| 5 Baker-gated leaves | document two leaves | ≤20% exact as digested | only if rewritten exact |

Dissent, explicit: (i) Gemini material does not change any Round-10 odds —
full solve <1% (Skeptic <0.1%), H2 closure <0.5%, useful leaf movement
20–35% essentially all BGK. (ii) Priority remains Le-text acquisition
(dominates BGK on expected H1 value) and BGK crude-redesign gate G1
(paper/numeric, no Lean). (iii) Items 1,2,4 are fragment programmes with
density-zero or fixed-base payoff; presenting them as H2 progress repeats
the Jacobi-thinning error (Round 7–8: thinning ceiling on H2 is 0%, proved
by CRT/Hensel witness — and §2/§4 above are thinning's p-adic cousins).
(iv) Nothing from this thread enters the research record as mathematics
until full text with exact statements is supplied and independently
re-derived; the PR #102 and a≥65 episodes are the controlling precedent.
