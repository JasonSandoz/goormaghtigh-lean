# Round 12 — PI synthesis: Phase One close H1

Principal Investigator, Seven-Agent Lab. Read: all ten `round11-*.md`
(PI, Pure, Architect, Skeptic, Computational, Outside, Quantum,
Quantum-ModuleD, FixedBase, Alpöge; 3,925 lines) + `alpoge-h1-scan.md`
(227 lines), plus `bgk1.lean`/`badprime.lean` on disk. **No Lean checks
run, nothing submitted, no desk/GitHub action.** CPU stays serial for
the main agent (File 2 Le-split resubmit running there).

Notation (Jay, fixed): `R_M(a) = R_N(b)`, `a` smaller base / longer
length `M`, `b` larger base / shorter length `N`; solutions
`(a,b,M,N) = (2,5,5,3), (2,90,13,3)`. **H1: `N=3`, `M` odd `≥5`,
`a≥3`** (`a=2` done, Ramanujan–Nagell on main). Desk H1/H2 files are
flipped: desk `x=b, y=a, n=M`; H3 files match Jay. Every statement
below is in Jay letters unless marked desk. Leases held: root,
`R1.H3`, `R1.H1.R2.H2`. File 1 = PR #303817; File 3 Runge packaged
(`M ∈ {5,7,9,11,13}` discharged for all `a`).

## 0. Headline decisions

1. **BGK paper gate: PASS, target `a ≤ 100`, not `a ≤ 39`, not
   `a ≤ 64` first.** Crude-constant redesign is verified on paper
   (Quantum, constants recomputed by me, §1). It is the only
   M-independent H1 bound available and the only H1 closure route
   short of Le. It does **not** close H1: it leaves 98 fixed bases.
2. **Cost divergence adjudicated: Architect/Quantum right, Outside
   refuted.** `1150–1950` lines / `18–32` checks, central `~1500/~24`.
   The 6–10-check estimate priced integrality, coefficient vanishing,
   and the δ identity at ~zero. **BGK will not land inside an 8-check
   budget**; the 8 checks below buy de-risking of the three hard
   modules (B, C, D) plus banked conditional interfaces, in an order
   where each check can kill the programme cheaply.
3. **Round 11 PI allocation is superseded by Phase One.** Its H2-first
   ranking (descents, orbit batch, BL QuadVal) was written before
   Jay's H1 order. Under Phase One those fronts have **zero H1 leaf
   value** and get **zero checks**, however real some of them now are
   (§4). `badprime.lean` (219 lines, 0 sorry by grep, unverified) is
   H2 and stays unverified this phase. Same for BL/`a=12`, Strategist
   H3, (4,10) Runge, M=6 Chabauty.
4. **Alpöge changes epistemics, not the plan** (§5): abc and effective
   Goormaghtigh finiteness are kernel-checked elsewhere, tower
   constants, thousand-file closures, wrong toolchain pin. Not
   importable, not desk-feasible, closes no leaf.
5. **Exact H1 residue after BGK `a≤100` + Runge** (the Phase One
   target statement, §6): `a ∈ [3,100]`, `M` odd `≥15`, `b>a`,
   `a ∣ b(b+1)`, `R_M(a) = b²+b+1` — 98 bases, of which exactly one
   (`a=5`) has an elementary finish in hand, three more (`8,33,37`)
   have descent+narrowing only, and 94 have no certificate at all.
   Full H1 closure still needs Le (closes all 98) or a per-base
   finisher programme that does not currently exist in Lean.

## 1. BGK paper gate verdict

Setting: `M = 2m0+1`, `m0 ≥ 2`, `α = √((a−1)/a)`, `P = 2a^m0`,
`Q = 2b+1`, `Λ = P − αQ`, Padé parameters `m1 = ⌈2m0/7⌉`,
`m2 = m0+m1`, `r = m2/m1 ∈ [3, 9/2]`, clearing factor
`C(k) := C(k,2) = 2^(k+v2(k!))`, `2^k ≤ C(k) < 4^k`
(correction recorded: **not** `2^popcount(k)`; sign was inverted in
one Round 10 report).

Verified pieces (Quantum §1–2, ModuleD §2–3; margins and exception
table recomputed independently by me in exact/float arithmetic):

- **Λ bound:** `Λ = (3a+1)/(a(P+αQ)) ≤ 2/a^m0`, `Q ≤ 3a^m0`.
  Already drafted in `bgk1.lean` (`pell_identity`, `lambda_bounds`,
  241 lines total, 0 sorry by grep, **unverified — empty log**).
- **Determinant:** `ΛQ1 − δQ = PQ1 − C0P1·Q` is divisible by `a^m0`;
  bracket `(PQ1 − C0P1·Q)/a^m0 = 2Q1 − tQ` with `t` even
  (`v2(C(m2)/C(m1)) ≥ m0 ≥ 2`), `Q, Q1` odd ⇒ bracket `≡ 2 (mod 4)`,
  `|det| ≥ 2a^m0`. Conditional lower bound
  `|Q1| ≥ (1/2)a^(2m0)` given `Q1` odd and `|δ| ≤ 1/6` is also
  drafted in `bgk1.lean` (`q1_lower_bound`, interface:
  `C0P1 = a^m0·t`, `t` even). Interface is mathematically correct for
  the real `C0P1`; no mismatch found.
- **Q1 upper, Prop. 3.3 dodged:** termwise bound
  `|Q1| ≤ 2·binom(m1+m2,m1)·C(m2)·a^m2` holds in all samples past
  Prop. 3.4's hypothesis range; the saddle `M(α,a)` machinery is
  genuinely unnecessary at `a ≥ 65`. Exponent gap per `m0` at
  `t = m1/m0 ≈ 2/7`, crudest binom bound:
  `G(a) = (1−t)log a − (3+4t)log 2`;
  `G(101) = +0.425`, `G(65) = +0.110`, `G(40) = −0.237`.
  **This is the whole gate in one line:** crude constants are fat at
  `a ≥ 101`, thin at `a ≥ 65`, and *fail* at `a ≥ 40` — BGK's
  optimized constants / Prop. 3.3 are exactly what buys `39`, and we
  are not buying them.
- **δ bound, integral dodged:** Module D regroups the Hermite
  remainder by excess `t = k−(m1+m2+1)` instead of total degree,
  giving the exact positive series
  `δ = C(m2)·α·a^(−(m1+1))·Σ_t A_t·binom(m1+t,m1)·a^(−t)`,
  `A_t = |binom(m1−1/2, m1+m2+1+t)|` decreasing. With the
  negative-binomial sum (in Mathlib) and the binomial-mode bound
  `A_0 ≤ (m2+1)·S`, `S = m2^m2·m1^m1/(m1+m2)^(m1+m2)`:
  `δ < ((m2+1)/100)·(3/4)^m1 ≤ 0.064 < 1/6` at `a ≥ 101`
  (base `512·729/(5324·100) = 0.7011… ≤ 3/4`, rational-checkable;
  margin factor ≥2.6). Stretch `a ≥ 65`: `δ < 0.133 < 1/6` via an
  `r = 15/4` case split, +80–120 lines. **No integral, no π, no
  Gamma/Beta, no contour.** The BGK integral identity (22) is proved
  on paper (ModuleD §4) and must **not** be formalized: +150–300
  lines / +3–5 checks for a statement the leaf never uses. The naive
  series tail (grouped by total degree) and norm/conjugate δ bounds
  are quantified dead ends (terms grow when `m1 ≳ a`; circular
  `Q1` lower bound) — do not budget them.
- **Small-`m0` exceptions** (exact bound
  `a^(m0−m1) < 4·binom(m1+m2,m1)·C(m2)`, table recomputed):
  at `a ≥ 101` only `m0=2` (`M=5`, `a_max=256`) and `m0=4` (`M=9`,
  `a_max=338.7`) escape — both already discharged unconditionally
  (case35/case39, inside Runge File 3). At `a ≥ 65` additionally
  `m0=5` (`M=11`) with `a ∈ {65,66}` only. BGK's `(a,M)=(40,37)`
  exception is *removed* by the crude target. The finite table is
  load-bearing: formalize as integer/ratio argument or bounded
  decide over `m0`, never real powers.
- **Load-bearing unproved-in-Lean inputs:** `Q1` odd (full 2-adic
  valuation of half-integer binom sums — last-term argument gives
  only `Q1 ≡ odd (mod a)`, insufficient for odd `a`; samples all odd
  incl. `a=40,65,101`), Padé coefficient vanishing
  `[z^N](P(z) − Q(z)√(1+z)) = 0` for `N ≤ m1+m2` in `Ring.choose`
  form (Module C), and the Cauchy-product identification
  `Q̃(z)√(1+z) = P(z)` at `z=−1/a` (Module D-b, highest-risk piece).

Gate verdict: **PASS to Lean, `a ≤ 100` target, series-form δ.**
Residual cost of the trade: 98 bases vs 37 at `a≤39` (+165%) on a
downstream finisher programme that is the wall either way; crude
constants save numerics pain in two modules, not modules. Do not
chase `a≤64` until `a≤100` is banked; do not chase `a≤39` at all.

Oceanswave leaf translation (ModuleD §6, verified): desk
`x=b, y=a, 2k+5=M`, `m0=k+2`; BGK bound bites on **`y=a ≤ 100`**,
`x,k` unbounded. Writing `x ≤ 100` would be the orientation trap.
BGK module is leaf-agnostic (Jay letters) and feeds either
`R1.H1.R2.H2` (98 bases, `a≥3`) or Oceanswave `R1.H1.R1.H2`
(99 bases incl. `a=2`). Duplication check owed vs PR #244691 before
building on the Oceanswave leaf specifically.

## 2. Cost divergence: 6–10 vs 22–38 checks, resolved

| module | content | lines | checks |
|---|---|---|---|
| A | repunit bridge, Λ bound, `Q ≤ 3a^m0` (drafted in `bgk1.lean`) | 60–100 | 1–2 |
| B | `C(k)` bounds/ratio; `P1,Q1` integer sums; **`Q1` odd** | 180–300 | 3–5 |
| C | Padé coefficient vanishing (Chu–Vandermonde, `Ring.choose`) | 150–250 | 2–4 |
| D | δ series identity (D2) + bound `δ<1/6` (series route) | 300–480 | 5–7 |
| E | `Q1` upper termwise (no Prop. 3.3) | 150–250 | 2–4 |
| F | determinant divisibility + parity (skeleton in `bgk1.lean`) | 80–150 | 1–3 |
| G | lower-bound assembly, `m1=⌈2m0/7⌉` numerics, exception table | 150–250 | 2–4 |
| H | exceptions `M=5,9` discharge, leaf assembly, v4.33.1 port | 80–150 | 2–3 |
| **total** | | **1150–1950** | **18–32, central ~1500/~24** |

Architect's 1150–2050 / 22–38 is confirmed; crude design shaves the
top end (Prop. 3.3 gone, exceptions smaller, δ integral gone) but no
module disappears. Outside's 600–1000 / 6–10 is refuted as a planning
number: it prices B+C+D at near zero and assumes ~1 check/module
against lab calibration (runge2 coefficient chunk 1025 lines;
fencepost 379 lines / 6 checks; gap2 235/3; jacobi257 178/3).
Module D series route is similar lines to the integral route
(300–480 / 5–7 standalone, 220–380 incremental over C) at much lower
risk — the saving is risk, not checks. Anyone quoting 6–10 checks
for BGK after this round is quoting a refuted estimate.

## 3. Strategist audit (H3 gcd=2): mechanism yes, constants scoped

Reconciling Quantum §4 (mechanism correct) with Skeptic §3
(constants untrusted): both are right, on different readings.

- **Mechanism CORRECT:** divisibility by `a^m0` raises the nonzero
  determinant lower bound to `|det| ≥ C(n0,2)·a^m0` (nonvanishing by
  2-adic valuation comparison, isolated proof in Quantum §4.1).
  The retracted μ-gate (irrationality measure `<2`) was
  Dirichlet-impossible; the corrected mechanism is BGK Lemma 3.1,
  not new margin.
- **`Q = 8b²+4b+3`, constant 8: exact and tight** (`n0=2`,
  `C(2,2)=8`, `det/a^m0 ≡ 8 (mod 16)` in samples).
  **Flat `16b²+8b+6`, constant 16: exact as `2Q` rescaling, buys
  nothing** (Λ doubles too); as an un-doubled determinant bound
  `≥16a^m0` it is **refuted mod 16**. Do not quote 16 as improvement.
- **`a ≥ ~6.8^N` exclusion: true as a bound, false as a uniform
  crude derivation.** Crude factor `F(n0)` is `11.37, 8.42, 7.19,
  6.51` at `N=5,7,9,11`; `c=6.8` works crudely only for `N≥11`.
  For `N=5,7,9` the bound holds only via BGK's refined table
  (`a≤676, 11647, 195712`), which is *stronger* than `6.8^N` there.
  Quote only with provenance split: "BGK refined (small N) + crude
  props (N≥11)".
- **`4^N` floor: scope dispute, reported not silently fixed**
  (Jay's rule). Quantum's balance argument (δ-smallness needs
  `c > 2^(1/s)`, Q1 comparison needs `c > 2^(1/(1−s))`, optimum
  `s=1/2` ⇒ `c>4`) shows `4^N` is intrinsic to this Padé shape
  *asymptotically in `n0`* (gcd=2, large N). Skeptic's counter is
  also correct on the uniform reading: at `N=3`, BGK §5.1 gives
  `a≤39 < 64 = 4^3`, so "`4^N` floor" is **false as a uniform
  statement over all N** (the `n0=1` H1 parameters `t=2/7` are not
  the `s=1/2` optimum, and refined small-N machinery beats the
  asymptotic floor). Resolution for the record: `4^N` = asymptotic
  method floor for gcd=2 as `N→∞`, never quote for fixed small N.
- **Residual `a < 36^N` is BGK Theorem 1, proved** — not open, not
  Padé-gated. What is Baker-gated is bounding `M` / the per-`a`
  finisher. Any leaf statement putting `a<36^N` on the gated side
  understates what is known (Skeptic §5, Pure §5 agree in substance).

Phase One consequence: Strategist/H3 gets zero checks. Its only
Phase One value is negative-space: it must not be re-proposed as an
H1 shortcut, and its constants must not be quoted unscoped.

## 4. Descents / orbits / bad-prime / BL: real, H2, parked

Round 11 substantially settled the Gemini H2 claims. Reconciled
status (disagreements resolved explicitly):

- **`a = t²−1` (H2): PROVED on paper** (Pure §1). Orbit-obstructed
  for `t` odd: unit `η = a + t√(t²−2)`, mod-`a` rotation
  `X_{j+1} ≡ −tU_j`, `U_{j+1} ≡ tX_j (mod a)`, seed forcing leaves
  only the endpoint orbit, endpoint lift factor is exactly `j`,
  parity contradiction (`a` even, `j` odd). This **overturns**
  Architect §1.3 ("do not implement, structural evidence against")
  and Skeptic's ≤10%: Architect missed the mod-`a` rotation (Skeptic
  §1.3 itself flagged mod-`a` as the argument that "must be
  supplied" — Pure supplied it). Computational corroboration:
  29/29 values `a=t²−1 ≤1000` obstructed. Leaf-visible slice is
  branch A only (`t` odd, `3∤t`); proof is unconditional, stronger.
- **`a = t²` (H2): FALSE as elementary exclusion.** Descent + seed
  forcing is real (main seed `(2t,1)`, conjugate `(t²+1,t)`,
  endpoint killed by same parity trick), but it terminates at
  `Z_m = t^(2k−1)`, `m<k`, `t∣m+1` — no contradiction. Family is
  **lifting** (`a=4`: `X_6` divisible by `2a²`; `a=36`: `Z_35`
  divisible by `216`; Computational: 30/30 `a=t²≤1000` lifting).
  Naive LTE `v_p(Z_m) ≤ v_p(m+1)+C` is **false**
  (`t=2,m=211`: `v2=11` vs `v2(m+1)=2`); valuations grow like
  `log_p m` via a p-adic zero — Baker/Bugeaud–Laurent or BHV gated.
  Gemini's "elementary SL2(Z) descent closes both" is half true.
- **Orbit obstruction: sound, certificate-shaped, not a leaf
  closer.** Definitions/certificate (Pure §3): seed list in
  `[√N, η√N)` for a norm-1 unit of the **order** `Z[√(a−1)]`
  (maximal-order unit trap: `a=6`, `D=5`, field unit `(3+√5)/2` vs
  order unit `9+4√5` — integer-seed enumeration with the field unit
  misses orbits), full period mod `a²`, no zero residue.
  `a=6` obstructed (period 4, verified by Pure/Architect/Skeptic/
  Computational independently); `a=12` lifting (`X_20` divisible by
  `288=2a²` on seed `(24,7)` orbit; seed must be named).
  Classification `a∈[3,1000]`, `a−1` nonsquare: **829/968 obstructed**
  (573 no-seed, 256 seed-no-hit), **139 lifting**. Caveats that cap
  its value: seed completeness for large-`η` bases rests on
  `diop_DN`, not independently proved; `η` reaches `~3.3×10^37`
  (`D=661`) so seed enumeration by scanning is impossible there;
  periods median 6495, max 936056 — raw period decide will not
  kernel-check, needs BSGS/order compression; obstructed kills one
  fixed base at a time, leaf is `∀a`. Rank-of-apparition corrected:
  `m` is hit **spacing** (or period), never hit index
  (`a=12`: hits `j≡20 (mod 24)`, `r_144=72 ∤ 24`, `r_12=6 ∤ 20`);
  general form `r_{a²/gcd(a²,q)} ∣ spacing`, hypothesis
  `gcd(a²,q)∣a` must be checked per base.
- **Bad-prime certificate (Outside §5, new):** if prime `p≡2 (mod 3)`
  with `v_p(3a+1)` odd, no H2 solution at base `a`, any even `M`
  (valuation parity: `X²−(a−1)Y²=3a+1`, `D≡−4/3` non-residue mod
  `p`). Kills ~40% of even `a` en masse, both branches, explains
  all no-seed cases in scan; not in tree (tree package is about
  prime factors of `b²+b+1`, different statement). Best H2
  value/check in the lab right now — **and kills 0 of 98 H1 bases**
  (FixedBase §5.1: for odd `M`, `(E) mod p` gives a square, no
  obstruction). `badprime.lean` drafted, unverified, parked.
- **Bugeaud–Laurent `a=12` blueprint: not critical path, constants
  untrusted.** Skeptic/Outside/Computational agree: Skolem/
  Strassmann gives finiteness only; effective form *is* BL
  (ratio of two p-adic logs, `ξ` obstruction); blueprint mislabels
  Strassmann as BL; `|n|<7.5×10⁶` derivation absent and suspiciously
  small without LLL; Hensel audit found **two real off-by-ones**
  (modulus shift: `v3(X_n) = 1+v3(n−n0)`, 16 levels for 15 digits;
  signed bound not injective mod `3^15`). Even if it landed it
  closes one fixed H2 base. Zero Phase One checks; Architect's
  QuadVal/TruncLogExp design is recorded for Phase Two only.
- **(4,10) Runge** works elementarily (mod-3 split, all `a≥2`,
  ~85% formalizes, 120–220 lines) and **M=6 rank=1** already known
  (BGM Magma Chabauty, literature-closed). Both fragments, parked.

## 5. Fixed-base status + Alpöge

Fixed bases (FixedBase, assuming BGK `a≤100`): descent to Lucas
equations works cleanly for the class-number-1 bases
`a ∈ {5,8,33,37}` (only such bases in `[3,39]`; `h≥8` for 21 of 37;
`[40,100]` class numbers not recomputed — expect few/no additions,
recompute before promising any). Trivial solutions `M=1,3` exist for
every `a`, so every finisher must use `M≥5` essentially; this kills
all local-obstruction certificates in H1.

| a | descent conclusion | narrowing | finish |
|---|---|---|---|
| 5 | `V_M(4,5)=4`, `u²+4=5^M`, `β=u+2i`, `α=2+i` | `M≡3 (mod 50)` | **Skolem prime `ℓ=17` PASS, paper proof complete** (asymmetry `v_𝔭(α¹⁶−1)≥2` vs `v_𝔭(ᾱ¹⁶−1)=1` mod 289, LTE contradiction) |
| 8 | `V_M(5,8)=5`, `7u²+25=2^(3M+2)` | `M≡3 (mod 128)`, next `M≥131` | none (417 candidates `ℓ<30000`, 0 asymmetric) |
| 33 | `V_M(10,33)=10`, `8u²+25=33^M` (`α₂` branch dies mod 8) | `M≡3 (mod 2178)`, next `M≥2181`, forces `3∣M` | none (863 candidates, 0 asymmetric); Le alone does not kill `ω(33)=2`, Le+Pell does |
| 37 | `U_M(6,37)=(−1)^t`, `9u²+28=37^M` | `M≡2741 (mod 5476)`, next `M≥2741`; sign case `t` odd killed elementarily | none (435 candidates, 0 asymmetric) |

Skolem asymmetry is Wieferich-type rare (`~2/ℓ` per candidate);
inert primes cannot substitute. **Gate: no Skolem prime on paper ⇒
no finish budget for 8/33/37, ever, until new paper input.**
Narrowing alone never closes (CRT witness principle).
Bad-prime / orbit / parity-mod certificates kill **0/98** H1 bases
(lists computed in FixedBase §5 for contrast; importing H2 lists
into H1 is this round's orientation trap). `a≡1 (mod 3)` (32 bases)
forces only `M≢2 (mod 3)`.

What actually triages the 98: **Le + leaf divisibility kills all 34
prime-power bases** (`3,4,5,7,8,9,11,13,16,17,19,23,25,27,29,31,32,
37,41,43,47,49,53,59,61,64,67,71,73,79,81,83,89,97`); **Le + proved
Pell congruence (`pell1.lean`) kills all 98.** Le acquisition
dominates the entire ring programme on expected value and remains
Jay's deferred decision; proof text still unobtained by any open
route, Le 1999 patch is BHV-dependent. `a=5` pilot cost if run:
600–950 lines / 6–10 checks (modules A+B1+C+D+E+F in FixedBase §4),
kill if bespoke LTE exceeds ~350 lines or pilot exceeds 10 checks.

Alpöge–Anonymous–Claude (Sutherland readable edition, both scans
agree): `AbcInequalityRationals` statement matches `AbcNat 20`
essentially verbatim (`naturalRadical` syntactically our `rad`;
`ε=1/20 ⇒ K=tower 3 318 = 2^(2^(2^318))`); `GoormaghtighEquation`
is unconditional effective finiteness for all lengths `≥3`, bound
`T` tower-type, explicitly not classification; effective
Ridout/Roth/subspace/Skolem/integral-points all tower constants,
finiteness/counts only. Closures: abc 2,511 files / 324,565 lines,
Goormaghtigh ≤4,558 / ≤581,443, Ridout 3,003 / 383,085; Lean
v4.34.1 vs desk pin v4.33.1; 16–46 min builds on 192 cores vs
30-min desk checker on 1.5 CPUs. Vendoring verdict stands, worse
than OpenAI closure. Verification is strong (8 independent checkers,
standard axioms; residual trust = statement faithfulness, audited
for our items). **Use: citation/backstop + optional labelled leaf
(Jay's decision only, desk value ~10–20%, Phase One value ~0%).
BGK remains the only H1 closure route; Alpöge does not reopen
vendoring and does not change any checkable bound.**

## 6. Exact remaining H1 residue

Current (before BGK lands), leaf `R1.H1.R2.H2` + Runge File 3:

```
a ≥ 3,  b > a,  M odd ≥ 15,  a ∣ b(b+1),  R_M(a) = b² + b + 1
```
(`M ∈ {5,7,9,11,13}` discharged; `a=2` discharged on main.)

After BGK `a≤100` lands (exceptions `M=5,9` already discharged):

```
a ∈ [3,100]  (98 bases),  b > a,  M odd ≥ 15,  a ∣ b(b+1),
R_M(a) = b² + b + 1
```
Of these 98: `a=5` closable by Skolem pilot; `a∈{8,33,37}`
descent+narrowing only; 94 no certificate; 34 prime-power bases die
conditional on Le alone; all 98 die conditional on Le+Pell.
**Nothing in Round 11 closes this residue unconditionally.**
Claiming otherwise in any headline is an error.

## 7. Ranking H1 next steps by leaf value per check

Leaf value = narrowing of `R1.H1.R2.H2` (or Oceanswave twin) per
Lean check spent this budget. Paper/Jay-decision gates cost 0 checks
and rank first when decision-critical.

| rank | step | checks | leaf value if it lands |
|---|---|---|---|
| 1 | Le acquisition decision (Jay) | 0 | Closes H1 entirely with proved Pell chunk. Blocked: text unobtained, Jay deferred. Lab cannot spend its way past this |
| 2 | BGK modules B/C/D de-risk (§8 sequence) | 8 of ~24 | Only M-independent bound; banks conditional interfaces + kills/refutes programme cheaply. Full `a≤100` needs ~24 checks total |
| 3 | `a=5` Skolem pilot | 6–10 | One unconditional fixed-base closure + reusable template. Fragment until BGK lands (leaf still `∀a`); sequence after BGK de-risk, not instead of it |
| 4 | Alpöge labelled-leaf bookkeeping | 0 (+1 port check if Jay wants it) | Finiteness reduction artefact; desk value low, Phase One value ~0%. Jay decision only |
| 5 | Fixed-base descent+narrowing 8/33/37 | 5–9 each | Narrowing hypotheses only (`M≡3 mod 128` etc.), no finish. Only on explicit desk-value judgement |
| — | H2 descents/orbits/badprime/BL, Strategist H3, (4,10), M=6 | 0 this phase | Zero H1 value. Parked for Phase Two/Three, however real (§4) |

Rationale: BGK outranks `a=5` despite landing no closure in 8
checks, because without an `a` bound the `a=5` closure is a
density-zero fragment of an unbounded leaf, while BGK converts H1
to a finite (98-base) problem — the precondition for any finisher
programme or honest desk reduction. Le outranks both and costs
nothing but Jay's decision; every BGK check spent is insurance
against Le staying unobtained.

## 8. Exact BGK chunk sequence within 8-check budget

Serial checks only, log grepped for `error`/`sorry` + axioms after
each (Jay standing instruction; never trust wrapper exit code).
Target `a≤100`, `m1=⌈2m0/7⌉`, series-form δ. Each chunk states its
interface first; a chunk that misses its kill criterion stops the
sequence and reports to Jay with formulas/reasoning — no silent
fix, no budget extension by drift.

- **Check 1 — Verify `bgk1.lean` as-is** (Module A + F skeleton:
  `pell_identity`, `lambda_bounds`, conditional `q1_lower_bound`).
  Deliverable: clean log or exact error list. Kill/redirect: if
  errors are structural (statement/interface wrong, not tactic
  slips), stop and re-derive on paper before any new module; if
  ≤3 localized tactic errors, Check 2 becomes repair and B shifts
  right, dropping Check 7's second half.
- **Check 2 — Module B1: definitions freeze + `C(k)` arithmetic.**
  Freeze `P1,Q1,C0,δ` definitions and Module C's vanishing
  statement in `Ring.choose` form (paper freeze inside the file
  header, exact binders); prove `2^k ≤ C(k) < 4^k`, ratio
  `C(m2)/C(m1)` integrality and evenness of `t=(C(m2)/C(m1))·P1`
  feeding `q1_lower_bound`'s `hC0`. Kill: definitions cannot be
  stated without double-quotes / non-Mathlib imports, or ratio
  integrality needs half-integer valuation API that does not exist
  in a form B2 can supply — re-scope B before spending Check 3.
- **Check 3 — Module B2 spike: `Q1` odd.** 2-adic valuation of the
  full half-integer binom sum (Chudnovsky integrality specialised
  to `d=2`). This is the cheapest programme-killer: determinant
  nonvanishing dies without it. Kill: if the valuation argument
  needs general Nesterenko–Shorey machinery beyond the `d=2`
  specialisation, or draft exceeds ~300 lines with no complete
  proof skeleton, stop — BGK reverts to Jay decision (Le vs
  multi-sprint B), Checks 4–8 unspent.
- **Check 4 — B completion + conditional assembly.** `P1,Q1`
  integer sums, `C0P1 = a^m0·t` with `t` even for the real
  definitions; assemble: `Q1` odd (Check 3) + `|δ|≤1/6` hypothesis
  ⇒ `|Q1| ≥ (1/2)a^(2m0)` with actual `Q1`. Banked conditional
  theorem, honest label. Kill: cast/coercion friction eats the
  check with no assembly — bank B pieces separately, do not start
  C against an unfrozen interface.
- **Check 5 — Module C: coefficient vanishing.** 
  `[z^N](P(z)−Q(z)√(1+z))=0`, `N≤m1+m2`, Chu–Vandermonde for
  `Ring.choose` (runge2 convolution precedent). Deliverable is the
  frozen statement D consumes, proved. Kill: if C delivers a
  different normal form (e.g. only `P²−(1+z)Q²=z^K·(·)`), D needs
  a conversion layer — re-estimate D before Check 6; do not start
  D Lean against an unfrozen C interface (ModuleD kill criterion 1).
- **Check 6 — Module D-b prototype spike.** Standalone
  `Q̃(z)√(1+z)=P(z)` at `z=−1/a` (summability + Cauchy product,
  Lemma D-a falling-factorial convolution). Highest-risk piece in
  the programme. Kill/pivot: if prototype exceeds ~120 lines or
  needs formal-power-series evaluation machinery, pivot to
  coefficient-tail double sum (Tonelli, +~50 lines) and re-price;
  if both project D over 480 lines / 7 checks standalone, return
  to lab/Jay before burning Checks 7–8.
- **Check 7 — Module D bound core.** `A_t` decreasing +
  negative-binomial sum + `A_0≤(m2+1)S` mode bound + `a≥101`
  numerics ⇒ `0<δ<1/6` conditional on D-b identity interface.
  Kill: mode-bound formalization exceeds ~90 lines — do **not**
  fall back to Beta/integral for `A_0`; accept weaker bound only
  if numerics re-checked first (margin 2.6 absorbs little).
- **Check 8 — Reserve.** First priority: repair whichever of
  Checks 1–7 is one error from clean (abc2 lesson: never leave a
  one-token fix unverified). If all clean: Module E draft
  (termwise `Q1` upper, statement + term-ratio core). Reserve never
  starts G numerics or H leaf assembly — those are next budget,
  after Jay sees B/C/D verdicts.

Explicitly out of these 8 checks: E completion, G assembly +
exception table, H leaf packaging, `a≤64` stretch, `a=5` pilot,
all H2 fronts, Alpöge port. Programme completion after this
budget: E (2–4) + G (2–4) + H (2–3) + repairs ≈ 8–14 further
checks to a banked `a≤100` leaf-strengthening, consistent with
central ~24 total.

Programme kill criteria (any one stops BGK spend, report to Jay):
(i) `Q1` odd needs non-specialised integrality machinery;
(ii) C interface cannot be frozen in `Ring.choose` form;
(iii) D-b prototype + pivot both project over D cap;
(iv) cumulative burn exceeds allocation by >2 checks at any module
boundary; (v) Le text obtained — stop BGK immediately, pivot all
CPU to Le formalization/verification (Le+Pell closes H1, BGK
becomes redundant insurance); (vi) duplication found vs tree/PR
#244691 that already bounds `a` — re-scope before further checks.

## 9. Honest odds (dissent recorded)

- BGK `a≤100` formalized **within 8 checks: <2%.** Modules B+C+D
  alone exceed the budget at lab calibration. Do not promise it.
- BGK `a≤100` within ~24 checks (18–32 range): **PI 35–50%.**
  Skeptic's 15–30% one-sprint useful-movement odds and Round 11 PI's
  40–60% over two sprints bracket this; Module D series regrouping
  removes the scariest risk (integral) but B (`Q1` odd) and D-b
  (Cauchy product) remain unprototyped in Lean.
- At least one bankable BGK conditional interface from the §8
  sequence: **70–80%** (Check 1 + B1 are low-risk; value is
  de-risking, not closure).
- `a≤64` stretch after `a≤100`: 25–40% for +80–120 lines numerics
  plus `M=11, a∈{65,66}` check. `a≤39` crude: ~0% (margin negative);
  optimized-constants route <15%, not recommended.
- `a=5` pilot closure if budgeted 6–10 checks instead: 50–65%
  (paper proof complete; risk is bespoke LTE/GaussianInt API).
  `a=8/33/37` unconditional closure this phase: <5% each (no
  Skolem prime; elliptic/Baker gated).
- **H1 full closure Phase One, unconditional: <2%.** Requires Le
  acquisition (odds not estimable by lab; Jay deferred) or a
  98-base finisher programme that does not exist. Conditional on
  Le text: closure is proved mathematics (Le+Pell), formalization
  is the only remaining cost.
- Full Goormaghtigh solve: **<1%** (Skeptic <0.1%), unchanged.
  Nothing in Round 11 closes a leaf; BGK + Runge + `a=5` would
  still leave 97 bases open unconditionally.

Top risks, in order: (1) B/D-b Lean friction burning the budget
before any leaf-strengthening banks; (2) orientation flips at
leaf-packaging time (desk `x=b,y=a`); (3) check-budget drift —
small diagnosed slips silently extending the 8; (4) quoting
Strategist/Alpöge constants unscoped in desk-facing text;
(5) CPU contention with File 2 resubmit — BGK checks must queue
serially behind it, not compete with it.
