# swarm78 9/10 — Yuan 2005 R1.H1 (odd n) formalisation outline

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/dispatch
run for this sheet. Sources: `drafts/r1h1_*.md` (10 files),
`lab/tree/R1.lean`, plus the exact signatures in `pell1.lean`/`pell1.log`
which `r1h1_lean_assembly.md` cites as landed evidence (read to copy
the Le hypothesis verbatim; not re-checked here).

## 0. Naming pin + exact target

**R1.H1** = three digits vs odd n. Not R3.H1 (spectral tail t≥23,
even-n H2), not R1.H2.R1.H1 (Branch A). Every claim below is R1.H1.

`lab/tree/R1.lean:26-29`, ns `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`:

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

Yuan 2005, J. Number Theory 112, 20–25: only solutions
31 = R₃(5) = R₅(2), 8191 = R₃(90) = R₁₃(2) (`R1.lean:9-13`).
Known theorem, formalisation open; citation ≠ discharge
(`r1h1_acceptance.md`). LTS step open, 22 pts; existing partial credit
per tree map 2026-12-18: R1.H1.R1.H1 PROVED, R1.H1.R1.H2 open (11 pts);
R1.H1.R2.H1 PROVED (y=2 case), R1.H1.R2.H2 open (11 pts). Neither open
leaf proved ⇒ R1.H1 not solved.

**Source contradiction, resolved:** `r1h1_status_exact.md` says
"statement only, no Lean proof of Yuan in tree";
`r1h1_lean_assembly.md` (same date) reports `pell1.lean` landed and
checked. Both are half-true: the Pell-descent half is in Lean
(conditional), the complete Yuan proof is not. Quote only the pair
{conditional Pell half landed, Le's lemma owed}, never either alone.

## 1. Mathematical outline (route actually in repo)

The repo route is Yuan/He via Pell descent, **not** Coleman/δ/Selmer:
all of `r1h1_t6_t8_close.md`, `r1h1_t9_close.md`,
`r1h1_t10_t14_close.md`, `r1h1_t15_t18_close.md`,
`r1h1_delta_order.md`, `r1h1_coleman_order.md`, `r1h1_gha_queue.md`
are even-n R1.H2 queues filed under "R1.H1-first" sequencing; parity
makes them disjoint from R1.H1 — zero data transfer, discipline only
(Coleman = fallback, staff only if a Yuan audit names a gap only
Coleman fills; δ has no field in R1.H1).

Flow for R₃(x) = R_n(y), x,y ≥ 2, x ≠ y, n ≥ 3 odd:

1. **n = 3 empty:** R₃ injective on bases ⇒ x = y, contradiction.
2. **n ≥ 5:** write n = 2k+1, k ≥ 2.
3. **y > x impossible (elementary, not yet a named lemma):**
   n ≥ 3 ⇒ R_n(y) ≥ R₃(y) = y²+y+1 > x²+x+1 = R₃(x). So y < x
   (with x ≠ y) in every surviving case.
4. **y = 2:** R₃(x) = R_{2k+1}(2) ⇒ (x,k) ∈ {(5,2), (90,6)} ⇒
   value 31 ∨ 8191. Claimed PROVED as R1.H1.R2.H1 (tree map);
   **not** in `pell1.lean` — location/statement/import owed (§3 Y6).
5. **y ≥ 3, y < x, k ≥ 2: no solutions**, via two inputs:
   - **Pell congruence (PROVED, `pell1.lean`):** R₃(x)=R_{2k+1}(y)
     gives (y−1)(2x+1)² − 4y(y^k)² = −3y−1; strong-induction descent
     on Y=y^k forces 2x+1 ≡ ±1 (mod 2y), i.e. **y ∣ x ∨ y ∣ x+1**
     (`dvd_or_dvd_succ_of_repunit_eq`, k ≥ 1 suffices).
   - **Le's lemma (OWED — sole mathematical debt):** exceptional
     solution with y ≥ 3 has 1 < gcd(x,y) ∧ ¬ y ∣ x. Then y∣x
     contradicts ¬y∣x; y∣x+1 forces gcd(x,y)=1, contradiction.
     This glue is already proved as `no_solution_of_le` (conditional).

So R1.H1 = {Le's lemma} + {y=2 identification} + {elementary dispatch
+ repunit-defeq wiring}. Everything else is landed or trivial.

## 2. Le's lemma — exact owed statement

Copy verbatim from the `hle` hypothesis of `no_solution_of_le`
(`pell1.lean:164-166`); no restatement drift:

```lean
theorem le_lemma : ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
    repunit x 3 = repunit y (2 * k + 1) → 1 < Nat.gcd x y ∧ ¬ y ∣ x
```

Provenance: He 2009 Lemma 4, after Le, J. Reine Angew. Math. 543
(2002), 187–192 (`pell1.lean:156-163`). **The internal proof structure
of Yuan/He/Le is not in any source read for this sheet** — no
sub-lemma split below this level can be honestly written yet.
First owed artefact is a proof-structure audit of the published
argument against this exact shape (hidden hypotheses? exceptional-
solution side conditions? does literature give gcd>1 and y∤x under
exactly 3≤y, y<x, k≥2, or stronger assumptions the hypothesis
silently dropped?). Routes, in order (`r1h1_lean_assembly.md`):
(a) elementary descent extension of pell1 machinery (design source
`lab/round3-outside.md` §2, which already replaced He's continued
fractions for the Pell half); (b) formalise He 2009 continued-fraction
argument; (c) new LTS reduction leaf carrying Le as single hypothesis
— Jason decision, slot accounting vs R3-held H2 slot unconfirmed.

## 3. Lemma-by-lemma owed list

Status key: ✅ landed+checked per `pell1.log` (standard axioms only;
not re-run here) · ⬜ owed · 🔍 audit/verify before staffing.
Size: S/M/L/XL relative, not a time estimate.

| # | Lemma (proposed name) | Statement (sketch) | Deps | Status | Size/route |
|---|---|---|---|---|---|
| Y0 | `repunit_eq_upstream` | `GoormaghtighPell.repunit = Goormaghtigh.repunit` (pell1 defines locally `∑ i ∈ range d, b^i`, `pell1.lean:23`; upstream def not in sources) | — | ⬜ defeq/copy check owed, do not assume | S; if defeq, `rfl`-level; else induction on digits |
| Y1 | `repunit_three` | `repunit x 3 = x^2+x+1` | Y0 | ✅ inline in pell1 (`h3`); extract if dispatch needs it | S |
| Y2 | `pell_congruence` | (y−1)X²−4yY²=−3y−1, y≥2, X>0 odd, Y≥1 ⇒ X≡±1 (mod 2y) | — | ✅ `pell1.lean:28` | — |
| Y3 | `dvd_or_dvd_succ_of_repunit_eq` | R₃(x)=R_{2k+1}(y), y≥2, k≥1 ⇒ y∣x ∨ y∣x+1 | Y2 | ✅ `pell1.lean:126` | — |
| Y4 | `no_solution_of_le` | Le (hle) + 3≤y, y<x, k≥2, R₃=R_{2k+1} ⇒ False | Y3, Y7 | ✅ conditional, `pell1.lean:164` | — |
| Y5 | `le_lemma_audit` | Published Yuan/He/Le argument transcribed; hypothesis shape Y7 verified against literature, gaps named | — | 🔍 owed first; no source in repo yet | M; reading/writing only, swarmable |
| Y6 | `y_two_solutions` | R₃(x)=R_{2k+1}(2), k≥2 ⇒ (x=5∧k=2) ∨ (x=90∧k=6) (⇒ value 31∨8191) | Y0 | 🔍 claimed PROVED as R1.H1.R2.H1 (tree map 2026-12-18, via acceptance sheet); file/statement not located in sources — locate+verify exact shape, else reprove | S if importable; L if reprove (Ramanujan–Nagell-shaped) |
| Y7 | `le_lemma` | §2 verbatim | Y5 | ⬜ **sole hard debt** | XL unknown until Y5; routes (a) descent ext. (b) He cont.-frac. (c) LTS leaf (Jason) |
| Y8 | `repunit_three_inj` | R₃(x)=R₃(y) ⇒ x=y (n=3 dispatch) | Y1 | ⬜ | S; nlinarith/omega on x²+x+1 |
| Y9 | `lt_of_repunit_eq` | R₃(x)=R_n(y), n≥3, x≠y ⇒ y<x | Y1, geom-sum bound R_n(y)≥R₃(y) | ⬜ | S–M; monotonicity in base+digits |
| Y10 | `odd_eq_two_mul_add_one` | Odd n, 3≤n ⇒ n=3 ∨ ∃k≥2, n=2k+1 | — | ⬜ | S; obtain ⟨k,hk⟩, omega |
| Y11 | `h1_of_le` (assembly) | Y4+Y6+Y7+Y8+Y9+Y10 ⇒ exact `H1` of §0, conclusion 31∨8191 | Y0,Y4,Y6–Y10 | ⬜ | M; case split y=2 / y≥3, no side conditions left |
| Y12 | acceptance bundle | serialized main-only (or GHA) check EXIT:0 + sha/log; `#print axioms` ⊆ {propext, Classical.choice, Quot.sound} in scratch; no sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/`#`/double-quotes; single file, specific Mathlib imports only; Yuan + Gemini Neon High credits; header H1 solved, H2/H3 open; STATUS/plan/README/OBLIGATIONS/agents.md same turn; branch `…R1.H1`, commit/push/submit only on Jason approval | Y11 | ⬜ per `r1h1_acceptance.md` items 1–9, conjunctive | M; main-only check |

Notes on the table:
- Y2–Y4 already satisfy the axioms/lint shape except `#print axioms`
  lines at `pell1.lean:182-184` must move to scratch for submission,
  and pell1 is a scratch file (repo root), not yet the LTS file.
- Y6 is the sleeper risk: if R1.H1.R2.H1's proof is not importable
  into the single-file LTS shape, R1.H1 has **two** hard debts, not
  one, and every "one lemma away" quote must be retracted.
- Y7 route (c) does not solve R1.H1 (labelled published leaf);
  acceptance item 6 forbids counting it as solved.
- Nothing in Branch A/B, cond2 bridge, Coleman, δ, or GHA queues
  discharges any Y-row; do not staff them as R1.H1 progress.

## 4. Assembly order (next steps, disjoint scopes)

1. Y5 audit + Y6 locate/verify in parallel (read-only, swarmable) —
   these two decide whether Y7 is XL-alone or XL+L.
2. Y0/Y8/Y9/Y10/Y11 skeleton against `hle`-shaped Y7 (conditional
   assembly checked before Y7 lands; label conditional everywhere).
3. Y7 by route chosen after Y5; Jason decision only if route (c).
4. Y12 bundle; then R1.H2 next per one-at-a-time (H1 closure does
   not move H2 ~81%/~55%).

## 5. Gaps / decisions for Jason/main

- Y5 source access: Yuan 2005 / He 2009 / Le 2002 texts not in repo
  sources read here — audit needs the papers or a faithful secondary
  transcription; do not reconstruct from memory.
- Route (c) LTS slot spend for Le: Jason decision, unconfirmed
  accounting vs R3's held slot.
- Sequencing: staffing R1.H1 diverts from H2 focus rule; Jason's
  2026-12-21 one-at-a-time order is the authorisation cited by the
  r1h1_* sheets — confirm it still stands before Y7 staffing.

## Friction footer
- Friction: three leaves named H1 (R1.H1 Yuan / R3.H1 spectral /
  R1.H2.R1.H1 Branch A) and 7 of 10 `r1h1_*.md` files are actually
  even-n H2 queues; "H1-first" briefs staff the wrong work and
  conditional `no_solution_of_le` reads as closure.
- Rule: every brief/sheet names the full path (R1.H1) in the same
  line as any claim, opens with its exact unproved-hypothesis list
  (here: {Y7 Le, Y6-unverified}), and labels H2-queue files as
  sequencing context, never R1.H1 progress.
- Measure: next swarm briefs cite Y-numbers from §3; any R1.H1
  claim without a Y-row + status pair is returned unstaffed.
- This sheet: skeleton written first, then filled; no Lean/git/
  heavy CAS/dispatch; `pell1.log` taken as prior evidence, not
  re-verified.
