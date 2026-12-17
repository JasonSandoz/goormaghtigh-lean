# Composite-base sieve audit — H1 residue a composite in [3,100]

Python only, zero Lean checks, nothing submitted. Equation
`(a-1)u^2 + (3a+1) = 4a^M`, `u = 2b+1` odd, `M` odd `>= 15`
(`m0 = (M-1)/2 >= 7`). Composite (non-prime-power) `a in [3,100]`:
64 bases
`6,10,12,14,15,18,20,21,22,24,26,28,30,33,34,35,36,38,39,40,42,44,45,46,48,50,51,52,54,55,56,57,58,60,62,63,65,66,68,69,70,72,74,75,76,77,78,80,82,84,85,86,87,88,90,91,92,93,94,95,96,98,99,100`.

## 1. Small-modulus sieves: 0 kills, and provably cannot kill

Searched, per `a`, for a modulus `m` with
`{(a-1)u^2+3a+1 mod m : u odd}` disjoint from
`{4a^M mod m : M odd >= 15}` (RHS set computed exactly by cycle
detection on `a^M mod m`, step `*a^2`):

- all `m <= 512`, prime powers `<= 20000`, `a, a^2, a^3`,
  `3a+1, (3a+1)^2, a+-1` and squares, products of two coprime
  prime powers `<= 5000`: **0/64 killed**.
- prime moduli `p <= 200000` with `a^60 = 1`, `a^84 = 1`, or
  `a^90 = 1 mod p` (small order), tested via Legendre symbol over
  the coset `a<a^2>`: **0/64 killed**.
- combined Skolem sieve (single `M`, greedy CRT over primes
  `p <= 20000` with `ord_p(a^2) <= 60`, combined period
  `L <= 200000`): **0/64 killed**, but surviving `M`-class density
  crushed to `~1e-4` (typically 2–50 classes mod `L ~ 1e5`).

This is not a search failure; it is a theorem. The equation has
the exact solutions `(M,u) = (1,1)` and `(3,2a+1)`. Hence for any
modulus `m` coprime to `a`, every `M = 3 mod ord_m(a)` (resp.
`1 mod ord_m(a)`) with `u = 2a+1` (resp. `u = 1`) satisfies the
congruence, however large `M` is. Any congruence sieve using
moduli coprime to `a` therefore leaves the trivial classes
`M = 1, 3 (mod period)` alive forever — the same 0%-ceiling
phenomenon as H2 congruence thinning. The combined sieve only
forces `M` into a thin union of classes near `1, 3 mod L`; it can
never exclude a base. (Moduli sharing a factor with `a` were also
searched above; none killed either.)

## 2. Quadratic reciprocity: 0 kills, conditions are trivial

- `p | a`: the congruence forces `((a-1)u)^2 = -(a-1)(3a+1)`
  mod `p^{eM}`, but `-(a-1)(3a+1) = 1 + 2a - 3a^2 = 1 mod a`,
  so the Legendre condition at every `p | a` is `+1` trivially
  (verified for all 64 bases). The splitting observation
  (`-(a-1)(3a+1) = 1 mod a`) cuts the wrong way: it guarantees
  local solubility at `p | a`, it does not obstruct.
- `p | 3a+1` (odd `p`, `p` not dividing `u` since
  `gcd(a,3a+1)=1`): `(a-1)u^2 = 4a^M mod p`, `M` odd, forces
  `legendre(a(a-1),p) = +1`. Checked all such `p` for all 64
  bases: **no violations, 0 kills**. (This is subsumed by the
  modulus-`p` sieve in §1 anyway.)

## 3. BGK tightened constants: the only lever that moves

Gate definitions (`moduleE-sanity-gate.md`): `m1 = ceil(2m0/7)`,
`m2 = m0+m1`, `C(k) = 2^(k+v2(k!))`, KEY
`a^(m0-m1) <= 4 binom(m1+m2,m1) C(m2) (1+1/a)^m1`, i.e.
`a^m0 <= 4 binom(m1+m2,m1) C(m2) (a+1)^m1` (NUM).

**Crude vs exact asymptotics.** The gate's
`G(a) = (1-t)ln a - (3+4t)ln2 - t ln(1+1/a)`, `t=2/7`, is the
*crude sufficient* margin (using `binom <= 2^(m1+m2)`,
`C(m2) < 4^m2`); it crosses zero at `a = 57`. The *exact* NUM
margin per `m0` tends to
`G_exact(a) = (1-t)ln a - t ln(1+1/a) - [(11/7)H(2/11) + (18/7)ln2]`
(`H` binary entropy in nats), crossing zero at `a ~ 34.4`:
`G_exact(35)=+0.004`, `G_exact(40)=+0.100`, `G_exact(57)=+0.355`,
`G_exact(65)=+0.450`, `G_exact(101)=+0.766` (vs crude `+0.422`).

**Exact NUM failures, `m0 >= 7`** (checked `m0 <= 5000`; positive
`G_exact` for `a >= 35` makes the failure set finite, tail
argument still owed for a proof):

| composite a | failing m0 >= 7 | i.e. surviving M |
|---|---|---|
| 62..100 (30 bases) | none | — excluded outright |
| 54,55,56,57,58,60 | {8} | M = 17 only |
| 51,52 | {8,11} | M = 17, 23 |
| 50 | {8,11,12} | M = 17, 23, 25 |
| 48 | {8,11,12,18} | M = 17, 23, 25, 37 |
| 45,46 | {8,11,12,15,18} | + M = 31 |
| 44 | {8,9,11,12,15,18} | + M = 19 |
| 42 | {8,9,11,12,15,18,25} | + M = 51 |
| 40 | {8,9,11,12,15,18,25,32} | + M = 65 |

**Delta side.** Exact D3 bound `delta <= C(m2)A0/(a-1)^(m1+1)`
(Round 12 Pure §4.2) evaluated exactly: max over `m0 >= 7` is
`0.0011` at `a=40`, `0.00037` at `a=57`, `0.00025` at `a=65`
(all at `m0=7`), far under `1/6`. So numerically delta is not
the obstruction for `a >= 40`; only its *crude formalizable
proof* breaks below `a = 65` (Pure §4.2/§8). At `a=35` the exact
delta bound diverges with `m0`, consistent with the `a ~ 34.4`
exact-NUM threshold.

**Constant-factor tightening of C0** (divide RHS of NUM by `f`):
asymptotic cutoff unchanged (`log f / m0 -> 0`); transient
smallest `a` with no NUM failure at any `m0 >= 7`:
`f=1: 61`, `f=2: 53`, `f=4: 46`, `f=8: 42`, `f=16: 39`,
`f=64: 35`. But this is on top of exact NUM; relative to the
crude `a <= 100` ship target, merely formalizing exact
`binom`/`C(m2)`/delta bounds (no new cancellation) already buys
most of the gain, at higher formalization cost than the crude
one-line bounds — exactly the tradeoff Pure §8 prices.

## Survivors / irreducible core

- **Sieve + reciprocity: all 64 survive**, provably for
  coprime-modulus methods. Do not spend Lean checks on
  congruence certificates for these bases.
- **Conditional on formalizing exact-NUM + exact-delta BGK**
  (not currently in the crude sprint plan): 30 composite bases
  `a >= 62` die outright; `54..60` die except fixed `M=17`;
  `40..52` die except the finite `M` lists above. Remaining
  irreducible core: **28 composite bases `a <= 52`**
  (`6,10,12,14,15,18,20,21,22,24,26,28,30,33,34,35,36,38,39,40,42,44,45,46,48,50,51,52`,
  with `40..52` only at the listed fixed `M`), plus fixed-`M`
  exceptions at `54..60`.
- Fixed-`M` exceptions (`M=17` etc.) are Runge/discriminant
  territory, not BGK; note BGK §5.1's own exceptions are
  `(M,a)=(9,40..108)`, `(37,40)` — different mechanism, already
  Runge-discharged / discriminant-checked per Round 12.

## Soundness caveats

- Sieve exclusions would have been sound (exact RHS cycle sets,
  `u` odd enforced mod `2m`, Legendre lift to odd `u` via CRT
  mod `2p`); there were none. Non-exclusion is proved, not just
  observed, for coprime moduli.
- BGK numbers are numerics, not proof: exact NUM checked to
  `m0=5000` with `lgamma` floats (margins at failing/passing
  boundary `m0` are not razor-thin except `a=35` asymptotics);
  tail beyond 5000 relies on `G_exact > 0` plus a step-induction
  not verified here. Delta values are the D3 upper bound
  evaluated in floats, assuming Round 12's delta identity (D2).
  Other BGK modules (term integrality, `Q1` odd, convolution
  vanishing) are assumed `a`-independent per Round 12; if any
  secretly needs `a >= 65/101`, the `a >= 62` claim shrinks.
- Nothing here closes any base in Lean today. The actionable
  content: (i) congruence/QR certificates are a dead end for the
  64; (ii) if the 64-base residue is worth shrinking, exact-
  constant BGK (cutoff ~61, exceptions at fixed `M`) is the
  lever, priced against Pure's crude `a<=100`-first advice.
