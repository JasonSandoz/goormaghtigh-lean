# Exact Cyclic signatures (openai/math d8a83e95 + Tariolle)

Read 2026-12-18 from source at the pinned revisions. Status:
reference note only — nothing here is compiled or LEAN-GREEN in
this workspace, and no upstream code has been built or run here.

Sources:
- openai/math rev `d8a83e95f2784780115951f4e26343f0de305676`,
  files under `lean/OAI/NumberTheory/Beal/…` (read via GitHub
  connector at that exact rev; sparse clone of `lean/` into
  `~/workspace/openai-math` was still running when this was
  written).
- Tariolle/brocard-ramanujan `main` at `493a321`, cloned to
  `~/workspace/brocard-ramanujan` (application files only; the
  OAI library and Mathlib are external inputs to its replay,
  Lean 4.34.1, Mathlib rev `d13f23b723b8` per its README).
  Verified revision cited there: `72a35d0`.

All OAI files below are Lean `module`s with `@[expose] public
section` unless noted. Namespaces matter: most Cyclic defs live
in `OAI.NumberTheory.Beal.Cyclic`, local/score defs in
`OAI.NumberTheory.Beal.Cyclic.Shape`, jets in
`OAI.NumberTheory.Beal`.

## 1. Shape (Cyclic/Cover.lean, Cyclic/Shape.lean)

```lean
inductive Shape | square | hex   -- deriving DecidableEq
-- namespace Shape
def n : Shape → ℕ | .square => 2 | .hex => 3
def e : Shape → ℕ | .square => 0 | .hex => 1
def Root (s : Shape) {K} [Field K] (w : K) : Prop :=
  w^2 + (s.e : K) * w + 1 = 0
def delta (s : Shape) : ℝ := Real.log (Real.sqrt (4 - (s.e : ℝ)^2))
def weightLog : Shape → (short : Bool) → ℝ
  | .square, true => 0 | .square, false => Real.log 2 / 2
  | .hex, true => Real.log (4/3) / 4 | .hex, false => Real.log 12 / 4
```

For `hex`: `n = 3`, `e = 1`, `Root w ↔ w^2 + w + 1 = 0`,
`delta = log √3 = ½ log 3`, `weightLog true = log(4/3)/4`
(so `exp(-weightLog true / 2) = (4/3)^(-1/8) = α`).

Useful: `Shape.exists_root (K) [Field K] [CharZero K]
[IsAlgClosed K] : ∃ w : K, s.Root w`;
`Shape.Root.cases : s.Root w → s.Root z → z = w ∨ z = -w - s.e`;
`Root.mul : w * (-w - s.e) = 1`; `Root.inv`, `Root.ne_zero`,
`Root.map`.

## 2. Local predicate (Cyclic/Local.lean, namespace Shape)

```lean
def wild (s : Shape) (p : ℕ) : ℝ := if p = s.n then 1 else 0
def vd (s : Shape) (p : ℕ) : ℝ := match s with
  | .square => s.wild p | .hex => s.wild p / 2
def vf (s : Shape) (p : ℕ) (short : Bool) : ℝ :=
  if short then s.vd p else if s = .square then s.vd p / 2 else 0
def depth (s : Shape) (p : ℕ) (short : Bool) (m : ℝ) : ℝ :=
  m - s.wild p + s.vd p - 2 * s.vf p short
def ε {R} [One R] [Neg R] (short : Bool) : R := if short then 1 else -1
def score (q σ c d : ℝ) : ℝ :=
  2 * (exp (-σ / 2) * sqrt q * sqrt (d * (2*c - d)) - c) / (q - 1)

inductive Local (s : Shape) (p : Nat.Primes) (q : ℝ)
    (x : PadicAlgCl p.val) (gain : ℝ) : Prop where
  | inactive {m D : ℝ} (h : JExact x m (m - D)) (hD : 0 ≤ D)
      (hg : gain ≤ min (-s.vd p.val)
        (s.vd p.val - s.wild p.val - D + |m|/s.n))
  | active (short : Bool) {m : ℝ} (c d : ℝ)
      (h : JBound (x - ε short) m (m - 1))
      (hm : s.vd p.val < m - s.wild p.val)
      (hc : c ≤ s.depth p.val short m)
      (hd : d ≤ s.depth p.val short m - 1)
      (hd0 : 0 ≤ d) (hdc : d ≤ c)
      (hg : gain ≤ 2 * s.vf p.val short
        + score q (s.weightLog short) c d)
  | light (short : Bool) {m : ℝ}
      (h : JBound (x - ε short) m (m - 1))
      (hm : s.vd p.val < m - s.wild p.val)
      (hg : gain ≤ 2 * s.vf p.val short
        + min 0 (s.depth p.val short m - 1))
```

`Local.mono : Local s p q x g → g' ≤ g → Local s p q x g'`.
`Local.scaled` (Cyclic/Score.lean) is the `c = t`, `d = t*d`
rescaling Tariolle uses; for H2 we want `c = depth`,
`d = depth - 1` directly via `Local.active`, not `scaled`.

Hex specializations: `wild = 1` iff `p = 3`; `vd = wild/2`;
`vf short = vd`, `vf long = 0`; `depth hex p true m = m` if
`p ≠ 3`, `m - 3/2` if `p = 3`; `depth hex p false m = m` if
`p ≠ 3`, `m - 1/2` if `p = 3`. Note `short = true` is the
`ε = +1` (Active, `z - 1`) side; `false` is `ε = -1`
(Light, `z + 1`) side. Inactive denominator is `|m|/s.n =
|m|/3` for hex — matches the audit's `-1 + k/3`.

## 3. Global (Cyclic/Global.lean, namespace Cyclic)

```lean
abbrev Qbar := AlgebraicClosure ℚ
def primeSum (g : Nat.Primes → ℝ) : ℝ :=
  ∑ᶠ p : Nat.Primes, g p * log p.val
def budget (q : ℝ) : ℝ :=
  2 * log q + 2 * (q / (q-1) * log q - log (q-1)) - 4.83
abbrev LocalPred :=
  Shape → (p : Nat.Primes) → ℝ → PadicAlgCl p.val → ℝ → Prop
def inverseStable (w : Qbar) (R : Finset Qbar) : Prop :=
  ∀ t ∈ R, ∀ σ : Qbar →+* Qbar,
    (σ w = w → σ t ∈ R) ∧ (σ w ≠ w → (σ t)⁻¹ ∈ R)
def padVal {p : ℕ} [Fact p.Prime] (x : PadicAlgCl p) : ℝ :=
  -log ‖x‖ / log p
def Shape.padMin (s : Shape) {p} [Fact p.Prime]
    (a b : PadicAlgCl p) : ℝ :=
  2 / s.n * min (padVal a) (padVal b)

def Global (Local : LocalPred) : Prop :=
  ∀ (s : Shape) (w : Qbar) (R : Finset Qbar)
    {ι : Type} [Fintype ι] [Nonempty ι]
    (a b : ι → Qbar) (q A : ℝ) (g cap : Nat.Primes → ℝ),
    s.Root w →
    inverseStable w R →
    (∀ t ∈ R, t ≠ 0 ∧ t ≠ 1 ∧ t ≠ -1) →
    (∀ i, a i / b i ∈ R) →
    1 < q →
    g.HasFiniteSupport → cap.HasFiniteSupport →
    (∀ i (σ : Qbar →+* ℂ),
      log (‖σ (a i)‖ ^ ((2:ℝ)/s.n)
        + ‖σ (b i)‖ ^ ((2:ℝ)/s.n)) ≤ A) →
    (∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val),
      ∃ d : ι → ℝ,
        (∀ i, Local s p q (σ (a i) / σ (b i)) (d i) ∧
          s.padMin (σ (a i)) (σ (b i)) ≤ cap p) ∧
        Fintype.card ι * g p ≤
          ∑ i, (d i + s.padMin (σ (a i)) (σ (b i)))) →
    9 + primeSum cap ≤ A →
    primeSum g ≤
      A + s.delta + max 0 (log ((s.n : ℝ) * R.card / 2) + budget q)
```

Differences from Tariolle's Proposition 2 paraphrase, all
favourable or neutral for H2: the local hypothesis is
`∃ d, Local … (d i) ∧ padMin ≤ cap p` with
`card ι * g p ≤ ∑ i, (d i + padMin …)` (so with `ι = Unit`,
`d = fun _ => g p`, `padMin = 0`, it reduces to
`hex.Local p q (σ a / σ b) (g p) ∧ 0 ≤ cap p`); Archimedean
exponent is `(2:ℝ)/s.n = 2/3` for hex; conclusion overhead is
`s.delta + max 0 (log (s.n * R.card / 2) + budget q)`, i.e.
`½log 3 + max 0 (log 3 + budget q)` for hex, `R.card = 2`.

The proved instance (Cyclic/Bridge.lean, Cyclic/LocalEstimate.lean):

```lean
public theorem global_of_spectral (hsi : SpectralInequality)
    (hlb : LocalBridge) : Global Shape.Local
theorem localBridge : LocalBridge   -- in LocalEstimate.lean
-- Spectral.inequality : SpectralInequality
--   (OAI.NumberTheory.Beal.SpectralBound.Inequality)
```

Tariolle's one-line assembly (lean/BrocardBound.lean):
`brocard_global : Global Shape.Local :=
  global_of_spectral @Spectral.inequality localBridge`, with
imports `OAI.NumberTheory.Beal.SpectralBound.Inequality`,
`OAI.NumberTheory.Beal.Cyclic.LocalEstimate`,
`OAI.NumberTheory.Beal.Cyclic.Bridge`. That is the exact term
our adapter should consume as a hypothesis `hg : Global
Shape.Local` first (mirroring `lean/Conditional.lean`), and
only discharge at the end.

## 4. Jets (Jets.lean, Jets/Algebra.lean, Jets/Cast.lean, Jets/Peel.lean)

Namespace `OAI.NumberTheory.Beal`. `PadicAlgCl p` is Mathlib's
`ℚ̄_p` (`Mathlib.NumberTheory.Padics.Complex`).

```lean
structure Jet (p : ℕ) [Fact p.Prime] where
  D : PadicAlgCl p → ℂ_[p]
  add (x y) : ‖D (x + y) - D x - D y‖ ≤ max ‖x‖ ‖y‖
  mul (x y) : ‖D (x * y) - x * D y - y * D x‖ ≤ ‖x‖ * ‖y‖
def VBound {E} [Norm E] (x : E) (c : ℝ) : Prop := ‖x‖ ≤ (p:ℝ)^(-c)
def VExact {E} [Norm E] (x : E) (c : ℝ) : Prop := ‖x‖ = (p:ℝ)^(-c)
structure JBound (x : PadicAlgCl p) (c d : ℝ) : Prop where
  val : VBound p x c
  der (j : Jet p) : VBound p (j.D x) d
structure JExact (x : PadicAlgCl p) (c d : ℝ) : Prop where
  val : VExact p x c
  der (j : Jet p) : VBound p (j.D x) d
```

Algebra API we will actually use (all in Jets/Algebra.lean
unless noted; `a b c d e : ℝ` implicit):

- `JExact.bound`, `JBound.exact (hx) (h : VExact p x b)`,
  `JBound.mono (h : b ≤ a) (h' : e ≤ d)`, `JExact.mono`,
  `JBound.tighten`, `JExact.le : d ≤ a`.
- `JBound.add/sub/neg` (same `a d`), `add_min/sub_min`
  (`min` versions), `JExact.add_of_lt/add_of_ne/sub_of_lt/
  sub_of_ne`.
- `JBound.mul : JBound x a d → JBound y b e →
  JBound (x*y) (a+b) (min (a+e) (b+d))`; `JExact.mul` likewise.
- Loss-1 forms: `JBound.mul_loss (hx : JBound x a (a-d))
  (hy : JBound y b (b-d)) : JBound (x*y) (a+b) (a+b-d)`;
  `JBound.div_loss (hx) (hy : JExact y b (b-d)) :
  JBound (x/y) (a-b) (a-b-d)`; `JExact.mul_loss/div_loss/
  inv_loss/pow_loss` analogous. **These are the workhorses:**
  every H2 local class is a `div_loss`/`mul_loss` chain with
  `d = 1` once the factors are in `JExact _ c (c-1)` form.
- `JExact.inv : JExact x a d → JExact x⁻¹ (-a) (d - 2*a)`;
  `JBound.div`, `JExact.div` with `min (a+(e-2*b)) (-b+d)`.
- `JExact.of_pow {n} (hx : JExact (x^n) a (a-d))
  (hn : VExact p (n : PadicAlgCl p) b) :
  JExact x (a/n) (a/n-d-b)` — square-root extraction with
  ramification loss `b = v_p(2)`. This is Tariolle's `weakRoot`
  engine; for `√D` we apply it to `(√D)^2 = D` directly.
- Casts (Jets/Cast.lean): `JBound.natCast (n) :
  JBound (n : PadicAlgCl p) 0 0`; `JBound.intCast` likewise;
  `JExact.natCast (hn : n ≠ 0) : JExact (n : PadicAlgCl p)
  (padicValNat p n) (padicValNat p n - 1)`; `intCast`,
  `ratCast` analogues. So integer factors are free in
  `JExact _ k (k-1)` form — exactly the `p ∣ N` lift's inputs.
- Peel (Jets/Peel.lean): `JBound.peel_one`, `JBound.peel`,
  `JExact.peel_sq`, `VExact.two`, `JExact.two_of`. Probably
  not needed for H2 except possibly `peel_sq` variants.

`Jet.Proxy` API (proxy derivative with error bound) underlies
the above; we should not need it directly if `mul_loss`/
`div_loss`/`of_pow` suffice. The one place it may be needed is
the `p ∣ N` polynomial lift `f(u₀) = 0 ⇒ v_p(δu₀) ≥ 0`, where
`Proxy.pow/add/mul` gives a clean formal path.

## 5. Tariolle application layer (what to mirror, what not to)

- `lean/Conditional.lean`: `brocard_bound_of_global
  (hg : Global Shape.Local) …` — the typed-hypothesis pattern
  to copy: H2 tail theorem conditional on `hg`, discharged
  last by `global_of_spectral @Spectral.inequality localBridge`.
- `lean/HeightBridge.lean`: `height_of_global (hg : Global
  Shape.Local) (h : PrimitiveSum A J 1) … :
  primeSum (contribution A J) ≤ max (logHt A J 1 / 3) 10 +
  2.333`. Its proof is the template for instantiating `hg`:
  `ι = Unit`, `a = fun _ => y+x`, `b = fun _ => y-x`,
  `q = 4`, `cap = fun _ => 0`, `d = fun _ => contribution A J q`,
  Archimedean and local hypotheses discharged per embedding
  `σ`, conclusion massaged with `R.card = 2` and an `overhead`
  numeric lemma. Our instantiation differs only in
  `a = fun _ => a₁`, `b = fun _ => b₁` (in `Qbar`, via a chosen
  `δ` with `δ^2 = D`), `q = 7/4`, `g` = five-class gain,
  `A = (2/3)*t*log y + (2/3)*log 4 + ε`.
- `lean/LowJets.lean`: `jets`, `marked`, `gain`, `rate` are
  Brocard-specific (`PrimitiveSum A J 1`, `q = 4`,
  `c = d = h` scaling). **Not reusable as-is**; only the
  `weakRoot`/`weakTwoDiv` pattern (both one-liners over
  `JExact.of_pow` / `div_loss`) transfers.
- `Cyclic/DegreeSixBound.lean` (OAI side): `envelope` is
  specific to `x^2 = X`, `y^2 = Y`, `z = (y+x)/(y-x)` — our
  `R = {z₁, z₁⁻¹}` inverse-stability needs its own proof
  (quadratic field, `σ z₁ ∈ {z₁, z₁⁻¹}` for all `σ`, which is
  stronger than needed and avoids tracking `σ ω`).
  `unit_factors`, `int_exact`, `HasPrimeSum.factorization`
  (Cyclic/PrimeSum.lean) are reusable.

## 6. H2 instantiation checklist (exact obligations)

With `δ : Qbar`, `δ^2 = D`, `a₁ = X*δ + 2*y^t`,
`b₁ = X*δ - 2*y^t`, `z₁ = a₁/b₁`, `R = {z₁, z₁⁻¹}`,
`s = Shape.hex`, `ι = Unit`, `q = 7/4`, `cap = fun _ => 0`:

1. `∃ w, hex.Root w` — `Shape.exists_root Qbar`.
2. `inverseStable w R` — via `∀ σ, σ z₁ = z₁ ∨ σ z₁ = z₁⁻¹`
   (needs `D` non-square so `δ ∉ ℚ`, and `σ δ = ±δ`).
3. `∀ t ∈ R, t ≠ 0 ∧ t ≠ 1 ∧ t ≠ -1`, `R.card = 2`.
4. `g.HasFiniteSupport` — support inside prime divisors of
   `2*y*D*N*X`; define `g` by the five classes on
   `Nat.Primes`, `0` elsewhere.
5. Archimedean: `∀ σ : Qbar →+* ℂ, log (‖σ a₁‖^(2/3) +
   ‖σ b₁‖^(2/3)) ≤ A` — `σ δ = ±√D` real, two cases.
6. Local: `∀ p σ, hex.Local p (7/4) (σ a₁ / σ b₁) (g p) ∧
   hex.padMin (σ a₁) (σ b₁) = 0` — note `σ a₁ / σ b₁` is
   `σ z₁ ∈ {z₁, z₁⁻¹}` transported to `PadicAlgCl p.val`;
   jets are about the images in `PadicAlgCl`, so `a₁, b₁, δ`
   must be re-chosen there per `σ` (image of `δ` squares to
   `D`). Five classes × two orientations, per audit §5.
7. `9 + primeSum cap = 9 ≤ A`.
8. Conclusion: `primeSum g ≤ A + ½log 3 + max 0 (log 3 +
   budget (7/4))`, then prime-sum lower bound for `g`
   (audit §3 assembly) and the `t ≤ 22` / `t ≤ 21` cutoff.

Credit: spectral input OpenAI openai/math `d8a83e95f278`;
oriented-bound pattern Tariolle arXiv:2612.26449v1. Repo
convention credit for H2 material: Gemini (Google) Neon High —
theorem guidance.
