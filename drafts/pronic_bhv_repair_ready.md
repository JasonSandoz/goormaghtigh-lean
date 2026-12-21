# BHV `Q ≠ 0` repair — Lean-ready sheet (queue step 3)

Date: 2026-12-19. H2 swarm 9/10. Spec only: no Lean run, no git,
no heavy CAS by author. Source: `drafts/pronic_queue_next.md`
step 3; exact hunks/consumers/check order in
`drafts/bhv_q_repair_patch.md`; audit in
`drafts/bhv_pronic_audit.md` §0.1, §2. All identifiers and line
numbers below grep/read-verified this session against the live
files. This sheet is the apply-ready form; it does not supersede
the patch doc's doc-update list (§5 there).

Claim discipline (unchanged by this repair): the pronic route
does **not** consume BHV, before or after repair. Sequence kill
is unconditional (`h2_pronic_universal_non_wieferich`,
`h2_pronic_universal.lean:391`). Never label `pronic_large_t`
"BHV-conditional" / "closed modulo BHV". This repair exists so
the labelled hypothesis left standing in the repo is true, not
because anything downstream needs it.

## 1. The defect, counterexample pinned

Current statement, `h2_pronic_complete_bhv.lean:208-214`
(namespace `GoormaghtighH2PronicCompleteBHV`, `:35`):

```lean
structure BHVOddLehmerHyp : Prop where
  odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
    IsCoprime R Q →
    R - 4 * Q < 0 →
    (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
    15 ≤ ℓ →
    lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

with `lehmerOddSeq` at `:46-50`
(`lehmerOddSeq R Q 0 = 1`, `lehmerOddSeq R Q 1 = R - Q`,
`lehmerOddSeq R Q (n+2) = (R - 2*Q) * lehmerOddSeq R Q (n+1)
- Q^2 * lehmerOddSeq R Q n`).

**Counterexample `(R, Q, ℓ) = (-1, 0, 15)`** — every hypothesis
holds, conclusion fails:

| Hypothesis | At `(-1, 0, 15)` |
|---|---|
| `IsCoprime (-1) 0` | ✓ (`gcd(-1,0) = 1`) |
| `R - 4 * Q < 0` | `-1 < 0` ✓ |
| `R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2*Q ∧ R ≠ 3*Q ∧ R ≠ 4*Q` | all five are `-1 ≠ 0` ✓ |
| `15 ≤ ℓ` | `15 ≤ 15` ✓ |
| Conclusion | `lehmerOddSeq (-1) 0 15 = -1`, so `≠ -1` **fails** ✗ |

Recurrence at `Q = 0` collapses to `lehmerOddSeq (-1) 0 ℓ = (-1)^ℓ`
(`L_0 = 1`, `L_1 = -1`, step multiplies by `R - 2Q = -1`);
recomputed this session (small Python): values at `ℓ = 0..16`
are `1, -1, 1, -1, …, 1, -1, 1`, so `ℓ = 15` gives `-1`.
Same counterexample recorded at `dead_end.md:8`; the earlier
repair added the `R ≠ c·Q` exclusions but not `Q ≠ 0`, so it
never repaired it. BHV Thm 1.4 requires `αβ = Q ≠ 0` (Lehmer
pair: `(α+β)^2`, `αβ` nonzero coprime); with `Q ≠ 0` added, the
hypothesis is an honest corollary of BHV (audit §2) — still
labelled published, not formalized.

Optional pre-repair scratch pin (main agent only, scratch file,
never in an LTS-bound file; unverified by author — if `decide`
does not reduce the pattern-matching definition, use
`by norm_num [lehmerOddSeq]` / explicit unfolding instead, and
drop the pin rather than fighting it):

```lean
-- scratch only, BEFORE applying §2; must FAIL to typecheck after
example : lehmerOddSeq (-1) 0 15 = -1 := by decide
```

## 2. Exact replacement blocks (2 hunks, 1 source file)

### Hunk A — docstring + structure, `h2_pronic_complete_bhv.lean:204-214`

Replace the docstring sentence and insert one hypothesis line.
Full replacement block:

```lean
/-- Explicitly labelled hypothesis for **Bilu–Hanrot–Voutier (2001, Theorem 1.4)** on odd-index
    Lehmer sequences: every coprime, negative-discriminant, non-degenerate Lehmer pair `(R, Q)`
    with `Q ≠ 0` satisfies `|L_{2ℓ+1}(√R, Q)| > 1` (i.e. `L_{2ℓ+1} ≠ ±1`) for every `ℓ ≥ 15`
    (`2ℓ + 1 ≥ 31`). The `Q ≠ 0` hypothesis is essential: without it the statement is false at
    `(R, Q, ℓ) = (-1, 0, 15)`, where `lehmerOddSeq (-1) 0 15 = -1`. -/
structure BHVOddLehmerHyp : Prop where
  odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
    IsCoprime R Q →
    Q ≠ 0 →
    R - 4 * Q < 0 →
    (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
    15 ≤ ℓ →
    lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

Placement: immediately after `IsCoprime R Q`, mirroring BHV's
"nonzero coprime" phrasing, before the `R ≠ c·Q` exclusions
whose root-of-unity justification needs `Q ≠ 0` to state the
ratio `R/Q`. Diff vs current: docstring wording + one inserted
line `Q ≠ 0 →`. Nothing else in the structure changes; field
name `odd_ne_pm_one` and structure name `BHVOddLehmerHyp` are
unchanged, so no consumer statement changes.

### Hunk B — sole call site, `h2_pronic_complete_bhv.lean:231-232`

Current (inside `h2_pronic_complete_all_k`, `:219`; `hy2 : 2 ≤ y`
in scope from `:225-230`):

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Patched (one inserted argument after coprimality, matching
Hunk A order):

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Here `Q = y ^ 2` with `2 ≤ y`, so `Q ≥ 4 ≠ 0`; no consumer
breaks. `pronic_lehmer_coprime` (`:68`), `pronic_lehmer_disc_neg`
(`:75`), `pronic_lehmer_nondeg` (`:82`) are untouched.
`h2_pronic_le_14_unconditional` (`:181`) and the `ℓ ≤ 14`
branch do not touch the hypothesis. `h2_pronic_quadElt_complete_all_k`
(`:247`, delegates at `:260`) is unchanged.

Consumers are exactly these (grep-verified this session across
`*.lean`): the call site above, the two closure theorems in the
same file, the `#print axioms` block (`:264-271`), and the
concatenated check copy (§3). No external Lean consumer; the
only external reference is a comment at
`h2_assembly_restatement.lean:46-49`.

## 3. Concatenated check copy — same two hunks, second home

`h2_pronic_complete_bhv_check.lean` contains a second copy:
structure at `:5615-5621`, call site at `:5638` (inside its
`h2_pronic_complete_all_k` at `:5626`), QuadElt form at `:5654`,
`#print axioms` at `:5675-5676`. Patching only the source leaves
the false hypothesis standing in a file named "check".
Preference order (patch doc §3): regenerate the concatenation
from the patched source if the process is reproducible;
otherwise apply Hunks A+B verbatim at `:5615-5621` and `:5638`
and note the hand-patch in the new check log header. Do not edit
old logs; `h2_pronic_complete_bhv_check4.log` is the only
pre-repair log with standard axioms (logs 1–3 contain
`sorryAx`, never cite them), and the new log supersedes it.

## 4. Imports — minimal, no additions

Current imports, `h2_pronic_complete_bhv.lean:1-8`, unchanged:

```lean
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.List.Basic
import Mathlib.RingTheory.Coprime.Basic
import h2_pronic_universal
```

The repair needs **no new import**: `Q ≠ 0` is core syntax, and
`pow_ne_zero` is used elsewhere in the repo at this Mathlib pin
(e.g. `badprime.lean:135`, `pow_ne_zero 2 hp0`). Author did not
verify `pow_ne_zero` resolves through this file's import closure
specifically (no Lean run). Pre-registered fallback if Hunk B
fails to elaborate on that name only: replace
`(pow_ne_zero 2 (by omega : y ≠ 0))` with
`(by intro h; exact absurd (pow_eq_zero h) (by omega : y ≠ 0))`
— and if that name also fails, stop and report rather than
adding imports wholesale (minimal-imports rule: import only what
is needed, never wholesale; a single targeted module import is
the most that may be added, named in the check log).

## 5. Check (main agent, serialized, one Lean at a time)

Pre-flight per `agents.md`: quiesce swarm, confirm no other
Lean/heavy CAS job running. Route 1 (preferred, matches existing
evidence — no root `.olean`s, source imports `h2_pronic_universal`
at `:8`):

```bash
cd ~/workspace/goormaghtigh-lean
# apply Hunks A+B to h2_pronic_complete_bhv.lean;
# regenerate or hand-patch h2_pronic_complete_bhv_check.lean (§3)
./h2_check.sh h2_pronic_complete_bhv_check.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_qrepair.log
```

Acceptance, all read off the new log:

1. `EXIT:0`.
2. `#print axioms` for `h2_pronic_complete_all_k` and
   `h2_pronic_quadElt_complete_all_k` shows only
   `[propext, Classical.choice, Quot.sound]` — no `sorryAx`.
3. Diff introduces no `sorry`/`admit`/`axiom`/`native_decide`
   tokens (grep the diff; `#print axioms` lines `:264-271` are
   pre-existing and stay out of any submission file).

Failure diagnosis pre-registered: Hunk B elaboration failure =
`pow_ne_zero` name/shape (§4 fallback), not the hypothesis
change, which is a pure strengthening of a labelled field with
one call site. Unrelated name failures on Route 1 = concatenation
drifted from source; regenerate, don't patch around it.

## 6. What the check proves / does not prove

Proves (on `EXIT:0` + standard axioms):

- `BHVOddLehmerHyp` as now stated is the hypothesis actually
  consumed by `h2_pronic_complete_all_k` and
  `h2_pronic_quadElt_complete_all_k`, with `Q = y^2 ≠ 0`
  discharged at the sole call site from `hy2 : 2 ≤ y`.
- The implication "labelled BHV hypothesis ⇒ pronic sequence /
  QuadElt closure for all `k ≥ 1`, `ℓ ≥ 1`" still elaborates
  with standard axioms only, now conditional on a **true**
  statement (honest corollary of BHV Thm 1.4, audit §2) instead
  of a false one.
- The `ℓ ≤ 14` unconditional part
  (`h2_pronic_le_14_unconditional`) is untouched.

Does **not** prove:

- BHV itself. `BHVOddLehmerHyp` remains a labelled published
  hypothesis (OPEN-PUBLISHED, OBLIGATIONS row 24); nothing here
  instantiates it, and formalizing BHV stays infeasible
  (`dead_end.md:8`).
- `pronic_large_t`. That needs the solution→sequence bridge
  (audit §4.4) and then closes **unconditionally** via
  `h2_pronic_universal_non_wieferich` for the 19 bases; BHV is
  not consumed even after repair. Repaired BHV matters only if
  pronic `y > 2000` beyond finite-curve leaves is ever needed.
- Anything about the assembly wiring, orientation dispatch, or
  even-`t` routing (queue step 8) — no file outside
  `h2_pronic_complete_bhv.lean` (+ its `_check` copy) changes.
- That the old logs describe the new statement: logs 1–4 are
  pre-repair evidence; only the new log (§5) may be cited for
  the repaired hypothesis.

Doc updates same turn the check lands: patch doc §5 list
(`OBLIGATIONS.md:52` row 24, `dead_end.md:8` resolution note,
`plan.md:24-25` / `README.md:118` wording, `STATUS.md` BHV
mentions, `h2_zones_readme.md` log citation) — do not fold the
`pronic_large_t` "BHV-conditional" comment fix into this patch;
that is the bridge task. Nothing committed/pushed/submitted
without Jason approval; leave uncommitted until both walls
finish.

## Friction footer

- Trouble: this repair already existed in near-final form in
  `drafts/bhv_q_repair_patch.md`, so the queue step risked
  producing a third overlapping sheet (queue → patch → ready)
  that can drift. Mitigation applied here: this file carries
  only the apply-ready blocks + proves/doesn't-prove, and points
  to the patch doc for consumers/doc-updates instead of
  restating them. Rule: when a queue step's spec already exists,
  the swarm brief should say "verify + condense to ready sheet"
  explicitly, and the ready sheet must name which doc stays
  authoritative for what.
- Trouble: `pow_ne_zero` availability through this file's exact
  import closure could not be verified without a Lean run
  (forbidden to author), and the patch doc's `positivity`
  fallback would need an unimported tactic module. Rule:
  repair sheets pre-register a no-new-import fallback term and a
  stop-and-report condition, so the serialized check slot is
  never spent improvising imports.
- Guessed: optional scratch `decide` pin in §1 reduces
  `lehmerOddSeq` (pattern-matching def) in kernel; marked
  unverified with fallbacks, droppable without loss.
