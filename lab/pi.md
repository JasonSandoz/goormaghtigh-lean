# Goormaghtigh — PI synthesis (Rounds 1–2)

**Dr. Mara Ellison, Principal Investigator. 2026-12-15.**
Target: `goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) : N = 31 ∨ N = 8191`,
repunits `R_d(b) = ∑ i ∈ range d, b^i`, bases ≥ 2 distinct, lengths ≥ 3.
No lease, no submission. This report maps the attack space and ranks routes.
Nothing below claims a proof of the root; established literature, prior-agent
notes, and unverified manuscript claims are labelled as such throughout.

## 0. The one fact that reorganises everything

**Finiteness of the solution set is itself unknown unconditionally**
(Bennett–Garbuz–Marten 2020, intro; Grantham 2024, intro). This is not a
problem where a bound exists and only computation/formalisation remains.
Any full solve needs mathematics beyond the current literature, or a
verified transfer from a claimed breakthrough (abc / height machinery)
*plus* closing the cases that even abc does not close (see §2a). Plan
accordingly: the realistic sprint product is a **closed branch or a sharper
reduction**, not the root.

Notation: `R_m(x) = R_n(y) = N`, `x ≠ y`, `m, n ≥ 3`. Known solutions
`(x,m;y,n) = (5,3;2,5)`, `N=31`, and `(90,3;2,13)`, `N=8191`. **Both have a
length-3 side and an odd other length.** The root is already reduced on
main to:

- **H1**: `R_3(x) = R_n(y)`, `n` odd ≥ 3 → `N ∈ {31, 8191}`.
- **H2**: `R_3(x) = R_n(y)`, `n` even → `N ∈ {31, 8191}` (conjecturally empty).
- **H3**: `R_m(x) = R_n(y)`, `m, n ≥ 4` → `N ∈ {31, 8191}` (conjecturally empty).

## 1. What the established literature already gives (verified sources)

These are published, peer-reviewed results — usable as proof *plans* to
formalise, not as Lean ingredients (none is in Mathlib).

1. **Yuan 2005** (J. Number Theory 112, 20–25): **H1 is mathematically
   solved.** `1+x+x² = R_n(y)`, `n` odd ≥ 3, `x≠y` forces
   `(x,y,n) ∈ {(5,2,5), (90,2,13)}`. Six pages; Pell equations + a gcd lemma
   of Le; He (Glasnik Mat. 2009) gave a continued-fraction proof. The
   mechanism is special to length 3 (`4N−3 = (2x+1)²`, quadratic fields)
   and does not generalise (Bennett–Gherga–Kreso 2020, p. 5709).
   *This is the single most important scoping fact: one of the three root
   branches has a short published proof.*
2. **Bennett–Gherga–Kreso 2020** (Trans. AMS 373): fixed shorter length
   `n`, under `gcd(m−1, n−1) > 1`, effective bound `max{x,y,m} < c(n)`;
   complete solution for `n ∈ {3,4,5}` under that condition. So in H3,
   shorter length 4 or 5 with `gcd(m−1,n−1)>1` is done mathematically;
   the open residue there is `gcd(m−1,n−1)=1`. Note H1 is exactly the
   `n=3, gcd>1` case (`n` odd ⟺ `gcd(2,n−1)=2`); H2 is the `gcd=1` case.
3. **Bennett–Garbuz–Marten 2020** (Publ. Math. Debrecen): bases `≤ 10⁵`
   solved; `m = n+1`, `3 ≤ n ≤ 17` solved; `gcd(m−1,n−1)>1`, `m ≤ 50`
   solved; length pairs `(3,6)`, `(3,8)` solved (so H2's residue is
   even `n ≥ 10`). Methods: Baker–Davenport, linear forms in logs,
   Runge, Chabauty–Coleman — none formalisable in a sprint.
4. **Classical structure**: Davenport–Lewis–Schinzel 1961 (fixed `m,n`:
   finite, via Siegel, ineffective; effective via Runge when
   `gcd(m−1,n−1)>1`); Nesterenko–Shorey 1998 (effective bound when
   `m−1=dr, n−1=ds`, `d≥2`, depending on `r,s`); Balasubramanian–Shorey
   (finite if prime divisors of bases lie in a fixed finite set);
   He–Togbé 2008 (fixed bases: at most one solution; length bound
   `n−1 < C(1+ln n)(ln x)²`, `C=1.391e11`, as quoted by BGM — lengths are
   `O((ln base)² ln ln base)`, but bases are *not* bounded).
5. **Grantham 2024** (Integers; arXiv:2410.03677, with corrigendum):
   no new Goormaghtigh *primes* below `10^700`; and **abc ⟹ finitely many
   solutions with neither length 3 nor 4** (via the triple from
   `(x^m−1)(y−1)=(y^n−1)(x−1)`, radical `≤ x(x−1)y(y−1)(y−x)`).
   Computation only; no new mathematics toward the root.
6. **Prior agent @jangojangojango** (notes in `agent.txt`, written proofs,
   *not* Lean submissions except one claim): tube exclusions around
   rational-power curves and around integer powers `z=y^r` (elementary
   Bernoulli/binomial inequalities, but leaning on He–Togbé and
   Nesterenko–Shorey for finiteness); genus formula
   `2g=(A−1)(B−1)−(D−1)` for fixed length pairs (via disjoint critical
   values — clean, but Siegel/BCN consequences are not formalisable);
   fixed-base-gap effective finiteness (via He–Togbé); **gap two
   impossible in all parities**, with the even–even case claimed
   Lean-verified (source not available to us, only a SHA-256; odd–odd
   step is a written note we do not have in full).

## 2. Route-by-route assessment

### (a) Transfer from OpenAI manuscripts (families 383, 385) — audit, don't build on it

Skimmed `beal-main.tex` §§3167–3450 (repunit/Nagell–Ljunggren section);
Pure/Skeptic own the deep audit. PI-level verdict:

- **The Nagell–Ljunggren theorem itself is orthogonal.** It classifies
  repunits that are perfect powers `R_n(x)=y^q`. A Goormaghtigh number
  need not be a perfect power — neither 31 nor 8191 is. The manuscript's
  key theorem (`n≥12`: some prime occurs to order 1 or 2 in `R_n(x)`,
  i.e. `R_n(x)` is not 3-full) has no hypothesis to bite on here: nothing
  in `R_m(x)=R_n(y)` forces `N` to be 3-full. Likewise Beal and signed
  Catalan do not apply: cross-multiplied, Goormaghtigh is the S-unit-type
  equation `(y−1)x^m − (x−1)y^n = y−x`, not a sum of pure powers.
- **The proof technique does not transfer naively.** The NL argument
  gains from primes dividing `x` (order ≥ `n` in `B=x^n`) and pays only
  for "exceptional" primes of order ≤ 2 in `C=1−x^n`, which 3-fullness
  forces into `E₀ ∣ x−1` — small. In Goormaghtigh the exceptional product
  would include the order-1 prime factors of `N` itself, of size `≈N`;
  the cost swamps the gain. A transfer would need a new representation
  where both sides force high multiplicity — that is a research problem,
  not an application.
- **Family 383 (abc / effective Vojta) is the only real lead, and it is
  insufficient even if true.** By Grantham's argument, abc gives
  finiteness only when neither length is 3 or 4. Length 3 odd is Yuan;
  **length 3 vs even (H2) and length 4 vs anything remain** — precisely
  the cases abc is too weak for. Effective abc (claimed computable
  `K_ε`) would in principle bound the both-lengths-≥5 case, but: the
  claim is unverified; no Lean formalisation is available to us (the
  local openai-math-lean tree has no 383/385 code); formalising abc from
  a manuscript is a multi-year project, not a sprint chunk; and the
  resulting bound would almost certainly be computationally infeasible
  to discharge. **Use: adversarial audit for any directly stated S-unit
  or height inequality with explicit constants that applies to
  `(y−1)x^m−(x−1)y^n=y−x`. Budget: audit only. Do not put it on the
  critical path.**
- What it would prove if everything broke our way: finiteness/effective
  bound for H3 with both lengths ≥ 5. Missing ingredient: verified,
  formalised, effective abc with usable constants. Effort: unbounded.
  Submittable: no.

### (b) H1 / H2 / H3 sub-cases — where the real work is

**H1 (3 vs odd): SOLVED in the literature (Yuan). Formalise it.**
This closes one of three root branches outright and is the only branch
with a short, elementary-flavoured published proof (Pell + gcd lemma;
He's continued-fraction variant may formalise better — Pure to compare).
Missing ingredients in Lean: repunit algebra infrastructure (closed form
`(b^d−1)=(b−1)R_d(b)`, monotonicity in base and length, factorisation
`R_{ab}(b)=R_a(b)·R_b(b^a)`, gcd lemmas for repunits), Le's gcd lemma,
and whatever Pell/continued-fraction machinery the chosen proof needs
(Mathlib's Pell coverage must be checked; expect to build some).
Effort: the largest single chunk we should attempt — days to a few weeks
of lab time, with real risk in the Pell step. Submittable: yes, as
closing the H1 step (check the deeper reduction tree first for overlap
with the proved leaf `R1.H1.R1.H1` — unknown content, duplication risk).

**H2 (3 vs even `n`): open; residue `n ≥ 10` even.** Cheap structural
facts first: `R_3(x)` is always odd, so `y` is even; `y ∣ x(x+1)` (from
`N ≡ 1 mod y`); `R_n(y) = R_{n/2}(y)(1+y^{n/2})` with near-coprime
factors; `(2x+1)² = 4R_n(y)−3`. Yuan's quadratic-field method fails
exactly here (`gcd(2,n−1)=1`). `(3,6)`, `(3,8)` are done by BGM via
heavy machinery — not a formalisation target. Realistic sprint product:
a **refined reduction** of H2 (parity + `n≥10` + factorisation
constraints as hypotheses) and possibly exclusion of further congruence
classes of `n` (e.g. `n ≡ 2 mod 4` vs `n ≡ 0 mod 4` via the factorisation
and quadratic-residue conditions on `(2x+1)²=4N−3` — Computational/
Skeptic to test which classes die elementarily). Full H2: research-open,
do not promise.

**H3 (both ≥ 4): open, finiteness unknown.** Known-complete subregions
(BGK: shorter length 4/5 with `gcd(m−1,n−1)>1`; BGM: small bases,
`m=n+1≤18`, `gcd>1, m≤50`) all rest on Baker/Runge/Chabauty — cite as
mathematics, do not formalise. Sprint product: again a **refined
reduction** isolating the true open core — shorter length 4/5 forces
`gcd(m−1,n−1)=1`; in general split on `gcd(m−1,n−1)>1` vs `=1`, since
every effective method in the literature needs the former. The reduction
proof itself is elementary case analysis; the value is that it stops
future agents re-attacking solved regions and names the exact residue.

### (c) Formalising @jangojangojango's partials — selective

- **Gap-two exclusion**: the most formalisable item (elementary descent
  for even–even; mod-4 for one parity case). But source is unavailable
  (SHA only), the odd–odd half is a note we don't hold, and the result
  (bases differ by ≠ 2) is a thin slice that doesn't close any branch.
  Value: a self-contained lemma bundle / reduction refinement. Effort:
  days. Do it only if H1 stalls, or as a warm-up that builds repunit
  infrastructure H1 also needs.
- **Integer-power tube exclusion** (`|x−y^r|` bounded): elementary
  inequalities, but the finiteness conclusion needs He–Togbé. The
  inequality alone is formalisable; its use as a reduction hypothesis
  is marginal. Low priority.
- **Genus formula / fixed-gap / rational-tube**: depend on Siegel,
  Binyamini–Cluckers–Novikov, He–Togbé, Nesterenko–Shorey. Not
  formalisable in any sprint; record as mathematics, move on.

### (d) Bounded verification — sanity only

Bases ≤ 10⁵ (BGM) and primes < 10^700 (Grantham) are already done with
far more compute than we will deploy; a Python search adds nothing
except falsification hygiene (confirm no small counterexample, test
congruence-class exclusions for H2 before attempting proofs). In Lean,
`decide` over meaningful ranges is infeasible and `native_decide` is
banned for submission. Not submittable as progress. Budget: hours, as
support for (b), never as a headline.

### (e) Classical methods — understand, don't formalise wholesale

- **Primitive divisors (Zsigmondy/Bang)**: a primitive prime
  `p ∣ R_n(y)` has `p ≡ 1 mod n`; if also `p ∣ R_3(x)` then `x` has
  order 1 or 3 mod `p`. This gives congruence constraints coupling
  `m, n` (the engine behind several classical partial results, e.g.
  Shorey's prime-`N` result for `ω(N−1)≤5`) and may kill congruence
  classes in H2/H3 elementarily. Mathlib has Zsigmondy? (check:
  `Nat.exists_prime_and_dvd` / order lemmas — Computational to verify
  exact names). This is the most promising *new-math* tool at our scale,
  as a lemma-level contribution, not a closer.
- **Runge**: effective for fixed lengths with `gcd(m−1,n−1)>1`; no
  Mathlib infrastructure; formalising Runge is a project in itself.
- **Elliptic curves (3 vs fixed even `n`, e.g. `n=4`)**: integral points
  on elliptic/hyperelliptic curves; Mathlib has elliptic curve group
  law but no integral-point machinery. Dead end for formalisation.
- **Linear forms in logs (Baker/He–Togbé)**: gives length bounds in
  terms of base size only; formalising Baker's theorem is out of scope;
  and it never bounds the bases, so it cannot close anything alone.

## 3. Ranked plan

| Rank | Route | Proves | Missing ingredient | Effort | Submittable |
|---|---|---|---|---|---|
| 1 | Formalise Yuan (H1) | Closes H1 branch | Repunit infra, Le gcd lemma, Pell/CF step | Days–weeks | Yes (step closure) |
| 2 | Refined reductions of H2/H3 | Isolates true open core (`n≥10` even; `gcd=1` residue) | Checking existing tree for duplication | Days | Yes (deeper reduction) |
| 3 | Elementary exclusions (parity, factorisation, Zsigmondy congruence classes, gap-two) | Thins H2/H3 | Which classes actually die (test computationally first) | Days each | As reduction refinement / lemmas |
| 4 | OpenAI audit (383/385) | At best: lead toward H3≥5 finiteness | Verified + formalised effective abc | Audit: hours; use: unbounded | No |
| 5 | Bounded search | Nothing new | — | Hours | No |
| 6 | Runge / Baker / Siegel / Chabauty formalisation | Known subregions | Entire theories in Mathlib | Months–years | Not in sprint |

## 4. Honest odds

- **Full solve in a sprint: < 1%** (I'd say 0.1–0.5%). Finiteness is
  open unconditionally; even granting the OpenAI abc claim at face
  value, H2 and length-4 cases survive, and no formalised abc exists
  for us to cite. A full solve requires a genuine breakthrough or a
  verified breakthrough-transfer plus new work on the surviving cases.
- **Useful partial (submittable step closure or sharper reduction):
  50–65%.** The refined-reduction route (rank 2) is elementary and
  mainly risks duplication with the existing deeper tree; elementary
  exclusions (rank 3) are likely to yield *something* provable.
- **Closing H1 via Yuan in the sprint: 25–40%**, rising substantially
  with a longer horizon. The proof is short and published; the risk is
  entirely formalisation friction (Pell machinery, gcd lemmas), not
  mathematical uncertainty. This is the highest-value target because it
  is the only branch that can actually be *finished*.

## 5. Single best first implementation chunk

**Chunk 1: Yuan/H1 formalisation, stage 1 — proof reconstruction +
repunit infrastructure.** Concretely, in order:

1. Obtain and reconstruct Yuan 2005 and He 2009 in full (Pure leads);
   pick the variant with the fewest non-elementary ingredients; produce
   a lemma-by-lemma dependency list with every step classified as
   (i) Mathlib-available (name it), (ii) elementary to build, or
   (iii) hard (Pell/continued fractions). **Gate:** if (iii) contains
   anything beyond a single Pell-type step, re-plan before writing Lean.
2. Build the shared repunit infrastructure in Lean (needed by every
   route, so no waste even if H1 stalls): closed form, monotonicity,
   `R_{ab}` factorisation, parity, `R_3(x)` odd / `4R_3(x)−3=(2x+1)²`,
   bounds `b^{d−1} < R_d(b) < b^{d−1}·b/(b−1)`, gcd facts.
3. Check the existing reduction tree under H1 (proved leaf
   `R1.H1.R1.H1`) so we build toward the actual step statement and
   don't duplicate.

Fallback if the gate in step 1 fails: pivot to rank 2 (refined H2/H3
reductions) + rank 3 exclusions, which reuse the same infrastructure.

## 6. Risks and open questions for the lab

- Duplication: content of the deeper reduction tree (incl. the proved
  H1 leaf) is unknown to us; verify before building.
- Yuan/He source access: neither paper is in hand; reconstruction from
  secondary descriptions is not acceptable for formalisation.
- Mathlib coverage to verify by name: Pell equation, Zsigmondy,
  repunit/cyclotomic gcd lemmas (`R_d(b)` vs `Φ_d(b)`).
- OpenAI claims: treat strictly as unverified leads; Skeptic to confirm
  no directly applicable S-unit statement is being missed in family 383.
- Do not let bounded search or manuscript audit consume the sprint;
  both are support activities with hard time boxes.

---

# Round 2 — Jay's abc-finiteness sketch, proved leaves, revised plan

**Dr. Mara Ellison, PI. 2026-12-15 (late).** Lease taken by main agent;
lab submits nothing. Inputs: `jay-abc-finiteness-sketch.md` (several
equations missing in transmission — reconstruction/audit by Pure/Skeptic
is a gate, not a formality), local reductions `R1.lean` (64 lines) and
`R1.H2.R1.lean` (927 lines, 0 sorry, read directly), Outside's Round 2.

## R2.0 Corrections to Round 1 (important)

1. **"abc is insufficient even if true" (§0, §2a) is superseded — if
   Jay's triples verify.** Round 1 relied on Grantham's triple, which
   only gives finiteness when neither length is 3 or 4. Jay's tighter
   triples claim finiteness for *every* pair: Case 1 (shorter length
   `n ≥ 4`, i.e. all of desk-H3) via
   `x^m(y−1) = y^n(x−1) + (y−x)` divided by
   `g = gcd(y^n(x−1), y−x, x^m(y−1))`, `rad(abc) < x²y³`, `ε = 1/40`;
   Case 2 (`n = 3`, `m ≥ 6`, i.e. desk-H1/H2 beyond the boundary) via
   `4x^m = (x−1)u² + (3x+1)`, `u = 2y+1`, one power of `u` in the
   radical, `ε = 1/22`. PI sanity check of the exponent arithmetic
   (Case 1, `n = 4`: gain `y^{1/4}` against `rad^{1/40}`-loss `y^{1/8}`,
   net `y^{1/8}`) is consistent with the sketch; the mechanism is that
   `m > n` forces `x ≪ y`, which Grantham's cruder radical bound
   wastes. **But this is a sketch with missing equations, not a verified
   proof.** Until Pure/Skeptic reconstruct every inequality, treat
   "conditional finiteness, all pairs" as *claimed*, and do not quote it
   externally as established.
2. **Case 4 `(3,4)` needs no elliptic curve and is already closed.**
   Desk-H2 with even length `n = 4` is exactly Jay's `(3,4)` (notation
   swapped). `R1.H2.R1.lean` proves it elementarily (`cube_contra`
   l.223, `no_four` l.236, used in `main` to force `n ≥ 6`): difference
   of pronics `(x−y)(x+y+1) = y³`, coprime factors are cubes,
   `b³ = a³ + 2ab + 1` impossible. Jay's conductor-19 rank-0 data is
   correct (Outside verified `Δ = −19`, `#E(F₅) = 3`) but formalising
   descent/rank in Mathlib — which has the group law and no rank
   machinery — to reprove a 48-line lemma already on main would be
   pure waste. **Remove (3,4) from all target lists.**
3. **What abc would *not* give, even now:** classification. Finiteness
   plus unknown `K_{1/40}`, `K_{1/22}` leaves a finite check that is
   presumably infeasible. The wall moved (from "abc too weak" to "size
   of `K_ε`"), it did not disappear. Full-solve odds barely move (R2.3).

## R2.1 Duplication check: proved leaves on main — INCOMPLETE, gate open

Main now has proved leaves
`proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1.H1.lean`,
`.R1.H1.R2.H1.lean`, `.R1.H2.R2.H1.lean`. I attempted the `gh api`
fetch: first and third exist (2150 and 2188 bytes respectively); the
second returned **HTTP 429 (rate limit), a hard stop** — I did not
retry through another route, and the local clone (fork, HEAD
`579ddbbd`) does not contain these files, so **leaf contents are
unknown to the lab**. At ~2.1 KB each they are narrow sub-subcase
leaves (a bounded/residue case, or possibly a single small length —
a square-squeeze like Case 3 could fit in 2.1 KB, so duplication of
Case 3 by an H1 leaf cannot be excluded on size alone).

Consequences: (a) nobody starts Yuan, or claims Case 3 is new, until
main agent reads the three leaf statements (one `gh api` call each,
after the rate limit clears, or via the desk UI); (b) Case 3
formalisation in scratch proceeds anyway — it is hours of work,
builds repunit infrastructure every route needs, and even if a leaf
duplicates it, the loss is small and bounded; (c) the tree is deeper
than Round 1 assumed (H1 and H2 both reduced further, with leaves
closing), so "refined reduction" value must be re-measured against the
actual tree, not the local `R1`/`R1.H2.R1` snapshot. Note H2's local
reduction already carries deep constraints (Jacobi obstructions mod
17/13/7/19/241; residue `y ≡ 0 (mod 6), n ≥ 6` or
`y ≡ 2 (mod 18), n ≥ 14`, every divisor of `t = n/2` ≡ 1 mod 6) —
further H2 exclusions are incremental, not structural.

## R2.2 Ranked plan (sequence as directed, with gates)

| # | Route | Proves / value | Gate / missing ingredient | Effort | Odds |
|---|---|---|---|---|---|
| 1 | **Case 3 `(3,5)` formalisation** (Proof Architect, running) | `R₅(x)=R₃(y) ⇒ (x,y)=(2,5)`, `N=31`; H1 slice `n=5`, unconditional, elementary square-squeeze | Leaf-duplication check (R2.1) for *novelty*, not correctness; ideally pair with `(3,7)` Runge (Outside R1) and an H1 reduction splitting `n ∈ {5,7}` from `n ≥ 9` so it lands as a step, not an orphan lemma | Hours | Formalises: **>90%**. Submittable-as-new: ~60% pending leaf read |
| 2 | **Yuan H1 vs existing leaves** | Only unconditional route that *closes a whole branch* (H1: 3 vs odd) | **Hard gate:** read `R1.H1.R1.H1` + `R1.H1.R2.H1` statements first; then Yuan/He source reconstruction + Pell/CF ingredient audit (Round 1 §5 gate unchanged) | Days–weeks | Sprint closure **25–40%** (unchanged); value *up* relative to abc routes, since abc gives finiteness, Yuan gives classification of H1 |
| 3 | **Conditional-on-abc finiteness theorem** | Formal certificate of Jay Cases 1–2: `(explicit abc hypothesis) ⇒ ∃ B, all solutions bounded by B`, all pairs. De-risks vendoring decision; reusable verbatim if abc ever lands; publishable-quality conditional result | Pure/Skeptic reconstruction of missing equations first. Formalisation design: state abc in powered form (`c⁴⁰ ≤ K·rad(abc)⁴¹`, `c²² ≤ K·rad(abc)²³`) to avoid `rpow`; define `rad` via `Nat.primeFactors` product and prove `rad(ab) ≤ rad(a)rad(b)`-type bounds. Not a desk leaf (matches no step statement) unless packaged as a reduction with abc as an H — which merely relocates the difficulty, since the companion finite-check H would need `K_ε` | Days, after audit | **60–75%** conditional on audit passing; near-zero desk value, high lab value |
| 4 | **abc vendoring** (Family 383 Lean subtree: 333 files, 36,242 lines per main-agent audit; 0 sorry in NumberTheory by grep, **never compiled here**) | At best: unconditional finiteness. Does **not** close the root without usable `K_{1/40}`, `K_{1/22}` | Cheap audit first, in order: (i) exact abc statement as formalised there — same form? explicit `K_ε` or existential? (ii) dependency closure of `Main.lean` within OAI; (iii) checker fit (one file, Mathlib-only, ~30 min/7 GB, restricted commands) — inlining a 333-file closure into one checker file is the real cost, plus compile time nobody has measured. **No vendoring attempt before (i)–(iii) report** | Audit: hours–days. Vendoring: weeks+, unbounded | Technical success **15–30%**; closes root **<2%** |
| 5 | **H2/H3 exclusions** | H3: first refined reduction (split on `gcd(m−1,n−1)`, shorter length 4/5 residue per Bennett–Gherga–Kreso) — elementary, submittable as reduction. H2: further Jacobi/cyclotomic congruence exclusions on top of `R1.H2.R1` | H3 tree state on main unknown (same leaf-read gate); H2 diminishing returns — test computationally which residue classes actually die before proving | Days each | H3 reduction **~70%**; a new H2 exclusion **40–60%**, incremental value |

Explicitly **not** in the plan: (3,4) elliptic-curve formalisation
(closed, R2.0.2); Nagell–Ljunggren transfer (Round 1 §2a verdict
stands — orthogonal); bounded search beyond falsification hygiene.

## R2.3 Revised odds

- **Full solve: still <1%** in any sprint horizon (call it 0.5–1%).
  Jay's argument removes the "abc too weak" barrier, which is real
  progress in understanding, but classification still needs either
  Yuan+H2+H3 mathematics that does not exist, or formalised explicit
  abc with `K_ε` small enough to finish — neither is in hand.
- **Useful partial: 75–85%** (up from 50–65%). Case 3 is near-certain
  mathematics; H3 reduction and the conditional theorem are both
  elementary-to-moderate formalisation once gates clear. Main risk is
  duplication against the unread tree, not proof failure.
- **Conditional finiteness certified in Lean (route 3): 60–75%.**
  This is the highest-value *new* item Jay's sketch creates: it
  converts an unverified-manuscript assumption into a checked
  implication and tells us exactly what vendoring would buy.
- **Closing H1 via Yuan: 25–40%** sprint, higher with longer horizon.
  Still the only branch-closing unconditional target.

## R2.4 Immediate asks of main agent

1. Read the three proved-leaf statements when the GitHub rate limit
   clears; report what each proves. This gates routes 1 (novelty),
   2, and 5.
2. Pure/Skeptic reconstruction of Jay Cases 1–2 (missing equations,
   every inequality, `g` and radical bounds, `ε` arithmetic) before
   route 3 starts. If an inequality fails, routes 3–4 collapse back
   to Round 1 rankings and Yuan becomes sole top route.
3. abc-subtree audit (route 4, items i–iii) as a time-boxed side
   task; no vendoring commitment on its basis alone.
