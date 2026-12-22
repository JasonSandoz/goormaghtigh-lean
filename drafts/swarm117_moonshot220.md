# swarm132 moonshot220 (swarm117 series) — Riesz–Thorin / Marcinkiewicz interpolation of operators (complex/real method, log-convex L^p bounds) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Word-boundary grep
over `drafts/swarm117_moonshot*.md` (1–218 on disk; 219 not yet on
disk at check time), `drafts/theories/`, `drafts/theories2/`
(B1–B50 territory), `theories-h2.md`, `master-theory.md`,
`dead_end.md` for `thorin|marcinkiewicz` = 0 hits (substring hits
elsewhere in `drafts/` are "au**thorin**g"). Sole `Riesz` hit is
moonshot216's Riesz capacity (potential theory, different mechanism).
Nearest neighbours, different mechanisms: 152 (Shearer/Loomis–Whitney/
Brascamp–Lieb — projection entropy inequalities, no operator
interpolation), 184 (Hahn–Banach separation), 190 (Grothendieck SDP),
streaming/JL and compressed-sensing lanes (norm preservation of a
sketch, not endpoint interpolation). None is interpolation theory:
a linear operator bounded `L^{p0}→L^{q0}` and `L^{p1}→L^{q1}` is
bounded at every intermediate exponent with log-convex norm bound
(Riesz–Thorin, complex method; Marcinkiewicz, weak-type real method).

## The idea (steelman)

Model the prime screens as a linear operator `T` from Mumford-box
coefficient data to screen values. Prove two cheap endpoint bounds —
e.g. an `L^1→L^∞` bound by counting and an `L^2→L^2` bound by
orthogonality/Parseval — then interpolate to an intermediate exponent
where the bound is strong enough to force a screen-good divisor in
the `φ=1` coset (C19; same shape t12), or to certify that the
known span must extend, without sieving the coset.

## Cheap test (run, exact, inline python3, EXIT:0)

C19-shaped model `X=F2^6`, `φ=c5+c6`, `|ker φ|=|φ=1 coset|=32`.
World A: 32 screen-good, all in `ker φ` (no missing generator).
World B: 31 in `ker φ` + 1 in the coset (missing generator exists).

```
A_no_missing       |S|=32 ker=32 coset=0 Lp_norms={1:32.0, 2:5.656854, 4:2.378414} mult_op_norm_all_p=1
B_missing_exists   |S|=32 ker=31 coset=1 Lp_norms={1:32.0, 2:5.656854, 4:2.378414} mult_op_norm_all_p=1
theta=1/4 p_theta=1.230769 norm=16.708381 interp_bound=16.708381 equal=True
theta=1/2 p_theta=1.600000 norm=8.724062  interp_bound=8.724062  equal=True
theta=3/4 p_theta=2.285714 norm=4.555155  interp_bound=4.555155  equal=True
zero_op_endpoint_norms=(0,0) identity=(1,1) both <=(1,1)
screen_AND: (1,0)->0 (0,1)->0 (1,1)->1; linear L vanishing on both axes forces L(1,1)=0
worlds |S|=32 by coset_count k=0,8,16,24,32: 1, 110634634890000,
  361297635242552100, 110634634890000, 1 — all share every L^p norm
RESULT exact EXIT:0
```

## Why it dies

1. **Interpolation gives upper bounds, never existence.** Riesz–Thorin
   concludes `‖T‖_{θ} ≤ M0^{1−θ} M1^{θ}`. The zero operator and the
   identity both satisfy endpoint bounds `M0=M1=1`; the conclusion
   cannot distinguish "no good divisor in the coset" from "one
   exists", let alone produce one. A producer needs a lower bound /
   nonvanishing statement, which is exactly what interpolation
   structurally does not supply (Marcinkiewicz weak-type is likewise
   an upper distribution bound).
2. **Norm data is blind to the coset.** In the exact model, worlds A
   and B have identical `‖1_S‖_p` for every `p` and identical
   multiplication-operator norms (=1) at every exponent, and the
   interpolated bound is attained with equality in both. Every
   `|S|=32` world, from coset-count 0 to 32 (counts above), shares
   all of this data. So even perfect endpoint estimates plus perfect
   interpolation cannot separate the world where the missing
   generator exists from the world where it does not. The quantity
   that matters, `φ`-distribution of the good set, is invisible to
   `L^p` norms, which see only cardinality.
3. **The screen predicate is not a linear operator.** Screen-goodness
   is a conjunction of multiplicative prime conditions — an AND, not
   a linear map (exact check above: a linear `L` with
   `L(1,0)=L(0,1)=0` forces `L(1,1)=0≠1`). Any linear `T` one
   interpolates either encodes the good set already (then finding
   the generator is reading `T`, i.e. the existing sieve) or is a
   linearisation whose endpoint bounds say nothing about the
   nonlinear predicate's coset distribution (point 2). There is no
   third option for interpolation to act on.
4. **No new exponent, no new information.** Log-convexity means the
   intermediate bound is implied by the endpoints; it is never
   stronger than what the endpoints already give at their own
   exponents for a counting/existence conclusion. If an endpoint
   bound were strong enough to force a coset element, that endpoint
   alone would already be the (non-interpolation) proof; if neither
   is, the geometric mean of two insufficient upper bounds is
   insufficient.
5. **Wrong output type regardless.** An operator-norm inequality is
   not a divisor, not a span certificate, and pays 0 toward span,
   saturation, cond2, Coleman, or δ_class; no Lean-checkable
   artefact.

Do not retry with Stein interpolation / analytic families `T_z`
(same upper-bound conclusion, point 1), real-method `K`/`J`
functors or Lorentz-space refinements (still norm-only data,
point 2), multilinear interpolation (the AND is multilinear in the
screen indicators, but the conclusion is still an upper bound on a
norm of already-known data), or interpolation with change of measure
/ weighted `L^p` (a weight that sees `φ` is the coset indicator
itself — circular, point 3).

Salvage: none for H2.

`RESULT swarm132_moonshot220 theory=riesz_thorin_marcinkiewicz_interpolation novel=1 worlds_AB_norms_identical=1 interp_bound_equality=1 existence_forced=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + distinctness grep clean, but substring grep for
  `thorin` false-positives on "authoring" across `drafts/`; word-
  boundary grep (`-w`) over the moonshot/B1–B50 scope is the correct
  check and gave 0 hits. Recorded so the next lane doesn't re-trip.
- 219 was not on disk at check time (parallel lane); distinctness is
  certified against 1–218 + B1–B50 only, stated in-body rather than
  claiming ≤219 sight-unseen.
- Kill needed no parameter tuning: two explicit worlds with
  identical norm data at every exponent settle it. The one honest
  near-miss — multilinear interpolation, since AND is multilinear —
  is named and closed in the do-not-retry list instead of hidden.
