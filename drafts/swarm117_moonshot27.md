# swarm117 lane89 moonshot27 — Information-set decoding (Prange/Stern/BJMM) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m27_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing `c5+c6=1`),
delta_paid=0, closes=0, GRH labels whole.

Distinctness: no syndrome/ISD/Prange/Stern/BJMM entry in
`drafts/swarm117_moonshot*.md`, `drafts/theories/*.md`, or
`drafts/theories2/*.md` (grep, EXIT:1 = no match). Cousins
already killed, not this: XL/Gröbner linearization
(moonshot12), CDCL bit-blasting (moonshot7), Coppersmith
lattice small-root (moonshot8), stochastic search
(moonshot2). ISD is a different algorithm (coding theory);
its kill below partly shares moonshot12's linearization
obstruction — stated plainly, not disguised as new math.

## Idea

The live C19 producer hunt seeks a Mumford pair `(u,v)`,
`u` monic of degree `d`, `deg v < d`, `u | v^2 - f_t`
(`C_t: X^2 = f_t(y)`, `f_t = 4R_{2t}(y)-3`, `t=19`,
`deg f_t = 37`), sparse (next unexhausted territory per
`swarm116_moonshot_ledger.md`: deg17, weight 7, coeffs
`-3..3`, `|3|` present, box 2,110,524,416), whose Selmer
coords hit the missing functional `c5+c6=1`. Sparsity
screams syndrome decoding: ISD (Prange 1962; Stern;
BJMM) finds a low-weight error `e` with `H e = s` over
`F_2` far faster than enumerating weight-`w` supports, by
guessing an information set disjoint from `supp(e)`.
Hypothetically, if the Mumford condition were a linear
syndrome in the 34 coefficient slots (`u`: 17 free, `v`:
17) with weight 7, Prange with a 17-slot information set
succeeds with probability `C(27,17)/C(34,17) = 3.6e-3`
per iteration (~277 iterations) — versus a 2.1e9 box.
That gap is the moonshot bait.

## Cheap test (run, `/tmp/m27_test.py`, EXIT:0)

Count what linearization — the only way to force this
system into `H e = s` shape — actually costs at `d=17`.
Write `v^2 - f_t - u h = 0`: `deg h = 37-17 = 20`, so
`h` has 21 coefficients; the identity gives 38 integer
coefficient equations in 55 integer unknowns
(17 `u` + 17 `v` + 21 `h`). Bilinear monomials:
`v_i v_j`: 153; `u_i h_j`: 357; total 510, plus 55 linear
terms = 565 linearized variables.

```
d=17 degf=37 u_free=17 v=17 deg_h=20 h=21
integer equations=38  bilinear monomials vv=153 uh=357 total=510
mod 2^1:  bit-equations<=38  vs linearized vars=565 underdetermined=True
mod 2^4:  bit-equations<=152 vs linearized vars=565 underdetermined=True
mod 2^8:  bit-equations<=304 vs linearized vars=565 underdetermined=True
mod 2^10: bit-equations<=380 vs linearized vars=565 underdetermined=True
mod 2^16: bit-equations<=608 vs linearized vars=565 underdetermined=False
w=7: vv monomials from support up to 28, uh up to 147
hypothetical linear Prange success/iter=3.615e-03 iters~2.766e+02
RESULT moonshot27 ISD_applicable=0 linearized_underdetermined=1 verdict=KILLED
EXIT:0
```

## Why killed

1. **No parity-check matrix exists.** ISD's premise is a
   *linear* syndrome `H e = s`. The Mumford condition is
   bilinear (`v^2`, `u h`); there is no `H` whose kernel
   is the solution set, at any modulus. The 277-iteration
   Prange number is therefore vacuous — it prices a
   problem we do not have.
2. **Linearization destroys both ISD inputs.** (a) Weight:
   a weight-7 `(u,v)` induces up to 28 `vv`-monomials and
   147 `uh`-monomials — the decoded vector is dense, so
   information sets are never error-free and Stern/BJMM
   weight-splitting gains vanish. (b) Determination: at
   any modulus `2^k`, `k <= 10`, bit-equations (<=380)
   are fewer than linearized variables (565), so ISD
   returns spurious monomial vectors; at `k=16` the count
   flips but the returned vector must still factor as
   `v v^T` / `u h^T` (rank-1 consistency), satisfy exact
   integer (not mod-`2^k`) equality, coefficient bounds
   `-3..3`, monicity, sparsity, and the coord condition
   `c5+c6=1` — none of which ISD enforces. Enforcing
   rank-1 consistency *is* the original quadratic system.
3. **No residual niche.** ISD variants that tolerate
   nonlinearity (decoding with side constraints, list
   decoding) still require an underlying linear code.
   Here the only genuinely linear map, candidate ->
   Selmer coords in `F_2^6`, has a 1-bit target
   (`c5+c6=1`); decoding it is trivial and produces no
   divisor. The hardness is entirely in the quadratic
   existence condition ISD cannot express.

Verdict: **KILLED**, do not staff. The deg17 w7 `|3|` box
remains priced exhaustive search (2,110,524,416, support-
half split) per the ledger; ISD offers no shortcut to it.
Nothing here moves span, saturation, Coleman, or delta.

## Friction footer

- Bait-number trap: the Prange 277-iteration figure is
  seductive and meaningless — it assumes the linearity
  that is exactly what fails. Rule: price a moonshot only
  after checking its structural premise (here: existence
  of `H`) against the actual system shape, before any
  complexity comparison.
- Cousin overlap: this kill shares the linearization
  count with moonshot12 (XL). Distinct algorithm, shared
  obstruction; future lanes should grep obstruction
  keywords (linearization, bilinear) as well as algorithm
  names when claiming novelty.
- Guessed: nothing load-bearing; `deg f_t = 37`, genus
  shape, and deg17 territory quoted from moonshot5/20
  headers and `swarm116_moonshot_ledger.md`; counts are
  exact combinatorics from the test script.
