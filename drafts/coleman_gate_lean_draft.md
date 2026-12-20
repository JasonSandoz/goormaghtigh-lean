# GateCert3 Lean draft — S-centred Coleman p=3 gate

Date: 2026-12-19. Swarm 7/10, disjoint scope: this file only.
No Lean check, no git, no heavy CAS run by author. Main agent
checks serially. Uncommitted until both walls finished (Jason).

Design source: `drafts/coleman_gate_general_t.md` §4 (four
pieces, consumed form), aligned with checked
`h2_coleman_p3_bridge.lean` (`CurveSol`, `evalCoeffs`, Layer
A/B/C discipline). This draft **replaces** `DiskSeriesCert3` +
P*-centred `lead_spec` (lead `¬3∣c0` FAILED at C7) with the
S-centred gate. Old bridge file stays until this checks
EXIT:0; then retire `lead_spec` with a pointer, do not delete
the failed-lead record.

## 0. Notation pins (headline block, per agents.md rule)

- Polynomial: `g_t(y) = 4R_{2t}(y) − 3 = W²`, `W = 2x+1`,
  desk `x²+x = f_t(y)`, `f_t = R_{2t}−1`. (User's `f_t` in
  the 11:42 claim = repo `g_t`.)
- Centre: `S = (r, −1/2)`, `g_t(r)=0`, `r ∈ Z₃`, `r ≡ 2
  (mod 3)`; uniformizer `w = W`. **Not** P*-centre `v = x−1`.
- Basis: `ω_j = y^j dy/W`, `j < g = t−1`; row `α = Σ a_j ω_j`,
  `A(y) = Σ a_j y^j`, gate value `A(2) = evalCoeffs row 2`.
- Series: `F_α = b0·w + Σ_{k≥1} b_{2k} w^{2k+1}/(2k+1)`,
  `b_{2k} ∈ Z₃`, `b0 = 2A(r)/g_t'(r) ≡ 2A(2) (mod 3)`.
  `b0` is **not** bridge `c0`.
- Row provenance (state at instantiation): Sage D0-log kernel
  / Stoll σ-rows / MW generators. Dimension of Ann does not
  discharge the gate (general-t draft §3); exported row does.

## 1. Lean code (drop-in replacement section)

Imports: bridge's current set only (NormNum/Ring/Linarith/
BigOperators). No PadicInt, no `padicValNat` (margin stated
in divisibility form, §3 below). Minimal-import rule: nothing
added.

```lean
namespace GoormaghtighH2ColemanP3Bridge

/-! ## GateCert3: S-centred gate replacing DiskSeriesCert3

Finite data: one named primitive annihilator row and the
gate `¬ 3 ∣ A(2)`. Labelled theory: `shape` (series
integrality + margin, integer-proxy form) and `vanishes`
(annihilator provenance). Assembly is pure Layer B. -/

/-- Gate certificate at one Branch B curve. `gateValue` is
supplied data: the Coleman value `F_α(P_s)` scaled to the
integer proxy, exactly as `tail`/`diskOf` are supplied in
`ColemanBridgeCert3`. It is constrained by `shape` and
`vanishes`, never a bare proposition. -/
structure GateCert3 (t g : ℕ) (gateValue : CurveSol t → ℤ) where
  /-- Named primitive annihilator row, basis `ω_j = y^j dy/W`.
  Provenance (D0-log kernel / Stoll σ / MW) stated in the
  instantiation header; primitivity is implied by `gate`. -/
  row : List ℤ
  row_length : row.length = g
  genus_eq : g + 1 = t
  /-- Finite gate: `A(2) ≢ 0 (mod 3)`, discharged by
  `decide +kernel` on the exported row. Equivalent to `b0`
  a 3-adic unit via `b0 ≡ 2A(2) (mod 3)` (piece 2). -/
  gate : ¬ 3 ∣ evalCoeffs row 2
  /-- Labelled C2′ (shape): on the endgame disk the proxy
  factors as `W · (2A(2) + 3K)`. Discharging needs:
  Hensel root `r ∈ Z₃` at the simple mod-3 root `y ≡ 2`
  (`g_t'(2) ≡ t ≡ 1 (mod 3)`, piece 1), formal inversion
  giving `b_{2k} ∈ Z₃` and `b0 ≡ 2A(2) (mod 3)`,
  `F_α(S) = 0`, and the margin lemma (piece 3) forcing
  every tail term to valuation `≥ m+1 > m = v₃(b0·w)`,
  i.e. `F_α(P)/w = b0 + 3T`, `T ∈ Z₃`. -/
  shape : ∀ s : CurveSol t, ∃ K : ℤ,
    gateValue s = (2 * (s.x : ℤ) + 1)
      * (2 * evalCoeffs row 2 + 3 * K)
  /-- Labelled C1′ (vanishes): α annihilates the solution
  class, so the Coleman value, hence the proxy, is zero.
  Provenance: MW-log annihilator (rank/Selmer input,
  Wall 1) or Stoll σ-rows with cond1; state which in the
  instantiation header. Rank enters only here — assembly
  consumes no rank hypothesis. -/
  vanishes : ∀ s : CurveSol t, gateValue s = 0

/-- Layer B core: gate-passing row makes the second factor
nonzero for every integer tail `K`. Mod-3 argument, same
shape as `series_ne_zero_mod3`. -/
theorem gate_factor_ne_zero {A K : ℤ} (hA : ¬ 3 ∣ A) :
    2 * A + 3 * K ≠ 0 := by
  intro hzero
  apply hA
  omega

/-- Assembly: a GateCert3 excludes every endgame solution.
No disk split, no subdisk, no rank hypothesis: `2x+1 ≠ 0`
over ℤ and the gate factor is nonzero mod 3, contradicting
`vanishes`. -/
theorem no_curve_sol_of_gate3 {t g : ℕ}
    {gateValue : CurveSol t → ℤ}
    (cert : GateCert3 t g gateValue) (s : CurveSol t) :
    False := by
  obtain ⟨K, hshape⟩ := cert.shape s
  have hvanish := cert.vanishes s
  rw [hshape] at hvanish
  rcases mul_eq_zero.mp hvanish with hW | hfactor
  · have hx : (0 : ℤ) ≤ (s.x : ℤ) := Int.natCast_nonneg s.x
    omega
  · exact gate_factor_ne_zero cert.gate hfactor

/-- Per-curve assembly shapes, genera 6, 12, 18. No data
supplied; C13/C19 rows are open until D0-log/σ export. -/
theorem no_curve_sol_gate_t7 {gateValue : CurveSol 7 → ℤ}
    (cert : GateCert3 7 6 gateValue) (s : CurveSol 7) :
    False :=
  no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t13 {gateValue : CurveSol 13 → ℤ}
    (cert : GateCert3 13 12 gateValue) (s : CurveSol 13) :
    False :=
  no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t19 {gateValue : CurveSol 19 → ℤ}
    (cert : GateCert3 19 18 gateValue) (s : CurveSol 19) :
    False :=
  no_curve_sol_of_gate3 cert s

end GoormaghtighH2ColemanP3Bridge
```

Notes on the code shape:

- `gateValue` is a structure parameter, not a field, so an
  instantiation cannot silently swap proxies between `shape`
  and `vanishes`; both fields constrain the same function.
- `genus_eq` is kept (cheap, pins `row_length` meaning);
  `rank` is dropped entirely — single row suffices, rank is
  `vanishes` provenance only. This is a real simplification
  vs `ColemanBridgeCert3`, not a missing hypothesis.
- `AnnihilatorCert3`/`ColemanLogCert3` are **not** consumed
  by gate assembly. Keep them in the file as provenance
  shapes for `vanishes` if instantiation wants them; header
  must say provenance-only, as the current bridge header
  already does for C1.
- `omega` in `gate_factor_ne_zero`: goal after `apply hA`
  is `3 ∣ A` with `hzero : 2 * A + 3 * K = 0` in context;
  omega handles constant-divisor dvd goals. Fallback if it
  does not: `exact Int.dvd_of_emod_eq_zero (by omega)` after
  rewriting, or explicit witness from `hzero` mod 3. Flagged
  as first-check risk §6.

## 2. Piece 1 — root/derivative finite checks

Consumed only as justification inside `shape`'s docstring;
assembly never uses `r`. Finite per-t form (preferred:
no uniform-lemma proof burden, kernel-cheap):

```lean
/-- `g_t(2) = 4R_{2t}(2) − 3`, integer form. -/
def gAtTwo (t : ℕ) : ℤ := 4 * (repunit 2 (2 * t) : ℤ) - 3

/-- `g_t'(2) = 4 Σ_{i=1}^{2t−1} i·2^{i−1}`. The `i = 0`
term vanishes, so the sum may start at 0. -/
def gDerivAtTwo (t : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (2 * t), 4 * i * 2 ^ (i - 1)

theorem gate_root_t7 : gAtTwo 7 % 3 = 0 ∧ gDerivAtTwo 7 % 3 = 1 := by
  decide +kernel

theorem gate_root_t13 :
    gAtTwo 13 % 3 = 0 ∧ gDerivAtTwo 13 % 3 = 1 := by
  decide +kernel

theorem gate_root_t19 :
    gAtTwo 19 % 3 = 0 ∧ gDerivAtTwo 19 % 3 = 1 := by
  decide +kernel
```

Uniform facts behind these (docstring material, not Lean
obligations): `g_t(2) = 2^{2t+2} − 7 ≡ 0 (mod 3)`,
`g_t'(2) ≡ t ≡ 1 (mod 3)` for `t ≡ 1 (mod 3)`; unique
mod-3 root when `3 ∤ t`. Hensel existence of `r ∈ Z₃` is
**not** formalised and PadicInt is not imported; it lives
inside `shape`. Do not template to `3 ∣ t` (root not unique,
derivative not unit; Branch A 3∣t is p=5).

Sanity values (general-t draft §2, exact Python): roots
`r mod 3^12` = 55487 / 448697 / 467336 for t = 7/13/19;
`g_t'(r) mod 9` = 1/7/4, only mod 3 consumed.

## 3. Piece 3 — margin lemma (proved, divisibility form)

Consumed form avoiding `padicValNat` import. Statement:
tail denominator `2k+1` cannot absorb `3^{2k}`, so
`v₃(2k+1) < 2k ≤ 2km` and tail valuation `≥ m+1`.

```lean
/-- Exponential beats linear: `2k + 1 < 3 ^ (2k)` for
`k ≥ 1`. Induction; step multiplies RHS by 9. -/
theorem two_mul_add_one_lt_three_pow {k : ℕ} (hk : 1 ≤ k) :
    2 * k + 1 < 3 ^ (2 * k) := by
  induction k with
  | zero => omega
  | succ k ih =>
    by_cases hk0 : k = 0
    · subst hk0; norm_num
    · have ih' := ih (by omega)
      have hpow : 3 ^ (2 * (k + 1)) = 9 * 3 ^ (2 * k) := by
        rw [show 2 * (k + 1) = 2 * k + 2 by omega, pow_add]
        norm_num
        ring
      omega

/-- Margin, divisibility form: `3 ^ (2k) ∤ 2k + 1` for
`k ≥ 1`. Hence `Δ_k(m) = 2km − v₃(2k+1) ≥ 1` for all
`m ≥ 1` (minimum `Δ_1(1) = 1`; `Δ_4(1) = 6`,
`Δ_13(1) = 23`). Justification for `shape`'s `3K` tail;
not consumed by assembly. -/
theorem margin_not_dvd {k : ℕ} (hk : 1 ≤ k) :
    ¬ 3 ^ (2 * k) ∣ 2 * k + 1 := by
  intro hdvd
  have hle : 3 ^ (2 * k) ≤ 2 * k + 1 :=
    Nat.le_of_dvd (by omega) hdvd
  have hlt := two_mul_add_one_lt_three_pow hk
  omega
```

First-check risks here: induction motive (hk in context
before `induction k` — if Lean complains, `induction k`
after `revert hk` or use `Nat.le_induction`); `omega` with
`hpow`/`ih'` needs `3 ^ (2*k)` as atom, which it treats
correctly, but the `9 * atom` step also needs atom ≥ 1 —
omega derives that from `ih'` (`2k+1 < atom`). If omega
stalls, replace last step with explicit `calc` +
`Nat.mul_lt_mul_left`. Do not leave margin as a field.

Alternative if `padicValNat` is ever imported for other
reasons: `padicValNat 3 (2*k+1) + 1 ≤ 2*k*m` — same proof
via `3 ^ padicValNat 3 (2k+1) ≤ 2k+1`; API name to pin by
targeted grep at that time, not now.

## 4. Piece 4 — instantiation template (per t)

```lean
/-- C7 gate instantiation TEMPLATE. Row placeholder: replace
with exported named row (length 6, basis ω_j = y^j dy/W,
provenance: Sage D0-log kernel row, prec stated here).
`shape`/`vanishes` are labelled theory fields supplied by
the Coleman/Selmer discharge, never `sorry` in a checked
file; this template is not itself checked until filled. -/
def gateCert7Template
    (gateValue : CurveSol 7 → ℤ)
    (shape : ∀ s : CurveSol 7, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs [0, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 7, gateValue s = 0) :
    GateCert3 7 6 gateValue where
  row := [0, 0, 0, 0, 0, 0]  -- PLACEHOLDER, gate will fail
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel  -- fails on placeholder, by design
  shape := shape
  vanishes := vanishes
```

Placeholder row deliberately fails `gate` so the template
cannot check green by accident. Real rows: C7 exists in
probe (3 of 5 primitive rows pass, prec 15, heuristic until
exported with guard precision + named row); C13 (length 12)
and C19 (length 18) **open** — D0 Coleman log at g=12/18
or σ-export owed. Pre-registered branches: basis fails but
gate functional φ ≠ 0 on Ann lattice ⇒ export passing
combination as named row; φ|Ann ≡ 0 ⇒ gate route dead at
that t, fallback MW sieve / auxiliary prime / σ-variant.
Export must state basis conversion factors (Sage basis
factors are 3-adic units, gate-invariant, but row must say
which basis it is in).

## 5. Obligations + check protocol

Per-field OBLIGATIONS rows owed at creation (not merged by
this draft):

| piece | field/lemma | kind | closes when |
|---|---|---|---|
| 1 | `gate_root_t7/t13/t19` | finite decide | check EXIT:0 |
| 2 | `GateCert3.shape` | labelled theory | S-centred series discharge written |
| 2 | `GateCert3.vanishes` | labelled theory | Wall 1 input per t (Selmer/Stoll) |
| 3 | `margin_not_dvd` | proved lemma | check EXIT:0 |
| 4 | row + `gate` per t | exported data | named row passes decide |
| — | `no_curve_sol_of_gate3` | proved assembly | check EXIT:0 |

Check (main agent, serialized, one Lean at a time; quiesce
swarm first per agents.md):

```
./h2_check.sh h2_coleman_gate_bridge.lean \
  drafts/check_20261219_coleman_gate_bridge.log
```

Accept EXIT:0 + standard axioms only (verify in scratch,
no `#` commands in submission-bound files). File placement:
new file `h2_coleman_gate_bridge.lean` importing nothing
from the old bridge (copy `CurveSol`/`repunit`/`evalCoeffs`
verbatim, minimal imports) **or** append section to
`h2_coleman_p3_bridge.lean` — main agent chooses; new file
preferred so failed-lead bridge stays untouched as record.
Header must carry: notation pins §0, credit line (Gemini
Neon High theorem guidance), honesty statement that
`shape`/`vanishes` are the remaining theory, and that
nothing here closes C7/C13/C19 until piece 4 + Wall 1 land.

## 6. First-check failure points (pre-registered)

1. `omega` dvd goal in `gate_factor_ne_zero` (§1 note).
2. Induction motive / omega atom step in
   `two_mul_add_one_lt_three_pow` (§3 note).
3. `decide +kernel` on `gDerivAtTwo 19`: sum of 38 terms,
   largest `4·37·2^36` — kernel Nat arithmetic, expected
   cheap; if slow, replace with mod-3 reduced sum decide.
4. `evalCoeffs row 2` decide on length-18 row with large
   entries: reduce row mod 3 at export (gate only needs
   `A(2) mod 3`; exported row may be the mod-3 reduction
   provided `shape` docstring ties it to the true row —
   state reduction explicitly, do not silently shrink).
5. Structure eta / parameter order if `gateValue` is later
   supplied as a field instead — keep parameter form.

## Friction footer

- Slowed by: two source docs with overlapping spec (§4 of
  general-t draft vs bridge file shapes) — reconciling
  which fields survive (`rank` dropped, `genus_eq` kept,
  annihilator/log certs demoted to provenance) took longer
  than writing the code. Notation pins (§0) copied up front
  per the repeat-footer rule; no re-derivation needed this
  time, which is the rule working.
- Guessed: `omega` closing constant-dvd goal and induction
  motive shape (§6.1–6.2) — both flagged with fallbacks
  rather than asserted. No numeric claims made; root values
  quoted from general-t draft §2 exact Python.
- Rule that would help: Lean-draft briefs state, per tactic
  used, the import providing it and any omega dvd/induction
  shape relied on, so first check is transcription not
  debugging (extends valuation-kill friction rule). Also:
  replacement-structure drafts state explicitly which old
  fields are dropped/demoted and why, in the headline block.
