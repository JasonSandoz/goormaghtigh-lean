# Wave12 audit: finite elimination under a hypothetical C19 bound `y < 1.4e17`

Date 2026-12-19. No Lean run, no commit/push. Computation:
`drafts/h2_wave12_audit_finite.py` → `.out` (13 s, python3 + numpy).
Single target R1.H2.R1.H2, branch B `t = 19` (and `t = 13` comparison),
class `y % 36 = 20`, equation `x^2+x+1 = R_{2t}(y)`, i.e. with
`X = 2x+1`, `X^2 = f_t(y) := 4R_{2t}(y) - 3`, `deg f = 2t-1`, genus `t-1`.

## 0. Verdict

- **As a computation: feasible.** A segmented bitset sieve over the
  `N = 1.4e17/36 ≈ 3.89e15 = 2^51.8` candidates in class needs
  ~52–60 bits of local-density kill; the best 55 primes (`p ≤ 3539`)
  already give expected survivors `≈ 0.003`. Cost is
  `2.4–3.3e15` 64-bit word-ops naive, less with wheel-combining —
  order `10^3` core-hours in numpy-grade code, hours–days optimized
  CPU/GPU. It would almost certainly return "no survivors", but that
  is evidence, not a proof.
- **As a Lean certificate (standard-3 axioms): infeasible, by
  ~4–6 orders of magnitude.** Every certificate shape hits the same
  wall: a CRT/covering certificate balanced at modulus `M ~ N` must
  enumerate `≈ 2.0e12` surviving residue classes (greedy-optimal
  components; provable floor `6.9e9` classes from the efficiency cap
  below). A survivor-list certificate can shrink the list arbitrarily
  but then completeness = replaying the sieve over `3.89e15`
  candidates inside the kernel. `native_decide` replay is the only
  shortcut and it costs the `Lean.ofReduceBool` axiom, outside the
  standard-3 criterion.
- **C13: `q = 1.74` gives no bound at all** (§5). The spectral slope
  only starts bounding `y` at `t ≥ 19`; at `t = 13` the denominator
  is `-0.397`, i.e. the inequality is vacuous at every `y`, for every
  `q` (slope is maximised near `q ≈ 1.7`). If some other method gave
  C13 the same `1.4e17` bound, finite elimination would be
  infeasible in Lean for the same reason (balance point
  `9.6e11` classes, slightly better densities than C19).
- Caveat on the hypothetical: the proved adapter constants
  (`slopeLB = 0.73639`, `radLossUB = 3.4032`, `constUB = 2.35`)
  already imply `log y ≤ 35.5`, i.e. `y ≲ 2.5e15` at `t = 19`
  (§5), ~56× stronger than `1.4e17`. Auditing at `1.4e17` is
  conservative; at `2.5e15` the balance point only drops to
  `~8e10` classes. Conclusion unchanged either way.
- The bound would have to improve to `y ≲ 5e11` before a covering
  certificate even reaches `1e8` classes (still heroic for the
  kernel), and to `y ≲ 1.5e9` for `1e6` classes. **Do not allocate
  waves to finite elimination; the Coleman/Mordell–Weil route is
  the only known certificate compression** (§4).

## 1. Local densities `rho_p`

Sieve condition at `p`: `f_t(y)` is a quadratic residue mod `p`
(incl. 0). `rho_p = #{a mod p : f_t(36a+20) QR} / p`; for `p ∤ 36`
this is `#{y mod p : f_t(y) QR}/p`. Computed exactly for all
667 primes `p ≤ 5000`, both `t`:

| | t=19 | t=13 |
|---|---|---|
| mean `rho_p`, `p≤5000` | 0.5038 | 0.5033 |
| sd | 0.0263 | 0.0229 |
| min | 0.393 at p=89 | 0.321 at p=53 |
| max | 0.759 at p=29 | 0.766 at p=47 |
| mean, `1000≤p<5000` | 0.5010 | 0.5016 |

So `rho_p ≈ 1/2` as Weil predicts
(`rho_p = 1/2 + (z+S)/2p`, `|S| ≤ (2t-2)√p`), with useful
fluctuations at small/medium `p`. Small primes are often *bad*
(t=19: `rho_5=0.600, rho_7=0.714, rho_29=0.759`); cherry-picking
matters. Best primes t=19: `89:0.393, 191:0.398, 173:0.428,
233:0.442, 137:0.445, …`. The factor primes `p ≡ 1 mod 19`,
`p ≡ 2 mod 3` (where `p | Φ_19(y)` or `p | Φ_38(y)` forces
`X^2 ≡ -3 mod p`, unsolvable — 36 root residues killed) show up
naturally: `191:0.398, 419:0.473, 647:0.476, …`. For t=13 the
analogous prime `53` (`53 ≡ 1 mod 13`, `≡ 2 mod 3`) is the single
best prime, `rho = 0.321`. These are already inside `rho_p`; there
is no extra factor-prime sieve on top.

Prime powers (density in `n`, `y = 36n+20`): 2-adic gives nothing
(density 1.000 to `2^10`; `f ≡ 1 mod 8` on the class). **3-adic is
the strongest single component**: density `2/3` mod 27 (period 3
in `n`), `4/9` mod 81 (period 9), `0.407` mod 243, `0.379` mod
`3^7` — identical for t=13 and t=19. Other prime powers give
modest extra kill over `p` (t=19: `7: 0.714→0.592` at `7^2`,
`11: 0.636→0.554`, `13: 0.538→0.468`; `5^k`: no gain), useful for
sieve passes, useless for certificate efficiency (period grows
faster than bits).

## 2. Expected survivors and sieve cost (computation)

Bits killed `= -log2 ∏ rho_p`; need `> 51.8` bits for expected
survivors `< 1` (heuristic independence across `p`):

| strategy | t=19 | t=13 |
|---|---|---|
| primes in order, `p≤113` (28) | 23.9 bits, E≈2.6e8 | 25.1 bits, E≈1.1e8 |
| primes in order, `p≤239` (50) | 45.8 bits, E≈62 | 47.1 bits, E≈25 |
| primes in order, `p≤337` (66) | 62.2 bits, E≈7.5e-4 | 63.0 bits, E≈4.4e-4 |
| best-`rho` 40 primes | 44.4 bits, E≈165 | 44.2 bits, E≈196 |
| best-`rho` 50 primes | 55.0 bits, E≈0.11 | 54.7 bits, E≈0.13 |
| best-`rho` 55 primes | 60.2 bits, E≈0.0029 | 60.0 bits, E≈0.0035 |

Independence validated empirically: sieving `n < 2e7` (t=19,
primes in order) tracks `N·∏rho_p` closely (after 15 primes:
5643 alive vs 5640 expected; 20 primes: 330 vs 318; 25: 11 vs
8.3; 35 primes: 0 alive). Any actual survivors past ~55 bits are
checked directly (`f(y) ~ 10^618`, integer sqrt trivial), so the
computation terminates with a definite answer regardless of the
heuristic.

Cost: unsegmented bitset is `N/8 = 486 TB`; segmented (blocks in
cache, AND precomputed period-`p` patterns) is
`(N/64)·passes = 6.1e13` word-ops per pass, `2.4e15` (40 passes)
to `3.3e15` (55 passes) naive. Combining components into a wheel
modulus `M ~ 2^20–2^30` packs ~4–6 bits per pass (avg efficiency
~0.2 bits per `log2 M`, §3), cutting to ~10–14 passes; switching
to a sparse survivor list after ~25 bits (`~1e8` survivors) makes
the tail free. Benchmark on this VM: numpy uint64 AND
`1.0–2.6e9` word-ops/s single core (memory-bound). So naive
`~10^3` core-hours, optimized/GPU hours–days. **Computation is
not the bottleneck. Certification is.**

## 3. CRT / covering certificates: the peak-classes wall

Pure covering can never close the problem: for any modulus `M`
there is a surviving class (CRT: `y ≡ 20 mod 36`, `y ≡ 0 mod p`
for `p ∤ 36` gives `f(y) ≡ 1`, a QR; 3-adic surviving class
exists by §1). The bound `y < 1.4e17` is essential, and using it
costs the balance point:

A certificate that sieves by components of periods `m_i` and
densities `rho_i` must either enumerate the
`S = ∏ (rho_i m_i)` surviving classes mod `M = ∏ m_i` (completeness
by CRT) or enumerate the `L = N ∏ rho_i` surviving candidates in
the interval (completeness by replay). `S` grows and `L` shrinks
as components are added; they cross at `M ~ N`, where both are
`≈ N^{1-eff}`, `eff` = avg bits per `log2(period)`.

Component efficiencies (bits / `log2` period): best is the 3-adic
component, `eff = 0.369` (period 9, density 4/9); then `p=5`:
0.317; everything else `≤ 0.29`, and Weil caps `p > 5000` at
`eff ≤ 0.165` (t=19) / `0.130` (t=13), falling. Hence **any**
covering certificate has peak `≥ N^{1-0.369} = 6.9e9` classes even
if every component matched the best efficiency ever observed.
Greedy-by-efficiency (actual components) gives:

| | t=19 | t=13 |
|---|---|---|
| balance `log2 M` | 51.3 | 51.2 |
| bits at balance | 11.0 | 12.0 |
| surviving classes `S ~ L` | **2.0e12** | **9.6e11** |
| avg efficiency | 0.214 | 0.234 |

`2e12` classes means a proof term / `decide` evaluation with
`≥ 2e12` entries (tens of TB at best) and `≥ 2e12` kernel steps.
Even the `6.9e9` floor is 2–4 orders past anything the kernel can
check (existing repo certificates are `decide` over residue systems
of size `≤ ~1e3`–`1e5`; `1e8` entries would already be a
multi-GB proof term and days of kernel time under optimistic
`1e6`–`1e7` simple steps/s). Inverting: certificate size `1e6 /
1e8 / 1e10` classes corresponds to max `y`-bound
`1.5e9 / 5.4e11 / 1.9e14` (t=19; t=13: `2.5e9 / 1.0e12 / 4.1e14`).
`1.4e17` overshoots the `1e10`-class bound by ~750×.

Survivor-list variant: sieve to ~42 bits, list `~1e6` survivors
each with a killing prime — list itself is fine, but proving the
list complete is exactly the sieve replay over `3.89e15`
candidates. Reflection tricks don't compress it: encoding the
bitset as a `Nat` literal is 486 TB; generating patterns by
arithmetic (`g·(2^{kp}-1)/(2^p-1)`) makes the kernel do GMP
multiplication/division on `3.9e15`-bit intermediates (486 TB RAM
per number); blocking into `2^26`-bit chunks gives `5.8e7` blocks
whose per-block kernel overhead plus `~19 PB` of pattern traffic
is still hopeless, and any `Array Bool` sieve function evaluated
by `decide`/`rfl` is `≥ N` kernel steps. `native_decide` would run
the segmented sieve in compiled code (feasible, §2) but introduces
`Lean.ofReduceBool` — not standard-3, so not submittable under the
current criterion. A hash/Merkle commitment doesn't help: the
kernel must still verify the preimage computation.

## 4. Other methods under the bound

- **Stronger local conditions**: none available beyond QR mod
  `p^k` (§1 gains included). Per-factor Eisenstein norm conditions
  (`Φ_19(y)`, `Φ_38(y)`, `y+1` each a norm from `Q(ω)` up to small
  gcd factors) give no mod-`p` condition for `p ∤ R`: the norm
  `F_{p^2}^× → F_p^×` is surjective for inert `p`. For `p | R`,
  `p ≡ 2 mod 3` is already killed by QR mod `p`. Primitive-divisor
  (Bang–Zsigmondy) conditions are likewise already encoded in
  `rho_p` at factor primes.
- **Height / Baker / Thue**: point height `log X ≈ 18 log y ≈ 710`.
  Eisenstein factorisation leads to unit equations / Thue equations
  of degree ~18 with coefficients `~y^9 ~ 1e154`; LLL-based Thue
  solving at that size is not feasible, and linear-forms-in-logs
  bounds are astronomically larger than `1.4e17`, not smaller.
- **Modular method**: genus-18 curve, Jacobian simple (wall1
  draft); no Frey-curve / isogeny descent available.
- **Chabauty / Mordell–Weil sieve**: the only known compression —
  rank `≤ 6` (GRH) vs genus 18 means residue disks mod `p`
  intersected with the MW image kill far more than `rho_p ≈ 1/2`
  per prime, and the certificate is group-theoretic, not
  enumerative. But that is precisely the existing Coleman/Selmer
  route; the `y`-bound neither replaces it nor is needed by it,
  and there is no Jacobian/MW formalisation in Lean to replay a
  MW sieve with. The bound's only use there is as a sanity check
  on heights.

## 5. Spectral `q` arithmetic: C13 gets nothing, C19 already bounded

Adapter inequality:
`(S_+(q) - 2/3)·t·log y ≤ (7/6 + rad(q)/(2t-1))·log y + constUB`,
`S_+(q) = 2(α√q - 1)/(q-1)`, `α = (4/3)^{-1/8}`,
`rad(q) = 2α√q/(q-1)`, `constUB = 2.35`. `S_+` is maximised at
`q ≈ 1.7` (`S_+ = 0.73653`); `q = 1.74` gives `0.73648`, barely
above `q = 7/4`'s `0.73640`. Denominator
`D(t) = (S_+ - 2/3)t - 7/6 - rad/(2t-1)` at `q = 1.74`:

| t | D(t) | bound |
|---|---|---|
| 13 | **-0.397** | none, at any y |
| 18 | -0.008 | none, at any y |
| 19 | +0.067 | `log y ≤ 35.1`, `y ≤ 1.8e15` |
| 20 | +0.141 | `y ≤ 1.6e7` |
| 21 | +0.216 | `y ≤ 5.4e4` |
| 22 | +0.289 | `y ≤ 3.4e3` |

So no choice of `q` bounds `t ≤ 18`; C13 finite elimination has
no input bound from this route, full stop. (If a bound
`y < 1.4e17` for C13 arrived from elsewhere, §§1–3 apply verbatim
with slightly better densities: balance `9.6e11` classes, still
infeasible.) Note also the `t=19` line: the existing proved
constants already give `y ≲ 2.5e15` (`q=7/4`), stronger than the
hypothetical `1.4e17` — worth confirming which assembly the
`1.4e17` figure came from, but it doesn't affect the verdict
(balance point `~8e10` classes at `2.5e15`, still ≥4 orders past
kernel feasibility).

## 6. Recommendation

1. Do not pursue finite elimination as a Lean closure route for
   C19 (or C13) at any bound `≳ 1e12`. The certificate-size floor
   `N^{0.631}` (efficiency cap) kills it independent of sieve
   cleverness.
2. Optionally run the §2 sieve once outside Lean as a
   no-solutions sanity check up to the proved `2.5e15` bound
   (~50× cheaper than `1.4e17`: `~5e13` word-ops, core-hours) —
   evidence for the Coleman route's correctness, labelled as
   computation, not proof.
3. Revisit only if (a) a bound `y ≲ 1e11` appears, or (b) the
   submission criterion ever accepts `native_decide`
   (`Lean.ofReduceBool`), in which case §2 closes C19 outright.
