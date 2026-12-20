# Zone 3 audit — t ∈ {3,4,5} (2026-12-19, uncommitted)

Scope: status audit only. No Lean run, no git. STATUS.md is truth;
this file does not close anything.

## 0. Terminology collision (fix before citing "Zone 3")

"Zone 3" means two different things in-repo:

- **t-slice sense (this audit):** fixed t ∈ {3,4,5}, all y.
  `STATUS.md:14,42-43`, `plan.md:75-76`,
  `h2_spectral_bridge_full.lean:2855-2860` (`closed_small_t`),
  `h2_zones_readme.md:288`, `h2_zones1_to_4_master.lean:19,116-122`.
- **Free-kill sense:** `Zone3 y t` = odd y, y%3=1, y=c²+1, or prime
  power, all t. `h2_zone_carve.lean:27,64-67,127`;
  OBLIGATIONS row 55 (DISCHARGED-ELSEWHERE, statement-match risk).
  In that file t∈{2,3,4,5} is **Zone2** (`h2_zone_carve.lean:62,126`,
  OBLIGATIONS row 54).

Any citation of "Zone 3 closed/open" without the sense is ambiguous.
Recommendation: rename the t-slice to "small-t curves C3/C4/C5" in
STATUS/plan/bridge comments, keep `Zone3` for the carve definition.

## 1. Where the t-slice enters the assembly

- Bridge: `BridgeInputs.closed_small_t`
  (`h2_spectral_bridge_full.lean:2858-2860`): RawSol, y>2000, 4∣y,
  t≤5 → False. Comment `:2855-2857`: conditional, do not discharge
  silently. Dispatch use `:3013`. RawSol has t≥3, so this is exactly
  t∈{3,4,5} on the y>2000, 4∣y slice. OBLIGATIONS row 16 OPEN
  (its line refs `:2817-2820` are stale after the C19 insertion;
  current `:2855-2860`).
- Zones master: hypotheses `h_zone3_t3/t4/t5`
  (`h2_zones1_to_4_master.lean:120-122,160-162`), all y≥2,
  repunit y 6/8/10 → False. OBLIGATIONS row 59 OPEN. This form is
  stronger than the bridge slice (no y>2000 / 4∣y restriction).
- R3 leaf H4 (`reductions/…R1.H2.R3.lean:82-84`): t≤5 disjunct,
  2≤t, multiplied equation. Closing C3/C4/C5 for all y≥2 plus the
  t=2 leaf discharges that disjunct; closing only the bridge slice
  does not.
- STATUS: OPEN, Zone 3 labelled hypotheses remain (`STATUS.md:14`);
  plan item 5 (`plan.md:75-76`) after finite curves, before BHV
  decision. Wall assembly plan treats Zone 3 as outside the two
  walls unless Jason re-scopes (`drafts/wall_assembly_plan.md:355,395`).

## 2. Per-curve status

Curve C_t: x²+x = y+…+y^{2t-1}, genus t-1, descent field
K=Q[z]/(g_{2t}), g_{2t}=z^{2t-1}+4(z^{2t-2}+…+1).

### t=3 (n=6, genus 2) — conditional structure + sieve green

- `h2_n6_chabauty.lean:14-21`: rank J(C3)=1<2 claimed; three layers.
  Layer 1 finite certs (disc factorisation, #C3(Fp), #C3(Fp²),
  Jacobian orders 7,23,24,109, gcd=1 torsion consequence, local-kill
  data) `:24-44`. Layer 2 labelled `ChabautyHypotheses` `:253-283`:
  `discr_g` (=1430784), `rank_ge_one`, `selmer_dim_eq_one`
  (h_K=1, basis {1,z,z²,z³/2,z⁴/2}, units, ambient K(S,2)₁, local
  kills at 23,3,2), `rank_le_selmer`, `rational_points_on_curve`,
  `chabauty` (p=2 Exact-3 or p=5+MW sieve). Layer 3 conditional
  closure `:303-322`. Check log `h2_n6_chabauty_check2.log`:
  standard axioms only. OBLIGATIONS rows 30-35 all OPEN; no instance
  of the structure exists anywhere (OBLIGATIONS §4 preamble).
- `c3_mod13_sieve.lean`: ord₁₃(D0)=26, orbit curve points exactly
  (0,3),(0,10), 13-adic tail; green, standard axioms
  (`c3_mod13_sieve_check3.log`; `h2_zones_readme.md:296-302`).
  Note Jacobian-order table discrepancy: n6 file gives 7,23,24,109
  at p=2,5,7,11; zones readme `:300-301` says corrected orders
  7,35,120,133,208 at "audit primes" — different prime sets, but
  nobody has reconciled the two tables in one place. Flag.
- **Exhaustiveness gap in the structure:** `rational_points` is a
  supplied set; fields say supplied points lie on C3 and (via
  chabauty) the set ⊆ {(0,0),(0,-1)}, but no field says every
  rational point / putative solution lies in the set.
  `no_repunit_six_solution` (`:313-322`) therefore needs the extra
  membership hypothesis `hmem`. Instantiating the structure with a
  small set does not close n=6; instantiating with the set of all
  affine rational points makes `chabauty` carry the whole content.
  Same shape in n8 file. Any Wall-2 bridge must add the
  exhaustiveness field explicitly.

### t=4 (n=8, genus 3) — conditional structure + sieve green, h_K audit-proved on paper

- `h2_n8_chabauty.lean:10-17`: rank 1<3 claimed, p=5 one-prime
  Chabauty. Layer 1 `:26-41`: #C4(Fp)=3,4,5,10 (p=2,3,5,7),
  gcd(11,32)=1, bad-prime data at 23 and 282809. Jacobian orders
  11,32,106,490 externally verified, enter as labelled input
  (`:36-41`, field `:171-172`). Layer 2 `ChabautyHypothesesN8`
  `:169-199`: `jac_orders_eq`, `rank_ge_one`, `selmer_dim_eq_one`
  (h_{K8}=1 **pending bnfcertify**, analytic 1.0001 not a proof,
  `:178-184`), `rank_le_selmer`, `index_odd`,
  `rational_points_on_curve`, `chabauty` (Coleman direction
  (2,2,3) mod 5). Conditional closure `:219-230`; log
  `h2_n8_chabauty_check1.log` standard axioms. OBLIGATIONS rows
  36-42 OPEN.
- `c4_mod5_sieve.lean`: ord₅(D0)=53, orbit exactly {∞,(0,4),(0,1)},
  5-adic tail; green (`c4_mod5_sieve_check1.log`).
- Paper audit (`h2_zones_readme.md:315-352`, lab/c4-audit):
  d_{K8}=-2^6·23·282809, signature (1,3), maximality proved
  (127 cases), **h_{K8}=1 proved** via 49 prime ideals of norm ≤258
  with explicit generators, u3 found, saturation mod squares proved,
  Coleman values NOT independently verified, p=2 closure claim
  UNVERIFIED. So the Lean hypothesis "pending bnfcertify" is stale
  relative to the audit, but the audit proof is not in Lean and not
  a PARI certificate in-repo. Still open per readme `:352`: Selmer
  local kills for u3, S-unit norm-square cut, rank=1 in Lean,
  Coleman differential.

### t=5 (n=10, genus 4) — sieve only, no structure, claims unverified

- No `h2_n10_chabauty.lean`, no ChabautyHypothesesN10 anywhere
  (grep). Only `c5_mod3_sieve.lean:5-14`: D0 order 9, D3 order 36,
  32·D3=D0, cyclic subgroup order 36 in #J(C5)(F3)=144; orbit sieve
  + 3-adic tail green, standard axioms (`c5_mod3_sieve_check1.log`).
- Claims (`h2_zones_readme.md:354-371`): rank 2, 2-Selmer + p=3
  sieve on paper, "claimed sealed"; flag |⟨D0,D3⟩|=72 not 36
  (index 2, odd-index argument fails); p=3 seal UNVERIFIED
  (Coleman values over Q9, annihilator ω̄=(1+2u²+u³)du/2v);
  cleanup owed: certify h_{K10}=1 (bnfcertify), independent 3-adic
  integral. OBLIGATIONS has no t=5 rows at all — rows 30-42 cover
  t=3,4 only; t=5 enters only via rows 16/54/59. Per-field rows
  owed when a structure is created (agents.md rule).

## 3. BHV conditionality — separate, does not close Zone 3

- `BHVOddLehmerHyp` (`h2_pronic_complete_bhv.lean:208-215`):
  Bilu–Hanrot–Voutier 2001 Thm 1.4, ℓ≥15, labelled published
  hypothesis. Consumers `h2_pronic_complete_all_k` (`:219`) and
  QuadElt form (`:247`): pronic bases y=k(k+1), all k, all ℓ≥1,
  conditional on BHV. OBLIGATIONS row 24 OPEN-PUBLISHED;
  `plan.md:24-25,77` (BHV decision: formalize / circumvent per-curve
  / keep labelled); README `:118`.
- Intersection with Zone 3 is only the pronic-y slice of t∈{3,4,5},
  and even that is conditional and not wired into `closed_small_t`
  or `h_zone3_t3/t4/t5`. BHV is not a Zone-3 discharge route; do
  not cite pronic closure as small-t progress. Conversely closing
  C3/C4/C5 does not touch BHV (pronic bases at t≥6, and the 19
  closed_small_52 pronic bases, remain BHV-conditional per row 24).

## 4. Light field data (sympy 1.12, this audit, reproducible)

g_{2t} degree 2t-1; disc exact + factorint; irreducibility over Q
(factor_list); real roots numeric (labelled numeric, not certified);
#C_t(Fp) by brute force, affine + ∞.

| t | deg/genus | disc(g) factorisation | sig | #C(F2,F3,F5,F7,F11,F13) |
|---|-----------|------------------------|-----|--------------------------|
| 3 | 5 / 2 | 2^8·3^5·23 = 1430784 | (1,2) | 3,5,7,14,13,16 |
| 4 | 7 / 3 | -2^12·23·282809 | (1,3) | 3,4,5,10,14,18 |
| 5 | 9 / 4 | 2^16·16739804569 | (1,4) | 3,6,5,11,5,13 |

- All three g irreducible over Q; g(-3)=1, g(-1)=3, g(0)=4 each
  (norms N(-3-z)=1 unit, N(-1-z)=3, N(z)=-4 pattern).
- t=3 disc matches `h2_n6_chabauty.lean:255` field value exactly —
  the `discr_g` obligation is a Sylvester-determinant computation,
  now cross-checked by sympy; still needs Lean-side certificate.
- t=4 disc matches zones readme d_{K8} up to index 8
  (disc(g)/64 = -2^6·23·282809). t=5: single odd ramified prime
  16739804569 (factorint prime); predicted index 16 gives
  d_K = 2^8·16739804569 — prediction from the square-closure
  pattern, NOT verified maximality.
- #C_t(F2)=3 for all t, consistent with Exact-3 at p=2
  (`ct_padic2_chabauty_exact3.lean`, per wall2 design draft).

## 5. Pipeline applicability (Walls 1+2 machinery)

- **Wall 1 / PARI:** degrees 5,7,9 vs C7/C13/C19 degrees 13,25,37.
  bnfinit+bnfcertify should be seconds-scale here (C7 deg-13
  certified in 3.8s this session; smaller discs: |disc| ≤ 1.1e15).
  This directly discharges the h_K=1 inputs for t=3,4,5 as
  certificates (not Lean proofs — labelled external data with
  provenance, per agents.md). Not run in this audit: main agent has
  C19 bnfinit running, one heavy CAS job at a time. Cheapest next
  computation in the whole Zone-3 file.
- **Exact-3 threshold:** selmerDim ≤ t-3 gives 0,1,2 for t=3,4,5.
  Claimed selmer dims 1,1,2(rank): t=4 and t=5 sit exactly at
  threshold (no slack — any ker ψ / Sha[2] contribution breaks
  p=2 Exact-3); **t=3 fails threshold** (rank 1 > 0), so p=2
  Exact-3 cannot close C3 — it needs the odd-p route (p=13 sieve
  already green, or p=5+MW sieve per n6 file `:278-281`). The
  general-t cert draft (t∈{7,13,19}) does not cover Zone 3 and
  must not be specialised down without this check.
- **Wall 2 bridge:** Coleman/Selmer certificate bridge designed for
  Branch B applies in shape, but Zone 3 needs the odd-p sieve
  variant (orbit + tail already green for all three t) plus the
  exhaustiveness field noted in §2. F2KernelCert applies to the
  local-kill matrices once imported.
- **Fake-Selmer normalisation:** same N0-N6 pinning owed; at these
  degrees the full true Selmer is computable, so Zone 3 is a good
  second calibration case after C7 — fake vs true can be compared
  exactly, including whether dim Sel = rank (Sha[2]=0) at t=4,5
  where there is no slack.

## 6. What closes Zone 3 (checklist)

Per t ∈ {3,4,5}, all-y form (`h_zone3_t*`), then bridge/R3 wiring:

1. Field certificate: integral basis, index, d_K, h_K=1 via
   PARI bnfcertify (provenance-logged) — replaces analytic/audit
   claims at t=4,5 and the h_K part of row 32/38.
2. Units + saturation + S-unit ambient + local kills as explicit
   F2 matrices; kernel certificate (F2KernelCert shape) proving
   selmerDim = 1,1,2 resp. — or a larger value, which at t=4,5
   kills the p=2 route and forces odd-p.
3. Rank lower bound: D0 (and D3 at t=5) non-torsion via Jacobian
   orders / torsion triviality, with reduction-injectivity bridge
   labelled; reconcile t=3 Jacobian-order tables first.
4. `rank ≤ selmerDim` bridge (Wall 2, labelled until formalised).
5. Coleman/sieve bridge: t=3 p=13 (orbit green), t=4 p=5
   (orbit green, Coleman direction (2,2,3) to certify), t=5 p=3
   (orbit green, index-72 flag + seal to verify). Each needs
   reduction-image + annihilator fields tied to the green sieve,
   plus exhaustiveness of rational points.
6. t=5 structure file created with per-field OBLIGATIONS rows.
7. Wiring: instantiate structures → `h_zone3_t3/t4/t5` →
   `closed_small_t` slice + R3 H4 t≤5 disjunct (with t=2 leaf),
   statement-matching repunit forms. Serialized Lean check +
   axiom scratch by main agent only.

Until 1-7: Zone 3 (t-slice) is OPEN conditional; BHV remains a
separate labelled hypothesis; nothing here is proved/green beyond
the finite layers and sieves cited with logs.

## Friction footer

- Slowed by: "Zone 3" terminology collision (carve vs t-slice)
  forcing a disambiguation pass; stale line refs in OBLIGATIONS
  row 16 after C19 insertion; t=5 having no structure/rows to audit
  against; unreconciled t=3 Jacobian-order tables.
- Guessed: t=5 index/d_K prediction (labelled), signatures from
  numeric roots (labelled), PARI runtime extrapolation from C7.
- Rule that would help: one name per zone/slice across STATUS,
  plan, bridge, and carve files — briefs citing a zone must give
  the defining file:line, not just the zone number.
