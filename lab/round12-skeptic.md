# Round 12 — Adversarial Skeptic: Phase One H1 audit

No Lean checks run, nothing submitted. Sources: BGK TAMS 373 (2020)
5707–5745 text in `lab/BeGhKr-TAMS-2020.txt` (§2–5 read directly);
`lab/round11-{quantum,skeptic,pi,fixedbase,computational,outside}.md`;
`lab/tree/R1.H1.R1.lean`, `R1.H1.R2.lean`, `proofs-R1.H1.R1.H1.lean`;
`lab/alpoge-h1-scan.md`. All numerics recomputed by me, exact integer /
rational arithmetic where stated (script:
`lab/round12-skeptic-scratch-53fc/audit.py`). Sanity evidence, not proof.

Notation (Jay, fixed): `R_M(a) = R_N(b)`, `a` smaller base / longer
length `M`, `b` larger base / shorter length `N`. H1: `N = 3`,
`M = 2m0+1 ≥ 5` odd, `a ≥ 3` (`a = 2` done on main: solutions
`(a,b,M) = (2,5,5), (2,90,13)`), Runge discharges `M ∈ {5,7,9,11,13}`,
residue `M ≥ 15`. Desk/tree letters flipped: tree `x = b`, `y = a`,
`n = M`. BGK letters: BGK `x = a`, `y = b`, `m = M`, `n = N` (same as
Jay, opposite to desk). Every BGK quote below translated to Jay.

## 0. Headline dissent

**Phase One as currently resourced does not close H1. It reduces H1 to
named leaves, and even that reduction is a 18–38-check programme, not
6–10.** The BGK bound is real mathematics with real (thin) margins;
the crude redesign is honest after two repairs I found (§1.3); the
Strategist mechanism is BGK's own determinant trick and is correct —
**for H3 (`N ≥ 5`), not H1** (§2.1: at `N = 3` it degenerates and
`6.8^3 = 314` is weaker than BGK's `a ≤ 39`, and the `4^N` "floor" is
false at `N = 3`). The residual bases are the wall: BGK finishes
`a ∈ [3,39]` only by Magma elliptic integral points (§5.5.1), we have
a paper finish for exactly one base (`a = 5`), searched-and-failed
Skolem finishes for `a = 8, 33, 37`, and nothing for the other
33 (at `B = 39`) to 94 (at `B = 100`) bases. Odds in §4. Anyone
quoting "close H1" without naming the residual leaf is overclaiming;
the honest Phase One deliverable is:

```
H1  ⟸  BGK leaf:  a ∈ [3,B], M ≥ 15 odd, R_M(a) = b²+b+1  (B = 39/64/100)
       + per-base finishers (only a = 5 in hand, on paper)
       [or Le's lemma, which closes everything conditional on its text]
```

## 1. BGK constants, margins, exceptions; crude redesign

### 1.1 What BGK §5.1 actually proves (verified against the paper)

Setting `d = gcd(M−1,N−1) = 2`, `n0 = (N−1)/2 = 1`, `m1 = ⌈2m0/7⌉`,
`m2 = m0+m1`, assuming `a ≥ 40` for contradiction:

- `|δ| < 0.031` (eq. 43 + Prop. 2.2; I recompute the constant:
  `√(e·5.5)/(40π) = 0.03077 < 0.031` ✓).
- Prop. 3.2: `|Q1| > 2.477 a^{2m0}` (I recompute
  `1.28·2·(1−1.039·0.031) = 2.4775` ✓).
- Prop. 3.3 upper bound gives (45)
  `a < (2.75 · 14.95^{m1} · 4^{m0+m1})^{1/(m0−m1)}`
  (`6.81/2.477 = 2.749` ✓, `e·(α+1) ≤ e·5.5 = 14.95` ✓ since
  `α = m2/m1 ∈ [3, 9/2]`, verified `r ∈ [3,4.5]` for all `m0 ≥ 2`).
  RHS at `m0 = 96`: **38.73** (margin vs 40: **3.3%**); `m0 = 150`:
  36.49; `m0 = 1000`: 35.93; limit `35.77` (margin **11.7%**). The
  "3–12% margin" in the record is accurate. Note RHS is **not
  monotone** in `m0` at small scale (ceil effects: `m0=150 → 36.49`
  but `m0=200 → 37.74`); BGK's monotonicity claim is only invoked for
  `m0 ≥ 96` where `m0 > 3.4 m1`. A formalization that asserts
  monotonicity for all `m0` is false; the split at 96 is load-bearing.
- `m0 ≤ 95`: Prop. 3.4 gives
  `a^{m0−m1} < C(m2,2)·binom(m1+m2,m1)/2.415`. I recomputed all
  `m0 = 2..95` exactly: the bound exceeds 40 **only** at `m0 = 4`
  (bound 108.96, exact integer max `a = 108`) and `m0 = 18`
  (bound 40.10, exact max `a = 40`). Exceptions exactly as BGK states:
  `(M=9, 40 ≤ a ≤ 108)` and `(a=40, M=37)`, both checked directly in
  BGK; I verified no solutions there (`4R_M(a)−3` non-square, exact).
  Note `M = 9` is already Runge-discharged for all `a` in our scratch;
  `(40,37)` is not (`M ≥ 15`, `a = 40` sits in the crude residual
  anyway, §1.3).
- Conclusion `a ≤ 39`. The p.5719 table value `x0(3) = 38` is **not**
  the §5.1 conclusion (it is a bound for `M` above an unstated-in-table
  threshold, with BGK's `m0` notation colliding); do not quote 38.
- Residual `2 ≤ a ≤ 39` is §5.5.1: `M = 3κ+δ`, elliptic curve
  `Y² = X³ − k`, `k = 16(3a+1)(a−1)³a^{2δ}`, solved by **Magma
  `IntegralPoints`**. There is no elementary or Lean-available
  finisher in BGK. This is the wall, unchanged.

Hidden hypotheses in BGK that a formalization must not silently import:

1. **§2–3 assume `a ≥ 40`** (Prop. 2.1, Prop. 3.2, eq. (8), (25)).
   §5.1 is a proof by contradiction from `a ≥ 40`. The crude redesign
   (§1.3) re-derives the needed bounds elementarily, but any module
   quoting BGK Prop. 2.1/3.2 verbatim inherits `a ≥ 40`.
2. **`m0 > n0` strict** in Lemma 3.1 (determinant nonvanishing):
   `ord_2` comparison needs `m2−m1 = m0 > n0`. H1: `n0 = 1`, `m0 ≥ 2`
   ✓. Boundary `m0 = n0` is `M = N`, excluded by `a < b`.
3. **Karanicoloff reduction**: BGK §2 assumes `m0 ≥ 3` or the solution
   `(2,5,5,3)`, citing Théorème II of Karanicoloff. `m0 = 2` is
   `M = 5`. Our case35/Runge covers it, but a standalone BGK file must
   discharge `M = 5` itself (it is also a crude-bound exception, §1.3)
   — it cannot cite Karanicoloff into a desk file.
4. **Chudnovsky integrality + `ord_2(Q1) = ord_2(P1) = ord_2(Q) = 0`**
   (Lemma 3.1, citing Chudnovsky [9]): BGK does not prove these.
   `Q1` odd is load-bearing for the determinant lower bound
   `|ΛQ1 − δQ| ≥ 2a^{m0}` (H1 form). I verified `Q1, P1` integral and
   odd exactly for `m0 = 2..40`, `a ∈ {3,4,5,40,65,101}` (no failures),
   but samples are not a proof, and the last-term argument gives only
   `Q1 ≡ odd (mod a)`, not mod 2 when `a` is odd (Quantum §2.4,
   correct). This is a genuine formalization module (2-adic valuation
   of half-integer binomial sums), budgeted by Quantum/Architect,
   priced at ~0 by Outside. **Outside's 6–10 checks is refuted**;
   Quantum 18–32 (central ~24) vs Architect 22–38: I side with
   Architect's top end being the planning number (§1.3 repairs add
   work Quantum did not itemize).

### 1.2 The two linear forms at H1 (re-derived, exact checks)

`P = 2a^{m0}`, `Q = 2b+1`, `α = √((a−1)/a)`, `Λ = P − αQ`. I verified
exactly (rational arithmetic, several `(a,m0)`):

```
P² − α²Q² = (3a+1)/a,   Λ = (3a+1)/(a(P+αQ)) ≤ 2/a^{m0},   Q ≤ 3a^{m0}.
```

Determinant: `(PQ1 − C0P1Q)/a^{m0} = 2Q1 − (C(m2,2)/C(m1,2))P1Q` with
`v2(C(m2,2)/C(m1,2)) = m0 + v2(m2!) − v2(m1!) ≥ 2`, so given `Q1` odd
the bracket is `≡ 2 (mod 4)` and `|ΛQ1 − δQ| ≥ 2a^{m0}`. Correct —
**conditional on integrality + `Q1` odd** (item 4 above). With
`|δ| ≤ 1/6`: `|Q1| ≥ (1/2)a^{2m0}` (Quantum §1.1; slack is real,
BGK's optimized constant is 2.477).

Definition trap I hit myself and flag for formalizers: `P1 =
a^{m1}C(m1,2)P_{m1,m2}(−1/a)` and `Q1 = a^{m2}C(m2,2)Q_{m1,m2}(−1/a)`
with signs `(−1)^k a^{m1−k}`, `(−1)^k a^{m2−k}` termwise. Writing
`(−a)^{m1−k}` introduces an overall `(−1)^{m1}` (resp. `(−1)^{m2}`);
when `m0 = m2−m1` is odd the two flips disagree and `δ = C0P1 − αQ1`
becomes `−(C0P1 + αQ1)`, astronomically wrong, while parity samples
still pass. Any Lean definition must be tested against `δ` smallness
numerically at an odd `m0` (e.g. `m0 = 7`) before checks are spent —
parity tests alone will not catch this.

### 1.3 Crude redesign (`a ≤ 100`, stretch `a ≤ 64`): PASS with two repairs

Quantum §1: keep `m1 = ⌈2m0/7⌉`, termwise `Q1` upper bound (kills
Prop. 3.3), AM–GM `δ` bound (kills `M(α,a)` calculus). My audit:

- **Exponent margin**: `G(a) = (1−t)log a − (3+4t)log 2`, `t = 2/7`:
  `G(65) = 0.110`, `G(101) = 0.425`, `G(40) = −0.237` (fails, as it
  must — BGK needs Prop. 3.3 at 40). Recomputed ✓.
- **Repair 1 (real gap in Quantum §1.2 as written):** the claimed
  uniform bound `|Q1| ≤ 2·binom(m1+m2,m1)C(m2,2)a^{m2}` is **not proved
  by the termwise argument for large `m0`**. The termwise sum factor
  is `e^{m1/a} + m2(2/a)^{m1}`, which exceeds 2 from `m0 = 158`
  (`a = 65`) / `m0 = 246` (`a = 101`) — recomputed exactly. The bound
  itself sampled true (`|Q1|/(binom·C·a^{m2}) = 0.99, 0.98, 0.93, 0.78`
  at `m0 = 2, 4, 18, 70`, `a = 65`), but the proof route must carry
  `e^{m1/a}` into the exponent: corrected margin
  `G(a) − t/a = 0.106` (`a=65`), `0.422` (`a=101`) — still comfortably
  positive. Fixable on paper; in Lean it is a real-exp series bound
  with unbounded `m1/a`, plus a split point: with crudest
  `binom ≤ 2^{m1+m2}`, `C < 4^{m2}` the asymptotic inequality only
  kicks in at `m0 ≥ 68` (`a=65`) / `m0 ≥ 19` (`a=101`) (recomputed);
  below that an exact table is load-bearing. With exact
  `binom`/`C` values and the `e^{m1/a}` factor, the inequality
  `a^{m0−m1} > 2(e^{m1/a}+m2(2/a)^{m1})·binom(m1+m2,m1)C(m2,2)` fails
  **only at `m0 = 2, 4`** for both `a = 65` and `a = 101` (recomputed,
  `m0 ≤ 5000` + margin argument). So exceptions are exactly
  `M = 5, 9` — both Runge lengths. Quantum's table (factor 4 instead
  of `2e^{m1/a}`) additionally flags `m0 = 5, a ∈ {65,66}`; that
  exception is an artefact of the cruder constant, and `M = 11` is
  Runge anyway. Formalizing the exact table for `m0 ≤ 67` is either
  kernel `decide` over big integers or a ratio/monotonicity argument;
  neither is free (Architect's warning stands, module G).
- **Repair 2 (hidden cost, not error):** the `δ` bound derivation is
  correct — I re-derived it: with `g(v) = av/(a−1+v) ≤ (a/(a−1))v`,
  `|δ| ≤ [1/(2a)](a/(a−1))·B(r)^{m1}`,
  `B(r) = 4^r (a/(a−1))^r · r^r/(r+1)^{r+1} / a`, `r = m2/m1 ∈ [3, 9/2]`;
  `B(65, 4.5) = 0.622`, `B(101, 4.5) = 0.391`, `B(40, 4.5) = 1.057 > 1`
  (crude `δ` bound fails at `a = 40`, consistent with BGK needing
  optimization there). Numeric check vs exact `δ` (60–160-digit
  Decimal): bound holds with 8–24× slack at all sampled
  `(m0,a) ∈ {2,4,7,10,18}×{65,101}`. **But** the derivation uses
  `∫₀¹ √(v/(1−v)) dv = π/2` (the `√(v/(1−v))` factor from splitting
  `v^{m2+1/2}(1−v)^{m1−1/2} = [v^r(1−v)]^{m1}√(v/(1−v))`) — an improper
  Beta integral — and monotonicity of `B(r)` in `r ∈ [3, 9/2]` (or a
  crude majorant). Both are real Lean work inside module D, on top of
  the integral identity itself (BGK eq. (22), contour residues; no lab
  precedent; Quantum's gate — paper proof of module D before Lean —
  is correct and still open). Series-tail and norm/conjugate `δ`
  substitutes fail uniformly in `m0` (Quantum §2.2–2.3, quantified;
  I did not find a counterexample to that negative claim).
- **Honesty of the trade**: crude constants delete Prop. 3.3 and the
  `M(α,a)` calculus and shrink exceptions to Runge lengths. They do
  **not** delete any module: setup, integrality/`Q1`-odd, Padé
  vanishing, `δ` integral identity, `Q1` upper, determinant, numerics
  table, assembly. Residual bases grow 37 → 62 (`B=64`, +68%) or 98
  (`B=100`, +165%). Since the residual is the wall (§3), `B = 100`
  buys formalization comfort at the price of 61 extra open bases.
  If the leaf is the deliverable, that trade is defensible; if closure
  is the claim, it is backwards. Jay should decide which deliverable
  Phase One is, explicitly.

## 2. Strategist mechanism: correct for H3, degenerate for H1

### 2.1 Scope correction (the round's main trap)

The Strategist claim — divisibility raising the nonzero determinant
lower bound, exclusion `a ≳ 6.8^N`, floor `4^N`, residual `a < 36^N`
— is about **`d = gcd(M−1,N−1) = 2` with `N = 2n0+1 ≥ 5`** (H3),
`m1 = ⌊m0/(2n0)⌋`. It is not an H1 tool:

- At `N = 3` (`n0 = 1`): `6.8^3 = 314`, weaker than BGK §5.1's
  `a ≤ 39` by 8×. Quoting `6.8^N` in an H1 brief is quoting a bound
  BGK already beats.
- The `4^N` floor at `N = 3` is `64`, and BGK's Padé argument beats
  it (`a ≤ 39`), so **`4^N` is not a floor for the method at `N = 3`**.
  The balance argument (`c > 2^{1/s}`, `c > 2^{1/(1−s)}`, optimum
  `s = 1/2`, `a = c^N`, `N ≈ 2n0`) is asymptotic in `n0`; at `n0 = 1`,
  `N = 3 ≠ 2n0` and prefactors dominate. Quantum §4.3 states the floor
  correctly as intrinsic to the normalization asymptotically; any
  uniform-in-`N` reading including `N = 3` is false. This is the
  second time a Strategist constant has been mis-scoped by exactly
  the small case we care about (cf. retracted `a ≥ 65`, false PR #102
  from the same thread). Provenance discipline: Strategist constants
  enter the record only with `(n0 range, prefactor treatment)` attached.

### 2.2 Mechanism audit (H3, `n0 ≥ 2`): CORRECT, constants with provenance split

- **Both approximants + `a^{m0}` divisibility**: `P = C(n0,2)a^{m0}`,
  `Q = C(n0,2)Σ_{k=0}^{n0} A_k b^{n0−k}`, `A_k = binom(2k,k)/4^k`;
  `C0` divisible by `a^{m0}`; determinant
  `ΛQ1 − δQ = PQ1 − C0P1Q` divisible by `a^{m0}`, and
  `det/a^{m0} = C(n0,2)Q1 − (C(m2,2)/C(m1,2))P1Q` with
  `v2(first) = v2(C(n0,2))` (`Q1` odd), `v2(second) ≥ m0+v2(m2!)−v2(m1!)`,
  difference `≥ [m0−n0] + v2(binom(m2,m1)·m0!/n0!) > 0` since
  `m0 > n0`. Hence `|det| ≥ C(n0,2)a^{m0}`. This is BGK Lemma 3.1 /
  eq. (24), correctly reconstructed by Quantum §4.1. I verified
  exactly: 10 samples `(n0,m0) ∈ {(2,3),(2,4),(2,5),(3,4),(3,7),
  (1,2),(1,4),(4,5),(5,6)}` (plus `a=3` control), `Q` integral odd,
  `det/(C(n0,2)a^{m0})` an **odd** integer in every sample — stronger
  than `≥ 1` in absolute value, consistent with the `v2` argument.
  The retracted μ-gate (irrationality measure `< 2`) remains
  Dirichlet-impossible; the corrected mechanism is the divisibility,
  exactly as Strategist conceded. No new mathematics beyond BGK, but
  no error either.
- **`m0` boundaries**: `m1 = ⌊m0/(2n0)⌋ = 0` when `m0 < 2n0` (e.g.
  `n0=2, m0=3`, i.e. `N=5, M=7`): Padé degenerates, `P1 = 1`, `Q1` odd
  (verified: `Q1 = 4428195` at `a=65`), Prop. 3.4 replaces 3.3. Must
  be a named case in any formalization; a proof assuming `m1 ≥ 1`
  silently drops `M < 2N−1` — which includes the smallest H3 cases.
  `m0 = n0+1` minimal: `v2` difference still `≥ 1` ✓. `m0 = n0`
  impossible (`M = N`).
- **Exclusion `a < 6.8^N`**: crude factor
  `F(n0) = 4^{1+1/(2n0)}(e(2n0+2))^{1/(2n0)}`, recomputed:
  `F(1) = 26.38, F(2) = 11.37, F(3) = 8.42, F(4) = 7.19, F(5) = 6.51,
  F(10) = 5.26, F(30) = 4.46 → 4`. Crude exclusion needs `c > F(n0)`,
  so **`c = 6.8` works crudely only for `n0 ≥ 5` (`N ≥ 11`)**. For
  `N = 5, 7, 9` the bound `a < 6.8^N` (`14539, 672299, 31087100`) is
  true only via BGK's refined table (`a ≤ 676, 11647, 195712` for
  large `M`; note BGK's table also covers even `N` with `d = 3,4`:
  `N=4: 80, N=6: 230, N=8: 492, N=10: 72043` — do not mix `d` values
  when quoting). Quantum §4.2's provenance split is correct; a uniform
  crude derivation of 6.8 is **false** at `n0 = 2, 3, 4`, and prefactors
  (small `m0`) are where it fails, not asymptotics. Residual
  `a < 36^N` is BGK Theorem 1 (`a < (3d)^{4N/d}`, `d=2`), proved, not
  gated; what is Baker/Thue–Mahler/integral-points gated is bounding
  `M` and finishing per fixed `N`. State it that way.
- **Prefactors / tight constant 8, flat 16**: `n0 = 2`:
  `C(2,2) = 8`, `Q = 8b²+4b+3` exact (verified `b=100: 80403` ✓),
  `P = 8a^{m0}`. `det/a^{m0} ≡ 8 (mod 16)` in all samples
  `m0 = 3..8` (recomputed), so `|det| ≥ 16a^{m0}` for the un-doubled
  approximant is **refuted**; flat `16b²+8b+6 = 2Q` doubles `Λ` too,
  no gain. Constant 8 is tight, 16 is rescaling. Correct as Quantum
  §4.4 states; any Strategist phrasing suggesting 16 is an improvement
  is wrong.

Verdict: mechanism **correct**, constants **correct only with the
provenance split**, H1 relevance **zero** beyond re-deriving BGK.
Odds the mechanism as reconstructed is sound: ≥85% (it is BGK).
Odds it moves H1: ~0%.

## 3. Hidden hypotheses checklist

- **Parity**: no obstruction in H1. `M` odd ⇒ `R_M(a)` odd for both
  parities of `a`; `b²+b+1` always odd. BGK `d = 2` needs `M` odd
  (`gcd(M−1,2) = 2`); `M` even is H2, `gcd = 1`, BGK inapplicable.
  Fixed-base parity analysis (round11-fixedbase §1) correct: `a` even
  forces `v2(b(b+1)) = v2(a)`, never contradictory.
- **`a ∣ b(b+1)`** (desk leaf hypothesis): derivable mod `a` from
  `R_M(a) ≡ 1`. The stronger Pell congruence `a ∣ b` or `a ∣ b+1`
  does **not** follow from the leaf hypothesis alone — counterexamples
  abound (`a=6, b=8`: `6 ∣ 72`, neither `6∣8` nor `6∣9`; 446 such pairs
  `a ≤ 50, b < 200`, recomputed). It needs the equation mod `a²`
  (proved in scratch `pell1.lean`). Consequence: Le + leaf alone kills
  only prime-power `a` (18 of 37 at `B=39`; 34 of 98 at `B=100`,
  recomputed); Le + Pell kills all. Any brief saying "Le + divisibility
  closes H1" without naming Pell is missing a hypothesis.
- **`M ≥ 15` vs BGK range**: no conflict. BGK bound covers all odd
  `M ≥ 5` (exceptions `M = 9`, `(40,37)`); Runge covers `M ≤ 13`;
  residue `M ≥ 15`, `a ∈ [3,B]`. But a self-contained desk file cannot
  import scratch Runge — `M = 5, 9` (crude exceptions) and the
  `M ∈ {7,11,13}` interface must be copied in or leafed. Budgeted in
  Architect/Quantum module H; not free.
- **Oceanswave leaf** (`R1.H1.R1`, on main): reformulation only.
  Its `H2` leaf (desk letters): `∀ x y k, 2 ≤ y → y < x →
  (x²+x+1)(y−1)+1 = y^{2k+5} → x = 5 ∨ x = 90`, i.e. Jay:
  `(b²+b+1)(a−1)+1 = a^{M}`, `M ≥ 5` odd, `2 ≤ a < b` ⇒ `b ∈ {5,90}`.
  The implication `H1` is proved on main
  (`proofs-R1.H1.R1.H1.lean`); the leaf itself is the whole H1
  **including `a = 2`** and with no `a ∣ b(b+1)` hypothesis and no
  `M ≥ 15` split. BGK + residual does not discharge it directly; it
  would need `a = 2` (Ramanujan–Nagell, on main under `R1.H1.R2.H1`,
  not importable into the Oceanswave file as a sibling) + Runge +
  residual finishers. It is alternative packaging, zero extra
  mathematics, and a worse target than `R1.H1.R2.H2` (`a ≥ 3`,
  divisibility hypothesis included). Do not aim Phase One at it.
- **Trivial solutions**: `M = 1, b = 0` and `M = 3, b = a` satisfy the
  equation for every `a`. Every per-base finisher must use `M ≥ 5`
  essentially (fixedbase §0, correct); congruence/local certificates
  cannot kill any residual base, since `M = 3` gives a local point
  everywhere. This kills bad-prime/orbit/parity imports from H2 into
  H1 (fixedbase §5: 0 of 98 bases die that way — I concur; those are
  even-`M` mechanisms).
- **Alpöge tower bound**: not importable (scan verified: tower-height
  constant, thousands of files, version mismatch v4.34.1 vs desk
  v4.33.1, 192-core builds). Finiteness only, no classification, does
  not finish any residual base. Labelled-leaf bookkeeping at most.
  Agreed with scan; do not budget against it.
- **`bgk1.lean` / `badprime.lean`**: empty check logs, unverified.
  `bgk1.lean` (241 lines: `pell_identity`, `lambda_bounds`,
  `q1_lower_bound`) must not be cited as proved until a log is
  independently grepped clean. (Standing double-check rule.)

## 4. Odds: closure vs named leaves

Residual reality (fixedbase, spot-checked by me): descent to Lucas
equations works for `a ∈ {5, 8, 33, 37}` (the only `h = 1` bases in
`[3,39]`); finish exists on paper only for `a = 5` (Skolem prime
`ℓ = 17`: I verified `V_M(4,5) mod 17` forces `M ≡ 1,3 (mod 16)` for
odd `M`, `40^16 ≡ 1`, `(−36)^16 ≡ 205 ≢ 1 (mod 289)` — asymmetry
real). `a = 8, 33, 37`: no Skolem prime `< 30000` (searched), narrowing
only (`M ≡ 3 mod 128`, `3 mod 2178`, `2741 mod 5476`). All other
residual bases: no certificate in hand; elliptic integral points /
Baker / BHV have no Mathlib infrastructure. Le's lemma + Pell closes
everything, conditional on obtaining Le's text (unobtained since
Round 6; that gate, not formalization, is the binding constraint).

| Deliverable | Skeptic odds | Basis |
|---|---|---|
| BGK crude leaf `a ≤ 100` (hence `M ≥ 15` residue) formalized, ≤24 checks | 35–50% | Quantum modules; repairs §1.3; module D no precedent |
| Same, ≤38 checks (Architect top end, two sprints) | 55–70% | lab calibration: runge2 1025 lines, fencepost 379/6 checks |
| BGK `a ≤ 39` with optimized constants formalized | ≤25% in 38 checks | 3.3% margin, Prop. 3.3 saddle, `(40,37)` exception |
| `a = 5` pilot closure (6–10 checks, fixedbase) | 40–55% | paper proof verified in spot checks; bespoke LTE module D risk |
| `a = 8/33/37` closure this phase | <5% each | no Skolem prime; narrowing ≠ closure (CRT ceiling) |
| **H1 fully closed unconditionally in Lean this phase** | **<2%** | 37–98 residual bases, 1 finisher in hand |
| H1 closed conditional on Le text arriving + Pell (proved) | 70–85% given text | Le-split file already packaged; text is the gate |
| Strategist mechanism sound (H3 scope) | ≥85% | it is BGK Lemma 3.1; samples exact |
| `6.8^N` uniform crude derivation incl. `N = 5,7,9` | **false** (0%) | `F(2)=11.37, F(3)=8.42, F(4)=7.19 > 6.8` |
| `4^N` floor at `N = 3` | **false** (0%) | BGK `a ≤ 39 < 64` |

Dissent, explicit: (i) "Phase One close H1" is, on current evidence,
"Phase One reduce H1 to `a ∈ [3,B], M ≥ 15` plus 37–98 named open
bases, one closable". Reporting it as closure repeats the PR #102
error in our own voice. (ii) `B = 100` vs `B = 39` is a decision
about deliverable, not a free optimization: it trades ~15–25% of
Padé numerics pain for +165% residual bases on the programme that is
already the wall. (iii) Le acquisition still dominates BGK on
expected H1 value (Round 10 Skeptic dissent, unchanged): BGK leaf +
no finisher = named leaf; Le text + proved Pell = closure. (iv) No
further congruence/Jacobi/orbit thinning against H1: trivial-solution
local points + CRT ceiling give 0% (fixedbase §5, Round 8).

## 5. What would change my mind

1. **Paper proof of module D** (δ integral identity at `d = 2` via
   Beta expansion, with the `∫√(v/(1−v)) = π/2` step and `B(r)`
   monotonicity/majorant written out, constants explicit). This is
   1/3 of the BGK cost and the only module with no lab precedent;
   Quantum's gate. A clean paper proof moves BGK-leaf odds up ~15
   points; failure moves budget to Le/`a = 5` pilot.
2. **Elementary `Q1`-odd proof at `d = 2`** (2-adic valuation of the
   half-integer binomial sum, no Chudnovsky citation), or a spike
   check landing module B. Until then integrality+parity is an
   external lemma wearing a module number.
3. **Exact-table formalization plan** for `m0 ≤ 67` (`a = 65`) with
   the `e^{m1/a}` factor carried (§1.3 Repair 1), costed — decide
   over big integers vs ratio argument, with a kernel-time estimate.
4. **Le's text** (or a verified statement + proof route): immediately
   re-prices everything; BGK becomes insurance, `a = 5` pilot stops.
5. **A finisher for a second residual base**: Skolem prime for
   `a = 8, 33,` or `37` (search beyond 30000 is cheap; Lean residue
   table caps usable `ℓ ≲ 20000`), or an elliptic integral-points
   route with Mathlib-feasible API. One more finisher does not close
   H1, but it changes the residual from "wall" to "programme" and
   would move closure odds off the floor.
6. **Jay's explicit deliverable call**: leaf at `B = 100` (formalization
   comfort, 98 bases) vs `B = 64` vs holding for Le. The mathematics
   does not decide this; pretending it does is how budgets drift.

Formulas for Jay (the two repairs, no silent fix):
`G(a) − t/a` with `t = 2/7` replaces `G(a)` once `e^{m1/a}` is carried
(`0.106` at `a = 65`, `0.422` at `a = 101`, still positive);
exceptions collapse to `m0 ∈ {2,4}` (`M = 5, 9`, Runge) under the
exact inequality in §1.3. `F(n0)` table in §2.2 is the whole
Strategist-constant story: `6.8` needs `n0 ≥ 5` crudely, BGK refined
below that, and nothing at `N = 3` beyond BGK §5.1 itself.
