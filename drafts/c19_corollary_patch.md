# C19 height-bound corollary — exact patch text (UNCHECKED)

Status: proposed patch only. No Lean run by the author of this draft
(agents.md: swarm agents do not run Lean; main agent checks, serialized).
Repo head inspected: `1c3418e`. All line numbers below are pre-patch.
Nothing here is proved/closed/green until the main agent records a
check log from this branch. The conditional forms stay conditional on
`hg : Global Shape.Local`; only the `hg_full` wrappers in §4 are
unconditional, and only because that file already contains `hg_proved`.

Scope: add `cutoff_19`, `log_y_lt_36_of_t_eq_19`, and the weaker
`log_y_lt_42_of_t_eq_19` corollary to the four spectral copies, plus
unconditional wrappers in `h2_spectral_hg_full.lean`. No change to
`q = 7/4`, `gain`, local fields, `primeSum_lower`, or the bridge
`curve_B` field (`h2_spectral_bridge_full.lean:2841-2843`); splitting
`curve_B` using this bound is a separate interface edit. No new
imports: every target file already imports `Mathlib.Tactic.Linarith`
and `Mathlib.Tactic.NormNum` (adapter lines 6-8, same in the copies).
Proposed Lean snippets contain no double-quote character and no
hash-commands. Axiom verification, if wanted, goes in a separate
scratch file per agents.md, not in these insertions.

## 1. Arithmetic verification (exact rationals)

Constants as defined in all four files (adapter:
`h2_spectral_adapter.lean:205,208,212`; v2: 211,214,218;
bridge_full: 206,209,213; hg_full: 208,211,215):

- `slopeLB = 73639/100000`
- `radLossUB = 34032/10000`
- `constUB = 235/100`

Master inequality (`spectral_ineq`, adapter:2697-2701), at `t = 19`,
`L = Real.log y`:

    (slopeLB - 2/3) * 19 * L
      ≤ (7/6 + radLossUB / (2*19 - 1)) * L + constUB

Exact rational coefficients (computed with Python `fractions`,
no floating point in the verification):

- `slopeLB - 2/3 = 73639/100000 - 2/3 = 20917/300000`
  (= 0.06972333...)
- LHS coefficient: `19 * 20917/300000 = 397423/300000`
  (= 1.32474333...)
- `radLossUB / 37 = (34032/10000) / 37 = 2127/23125`
  (= 0.09197837...)
- RHS coefficient: `7/6 + 2127/23125 = 174637/138750`
  (= 1.25864504...)
- Difference (the usable slope):
  `397423/300000 - 174637/138750 = 733691/11100000`
  (= 0.06609828...)
- Hence `(733691/11100000) * L ≤ 235/100`, i.e.
  `L ≤ (235/100) * (11100000/733691) = 26085000/733691`
  (= 35.55311432...).

Margins:

- `36 - 26085000/733691 = 327876/733691` (= 0.44688567...), so
  `L < 36` holds with margin; in inequality form,
  `(733691/11100000) * 36 - 235/100 = 27323/925000`
  (= 0.02953837...) `> 0`.
- `L < 42` is then immediate; margin
  `(733691/11100000) * 42 - 235/100 = 788337/1850000`
  (= 0.42612810...) `> 0`.

So the brief target `log y < 42` at `t = 19` is implied in the
stronger form `log y < 36` by the existing rounded constants.
This is a height bound inside the `Sol` slice only
(`y > 2000`, `4 ∣ y`, `y % 12 ∈ {0, 8}`, `6 ≤ t`); it does not by
itself close curve C19, whose remaining range `log y < 36` is
finite but huge and still belongs to the finite-curve side.

Note on `(c, d) = (19, 18)`: no new wiring is needed. The existing
diagonal choice `d = c - 1` in `gain` already specialises to
`(19, 18)` at `t = 19`, `v_p(y) = 1`, `p ≠ 2, 3`; the corollary
below is pure arithmetic over `spectral_ineq`.

## 2. Insertion A — `cutoff_19` (all four files)

Anchor: immediately after the closing `linarith` of `cutoff_22`,
before the blank line and the section-5 header
(`/-! ## 5. Labelled adapter obligations`).

| file | `cutoff_22` spans | insert after line | section-5 header at |
|---|---|---|---|
| `h2_spectral_adapter.lean` | 260-291 | 291 | 293 |
| `h2_spectral_adapter_v2.lean` | 266-297 | 297 | 299 |
| `h2_spectral_bridge_full.lean` | 261-292 | 292 | 294 |
| `h2_spectral_hg_full.lean` | 263-294 | 294 | 296 |

Exact text to insert (preceded by one blank line, followed by the
existing blank line before the section-5 header):

```lean
/-- Pure-arithmetic cutoff at `t = 19`: the master inequality
forces `L < 36`. Exact coefficients: LHS `397423/300000`,
RHS `174637/138750`, difference `733691/11100000`, so
`L ≤ 26085000/733691 = 35.5531... < 36`. -/
private theorem cutoff_19 {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB) :
    L < 36 := by
  have h' : (733691 / 11100000 : ℝ) * L ≤ 235 / 100 := by
    have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB)
        = (733691 / 11100000 : ℝ) * L - 235 / 100 := by
      unfold slopeLB radLossUB constUB
      ring
    linarith
  linarith
```

Proof-shape notes for the checker:

- `heq` is an identity of rational-coefficient linear forms in `L`;
  after unfolding the three constants every denominator is a numeral
  (`2 * 19 - 1 = 37`), so `ring` should normalise it. If `ring`
  leaves a residue in this Mathlib pin, the fallback is
  `norm_num [slopeLB, radLossUB, constUB]` followed by `ring`,
  or `ring_nf` then `norm_num`; do not change the statement.
- Both `linarith` steps are linear arithmetic with rational numeral
  coefficients: `h` plus `heq` gives `h'`, and `h'` with the positive
  coefficient `733691/11100000` gives `L < 36` (margin
  `27323/925000` at `L = 36`, §1). No sign hypothesis on `L` is
  needed, unlike `cutoff_22`/`cutoff_23`, because `t` is fixed and
  no coefficient comparison is multiplied through by `L`.
- Name collision check: no `cutoff_19`, `log_y_lt_36`, or
  `log_y_lt_42` anywhere in repo `.lean` files at `1c3418e`.

## 3. Insertion B — conditional corollaries (all four files)

Anchor: immediately after the body of `t_le_21`, before the blank
line and the existing axiom-print block. Apply after Insertion A;
anchors below are pre-patch line numbers, so match on the
`t_le_21` body text, not absolute lines, if A is already applied.

| file | `t_le_21` spans | insert after line |
|---|---|---|
| `h2_spectral_adapter.lean` | 2713-2715 | 2715 |
| `h2_spectral_adapter_v2.lean` | 2746-2748 | 2748 |
| `h2_spectral_bridge_full.lean` | 2714-2716 | 2716 |
| `h2_spectral_hg_full.lean` | 2716-2718 | 2718 |

Exact text to insert (preceded by one blank line):

```lean
/-- Height bound on curve C19, conditional only on
`hg : Global Shape.Local`: a `Sol` with `t = 19` has
`log y < 36` (in fact `log y ≤ 26085000/733691`). -/
theorem log_y_lt_36_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 36 := by
  have h := spectral_ineq hg s
  have htR : (s.t : ℝ) = 19 := by
    rw [ht]
    norm_num
  rw [htR] at h
  exact cutoff_19 h

/-- Weaker form matching the brief target: `t = 19` forces
`log y < 42`, conditional only on `hg : Global Shape.Local`.
Equivalently, no `Sol` with `t = 19` has `42 ≤ log y`. -/
theorem log_y_lt_42_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 42 := by
  have h36 := log_y_lt_36_of_t_eq_19 hg s ht
  linarith
```

Cast handling (the delicate point):

- `spectral_ineq` (adapter:2697-2701, same shape in all copies)
  states the inequality with `(s.t : ℝ)`, the `Nat.cast` of `s.t`,
  in both places. Rewriting with `ht : s.t = 19` directly would
  produce `((19 : ℕ) : ℝ)` and then need cast normalisation before
  `cutoff_19` (stated with the real numeral `(19 : ℝ)`) applies.
- Instead `htR : (s.t : ℝ) = 19` is proved first: `rw [ht]` turns
  the goal into `((19 : ℕ) : ℝ) = 19`, closed by `norm_num`
  (Nat.cast of a numeral). Then `rw [htR] at h` rewrites exactly
  the two `(s.t : ℝ)` occurrences in `h` to the real numeral `19`,
  leaving `Real.log s.y` untouched, so `h` matches the hypothesis
  of `cutoff_19` syntactically and `exact cutoff_19 h` applies
  with `L := Real.log s.y`.
- Fully qualified names after insertion:
  `GoormaghtighH2Spectral.log_y_lt_36_of_t_eq_19` and
  `GoormaghtighH2Spectral.log_y_lt_42_of_t_eq_19`
  (`cutoff_19` is private to the namespace, like
  `cutoff_22`/`cutoff_23`).

## 4. Insertion C — unconditional wrappers (`hg_full` only)

File: `h2_spectral_hg_full.lean` only. Anchor: after
`t_le_21_unconditional` (lines 2754-2755), before the existing
axiom-print lines 2756-2757. Context already in file:
namespace closed at 2746, `open GoormaghtighH2Spectral` at 2749,
`hg_proved : Global Shape.Local` at 2750-2751, so `Sol` and the
conditional corollaries from Insertion B resolve unqualified,
exactly as `t_le_22 hg_proved s` does at line 2753.

Exact text to insert:

```lean
theorem log_y_lt_36_of_t_eq_19_unconditional (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 36 :=
  log_y_lt_36_of_t_eq_19 hg_proved s ht
theorem log_y_lt_42_of_t_eq_19_unconditional (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 42 :=
  log_y_lt_42_of_t_eq_19 hg_proved s ht
```

These are root-level names (outside the namespace), matching
`t_le_22_unconditional`/`t_le_21_unconditional`. They inherit
whatever axiom status `hg_proved` has in the recorded check log
(`h2_spectral_hg_check.log`: standard axioms only, per STATUS.md);
that status must be re-confirmed by the main agent check after
this patch, not assumed from this draft.

## 5. Application order and check plan (main agent)

1. Apply Insertion A, then B, to each of the four files; then
   Insertion C to `h2_spectral_hg_full.lean`. Keep the four copies
   in sync: editing only the adapter would leave the unconditional
   (`hg_full`) and dispatch (`bridge_full`) copies without the
   bound (four-copy drift risk).
2. Serialized Lean checks, one at a time, pins Lean v4.34.1 /
   Mathlib `d13f23b7` / OAI `d8a83e95f278`: adapter first (smallest
   closure), then v2, bridge_full, hg_full. Record command, exit
   code, and log path per agents.md; verify axioms for
   `log_y_lt_36_of_t_eq_19`, `log_y_lt_42_of_t_eq_19`, and the two
   unconditional wrappers from a separate scratch file.
3. Only after a green log: update STATUS.md/plan.md/README.md
   (C19 height bound `log y < 36` inside the Sol slice; finite-curve
   remainder unchanged in kind), and correct any standing brief
   claim of `42`/`39.44` as superseded by the stronger bound.
   Until then this file is the record and the claim is UNCHECKED.
4. Nothing pushed or submitted without Jason approval.

## 6. What this patch does not do

- Does not close C19: `log y < 36` still leaves `y` up to about
  `4.3e15` for the Coleman/Selmer finite-curve work; off-slice
  closures (`y ≤ 2000`, `y ≡ 2 (mod 4)`, small `t`) live in other
  files and are untouched.
- Does not use `q = 1.737`: `q` is hardcoded as `7/4` throughout
  `gain`, `overhead`, the local fields, and the rounded constants;
  changing it would require re-deriving `slopeLB`/`radLossUB`/
  `constUB` for a gain of about `0.2` in `L`, and the brief value
  `39.44` is weaker than the `35.56` already available at `q = 7/4`.
- Does not split bridge `curve_B`
  (`h2_spectral_bridge_full.lean:2841-2843`): after this patch the
  `t = 19` part of `curve_B` only needs `log y < 36` covered on the
  finite-curve side, but changing the `BridgeInputs` interface is a
  separate, separately checked edit.
