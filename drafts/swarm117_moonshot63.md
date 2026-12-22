# swarm117 lane126 moonshot63 — DNA strand-displacement (molecular) computing for the Mumford box

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m63_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing `c5+c6=1`), delta_paid=0, closes=0, all GRH
labels whole.

## Distinctness

Grep for `dna|strand displacement|molecular comput|tile assembly|
chemical reaction network|adleman|wetware|biocomput` over
`drafts/theories/`, `drafts/theories2/`, `drafts/swarm117_moonshot*.md`
(1–62 present subset incl. 54 Kolmogorov/MDL, 58 Bernstein batch gcd,
59 Kasteleyn/Arf, 61 Delsarte LP, 62 Christol/Mahler),
`theories-h2.md`, `master-theory.md`: **zero hits**. Nearest neighbours
are parallelism/search lanes — moonshot13 Grover, moonshot2 GA,
moonshot45 annealing — none is wet-lab molecular parallelism, and none
tests a gate/concentration budget. This is Adleman/Qian-style DNA
computing, not a search heuristic.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18 (moonshot2). The deg14
Mumford box (coeffs in `[−3,3]`) has `7¹⁴ ≈ 6.8×10¹¹` candidates —
unexhaustable lane-wise electronically, but only ~1 picomole of
molecules. Claim: encode each candidate `u` as a DNA strand library
(split-pool synthesis, 42 bits), and let toehold-mediated strand
displacement (DSD) gates evaluate the norm screen
`Norm(f mod u)` = QR mod p for P primes, in parallel on all
`6.8×10¹¹` candidates in one tube; select/sequence survivors and check
them electronically. Molecular parallelism replaces enumeration.
Necessary conditions, testable by arithmetic: (i) the per-candidate
Boolean circuit must be small enough to build as DSD gates;
(ii) per-gate error/leak must survive that many gates (or redundancy
must be affordable in fuel stoichiometry); (iii) well-mixed DSD
kinetics at the required number of distinct gate species must finish
in reasonable time — per-operation slowdown is linear in gate count
at fixed total DNA concentration (surface-CRN literature states this
explicitly for well-mixed circuits).

## Cheap test (run, python3, seconds; literature params via web search)

Screen size: false passers `7¹⁴·2⁻ᴾ` = `6.5×10⁵` at P=20 (matches
moonshot2), `0.62` at P=40. Per prime, determinant of the 14×14
multiplication matrix over F_p by Gaussian elimination ≈ `14³/3 ≈ 915`
mod-p multiply-adds (matrix construction from `f mod u` and the
Legendre exponentiation omitted — optimistic). At 64 gates per 8-bit
multiply (AND array only) to 200 gates (multiply+add+mod), total
per-candidate circuit:

| model | gates G (P=40) | per-gate error for ≥½ survival |
|---|---|---|
| optimistic | 2.3×10⁶ | ε ≲ 3.0×10⁻⁷ |
| realistic | 7.3×10⁶ | ε ≲ 9.5×10⁻⁸ |

Error/redundancy tradeoff (realistic G; R copies per candidate for
99% ≥1 correct evaluation; fuel = one strand consumed per gate
firing, MW 6000):

| ε | survival e^(−Gε) | R | fuel mass |
|---|---|---|---|
| 5×10⁻⁶ | 1.3×10⁻¹⁶ | 3.6×10¹⁶ | 1.8×10¹² kg |
| 1×10⁻⁶ | 6.6×10⁻⁴ | 6.9×10³ | 0.34 kg |
| 3×10⁻⁷ | 0.11 | 41 | 2.0 g |
| 1×10⁻⁷ | 0.48 | 9.6 | 0.47 g |

Reference scale: Qian lab seesaw-simulator parameters use leak rate
`kl = 10 /M/s` vs fast displacement `kf = 2×10⁶ /M/s` (ratio
5×10⁻⁶) and synthesis error 0.01/base in that model
(http://qianlab.caltech.edu/SeesawCompiler/seesawSimulatorDM.wl).
Threshold/restoration gates mitigate leak in principle, so the
`(1−ε)^G` model is pessimistic — but the required ε ~ 10⁻⁷ is
~50× below the standard leak ratio before restoration is even
counted as extra gates/species.

Kinetics kill (independent of error model): G distinct gate species
share the total DNA concentration. With `kf = 2×10⁶ /M/s` and an
optimistic total concentration `C = 100 µM`, concentration per
species is `C/G`, layer time `1/(kf·C/G)`, circuit depth ≥140 layers
(14 pivots × ~10 gate layers per multiply-add, optimistic):

| G | C_total | per layer | depth-140 total |
|---|---|---|---|
| 2.3×10⁶ | 100 µM | 3.2 h | 19 days |
| 7.3×10⁶ | 100 µM | 10.1 h | 59 days |
| 7.3×10⁶ | 10 µM | 101 h | 591 days |

This ignores fuel/threshold excess (which multiplies species and
dilutes further), candidate-library strands, matrix construction,
and selection/readout; it covers only the deg14 box at one degree
(deg15/16 boxes are 7×/49× more candidates with larger G ~ m³).
Synthesis scale on top: ~10⁶–10⁷ distinct gate species, each needed
at ~10¹²–10¹⁵ copies (pmol–nmol per species) — array oligo synthesis
is not at that per-species scale, and no DSD circuit within orders
of magnitude of 10⁶ distinct gates has been demonstrated (the
surface-CRN escape hatch,
https://www.dna.caltech.edu/Papers/surface_CRNs_LNCS2014.pdf, avoids
distinct species only by putting ~10⁷ gate sites on a surface layout
per candidate — i.e. 6.8×10¹¹ individually assembled/encoded
circuits, which reintroduces the enumeration it was meant to avoid).

## Verdict

**KILLED.** The molecule count is the only friendly number
(~picomole of candidates); everything else is 5–7 orders of
magnitude off: 10⁶–10⁷-gate arithmetic circuit per candidate,
required per-gate fidelity ~10⁻⁷ vs standard leak ratio 5×10⁻⁶,
well-mixed kinetics of weeks-to-years per box at optimistic
concentrations due to linear-in-G dilution, and millions of distinct
gate species at pmol+ each. Redundancy rescues error only by
exploding fuel stoichiometry. Pays 0 toward span gap / delta_class /
spectral tail. Revival condition: a demonstrated DSD (or surface-CRN)
arithmetic circuit at ≥10⁵ gates with ε ≲ 10⁻⁷ — not a lane to staff
before that exists. Do not re-dispatch as generic "parallelism"
(Grover/annealing already killed) or as DNA data-storage readout,
which does no arithmetic.

## Friction footer

- Friction: distinctness again required scanning 60+ moonshot files;
  moonshots 54/58/59/61/62 landed during this lane, confirming the
  dispatch-time title-ledger race noted in moonshot57's footer.
- Friction: literature parameters (leak ratio, kf) had to be pulled
  by web search mid-lane; a shared `drafts/` constants note for
  non-math moonshots would save re-derivation, but is only worth it
  if such lanes keep being dispatched.
- Rule that would help: parent appends each dispatched moonshot's
  one-line title to a single ledger before launching the lane.
- No Lean/GHA/git used; only this file written.
