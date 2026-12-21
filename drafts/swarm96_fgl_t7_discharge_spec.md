# swarm96 — FormalGroupLog t7 (p=3) discharge spec

Light spec only. Source read: `drafts/FormalGroupLog.lean` (head 095f22f
per brief; no git/Lean/heavy/GHA run for this note). This file specifies
what a future discharge must construct and print. It discharges nothing.

## 0. Ceiling (read first)

- `delta_paid = 0`. Even a complete discharge below closes no curve,
  pays no delta, and does not close t7.
- Reason: `InstancePackage` contains no annihilating-differential /
  true-annihilator input, no Selmer/cond1/cond2 input, and no assembly
  into the H2 leaf. Those debts live outside `FormalGroupLog.lean`.
- GRH / certify / iso labels, if any attach upstream at discharge,
  travel whole and must be restated verbatim in the acceptance line;
  this layer neither creates nor removes them.
- Gate kind is `alpha0Unit` or `newtonPolygon` only. There is no
  j0-only constructor; a j0-only argument is an automatic reject
  (j0 trap: `tailHorizon 3 1 = 3`, `c_3 = 3 a_2` ties `V = 1` unless
  `3 ∣ a_2`).

## 1. The instance to construct

Target type (from `FormalGroupLog.InstancePackage`), at `t = 7`, p = 3
hardcoded in the package:

```lean
InstancePackage 7
  HenselW OmegaIntegral SigmaValuation PowerSumValuation
  AbelTrace LogHomomorphism CantorOrder LogIndependent
  C0Valuation FiniteChecks TailDominance AtMostEZeros
  e V kind
```

Fixed arithmetic (already proved in-file, reuse, do not reprove):
genus `g = 7 - 1 = 6`; `7 % 3 = 1` (p = 3 good, `3 ∤ 7`);
`fAtOne 7 = 53`, `53 % 3 = 2` (non-square mod 3, so no F_3 disk over
y = 1). Sub-structure arithmetic fields owed by construction:
`ht : 3 ≤ 7`, `hg : 6 = 7 - 1`, `hp : 3 ≤ 3` (formal group);
`hg : 1 ≤ 6`, `hp` (symmetric log); `hp`, `hm : 1 ≤ m` (extension);
`hp` (gate). All by `decide`/`omega`-grade proofs.

### 1a. Per-disk, not one disk

The package has a single `extension` and a single `gate`, but t7 at
p = 3 has four F_3 residue disks, all containing a known point
(per in-file disk table: `(0, ±1)` and Weierstrass `(-1, 0)`, plus
infinity; no zero-point F_3 disk, unlike t8):

| disk id      | centre      | kind        |
|--------------|-------------|-------------|
| `t7_inf`     | infinity    | known point |
| `t7_0p`      | `(0, 1)`    | known point |
| `t7_0m`      | `(0, -1)`   | known point |
| `t7_m10`     | `(-1, 0)`   | known point (Weierstrass) |

Discharge shape, exactly one of:

- (A) four packages, one per disk, sharing proofs of the first six
  Prop fields (Section 2, rows 1–6) as named lemmas; or
- (B) one package whose `CantorOrder`, `C0Valuation`, `FiniteChecks`
  Props are explicit conjunctions over the four disk ids above.

A single-disk package silently presented as t7 closure is a reject.
Q_3-points reduce to F_3-points, so these four disks are the whole
p = 3 disk list; if the discharger claims otherwise, the extra disk
and its F_3 centre must be named and added to the table.

### 1b. The `m = 1` trap in the package as written

`InstancePackage.extension : ExtensionByMultiple 3 1 ...` hardcodes
`m = 1`. That is honest only if, for the named divisor `D` on each
disk, `1 • [Dbar] = 0` in `J(F_3)` under the stated centring.
Before any discharge attempt, the discharger must state `D` per disk
and compute its reduction-class order `m_D` by Cantor double-and-add
over `F_3[y]`:

- If every `m_D = 1` under the stated centring: keep the package
  as-is; record the centring and the Cantor certificate per disk.
- If any `m_D > 1`: `InstancePackage` as written is not honestly
  instantiable for that disk. Refactor first (parameterise
  `ExtensionByMultiple 3 m_D` per disk; do not force `m = 1`), then
  discharge. Precision for that disk's c0 check is then
  `3^(v_3(m_D) + 2)` (`cantorPrecision (v_3 m_D)`), and the
  mod-3^2 linearisation uses `exponent_ge_two`
  (`m - v_3(m) ≥ 2` for `m ≥ 2`), both already in-file.

## 2. Fields owed (the 12 Prop fields)

Each Prop must be instantiated with its concrete statement below.
Instantiating any field with `True`, a vacuous Prop, or a statement
weaker than the row text is a reject, however clean the Lean check.

| # | field | concrete statement owed |
|---|-------|--------------------------|
| 1 | `HenselW` | ∃ unique `w(s) ∈ Z_3[[s^2]]`, `s = y^6 / X`, `w = 4 s^2 + Σ_{k≥2} γ_k s^{2k}`, satisfying the infinity relation for `C_7 : X^2 = f_7(y)`. Even-powers-only is part of the statement, not a remark. |
| 2 | `OmegaIntegral` | For every `j < 6`, `ω_j = y^j dy / (2X)` expands as `(Σ_r b_{j,r} s^r) ds` with every `b_{j,r} ∈ Z_3`. |
| 3 | `SigmaValuation` | For `D = Σ_i (Q_i - ∞)` in the kernel of reduction, `s_i = s(Q_i) ∈ 3 Zbar_3` implies `σ_k(s_1..s_6) ∈ 3^k Z_3` for all `k`. |
| 4 | `PowerSumValuation` | Newton power sums `P_m ∈ 3^m Z_3` for all `m`, via the Newton recurrence consuming `σ_1..σ_m` (index shape `newton_consumes_le` is in-file; the recurrence itself is owed). |
| 5 | `AbelTrace` | For every Mumford relation `D_1 + D_2 - D_3 = div(h)`, `Σ_{Q ∈ div(h)} ord_Q(h) ω_j(Q) = 0` for every `j < 6`. |
| 6 | `LogHomomorphism` | The symmetric-power log on `J^1(Q_3)` (odd-`m` series `Σ b_{j,m-1} P_m / m` shape) is a homomorphism with differential the `ω_j` basis, constant term 0. Must cite row 5, not restate it. |
| 7 | `CantorOrder` | Per disk: `m_D • [Dbar] = 0` in `J(F_3)`, certified by Cantor double-and-add over `F_3[y]`, with `D`, `m_D` named (Section 1b). Certificate must be re-checkable (input divisor, doubling chain, identity output), not a bare assertion. |
| 8 | `LogIndependent` | `(1/m_D) log(m_D D)` is independent of the chosen killing multiple `m_D`, per disk where `m_D > 1`; if all `m_D = 1`, state and prove that specialisation explicitly instead of omitting the field. |
| 9 | `C0Valuation` | Per disk, at precision `3^(v_3(m_D)+2)`: `c_0 = 0` on each of the four known-point disks. (No zero-point disk exists at t7/p=3, so no `c_0 ≠ 0` clause is owed; adding one for a nonexistent disk is a reject.) Normalisation must be stated: coefficient valuations are proved, never inferred from series shape (in-file warning: `1 + z` has unit `c_0` and a zero). |
| 10 | `FiniteChecks` | Section 3, per disk. |
| 11 | `TailDominance` | For `m` beyond the horizon, `v_3(c_m) > V` from `a_{m-1} ∈ Z_3` and the Bernoulli bound `v_3(m) ≤ (m-1)/2`, i.e. `v_3(c_m) ≥ (m-1)/2` shape with `c_m = a_{m-1} 3^{m-1} / m`. The Bernoulli step `3^k ≥ 1 + 2k` is owed here; in-file only its linear consequence is proved. |
| 12 | `AtMostEZeros` | Algebraic Strassmann: the disk series has at most `e` zeros in the disk. Proof shape per in-file comment (scale min valuation to 0, factor `(t - t_1)`, `e(F_1) ≤ e(F) - 1`, induct) or a cited equivalent; the statement must quantify over the actual disk series, not an abstract series. |

Rows 1–6 are disk-independent (genus 6, p = 3) and are proved once.
Rows 7–10 and 12 are per-disk. Row 11 is per gate `(e, V)`.

## 3. Finite checks (row 10), exact ranges

Horizon at p = 3: `tailHorizon 3 V = 2V + 1` (in-file,
`tailHorizon_three`). Checks owed: `v_3(c_m) > V` for every integer
`m` with `e < m ≤ 2V + 1`, per disk, with each `c_m` (or `a_{m-1}`)
value emitted by the exporter so the valuation is re-checkable.

Primary route — `kind = alpha0Unit`, `e = 1`, `V = 0`, all four disks:

- Check range `(1, tailHorizon 3 0] = (1, 1]` is empty
  (`tailHorizon_zero`, `alpha0_check_range_empty`). Zero finite
  checks owed in row 10 — but the gate hypothesis itself is owed:
  per disk, `v_3(c_1) = 0`, i.e. `α_0` (equivalently `a_0`) is a
  3-adic unit, certified by emitting `α_0 mod 3 ∈ {1, 2}` per disk.
  The four residues are computation outputs; this spec does not
  invent them. Any disk with `α_0 ≡ 0 (mod 3)` fails this route.
- Combined with row 9 (`c_0 = 0`) and row 12 (`e = 1`): at most one
  zero per disk, and the known point is that zero. That is the
  strongest statement this layer licenses (see ceiling, Section 0).

Fallback route — `kind = newtonPolygon`, only for a disk failing
alpha0-unit: `e, V` are read off the computed Newton polygon of that
disk's series (`v_3(c_e) = V` minimal, stated explicitly; not chosen
in advance). Checks: `v_3(c_m) > V` for `e < m ≤ 2V + 1`. Worked
trap case: if `e = 1, V = 1`, horizon is 3 and checks `m = 2, 3` are
both owed, with `m = 3` (`c_3 = 3 a_2`) the binding one — omitting
`m = 3` is exactly the j0 trap and is a reject. A fallback disk
forces shape (A) in Section 1a (per-disk `e, V, kind`), since one
package carries only one `(e, V, kind)` triple.

Uniformity rule: claiming shape (B) (one package) requires the same
`(e, V, kind) = (1, 0, alpha0Unit)` on all four disks.

## 4. Acceptance (RESULT / EXIT)

A discharge attempt is accepted iff all of the following hold.
Partial discharge is reported as partial, with the failed row named;
there is no partial credit toward t7 closure (`delta_paid = 0`
regardless).

1. Exporter/checker prints exactly one summary line of the form
   (residues and `m_D` filled from computation, labels verbatim):

   ```
   RESULT t7_fgl_discharge disks=4 gate=alpha0Unit e=1 V=0 horizon=1 finite_checks=0 alpha0_mod3=[t7_inf:?,t7_0p:?,t7_0m:?,t7_m10:?] c0_zero=[t7_inf,t7_0p,t7_0m,t7_m10] m_D=[?,?,?,?,] labels=<verbatim-or-none> delta_paid=0
   EXIT:0
   ```

   Fallback disks replace `gate/e/V/horizon/finite_checks` with their
   per-disk values and list each checked `m` with `v_3(c_m)`.
   Any `alpha0_mod3` entry `0`, any missing disk, or
   `delta_paid ≠ 0` on this line is a reject. Failure prints
   `RESULT t7_fgl_discharge FAIL row=<n> disk=<id> reason=<...>`
   and `EXIT:<nonzero>`; silent failure is a reject.
2. Lean check of the discharge file (serialized, main agent only,
   per repo rules — not run for this spec) exits `EXIT:0`, with no
   `sorry`, and `#print axioms` on the constructed package(s) shows
   only `propext`, `Classical.choice`, `Quot.sound` (no `sorryAx`).
3. If any part is generated, generator `--check` passes (`EXIT:0`)
   and the generated file is the file Lean checked (same bytes).
4. Mutation sanity: flipping one emitted `alpha0_mod3` residue to 0
   (or one fallback `v_3(c_m)` to `≤ V`) makes the checker print
   FAIL with nonzero EXIT. A checker that cannot fail is a reject.
5. The twelve Prop instantiations are printed/quoted in the
   discharge report so rows 1–12 can be audited against Section 2
   without opening the proof file.

## 5. Explicit non-goals

- No claim about t8/C13 instances (in-file arithmetic only; t8 has
  zero-point disks `(1, ±1)` needing cond1/cond2 — different spec).
- No annihilator, Selmer, cond1/cond2, Coleman-assembly, or LTS
  packaging claim. No cap changes, no R3, no GRH removal.
- No new disk, prime, or gate kind. p = 3 only; `e, V` only as in
  Section 3.

## Friction footer

- Friction: `InstancePackage` hardcodes `m = 1` and a single
  `(e, V, kind)`, but t7/p=3 has four disks whose `m_D` are not
  recorded in `FormalGroupLog.lean`; the spec had to gate on a
  possible refactor (Section 1b) instead of naming one instance.
  Smallest fix: parameterise `ExtensionByMultiple 3 m` and the gate
  per disk in the package, or record the four `m_D` in-file.
- Friction: all twelve discharge debts are abstract `Prop`
  parameters, so a `True`-instantiation would typecheck; acceptance
  therefore has to audit instantiations textually (Section 4.5).
  Smallest fix: give the fields concrete types in-file when the
  first real discharge starts.
- Friction: `α_0 mod 3` residues and `c_m` values for t7 are not in
  the source file, so finite-check acceptance is specified as a
  format with placeholders, not values. Light-scope rule (no
  CAS/Lean/heavy) prevented computing them here.
- Scope honoured: read only `drafts/FormalGroupLog.lean`; wrote only
  this file; no git/Lean/heavy/GHA/downloads.
