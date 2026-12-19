# Repo scan A — what remains to solve R1.H2 beyond the spectral tail

Read-only scan, 2026-12-18. No Lean checks run (serialized by main
agent). Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD
`792abeb`. Desk letters throughout: `x^2+x+1 = R_{2t}(y)`, `y` small
base, `x` large base. Curve `C_t` has genus `t-1`.

## 0. Shape of the repo

- 109 `.lean` files total (94 at root, 7 in `lab/`, rest in
  `submission/` + sign-lock dirs); 19 root `*_check*.lean` assembled
  check files with `.log` companions. README (1655 lines) claims 40
  H2 files LEAN-GREEN (Lean v4.34.1, standard axioms); "LEAN-GREEN"
  appears 107 times in README. `h2_plan.md` (267 lines) is **stale**
  (pre-`792abeb`: still lists frontier/mod-4 kills as queued);
  README §20–21 + audit are current.
- Tree: `lab/tree/R1.lean` (H1 Yuan / H2 open / H3 open, `main`),
  `lab/tree/R1.H2.R1.lean` (927 lines; leaves H1/H2 at lines 49–81),
  `lab/tree/R1.H2.R2.lean` (t=2 leaf H1, t≥3 leaf H2),
  `submission/` has 4 leaf files + MANIFEST.
- Credit convention: "Gemini (Google) Neon High — theorem guidance"
  in every submission (README header).

## 1. Exact remaining obligations after the spectral tail

Assumed from adapter (in progress, `h2_spectral_adapter.lean`):
`t ≤ 22` on `4∣y, y>2000, y%12∈{0,8}, t≥6`, `t ≤ 21` for
`log y ≥ 8.2`, conditional on `hg : Global Shape.Local` +
`AdapterInputs` (fields at adapter:305; discharged so far per file:
log_y, gain_finite, envelope, arch, active_y, three_X, other,
inactive_N, light_D — theorems at lines 486–1497; `primeSum_lower`
field at ~369–382 still the assembly obligation in-file).

Already closed before the tail (README §21 final map, LEAN-GREEN):
odd y / y≡4 mod 6 / prime powers (`h2_free_kills.lean`); **all
y≡2 mod 4, all t** (Z5-13, `h2_y_mod4_eq2_kill.lean`); **all
y ≤ 2000** (`h2_frontier_62_to_2000_rq.lean` 863/970 even bases +
Track B/pronic/square remainder); all Richaud–Degert
`y-1=m²+r, r∣4m`, square y, 75% of `3y+1=m²`, small-unit ladders
(T ≤ D²/49 half-period, T ≲ D⁶ sextic, conductor T_D ~ D^{f/2});
pronic `y=k(k+1)` all k **conditional on BHV** for ℓ≥15
(§3 below). t=2 closed (`h2_r2_h1.lean`).

### Remaining finite landscape (post-tail)

Branch A — `y ≡ 0 (mod 12)` (leaf H1 of R1.H2.R1, y≡0 mod 6):
`t ∈ {6,…,22}`, with t=22 only for `2000 < y ≤ ~3010` (audit §4;
adapter's rounded constants give t≤21 once log y ≥ 8.2, i.e.
y ≳ 3641 — slightly weaker). Per t, y unbounded above (except
t=22), 4∣y, y>2000, minus all closed families above.
- Prime t: **7, 11, 13, 17, 19** genuinely new (genera 6,10,12,16,18).
- Composite t: **6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22**.
  Composite t does **not** pull back: d∣t gives
  `R_{2d}(y) ∣ x²+x+1`, divisibility only (audit §7). Each needs
  its own argument (quotient curves / cyclotomic-factor
  divisibility + Eisenstein locks are the repo's tools, §2).

Branch B — `y ≡ 8 (mod 12)` (leaf H2, y≡2 mod 18, in fact
y≡20 mod 36; every divisor of t ≡1 mod 6): **t ∈ {7, 13, 19}**
only (genera 6, 12, 18), y unbounded, plus leaf constraints
(y≥20, y−1 nonsquare, Jacobi/residue conditions,
`lab/tree/R1.H2.R1.lean:68-81`).

Below the tail slice, still conditional (not touched by spectral):
- **Zone 3, t = 3, 4, 5** (all y): Chabauty–Coleman conditional on
  labelled Selmer/Coleman hypotheses (§3). Note t=3,4,5 with
  4∣y, y>2000 is *inside* neither tail (t≥6) nor closed set —
  these three curves must be finished for R1.H2 regardless.
- **Pronic ℓ≥15**: conditional on `BHVOddLehmerHyp` (published
  theorem, unformalized). Pronic y>2000, 4∣y (k≡0,3 mod 4),
  t∈6..22 intersects Branch A/B; BHV discharge or per-curve
  argument must cover it.
- **hg discharge**: adapter conclusion is conditional on
  `hg : Global Shape.Local` (upstream spectral inequality +
  localBridge). Until wired, t≤22 itself is conditional.
- Zone 4 effective-abc (`EffectiveABCReal/Quarter`) becomes
  **moot** if spectral tail lands (t≤22 ≪ tow₆ box); do not
  invest there. Zone carve (`h2_zone_carve.lean`: `zone_partition`,
  `ZoneKills` structure at :122, `Zone5Wall` at :78) will need
  re-carving around the tail bound for final assembly.

Also assembly debt: no single theorem yet joins {y≡2 mod 4 kill,
y≤2000 frontier, free kills, t=2, Zone 3 conditional, pronic BHV,
spectral tail, finite curves} into leaf H1/H2 of R1.H2.R1 or
R1.H2 itself. `h2_zones1_to_4_master.lean` joins Zones 1–4 only,
in the old zone numbering, conditional on labelled hyps.

## 2. Reusable infrastructure per curve

Fixed-t Chabauty (t=3,4,5 pattern, extendable in principle):
- Sieves GREEN: `c3_mod13_sieve.lean`, `c4_mod5_sieve.lean`,
  `c5_mod3_sieve.lean`; conditional closures
  `h2_n6_chabauty.lean` (`ChabautyHypotheses` :242,
  `no_repunit_six_solution`), `h2_n8_chabauty.lean`
  (`ChabautyHypothesesN8` :165). No t=5 closure file (sieve +
  `h2_architectureA_hypotheses.lean` only).
- Architecture A uniform machinery: `h2_ct_algebra.lean`,
  `h2_p2_trap_core.lean`, `ct_uniform_unit_selmer.lean`
  (square-closure, universal half-integer unit),
  `ct_padic2_chabauty_exact3.lean` (exact-3 F₂-disks, Newton
  tails), `ct_phi2_formal_group.lean`, `h2_architectureA_hypotheses.lean`
  (`ArchAHypotheses t` :27 — but its `chabauty_points` field is
  the conclusion itself; fields are placeholders, not inputs).
  Blocker A1 (README §8.4): uniform `dim Sel⁽²⁾ ≤ g−2`,
  `Cl(K_{2t})[2]` control. Per-curve (t=7,11,…,19) Selmer is
  finite computation, not uniform — Magma/Sage reconnaissance
  first (audit §7); repo has `lab/c4-audit/` as the t=4 template
  (Cantor orbits, h_K=1 via Minkowski, unit saturation).
- C₆ stress test (README §14.4): t=6 already analysed —
  dim unit Selmer = 3 = g−2, closure needs Sha[2]/4-descent.
  Warning that rank<genus may fail or be tight at composite t.

Divisibility / Eisenstein / local locks (composite t, branch A):
- `h2_eisenstein_inert_locks.lean` (Z5-11/12: inert p≡2 mod 3
  dividing y−1 or y), `h2_eisenstein_split_and_ternary.lean`
  (Z5-6/7 split primes, odd-trace ternary form, Legendre lock at
  p∣y), `h2_y_mod4_eq0_local_obstruction.lean` (why local
  congruences cannot finish 4∣y — local square at 8 and p∣y).
- Cyclotomic cuts for even t (README §20.2, computation only):
  y^{2^a}+1 ∣ x²+x+1 forces prime factors ≡1 mod 3·2^{a+1};
  kills ~60% of y≡0 mod 6 bases at t≡2 mod 4 / t≡4 mod 8.
  Not yet Lean; Zsigmondy/Cohn quartic descent are dead ends.
- Leaf pre-loaded constraints (Jacobi mod 17/13/7/19/241,
  cube split y=ab, a³∣x−y, b³∣x+y+1) in R1.H2.R1 leaves —
  free inputs for every curve in both branches.

Real-quadratic / Nagell engine (fixed-y, all t; kills families,
not curves): `h2_zone5_cuts_and_nagell.lean` (Z5-1/2, T1-6,
Nagell-box certifier), `h2_half_period_nagell.lean` (T1-15),
`h2_neg_norm_nagell.lean` (T1-12/13), `h2_conductor_descent.lean`
(T1-14), `h2_ok_cubic_small_unit.lean` (T1-9/10/11),
`h2_m2_add_five_complete.lean`, `h2_small_unit_and_squares.lean`,
`h2_dual_number_sign_lock.lean` (sign lock; Pell-class existence
+ Nagell representative NOT formalised, README §18.4),
`h2_real_quad_theory1.lean`, `h2_cm_biquad_theory2.lean`.
Useful to thin each curve's y-set; none bounds t.

Certificate machinery: Track B (`h2_trackB_engine/helpers/ruleB/
closed.lean`, `quad_ideal_bridge.lean`, `hensel_split_full.lean`,
`composite_helpers.lean` Rule A/B aligned kills,
`composite_certs.lean` per-base `base_N_impossible`,
generators `gen_h2_trackB_certs.py`, `gen_h2_frontier_2000.py`,
`gen_composite_certs.py`). Extending frontier beyond 2000 is
possible but density argument (README §21: ~0.70% survivors to
20000) says it never finishes alone.

Dead ends (do not repeat, README §11/§14/§20.3, h2_plan):
BGK Padé, two-place auxiliary polys, relative BHV (p∣h(O_y)),
multi-prime Baker sum, Laurent (ℓ=0), CRT/Jacobi thinning alone,
composite-t descent expecting degree drop, effective abc box.

## 3. Sorries / axioms / labelled hypotheses inventory

- **Actual `sorry`/`admit`/`native_decide`: none found** in any
  `.lean` (42 grep hits for "sorry" are all header comments
  asserting zero sorry; `h2_theory1_sign_and_sqbase.lean:3`
  records a patched former sorry). No `axiom` declarations.
  All conditionality is via labelled hypothesis structures:
- `h2_pronic_complete_bhv.lean:202` `BHVOddLehmerHyp` — BHV 2001
  Thm 1.4, ℓ≥15. Published; discharge = formalize or cite-import.
- `h2_n6_chabauty.lean:242` `ChabautyHypotheses` — disc, rank,
  selmer_dim=1, rank≤selmer, rational_points + chabauty
  conclusion field. `h2_n8_chabauty.lean:165`
  `ChabautyHypothesesN8` analogous. t=5: no structure, sieve only.
- `h2_architectureA_hypotheses.lean:27` `ArchAHypotheses` —
  placeholder Prop fields (`p2_trap`, `class_group_control`)
  + conclusion-as-field `chabauty_points`. Not usable as-is.
- `h2_abc_reduction.lean:38,45` `EffectiveABCReal/Quarter`;
  `h2_zones1_to_4_master.lean:34` `EffectiveABCThird`;
  `h2_witt_audit.lean:60` `WittAuditHypotheses`. (Moot post-tail.)
- `h2_zone_carve.lean:122` `ZoneKills` (5 fields incl. open
  `zone5 : Zone5Wall` :78) — assembly interface, fields to be
  discharged by named files; zone5 field is the wall itself.
- `bgk2.lean:138-210` `ModuleB/C/D/E`, `LowerBound` — BGK Padé
  interfaces, dead-end route. `qadic_aligned.lean:84`
  `QadicInterface`, `quad_ideal_bridge-skeleton.lean:253`
  `BridgeInterface` — superseded skeletons (bridge itself green).
- `h1_complete_jay.lean:169` `TrackCMain` — H1 side, not H2.
- Adapter: `AdapterInputs` (adapter:305) + `hg` hypothesis.
- Non-Lean certs pending: h_{K₈}=h_{K₁₀}=1 PARI/GP certification
  (README §12 cleanup), 19 surviving bases in [2002,5000]
  computation-only (README §21), truncated y=542/596 sign-lock
  rows (README §18.2 — do not rely).

## 4. Prioritized implementation plan

1. **Finish + wire spectral tail** (in flight): primeSum_lower,
   assembly, hg discharge via upstream
   `global_of_spectral @Spectral.inequality localBridge`.
   Dependency for everything below; converts wall to t≤22.
2. **Per-curve reconnaissance (computation, parallelizable)**:
   rank/2-Selmer bounds for C₇, C₁₁, C₁₃, C₁₇, C₁₉ (branch A
   primes) and C₇/C₁₃/C₁₉ branch-B twists/constraints, plus
   composite t=6,8,9,10,12,… quotient-curve factorisation.
   Decide per curve: Chabauty (rank<g), MW sieve, or
   divisibility+Eisenstein. Template: `lab/c4-audit/`.
   C₆ warning: expect some curves to need 4-descent/Sha.
3. **Zone 3 discharge t=3,4,5**: formalize Selmer+Coleman inputs
   behind `ChabautyHypotheses{,N8}` (class group/unit data is
   finite; Coleman is the Mathlib gap — consider labelled
   Coleman field with p-adic disk zero-count proved from
   ct_padic2_exact3 machinery), certify h_K=1, write t=5 file.
   Independent of tail; required for R1.H2 in all cases.
4. **Composite t via divisibility**: Lean-ify cyclotomic cuts
   (even t), R_{2d}(y)∣x²+x+1 + Eisenstein locks (Z5-6/7/11/12)
   + leaf Jacobi constraints; per composite t∈{6,8,9,10,12,14,
   15,16,18,20,21,22} either reduce to prime-curve data or
   Chabauty on quotient. t=22 only y≤~3010: frontier extension
   2000→3010 for 4∣y may close it computationally instead.
5. **BHV pronic**: either formalize/import BHV ℓ≥15 (hard,
   general Lehmer) or note pronic∩tail-slice is covered by
   per-curve work in 2/4 (pronic y, t∈6..22) — cheaper: make
   curve arguments not assume non-pronic. Decide early; affects
   curve proof design.
6. **Final assembly**: re-carve zones around tail bound
   (replace Zone5Wall with t∈6..22 finite list), join
   y≡2 mod 4 / y≤2000 / free kills / t=2 / Zone 3 / curves into
   R1.H2.R1 leaves H1+H2, then R1.H2; submission files +
   Gemini credit line. Keep minimal imports; serialize checks.

Risks: rank = genus on some C_t (Chabauty fails, need quadratic
Chabauty / descent); Coleman formalization gap; hg upstream
closure size. None of these block steps 1–3 reconnaissance.
