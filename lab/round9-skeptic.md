# Round 9 — Adversarial Skeptic: Phase A (odd–odd gap-two) pre-implementation audit + Phase B packaging honesty

Priya Nair, Adversarial Skeptic. No Lean checks run, no Lean files edited.
Read: `lab/round8-outside.md` §2 (the LTE design), `gap2.lean`,
`research-record.md` (770 lines, esp. Round 8), and the Phase B pieces
(`fencepost`, `runge2`, `abc2`, `gap2`, `jacobi257`, `jacobi205`,
`chunk1`, `pell1`, `h2mod5`) — statements, headers, namespaces, logs
grepped for `error`/`sorry`/axioms. All identities below were recomputed
in exact integer arithmetic (Python sanity checks, not proofs): quotient
formula, γ-doubling, Taylor congruence, valuations for `t < 200`, the
`y = 87` values, and the size-inequality tightness.

Notation for Phase A: smaller base `y = 2u+1` odd (`u ≥ 1`), larger base
`x = y+2`, odd lengths `M = 2r+1 < N = 2s+1` (`r, s ≥ 1`),
`t = u(2u+3)`, so `t+1 = (u+1)y`. **Warning: this `t` is not `gap2.lean`'s
`t`** (there `y = 2t+1`). The Pell equation is the same shape,
`tU² − (t+1)V² = −1` with `(U,V) = (x^r, y^s)`, which is why `gap2`'s
descent machinery is reusable in principle — but any copy-paste that
confuses the two `t`'s will silently prove a statement about the wrong
parameter. Name it differently in the new file (e.g. `tOdd` or just
parametrize by `u` throughout).

## Verdict up front

**GO-WITH-FIXES** for the mathematics: the elementary LTE design is
correct in every load-bearing step I attacked, with one concrete formula
error (factor 2 in `h_j`, §1.2) that would burn a check if implemented
as written, and several formalization-cost underestimates.

**NO-GO for "full odd–odd gap-two in ≤4 checks" as scoped.** Outside's
own arithmetic is LTE 3 checks + classification/assembly 2 checks = 5,
with zero reserve, and the lab's calibration this round is uniformly
optimistic (fencepost: claimed ~45 lines, actual 379 lines / 6 checks;
gap-two even–even: estimated 2 checks, actual 3; jacobi257: estimated
2, actual 3). Either (a) Phase A = LTE lemma only, ≤4 checks, assembly
deferred — borderline feasible; or (b) Phase A = complete odd–odd
theorem, budget 6 checks. Pick one explicitly before writing code;
drifting between the two scopes mid-implementation is how the fencepost
budget died.

| Question | Skeptic answer |
|---|---|
| Is the LTE design mathematically sound? | Yes, after the `h_j` factor-2 fix (§1.2) |
| Is the upper bound the direction needed? | Yes — verified §1.5; lower bound is worthless here |
| LTE only in ≤4 checks? | 35–45% |
| Full odd–odd (LTE + classification + assembly) in ≤4 checks? | 15–25% — do not commit to this |
| Full odd–odd in ≤6 checks? | 55–65% |
| Package accepted as an honest reduction (new open leaves, labelled)? | 40–55% |
| Package accepted as leaf-closing? | ~0–5% — it closes no leaf unconditionally |
| Anything duplicative/worthless in the package? | Yes: `h2mod5` (drop), standalone `runge1`/`bench13`/`case35` (drop), `case35` proved twice across `chunk1`/`abc2` (count once) |

---

## 1. Phase A audit: the LTE design under attack

### 1.1 γ-pair quotient formula — correct, cost understated

I verified numerically for `t ∈ {0,1,2,5,14,3827}`, odd
`m ∈ {1,3,5,9,15,21}`, `j ≤ 4`:
`W_{(2j+1)m} = W_m · chebG (t·A_m²) j`, and the doubling identity
`(a_{2k+1}, d_{2k+1}) = (2tU_k²+1, 2U_kV_k)`. The mathematics is right:
trace of `T^m` is `2a_m = 4tA_m²+2`, determinant 1, so the subsequence
`V_{jm+(m−1)/2}` satisfies the `chebG` recurrence, and the `j = 1` base
case is the same doubling identity. No binomial sums, no Lucas ring —
the design's central claim holds.

Formalization costs Outside does not itemize:

- **Index arithmetic.** `pellW t ℓ = (pellPair t ((ℓ−1)/2)).2` forces
  `((2j+1)m − 1)/2 = jm + (m−1)/2` simplifications under an `Odd m`
  hypothesis at every use site. Fix: parametrize by `k` from the start
  (`m = 2k+1`, `W' k = V_k`, `ℓ = 2k+1` only at the very end). Same for
  `p = 2j+1`. This deletes a whole class of `omega`-in-exponents friction.
- **Iteration vs. recursion.** `pellPair` defined by recursion with
  `let p := pellPair t k` will fight unfolding. Define
  `pellPair t k = (step t)^[k] (1,1)` with `step` an explicit pair map;
  then the transformation formula `T^k(U,V) = (a_kU + (t+1)d_kV, td_kU + a_kV)`
  and `pellPair (k+m) = transform m (pellPair k)` are inductions on
  `Function.iterate`, and Cayley–Hamilton `T^{2m} = 2a_m·T^m − id` is
  applied to orbit points, not proved as an operator identity. Outside
  lists the transformation formula but not the `pellPair_add` glue;
  budget it.
- **ℕ/ℤ interface.** `pellW` is `ℕ`, `chebG` is `ℤ`, the quotient
  identity is in `ℤ`. Every valuation step needs: `W_m ≥ 1` (positivity
  induction), `Q ≠ 0` (from the congruence), `W_{pm} = W_m · Q.natAbs`,
  and `padicValNat.mul` with both nonvanishing side goals. None of this
  is hard; all of it is lines. The `padicValNat` API names
  (`padicValNat.mul`, `padicValNat.pow`, the `p^{v_p(n)} ≤ n` lemma,
  the `ℓ = p^a·m₀` extraction lemma) are **unverified** — Outside says
  "grep first" and that grep is a real task, not a formality. Do the
  names probe *before* check 1, in the same pass as writing segment 1,
  or check 1 becomes the names probe.

Realistic cost for §2.1–2.2 (defs, invariant, γ-pairs, quotient):
**190–280 lines**, against Outside's 130–180 for the γ part alone with
defs/invariant unbudgeted.

### 1.2 Taylor mod `p²` — correct strategy, one wrong formula

The strategy is sound and I verified the congruence
`chebG s j ≡ g_j + h_j(s+1) [ZMOD (s+1)²]` numerically. But the stated
closed form for the derivative is **wrong by a factor of 2**:

- Outside: `3h_j = (−1)^{j+1}(2j+1)j(j+1)`.
- Actual (`h = 0, 4, −20, 56, −120, …`): `3h_j = 2(−1)^{j+1}(2j+1)j(j+1)`.
  At `j = 1`: `h_1 = 4` (derivative of `4s+1`), Outside's formula gives 2.

The error is harmless to the conclusion — for `j = (p−1)/2`, `p ≥ 5`,
we need `p ∣ h_j`, and `3h_j = ±2p·j(j+1)` still gives it since
`p ∤ 3` — but an implementer who states the formula as written will
watch the induction fail and burn a check diagnosing a design typo.
**Fix the formula in the brief before implementation.** This is exactly
the class of error this audit exists to catch; note it also means
Outside's "verified symbolically" claims elsewhere deserve the same
spot-check treatment (I spot-checked the doubling coefficients via the
identity itself, which passed).

Further cost notes:

- `chebH`'s recurrence references `g_j`. Defining `chebH` by its own
  pair recursion with `g_j`'s closed form substituted means the Taylor
  induction needs `g`'s recurrence too. Cheaper: one augmented state
  `(F_j, F_{j+1}, h_j, h_{j+1})`, prove Taylor + both closed forms by
  simultaneous two-step induction. Or avoid `h` as a definition and
  carry the explicit formula as the induction statement. Either way,
  decide before writing; the naive transcription has three mutually
  referencing recursions.
- Signs `(−1)^j` everywhere (pair congruence, `g_j`, `h_j`) are a
  steady friction source. Keep everything in `ℤ` with `Int.ModEq` /
  `∣` in `ℤ` until the single conversion to `padicValNat` of `natAbs`.
  Do not split parity cases.
- The congruence actually consumed is `Q ≡ ±p [ZMOD p²]`, giving
  `p ∣ Q ∧ ¬p² ∣ Q`, hence `v_p(Q.natAbs) = 1`. The lemma converting
  that to a `padicValNat` equation needs a name probe; budget ~20 lines
  if it must be proved from `padicValNat_dvd_iff`-type API.

Realistic cost §2.3 (Taylor + `p ≥ 5` valuation + iteration over
`ℓ = p^a m₀`): **160–250 lines**. Outside lumps this into the 250–350
total; it is most of that total by itself.

### 1.3 The `p = 3` step — correct, and the expensive part is real

Verified numerically for all `t < 200` with `3 ∣ t+1`, odd `ℓ ≤ 59`:
`v_3(W_ℓ) = v_3(W_3) + v_3(ℓ/3)` when `3 ∣ ℓ`, and `W_3 ∣ W_m² − 1`
when `3 ∤ m`. The `y = 87` witness checks out exactly as advertised:
`t = 3827`, `v_3(t+1) = 1`, `W_3 = 15309 = 3^7·7`, `v_3(W_3) = 7`.
The naive bound `v_3(W_ℓ) = v_3(ℓ)` is false by 6 at `ℓ = 3`; the
base term is load-bearing, and any "simplification" that replaces
`W_3 ∣ W_m² − 1` by the cheap `W_m² ≡ 1 (mod 3)` **breaks the proof**
(it caps the difference `Q_m − W_3` at valuation `v_3(t+1)+1 = 2`
against `v_3(W_3) = 7`). Flag this in the brief as a do-not-simplify.

Cost attack: `W_3 ∣ W_m² − 1` is presented as "one extra congruence"
but formalizing it is a period-6 argument: `V_{k+1} ≡ V_k − V_{k−1}
(mod W_3)` (multiplier `4t+2 ≡ 1 mod (4t+1)`), values
`1, 0, −1, −1, 0, 1`, case split on `k mod 3`. In Lean that is a
two-step induction plus `k = 3q + r` decomposition plus base values —
**50–90 lines**, the single most underestimated lemma in the design.
Cheaper formulation worth trying first: prove `V_{k+3} ≡ −V_k [ZMOD W_3]`
by induction on `k` (needs the `V` recurrence, itself a two-step
unfolding of `pellPair`), then induct on `q` in `k = 3q + r`,
`r ∈ {0, 2}`. Still not cheap. There is no shortcut via the invariant:
mod `W_3` it gives `A_m² + 3W_m² ≡ 4`, which does not yield
`W_m² ≡ 1`.

The rest of `p = 3` is genuinely cheap: `3 ∣ m` case via
`Q_m = 4(t+1)W_m² − 3 ≡ −3 (mod 9)`; iteration formulated as
`v_3(W_{3^{a+1}m₀}) = v_3(W_3) + a` for `3 ∤ m₀`, induction on `a`
(first step carries `v_3(W_3)`, subsequent steps add exactly 1).
Realistic §2.4 total: **110–180 lines**.

One simplification Outside misses: the pair congruence
`V_k ≡ (−1)^k(2k+1) [ZMOD t+1]` (one induction on the pair, cheaper
than deriving the `V`-only recurrence) serves three consumers —
`p ∤ W_{m₀}` for `p ∤ m₀`, `3 ∣ W_m` for `3 ∣ m`, and `y ∣ ℓ` in the
assembly (since `y ∣ t+1`). Prove it once, early, in segment 1.

### 1.4 Edge cases — all survivable, hypotheses must be explicit

| Case | Status |
|---|---|
| `t = 0` | `W_ℓ = 1` identically; LTE **false** if `p ∣ t+1` is dropped (vacuous with it, since `t+1 = 1`). The hypothesis `p ∣ t+1` is load-bearing, not decorative — it must appear in every LTE statement, including any "unified" form. |
| `t = 1` | `t+1 = 2`, no odd prime divides it; vacuous. In assembly `t = u(2u+3) ≥ 5` anyway. |
| `p = 2` | Excluded, must stay excluded: `W_2` is not defined (even length), `j = (p−1)/2` is not an integer, and `2 ∣ t+1` happens (when `u` odd) so the hypothesis alone does not exclude it. Assembly is safe because `p ∣ y`, `y` odd. Every LTE statement needs `3 ≤ p` or `Odd p` explicitly. |
| `p ∣ y±1` or `p ∣ x` | Impossible for `p ∣ y` odd (`p ∣ y` and `p ∣ x = y+2` force `p ∣ 2`). No hypothesis needed; also `p ∤ t` and `p ∤ A_m` follow, though the proof doesn't need them. |
| Length 3 (`M = 3`, `r = 1`) | Not an exception: `M ≡ 1 (mod y+1)` kills it immediately for `y ≥ 3` (`y+1 ∣ 2` impossible). But `r ≥ 1` (i.e. `M ≥ 3`) must be a hypothesis — length 1 (`R_1 = 1`) breaks the Pell setup's `U = x^r ≥ x` uses and `ℓ ≥ 3`. |
| `ℓ = 1` (`k = 0`) | Excluded by `s ≥ 1`: `V_0 = 1 ≠ y^s`. Classification must not silently allow `k = 0` into the size argument (`ℓ ≤ s` would still hold, but `y ∣ ℓ` would fail). Derive `k ≥ 1` from `V_k = y^s ≥ 3`. |
| `ℓ = 3` | Base case, fine: `v_p(W_3) = 0 = v_p(3)` for `p ≥ 5`, `p ∣ t+1` (since `W_3 = 4t+1 ≡ −3 mod p`); `v_3(W_3)` is the carried base term. |
| `m = 1` in quotient | Fine: `A_1 = W_1 = 1`, `s = t`, `Q = W_p`. This is the first iteration step; do not add `1 < m` hypotheses. |
| `y = 3` (`u = 1`, `t = 5`) | Smallest case, `p = 3` route only, `s ≥ 3`. Size inequality base case `27 > 24` holds. |
| `y = 15` (both 3 and 5 divide `y`) | Either route works. **Outside's case split is overcomplicated**: it routes via "some `p ≥ 5`" vs "`y = 3^e`", and formalizing "`y = 3^e`" from "no prime factor `≥ 5`" is a factorization-support argument (30–50 lines of API hunting). Cheaper split: if `3 ∣ y`, use `p = 3` (the size argument `3^{se₃} ≤ W_3·ℓ/3` with `e₃ = v_3(y) ≥ 1` works regardless of other prime factors — I checked the inequality chain); else any prime `p ∣ y` has `p ≥ 5`. This also gives a clean fallback: if the `p = 3` segment fails, odd–odd is still proved except when `y` is a power of 3. |
| Size inequality tightness | `3^s > (2y²+2y)s/3` at maximal `y = 2s−3`: `s = 4` gives `81 > 80`. **Tight.** An induction proof must be exact, not lossy; a sloppy constant anywhere (e.g. `W_3 ≤ 2y²+2y` is already near-tight: `W_3 = 8u²+12u+1`, bound `8u²+12u+4`) breaks `s = 4`. State it division-free: `3^{s+1} > (2y²+2y)s`, induct on `s ≥ 3` after reducing to `y = 2s−3` by monotonicity. Budget the `nlinarith` step honestly (~25 lines). |

### 1.5 Direction of the valuation bound — correct, and equality is still the right statement

The assembly has `W_ℓ = y^s`, so `v_p(W_ℓ) = s·v_p(y)` is **large**;
contradiction requires an **upper** bound `v_p(W_ℓ) ≤` small. Outside
has this right ("only the upper bound is used"), and both quotient
congruences cap valuation from above (`Q ≡ ±p mod p²` gives
`v_p(Q) ≤ 1`; the bracket `1 + 4(t+1)z ≡ 1 mod 3` caps
`v_3(Q_{m₀}) ≤ v_3(W_3)` — note this cap is exactly where the bracket
congruence is used, and a lower-bound-only reading of that step would
be useless). A lower bound `v_p(W_ℓ) ≥ …` would prove nothing here;
anyone "simplifying" to `p ∣ Q` has broken the argument.

Nevertheless, **keep the equality statements**. Proving
`v_p(W_ℓ) ≤ v_p(ℓ)` by iteration still needs `padicValNat.mul`
(equality for products) to combine steps — the weakened statement
saves nothing and the equality is the reusable LTE. Similarly do not
reformulate as `¬p^{a+1} ∣ W_ℓ`: combining non-divisibility across a
product needs the same valuation multiplicativity in disguise.

### 1.6 Classification + assembly — the unbudgeted half

If Phase A includes the full odd–odd theorem, classification
(`(U,V) = pellPair t k` for every positive Pell solution) and assembly
are another **240–360 lines**, not Outside's 150–190:

- Classification needs descent positivity (`U' > 0`, the `Δ` argument).
  `gap2.lean` already proves it — inside `pell_no_exactly_one_dvd`,
  not exported. Options: refactor `gap2` to export a descent-step lemma
  (risks breaking a proved file; recheck counts against budget) or
  copy-paste ~80 lines into the new file (duplication, but safe).
  Either way it is not free, and Outside's §2.5 estimate does not
  mention it. Note the `Δ = 0` finish in `gap2` already uses the cheap
  `(t+1) ∣ 1` argument Outside proposes — reuse verbatim.
- Assembly pieces each with real cost: `M < N` (termwise sum comparison,
  ~25 lines), repunit mod `y+1` congruences (~40), growth `ℓ ≤ s`
  (~25), `y ∣ ℓ` (free given §1.3's pair congruence), Pell equation
  from repunit equality (cast/linear_combination, pattern exists in
  `gap2`, ~40), size finish both cases (~60 with the tight inequality).
- **Completeness gap**: even after Phase A, "gap-two" as a complete
  theorem still needs the parity companions Outside §1.3 lists
  (`y` even, any lengths `≥ 2`, mod 4; `y` odd, mixed length parity,
  mod 2) — ~35 lines and part of a check. `gap2.lean` does not contain
  them. Do not let the package claim "gap-two complete" without them.

### 1.7 Honest estimate

| Segment | Lines (Skeptic) | Checks |
|---|---|---|
| Defs + invariant + pair congruence + γ/quotient | 190–280 | 1 draft + repair share |
| Taylor + `p ≥ 5` valuation | 160–250 | 1 draft + repair share |
| `p = 3` (period argument + iteration) | 110–180 | 1 draft + repair share |
| **LTE total** | **460–710** | **3 drafts, ≤4 total iff repairs are small** |
| Classification + assembly + parity companions | 240–360 | 2 |
| **Full odd–odd** | **700–1070** | **5–6 realistic** |

Outside's 250–350 lines for LTE is roughly half my estimate, consistent
with the round's calibration (every landed piece ran 1.2–1.5× its line
estimate and +1 check; fencepost ran 8×). Segmentation discipline is
the only thing that makes ≤4 checks for LTE conceivable: append-and-check
per segment, never write 500 lines then check. Stop rule: if segment 1
draft has >8 error locations, the ≤4 budget is already dead — say so
and re-scope rather than burning reserve silently (the E2-C failure
mode from QUE, and fencepost's 6 checks).

Fallback deliverables, in order of value if budget runs out:
(1) quotient + Taylor + `p ≥ 5` valuation + assembly ⇒ odd–odd gap-two
except `y` a power of 3 (a real theorem, honestly labelled);
(2) LTE as named hypothesis + assembly (Le/abc discipline);
(3) quotient lemma alone as reusable infrastructure. None is a failure;
all must be labelled as what they are.

---

## 2. Phase B packaging honesty

General finding: the Lean statements themselves are mostly honest —
hypotheses are in the statements, doc comments are accurate — but
**headers are stale** (`abc2`: "NOT yet Lean-checked", false, log is
clean; `runge2`/`chunk1`/`pell1`: "scratch; coordinator sequences
checks") and several theorem **names** hide conditionality. The
misleading risk is in the manifest/headline layer, not the proofs.
Also: every log shows axioms exactly
`[propext, Classical.choice, Quot.sound]` — the manifest must state
explicitly that **standard axioms ≠ unconditional**: `AbcNat 20` and
Le enter as hypothesis arguments, so `#print axioms` cannot detect
them. A reviewer skimming axiom output will otherwise conclude these
leaves are closed. That is the single largest honesty risk in the
package.

Per piece:

- **`abc2` (conditional finiteness).** Statement discipline is good:
  `conditional_bound (h20 : AbcNat 20)`, `conditional_bound_of_abcReal`,
  doc comments say "conditional finiteness, not a classification",
  `x ≠ y` and lengths `≥ 3` explicit, `B` depends on the abc constant
  (no numeric bound — do not let any summary imply one). Risks:
  `case1_bound`/`case2_bound` names do not say "conditional" (rename
  only if a submission check is happening anyway; otherwise manifest
  labelling suffices — renaming burns a check for cosmetics);
  `AbcNat` definition must travel verbatim with the theorem, since
  `AbcNat 20` is meaningless without it and is *not* standard abc
  notation (it is the `ε = 1/20` integer-exponent form; the bridge
  `abcNat_of_abcReal` is what connects it to the standard conjecture —
  include the bridge or the hypothesis looks ad hoc). Headline must
  read "finiteness conditional on abc (`ε = 1/20`), which is open",
  never "finiteness proved". Also `case35` is proved inside `abc2`
  and again in `chunk1` — count it once in any inventory.
- **`pell1` (conditional H1).** Best-labelled piece in the package:
  `no_solution_of_le`, doc comment states Le is NOT proved, `hle`
  quantifiers are maximal for the leaf (`y ≥ 3`, `y < x`, `k ≥ 2`).
  Residual risks: headline "H1 leaf closure" must always carry
  "conditional on Le's lemma (unproved here; deep input, text not
  obtained)" — record Round 6 confirms `hle` matches the double-verified
  Le statement, so this is honest conditionality, not a stronger-than-Le
  hypothesis in disguise. The unconditional part
  (`dvd_or_dvd_succ_of_repunit_eq`) is real standalone value; list it
  separately so the piece is not read as purely conditional. Note scope:
  `y = 2` solutions excluded by hypothesis, `n ≥ 5` odd only — leaf
  form, not all of H1.
- **`h2mod5`.** **Drop from the package.** Record Round 8 (six agents
  concurring): its exclusions are subsumed by the prime-divisor package
  / already implied by `R1.H2.R1` branch hypotheses. Including it
  inflates the piece count, invites a duplication finding by reviewers
  who know the tree, and its repunit API is duplicated in
  `jacobi257`/`jacobi205` anyway. At most an appendix line "mod-5
  exclusion, subsumed, not submitted". Including known-subsumed work
  in a reduction submission is how a package loses credibility for its
  genuinely new pieces.
- **`runge2`.** Headline risk is the word "uniform": `runge_ceiling`
  is a per-`k` ceiling `x ≤ 2^{2k−1}` that **grows with `k`** — no
  bound uniform in `k`, and completeness only for `m ∈ {9, 11, 13}`
  (`case39`, `case311`, `case313`, the last a classification
  `x = 2, y = 90`, not no-solutions). Doc comments state this correctly
  ("No bound uniform in k is asserted"); the manifest must too:
  "uniform Runge ceiling + cases (3,9), (3,11), (3,13)", never
  "odd-`m` length-3 case solved". Orientation `R_{2k+1}(x) = R_3(y)`
  must be stated (letters flip vs. `pell1`). `decide +kernel` checks
  to `x ≤ 2048` are legitimate (standard axioms) but are a checker
  timeout risk on submission infrastructure — flag the kernel-computation
  ranges in the manifest so a slow check is not read as a hang/failure.
  Drop standalone `runge1`/`bench13` (subsumed by `runge2`'s first
  275 lines + `check_m13`).
- **`fencepost`.** Scope is `d ≥ 3` / `n ≥ 4`: lengths `(n, 2n−1)`,
  `n = 4, 5, 6, …`. At `n = 3` the zero-solutions form is **false**
  (`(3,5)` has the solution `x = 2, y = 5`, `chunk1.case35`). Any
  headline saying "ratio-2 family excluded" without `n ≥ 4` overstates.
  With the scope stated it is a clean infinite-family fragment;
  closes no leaf, and the manifest should say so (Round 7 record does).
- **`gap2`.** Header honestly states odd–odd NOT attempted. Until
  Phase A + parity companions land, headline is "gap-two even–even
  (odd bases, even lengths)", never "gap-two". Density-zero slice of
  H3's even leaf; closes/splits no leaf. Do not cite the unavailable
  prior Lean source (jangojangojango) — record already flags this;
  keep it out of the submission text entirely.
- **`jacobi257` / `jacobi205`.** Branch narrowing only; the CRT/Hensel
  witness proves congruence/Jacobi thinning **cannot** close H2, so any
  framing as "progress toward H2 closure" beyond density thinning is
  dishonest. Statements are in Jacobi form (`J(4y+1|257) ≠ −1` etc.),
  not discharged into `R1.H2.R1` leaf-hypothesis form — manifest must
  say the leaf-packaging step is not done. `jacobi_65537` is a free
  corollary of the generic theorem; listing it as a separate achievement
  inflates the count. `jacobi_transfer_sq` and the repunit API are
  proved independently in both files (different namespaces) — fine for
  standalone files, but an inventory counting "lemmas proved" must not
  double-count.
- **`chunk1`.** `case35` (classification) + `case37` (no solutions),
  honestly scoped finite cases. Keep; note `case35` duplication with
  `abc2` (above).

**Required labelling** (manifest table, one row per piece, no exceptions):
status ∈ {unconditional fragment, conditional on ⟨named open input⟩,
thinning only, subsumed/dropped}; exact headline statement with all
hypotheses and scope floors (`n ≥ 4`, `y ≥ 3`, `x ≠ y`, lengths `≥ 3`);
what it does **not** prove; leaf impact (for every current piece:
"closes no leaf" or "closes leaf ⟨X⟩ conditional on ⟨Y⟩"). Plus the
global note: standard axioms throughout, hypotheses enter as arguments
and are invisible to `#print axioms`. Plus stale-header cleanup
(`abc2`, `runge2`, `chunk1`, `pell1`) batched as comment-only edits
verified by diff, before submission. Each file is standalone with its
own namespace and its own `repunit` definition (identical to upstream);
the manifest should say files are not concatenated and no equivalence
to the upstream `repunit` is proved beyond definitional identity —
if the desk's leaf statements use upstream `repunit`, that interface
step is unbudgeted work, flag it now rather than at submission.

## 3. Odds and dissent

- **Phase A lands in budget:** LTE-only ≤4 checks 35–45%; full odd–odd
  ≤4 checks 15–25%; full odd–odd ≤6 checks 55–65%. My dissent from
  lab optimism is calibration-based, not mathematical: the design is
  sound, but every estimate this round has run low, Outside's LTE line
  estimate is ~half my segment-by-segment count, and the two most
  underestimated items (`W_3 ∣ W_m² − 1` period argument, classification
  glue) are precisely the ones with no pattern to copy from existing
  files. The `h_j` factor-2 error is further evidence the design was
  not checked at implementable granularity.
- **Package accepted as reduction:** 40–55% if submitted as new open
  leaves / fragments with the §2 labelling, including conditional
  leaves whose statements literally contain `AbcNat 20` / `hle`. If
  the desk requires leaf closure or leaf splitting of existing leaves,
  ~0–5%: nothing in the package closes or splits an existing leaf
  unconditionally, and presenting it as though it does would be both
  dishonest and (given the CRT witness for H2 and the Le gate for H1)
  quickly detected. Jay's reduction-submission choice is coherent only
  under the first reading; the submission text must make that reading
  explicit so reviewers judge the package against the right standard.
- **Duplicative/worthless:** `h2mod5` in the package (subsumed —
  worthless as submission content, keep in workspace as API reference);
  standalone `runge1`, `bench13`, `case35.lean` (subsumed by
  `runge2`/`chunk1`/`abc2`); `jacobi_65537` as a headline (corollary,
  near-zero marginal value); `case35` counted twice. Everything else
  earns its place as fragment, conditional, or thinning — provided it
  is labelled as exactly that and nothing more.

**Bottom line:** fix the `h_j` formula, rename the second `t`, decide
LTE-only vs. full-theorem scope and budget accordingly (4 vs. 6
checks), prove the pair congruence once early, do not simplify the
`p = 3` divisibility, use the cheap `3 ∣ y` case split, and label the
package so no reviewer can mistake a hypothesis argument for a closed
leaf. The mathematics will hold; the budget and the headlines are where
this round can still lose.
