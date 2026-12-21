# Coleman Branch A — next steps

Date: 2026-12-19. Scope: this file only. No Lean check, git, or
heavy CAS by this agent; main agent serializes Lean and CAS.
Uncommitted until both walls finished (Jason). Focus: H2 only.
Companion: `drafts/coleman_true_ann_plan.md` (route/Ann theory),
`drafts/branchA_prime_choice_table.md` (disk counts),
`drafts/lts_coleman_p5_bridge.md` (p5 bridge finishing).

## 0. State: Selmer done, Coleman data not started on Branch A

Branch A slice `y ≡ 0 (mod 12)`, `C_t: W^2 = g_t(y) = 4R_{2t}(y)-3`,
`W = 2x+1`, genus `t-1`. All Selmer σ full rank, `cond1 = 1`,
kerDim under threshold `t-3` (RESULT logs
`drafts/pari_20261219_t*_selmer_fast*.log`):

| t | kerDim | thr t-3 | prime | disks to gate | provenance |
|---|--------|---------|-------|---------------|------------|
| 6  | 3  | 3  | 5 | 3: known (0,0),(0,-1) + ramified y≡1 | **unconditional** (bnfcertify=1), zero slack |
| 8  | 3  | 5  | 3 | 2 known only | **unconditional** (bnfcertify=1) |
| 9  | 4  | 6  | 5 | 6 | GRH; clgp order 2 in ambient |
| 10 | 2  | 7  | 3 | 2 known only | GRH |
| 11 | 4  | 8  | 3 | 2 known only | GRH |
| 12 | 7  | 9  | 5 | 2 known only (#C12(F5)=3) | GRH |
| 14 | 6  | 11 | 3 | 2 known only | GRH |
| 15 | 5  | 12 | 5 | 4 | GRH; norm-test audit owed |
| 16 | 3 (upper 5) | 13 | 3 | 2 known only | GRH; isoUsed=2 |
| 17 | 5 (upper 7) | 14 | 3 | 2 known only | GRH; isoUsed=2 |
| 18 | 11 | 15 | 5 | 4 (y≡0,1) | GRH; norm-test audit owed |

t19 reuses C19 (ker6, GRH, isoUsed=1); t20/t21 closed by
height+finite cert modulo wiring, t22 eliminated — no Coleman
slot for any of them (drop t21 from p5 bridge shapes).
Checked Lean bridges: Branch A p3 two-disk, p5 multi-disk,
exact-3 (EXIT:0 logs). **No Sage D0-log export exists yet for
any Branch A t** — Branch B Stage-1 rows `[1,0,…,0]`, A(2)=1
do not transfer. Nothing here is closure until a named row
gates every disk *and* Ann membership lands (Stoll cond2 or
finite-index log matrix, per true-Ann plan §1–§2).

## 1. Order of work

Coleman data (Sage log + gate check) is independent of Stoll
cond2 halving and can run first; membership is the long pole.
Cheapest/most-calibrating first, one heavy CAS job at a time:

1. **t8 p3 validator** (unconditional, 2 known disks, genus 7):
   first Branch A Sage D0-log export; validates model/basis/
   gate pipeline end-to-end with no GRH or iso caveat.
2. **t6 p5 validator** (unconditional, zero slack, 3 disks
   incl. ramified y≡1 centred at Hensel root r≡1 mod 5, not
   y=1): validates multi-disk + ramified-disk gate shape.
3. **t12 p5** (Exact-3-shaped, 2 known disks — cheapest gate
   structure in Branch A), then **t10, t11 p3** (small kerDim).
4. **t15 p5** (4 disks; backup p11 #C=3 only if p5 gate
   intersection empty — costs a p11 bridge), **t9 p5**
   (6 disks, most gates; clgp-2 ambient noted in export).
5. **t14 p3, t16/t17 p3** (quote kerDimUpper 5/7, iso rows
   omitted from Lean cert; replacement only for an exactness
   consumer), **t18 p5 last** (ker11, genus 17, y≡1 disks
   have Q5 points by Hensel with no rational centre — still
   need gates; no backup prime).

Stoll cond2 halving (p=2, disk y≡0 mod 4) runs in the true-Ann
plan order (C7 validation → C13 gate → C19 → Branch A by
kerDim); Branch A Coleman exports must not wait for it, but
row *promotion* to true-Ann must. Vacuity screen first: cond2
is genuine for every Branch A t (kerDim ≥ 2, rank σ > 1).

## 2. Per-t export contract (Sage, serialized CAS slot)

Every brief states: model/coordinate order, known-points
pointer ((0,0),(0,-1),∞ only — claimed points ship
substitution checks), Coleman prime and disk table with
`#C(F_p)` checksum (affine disks separated from ∞), centre/
parameter/row normalisation, exact tail factor per disk,
endpoint ramification type. Sage traps binding: scaled monic
model only, variable `'x'`, basis length 2g, differential
conversion factor recorded; `K(p)**int(...)`, never float
`p**negative`. Precision: prec 10 default, rerun +guard,
assert gate row unchanged; one long-lived process per
(t,p,prec).

Export per t (JSON + independent verifier, schema ships with
Lean consumer template before exporter runs):

- D0 log row, kernel basis of D0-orthogonal rows (holomorphic
  truncation; report A_full and A_hol, stop on disagreement),
- named primitive gate row candidate(s) with per-disk gate
  values (below), primitivity check,
- provenance: kerDim/kerDimUpper, GRH or unconditional,
  isoUsed, clgp, Selmer log pointer, Sage version/prec,
  basis factor.

## 3. Gates (corrected; j0 patterns never exported)

- **3∤t, p3, known disks:** α₀ a 3-adic unit, or finite
  Newton-polygon/unique-minimum check on integral
  `c_e = (1/e)Σ_{j<e} α_j a_{e-1-j}` with tail bound
  `v_p(c_e) ≥ -v_p(e)`. j0-only criterion is refuted at m=1
  (counterexample rows); lower α_j tie/beat the j0 term.
- **3∣t, p5 multi-disk:** one row must gate **all** unknown
  disks simultaneously. Check the intersection of per-disk
  gate conditions inside the D0 kernel *before* exporting a
  row; Stage-1-style existence per disk separately proves
  nothing. Known-disk gate α₀-unit; unknown disks v5(c0)=0
  (ramified t6 disk: its own parameter/tail factor).
- Jacobi `(8t-3/y-1)=+1` and cyclotomic coprimality are sieve
  thinning only (1/2 of coprime classes); never a gate.

Failure routing, pre-registered: gate intersection empty in
D0 kernel ⇒ (1) more rows if rank < kerDim via Stoll/parity,
(2) subdisk refinement at primary prime (mod 9/27 at p3 via
slice congruence; mod 25 at p5), (3) backup prime from table
(t10 p5 / t15 p11 Exact-3 first; p7 never primary, bad at
t16), (4) Route B generator search for that curve only.
Log the failing disk + row space dimension as evidence;
a gate failure prices the fallback, it does not stall queue.

## 4. Lean consumption

Bridges already checked; finishing items: drop t21 from p5
shapes, discharge p5 C3 `diskOf_spec` elementarily (mod-5
finite enumeration), fuse Stoll cond1/cond2 into the
`vanishes` field (S1a–S1c obligations, true-Ann plan §5) —
no standalone Jacobian vocabulary. Per-t instantiation only
with named row + per-disk gate + membership route +
provenance labels in the same claim; anything less is
Stage-1 and called Stage-1. Minimal Mathlib imports only;
checks serialized main-only; axioms standard in scratch;
LTS theory fields B1/B2/C1/C2 proved in-file or carried in
R3 leaf, never transcription-filled. Docs
(STATUS/plan/README/OBLIGATIONS/agents.md) updated same turn
as each RESULT/EXIT:0, one live status sheet max.

Acceptance per t: Sage export + verifier PASS (gate recomputed
from exported row, not GP/Sage booleans) + cond2 or Route B
membership + Lean instantiation EXIT:0. t8/t6 first as
unconditional calibration artifacts.

## Friction footer

- Friction: Branch A Coleman state was scattered across prime
  table, p5 bridge note, and true-Ann plan, with Selmer
  completion (t12–t18) and t6/t8 unconditionality landing
  after all three — each note alone schedules stale work
  (t21 slot, "Selmer owed", GRH labels on t6/t8).
  Rule: Coleman briefs state t, prime, disk count with
  #C(F_p) checksum, kerDim/upper + provenance, and gate type
  (α₀-unit / c_e polygon / multi-disk intersection) in the
  first paragraph; supersede in place when a RESULT changes
  any of them. Expected effect: no slot spent on closed or
  mislabelled curves.
- Friction: per-disk gate existence is easy to report and
  reads as progress, but multi-disk closure needs one row in
  the intersection — t9 (6 disks) is where this bites.
  Rule: p5 exports report intersection dimension inside the
  D0 kernel before any named row; empty intersection routes
  immediately per §3. Expected effect: gate failures price
  fallbacks early instead of after Lean instantiation.
