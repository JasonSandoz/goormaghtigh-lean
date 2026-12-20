# R1.H2 — Goormaghtigh, three digits against an even number of digits

Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2` of
[JasonSandoz/goormaghtigh-lean](https://github.com/JasonSandoz/goormaghtigh-lean).
This branch contains **only** material relevant to step **H2** of reduction
**R1** of the Goormaghtigh conjecture on
[Left to Solve](https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions)
(open, 22 points). The `main` branch keeps everything; sibling branches
cover H1 (odd length, Yuan 2005) and H3 (both lengths ≥ 4). The previous
1655-line zone README is preserved as `h2_zones_readme.md`.

Credit convention: theorem guidance by **Gemini (Google) Neon High** is
credited in every submission derived from this work. The spectral-tail
material additionally credits **OpenAI** (formalized cyclic spectral
inequality, `openai/math` @ `d8a83e95f278`) and **Tariolle**
(arXiv:2612.26449).

## The problem

A Goormaghtigh number is an integer that is a repunit (all digits 1) in
two distinct bases, with at least three digits in each. The only known
examples are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_n(b) = 1 + b + \dots + b^{n-1} = (b^n-1)/(b-1)$. The conjecture
says there are no others. Reduction R1 (@tatashbar) splits according to
the digit lengths: H1 = 3 against odd $n$ (Yuan's theorem), **H2 = 3
against even $n$ (this branch, open)**, H3 = both lengths $\ge 4$ (open).

Note both known solutions have odd $n$, so H2 in fact asserts there is
**no** solution at all with $n$ even; the `31 ∨ 8191` disjunction is kept
for uniformity with H1/H3.

## Exact statement to prove (or disprove)

From `lab/tree/R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`), the exact Lean target:

```lean
/-- Three digits against an even number of digits (open). -/
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

A Left-to-Solve solution is a single file
`proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H2.lean` proving
`OMA.solution : type_of% @…H2`, kernel-accepted, no `sorry`, axioms
⊆ {`propext`, `Classical.choice`, `Quot.sound`}; a disproof proves its
negation as `OMA.disproof`. Alternatively the step may be reduced into
2–4 genuine hypotheses, each becoming its own step. Sub-reductions
already on the site: R1.H2.R1 (@rickmanelius; leaves $y \equiv 0 \pmod 6$
and $y \equiv 2 \pmod{18}$, both open) and R1.H2.R2 (@danwahl; $t=2$
leaf proved, $t \ge 3$ leaf open) — see `lab/tree/R1.H2.R1.lean`,
`lab/tree/R1.H2.R2.lean`.

## Theory and formulas

Desk notation: write $n = 2t$, $y$ = small base, $x$ = large base. The
equation is

$$x^2 + x + 1 = R_{2t}(y) = \frac{y^{2t}-1}{y-1}, \qquad (y-1)(x^2+x+1) = y^{2t}-1.$$

Basic structure (all formalized in the R1.H2.R1 reduction):

- $y$ is even: for odd $y$, $R_{2t}(y)$ is a sum of $2t$ odd terms,
  hence even, but $x^2+x+1$ is odd.
- Factorization: $x^2+x+1 = (y+1)\,R_t(y^2) = R_t(y)\,(y^t+1)$.
- Every prime $p \mid x^2+x+1$ is $3$ or $\equiv 1 \pmod 3$, and
  $9 \nmid x^2+x+1$; hence $y \not\equiv 1 \pmod 3$.
- $(x-y)(x+y+1) = y^3 R_{2t-3}(y)$, with $\gcd$ of the factors dividing
  $2y+1$; so $y = ab$ coprime with $a^3 \mid x-y$, $b^3 \mid x+y+1$.
- $n = 4$ ($t = 2$) is impossible: it reduces to $x^2+x = y^3+y^2+y$,
  a 3-descent on the conductor-19 elliptic curve (closed in-repo,
  `h2_r2_h1.lean`; also the proved R1.H2.R2.H1 leaf).
- Jacobi-symbol obstructions: modulo cyclotomic values $\Phi_k(y)$,
  $4y+1$ (or $8y-7$) must be a square, and quadratic reciprocity moves
  the condition to a fixed modulus (17, 13, 7, 19, 241, …).
- If $y \equiv 2 \pmod 3$ then $y \equiv 2 \pmod 9$, $t$ is odd, and
  every divisor of $t$ is $\equiv 1 \pmod 6$ (so $n \equiv 2 \pmod{12}$,
  $n \ge 14$). This is leaf H2 of R1.H2.R1; leaf H1 is $y \equiv 0
  \pmod 6$, $t \ge 3$.

Norm form used by the spectral tail: with $D = y-1$, $N = 3y+1$,
$X = 2x+1$,

$$(2y^t)^2 - D X^2 = N,$$

so in $K = \mathbb{Q}(\sqrt D)$, $a_1 = X\sqrt D + 2y^t$ and
$b_1 = X\sqrt D - 2y^t$ satisfy $a_1 b_1 = -N$, $a_1 - b_1 = 4y^t$,
and $z_1 = a_1/b_1$ is fed to the cyclic spectral inequality at
$q = 7/4$ (local classes: $p \mid y$ Active, $p \mid N$ Inactive with
jet loss, $p \mid D$ Light, $p \mid X$ and generic $p$ Inactive).

### What is closed, what is open

Current state: `STATUS.md` (single source of truth); working rules:
`agents.md`; labelled hypotheses: `OBLIGATIONS.md`. Head `1c3418e`,
Lean v4.34.1, Mathlib `d13f23b7`, openai/math `d8a83e95f278`,
standard axioms only where a check log is named.

Closed/checked in this repo (per named logs in STATUS.md):

- **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean` +
  Track B/pronic/square files; assembly coverage verified
  970/970, wiring patch designed not applied — the old
  `closed_small` bridge field cannot discharge as stated and is
  to be replaced by `closed_small_assembly` + labelled
  `pronic_large_t`).
- Spectral tail $t\le22$, $t\le21$ once $\log y\ge8.2$, unconditional
  on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$
  (`h2_spectral_hg_full.lean`, `hg_proved`, `h2_spectral_hg_check.log`).
- Branch-A $t=22$ finite range, now checked to $y\le4096$
  (`h2_t22_finite.lean`, `h2_t22_y4096_ext.lean`; not yet wired
  into bridge dispatch).
- `closed_small_52`: 33 bases killed, 19 pronic bases reduced to
  $t\equiv1\pmod{2520}$, not yet closed against $t\le22$.
- Odd $y$, $y \equiv 4 \pmod 6$, prime powers, square $y$,
  Richaud–Degert and small-unit families, most of $3y+1 = m^2$.
- Coleman/Selmer certificate bridges checked EXIT:0 ($p=2,3,5$
  + Branch A two-disk $p=3$; labelled C1–C3 fields, **no Coleman
  or Selmer data instantiated yet**). C7 $h_K=1$ certified
  unconditional; C13 full certify timed out (3600s,
  GRH-conditional), C19 GRH-conditional. C7 Selmer export
  attempted, failed on beta span / nfhilbert cost; fast
  idealstar-coordinate design ready. No matrix yet.
- Branch A $t=20,21$: height bounds checked (constant 202/100,
  $y<1800000$ / $y<12800$) + finite sweep certificate EXIT:0
  (`h2_t20_t21_finite.lean`); closed modulo assembly wiring.
  Valuation-kill ($x\equiv4\pmod9$ filter) EXIT:0.
- Pronic $y = k(k+1)$: the BHV hypothesis as quantified is
  **false** ($Q=0$ counterexample) and is not relied on;
  pronic19 has an unconditional non-Wieferich sequence-level
  kill, with the orientation bridge to the assembly still open.

Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,19\}$
($t=20,21$ height+sweep checked, wiring owed; zero-slack
Selmer ker main risk, $t=18$ worst); branch B
$y\equiv20\pmod{36}$, $t\in\{7,13,19\}$ (C7 Coleman S-centred
gate $A(2)\not\equiv0\pmod3$ conditional on Selmer s=1;
C13/C19 per-t row empirical); small-$t$ $t\in\{3,4,5\}$;
pronic orientation bridge; assembly wiring. Uncommitted until
both walls finished. **R1.H2 is not closed.**

### Spectral tail (hg discharged at 1c3418e)

`h2_spectral_adapter.lean` (plus copies `h2_spectral_adapter_v2.lean`,
`h2_spectral_bridge_full.lean`, `h2_spectral_hg_full.lean` — four
near-copies, drift risk) adapts the equation to OpenAI formalized
cyclic spectral inequality at $q=7/4$, all ten `AdapterInputs`
discharged. `hg : Global Shape.Local` is proved in
`h2_spectral_hg_full.lean` (`hg_proved`, 798-module openai/math
closure @ `d8a83e95f278`), giving unconditional $t\le22$ on the slice
above and $t\le21$ once $\log y\ge8.2$ (log
`h2_spectral_hg_check.log`, standard axioms; one unused-`ring`
linter warning in adapter logs). At $t=19$ the same constants give
$\log y<36$ (corollary checked EXIT:0 in adapter/v2/bridge_full
2026-12-19; hg_full copy unchecked; see STATUS.md). The tail still cannot be embedded
in a single-file Left-to-Solve submission as-is (submission pin
Lean v4.33.1 vs v4.34.1 here, plus the 798-module closure), and
`h2_check.sh` runs serialized single-file checks.

Remaining finite landscape: branch A $t\in\{6,\dots,21\}$ ($t=22$
eliminated standalone to $y\le4096$, not yet wired into bridge
dispatch); branch B $t\in\{7,13,19\}$; small-$t$ $t\in\{3,4,5\}$.
Composite $t$ does not pull back to lower curves. See
`plan.md`, `STATUS.md`.

## Layout of this branch

- `h2_*.lean` (+ `*_check*.lean` assembled checks and `.log` evidence):
  the H2 proof files — zone carve, frontier, Track B, Eisenstein locks,
  Nagell ladders, pronic/BHV, conductor descent, Chabauty $t=6,8$, …
- `lab/tree/R1.lean`, `lab/tree/R1.H2.R1.lean`, `lab/tree/R1.H2.R2.lean`,
  `lab/tree/proofs-R1.H2.R2.H1.lean`: reduction statements/leaves.
- Shared infrastructure used by H2: `assemble_check.py`, `bgk*.lean`,
  `ct_*.lean`, `quad_ideal_bridge*.lean`, `hensel_split_full.lean`,
  `qadic_aligned*.lean`, `jacobi*.lean`, `c{3,4,5}_mod*_sieve.lean`,
  `composite_*.lean`, `runge*.lean`, `pell1.lean`, `abc*.lean`, …
- `STATUS.md`, `plan.md`, `agents.md`, `OBLIGATIONS.md`, `REFERENCES.md`,
  `dead_end.md`:
  state, plan, working rules, labelled hypotheses, dead ends.
- `drafts/`: swarm drafts and audits (unchecked unless STATUS says
  otherwise), incl. `drafts/check_logs_overnight/`.
- `submission/MANIFEST.md`, `submission/build_package.py`: Round-9
  H1/H3 submission packaging, not submitted, no H2 leaf file yet;
  see scope banner in the manifest.
- `h2_plan.md` is **stale** (pre-spectral-tail, banner in file);
  `plan.md` is current.

## Conventions

- Lean files import only the libraries they need — never
  `import Mathlib` wholesale when specific modules suffice.
- Lean checks are strictly serialized: one at a time, main agent
  only; swarm agents run no Lean. Swarm coding/research uses
  10 agents with disjoint scopes. See `agents.md`.
- Conditional results are labelled hypotheses in structures, never
  `sorry`/`axiom`/`native_decide`.
