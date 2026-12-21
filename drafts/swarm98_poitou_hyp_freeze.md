# Swarm98 — PoitouBDDFHyp target freeze (gate 0, in-tree side only)

Scope: light EXECUTE of `drafts/swarm97_t01_poitou_import_audit_spec.md` §0
(gate 0: freeze the target before touching any source). Sources read:
that spec and `drafts/PoitouBDDFCert.lean` (plus margin constants in
`drafts/PoitouGateAndChecker.lean`, cited where used). **No git, Lean,
heavy, GHA, or download was run.** Nothing here discharges anything:
`delta_paid=0`, GRH/certify labels unchanged, venue label mandatory
(in-repo unconditional ≠ LTS-submittable: single file, no external
imports, 30 min / 7 GB). Any external candidate is audited against
exactly the shape frozen below; a candidate that cannot specialise to
it on paper is dead without a fetch (swarm97 §0).

## 1. Signature, verbatim

`drafts/PoitouBDDFCert.lean:607-611`, inside `namespace PoitouBDDF`
(so the full name is `PoitouBDDF.PoitouBDDFHyp`):

```lean
def PoitouBDDFHyp (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ) : Prop :=
  B < deltaClass →
    checkBDDFMargin cert = true →
      certWeightLower cert ≤ poitouCeilingUpper cert
```

Its only in-tree consumer, `delta_class_le_of_bddf_cert`
(`PoitouBDDFCert.lean:616-629`), derives `deltaClass ≤ B` from this
Prop plus `checkBDDFMargin cert = true`, by contradiction with
`checkBDDFMargin_spec` (`:592-596`:
`poitouCeilingUpper cert < certWeightLower cert`). So the analytic
debt is exactly one proof term of `PoitouBDDFHyp K B cert deltaClass`
at the intended instantiation — nothing more, nothing less.

### 1.1 What the signature does NOT say (freeze-critical)

Read literally, the body mentions `K` nowhere except the
`[Field K] [NumberField K]` instances, and `deltaClass` only in
`B < deltaClass`. In particular the Prop as stated carries **no**
hypotheses linking:

- `cert.n`, `cert.r1`, `cert.d`, `cert.logDKUpper` to the actual
  degree, signature, extension degree, or `log|D_K|` of `K`;
- `cert.B` to `B` (`cert.B` is in fact used nowhere in the file;
  `cert.d` enters only via `poleTerm`, `cert.n`/`cert.r1` only via
  `archUpper`, cf. `poitouCeilingUpper` at `:571-574`);
- `cert.witnesses` to actual prime ideals of `K`, or to splitting in
  any extension `L/K` (`checkWitnessValid`, `:578-582`, checks only
  the norm equations `alphaNorm = p` resp. `alphaNorm * qN = p` and
  positivity — no primality, no ideal identification);
- `B < deltaClass` to the existence of an unramified elementary
  2-extension `L/K` of degree `d = 2^(B+1)` splitting `S` and all real
  places. That content lives only in the docstring (`:600-606`), not
  in the Prop.

Consequence for the audit: **no external theorem can discharge
`PoitouBDDFHyp` by statement-matching alone.** Whoever proves the
intended instantiation must additionally supply, from our side, the
linkage package (cert fields = invariants of `K_t`; witnesses =
genuine split prime ideals; `deltaClass > B` ⇒ existence of `L` with
the splitting properties; analytic `f` dominates the certified
rational quantities, §3 below) and then derive
`certWeightLower cert ≤ poitouCeilingUpper cert`. A candidate whose
explicit formula is correct but whose normalisations cannot be
bridged to `certWeightLower`/`poitouCeilingUpper` as defined
(`:556-574`) does not pay. Conversely, do not "fix" the Prop by
adding linkage hypotheses silently: that changes the frozen target
and re-opens `delta_class_le_of_bddf_cert`; any such change is a
parent decision, recorded as a new freeze.

### 1.2 The two sides, as defined

- LHS `certWeightLower cert` (`:566-568`): fold-sum over
  `cert.witnesses` of `witnessTermLower` (`:556-563`),
  `(4 * mult * logLB) / (p^m + 1) * max 0 (min fLo fHi)`, where
  `logLB/logUB = logNatLower/logNatUpper p cert.logTerms` (rational
  atanh bounds, `:461-478`) and `fLo/fHi` are `fStepRat` evaluated at
  `m * logLB`, `m * logUB`. This is the certified prime sum `W_cert`,
  retained — the whole point of the target (swarm97 §0): a candidate
  that has already discarded the prime sum into a bare discriminant
  lower bound (moonshot E shape, dead: `rd_K` 63–171 >> 22.38) cannot
  imply this LHS.
- RHS `poitouCeilingUpper cert` (`:571-574`):
  `cert.logDKUpper + poleTerm cert.M cert.g cert.stepH cert.d
   + archUpper cert.M cert.g cert.stepH cert.n cert.r1`, with
  `poleTerm = 2 * h * (sum g_i)^2 / (d * R_0)` (`:394-395`, the
  `4 * int(f)/d` pole contribution in swarm97 §0's normalisation) and
  `archUpper = (1 - fRat M g 1) * (M1_upper n r1 / h + M2_upper n r1 / h^2)`
  (`:424-425`, Hughes bound on `int(1-f) H`; moments at `:408-421`).
  Note the ceiling is an **upper** bound assembled from rational
  moment uppers (`c_x_sinh_upper` etc., `:408-411`); the candidate's
  archimedean term must land under it, constants included — a
  factor-of-2 Gamma-normalisation slip eats the t12 margin (§4).
- Gate `checkBDDFMargin cert = true` (`:585-590`): positivity of
  `M, R0, d, h_num, h_den, logDK_den`, `1 ≤ logTerms`, all witnesses
  valid, and `poitouCeilingUpper cert < certWeightLower cert`, all
  over ℚ by kernel `decide`. No concrete `cert` with a proved
  `checkBDDFMargin cert = true` exists in `PoitouBDDFCert.lean` yet
  (only calibration records, §4); producing one is our-side work,
  independent of the external audit.

## 2. Field shape: r1 = 1

Intended instantiations are `K = K_t`, `n = 2t-1`, **`r1 = 1`**
(unique real place, unique dyadic place), `d = 8` in both calibrated
records (`t9Calib`/`t12Calib`, `:646-655`: t9 `n=17, r1=1, d=8`;
t12 `n=23, r1=1, d=8`). In the ceiling this enters through
`M1_upper n r1 = n * c_x_sinh_upper + r1 * c_x_1cosh_upper` and
`M2_upper` likewise (`:414-421`), i.e. swarm97 §0's
`H = n/sinh x + 1/(1+cosh x)` with the second coefficient being
`r1 = 1`, not a general-`r1` formula that happens to be evaluated
there. Audit consequence (swarm97 §3, unchanged): a candidate with
`r1 = 0` (totally complex) or `r2 = 0` (totally real) hard-coded in
its archimedean term, with no general-signature intermediate lemma,
is killed — our fields are neither. Check the Gamma factors
explicitly (`Gamma_R(s)^r1 * Gamma_R(2s)^r2` vs our `Gamma_C`
normalisation) against `M1_upper`/`M2_upper` as frozen above.

## 3. The f we own: regularity freeze (two different f's — do not conflate)

There are two objects that must not be identified without a bridge
lemma:

1. **Analytic `f`** (swarm97 §0): `f = autocorr(trapezoid G)` (plateau
   autocorrelation) or `f_cos`. Plateau autocorr is **C1
   piecewise-quadratic, `f''` has jumps**; `f_cos` extended by 0 is
   **C1 at the endpoints, second-derivative jump**. Positivity owned:
   `min fhat >= 0` proved; strip positivity `Re Phi(rho) >= 0` off
   the critical line is the stronger `k_a` Parseval statement, **not**
   the same thing and not yet owned in that form.
2. **In-tree certified `f`**: `fRat M g k = autocorr M g k / R0 M g`
   over ℚ (`:60-61`, discrete autocorrelation of the step weights
   `g : Fin M → ℕ`), interpolated by `fStep` (`:338-343`, over ℝ) /
   `fStepRat` (`:506-512`, over ℚ) as the **piecewise-linear**
   interpolant in `x/h`. Piecewise-linear means in general only C0:
   derivative jumps at the knots `x = k*h`, no classical `f''`. The
   proved in-tree facts are exactly: `fRat_zero`, `fRat_nonneg`,
   `fRat_le_one`, the Hughes bound `one_sub_fRat_le_sq`
   (`1 - f(k) <= k^2 (1 - f(1))`) and its interpolation
   `one_sub_fStep_le` (`:349-392`) — the latter is what justifies
   `archUpper`, and endpoint-min evaluation is what justifies
   `witnessTermLower` without monotonicity.

Freeze rule: a candidate explicit formula may be applied to the
analytic `f` (item 1) only if its `F` hypotheses accept C1
piecewise-quadratic with `f''` jumps (resp. C1-at-endpoints
`f_cos`) and `fhat >= 0` positivity; a C2 or strip-positivity
hypothesis kills it unless the `k_a` Parseval / smoothing fix is
priced first on paper (swarm97 §3/§6-A). It may **not** be applied
directly to `fStep`/`fStepRat` (item 2) under any C1 hypothesis.
Either way, the bridge from the analytic inequality
`W_cert <= log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 4 int(f)/d`
(swarm97 §0) to `certWeightLower cert ≤ poitouCeilingUpper cert`
must be exhibited term-by-term: analytic prime sum ≥
`certWeightLower` (witness terms, `f` vs `fStepRat` endpoint-min,
log bounds), analytic ceiling ≤ `poitouCeilingUpper` (pole term,
arch integral vs `archUpper`, `log|D_K|` vs `cert.logDKUpper`, and
the `- n(gamma+log 4pi) - 1` constants absorbed with the correct
sign). Until that bridge is written, the candidate has paid nothing.

## 4. Margins that must survive, with sources

Binding margins (swarm97 §0/§5: specialise at `K_12` first):

- **t9: +8.15.** Source: docstring of `t9Calib`,
  `PoitouBDDFCert.lean:644-645` — `n=17, r1=1, d=8, rd=63.48,
  B_0=50000, W_cert=31.53, ceiling=23.39, margin=+8.15`;
  `verifiedCount = totalCount = 5144` (`:646-648`). Calibration
  record only: no concrete `BDDFCertData` and no
  `checkBDDFMargin = true` proof in tree.
- **t12: +2.18** (binding). Sources: docstring of `t12Calib`,
  `PoitouBDDFCert.lean:650-651` — `n=23, r1=1, d=8, rd=94.70,
  148992/148992 verified, margin=+2.184`; refined constants in
  `drafts/PoitouGateAndChecker.lean` header and gate constants:
  `W_cert_lb = 44.605468`, `ceiling = 42.421617`,
  `margin = +2.183851`, records scored 148991 after dropping the S
  record `p = 1677323`, chunk 512 × 291 chunks. That file is
  explicitly a **DELTA ONLY, UNCHECKED** benchmark prototype with a
  replicated concrete witness and `delta_paid = 0` — the margin
  figure is a scorer claim to be reproduced by a real
  `checkBDDFMargin cert = true`, not a proved in-tree fact.

Audit consequence: every normalisation constant in a candidate
(Gamma factors, `gamma + log 4pi` term, pole coefficient `4/d` vs
in-tree `poleTerm`, `F = f/cosh(x/2)` substitution) is charged
against +2.183851 at t12 (swarm97 §5); margin < 0.5 after a kernel
swap kills lead F, and any constant slip ≥ 2.18 kills the
specialisation regardless of the candidate's internal correctness.

## 5. Audit record template, in-tree side filled

Per swarm97 §7, one record per lead; the in-tree (target) side is
now frozen as follows, external fields left for the §2–§4 audit:

```
lead=A|B|C|D|F  source=<canonical URL, TBD>  commit=<SHA, TBD>
pin: lean=<verbatim, TBD> mathlib=<verbatim, TBD>  match_ours=yes|no
  ours: Lean v4.34.1 / Mathlib d13f23b7 (swarm97 §2; PoitouBDDFCert
  header :17-18 states Lean 4.34.1)
licence: <SPDX or none, TBD>  inline_LTS=yes|no  inrepo=yes|no
signature: <verbatim external statement + file:line, TBD>
target: PoitouBDDF.PoitouBDDFHyp (drafts/PoitouBDDFCert.lean:607-611)
  def PoitouBDDFHyp (K : Type*) [Field K] [NumberField K]
      (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ) : Prop :=
    B < deltaClass → checkBDDFMargin cert = true →
      certWeightLower cert ≤ poitouCeilingUpper cert
  linkage hypotheses in Prop: none (K, cert.B unused in body;
  cert fields/witnesses unlinked to K, L — bridge is our-side, §1.1)
r1r2=<general|hardcoded, TBD>  ours: r1=1, n=2t-1, d=8 (t9 n=17,
  t12 n=23; PoitouBDDFCert.lean:646-655)
prime_sum=<retained|discarded|intermediate lemma name, TBD>
  ours: retained as certWeightLower (witness fold-sum, :556-568);
  discarded-sum-only candidate = kill (moonshot E dead)
F_hypotheses=<verbatim, TBD>  positivity=<fhat>=0|strip, TBD>
  ours: analytic f = plateau autocorr C1 piecewise-quadratic,
  f'' jumps, or f_cos C1 at endpoints; min fhat >= 0 owned,
  strip positivity (k_a Parseval) not owned; in-tree fStep/
  fStepRat piecewise-linear C0 only — no C1 hypothesis may be
  discharged against it (§3)
zeta=<Mathlib dedekindZeta|bespoke+bridge|bespoke no bridge, TBD>
  ours: no zeta in target Prop; bridge must land on
  certWeightLower ≤ poitouCeilingUpper as defined (:556-574)
margins: t9 +8.15 (PoitouBDDFCert.lean:644-645, calib only)
  t12 +2.184 / +2.183851 (PoitouBDDFCert.lean:650-651;
  PoitouGateAndChecker.lean gate constants, UNCHECKED prototype)
  binding: t12; constants charged against +2.183851
axioms=<not run|whitelist only|extra:...>  EXIT=<code or not run>
verdict=PASS|KILL:<criterion from swarm97 §6>  venue=in-repo|LTS|none
delta_paid=0   (until swarm97 §4+§5 pass and parent integrates)
```

Gate 0 is discharged by this freeze: the next step is swarm97 §2
(metadata gate on lead A), not any fetch or build by a light agent.

RESULT swarm98 poitou_hyp_freeze=1 target=PoitouBDDF.PoitouBDDFHyp
r1=1 margins=t9:+8.15,t12:+2.183851 linkage_in_prop=none
delta_paid=0 downloads=0 lean=0 git=0

Friction footer: two regularity objects share the letter `f` across
the spec (analytic plateau autocorr, C1) and the cert file
(`fStep`/`fStepRat`, piecewise-linear C0) — rule: briefs and audit
notes must say which `f` they mean (`f_analytic` vs `fStepRat`)
whenever a differentiability or positivity hypothesis is quoted,
since conflating them silently passes a C1 gate our certified object
fails. Second friction: the Prop's docstring promises linkage
(`L/K`, splitting) the signature does not contain — rule: quote
signatures verbatim from the file, never from their docstrings, in
every future freeze/audit brief. No other friction: paths verified
by `ls`, three bounded reads, one write, no git/Lean/heavy/GHA/
download.
