# swarm117 lane83 moonshot22 — Knowledge compilation: ROBDD for the missing-generator predicate

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script in `/tmp/m22_test.py`). **A killed
moonshot is not progress:** H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1–10,12–16,19}.md` for
`binary decision`, `knowledge compilation`, `ROBDD`,
`Bryant`, `zero-suppressed`, `sentential decision`:
**zero hits** (raw `BDD` hits are all the unrelated `BDDF`
gate). Distinct from swarm117 moonshots 1–19 and B1–B50:
moonshot7 (CDCL/SMT bit-blasting) *searches* the bit system
with a solver; this *compiles* the predicate once into a
canonical DAG (ROBDD) over the coefficient bits, after which
emptiness, counting, extraction of a generator, and
existential quantification over `v` are all linear in the DAG
size — and the DAG itself would be a checkable certificate.
No solver, no search, no characters, no real relaxation.

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3`, genus 18, span 5/6,
missing functional `c5+c6=1`. A closing generator is monic
Mumford `u` (deg `m=14`, coeffs in `[−3,3] ∩ Z`, 3 bits each)
with `v ∈ Z[y]`, `deg v < m`, `u | v²−f`. Hope: build the
ROBDD of the predicate `P(c,v) = [remainder of v²−f mod u
is 0]` over the coefficient bits (arithmetic mod `2^k` for
`k` large enough, or bounded-integer arithmetic), quantify
out `v` (and `q`) by BDD existential abstraction, and read
off whether any `c` in the box survives — ideally with the
kernel-coord condition conjoined. Compilation replaces the
crack lanes' box enumeration with one canonical object;
BDDs are famously tiny for structured predicates (adders,
comparators, parity) even at hundreds of variables.

## Cheap test (run, `/tmp/m22_test.py`, EXIT:0)

Own ROBDD implementation (unique table + memoised `ite`),
arithmetic as bit circuits. Two measurements.

**1. Sanity / Bryant scaling.** Middle output bit of an
`n×n` multiplier, interleaved variable order:

```
n=2:7  n=4:34  n=6:167  n=8:926  n=10:5246   (×~2.36 per bit)
```

Consistent with Bryant's theorem: the middle bit of
multiplication has ROBDD size `2^{Ω(n)}` for *every*
variable order — arithmetic predicates with genuine
variable×variable products are exactly where BDDs die,
unlike adders/parity. The Mumford predicate is saturated
with such products: `v_i·v_j` in `v²`, and in the division
every step multiplies a BDD-valued leading coefficient by
each `c_i`.

**2. Toy Mumford predicate, mod 8.** `u` monic deg `m`,
`v` deg `<m`, coeffs in `Z/8` (3 bits), `f = 4R_{2t}−3`,
predicate = remainder of `v²−f` mod `u` vanishes in
`(Z/8)[y]`; vars interleaved `c_i,v_i`, bits LSB-first.
`joint` = ROBDD nodes for `P(c,v)`; `proj` = nodes after
quantifying out `v`; `table` = total distinct nodes created
during construction (the real cost):

```
t=6 m=4 vars=24 joint=857  proj=120 table=109,369    1.5s
t=7 m=5 vars=30 joint=1931 proj=195 table=2,654,479 71.3s
```

The final DAGs grow gently (×2.3, ×1.6 per unit `m`) — but
**construction** explodes: the node table grows ×24 for
`m=4→5`, because intermediate arithmetic BDDs (products of
coefficient-functions during division) are vastly larger
than the final predicate. Extrapolating even a charitable
×10 per unit `m` to the real `m=14` gives a table of
`~2.7×10^{15}` nodes; at the observed ×24 it is `~10^{19}`.
And this toy is far easier than the real predicate in three
ways, each of which only worsens compilation:

- **Mod 8 only.** Exactness over `Z` needs the remainder to
  vanish over the integers, not mod 8: `v,q` coefficients
  are unbounded a priori, so one needs a modulus/bound
  argument plus wider bit-vectors; every extra bit of
  coefficient width feeds the Bryant obstruction.
- **No kernel-coord condition.** `c5+c6=1` is `F₂`-linear in
  Selmer coords obtained by factorisation/discrete log,
  with no known expression as a Boolean circuit in the
  `c_i` bits at all (same obstruction as moonshot19) — so
  even a compiled `P` cannot be conjoined with the one
  condition that matters.
- **Payoff ceiling.** A compiled `P` would only re-decide
  box emptiness/existence, which the crack lanes already
  enumerate; it says nothing about `delta_class`,
  saturation, or Coleman.

Caveats, stated plainly: this is a naive Python ROBDD, one
variable order, no complement edges or dynamic reordering.
A CUDD-class implementation might buy 10–100× in constants;
it does not buy the `≥10^{9}`× needed, and Bryant's theorem
is the reason to believe no variable order rescues an
arithmetic predicate of this shape. (Variants ZDD/SDD/
d-DNNF were not tested; they share the arithmetic-product
obstruction in expectation, but that is not claimed as
proved here.)

```
RESULT moonshot22 bryant_midbit_growth=x2.36/bit
  mumford_mod8_m4 joint=857 proj=120 table=109369
  mumford_mod8_m5 joint=1931 proj=195 table=2654479
  table_growth=x24_per_m extrapolated_m14>=1e15 verdict=KILLED EXIT:0
```

**Verdict: KILLED.** Do not staff ROBDD/knowledge-compilation
of the missing-generator predicate (or of integral points
on `C_t`): the compiled DAG might be small, but constructing
it through variable×variable arithmetic intermediates blows
up exponentially in `m` already at mod 8, the exact-integer
and kernel-coord conditions cannot even be expressed in the
same circuit, and the payoff ceiling was box-emptiness only.

## Friction footer

- First toy used mod 4 and returned `proj=0` (constant-true):
  `f = 4R_{2t}−3 ≡ 1 (mod 4)`, so `v=1` satisfies
  `u | v²−f` for every `u` — a degenerate toy that would
  have falsely suggested BDDs are trivial here. Rule: before
  trusting a toy scaling test, check the toy predicate is
  not constant/degenerate at the chosen modulus (here:
  need `2^k` with `4 ≢ 0`, i.e. `k≥3`).
- Naive-Python constants are ~100× off CUDD; the kill rests
  on the ×24-per-`m` table growth + Bryant, not on wall
  time. Future compilation-style moonshots should report
  intermediate-object growth, not just final-object size —
  the final DAGs here looked deceptively tame.
