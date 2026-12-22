# swarm116 K2a fold draft — crack61 + crack99_nonmonic_a2

Light audit 2026-12-21; this note is the only write. No
execution of either search, no git/Lean/GHA/CAS. Sources read:
`drafts/crack61.py` header, `drafts/crack99_nonmonic_a2.py`
header, `drafts/swarm116_c19_nonmonic_a2_spec.md` §6 (K2a
definition + extension gate), `drafts/swarm116_c19_queue_recheck.md`
rank 1, `drafts/swarm116_a2_edit_review.md`. Counts re-derived
from `C(m-1,w-1)(4^w-2^w)` and agree. Ceilings whole, before
and after: span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0.

## Verdict

**K2a is quotable whole**, folded from the two banked RESULTs
below. Neither RESULT alone claims it (crack61 claims its half,
`kill_cellA_as_producer=1`; crack99_nonmonic_a2 explicitly
prints `kill_K2a_claimed=0` because lane A was then deferred) —
the fold is what closes K2a, and the fold supersedes that
`kill_K2a_claimed=0` field. Do not re-run lane A to re-derive
it (per `swarm116_a2_edit_review.md`: archive the lane-A edit
spec, quote the banked RESULTs). K2a appears in none of
STATUS/README/OBLIGATIONS/agents/plan at audit time, so this
fold is not yet propagated to the top-level docs.

## Quotable wording (drop-in paragraph)

> **K2a (C19 non-monic a=2, closed).** The a=2 sparse |c|≤2
> shape is dead as a producer of the missing C19 generator:
> no primitive `U = 2y^m + Σ c_i y^i` with `c_i ∈ {-2,-1,0,1,2}`,
> `c_0 ≠ 0`, at least one lower coefficient odd, and `f` a square
> in `Q[y]/(U)` exists at deg13..18 with weight w≤6, at
> deg5..12 with w≤8, or at deg1..4 dense — c₀=0 modulo the D0
> reduction (coords(U) = coords(U′) ± k·coords(D0), raising
> status preserved). Folded from crack61 (lane A, deg13..18
> w1..6: tested 79,488,304/79,488,304, deferred=[], hits=0,
> raising c5+c6=1: 0, unresolved=0, exact_norm_pass=0, EXIT:0)
> and crack99_nonmonic_a2 (lane B = C0+C+B, deg1..4 dense +
> deg5..12 w1..8: tested 49,831,520/49,831,520, deferred=[],
> hits=0, raising=0, unresolved=0, exact_norm_pass=0, EXIT:0);
> 129,319,824 candidates in total, no hit of any kind, raising
> or otherwise. C19 span stays 5/6 with c5+c6=1 still missing
> (isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0);
> the extension gate to a≥3 / higher weight / |c|≥3 stays shut
> — neither lane produced a hit, an exact-norm passer, or any
> populated-shape signal.

## Quotable one-liner

`RESULT K2a_fold crack61_laneA=79488304 crack99_nonmonic_a2_laneB=49831520 total=129319824 deferred=[] hits=0 raising=0 unresolved=0 exact_norm_pass=0 span=5/6 extension_gate=shut grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0_x2_headers`

Short form for queue/ledger lines: "a=2 sparse |c|≤2 dead as
C19 producer (K2a, crack61+crack99_nonmonic_a2, 129,319,824,
hits=0); extension gate shut; span 5/6."

## Evidence, lane by lane

| | lane A: crack61 | lane B: crack99_nonmonic_a2 |
|---|---|---|
| cells | A: deg13..18, w1..6 | C0 deg1..4 dense (544) + C deg5..12 w1..4 (131,392) + B deg5..12 w5..8 (49,699,584) |
| tested | 79,488,304 / 79,488,304 | 49,831,520 / 49,831,520 (62 cells) |
| deferred | [] (combined, see below) | [] |
| root / norm survivors | 9,574 / 8 | 5,944 / 5 |
| exact_norm_pass | 0 (all 8 killed by exact Res(U,f)·2 nonsquare) | 0 |
| hits / raising c5+c6=1 | 0 / 0 (factor_hits=0) | 0 / 0 |
| unresolved / ramified | 0 / 0 | 0 / 0 (square and other) |
| EXIT | 0, two runs | 0, 43.5s |
| own kill field | `kill_cellA_as_producer=1`, "K2a half met" | `kill_laneB_cells_as_producer=1`, `kill_K2a_claimed=0` (lane A then owed) |

Joint K2a conditions (spec §6: both lanes complete,
deferred=[], unresolved=0, controls pass, no raising hit) are
met as banked: controls asserted pre-RESULT in both headers
(planted 2Φ₁₄ / 2(y⁷−y⁶−1) / 2y, a-factor mutation, Φ₁₁ norm
13573979 nonsquare, screen-vs-brute, base span rank 5 with all
c5+c6=0; crack61 additionally per-factor R4 square_decision
and the Res identities). Folded survivors: root 15,518, norm
13, exact-norm passers 0 — the result is stronger than K2a
needs (hits=0 outright, not merely raising=0).

Naming/arithmetic traps the wording above is built to avoid:

- Cite **`crack99_nonmonic_a2.py`**, never bare "crack99":
  `drafts/crack99.py` is a different lane (deg14 w7 |3|).
  At audit time crack99_nonmonic_a2.py sha256 is
  `5a9d52b8692ef43157bcb8822660eecc847d28f0eb51fea612ed2f117f397397`,
  unchanged from the edit review — the banked lane-B header is
  untouched. crack61.py sha256
  `cc28db6a833c59fc4e919ea59243b38db9c39c7e78d1ff7dd38492b888f294d2`.
- The 129,319,824 total **includes C+C0** (131,936); strict
  A+B is 129,187,888. Quote the larger total only with the
  deg1..4 dense + deg5..12 w1..4 cells named, as above.
- crack61 completeness is **two runs combined**: run 1 tested
  54,538,288 with (18,6)=24,950,016 deferred by the 265s guard,
  run 2 standalone `18:6` tested 24,950,016; combined
  deferred=[]. Do not word it as a single run.
- crack99's `kill_K2a_claimed=0` is a then-state field, not a
  live objection; quoting it without the fold understates K2a,
  quoting K2a from crack99 alone overstates it. K2a lives in
  the fold only.
- "Producer" means U itself in the stated cells (u=U/2 the
  Mumford polynomial, denominator exactly 2 somewhere), c₀≠0
  modulo the D0 reduction. It is not a claim about arbitrary
  factors of U, arbitrary denominator-2 divisors, or c₀=0
  shapes beyond that reduction.
- Spec §6's further sentence (sparse u-height ≤1 closed in
  both integral and denominator-2 forms) additionally rests on
  the monic inventory; the fold alone proves only the a=2
  half. Quote the combined sentence only with the monic
  inventory cited alongside.

## Ceilings — what K2a does not move

Span stays **5/6**, missing generator c5+c6=1 still missing.
Computed kerDim=6 with **kerDimUpper=7, isoUsed=1, GRH=1**
(bnfcertify never run); even a raising hit would have been 6/6
only inside a possibly-deficient kernel, with iso discharge,
saturation, Coleman and delta_class still owed and the landed
C19 cond2 row undisplaced. K2a changes none of that:
**delta_paid=0, closes=0**, C19 and H2 remain open. K2a is a
permanent shape-elimination, not progress on the span.

## Extension gate: shut

Spec §6 gate for a≥3, deg13..18 w7+, deg5..12 w9+, |c|≥3
requires a named signal: (i) ≥1 non-raising a=2 hit or
exact-norm passer rate ≫ monic baseline, or (ii) R1 ideal
sweep / R6 height bound naming a denominator or weight range;
K1a alone is not that signal, and a blanket a≥3/w≥8 scan is a
Jason/main decision. Observed across both lanes: hits=0,
non-raising hits=0, exact_norm_pass=0/13 norm survivors — no
signal of type (i), and nothing in either RESULT supplies
type (ii). **Gate stays shut; the fold licenses no extension
dispatch.** Uncovered territory, plainly: deg5..12 w9..12
(193,777,664), deg13..18 w≥7 (w7 alone 504,456,192), |c|≥3 at
any weight, a≥3 at any shape. Absence in the K2a cells proves
nothing beyond them, and no price/prior for the uncovered
territory is claimed here.

Forbidden overclaims: "a=2 dead" without the cell bounds;
"denominator-2 divisors excluded"; span 6/6, C19/H2 closed,
delta paid, iso discharged; any extension (a≥3/w7+/|c|≥3)
described as queued, priced or licensed by K2a.

RESULT swarm116_k2a_fold_draft audit_only=1 executed=0 K2a=quotable_whole_fold_only laneA=crack61:79488304_deferred[]_hits0_EXIT0x2 laneB=crack99_nonmonic_a2:49831520_deferred[]_hits0_EXIT0 total=129319824_incl_C_C0 strict_AB=129187888 root_survivors=15518 norm_survivors=13 exact_norm_pass=0 raising=0 unresolved=0 ceilings=span5/6_isoUsed1_kerDimUpper7_grh1 extension_gate=shut_no_hit_no_exact_passer_no_signal uncovered=deg5_12_w9_12,deg13_18_w7plus,abs_c_ge3,a_ge3 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: K2a's truth is spread over four files under three
  labels (R2-A/cell A/lane A; lane B filed under a suffixed
  crack99 name), and the two RESULTs each disclaim the whole
  kill in opposite directions, so the fold had to be assembled
  and trap-checked rather than copied. Rule (restated, still
  the fix): strike/quote territory by (deg, w, profile, count)
  across script headers, never by lane/crack label; a folded
  kill should get one quotable paragraph in a named draft at
  fold time — this note — instead of living as an implication
  across headers.
- Guessed: nothing load-bearing; counts re-derived from the
  closed form, hashes checked, no invalidation of either
  RESULT found by grep across drafts/*.md and the top-level
  docs. Neither search was re-executed — banked RESULT+EXIT
  in the headers is taken as the record, controls included.
- Rule that would help: when a RESULT prints a
  `kill_*_claimed=0` that a later fold supersedes, the fold
  note must name that field explicitly (done above), or the
  next queue recheck will read it as a live objection and
  re-price dead territory.
