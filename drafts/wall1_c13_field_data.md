# Wall 1 — C13 descent-field data (computed 2026-12-19)

Swarm draft, disjoint scope (this file only). No Lean run, no push;
work stays uncommitted until the two walls are finished.
All numbers below were computed in this session with Python/sympy
1.12 from the polynomial as defined in the repo; method stated per
item so each number is reproducible. No class-group, Selmer, rank,
or regulator number is claimed: none was computed, and none is in
the repo at `1c3418e` (`drafts/branchB_wall1.md`, STATUS.md).

## 0. The polynomial, verified from repo

`ct_uniform_unit_selmer.lean:24-25` defines, for general `t`,

    g2t t z = z^(2t-1) + 4 * sum_{i=0}^{2t-2} z^i

At `t = 13` (curve C13, `n = 26`, genus `g = 12`):

    g26(z) = z^25 + 4*(z^24 + z^23 + ... + z + 1),   degree 25.

Descent field `K = Q[z]/(g26(z))`, degree 25 if irreducible (§3).

Context: C13 has **no spectral height bound** (adapter coefficient
at `t = 13` is negative, `drafts/branchB_wall1.md` §4), so Wall 1
binds first here. Exact-3 at `p = 2` needs
`dim Sel^(2) <= g - 2 = 10`. The brief's fake 2-Selmer dim 3 is
**not in the repo**; *if* it imports as stated and the identity
`dim Sel = fake + dim ker psi` holds with that normalisation, then
`dim ker psi <= 7` would suffice — vanishing `ker psi = 0` /
`Cl_K[2] = 0` is not required. Normalisation (D0/torsion counting,
unit-only vs full) must be pinned on import before this arithmetic
is used.

## 1. Discriminant: exact value and full factorisation

`sympy.discriminant(g26, z)` (resultant-based, exact integer):

    disc(g26) = 6229452574762883488076393685119661218338902381861403623424

58 digits, 192 bits, `log10 = 57.794`, positive (consistent with
signature `(1, 12)`: sign `= (-1)^r2 = (+1)`).

Factorisation (trial division to 1e5, then Pollard rho on the
39-digit cofactor; total factoring time under 10 s in Python —
the cofactor was **not** hard; the brief's large-unfactored-cofactor
obstruction does not apply to this polynomial discriminant):

    disc(g26) = 2^48 * 269^2 * 538073 * 1167482317
                * 3456875449 * 140841385373621

Product re-multiplied and checked equal to the discriminant.
Each factor is prime (`sympy.isprime`; all factors `< 2^64`, where
its deterministic Miller-Rabin bases make this a proof, not a
probabilistic claim). Factor sizes: 269 (3 digits), 538073 (6),
1167482317 (10), 3456875449 (10), 140841385373621 (15).

Caveat: this is the **polynomial** discriminant
`disc(g26) = [O_K : Z[z]]^2 * d_K`. The field discriminant `d_K`
and the index are not yet separated (§4).

## 2. Signature, unit rank, real root

- Real roots: exactly **1** (sympy Sturm count
  `Poly.count_roots(-oo, oo) = 1`; isolating interval `(-4, -3)`,
  and `g26(-3) = 1`, `g26(-4) < 0`). The real root lies just left
  of `-3` since `g26(-3) = 1` with large derivative there.
- Signature: `(r1, r2) = (1, 12)`.
- Unit rank: `r1 + r2 - 1 = 12`. Any fundamental-unit computation
  must produce 12 independent units and saturate them; this, not
  the discriminant size, is the expected bnfinit bottleneck (§5).
- `gcd(g26, g26') = 1` over Q (separable, as char 0 requires;
  discriminant nonzero confirms).

## 3. Irreducibility

Three independent evidences, strongest first:

1. **Newton polygon at 2 (human-checkable proof).** Coefficients:
   `a_0 = ... = a_24 = 4` (`v2 = 2`), `a_25 = 1` (`v2 = 0`).
   Newton polygon points `(i, 2)` for `0 <= i <= 24` and `(25, 0)`;
   lower hull is the single segment `(0,2)-(25,0)`, slope `-2/25`,
   since every intermediate point has height 2, strictly above the
   segment. `gcd(25, 2) = 1`, so `g26` is irreducible over `Q_2`,
   hence over Q. Corollary: 2 is **totally ramified** in K —
   one prime above 2, `e = 25`, `f = 1`, `v2(z) = 2/25`.
2. **Mod-p factor degrees** (sympy `factor_list` mod p; p not
   dividing the discriminant, so degrees are separable factor
   degrees): mod 7 degrees `[24, 1]`, mod 11 degrees `[23, 2]`.
   A rational factor degree must be a sub-sum of both lists;
   common possibilities are only 25. Hence irreducible.
   Further patterns for the record: mod 3 `[3x8, 1]`,
   mod 5 `[10, 10, 5]`, mod 13 `[10, 8, 4, 2, 1]`,
   mod 17 `[24, 1]`, mod 19 `[14, 7, 3, 1]`,
   mod 23 `[19, 3, 1, 1, 1]`, mod 29 `[17, 6, 2]`,
   mod 31 `[16, 5, 3, 1]`. (Mod 2, `g26 = z^25`; useless, and
   consistent with total ramification.)
3. sympy `factor_list` over Q returns `g26` as a single factor.

So `K = Q[z]/(g26)` is a degree-25 field, signature `(1, 12)`.

## 4. Ramified primes and the index problem

Ramified primes divide `d_K`, and `d_K | disc(g26)`, so they are
among `{2, 269, 538073, 1167482317, 3456875449, 140841385373621}`.

- The four large odd primes occur to exponent **1** in
  `disc(g26)`. Since `disc(g26) = index^2 * d_K`, exponent 1 forces
  `v_p(index) = 0` and `v_p(d_K) = 1`: **all four are definitely
  ramified, tamely, with discriminant exponent 1** (one prime
  above each with `e = 2`, rest unramified, by the exponent count).
- `269` occurs to exponent 2: either `v_269(d_K) = 2` with
  `269 ∤ index`, or `v_269(d_K) = 0` (unramified) with
  `269 | index`, or `v_269(d_K)` even in between — only
  `v_269(d_K) ∈ {0, 2}` is possible. Undetermined here; needs a
  local integral-basis (Dedekind criterion) computation at 269.
- `2` occurs to exponent 48 and is totally ramified (§3), so
  `2 | d_K` with `v2(d_K)` even and `<= 48`. Local check:
  with `v_K` normalised by `v_K(2) = 25`, `v_K(z) = 2`, the
  derivative `g26'(z) = 25 z^24 + 4 * sum_{i>=1} i z^(i-1)` has
  `v_K(g26'(z)) = 48` (the `25 z^24` term, valuation 48, is the
  unique minimum; all other terms have valuation `>= 50`).
  `48/25` is not an integer, so `Z[z]` is **not** maximal at 2:
  `2 | index`, consistent with the repo's universal half-integer
  unit (`ct_uniform_unit_selmer.lean:16-18,65`). Exact
  `v2(index)` and `v2(d_K) = 48 - 2 v2(index)` need the 2-adic
  integral basis.
- Bounds: `|d_K| <= 6.23e57` (58 digits), root discriminant
  `|d_K|^(1/25) <= 205.1`. Lower bound from the four exponent-1
  primes: `|d_K| >= 538073 * 1167482317 * 3456875449 *
  140841385373621 = 305847920479251203690991144399949341889`
  (39 digits), root discriminant `>= 34.6`. Index is composed
  only of 2 and possibly 269, with `index | 2^24 * 269` from the
  exponents (and `2 | index` from above).

## 5. Norms of the standard elements

Exact, via `resultant(g26, h)` `= prod h(root)` (g26 monic), and
independently from `g26(0) = 4`, `g26(-1) = 3`, `g26(-3) = 1`:

    N(z)      = -4
    N(-1 - z) =  3
    N(-3 - z) =  1

So `-3 - z` is a unit of K (norm 1); `z` has norm `-4`, consistent
with total ramification at 2 (`(z)` is a power of the prime above
2 up to the index issue); `-1 - z` has norm 3, so the prime(s)
above 3 dividing it are principal of residue degree 1, and 3 is
unramified (`3 ∤ disc`). Also `g26(1) = 101`.

## 6. What PARI bnfinit at degree 25 would need

Not run here (no PARI on this machine); this is a requirements
statement, not a result.

- Input: `g26` as above. PARI must first compute the integral
  basis: index divisible by 2 (§4), possibly by 269; the 2-adic
  maximality computation in degree 25 with `e = 25` is the first
  step and determines `d_K` exactly (58-digit upper bound,
  root discriminant `<= 205` — small for degree 25).
- Factor base / relation search: Minkowski bound at the
  discriminant upper bound is `~2.5e20` (at the 39-digit lower
  bound, `~5.5e10`) — unconditional class-group proof by
  Minkowski enumeration is not the route. Under GRH, the Bach
  bound `12 * (ln |d_K|)^2 <= 212513` (at `ln |d_K| <= 133.08`)
  gives a factor base of primes up to about `2.1e5`, which is
  routine in size. **bnfinit output would therefore be
  GRH-conditional** (class group and fundamental units), and must
  be labelled as such in OBLIGATIONS.md, never absorbed.
- Units: rank 12, signature `(1, 12)`. Finding 12 independent
  units, the regulator, and 2-saturation is the expected hard
  part at degree 25; the small root discriminant helps but does
  not guarantee feasibility. Memory/time for bnfinit here are
  unknown until tried; budget a serial, time-boxed, memory-capped
  run and record the outcome either way.
- Unconditional certification (`bnfcertify`) is a separate,
  much larger step; the brief records full bnfcertify for C13 as
  a dead end (~3000 yr ETA, brief claim, not in repo). Do not
  retry without a new idea. Note the target is weaker than full
  certification: `dim ker psi <= 7` (§0) needs only a 2-rank
  bound on the relevant class/Selmer group, not `Cl_K[2] = 0`
  and not the full class group — but any GRH-conditional input
  to that bound stays a labelled hypothesis.
- Deliverables to import if bnfinit is run: exact `d_K`, index,
  integral basis, signature confirmation, class-group structure
  with GRH flag, fundamental units with regulator, and the
  2-part data needed for the fake-Selmer / ker psi computation,
  each with provenance (PARI version, command, time, memory).

## 7. Summary table

| Item | Value | Method |
|---|---|---|
| Polynomial | `z^25 + 4(z^24+...+1)` | repo `g2t` at t=13 |
| Degree / genus | 25 / 12 | definition |
| Irreducible | yes | Newton polygon at 2; mod 7/11 degrees; sympy |
| Signature | (1, 12) | Sturm real-root count = 1 |
| Unit rank | 12 | Dirichlet |
| disc(g26) | 6229452574762883488076393685119661218338902381861403623424 | sympy resultant |
| Factorisation | `2^48 * 269^2 * 538073 * 1167482317 * 3456875449 * 140841385373621` | trial + Pollard rho, <10 s |
| Definitely ramified | 2 (total, e=25), 538073, 1167482317, 3456875449, 140841385373621 (exp 1) | Newton; exponent parity |
| Undetermined | 269 ramified or index; exact v2(d_K), index | needs local integral basis |
| N(z), N(-1-z), N(-3-z) | -4, 3, 1 | resultant / evaluations |
| Root discriminant | 34.6 <= rd <= 205.1 | bounds on d_K |
| Class/Selmer/rank | **not computed, not claimed** | bnfinit not run; GRH caveat §6 |
