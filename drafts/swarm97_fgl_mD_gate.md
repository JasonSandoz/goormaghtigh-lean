# swarm97 — FormalGroupLog per-disk Cantor order m_D gate (t7 / t8 / C13, p=3)

Light spec only. Sources read: `drafts/swarm96_fgl_t7_discharge_spec.md`
(§1b, rows 7–9), `drafts/FormalGroupLog.lean` (`ExtensionByMultiple`,
`cantorPrecision`, `exponent_ge_two`, instance arithmetic),
`drafts/known_points_table.md` (model/known points),
`drafts/coleman_t8_p3_logD0_export_v2.json` (t8 disk table),
`drafts/coleman_c13_row_plan.md` §1 (C13 disk table, S-disk),
`drafts/coleman_t7_p3_logD0_export.json` (t7 pins). No CAS/Lean/git/
heavy/GHA run for this note; it computes no m_D beyond the two
hand-proved values in §3 and discharges nothing. `delta_paid = 0`.

## 0. What this gate decides

`InstancePackage.extension : ExtensionByMultiple 3 1 ...` hardcodes
`m = 1` (swarm96 §1b). This gate specifies the per-disk computation
of the reduction-class order `m_D` for t7, t8, C13 at p=3, and the
refactor it triggers. Headline, before any CAS: **the refactor
trigger has already fired** (§3, ramified disk `m_D = 2` by hand,
all three curves, under the centring pinned in §1). The CAS run
specified in §4 only fills the remaining values and their
`v_3(m_D)` (precision lift, §5); it cannot un-fire the trigger.

## 1. Centring pinned (do not choose post hoc)

Model `(y, W)`, `W = 2x+1`: `C_t : W^2 = 4 R_{2t}(y) - 3`,
`R_{2t}(y) = 1 + y + ... + y^{2t-1}`, genus `g = t-1`
(`known_points_table.md` §1; `FormalGroupLog.lean` header).
Known rational points `(y,W) = (0,1), (0,-1), ∞` for every t in
range; nothing stronger is claimed.

Per disk, the divisor whose order is owed is

```
D_disk = [P_disk - ∞]  in J(Q_3),   Dbar_disk = its class in J(F_3),
m_D = exact order of Dbar_disk.
```

Rationale: `SymmetricPowerLog` is stated for `D = Σ_i (Q_i - ∞)`,
and `ExtensionByMultiple` extends the log by `(1/m) log(m D)`; the
∞-centring is the one those fields already assume. A discharger
using a different centring (e.g. subtracting the `D0 = (0,1)` class
to force known disks to `m = 1`) must restate every `m_D`, the c0
normalisation, and swarm96 rows 7–9 under that centring in the same
report; mixing centrings between disks, or picking the centring
after seeing the orders, is a reject.

`P_disk` is a Q_3 lift of the F_3 centre: the rational point itself
on known disks; the Hensel lift on unramified zero-point disks
(t8 `y=1`); the Q_3 Weierstrass point `(r, 0)`, `r ≡ 2 (mod 3)`,
`4 R_{2t}(r) - 3 = 0`, on the ramified disk (C13 instance:
`coleman_c13_row_plan.md` §1 S-disk). Only `Dbar_disk` enters the
order computation, so no lift precision is owed at this gate.

## 2. Disk tables and Mumford inputs

Mod 3 the model is `W^2 = f̄_t(y)`, `f̄_t = R_{2t}(y) mod 3`
(`4 ≡ 1`, `-3 ≡ 0`), degree `2t-1 = 2g+1`. F_3 centres from
`f̄_t(0) = 1`, `f̄_t(1) = 2t mod 3` (t7: 2, t8: 1, C13: 2 —
`fAtOne_mod3_*` in-file), `f̄_t(2) = 0` (pairs `1+2 ≡ 0`):

| curve | g | disks (id: centre `(y,W)`, kind) |
|-------|---|----------------------------------|
| t7  | 6  | `t7_inf`: ∞ known; `t7_0p`: (0,1) known; `t7_0m`: (0,-1) known; `t7_ram`: (2,0) ramified |
| t8  | 7  | `t8_inf`: ∞ known; `t8_0p`: (0,1) known; `t8_0m`: (0,-1) known; `t8_1p`: (1,1) zero-point; `t8_1m`: (1,-1) zero-point; `t8_ram`: (2,0) ramified |
| C13 | 12 | `c13_inf`: ∞ known; `c13_0p`: (0,1) known; `c13_0m`: (0,-1) known; `c13_ram`: (2,0) ramified |

t8 table matches `coleman_t8_p3_logD0_export_v2.json:disks`
(5 affine rows + ∞); C13 matches `coleman_c13_row_plan.md` §1
(S-disk = `c13_ram`). Correction to swarm96 §1a: its `t7_m10`
centre `(-1,0)` is the same disk as `t7_ram` (`-1 ≡ 2 mod 3`) but
is **not** a known rational point — at `y = -1`, `W^2 = -3`, no
Q-point; the centre is an F_3 point with Q_3 Weierstrass lift.
Swarm96 row 9's `c0 = 0` known-point clause for that disk must be
re-examined at discharge; this gate only fixes its `m_D` (§3).

Mumford representation of `Dbar_disk` over `F_3[y]` (input to §4,
each row to be printed and checked `v^2 ≡ f̄_t (mod u)`):

| centre | `(u, v)` |
|--------|----------|
| ∞ | `(1, 0)` (identity) |
| `(a, b)`, `b ≠ 0` | `(y - a, b)` with `b ∈ {1, 2}` (`-1 ≡ 2`) |
| `(2, 0)` ramified | `(y - 2, 0)` |

Negation is `(u, -v)`, and `(a,-b)` is the hyperelliptic conjugate
of `(a,b)`, so `m_D` must satisfy `m_{0m} = m_{0p}` (all curves)
and `m_{1m} = m_{1p}` (t8). Compute both sides anyway; equality is
a sanity assertion, not a shortcut (§4).

Inputs already in drafts: model/known points
(`known_points_table.md`), `fAtOne`/genus/good-prime arithmetic
(`FormalGroupLog.lean`, reuse, do not reprove), t8/C13 disk tables
(above), Sage 10.10 precedent in the Coleman exports. Inputs **not**
in drafts and owed by the §4 run: any Mumford rep, Cantor chain, or
`m_D` value for these disks; `D` itself is unnamed in
`FormalGroupLog.lean` (§1 pins it here).

## 3. Hand-proved values (no CAS owed)

- `m_inf = 1`: `Dbar = 0` by definition.
- `m_ram = 2` (t7, t8, C13): `div(y - r) = 2(r,0) - 2∞`, so
  `2 Dbar_ram = 0` in `J(F_3)`; `Dbar_ram ≠ 0` since its Mumford
  `u = y - 2 ≠ 1`. Exact order 2. Hence `v_3(m_ram) = 0`,
  precision `3^(cantorPrecision 0) = 3^2`, and `exponent_ge_two`
  applies at `m = 2` (both already in-file).

Consequence: under §1 centring, `ExtensionByMultiple 3 1` is not
honestly instantiable for the ramified disk of any of the three
curves. This is known now; §4 is not a gate on whether to refactor,
only on the remaining numbers.

## 4. Computation spec for the remaining m_D

Owed values: `m_{0p}` (t7, t8, C13 separately — different `f̄_t`,
no sharing) and `m_{1p}` (t8), plus the conjugate cross-checks.
Method, exact finite-field arithmetic only (unconditional; no
GRH/certify/iso label attaches at this layer):

1. Cantor arithmetic over `F_3[y]` for `W^2 = f̄_t(y)`, `deg u ≤ g
   ≤ 12`: standard composition (gcd step with `v_1 + v_2`) plus
   reduction while `deg u > g`. Pure-Python implementation is
   sufficient and preferred (no Sage dependency, re-checkable
   anywhere); a Sage `GF(3)` hyperelliptic Jacobian computation is
   an acceptable independent cross-check, not a substitute for the
   emitted certificate.
2. Order search by baby-step giant-step with Weil cap
   `#J(F_3) ≤ (1+√3)^{2g}`: baby bound `B = ⌈(1+√3)^g⌉`
   (t7: 416, t8: 1137, C13: 172928 Cantor ops worst case — trivial
   at these degrees). Plain repeated addition with early stop is
   acceptable if it terminates below the cap; exceeding the cap
   without hitting identity is a FAIL (implementation bug), never
   a reason to raise the cap silently.
3. Exactness certificate per disk: factorisation of the candidate
   `m_D` (trial division suffices at these caps), Mumford rep of
   `m_D • Dbar = (1, 0)`, and Mumford rep of `(m_D/q) • Dbar ≠
   (1,0)` for every prime `q | m_D`, each recomputed by
   double-and-add from the §2 input `(u, v)`. A bare integer
   `m_D` without this certificate is a reject (swarm96 row 7).
4. Sanity assertions, all printed: `v^2 ≡ f̄_t (mod u)` per input;
   `m_{0m} = m_{0p}`, `m_{1m} = m_{1p}`; recomputed `m_ram = 2`,
   `m_inf = 1` through the same code path as the owed values
   (hand values must not bypass the implementation).
5. Mutation sanity: flipping one input centre (`b → -b` on a
   non-conjugate disk, or `a → a+1`) must make the checker FAIL or
   change the reported `m_D`; a checker that cannot fail is a
   reject.

Acceptance line (values filled from computation; one per curve):

```
RESULT fgl_mD curve=<t7|t8|c13> p=3 centring=inf m_D=[inf:1,0p:?,0m:?,(1p:?,1m:?,)ram:2] v3_mD=[...] precision_exp=[...] labels=none delta_paid=0
EXIT:0
```

Failure: `RESULT fgl_mD FAIL curve=<...> disk=<id> reason=<...>`
with nonzero EXIT; silent failure is a reject. `precision_exp` is
`cantorPrecision (v_3 m_D) = v_3(m_D) + 2` per disk (§5).

## 5. Refactor trigger: `ExtensionByMultiple 3 m_D`

Trigger condition: any disk with `m_D > 1` under §1 centring.
**Status: fired** (`m_ram = 2`, §3, all three curves). Required
refactor before any discharge attempt (swarm96 §1b), per disk:

- `InstancePackage` gains an `m : Nat` parameter (or per-disk
  packages, swarm96 shape A — forced anyway if gate `(e,V,kind)`
  differs per disk); `extension : ExtensionByMultiple 3 m_D
  CantorOrder LogIndependent C0Valuation`, `hm : 1 ≤ m_D`.
  Forcing `m = 1`, or instantiating `CantorOrder` with a statement
  about a different multiple than the `m_D` in the type, is a
  reject.
- `CantorOrder` (row 7) states `m_D • Dbar_disk = 0` with `D_disk`,
  `m_D` named and the §4.3 certificate attached.
- `LogIndependent` (row 8) is nontrivial exactly on disks with
  `m_D > 1` — at minimum every ramified disk; it may not be
  discharged by the all-`m_D = 1` specialisation.
- `C0Valuation` (row 9) precision per disk is
  `3^(v_3(m_D) + 2)`: ramified disks `3^2`; any disk where §4 finds
  `3 | m_D` lifts to `3^3` or higher, and the mod-`3^2`
  linearisation there uses `exponent_ge_two`. The §4 RESULT line's
  `precision_exp` is the binding record.
- Common-multiple alternative: one package with
  `M = lcm` of the curve's `m_D` values is mathematically sound
  for the log extension, but then `CantorOrder` must state
  `M • Dbar = 0` per disk (not minimal order), precision is
  `3^(v_3(M)+2)` on every disk, and minimality claims for `M` are
  forbidden. Per-disk `m_D` is the default; choosing `M` must be
  stated with its value in the discharge report.

Non-goals: no t8/C13 discharge spec beyond this gate (t8 zero-point
disks still need their cond1/cond2 treatment; C13 gate disk is the
ramified S-disk, whose c0 clause is not the known-point clause);
no annihilator/Selmer/assembly claim; no cap changes; p=3 only.

## Friction footer

- Friction: `D` and its centring are nowhere pinned in
  `FormalGroupLog.lean` or swarm96, yet every `m_D` (and whether
  the `m = 1` package is honest) depends on that choice; §1 had to
  pin ∞-centring by inference from `SymmetricPowerLog`'s shape.
  Smallest fix: name `D_disk` and the centring in-file at refactor
  time, alongside the `m` parameter.
- Friction: swarm96 §1a labels the ramified centre `(-1,0)` a
  "known point"; it is only an F_3 centre (no Q-point, `W^2 = -3`
  at `y = -1`), which silently changes swarm96 row 9's c0 clause
  for that disk on all three curves. Smallest fix: rename to
  `*_ram` with kind `ramified` in the discharge spec and restate
  row 9 for it (Q_3 Weierstrass lift, `m_D = 2`).
- Friction: no Mumford/Cantor artefact for these disks exists in
  drafts, so §4 specifies the computation from scratch instead of
  auditing an existing one. Light-scope rule (no CAS) prevented
  filling `m_{0p}` / `m_{1p}` here; they are placeholders by
  design, not estimates.
- Scope honoured: read only the files named in the header; wrote
  only this file; no git/Lean/heavy/GHA/downloads/CAS.
