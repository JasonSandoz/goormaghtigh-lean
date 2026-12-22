# swarm119 moonshot161 (swarm117 series) — Circuit complexity / Håstad switching lemma + random restrictions (AC0, decision-tree depth) for the missing generator

Status: **KILLED** (cheap exact test + direction-of-implication
argument). No Lean/GHA/git. delta_paid=0, closes=0. Nothing here
touches saturation, cond2, Coleman fusion, or delta_class.

## Distinctness

Checked titles of swarm117 moonshots 1–160 (159 = quasi-Monte
Carlo, 160 = Petri nets, both landed during this lane) and grep for
`hastad|switching lemma|circuit complexity|Razborov|Smolensky`
over moonshots and theories/theories2 (B1–B50): no hit outside this
file. Nearest neighbours are different mechanisms: 22 ROBDD
knowledge compilation (a data structure for the predicate, no
restriction/lower-bound theory), 28 Boolean Fourier/Walsh +
Goldreich–Levin (spectrum recovery, not AC0 depth), 33 A*
branch-and-bound (search order), 73 Kalman/D-optimal sensor
placement (which prime to query), 127 property testing/BLR
(query-access linearity testing), 134 communication complexity /
fooling sets (two-party lower bounds for the certificate). This
lane is specifically: single-party AC0 circuit depth, Håstad's
switching lemma, and random restrictions collapsing a shallow
circuit to a small DNF / shallow decision tree.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim):
t12 6/7, t17 4/5, t18 10/11, C19 5/6. Let `P(u)` be the Boolean
predicate on the bits of a Mumford coefficient box: "`u` survives
the prime screens AND `sigma(u)` lies outside the known span"
(the quotient is 1-dimensional, so the second clause is
`phi(sigma(u)) = 1` for the unique nonzero linear functional
`phi` vanishing on the known span). Hope: `P` is computed by a
small, shallow AC0 circuit (AND/OR/NOT, unbounded fan-in) — each
screen is a fixed finite condition, the AND over screens is one
more layer. Then Håstad's switching lemma says a random
restriction (fix each bit w.p. `1-p`, leave alive w.p. `p`)
collapses a depth-`d` circuit to a decision tree of depth `s`
except with probability `<= (O(p d))^s`, i.e. to a DNF with few
terms. Enumerate the surviving DNF terms over a handful of
restrictions: either a term exhibits a witness `u` (missing
generator found), or the terms provably cover the box with
`P = 0` (saturation-flavoured certificate) — both at cost far
below box enumeration. Sensitivity / block-sensitivity bounds
would similarly cap how many coordinates a certificate must read.

## Cheap exact test

The obstruction is already in the linear core. In Selmer
coordinates `x in F2^n` (`n = kerDim`), "outside the known span"
is exactly parity-type: `phi(x) = sum_{i in supp(phi)} x_i mod 2`,
a parity function. Exact computation (inline Python, EXIT:0):

| slice | n=kerDim | sensitivity | min DNF terms | cubes checked |
|---|---|---|---|---|
| t17 | 5 | 5 | 16 = 2^4 | 243 |
| C19 | 6 | 6 | 32 = 2^5 | 729 |
| t12 | 7 | 7 | 64 = 2^6 | 2,187 |
| t18 | 11 | 11 | 1,024 = 2^10 | 177,147 |

Sensitivity is full (`= n`) at every input: flipping any single
coordinate flips `phi`. Every cube with a free coordinate contains
both parities (verified for all `3^n` cubes via the witness pair
`x, x+e_i`), so every DNF implicant is a minterm and the minimum
DNF has exactly `2^(n-1)` terms; decision-tree depth is exactly
`n`. Random restrictions do not collapse it at all: for parity_7,
every restriction leaving `k` variables alive (all choices of alive
set and all assignments to the rest, enumerated) is parity_k or
its negation, with sensitivity/DT-depth exactly `k` and DNF terms
exactly `2^(k-1)` for `k = 1..7` (table: k=3 -> depth 3, 4 terms;
k=5 -> depth 5, 16 terms; k=7 -> depth 7, 64 terms). Depth `<= s`
requires leaving `<= s` variables alive, i.e. fixing almost
everything — covering the box then needs exponentially many
restrictions, which is box enumeration again.

Screen-flavoured component, same story: `MOD_3` (sum of bits
`== 0 mod 3`, the shape of a mod-`p` local condition) has exact
decision-tree depth `= n` for `n = 5, 6, 7, 9, 11` (memoised exact
recursion). This matches the classical obstructions pointing the
wrong way: parity is not in AC0 at all (Håstad), and
`MOD_q notin AC0[p]` for distinct primes `p, q`
(Razborov–Smolensky) — a predicate built from mod-`p` screens for
many `p != 2` plus a parity clause is the canonical hard case for
AC0, not a small-circuit case.

```
RESULT moonshot161 parity_sensitivity=full minDNF=2^(n-1) restriction_collapse=0 MOD3_DTdepth=n verdict=KILLED EXIT:0
```

## Why killed (three independent reasons)

1. **Direction of implication.** Circuit lower bounds certify that
   no small circuit exists; they never synthesise a witness.
   Witness extraction needs the *upper* bound (an actual small
   DNF/decision tree to enumerate), and the parity core proves
   that upper bound false in coordinates: `2^(n-1)` DNF terms is
   half the coordinate space.
2. **No restriction collapse.** The switching lemma's conclusion
   fails maximally on the core predicate (depth stays `= k` under
   every restriction), so the proposed enumeration scheme
   degenerates to enumerating the box — the existing screen
   search, with extra notation.
3. **No transfer to box bits anyway.** `phi` is parity in Selmer
   coordinates, but `sigma(u)` is nonlinear in the Mumford box
   bits, so even a hypothetical small circuit for `phi` would say
   nothing about `P(u)`; and a small decision tree for `P` would
   just be an ordering of screens/coordinate queries, already
   covered by 33 (A*) and 73 (sensor placement). The mechanism
   adds no new candidate, no independence certificate, and no
   saturation/cond2/Coleman/delta payment.

Revival condition (not met, not expected): a proof that `P(u)` on
box bits has polynomial-size constant-depth circuits *despite* its
parity/MOD_p components — that would contradict the spirit of
Håstad/Razborov–Smolensky and would itself be the breakthrough,
not a tool for this one.

## Friction

- First exact-test draft enumerated all `3^11` cubes against all
  `2^11` inputs and backgrounded past 150s with no output; killed
  it and reran with the witness-pair cube check (same exact claim,
  ~8s). Rule: estimate `3^n * 2^n` before launching a "cheap" test;
  cheap means the smarter exact argument, not brute force at the
  largest slice first.
- Moonshots 159/160 were title-only when this lane started and
  landed mid-lane (QMC, Petri nets); distinctness was rechecked
  against their final titles before filling. Rule: re-read the
  two newest sibling titles immediately before writing the
  distinctness section, not only at lane start.
