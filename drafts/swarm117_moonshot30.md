# swarm117 lane92 moonshot30 — Information-set decoding (Prange/Stern/BJMM) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m30_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0, closes=0,
all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25`, `drafts/batchP*.md`, `drafts/b26_*.py`
(B26–B50 headers), `drafts/pdf_breakthroughs.md` (B1–B25), and
`drafts/swarm117_moonshot{1..24 present}.md` for:
`information.set|Prange|Lee.Brickell|Stern.*decod|BJMM|syndrome decod`.
**Zero hits.** Distinct from moonshot5 (Wagner/generalised birthday
assembly), moonshot9 (NFS index calculus for `Cl(K_t)`), moonshot7
(CDCL/SMT), moonshot12 (Gröbner/XL), moonshot24 (belief propagation):
ISD is the coding-theory algorithm family for finding a low-weight
solution `e` to a syndrome equation `He = s` over `F2`, none of the
above.

## The moonshot (steelmanned)

Treat candidate orbit divisors / closed points as columns of a binary
parity-check matrix `H`: column `i` = Selmer coordinate vector of
candidate `i` (in `F2^r`, `r=6` at C19). The closing generator is a
subset (sum mod 2) of columns whose coordinate vector `s` satisfies
the missing functional `c5+c6=1` — a syndrome-decoding instance.
Prefer *low-weight* `e` (few summands ⇒ small height/degree, cheap
exact Mumford `(u,v)` record, easy saturation). ISD (Prange 1962;
Stern; BJMM and successors) is the state of the art for exactly
"low-weight `e` with `He=s`", beating naive `C(n,w)` enumeration
when `n` (pool size) is large, `m=n-k` (number of parity checks) is
large, and `w/n` is a small constant. If the H2 instance sat in that
regime, ISD could assemble the missing generator from a big pool of
individually-valid but individually-useless divisors that enumeration
and Wagner-style merging handle poorly. Same shape would apply at
t17 (4/5), t18 (10/11), t12 (6/7).

## Cheap test (run, `/tmp/m30_test.py`, seed 30)

Three quantitative checks, each independently fatal:

1. **Syndrome dimension is 1, not large.** The C19 target is a single
   `F2` functional (`c5+c6=1`, indices 4,5; span = `{c : c5+c6=0}`
   inside `r=6` coords). Even taking all 6 coordinates as parity
   checks, `m ≤ 6`, syndrome space `≤ 64` values. ISD's advantage is
   asymptotic in `m → ∞` with `w/n` constant; here the "decoding"
   step is plain Gaussian elimination. Simulation: random columns in
   `F2^6`, mean **2.00** columns (max 14 over 20,000 trials) before
   some subset already has `c5+c6=1`. There is no hard linear-algebra
   problem for ISD to accelerate — if a pool of valid columns spanning
   the missing direction existed, ≤6 of them would close the gap by
   hand. The gap persists precisely because no such valid column is
   known, i.e. the difficulty is upstream of decoding.
2. **No pool of valid columns exists to decode among.** ISD presupposes
   `n` columns each individually valid. Here a "column" only acquires
   Selmer coordinates after passing exact Mumford/norm conditions, and
   those are rare: crack43 cell2 recorded `exact_norm_pass=6` out of
   `35,503,104` tested `u` (rate `1.7e-7`), and all 6 were ramified
   cases, 0 hits. At that rate a pool of `n=100` valid columns costs
   `~5.9e8` `u`-tests and `n=1000` costs `~5.9e9` — and the passers
   found so far all land in the known span (`c5+c6=0`), so the pool
   would not even contain the missing direction. ISD does nothing to
   raise the passer rate; it only recombines columns already paid for.
3. **The real constraints are not parity checks.** Rationality of the
   divisor class, `v^2 ≡ f_t (mod u)`, exact norm being a square,
   `Res(u,v)` conditions — these are nonlinear/exact-arithmetic
   constraints that define validity. Encoding them as extra rows of
   `H` is not possible: they are not `F2`-linear in the subset
   indicator. The only genuinely `F2`-linear part is the ≤6 Selmer
   coordinates of point 1. (Adding class-group relations as rows
   instead collapses the idea into relation search / index calculus —
   moonshot9 — plus Wagner assembly — moonshot5 — both already
   tested; ISD adds nothing on top at `m ≤ 6`.)

Prange arithmetic confirms the regime mismatch: at `n=1000, k=994`
(`m=6`), `w=10`, an information set of size `k` necessarily contains
errors (`n-w < k`), so Prange's zero-error event has probability 0
and one is forced into Stern-style `p`-error enumeration over a
syndrome space of size 64 — strictly worse than the Gaussian
elimination of point 1.

## Verdict: KILLED

ISD solves a hard problem (large-`m` syndrome decoding) that H2 does
not have. H2's gap-1 problem is a *production* problem — no known
rational divisor class with `c5+c6=1` at C19 (likewise t17/t18/t12)
— not a *recombination* problem over an existing pool. The moment
one valid missing-direction column is produced by any route, the
span closes by linear algebra alone; until then there is nothing for
a decoder to decode. No follow-up lane recommended; do not staff
Prange/Stern/BJMM variants (BJMM's representation technique also
needs `m` large to beat Stern, so the whole family dies together).

`RESULT swarm117_moonshot30 verdict=KILLED isd_syndrome_dim=1 passer_rate=1.7e-7 span_C19=5/6 delta_paid=0 closes=0 grh=1 EXIT:0`

## Friction footer

- Friction: moonshot numbers 11/18/22/25–29 not yet on disk (in
  flight), so distinctness vs those lanes rests on the grep over
  present files + theories/B1–B50; parent should re-check title
  collisions when the missing lanes land. Smallest fix: lanes claim
  their one-line title in a shared ledger before testing (cf.
  `drafts/swarm116_moonshot_ledger.md` pattern).
- No other friction: novelty grep + cheap test + write took one pass,
  no Lean/GHA/git touched, caps untouched.
