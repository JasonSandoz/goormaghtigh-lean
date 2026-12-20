# Obligations rows — draft for OBLIGATIONS.md

Swarm research draft, 2026-12-19, repo head `1c3418e`. No Lean run by
this agent. Main agent owns integration into `OBLIGATIONS.md`
(agents.md: shared files are main-agent owned).

## Scope and method

Extracted by grep over all non-`_check` `.lean` files plus
`drafts/*.lean.txt` / `drafts/lefttosolve/*.txt` for: every
`structure` whose fields are labelled hypotheses, every named
`def … : Prop` consumed as a hypothesis, and named conditional
theorem arguments that are not ordinary premises. Ordinary theorem
premises (parity, bounds, primality, equation hypotheses) are not
obligations and are excluded. Data structures that are not
hypotheses are listed in §9 so the extraction is auditable.
`_check.lean` concatenations duplicate their sources and are not
counted again. The four spectral copies
(`h2_spectral_adapter.lean`, `h2_spectral_adapter_v2.lean`,
`h2_spectral_bridge_full.lean`, `h2_spectral_hg_full.lean`) carry
identical `AdapterInputs` fields; one grouped row covers all copies.

Status vocabulary: DISCHARGED (proof + check log on this branch),
DISCHARGED-ELSEWHERE (proved in repo, statement-matching/wiring into
the consuming structure still owed), OPEN, OPEN-PUBLISHED (published
theorem, unformalized), VACUOUS (field type is `Prop`/`True`, so it
assumes nothing — must be restated before it can be discharged),
DRAFT (unchecked file), SUPERSEDED (route replaced; row kept so the
conditionality is not silently dropped).

Owner = suggested owner role for the main agent to assign; no owner
is recorded in the repo for any row below.

## 1. Spectral tail: AdapterInputs + hg (grouped, discharged)

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 1 | `AdapterInputs.active_y` (`h2_spectral_adapter.lean:310`) | formalization | `active_y_of_sol` (`h2_spectral_adapter.lean:911`) | spectral | DISCHARGED — `h2_spectral_adapter_check.log`, standard axioms |
| 2 | `AdapterInputs.inactive_N` (`:319`) | formalization | `inactive_N_of_sol` (`:1307`) | spectral | DISCHARGED — same log |
| 3 | `AdapterInputs.light_D` (`:327`) | formalization | `light_D_of_sol` (`:1497`) | spectral | DISCHARGED — same log |
| 4 | `AdapterInputs.three_X` (`:335`) | formalization | `three_X_of_sol` (`:1216`) | spectral | DISCHARGED — same log |
| 5 | `AdapterInputs.other` (`:343`) | formalization | `other_of_sol` (`:1241`) | spectral | DISCHARGED — same log |
| 6 | `AdapterInputs.arch` (`:352`) | formalization | `arch_of_sol` (`:665`) | spectral | DISCHARGED — same log |
| 7 | `AdapterInputs.envelope` (`:361`) | formalization | `envelope_of_sol` (`:544`) | spectral | DISCHARGED — same log |
| 8 | `AdapterInputs.gain_finite` (`:369`) | formalization | `gain_finite_of_sol` (`:505`) | spectral | DISCHARGED — same log |
| 9 | `AdapterInputs.primeSum_lower` (`:375`) | formalization | `primeSum_lower_of_sol` (`:2579`) | spectral | DISCHARGED — same log |
| 10 | `AdapterInputs.log_y` (`:382`) | formalization | `log_y_of_sol` (`:486`) | spectral | DISCHARGED — same log |
| 11 | `AdapterInputs` assembly (all copies) | formalization | `adapter_inputs_of_sol` (`h2_spectral_adapter.lean:2683`, hg copy `:2686`) | spectral | DISCHARGED — `adapter_inputs_of_sol` standard axioms in both spectral logs |
| 12 | `hg : Global Shape.Local` (theorem argument, `h2_spectral_adapter.lean:407,463,473,2697,2705,2713`; `BridgeInputs.hg`, `h2_spectral_bridge_full.lean:2809`) | formalization (external library) | `hg_proved` (`h2_spectral_hg_full.lean:2750`) via `global_of_spectral @Spectral.inequality localBridge`, openai/math `d8a83e95f278`, 798-module closure | spectral | DISCHARGED in hg copy — `h2_spectral_hg_check.log` EXIT:0, `hg_proved`/`t_le_22_unconditional`/`t_le_21_unconditional` standard axioms; STATUS.md overnight update. Still a hypothesis argument in adapter/v2/bridge copies — wiring `hg_proved` into those copies owed |

## 2. BridgeInputs (`h2_spectral_bridge_full.lean:2805`, bridge section is DRAFT v2 header at `:2745`)

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 13 | `BridgeInputs.hg` (`:2809`) | formalization | row 12, `hg_proved` | spectral | DISCHARGED-ELSEWHERE — not wired into bridge copy |
| 14 | `BridgeInputs.closed_small` (`:2813`, `y ≤ 2000 → False`) | formalization | frontier files `h2_frontier_62_to_2000_rq.lean` + small-base certs; README/STATUS claim all `y ≤ 2000` closed | finite-curves | DISCHARGED-ELSEWHERE — RawSol-form statement match owed (`:2810-2812` says so) |
| 15 | `BridgeInputs.closed_mod4` (`:2816`, `y % 4 = 2 → False`) | formalization | `h2_y_mod4_eq2_impossible` (`h2_y_mod4_eq2_kill.lean:1938`) | finite-curves | DISCHARGED-ELSEWHERE — statement match owed |
| 16 | `BridgeInputs.closed_small_t` (`:2820`, `y > 2000`, `4 ∣ y`, `t ≤ 5`) | hypothesis (Chabauty/Coleman) | Zone 3 / `t ∈ {3,4,5}` closures: rows 30–44, 63–65 | finite-curves | OPEN — conditional, do not discharge silently (`:2817-2819`) |
| 17 | `BridgeInputs.prime_factor` (`:2826`) | formalization | proved in `lab/tree/R1.H2.R1.lean` reduction; restate in RawSol form | bridge | DISCHARGED-ELSEWHERE — restatement owed |
| 18 | `BridgeInputs.exists_prime_two_mod_three` (`:2831`) | formalization | elementary residue-product argument; prove at integration (`:2828-2830`) | bridge | OPEN (elementary, unwired) |
| 19 | `BridgeInputs.curve_A` (`:2837`, `y % 12 = 0`, `6 ≤ t ≤ 22`) | hypothesis (finite curves) | per-curve: `t = 22` done (`h2_t22_finite.lean:110`, STATUS log `drafts/check_logs_overnight/t22v2.log`); `t ∈ {6..21}` via rows 45–52 | finite-curves | OPEN for `t ∈ {6..21}`; `t = 22` slice DISCHARGED-ELSEWHERE |
| 20 | `BridgeInputs.curve_B` (`:2841`, `y % 12 = 8`, `log y ≥ 8.2`, `t ∈ {7,13,19}`) | hypothesis (finite curves) | `CurveHypotheses 7/13/19`, rows 45–52; Wall 1 + Wall 2 | finite-curves | OPEN |
| 21 | `BridgeInputs.curve_B_small` (`:2848`, `log y < 8.2`, `7 ≤ t ≤ 22`, `t % 6 = 1`) | computation | frontier computation extended to `y ≲ 3641`, or sharper tail + row 20 (`:2844-2847`) | finite-curves | OPEN |
| 22 | Bridge glue: `Goormaghtigh.repunit` equation → `RawSol.heq`; `RawSol.hy_even` (`:2794`) | formalization | geometric-sum identity + parity argument at leaf interface (`:2769-2785`) | bridge | OPEN (glue owed; parity proved in reductions) |
| 23 | Bridge dispatch extra hypothesis `ht6 : y % 12 = 8 → t % 6 = 1` (`no_rawSol`, `:2963`) | formalization | leaf H2 divisor condition, rows 83, 52 | bridge | OPEN — not derivable from `RawSol` alone (`:2957-2962`) |

## 3. BHV and abc hypotheses

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 24 | `BHVOddLehmerHyp.odd_ne_pm_one` (`h2_pronic_complete_bhv.lean:208-209`, Bilu–Hanrot–Voutier 2001 Thm 1.4, `ℓ ≥ 15`) | hypothesis (published) | formalize BHV, or circumvent per-curve; consumers `h2_pronic_complete_all_k` (`:219`), `h2_pronic_quadElt_complete_all_k` (`:247`); also blocks 19 pronic bases in `h2_closed_small_52.lean:21` | pronic | OPEN-PUBLISHED — pronic closure conditional on this row; check logs `h2_pronic_complete_bhv_check*.log` verify only the conditional implication |
| 25 | `EffectiveABCReal` (`h2_abc_reduction.lean:49`, OpenAI abc manuscript Theorem A) | hypothesis (external manuscript) | formalize Theorem A or drop route (spectral tail supersedes Zone 4) | abc | OPEN — unformalized external statement; consumers `:237`, `h2_zones1_to_4_master.lean:123,163` |
| 26 | `EffectiveABCQuarter` (`h2_abc_reduction.lean:56`) | hypothesis | derived from row 25 by `effectiveABC_quarter_of_real` (`:61`); consumed at `:178` | abc | OPEN — bridge DISCHARGED, hypothesis itself open |
| 27 | `EffectiveABCThird` (`h2_zones1_to_4_master.lean:37`) | hypothesis | derived from row 25 by `effectiveABC_third_of_real` (`:41`); consumed at `:58` | abc | OPEN — bridge DISCHARGED, hypothesis itself open |
| 28 | `AbcReal` (`abc2.lean:139`, duplicate `abc-nat1.lean:137`) | hypothesis (conjectural) | none known; standard abc | abc | OPEN — consumers `abc2.lean:1009` |
| 29 | `AbcNat q`, esp. `AbcNat 20` (`abc2.lean:131`, duplicate `abc-nat1.lean:129`) | hypothesis (conjectural) | derived from row 28 by `abcNat_of_abcReal` (`abc2.lean:150`); consumed `abc2.lean:549,772,966` | abc | OPEN — bridge DISCHARGED, hypothesis itself open |

## 4. Chabauty hypothesis structures (Zone 3, t = 3 and t = 4)

No instance of either structure is constructed anywhere in the repo
(grep: only consumers). Data fields (`rank`, `selmer_dim`,
`rational_points`, `jac_orders`, `index`) are supplied values, not
proofs; the substantive content is in the equality/bound/conclusion
fields. Both files state Mathlib has no Jacobian/2-descent/Selmer/
Coleman (`h2_n6_chabauty.lean:245-250`, `h2_n8_chabauty.lean:166`).

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 30 | `ChabautyHypotheses.discr_g` (`h2_n6_chabauty.lean:255`, discr = 1430784) | computation | Sylvester determinant certificate / `Polynomial.discr` computation; factorisation already verified in-file (`:108`) | finite-curves | OPEN |
| 31 | `ChabautyHypotheses.rank_ge_one` (`:262`, with `rank` `:259`) | hypothesis (descent) | `D₀` non-torsion via torsion triviality + reduction injectivity | finite-curves | OPEN |
| 32 | `ChabautyHypotheses.selmer_dim_eq_one` (`:270`, with `selmer_dim` `:269`) | computation (2-Selmer) | exact 2-Selmer: `h_K = 1`, integral basis, units, ambient `K(S,2)₁`, local kills (`:264-269`); finite data in layer 1d | finite-curves | OPEN |
| 33 | `ChabautyHypotheses.rank_le_selmer` (`:272`) | formalization (descent theory) | 2-descent exact sequence in Lean (no Mathlib API) | finite-curves | OPEN |
| 34 | `ChabautyHypotheses.rational_points_on_curve` (`:276`, with `rational_points` `:274`) | computation | supply explicit point set and verify on curve | finite-curves | OPEN (data supply) |
| 35 | `ChabautyHypotheses.chabauty` (`:282`) | hypothesis (Coleman) | Chabauty–Coleman at `p = 2` Exact-3 or `p = 5` + MW sieve (`:278-281`) | finite-curves | OPEN — Wall 2 |
| 36 | `ChabautyHypothesesN8.jac_orders_eq` (`h2_n8_chabauty.lean:172`, with `jac_orders` `:171`) | computation | Jacobian orders `#J(C₄)(𝔽_p) = 11, 32, 106, 490` certificate (`:169-170`) | finite-curves | OPEN (externally verified values, no Lean cert) |
| 37 | `ChabautyHypothesesN8.rank_ge_one` (`:175`, with `rank` `:174`) | hypothesis (descent) | as row 31 | finite-curves | OPEN |
| 38 | `ChabautyHypothesesN8.selmer_dim_eq_one` (`:185`, with `selmer_dim` `:184`) | computation (2-Selmer) | `h_{K₈} = 1` pending `bnfcertify` (analytic 1.0001 is not a proof, `:178-179`), basis/units/saturation/local kills (`:177-184`) | finite-curves | OPEN |
| 39 | `ChabautyHypothesesN8.rank_le_selmer` (`:186`) | formalization (descent theory) | as row 33 | finite-curves | OPEN |
| 40 | `ChabautyHypothesesN8.index_odd` (`:189`, with `index` `:188`) | hypothesis (descent) | odd index from `dim Sel⁽²⁾ = 1` (row 38) | finite-curves | OPEN |
| 41 | `ChabautyHypothesesN8.rational_points_on_curve` (`:196`, with `rational_points` `:195`) | computation | as row 34; reduction orbit in `c4_mod5_sieve.lean` (`:190-194`) | finite-curves | OPEN (data supply) |
| 42 | `ChabautyHypothesesN8.chabauty` (`:198`) | hypothesis (Coleman) | Coleman direction `(2,2,3) mod 5` packaged conclusion (`:190-194`) | finite-curves | OPEN — Wall 2 |
| 43 | `ArchAHypotheses.genus_eq` (`h2_architectureA_hypotheses.lean:30`) | formalization | `rfl` | finite-curves | DISCHARGED-trivial (definition-level, `:29`) |
| 44 | `ArchAHypotheses.p2_trap` (`:32`) and `.class_group_control` (`:40`) | hypothesis | restate as actual propositions first — fields have type `Prop`, so supplying any proposition (e.g. `True`) satisfies them and assumes nothing | finite-curves | VACUOUS — ill-posed as written; underlying p=2 trap / class-group content OPEN (cf. `h2_p2_trap_core.lean:18-19`) |
| 45 | `ArchAHypotheses.selmer_dim_eq` (`:35`, with `selmer_dim` `:34`: `= τ(2t-1) - 1`) | hypothesis (conjectural prior) | per-curve exact 2-Selmer (rows 47–50); cyclotomic prior is conjectural (`drafts/finite_curves_skeleton.lean.txt:59-60`) | finite-curves | OPEN |
| 46 | `ArchAHypotheses.rank_le_selmer` (`:38`, with `rank` `:37`) and `.chabauty_points` (`:42`) | formalization / hypothesis (Coleman) | as rows 33, 35; consumer `no_solution_of_hypotheses` (`:47`) uses only `chabauty_points` | finite-curves | OPEN |

## 5. Finite-curve skeleton (DRAFT, unchecked: `drafts/finite_curves_skeleton.lean.txt:1`)

`CurveHypotheses t` (`:66`) is needed for branch A `t ∈ {6..21}`
(`no_branchA_sol`, `:113-115`; `t = 22` is a finite-range cert, row
19) and branch B `t ∈ {7,13,19}` (`no_branchB_sol`, `:127-129`).
Each row below is per-`t`; no instance exists for any `t`.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 47 | `CurveHypotheses.rank_ge_one` (`:72`, with `rank` `:68`) | hypothesis (descent) | `D₀` non-torsion via Jacobian orders at good primes (`:69-71`) | finite-curves | OPEN per t |
| 48 | `CurveHypotheses.selmer_dim_le` (`:81`, with `selmer_dim` `:77`: `≤ t - 3`) | computation (2-Selmer) | exact 2-Selmer in `K_{2t}`: `Cl(K_{2t})[2]` (Wall 1: `ker ψ = 0`), units mod squares, bad-prime kills, p=2 trap (`:73-80`); uniform bound gives only `≤ t - 2` | finite-curves | OPEN per t — Wall 1 for C13/C19 |
| 49 | `CurveHypotheses.rank_le_selmer` (`:83`) | formalization (descent theory) | as row 33 | finite-curves | OPEN per t |
| 50 | `CurveHypotheses.chabauty` (`:89`) | hypothesis (Coleman) | Exact-3 p=2 multi-differential Chabauty (algebraic cores in `ct_padic2_chabauty_exact3.lean`, `ct_phi2_formal_group.lean`, `ct_uniform_unit_selmer.lean`) or odd-p + MW sieve (`:84-88`) | finite-curves | OPEN per t — Wall 2 |
| 51 | `BranchBDivisors.dvd_mod6` (`:105`, structure `:103`) | formalization | leaf H2 divisor condition (`lab/tree/R1.H2.R1.lean:84-88` hypotheses) | bridge | DISCHARGED-ELSEWHERE as leaf hypothesis; wiring owed |
| 52 | Skeleton dispatch arithmetic `no_branchB_sol` (`:127-142`), `no_curve_sol` (`:97`), `no_branchA_sol` (`:113`) | formalization | integrate skeleton into a checked file; `interval_cases` dispatch unverified (`:133-142`) | finite-curves | DRAFT — no Lean run (`:1`) |

## 6. Zone carve (`h2_zone_carve.lean`) and zones master

`ZoneKills` (`h2_zone_carve.lean:124`) is never instantiated in-repo.
Zone definitions: `Zone1` `:59`, `Zone2` `:62`, `Zone3` `:65`,
`Zone4` `:70`, `Zone5` `:76`, `Zone5Wall` `:82` (definitions, not
hypotheses; partition theorem `:91` is unconditional).

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 53 | `ZoneKills.zone1` (`:125`, `y ≤ 60`) | formalization | Track B certs `h2_trackB_closed.lean`; subsumed by `y ≤ 2000` closure (row 14) | zones | DISCHARGED-ELSEWHERE — instance/statement match owed; header (`:19-21`) predates frontier closure |
| 54 | `ZoneKills.zone2` (`:126`, `t ∈ {2,3,4,5}`) | hypothesis (Chabauty) | `t = 2`: `h2_r2_h1.lean` (row 82); `t = 3,4,5`: rows 30–42 + `c3/c4/c5` sieves (`:22-26`) | zones | OPEN for `t ∈ {3,4,5}`; `t = 2` DISCHARGED-ELSEWHERE |
| 55 | `ZoneKills.zone3` (`:127`; Zone3 = odd `y`, `y % 3 = 1`, `y = c²+1`, or prime power, `:65-67`) | formalization | `h2_free_aligned.lean` / `h2_free_kills.lean` (`:27-29`) | zones | DISCHARGED-ELSEWHERE with statement-match risk: header route lists square-`y` family, definition says `y = c^2 + 1` — verify these coincide before closing |
| 56 | `ZoneKills.zone4` (`:128`) | hypothesis | effective abc, rows 25–27 (`:30-33`) | zones | OPEN, SUPERSEDED as route by spectral tail (rows 1–12) |
| 57 | `ZoneKills.zone5` / `Zone5Wall` (`:130`, `:82`) | hypothesis | spectral tail + finite curves (rows 19–21, 47–50) | zones | OPEN as stated; decomposition into rows 19–21 is the current route |
| 58 | `h2_zones1_to_4_master` argument `h_zone1_t2` (`h2_zones1_to_4_master.lean:119,159`) | formalization | `h2_r2_h1.lean` | zones | DISCHARGED-ELSEWHERE — argument not supplied in-repo |
| 59 | Same, `h_zone3_t3/t4/t5` (`:120-122,160-162`) | hypothesis (Chabauty) | rows 30–42 | zones | OPEN |
| 60 | Same, `h_zone4_abc : EffectiveABCReal` (`:123,163`) | hypothesis | row 25 | zones | OPEN, SUPERSEDED route |
| 61 | Same, `hrep_eq` repunit-definition equality (`:124,164`) | formalization | definitional unfolding glue | zones | OPEN (glue owed) |
| 62 | `WittAuditHypotheses` fields `s2_nullity_cap` (`h2_witt_audit.lean:62`), `gumbel_smin` (`:64`), `tow_improvement` (`:66`), `box_unsearchable` (`:69`) | hypothesis (audit) | restate as actual propositions — all four fields have type `True` | zones | VACUOUS — audit conclusions (`:13-14,58`) are not encoded; nothing downstream may cite them |

## 7. H1-legacy interfaces (bgk / quad bridge / q-adic / Pell / Runge / Track C)

These are H1-side or shared infrastructure, not on the current H2
critical path, but they are labelled hypothesis structures in-repo
and OBLIGATIONS.md rules require a row each.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 63 | `ModuleB` fields `T_int` (`bgk2.lean:147`), `T_parity` (`:148`), `Q1_odd` (`:151`), `C0P1_form` (`:152`) | formalization | `bgk2_jay.lean` (`odd_Q1Int`, `four_dvd_tInt`, Pfaff bound; header `:18-40`) | H1-legacy | DISCHARGED-ELSEWHERE in different form — no `ModuleB` instance constructed; consumer `no_solution_a_ge_40` (`bgk2.lean:232`) still takes it as hypothesis. Evidence `bgk2_check7.log` standard axioms |
| 64 | `ModuleC` fields `F_eq_zero` (`bgk2.lean:159`), `delta_series` (`:160`) | formalization | `bgk2_jay.lean:1255` `delta_eq_integral`, `:1459` `delta_abs_le_beta_bound` | H1-legacy | DISCHARGED-ELSEWHERE in integral form; exact `F_eq_zero`/`delta_series` statements not proved as stated |
| 65 | `ModuleD` fields `delta_le_table` (`bgk2.lean:182`), `delta_le_tail` (`:186`) | formalization/computation | `bgk3_jay.lean` + `bgk4_jay.lean:21,26` (`delta_table_7_40`, `delta_bound_all`) | H1-legacy | DISCHARGED-ELSEWHERE — note `bgk3_jay.lean`/`bgk4_jay.lean` import `bgk2`/`bgk3` module names that do not match repo filenames (`bgk2_jay.lean`, `bgk3_jay.lean`); assembled check is `bgk34_check3.log` |
| 66 | `ModuleE` fields `Q1_upper` (`bgk2.lean:201`), `numerics_table` (`:205`), `numerics_tail` (`:209`) | formalization/computation | `bgk2_jay.lean` Q1 upper bound + `bgk3_jay.lean` numerics | H1-legacy | DISCHARGED-ELSEWHERE, same wiring caveat as row 65 |
| 67 | `LowerBound.q1_lower_bound_of_four_dvd` (`bgk2.lean:219`) | formalization | `q1_lower_bound_of_four_dvd` (`bgk1-jay.lean:219`) verbatim in assembled file (`bgk2.lean:214-217`) | H1-legacy | DISCHARGED-ELSEWHERE — instance not constructed in `bgk2.lean` |
| 68 | `BridgeInterface.disc_eq` (`quad_ideal_bridge-skeleton.lean:262`), `.gamma_identities` (`:267`), `.beta_norms` (`:284`), `.units` (`:293`), `.nonprincipal_of_cert` (`:299`) | formalization | same-named theorems `quad_ideal_bridge.lean:235,253,317,349,387`; header `:11-20` | H1-legacy | DISCHARGED — `quad_ideal_bridge3.log` standard axioms. Skeleton file itself is interface-only (`quad_ideal_bridge-skeleton.lean:14-15`) |
| 69 | `BridgeInterface.aligned_eq` (`quad_ideal_bridge-skeleton.lean:309`) | formalization | prime-power: `hensel_split_full.lean:950` `aligned_eq_of_prime_power`; composite pattern split + Rule A/B cert table (`quad_ideal_bridge.lean:20-22`) | H1-legacy | OPEN for composite patterns; prime-power case DISCHARGED-ELSEWHERE. `aligned_yCoeff_eq_pm_one` (`quad_ideal_bridge.lean:496`) assumes the aligned form, does not prove it |
| 70 | `QadicInterface.split_root` (`qadic_aligned.lean:90`), `.hensel_lift` (`:97`) | formalization | `hensel_split_full.lean` split/Hensel layer | H1-legacy | DISCHARGED-ELSEWHERE — skeleton unchecked (`qadic_aligned.lean:6-11`), no instance |
| 71 | `QadicInterface.cong_prime` (`:105`), `.aligned_prime_power` (`:114`), `.aligned_pattern_one` (`:123`), `.yCoeff_eq_seqC` (`:130`), `.seqC_ne_pm_one_generic` (`:140`) | hypothesis | restate — all five fields conclude `True` | H1-legacy | VACUOUS as stated; underlying content: seqC kill + prime-power closure DISCHARGED-ELSEWHERE (`qadic_aligned_jay.lean:536` `aligned_impossible`, `qadic_check3.log`); pattern-one composite alignment OPEN (row 69) |
| 72 | `PrimePowerKill` (`qadic_aligned.lean:152`), `PatternOneKill` (`:161`), `SmallPrimePowerResidue` (`:169`) | formalization | `qadic_aligned_jay.lean` prime-power closure; `small_bases_3_4_7.lean` stride | H1-legacy | PrimePowerKill/SmallPrimePowerResidue DISCHARGED-ELSEWHERE; PatternOneKill OPEN (composite aligned, row 69). Definitions only in skeleton, no proof claimed (`:145-150`) |
| 73 | Pell `hle` (Le lemma) argument, `no_solution_of_le` (`pell1.lean:163-165`) | hypothesis (published) | Le, J. Reine Angew. Math. 543 (2002), via He 2009 Lemma 4; formalize or cite-route | H1-legacy | OPEN-PUBLISHED — explicitly not proved in file (`pell1.lean:15-17,157-162`) |
| 74 | Runge finite-check interfaces `hcheck` (`runge1.lean:218,262`; duplicate `runge2.lean`) | computation | kernel `decide` finite checks; `case311`/`case313` in `runge2.lean` per `trackC_wiring.lean:15-19`, `runge2.log` | H1-legacy | DISCHARGED-ELSEWHERE for m=11/13 cases; generic interface is a decidable premise, not a standing hypothesis |
| 75 | `TrackCMain` fields `base_two`, `exp_11`, `exp_13` (structure defined in external `h1_complete_jay.lean`, not in this repo; instantiated `trackC_wiring.lean:72`) | formalization | Ramanujan–Nagell upstream + Runge row 74 (`trackC_wiring.lean:63-70`) | H1-legacy | DRAFT — wiring file unchecked (`trackC_wiring.lean:3-5`), structure itself absent from repo |

## 8. Reduction leaves (named Prop obligations)

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 76 | R1 `H1` odd-length (`lab/tree/R1.lean:26`) | hypothesis (published: Yuan 2005) | formalize Yuan or H1 repo work | H1 | OPEN in Lean |
| 77 | R1 `H2` even-length (`lab/tree/R1.lean:32`) — this branch target | hypothesis | rows 13–23 dispatch | main | OPEN |
| 78 | R1 `H3` both lengths ≥ 4 (`lab/tree/R1.lean:38`) | hypothesis | sibling branch | H3 | OPEN |
| 79 | R1.H2.R1 `H1` (`lab/tree/R1.H2.R1.lean:63`, `y % 6 = 0`) | hypothesis | branch A rows 19, 47–50 + closed regions | finite-curves | OPEN |
| 80 | R1.H2.R1 `H2` (`lab/tree/R1.H2.R1.lean:84`, `y % 18 = 2`, `t % 6 = 1`) | hypothesis | branch B rows 20–21, 47–50 | finite-curves | OPEN |
| 81 | R1.H2.R2 `H1` (`lab/tree/R1.H2.R2.lean:96`, `n = 4`) | formalization | `h2_r2_h1.lean`; proved leaf R1.H2.R2.H1 per README/plan | finite-curves | DISCHARGED-ELSEWHERE |
| 82 | R1.H2.R2 `H2` (`lab/tree/R1.H2.R2.lean:101`, `n ≥ 6`) | hypothesis | rows 13–23 | finite-curves | OPEN |
| 83 | Draft competing reduction `H1` spectral tail (`drafts/lefttosolve/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.lean.txt:35`) | formalization | rows 1–12 in repo; single-file LTS embedding at v4.33.1 pin is the blocker (`:10-12`) | spectral | DISCHARGED in repo, OPEN as submission leaf |
| 84 | Draft `H2` branch A (`:39`), `H3` branch B (`:43`) | hypothesis | rows 19–20 | finite-curves | OPEN |
| 85 | Draft `H4` small/odd closure (`:47`) | formalization | rows 14–15 in repo; embedding = assemble bundle (`:20-21`) | finite-curves | DISCHARGED in repo, OPEN as submission leaf |
| 86 | Draft reduction glue `main` (`:53-63`) | formalization | inline repo proofs; file contains `sorry` placeholders (`:1,61`) | bridge | DRAFT — not submittable as-is |

## 9. Structures audited and excluded (data, not hypotheses)

`Sol` (`h2_spectral_adapter.lean:77`), `RawSol`
(`h2_spectral_bridge_full.lean:2787`), `CurveSol`
(`drafts/finite_curves_skeleton.lean.txt:40`) — putative-solution
data; their fields are slice conditions, discharged by construction
at use sites. `Cert` (`h2_closed_small_52.lean:239`, certificate
data with `validCert` check), `EisenMod`
(`h2_eisenstein_inert_locks.lean:46`), `Eisen`
(`h2_y_mod4_eq2_kill.lean:218`), `QuadElt`
(`quad_ideal_bridge.lean:30`), `IdealCert`
(`quad_ideal_bridge.lean:375`; fields are certificate data/proofs
supplied per ideal, e.g. `spikeP2`/`spikeJ`), `Mat2`
(`small_bases_3_4_7.lean:23`) — algebraic data structures.
`Zone1`–`Zone5`, `IsRootMod`, `MemCong`, `IdealCert.IsPrincipal` —
definitions. No other `structure` exists in non-`_check` Lean files
at `1c3418e` (full grep list checked).

## 10. Headline for OBLIGATIONS.md integration

- Fully discharged and closable with evidence: rows 1–12 (spectral),
  43, 68.
- Discharged elsewhere, wiring/statement-match owed: rows 13–15,
  17, 51, 53, 55, 58, 63–67, 70, 72 (part), 74, 81, 83, 85.
- Genuinely open on H2 critical path: rows 16, 19–23, 24 (BHV),
  30–42 (Zone 3 Chabauty), 45–50 (finite curves, Wall 1 + Wall 2),
  54, 57, 59, 77, 79–80, 82, 84, 86.
- Vacuous fields that must be restated before they can mean
  anything: rows 44, 62, 71. Citing `ArchAHypotheses`,
  `WittAuditHypotheses`, or `QadicInterface` as assuming their
  named content would be a claim-discipline violation.
- Superseded conditional routes kept for honesty: rows 25–29
  (abc), 56, 60.
