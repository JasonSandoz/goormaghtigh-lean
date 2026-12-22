# Moonshot 236 — Quadratic Chabauty / Coleman–Gross p-adic height

Verdict: **KILLED** (duplicate + arithmetic permits but buys zero;
exact test `drafts/moonshot236.py`, EXIT:0). `delta_paid=0, closes=0`,
Coleman promotions still 0, H2 OPEN. No commit, no local Lean.

## Duplicate check (done first)

This angle is already staffed and killed three times:

- `drafts/theories/t08.md` (Chabauty–Kim depth ≥2): verdict depth-1
  already favourable, walls are δ_class proof + Coleman formalisation,
  depth-2 is last resort only; QC rank criterion `r < g+ρ−1` stated.
- `drafts/mw_generators_rank_gt1.md` §2 (height-pairing variant):
  Nekovář/Coleman–Gross height on Selmer classes "does not produce
  differentials… Néron–Severi rank presumably 1, so no dimension gain
  over classical since `r ≤ s ≤ g−2` already. Do not staff unless
  classical + Stoll both fail."
- `drafts/swarm96_theories_rank_a.md` row 12: gain `ρ−1=0` expected,
  "Quadratic Chabauty Magma-only at genus ≥16 ⇒ kill" (no Magma licence).
- Also `drafts/swarm117_moonshot93.md` collapse note. Grep
  `quadratic chabauty|coleman-gross|p-adic height` over `drafts/*.md`,
  `drafts/theories{,2}/`, `theories-h2.md`: only the above + t20/theories2
  mentions. No `moonshot236` file existed; 231–235 not on disk (in flight
  elsewhere presumably).

What is new here is only the updated arithmetic: t08 used "known MW
rank ~1", but orbit spans have since raised rank *lower* bounds
(t18 ≥11, t12/C19/t15/t17 ≥5). The brief's gate was to recompute
rank-vs-genus per slice before staffing any height computation.

## Rank/genus arithmetic (script output, EXIT:0)

`C_t: x²+x = y+…+y^{2t−1}`, `g=t−1`. `r_lb` = documented orbit-span
dim (full C13 2/2, t15 5/5, t17 5/5, t18 11/11; gaps t12 5/7, C19 5/6;
else 1 from D0). `r_ub = kerDimUpper` (Selmer bound; GRH-conditional
except certify-unconditional t4/t5/C7/t6/t8/t9; t16 upper 5, C19 upper 7,
t17 upper discharged to 5). QC condition (Balakrishnan–Dogra):
`r < g+ρ−1`, `ρ=rank NS(J/Q)≥1`; classical `r<g`; QC gain = `ρ−1`.

```
  t   g r_lb r_ub g-r_ub ann>= rho_need r_ub+B g-(r_ub+B)
  3   2    1    1      1     1        1        -          -
  4   3    1    1      2     2        1        -          -
  5   4    1    2      2     2        1        -          -
  6   5    1    3      2     2        1        -          -
  7   6    1    1      5     5        1        -          -
  8   7    1    3      4     4        1        -          -
  9   8    1    4      4     4        1        6          2
 10   9    1    2      7     7        1        7          2
 11  10    1    4      6     6        1        8          2
 12  11    5    7      4     4        1        9          2
 13  12    2    2     10    10        1       10          2
 14  13    1    6      7     7        1       11          2
 15  14    5    5      9     9        1       12          2
 16  15    1    5     10    10        1       13          2
 17  16    5    5     11    11        1       12          4
 18  17   11   11      6     6        1       15          2
 19  18    5    7     11    11        1       16          2
```

(`B` = honest δ_class budget from the STATUS design fold, shown only
where that fold priced one; several are since paid/numerically closed —
the column is a worst-case stress test, not an open-debt claim.)

## Kill

1. **No slice is in the QC regime.** At the rank *upper* bound,
   classical `r<g` already holds at every slice (min slack 1 at t3,
   ≥4 at every hard slice t12/t17/t18/C19), annihilator dimension
   `≥ g−r_ub` is 4–11 on hard slices, and `rho_need=1` everywhere —
   the theta divisor alone. QC's entire selling point, `ρ−1` extra
   rank headroom, is needed nowhere; with the expected `ρ=1`
   (no extra involution/endomorphism structure known on `C_t`;
   proving `ρ=1` is itself unstaffed NS work) the gain is exactly 0.
   Rank lower bounds, even post-orbit-span (t18 `r=11` pinned between
   span and Selmer, modulo GRH label), never approach `g`.
2. **It does not bypass δ_class either.** Stress test: even if
   δ_class consumed its whole budget `B` on top of `r_ub`, classical
   `r<g` survives with slack exactly 2 at almost every priced slice
   (the budget was designed against threshold `g−2`). QC headroom
   would only matter if δ exceeded `B+2`, i.e. after the Stoll
   threshold design has already failed — and then it absorbs at most
   `ρ−1` of the excess, with `ρ` unknown and presumably 1.
3. **Cost is strictly above the live route.** Coleman–Gross heights
   need finite-index MW generators (promotions=0, saturation unknown,
   gap slices t12/C19 incomplete), a height-pairing implementation at
   genus up to 18 (published QC computations are genus ≤3 / punctured
   elliptic; Sage/Magma, no Magma licence), NS-rank input, and a Lean
   formalisation (no p-adic heights / Chabauty–Kim in Mathlib) larger
   than the Coleman true-annihilator bridge it would replace. At the
   one slice with full span + pinned rank (t18, 11/11) classical
   already gives a 6-dim annihilator — QC is more work for the same
   residue disks.

Do not re-staff as Chabauty–Kim depth-2, Nekovář height on Selmer,
or "one extra quadratic equation for gap slices" unless (a) classical
+ Stoll both fail at a named slice, *and* (b) `ρ≥2` is first computed
for that Jacobian, *and* (c) a genus-≥11 Coleman–Gross implementation
without Magma is demonstrated. None holds.

```
RESULT moonshot236 mechanism=quadratic_chabauty_coleman_gross duplicate=theories_t08+mw_generators_s2+swarm96_rank_a classical_slack_min=1 qc_gain_needed=0 verdict=KILLED delta_paid=0 closes=0 promotions=0 EXIT:0
```

Friction: rank lower bounds are not tabulated in one place — span dims
had to be assembled from memory/STATUS/lane115-116 sheets and kerDimUpper
exceptions (t16=5, C19=7, t17 discharged 7→5) checked individually;
a single per-slice `r_lb/r_ub/g` table in STATUS would make every
future rank-regime moonshot a one-lookup gate. Also moonshot numbering
231–235 absent on disk, so duplicate check relied on grep, not ledger.
