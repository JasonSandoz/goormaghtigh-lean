# Coleman true-annihilator assembly — plan

Date: 2026-12-19. Disjoint scope: this file only. No Lean
check, no git, no heavy CAS by author; main agent serializes
Lean and the CAS queue. Uncommitted until both walls finished
(Jason). Focus: closing H2 only.

## 0. What "true Ann" means, and what is already in hand

For curve `C_t : x^2+x = R_{2t}(y)`, `W = 2x+1`,
`W^2 = g_t(y) = 4R_{2t}(y)-3`, genus `g = t-1`, Coleman prime
`p` (below), the annihilator is

    Ann = { alpha in H^0(C_t, Omega^1) over Q_p :
            <alpha, log_Q D> = 0 for all D in J(Q) }

i.e. rows `alpha = sum_j a_j omega_j`, `omega_j = y^j dy/W`,
orthogonal to the whole p-adic log image of `J(Q)`, not just
to one known class. A **true-Ann gate row** is a primitive
integral row in Ann whose local series at every endgame disk
has a certified unique minimum (gate, §3), so
`F_alpha(P) != 0` for every endgame point `P`, while
`F_alpha(P) = 0` is forced for rational `P` by Ann membership.
That pair is exactly the `shape` + `vanishes` fields of
`GateCert3` (`drafts/gatecert3_lean_ready.md`) and their
Branch A analogues. Nothing closes until both fields carry
true-Ann provenance; a row name plus a gate number is not a
proof.

Already in hand (do not recompute):

- **Selmer / sigma, all curves.** Branch B kerDim
  C7 = 1 (unconditional, `bnfcertify = 1`), C13 = 2,
  C19 = 6 (GRH-conditional; C13 full and quotient certify
  both EXIT:124 at 3600 s, no rerun). Branch A kerDim
  t6 = 3, t8 = 3, t9 = 4 (clgp order 2), t10 = 2, t11 = 4,
  t12 = 7, t14 = 6, t15 = 5, t16 = 3, t17 = 5, t18 = 11,
  all GRH-conditional, all sigma full rank, `cond1 = 1`,
  `g0ok = 1`, all kerDim at or under the `t-3` threshold
  (t6 zero-slack: 3 = 3). RESULT lines:
  `drafts/pari_20261219_*_selmer_fast*.log`. t20/t21 Branch A
  are closed by height + finite certificate modulo assembly
  wiring and need no Ann row; t22 eliminated; t19 Branch A
  reuses the C19 field/Selmer state, no duplicate bnfinit.
- **Stage-1 D0-log rows, Branch B only.** Sage 10.10 prec 10:
  t7 kernel_dim 11, A_hol pass rows 6; t13 kernel_dim 23,
  A_hol pass 12; t19 kernel_dim 35, A_hol pass 18; exported
  gate row 0 holomorphic truncation `[1,0,...,0]`, `A(2) = 1`
  (`drafts/coleman_t{7,13,19}_p3_logD0_export.json`). These
  rows annihilate `log D0` for the one known class
  `D0 = [(0,0)-infty]`. **Necessary, not sufficient**: Ann is
  the intersection over all of `J(Q)`, and `dim Ann =
  g - rank J(Q)` with rank only bounded above by kerDim
  (plus parity/Sha caveats). Dimension counting alone never
  produces a gate row: a large subspace can lie inside the
  gate hyperplane (C7: 2 of 5 primitive D0-kernel basis rows
  already fail `A(2) != 0 mod 3`). Every curve needs an
  exhibited row plus a membership argument, per §1–§2.
- **Gate geometry.** Branch B p = 3 S-centred Newton gate
  (`A(2) != 0 mod 3` forces `v3(F_alpha(P)) = m = v3(W)`,
  exact valuation, nested survivor classes converge to `S`,
  no subdisk/MW-sieve staffing against them:
  `drafts/coleman_probe_reconcile.md`). Branch A disk tables
  and the corrected P0 gate (§3). Checked Lean bridges:
  p3, p5, Branch A p3, exact-3; GateCert3 extraction ready
  but unchecked, placeholder-free Stage-1 rows labelled.

## 1. Route A (preferred): Stoll bypass — D0 rows become true on the slice

Design: `drafts/stoll_bypass_design.md` (Stoll Thm 2.1,
`Gamma = <D0>`; torsion-Gamma form is provably inapplicable
because the endgame 2-adic class equals `sigma(d0)`).
If, per curve,

  (1) `ker sigma ⊆ <d0>` inside the (fake) Selmer group, and
  (2) `q(i(X)+Gamma) ∩ im sigma ⊆ {0, sigma(d0)}`
      (halving tree at p = 2, `X` = endgame 2-adic subdisk),

then every rational endgame point satisfies
`i(P) ∈ saturation(<D0>)`, so any row annihilating `log D0`
has `F_alpha(P) = 0`: the Stage-1 row is a true-Ann row
**for the slice**, with no MW generators, no finite-index
certificate, no saturation index. This is the only route
that consumes existing data without a generator search.

Status per condition:

- **Cond1: done everywhere** (`cond1 = 1` in every RESULT
  line above), subject to the two provenance caveats in §4
  (iso-completion rows; GRH ambient). Record per curve
  whether sigma is injective or `ker sigma = <d0>`; the
  RESULT line alone does not say which, and the Lean field
  needs the kernel basis, not the boolean.
- **Cond2: not yet computed for any curve.** This is the
  critical path. Implement halving once, validate on C7
  (cond2 automatic at s = 1; validates precision, constancy
  on `y ≡ 4 mod 8`, unique halves from `J(Q_2)[2] = 0` via
  total ramification at 2), then run C13 (first real gate,
  s = 2), then C19 (s = 6), then Branch A in kerDim order
  t10, t16, t6/t8, t9/t11, t15/t17, t14, t12, t18
  (cheapest halving / most slack first; t18 last, largest
  kerDim 11 and genus 17). Branch A disk: `y ≡ 0 mod 4`
  subdisk containing the slice (`y ≡ 0 mod 12`); same
  `mu_2 = sigma(d0)` computation, re-verify the G0 pairing
  cross-check per curve, do not template Branch B numbers.
- Precision discipline (from the design, binding): Mumford
  coefficients mod `2^N`, `N ≥ 2e + guard`, `e = 2t-1`,
  guard ≥ 10; rerun at `N+10`, assert Y unchanged; depth
  cap pre-registered (40) with FAIL reporting, never silent
  truncation; q-constancy on X either by Cor 3.2 bound
  recorded as labelled justification or by exported finite
  subdisk partition with Y the union. Export per curve:
  `stoll_q_export` JSON with t, disk congruence,
  representative(s), halving tree nodes (Mumford rows mod
  `2^N`, parent, pairing vector), Y bitvectors (length
  `2t+1`), `imSigmaBasis`, `pi2Gamma`, `cond2` recomputed
  by an independent verifier from Y + Sigma, provenance
  flags `HALVING-PRECISION-N`, `Q-CONSTANCY-COR3.2`,
  `J_Q2_2TORSION-ZERO`. Schema ships with the Lean consumer
  template before the exporter runs (standing rule).
- Failure routing, pre-registered: cond2 fails with a class
  in `im sigma \ {0, sigma(d0)}` ⇒ enlarge Gamma with any
  independent class found by Route B search whose delta-image
  helps, else bypass dead for that curve, log the offending
  Y class as evidence, route that curve to §2. Precision
  instability ⇒ raise N once, then log depth/nu and stop.
  Constancy partition explosion ⇒ log and route to §2.
  A cond2 failure is a measurement, not a stall: it prices
  Route B for exactly that curve.

## 2. Route B (fallback per curve): finite-index subgroup + log matrix

Only for curves where Route A fails, or where a disk gate
needs a row outside the D0 kernel (multi-disk Branch A,
§3). A finite-index subgroup `H ⊆ J(Q)` suffices; a full
MW basis is never required. Steps: Mumford divisor sieve
search for independent classes (designs:
`drafts/c13_generator_search_design.md`,
`drafts/c19_generator_search_design.md`; delta normalisation
`delta(D) = (-1)^d u(theta)`, `theta = 1/z`, calibrate
`u = y` reproducing d0 before trusting any hit); `s`
independent classes ⇒ rank = s and Sha[2] = 0 for that
curve, Ann = kernel of the `s × g` Sage log matrix, exhibit
gate row in the kernel and re-verify the gate on the
exhibited row (never inherit Stage-1 pass counts). Fewer
than s classes: Ann rows must annihilate found logs **and**
the argument must cover the missing rank — that is Route A
with enlarged Gamma, or parity/CT, not wishful dimension
counting. Parity routing must be recomputed from actual
kerDims before staffing (C13 s = 2, not the brief's 3;
C19 s = 6 ⇒ rank in {2,4,6} modulo Sha/divisibility terms;
CT matrix is identically zero by reciprocity, rank formula
`r = s - rho - dim(Sha[2] ∩ Sha_div)`; CT computation in
PARI is last resort, no Magma licence). Saturation: span
needs no index; orthogonality/lead claims need p-saturation
status stated (2-saturation free from Wall 1 at count = s,
3-saturation not). Generator search is staffed per failed
curve only, never as a blanket programme.

## 3. Disk gates per branch (row must pass every endgame disk)

- **Branch B, t ∈ {7,13,19}, p = 3:** single S-centred gate
  `A(2) != 0 mod 3`, `A` holomorphic truncation; report
  A_full and A_hol and stop on disagreement (2g vs g row
  convention collision). Stage-1 rows pass; after Route A/B
  membership is settled, re-verify gate on the final named
  row and export row + `A(2) mod 3` + primitivity. Per-t
  endgame residues differ (t7 y ≡ 2, t13 y ≡ 38, t19 y ≡ 47
  mod 81); do not template.
- **Branch A, 3 ∤ t (t8,10,11,14,16,17), p = 3:**
  two-disk shape; P0 disk gate is the **corrected** gate:
  `alpha_0` a p-adic unit, or finite Newton-polygon /
  unique-minimum check on integral coefficients
  `c_e = (1/e) sum_{j<e} alpha_j a_{e-1-j}` with tail bound
  `v_p(c_e) ≥ -v_p(e)`. The j0-only criterion is refuted
  (counterexample rows at m = 1); never export a j0 claim.
  Sage D0-log exports for Branch A do not exist yet: produce
  per t in Route A order, same prec/guard discipline, basis
  factor stated (unit factors are gate-invariant, record
  anyway), model/coordinate order/known-points pointer in
  every brief.
- **Branch A, 3 ∣ t (t6,9,12,15,18), p = 5 multi-disk:**
  surviving residues t6 y∈{0,1}, t9 {0,1,2}, t12 {0},
  t15 {0,2}, t18 {0,1} mod 5; affine disks 3/6/2/4/4.
  Corrections binding: t12's two disks are the known points
  (0,0),(0,-1), `#C12(F5) = 3`; t18 y≡1 disks contain Q5
  points by Hensel with no rational centre and still need
  gates; t6 y≡1 is ramified, centred at Hensel root
  r≡1 mod 5, not y=1. One row must gate **all** unknown
  disks simultaneously — check the intersection of per-disk
  gate conditions inside the D0 kernel (Route A) before
  assuming Stage-1-style existence; if empty, that curve
  routes to §2 or backup prime (t15 p = 11, `#C = 3`;
  p = 7 is fallback/MW-sieve auxiliary only, Branch B slice
  evaporates mod 7). Exact tail factor per disk, endpoint
  ramification type, centre/parameter/row normalisation in
  every export. Jacobi `(8t-3 / y-1) = +1` and cyclotomic
  coprimality are sieve thinning only (exactly 1/2 of
  coprime classes); they never substitute for a gate.
- **Small t (3,4,5) and pronic/closed-small** are assembly
  items outside this plan; no Ann row here closes them.

## 4. Provenance caveats that travel with every row

- **GRH.** Except C7, every Selmer/ambient computation is
  GRH-conditional (bnfinit default). Route A consumes the
  fake Selmer group and is robust to `ker psi ≠ 0` **only**
  in the direction exported-kernel ⊇ true Selmer (ambient
  exhaustive + local conditions necessary). GRH failure
  could shrink the ambient (missed units/classes), which is
  the dangerous direction; rows therefore carry
  `GRH-CONDITIONAL` until certify or an unconditional
  ambient argument lands. Never silently upgrade. C13
  certify is closed as a route (two EXIT:124); C19 quotient
  certify is unlikely by precedent and is not on this
  critical path.
- **Iso-completion rows.** C19 (1 row at v=2), t16 (2),
  t17 (2) used ALGEBRAIC-B2a iso-completion rows, not proved
  in `Im delta_v`. Those rows can shrink the exported kernel
  below the true Selmer group — exactly the direction that
  voids Route A's robustness. Before cond2 is trusted for
  C19/t16/t17, replace iso rows with true rows (quad-pair /
  div-poly families, global-rank acceptance, depUsed budget
  = the one reciprocity dependence) or supply the B2a
  justification; until then label those curves
  `ISO-ROW-OPEN` and do not quote cond1 as settled.
- **Norm-test / witness hygiene.** Local rows count only
  with named `Im delta_v` membership certificate,
  `(-1)^m` norm identity asserted, per-place norm test sets
  spanning `Q_v*/squares` (v=2 {-1,2,5}; odd v {least
  nonsquare unit, p} — fixed {-1,2,5} at odd places
  under-constrains). t15/t18 exporters were launched with
  some non-least-nonsquare norm tests; isoUsed = 0 and full
  spans make this likely harmless, but the verifier pass
  must confirm norm rows were not weakened before cond2
  consumes Sigma. JSON + independent verifier still owed
  for C13/C19 and all Branch A (currently log-only);
  verifier recomputes Sigma, kerSigma, cond1, cond2 from
  exported matrices, never trusts GP booleans. Empty-kernel
  JSON guard and cubic nonsquare family at f ≥ 6 are
  standing exporter rules.
- **Claimed points** ship substitution checks; `(2,90)` is
  not on C7 (8191 = R13(2), C7 needs 16383) — any consumer
  still citing it is stale.

## 5. Lean consumption shape (main agent, serialized)

Fuse Stoll into the Coleman field, do not create a
standalone Jacobian vocabulary: replace `vanishes`'s
justification with labelled field
`annihilator_vanishes_of_stoll` consuming finite cond1/cond2
checks (decide over Bool lists; Sigma ≤ 39×6 Branch B,
Branch A up to 37×11 at t18 — if decide is slow, F2KernelCert
projection identities for cond1, list membership for cond2)
plus Sage D0-log orthogonality (finite ortho_mod check
against the single D0 log row at stated precision, with
precision-to-exactness labelled). Obligation rows at
structure creation: S1a sigma identification (B2a), S1b
qSet ⊇ q(i(X)+Gamma) (halving + Cor 3.2), S1c Stoll Thm 2.1
application (published; Gamma = <D0>, saturation ⇒
vanishing), per-field, never vacuous. `shape` remains the
series layer (Wall 2 long pole) and is not discharged by
anything in this plan. Minimal Mathlib imports only, never
wholesale; GateCert3 extraction checked first, then C7
end-to-end (unconditional, s = 1) as the calibration
artifact, then C13, C19, Branch A in §1 order. LTS: theory
fields B1/B2/C1/C2 are blockers for a proof file — they are
proved in-file or carried in the R3 leaf statement, never
transcription-filled; R3 keeps H1–H4, no slot spent
re-cutting leaves for sub-slice progress.

## 6. Execution order and acceptance gates

1. Halving implementation + C7 validation (Y stable N→N+10,
   constancy representatives, depth finite). Gate: verifier
   recomputes cond2 from export; failure = fix code, no
   curve conclusions.
2. C13 cond2 (s = 2, first real gate). Pass ⇒ C13 true-Ann
   row = Stage-1 row, GRH-labelled. Fail ⇒ §2 pricing for
   C13 only, evidence logged.
3. Iso-row replacement for C19/t16/t17 (true rows or B2a),
   JSON + verifier for C13/C19/Branch A, norm-test audit
   t15/t18. Gate: verifier PASS with recomputed Sigma/cond1.
4. C19 cond2; Branch A Sage D0-log exports + cond2 in §1
   order, p3/p5 gates per §3, multi-disk intersection check
   before row export for 3 ∣ t.
5. Lean: GateCert3 check → C7 fused field end-to-end →
   per-curve instantiation in same order; docs
   (STATUS/plan/README/OBLIGATIONS/agents.md) updated same
   turn as each RESULT/EXIT:0, one live status sheet max.
6. Route B only where routed by a logged cond2/gate failure.

Acceptance for "true Ann done" per curve: named primitive
row + gate value per disk + membership route (Stoll
cond1/cond2 export + verifier PASS, or finite-index log
matrix) + provenance labels (GRH / ISO-ROW-OPEN / precision)
+ Lean field instantiated and checked EXIT:0 with standard
axioms in scratch. Anything less is Stage-1, and must be
called Stage-1.

## Friction footer

- Friction: Stage-1 D0 rows (`[1,0,...,0]`, A(2)=1) read as
  closure in two drafts; cond1 boolean quoted without kernel
  basis; iso-row curves' cond1 quoted as settled.
  Rule: every Ann claim states route (Stoll/generator),
  named row, per-disk gate, and provenance labels in the
  same sentence as the claim; booleans from RESULT lines are
  reports, never certificates — verifier-recomputed matrices
  are. Expected effect: no necessary-not-sufficient row is
  ever promoted by transcription.
- Friction: cond2 has been "next" since the Stoll design
  while Selmer exports accumulated; halving code does not
  exist yet, so the cheapest route is also the unbuilt one.
  Rule: implement/validate halving on C7 before any further
  Selmer-adjacent staffing; outlier curves (t18, C19) get
  the measured C13 halving cost in their brief before a
  queue slot. Expected effect: cond2 failures price Route B
  early instead of after assembly wiring.
