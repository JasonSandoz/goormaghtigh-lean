# swarm117 lane80 moonshot20 — Belyi map / Grothendieck dessin on C_t

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test scripts in `/tmp/m20_test.py`,
`/tmp/m20_test2.py`). **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`
(incl. t01's N01–N25 list), `drafts/batchP*.md`,
`drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1–16,19}.md` (11/17/18 not on disk
at check time) for `Belyi|dessin|cartoon`: **0 files**.
Nearest neighbours, distinct mechanisms: Mason–Stothers
function-field abc (moonshot10, polynomial radical bound),
Vojta/abc dictionary (theories, height inequality), S-unit
equation (theories, already tested), tropical/Berkovich
(theories2 t01 N07, skeleton annihilator). None uses
ramification-only-over-{0,1,∞} / dessin rigidity.

## The moonshot

H2: `x^2+x+1 = R_{2t}(y)`, i.e. integral points on
`C_t : X^2 = 4R_{2t}(y)-3` (`X=2x+1`, genus `t-1`), with
`(y-1)(x^2+x+1) = y^{2t}-1`. Hope: a Belyi map
`β : C_t → P^1` branched only over `{0,1,∞}` whose
`β, 1-β` factor through the repunit data, so that

1. an integral point gives a solution of the S-unit equation
   `u+v=1` with `S` = primes dividing the (small, explicit)
   bad locus of `β` — potentially much smaller than the
   S-unit sets already tested; and/or
2. dessin rigidity (finite monodromy triple, passport)
   constrains `t` combinatorially, e.g. via Riemann–Hurwitz
   passport counting as `t` grows.

Natural candidates from the equation itself:
`β1 = 1/y^{2t}` (so `1-β1 = (y-1)(x^2+x+1)/y^{2t}`, the
repunit factorisation verbatim) and `β2 = R_{2t}(y) = x^2+x+1`.

## Cheap test (exact, sympy, EXIT:0 both scripts)

`β1` ramifies where `dy=0`, i.e. at the Weierstrass points
`X=0`, `4R_{2t}(y)-3=0`; its critical values there are
`v = 1/y^{2t}`. Computed
`Res_y(4R_{2t}(y)-3, v·y^{2t}-1)` for `t=3..10`:
in every case the critical-value polynomial is
**irreducible of degree `2t-1` with all `2t-1` roots
distinct, none equal to 0 or 1**
(t=3: 5 distinct; t=4: 7; t=5: 9; t=6: 11; t=7: 13;
t=8: 15; t=9: 17; t=10: 19; `disc(4R_{2t}-3) ≠ 0`
throughout, so the `y`-projection itself has `2t` branch
values: the `2t-1` roots plus ∞).

`β2 = R_{2t}(y)` fares no better: critical values from
`R'_{2t}(y)=0` number `2t-2` distinct values for `t=3..8`
(4,6,8,10,12,14), plus the Weierstrass value `3/4`, plus ∞.

So neither natural candidate is Belyi, by a wide and
growing margin (`2t-1` resp. `≥2t-1` branch values vs the
3 allowed), and no Möbius renormalisation fixes that —
branch-value count is Möbius-invariant. Composing with a
rational map `P^1→P^1` to merge `2t-1` critical values into
`{0,1,∞}` is exactly the generic Belyi construction, which
leads to the structural kill:

## Why the general version is vacuous here

- Belyi's theorem guarantees a Belyi map for **every** curve
  defined over `Q̄`. `C_t` is defined over `Q`, so existence
  encodes nothing beyond what is already known; the dessin
  is a complete invariant of the curve, not a constraint on
  its integral points. Passport/Riemann–Hurwitz counting
  constrains `(g, deg β)` pairs, never `t` alone, since
  `deg β` is free to grow (and the test above shows the
  natural low-degree maps are maximally non-Belyi, so any
  Belyi `β` has large degree and uncontrolled coefficients).
- The only Diophantine content a Belyi map could add is
  item 1: `β(P), 1-β(P)` are S-units. That **is** the S-unit
  equation route already in theories/B-rounds, except with
  `S` = bad primes of an inexplicit, high-degree `β` —
  strictly worse than the explicit S-unit setups already
  tested, and with no effective bound beyond what S-unit /
  subspace methods already (fail to) give. No new
  inequality, no smaller `S`, no Lean-checkable finite
  certificate is produced.
- It pays nothing toward any live gate: not delta_class
  (no class-group input), not the missing span generator
  (no Selmer/orbit input), not Coleman true-Ann, not
  saturation.

## Verdict

**KILLED.** `RESULT moonshot20 belyi_dessin=1 natural_candidates_branch_values=2t-1 distinct_critvals_irreducible=1 t_tested=3..10 general_existence=vacuous_over_Qbar diophantine_content=S_unit_already_tested live=0 delta_paid=0 closes=0 EXIT:0`

Do not re-staff: Belyi/dessin existence, passport counting,
or composing the natural maps into a Belyi map. The S-unit
content, if ever revisited, belongs to the existing S-unit
lane with explicit `S`, not to dessin machinery.

## Friction footer

- Friction: moonshot11/17/18 absent from disk at novelty-check
  time (parallel lanes); distinctness vs those three is by
  topic-space (0 Belyi/dessin hits in everything present),
  not by direct read. Rule: parent to re-grep
  `Belyi|dessin` over the full swarm117 set at fold time.
- No other friction: exact resultant test was <2s per script,
  no CAS/Lean/GHA needed, single-file write as briefed.
