# swarm79 9/10 — Yuan R1.H1 Y0 repunit defeq check spec

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/dispatch
run for this sheet. Parent: `drafts/swarm78_yuan_r1h1_outline.md` §3
row Y0 (`repunit_eq_upstream`, S, "defeq/copy check owed, do not assume").
R1.H1 unproved-hypothesis list unchanged: {Y7 Le lemma, Y6 y=2
unverified}. This sheet discharges nothing; it specs the check so the
serialized main-only Lean slot spends one run on it, not a search.

## 0. Question

`pell1.lean` proves the Pell half (Y2–Y4) about a **local**
`GoormaghtighPell.repunit`. The R1.H1 target (`lab/tree/R1.lean:26-29`)
is stated about **upstream** `Goormaghtigh.repunit`
(`import FormalConjectures.Wikipedia.Goormaghtigh`, R1.lean:1).
Y0 asks: are the two the same function, definitionally (`rfl`) or
only propositionally, and what is the cheapest sound wiring into
Y11 assembly?

## 1. Local def (verbatim, `pell1.lean:21-23`)

```lean
namespace GoormaghtighPell

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i
```

Header comment (pell1.lean:19) already claims "repunit defined
locally as upstream" — an assertion, not evidence; Y0 is its check.
Argument order: base first, digits second (`repunit x 3`,
`repunit y (2*k+1)` throughout Y3/Y4).

## 2. Upstream def: not in repo, but its unfolding is pinned in-tree

The upstream body itself is **not vendored** in this repo: no
`FormalConjectures/` or `OMAReductions/` source, no `.lake/packages`
copy found; every local `def repunit` in-tree is a scratch copy
(abc2.lean:195, badprime.lean:23, bgk*.lean, chunk1.lean:19, …),
all with the identical body `∑ i ∈ Finset.range digits, base ^ i`.
So the exact upstream text cannot be quoted from repo sources —
do not fabricate it. What in-tree code *does* pin down, because
these files contain **no local repunit def** and unfold the
upstream one directly:

- `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`:
  `open Goormaghtigh` (:86), then `unfold repunit; rw
  [Finset.sum_range_succ]` (:88-90, `repunit_succ`), `unfold
  repunit; rw [Finset.sum_range_add, Finset.mul_sum]` (:93-94),
  `simp [repunit]` at zero cases (:108, :126). ⇒ upstream unfolds
  to a `Finset.range` sum to which `sum_range_succ`/`sum_range_add`
  apply syntactically.
- `lab/tree/R1.H2.R2.lean:26-36`: `simp [Goormaghtigh.repunit,
  Finset.sum_range_succ]` proves `repunit x 3 = x^2+x+1`;
  `simp only [Goormaghtigh.repunit, Finset.sum_range_succ',
  pow_zero, pow_succ', ← Finset.mul_sum, add_comm]` proves
  `repunit y (k+1) = 1 + y * repunit y k`. ⇒ summand is `y^i`
  (pow_zero/pow_succ' fire), index from 0.
- `lab/tree/R1.H2.R2.lean:38-47` (`repunit_strictMono_len`):
  `simp only [Goormaghtigh.repunit]` then `omega` against
  `∑ i ∈ Finset.range n \ Finset.range m, y^i` facts. ⇒ body is
  that sum, not e.g. `(y^n - 1)/(y - 1)` or a recursive def —
  either would block all three unfoldings above.
- Argument order upstream is also base-then-digits
  (`Goormaghtigh.repunit x 3`, R1.lean:28), matching pell1.

**Verdict (expected, not yet checked): defeq.** Both sides unfold
to `∑ i ∈ Finset.range digits, base ^ i` with the same argument
order; the only ways `rfl` could still fail are cosmetic-but-real
body differences invisible to the unfoldings above (e.g. summand
written `base ^ i` vs `HPow.hPow base i` elaborating differently —
no; or `∑ i ∈ Finset.range digits, …` vs `Finset.sum
(Finset.range digits) fun i => …` — same term). Binder names are
irrelevant to defeq. Probability of surprise is low but the check
is one line; run it, don't assume it (swarm78 instruction).

## 3. Check spec (one serialized main-only Lean run, scratch file)

Preferred wiring is **option A — delete the local def, port pell1
onto upstream directly** — which makes Y0 vacuous rather than
proved: in the Y11 assembly file, import upstream, drop
`def repunit`, and change the three unfold sites
(`simp only [repunit, …]` pell1.lean:130, `simp only [repunit]`
:135) to `simp only [Goormaghtigh.repunit, …]`. R3/R1.H2.R2 prove
those simp sets work on upstream. No bridge lemma, no duplicate-def
trap (cf. W1 snippet's duplicate-`RawSol` warning,
`drafts/w1_checka_snippet.lean:52-58` — same failure class).

If assembly instead keeps pell1 as an imported/copied block with
its local def (option B), Y0 is exactly this scratch check:

```lean
import FormalConjectures.Wikipedia.Goormaghtigh
-- plus pell1.lean contents, or: import of wherever pell1 lands

theorem repunit_eq_upstream (b d : ℕ) :
    GoormaghtighPell.repunit b d = Goormaghtigh.repunit b d := rfl

#print axioms repunit_eq_upstream
```

Acceptance: EXIT:0, axioms ⊆ {propext, Classical.choice,
Quot.sound} (expect: none), log + sha recorded, `#print` line
scratch-only (never in submission file; same rule as
pell1.lean:182-184). Imports specific only; if
`FormalConjectures.Wikipedia.Goormaghtigh` is not importable in
the LTS single-file shape, that is itself the finding — fall back
to option A inside whatever file shape Y12 fixes, and record the
import failure verbatim. Do not retry variants in the same slot:
one run, report, re-spec.

## 4. Proof sketch if `rfl` fails (propositional fallback, S)

Then bodies differ cosmetically; prove by induction on digits,
using the pinned unfoldings on both sides:

```lean
theorem repunit_eq_upstream (b d : ℕ) :
    GoormaghtighPell.repunit b d = Goormaghtigh.repunit b d := by
  induction d with
  | zero => simp [GoormaghtighPell.repunit, Goormaghtigh.repunit]
  | succ d ih =>
    simp only [GoormaghtighPell.repunit, Goormaghtigh.repunit,
      Finset.sum_range_succ]
    -- goal: (∑ i ∈ range d, b^i) + b^d = (∑ i ∈ range d, b^i) + b^d
    -- if ih is needed because the sums are not syntactically equal,
    -- rewrite with ih first; exact shape depends on the failure.
```

Even cheaper first retry before induction: `fun b d => by
simp [GoormaghtighPell.repunit, Goormaghtigh.repunit]` — if both
unfold to the same sum, simp closes it definitionally-up-to-simp.
Only if that fails is there a real divergence (different summand
or index set), which would be a material finding: Y2–Y4 would
then be about a different function than R1.H1, and swarm78's
"conditional Pell half landed" quote must be retracted until
re-proved. Escalate, don't patch around it.

## 5. Where Y0 is consumed

- **Y3/Y4** (`dvd_or_dvd_succ_of_repunit_eq`, `no_solution_of_le`):
  hypothesis `heq : repunit x 3 = repunit y (2*k+1)` must accept
  the upstream equation from H1's dispatch. Option A: free.
  Option B: `rw [repunit_eq_upstream] at heq` (two rewrites, or
  `simp only [repunit_eq_upstream] at heq`).
- **Y7 Le lemma**: statement must be written with whichever
  repunit Y4 consumes — fix Y0 option before Y5 audit pins the
  `hle` shape, or the audit transcribes against the wrong def.
- **Y6 y=2 / Y1 `repunit_three`**: conclusion values 31/8191 are
  about `Goormaghtigh.repunit x 3`; R1.H2.R2.lean:26 already has
  upstream `repunit_three`, copy that rather than porting pell1's
  inline `h3`.
- **Y11 assembly**: conclusion `… = 31 ∨ … = 8191` needs no Y0
  once heq is converted; Y0 never appears in the final statement.

## 6. Failure modes / do-nots

- Do not state Y0 as proved from §2's evidence: unfoldings pin
  the body up to defeq-invisible cosmetics, which is exactly
  what `rfl` decides. Until the §3 run: "expected defeq".
- Do not keep both defs and rely on defeq silently at use sites
  (`exact heq` typechecking by unification): it works until a
  `simp only [repunit]` or instance search picks the wrong one;
  option A or an explicit named bridge, nothing implicit.
- Do not import pell1 wholesale into the LTS file to get Y0:
  pell1 is scratch (repo root, `#print axioms` lines, 12 Mathlib
  imports to prune per Y12); copy declarations, per W1 precedent.

## Friction footer
- Friction: upstream def not vendored, so "defined locally as
  upstream" (pell1.lean:19) was unverifiable from repo text and
  sat as an unexamined assumption across swarm78; every scratch
  file re-defines repunit identically, which reads as confirmation
  but is only copying.
- Rule: any "as upstream" claim in a header must cite either the
  upstream body verbatim or the in-tree file that unfolds upstream
  directly (here R3:88-90, R1.H2.R2:26-36); otherwise it is logged
  as an owed Y-row, never as fact.
- Measure: Y0 closes only with the §3 run's EXIT:0 + log, or an
  option-A port whose check passes; next R1.H1 sheet quotes Y0
  with that status pair or not at all.
- This sheet: skeleton written first, then filled; no Lean/git/
  heavy CAS/dispatch; upstream body not quoted because not in repo.
