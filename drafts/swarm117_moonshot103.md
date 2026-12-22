# swarm119 lane14 moonshot103 — Chevalley–Warning / Erdős–Ginzburg–Ziv zero-sum forcing of the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git
run; this note is the only repo write (test inline, python3 exact).
**A killed moonshot is not progress:** H2 OPEN, delta_paid=0, closes=0,
all GRH labels whole, span gaps unchanged (C19 5/6 etc.).

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/`, `drafts/batchP*.md`, and
`drafts/swarm117_moonshot*.md` (1–102; 97/99/100/102/104 titles re-checked
live, no collision) for: `chevalley-warning`, `warning theorem`,
`ginzburg`, `zero-sum subsequence`, `davenport constant`,
`combinatorial nullstellensatz`. Only unrelated hits: Chevalley's
ambiguous class number formula (class-group capitulation, a different
Chevalley) and Baker–Davenport continued-fraction reduction (a different
Davenport). Adjacent but distinct, already listed: the incumbent mod-p
remainder screens (a filter, not a forcing theorem), Walsh/Fourier
(moonshot28), slice-rank/Croot–Lev–Pach (moonshot44), Delsarte LP
(moonshot61), LLL/Moser–Tardos (moonshot31 — probabilistic existence for
bad events, not finite-field polynomial forcing). None invokes
Chevalley–Warning, Warning's second theorem (`p | #common zeros`), or
EGZ/Olson zero-sum forcing.

## The moonshot

Force a Mumford pair instead of searching the box. For C19,
`f = 1+4y+4y²+…+4y³⁷`, a generator is monic `u` of degree `m`,
`deg v < m`, with `u | v²−f` over ℤ, additionally hitting the missing
Selmer functional (C19: `c5+c6=1`). Write it as a polynomial system
`v²−f = u·w` over `𝔽_p` and apply Chevalley–Warning: if the degrees sum
to less than the number of variables, a common zero at the origin forces
a second common zero (and Warning II: `p` divides the number of common
zeros). Hope: forcing produces a nontrivial mod-p generator for free,
which Hensel/box-lifts to the missing integral span vector, collapsing
the `7¹⁴`-scale enumeration. EGZ variant: a zero-sum subsequence of the
coefficients mod p (guaranteed from `2p−1` coefficients) as the forcing
mechanism. Either would be a producer with no search.

## Cheap test (run here, python3 exact, seconds)

1. **Degree accounting kills CW in its best formulation.** Quotient form
   `v²−f = u·w` is the lowest-degree encoding (bilinear + squares;
   eliminating `w` into remainder equations only raises degrees).
   Variables: `u₀…u_{m−1}`, `v₀…v_{m−1}`, `w₀…w_{37−m}` — total `38+m`.
   Equations: coefficients of `y⁰…y³⁷` — 38 equations. Degrees: `y³⁷`
   equation is linear (`w_{37−m}=4`, monic `u`); every `y^k`, `k≤36`,
   has a genuine degree-2 monomial (`v`-products for `k≤2m−2`,
   `u_{m−1}w_{k−m+1}` above). Sum of degrees `= 2·37+1 = 75`, versus
   `38+m` variables: deficit 35 at `m=2`, 23 at `m=14`, still 19 at the
   maximal reduced `m=18`. CW needs sum `<` variables; it fails by
   ≥19 in every slice, structurally (the 38 coefficient equations of a
   degree-37 `f` are the obstruction, not constants).

2. **The other CW hypotheses fail too, measurably.** CW needs zero
   constant terms / a common zero at the origin; here constants `−f_k`
   are nonzero and `u` monic is an affine slice. Exact enumeration of
   monic-`u` solutions of `u | v²−f` over `𝔽_p`:
   `m=2`: p=5 → 30/625, p=7 → 59/2401, p=11 → 132/14641,
   p=13 → 164/28561; `m=3`: p=5 → 162/15625, p=7 → 399/117649.
   Warning II's conclusion `p | #zeros` fails in half the cases
   (59 mod 7, 164 mod 13, 162 mod 5) — not a counterexample to CW, a
   confirmation its hypotheses are absent. Homogenising with a variable
   `t` (`v²−t²f=uw`) restores homogeneity only by admitting the spurious
   `t=0` locus `v²=uw` (arbitrary factorisations), and CW cannot
   guarantee the forced zero lies in the affine chart `t=1` that lifts.

3. **Rescues are vacuous or spurious.** (a) Adding ≥24 dummy variables
   to satisfy the degree inequality: the forced second zero may be
   dummy-only — no information about `(u,v)`. (b) Dropping equations
   until sum `<` variables means dropping ≥13 of 38 equations at
   `m=14`; partial systems are flooded with spurious solutions —
   already the first remainder equation alone admits 19397/117649
   (`m=3,p=7`) versus 399 full solutions, a 48× flood before dropping
   anything like 13 equations. (c) EGZ needs `2p−1 ≤ 2m` coefficients,
   so `p ≤ 14` at `m=14`, and delivers one linear zero-sum condition
   against `m` remainder equations; at toy scale the mod-p solution set
   (30 at `m=2,p=5`) already dwarfs the integral box solutions (2, per
   moonshot96's enumeration), so small-p forcing cannot select a lift.
   (d) Deepest: existence is already saturated — the known span
   generators satisfy the system, and CW/EGZ have no mechanism to aim
   at the prescribed missing functional `c5+c6=1`. A forcing theorem
   that cannot distinguish known span from missing coordinate buys
   nothing even where it applies.

## Verdict

**KILLED, in principle.** Mechanism is new to B1–B50 and swarm117
moonshots 1–102, but Chevalley–Warning's degree hypothesis fails by
≥19 in the lowest-degree formulation at every `m`, its
origin/constant-term hypotheses fail on the monic affine slice
(empirically: `p ∤ #zeros` in half the toy cases), homogenisation and
dummy-variable rescues admit spurious loci CW cannot exclude, EGZ
only reaches small `p` and one linear condition, and no existence
forcing can target the missing Selmer functional anyway. Do not staff.
Zero progress: no slice moved, delta_paid=0, closes=0.

`RESULT swarm117_moonshot103 theory=chevalley_warning_egz_forcing novel=1 cw_sumdeg=75 cw_vars_m14=52 deficit_m14=23 deficit_m18=19 sols_m2p7=59 sols_m3p7=399 first_eq_m3p7=19397 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Novelty grep friction: `chevalley` and `davenport` both hit unrelated
  established usages (ambiguous class number; Baker–Davenport). Rule
  (again): inspect hit context, not counts, before declaring adjacency
  or novelty.
- First enumeration was oversized (`m=3,p=13`, 4.8M pairs with a heavy
  remainder) and had to be killed and rerun lean (`m≤3,p≤7` plus
  `m=2` to p=13, 3.2s). Rule: size toy enumerations as `p^{2m}` before
  launching; the kill here never needed the large case.
- Sibling lanes 97–104 were filling in parallel with stub titles;
  re-checked their final titles before writing the verdict — no
  collision, but a title-only distinctness check at claim time would
  have missed a late retitle. Guessed: nothing computational; CW/EGZ
  statements are standard, stated without a checked reference —
  adequate for a kill driven by degree accounting, do not quote as
  repo-verified.
