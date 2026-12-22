# swarm119 lane13 moonshot102 — Phase retrieval (Gerchberg–Saxton / Wirtinger flow) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.
Stub was written first per brief, then filled.

## Distinctness

Grep for `phase retrieval|gerchberg|wirtinger|blind deconvolution|fienup`
over `drafts/theories/`, `drafts/theories2/` (B1–B50) and
`drafts/swarm117_moonshot*.md` (1–101): **0 hits**. Nearest neighbours, and
why this is not them: moonshot28 (Boolean Fourier/Walsh — *signed* character
data, heavy-hitter recovery), moonshot38 (level-2 theta/Kummer embedding —
representation), moonshot15 (homotopy continuation — root-tracking),
moonshot66 (diffusion sampling), moonshot18 (ML surrogate ranking). This lane
is specifically: recover the missing vector from *magnitudes only* of linear
measurements, `y_j = |<a_j, x>|²`, via alternating projections
(Gerchberg–Saxton/Fienup) or Wirtinger-flow gradient descent.

## The idea (steelmanned)

Hard slices sit at span gap 1 (t17 4/5, t18 10/11, C19 5/6, t12 6/7): one
more orbit divisor / Selmer generator is owed. Suppose the unknown is a real
vector `x ∈ ℝⁿ` (n = kerDim 5–11, or Mumford `u` coefficients). Phase
retrieval says `x` is determined up to global sign by `m ≳ 4n` generic
magnitude measurements `|<a_j, x>|`, and Wirtinger flow (spectral init +
gradient descent on `Σ_j (|<a_j,z>|² − y_j)²`) recovers it efficiently.
Arithmetic seems to offer magnitudes cheaply where signs are hard: norms
`N(α) = ∏_σ |σ(α)|`, absolute values at complex embeddings `|u(θ)|`,
`|\hat f|`-type quantities at many primes/embeddings — oversample to
`m = 44` at n = 11, recover `x` up to sign, round to the box / F₂ vector,
and verify exactly. If it worked it would name the missing generator
without enumerating the Mumford box.

## Cheap test (run, python3, <1s, seed 102)

0. **Native setting works — the algorithm is not the problem.** n = 11
   (t18 kerDim), m = 44 random-Gaussian measurements, noiseless: Wirtinger
   flow with spectral init recovers `x` with error **9.49e-16** (up to sign,
   `‖x‖ = 3.831`). So the kill below is about measurement access and
   structure, not about phase retrieval per se.
1. **Magnitudes are not a function of the Selmer class, and erase exactly
   the arithmetic data.** The candidate lives mod p / in square classes;
   `|<a,x>|` depends on the integer lift: with `a = (1,2)`, `x = (1,1)` and
   `x + 5e₁ = (6,1)` are the same class mod 5 but give magnitudes **3 vs 8**.
   Conversely `x` and `−x` always give identical magnitudes. The sign being
   discarded *is* the Legendre-symbol / square-class information the Selmer
   matrix is built from: magnitudes erase `2^m` sign patterns (2048 at
   m = 11; 1.76e13 at m = 44). For any fixed measurement set `{a_j}`, the
   signed data `(<a_j,x>)` is already exactly computable linear algebra —
   and it is precisely what reports gap 1. Magnitudes are a strict
   coarsening (data-processing), so no algorithm on `|<a_j,x>|` can extract
   a generator that the signed computation could not.
2. **The measurements we could actually get are structured, and structured
   phase retrieval has exact twin-image ambiguity.** Arithmetic `a_j` are
   embeddings/characters/roots of unity, not designable Gaussians. For
   Fourier-type measurements the reversed coefficient vector has identical
   magnitudes but different Mumford validity — exact toy: `v = x³−2`,
   `u = 2 + x + 3x²`, `f = u² + v(x+1) = [2,2,13,7,10]`, so
   `u² − f ≡ 0 (mod v)`; the twin `u_rev = 3 + x + 2x²` satisfies
   `max_j ||FFT(u)|_j − |FFT(u_rev)|_j| = 8.9e-16` yet
   `u_rev² − f ≡ 1 − 8x ≢ 0 (mod v)`. Magnitude data cannot distinguish a
   valid generator from its invalid twin. (Random-Gaussian `a_j` would
   break the twin symmetry — but see point 3: we cannot choose `a_j`.)
3. **Measurement access is circular.** `|<a_j, x>|` for the *unknown* `x`
   is not an oracle we possess: `|u(θ)|`, `N(α)` etc. are computable only
   once a candidate `u`/`α` is already named, and exact verification of a
   named candidate is already cheap. The bottleneck is naming the
   candidate; phase retrieval presupposes `m ≳ 4n` measurements *of that
   candidate*, which is the thing we don't have. Known divisors give
   measurements of known vectors — the span that is already gap 1.
4. **No certificate even on a near-miss.** A recovered real `z` still needs
   rounding + exact F₂/Mumford verification; failure to round certifies
   nothing about the box (unlike e.g. an exhaustive kill), so this route
   cannot discharge existence *or* non-existence.

## Verdict

**KILLED** (structural; cheap test above). Phase retrieval works perfectly
in its native setting (error 9.49e-16 at n = 11, m = 44), but here the
magnitude map is lift-dependent on the Selmer class (3 vs 8 for the same
mod-5 class), discards exactly the Legendre/sign data the problem is made
of, suffers exact twin-image ambiguity for the structured
embedding/character measurements arithmetic actually offers
(`u` valid, `u_rev` invalid, identical Fourier magnitudes), and presupposes
measurements of the unknown candidate. Do not staff
Gerchberg–Saxton/Wirtinger/Fienup/phase-retrieval variants for the gap-1
slices. This buys nothing toward closing H2: no generator, no bound, no
certificate — it only closes off one more search formalism.

## Friction footer

- Stub-first worked as intended; distinctness was a single grep (0 hits)
  plus title scan of moonshots 1–96. Moonshots 97–101 were sibling stubs
  (IN PROGRESS) at check time, so distinctness vs their *final* ideas is
  unverifiable from disk — titles/stubs only; collision risk if a sibling
  independently chose phase retrieval (none of their stubs named an idea).
- First Wirtinger run overflowed (`OverflowError`, unscaled step); rescaling
  measurements by `1/√m` fixed it in one retry. Cheap-test scripts were run
  inline, not saved — numbers above are reproducible from seed 102 and the
  stated parameters, but a saved script would be better for audit.
- No Lean/GHA/git run, per brief. Nothing here is progress toward H2; it is
  a killed moonshot only.
