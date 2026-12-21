# Swarm99 — Poitou linkage hypotheses + term-by-term bridge spec

Scope: light EXECUTE only. Source of truth for the frozen target:
`drafts/swarm98_poitou_hyp_freeze.md`; field definitions checked
against `drafts/PoitouBDDFCert.lean` (`BDDFWitness` :523-529,
`BDDFCertData` :532-544, `stepH`/`logDKUpper` :546-550,
`witnessTermLower` :556-564, `certWeightLower` :566-568,
`poitouCeilingUpper` :571-574, `checkWitnessValid` :577-582,
`checkBDDFMargin` :585-590, `PoitouBDDFHyp` :607-611).
**No git, Lean, heavy, GHA, or download was run.** This file is a
specification of what must be supplied *before* any external
discharge of `PoitouBDDF.PoitouBDDFHyp` can be accepted. It proves
nothing, constructs no certificate, and changes no label:
`delta_paid=0`, GRH/certify labels unchanged, venue label mandatory
(in-repo unconditional ≠ LTS-submittable: single file, no external
imports, 30 min / 7 GB).

## 0. The gap this spec closes (on paper only)

Frozen target (swarm98 §1, verbatim):

```lean
def PoitouBDDFHyp (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ) : Prop :=
  B < deltaClass →
    checkBDDFMargin cert = true →
      certWeightLower cert ≤ poitouCeilingUpper cert
```

The body links neither `K` nor `deltaClass` nor any `cert` field to
the mathematics in its docstring (swarm98 §1.1). Therefore an
external explicit-formula theorem, however correct, discharges
nothing until the following chain is exhibited at the intended
instantiation (`K = K_t`, `n = 2t-1`, `r1 = 1`, calibrated `d = 8`;
t9 `n=17`, t12 `n=23`):

```
(certWeightLower cert : ℝ)
  ≤  analytic prime sum  P(f_analytic, L/K, witnesses)      [§3, LHS]
  ≤  analytic ceiling    A(f_analytic, K, d)                [external formula]
  ≤  (poitouCeilingUpper cert : ℝ)                          [§3, RHS]
```

plus the linkage package (§2) that makes `P` and `A` refer to the
same `K`, `L`, `S`, `deltaClass`, and `cert` as the Prop. Every
inequality above is a named obligation below; an obligation marked
OPEN is not discharged by `checkBDDFMargin = true`, by the
calibration records, or by statement-matching an external theorem.

Two different `f`'s throughout (swarm98 §3): `f_analytic` (plateau
autocorrelation, C1 piecewise-quadratic, `f''` jumps; or `f_cos`,
C1 at endpoints) is the only object an external `F`-hypothesis may
be applied to; `fStepRat`/`fStep` (piecewise-linear interpolant of
`fRat M g k = autocorr M g k / R0 M g`, C0 only) is the certified
in-tree object. Any bridge line that silently identifies them is
invalid until §2.5 is discharged.

## 1. Exact fields to be linked

### 1.1 `BDDFCertData` (`PoitouBDDFCert.lean:532-544`)

| field | type | enters target via | linkage owed (§2) |
|---|---|---|---|
| `n` | `ℕ` | `archUpper … cert.n cert.r1` | `cert.n = [K : ℚ]` |
| `r1` | `ℕ` | `archUpper … cert.n cert.r1` | `cert.r1 = nrRealPlaces K` (= 1 intended) |
| `d` | `ℕ` | `poleTerm … cert.d` | `cert.d = [L : K]`, and vs `B` (flag P3) |
| `B` | `ℕ` | **nowhere in the file** | `cert.B = B` (the Prop argument) or delete/ignore by decision (P2) |
| `logDK_num`, `logDK_den` | `ℕ`, `ℕ` | `logDKUpper = logDK_num / logDK_den` (:549-550) | `(logDKUpper cert : ℝ) ≥ log \|D_K\|` |
| `M` | `ℕ` | `fRat`/`fStepRat`/`poleTerm`/`archUpper` | kernel length; `0 < M` from checker |
| `g` | `Fin M → ℕ` | same | step weights defining `f_analytic`/`fStepRat` (§2.5) |
| `h_num`, `h_den` | `ℕ`, `ℕ` | `stepH = h_num / h_den` (:546-547) | `stepH` = mesh `h > 0` of §2.5 |
| `logTerms` | `ℕ` | `logNatLower/Upper p logTerms` | atanh truncation; soundness §3 L3 |
| `witnesses` | `List BDDFWitness` | fold-sum in `certWeightLower` | genuine split prime ideals, no double count (§2.4) |

Derived quantities that must be named, not re-derived ad hoc:
`cert.stepH : ℚ`, `cert.logDKUpper : ℚ`, `R0 cert.M cert.g`
(denominator in `fRat` and `poleTerm`; checker gives `0 < R0`),
`poleTerm M g h d = 2 * h * (∑ i, g i)^2 / (d * R0 M g)` (:394-395),
`archUpper M g h n r1 = (1 - fRat M g 1) * (M1_upper n r1 / h +
M2_upper n r1 / h^2)` (:424-425) with moment constants
`c_x_sinh_upper`, `c_x_1cosh_upper`, `c_x2_sinh_upper`,
`c_x2_1cosh_upper` (:412-415) inside `M1_upper`/`M2_upper`
(:418-421).

Already supplied by `checkBDDFMargin cert = true` (:585-590), do
not re-hypothesise: `0 < M`, `0 < R0 M g`, `0 < d`, `0 < h_num`,
`0 < h_den`, `0 < logDK_den`, `1 ≤ logTerms`, every witness passes
`checkWitnessValid`, and `poitouCeilingUpper cert <
certWeightLower cert` (via `checkBDDFMargin_spec` :592-596). Note
the checker does **not** give `0 < n`, `r1 ≤ n`, `0 < logDK_num`,
primality of any `w.p`, or any relation to `K`.

### 1.2 `BDDFWitness` (`PoitouBDDFCert.lean:523-529`) and `WitnessKind` (:515-518)

| field | type | enters target via | linkage owed (§2.4) |
|---|---|---|---|
| `p` | `ℕ` | `logNatLower/Upper w.p`, coeff denominator `w.p ^ w.m + 1` | norm of a prime ideal of `K` (flag P5: rational prime vs ideal norm) |
| `m` | `ℕ` | exponent `w.p ^ w.m`, argument `w.m * logLB/UB` | prime-power exponent in the explicit-formula summand |
| `alphaNorm` | `ℕ` | only `checkWitnessValid` norm equation | `\|Norm_K(α)\|` for an actual `α` with `(α)` as in §2.4 |
| `kind` | `WitnessKind` | only `checkWitnessValid` | `principal` vs `sPaired qNorm` semantics (§2.4, flag P5) |
| `mult` | `ℕ` | coeff factor `4 * mult * logLB / (p^m + 1)` | count of distinct ideals this entry represents; no double count |

`checkWitnessValid` (:577-582) gives only `2 ≤ p`, `1 ≤ m`,
`1 ≤ mult`, and `alphaNorm = p` (principal) resp.
`2 ≤ qN ∧ alphaNorm * qN = p` (`sPaired qN`). It does not give:
`p` prime, `alphaNorm` a norm from `K`, existence of `α`, `β`, or
an ideal `q` of norm `qN`, or splitting in any `L`. All of that is
linkage, §2.4.

## 2. Linkage hypotheses (the package to supply, ours-side)

Recommended shape (flag P1): a separate structure/lemma, **not** an
edit to the frozen Prop, e.g. spec-only:

```lean
-- SPEC ONLY, not in tree; names provisional.
structure PoitouLinkage (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ) : Prop where
  -- §2.1 field invariants, §2.2 delta/L, §2.3 discriminant,
  -- §2.4 witnesses, §2.5 kernel.  Fields enumerated below.
```

A discharge attempt must instantiate every field below at the same
`K B cert deltaClass` as the `PoitouBDDFHyp` being proved. Partial
instantiation (e.g. invariants for `K_12` but witnesses for `K_9`)
pays nothing.

### 2.1 Field invariants of `K`

- LNK-K1: `cert.n = Module.finrank ℚ K` (or the tree's degree
  notion for `K_t`; parent to pin the exact Mathlib spelling).
- LNK-K2: `cert.r1 = NumberField.nrRealPlaces K`, and for the
  intended instantiation `cert.r1 = 1`, `cert.n = 2t - 1`
  (t9: 17, t12: 23). Derived, must be stated: `r2 = (n - r1) / 2`,
  `n = r1 + 2 * r2`; a candidate with `r1 = 0` or `r2 = 0`
  hard-coded is killed here (swarm98 §2).
- LNK-K3: `K` is the intended `K_t` (same model/embedding as the
  witness and discriminant data), not merely some number field with
  the same `(n, r1)`. The Prop cannot express this; the linkage
  proof must carry the identification used by the rest of R1.H2.

### 2.2 `deltaClass`, `B`, `d`, and existence of `L`

- LNK-D1: `deltaClass` equals the actual `delta_class` quantity of
  R1.H2 for `K` (parent to pin definition and the set `S`; neither
  `S` nor `delta_class` appears in `PoitouBDDFCert.lean` — flag P4).
- LNK-D2: `cert.B = B`. (`cert.B` is currently unused; without this
  the certificate and the Prop can refer to different bounds.)
- LNK-D3: `B < deltaClass` ⇒ there exists `L/K` Galois with
  elementary abelian 2-group, unramified at all finite **and**
  infinite places, splitting every prime in `S` and every real
  place of `K`, with `cert.d = Module.finrank K L`.
- LNK-D4: the relation between `d`, `B`, `deltaClass` is stated
  exactly. The docstring (:600-606) says `d = 2^(B+1)`; both
  calibrations have `d = 8`, which would force `B = 2`. Whether
  that is the intended `B` at t9/t12, or `d` is a chosen subextension
  degree `≤ 2^(deltaClass)`, or the docstring is stale, is flag P3 —
  resolve before any external specialisation, since `poleTerm`
  scales as `1/d` and a wrong `d` is charged against the t12 margin
  +2.183851 (swarm98 §4).
- LNK-D5: every witness prime ideal (§2.4) splits completely in
  this same `L` (not a per-witness extension), and the splitting
  hypothesis the external formula actually needs (complete split vs
  Frobenius trivial vs `S`-split) is quoted verbatim from the
  candidate and matched here.

### 2.3 Discriminant

- LNK-R1: `log |D_K| ≤ (cert.logDKUpper : ℝ)`, where `D_K` is the
  absolute discriminant of the same `K` as LNK-K3, with the exact
  Mathlib discriminant notion named. Direction is load-bearing:
  `logDKUpper` sits on the ceiling side, so an upper bound is what
  the bridge consumes (§3 R1); a lower bound or `rd_K` value alone
  does not discharge it.
- LNK-R2: normalisation pinned: natural log, `log|D_K|` not
  `log rd_K = (log|D_K|)/n`. A factor-`n` slip here exceeds the t12
  margin by an order of magnitude; the audit record must show the
  conversion explicitly.

### 2.4 Witnesses: from norm equations to split prime ideals

For each `w ∈ cert.witnesses`, supply existential data (not in the
record; the record carries only naturals):

- LNK-W1 (ideal): a prime ideal `𝔭` of `𝒪_K` with
  `Ideal.absNorm 𝔭 = w.p` (flag P5 if `w.p` is instead the rational
  prime below `𝔭`, in which case residue degree and
  `absNorm 𝔭 = w.p ^ f` must be carried and §3 L1 redone).
- LNK-W2 (splitting): `𝔭` is unramified in `L` and splits
  completely in `L` (LNK-D5), or the exact weaker property the
  candidate's prime-sum coefficient `4 * mult / (p^m + 1)`-shape
  requires, quoted verbatim.
- LNK-W3 (principal case): if `w.kind = principal`, an element
  `α ∈ K` (integrality stated) with `|Norm_K α| = w.alphaNorm`
  **and** the ideal identity that makes `𝔭` split/principal as
  claimed, e.g. `(α) = 𝔭` up to the stated unit/`S`-factor
  convention. `alphaNorm = p` alone (checker) does not imply
  `(α) = 𝔭`.
- LNK-W4 (`sPaired qN` case): if `w.kind = sPaired qN`, elements/
  ideals realising `w.alphaNorm * qN = w.p`: an ideal `q` of `𝒪_K`
  with `absNorm q = qN`, a `β` with `|Norm_K β| = w.alphaNorm`,
  and the exact ideal identity (e.g. `(β) * q = 𝔭`, or `(β) =
  𝔭 * q⁻¹` in the class group) under which the docstring claim
  "`(β)*q = p` splits in `L`" (:520-522) holds. The record stores
  neither `q` nor `β`; both are linkage existentials. Parent to
  confirm the intended identity (flag P5) — the bridge coefficient
  in §3 L1 depends on it.
- LNK-W5 (multiplicity / no double count): `w.mult` equals the
  number of distinct prime ideals (resp. prime-power summands at
  exponent `w.m`) this entry represents, entries for distinct
  `(𝔭, m)` are disjoint across the whole list, and no summand is
  counted both via `mult` and via a duplicate list entry. The
  fold-sum `certWeightLower` counts list entries with multiplicity
  exactly as written; soundness of that count is entirely here.
- LNK-W6 (exponent): `w.m` is the exponent in the explicit-formula
  summand being bounded, i.e. the summand is a function of
  `m * log (absNorm 𝔭)` and `absNorm 𝔭 ^ m` matching
  `witnessTermLower`'s `(4 * mult * logLB) / (p^m + 1) *
  max 0 (min fLo fHi)` shape up to the inequalities of §3 L1–L4.
  If the candidate sums over `m` with a different weight
  (e.g. `log p / (p^{m/2} - p^{-m/2})` or a `Λ`-weight), the
  comparison to this coefficient is a named lemma, not a remark.

### 2.5 Kernel: `M`, `g`, `stepH`, and which `f`

- LNK-F1: `h := (cert.stepH : ℝ) > 0` (from checker positivity of
  `h_num`, `h_den`), and the support/normalisation of the kernel:
  `fRat M g 0 = 1` (`fRat_zero`, swarm98 §3), `0 ≤ fRat M g k ≤ 1`,
  `R0 M g > 0` — cite the in-tree lemmas, do not re-assume.
- LNK-F2 (route choice, flag P6): exactly one of
  (a) `f_analytic = fStep` (real piecewise-linear interpolant,
  :338-343) — then the candidate's `F` hypotheses must accept C0
  piecewise-linear, which swarm98 §3 says no C1 hypothesis does; or
  (b) `f_analytic` is the plateau autocorrelation / `f_cos` built
  from the same `(M, g, h)`, with explicit comparison lemmas to
  `fStepRat` at witness arguments (§3 L4) and to `poleTerm`/
  `archUpper` (§3 R2–R3); or
  (c) `f_analytic` is independent of `(M, g, h)` and all three
  comparisons are proved as domination inequalities with margin
  charged (§4).
  Route must be declared in the audit record before fetching a
  candidate; "the `f`'s are basically the same" is a kill.
- LNK-F3 (regularity/positivity actually owned): `f_analytic` C1
  piecewise-quadratic with `f''` jumps (resp. `f_cos` C1 at
  endpoints, second-derivative jump); `min fhat ≥ 0` owned; strip
  positivity `Re Phi(rho) ≥ 0` off the critical line (`k_a`
  Parseval form) **not** owned (swarm98 §3). Candidate hypotheses
  are matched against exactly this list; C2 or strip-positivity
  hypotheses kill unless the smoothing/`k_a` fix is priced first.
- LNK-F4: substitution pinned: if the candidate is stated for
  `F(x) = f(x) / cosh(x/2)` or similar, the conversion of every
  term in §3 under that substitution is written out; no term may
  be bridged in `f`-normalisation while another is in
  `F`-normalisation.

## 3. Term-by-term bridge: `certWeightLower ≤ poitouCeilingUpper`

Analytic ceiling shape to be bridged (swarm98 §3), with constants
exactly as the candidate states them — if the candidate's constants
differ, its version replaces this line and the difference is charged
to margin (§4):

```
A := log|D_K| - n*(gamma + log 4pi) - 1 + ∫(1 - f_analytic) H + 4 * ∫f_analytic / d
H(x) := n / sinh x + r1 / (1 + cosh x)        (r1 = 1 intended)
```

Cast discipline for every line: `certWeightLower` and
`poitouCeilingUpper` are in `ℚ`; the bridge is proved in `ℝ` after
`Rat.cast`, using `certWeightLower`'s foldl = sum over
`cert.witnesses` of `witnessTermLower` (lemma owed: foldl-add =
`List.sum` of mapped terms, then cast of sum). No line may compare
a rational certified quantity to a real analytic quantity without
the cast being explicit.

### 3.1 LHS: certified sum ≤ analytic prime sum `P`

- L1 (per-witness coefficient): for each `w`, the candidate's
  explicit-formula summand(s) attached to the `w.mult` ideals of
  LNK-W5 at exponent `w.m` are `≥ (4 * w.mult * log w.p /
  (w.p ^ w.m + 1)) * f_analytic (w.m * log w.p)`, OR the exact
  candidate coefficient is shown `≥` this. This is where the
  factor `4`, the `+1` in `p^m + 1`, and the splitting strength
  (LNK-W2) live; each must be traced to the candidate's statement,
  not to the docstring. OPEN until candidate quoted.
- L2 (dropped terms nonnegative): `P` = (sum over witness
  summands) + (all other prime/prime-power summands), and every
  dropped summand is `≥ 0` under LNK-F3 positivity and the
  candidate's coefficient signs (ramified, inert, `S`, dyadic, and
  `m` beyond the witness list included). If any dropped class can
  be negative, it must be bounded below explicitly and charged to
  margin. A candidate that has already discarded the prime sum into
  a bare discriminant bound cannot supply L1+L2 (kill, swarm98 §1.2).
- L3 (log bounds sound): `(logNatLower w.p cert.logTerms : ℝ) ≤
  log w.p ≤ (logNatUpper w.p cert.logTerms : ℝ)` for every witness
  `p` (atanh rational bounds :461-487). In-tree status per swarm98:
  nonnegativity lemmas exist; the two-sided soundness vs `Real.log`
  is owed and must be cited by name when proved — do not assume it.
  Consumed twice: `logLB` in the coefficient (needs `logLB ≤ log p`
  and coeff nonneg) and the endpoint interval
  `[m * logLB, m * logUB] ∋ m * log p` (needs both sides, `m ≥ 1`).
- L4 (`f` comparison at witness arguments):
  `max 0 (min fLo fHi) ≤ f_analytic (w.m * log w.p)` where
  `fLo/fHi = fStepRat M g stepH (m * logLB)`, `(m * logUB)`
  (:558-561). Under route LNK-F2(a) this is endpoint-min for the
  piecewise-linear `fStep` on the L3 interval (no monotonicity
  needed, swarm98 §3) plus `0 ≤ f_analytic`. Under (b)/(c) it is a
  genuine domination lemma `fStepRat`-endpoint-min `≤ f_analytic`
  at those points, with any slack charged to margin. Also owed:
  coeff `≥ 0` so L3+L4 multiply correctly
  (`4 * mult * logLB / (p^m + 1) ≥ 0` from checker + L3).
- L5 (assembly): summing L1–L4 over `cert.witnesses` with LNK-W5
  disjointness gives `(certWeightLower cert : ℝ) ≤ P`. No
  reordering/counting step may be skipped: foldl order is list
  order, duplicates count twice in `certWeightLower` and must
  count twice (or be excluded by LNK-W5) in `P`.

### 3.2 Middle: analytic prime sum ≤ analytic ceiling

- M1: `P ≤ A` is the external explicit formula itself, applied at
  `(K, L, f_analytic)` from §2, with hypotheses matched field by
  field: signature `(n, r1, r2)` (LNK-K2), regularity/positivity
  (LNK-F3), splitting (LNK-D5/LNK-W2), zeta normalisation
  (Mathlib `dedekindZeta` vs bespoke + bridge lemma named),
  Gamma factors `Gamma_R(s)^r1 * Gamma_R(2s)^r2` vs candidate's
  (swarm98 §2). Any hypothesis not in §2 is an additional linkage
  field, added to this spec by amendment, not absorbed silently.
- M2: `P` in M1 is the same `P` as L5 (same summand set, same
  `f_analytic`, same `L`). If the candidate's prime sum is over
  rational primes, over `L`, or over a quotient, the identification
  with L5's `P` is a named lemma.

### 3.3 RHS: analytic ceiling ≤ certified ceiling

`poitouCeilingUpper cert = logDKUpper + poleTerm M g stepH d +
archUpper M g stepH n r1` (:571-574). Sufficient term-by-term
split (any regrouping must be declared and margin-charged):

- R1 (discriminant): `log|D_K| ≤ (cert.logDKUpper : ℝ)` — exactly
  LNK-R1/R2. No other term may subsidise this line silently.
- R2 (pole): `4 * ∫f_analytic / d ≤ (poleTerm cert.M cert.g
  cert.stepH cert.d : ℝ) = 2 * h * (∑ i, g i)^2 / (d * R0 M g)`,
  with `d = cert.d = [L:K]` (LNK-D3/D4) and `h = stepH`. Under
  route (a)/(b) this requires the integral identity/inequality for
  the (piecewise-linear or plateau) autocorrelation vs the closed
  form `2 * h * (∑ g)^2 / R0`; state whether it is equality or a
  bound and prove/cite it — the closed form is a definition
  (:394-395), not a proved integral evaluation. Factor check:
  candidate pole coefficient (`4/d` vs `2/d` vs `1/d`) quoted
  verbatim; a factor-2 slip is charged against +2.183851.
- R3 (archimedean + constants):
  `- n*(gamma + log 4pi) - 1 + ∫(1 - f_analytic) H ≤
  (archUpper cert.M cert.g cert.stepH cert.n cert.r1 : ℝ)
  = (1 - fRat M g 1) * (M1_upper n r1 / h + M2_upper n r1 / h^2)`.
  Sub-obligations: (i) sign/absorption of `- n*(gamma+log 4pi) - 1`
  as the candidate states it — dropping it is valid only if it is
  `≤ 0` in the candidate's normalisation and the remaining
  inequality still holds; if the candidate's constant has the
  opposite sign or an `r1`/`r2`-dependent form, it is carried
  explicitly. (ii) Hughes bound `1 - f_analytic(x) ≤
  (1 - fRat M g 1) * (x/h + (x/h)^2)`-shape for the actual
  `f_analytic` (in-tree `one_sub_fStep_le` :349-392 covers
  `fStep`; route (b)/(c) needs the analogue or domination).
  (iii) Moment bounds: `∫ x H(x) dx ≤ (M1_upper n r1 : ℝ)` and
  `∫ x^2 H(x) dx ≤ (M2_upper n r1 : ℝ)` at `r1 = 1`, i.e. the
  rational constants `c_x_sinh_upper = 24675/10000`,
  `c_x_1cosh_upper = 13863/10000`, `c_x2_sinh_upper = 42072/10000`,
  `c_x2_1cosh_upper = 32899/10000` (:412-415) really upper-bound
  `pi^2/4`, `2 log 2`, `(7/2) zeta 3`, `pi^2/3` — cite/prove; the
  file comment (:405-411) is not a proof term. (iv) `H` in the
  candidate equals `n/sinh x + r1/(1+cosh x)` at our `(n, r1)`
  (LNK-K2), Gamma-normalisation matched (M1).
- R4 (assembly): R1+R2+R3 gives `(A : ℝ) ≤
  (poitouCeilingUpper cert : ℝ)`. Combined with L5 and M1:
  `certWeightLower cert ≤ poitouCeilingUpper cert` in `ℚ` (cast
  injective), which with `B < deltaClass` and
  `checkBDDFMargin cert = true` is exactly
  `PoitouBDDFHyp K B cert deltaClass`; then
  `delta_class_le_of_bddf_cert` (:616-629) gives `deltaClass ≤ B`.
  Note the direction of the whole argument: the bridge proves the
  `≤` that contradicts the checker's strict `>`; it must not assume
  `checkBDDFMargin` beyond its positivity/witness-validity content
  (§1.1) — using the margin inequality itself anywhere in L1–R3 is
  circular and a kill.

## 4. Margin accounting (binding: t12 +2.183851)

Margins (swarm98 §4): t9 +8.15 (calibration only), t12 +2.184 /
+2.183851 (`W_cert_lb = 44.605468`, `ceiling = 42.421617`, UNCHECKED
prototype scorer claim, not a proved `checkBDDFMargin = true`).
Every slack introduced in §2–§3 is charged against t12 first:

| charge site | what is charged |
|---|---|
| L1 | candidate coefficient vs `4*mult/(p^m+1)` shortfall, summed over witnesses |
| L2 | any negative dropped-term bound |
| L4 | `f_analytic` vs `fStepRat` endpoint-min gap (routes b/c) |
| R2 | pole integral vs `poleTerm` gap; `d` ambiguity (P3) |
| R3(i) | constant-term normalisation difference (`gamma + log 4pi`, `-1`) |
| R3(ii–iii) | Hughes/moment slack already inside `archUpper` — verify it is the slack the calibration assumed, not additional |
| LNK-R1 | `logDKUpper - log\|D_K\|` rounding |
| kernel swap | margin < 0.5 after swap kills lead F (swarm98 §4); any single constant slip ≥ 2.18 kills the specialisation |

Acceptance arithmetic, to be shown in the audit record at t12
before any fetch/build: `2.183851 - (sum of charges) > 0`, with each
charge either proved `0` (equality), bounded by a cited lemma, or
explicitly estimated and labelled estimate. An uncharged "≈" in
L1–R3 is an open obligation, not a rounding detail.

## 5. Parent-decision flags (resolve before external discharge)

- P1 (target shape): add linkage to `PoitouBDDFHyp` itself vs
  separate `PoitouLinkage` structure/lemma feeding it. Spec
  recommends separate (preserves swarm98 freeze and
  `delta_class_le_of_bddf_cert`); either way it is a new freeze
  recorded by parent, never a silent edit (swarm98 §1.1).
- P2 (`cert.B`): require `cert.B = B` (LNK-D2), or remove/ignore
  the field by decision. Currently unused anywhere in the file.
- P3 (`d` vs `B`): docstring `d = 2^(B+1)` + calibrated `d = 8`
  ⇒ `B = 2`. Confirm intended `B` at t9/t12 and whether `L` is the
  full extension or a degree-`d` subextension; `poleTerm ∝ 1/d`
  makes this margin-critical (LNK-D4, R2).
- P4 (`S` and `delta_class` definitions): neither appears in
  `PoitouBDDFCert.lean`. Parent pins the exact R1.H2 definitions
  LNK-D1/D3 refer to, including dyadic/real places in `S`.
- P5 (witness semantics): `w.p` = ideal norm vs rational prime
  (LNK-W1); exact ideal identities for `principal` (LNK-W3) and
  `sPaired qN` (LNK-W4), including integrality of `α`/`β` and what
  `q` is. The checker norm equations do not determine these.
- P6 (`f` route): LNK-F2 (a)/(b)/(c). Determines whether L4/R2/R3(ii)
  are in-tree citations or new domination lemmas, and which
  candidate regularity hypotheses are even admissible (LNK-F3).
- P7 (concrete cert): no concrete `cert` with proved
  `checkBDDFMargin cert = true` exists yet (swarm98 §1.2); t9/t12
  figures are calibration/prototype claims. Producing the real
  cert (148992-witness scale at t12) is ours-side work with its own
  kernel-cost/venue decision (30 min / 7 GB LTS cap), independent
  of the external audit — but `delta_paid` stays 0 until it exists
  and the bridge above is proved at that same `cert`.
- P8 (venue): in-repo vs LTS labelling of any discharge using an
  external candidate (licence, pin match Lean v4.34.1 / Mathlib
  d13f23b7, inlining) per swarm98 §5 audit template; a discharge
  that only works in-repo must be labelled as such, not upgraded.

## 6. Acceptance gate (all required before `delta_paid` moves)

1. P1–P6 resolved in writing; P7/P8 priced.
2. Linkage package §2 instantiated at one concrete
   `(K_t, B, cert, deltaClass)`, every LNK field cited to a proof
   or an explicitly labelled open obligation.
3. Bridge §3 proved term-by-term (L1–L5, M1–M2, R1–R4) at that
   instantiation, casts explicit, no circular use of the margin
   inequality.
4. Margin arithmetic §4 shown at t12 with all charges; result > 0.
5. Audit record (swarm98 §5 template) completed for the candidate,
   including verbatim signature, `F` hypotheses, zeta/Gamma
   normalisations, axioms, EXIT.
6. Parent integrates. Until then: `delta_paid=0`.

RESULT swarm99 poitou_linkage_bridge=1 linkage_fields=LNK-K1..K3,D1..D5,R1..R2,W1..W6,F1..F4 bridge=L1..L5,M1..M2,R1..R4 parent_flags=P1..P8 delta_paid=0 downloads=0 lean=0 git=0

Friction footer: the cert record carries only naturals
(`p, m, alphaNorm, kind, mult`), so every mathematically load-bearing
object (`𝔭`, `α`, `β`, `q`, `L`, `S`) is an existential the linkage
must supply — rule: briefs must never call a witness "certified
split" on the strength of `checkWitnessValid`; say "norm-equation
checked, splitting owed (LNK-W2)". Second friction: `cert.B` and the
docstring relation `d = 2^(B+1)` are jointly ambiguous against the
calibrated `d = 8` — rule: any brief quoting `B` or `d` for this
target must state both values and flag P3 until parent resolves it.
No other friction: repo/drafts verified by `ls`, bounded reads of
swarm98 + the cert definitions, one write, no git/Lean/heavy/GHA/
download; memory tight (445Mi available at start) so no further
reads were opened.
