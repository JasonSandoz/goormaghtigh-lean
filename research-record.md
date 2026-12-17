# Goormaghtigh Conjecture — Seven-Agent Lab Research Record

Problem: `Goormaghtigh.goormaghtigh_conjecture` (Left to Solve). Lease held by main
agent (role LEAD); lab works scratch only, no submission, no desk notes from lab.
Dates: 2026-12-15/16. Jay's instruction: "Try and solve or using openais new proofs.
Don't back talk just try", then "Stop all other work that doesn't involve this. You can
take the lease but you'll still need to download openais repo and use their proofs for
this proof", then a concrete abc-finiteness sketch, then "get to work and make it good
and fast".

Cast: Dr. Mara Ellison (PI), Prof. Ilya Rosen (Pure), Dr. Sana Iqbal (Quantum),
Dr. Leo Park (Computational), Dr. Ruth Varga (Skeptic), Dr. Tomás Ibarra
(Outside-the-Box), Dr. Helen Cho (Proof Architect). Full agent reports in
`~/workspace/goormaghtigh/lab/` (pi 384, pure 662, quantum 407, computational 280,
skeptic 487, outside 324, proof-architect 489 lines; verified by wc).

Target (exact): `theorem goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) :
N = 31 ∨ N = 8191`, `repunit b d := ∑ i ∈ Finset.range d, b^i`, bases ≥ 2 distinct,
lengths ≥ 3. STEP 0 done by main agent: no competing proof PR (only reduction batch
#287307), no proofs file on main, no Palomar entry, no Goormaghtigh code in
openai/math, statement faithful. Root reduced on main (R1): H1 = length 3 vs odd
length, H2 = length 3 vs even length, H3 = both lengths ≥ 4. H2 further reduced
(R1.H2.R1, 927 lines, deep constraints). Proved leaves on main:
R1.H1.R1.H1, R1.H1.R2.H1, R1.H2.R2.H1 (contents not yet read — GitHub 429; duplication
check incomplete, gates novelty claims, not correctness).

Notation warning: two conventions in play. Desk R1: `repunit x 3 = repunit y n`
(x = length-3 base). Jay's sketch: `R_m(x) = R_n(y)`, m > n, x < y (x = longer-length
base). Case (3,5) in Jay notation = R_5(x) = R_3(y), solution x=2, y=5.

---

## Round 1 — OpenAI Nagell–Ljunggren mining + attack space

### What the manuscript actually proves (Pure extraction, Skeptic audit)

Source: `~/workspace/goormaghtigh/openai/beal-main.tex` (3928 lines; duplicate at
`~/workspace/goormaghtigh/beal-nagell-ljunggren-main.tex`), repunit section
lines 3167–3447.

- **thm:repunit** (ll.3178–3181): for x ≥ 2, n ≥ 12, some prime occurs to order
  (valuation v_p, NOT multiplicative order) one or two in N_n(x) = (x^n−1)/(x−1).
  Equivalently N_n(x) is not 3-full.
- **cor:nagell**: N_n(x) = y^q (x,y > 1, n > 2, q ≥ 2) only for
  (x,y,n,q) = (3,11,5,2), (7,20,4,2), (18,7,3,3); repunits 121, 400, 343.
  Uses cited Ljunggren (squares) + cited Bugeaud–Mihăilescu (least prime factor of
  n ≥ 29) + thm:repunit contradicting 3-fullness for q ≥ 3.
- Proof skeleton: primitive sums A = B + C; dihedral cover D (degree 6) / cover X
  (degree 12); companion Height paper's spectral height inequality averaged to a
  master inequality (eq:master, ll.1302–1309); local rates G_0(4)+G_1(3) < 1/6 <
  T_0/2+G_1(3); assume N_n(x) 3-full, apply to 1 = x^n − (x−1)N_n(x); exceptional
  primes (v_p ∈ {1,2}) divide x−1 entirely — **this is where 3-fullness is used** —
  cost O(log x) vs gain ~0.0221·n·log x; cases n ≥ 16, 15, 14, 13 (Runge-type cube
  exclusion), 12 (separate application) close it.
- Skeptic re-derived the section and verified every tight margin numerically
  (n=16, x=4 clears by 3×10⁻⁶; Φ_D margin 5.7×10⁻⁷). **No fatal slip given
  eq:master.** But eq:master and all local gains rest on two unreviewed companion
  manuscripts (Height, Windows), cited throughout; the general spectral inequality
  is never even stated in the Beal TeX (Quantum: imported as Thm 3.3/2.1 of the
  companion; "tensor" never occurs in the Beal TeX). Chain: tensor geometry →
  adelic comparison → spectral height → Beal. Not self-contained, not peer-reviewed,
  Nagell–Ljunggren not Lean-formalized (their Lean covers Beal only, different proof).
- Literature status: Nagell–Ljunggren genuinely open (squares settled, cubes
  restricted, finiteness unknown even for n = q). The manuscript claims abc-strength
  input the field does not have. Treat as unverified claim, never as ingredient.

### Transfer verdict: fails at exactly one hypothesis — 3-fullness

R_m(x) = R_n(y) forces no perfect-power/3-full structure. Both known solutions are
prime (31, 8191 have v_p = 1), satisfying thm:repunit's conclusion with no
contradiction. Exceptional primes are no longer confined to y−1; E_0 can be ~N and
the 0.235·log E_0 cost swamps the 0.0221·n gain. Composite length, both-even,
length-3, near-power rescues all killed (Pure §3, Skeptic §3). Quantitatively the
method proves E_0 ≳ N^0.094; transfer would need the opposite bound.

Conditional partial transfer of the machine (unproved sketch, Pure §3.4 / Quantum /
Skeptic §4): cross sum x^m − y^n = x − y (gcd(x,y)=1 primitive) — rates
ρ_0(m)+ρ_1(n) vs 1/6: (3,4) = .16401 fails, (3,5) = .16896, (4,4) = .17311 pass.
So conditional on the unverified master inequality, H3 (both ≥ 4) would have bounded
height modulo primitivity (gcd(x,y) > 1 exceptional primes can eat the excess;
elementary handle only d² | x−y), while H1/H2 (m = 3, containing both solutions)
fall short by ~0.013H provably for squarefree x. Family 383 abc on
y^n + (x−y) = x^m would bound even (3,4) primitively — same gcd obstruction.
Vojta/Zilber–Pink need a fixed variety; exponents vary. **No Lean-usable ingredient.**

### Classical state (PI / Outside)

- Finiteness of Goormaghtigh solutions is open unconditionally.
- **H1 is solved in the literature**: Yuan 2005, J. Number Theory 112, 20–25
  (Pell equations + Le's gcd lemma; He 2009 variant). Both solutions live in H1.
  Formalizing Yuan is the only unconditional branch-closer (sprint odds 25–40%,
  risk is formalization friction).
- H2 residue: even length ≥ 10 ((3,4) elementary — see Round 2; (3,6), (3,8) by
  Bennett–Garbuz–Marten heavy machinery). Existing H2 reduction already carries
  parity, factorisations, prime-divisor 3-or-1-mod-3, y ≢ 1 mod 3, cube-split
  a³/b³, Jacobi obstructions mod 17/13/7/19/241, y ≥ 20 in one branch.
- H3 known-complete subregions rest on Baker/Runge/Chabauty — not Mathlib.
- Outside routes ranked: (1) Runge squeeze (3,5) complete + (3,7) empty, elementary;
  (2) structural divisor package (prime-length divisor congruence p = ℓ or
  ℓ | p−1; factorisation gcds; base-gcd valuations v_p(x) = v_p(y), x ≡ y mod d²);
  (3) Ramanujan–Nagell base-2 (R_3(x) = 2^n − 1; weeks of ℚ(√−7) ring building).
  Dead ends: covering moduli alone, Baker/S-unit formalization, Catalan (absent from
  Mathlib, wrong shape), composite-to-prime-length reduction (false), full
  Bang–Zsigmondy (payoff ≪ cost; Zsigmondy absent from Mathlib — grep-verified),
  elliptic integral points in Lean (no API).
- Computational: collisions complete to value ≤ 10^18 (1,037,545 length-≥4 repunits
  hashed + discriminant test for length 3, 2.73 s): exactly 31 and 8191.
  R_n(2) has length-3 partner only n = 5, 13 for n ≤ 100,000. thm:repunit tested on
  5,302 samples, 0 failures (sanity, not proof). Kernel `decide` bounded verification
  worthless vs Grantham's 10^700 prime exclusion.
- Mathlib API (Proof Architect, grep-verified in TauCeti pin v4.37.0-rc1):
  geom_sum_succ, geom_sum_mul_add, Nat.geomSum_lt present; **Zsigmondy, Catalan/
  Mihăilescu, LTE absent**. Name drift vs submission pin (v4.33.1-era) is a budgeted
  port-check risk.

Round 1 odds: full solve < 1% (Skeptic < 0.1%); useful partial 50–65%.

---

## Round 2 — Jay's abc-finiteness sketch, verified step by step

Sketch: `~/workspace/goormaghtigh/jay-abc-finiteness-sketch.md` (equations partially
missing in transmission). Pure, Skeptic, Computational independently reconstructed
and verified. **Verdict: Cases 1 and 2 are CORRECT as reconstructed — no failing
step. Jay's argument is genuinely stronger than the classical abc argument.**

### Case 1 (n ≥ 4, m > n): conditional finiteness, ε = 1/40

Triple from (y−1)x^m − (x−1)y^n = y−x: a = (x−1)y^n/g, b = (y−x)/g, c = (y−1)x^m/g,
g = gcd of all three; pairwise coprime exactly (common divisor of two divides third;
large g harmless, g ≤ y−x). rad(abc) ≤ xy(x−1)(y−1)(y−x)/g < x²y³. Dividing c by
rad cancels (y−1), g; x^m > (x−1)y^{n−1} cancels (x−1): **c/rad > y^{n−3}/x**.
Key step: x^{m−1} < R_m(x) = R_n(y) < 2y^{n−1} and m−1 ≥ n give
**x < 2^{1/n} y^{1−1/n}** (y ≥ 3). abc with ε = 1/40: y^{n−4+1/n−5ε} < K_ε·2^{ε+1/n};
n = 4 exponent 1/4 − 1/8 = 1/8, y < 4.6·K_{1/40}^8 (Skeptic prefactor; Computational
reconstruction y < 1176·K^8 — prefactor depends on reconstruction route, K^8 forced);
n ≥ 5 exponent > n − 4.125 ≥ 0.875 bounds n and y; m via 2^{m−1} < 2y³.
Only ε < 1/20 needed. Edge cases (x=2, y=3, n=4, m=n+1, y=x+1) all check.

**Why classical abc lost length 4 and Jay wins:** Grantham's radical bound is the
same; using only x < y in c/rad > y^{n−3}/x gives exponent n−4 (positive iff n ≥ 5 —
the "neither length 3 or 4" threshold). But m > n forces y/x ≳ y^{1/n}, not merely
> 1; the extra y^{1/4} at n = 4 beats the ε-cost y^{1/8}. PI Round 1's "length 4
survives abc" is superseded. Same trick cannot save n = 3 (ratio becomes 1/x) —
hence Case 2. (Caveat: Grantham comparison via PI summary, not Grantham's text;
the mathematics stands regardless.)

### Case 2 (n = 3, m ≥ 6): conditional finiteness, ε = 1/22

R_m(x) = y²+y+1, u = 2y+1: **4x^m = (x−1)u² + (3x+1)** (verified symbolically and at
8191: 32768 = 32761+7). Triple ((x−1)u², 3x+1, 4x^m)/g, pairwise coprime.
rad < 6x³u (ONE power of u; rad(c) ≤ rad(2x) ≤ 2x); sharper rad ≤ 7x²(x−1)u/g via
2x(3x+1) ≤ 7x² (x ≥ 2, equality at x = 2), so c/rad > u/(7x²). x^m ≥ 32x > 3x+1
gives u > √3·x^{(m−1)/2}. ε = 1/22: **x^{(21m−115)/44} < 5·K_{1/22}** (constant
7·6^{1/22}/3^{21/44} = 4.4952 < 5, recomputed exactly). m = 6 exponent 1/4,
x < 625·K_{1/22}^4; exponent linear in m bounds x and m. Threshold sharp: m = 5
exponent −5ε < 0 for all ε > 0, so Case 3 squeezing is genuinely necessary.
Sanity: 8191 forces K_{1/22} > 2.41 (Pure) / ≥ 9.06 on the actual triple
(Computational) — consistent.

### Case 3 ((n,m) = (3,5)): solved elementarily — formalization underway

(2y+1)² = 4x⁴+4x³+4x²+4x+1; (2x²+x)² below it by 3x²+4x+1 > 0;
(2x²+x+1)² above it by x(x−2). x ≥ 3: strictly between consecutive squares,
impossible. x = 2: y = 5, value 31. Hand-verified (main agent), symbolic-verified
(Computational, search x ≤ 10⁶ only (2,5)), Lean scratch by main agent
(`~/workspace/goormaghtigh/case35.lean`, check running at record time) and lab
chunk (`~/workspace/goormaghtigh/chunk1.lean`, 173 lines, API + case35 + case37
stretch, **written but NOT yet Lean-checked** — check aborted on main agent's
no-concurrent-checks order; 0 sorry in source). (3,7) also Runge-closed
unconditionally (Outside): P = 16x³+8x²+6x+5 squeeze for x ≥ 6, x = 2..5 direct
(505, 4369, 21841, 78121 non-squares).

### Case 4 ((n,m) = (3,4)): already closed on main, elementarily

Jay's elliptic data verified correct (Pure/Outside/Computational): Weierstrass
(0,1,1,1,0), Δ = −19, conductor 19, #E(F₅) = 3, torsion ℤ/3, rank 0 (Cremona 19a3),
E(ℚ) = {∞, (0,0), (0,−1)}. But formalizing descent is pointless: desk-H2 n = 4 is
already proved in R1.H2.R1.lean (`cube_contra`/`no_four`, ~48 lines):
(x−y)(x+y+1) = y³ (desk notation), factors coprime, each a cube, b³ = a³+2ab+1
impossible by squeeze. Mathlib has no descent/rank/integral-points API; Jay's route
would be weeks–months to reprove a lemma on main. **Remove (3,4) from all lists.**
Computational: discriminant search x = 2..10⁹ zero hits (sanity only).

### The remaining wall, quantified

Cases 1–2 convert Goormaghtigh finiteness into explicit abc for **every** length
pair. They do not classify. Bounds: y ≲ K_{1/40}^8, x ≲ 625·K_{1/22}^4.
K_{1/40} = 10¹⁰ ⇒ y < 1.176×10⁸³, enumeration infeasible; threshold for y ≤ 10¹² is
K_{1/40} ≤ 13.07. abc form needed: exactly c ≤ K_ε·rad(abc)^{1+ε} for all coprime
positive triples including b = 1; no stronger abc needed (ε < 1/20, < 1/11 suffice).
Family 383 remains unverified; nothing formalizable exists in Mathlib.

### abc vendoring: measured, infeasible under checker rules (Quantum)

Clone audit (main agent): lean/OAI 211,584 files; 5 files contain sorry (7
occurrences, none in NumberTheory); zero axiom declarations; Beal tree 655 files
0 sorry; Nagell/Ljunggren zero Lean mentions. Grep ≠ compilation; nobody has built it.

Dependency closure of ABC.Main (scripted transitive import parse): **507 OAI files,
104,499 lines, 4.13 MB**, ~9,858 declarations, depth 13. Only 239 files/26,978 lines
are ABC; **220 files/69,585 lines (67%) are Transcendence (Schanuel/tensor-height)**
— vendoring abc = vendoring the tensor machinery. External deps Mathlib-only (277
modules) — the only clean axis. Closure sorry/axiom/native_decide-free. But checker
fit fails: module system pervasive (507/507 `module`, ~930 private decls, 27
duplicated private names on concatenation), **226 double-quote chars in 57 files**
(40 mandatory `local notation "…"`, syntax decl, strings), toolchain v4.34.1 vs
submission v4.33.1, and decisive: ~10k declarations serial in one file loses 507-way
Lake parallelism; 30 min needs > 58 lines/sec sustained (estimate ~85 min), memory
borderline vs 7 GB. Explicit-K version (ABC/Effective/Main.lean, not in Main's
closure): 567 files/116,909 lines; K_δ = 3^heightThreshold with
wittLength = 2^⌈64000/η⌉ — for δ = 1/40, η = 1/42, witt ≈ 10^809169; K is a
height-5 exponential tower. **Explicit K buys nothing over existential K.**
Verdict: vendoring infeasible one-file/30-min/no-quotes; as a library it would flip
(sorry-free, Mathlib-only) modulo toolchain pin. Until then: conditional reduction
with abc as named hypothesis.

---

## Round 3 — Adversarial cross-check

- Skeptic vs Pure vs Computational on Cases 1–2: unanimous correct, independent
  reconstructions, constants agree (4.4952; exponents exact). Prefactor discrepancy
  in Case 1 n=4 bound (4.6 vs 1176) is reconstruction-route dependent; K^8 exponent
  is forced either way. Record both, quote neither as canonical.
- PI Round 1 "abc insufficient even if true" — superseded by Jay's tighter bound,
  conditional on reconstruction (now verified). Wall moved: abc strength → K size +
  uncompiled abc.
- Outside Round 1 Route 6 "(3,4) needs elliptic integral points" — retracted by
  Outside itself; difference-of-pronics cube argument was already on main.
- Nagell–Ljunggren transfer: Pure, Skeptic, Quantum, PI unanimous — fails at
  3-fullness; conditional machine transfer insufficient at length 3 and unverified
  regardless. Mining OpenAI was still worthwhile: it forced the abc-triple
  comparison and Jay's sketch is the productive descendant.
- Duplication risk is now the top process risk: proved H1/H2 leaves on main unread
  (429). Case 3 / Yuan novelty gated on reading them; correctness unaffected.

## Round 4 — Ranked attack plan

1. **Case 3 (3,5) formalization + (3,7) Runge + H1 reduction split** (n ∈ {5,7}
   proved vs odd n ≥ 9 open). >90% formalizes; submittable-as-new ~60% pending leaf
   read. Main agent's case35.lean check in flight; lab chunk1.lean (API + case35 +
   case37) written, awaiting sequenced check — diff against case35.lean first, check
   the survivor, grep log error/sorry with exact counts. Budget ≤ 6 checks.
2. **Yuan 2005 H1 formalization** — only unconditional branch-closer. Gates: read H1
   leaves, source/Pell audit. Sprint 25–40%.
3. **Conditional-on-abc finiteness theorem in Lean** (Cases 1–2 as implication,
   abc as hypothesis; powered form c⁴⁰ ≤ K·rad⁴¹ to avoid rpow). Highest-value new
   item; de-risks any future vendoring. 60–75% if formalization of radical bounds
   behaves. Lab value high, desk-leaf value near zero — report honestly as such.
4. **abc vendoring** — do not attempt under current checker rules (measured
   infeasible). Revisit only if multi-file/precompiled deps allowed.
5. **H2/H3 elementary exclusions** — H3 first refined reduction ~70%; H2 already
   deep, further exclusions incremental 40–60%. Structural package port to H1/H3
   (+ base-gcd valuations) is the reusable core.
6. Ramanujan–Nagell base-2: complete subcase, weeks. Bounded search: sanity only.

Lemma list / statement sketches: proof-architect.md (12-lemma API chunk,
dependency-ordered) + outside.md Route 2 (divisor package) + pure.md §3.4
(conditional transfer sketch, do not formalize as theorem).

## Round 5 — Implementation status (honest)

- `~/workspace/goormaghtigh/case35.lean` (main agent): Case 3 squeeze, Mathlib.Tactic
  import, local repunit. Check running at record time; result to be verified by log
  grep before any DONE note. **Not yet verified in this record.**
- `~/workspace/goormaghtigh/chunk1.lean` (lab, 173 lines): repunit API
  (succ/succ'/three/five/seven, closed form, add-length, even-length factorisation),
  square helpers, case35, case37 stretch, #print axioms audit lines. 0 sorry in
  source (grep-verified). **0 of 6 budget checks completed** — check 1 aborted on
  no-concurrent-checks order. Nothing in chunk1 is Lean-verified yet; gap identities
  sympy-verified only.
- Next sequenced step: when main agent's Case 3 lands clean, diff chunk1 vs case35,
  run check on surviving file (API + case37 are the lab's added value), grep log for
  error (distinct locations) and sorry, grep source for sorry, report exact counts
  to main agent. No submission/desk note from lab.

## Honest odds (dissent recorded)

- Full solve in sprint: **< 1%** (PI; Skeptic < 0.1%). Finiteness unconditional is
  open; conditional finiteness wall is K_{1/40}/K_{1/22} size + uncompiled,
  unverifiable-in-checker abc.
- Useful submittable partial: **75–85%** (PI Round 2; Skeptic 30–50% for
  elementary/conditional partials — dissent is about desk value, not provability).
- H1 closure via Yuan in sprint: 25–40%. Conditional finiteness certified in Lean:
  60–75%. Case 3 formalizes: > 90%.

## Top risks

1. Duplication: unread proved leaves on main may already contain Case-3-style or
   Yuan fragments. Mitigation: main agent reads leaf statements when 429 clears.
2. K wall: even granting Family 383, classification needs K astonishingly small
   (≤ 13 for y ≤ 10¹²) or a non-enumerative finisher. Their explicit K is a
   height-5 tower. No path around this today.
3. Unverified-input creep: Height/abc manuscripts are internally consistent where
   audited but rest on unreviewed companions; never let conditional results be
   quoted as unconditional. Every conditional statement must carry its hypothesis.
4. Toolchain drift v4.37.0-rc1 (scratch) vs v4.33.1-era (submission): port-check
   budgeted before any submission claim.

---

## Rounds 3–5 (second lab session, 2026-12-15/16) — Yuan gate, Jay's Runge + pure-ℕ abc upgrades

Cast as before. Agent reports `lab/round3-*.md` (pi 314, pure 404, quantum 456,
computational 283, skeptic 263, outside 374, proof-architect 334 lines; wc-verified).
Lease held by main agent; lab scratch only. Lean check budget this session: 8 whole-file
checks, all run by coordinator sequentially (details below); m=13 benchmark run by main
agent separately.

### A. Yuan 2005 H1 gate — cleared, target is R1.H1.R2.H2, Le's lemma is the gate

PI fetched 9 reduction files from main via `gh api contents` (all 0 sorry; both H1 core
leaves 404 = open). H1 has two competing reductions: R1 (@Oceanswave) leaving core
(x²+x+1)(y−1)+1 = y^(2k+5) → x=5∨90; R2 (@danwahl) splitting y=2 vs y≥3 with y<x,
y∣x(x+1), n≥5 given. Proved leaves: R1.H1.R1.H1 (63 lines, bookkeeping wrapper, no
fixed-n content) and **R1.H1.R2.H1 (484 lines, full Ramanujan–Nagell formalization —
y=2 already done)**. R1.H2.R2.H1 (46 lines) confirms (3,4) cube argument on main.
**Correct Yuan target: R1.H1.R2.H2** (y≥3, y<x, y∣x(x+1), n≥5 odd → value 31∨8191).
Do not redo y=2; do not attack R1.H2 (same theorem, fewer hypotheses). case35/case37
duplicate nothing but close no open leaf (both quantify over all odd n≥5; fragment/
split value only).

Yuan 2005 (J. Number Theory 112, 20–25, doi:10.1016/j.jnt.2004.12.002) closes H1
exactly as stated: x,y>1, x≠y, n odd ≥3, repunit x 3 = repunit y n ⇒
(x,y,n) ∈ {(5,2,5),(90,2,13)} (corroborated Wikipedia, R1 header on main, Gallardo
Integers 2022, oeis-a065764 brief). n=3 vacuous under x≠y; even n is H2, Yuan silent.
Yuan full text paywalled; He 2009 (Glasnik Mat. 44(1), 1–6, open access) quotes the
skeleton: **Le's lemma** (exceptional solution ⇒ gcd(x,y)>1 and y∤x; Le, J. Reine
Angew. Math. 543 (2002), 187–192, no open text found) + Pell equation
(y−1)(2x+1)²−4y(y^((n−1)/2))² = −3y−1 forcing x≡0,−1 (mod y), contradicting Le.
Outside found a new elementary Pell descent replacing He continued fractions +
Worley/Dujella: inverse-unit step on (y−1)X²−4yY²=−3y−1, X odd, strong induction on
Y, seeds (1,1),(2y+1,y), giving X≡±1 (mod 2y); pure ℤ, ~80–120 lines, identities
sympy-verified. Fit vs R2.H2 is perfect (y≥3 excludes both solutions, Le applies
unconditionally; Pell congruence contradicts Le both branches): leaf = Le + ~150
lines. **Le's lemma is the entire gate** — neither Yuan nor He proves it; Le 1999
predecessor had an error corrected by Bugeaud–Shorey; 6 pp. could be elementary or
linear-forms-in-logs. No elementary bypass found. Recommended first chunk: Pell
descent + conditional R1.H1.R2.H2 with Le as named hypothesis (>90% formalizes),
parallel-track obtaining Le 2002. Odds: PI sprint 30–45%; Skeptic/Pure/Outside ≤25%
until Le read (60–75% if elementary, <5% in-sprint if Baker-type). Dissent recorded.

### B. Uniform odd-m Runge (Jay upgrade 1) — mathematics correct, scope per-fixed-m

Pure, Skeptic, Computational independently verified every step; coordinator spot-checked
exact arithmetic. Reconstruction: d(j)=2j−1−s₂(j) (j≥1; d(0)=−1 convention trap),
c_j=u_j/2^d(j), u_j odd; M_k=2^{d(k−1)}; Q_k=M_k·Σ_{j≤k}c_jx^{k−j} (c_k term forced);
P_k=Q_k−θ_k, θ_k={M_kc_k}, M_kc_k=u_k/2^{1+v₂(k)} so 1−θ_k≥2^{−(1+v₂(k))}.
Coefficients of M_k²R−Q_k²: zero for i∈{k..2k} (convolution Σc_jc_{r−j}=4, i.e.
ΣC(2j,j)C(2r−2j,r−j)=4^r); 0<a_i<4M_k² for 1≤i≤k−1 (missing-terms formula
a_i/M_k²=2Σ_{j<k−i}c_jc_{2k−i−j}; upper bound correct AND essential, tightest k=6,i=1
ratio 0.889); a_0=M_k²(1−c_k²)>0. Lower squeeze M_k²R−P_k²=D_k+2θ_kP_k+θ_k²>0;
upper (P_k+1)²−M_k²R=(1−θ_k)(2Q_k+1−θ_k)−D_k>0 for x≥1+M_k/(1−θ_k) (equality at
threshold allowed; strictness of both defect bounds load-bearing — a ≤-chain
formalization fails). Ceiling x<1+M_k/(1−θ_k)≤1+2^{2k−1−s₂(k)}. Table exact:
k=2..6 M=1,4,8,64,128, θ=3/4,1/2,3/8,1/2,3/4, x≤4,8,13,128,512 (k=4 needs exact
θ₄=3/8; closed form gives 64 — do not conflate). Search to ceilings: only (2,5,31)
and (2,90,8191). **Scope correction (Skeptic, unanimous): per-fixed-m effective
finiteness only** — bound ~4^k, no bound on k, x=2 always survives, does not close
H1; even m untouched. k≥2 essential.

m=13 finite check: main-agent benchmark `bench13.lean` — ∀x∈Finset.Icc 3 512,
Nat.sqrt(4·repunit x 13−3)²≠4·repunit x 13−3 by `decide +kernel`, exit 0, 0 errors,
whole file 19.2s, kernel check ≈12s vs 6.8s import baseline; plain `decide` FAILS
(stuck unfolding repunit), `decide +kernel` required; x=2 excluded (8191, 181²).
Checker-feasible. **Prefilter claim FALSE (Computational): mod 3/5/7/11/13 eliminates
0/510** (x≡1⇒S=49; p−1∣12⇒S≡1; p=11⇒S≡(2x+1)²); 17,19,23,29,31 would cut to 54
survivors but unnecessary at 12s. Skip prefilter unless ceilings grow.

Lean design: identity not in Mathlib; `Ring.add_choose_eq` at r=s=−1/2 over ℚ is the
identity once Ring.choose(−1/2,j)=(−1)^jC(2j,j)/4^j by induction. Proof Architect
chose uniform scaling L_k=2^{2k−1} (no popcount/floor/θ, loses 2^{s₂(k)}, thresholds
x>2^{2k−1}); Outside crude M=2^{2k−3} variant θ∈{0,½}, threshold t≤1+2^{2k−2}
(k=6: 1024 vs Jay 512). Jay recursive-a_j route assessed: relocates identity content
(e_i>0 IS convolution), fallback only. Coefficient chunk (ℤ[X] trichotomy +
evaluation bound) designed, 250–400 lines, antidiagonal↔Icc reindexing highest
friction. **Implemented: `runge1.lean` (275 lines)** — ringChoose recurrence,
four_pow_mul_ringChoose_neg_half, ringChoose_neg_one, **centralBinom_convolution
proved**, uniform rungeQ/rungeL + lower bound, squeeze interfaces, k=2,3 recovery,
discrOdd + m13 interface (Finset.Icc form), mod-prefilter interface. 0 sorry,
0 double-quotes in source.

### C. Pure-ℕ conditional finiteness (Jay upgrade 2) — correct in every step

Quantum + Skeptic + Computational verified. Bridge: standard abc (∀ε>0 ∃K>0 real,
c≤K·rad^{1+ε}, b=1 included — essential, Case 1 b can be 1) ⇒ ∀q≥1 ∃K:ℕ,
c^q≤K^q·rad^{q+1} (ε=1/q, round K up, raise to q; rpow only inside bridge).
Architect variant absorbs K^q into single existential K (AbcNat q: c^q≤K·rad^{q+1});
equivalent as hypothesis, constants differ — do not mix. Only Nat.Coprime a b needed
(rad(abc)≤rad a·rad b·rad c unconditional). Only q=20 instance needed (implies q=12
same K). Case 1 q=20: g·rad≤x(x−1)y(y−1)(y−x) (b factor carries /g — crux),
rad<x²y³, rad·y^{n−3}<c·x, x^n<2y^{n−1} ⇒ exactly y^{20n²−85n+22}<2²²K^{20n}
(K^q convention); n=4: y²<2²²K⁸⁰; n≥5 exponent n(20n−85)+22, strip y²²≥1 BEFORE
nth-root: y^{20n−85}<2²²K²⁰ via lt_of_pow_lt_pow_left'. Both 22s from power 22=q+2,
distinct origins, must not cancel. q=19 also works arithmetically, q=18 fails n=4.
Case 2 q=12 (sharp): 4x^m=(x−1)u²+(3x+1), rad·u<4x²c, u¹¹<3(4K)¹²x²⁷, u²>3x^{m−1},
final 3¹¹x^{11m−65}<9(4K)²⁴. g∣4 + x mod 4 split (g=1/2/4) verified but **optional**:
cheap rad<6x³u closes q=12 skipping mod-4 split; recommended for Lean. Naive
rad(v/g)≤rad(v)/g false (v=24,g=8); bound survives via rad(B)≤B carrying /g.
"No radical helper" false: ~50–100 lines needed. Assembly needs m=n⇒x=y, WLOG swap
+ monotonicity, n=3,m<6⇒m∈{4,5} imported unconditional ((3,5) case35 checked,
(3,4) on main, needs role-swap/port). Precise theorem: q=20 hypothesis → ∃B,
x,y,m,n≤B; Set.Finite corollaries. Conditional on unknown K; classification NOT
implied; hypothesis must stay in statement.

**Implemented: `abc-nat1.lean` (184 lines)** — rad API (11 lemmas, hold at 0),
AbcNat/AbcReal, bridge abcNat_of_abcReal. 0 sorry, 0 double-quotes in source.
**NOT yet checked clean** (see checks).

### Lean checks this session (8/8 budget used, coordinator-sequenced, logs grepped)

1. runge1.lean: exit 1, 11 error locations (antidiagonal name, negOnePow smul,
   choose values, List.mem_Ico). 0 sorry in source.
2. runge1 repair: exit 1, 10 errors. 3. repair: exit 1, 5 errors.
4. repair: exit 1, 1 error (negOnePow units smul).
5. **runge1.lean: exit 0, 0 errors, 0 sorry in log/source.** Central-binomial
   convolution identity is Lean-proved. (#print axioms lines appended AFTER this
   clean check — axioms for runge1 theorems not yet printed/verified.)
6. abc-nat1.lean: exit 1, 4 errors (prod_dvd_prod_of_subset f argument,
   mul_le_mul_right signature, field_simp no progress). rad_mul_le axioms already
   [propext, Classical.choice, Quot.sound] in this log.
7. abc repair: exit 1, 1 error (congr1 type equality).
8. abc repair: exit 1, 1 error (ring after rw closed goal: No goals).
Budget exhausted. One-token fix (delete trailing ring in hexp) applied to
abc-nat1.lean but **NOT rechecked** — abc chunk status: written, 0 sorry/quotes in
source, last check 1 trivial error, fix applied unverified. Next session check 1
should be abc-nat1 recheck + runge1 axioms print.

### Updated ranked plan + odds (dissent recorded)

1. **Yuan vs R1.H1.R2.H2**: Pell descent + conditional-on-Le chunk first (>90%
   formalizes), obtain/audit Le 2002 in parallel. Sprint closure PI 30–45% vs
   Skeptic/Pure/Outside ≤25% pre-Le-audit.
2. **Runge coefficient chunk + m∈{9,11,13} completeness** (identity now proved;
   m=13 decide benchmarked 12s): uniform Runge formalizes Skeptic 55–70%;
   desk value = n-split reduction fragment, PI 40–60% credit.
3. **Pure-ℕ conditional finiteness** (recheck abc-nat1, then triple constructions +
   Cases 1–2 chains): provable 60–75%, desk-leaf value ~zero, certifies Jay
   argument end-to-end modulo abc hypothesis.
4. H2/H3 incremental exclusions. 5. abc vendoring: no (measured infeasible).
   6. Ramanujan–Nagell base-2, (3,4): done on main, removed.
Full solve <1% (Skeptic <0.1%) unchanged. Useful partial 75–85% PI vs 30–50%
desk-value Skeptic.

### Top risks (updated)

1. Le 2002 inaccessible/Baker-type: H1 gate stays shut; conditional-on-Le chunk is
   the hedge. 2. K wall unchanged (classification needs K_{1/40}≤13 for y≤10¹²).
3. Unverified-input creep: abc/Yuan/Le hypotheses must stay named in statements.
4. Toolchain drift scratch v4.37.0-rc1 vs submission v4.33.1-era: port-check owed
   (runge1 antidiagonal/negOnePow names are exactly the drift-prone kind).
5. Check-budget discipline: abc chunk left one trivial error from clean; do not
   quote it as proved until rechecked.

## Pell chunk implemented (2026-12-15 night, after Rounds 3-5 report)

`pell1.lean` (174 lines, 0 double-quotes): `pell_congruence` (elementary
descent, strong induction on Y), `dvd_or_dvd_succ_of_repunit_eq`
(R_3(x) = R_{2k+1}(y), y >= 2 => y | x or y | x+1), and
`no_solution_of_le` (conditional H1 leaf closure, Le as named
hypothesis `hle`, NOT proved). Check 5 of this chunk: exit 0, 0 errors,
0 sorry in log and source, all three theorems depend on exactly
[propext, Classical.choice, Quot.sound] (log grepped independently).
Checks 1-4 failed on elaboration/API slips only (consumed hypothesis,
pow_mul orientation, linear_combination sign, dvd_sub/mul_eq_one names).
Remaining gate for H1 unchanged: obtain and audit Le 2002.
Next in Jay's priority stack: Runge coefficient chunk; abc triple
constructions + Cases 1-2 assembly.

---

## Rounds 6–8 (third lab session, 2026-12-16) — Le gate, Runge coefficient chunk, ABC assembly

Cast as before. Agent reports `lab/round6-*.md` (pi 330, pure 465, quantum 146,
computational 283, skeptic 369, outside 267, proof-architect 153 lines; wc-verified).
Lease held by main agent; lab scratch only; no desk notes, no submission.
Check budget: 8 whole-file checks, coordinator-sequenced, logs grepped (below).

### 1. Le 2002 — statement double-verified, proof NOT obtained, no elementary bypass

Exact statement (He 2009 Lemma 4, read in full, PDF saved lab/he-2009-glasnik-44-1-1-6.pdf;
independent quote Abdollahi/Akbari Thm 2.3): R_3(x) = R_n(y), x > y > 1, n > 3 (parity-free),
exceptional (not (5,2,5), (90,2,13)) ⇒ gcd(x,y) > 1 and y ∤ x. pell1.lean `hle`
(y≥3, y<x, n odd ≥5) is a strict specialisation — conditional closure not weaker than
advertised; residual risk purely bibliographic. Le proof obtained by NO legitimate open
route (title/DOI 10.1515/crll.2002.014/de Gruyter/zbMATH/ResearchGate/theses all empty;
citing papers restate only; zbMATH/MathSciNet live-browser check still owed, outside lab
remit). Bibliography corrected: Le 1999 (Trans. AMS 351, 1063–1074) error patch is
Bugeaud–Shorey JRAM 539 (2001) 55–74 (generalized Ramanujan–Nagell, BHV-dependent),
NOT Pacific 2002. Le 2002b Acta Math. Sinica 45, 505–508 is bounds, not the gcd lemma.
Method of Le 2002a unknown; inference (labelled): assembles deep ingredients, not
self-contained elementary. Yuan reference list (Bilu–Hanrot–Voutier, Bugeaud–Shorey ×2,
Runge, Siegel) corroborates deep input. Formalizing Le from scratch is not a sprint task.
Pure proved: split u=gcd(x,y), v=gcd(x+1,y), uv=y, coprime; Le ⟺ u>1∧v>1 ⟺ ω(y)≥2;
exact valuations; Le for odd n≤15, y≥3 elementarily (Runge in y-adic form, overlaps
Runge range, not uniform); prime-power y is the hard core (Le ⟺ nonexistence there);
general Le = excluding both branches for odd n≥17. Audit warning: He p.2 quote of
Le 1999 "no exceptional solution with ω(y)>1" is INCOMPATIBLE with Le 2002 (which forces
ω(y)≥2) — the 1999 claim as quoted must not be used in either direction. Minimal
statement: neither half of Le alone suffices; hle quantifiers already maximal for leaf.
Gate unchanged: obtain Le text (library/ILL/author — Jay/main-agent call) or keep named
hypothesis. H1 closure odds revised: PI 20–35%, Skeptic 10–20% this sprint.

### 2. Runge coefficient chunk — COMPLETE, checked clean

`runge2.lean` (1025 lines, self-contained runge1 + coefficient chunk): truncConv
trichotomy, Qpoly/Rpoly/Dpoly coefficient identity Dpoly = Σ_{i<k} monomial i (rungeE k i),
rungeD_pos / rungeD_lt, **runge_ceiling: x ≤ 2^(2k−1)** (k≥2, uniform scaling; Jay's
sharper popcount ceiling 1+2^(2k−1−s₂(k)) NOT claimed), completeness **case39**
(m=9, none), **case311** (m=11, none), **case313** (m=13, only x=2∧y=90) via
decide +kernel over Icc 2 128 / Icc 2 512 / Icc 3 2048. Final check: exit 0, 0 errors,
0 sorry log/source, 0 double-quotes, all 8 headline theorems axioms exactly
[propext, Classical.choice, Quot.sound], whole file 41.5s (decide Icc 3 2048 cheap;
Computational estimate 48–75s kernel was pessimistic). Desk value honestly: closes no
leaf; splits H1 to odd n≥15 residue (with case35/37); literature-covered, Lean-new.

### 3. ABC Cases 1–2 assembly — written, ONE trivial error from clean, fix applied UNVERIFIED

`abc2.lean` (1012 lines): abc-nat1 + chunk1 API/case35 + monotonicity, triple_of_add
(g = gcd of two left numerators), case34 pronics reproof, case1_bound / case2_bound /
conditional_bound (AbcNat 20 hypothesis visible, ∃B after hypothesis, all solutions via
swap; Case 2 at q=20 directly, no q12 bridge), conditional_bound_of_abcReal.
Constants single-K: Case 1 y^(20n−63) ≤ K·x^22, n=4 y² ≤ 2^22·K^4, n≥5 y^(20n−85) ≤ K;
Case 2 u^19 ≤ 6·8^20·K·x^43, 3^19·x^(19t+9) ≤ 36·8^40·K². Checks: draft 22 errors →
repair 2 errors (case34, case2_bound already clean axioms) → coordinator patches →
last check 1 error (line 722 le_of_pow_le_pow_left₀ exponent metavariable ¬?m=0 side
goal). Fix applied (show (2:ℕ) ≠ 0) but **NOT rechecked — 8-check budget exhausted**
(one check wasted on an unapplied patch, coordinator error, disclosed). Status: written,
0 sorry/quotes source, one identified trivial fix unverified. Main agent: one confirming
check recommended. Desk value ~zero; lab value certifies Jay argument modulo abc.

### Checks this session (8/8, coordinator-sequenced, logs grepped)

Runge: draft 17 errors → repair 1 error → coordinator patch 1 error → patch **clean**
(4 checks). ABC: draft 22 errors → repair 2 errors → coordinator patch 1 error →
wasted recheck (patch unapplied) 1 error (4 checks). Skeptic budget warning vindicated:
both chunks in 8 checks was <25% ex ante; Runge landed, ABC one fix short.

### Updated odds + next queue (dissent recorded)

Full solve <1% (Skeptic <0.1%) unchanged. H1 closure via Le this sprint PI 20–35% /
Skeptic 10–20% (gate = text acquisition). Runge completeness: DONE (was 65–80%).
ABC conditional finiteness certified: pending one confirming check (was 60–75%).
Next queue: (1) main-agent confirming check on abc2.lean; (2) Le text acquisition
decision (library/ILL/author) + zbMATH/MathSciNet live check; (3) submit Runge H1-split
fragment + conditional-on-Le chunk if desk value judged worth it (main agent/Jay call);
(4) toolchain port-check v4.37.0-rc1 → submission pin (name drifts logged: Nat.dvd_sub,
le_or_gt, add_lt_add orientation, coeff_monomial form, sum_image f/g swap);
(5) H2/H3 incremental exclusions. abc vendoring: still no.

## Round 7 — H2/H3 exclusions (2026-12-16)

Jay chose "Keep grinding: H2/H3 exclusions next" over Le acquisition and over
preparing a reduction submission. Mid-round priority update: Jay's infinite
fencepost family first (saved jay-h3-fencepost-and-h2-filters.md; equations
partially missing in rendering, reconstructed and verified by coordinator
numerically and by exact identities before formalizing).

### Gate map (fetched from main, lab/tree/)
- R1.lean (64, 0 sorry); R1.H2.R1.lean (927, 0 sorry); R1.H2.R2.lean (148,
  0 sorry); R1.H3.R1.lean (231, 0 sorry); proofs-R1.H2.R2.H1.lean (46, 0 sorry).
- H2 has two competing reductions. R1.H2.R1 (deep): leaves H1 (y=0 mod 6,
  n=2t, t>=3, cube-split + Jacobi conditions mod 17/7/13/19/241) and H2
  (y=2 mod 18, t>=7, t=1 mod 6 + Jacobi) both OPEN; already contains
  factorizations, d|n divisibility, prime-divisor mod-3 package, 9∤x²+x+1,
  n=4 impossibility, y-1 non-square, Jacobi obstructions. R1.H2.R2: n=4 leaf
  PROVED (46-line cube argument); n>=6 leaf open but weaker — R1 route
  dominates, do not attack directly.
- H3: one reduction R1.H3.R1, three open False-leaves (even/odd bases;
  Mersenne x=2; general odd). No H3 leaf proved, no deeper reductions on
  main. Open PR #287307 adds a 2-adic binary-lifting reduction of the
  Mersenne leaf (odd class mod 4 forces n=3 mod 4); unmerged. Mersenne
  mod-8 refinement overlaps it — deprioritized.
- Literature: even-n length-3 open in print beyond n=8; (3,6),(3,8) closed
  by Bennett–Garbuz–Marten 2020 (hyperelliptic Chabauty, not Lean-feasible);
  first open pair (3,10). Yuan/He odd-n only. No whole H2/H3 leaf closable
  this round; refinements and fragment exclusions only.
- PI tractability: R1.H2.R1.H2 > R1.H3.R1.H2 > R1.H2.R1.H1 > R1.H3.R1.H1 >
  R1.H3.R1.H3 > R1.H2.R2.H2. H2 needs one route; H3 needs all three leaves.
- Jay traps enforced: (1) no polynomial square-squeezes on R_3(y)=R_{2k}(x)
  (odd degree, half-integer sqrt exponents; squeezes only when (n-1)|(m-1)) —
  Pure/Skeptic/Architect independently confirmed, (3,6)/(3,8) squeeze plans
  killed. (2) composite lengths do NOT factor-reduce to prime lengths
  (R_d(x)≠R_d(y), no cancellation) — H3 gate confirms divisibility/
  coprimality only.

### Agent reports (lab/round7-*.md)
- PI (278): gate map, literature verdict, R1.H2.R1 spot-checks verified
  (prime factors of x²+x+1, y mod 3 exclusions, n=4 cube, residue sets;
  mod-19 set is a projection). No cheap fixed-y covering-prime exclusion
  for y=6,12,20.
- Pure (407): 3|n alive in y=0 mod 6 branch (near-misses R_6(6)=7·31·43);
  coprime split x²+x+1=R_t(y)(y^t+1); t even ⇒ prime factors of y²+1 are
  1 mod 12; Zsigmondy kills no infinite H2 family (do not formalize Bang);
  fixed n=6,8,10 genus 2,3,4, no squeeze. Primary elementary family:
  mod-5 exclusion (formalized below). Stretch: generalized Jacobi for
  n=2 mod l, l=5 excludes 80/205 classes, 150–250 lines, reciprocity risk.
- Quantum/H3 (395): exact identities R_{dk}(b)=R_d(b)R_k(b^d),
  gcd(R_d(b),R_k(b^d))=gcd(R_d(b),k), same-base gcd = R_{gcd}; length-4
  cubic completion; genus (4,5)=3,(4,6)=4,(4,7)=4; (4,5),(4,7),(4,10)
  literature-solved, (4,6),(4,8),(4,9) not covered; Mersenne consecutive
  lengths closed by size; (4,7) cube squeeze subsumed by fencepost d=3.
- Skeptic (481): duplication audit — almost every naive H2 candidate already
  in R1.H2.R1 except gap-two; H3 file shallow; fixed even-n squeeze
  genus-blocked; odds full solve <0.1%, H2/H3 closure <0.5% each, useful
  partial 40–60%.
- Outside (520): gap-two theorem reconstructed (no R_M(y+2)=R_N(y));
  even-even descent complete; odd-odd needs Lucas LTE (absent from Mathlib),
  ~450 lines conditional / 750–950 unconditional; tube core 200–350 lines,
  no finiteness alone. Gap-two NOT formalized this round (budget).
- Proof Architect (330): Mathlib has no Zsigmondy/repunit/p|x²+x+1 lemma;
  verified names geom_sum_mul, Odd.nat_add_dvd_pow_add_pow,
  Nat.pow_sub_one_gcd_pow_sub_one, ZMod.natCast_eq_zero_iff,
  ZMod.pow_card_sub_one_eq_one.
- Computational (305 + script 800 + log 350, exit 0, 58s; hypothesis
  generation only): cyclotomic–Jacobi extension — for k>=3, k|2(t-1),
  J(4y+1|C_k)≠-1, C_k=4^φ(k)Φ_k(-1/4); new t=1(4)⇒mod 257, t=1(8)⇒65537,
  t=1(5)⇒205,341, t=1(7)⇒3277,5461; subclass kills 66–92% of branch-A y.
  BUT no modulus kills either branch (CRT/Hensel witness every fixed t) —
  congruence/Jacobi thinning provably cannot close H2. Searches no hits:
  branch A y≤10^6 t=3..20, branch B y≤10^6, fixed n=6,8,10 y≤10^7 none.
  H3: 107,358 values ≤10^15 no collisions; gap-two 539,973 pairs none.
  Derivations §3.1/§4.3 unaudited; cheap leaf hypotheses: mod-257 for
  t=1(4), p-1|2t residue restriction, branch-B mod-27 lift.

### PROVED this round (Lean scratch, independently log-verified)
1. fencepost.lean (379 lines): Jay's infinite family. R_{d+1}(y) ≠
   R_{2d+1}(x) for d>=3, x>=2, y>=2; n-form R_n(y) ≠ R_{2n-1}(x) for all
   n>=4 — (4,7),(5,9),(6,11),... zero solutions. Rational fenceposts
   y0=x²+(x-1)/d < y < x²+x/d=y1 forced, d·y strictly between d·x²+x-1 and
   d·x²+x, omega. Lower fence Bernoulli (one_add_mul_le_pow); upper fence
   quadratic binomial truncation + defect bound S<x^{2d-2} (induction,
   x³≤(x²-1)²). Exit 0, 0 errors, 0 sorry, 0 double-quotes, axioms exactly
   [propext, Classical.choice, Quot.sound] for fencepost and fencepost_n.
   Closes no existing leaf; infinite-family H3 fragment exclusion, not in
   any leaf. Jay claimed ~45 lines; actual 379 (rational sums/binomial
   truncation fiddly). Bonus generalization (n,k(n-1)+1) not attempted.
2. h2mod5.lean (126 lines): repunit API (add_length, mul_length
   R_{dk}(b)=R_d(b)R_k(b^d), dvd_of_dvd, y+1|R_3(x) for even n,
   R_3(y)|R_3(x) for 3|n) + mod-5 exclusion both parts: R_3(x)=R_n(y)
   impossible if n even and y=-1 mod 5, or 10|n and y=1 mod 5 (ZMod 5,
   x²+x+1 never 0 mod 5). Exit 0, 0 errors, 0 sorry, 0 double-quotes,
   axioms exactly standard. Corollary of R1 ingredients, not stated in R1
   leaves; small real value, not literature-new.

Checks: 8/8 budget spent (fencepost 6 incl. repair iterations, h2mod5 2).
No submission made; main agent handles desk/lease.

### Not done / next queue
- Jay H2 divisibility filters (2|m⇒2|x, x≠1 mod 3, x≠8 mod 9; 4|m⇒6|x;
  6|m⇒6|x; 9|m excludes x=1 mod 3; orientation R_m(x)=R_3(y)): narrowing
  only, none closes x=0 mod 6; need Skeptic verification + duplication
  check vs R1.H2.R1 before formalizing. Not formalized this round.
- Gap-two even-even descent (~250 lines est.); odd-odd blocked on LTE.
- Computational cheap leaf hypotheses (mod-257 t=1(4) etc.) — derivation
  audit first; remember no modulus closes H2.
- Generalized Jacobi l=5 stretch; fencepost (n,k(n-1)+1) generalization.
- H1/Le gate unchanged; acquisition still deferred by Jay's choice.

Odds: full solve <1% (Skeptic <0.1%); H2 closure <0.5%; H3 closure <0.5%;
useful partial delivered this round (fencepost family + mod-5 + API).

## Round 8 (2026-12-16) — gap-two even-even + Jacobi extensions proved; filters subsumed; fencepost k=3 no-go

Seven agents, reports in lab/round8-*.md (PI 328, Pure 532, Quantum 308,
Computational 307 + script/log, Skeptic 391, Outside 549, Architect 612
lines; line counts independently verified). Coordinator implemented in
PI/Skeptic order (Jacobi first, gap-two second), 7 of 8 checks spent,
1 unspent. No lease/desk/submission action by coordinator.

### PROVED this round (Lean scratch, independently log-verified)
1. jacobi257.lean (178 lines): generic even-exponent Jacobi exclusion.
   x^2+x+1 = R_{2t}(y), y even, a even positive, t = 1 mod a forces
   J(4y+1 | 4^a+1) != -1 (jacobi_pow_add_one), via modulus m = y^a+1
   dividing R_{2t-2}(y) and generalized square-multiplier transfer
   jacobi_transfer_sq (tree version is s = 4). Corollaries: a = 4
   jacobi_257 (t = 1 mod 4), a = 8 jacobi_65537 (t = 1 mod 8); a = 2
   recovers tree modulus 17. Checks: 3 (6 error locations, then 1
   no-goals, then clean). Exit 0, 0 errors, 0 sorry, 0 double-quotes,
   axioms exactly [propext, Classical.choice, Quot.sound] on all four
   headlines. Branch narrowing only.
2. gap2.lean (235 lines): gap-two even-even exclusion.
   pell_no_exactly_one_dvd: no positive solution of tU^2-(t+1)V^2 = -1
   (t >= 1) has exactly one coordinate divisible by 2t+1 (strong
   induction on V, descent ((2t+1)U-2(t+1)V, (2t+1)V-2tU), invariant
   swaps, base (1,1); U' > 0 via Delta argument, Delta = 0 case closed
   by (t+1) | 1). gap_two_even_even: t,a,b >= 1 implies
   R_{2a}(2t+3) != R_{2b}(2t+1) — odd bases differing by 2, even
   lengths, impossible. Checks: 3 (11 error locations, then 2
   no-goals, then clean; one cosmetic unused-variable warning for ha).
   Exit 0, 0 errors, 0 sorry, 0 double-quotes, axioms exactly standard
   on both headlines. Density-zero slice of H3 even leaf; closes and
   splits no leaf. Prior claimed Lean source (jangojangojango) still
   unavailable and not cited; this is an independent reconstruction.
   Wording correction (Pure + Skeptic, independently): ascent iterates
   A^k(1,1) have NO coordinate divisible by y, not exactly one; the
   descent invariant is the correct statement and is what was proved.
3. jacobi205.lean (175 lines): odd cyclotomic Jacobi exclusions.
   jacobi_205 (t = 1 mod 5, modulus Phi_5(y) = R_5(y), multiplier 16)
   and jacobi_3277 (t = 1 mod 7, modulus Phi_7(y) = R_7(y),
   multiplier 64), same H2 orientation, y even. Check: 1, clean first
   try. Exit 0, 0 errors, 0 sorry, 0 double-quotes, axioms exactly
   standard. Deferred: 341 (Phi_10 natural-subtraction friction) and
   5461 (Phi_14), correct per audit but diminishing returns.

### Audited, not formalized (with evidence)
- Jay H2 divisibility filters + prime-divisor package: ALL TRUE in
  Jay's orientation R_m(x_J) = R_3(y_J), prime package proved on paper
  by Pure, hypotheses sharp (p = 2 and composite-divisor
  counterexamples). ZERO leaf value: orientation trap x_J = desk y;
  translated consequences already implied by R1.H2.R1 branch A
  (y = 0 mod 6) or vacuous in branch B (t = 1 mod 6, all d|t have
  d = 1 mod 6). At p = 3 the package is equivalent to R1's existing
  prime_dvd_x2x1 + not_nine_dvd + dvd_x2x1_mod_three. 2|m filter's
  full strength a mod 18 in {0,6,12,2} is exactly R1's leaf split.
  h2mod5 exclusions subsumed by the package. Verdict (PI, Pure,
  Skeptic, Computational, Outside, Architect concur): do not burn
  checks; record as audited-and-subsumed. None closes x = 0 mod 6.
- Fencepost generalization (n, k(n-1)+1): k = 2 is special by a
  scaling coincidence (Quantum): fence interval width 1/d for all k,
  but centre denominator ~ d^{k-1}(k-1)!; only k = 2 gives consecutive
  multiples of 1/d and an omega closure. k = 3 fences are TRUE
  (P = x^3 + x^2/d + (d+1)x/(2d^2), interval (P-1/d, P)) but contain
  an integer for infinitely many residue classes (e.g. (d,x) = (3,4),
  (5,2)); naive upper fence x^3+x^2/d false (741/741 tested cases,
  Computational). Jay's v_p denominator claim verified exactly
  (Quantum), with a_k = c_k - 1/d correction of emphasis. Uniform
  k = 3 needs a new ingredient for surviving residue classes;
  formalizing non-closing fences est. 450-700 lines / 6-10 checks.
  NO-GO (PI, Skeptic, Quantum, Outside, Architect concur). Fixed-pair
  Runge (e.g. (4,10)) is literature-closed, leaf-irrelevant.
- Jacobi derivation audit (Computational + PI + Skeptic): Round 7
  cyclotomic derivation correct (k >= 2 essential; y^2 factor skipped
  in prose); C values 257, 65537, 205, 341, 3277, 5461 exact;
  nonduplicative vs R1.H2.R1 (grep-verified). No-modulus-kills
  CRT/Hensel witness re-audited correct: congruence/Jacobi thinning
  alone CANNOT close H2 (0%, not merely unlikely — Skeptic); witness
  does not satisfy full leaf, so leaves are not shown consistent.
- Odd-odd gap-two: still blocked, but Outside found an elementary
  special-case LTE design (recurrence + Taylor congruence mod p^2,
  p = 3 extra congruence; no Lucas ring/binomial sums): exact needed
  lemma v_p(W_{pm}) = v_p(W_p) + v_p(m), W_l = V_{(l-1)/2},
  p | y odd prime, m odd; only upper bound used; p >= 5 collapses to
  v_p(W_l) = v_p(l). Est. 250-350 lines on pair infrastructure,
  unconditional gap-two ~750-950 lines total. Design only, unchecked;
  Pure warns naive bound false at y = 87, base term essential.
  Skeptic: gap-two even-even formalization was 85-90% (landed);
  fencepost k = 3 uniform 15-30%; general k < 10%.

Checks: 7/8 budget spent (jacobi257 3, gap2 3, jacobi205 1), 1
unspent reserve. All checks sequenced, logs independently grepped for
error locations and sorry, sources grepped for sorry and double-quotes.

### Not done / next queue
1. Odd-odd gap-two via Outside elementary LTE design (250-350 lines,
   own round, Skeptic audit of Taylor/p=3 steps first). Would complete
   gap-two unconditionally; still closes no leaf.
2. Jacobi 341/5461 if density refinements wanted (Phi_10/Phi_14
   subtraction friction); leaf-hypothesis discharge packaging for
   257/65537/205/3277 into R1.H2.R1 leaf form.
3. H2/H3 structural work beyond thinning: non-congruence input is
   provably essential for H2; no candidate in this queue.
4. H1/Le gate unchanged; acquisition still deferred by Jay's choice.

Odds unchanged: full solve <1% (Skeptic <0.1%); H2 closure <0.5%;
H3 closure <0.5%; H2 by congruence/Jacobi programme 0% (witness).
Useful partial delivered: one infinite-family H3 fragment exclusion
(gap-two even-even) + four new H2 Jacobi branch-narrowing moduli
(257, 65537, 205, 3277) in generic packaging.

## Round 9 — Reduction submission package + Phase A odd-odd (2026-12-16, report-now order)

Jay chose Option 3 (reduction submission; not Le acquisition, not Jacobi
341/5461), optional odd-odd gap-two wrap-up first. Seven lab reports in
lab/round9-*.md (2722 lines). Fencepost k=2 confirmed lab-formalized
Round 7, not on main, in no leaf; in File 1.

Format (PI, lint.py verified): reduction = reductions/<parent>.R<n>.lean,
2-4 def Hk, theorem main : H1 -> ... -> parent step; fragments only as
leaf-strengthening/case discharge. private def allowed (precedent on
main); first import parent module, then Mathlib only.

Package in submission/ (build 09:24 PST, build_package.py; MANIFEST.md):
- File 1 R1.H3.R2 (878 lines): fencepost + gap-two even-even strengthen
  R1.H3.R1 branch leaves (m != 2n-1 all branches; y != x+2 even branch;
  unsimplified pattern negation general branch). Unconditional.
- File 2 R1.H1.R2.H2.R1 (237 lines): Le-split, leaves = Le conclusions
  (literature-proved, not proved in file), Pell descent proved.
  Parent statement fetched from main (lab/tree/R1.H1.R2.lean).
- File 3 R1.H1.R2.H2.R2 (1294 lines): Runge n-split, n in {5,7,9,11,13}
  discharged, residue n>=15 by n%4.
Excluded: abc2 (DONE note only), h2mod5 (subsumed). Deferred: jacobi
257/205 second batch (thinning cannot close H2).
Lint ok=true all three. Checks at submission pin v4.33.1 (FC Mathlib
build, parent H stubbed verbatim in submission/check/): File2 clean
1 check; File1 3 errors -> 2 -> clean (3 checks); File3 8 errors
(coeff_monomial_apply -> coeff_monomial port rename) -> clean (2 checks).
All main axioms exactly [propext, Classical.choice, Quot.sound], logs
grepped. Wall 12-21 min/check under throttling (user+sys 3-4 min).
Duplication: headlines novel vs tree (Quantum grep); PR #287307 live
diff still owed. No leaf closed by package.

Phase A: gap2odd.lean written (1337 lines, Outside blueprint + Pure
proof + Skeptic fixes incl. h_j factor 2), check 1 at v4.33.1: exit 1,
23 error locations, gap_two_even_base clean. Repair applied 09:54 PST
(1342 lines, ~9 root causes fixed, headlines untouched). Final check
started but interrupted by runtime restart; gap2odd.log empty, NO result
— repaired version UNVERIFIED. Package build (09:24) contains NO
gap2odd content; File 1 gap-two is even-even only. If repaired gap2odd
checks clean later, File 1 leaves simplify to y != x+2 in follow-up.
Budget: 8 checks spent (6 Phase B + Phase A check 1 + interrupted final).
Nothing submitted, no desk notes, lease untouched.

## Round 10 — Roadmap verification gates (2026-12-16, no Lean; submission running in parallel)

Notation Jay: R_M(a)=R_N(b), a smaller/longer, b larger/shorter; solutions (2,5,5,3),(2,90,13,3).
Desk trap: H1/H2 files x=b,y=a,n=M (flipped); H3 files x=a,y=b,m=M,n=N (same). Desk y=0 mod 6 = a=0 mod 6 branch A; y=2 mod 18 = a=2 mod 18, a>=20, not IsSquare(a-1), M=2 mod 12 branch B.
Reports lab/round10-*.md (2156 lines total); BGK PDF lab/BeGhKr-TAMS-2020.pdf (452K, TAMS 373 (2020) 5707-5745) + txt; banwait-source-info.md.

1. BGK GATE: bound PASS, attribution FAIL. Thm 1 (p5708): d=gcd(M-1,N-1)>1 => a<(3d)^(4N/d)<=36^N; H1 gives a<=46655 not 39. Prop 2.1 (p5712) assumes a>=40, bounds only Lambda: 0<2a^((M-1)/2)-sqrt((a-1)/a)(2b+1)<0.779/b. a<=39 is §5.1 (pp5719-20): m1=ceil(2m0/7), |delta|<0.031, Prop 3.2 |Q1|>2.477a^(2m0), Prop 3.3 kills m0>=96 (a<38.73 at 96, ~3-12% margin), Prop 3.4+finite check m0<=95 except m0=4 (M=9,a<=108, covered case39) and m0=18 (M=37,a=40) direct discriminant; M=5 Karanicoloff in BGK = our case35. No Baker/BHV/Magma for a<=39; residual 37 bases (a in 3..39 at R1.H1.R2.H2) finished in BGK §5.5.1 by Magma elliptic integral points — wall, not H1 closure. No orientation flip (BGK x,y,m,n = Jay a,b,M,N). Hidden inputs to specialize d=2: Nesterenko-Shorey/Chudnovsky integrality, Bauer-Bennett Lemma 4.1, Lemma 3.1 nonvanishing is 2-adic valuation not determinant. d=2,n0=1 collapses Lambda: P=2a^m0,Q=2b+1, product (3a+1)/a; C(k,2)=2^(k+v2(k!)). Cost estimates diverge: Architect 1150-2050 lines/22-38 checks (crude a<=64/100 redesign saves constants pain, more residual bases); Outside 600-1000/6-10; Skeptic useful movement 15-30% one sprint, 40-60% two. H3 slice: bounds a only, 36^N general; N=4,d=3 a<=84 (+exceptions, 83 elliptic integral-point cases); N=5 a<=719/299 Thue-Mahler; ratio M-1=3(N-1) a=O(N^4) per-N only; Mersenne leaf nothing; gcd=1 core untouched. Hypothesis-strengthening, not leaf-closer in H3.
2. BANWAIT GATE: existence PASS, value FAIL. arXiv:2604.09808 v2 2026-06-01, x^2+7=2^n, Helpers.lean 506 + Basic.lean 1305, QuadraticAlgebra Z (-2) 1 norm-Euclidean, 7-adic LTE, Apache-2.0 code github BarinderBanwait/ramanujan_nagell, Lean v4.30.0 vs pin 4.33.1, sorry-free claimed not re-verified (no builds). Direct value zero: H1 a=2 on main R1.H1.R2.H1 (484 lines); H2 a=2 dead elementarily twice (elim_base_two_even, not_square s=1). Template weak: h=1 only a in {5,8,33,37}, h>=8 for 21/37 up to 64; every p|a splits; trivial M=1,3 zeros kill naive local obstruction. Port 1850-1950 lines for zero discharge — budget 0, demoted from roadmap #2.
3. a=s^2+1 H2: math PASS exact ((2a^k-s(2b+1))(2a^k+s(2b+1))=3s^2+4, gap 2s^4+s^2-2>=1), novelty FAIL — already not_square R1.H2.R1.lean:272 in full generality, leaf hypothesis line 72. Deleted from sprint order. (Architect grep missed it; PI/Skeptic/Pure+coordinator grep confirm.)
4. RICHAUD-DEGERT: FAIL as closure. Families collapse: distinct a in {t^2,s^2+2,s^2+3,s^2-1}; seed-orbit classification is gate, no uniform finite seed list. Only a=t^2 probe sketch (Outside: seed forced alpha0=2t+sqrt(t^2-1) + 2 named orbits, Lucas LTE gap v_p(Z_j)<=v_p(j+1)+C, 350-600 lines, ~60% completable, Skeptic <2% as stated / 5-10% probe). (3,6): genus2 u^2=4a^5+...+1, already Bennett-Garbuz-Marten Chabauty, no Mathlib API, zero novelty.
5. MOONSHOT: FAIL/no. Cofactor height ~1/N total = Round-1 deficit; exponent margin won, constant is wall (need K_1/40<=13, abc cannot reach a<=39 any K>=1); covers log-CY borderline = abc itself; Corvaja-Zannier/Adamczewski-Bugeaud fixed-object only. <1-2%, zero Lean.

Revised sprint order: (1) BGK d=2/N=3 engine targeting R1.H1.R2.H2 leaf a in [3,39] — first queued gate: crude-constant redesign + tail formula + Q1-odd samples (paper/numeric, no Lean until submission clears + budget approved); (2) fixed-a programme only for h=1 a in {5,8,33,37} if BGK lands, Banwait template not assumed; (3) a=t^2 RD probe (pure-math first); deleted: Banwait port, a=s^2+1, Jacobi thinning, moonshot Lean. Dissent (Skeptic): Le acquisition still dominates BGK expected H1 value; BGK splits not closes H1. Odds: full solve <1% unchanged; at least one useful leaf-strengthening 20-35% essentially all BGK.

## LTS sync 2026-12-16 ~14:07 PST (Jay order: update files/knowledge only, submit nothing, push nothing)

Upstream main (lefttosolve2/open-math-agents) Goormaghtigh files, enumerated via gh api trees; lab/tree refreshed (11 files, 2616 lines). Unchanged since morning gate (size-identical): R1 (64), R1.H1.R2 (98), R1.H2.R1 (927), R1.H2.R2 (148), R1.H3.R1 (231), proofs-R1.H2.R2.H1 (46). NEW on main since gate:
- reductions/R1.H1.R1.lean (32 lines, @Oceanswave): closed-form H1 split. H2 leaf: (x^2+x+1)(y-1)+1 = y^(2k+5), 2<=y<x => x=5 or x=90 (desk letters x=b, y=a). H1 leaf is the implication wrapper (bookkeeping). No Runge/Le content.
- proofs/R1.H1.R1.H1.lean (63 lines): proves that wrapper leaf. So R1.H1.R1 reduces H1 to the single exponential leaf above, still open.
- proofs/R1.H1.R2.H1.lean (484 lines, @mjkang-estrella): Ramanujan-Nagell leaf (a=2) — known, now in tree dir.
- reductions/R1.H3.R2.lean (413 lines): gap reduction. H1 leaf coprime bases x,x+d with d | repunit x t, lengths n+t vs n, t>=2; H2 leaf noncoprime bases x, x+g^n*c, c | repunit x (m-n), primeFactors differ. Consecutive lengths impossible in main. No fencepost (m=2n-1 family not excluded), no gap-two y=x+2 exclusion as such (gap d general, divisibility constraints only).
- reductions/R1.H3.R3.lean (110 lines, @danwahl): parity split. WLOG 4<=m<n, 2<=y<x, known values excluded; H1 both lengths odd, H2 at least one even. No fencepost/gap-two content.
Our File 1 is PR #303817 as R1.H3.R4 (desk numbering consistent: R1/R2/R3 merged). Open PRs touching Goormaghtigh: #303817 ours; #287307 batch (R1.H3.R1.H2.R1); #276130 ledester batch (R1.H3.R2.H1.R1 — reduction of new R2 H1 leaf); #244691 (R1.H1.R1.H2.R1 — reduction of Oceanswave exponential leaf); #295765 damred (proofs R1.H2.R2.H1, already on main — likely stale); #128178/#190013 (R1.H1.R1 / its H1 proof, now merged — stale).
COLLISION VERDICT: File 2 (Le-split R1.H1.R2.H2.R1, submitting) — no merged/open competitor on that step; Oceanswave leaf is a parallel H1 route, different step, no content overlap (no Le/Pell). File 3 (Runge R1.H1.R2.H2.R2) — slot/content still clear: nothing on main or in open PRs discharges n in {5,7,9,11,13} or Runge ceilings; desk may renumber. BGK sprint target unchanged (R1.H1.R2.H2 leaf a in [3,39]); note Oceanswave leaf is an alternative H1 frontier where a<=39-type bounds would also bite.
Desk notes (briefs fetched read-only, saved lab/*.txt): root notes since 2026-12-15 are only ours (PLAN/DONE x2 @JasonSandoz) plus @AgenticEdge-CA too_hard release 2026-12-15. Step briefs R1.H1/R1.H2/R1.H3/R1.H1.R2.H2 carry only pre-Dec-15 DEAD ENDs (latest 2026-12-06 yy5652-hash H1 assembly failure, Yuan classification missing). No substantive new mathematics in notes from others.
GitHub repo JasonSandoz/goormaghtigh-lean: sync prepared locally only, NOT pushed per Jay.

## Working rule (Jay, 2026-12-16 14:52 PST)
If something goes wrong, do not silently fix it: report the issue to Jay
with the math formulas and reasoning, and let him help.

## Round 11 (2026-12-16) — Gemini-chat plan executed, Phase One H1 reprioritized
Reports lab/round11-*.md (pi 226, pure 404, quantum 453, computational 188+script/log, skeptic 425, outside 309, architect 572, quantum-moduleD 422, fixedbase 436, alpoge 489). PR #102 H1 closure FALSE (verified). Submit nothing by lab.
- H2 descents: a=t^2-1 TRUE proved on paper (Pure, orbit-obstructed, eta=a+t√(t²-2)); a=t^2 FALSE/incomplete, lifting (a=4,36), Baker-gated Z_m=t^(2k-1). Computational: a=t² 30/30 lifting, a=t²-1 29/29 obstructed (a≤1000).
- Orbit classification a∈[3,1000]: lifting 139, obstructed 829 (573 no-seed + 256 seed-no-hit); a=12 witness confirmed seed (24,7) X20 div 288; a=6 obstructed. Rank scope corrected (spacing, gcd hypothesis). Hensel: two off-by-ones falsified (16 levels/digits needed, signed injectivity fails at 15).
- BGK gate: crude a≤100 PASS (+0.425 nats/m0), a≤64 thinner; exceptions M=5,9 only at a≥101. Cost 1150-1950 lines/18-32 checks (Architect confirmed, Outside refuted). Module D paper PASS series form, no integral/pi/Gamma, δ≤0.062, 300-480 lines/5-7 checks; Oceanswave leaf bound bites y=a≤100.
- Strategist gcd=2 mechanism correct; 6.8^N crude only N≥11; 4^N floor intrinsic; Q=8b²+4b+3 const 8 tight, flat 16 = 2Q no gain.
- Fixed bases {5,8,33,37}: descent to Lucas equations, Skolem finish PASS a=5 (ℓ=17) only, FAIL 8/33/37 searched; narrowing M≡3 mod 50/128/2178, 2741 mod 5476. Bad-prime/orbit certs kill 0/98 residual H1 bases (H2 mechanisms, orientation trap).
- Outside: bad-prime certificate p≡2 mod3, v_p(3a+1) odd kills ~40% even a (H2); (4,10) Runge elementary works; M=6 rank=1 already (BGM), park Lean.
- Alpöge repo: abc statement matches AbcNat verbatim, GoormaghtighEquation effective finiteness real; closures 2511-4558 files, vendoring worse than OpenAI verdict, desk ~0%; Ridout/Skolem/subspace <1% usable. Sutherland verification strong.
- Lean chunks WRITTEN, NOT VERIFIED: badprime.lean (bad-prime obstruction), bgk1.lean (BGK Module A lambda bounds + determinant lower-bound skeleton conditional on Q1 odd/delta). Checks: 2 whole-file checks timed out (1200s/1700s, empty logs) under CPU starvation (main-agent parent build contention, 1.5 cores); tiny-file probe also starved. Budget 2/8 spent, 0 verified. Re-check serially when CPU free; do not claim proved.
- Baker-gated leaves exact (Pure §5): H3 gcd=2 residual a<36^N (+N=5 subleaf a<36^5, M≡3 mod4); H2 lifting bases. bugeaud_laurent_inert central, Sprint A QuadVal+TruncLogExp design only (Architect), BL total 16-24 checks est.
Odds: full solve <1% (Skeptic <0.1%); BGK a≤100 landed PI/Skeptic 15-30% one sprint; useful leaf-strengthening 20-60% disputed. Next queue: re-check bgk1/badprime serial; BGK Modules B/C (Q1 odd, coefficient vanishing) freeze Ring.choose form; a=t²-1 formalize; fixed-base a=5 Skolem descent.

## Round 12 (2026-12-16) — Phase One H1, seven agents, synthesis

Reports: lab/round12-{pi,pure,quantum,computational,skeptic,outside,architect}.md.
Checks spent: 1 of 8 budget — bgk1.lean check killed at ~22m wall on Jay order
(File 2 desk submit gets full CPU), log empty, NO Lean verdict. Resume on signal.

- BGK gate PASS, target crude a<=100 (not 39: Prop 3.3 saddle + m0<=95 table
  too costly; G(101)=+0.422, G(65)=+0.106, G(40)=-0.244 nats/m0). a<=64 stretch
  with r-split. Exceptions m0 in {2,4} (M=5,9, Runge-discharged).
- Cost divergence resolved: Architect/Quantum right, 1150-1950 lines / 16-32
  checks, central ~1500/~22-24. Outside 6-10 refuted. BGK cannot land in 8
  checks (<2%); 8-check de-risk sequence in round12-pi.md (verify bgk1, B spike
  Q1-odd programme-killer, C vanishing, D-b Cauchy spike, E, G, reserve).
- FLAG JAY (math wrong, not silently fixed): bgk1.lean pell_identity FALSE as
  stated — (a,b,m0)=(2,5,2): (2a^m0)^2-(a-1)(2b+1)^2=-57 != 7=3a+1. Missing
  factor a: a(2a^m0)^2-(a-1)(2b+1)^2=3a+1. lambda_bounds proof routes through
  false hpellR; q1_lower_bound unverified. Also Quantum factor-2 Q1 upper bound
  unproved termwise; carry (1+1/a)^m1 / e^(m1/a), margins survive.
- Q1 odd easy termwise v2; hard module T_k integrality odd primes. Module C
  mostly evaporates via convolution definition. Delta series, no integral/pi.
- Strategist mechanism correct but H3 not H1 (6.8^3=314 weaker than BGK;
  4^N floor false at N=3). Constant 8 tight, 16 rescaling.
- Outside new: Bugeaud-Shorey family-H may repackage Le gate for prime-power a
  (unverified exact statement, paper gate 0 checks); even composite a gap.
- Fixed bases: only a=5 elementary finish (Skolem l=17, 6-10 checks); 8/33/37
  narrowing only; Eisenstein divisor module cheap uniform; a=37 BHV-conditional.
- Alpoge: citation/labelled-leaf only, not importable.
- H1 residue now: a>=3,b>a,M odd>=15,a|b(b+1),R_M(a)=b^2+b+1. After BGK+Runge:
  a in [3,100] (98 bases), M odd>=15. H1 closure Phase One <2%; BGK leaf in
  ~24 checks 35-50%. Le text still dominates expected value.

## 2026-12-17 Path1A n=6 Chabauty claim (Jay/Gemini, unverified)
rank J(C3)=1<g=2, Selmer dim1, torsion trivial via gcd(7,23,24,109)=1, Chabauty p=5/2 next.

## 2026-12-17 n=6 p=13 Chabauty claim corrected orders (Jay/Gemini unverified)
J orders 7,35,120,133,208; ord13 D0=26; ratio 4 mod13; 13 disks empty.

## 2026-12-17 Path1B Laurent bound (Jay/Gemini unverified)
t/m <=20295, ell<=10147, ell=0 untouched, not worth formalizing.

## 2026-12-17 Path2 dead end (Jay/Gemini)
Composite t no descent; n=8 genus3 Chabauty viable rank<=2.
