# Stoll cond2 vacuity screen — all curves

Date: 2026-12-19. H2 swarm 2/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Uncommitted until walls finished.

Inputs: `drafts/stoll_cond2_c7_design.md` §2/§4 (criterion),
`drafts/stoll_cond2_c13_design.md` §0, RESULT + `sigmaFast` lines
in `drafts/pari_20261219_*_selmer_fast*.log` (final run per curve),
`drafts/c7_selmer_export.json` `stollSigma` block (only Selmer JSON
emitted so far), `drafts/status_2150.md` (certify/GRH state).

## 0. Headline

**Exactly one curve passes the vacuity screen: C7. Every other
curve with landed Selmer data needs the real cond2 halving
computation (or a Route B reroute); no halving work is deleted
beyond C7.** This is not a near-miss: `kerSigmaDim = 0` on every
curve, so `rank σ = s = kerDim ≥ 2` everywhere except C7, and
`|im σ| = 2^s ≥ 4 > 2 = |π₂(Γ)|`. The screen's value is negative
but decisive — it kills any hope of staffing cond2 as a formality
and prices the halving queue in §3.

## 1. Criterion (from C7 design §4, restated exactly)

Cond2 is `q(i(X) + Γ) ∩ im σ ⊆ π₂(Γ)`, `Γ = ⟨D0⟩`,
`π₂(Γ) = {0, σ(d0)}`. It is vacuous — true for any uncomputed
`q`-set — iff `im σ ⊆ π₂(Γ)`, i.e. iff

- `rank σ = 0` (then `im σ = {0}`), or
- `rank σ = s − kerSigmaDim = 1` with `sigmaD0 ≠ 0`
  (then `im σ = {0, sigmaD0} = π₂(Γ)`),

where `s = kerDim` is the (fake) Selmer dimension σ is computed
on. Justification tag when it holds: `im_eq_pi2Gamma`, q not
computed, S1b not applicable. When it fails, cond2 needs
`Y = q(i(X) + Γ)` computed by halving, tag `q_computed`, and the
check is that the `2^s − 2` elements of `im σ ∖ {0, σ(d0)}` are
absent from `Y`.

`sigmaD0 ≠ 0` clause: on every curve below `kerSigmaDim = 0`
(σ injective on the computed Selmer basis) and `d0 ≠ 0` in that
basis (`g0ok = 1` in every RESULT line), so `sigmaD0 ≠ 0` follows
by injectivity. Direct quotation exists only for C7
(`sigmaD0 = e₁₁`, JSON-verified); for the other curves this is an
inference from the log lines, to be replaced by the exported
vector when their Selmer JSONs are emitted (still owed — halving
must not precede the JSON it has to match, per C13 design §0).

## 2. Screen table (landed data, final run per curve)

All rows: `cond1 = 1`, `g0ok = 1`, `kerSigmaDim = 0`,
`sigma_rank = (2t+1)/(2t+1)` (augmented pairing rank — not
`rank σ`; do not confuse the two, see friction footer).
Hence `rank σ = s` in every row.

| curve | branch | s=kerDim | rank σ | \|im σ\| | extra elems to exclude from Y | isoUsed | GRH | vacuous? |
|---|---|---|---|---|---|---|---|---|
| C7  | B | 1 | 1 | 2 | 0 | 0 | no (certify=1) | **YES** `im_eq_pi2Gamma` |
| C13 | B | 2 | 2 | 4 | 2 | 0 | yes | no — first real gate |
| C19 (=t19) | B/A | 6 | 6 | 64 | 62 | 1 | yes | no |
| t6  | A | 3 | 3 | 8 | 6 | 0 | no (certify=1) | no |
| t8  | A | 3 | 3 | 8 | 6 | 0 | no (certify=1) | no |
| t9  | A | 4 | 4 | 16 | 14 | 0 | yes | no |
| t10 | A | 2 | 2 | 4 | 2 | 0 | yes | no |
| t11 | A | 4 | 4 | 16 | 14 | 0 | yes | no |
| t12 | A | 7 | 7 | 128 | 126 | 0 | yes | no |
| t14 | A | 6 | 6 | 64 | 62 | 0 | yes | no |
| t15 | A | 5 | 5 | 32 | 30 | 0 | yes | no |
| t16 | A | 3 | 3 | 8 | 6 | 2 | yes | no |
| t17 | A | 5 | 5 | 32 | 30 | 2 | yes | no |
| t18 | A | 11 | 11 | 2048 | 2046 | 0 | yes | no |

Source logs: `c7_selmer_fast16`, `c13_selmer_fast3`,
`c19_selmer_fast3`, `t6_selmer_fast2`, `t8/t10/t11/t12/t14/t15/
t16/t17/t18_selmer_fast1`, `t9_selmer_fast2` (all
`drafts/pari_20261219_*.log`). t20/t21/t22 need no row: closed by
height+finite / eliminated, no Selmer/cond2 owed. Small-t
{3,4,5} have no landed Selmer data and are not screened here;
screen them when their exports land (criterion is free).

Robustness of the "no" verdicts:

- **Iso rows (C19, t16, t17) cannot rescue vacuity.** Dropping
  iso-completion rows only enlarges the kernel
  (`kerDimUpper` 7/5/7 vs computed 6/3/5), so true `s` is at
  least the table value, never 1. If the enlarged Selmer basis
  had `rank σ = 1` anyway, the extra basis classes would lie in
  `ker σ ∖ ⟨d0⟩` and cond1 would fail instead — either way
  cond2-by-vacuity is unavailable; the curve needs halving on a
  true-row basis or a cond1 repair. (Iso replacement is still
  not critical-path for the kerDim thresholds; it is a
  prerequisite only for trusting the exact `im σ` halving must
  exclude, per `coleman_true_ann_plan.md`.)
- **GRH ambient defect cannot rescue vacuity either**, by the
  same argument: a larger true ambient/Selmer only raises `s`
  or breaks cond1. Vacuity would need `s` to *shrink* to 1,
  which no pending correction does. Conversely C7's "yes" is
  unconditional (certify=1, isoUsed=0), so the one vacuous
  verdict is also the one that cannot be revoked by GRH/iso
  bookkeeping. t6/t8 "no" verdicts are likewise unconditional.
- **t15 norm-test flag** (wrong least-nonsquare entries used,
  span still full, isoUsed=0): even if norm rows were weakened,
  repair enlarges `s` or breaks cond1 — verdict stands; audit
  still owed before t15 halving trusts its `im σ`.

## 3. Consequence: halving queue is 13 curves, priced by s and e

No curve is deleted, so cond2 halving is owed for C13, C19,
t6, t8, t9, t10, t11, t12, t14, t15, t16, t17, t18 (t19 reuses
C19). Cost drivers per C7/C13 designs: precision floor
`N ≥ 2e + guard`, `e = 2t − 1`; tree depth/|Y| unknown until
measured; exclusion check trivial F2 once Y and `sigmaMatrix`
share coordinates. Sensible order (cheapest/most-slack first,
consistent with `coleman_true_ann_plan.md` §1):

1. C7 halving **validation only** (cond2 already vacuous;
   plumbing licence for everything below).
2. C13 (s=2, first real gate) and t10 (s=2) — smallest
   exclusion sets (2 elements); t10 also tests Branch A disk
   pinning (see below) at low s.
3. t6, t8 (s=3, unconditional — cond2 PASS there is
   GRH-free progress), then t16 (s=3 but iso rows first).
4. t9, t11 (s=4); t15, t17 (s=5, t17 iso first);
   C19, t14 (s=6, C19 iso first); t12 (s=7); t18 last
   (s=11, 2046 exclusions, largest e among Branch A).

Per-curve prerequisites before its halving slot, none waivable
by this screen: Selmer JSON emitted (testCoeffs/testLabels
verbatim), disk `X` pinned for the branch — Branch B
`X = {y ≡ 4 mod 8}` does **not** automatically transfer to
Branch A (`y ≡ 0 mod 12` meets both `y ≡ 0` and `y ≡ 4 mod 8`
classes; the Branch A endgame disk(s) and representative(s)
must be stated in that curve's cond2 brief, not inherited),
`J(Q₂)[2] = 0` Newton certificate per curve, calibration
asserts green before any tree.

Lean shape consequence: `Cond2Evidence` sum type
(`ImEqPi2Gamma | QSetInclusion`, C7 design §5) has exactly one
`ImEqPi2Gamma` instantiation (C7) and thirteen
`QSetInclusion` instantiations owed. Do not build per-curve
vacuity plumbing beyond C7; do build the qSet path once,
generically, before C13 data lands.

## Friction footer

- Slowed by: `sigma_rank=27/27`-style RESULT fields quote the
  augmented pairing rank `2t+1`, while the screen needs
  `rank σ = s − kerSigmaDim`; `kerSigmaDim` appears only in a
  `sigmaFast` log line, not the RESULT line, and `sigmaD0`
  is exported only in C7's JSON (other JSONs owed). Screening
  14 curves meant grepping two line shapes across 14 logs and
  inferring `sigmaD0 ≠ 0` from injectivity + `g0ok` instead of
  reading it.
- Guessed: nothing in the verdicts — table is landed log data
  plus the §1 criterion. Queue order in §3 is judgement
  (s/e/slack heuristic); depth/|Y| per curve unmeasured until
  C7 validation + C13 run.
- Rule that would help: Selmer RESULT lines (and STATUS rows)
  carry `s`, `kerSigmaDim`, `rankSigma`, `sigmaD0_nonzero`,
  and the cond2 justification tag (`im_eq_pi2Gamma` vs
  `q_computed` owed) in the same line as `cond1` — the screen
  is then a table lookup, and no future brief can mistake
  `sigma_rank=(2t+1)/(2t+1)` for `rank σ` or staff halving
  for a vacuous curve (or skip it for a non-vacuous one).
