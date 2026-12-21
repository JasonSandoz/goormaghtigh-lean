# swarm80 8/10 — Yuan R1.H1 Y5/Y6 audit prep

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/dispatch
run for this sheet. Parents: `drafts/swarm78_yuan_r1h1_outline.md` §3
rows Y5 (`le_lemma_audit`, 🔍 M) + Y6 (`y_two_solutions`, 🔍 S/L),
`drafts/swarm79_yuan_y0.md` (Y0 defeq, expected-not-checked).
R1.H1 unproved-hypothesis list unchanged: {Y7 Le lemma, Y6-unverified}.
This sheet discharges nothing; it preps both audits so the next agents
start from located evidence, not re-search. All repo claims below are
from files read/grepped this run; nothing re-checked in Lean.

## 0. Headline findings (change swarm78's Y6 row)

1. **Y6's proved leaf has a different, better shape than swarm78
   stated.** Swarm78 Y6: `R₃(x)=R_{2k+1}(2), k≥2 ⇒ (x=5∧k=2)∨
   (x=90∧k=6)`. The actual proved leaf R1.H1.R2.H1
   (`drafts/lefttosolve/reduction_tree_map.md:16`, fetched 2026-12-18):
   `∀ x n, 3≤x → 5≤n → Odd n → n≠5 → n≠13 → x²+x+1 = 2^n-1 → False`.
   This is *sufficient* for Y11 and cheaper to consume: no (x,k)
   identification needed — n=5/n=13 give value 31/8191 by direct
   computation of `repunit 2 n`, all other odd n≥5 are False. Amend
   Y6's target statement to the False form; do not reprove the
   (x=5∨x=90) form.
2. **The proof is not in this tree.** `lab/trackC-bridge-design.md:19-22`
   and `jay-roadmap-pade-banwait-h2.md:35` both cite
   `lab/tree/proofs-R1.H1.R2.H1.lean` (484 lines, @mjkang-estrella,
   `OMA.solution`, "on main", "reuse as-is") — but `lab/tree/` here
   contains only `R1.lean`, `R1.H2.R1.lean`, `R1.H2.R2.lean`,
   `proofs-R1.H2.R2.H1.lean`. The 484-line file is absent from this
   branch/checkout (verified by `ls` this run). So Y6 = "locate on
   main / upstream, port 484 lines into LTS single-file shape", not
   "import". Until the file is in hand and checked in-shape, Y6 stays
   unverified and "one lemma away" quotes stay retracted (swarm78 §3).
3. **`r1h1_lean_assembly.md` understates the debt**: "exactly one
   named lemma away: Le's lemma", wiring step mentions only "n=5/n=13
   solution identification" — it never accounts for excluding other
   odd n at y=2. That exclusion *is* Y6. Any sheet quoting assembly's
   {Le} list without Y6 is wrong; swarm78's {Y7, Y6-unverified} stands.

## 1. Y6 audit prep — exact consumption spec

### 1.1 What Y11 needs from Y6 (dispatch context)

Y11 case y=2, after Y9 (`y<x`) and Y10 (`n=2k+1, k≥2`): x≥3 (since
2=y<x), n≥5, Odd n, `Goormaghtigh.repunit x 3 = Goormaghtigh.repunit 2 n`.
Goal: `repunit x 3 = 31 ∨ = 8191`. Consumption:

- Convert LHS via Y1 (`repunit_three`, upstream copy at
  `lab/tree/R1.H2.R2.lean:26` per swarm79 §5): `x²+x+1`.
- Convert RHS: `repunit 2 n = 2^n - 1` — **new micro-lemma Y6a**,
  not in swarm78's table. S: geometric sum `∑ i ∈ range n, 2^i`;
  Mathlib `Finset.geom_sum_eq` / induction; Nat subtraction needs
  n≥1 side condition (have n≥5). State it over upstream repunit
  (Y0 option A) to avoid a second defeq hop.
- Case n=5: RHS = 31 by `decide`/`norm_num` on `2^5-1`; n=13: 8191.
  No need to identify x.
- Case n∉{5,13}: apply R1.H1.R2.H1 False form directly. Hypotheses
  match exactly: 3≤x ✓ (from Y9), 5≤n ✓, Odd n ✓. **No gap.**

So Y6 decomposes as Y6a (S, in-repo) + Y6b (port of 484-line proof).
Only Y6b carries the L risk.

### 1.2 Y6b locate/port checklist (audit agent, read-only first)

- [ ] Obtain `proofs-R1.H1.R2.H1.lean` from main/upstream (484 lines
      per two independent in-repo citations; author @mjkang-estrella).
      Record source ref/sha verbatim; do not reconstruct from memory.
- [ ] Verify statement byte-shape vs tree map: binder order, `3≤x`
      (not 2≤x), `x²+x+1 = 2^n-1` (Nat subtraction? `2^n - 1` in ℕ
      vs ℤ matters for Y6a's rewrite target), namespace
      (`OMA.solution` proving an `OMA.R_..._R1_H1_R2.H1` def — the
      def itself must be located too; port needs the *statement*,
      restated as a plain theorem for single-file LTS shape).
- [ ] Import list: specific Mathlib imports only (Y12 lint); count
      lines after pruning `#print`/comments; check for
      sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/`#`/
      double-quotes per `r1h1_acceptance.md`.
- [ ] Dependencies: does it import FormalConjectures/OMAReductions
      (not checkable in this env per `drafts/check_env_plan.md:263`)
      or Mathlib only? If the former, port = extract proof body onto
      a locally-stated theorem; budget M, not S.
- [ ] Axioms: scratch `#print axioms` ⊆ standard three, in the one
      serialized main-only slot (batch with Y0's §3 check if both
      ready — same run, two theorems, one log).
- [ ] Credit line: @mjkang-estrella (and Ramanujan–Nagell provenance
      if the proof uses it — trackC calls it "a=2 Ramanujan–Nagell";
      jay-roadmap's Banwait 2026 port is a *duplicate* route, value =
      H2 a=2 + template only; do not staff Banwait for Y6).

### 1.3 Fallback if Y6b port fails

Reprove = Ramanujan–Nagell-shaped (L, swarm78). Before staffing:
check whether `chunk1.lean`/`runge2.lean` small-M cases (trackC §1:
M=5,7,9,11,13 closed for a≥2, desk-flipped letters) plus a bound
cover y=2 for all odd n — they do not obviously: those are fixed-M
cases, Y6 is fixed-base/all-n. Expect no. Route (c)-style LTS leaf
for Y6 is pointless: leaf already exists and is proved upstream;
the debt is purely porting.

## 2. Y5 audit prep — Le lemma hypothesis-shape verification

### 2.1 Exact shape to verify (verbatim, `pell1.lean:164-166`)

```lean
∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
  repunit x 3 = repunit y (2 * k + 1) → 1 < Nat.gcd x y ∧ ¬ y ∣ x
```

Provenance as cited in-repo: He 2009 Lemma 4, after Le,
J. Reine Angew. Math. 543 (2002), 187–192 (`pell1.lean:156-163`);
Yuan 2005, JNT 112, 20–25 is the headline theorem. **No text of any
of the three is in this repo** (grep this run: only citations in
`pell1.lean`, `r1h1_*.md`). Y5 cannot start until a paper or faithful
secondary transcription is supplied — do not reconstruct from memory
(swarm78 §5). First Y5 deliverable may legitimately be "source
obtained + bibliographic pin" alone.

### 2.2 Shape-risk checklist (each is a way `hle` could be false/stronger
than literature — audit must answer all, with page/line cites)

- [ ] **Exceptional-solution side conditions.** Pell1's comment says
      "exceptional solution with y≥3". Does He/Le define exceptional
      with extra hypotheses (e.g. n composite? x,y coprime a priori?
      (x,y) not among known solutions — vacuous at y≥3, but check
      the definition doesn't also exclude a parametric family)?
- [ ] **k range.** `hle` needs k≥2 (n≥5). Does literature need n≥7,
      or n prime/composite split? If n=5 (k=2) is excluded or handled
      separately there, Y4's dispatch gains a finite n=5 case
      (R₃(x)=R₅(y), y≥3 — Runge/small-M territory, cf. chunk1 case35
      desk-flipped) — name it as Y7a, don't silently absorb.
- [ ] **y<x direction.** Literature may state with letters flipped
      (desk leaf flips, cf. `bgk2.lean:24` warning for R1.H1.R2.H2).
      Verify gcd conclusion is about the *larger* base x and
      non-divisibility is `¬ y ∣ x`, not `¬ x ∣ y` or `¬ y ∣ x+1`.
      A flipped `¬ y ∣ x+1` would *break* Y4's glue (it would
      contradict the other Pell branch and leave y∣x alive) — this
      is the single highest-risk transcription point.
- [ ] **gcd strength.** `1 < gcd x y` vs literature possibly giving
      a prime p∣x, p∣y with p conditions, or gcd(x,y) sharing factor
      with something else. Weaker-but-sufficient is fine; record exact.
- [ ] **Both conclusions from one lemma?** Or gcd>1 from Le and
      y∤x from a separate elementary argument (e.g. size/mod y)?
      If y∤x is elementary, Y7 splits: Y7-hard (gcd) + Y7-easy (∤),
      and route (a) descent extension only owes the hard half.
      Sanity: y∣x ∧ R₃(x)=R_{2k+1}(y) ⇒ mod y: 1 ≡ 1, no contradiction;
      mod y²: x²+x+1 with x=ym gives ym+1 mod y² vs R ≡ 1+y mod y²,
      so m≡1 (mod y) — restrictive, not impossible. So y∤x is
      probably *not* elementary; audit confirms.
- [ ] **Proof ingredients inventory** (decides Y7 route): continued
      fractions (He, per assembly route b) vs elementary descent
      (route a, design `lab/round3-outside.md` §2 — note: that file
      yielded no Le/He hits on grep this run; locate §2 text or flag
      missing). List every external theorem the published proof cites
      (Baker/log forms? Ljunggren-type? Catalan?) — any heavy input
      kills route (a) optimism and pushes to route (c) Jason decision.
- [ ] **Y0 interaction** (swarm79 §5): fix repunit def (option A
      upstream) before Y5 pins `hle` transcription, or audit
      transcribes against the wrong def.

### 2.3 Cross-check available in-repo: R1.H1.R2.H2 shape

Open leaf R1.H1.R2.H2 (tree map:17): `3≤y → y<x → 5≤n → Odd n →
y∣x(x+1) → x²+x+1 = repunit y n → =31 ∨ =8191`. Note Pell Y3 gives
y∣x ∨ y∣x+1, which *implies* y∣x(x+1) but is strictly stronger.
So R2.H2 = Le+Pell combined under a weaker divisibility hypothesis.
Two uses for Y5: (i) if Y7 lands, R2.H2 is *not* automatically
discharged (its hypothesis doesn't give the disjunction) — don't
claim it; (ii) conversely, proving R2.H2 directly would close
R1.H1's y≥3 case without Le's exact shape — but that's the same
mathematical content, no shortcut. Record which target Y7 staffing
aims at before work starts; PR #308230 (@JasonSandoz, tree map:17)
is listed against R2.H2 — check its contents in Y5 locate step.

## 3. Staffing / decision tree

1. **Now, parallel, read-only:** Y6b locate (main/upstream file +
   statement + imports) ∥ Y5 source acquisition (Yuan/He/Le texts).
   Both are locate tasks; neither needs the Lean slot.
2. **Next serialized Lean slot:** Y0 rfl check (swarm79 §3) + Y6a
   statement/`2^n-1` conversion + Y6b port check if file in hand —
   one run, one log.
3. **After Y5 checklist §2.2 answered:** Y7 route choice (a)/(b)/(c);
   (c) and any R1.H1-vs-H2 staffing diversion = Jason decisions
   (swarm78 §5), unconfirmed.
4. Quote discipline until then: R1.H1 = {Y7 Le, Y6b-unported};
   Y6a/Y0 = expected-S, unchecked.

## Friction footer
- Friction: swarm78's Y6 statement (x=5∨x=90 identification) was
  invented-shape — the proved leaf is False-form — and
  `r1h1_lean_assembly.md`'s "{Le} only" list silently dropped Y6;
  two sheets, two different debts, both quotable. Also the 484-line
  proof is cited as "on main / reuse as-is" in two files while
  absent from this tree, which reads as in-hand.
- Rule: a Y-row's statement must be copied from the located source
  (tree map / file), never paraphrased into a nicer form; "on main"
  claims must name the ref and be `ls`-verified in this checkout
  before any sheet calls the artefact reusable.
- Measure: Y6 closes only with ported file + serialized check log;
  Y5 closes only with §2.2 checklist answered with page cites.
  Next R1.H1 sheet quotes Y5/Y6 with those status pairs or not at all.
- This sheet: skeleton written first, then filled; no Lean/git/
  heavy CAS/dispatch; paper texts not quoted (not in repo).
