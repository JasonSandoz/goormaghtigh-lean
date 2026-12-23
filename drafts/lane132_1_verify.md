# lane132_1 — C19 fake-Selmer = {0,D0} independent verification: CONFIRMED

**Verdict first: claim CONFIRMED, with one scope clarification.**
Intersecting the aux-prime local-image conditions over all 64
kernel coords leaves exactly **`{0, d0Coords=[1,0,1,0,0,0]}`** —
over the 9 drop primes, over the 5-prime greedy cover, over all
27 usable primes ≤109, and stable over all 44 usable primes ≤200.
**But p=7 and p=109 alone do not give {0,D0}: p=7 alone leaves 32
survivors (exactly the known coset c[4]=c[5]), p=109 alone 28,
{7,109} together 14.** p=7 is the unique missing-coset full kill
(32/32); p=109 is the last drop (3→2). Exact script
`drafts/lane132_1_verify.py`, EXIT:0, 0.8s, writes no files.
**closes=0, delta_paid=0, span still 5/6, GRH=1** — this verifies
lane130a-267 / lane130f-292 / lane131_9, it does not close
anything new. No commit (coordinator does), no Lean, only
`drafts/lane132_1_verify.{py,md}` written.

## Independent recompute (PARI/gp path, no prior code reused)

Prior lanes: sympy factorisation + python determinant norms
(lane129/131_3), exact-Q resultant norms (lane130_1), closed-form
mu norm identity (lane131_9). Here **PARI/gp**
(`~/miniforge3/envs/sage/bin/gp`, exact path) does all field
arithmetic; python only parses gp output and does F2 survivor
logic. DONE sentinel + `***` stderr check + line counts asserted
(gp parse-fail-exits-0 trap).

- Input `drafts/solve121_c19iso_export.json` directly:
  kerDim=kerDimUpper=6, isoUsed=0, s=6, `basisLeftInv*KB=I`,
  `KB*d0Coords=d0` (52-vector) all asserted. S = descentPrimes
  [2,3,433,467,22259,393611657377,3625…173] (51-digit).
- beta_j = ∏ amb_i^{KB[i][j]} mod g built **exactly over Q in gp**
  (g=z³⁷+4Σ_{i<37}zⁱ): Norm(beta_j)=polresultant(g,beta_j)=1 all
  j, denominators {1}, max numerator 16 digits (matches lane130_1).
- Per prime: `factormod(g,p)` (all exponents 1 asserted =
  separable; factor product = g mod p re-multiplied in python),
  Lambda bits = Legendre of `polresultant(fac_i, beta_j mod p)`
  (beta_j unit above p asserted: every resultant nonzero),
  mu finite vectors = Legendre of
  `polresultant(fac_i, z*(y*z-1) mod p)` **directly** for every
  y mod p with f(y) square or 0 (no closed-form norm identity);
  Weierstrass disk (resultant 0, asserted only on a linear factor
  with f(y)=0) bit = Legendre f′(y); infinity **over-approx**
  {0,(deg_i mod 2)} added python-side (superset ⇒ kills sound;
  0,d0 survive genuinely via infinity / y=0).
- Calibration Lambda_p(d0)=mu_p(y=0) at **44/44** usable primes
  ≤200 (27/27 ≤109).

## Numbers (all matching prior lanes where they overlap)

- Cumulative drops, increasing p: 64→48 (5) →24 (7) →18 (11)
  →15 (13) →6 (17) →5 (19) →4 (37) →3 (41) →**2 (109)**,
  unchanged to 199. Drop primes {5,7,11,13,17,19,37,41,109}.
- Greedy cover [17,109,7,19,41]: cumulative 24→9→6→4→2.
- Survivors: drop9 = greedy = all≤109 = all≤200 =
  `[(0,0,0,0,0,0),(1,0,1,0,0,0)]` exactly.
- **p=7 alone: 32 survivors** (the known coset; missing coset
  c[4]^c[5]=1 killed 32/32, known coset killed 0/32).
  Factor degs [1,2,16,18], Lambda_7 cols exactly
  [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]],
  deg-18 norm values [4,1,4,1,5,5], |mu_finite|=3, |mu_over|=4.
- **p=109 alone: 28 survivors**, missing coset killed 18/32.
  Factor degs [1,1,1,4,4,6,20], |mu_finite|=35, |mu_over|=36
  (lane130f's 36), Lambda_109 cols
  [[0,1,1,1,1,1,1],[1,0,0,1,1,1,0],[0,0,1,0,1,1,1],
   [0,0,0,0,1,1,0],[1,1,1,0,1,1,1],[1,1,1,1,1,0,1]].
- **{7,109} alone: 14 survivors** — not {0,D0}. Any citation of
  "{0,D0} (p=7,109)" must mean the full drop/greedy set with 7
  the coset kill and 109 the last drop, not the pair alone.
- Third survivor before p=109: (0,0,0,0,1,1) (drop9 minus 109
  leaves {0,(0,0,0,0,1,1),d0}).

## Mutations (all break as recorded; two honest non-breaks)

| mutation | result |
|---|---|
| flip KB[6][4], rebuild beta_4 in gp | p=7 missing kill 32→24/32 ✓ breaks; **but 9-prime intersection still {0,d0}** (other primes compensate) — recorded, not asserted away |
| sign-flip amb[6] constant coeff (−103→+103) | calibration fails at every drop prime, p=7 kill 32→24/32, beta_0 non-unit above 19, survivors over unbroken primes {0,(1,1,0,0,1,1)} ≠ {0,d0} ✓ breaks |
| drop p=109 from drop9 | 3 survivors {0,(0,0,0,0,1,1),d0} ✓ 109 load-bearing |
| drop p=7 from greedy | 4 survivors incl. missing-coset (1,0,0,1,0,1),(1,1,0,0,0,1) ✓ 7 load-bearing |
| drop p=109 from greedy | 4 survivors {0,(0,0,0,0,1,1),(0,1,0,1,1,1),d0} ✓ |
| known coset c[4]^c[5]=0 at p=7 | killed 0/32 ✓ (control) |
| functional c[3]^c[4]=1 at p=7 | killed 16/32 ✓ breaks |
| prime 7→5, missing coset | killed 8/32 ✓ breaks |

## Ceiling / provenance (unchanged from prior lanes)

Coords c presuppose delta(P)=y−θ equals beta_c mod squares in
the exported ambient span — the GRH-conditional kernel
identification / delta_class at C19 (certifyMode=0, delta paid
at t9 only). A point whose true Selmer class lies outside the
exported kernel is not addressed. {0,D0} restricts point classes
to {0,D0}+2J(Q) modulo that debt; it is not point determination,
not a sixth generator (span 5/6, cond1-at-Gamma still 5<6), not
saturation/Coleman. Consumption (sieve over the 2 cosets /
re-pointed cond2) remains the owed theory step; the finite
certificate shape is now triple-verified (5 greedy primes, or
9 drop primes in increasing order).

```
RESULT lane132_1_verify verdict=CONFIRMED fakeSelmer_C19={0,d0} survivors_drop9=2 greedy=2 all_le109=2 all_le200=2 p7_only=32 p109_only=28 p7_p109=14 missing_p7_killed=32/32 calib_d0=44/44 mutations_break_p7=1 span=5/6 delta_paid=0 closes=0 grh=1 elapsed=0.8s
EXIT:0
```

## Friction footer
- Slowed: gp stdin traps in sequence — `primes` is a gp builtin
  (renamed plist), bare multiline `for(...)` is a syntax error
  (function-wrap `main()={...}; main();`), `degree`→`poldegree`,
  `concat` of Str coeffs merges positive coefficients into
  unreadable digit strings (use gp vector printing), vector
  print spaces break naive split. Each caught by the
  DONE/`***` sentinel checks, none silently passed.
- Guessed: nothing numeric. Brief's "(p=7,109)" was ambiguous
  between pair-alone and drop-set endpoints; computed both —
  pair alone leaves 14, so the {0,D0} citation needs the full
  set. Mutation expectation for KB flip was wrong for the
  9-prime intersection (compensating primes); corrected to the
  recorded p=7 break.
- Rule that would help: gp-driving scripts should function-wrap,
  avoid gp builtin names (primes/degree), print coeff lists as
  gp vectors never concat(Str), and assert a DONE sentinel +
  `***`-free stderr before parsing (parse-fail exits 0).
  Measure: next gp lane's first run reaches its RESULT line
  without a syntax/parse iteration.
