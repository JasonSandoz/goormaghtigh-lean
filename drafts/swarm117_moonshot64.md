# swarm117 lane127 moonshot64 — Resurgence / Écalle alien calculus / exact WKB for the Coleman integral

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test scripts
in `/tmp/m64_*.py`). **A killed moonshot is not progress:** H2 OPEN,
span gaps and delta_class unchanged, closes=0.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/` (B1–B50 range as represented there),
`drafts/batchP*.md`, and landed `drafts/swarm117_moonshot*.md`
(1–53, 55–57 present at check time) for
`resurgence|alien derivative|borel summ|exact WKB|Écalle|Stokes constant`:
zero hits. Nearest neighbours are different mechanisms: formal-group
logarithm Coleman theory (theories t04 — p-adic series itself, no
Borel/alien structure), Padé approximants (jay roadmap — rational
approximation, no Stokes data), homotopy continuation (moonshot15 —
numerical root tracking), TDA (moonshot36) and Fourier–Mukai
(moonshot52) representation-only invariants. None proposes extracting
exact zero counts from the resurgent structure (Borel-plane
singularities + alien derivatives) of a divergent series.

## The moonshot

H2 state aimed at: Coleman annihilator / Strassmann zero-counting on
residue disks is a live bottleneck (true-annihilator assembly,
precision gates), and the orbit span gap is 1 on t17/t18/C19/t12.

Claim: treat a Coleman integral
`F(Y) = ∫ ω`, `ω = dY/(2X+1)` on `C_t : (2X+1)² = h_t(Y)`,
`h_t(Y) = 4R_{2t}(Y) − 3 = 1 + 4Y + … + 4Y^{2t−1}`, expanded at the
known point `(Y,X) = (0,0)`, as a resurgent series. In exact WKB /
resurgence, a divergent Gevrey-1 series has a Borel transform with
isolated singularities; alien derivatives at those singularities and
the associated Stokes constants encode exact spectral/zero data
(Voros quantization) beyond any finite truncation. If `F` (or the
annihilator combination) had such structure, its zeros on a disk —
the Strassmann count Coleman needs — could be read off exactly from
Borel-plane data, bypassing precision loss and the Newton-polygon
computation, uniformly in `t`.

Necessary conditions, testable in seconds: (i) the series must be
divergent/Gevrey (coefficients growing factorially, `|b_{n+1}/b_n| ~ n`),
so the Borel transform `B(z) = Σ b_n z^n/n!` has finite singularities
carrying alien derivatives; (ii) the Borel data must actually see `t`
and the prime `p`, since the Strassmann count depends on both.

## Cheap test (run, python3 exact Fractions + numpy roots, EXIT:0)

`ω₀ = h_t(Y)^{−1/2} dY = (Σ a_n Y^n) dY`, `F(Y) = Σ b_n Y^{n+1}`,
`b_n = a_n/(n+1)`, `a_n` computed exactly (verified `a²h_t = 1 mod Y³⁰`).

| t | complex radius of F | \|a₇₉/a₇₈\| | max \|a_n\|/3ⁿ, n<80 | (\|b₇₉\|/79!)^{1/79} |
|---|---|---|---|---|
| 6 | 0.333331 | 2.9810 | 1.000 | 0.0908 |
| 12 | 0.333333 | 2.9810 | 1.000 | 0.0908 |
| 17 | 0.333333 | 2.9810 | 1.000 | 0.0908 |
| 18 | 0.333333 | 2.9810 | 1.000 | 0.0908 |
| 19 | 0.333333 | 2.9810 | 1.000 | 0.0908 |

Reading:

1. **Not divergent, not Gevrey.** `|a_{n+1}/a_n| → 3`, not `~n`:
   coefficients grow geometrically (`|a_n| ≤ 3ⁿ` in range, `a_n ∈ ℤ`
   exactly, since `(1+4u)^{−1/2}` has integral coefficients in `u`).
   `F` is an ordinary convergent series of radius `1/3`. Its Borel
   transform is therefore **entire** (Borel coefficients decay like
   `3ⁿ/n!`; root test 0.0908 at n=79 and falling) — there are no
   finite Borel singularities, no alien derivatives, no Stokes
   constants. Resurgence has nothing to act on: there is no small
   parameter `ħ` in H2 whose asymptotic expansion this could be.
2. **t-blind where it matters.** `h_t = (1+3Y)/(1−Y) − 4Y^{2t}/(1−Y)`,
   so `a_n(t)` is independent of `t` for `n < 2t` — confirmed exactly:
   first index where `a_n(t) ≠ a_n(19)` is `n = 2t` for
   t = 6, 12, 17, 18. The limiting object is the genus-0 function
   `√((1−Y)/(1+3Y))` (singularity at `Y = −1/3`, hence radius 1/3 for
   every t). Any Borel/alien data extracted at this disk is, to all
   orders below `2t`, data about that rational function, not about
   `C_t`, its Jacobian, or the missing span vector.
3. **p-blind.** The Strassmann count is read from the p-adic Newton
   polygon of `(n, v_p(b_n))`, which genuinely varies with `p`
   (t=19, n<80: min `v_p(b_n)` is −4 at p=2, −1 at p=3, −2 at p=5,
   −2 at p=7, −1 at p=11; since `a_n ∈ ℤ`, all negativity comes from
   the `1/(n+1)` denominators). Complex Borel data is a single
   archimedean object; it cannot determine these five different
   p-adic polygons. Introducing a deformation parameter to manufacture
   a divergent series would encode periods of the deformed family,
   still archimedean, still not the p-adic zero count.

```
RESULT moonshot64 radius=1/3_all_t coeff_growth=geometric_3^n
  borel=entire alien_data=none t_blind_below_2t=1 p_blind=1
  verdict=KILLED EXIT:0
```

## Verdict

**KILLED**, structural: resurgence/exact WKB requires a divergent
Gevrey series in a small parameter; the Coleman integral series is
convergent (radius exactly 1/3, geometric coefficient growth), its
Borel transform is entire with no alien structure, and what little
analytic data it has is t-blind below order `2t` and p-blind
throughout. No revival condition short of exhibiting a genuine
`ħ`-expansion in the H2 setup whose Stokes data provably determines
a p-adic Newton polygon — no such parameter is known in this problem.
Pays 0 toward span gap / delta_class / Coleman annihilator. Do not
re-dispatch as "Borel–Padé summation of Coleman series" — Padé is the
already-staffed roadmap item and summation is moot for a convergent
series.

## Friction footer

- Friction: first candidate (automatic sequences / Christol–Büchi)
  was too close to moonshot21's digit-automaton kill, and the second
  (tropical/Berkovich) was already theories2 t01 N07; both caught only
  by grepping landed moonshots + theories2, as in prior lanes.
  Moonshots 54 and 58–63 were absent from `drafts/` at check time, so
  distinctness is verified only against landed files — the
  dispatch-time title ledger requested in moonshot57's footer would
  still close this race.
- Friction: initial Newton-polygon "zeros in unit disk" count for the
  single differential ω₀ was meaningless for H2 (ω₀ alone is not the
  annihilator; its zeros come from `1/(n+1)` denominators). Smallest
  fixing rule: when testing a Coleman-flavoured moonshot, state up
  front whether the object is ω₀ or an annihilator combination, and
  only quote Strassmann counts for the latter.
- No Lean/GHA/git used; only this file written.
