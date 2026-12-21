# swarm98 — FormalGroupLog per-disk `ExtensionByMultiple 3 m_D` refactor diff (shape A)

Light spec only, **not applied**. Sources read:
`drafts/swarm97_fgl_mD_gate.md` (§§1–5), `drafts/FormalGroupLog.lean`
(current on-disk bytes; `ExtensionByMultiple` l.190,
`InstancePackage` l.278, `instance_gate` l.299),
`drafts/swarm96_fgl_t7_discharge_spec.md` (§1a, §1b, rows 7–9, §4
acceptance line, read only to restate the t7 ramified clause in §3
below). No git/Lean/heavy/GHA/downloads/CAS run. The patch in §2 was
generated against the current file and verified with
`patch -p1 --dry-run` on a `/tmp` copy only (`EXIT:0`); it has **not**
been applied to the repo and **not** Lean-checked — that check is
serialized/main-agent at apply time (§4). `delta_paid = 0`; this
refactor discharges nothing and closes no disk.

## 0. Decision being implemented

Swarm97 §5 trigger has fired: under ∞-centring
`D_disk = [P_disk − ∞]`, the ramified disk on t7, t8 and C13 has
exact reduction-class order `m_D = 2` (hand proof swarm97 §3), so
`InstancePackage.extension : ExtensionByMultiple 3 1 …` is not
honestly instantiable there. Shape A (swarm96 §1a, swarm97 §5
default): **one `InstancePackage` per disk**, each carrying its own
`mD`, disk kind, and gate triple `(e, V, kind)`. The
common-multiple `M = lcm` alternative (swarm97 §5) is not taken; if
it ever is, this diff is superseded, not combined with it.

## 1. API change summary (what the patch does)

| item | before | after |
|------|--------|-------|
| `InstancePackage` params | `(t : Nat) (…12 Props…) (e V) kind` | `(t mD : Nat) (disk : DiskKind) (…12 Props…) (e V) kind` |
| `extension` field | `ExtensionByMultiple 3 1 …` | `ExtensionByMultiple 3 mD …` |
| new field | — | `hmD_ramified : disk = .ramifiedWeierstrass → mD = 2` |
| new type | — | `DiskKind` = `infinity \| knownPoint \| ramifiedWeierstrass \| zeroPoint` |
| new theorems | — | `ramified_cantorPrecision : cantorPrecision 0 = 2`, `ramified_precision : 3 ^ cantorPrecision 0 = 9`, `ramified_exponent_ge_two : 2 ≤ 2 − 0` (via in-file `exponent_ge_two` at `p=3, k=v₃(2)=0, m=2`), `instance_extension` projection |
| `instance_gate` | `InstancePackage t …` | `InstancePackage t mD disk …` (same conclusion) |
| doc comments | `m` unnamed-centring; c0 two-case; "Weierstrass (−1,0)" as known disk; `f_t(−1) = 3` | ∞-centring named in `cantor_order`; c0 three-case (known / zero-point / ramified-neither-by-default); ramified centre `(2,0) = (−1,0) mod 3`, Q₃ lift, no Q-point; `f_t(−1) = −3` (comment-only sign fix, no theorem uses it) |

Breaking-change scope: parameter order of `InstancePackage` and
`instance_gate` changes, and constructors must supply
`hmD_ramified`. For a concrete non-ramified `disk` that field is
discharged by constructor discrimination on the equality
hypothesis; for `disk = .ramifiedWeierstrass` it forces `mD = 2`,
so instantiating the ramified package with `mD = 1` is
unprovable, not merely discouraged. Caller search in this light
pass covered `drafts/` and repo-root `*.lean` only: the sole
occurrences of `InstancePackage`/`instance_gate` are in
`FormalGroupLog.lean` itself. A whole-repo caller grep is an
apply-time step (§4), not claimed here.

Per-disk instantiation values (∞-centring; `?` = owed by the
swarm97 §4 computation, placeholders, not estimates):

| curve | disk | `disk : DiskKind` | `mD` | c0 precision `3^(v₃(mD)+2)` |
|-------|------|-------------------|------|------------------------------|
| t7/t8/C13 | `*_inf` | `.infinity` | 1 (swarm97 §3) | `3^2` |
| t7/t8/C13 | `*_0p`, `*_0m` | `.knownPoint` | `m_{0p}` ?, `m_{0m} = m_{0p}` (assert, swarm97 §2) | `3^(v₃(m_{0p})+2)` |
| t8 only | `t8_1p`, `t8_1m` | `.zeroPoint` | `m_{1p}` ?, `m_{1m} = m_{1p}` | `3^(v₃(m_{1p})+2)` |
| t7/t8/C13 | `*_ram` | `.ramifiedWeierstrass` | **2** (swarm97 §3) | **`3^2 = 9`** (`v₃(2)=0`, `ramified_precision`) |

Rows 1–6 Props (swarm96 §2) are disk-independent and shared as
named lemmas across a curve's packages; rows 7–10, 12 are per
package. `CantorOrder` must state `mD • Dbar_disk = 0` for the
*same* `mD` as in the type, with the swarm97 §4.3 exactness
certificate; `LogIndependent` is nontrivial on every `mD > 1`
disk — at minimum every ramified disk — and may not be discharged
by the `mD = 1` specialisation there.

## 2. The patch (exact, diff-ready, do not apply in this swarm)

Apply from repo root with `patch -p1` (or `git apply`) when the
main agent schedules it; hunks are against current
`drafts/FormalGroupLog.lean` lines 187–314.

```diff
--- a/drafts/FormalGroupLog.lean
+++ b/drafts/FormalGroupLog.lean
@@ -187,22 +187,50 @@
   unfold cantorPrecision
   omega
 
+/-- Ramified disk at p = 3 (swarm97): the reduction class
+    of D_ram = [(r, 0) - infinity], r = 2 mod 3, has exact
+    order m_D = 2, so v_3(m_D) = 0 and the c0 precision
+    exponent is cantorPrecision 0 = 2, i.e. precision 3^2.
+    The order statement itself is the CantorOrder field at
+    instantiation; only this arithmetic is proved here. -/
+theorem ramified_cantorPrecision :
+    cantorPrecision 0 = 2 := rfl
+
+theorem ramified_precision :
+    3 ^ cantorPrecision 0 = 9 := by decide
+
+/-- Mod 3^2 linearisation applies on the ramified disk:
+    exponent_ge_two at p = 3, k = v_3(2) = 0, m = 2. -/
+theorem ramified_exponent_ge_two : 2 ≤ 2 - 0 :=
+  exponent_ge_two (by decide) (by decide) (by decide)
+
 structure ExtensionByMultiple
     (p m : Nat)
     (CantorOrder LogIndependent C0Valuation : Prop) where
   hp : 3 ≤ p
   hm : 1 ≤ m
-  /-- Sub-debt: m kills the named reduction class,
-      verified by Cantor double-and-add in F_p[y].  When
-      p divides m the precision lifts to p^(v_p(m)+2). -/
+  /-- Sub-debt: m kills the named reduction class Dbar,
+      where D = [P_disk - infinity] for the named disk
+      (infinity-centring, swarm97 section 1), verified by
+      Cantor double-and-add in F_p[y] with the exactness
+      certificate of swarm97 section 4.3.  The m in this
+      statement is the same m as in the type; when p
+      divides m the precision lifts to p^(v_p(m)+2). -/
   cantor_order : CantorOrder
-  /-- Sub-debt: (1/m) log(m D) independent of m. -/
+  /-- Sub-debt: (1/m) log(m D) independent of the chosen
+      killing multiple.  Nontrivial exactly when m > 1;
+      it may not be discharged by an m = 1 specialisation
+      on a disk whose m_D > 1. -/
   log_independent : LogIndependent
-  /-- Sub-debt: c0 = 0 on a known-point disk, c0 nonzero
-      valuation on a zero-point disk, at the precision
-      above.  Normalisation matters: a series 1 + z has
-      c0 a unit and a zero, so coefficient valuations are
-      owed, never inferred from shape alone. -/
+  /-- Sub-debt: c0 clause for the named disk, at precision
+      p^(v_p(m)+2).  Known rational-point disk: c0 = 0.
+      Zero-point disk: c0 nonzero valuation.  Ramified
+      Weierstrass disk: neither clause by default (see
+      InstancePackage); the actual normalised coefficient
+      valuation at the stated precision is owed.
+      Normalisation matters: a series 1 + z has c0 a unit
+      and a zero, so coefficient valuations are owed,
+      never inferred from shape alone. -/
   c0_valuation : C0Valuation
 
 /-! ## Gate kinds
@@ -242,7 +270,7 @@
 
 p = 3 is good when 3 does not divide t.  f_t(y) mod 3 is
 R_{2t}(y) mod 3 shape; f_t(0) = 1, f_t(1) = 8t - 3,
-f_t(-1) = 3 shape values give the disk table.  Only the
+f_t(-1) = -3 shape values give the disk table.  Only the
 arithmetic is proved; disk closure is discharge. -/
 
 /-- f_t(1) = 8t - 3, Nat form for t at least 1. -/
@@ -253,10 +281,13 @@
 theorem fAtOne_t13 : fAtOne 13 = 101 := by decide
 
 /-- Mod 3 residues: t7 f(1) = 2 non-square, t8 f(1) = 1
-    square, C13 f(1) = 2 non-square.  Hence smooth F_3
-    disks: t7 and C13 only (0, ±1) known points plus
-    Weierstrass (-1, 0); t8 adds (1, ±1) zero-point disks
-    needing cond1 c0 nonzero or cond2. -/
+    square, C13 f(1) = 2 non-square.  Hence F_3 disks:
+    t7 and C13 only (0, ±1) known rational points plus
+    the ramified centre (2, 0), i.e. (-1, 0) mod 3, whose
+    Q_3 Weierstrass lift (r, 0), r = 2 mod 3, is not a
+    rational point (at y = -1, X^2 = f_t(-1) = -3); t8
+    adds (1, ±1) zero-point disks needing cond1 c0
+    nonzero or cond2. -/
 theorem fAtOne_mod3_t7 : fAtOne 7 % 3 = 2 := by decide
 theorem fAtOne_mod3_t8 : fAtOne 8 % 3 = 1 := by decide
 theorem fAtOne_mod3_t13 : fAtOne 13 % 3 = 2 := by decide
@@ -272,23 +303,55 @@
 theorem three_not_dvd_t8 : 8 % 3 = 2 := by decide
 theorem three_not_dvd_t13 : 13 % 3 = 1 := by decide
 
-/-- Instance package: formal group, symmetric log,
-    extension, and gate at one named t, p = 3.  Fields
-    stay separate; no instance is constructed here. -/
+/-- Disk kind at p = 3 (swarm97 section 2).  One
+    InstancePackage per disk (shape A): the gate triple
+    (e, V, kind) and the Cantor order m_D are per-disk
+    data, so a single package is never a whole curve. -/
+inductive DiskKind where
+  | infinity
+  | knownPoint
+  | ramifiedWeierstrass
+  | zeroPoint
+  deriving DecidableEq
+
+/-- Instance package for ONE named disk at one named t,
+    p = 3: formal group, symmetric log, extension, gate.
+    D_disk = [P_disk - infinity] (infinity-centring) and
+    mD is the exact order of its reduction class in
+    J(F_3); CantorOrder, LogIndependent and C0Valuation
+    must all be stated for that D_disk and that mD, at
+    c0 precision 3^(v_3(mD)+2).  On a ramified disk
+    mD = 2 (hmD_ramified), v_3(mD) = 0, precision 3^2
+    (ramified_precision), and C0Valuation is NOT the
+    known-point c0 = 0 clause: for t7_ram, centre
+    (2, 0) = (-1, 0) mod 3, it must state the actual
+    normalised c0 valuation at precision 3^2 for the
+    Q_3 Weierstrass lift (r, 0), r = 2 mod 3, with any
+    vanishing proved from that lift / series, never
+    from a rational known point (none exists there).
+    Fields stay separate; no instance is constructed
+    here, and no disk is closed by this package alone. -/
 structure InstancePackage
-    (t : Nat)
+    (t mD : Nat) (disk : DiskKind)
     (HenselW OmegaIntegral SigmaValuation
       PowerSumValuation AbelTrace LogHomomorphism
       CantorOrder LogIndependent C0Valuation
       FiniteChecks TailDominance AtMostEZeros : Prop)
     (e V : Nat) (kind : GateKind) where
+  /-- Ramified disks have m_D = 2 exactly (swarm97
+      section 3: div(y - r) = 2(r, 0) - 2 infinity and
+      Mumford u = y - 2 /= 1).  For other disk kinds this
+      field is discharged by constructor discrimination;
+      their mD values come from swarm97 section 4. -/
+  hmD_ramified :
+    disk = DiskKind.ramifiedWeierstrass -> mD = 2
   formal_group :
     FormalGroupAtInfinity t (t - 1) 3 HenselW OmegaIntegral
   symmetric_log :
     SymmetricPowerLog (t - 1) 3 SigmaValuation
       PowerSumValuation AbelTrace LogHomomorphism
   extension :
-    ExtensionByMultiple 3 1 CantorOrder LogIndependent
+    ExtensionByMultiple 3 mD CantorOrder LogIndependent
       C0Valuation
   gate :
     NewtonGate 3 e V kind FiniteChecks TailDominance
@@ -297,12 +360,12 @@
 /-- Projection: an instance package yields its gate.
     Nothing stronger is licensed without discharge. -/
 theorem instance_gate
-    {t e V : Nat} {kind : GateKind}
+    {t mD e V : Nat} {disk : DiskKind} {kind : GateKind}
     {HenselW OmegaIntegral SigmaValuation
       PowerSumValuation AbelTrace LogHomomorphism
       CantorOrder LogIndependent C0Valuation
       FiniteChecks TailDominance AtMostEZeros : Prop}
-    (pkg : InstancePackage t HenselW OmegaIntegral
+    (pkg : InstancePackage t mD disk HenselW OmegaIntegral
       SigmaValuation PowerSumValuation AbelTrace
       LogHomomorphism CantorOrder LogIndependent
       C0Valuation FiniteChecks TailDominance
@@ -311,4 +374,22 @@
       AtMostEZeros :=
   pkg.gate
 
+/-- Projection: an instance package yields its per-disk
+    extension at its own mD.  Nothing stronger is
+    licensed without discharge. -/
+theorem instance_extension
+    {t mD e V : Nat} {disk : DiskKind} {kind : GateKind}
+    {HenselW OmegaIntegral SigmaValuation
+      PowerSumValuation AbelTrace LogHomomorphism
+      CantorOrder LogIndependent C0Valuation
+      FiniteChecks TailDominance AtMostEZeros : Prop}
+    (pkg : InstancePackage t mD disk HenselW OmegaIntegral
+      SigmaValuation PowerSumValuation AbelTrace
+      LogHomomorphism CantorOrder LogIndependent
+      C0Valuation FiniteChecks TailDominance
+      AtMostEZeros e V kind) :
+    ExtensionByMultiple 3 mD CantorOrder LogIndependent
+      C0Valuation :=
+  pkg.extension
+
 end FormalGroupLog
```

Deliberately unchanged: `ExtensionByMultiple` itself (already
`(p m)`-parameterised), `cantorPrecision`, `exponent_ge_two`,
`NewtonGate`/`GateKind`, all instance arithmetic theorems, and
the twelve abstract Prop parameters (concretising them is
discharge work, swarm96 friction, not this refactor). No new
imports; core Lean only, as before.

## 3. Restated t7 `(-1,0)` c0 clause (replaces swarm96 §1a/row 9/§4)

Swarm96 labelled `t7_m10`, centre `(-1, 0)`, a "known point
(Weierstrass)" and put it in row 9's `c_0 = 0` list and the §4
`c0_zero=[…,t7_m10]` acceptance list. That is withdrawn
(swarm97 §2): `-1 ≡ 2 (mod 3)`, the centre is the F₃ ramified
centre `(2, 0)`, at `y = -1` there is no Q-point
(`X² = f_7(-1) = -3`), and the disk's Q₃ point is the
Weierstrass lift `(r, 0)`, `r ≡ 2 (mod 3)`, `4R_{14}(r) − 3 = 0`.
Rename `t7_m10` → `t7_ram`, kind `.ramifiedWeierstrass`,
`mD = 2`, precision `3^2`. Exact replacement row 9:

> | 9 | `C0Valuation` | Per disk, at precision `3^(v_3(m_D)+2)`, ∞-centring: `c_0 = 0` on the three known rational-point disks `t7_inf`, `t7_0p`, `t7_0m` only. On `t7_ram` (`m_D = 2`, precision `3^2 = 9`): state the actual normalised `c_0` valuation of that disk's series at precision `3^2`, computed/proved for the Q₃ Weierstrass lift `(r,0)`, `r ≡ 2 (mod 3)`; neither the known-point `c_0 = 0` clause nor a zero-point `c_0 ≠ 0` clause may be asserted by default, and any vanishing claimed must be proved from the lift/series, with the resulting zero identified as that Q₃ point, never counted downstream as a known rational zero. (No zero-point disk exists at t7/p=3.) Normalisation must be stated: coefficient valuations are proved, never inferred from series shape (`1 + z` warning). |

Consequences that travel with the restatement:

- Swarm96 §3's combined sentence ("at most one zero per disk,
  and the known point is that zero") holds as written only on
  `t7_inf/0p/0m`. On `t7_ram` the α₀-unit gate (`e=1, V=0`,
  `α_0 mod 3 ∈ {1,2}` still owed for that disk if that route is
  used) plus the restated c0 clause must be re-combined by the
  discharger into an explicit per-disk conclusion; importing
  the known-point conclusion for `t7_ram` is a reject.
- Swarm96 §4 acceptance line, disk order
  `[t7_inf, t7_0p, t7_0m, t7_ram]`, becomes (residues/`m_{0p}`
  from computation, labels verbatim):

  ```
  RESULT t7_fgl_discharge disks=4 gate=alpha0Unit e=1 V=0 horizon=1 finite_checks=0 alpha0_mod3=[t7_inf:?,t7_0p:?,t7_0m:?,t7_ram:?] c0_zero=[t7_inf,t7_0p,t7_0m] c0_ram=[t7_ram:?@9] m_D=[1,?,?,2] precision_exp=[2,?,?,2] labels=<verbatim-or-none> delta_paid=0
  EXIT:0
  ```

  with the printed assertion `m_D[1] = m_D[2]` (`m_{0m} = m_{0p}`,
  swarm97 §2) alongside it; `c0_ram` value is the computed
  normalised valuation at precision `3^2`, not a boolean.
- Same restatement shape applies to `t8_ram` and `c13_ram`
  (`mD = 2`, precision `3^2`, no known-point c0 clause) when
  their discharge specs are written; t8's `(1,±1)` disks keep
  the zero-point clause. This note does not write those specs.

## 4. Apply-time checklist (main agent, not this swarm)

1. Whole-repo grep for `InstancePackage` / `instance_gate`
   callers beyond `drafts/` + root `*.lean`; update any caller
   to `(t mD disk … e V kind)` in the same change.
2. Apply §2 patch; serialized Lean check of
   `drafts/FormalGroupLog.lean` (main agent only) must exit
   `EXIT:0`, no `sorry`; `#print axioms` on
   `ramified_precision`, `instance_gate`, `instance_extension`
   shows only `propext`/`Classical.choice`/`Quot.sound`.
   (Patch is dry-run-verified only; `deriving DecidableEq` and
   the `decide` proofs are expected core-Lean, unverified here.)
3. Mutation sanity: a ramified package attempted with `mD = 1`
   must fail at `hmD_ramified`; relabelling `t7_ram` as
   `.knownPoint` to evade it is an audit reject (centre/kind
   mismatch against swarm97 §2 table).
4. Fold §3 into swarm96's spec (or its successor) and fill
   `m_{0p}`/`m_{1p}` from the swarm97 §4 RESULT lines before any
   discharge attempt; update STATUS/plan/README/OBLIGATIONS/
   agents.md per repo rules if this lands as a material change.
5. No cap, R3, GRH/certify/iso, annihilator, Selmer or assembly
   claim is made or changed by this refactor.

## Friction footer

- Friction: `FormalGroupLog.lean` l.245 said `f_t(-1) = 3`;
  with `f_t = 4R_{2t} − 3` and `R_{2t}(-1) = 0` it is `−3`
  (agreeing with swarm97's `W² = −3`). The sign is exactly what
  makes `(−1,0)` not a rational point, so the wrong sign in-file
  plausibly fed swarm96's "known point" label. Smallest fix:
  the comment correction is folded into §2; any future
  `fAtMinusOne` definition must be `−3`-shaped, not copied from
  the old comment.
- Friction: the twelve Prop parameters stay abstract, so even
  after this refactor a `True`-instantiated `CantorOrder` at the
  right `mD` typechecks; `hmD_ramified` pins the number, not the
  statement. Smallest fix remains swarm96's: audit instantiations
  textually (its §4.5) until fields get concrete types.
- Friction: `DiskKind` records kind, not centre identity — two
  `.knownPoint` packages for the same disk would typecheck.
  Disk-id uniqueness stays an acceptance-line audit (§3 list),
  not a type guarantee. Smallest fix if it ever bites: index
  packages by a per-curve disk enum; not worth it pre-discharge.
- Friction: light scope (no Lean) means the patch is
  patch-verified, not elaboration-verified; §4.2 is a real gate,
  not a formality.
- Scope honoured: read only the files named in the header (plus
  a scoped caller grep); wrote only this file in the repo
  (`/tmp` scratch for the dry-run); no git/Lean/heavy/GHA/
  downloads/CAS; patch not applied.
