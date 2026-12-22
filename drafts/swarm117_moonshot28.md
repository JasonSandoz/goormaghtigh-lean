# swarm117 lane90 moonshot28 — Boolean Fourier / Walsh spectrum + Goldreich–Levin heavy-character recovery for the C19 missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script `/tmp/m28_test.py`). **A killed
moonshot is not progress:** H2 OPEN, C19 span 5/6 (missing
functional `c5+c6=1`, isoUsed=1, kerDimUpper=7, GRH=1),
delta_paid=0, closes=0.

## Novelty check (done before proposing)

Grepped `drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/swarm117_moonshot*.md` (1–24 on disk) for `walsh`,
`goldreich`, `boolean fourier`: only hits are an analogy
("like a Walsh-Hadamard filter", theories/t19, about BDDF
explicit-formula kernels) and the surname in
Erdős–Mollin–Walsh (theories2/t05). No Boolean-Fourier /
learning-theory treatment of the Mumford search anywhere in
theories/B1–B50 or swarm117 moonshots. Distinct from
moonshot1 (square sieve / delta method over the integers),
moonshot17 (tensor-network contraction), moonshot19
(SOS/Lasserre), moonshot24 (belief propagation). Adjacent to
moonshot2 (GA/hill-climbing, killed): same norm-symbol screen,
different mechanism — local-search gradient there, global
spectral structure here. The two kills converge, see below.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18. A closing
generator is a monic Mumford `u` (deg `m ≤ 18`, `u | v²−f`)
with kernel coords `c5+c6=1`; exhaustive boxes have killed
~2.81B candidates (swarm116_moonshot_ledger) and dense
territory is unexhaustable lane-wise.

Restrict to the Boolean cube `c₀..c_{m−1} ∈ {−1,+1}` (the
orbit divisors Φ₇, Φ₁₄ live there). For each prime `p` define
the Boolean function

  `g_p(c) = Legendre(Norm(f mod u_c) / p) ∈ {−1,+1}`

(0 mapped to +1; a true hit has `g_p = +1` for all `p`).
Moonshot hope: `Norm(f mod u)` is a *polynomial* in the
coefficients, so `g_p` might secretly be low-degree,
junta-like, or have a few heavy Walsh–Fourier coefficients
`ĝ_p(S) = E_c[g_p(c)·∏_{i∈S} c_i]`. If so, Goldreich–Levin
heavy-hitter recovery (query access only, no enumeration)
would extract those characters, each heavy character is a
near-linear constraint on the coefficients of any hit, and
intersecting constraints over ~20 primes would cut the dense
box by a large factor before the exact norm-square /
`v`-reconstruction / coords pipeline ever runs. This is the
learning-theory analogue of "the screen has exploitable
structure" — never tested on this screen.

Pre-registered kill criterion: if the full Walsh spectrum of
`g_p` is statistically indistinguishable from a random
Boolean function (max `|ĝ|` at random scale, degree-≤3 mass
at the combinatorial random expectation, both shrinking at
the random rate as `m` grows), there are no heavy characters
for Goldreich–Levin to recover and no low-degree/junta
approximation worth intersecting — killed.

## Cheap test (run here, python3 + numpy, ~15 s, EXIT:0)

Reused banked screen `crack19.batch_norm_mod_p` (batch
determinant of multiplication-by-`f mod u` over `F_p`),
primes 101…149 (the crack19 screen set). Full FWHT of `g_p`
over the whole cube, `m=12` (4096 points) and `m=14`
(16384 points), all 10 primes. Parseval `Σ ĝ² = 1` verified
every row.

**Calibration:** known hit `u=Φ₁₄` (coeffs `[1,−1,1,−1,1,−1]`,
in the `m=6` cube) scores QR at all 10 primes. Positive
control: parity-of-3-coords function gives `max|ĝ| = 1.0000`,
degree-≤3 mass `1.0000` — pipeline detects concentration
when present. Random control (`m=12`, seed 20261221):
`max|ĝ| = 0.0601`, degree-≤3 mass `0.0745`.

**Result — spectrum is random, at both degrees, all primes:**

| m | max\|ĝ\| over 10 primes | mass deg≤3 | random expectation deg≤3 | #\|ĝ\|>0.05 |
|---|---|---|---|---|
| 12 | 0.055–0.066 | 0.067–0.083 | 0.0730 | 2–11 per prime |
| 14 | 0.030–0.038 | 0.026–0.034 | 0.0287 | **0** |

Top-10 Fourier mass: 0.024–0.033 (m=12), 0.008–0.009 (m=14).
Argmax character degree is scattered (2–9), no recurring
heavy set. Crucially the shrinkage `m=12 → 14` tracks the
random-function rate exactly (`max|ĝ|` ~0.06 → ~0.033,
deg≤3 mass 0.073 → 0.029): this is the signature of a
pseudorandom Boolean function, not of weak-but-real
structure, which would hold its mass as `m` grows.

**Why scaling up doesn't rescue it:** Goldreich–Levin needs
a threshold `τ` with heavy coefficients above the noise
floor `~2^{−m/2}`; at `m=14` nothing exceeds even 0.05, and
the observed max is already at the random max-statistic
scale, so at production degrees (`m=14–18`, denser alphabets)
the recoverable list is empty or pure noise characters whose
"constraints" exclude true hits as often as random points.
A degree-≤3 approximation captures ≤3.4% of variance —
intersecting such approximations across primes buys no
box reduction. This independently corroborates moonshot2's
42%-symbol-flip / 0.16-correlation landscape kill: the
norm-symbol screen is pseudorandom both locally (mutation)
and globally (spectrum).

Scope honesty: Boolean cube `{−1,+1}^m` only. Fourier over
`Z_3^m` / `Z_7^m` characters (ternary / `[-3,3]` boxes) and
the joint all-primes indicator's spectrum are untested and
would be different moonshots; prior is low given the exact
random scaling here, but this note does not kill them.

## Verdict

**KILLED.** Mechanism is new to theories/B1–B50 and swarm117
moonshots 1–24, calibration and positive control pass, but
`g_p`'s Walsh spectrum is indistinguishable from random at
`m=12` and `m=14` for all 10 screen primes (no coefficient
>0.05 at m=14, degree-≤3 mass at random expectation, random
shrinkage rate). No heavy characters exist for
Goldreich–Levin to recover; do not staff Boolean-Fourier /
learning-theory guidance of the coefficient search. Zero
progress toward H2: C19 span still 5/6, delta_paid=0,
closes=0. Live C19 routes remain the priced ones (deg17
w7|3| pilot, swarm112 R1/R2/R4), unaffected.

`RESULT swarm117_moonshot28 theory=boolean_fourier_goldreich_levin novel=1 calib_phi14=10/10 control_parity_maxhat=1.0 m12_maxhat=0.055-0.066 m14_maxhat=0.030-0.038 m14_mass_deg_le3=0.026-0.034 random_expect=0.0287 m14_n_hat_gt_0.05=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Slowed by: nothing material; `crack19.batch_norm_mod_p`
  imported clean and the whole test (20 full-cube spectra)
  ran in ~15 s. Novelty grep initially surfaced theories/t19
  "Walsh-Hadamard filter" — an analogy about BDDF kernels,
  checked and ruled distinct before proposing.
- Guessed: production-degree extrapolation (`m=16–18`,
  denser alphabets) is by the measured random shrinkage
  rate, not a run at those sizes; the kill at `m=12/14` does
  not rest on it. `Z_3^m`/`Z_7^m` character spectra explicitly
  untested, not claimed killed.
- Rule that would help: moonshot2 + moonshot28 now give two
  independent pseudorandomness measurements (local mutation,
  global spectrum) of the same norm-symbol screen. Future
  moonshots proposing to *guide* coefficient search by that
  screen (any optimiser/learner/heuristic) should be required
  to name what structure they exploit that survives both
  measurements, or be killed on arrival without a lane.
