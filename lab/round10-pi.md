# Round 10 — PI report: gate criteria, orientation translation, contingent sprint order

Principal Investigator, Seven-Agent Lab. Design/verification only: no Lean
checks, no builds, no heavy computation were run for this report. Sources:
`jay-roadmap-pade-banwait-h2.md` (64 lines), `research-record.md` tail
(Rounds 7–9; 813 lines total), and `lab/tree/` (R1.lean 64,
R1.H1.R2.lean 98, R1.H2.R1.lean 927, R1.H2.R2.lean 148, R1.H3.R1.lean 231,
proofs-R1.H2.R2.H1.lean 46 lines; headers and leaf definitions read directly).

Adversarial headline, before any gate is run: **two of Jay's four items are
already subsumed on main in the exact form proposed** (a = s²+1, and Banwait
a = 2 direct discharge). This is proved from the tree files below, not
conjectured. The genuinely open upside is BGK Padé (item 1) and, at much
lower probability, Richaud–Degert (item 3b). Moonshot stays zero-Lean.

---

## 1. Orientation translation table (Jay notation is canonical in this round)

Jay (fixed): **R_M(a) = R_N(b)**, a = smaller base, M = longer length;
b = larger base, N = shorter length. Solutions (a,b,M,N) = (2,5,5,3),
(2,90,13,3). Top-level cases: **H1**: N=3, M odd; **H2**: N=3, M even;
**H3**: M,N ≥ 4.

The desk/tree does **not** use one letter convention. It uses two, and they
disagree with each other. This is the single most dangerous trap in the round.

| Context | Desk equation | Desk x | Desk y | Desk m | Desk n | In Jay letters |
|---|---|---|---|---|---|---|
| R1.H1 / R1.H2 (top) | `repunit x 3 = repunit y n` | **b** (3-digit base) | **a** (small base) | — | **M** | R_M(a) = R_3(b), N=3 |
| R1.H3 (top) | `repunit x m = repunit y n`, x≠y | either | either | either | either | unsorted |
| R1.H3.R1 leaves | `repunit x m = repunit y n`, x<y, n<m | **a** | **b** | **M** | **N** | R_M(a) = R_N(b) ✓ same as Jay |
| Round-8 Jay filters | R_m(x_J) = R_3(y_J) | x_J = **a** | y_J = **b** | m = M | — | already Jay orientation |

So: **in H1/H2 desk files, x=b and y=a (flipped vs Jay); in H3 desk files,
x=a and y=b (same as Jay).** Any lemma imported across the H2/H3 boundary
must be re-lettered explicitly. The Round-8 filters died exactly here
(x_J = desk y; translated consequences already in R1.H2.R1).

### Leaf-by-leaf translation

Top-level (R1.lean): H1 = N=3, M odd (Yuan); H2 = N=3, M even; H3 = M,N≥4.
Note leaf names H1/H2/H3 *inside* each reduction collide with top-level
H1/H2/H3 and mean different things. Always cite the full path.

- **R1.H1.R2.H1** (leaf, proved on main, 484 lines): desk y=2 ⇒ **a=2**,
  M odd ≥5, M∉{5,13}, b²+b+1 = 2^M−1. Full Ramanujan–Nagell. **Closed.**
- **R1.H1.R2.H2** (leaf, open): **a≥3, a<b, M odd ≥5, a ∣ b(b+1)**,
  b²+b+1 = R_M(a). This is the BGK/Le target leaf.
- **R1.H2.R1.H1** (leaf, open; "branch A"): desk y≡0 mod 6 ⇒ **a≡0 (mod 6)**,
  desk n=2t ⇒ **M=2t, t≥3** (M≥6 even), a<b, b≢1 mod 3, every prime factor
  of b²+b+1 ≡1 mod 3, cube-split a=uv coprime with u³∣b−a, v³∣b+a+1,
  Jacobi conditions (mod 17 if t odd; mod 7,13 if t≡1 mod 3; mod 19 if
  t≡2 mod 3; J(4a+1|241)≠−1 if t≡1 mod 6), a²+1∣b²+b+1 if t even.
- **R1.H2.R1.H2** (leaf, open; "branch B"): desk y≡2 mod 18 ⇒
  **a≡2 (mod 18), a≥20, ¬IsSquare(a−1)**, **M=2t, t≡1 mod 6, t≥7**
  (M≡2 mod 12, M≥14), every divisor of t ≡1 mod 6, b≡1 mod 3, 9∤b²+b+1,
  same cube-split and Jacobi package (17/13/7/241 unconditional in leaf).
- **R1.H2.R2.H1** (leaf, proved, 46 lines): **M=4** (N=3). Closed.
  R1.H2.R2 also proves **a=2 impossible for all even M≥4** elementarily
  (`elim_base_two_even`: (2^{k+1}−(2b+1))(2^{k+1}+(2b+1))=7, M=2k).
- **R1.H2.R2.H2** (leaf, open but dominated by R1.H2.R1 route; do not attack).
- **R1.H3.R1.H1** (leaf, open): a,b odd, M,N even, 4≤N<M, M≥6.
- **R1.H3.R1.H2** (leaf, open): **a=2**, b≥3, 4≤N<M, (b−1)(2^M−1)=b^N−1.
- **R1.H3.R1.H3** (leaf, open): a≥3, a<b, 4≤N<M, parity implications only.

Direct answers to the brief: desk "y≡0 mod 6" = **a≡0 mod 6** (branch A,
M even ≥6); desk "y≡2 mod 18" = **a≡2 mod 18** (branch B, M≡2 mod 12,
M≥14). In both, the congruence is on the **small base a**, never on b.
Any roadmap statement of the form "a = s²+1" or "a=2" is about desk y in
H1/H2 files. Conversely BGK's bound "a≤39" must be checked against BGK's
own letters before use (Gate 1, item G1.2) — if BGK bounds the *large*
base, the whole sprint inverts and is worthless.

---

## 2. Exact gate criteria

A gate is a *pre-Lean* decision procedure. PASS = sprint may be proposed to
Jay with the stated evidence in hand. FAIL = item is killed or demoted as
specified; no Lean budget may be spent "to see". Partial credit does not
exist at gate level; unresolved evidence = FAIL until produced.

### Gate 1 — BGK 2020 Padé (Bennett–Gherga–Kreso, TAMS 2020)

Claim to verify: with d = gcd(M−1,N−1) ≥ 2, an unconditional Padé argument
bounds the small base a with **no dependence on M**; for H1 (N=3, M odd,
d=2) Prop. 2.1 gives 2≤a≤39 for all odd M≥5.

PASS requires **all** of:
- G1.1 Source in hand: the actual paper PDF (roadmap URL verified live or
  an equivalent publisher/arXiv copy), Theorem 1 and Prop. 2.1 transcribed
  verbatim with hypotheses, page numbers. A secondary citation is not evidence.
- G1.2 Orientation audit: BGK's letters mapped to Jay's in writing; the
  bounded quantity is confirmed to be the **small base a** (desk y in H1),
  and the bound 39 (or corrected value) is for d=2, N=3 specifically —
  not for a ratio, not asymptotic, not "for M large".
- G1.3 Hypothesis audit: every hypothesis of Thm 1/Prop 2.1 checked against
  R1.H1.R2.H2 leaf conditions (a≥3, M odd ≥5) and against H3 gcd≥2 slices
  (odd–odd M,N≥5; N=4, M≡1 mod 3; M−1=3(N−1)). Exceptions, small-case
  carve-outs, and any dependence of the constant on d, m₀, n₀ listed
  explicitly. If the constant grows with d, the H3 claim must be restated
  per-d and re-priced; H1 (d=2 fixed) is unaffected.
- G1.4 No hidden BHV/Baker/abc: the proof of the used statement is
  self-contained Padé (Beukers off-diagonal approximants to (1+z)^{1/d})
  with explicit polynomials and an elementary remainder bound. If any step
  cites linear forms in logarithms, PASS is void.
- G1.5 Lean-cost sketch: Padé polynomials as explicit finite binomial sums,
  determinant identity algebraic, remainder a 1D real integral or positive
  series bound on [0,1]; a named list of the 3 hardest formalization steps
  with line/check estimates, and confirmation that no contour integration,
  no Mathlib-absent special-function API is needed. Estimate must fit a
  single sprint budget Jay can approve (propose the number; do not assume).
- G1.6 Residual problem stated honestly: PASS buys "a≥40 dead in H1" plus
  38 fixed-base equations R_M(a)=b²+b+1, a=2..39 (a=2 already closed;
  effectively a=3..39), M odd variable. It does **not** close H1. The
  report must say what closes each fixed a (Le, Banwait-template, Skolem,
  or "unknown") — a bound with no residual plan is a fragment, priced as such.

FAIL if: paper/statement cannot be obtained; bound is on b or on M;
constant depends on M; proof needs BHV/Baker; hypotheses exclude part of
the leaf (e.g. only M≡1 mod something) without a complementary argument;
or Lean estimate exceeds ~2× the Runge-chunk precedent with no chunking.
FAIL consequence: H1 reverts to Le-acquisition gate (unchanged since
Round 3); BGK may still be recorded as literature, zero Lean.

### Gate 2 — Banwait 2026 Ramanujan–Nagell port

**Pre-gate finding (already established, tree-verified): direct discharge
value is zero.** a=2 in H1 is proved on main (R1.H1.R2.H1, 484 lines, full
RN). a=2 in H2 is proved elementarily on main twice over: R1.H2.R2
`elim_base_two_even` (all even M≥4) and R1.H2.R1 `not_square` (a−1=1 is a
square; see Gate 3). There is no leaf, in either parity, that a Banwait
port would close. Anyone proposing the port as a discharge has flipped
orientation or not read the tree.

The only live claim is **template value** for fixed a∈{3..39} (post-BGK)
via Q(√(−(a−1)(3a+1))) class-number/local-obstruction/Skolem methods.

PASS (template only) requires all of:
- G2.1 Existence verified: arXiv:2604.09808 (or corrected identifier)
  resolves; authors, statement, and Lean repo located. The RN statement
  must be the full classification (2^n−7=x², n∈{3,4,5,7,15} in standard
  form; equivalently b²+b+1=2^M−1 ⇒ M∈{5,13} for M≥5 odd — transformation
  (2b+1)²=2^{M+2}−7 shown explicitly).
- G2.2 Sorry-free verified by inspection (grep for sorry/axiom/admit in
  the actual source, not the abstract), Mathlib/Lean version noted,
  licence permits reuse, file sizes (Helpers.lean, Basic.lean) recorded.
- G2.3 Transfer argument, not analogy: for at least one specific a∈{3..39}
  with a≥3, a worked-on-paper demonstration that the Banwait architecture
  (QuadraticAlgebra ℤ (−2) 1 Euclidean domain + 7-adic LTE, or its analogue
  for D_a=−(a−1)(3a+1)) actually runs: class number of Q(√D_a) computed,
  unit group handled, the prime for LTE identified, and the step where
  a=2's special structure (D=−7, class number 1, Euclidean) was used is
  named and shown replaceable. "Similar in spirit" = FAIL.
- G2.4 Cost comparison vs alternatives for the same fixed a (Le route if
  it lands, Skolem/Strassmann from scratch, elementary local obstruction).
  Template must win on estimated checks for ≥ several values of a, not one.

FAIL if: paper/repo not found; sorry present; statement weaker than full
RN; or transfer needs class-number >1 machinery Mathlib lacks with no
workaround. FAIL consequence: item deleted from sprint order entirely
(direct value already zero); record as audited-and-duplicative, like the
Round-8 filters. Fetching/verifying G2.1–G2.2 is cheap and may run in
parallel with Gate 1; G2.3–G2.4 paper work only if Gate 1 passes (without
a≤39 there is no finite a-list for a template to serve).

### Gate 3 — a = s²+1 in H2

**Verdict already reached: mathematically TRUE, novelty FAIL — fully
subsumed on main.** R1.H2.R1.lean line 272, `lemma not_square`: for all
desk x,y,t with y≥2, t≥2, x²+x+1 = repunit y (t+t) ⇒ ¬IsSquare(y−1).
Translated: **for all even M=2t≥4, a−1 is not a square, i.e. a≠s²+1** —
exactly Jay's claim, in full generality, already Lean-proved on main.
It is exported as a hypothesis in branch B (a≡2 mod 18, where a=s²+1 is
congruence-possible: s²≡1 mod 18) and is not needed in branch A
(a≡0 mod 6 excludes a=s²+1 already: squares mod 6 ∈{0,1,3,4}, so
s²+1∈{1,2,4,5}). The roadmap's factorisation ((2a^k)²−s²(2b+1)²=3a+1,
gap argument) is the same proof the tree already contains.

Gate criteria, for the record: PASS would have required the statement to
be absent from R1.H2.R1/R2 under translation. It is present. **No sprint,
no checks, no re-derivation.** Sole residual action: coordinator notes
subsumption in the record so this is not re-proposed. (If a future
reduction file wants ¬IsSquare(a−1) as a branch-A leaf hypothesis for
packaging symmetry, that is a one-line import from existing main content,
not new mathematics, and still not worth a check on its own.)

### Gate 4 — Richaud–Degert Pell-power probe (H2, non-square D=a−1)

Setup (verified by hand): M=2k, b²+b+1=R_{2k}(a), D=a−1, X=2a^k,
Y=2b+1 gives **X²−DY²=3D+4** (check: (a−1)(4b²+4b+1)=(a−1)(4R_{2k}(a)−3)
=4(a^{2k}−1)−3a+3; 4a^{2k}−that=3a+1=3D+4 ✓). Note H2 forces a even
(desk y even), so **D is odd**; and Gate 3 forces D non-square. RD families
a−1=s²±1, s²±2, s²±2s must first be parity-filtered (D odd) and the
D-square case deleted; several subfamilies die immediately (e.g. s²+1
with s even gives D odd but a=s²+2; s²−1 needs s even, etc. — enumeration
is part of the gate evidence, not assumed).

PASS requires all of:
- G4.1 One named infinite subfamily (explicit a(s), s range, parity) with
  explicit fundamental unit ε of Q(√D) (RD form) and the finite list of
  seed solutions of X²−DY²=3D+4 from which all solutions arise as
  u_r=αε^r+ᾱε̄^r — with the seed-enumeration bound proved, not sampled.
- G4.2 A complete on-paper contradiction for that subfamily: a prime p
  (fixed, or explicit in s) where v_p(u_r) growth (LTE in the quadratic
  ring, hypotheses checked: p∤2D, p∤α, ramification handled) is
  incompatible with u_r=2(D+1)^k for all k≥2, s in range — including the
  small (s,k) exceptions as a finite explicit list. Density arguments,
  "most s", or congruence conditions on s/k do **not** pass: Round 8
  proved congruence/Jacobi thinning has a 0% ceiling on H2 (CRT/Hensel
  witness for every fixed t), and a disguised congruence condition on the
  subfamily inherits that ceiling.
- G4.3 Non-subsumption: the subfamily is not already excluded by
  R1.H2.R1 branch conditions (a mod 6/18, Jacobi package, cube-split).
  In particular state which branch (A: a≡0 mod 6; B: a≡2 mod 18) the
  subfamily lands in — a subfamily landing in neither is vacuous, and one
  landing in B must respect t≡1 mod 6, M≥14.
- G4.4 Lean-cost sketch for the p-adic valuation step in Mathlib
  (what exists: padicValNat/LTE for ℤ; what does not: LTE in quadratic
  rings — cf. odd-odd gap-two, still blocked on exactly this). If the
  proof needs quadratic-ring LTE, cost it as new infrastructure
  (250–350 lines precedent from Round 8 design) and say so.

FAIL if: only heuristic valuation growth; seed list not provably complete;
contradiction holds only for s in a congruence subclass (thinning ceiling);
or every parity-surviving RD subfamily is branch-vacuous. FAIL consequence:
H2 remains with no non-congruence candidate; record honestly, do not
substitute more Jacobi moduli (257/65537/205/3277 already proved;
341/5461 known diminishing). PASS consequence is still only a
parametric-family exclusion — it closes no leaf; price it as a fragment.

### Gate 5 — Moonshot (coupled-cofactor height / Beal cover-height adaptation)

Zero Lean budget, by Jay's instruction and by PI concurrence. This gate is
for *continued paper exploration only*.

PASS (to keep exploring) requires a written statement of a bound that:
- G5.1 Applies to a gcd(M−1,N−1)=1 family (all of H2, or a named H3
  subfamily) — a result covering only gcd≥2 is BGK territory, not moonshot.
- G5.2 Is unconditional (no abc, no BHV/Baker with ineffective or
  astronomically ineffective constants) **or** conditional with constants
  explicitly beating the generic abc tower for the Goormaghtigh shape
  a^M(b−1)−b^N(a−1)=b−a / 4a^M−(a−1)u²=3a+1, with the comparison computed,
  not asserted.
- G5.3 Identifies where coupled linear-polynomial cofactors (vs arbitrary
  squarefree parts in Beal) actually save height, in one displayed
  inequality chain that a skeptic can check line by line.

FAIL if: restates abc; needs a cover whose genus/height computation is
hand-waved; or bound is worse than known conditional bounds. FAIL
consequence: exploration stops, no record entry beyond the verdict.
Even on PASS: no Lean, no sprint slot, until Jay explicitly promotes it.

---

## 3. Ranked sprint order, contingent on gate outcomes

Gate-running order (cheap first, parallel where independent):
**Gate 3 (done, FAIL-subsumed) → Gate 1 + G2.1/G2.2 fetch in parallel →
Gate 4 paper probe → Gate 5 paper only.** Gate 4's probe is paper-cheap
but Lean-expensive; Gate 2's transfer work (G2.3–G2.4) is gated on Gate 1.

Sprint order by outcome:

1. **If Gate 1 PASS:** BGK Padé engine is Sprint 1 (H1 a≤39 + H3 gcd≥2
   slice as one module, chunked: d=2 first, general d only if G1.3 shows
   d-uniform constants). This is the first unconditional, M-independent
   progress on H1 available to us and partially de-risks the Le gate
   (finite a-list even if Le stays shut). Sprint 2 then = fixed-a
   programme a=3..39, method per-a decided by Gate 2 template verdict and
   Le status; do not pre-commit to Banwait template.
2. **If Gate 1 FAIL:** no Padé sprint. H1 stays on Le acquisition
   (Round-3 gate, unchanged). Promote Gate 4: if PASS, RD subfamily
   exclusion is Sprint 1 (fragment value, H2); if FAIL, H2 has no live
   non-congruence candidate and the honest recommendation is H3 fragments
   / odd-odd gap-two completion (Round-8 queue) over further H2 thinning.
3. **Banwait:** never a sprint as discharge (zero value, proved above).
   Template sprint only if Gate 1 PASS **and** Gate 2 PASS, ranked inside
   the fixed-a programme by G2.4 cost comparison.
4. **a=s²+1:** deleted. No contingency revives it.
5. **Moonshot:** no sprint slot under any gate outcome this round.

This **reorders Jay's roadmap** in two places, flagged for his decision:
Banwait demoted from #2 to conditional-inside-fixed-a (duplication), and
a=s²+1 deleted from #3 (subsumed), leaving RD as the whole of item 3.
BGK at #1 and moonshot at #4 (zero Lean) are endorsed as proposed.

Odds (PI, adversarial): Gate 1 PASS 55–70% (main risks: orientation/
constant surprise in Prop. 2.1, hidden hypothesis); BGK formalizes within
one sprint if PASS, 50–65%. Gate 2 existence/sorry-free 70%+, template
PASS ≤25%. Gate 4 PASS 10–20%. Gate 5 PASS <10%. Full solve <1%
unchanged; H1 closure still needs Le or all 37 fixed-a cases — BGK alone
does not close it, and no report may imply otherwise.

## 4. Risks and CPU discipline

- **Orientation flips** are the top risk (two desk conventions, leaf-name
  collisions, BGK's own letters). Every brief this round must carry the
  translation table or cite it; every claimed bound must name which base
  it bounds in Jay letters.
- **Duplication** is the second risk and already bit twice in this
  roadmap. Grep the tree (translated) before proposing any "quick gate"
  lemma; R1.H2.R1's 927 lines contain more than its leaf statements export.
- **CPU:** this round is reading/fetching/paper only. No Lean checks, no
  builds, no `decide` benchmarks, no searches beyond lightweight arithmetic
  (small residue/constant checks). PDF fetches are single downloads, not
  crawls. When a sprint is later approved: checks sequential, never
  parallel (Round 9 wall 12–21 min/check under throttling, user+sys
  3–4 min — parallelism buys nothing and risks OOM/timeout cascades);
  explicit check budget approved by Jay before starting, small diagnosed
  slips do not silently extend it; every claimed result independently
  log-grepped for `error`/`sorry` with line counts verified (Jay's
  standing instruction); `decide +kernel` only on pre-bounded finite
  ranges with the m=13 precedent (~12 s kernel) as the scale reference.
- **Honesty:** gates report PASS/FAIL against the criteria above with
  evidence attached (transcribed statements, grep results, worked family).
  "Promising" is not a gate outcome. Nothing here closes a leaf; BGK PASS
  would bound a, RD PASS would exclude a subfamily, and both must be
  reported as exactly that.
