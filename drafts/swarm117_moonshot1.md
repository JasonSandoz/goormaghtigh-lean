# swarm117 lane10 moonshot1 — Square sieve / delta-method square detection

HEAD `acb792a`. One new moonshot, cheap test, verdict below.
No Lean/GHA/git run. **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`
(incl. t01's N01–N25 list), `drafts/batchP*.md`, and the
B26–B50 extraction headers in `drafts/b26_*.py` for:
`delta method`, `character sum`, `square detection`,
`Duke–Friedlander`, `large sieve`, `Kloosterman`,
`circle method`, `subconvexity`, `amplification`.
Zero hits for the mechanism below; the only `amplification`
hit is B45's unrelated "amplification is rescaling"
(`drafts/b26_4.py:48`), and B29's amplifier is a Weyl-moment
device for `L(1/2,χ₀)`, not square detection on `C_t`.
Adjacent but distinct, already-listed: QR sieve
(theories t06), Weil point-count sieve (theories2 t21),
Pila–Wilkie (theories2 t01 N08 / B47). This is none of those:
it is Heath-Brown's square sieve / DFI delta symbol applied
directly to the integral-point count on `C_t`.

## The moonshot

H2 slice `t≥3`: `1+x+x² = R_{2t}(y)`, i.e. with `X=2x+1`,

  `X² = f_t(y) := 4R_{2t}(y) − 3`,  `deg f_t = d = 2t−1 ≥ 5`.

Moonshot: count `S_t(Y) = #{y ≤ Y : f_t(y) is a square}` by
analytic square detection — average the Legendre symbol
`(f_t(y)/p)` over primes `p ∈ [P,2P]` (square sieve), or
equivalently run the Duke–Friedlander–Iwaniec delta symbol
on `X² − f_t(y) = 0` — and show `S_t(Y) = 0` for `Y` beyond
the already-searched range, bypassing Selmer/Coleman/delta
entirely. Heuristically this "should" be easy: a random
integer near `y^d` is a square with probability `~1/(2y^{d/2})`,
so `E[S_t(∞)] = O(1)` with tail exponent `1 − d/2 ≤ −3/2`.
If character sums delivered anywhere near the heuristic,
every slice would close at once.

## Cheap test (run here, python3, seconds)

1. **No local obstruction to exploit.** Exact counts of
   `{(x,y) mod p : 1+x+x² = R_{2t}(y)}`:
   t=3..9, p=101: pairs/p ∈ [0.82, 1.21];
   p=1009: pairs/p ∈ [0.96, 1.04], and `#{y : 4R_{2t}(y)−3`
   is a QR mod p}/p ∈ [0.49, 0.52] at p=1009.
   Local density is ~1 pair per prime — the singular series
   does not vanish, so there is no congruence-density shortcut;
   the method must win purely on cancellation.

2. **Exponent arithmetic kills it.** Square sieve: for
   `f_t(y)` a nonzero square, `Σ_{p∈[P,2P]} (f_t(y)/p) ≈ P/log P`.
   Cauchy over `y ≤ Y` gives diagonal `~(P/log P)·Y` and
   off-diagonal character sums `Σ_{y≤Y} (f_t(y)/pq)`, bounded
   by Weil (`f_t` separable, not a square polynomial) as
   `≪ Y/P + P`. Total: `S_t(Y) ≪ Y·logP/P + P`, optimised at
   `P = Y^{1/2}` to `S_t(Y) ≪ Y^{1/2} log Y` — exponent
   **1/2, independent of d**. The delta-method variant hits
   the same Weil sums in its error terms. Closing H2 needs
   exponent **< 0** (zero solutions past the searched range):

   | t | d=2t−1 | heuristic tail exp. | square-sieve exp. | gap |
   |---|--------|--------------------|--------------------|-----|
   | 3 | 5  | −1.5  | 0.5 | 2.0  |
   | 5 | 9  | −3.5  | 0.5 | 4.0  |
   | 9 | 17 | −7.5  | 0.5 | 8.0  |
   | 12 | 23 | −10.5 | 0.5 | 11.0 |
   | 17 | 33 | −15.5 | 0.5 | 16.0 |
   | 18 | 35 | −16.5 | 0.5 | 17.0 |
   | 19 (C19) | 37 | −17.5 | 0.5 | 18.0 |

   Even granting a height bound, it does not rescue the
   method: at C19 the banked spectral height figure is
   `M19=35.45` with `M17=M18=inf` (`drafts/theories2/t01.md:21`);
   `Y ≤ e^{35.45}` fed into `Y^{1/2}` still permits
   `~e^{17.7} ≈ 5×10⁷` solutions, against the required 0.
   At t17/t18 there is no finite `Y` to feed in at all.
   This is structural, not a constants problem: square
   detection by character sums cannot prove finiteness, let
   alone emptiness, for square values of a degree-≥3
   polynomial — that is exactly the Siegel/Faltings wall the
   existing Chabauty route exists to circumvent.

## Verdict

**KILLED.** Mechanism is new to the theories/B1–B50 lists,
but the exponent gap is 2.0 at the easiest slice (t=3) and
grows with t; no plausible improvement in character-sum
technology (short of a bound contradicting Weil-optimality
scaling) closes a gap of this size, and local density ~1
removes any singular-series rescue. Do not staff. This
counts as **zero progress** toward H2: no slice moved,
delta_paid=0, closes=0.

`RESULT swarm117_moonshot1 theory=square_sieve_delta_method novel=1 local_density~1 sieve_exp=0.5 needed_exp<0 gap_t3=2.0 gap_C19=18.0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Novelty checking is the friction: B26–B50 live only as
  extraction headers inside `drafts/b26_*.py` (source PDF
  outside repo), so a grep of `*.md` alone would have missed
  B29/B45 adjacency. Rule: moonshot novelty grep must include
  `drafts/b26_*.py` and `drafts/batchP*.md`, not just the
  theories directories.
- Guessed: nothing computational; counts and exponents above
  are from the run quoted. The `Y^{1/2} log Y` square-sieve
  bound is derived in-file from Weil, not cited from a
  checked reference — adequate for a kill (any standard
  variant has exponent ≥ 1/2 − o(1) ≫ 0), but do not quote
  it as a literature result.
