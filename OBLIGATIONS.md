# Obligations ledger

One row per labelled hypothesis in Lean, plus disposition/
decision records for adopted labelled-field bundles (§12),
typed as such and discharging nothing. Closing a row requires an
evidence link (check log / computation output / proof file); new
hypotheses get rows immediately, not at the end. Working rules:
`agents.md`. Current state: `STATUS.md`.

Extracted 2026-12-19 at head `1c3418e` by swarm audit
(`drafts/obligations_rows.md`, method and audited exclusions there).
Status vocabulary: DISCHARGED, DISCHARGED-ELSEWHERE (proved in repo,
wiring/statement-match owed), OPEN, OPEN-PUBLISHED, VACUOUS
(field assumes nothing; restate before discharge), DRAFT, SUPERSEDED.
Owner is a suggested role; no owner is recorded in the repo.

Dated delta 2026-12-25 (verified fold on `00711a3`): H2 OPEN,
closes=0, `BridgeInputs3` fields=3 (`closed_small_t`, `curve_A`,
`curve_B`). (i) **GHA `oai_full` run `51740097807`
(`drafts/composed3_r1_h2.lean` at `00711a3`): PASSED `EXIT:0`**
(`sorryAx=0`, `[propext, Classical.choice, Quot.sound]` only on
`Composed3R1H2.no_rawSol3_uncond_ht6` and
`Composed3R1H2.r1_h2_of_bridgeInputs3`). Exact
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` is now
end-to-end kernel-verified from `BridgeInputs3` alone (`hg`,
`pronic_large_t`, `ht6`, `Odd y`, and `t = 2` discharged).
(ii) `closed_small_t` shrunk unconditionally in
`drafts/r1_h2_closed_small_shrink.lean` (`EXIT=0`, log
`drafts/r1_h2_closed_small_shrink_check.log`, std axioms / zero
axioms on finite kill): `y % 12 = 4` AND `y % 12 = 8` eliminated
on `3 ≤ t ≤ 5`, and all 2,502 cases `2000 < y ≤ 12000`,
`y % 12 = 0`, `t ∈ {3, 4, 5}` killed by 8 primes
`[17, 23, 5, 131, 67, 79, 97, 73]`, leaving
`12000 < y ∧ y % 12 = 0 ∧ t ∈ {3, 4, 5}`.
(iii) Fake-Selmer sieve extended to `p ≤ 3000`
(`drafts/fake_selmer_ext3000.py`, `.log`, `.json`) and `t = 12, 14`
to `p ≤ 15000` (`drafts/fake_selmer_t12_t14.py`, `.log`, `.json`):
**`t = 18` (`s = 11`, 2,048 coords) became exact `{0, d0}` at
`p = 839`**; **`t = 14` (`s = 6`) became exact `{0, d0}` via
unramified `p = 3` (Weierstrass-safe `mu = [0, 1, 22, 23]`,
7-prime cover `[3, 5, 281, 11, 47, 17, 71]`)**; without `p = 3`,
`t = 14` had 0 drops across 1,324 primes in `3000 < p ≤ 15000`.
`t = 12` dropped `8 → 7/128` at `p = 677`, then 0 drops through
`p ≤ 15000`. (iv) Finite Lean 4 fake-Selmer certs kernel-checked
`EXIT=0`: `drafts/lane132_4_fake.lean` (`C19`, log
`drafts/lane132_4_fake_check.log`) and unified zero-import
`drafts/fake_selmer_exact_certs.lean` (log
`drafts/fake_selmer_exact_certs_check.log`, `[propext, Quot.sound]`
only) covering all **12 exact `{0, d0}` slices
`{6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19}`** (GRH, local-tie,
and Coleman consumption remain OPEN). (v) Wall 2 Lean formalization:
`drafts/lane131_4_coleman.lean` kernel-verified `EXIT=0`
(`drafts/lane131_4_coleman_check.log`, 10/10 theorems std axioms),
and `drafts/wall2_selmer_exact_seq.lean` kernel-verified `EXIT=0`
(`drafts/wall2_selmer_exact_seq_check.log`, 14/14 theorems std
axioms: full Dedekind-domain Selmer exact sequence
`1 → Rˣ/(Rˣ)ⁿ → K⟮∅, n⟯ → Cl(R)[n] → 1` + odd-class-number / `h = 1`
number-field isomorphism), and `drafts/wall2_selmer_S_exact_seq.lean`
kernel-verified `EXIT=0` (`drafts/wall2_selmer_S_exact_seq_check.log`,
29/29 checked declarations strictly `[propext, Classical.choice, Quot.sound]`,
minor style/deprecation linter warnings only: full S-unit Selmer exact
sequence `1 → (S.integer K)ˣ/(S.integer K)ˣⁿ → K⟮S, n⟯ → Cl_S(R)[n] → 1`,
`Cl_S(R) ≃* Cl(S.integer K)` for torsion class groups, and `n = 2`
number-field corollaries). (vi) Wall 2 Task 4:
`drafts/wall2_point_x_minus_T.lean` kernel-verified `EXIT=0`, 0 warnings
(`drafts/wall2_point_x_minus_T_check.log`, 16/16 std axioms): point-level
descent map into `K⟮S, 2⟯` + Legendre-bit local homomorphism.
(vii) Exact 2-adic fake-Selmer: image of `C_t(Q_2)` in `U_1/U_1²` is
exactly `{d0, d0·(1-2z), 1, 5·(1-4/z)}`; `drafts/fake_selmer_p2.py`
(+ `.json`, `.log`) and `drafts/fake_selmer_p2_certs.lean` (`EXIT=0`,
`drafts/fake_selmer_p2_certs_check.log`, `[propext, Quot.sound]`) certify
**all 17 slices `t ∈ [3,19]` exact `{0, d0}`** (16/17 at `p = 2` alone,
`t = 9` with `p = 2, 17`), removing phantoms `t = 5, 8, 12`. OPEN: GRH-free
kernel identification `t ∈ [10,19]`, Lean tie of `colSigs` to `beta_j`,
and the fake-Selmer ⇒ no-points (MW/Coleman) step. No `BridgeInputs3`
field discharged.
(viii) Wall 2 Task 5: `drafts/wall2_padic2_local_image.lean` kernel-verified
`EXIT=0`, 0 warnings, 0 `sorryAx` (`drafts/wall2_padic2_local_image_check.log`,
27/27 std axioms): all-`t` mod-8 / `v_2` classification of `C_t(Q_2)` points
(`a^(2t-1) ≡ a mod 8`; `k = 2 ⇒ u·a ≡ 5`, even `k ≥ 4 ⇒ u·a ≡ 1`), Hensel
threshold `v_π(u-1) ≥ 2n+1`, `localImage_card_le_four`, and soundness of the
`p = 2` cert checker (`checkRangeP2_sound`). Abstract over the local square-class
map; the concrete `K_2 = Q_2(z)` instantiation remains OWED.
(ix) Wall 2 Task 6: `drafts/wall2_descent_pipeline.lean` kernel-verified
`EXIT=0`, 0 warnings, 0 `sorryAx` (`drafts/wall2_descent_pipeline_check.log`,
13/13 std axioms): unified descent pipeline (`checkRangeAll_sound`,
`survives_all_certs_of_selmer_point`, `descent_class_eq_one_or_d0`,
`descent_class_eq_d0_of_four_dvd`). Remaining typed obligations:
`SelmerBasisTie`, `P2LocalTie`, `OddPrimeLocalTie` (concrete `Q_2(z)` and global
`K⟮S, 2⟯` basis instantiations still OWED).
(x) Unconditional `t = 3` computational proof: `drafts/t3_coleman_pari.gp` +
`drafts/t3_coleman_pari.log` (`EXIT=0`, `GRH=0`, Sage-free):
`C_3(Q) = {∞, (0,16), (0,-16)}` proved via MW-sieve + Coleman–Chabauty +
Strassmann at both `p = 13` and non-anomalous `p = 7` (combining with
unconditional `t3_selmer` + `bnfcertify`; saturation witnesses `r∈{2,3,5,13}`
at `l∈{37,7,5,13}`; 4 self-checks at 62–79 digits). Not yet formalized in Lean,
so `closed_small_t` remains open in `BridgeInputs3`.
(xi) Unconditional `t = 4` (genus 3) computational proof: `drafts/t4_coleman_pari.gp` +
`drafts/t4_coleman_pari.log` (`EXIT=0`, `GRH=0`, Sage-free, 0 errors):
`C_4(Q) = {∞, (0,64), (0,-64)}` proved via MW-sieve + Coleman–Chabauty +
Strassmann at both `p = 5` and `p = 11` (combining with unconditional `t4_selmer_fast_v3.json`
+ `t4_certify`; saturation witnesses `r∈{2,3,5,7,53}` at `l∈{31,11,7,11,5}`;
4 self-checks at 67–136 digits). Not yet formalized in Lean (`closed_small_t` still open).
(xii) Unconditional `t = 7` (`C_7`, genus 6, `curve_B`) computational proof:
`drafts/t7_coleman_pari.gp` + `drafts/t7_coleman_pari.log` (`EXIT=0`, `GRH=0`, Sage-free, 0 errors):
`C_7(Q) = {∞, (0,4096), (0,-4096)}` proved via MW-sieve + `factorpadic`/trace Coleman–Chabauty +
Strassmann at non-anomalous `p = 5` (`#J = 7·2113`, `ord(D0) = 2113`, 3 surviving disks, zero W-hits;
combining with unconditional `c7_bnfcertify` + `c7_selmer kerDim=1`; saturation witnesses
`r=7` at `l=23`, `r=2113` at `l=5`; 4 self-checks at 64–120 digits). Not yet formalized in Lean
(`curve_B` still open in `BridgeInputs3`).
(xiii) Unconditional `t = 5` (`C_5`, genus 4, rank 2 — last `closed_small_t` slice)
computational proof: `drafts/t5_coleman_pari.gp` + `drafts/t5_coleman_pari.log`
(`EXIT=0`, `GRH=0`, Sage-free, 0 errors): `C_5(Q) = {∞, (0,256), (0,-256)}` proved
via rank-2 Chabauty–Coleman at `p = 5` (`#C_5(F_5) = 5`, zero W-points) using explicit
2nd rational divisor `D_1 = [u^2 + 4u + 16, 256]` (note: `[u^2 + 4u + 16, 4^(t-1)]` lies on
`C_t` for ALL `t ≡ 2 mod 3`!), unramified quadratic pairing (`unram_pair_int`), 5 self-checks
at 67–140 digits, `rank([L_0; L_1]) = 2` (minor `v_5 = 2`, hence `⟨D_0, D_1⟩` finite index
in `J_5(Q)` without saturation, given `t5_selmer` + `t5_certify` `rank ≤ 2`), and
2-differential Strassmann det `v_5(IA·dB - IB·dA) = 1` on `(3,±2)`.
All 3 `closed_small_t` slices (`t = 3, 4, 5`) + `C_7` (`t = 7`) now unconditionally proved
computationally; Lean formalization still owed (`closed_small_t`, `curve_A`, `curve_B` open).
(xiv) Unconditional `t = 6` (`C_6`, genus 5, rank 3, `curve_A`) computational proof:
`drafts/t6_coleman_pari.gp` + `drafts/t6_coleman_pari.log` (`EXIT=0`, `GRH=0`,
Sage-free, 0 errors): `C_6(Q) = {∞, (0,1024), (0,-1024)}` proved via rank-3
Chabauty–Coleman at `p = 5` (`#C_6(F_5) = 4`: `∞, (0,±1024), W=(4,0)`) using exact
cyclotomic divisors `D0, D3, D6` (`gcd(#J(F_5),#J(F_7))=1`, `rank=3` minor `v_5=3`,
self-checks 45–140 digits, `w2` closes all 4 disks; combines with unconditional
`t6_selmer_fast_v3.json` `certifyResult=1`). Lean formalization still owed.
(xv) Unconditional `t = 8` (`C_8`, genus 7, rank 3, `curve_A`) computational proof:
`drafts/t8_coleman_pari.gp` + `drafts/t8_coleman_pari.log` (`EXIT=0`, `GRH=0`,
Sage-free, 0 errors): `C_8(Q) = {∞, (0,16384), (0,-16384)}` proved via rank-3
Chabauty–Coleman at `p = 7` (`#C_8(F_7) = 9`, zero W-points) using exact cyclotomic
divisors `D0, D3, D5` (`gcd(#J(F_5),#J(F_7))=1`, `rank=3` minor `v_7=3`, self-checks
51–160 digits, all 9 disks closed; combines with unconditional `t8_selmer_fast_v3.json`
`certifyResult=1`). **All 6 `bnfcertify=1` (`GRH=0`) curves `t = 3..8` are now
unconditionally proved computationally.**
(xvi) `t = 9` (`C_9`, genus 8, rank 4, `curve_A`) computational proof:
`drafts/t9_coleman_pari.gp` + `drafts/t9_coleman_pari.log` (`EXIT=0`,
`user_error_count=0`, `prec=900`, `padicprec` guard + quadratic Hensel Bézout
cofactor lift): `C_9(Q) = {∞, (0,65536), (0,-65536)}` proved at `p = 5`
(`gcd(#J(F_5),#J(F_7))=1`), all 5 cyclotomic divisors `D0, D3, D6, D9, D18`
integrated (`k=[1,2]`, self-checks 94–102 digits, `[-D0+D0]=200`, `[direct]=200`),
subset `[D0, D3, D6, D9]` minor `v_5=4 ⇒ rank(Lmat)=4`, 4 primitive annihilators
(`min v_5(w·L)=200`), all 7 residue disks closed (`∞, (0,±65536)` simple zeros,
`(3,±2),(4,±2)` closed by `2-diff det (w1,w2) v_5(det)=1`). Log retains conservative
local `GRH=1` label; `drafts/delta_certify_verdict.md` records `bnfcertify=1`
(`clgp=2, fu=8`, `grh=0`, `delta_class(t9)=0`) from GHA run `50854840015` (raw
`slot.log` not banked locally). Lean formalization still owed.
(xvii) `t = 13` (`C_13`, genus 12, rank 2, `curve_B` 2/3, `GRH=1`) computational
proof: `drafts/t13_coleman_pari.gp` + `drafts/t13_coleman_pari.log` (`EXIT=0`,
`user_error_count=0`, `prec=1500`, `padicprec` guard + quadratic Hensel Bézout
cofactor lift): `C_13(Q) = {∞, (0,4^12), (0,-4^12)}` proved at `p = 7`
(`#J(F_7)=13322040702`; `f_13` irreducible deg 25 ⇒ `J_13(Q)[2]=0`, and
`rank([L0;L5])=2` annihilators kill all of `J_13(Q)` regardless of finite torsion),
`D0, -D0, D5` self-checks 93–102 digits (`[-D0+D0]=240`, `[direct]=240`), minor
`v_7=2`, 10 `Z_7`-primitive annihilators (`min v_7(w·L) >= 40`), all 8 disks closed
(`∞, (0,±4^12), W=(6,0)` simple zeros, `(1,±3)` single `w5`, `(3,±2)` `2-diff det
(w1,w2)`). **GRH=1 (`c13_selmer certify=0`).** Lean formalization still owed.
(xviii) `drafts/wall2_coleman_strassmann.lean` +
`drafts/wall2_coleman_strassmann_check.log`: Mathlib-only, 502L, 28 theorems,
independently verified `lake env lean` `EXIT=0`, 0 warnings, 0 `sorryAx`, 16/16
audited theorems strictly in `[propext, Classical.choice, Quot.sound]`.
(xix) `drafts/r1_h2_single_file.lean` + `drafts/r1_h2_single_file_check.log`:
Mathlib-only (zero `OAI`/`drafts.*` imports), 1,350L, 43 public theorems / 16
private lemmas, independently verified `lake env lean` `EXIT=0`, 0 warnings, 0
`sorry`, 36/36 audited theorems strictly in `[propext, Classical.choice, Quot.sound]`,
proving exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` from
`SpectralPronicHyp` + `CurveChabautyHyp`.
(xx) Universal genus-`g` PARI/GP engine `drafts/universal_coleman_pari.gp` +
Wave 1–2 `curve_A` Chabauty–Coleman PASSES (all `GRH=1`, `EXIT=0`,
`user_error_count=0`, `f_t` irreducible ⇒ `J_t(Q)[2]=0`):
`t = 12` (`drafts/t12_coleman_pari.gp` + `.log`, `primes=[5]`, rank 7, 7/7
divisors self-checks 94–102 digits, `[-D0+D0]=238`, `[direct]=240`, `7×7` minor
`v_5=7`, 4 annihilators, all 3 disks closed);
`t = 15` (`drafts/t15_coleman_pari.gp` + `.log`, `primes=[7]`, rank 5, 5/5
divisors self-checks 93–102 digits, `[-D0+D0]=232`, `[direct]=240`, `5×5` minor
`v_7=5`, 9 annihilators, all 13 disks closed);
`t = 17` (`drafts/t17_coleman_pari.gp` + `.log`, `primes=[11]`, rank 5, 5/5
divisors self-checks 76–93 digits, `[-D0+D0]=238`, `[direct]=240`, `5×5` minor
`v_11=5`, 11 annihilators, all 11 disks closed);
`t = 18` (`drafts/t18_coleman_pari.gp` + `.log`, `primes=[7]`, rank 11, 11/11
divisors self-checks 51–102 digits, `[-D0+D0]=237`, `[direct]=240`, `11×11` minor
`v_7=11`, 6 annihilators, all 15 disks closed; note log has 5 overlapped lines
from a killed rerun). **12/17 curves now PASS computationally (`t = 3..9, 12, 13,
15, 17, 18`).** Remaining: `t = 10, 11, 14, 16, 19`, GRH removal for
`t ∈ [10,19]`, Lean formalization of Coleman/MW proofs, and concrete `Q_2(z)` /
global `K⟮S, 2⟯` basis ties (`closed_small_t`, `curve_A`, `curve_B` open).
(xxi) **`SpectralPronicHyp.y_mod4_eq2` unconditionally discharged** in
`drafts/r1_h2_single_file.lean` (`drafts/r1_h2_single_file_check.log`, `EXIT=0`,
3,296L, 33 `import Mathlib.*` imports, 0 `OAI` imports, 0 errors/warnings,
0 `sorry`, 38/38 `#print axioms` strictly in `{propext, Classical.choice,
Quot.sound}`). Inlines `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible` (with
13 pre-existing linter warnings fixed) and bridges via `no_y_mod4_eq2_of_mul_eq`,
shrinking `SpectralPronicHyp` from 3 fields to 2 (`small_y_four_dvd`,
`large_t_four_dvd`).
(xxii) **`t = 10` (`C_10`, genus 9, rank 2, `curve_A`, `GRH=1`) PARI/GP
Chabauty–Coleman PASS!** Breakthrough missing generator `unred15`: unreduced
ternary deg-15 `u(y) = y^15 + y^13 + y^9 + y^7 + y^6 + y^5 - y - 1`,
`v(y) ∈ (1/19) Z[y]` (`coords=[0,1]`, span `1/2 → 2/2`).
`drafts/t10_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`,
`primes=[5]`, `2×2` minor `v_5=2`, 7 annihilators `min v_5(w·L)=239`, all 3
disks closed). **13/17 curves now PASS computationally (`t = 3..10, 12, 13, 15,
17, 18`).** Remaining 4 curves: `t = 11, 14, 16, 19`.
(xxiii) **`t = 11` (`C_11`, genus 10, rank 4, `curve_A`, `GRH=1`) PARI/GP
Chabauty–Coleman PASS!** `θ`-weighted 2-Selmer Ideal-LLL produced 25+ raising
generators in 10s, incl. deg-11 `lll11` (`u(y) = y^11 - 2y^10 + 2y^9 + y^8 -
5y^7 + 3y^6 - y^5 + y^3 - 2y^2 + 2y - 1`, `coords=[1,0,1,1]`, span `3/4 → 4/4`).
`drafts/t11_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`,
`primes=[7]`, `4×4` minor `v_7=4`, 6 annihilators `min v_7(w·L)=237`, all 11
disks closed). **14/17 curves now PASS computationally (`t = 3..13, 15, 17,
18`).** Remaining 3 curves: `t = 14, 16, 19`.
(xxiv) **Mathlib-only Lean 4 `t = 3` Chabauty–Coleman certificate verified** in
`drafts/wall2_t3_coleman_cert.lean` (`drafts/wall2_t3_coleman_cert_check.log`,
`EXIT=0`, 1,106L, 65 theorems, 0 warnings, 0 `sorryAx`, 31/31 `#print axioms`
strictly in `{propext, Classical.choice, Quot.sound}`). Covers both `p = 13` and
`p = 7` (incl. `W=(4,0)`), unconditional `f3Q_ne_zero`, kernel-verified Cantor
orbits (`orbit_D0_p13`, `orbit_D0_p7`) and saturation witnesses (`r ∈ {2,3,5,13}`),
mod-`p^8` orthogonality, and minimal explicit obligation structures
`T3ColemanCertP13` / `T3ColemanCertP7`. (Diagnostic note: `t = 16` `lll18` proved
independent of `D0` at `p = 13`, `2×2` minor `v_13=2`, `rk J_16(Q) ≥ 2`, not a
closure claim.) (xxv) **Mathlib-only Lean 4 `t = 4, 5` Chabauty–Coleman
certificates verified** in `drafts/wall2_t4_t5_coleman_cert.lean`
(`drafts/wall2_t4_t5_coleman_cert_check.log`, `EXIT=0`, 1,156L, 94 theorems,
0 warnings, 0 `sorryAx`, 49/49 `#print axioms` strictly in
`{propext, Classical.choice, Quot.sound}`): completes Lean certificates for all
three `closed_small_t` slices (`t = 3, 4, 5`), with `t = 4` (`p = 5, 11`,
`W=(9,0)`, `f4Q_ne_zero`, `gcd(106,3387)=1`, saturation checks, mod-`p^6`
orthogonality, `T4ColemanCertP{5,11}`) and `t = 5` (`p = 5` rank 2, 5 disks
incl. `(3,±2)` 2-diff det `v_5=1`, `f5Q_ne_zero`, `D1_on_C5`, `2×2` minor
`v_5=2`, mod-`5^4` orthogonality, `T5ColemanCertP5`). Analytic Coleman log,
Mordell–Weil rank bounds, and `#J(F_p)`/orbit links remain explicit minimal
obligations in `T{4,5}ColemanCert*`. (xxvi) **Mathlib-only Lean 4 `t = 6, 7, 8`
and `t = 9, 10, 11` Chabauty–Coleman certificates verified** (now 9 curves
`t = 3..11` in Lean, incl. all 6/6 `GRH=0` curves):
`drafts/wall2_t6_t7_t8_coleman_cert.lean`
(`drafts/wall2_t6_t7_t8_coleman_cert_check.log`, `EXIT=0`, 1,696L, 92 theorems,
0 warnings, 0 `sorryAx`, 62/62 std axioms) and
`drafts/wall2_t9_t10_t11_coleman_cert.lean`
(`drafts/wall2_t9_t10_t11_coleman_cert_check.log`, `EXIT=0`, 1,568L, 104
theorems, 0 warnings, 0 `sorryAx`, 51/51 std axioms; `t = 9` notes GHA
`50854840015` `bnfcertify=1` / local log `GRH=1`; `t = 10, 11` honestly
`GRH=1`). (xxvii) **`t = 14` (`C_14`, genus 13, `curve_A`, `GRH=1`) Stoll
`Γ = ⟨D_0⟩` Chabauty–Coleman PASS** in `drafts/t14_stoll_coleman_pari.{gp,log}`
(`EXIT=0`, `primes=[11]`, `prec=2200`, 12 primitive annihilators
`min v_11(w·L)=238`, all 12 disks of `C_14(F_11)` closed). Combined with Stoll
Thm 2.1 (`t14_selmer_fast_v3 cond1=1 isoUsed=0` + `stoll_q_t14 cond2=1`),
proves no `y ≡ 0 mod 4` endgame point with `y > 0` (`GRH=1`, endgame-disk
closure; does not resolve `Sha[2]` or close Lean `curve_A`). (xxviii) **`t = 19`
(`C_19`, genus 18, `curve_B` 3/3, `GRH=1`) Stoll `Γ = ⟨D_0⟩`
Chabauty–Coleman PASS** in `drafts/t19_stoll_coleman_pari.{gp,log}` (`EXIT=0`,
`primes=[11]`, `prec=2000`, `D0` self-check 93, `[-D0+D0]=236`, `[direct]=240`,
17 primitive annihilators `min v_11(w·L)=236`, all 12 disks of `C_19(F_11)`
closed). Combined with Stoll Thm 2.1 (`solve121_c19iso cond1=1 isoUsed=0` +
`stoll_q_c19 cond2=1` Branch B), proves no `y ≡ 4 mod 8` endgame point with
`y > 0` (`GRH=1`, endgame-disk closure; `t = 19` Branch A `cond2` for `curve_A`
and Lean `curve_B` remain owed). (xxix) **`t = 18` clean single-writer re-run
PASS at `p = 11, prec = 2200` (`GRH=1`)**: `drafts/t18_coleman_pari.{gp,log}`
(`nuls=0, errs=0`, supersedes earlier interleaved `p=7`/`p=11` log); 11/11
divisors clean (`self-check=77..102`), `11×11` minor `v_11=11`, 6 annihilators
(`min v_11(w·L)=233`), all 14 disks of `C_18(F_11)` closed. (xxx) **`t = 16`
Route B Selmer PASS (`isoUsed = 2 → 0`, `GRH=1`)**:
`drafts/t16_selmer_routeb.{gp,log}` + `drafts/t16_selmer_routeb_export.json`
(`nuls=0, errs=0`, `kerDim=2, kerDimUpper=2, isoUsed=0, depUsed=0, cond1=1,
sigma_rank=33/33, clgp=[1,[],[]]`; `generic_selmer_verifier.py` `PASS (0 errors,
3 warnings)`; pinned `t16_selmer_fast_v3.json` untouched). `t = 16` Stoll
`cond2` (`toy` & `calib` PASS; `N=2900` 8-rep run in flight) and `t = 19` Branch
A (`rep=4` `cond2=1, depth=1, |Y|=4, Y(A rep=4)==Y(B)`, remaining reps owed)
remain owed. (xxxi) **Wave 3 Mathlib-only Lean 4 Chabauty–Coleman certificates
verified (`15/17` curves in Lean, all `GRH=1`)**:
`drafts/wall2_t12_t13_t14_coleman_cert.{lean,_check.log}` (`EXIT=0`, 1,185L,
0 err/warn/`sorryAx`, 22/22 std axioms, incl. uniform unconditional
`fCurveQ_ne_zero`) and
`drafts/wall2_t15_t17_t19b_coleman_cert.{lean,_check.log}` (`EXIT=0`, 1,437L,
0 err/warn/`sorryAx`, 22/22 std axioms, completing 3/3 `curve_B` in Lean).
`t = 18` & `t = 16` Lean certs, GRH removal (`t ∈ [10,19]`), concrete `Q_2(z)` /
`K⟮S,2⟯` ties, Stoll Thm 2.1, analytic Coleman log, and single-file assembly
remain owed. (xxxii) **`t = 18` Lean cert + `t = 16` Stoll `cond2` + `t = 16`
Coleman & Lean cert PASS (`17/17` curves computationally AND `17/17` in Lean 4,
`t = 3..19[B]`, all `GRH=1` for `t ≥ 10`, H2 still OPEN)**:
`drafts/wall2_t18_coleman_cert.{lean,_check.log}` (`EXIT=0`, 901L, 0
err/warn/`sorryAx`, 8/8 std axioms — rank 11, `p=11`).
`drafts/stoll_q_t16.{log,_export.json}` (`2.2M`, `nuls=0, errs=0`, `cond2=1,
depth=4, |Y|=4, N=3800/3810, stable=1, calib=1, isoUsed=0`; `stoll_q_verifier.py`
`ok=1`, `rankSigma=2`). `drafts/t16_stoll_coleman_pari.{gp,log}` (`EXIT=0,
nuls=0, errs=0, primes=[11], prec=2000`, `1×1 minor v_11=0`, 14 annihilators
`min v_11(w·L)=235`, all 10 disks closed).
`drafts/wall2_t16_coleman_cert.{lean,_check.log}` (`EXIT=0`, 745L, 0
err/warn/`sorryAx`, 8/8 std axioms — Stoll `Γ=⟨D_0⟩` Branch A `y ≡ 0 mod 4`
endgame-disk closure). (xxxiii) **`t = 19` Branch A (`y ≡ 0 mod 4`, `GRH=1`,
Stoll `Γ = ⟨D_0⟩`) `cond2` export + Lean 4 cert PASS (ALL `14/14` `curve_A`
slices `t = 6..19`, ALL `3/3` `closed_small_t`, ALL `3/3` `curve_B` now PASS
computationally AND have verified standalone Mathlib-only Lean 4 certs; H2 still
OPEN)**: `drafts/stoll_q_t19_branchA.{log,_export.json}` (`2.8M`, 36 nodes,
`nuls=0, errs=0, fail_lines=0`, `cond2=1, depth=3, |Y|=4, N=5800/5810,
stable=1, constancy=mod4, calib=1, isoUsed=0`; `stoll_q_verifier.py` vs
`drafts/solve121_c19iso_export.json`: `rankSigma=6 cond2=1 claimed=1 excluded=0
consistent=1 ok=1`; exact `Y(A) == Y(B)`; `Lmax=5558` at `rep=16 depth=3`,
independently confirmed at `N=6000/6010`). Finite cross-check covers 7 reps
`[4,8,12,16,20,24,28]`; `rep=32` omitted because it exceeded `N=8500`
(`loss ≥ 9056` at `depth=2 pairing(0)`), while Stoll Cor 3.2 covers the full
`y ≡ 0 mod 4` disk. `drafts/wall2_t19a_coleman_cert.{lean,_check.log}`
(`EXIT=0`, 788L, 0 err/warn/`sorryAx`, 8/8 std axioms — Stoll `Γ=⟨D_0⟩` Branch
A `y ≡ 0 mod 4` endgame-disk closure at `p=11`, `GRH=1`). (xxxiv) **GRH-removal
wave + `t = 19` Branch A `rep = 32` PASS (all 8/8 reps `[4,8,12,16,20,24,28,32]`
done; H2 still OPEN in Lean, `GRH=1` for `t ≥ 10`)**:
(a) `drafts/t9_certify_gha_50854840015_slot.log` banked (`99,245` B, SHA-256
`ead2820ff6d28b297cbf1a6e4d07b5bfa137ac72855540cf09bcc0df99bc5b24`, `cert=1,
clgp=2, fu=8, total_ms=1050520`).
(b) Three Poitou/BDDF Lean `v4.34.1` `v2` certs (`EXIT=0`, 0 err/warn/`sorryAx`,
verbatim statements, 48/48 std axioms, originals untouched):
`drafts/lane137_4_delta_v2.{lean,_check.log}` (11/11),
`drafts/lane136_2_delta_v2.{lean,_check.log}` (10/10),
`drafts/lane131_8_delta_v2.{lean,_check.log}` (27/27).
(c) `drafts/bddf_t15_shards.py` + 16 shards audited (0 byte mismatches vs
`swarm129_delta_t15_pairing.md`; local toy `p ≤ 5000` `669/669` verified,
`rejected=0, unverified=0, skipped=0`, `33.73 ms/cand` pairing-only,
`25.68 ms/cand` verifier).
(d) `t = 16` Route B repricing (`B = 8 → 11, d = 512 → 4096`; WEAK
`δ_class ≤ B` only, `delta_paid=0, poitou_owed=1`): `B0 = 6e6 wide (77,225)`
gives `m_all = +4.1001, m_d1_all = +3.2727, rho_all = 0.9313, B0_pair =
2,629,763` (`192,036` cands); `B0 = 3e6 (76,215)` passes deg-1-only (`m_all =
+1.3507, m_d1_all = +0.5240`). Measured `B0 = 1e6`: `t = 17 (B=9)` `m_all =
-15.2346` (`cross ~ 4.70e7`), `t = 18 (B=4)` `m_all = -26.5054` (`cross ~
1.72e9`), `t = 19 (B=10)` `m_all = -23.9013` (`cross ~ 4.11e8`, ~23× below
`swarm130` est `9.4e9`).
(e) `drafts/stoll_q_t19_branchA_rep32.{log,_export.json}` (`11,193` B /
`982,303` B, `nuls=0, fails=0`, `cond2=1, depth=4, |Y|=4, N=12000/12010,
stable=1, constancy=mod4, calib=1, isoUsed=0`, `Lmax=11719`, `min_abs_prec=281`,
`Y(A32) == Y(B): True`, `stoll_q_verifier.py ok=1`). (xxxv) **Closure-prep
wave: Coleman analytic bridge + Poitou delta bridge + `t = 19` `GRH=0` spectral
QR sieve + `t = 10` sharded certify calibration (H2 still OPEN in Lean)**:
(a) `drafts/wall2_coleman_analytic_bridge.{lean,_check.log}` (`1,190` L,
standalone Mathlib-only, `EXIT=0`, 0 err/warn/`sorryAx`, 38/38 std axioms —
`p ≥ 5` Coleman series convergence, tail bounds, `ℤ_[p]` decompositions,
analytic Strassmann, `T3GlobalAGBridgeP13`).
(b) `drafts/wall1_poitou_delta_bridge.{lean,_check.log}` (`932` L, standalone
Mathlib-only, `EXIT=0`, 0 err/warn/`sorryAx`, 27/27 std axioms — composes
`lane131_8/136_2/137_4_delta_v2`, C13 bundle; WEAK `δ_class ≤ B` rank bound
only, does NOT prove `finite_index` or de-condition Stoll `σ`, which need
`δ_class = 0`). `drafts/bddf_poitou_lemma.lean` audited `EXIT=0` (1 deprecated
import warning, 2/2 std axioms).
(c) `drafts/t19_qr_sieve.cpp` + `drafts/t19_qr_sieve_branch{A,B}.log`
(`g++ -O3`, 160 odd primes `< 1000`, all self-checks PASS, `nuls=0`): Branch A
(`y ≡ 0 mod 12, 2001 ≤ y ≤ 6.1e11`, covers Lean-rounded `M19_A ≤ 27.1293`)
`0.041 s`, `0` survivors; Branch B (`y ≡ 20 mod 36, 2001 ≤ y ≤ 3.8e14`, covers
`M19_B ≤ 33.5667`) `5.371 s`, `0` survivors — removes `t = 19` from GRH
computationally pending ~100-line spectral tightening + Lean wheel cert.
(d) `t = 10` sharded Phase 1 `bnfcertify` calibration (`BOUND=965,587,925`,
`49.23M` primes): `0.7622 ms/p` (`2..20k`), `0.8573 ms/p` (`10M+`); 32 shards
fit `cap1800` locally (`1,173–1,320 s`) and `~391–440 s`/shard on GHA GP
`2.17.3` (Phase 2 owed).
(e) `drafts/r1_h2_pronic_inline.lean` (`20,349` L, pure Mathlib-only
discharging `SpectralPronicHyp.small_y_four_dvd`) actively compiling (PID
`1225389`, uncommitted pending `EXIT=0` + axiom audit). (xxxvi) **`t = 10`
32-shard `bnfcertify` dispatched on GHA + `t = 19` spectral tightening Lean
delta + `t = 3` concrete field tie VERIFIED (H2 still OPEN in Lean)**:
(a) `drafts/delta_certify_shard_t10.py` + 32 shards (`d4e7608`, `self_test=1`,
smoke `p ≤ 5000` `bad=0, spot_ok=1, clgp=1, fu=9`): 32/32 dispatched in
parallel on GHA `heavy-slot.yml` (`52617638809..52617755882`, cap 1800s;
Phase 2 still owed).
(b) `drafts/t19_spectral_tight_delta.{lean,_check.log}` (`427` L, 25 thms,
`EXIT=0`, 0 err/warn/`sorryAx`, 13/13 std axioms — `M19_A ≤ 271293/10000 ⇒
y ≤ 6.1e11`, `M19_B ≤ 335667/10000 ⇒ y ≤ 3.8e14`, matching `t19_qr_sieve`).
(c) `drafts/wall2_t3_selmer_tie.{lean,_check.log}` (`477` L, 29 thms,
`EXIT=0`, 0 err/warn/`sorryAx`, 12/12 std axioms — `g6` monic, deg 5,
irreducible over `ZMod 5`/`ℤ`/`ℚ`, 2-adic slope `5 * v(z) = 2 * e`). (xxxvii)
**Universal `g_{2t}` irreducibility & ramification + `t = 19` Lean sieve
primitives (`473.4 Mbits/s` 1-Mbit GMP kernel!) + `t = 11` diag + `20/32`
`t = 10` GHA shards GREEN (H2 still OPEN in Lean)**:
(a) `drafts/wall2_all_fields_tie.{lean,_check.log}` (`469` L, zero `decide`,
`EXIT=0`, 0 err/warn/`sorryAx`, 9/9 std axioms — `gPoly_irreducible_{int,rat}`,
`gPoly_ramification_dvd`, `gPoly_root_val_eq_two` for ALL `t ≥ 2`).
(b) `drafts/t19_sieve_primitives.{lean,_check.log}` (`317` L, `EXIT=0`, 0
err/warn/`sorryAx`/`native_decide`, 17/17 std axioms — 6 wheel primes +
`p = 23, 89`). Sizing: 1-Mbit `Nat.shiftRight+Nat.land` hits `473.4 Mbits/s`
in Lean kernel ⇒ Branch A `~5–25 CPU-min` (1–2 GHA shards), Branch B
`~5.3–26 CPU-hr` (22–52 GHA shards @ 30m), both feasible `GRH=0`.
(c) `t = 11` 120s `bnfcertify` diag: `BOUND=15.97T` (`11,058×` `t = 10` in
`li`), `520.6 p/s` (`~290k CPU-hr`) — `t = 10` is last direct-`bnfcertify`
curve.
(d) `t = 10` GHA Phase 1: `20/32 completed/success, 12/32 in_progress, 0 fail`. (xxxviii)
**`t = 10` Phase 1 `32/32` GHA `bnfcertify` GREEN (`δ_class(t=10) = 0`,
`GRH=0`!) + `SpectralPronicHyp.small_y_four_dvd` pure-Mathlib discharged in
Lean 4 (H2 still OPEN in Lean)**:
(a) `drafts/t10_phase1_32shards_aggregate.log` (`9,539` B, runs
`52617638809..52617755882`, head `d4e7608`, GP `[2,17,3]`): `32/32`
`completed/success`, `bad=0, spot_ok=1, clgp=1, fu=9, e0=tested`,
`primes=49,185,658, tested=49,189,834, skip=125,303,251, wall_s=579,
sum_elapsed_ms=13,510,001`. Proves `h_{K_10} = 1` (`δ_class(t=10) = 0` STRONG);
with `δ_unit(t=10) = 0` Legendre sweep, `t = 10` is `GRH=0` (PARI Phase 2 not
run in sharded loop). Now `8/17` curves `GRH=0` (`t = 3..10`).
(b) `drafts/r1_h2_pronic_inline.{lean,_check.log}` (`20,349` L, pure
Mathlib-only, zero `OAI`/`drafts.*` imports, `EXIT=0`, `0` errors, `0`
`sorry`/`sorryAx`, `4/4` std axioms; `5,049` linter warnings from verbatim
inlined repo files): unconditionally discharges
`SpectralPronicHyp.small_y_four_dvd`. Still owed: `t = 19` sharded 1-Mbit Lean
Branch A/B certs, GRH removal on `t ∈ [11,18]` (`δ_class = 0` or `kerPsiDim = 0`
or new method), global AG/Coleman/Stoll Lean bridges, and `OAI`
`large_t_four_dvd` assembly.
(xxxix) **`t = 19` Branch A 1-Mbit GMP pure-Lean sieve core & 8 standalone shards emitted (`3184e13` + shards; H2 still OPEN in Lean)**:
`drafts/t19_branchA_bitmask_core.{lean,_check.log}` (`754` L, `38` thms, standalone Mathlib-only, `EXIT=0` in `23.55s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `7/7` std axioms) + `drafts/gen_t19_branchA_lean_shards.py` (`301` L, `--self-test` PASSED, C preflight `survivors_le_610B=0`). Emitted `drafts/t19_branchA_shard_00.lean .. 07.lean` (`8` shards, `286.3 KiB` total, wheel-4 `W=60,060`, `735/735` residues, `7,350` 1-Mbit blocks). **8/8 GHA `heavy-slot.yml` `completed/success`** (`drafts/t19_branchA_8shards_aggregate.log`, runs `52623570935..52623598618`, head `7e9c5ac`, `EXIT:0`, `0` warn/err/`sorry`/`native_decide`): `shard_00..06` `13–17s`, `shard_07` `10s` (`120s` total kernel CPU, `~8.8 ms/block`). Single-file `t19_branchA_closed_grh0.lean` hit exit `143` on GHA; switched to `repo_deps` import-mode aggregator `drafts/t19_branchA_agg_grh0.lean` + `drafts/t19_branchA_imp_00..07.lean` (commit `743291a`, running GHA `52626215979`).
(xl) **`t = 3` (`p = 13`, `GRH=0`) global AG bridge VERIFIED — 15/26 fields of `T3GlobalAGBridgeP13` discharged! (H2 still OPEN in Lean)**:
`drafts/wall2_t3_global_bridge_p13.{lean,_check.log}` (`1,694` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `43/43` std axioms): discharges concrete `c₀, c₁ : ℤ_[13]` witnesses (`hc₀_unit`, `ortho_13_mod_p8` `[propext]`), concrete `13`-adic disk assignment + `w = u/13` uniformizer, explicit binomial power-series `a_pos/b_pos/a_neg/b_neg`, kernel-verified `8×8` `ZMod 2` Selmer matrix (`t3_finrank_ker_eq_one`, `Module.finrank (ZMod 2) Sel2 ≤ 1` from `h_{K_3}=1`), and reduces `T3GlobalAGBridgeP13` → `T3MinimalAGInterfaceP13` → `t3_p13_no_pos_goormaghtigh_of_minimal_ag`. (Also `scratch/t18_grh0_spectral_probe.md`: `max_q F_ex(18) = -0.005533` inside `Shape.hex`; bonus exact `√(c²-1)` cuts `t = 19` Branch B `3.8e14 → 1.04e14` at `q=7/4` or `8.62e13` at `q*=1.7377`.)
(xli) **`t = 19` Branch A (`2001 ≤ y ≤ 610,000,000,000`, `y ≡ 0 mod 12`) 100% END-TO-END MACHINE-CHECKED `GRH=0` IN PURE MATHLIB LEAN 4 (`H2` still OPEN)**:
`drafts/t19_branchA_agg_grh0_gha.log` (GHA run `52626215979`, `heavy-slot.yml` `repo_deps`, head `bfd24b8`, Lean `v4.34.1`, Mathlib `d13f23b7`): `10/10 REPO_DEP EXIT:0` (`bitmask_core` `8s`, `imp_00..06` `6–7s` ea, `imp_07` `2.7s`, `t19_spectral_tight_delta` `4.3s`) + `t19_branchA_agg_grh0.lean` `EXIT:0` in `19s`, `0` warn/err/`sorry`/`sorryAx`/`native_decide`, `16/16` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}` (`allBranchA_wheel4_complete`: `[propext]`; `t19_branchA_no_sol` & `t19_branchA_no_sol_of_ineq`: `[propext, Classical.choice, Quot.sound]`).
(xlii) **`t = 19` exact `√(c²-1)` spectral tightening VERIFIED — shrinks Branch B `3.65×` (`3.8e14 → 1.042e14` at `q=7/4`) (`H2` still OPEN)**:
`drafts/t19_spectral_tight_delta_v2.{lean,_check.log}` (standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `29/29` std axioms): `F19ExLB = 686435/10000000`, `overhead ≤ 1124055/1000000`, `ε_N=1/3000` cutoffs `yBoundA19_v2_211B = 211,000,000,000` (already covered 2.9× by `cee95d1`) and `yBoundB19_v2_bridge = 104,200,000,000,000` (`104e12` at `ε_N=1/6000`). Ready to wire into `spectral_ineq_of_primeSum_lower` without touching `h2_spectral_bridge_full.lean`.
(xliii) **`t = 19` Branch B (`2001 ≤ y ≤ 104,200,000,000,000`, `y ≡ 8 mod 12`) grouped-mask pure-Lean core & 7 shards pushed + dispatched on GHA (`H2` still OPEN)**:
`drafts/t19_branchB_bitmask_core.{lean,_check.log}` (`EXIT=0` in `27.91s`, `0` err/warn/`sorry`/`native_decide`, `14/14` std axioms, `y%12=8 → y%36=20 → y%81∈{2,29,47,56}`) + `drafts/gen_t19_branchB_lean_shards.py` (C++ preflight: `0` survivors at `104.2T` in `8.81s`, `380T` in `19.84s`) + `drafts/t19_branchB_imp_00..06.lean` (`12.4 KiB` total, `735/735` W4 = `294,000` W81 = `58.49 Gbits`) + `drafts/t19_branchB_agg_grh0.lean`, dispatching via GHA `heavy-slot.yml` `repo_deps`.
(xliv) **ALL 7 remaining `GRH=0` curves `t = 4..10` Selmer matrix rank certs kernel-verified in pure Mathlib Lean 4 (`H2` still OPEN)**:
`drafts/wall2_grh0_t4_t10_selmer_certs.{lean,_check.log}` (`1,443` L, standalone Mathlib-only, `EXIT=0` in `25s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `19/19` std axioms): universal `NumberField (Kt t)` (`t≥2`) + bitmask `SelmerCert m n r` (`M*B=0, L*B=I_r, B*L+P*M=I_n` via pure `decide`) for `t=4 (14×14, r=1)`, `t=5 (15×15, r=2)`, `t=6 (16×16, r=3)`, `t=7 (18×18, r=1)`, `t=8 (28×28, r=3)`, `t=9 (32×32, r=4, h=2/Cl_S[2]=0)`, `t=10 (39×39, r=2)`. Together with `wall2_t3_global_bridge_p13.lean`, all `8/8` `GRH=0` curves `t=3..10` have kernel-verified `dim_F2 Sel^2(J_t) ≤ r_t`. (Note: `t=19` Branch B `imp_00` hit exit `143` at `8.36 Gbits` in run `52787533127`; benchmarking RSS now to resize shards. Also pushed `drafts/t19_closed_bridge_grh0.lean` at `c3748ed`, unchecked pending `oai=true`.)
(xlv) **ALL remaining 9 curves `t = 11..19[B]` (10 exports incl. `t16` Route B + `t16V3`, up to `56×56`) Selmer matrix rank certs kernel-verified in pure Mathlib Lean 4 (`H2` still OPEN)**:
`drafts/wall2_t11_t19_selmer_certs.{lean,_check.log}` (`1,924` L, standalone Mathlib-only, `EXIT=0` in `50.77s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `23/23` std axioms): `t11 (26×26, r=4)`, `t12 (39×39, r=7)`, `t13B (45×45, r=2)`, `t14 (47×47, r=6)`, `t15 (38×38, r=5)`, `t16 (56×56, r=2)`, `t16V3 (56×56, r=3, iso=2)`, `t17 (31×31, r=5, iso=2)`, `t18 (48×48, r=11)`, `t19B (52×52, r=6, iso=1)`. Matrix ranks are unconditional pure kernel `decide`; `selEquiv`/`Cl_S[2]=0` remains `GRH=1` for `t=11..18` & `c19` (`t=19[A/B]` closing `GRH=0` via spectral+sieve; resized 49-shard Branch B running on GHA `52788806694`, `9d1b49d`, RSS `~5.2 GB` vs `15 GiB`).
(xlvi) **`t = 4..7` (`GRH=0`) universal odd-prime `invSqrtSeries` + Coleman/disk/power-series bridges VERIFIED (`H2` still OPEN)**:
`drafts/wall2_grh0_t4_t7_coleman_bridge.{lean,_check.log}` (`3,147` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `66/66` std axioms): universal odd-prime `invSqrtSeries`, `fSeriesG_mul_sPosG_sq`, and `tinyIntegral` core discharging net `86` fields across `t=4 (p=5: 15, p=11: 20)`, `t=5 (p=5: 16)`, `t=6 (p=5: 20)`, `t=7 (p=5: 15)` (incl. `t5_reduction_u_mod5`, `t6_reduction_u_mod5`). (`t=19` Branch B `51/51 REPO_DEP EXIT:0` in `52788806694`; `h12` shadow fix `88b500d` running `52790691831`; `t19_closed_bridge_grh0` `oai=true` running `52790736315`.)
(xlvii) **`t = 19` (`C_19`, deg 37, genus 18) 100% CLOSED `GRH=0` ACROSS BOTH BRANCH A AND BRANCH B IN PURE MATHLIB LEAN 4 (`H2` still OPEN)**:
`drafts/t19_branchB_agg_grh0_gha.log` (GHA run `52790691831`, head `88b500d`, `heavy-slot.yml` `repo_deps`, Lean `v4.34.1`, Mathlib `d13f23b7`): `51/51 REPO_DEP EXIT:0` (`core` + `49` shards `imp_00..48` `1.19 Gb / ~5.15 GiB` ea + `t19_spectral_tight_delta_v2`) + `t19_branchB_agg_grh0.lean` `EXIT:0` in `7s` (`max_rss=5,284.2 MiB`), `0` warn/err/`sorry`/`sorryAx`/`native_decide`, `32/32` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}` (`allBranchB_w4_complete`: `[propext]`; `t19_branchB_no_sol`, `t19_branchB_no_sol_of_ineq`: std). **Now `9/17` curves `GRH=0` (`t=3..10, 19`); `t=13` is the sole `GRH=1` curve in Branch B, `t=11..18` overall.** (Note: `t11_t18_grh0_odlyzko_and_routes.md` discovered PARI drops Zimmert at `n=21` and `d=2` Poitou `g_cos` hits `B_0≈3.74e9` at `t=13` — `60,689×` below Minkowski, `~42 min` wall on 64 GHA shards!)
(xlviii) **ALL `8/8` `GRH=0` curves `t = 3..10` now have verified pure-Mathlib Coleman/disk/power-series bridges (`174` net fields discharged, `187/187` std axioms; `H2` still OPEN)**:
`drafts/wall2_grh0_t8_t10_coleman_bridge.{lean,_check.log}` (`3,236` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `78/78` std axioms): adds `strassmann_single_no_zero_v1`, `strassmann_two_diff_no_common_zero_v1`, `F_shift`, and discharges net `73` cert fields across `t=8 (p=7: 76→51, 25 net)`, `t=9 (p=5: 75→42, 33 net; h=2/Cl_S[2]=0, cond1=false noted)`, `t=10 (p=5: 27→12, 15 net)`.
(xlix) **🚨 CRITICAL HONESTY RETRACTION — `t = 10` Phase 1 `32/32` (`52617638809..52617755882`, `delta_certify_shard_t10.py`) IS VACUOUS (`H2` still OPEN)**:
PARI/GP `bnfisprincipal(bnf, pr, 0)` silently short-circuits to `[]~` without testing the ideal whenever `bnf.clgp[1] == 1` (verified on `K_10`, `K_13`, and forged `ℚ(√-5)` where non-principal `𝔭_2` returns `[]~`). `t = 3..8` and `t = 9` (`h=2`) ran genuine `bnfcertify` and are unaffected; `t = 19[A/B]` are pure-Mathlib Lean 4 and unaffected. **Corrected `GRH=0` scoreboard: `8/17` curves (`t = 3..9, 19`); `t = 10..18` (`9` curves) remain `GRH=1` pending genuine `flag=4` / `idealred`+FB-smoothness / real `bnfcertify`.** All prior `flag=0` `ms/prime` projections (`t10`/`t11`/`t13`) must be re-measured with genuine `flag=4` / `idealred`.
(l) **`t = 19` (`C_19`, deg 37, genus 18) 100% ELIMINATED END-TO-END INSIDE `BridgeInputsNoT19` (`oai=true`, `EXIT:0` on first try; `H2` still OPEN)**:
`drafts/t19_closed_bridge_grh0_gha.log` (GHA run `52790736315`, head `c3748ed`, `oai_rev=d8a83e95f278`): `7/7` OAI `EXIT:0`, `81/81 REPO_DEP EXIT:0`, target `EXIT:0` in `4s`, `0` errors, `0` `sorry`/`sorryAx`/`native_decide`, `2` non-fatal linter warnings (`lines 273, 428`), `164/164` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}` (`14/14` `T19ClosedBridgeGRH0.*`). Zero edits to `h2_spectral_bridge_full.lean`; `curve_A` formally shrunk to `6 ≤ t ≤ 18` and `curve_B` to `{7, 13}`.
(li) **`t = 10` (`K_10`, deg 19) `GRH=0` STRONG GENUINELY RE-CLOSED via `d = 2` Poitou (`g_cos`) + hybrid `long double` LLL + `nf`-only generator verifier (`H2` still OPEN)**:
`drafts/poitou_d2_t10_grh0_aggregate.log` (code `8e8c968`: `14` GHA runs `53035401369..53035445455` + `2` local 4-core runs `s03`/`s09` after GHA `apt-get` stall, same binary `8e8c968`): `16/16` shards exact partition `[2, 654,000,000]` at `L = 20.30` (`B0 <= exp(20.30)`), `primes = 33,990,608`, `ideals = 33,992,116` (`fast_lll = 33,971,645`, `first = 1,849`, `retry = 602`, `factored = 0`, `base_ok = 18,020`, `fge2 = 1,455`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`, `Q(√-5)` negative self-test PASS, zero `bnf` trust, zero `flag=0` short-circuit), `LHS = 4*sum_g = 55.111162197113` vs `RHS = 54.794155637862`, **`MARGIN = +0.317006559251` -> `2 ∤ h_{K_10}` `GRH=0` UNCONDITIONAL**. Paired with `drafts/delta_unit_legendre_t10_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 10` is genuinely `GRH=0` (`δ_class = 0, δ_unit = 0`). **Updated `GRH=0` scoreboard: `9/17` curves (`t = 3..10, 19`); `t = 11..18` remain `GRH=1` (`t = 13` 32 shards live at `d03e57f`).**
(lii) **HISTORIC MILESTONE — `t = 13` (`C_13`, deg 25, genus 12) `GRH=0` STRONG CLOSED — **100% OF BRANCH B (`t = 7, 13, 19`) IS NOW `GRH=0`!** (`H2` still OPEN)**:
`drafts/poitou_d2_t13_grh0_aggregate.log` (`32/32` GHA `heavy-slot.yml` runs `53036131143..53036216280`, `s20` re-dispatched as `53039880644`, code `d03e57f`, `0` local fallback shards!): exact partition `[2, 5,087,000,000]` at `L = 22.35` (`B0 <= exp(22.35)`), **`primes = 238,848,653`, `ideals = 238,855,204`** (`fast_lll = 238,819,637` (**`99.985%`**), `first = 4,080`, `retry = 11,484`, `factored = 0`, `base_ok = 20,003`, `fge2 = 3,731`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`, `Q(√-5)` negative self-test PASS, zero `bnf` trust on `> p_base`, `nf`-only generator check on `<= p_base`), `total_4core_sec = 32,090.0`, `LHS = 4*sum_g = 63.220823148867` vs `RHS = 63.033271824100`, **`MARGIN = +0.187551324767` -> `2 ∤ h_{K_13}` `GRH=0` UNCONDITIONAL**. Paired with `drafts/delta_unit_legendre_c13_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 13` is genuinely `GRH=0` (`δ_class = 0, δ_unit = 0`). **Updated `GRH=0` scoreboard: `10/17` curves (`t = 3..10, 13, 19`, ALL 3/3 `closed_small_t` & ALL 3/3 `curve_B`!!); only `7` curves (`t = 11, 12, 14..18`) remain `GRH=1`!**
(liii) **`t = 11` (`K_11`, deg 21, genus 10, `curve_A`) `GRH=0` STRONG CLOSED — `11/17` curves `GRH=0`! (`H2` still OPEN)**:
`drafts/poitou_d2_t11_grh0_aggregate.log` (`80/80` GHA `heavy-slot.yml` runs `53047507783..53047810704`, code `95666a6`, `0` failures, `0` stalls, `0` local fallback shards!): exact contiguous partition `[2, 75,600,000,000]` at `L = 25.05` (`B0 <= exp(25.05)`), **`primes = 3,149,600,532`, `ideals = 3,149,651,049`** (`fast_lll = 3,149,541,528` = `99.9965%`, `first = 72,496`, `retry = 10,066`, `base_ok = 26,959`, `fge2 = 12,193`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`), `318,421.2` 4-core sec (`88.45` runner-hr), `LHS = 4*sum_g = 67.719992750948` vs `RHS = 67.591148211216`, **`MARGIN = +0.128844539732` -> `2 ∤ h_{K_11}` `GRH=0` UNCONDITIONAL** (`VERDICT: PASS`). Paired with `drafts/delta_unit_legendre_t11_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 11` is genuinely `GRH=0` (`δ_class = 0, δ_unit = 0`). **Updated `GRH=0` scoreboard: `11/17` curves (`t = 3..11, 13, 19`); only `6` curves (`t = 12, 14..18`) remain `GRH=1`!**
(liv) **4-subagent swarm COMPLETE — ALL `11/11` `GRH=0` curves (`t = 3..11, 13, 19`) + `t = 12, 14` (`13/17` total) now have standalone pure-Mathlib Lean 4 Coleman bridges (`H2` still OPEN)**:
Doc-comment `GRH=0` updates (0 signature changes, re-verified `EXIT=0`, `0` err/warn): `drafts/wall2_t9_t10_t11_coleman_cert.lean` (`50/50` std axioms, `t = 10, 11` -> `GRH=0`), `drafts/wall2_t12_t13_t14_coleman_cert.lean` (`22/22` std axioms, `t = 13` -> `GRH=0`, `t = 12, 14` kept `GRH=1`). New verified bridges: `drafts/wall2_grh0_t11_t13_coleman_bridge.{lean,_check.log}` (`3,309` L, `183` thms, `EXIT=0`, `84/84` std axioms, `t = 11, 13` `GRH=0`) and `drafts/wall2_t12_t14_coleman_bridge.{lean,_check.log}` (`3,089` L, `EXIT=0`, `80/80` std axioms, `t = 12, 14` honestly `GRH=1`). Scratch probes: `t = 12` AVX2/sparse-CZ (`zimmert_k12_bench.c`) achieves `3.32×` speedup (`~524–715` 4-core hr at extrap `B_Z ≈ 5.12e11`; `Poitou d=2` infeasible at `16.6k–22.7k` hr); `nfsubfields` confirms `0` proper nontrivial subfields for `K_12, K_14..K_18`; inferred EMW Thm 3.5 `D12` crushes `t = 14..18` (`t = 15..18 < 2,000` at `C0 = 11.667`, `t = 14 ≤ 1.90e4`), pending primary EMW verification (`J_24` vs `Y*`, `C0_D12`) and `SL_2(ℤ[√3])` generalization of `Spectral.Flag.mat`.
(lv) **MILESTONE — ALL `17/17` curves (`t = 3..19`, incl. `t = 19` spectral+sieve `GRH=0`) now have standalone pure-Mathlib verified Lean 4 bridges + primary EMW/D12 audit (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
New verified bridges (`0` `drafts.*`/`OAI` imports, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, strictly std axioms, honestly **`GRH=1`** on `t = 15..18`): `drafts/wall2_t15_t16_coleman_bridge.{lean,_check.log}` (`3,714` L, `218` thms, `117/117` std axioms; fast `5×5` LU lift for `t = 15`, Stoll `Γ = ⟨D_0⟩` for `t = 16`) and `drafts/wall2_t17_t18_coleman_bridge.{lean,_check.log}` (`3,716` L, `201` thms, `93/93` std axioms; fast `5×5` and `11×11` LU lifts with zero `11!` expansion). Primary EMW Thm 3.5 / Pham `2612.03212v2` `D12` audit (`scratch/emw_d12_primary_audit.md`): true `D12` defect is `6 + 11 = 17` units of `R/12` (not `6`); optimal `m = n = 2t` (`β_2 = 0`, `β_3 = Y_n log 3`) collapses `t = 14..18` to `≤ 1` `1-Mbit` Lean block (`t = 17: 632`, `t = 18: 237`), while `t = 12` stays at `7.96e28` (infeasible for QR sieve); `SL_2(ℤ) → SL_2(ℤ[√3])` across `40` files in `openai/math` is genuinely required for unconditional `D12`; `Tariolle (arXiv:2612.26449)` treats Brocard–Ramanujan, not Goormaghtigh.
(lvi) **3-subagent wave COMPLETE — concrete `ℚ_2(z)` `P2LocalTie` + conditional `t = 14..18` `D12` Lean sieves + `OAI` `SL_2(ℤ[√3])` audit (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
`drafts/wall2_padic2_concrete_tie.{lean,_check.log}` (`2,307` L, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `48/48` std axioms): all-`t ≥ 2` totally ramified `2`-adic arithmetic, contraction Hensel square theorem, `U_1/U_1^2 ≅ (ZMod 2)^{2t}`, 4-class `C_t(ℚ_2)` cover, and `mkP2LocalTie_concrete` (remaining: concrete `β_j` tables for `t = 3..19`). `drafts/t14_t18_d12_sieve_closed.{lean,_check.log}` (`3,051` L, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `27/27` std axioms): unconditional `12 ∣ y` forcing + exact rational `D12` enclosures + pure `decide +kernel` QR bitmask sieves -> `t14_to_t18_no_sol_of_d12` (**conditional on open `D12SpectralHyp`**, does NOT remove `GRH=1` on `t = 14..18`). `scratch/oai_sl2_sqrt3_audit.md`: `67` `OAI` files (`22` A / `42` B / `3` C); **NO-GO** on in-place `SL_2(ℤ) → SL_2(ℤ[√3])` refactor of `Beal/` (inert-prime Frobenius swaps `ι₊ ↔ ι₋`).
(lvii) **3-subagent wave COMPLETE — concrete OddPrime/Selmer tie + standalone D12 fixed-interval core + `t = 12` closure decision memo (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
`drafts/wall2_oddprime_selmer_tie.{lean,_check.log}` (`1,444` L, `59` thms, `29` defs, `7` structures, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `46/46` std axioms): concrete `legendreChar`, verbatim `OddPrimeCert`/`OddPrimeLocalTie`/`P2Cert`/`P2LocalTie`/`SelmerBasisTie` mirror, `mkOddPrimeLocalTie_of_residue_norms`, compact bitmask `SelmerCert`, `mkSelmerBasisTie_of_cl_trivial`, and `concrete_descent_eq_d0_of_four_dvd`. `drafts/d12_spectral_core.{lean,_check.log}` (`1,285` L, `96` thms, `42` defs, `2` structures, `0` err/warn/`sorry`/`native_decide`, `33/33` std axioms, `EXIT=0` reported): `ZSqrt3`, `SL2ZSqrt3`/`D₁₂` geometry, Branch A `12 ∣ y` defect bounds (`6 + 11 = 17` units of `R/12`), and verbatim byte-matched mirror of `t14_t18_d12_sieve_closed.lean` `D12SpectralHyp` reducing `t = 14..18` to the single **OPEN** analytic leaf `D12GlobalSpectralBound` (does NOT close `R1.H2` or remove `GRH=1` on `t = 14..18`). `scratch/t12_closure_decision.md` (`scratch/t12_base_bench.gp`, `EXIT:0`): single-thread `bnfinit(g_24, 1) = 2.94 s` (`[2, 2e7]` base shard `0.97` wall-hr on 4× 1-thread GP); exact Zimmert (1981) Satz 2 unrecovered (`524–715` hr extrap); **new `GRH=0` higher-`d` Poitou option** (`d = 8`: `B_0 = 8.69e5`, `~3 min` 4× GP ⇒ `h_{K_12} ≤ 7`, `δ_class ≤ 2 = slack`; `d = 4`: `~1–2` hr ⇒ `δ_class ≤ 1`; `d = 3`: `~2.5–3.1` hr ⇒ `δ_class ≤ 1`) closes the **`t = 12` rank-bound leaf only**, NOT `σ/cond2` (`δ_class = 0`).
(lviii) **4-track wave — `t = 12` Poitou `d=8` `GRH=0` rank-bound PASS + `D12` local-global bridge + Wall 2 `GRH=0` concrete `β_j` tables + `R1.H2` master assembly (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
`drafts/poitou_d8_t12_grh0.gp` + `drafts/run_poitou_d8_t12.py` + `drafts/poitou_d8_t12_grh0_aggregate.log`: **`VERDICT: PASS`** (`[2, 1,000,000]`, `L = 25.40`, 4× 1-thread GP workers, `primes = 78,498`, `ideals = 78,596`, `bad = 0`, `selftest_ok = 1`, `disc_ok = 1`, `LHS = 43.179654` vs `RHS = 42.655200`, **`MARGIN = +0.524454`**, all `27/27` `S_fin` ideals incl. `30156950740058633` verified principal in `nf`); proves `h_{K_12} ≤ 7 ⇒ δ_class ≤ 2 = slack ⇒ rk J_12(ℚ) ≤ 9 < 11 = g` (`GRH=0`), NOT `δ_class = 0` or `t = 12` `σ/cond2`. `drafts/d12_local_global_bridge.{lean,_check.log}` (`2,106` L, `189` thms, `53` defs, `5` structs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `50/50` std axioms, byte-exact mirror of `d12_spectral_core.lean`): reduces `t = 14..18` `D12SpectralHyp` to **OPEN** `D12FixedIntervalSpectralInequality` (`[EMW, Thm 3.5]` over `ℚ(√3)`). `drafts/gen_wall2_grh0_beta_tables.py` + `drafts/wall2_grh0_beta_tables.{lean,_check.log}` (`4,772` L, `317` thms, `267` defs, `3` structs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `36/36` std axioms, `2m44s` default `maxRecDepth`): concrete mod-`256` Hensel square witnesses for all `10/10` `GRH=0` curves (`t = 3..11, 13`, `23/23` generators, `10/10` `d0`, `40/40` `C_t(ℚ_2)`, `t = 9` `p = 17` Legendre norms, `10/10` `{0, d0}` collapses). `drafts/r1_h2_master_assembly.{lean,_check.log}` (`3,144` L, `85` thms, `21` defs, `3` structs, dry-run-checked `EXIT=0`, `0` err/warn, stubbing only `R1H2PronicInline.small_y_four_dvd` pending `r1_h2_pronic_inline.olean` PID `1668599`): proves `spectralPronicHyp_of_hg`, `r1_h2_of_hg_and_curves`, and `r1_h2_of_hg_d12_and_reduced_curves` (`hg` explicit, **OPEN** `D12GlobalSpectralBound`).
(lix) **MILESTONE — stub-free `r1_h2_master_assembly` + all-`t ≥ 2` `gPoly` irreducibility/`K_t` + ALL `17/17` curves (`66/66` generators) concrete mod-`256` Hensel `β_j` tables (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
`drafts/r1_h2_master_assembly_check.log`: stub-free **`EXIT=0`, `0` err/warn, `9/9` std axioms** (`[propext, Classical.choice, Quot.sound]`) compiled against all 6 built `.olean`s incl. `r1_h2_pronic_inline.olean` (`hg` explicit, **OPEN** `D12GlobalSpectralBound`). `drafts/wall2_gpoly_irreducible.{lean,_check.log}` (`679` L, `19` Mathlib-only imports, `38` thms, `7` defs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `22/22` std axioms, `9.8s`): `gPoly t` irreducible over `ℤ` and `ℚ`, `Kt t = ℚ[X]/(g_{2t}(X))` of degree `2t - 1`, and total `2`-adic ramification for **all `t ≥ 2`**. `drafts/gen_wall2_t12_t19_beta_tables.py` + `drafts/wall2_t12_t19_beta_tables.{lean,_check.log}` (`11,737` L, `16` Mathlib-only imports, `345` proofs, `245` defs/structs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `0` `maxRecDepth`, `30/30` std axioms, `8m31s`): `t = 12, 14..18` (**`GRH=1`**) and `t = 19` (**`GRH=0`**), `43/43` generators (incl. unique half-integral `t = 16, j = 1`), `7/7` `d0`, `28/28` `C_t(ℚ_2)`, `7/7` `{0, d0}` collapses -> completes **`17/17` curves (`66/66` generators)** paired with `wall2_grh0_beta_tables.lean`.
(lx) **MILESTONE — End-to-end `R1.H2` 17-curve wiring + all-`t ≥ 2` `K_t ↪ PadicAlgCl 2` embedding (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**:
`drafts/r1_h2_complete_curve_wiring.{lean,_check.log}` (`422` L, `14` imports, `23` thms, `2` structs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `24/24` std axioms): wires all 17 curve bridges (`AllCurvesMinimalAG` and `ReducedCurvesMinimalAG` dropping `t = 14..18` via **OPEN** `D12FixedIntervalSpectralInequality`) directly into the exact `R1.H2` theorem statement (`hg` explicit, discharged in GHA `51516417282`; `t19a` invokes `C19_affine_u_eq_zero_of_cert_p11` directly at `u = 4 * y`; `t19b` clean `T19BranchBNoSol` leaf; `t = 12, 14..18` honestly **`GRH=1`**). `drafts/wall2_kt_padic2_embedding.{lean,_check.log}` (`954` L, `20` Mathlib-only imports, `61` thms, `19` defs, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `39/39` std axioms, `22.5s`): injective `embedKtPadic2 : Kt t →+* PadicAlgCl 2`, exact norms (`‖z‖ = ‖π‖^2`, `‖2‖ = ‖π‖^{2t-1}`, `‖d_0‖ = 1`), `List ℤ`/`List ℚ` evaluation compatibility, and `vpiGe` norm-valuation bridge for **all `t ≥ 2`**.

Dated delta 2026-12-25 (head `0e6abe2`; supersedes 2026-12-22
delta below where conflict): H2 OPEN, closes=0. (i) `Composed3Assembly`
(`drafts/composed3_assembly.lean`): GHA `oai_full` run `51516417282`
(2026-12-24, `EXIT:0`, 35m51s, `sorryAx=0`, standard axioms
`[propext, Classical.choice, Quot.sound]`) discharged both `hg`
(openai/math `d8a83e95f278`) and `pronic_large_t` (13-slot pronic
pipeline, `Lane1737PronicRemainder.pronic16_large_t` +
`Lane1747PronicWiring`), reducing `BridgeInputs` **5 → 3 fields
checked-quotable** (`BridgeInputs3`: `closed_small_t`, `curve_A`,
`curve_B`). All 3 remaining fields stay OPEN. (ii) `ht6`
(`y % 12 = 8 → t % 6 = 1`), `Odd y`, and `t = 2`: DISCHARGED
unconditionally in `drafts/r1_h2_ht6_uncond.lean` (locally Lean
4.34.1 verified `EXIT:0`, log `drafts/r1_h2_ht6_uncond_check.log`,
zero errors/warnings, standard axioms only). (iii)
`drafts/composed3_r1_h2.lean`: wiring prep (Lean-UNCHECKED pending
an `oai_full` slot) composing `Composed3Assembly` +
`r1_h2_ht6_uncond` to drop `ht6` and derive exact
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` from
`BridgeInputs3` alone.

Dated delta 2026-12-22 (lane129+130 fold, head `58a1236`;
supersedes lane124+125+126 delta below where conflict):
H2 OPEN, closes=0, delta_paid t9 only, 86/60 judgement
unchanged, promotions=0, C19 span 5/6. (i) Assembly:
closed_small_assembly DISCHARGED, 51200947078 EXIT:0 axioms
std 3/3 sorryAx=0 @f497984 (51197619657 EXIT:1 was sole
set_option-in-doc-comment parse error, proof elaborated
clean); apply landed BridgeInputs 6->5 in tree
(hg/pronic_large_t/closed_small_t/curve_A/curve_B);
bridge 51204205704 PASS EXIT:0 sorryAx=0 (lane131_1), fields=5 checked-quotable, so
fields=5 not yet checked-quotable; no other field discharged,
closed_small_t row 16 OPEN unchanged. 51194952623 zombie
NO-VERDICT, not a FAIL. (ii) Moonshot265 C19 fake-Selmer p=7
32/32 missing-coset (c5+c6=1) kill LIVE narrow, verified
lane130-1 EXIT:0, GRH-presupposed; span 5/6, gap as consumed
unchanged, no row moves. (iii) Lane128 delta/arch/t14/fusion/
pronic slots EXIT:1 real Lean errors (gamma :122, C13 :11,
arch :291); lane130-3 fixes in tree 58a1236 UNCHECKED pending
dispatch, delta/arch rows unmoved, no blind redispatch.
Unchecked shards move no row.

Dated delta 2026-12-22 (lane124+125+126 fold, head `8ff14b7`;
supersedes lane123-1 delta and unapplied lane126-10 patch where
conflict): H2 OPEN, closes=0, delta_paid t9 only, 86/60
unchanged, fields=6, promotions=0. (i) Delta t11/C13 hC
51180694468/51180700754 EXIT:0 (slot.logs unbanked, harvest-md
provenance), t14 wiring+FP bin cert EXIT:0, r4(ii) proof
written unchecked lane126_2 -- no delta row discharged;
linkage owed, BDF08 waiver-vs-fetch Jason's; t15/t16 margins
record-level alpha_reverified=0. (ii) t18 A3/D/AS-wiring
EXIT:0, redundant D EXIT:1 retired, merged+S1c NOT_RUN, cond2
row unmoved. (iii) Coleman C13 gate 51187575726 EXIT:0 banked,
L2 audit C13 PASS finite/code, t8 sat3=1 extension; rows 87-97
OPEN, promotions=0, logD5 blocked. (iv) Pronic wiring/BHV
consumer 51188284797 EXIT:0 std; Matveev/BHV/seq-bridge labels
whole. (v) Assembly target never ran, dep7 EXIT:1 at 499dadd,
dep7b 8ff14b7 unharvested; fields=6. (vi) C19 span 5/6,
isoUsed=0; killed-arm ledger drafts/lane127_10_status.md.
Unchecked shards move no row.

Dated delta 2026-12-22 (lane123-1 fold, solve121+moonshot244,
head `88b7b30`; supersedes lane122 delta below where they
conflict): H2 OPEN, closes=0, delta_paid t9 only, 86/60
judgement unchanged. (i) C19 iso DISCHARGED at finite layer
(solve121_c19iso 51168049992 RESULT+EXIT:0, isoUsed 1->0,
kerDimUpper 7->6=kerDim, exactTests105<cap120, cap400 moot,
GRH=1): any row citing C19 isoUsed=1/kerDimUpper=7 or a
cap400 decision owed is superseded; span 5/6 gap c5+c6=1 and
cond2 relabel-by-successor-spec remain. (ii) BridgeInputs
7->6: curve_B_small discharged 51168232789 EXIT:0 standard
axioms and applied c95ce64 (6 fields in tree); post-apply
bridge recheck owed, no other field discharged. t18
nodup_pi 8/8 EXIT:0 (propext+Quot), bridge integration owed.
(iii) moonshot244 saturation LIVE 4/5 verified EXIT:0 plus
solve121_sat EXIT:0 discharging t18 ell=5 (11/11): Coleman-
prime saturation discharged for all full-span slices
C13/t12/t15/t17/t18 (basis-Gamma, CAS certificate; LTS
transcription owed); C19 known-5 sat3=1, full-Gamma NA
span5/6. Promotions still 0, Coleman rows 87-97 OPEN,
slice_true_ann t7/t8/C13=1 is not a promotion. (iv) Poitou
hC 51170042640 EXIT:1 (check_certT10sub standard, 2 direction
bugs corrected 7b34ab4, not redispatched) and delta monolith
51168011512 cancelled/superseded move no delta row;
delta_paid=0 outside t9. C19 producers deg17 72/72, (16,8)
c0>0 half, solve121_c19 and solve121_moon killed EXIT:0.

Dated delta 2026-12-22 (lane122 fold, regenerated from
lane121 facts at head `0153376`; `drafts/lane121_status.patch`
stale, not applied): H2 OPEN, closes=0, delta_paid t9 only,
86/60 judgement unchanged. (i) Assembly: venue+step4 landed,
bridge 51164128146 EXIT:0, closed_mod4 discharged,
BridgeInputs 8->7 -- the only field discharged; 7 remain.
(ii) Coleman axioms 51161531698 EXIT:0 (19 thms, sorryAx=0)
discharges no §12 row: promotions=0, true_ann=0, rows 87-97
unchanged. (iii) C19 deg17 box exhausted 72/72, span 5/6
gap c5+c6=1; iso toy 51161922372 EXIT:0, isoUsed=1,
kerDimUpper=7 unchanged; C19 iso cap400 is a Jason decision
owed, not authorised by t17 cap400. (iv) t18 pilot
51161778531, Poitou 51161778678, delta t11/C13
51161626870/51161646300 all EXIT:1 with fixes ready
undispatched -- no row moves. cond2consume patch prep only.
(v) Moonshot247 KILLED, 248 audit PASS; moonshot244
saturation LIVE 4/5 is a CLAIM (af96c94) under lane122-7
verification -- no saturation row moves on a claim.

Dated delta 2026-12-22 (lane114+lane115+lane116+lane117 fold,
head `40163f3`): no row discharged by this fold; H2 open,
closes=0, nothing uploadable. (i) §12 rows 87-97 unchanged in
status (OPEN; 91 OPEN-PUBLISHED; 93/96/97 OPEN records):
labels 11/11 verbatim, labels_missing=0 presence only,
true_ann=0, promotions=0, row 98 still owed. Gen pins clean
(any "pin-drift/--apply-main owed" note superseded).
`emit_fused` + 6 audit fixes in scope copy only; fused 378
lines sha256 cdf94c94..., emit+check EXIT:0, verify 74/74,
Lean UNCHECKED, canonical target not on ref, dispatch NOT-RUN,
cert layer only (package_terms=0); main landing + Lean check
+ axioms + mutations owed before any promotion language.
Stale §12 citations corrected in this fold (see below).
(ii) t17 iso discharged at finite layer (51136831968
RESULT+EXIT:0, kerDim=kerDimUpper=5, isoUsed=0, GRH=1) and
enlarged-Gamma cond2 vacuous (pi2=im(sigma) 32=32, q=0,
mutations 111/111); bridge slots 51148214964/51148230432
SIGTERM 143, no verdict, not a FAIL -- Lean row owed, split
before redispatch. Any row citing t17 isoUsed=2 /
kerDimUpper=7 / exclusion halving as current is superseded;
delta_class, saturation, Coleman fusion owed, no closure,
never bare "cond2=1". (iii) Delta margins are not payments:
t15 +2.4883, t16 full-32/32 +2.2167, t14 +2.144 incl-S leave
delta_paid=0 outside t9; lane117 harness summary-level only,
record-level acceptance refused (shard logs unbanked).
Poitou import-fix + adapter Lean PASSED EXIT:0 as wiring
only; t10 cert literal emitted, frozen-ceiling defect
(corrected margin +8.887), checker fix + Lean check owed;
linkage fields (m1 BDF08-gated) + assembly consumption owed,
poitou_owed=1. (iv) Spans discharge no row: t18 11/11 (wave 1
19/19 EXIT:0, nodup_pi 0/8 SIGTERM no verdict, integration
owed), C19 5/6 (56/72 half-lanes, next 26+33, iso owed),
t12 7/7 via moonshot239 (GRH-conditional kernel; banking,
saturation, cond2 row, Coleman, delta owed). (v) Assembly
fields still 8; venue/step4 patches apply-ready, unapplied,
steps 6/7 log absent -- no assembly row moves.

Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691`
(Coleman t8 fused promotion labels adopted; 87-90, 92, 94, 95
OPEN, 91 OPEN-PUBLISHED, 93/96/97 OPEN records; header
amended to admit disposition/decision records; rKnown/
coeffVal deferred to emission, row 98 owed then). Adoption
flips presence only (labels_missing 11 -> 0); emission,
serialized Lean check, axioms, mutations still owed; t8 not
closed, H2 open, nothing uploadable.

Dated delta 2026-12-21 ~09:03 PST: assembly kill
`h2_y_mod4_eq2_kill.lean` CHECKED EXIT:0 on GitHub Actions
run 50852376977 after `Nat.prime_three` fix (supersedes
UNCHECKED/EXIT:1 lines; row 15 statement-match/wiring and
axioms scratch still owed, closes no leaf). Sage heavy-slot
kind APPLIED to `.github/workflows/heavy-slot.yml`
(micromamba Sage 10.10 pinned, YAML-valid; smoke dispatch
+ default-branch workflow copy still owed, no Coleman
production claim). `agents.md` Heavy-slot rule APPLIED
(:569; local serialization vs GHA parallel per-target,
contradiction closed). Pronic patches APPLIED, UNCHECKED:
`hensel_split_full.lean`→`hensel_split.lean` + quad import
uncommented, stale `import qadic_aligned`→`qadic_aligned_jay`
(composite_certs/helpers/trackB), BHV `Q ≠ 0` repair in
source+concatenated copies with call-site `pow_ne_zero`;
topo Lean check still owed, BHV remains OPEN-PUBLISHED.
H2 open ~81%/~55% judgement, nothing uploadable.

Evidence annex §11 added 2026-12-20 00:32 PST at head `14cc796` +
uncommitted work, folded from `drafts/status_2217.md` via
`drafts/docs_foldin_exec.md` §5 as amended by
`drafts/docs_foldin_exec2.md` §4, plus dated post-freeze deltas
noted in §11 (t5 v3 re-export landed; C19 halving toy queued, not
run). Dated delta 2026-12-20 ~01:20 PST (swarm13): t4 v3
uniformity re-export LANDED (uniformity debt discharged, P1/P3);
t6 cond2 PRODUCTION PASS (diag N=600 priced it, prod N=610
discharges the finite gate); t8 cond2 diagnostic N=1400 was
no-PASS-claim pricing only, production N=1280 then completed
verifier-ok and discharges the finite gate (P1). Dated delta
2026-12-20 ~01:24 PST (swarm14): t6/t8 bridge finite layer
DISCHARGED in Lean — `drafts/h2_stoll_cond2_bridge.lean`
(sha256 `2f5b94d1…c231`) check EXIT:0
(`drafts/check_20261220_cond2_bridge_t6t8.log`), axioms
⊆ {propext} (`drafts/check_20261220_cond2_t6t8_axioms.log`);
identification/theory/wiring remain OPEN (P1), no row closed
wholesale. Dated delta 2026-12-20 ~01:30 PST (swarm15): t5 disk
pin DISCHARGED (`drafts/t5_disk_pin.md`); t5 halving toy/calib
EXIT:0, diagnostic EXIT:4 x3 (N=460/500/590, guard/precision
refusal, no-PASS-claim) — t5 cond2 then OPEN, no PASS/prod claim at that delta (superseded swarm18 below, P1).
Dated delta 2026-12-20 ~01:49 PST (swarm16): C19 cond2 diag
finite layer LANDED as pricing only — toy/calib EXIT:0,
diag N=500 RESULT cond2=1 depth=1 |Y|=4 stable=1
constancy=mod8 calib=1 GRH=1 isoUsed=1 EXIT:0, Lmax=93
(no-PASS-claim; quote prod, never diag, as cond2 PASS);
prod N=200 (=ceil10(99+93)) launched 01:47 PST, no
RESULT/EXIT yet at this delta, Q-verifier not run —
prod/verifier/theory/GRH/iso remain OPEN (P1), no row
closed wholesale. Dated delta 2026-12-20 ~01:59 PST
(swarm17): C19 cond2 PRODUCTION finite layer DISCHARGED —
prod N=200 RESULT cond2=1 depth=1 |Y|=4 N=200/210
stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1 EXIT:0,
LMAX 91 (diag Lmax was 93; quote prod, never diag, as
the PASS), Q-verifier ok=1 VERIFY_EXIT:0; quote only as
"cond2=1 modulo GRH ambient + ALGEBRAIC-B2a iso row at
v=2 (true span 17/18, kerDimUpper=7) + B2a/S1a pairing
identification", never bare / never at C13 isoUsed=0
strength. Theory identification (S1a/S1b/S1c, Coleman),
GRH removal, iso-row resolution, Lean bridge/wiring
remain OPEN (P1/P7), no row closed wholesale. Dated delta 2026-12-20 ~02:06 PST
(swarm18): t5 cond2 PRODUCTION finite layer DISCHARGED —
diag N=1400 pricing-only no-PASS-claim LMAX 854; prod
N=900 (=ceil10(854+28+15)) RESULT cond2=1 depth=4 |Y|=4
N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown
isoUsed=0 EXIT:0 LMAX 851, Q-verifier ok=1
VERIFY_EXIT:0; quote prod, never diag. Scope: disk pin
X={y≡0 mod4} reps 4,8,…,32, i.e. `closed_small_t` slice
only, not all-y `h_zone3_t5`. Theory/identification
(S1a/S1b/S1c, Coleman, second kernel vector), Lean
bridge transcription/wiring remain OPEN (P1/P3), no row
closed wholesale. Dated delta 2026-12-20 ~02:09 PST
(swarm19): Coleman t8 p3 Stage-1 real row LANDED —
export RESULT exit=0 schema=coleman_d0/v2 gate=
alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
prec=10 guard_prec=15 stable=1 ortho=1 EXIT:0,
validator PASS_ALPHA0_UNIT / FULL_STAGE1_EXPORT
shape EXIT:0; Stage-1 necessary-not-sufficient,
not true-Ann, closes nothing (P4). t10 v3 full-basis
Selmer export DISCHARGED as GRH-conditional finite
gate — RESULT rank=37 kerDim=2 threshold=7 slack=5
kerDimUpper=2 certifyMode=0 certifyResult=0
sigma_rank=21/21 s=2=kerDim cond1=1 isoUsed=0
depUsed=0 EXIT:0, verifier PASS (0 errors,
3 warnings) VERIFY_EXIT:0; cond2 halving not yet
run, GRH/theory/Lean OPEN (P1), no row closed
wholesale.
Dated delta 2026-12-20 ~02:13 PST
(swarm20): t9 v3 full-basis export landed but Stoll
cond1 FAILS — RESULT rank=28 kerDim=4 threshold=6
slack=2 kerDimUpper=4 gate=PASS_threshold
certifyMode=0 certifyResult=0 sigma_rank=19/19
cond1=0 g0ok=1 isoUsed=0 depUsed=0 EXIT:0
(`drafts/pari_20261220_t9_selmer_v3.log`, json
`drafts/t9_selmer_fast_v3.json`), verifier PASS
(0 errors, 2 warnings) sigmaCols=4=kerDim s=4
VERIFY_EXIT:0 (`drafts/t9_v3_verify.log`).
kerSigmaDim=1, ker σ=⟨(1,0,1,1)⟩, d0Coords=
(1,0,0,1), σ(d0)≠0, rank σ=3<s=4: ker σ⊄⟨d0⟩.
sigma_rank=19/19 is rankAug (ambient pairing),
NOT rank σ — never quote it as σ full rank /
cond1 evidence at t9; verifier PASS and
gate=PASS_threshold certify shape/ker bound
only, neither overrides cond1=0. This supersedes
the 2026-12-19 fast-log cond1=1 line for t9
(`drafts/pari_20261219_t9_selmer_fast2.log`) and
any "all σ full rank cond1=1" summary as applied
to t9. Γ=⟨D0⟩ Stoll route is BLOCKED at t9:
cond2 halving, even if run and green, cannot
promote D0-only Coleman rows / saturation(⟨D0⟩)
without cond1; do not queue t9 halving as a
PASS path. Remedies are enlarged Γ (one extra
independent class with coordinates in
span{d0,(1,0,1,1)}\⟨d0⟩ relaxes cond1 by the
missing dimension), generator search / true-Ann
Coleman, MW sieve, or parked heavier machinery
(4-descent/CT, `drafts/branchA_marginal_ker_fallback.md`
§§3–6); GRH removal alone does not fix cond1
(certifying the same ambient leaves ker σ as
exported). cond1=0 is a finite F2 fact about the
exported (GRH-conditional ambient, clgp order 2)
σ; it does not prove t9 has no rational point /
extra rank / Sha class, and a smaller true Selmer
could in principle restore cond1 — but no such
certificate exists, so the finite layer as
exported does not discharge t9. No row closed
wholesale; rows 19/48/50 OPEN at t9.
Dated delta 2026-12-20 ~02:17 PST
(swarm21): t10 cond2 diag finite layer LANDED as
pricing only — toy/calib EXIT:0, diag N=2000
RESULT cond2=1 depth=4 |Y|=4 N=2000/2010 stable=1
constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0,
Lmax=1271 (max loss_from_N; T=48), export
`drafts/stoll_q_t10_diag_v6_n2000_export.json`
(no-PASS-claim; quote prod, never diag, as cond2
PASS); prod/Q-verifier/theory/GRH/Lean remain OPEN
(P1), no row closed wholesale. Dated delta 2026-12-20
~02:20 PST (swarm22): t10 cond2 PRODUCTION finite layer
DISCHARGED (GRH-conditional) — diag N=2000 pricing-only
no-PASS-claim Lmax=1271; prod N=1340
(=ceil10(1271+48+15)) RESULT cond2=1 depth=4 |Y|=4
N=1340/1350 stable=1 constancy=mod4 calib=1 GRH=1
isoUsed=0 EXIT:0 LMAX 1267
(`drafts/halving_t10_prod_v6_n1340_20261220.log`, export
`drafts/stoll_q_t10_export.json`), Q-verifier ok=1
VERIFY_EXIT:0 (`drafts/stoll_q_t10_verify.log`); quote
prod, never diag, and only with GRH-conditional label
(v3 certifyMode=0/certifyResult=0). Theory/identification
(S1a/S1b/S1c, Coleman), GRH removal, Lean
transcription/wiring remain OPEN (P1), no row closed
wholesale. Dated delta 2026-12-20 ~02:23 PST
(swarm23): t11 v3 full-basis export DISCHARGED as
GRH-conditional finite gate — RESULT rank=22 kerDim=4
threshold=8 slack=4 kerDimUpper=4 gate=PASS_threshold
certifyMode=0 certifyResult=0 sigma_rank=23/23 cond1=1
g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0
(`drafts/pari_20261220_t11_selmer_v3.log`, json
`drafts/t11_selmer_fast_v3.json`), verifier PASS
(0 errors, 2 warnings) sigmaCols=4=kerDim s=4
VERIFY_EXIT:0 (`drafts/t11_v3_verify.log`); cond1
quotable only GRH-conditional, s=4. t11 cond2
toy/calib EXIT:0 (pass=1/calib=1, preflight
kerSigmaDim=0 rankSigma=4), diag N=2100 launched
02:23 PST no-PASS-claim pricing, no RESULT/EXIT yet
at this delta — prod/Q-verifier/theory/GRH/Lean OPEN,
no cond2 PASS claim, no row closed wholesale.
Dated delta 2026-12-20 ~02:26 PST (swarm24):
t11 cond2 diag N=2100 ended EXIT:4, no RESULT
(`drafts/halving_t11_diag_v6_n2100_20261220.log`) —
guard/precision refusal, never a cond2 failure
and no cond2 PASS/cond2=0 claim: FAIL
stage=halve rep=16 depth=1 path=root/D0 deg_a=10
min_abs_prec=1104 loss_from_N=996 T=52, no
verified half in deg_w 0..10 (deg_w=9
PrecisionExhaustedError Mumford invariant,
deg_w=10 pp_divmod leading coeff abs_prec=27
< trust_floor T=52); NODE max loss_from_N=1464
(rep32 depth1) is not Lmax. Reprice owed per
`drafts/t11_halving_diag_pricing.md` EXIT:4 rule
(hidden-loss extraction incl. deg_w=10 embedded
diagnostic, per-depth increments + remaining
tree; deg_w<10 rejected-candidate losses
excluded), one-escalation-rung-max before any
second diag, no automatic rerun/+60 ladder/
widened tolerance/trust floor; prod/Q-verifier/
theory/GRH/Lean OPEN, no row closed wholesale.
t9 cond1=0 adjudicated GENUINE
(`drafts/t9_cond1_adjudication.md`): 2026-12-19
cond1=1 was void, not contradicted — fast σ was
⟨d0⟩-only s=1 (cond1 automatic, tested σ(d0)≠0
only), v3 s=4=kerDim finds v=(1,0,1,1)∈ker σ,
v∉⟨d0Coords=(1,0,0,1)⟩, rank σ=3, F2-recomputed
from JSON; M/ker/d0/witnesses identical across
runs, σ body byte-identical, caller Bmat the sole
σ-relevant diff; basis/test-row/exporter artefacts
ruled out. Standing caveats unchanged: GRH ambient
(clgp order 2) + B2a/S1a pairing identification;
independent raw-nfhilbert pair-check (adjudication
§4B, 38 calls) not yet run — until it lands cond1=0
quotable at v3-export strength with GRH+B2a labels.
Γ=⟨D0⟩ Stoll remains BLOCKED at t9; enlarged-Γ
(δ-image v class)/true-Ann route owed, halving
still not a PASS path. Dated delta 2026-12-20
~02:35 PST (swarm26): t11 cond2 diag escalation
N=4200 (one rung per `drafts/t11_diag_reprice.md`)
ended SECOND EXIT:4, no RESULT
(`drafts/halving_t11_diag_v6_n4200_20261220.log`) —
guard/precision refusal, never cond2 failure/PASS:
FAIL stage=halve rep=32 depth=1 path=root/D0
deg_a=10 min_abs_prec=2735 loss_from_N=1465 T=52,
pairing vec 0 (divisible), no verified half
deg_w 0..10 (deg_w=10 Cantor leading coeff
abs_prec=6<T=52; deg_w=9 rejected candidate,
embedded loss 1530 excluded). Hidden loss
4200−6=4194, saturated vs budget 4148 (lower
bound, censored); NODE max 3570 (rep16 depth1
double, that node now cleared) is not Lmax.
One-escalation rung spent: STOP-AND-REPORT —
no automatic second escalation/+60 ladder/
widened tolerance; further N needs new
main/Jason decision, forecast (Lmax≳3430)
falsified. Prod/Q-verifier/theory/GRH/Lean OPEN,
no row closed wholesale. Dated delta 2026-12-20
~02:40 PST (swarm27): t14 v3 full-basis export
DISCHARGED as GRH-conditional finite gate —
RESULT rank=41 kerDim=6 threshold=11 slack=5
kerDimUpper=6 gate=PASS_threshold
certifyMode=0 certifyResult=0 sigma_rank=29/29
cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1,[],[]] EXIT:0
(`drafts/pari_20261220_t14_selmer_v3.log`, json
`drafts/t14_selmer_fast_v3.json`), verifier PASS
(0 errors, 3 warnings) sigmaCols=6=kerDim s=6
VERIFY_EXIT:0 (`drafts/t14_v3_verify.log`);
cond1 quotable only GRH-conditional, s=6
(kerSigmaDim=0 in-log; sigma_rank=29/29 is
rankAug, not rank σ). Supersedes any
2026-12-19 fast-log t14 cond1 shorthand
(s<kerDim void). t14 cond2 halving NOT run:
priced conditional diag N=8000
(`drafts/t14_halving_diag_pricing.md`, written
pre-export) but its t11-veto gate remains, and
(swarm41) t12 prod loss-shift reconciliation
is now additionally owed before any t14
launch (t12 prod landed, exact-loss gate not
met, claim held — §11 P1 t12 bullet) —
no toy/calib/diag/prod/Q-verifier, no cond2
PASS claim, until documented main/Jason
decision lifts the t11 stop; theory/GRH/Lean
OPEN, no row closed wholesale. Dated delta 2026-12-20
~02:48 PST (swarm28): t15 v3 full-basis export
DISCHARGED as GRH-conditional finite gate —
RESULT rank=33 kerDim=5 threshold=12 slack=7
kerDimUpper=5 gate=PASS_threshold
certifyMode=0 certifyResult=0 sigma_rank=31/31
cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1,[],[]] EXIT:0
(`drafts/pari_20261220_t15_selmer_v3.log`, json
`drafts/t15_selmer_fast_v3.json`), verifier PASS
(0 errors, 3 warnings) sigmaCols=5=kerDim s=5
VERIFY_EXIT:0 (`drafts/t15_v3_verify.log`);
cond1 quotable only GRH-conditional, s=5
(kerSigmaDim=0 in-log; sigma_rank=31/31 is
rankAug, not rank σ). Norm-audit star
DISCHARGED: corrected normTest at
`drafts/t15_selmer_fast_v3.gp:706` + isoUsed=0
(export queue §0/§4 gate 5; no iso row needed).
Supersedes any 2026-12-19 fast-log t15 cond1
shorthand (s=1 ⟨d0⟩-only, void). t15 cond2
halving NOT run: priced conditional toy/calib
N=190 + diag N=9000/9010
(`drafts/t15_halving_diag_pricing.md`, written
pre-export; Gate A cond1+norm-audit now
cleared) but t11-veto Gate B + t12/t14 order
Gate C remain — no toy/calib/diag/prod/
Q-verifier, no cond2 PASS claim, until
documented main/Jason decision lifts the t11
stop; theory/GRH/Lean OPEN, no row closed
wholesale.
Dated delta 2026-12-20 ~03:02 PST (swarm29):
t16 v3 full-basis export DISCHARGED as
GRH-conditional, iso-upper finite gate —
RESULT rank=53 kerDim=3 threshold=13 slack=10
kerDimUpper=5 gate=PASS_threshold_iso_upper
certifyMode=0 certifyResult=0 sigma_rank=33/33
cond1=1 g0ok=1 isoUsed=2 depUsed=0
clgp=[1,[],[]] EXIT:0
(`drafts/pari_20261220_t16_selmer_v3.log`, json
`drafts/t16_selmer_fast_v3.json`), verifier PASS
(0 errors, 4 warnings) sigmaCols=3=kerDim s=3
VERIFY_EXIT:0 (`drafts/t16_v3_verify.log`);
cond1 quotable only GRH-conditional at s=3
with isoUsed=2 (kerSigmaDim=0 in-log;
sigma_rank=33/33 is rankAug, not rank σ).
Quote kerDimUpper=5 / honest slack 8, never
bare kerDim=3 at exactness strength: 2
ALGEBRAIC-B2a iso rows at v=2 (true span
13/15) are not proved in Im δ₂, so s=3 kernel
may be smaller than true Selmer — threshold
consumer safe (5≤13), exactness/cond2-trust
consumers gated on iso discharge (Route A
replacement re-export, s then ∈[3,5] and
cond1 re-earned, or written B2a acceptance;
`drafts/t16_halving_diag_pricing.md` Gate A).
Supersedes any 2026-12-19 fast-log t16 cond1
shorthand (s=1 ⟨d0⟩-only, void). t16 cond2
halving NOT run: priced conditional
toy/calib N=200 + diag N=10000/10010
(no-PASS-claim pricing) but iso Gate A +
t11-veto Gate C + t12/t14/t15 order remain —
no toy/calib/diag/prod/Q-verifier, no cond2
PASS claim, until iso discharged and
documented main/Jason decision lifts the
t11 stop; theory/GRH/Lean OPEN, no row
closed wholesale. Halving driver v7
CANDIDATE landed unrun:
`drafts/stoll_halving_v7.py` (sha256
`93922266…4816`, 5006 lines) implements
`drafts/halving_verify_fix_spec.md` — half
accepted by Stoll Prop. 5.1 hypothesis
certificate (u,v,w,r,s)+quotient witnesses,
multiplication-only residuals certified
zero mod 2^T with residual abs_prec≥T,
doubling_verified=false explicitly, no
Cantor double in acceptance/N pricing
(deletes the measured t11 amplifier:
rep32 depth1 double censored hidden
loss ≥4194 at N=4200). Candidate only:
no self-test/toy/calib/diag/prod log on
record at this delta, GP helper still
unexecuted per its header/CODE_VERSION,
Q-verifier cert-shape compatibility
unmeasured — v7 discharges no cond2 gate,
reprices no curve, and does not lift the
t11 stop; all cond2 PASSes above remain
v6-driver evidence, and any v7 tree is
pricing-only until toy/calib + diag +
prod + Q-verifier land under the standing
gates. Dated delta 2026-12-20 ~03:08 PST
(swarm31): t17 v3 full-basis export OWED —
first run (`drafts/pari_20261220_t17_selmer_v3.log`,
START 11:02:37Z, cap1800, s=5, iso-star) ends
mid-`gram2` at idx=17 with no RESULT/EXIT and
no JSON/verifier: cond1 at t17 is UNMEASURED,
no kerDim/kerDimUpper/cond1/isoUsed quote
exists yet, and the 2026-12-19 fast-log t17
shorthand remains void (s<kerDim). Retry1
(`drafts/pari_20261220_t17_selmer_v3_retry.log`,
11:07:30Z) is VOID, not a math result:
`timeout: failed to run command 'gp': No such
file or directory`, EXIT:127 — bare-PATH `gp`
again. Retry2
(`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
START 11:08:00Z, cap1800, exact
`gp=/home/hatch/miniforge3/envs/sage/bin/gp`,
script sha256 `2dfc778f…503e`, avail 723Mi
vs 300Mi gate) had reached only disc/index/
sign at this delta, no RESULT/EXIT yet.
SUPERSEDED same morning (swarm32): retry2
DISCHARGED the t17 v3 full-basis export as
GRH-conditional, iso-upper only — RESULT
t17_selmer schemaVersion=2 rank=26 kerDim=5
threshold=14 slack=9 kerDimUpper=7
gate=PASS_threshold_iso_upper Md0ok=1
kerEqD0=0 certOk=1 certifyMode=0
certifyResult=0 sigma_rank=35/35 cond1=1
g0ok=1 isoUsed=2 depUsed=0 clgp=[1, [], []]
EXIT:0 (`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
json `drafts/t17_selmer_fast_v3.json` sha256
`7c4f7f18…8769`), verifier PASS (0 errors,
4 warnings: GRH class/units; fieldDisc large
cofactor; 5 quadpair + 7 divpoly
exporter-asserted; 2 iso ALGEBRAIC-B2a, quote
kerDimUpper=kerDim+isoUsed not bare kerDim)
sigmaCols=5=kerDim s=5 ambientDim=31
VERIFY_EXIT:0 (`drafts/t17_v3_verify.log`);
in-log kerSigmaDim=0. Quote cond1 only with
s=5 + isoUsed=2 + GRH labels; kerDimUpper=7 /
honest slack 7, exactness/cond2-trust gated
on iso discharge/re-export s∈[5,7] or written
B2a acceptance; supersedes 2026-12-19 s<kerDim
shorthand. t17 cond2 halving NOT run, no row
closes wholesale. t18 v3 export OWED:
`drafts/pari_20261220_t18_selmer_v3.log`
START 2026-12-20T11:17:09Z cap1800 s=11 exact
`gp=/home/hatch/miniforge3/envs/sage/bin/gp`
script sha256 `e1ce6200…1530`, reached only
disc/index/sign at this delta — no RESULT/EXIT,
no `drafts/t18_selmer_fast_v3.json`, no verifier
log: cond1 at t18 UNMEASURED, no
kerDim/kerDimUpper/cond1/isoUsed quote yet
(2026-12-19 t18=11 shorthand not a v3 quote),
t18 cond2 not queueable as a PASS path until
RESULT+EXIT+JSON+verifier PASS land together
with s/cond1/isoUsed/kerDimUpper tokens. GP PATH obligation (standing,
re-earned the hard way): every CAS launch
uses the exact path
`~/miniforge3/envs/sage/bin/gp`, never bare
PATH `gp`; the START line records `gp=<exact
path>` and the launch preflight checks it is
executable, so a PATH failure is caught
before the cap clock and memory gate are
spent; a bare-`gp` EXIT:127 log is void
evidence, counts as no attempt on the math,
and must be labelled as such wherever the
retry chain is quoted. Estimate rejudge8
(`drafts/estimate_rejudge8_20261220.md`,
~03:02 PST, judgement not a result, H2 still
open): ~80% unconditional (74–86%) / ~53%
LTS-submittable (47–59%), up from rejudge7
~79%/~52% on t16 cond1=1 at s=3 isoUsed=2
plus v7 halving driver self-test 17/17
(driver only — supersedes the swarm29
"no self-test on record" line above; still
no v7 toy/calib/diag/prod tree, no cond2
row, t11 STOP softened not lifted). Dated delta 2026-12-20 ~03:42 PST
(swarm33): t18 v3 full-basis export DISCHARGED
as GRH-conditional finite gate, iso-clean —
RESULT rank=37 kerDim=11 threshold=15 slack=4
kerDimUpper=11 gate=PASS_threshold
certifyMode=0 certifyResult=0 sigma_rank=37/37
cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []] EXIT:0
(`drafts/pari_20261220_t18_selmer_v3.log`, json
`drafts/t18_selmer_fast_v3.json` sha256
`4ae025ab…0850`), verifier PASS (0 errors,
3 warnings: GRH class/units, fieldDisc cofactor,
6 quadpair+9 divpoly exporter-asserted)
sigmaCols=11=kerDim s=11 ambientDim=48
VERIFY_EXIT:0 (`drafts/t18_v3_verify.log`);
in-log kerSigmaDim=0. "GRH clean" here means
only the GRH label is cleanly recorded
(certifyMode=0/result=0) with isoUsed=0 — it is
NOT unconditional and NOT GRH-free; quote cond1
only GRH-conditional at s=11, kerDimUpper=11
exact (no iso inflation). Supersedes the
swarm32 t18 OWED/UNMEASURED lines and any
2026-12-19 t18 shorthand. t18 cond2 halving
NOT run; theory/GRH-removal/Lean OPEN, no row
closed wholesale. v7 BUG obligation OPEN:
self-test 17/17 EXIT:0
(`drafts/halving_v7_selftest_20261220.log`) and
t6 toy/calib v7 EXIT:0 do NOT clear v7 — t6
prod-N regression N=610
(`drafts/halving_t6_prod_v7_n610_20261220.log`)
FAILs EXIT:4 at first halve (rep4 depth0
root/D0): `halve_fn must return (half, HalfCert),
got un-unpackable result (cannot unpack
non-iterable Mumford object); an uncertified
half is never accepted`. Obligation: fix the
halve_fn return-shape wiring (every halve path
returns (half, HalfCert) or refuses), add a
regression covering the real t6 prod tree path
(not only synthetic/self-test oracles), then
re-run self-test + t6 toy/calib + t6 prod-N
regression + Q-verifier before any v7 diag/prod
claim on any curve; until then v7 discharges no
cond2 gate, reprices nothing, and does not lift
the t11 stop — all cond2 PASSes remain v6
evidence. Dated delta 2026-12-20 ~03:45 PST
(swarm34): v7 BUG DISCHARGED on t6/t8 prod-N
regression — supersedes the swarm33 "v7 BUG
obligation OPEN" paragraph above. Fixed driver
`drafts/stoll_halving_v7.py` sha256
`5aacec3d…a7f9` (halve_fn return-shape wiring:
every halve path returns (half, HalfCert) or
refuses); self-test re-run 17/17 EXIT:0
(`drafts/halving_v7_selftest_fix_20261220.log`);
t6 prod-N regression N=610 RESULT cond2=1 s=3
depth=4 |Y|=4 N=610/620 stable=1 constancy=mod4
calib=1 GRH=unknown isoUsed=0 EXIT:0
(`drafts/halving_t6_prod_v7_n610_retry_20261220.log`,
export `drafts/stoll_q_t6_v7_regression_export.json`
sha256 `6140a713…3965`), clearing the exact
rep4 depth0 root/D0 first-halve EXIT:4 failure;
t8 prod-N regression N=1280 RESULT cond2=1 s=3
depth=4 |Y|=4 N=1280/1290 stable=1 constancy=mod4
calib=1 GRH=unknown isoUsed=0 EXIT:0
(`drafts/halving_t8_prod_v7_n1280_20261220.log`,
export `drafts/stoll_q_t8_v7_regression_export.json`
sha256 `1278bb95…ce0`). Scope: bug/regression
discharge at already-priced v6 prod N only — these
reproduce, do not replace, the v6 t6/t8 cond2
finite gates, and discharge no new cond2 row.
Gate 3 OWED: cross-validation diag — cert
acceptance at every node where v6 double
acceptance held, disagreement fail-closed
(`drafts/cond2_queue_after_t18.md`,
`drafts/v7_regression_plan.md` §C); t6/t8 prod
regression is gate-3 material, not gate-3
discharge. Gate 4 OWED: v7 repricing — v6
double-loss columns void for v7 pricing, no
diag/prod N quoted from v6 losses, no silent
N-bump/retry at larger N (main/Jason decision).
Until gates 3/4 land (plus Q-verifier on the v7
exports and standing toy/calib/diag/prod order
per curve), v7 discharges no new cond2 gate,
reprices no curve, and does not lift the t11
stop; theory/GRH/Lean OPEN, no row closed
wholesale. Dated delta 2026-12-20 ~03:55 PST
(swarm35): t11 v7 diag DISCHARGED as pricing
only — supersedes the swarm34 "does not lift
the t11 stop / reprices no curve" state for
this one authorised diag, and no further.
Toy v7 N=150 pass=1 EXIT:0
(`drafts/halving_t11_toy_v7_20261220.log`),
calib v7 N=150 calib=1 EXIT:0
(`drafts/halving_t11_calib_v7_20261220.log`),
diag v7 N=4200/4210 RESULT cond2=1 s=4
depth=4 |Y|=4 stable=1 constancy=mod4
calib=1 GRH=1 isoUsed=0 EXIT:0
(`drafts/halving_t11_diag_v7_n4200_20261220.log`,
export `drafts/stoll_q_t11_diag_v7_n4200_export.json`
sha256 `cf035121…1541`, driver sha256
`5aacec3d…a7f9`). Quote diag + GRH-conditional
in the same sentence, never prod / never a
cond2 PASS row: this is the gate-4 pricing
measurement (`drafts/t11_v7_diag_pricing.md`,
`drafts/t11_v7_diag_decision.md`), not
production. Measured losses (both stability
trees pooled, binding rep32 root/D0…):
L_half=3919 (depth3 half), L_Q+D0=L_pairing=
3958 (depth4 pairing, min_abs_prec=242),
L_cert_res=3941 (=4200−259, min residual
abs_prec 259 ≥ T=52; verify NODE
loss_from_N=3919 is the half's loss, not
L_cert), L_cert_wit=3806 (=4200−394).
Gate-4 prod price: ceil10(T+max+guard)=
ceil10(52+3958+10)=4020 on the t11-sheet
guard=10, or 4030 under the queue +15
convention (`drafts/cond2_queue_after_t18.md`
§2) — main must ratify guard before any prod
launch; prod itself is unauthorised/unrun,
no auto-queue. VERIFIER obligation OPEN and
now binding: Q-verifier on the diag export
FAILs ok=0 VERIFY_EXIT:1
(`drafts/stoll_q_t11_diag_v7_verify.log`):
30 FAILs, nodes 16–45 "non-root node not
doubling-verified", RESULT claimed=1
excluded=0 consistent=0 — the verifier still
requires v6 doubling_verified, while v7
exports doubling_verified=false explicitly
with stoll51-cert-v1 half certs (full cert
witnesses not exported, header). Obligation:
teach the Q-verifier the v7 cert shape —
accept a non-root node iff half_verified via
stoll51-cert-v1 with cert_residual_min_abs_prec
≥ T (fail-closed on missing cert fields /
residual < T / doubling_verified absent-or-
ambiguous), rerun on this diag export to
ok=1 VERIFY_EXIT:0 before any t11 prod claim
(same FAIL pattern on t6/t8/t10 v7 verify
logs is verifier-shape, not driver, evidence);
independent residual recomputation from
exported witnesses remains future work, so a
shape-only verifier pass must not be quoted
at v6 doubling-verified strength. Theory/
identification, GRH removal, Lean OPEN, no
row closed wholesale. Dated delta 2026-12-20 ~05:56 PST (swarm42): t12 cond2 prod
claim ALLOWED, superseding every "claim HELD / reconciliation
owed" line below (rows 19/50, §11 P1) — reconciliation
`drafts/t12_loss_shift_reconcile.md` §0: prod loss ≤ diag loss
at all 280 NODE lines (per-depth prod {0:115,1:873,2:1460,
3:1869,4:1889} Lmax=1889 cert_min=100 T=56 vs diag
{0:116,1:875,2:1464,3:1876,4:1896} Lmax=1896), benign
sqrt-Newton sawtooth (C19/t10 precedent), exact-loss gate
`t12_prod_queue_exact.md` §3.2 superseded by C19 §4 gate
(min_abs_prec≥T, pairing/Y/depth identity, verifier ok=1,
prod Lmax verbatim), no rerun/reprice/N change. Allowed
ceiling verbatim in substance: "t12 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=1970/1980 stable=1,
constancy=mod4, calib=1, EXIT:0, Q-verifier ok=1 —
GRH-conditional, Stage-1/halving not true-Ann, isoUsed=0,
halve acceptance driver-trust (cert witnesses unexported)"
+ loss sentence above; diag 1896 pricing-only, never prod's
number; never t12/Branch A/H2 closed. t14 cond2 diag LANDED
pricing-only, prod OWED via retry1, superseding "t14 cond2
not run" below: toy/calib v7 N=180 EXIT:0; diag attempt1
N=6680 EXIT:124 cap1800, no RESULT/export (first tree
complete, max loss 2432, stability tree died depth1 —
censored, no claim); diag retry1 N=2800/2810 RESULT
cond2=1 s=6 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1
GRH=1 isoUsed=0 EXIT:0
(`drafts/halving_t14_diag_v7_n2800_retry1_20261220.log`,
export sha256 `5860c636…89a98`), Q-verifier ok=1
VERIFY_EXIT:0 shape-only
(`drafts/stoll_q_t14_diag_v7_n2800_retry1_verify.log`),
per-depth losses {0:134,1:1118,2:1892,3:2421,4:2426}
Lmax=2426, prod price Np=ceil10(64+2426+15)=2510 — diag
is no-PASS-claim pricing, never quote as prod/PASS. Prod
attempt1 N=2510 DEAD no-EXIT (stopped 13:53:20Z mid
depth0 rep4 halve, no RESULT/export/process; restart/
parent death, not cond2 fail/PASS); prod retry1 same
N=2510/caps launched 13:56:41Z
(`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`),
no RESULT/EXIT at this delta — t14 prod/Q-verifier claim
OWED until RESULT+EXIT:0+export+verifier ok=1 land
together under benign-tolerance loss gate
(Lmax_prod≤Lmax_diag+15, minprec≥64, Y equal).
Dated delta 2026-12-20 ~06:08 PST (swarm43): t14 cond2
prod LANDED, claim QUOTABLE under benign-tolerance gate,
superseding every "prod retry1 owed/running, no prod PASS
claim yet" line below (rows 19/50, §11 P1) — prod retry1
N=2510/2520 RESULT stoll_q t=14 s=6 cond2=1
tag=q_computed depth=4 |Y|=4 stable=1 constancy=mod4
calib=1 GRH=1 isoUsed=0 EXIT:0 wall~681s
(`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`,
export `drafts/stoll_q_t14_export.json` sha256
`44ae5462…1362`), Q-verifier RESULT t=14 s=6 rankSigma=6
cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0 shape-only
(`drafts/stoll_q_t14_prod_v7_verify_20261220.log`).
Loss gate met benignly, no exact-loss demand: prod
per-depth {0:134,1:1117,2:1891,3:2420,4:2425}
Lmax=2425 vs diag {0:134,1:1118,2:1892,3:2421,4:2426}
Lmax=2426 (2425≤2426+15), minprec=95≥T=64,
Y_equal=True, acceptance overall True, excluded=[]
(main NOTE 14:08Z in prod log); diag 2426 pricing-only,
never prod's number. Allowed ceiling verbatim in
substance: "t14 cond2 q_computed PASS (v7 prod retry1),
depth 4, |Y|=4, N=2510/2520 stable=1, constancy=mod4,
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional,
Stage-1/halving not true-Ann, isoUsed=0, halve
acceptance driver-trust (cert witnesses unexported)"
+ loss sentence above; never t14/Branch A/H2 closed.
t15 is next cond2 slot, NOT run at this delta: diag
repriced N=3460/3470 (`drafts/next_slots_after_t14diag.md`
§2, ceil10(68+1.3·(29/27)·2426); toy/calib N=190 first,
T=68, stale N=7180/9000 prices superseded, prod forecast
~2690 never auto-queued) — diag when run is pricing-only
no-PASS-claim, prod priced from t15's own Lmax as
ceil10(68+Lmax+15); t15 cond1 s=5 GRH-conditional +
norm-audit star as below. Ceilings
(standing, t12/t14 and family): GRH ceiling — every
cond1/cond2 quote at certifyMode=0/certifyResult=0 /
GRH=1 curves (incl. t12, t14) is GRH-conditional only,
never unconditional/GRH-free/closed; GRH removal is a
separate owed gate and does not by itself supply theory/
true-Ann/Lean. Stage-1 ceiling — halving/Stage-1 exports
are necessary-not-sufficient finite gates, not Coleman
true-Ann, not curve/Branch/H2 closure; Q-verifier ok=1 is
shape-only (residuals/halving/tree not recomputed, cert
witnesses unexported, driver-trust), never residual-/
doubling-verified strength. Theory identification
(S1a/S1b/S1c, Coleman), GRH removal, Lean transcription/
wiring OPEN; no row closed wholesale. Dated delta
2026-12-20 ~06:24 PST (swarm45): t15 cond2 diag
EXIT:4, hidden loss 4024, fork owed — superseding
every "t15 cond2 not run / next slot" line below
(rows 19/50, §11 P1). Chain: toy/calib v7 N=190
EXIT:0 (pass=1/calib=1); diag attempt1 N=3460 dead
no-RESULT/no-EXIT (runtime restart, void, partial
NODEs establish nothing); retry1 toy/calib v7 N=190
EXIT:0 (`drafts/halving_t15_{toy,calib}_v7_retry1_20261220.log`),
diag retry1 N=3460 cap1800
(=ceil10(68+1.3·(29/27)·2426), T=68, budget 3392)
ended EXIT:4, no RESULT/export/Q-verifier
(`drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`):
FAIL stage=halve rep=32 depth=1 path=root/D0
deg_a=14 min_abs_prec=743 loss_from_N=2717 T=68,
pairing vec 0 (divisible), no certificate-verified
half deg_w 0..14 (deg_w=14 candidate
min_abs_prec=-564<T=68, embedded hidden loss
3460−(−564)=4024; deg_w=13 diagnostic loss 2821
is a rejected candidate, excluded). Ceilings:
EXIT:4 is guard/precision refusal, never cond2
failure/cond2=0/PASS; hidden 4024 is a censored
lower bound saturated vs budget 3392, NOT Lmax,
and NODE max 2717 (rep32 depth1) is not Lmax
either — depths 2–4 unmeasured, so no Lmax, no
prod price (ceil10(68+Lmax+15) inapplicable),
no prod/Q-verifier claim, diag was pricing-only
no-PASS-claim in any case. No automatic rerun/
escalation ladder/+60/widened tolerance/trust
floor: next step is a documented main/Jason fork
decision (`drafts/t15_exit4_fork.md`, swarm45
draft in progress — options incl. larger-N diag,
worst-reps-only, structural diagnosis; none
authorised/launched at this delta). t15 cond1
unchanged: s=5=kerDim GRH-conditional
(certifyMode=0/result=0, isoUsed=0, norm-audit
star discharged); GRH ceiling and Stage-1
ceiling above apply verbatim (halving ≠
true-Ann/curve/Branch/H2 closure, Q-verifier
shape-only when it eventually runs); theory/
identification, GRH removal, Lean OPEN, no row
closed wholesale. Dated delta 2026-12-20 ~06:38 PST (swarm47):
Lean L1 LANDED — combined t5+C19 cond2 bridge extension
DISCHARGED at finite-layer ceiling, superseding every
"t5/C19 Lean bridge transcription owed / C19 not yet in
bridge" line below (rows 16/20/50, §11 P1).
`drafts/h2_stoll_cond2_bridge.lean` sha256
`bfa2782d…f13`, 40 theorems (C7/C13/t6/t8/t5/C19;
new `cond2_t5`/`cond2_t5_excluded`/
`im_sigma_t5_enumeration` + `cond2_c19`/
`cond2_c19_excluded`/`im_sigma_c19_enumeration`),
check EXIT:0 elapsed 23s
(`drafts/check_20261220_cond2_bridge_t5c19.log`),
axioms EXIT:0 (`drafts/check_20261220_cond2_t5c19_axioms.log`):
shape/cond1/ker_sigma/sigmaD0/im-enumeration axiom-free,
`cond2_*`/`cond2_*_excluded` propext-only (⊆{propext},
never round to "no axioms"). Ceilings, quote per curve
separately: t5 = zone3/`closed_small_t` slice only
(y>2000, 4∣y, reps 4,…,32), s=kerDim=2,
d0Coords=[0,1], unconditional via certifyMode/Result=2/1
(driver GRH=unknown), isoUsed=depUsed=0, second kernel
vector UNIDENTIFIED — not all-y `h_zone3_t5`;
C19 = s=kerDim=6, d0Coords=[1,0,1,0,0,0], GRH=true,
isoUsed=1, certify 0/0, quote kerDimUpper=7 never bare
kerDim=6, only modulo GRH ambient + ALGEBRAIC-B2a iso
row at v=2 + B2a/S1a identification, never at C13
strength. Finite layer only: neither t5 nor C19 closed,
cond2/bridge PASS closes no curve/slice/Branch/H2;
S1a/S1b/S1c identification, Coleman/true-Ann, GRH
removal (C19), and wiring into `closed_small_t`/
`curve_B` remain OPEN; t4 not in bridge (vacuity
recorded, selmer-only emit separate slot). No row
closed wholesale. Dated delta 2026-12-20 ~06:45 PST (swarm48): t11 cond2
prod LANDED, claim QUOTABLE under benign-tolerance gate,
superseding every "t11 prod unauthorised/unrun / main
decision on t11 prod/stop owed / prod/Q-verifier OPEN"
line below (rows 19/50, §11 P1) — prod v7 N=4030/4040
RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4
|Y|=4 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0 (`drafts/halving_t11_prod_v7_n4030_20261220.log`,
export `drafts/stoll_q_t11_export.json` sha256
`e0eef35b…314bde`), Q-verifier RESULT t=11 s=4
rankSigma=4 cond2=1 claimed=1 excluded=0 consistent=1
ok=1 VERIFY_EXIT:0 shape-only
(`drafts/stoll_q_t11_prod_v7_verify_20261220.log`).
Loss gate met benignly, no exact-loss demand
(`drafts/t11_prod_queue_v2.md` §4): prod per-depth
{0:259,1:2153,2:3377,3:3918,4:3957} Lmax=3957 vs diag
{0:259,1:2153,2:3377,3:3919,4:3958} Lmax=3958
(3957≤3958+15), cert_nodes=30 cert_min=90≥T=52,
worst-node min_abs_prec=73≥52, Y_equal=True,
acceptance overall True, excluded=[]; diag 3958
pricing-only, never prod's number; v6 EXIT:4 ladders
superseded by v7, never cond2 failure. Allowed ceiling
verbatim in substance: "t11 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=4030/4040 stable=1,
constancy=mod4, calib=1, EXIT:0, Q-verifier ok=1 —
GRH-conditional, Stage-1/halving not true-Ann,
isoUsed=0, halve acceptance driver-trust (cert
witnesses unexported), benign-tolerance loss gate
(Lmax_prod=3957 vs diag 3958)"; never t11/Branch A/H2
closed. Theory identification (S1a/S1b/S1c, Coleman),
GRH removal, Lean transcription/wiring OPEN; Q-verifier
shape-only (residuals/halving/tree not recomputed,
S1b residual recompute owed); no row closed wholesale.
Dated delta 2026-12-20 ~06:49 PST (swarm49): t12/t14
cond2 bridge finite rows LANDED — combined t12+t14
extension DISCHARGED at finite-layer ceiling,
superseding every "t12/t14 Lean transcription owed /
not yet in bridge" line below (rows 19/50, §11 P1).
`drafts/h2_stoll_cond2_bridge.lean` sha256
`c4ce0180…bf65`, 54 theorems
(C7/C13/t6/t8/t5/C19/t12/t14; new per curve
`shape_*`, `cond1_*`, `ker_sigma_*_trivial`,
`sigmaD0_*_eq`, `cond2_*`, `cond2_*_excluded`,
`im_sigma_*_enumeration` for *=t12,t14), check EXIT:0
elapsed 36s (`drafts/check_20261220_cond2_bridge_t12t14.log`),
axioms EXIT:0 elapsed 30s
(`drafts/check_20261220_cond2_t12t14_axioms.log`):
shape/cond1/ker_sigma/sigmaD0/im-enumeration
axiom-free, `cond2_t12`/`cond2_t12_excluded`/
`cond2_t14`/`cond2_t14_excluded` propext-only
(⊆{propext}, never round to "no axioms").
Ceilings, quote per curve separately, GRH label in
same sentence: t12 = s=kerDim=7, localDim=25,
d0Coords=[0,0,0,1,0,1,0], N=1970/1980, GRH=true,
isoUsed=depUsed=0, certifyMode/Result=0/0,
quotable only under amended gate (exact-loss gate
NOT met as written; benign sqrt-Newton sawtooth,
`drafts/t12_loss_shift_reconcile.md`); t14 =
s=kerDim=6, localDim=29, d0Coords=[0,1,1,0,0,0],
N=2510/2520, GRH=true, isoUsed=depUsed=0,
certifyMode/Result=0/0, quotable only under
benign-tolerance loss gate. Both: Stage-1/halving
not true-Ann, Q-verifier shape-only (residuals/
halving/tree not recomputed, S1b residual recompute
owed), driver-trust halve acceptance. Finite layer
only: neither t12 nor t14 closed, bridge PASS closes
no curve/Branch/H2, `curve_B` unchanged;
S1a/S1b/S1c identification, Coleman/true-Ann, GRH
removal, and wiring remain OPEN. No row closed
wholesale. Dated delta 2026-12-20 ~06:57 PST
(swarm51): t10/t11 cond2 bridge finite rows LANDED —
combined t10+t11 extension DISCHARGED at finite-layer
ceiling, superseding every "t10/t11 Lean transcription
owed / not yet in bridge" line below (rows 19/50,
§11 P1). `drafts/h2_stoll_cond2_bridge.lean` sha256
`dd0514a3…cb4dd`, 68 theorems
(C7/C13/t6/t8/t5/C19/t12/t14/t10/t11; new per curve
`shape_*`, `cond1_*`, `ker_sigma_*_trivial`,
`sigmaD0_*_eq`, `cond2_*`, `cond2_*_excluded`,
`im_sigma_*_enumeration` for *=t10,t11), check EXIT:0
elapsed 35s (`drafts/check_20261220_cond2_bridge_t10t11.log`),
axioms EXIT:0 elapsed 29s
(`drafts/check_20261220_cond2_t10t11_axioms.log`):
shape/cond1/ker_sigma/sigmaD0/im-enumeration
axiom-free, `cond2_t10`/`cond2_t10_excluded`/
`cond2_t11`/`cond2_t11_excluded` propext-only
(⊆{propext}, never round to "no axioms");
pre-registered mutations both fail as expected
MUT_EXIT 1 (`drafts/check_20261220_cond2_t10t11_mutations.log`:
t10 sigmaCols10 col1 flip breaks `sigmaD0_t10_eq`,
t11 qSet11 append col1 breaks `cond2_t11`).
Ceilings, quote per curve separately, GRH label in
same sentence: t10 = s=kerDim=2, localDim=21,
d0Coords=[1,1], N=1340/1350, GRH=true,
isoUsed=depUsed=0, certifyMode/Result=0/0
(v6 prod row; diag N=2000 pricing-only, never prod's
number); t11 = s=kerDim=4, localDim=23,
d0Coords=[1,0,1,0], N=4030/4040, GRH=true,
isoUsed=depUsed=0, certifyMode/Result=0/0,
quotable only under benign-tolerance loss gate
(prod Lmax=3957 vs diag 3958; v6 EXIT:4 ladders
superseded, never cond2 failure). Both: Stage-1/halving
not true-Ann, Q-verifier shape-only (residuals/
halving/tree not recomputed, S1b residual recompute
owed), driver-trust halve acceptance (cert witnesses
unexported). Finite layer only: neither t10 nor t11
closed, bridge PASS closes no curve/Branch/H2,
`curve_A` unchanged; S1a/S1b/S1c identification,
Coleman/true-Ann, GRH removal, and wiring remain
OPEN. No row closed wholesale.
Dated delta 2026-12-20 ~07:06 PST (swarm52): φ
δ_unit LANDED on every GRH-conditional curve —
superseding every "δ_unit unbounded / φ owed /
no δ evidence" line below (rows 19/20/50, §11 P7).
Pure-Python Legendre φ (`drafts/delta_unit_legendre.py`,
positive-only, Pmax=2000, cap 300s, provenance asserts
before rows, certificate rows re-verified in-script),
RESULT + EXIT:0 in each
`drafts/delta_unit_legendre_<curve>_20261220.log`:
rank φ = t, δ_unit^hi = 0 at t9 (rank 9, pmax_used 17),
t10 (10, 19), t11 (11, 17), t12 (12, 31), C13 (13, 19),
t14 (14, 31), t15 (15, 23), t16 (16, 29), t17 (17, 29),
t18 (18, 29), C19 (19, 19). The GRH-removal obligation
per curve is now exactly δ_class^hi ≤ honest slack
(= threshold − kerDimUpper; budget B = slack since
δ_unit^hi = 0): t9 ≤ 2, t10 ≤ 5, t11 ≤ 4, t12 ≤ 2,
C13 ≤ 8, t14 ≤ 5, t15 ≤ 7, t16 ≤ 8, t17 ≤ 7, t18 ≤ 4,
C19 ≤ 9. Tightest: t9/t12 at slack 2; t9 additionally
remains Γ=⟨D0⟩-blocked by cond1=0 whatever δ_class
does. Ceilings: φ pays the UNIT half only — δ_class is
still unbounded at every curve above, every GRH label
stands unchanged, and no curve/Branch/H2 closes on
this landing. A δ_class^hi ≤ slack landing would
close the rank-bound leaf only, PROVISIONAL until
computed-ambient injection (bridge B1/B2a) is proved;
the σ/Stoll route still needs δ = 0 total or a
per-field cond1/cond2 immunity proof — slack
absorption alone never de-conditions a cond1/cond2
quote. δ_class design is owed per field (GS arithmetic
redone per field, never transplanted from C13; any GS
number travels with its unproved 2-tower-finiteness
hypothesis in the same sentence); certify caps are
unchanged (expiries EXIT:124 stand, longer runs are a
Jason machine-commitment decision). t8 basis-factor
code audit LANDED (`drafts/t8_basis_code_audit.md`,
swarm51 9/10): raw-dot reading holds, shadow
c ≡ 19980 (mod 3¹⁰); 49707/11880 rejected as
double-fold / inverse-fold artefacts of the endpoint
factor ratio f₁₃/f₀ = 8192² — `basis_factor` was folded
into the D0 log row exactly once by the exporter
(`coleman_t8_export_fix.py` L311–313), kernel/alpha_full
coordinates are already ω-basis coordinates, pairing is
the plain dot. Exact-lift label L2 is thereby an
audited code fact; no re-export, no hand-patch of
19980; fused-cert transcription uses
`alphaFull8 = [1,0,…,0,19980]` with plain-dot finite
lemmas. Residual labels: Sage basis `X^i dX/(2V)` is a
repo pin (a common factor-2 error would cancel in c);
L1/L3 (D0 identity/sign/basepoint, pairing-form
identification) untouched; producer code version
matched by log/sha/shape, not git. t8 promotion state:
steps 1–2 (pivot/basis audit + exact lift α = ω₀ +
c·ω₁₃, c ∈ ℚ₃, v₃(c) = 3) landed; steps 3–5 OWED —
S1a/S1b/S1c theory labels (main-supplied, not invented),
single-row fused certificate (full length-14 row
mandatory, generator-transcribed), serialized main-only
Lean check EXIT:0 + standard-axiom gate. Ceiling
unchanged: "both halves landed, promotion owed" —
not true-Ann, not "t8 closed", promotions still 0;
cond2 prod landing does not by itself promote the row.
C13 verifiers PASS on record: Q-verifier RESULT t=13
s=2 rankSigma=2 cond2=1 claimed=1 excluded=0
consistent=1 ok=1 VERIFY_EXIT:0
(`drafts/stoll_q_c13_verify_20261220.log`), generic
Selmer verifier PASS 0 errors / 4 warnings VERIFY_EXIT:0
(`drafts/c13_selmer_verify_20261220.log`; ambientDim=45,
rank(M)=43, kerDim=2, threshold=10), verifier self-test
PASS failures=0
(`drafts/stoll_q_verifier_selftest_c13_20261220.log`).
Ceilings survive the PASSes: GRH-conditional
(certifyMode/Result=0/0); omitted model-bad prime [269]
is a completeness debt — omission must be justified
(269 rule) before import, and --canonical must not be
gated on (canonical FAIL = this known debt, not a new
failure); quadpair/divpoly witness certificates are
exporter-asserted (shape + norm-square recomputed only);
Stage-1/halving not true-Ann; `curve_B` does not shrink
on logs alone. Bridge header gates fold-in of the C13
verifier PASS is owed via the generator only (gate 1
C13 half discharged, C7 half open; gate 2 adjudication);
any bridge byte change re-owes serialized main Lean
check + axiom gate before a new bridge sha is quoted.
No row closed wholesale.
Dated delta 2026-12-20 ~07:10 PST (swarm53): bridge
C13 header-gate fold-in LANDED via the generator only,
superseding the swarm52 "fold-in owed" line above.
Gates 1–2 in `drafts/h2_stoll_cond2_bridge.lean` now
read: gate 1 C13 half DISCHARGED (independent
stoll_q_verifier PASS on record,
`drafts/stoll_q_c13_verify_20261220.log` ok=1 + self-test
PASS; generator does not assert it), C7 half OPEN — no
independent stoll_q_verifier.py PASS (+ mutation tests)
on the C7 export is on record yet, its internal
acceptance.overall = true remains exporter-asserted, and
that C7 verifier PASS is now the standing gate-1
obligation; gate 2 C13 Selmer verifier adjudicated
(generic verifier default mode PASS, 0 errors / 4
warnings, `drafts/c13_selmer_verify_20261220.log`).
Header-only diff: theorem bodies byte-identical to
bridge68, 68 theorems, bridge sha256 `f2709ae3…84f4`,
generator `0730899e…27b0`, generator --check PASS
byte-identical, serialized main Lean EXIT:0
(`drafts/check_20261220_cond2_bridge_c13gate.log`),
axiom gate EXIT:0, AXIOMS total=68 none=50 propext=18
other=0 (`drafts/check_20261220_cond2_c13gate_axioms.log`);
mutations not re-owed (bodies unchanged). Ceilings
survive the fold-in unchanged: C13 GRH-ambient,
[269] omitted-model-bad-prime completeness debt stands
(justify under the 269 rule before import; do NOT gate
on --canonical — canonical FAIL is that known debt),
exporter-asserted quadpair/divpoly certs, Stage-1 not
true-annihilator, C13 rows must not shrink `curve_B` on
these logs alone; finite layer only, closes no
curve/Branch/H2, not wired into `curve_B`.
δ_class shave obligations now priced per curve
(`drafts/delta_class_queue_v3.md`, swarm52 7/10): with
δ_unit^hi = 0 everywhere (swarm52 delta), the GS
d_GS bound — conditional on unproved 2-tower
finiteness, that hypothesis travelling in the same
sentence as any GS number, never quoted without it —
exceeds budget B = honest slack by the shave needed:
C13 shave 1 (B=8, d_GS=9), C19 shave 1 (B=9, d_GS=10),
t16 shave 2 (B=8, d_GS=10), t15 shave 2 (B=7, d_GS=9),
t10 shave 3 (B=5, d_GS=8), t17 shave 3 (B=7, d_GS=10),
t11 shave 4 (B=4, d_GS=8), t14 shave 4 (B=5, d_GS=9),
t18 shave 6 (B=4, d_GS=10), t9 shave 6 (B=2, d_GS=8;
computed clgp=[2] accounting flag — re-derive before
quoting, and cond1=0 blocks t9 regardless), t12 shave 7
(B=2, d_GS=9). Queue order is shave-needed, degree
tie-break (C13 → C19 → t16 → t15 → t10 → t17 →
t11/t14 diagnostic-only → t18/t9/t12 GS-dead), NOT
B-order. Route A s ≥ 2 at any field is gated on that
field's Slot V evidencing ker V ⊋ computed units
(dyadic candidate cap s ≤ 1 from computed units alone,
never assumed); S-unit identification owed per field
before δ_unit and δ_class halves are summed in one
claim. Even a paid shave closes the rank-bound leaf
only, PROVISIONAL on B1/B2a injection, conditional on
2-tower finiteness (unproved) where GS-derived; σ route
still needs δ = 0 total or immunity proof; no GRH label
moves on the shave arithmetic alone. Quotient/full
certify remains Jason-gated (t9 diagnostic first, no
cap extension). No row closed wholesale.
Dated delta 2026-12-20 ~07:19 PST (swarm55): C13
Slot V LANDED at the expected shape — RESULT
c13_valuations rankV=32 kerVdim=13 permBlock=1
unitValsZero=1 decPinned=1, EXIT:0
(`drafts/pari_20261220_c13_sgen_valuations_retry4.log`;
script `drafts/c13_sgen_valuations.gp` sha256
`4eb303cf…8982`). This discharges C13 S-unit
identification and pins the dec order for later
consumers; it does NOT by itself give any δ_class
bound, move any GRH label, or touch σ. The gated
next obligation is Slot GS per
`drafts/c13_slot_gs_script_design.md`: finalise the
script pinning this Slot V log, run the G5 negative
control first (own Slot V precondition; control
shave=1 aborts, no control log = no C13 run), and
only then the C13 GS slot. Even a successful
shave=1 RESULT would state δ_class^hi = 8 ONLY
conditional on unproved 2-tower finiteness — that
hypothesis in the same sentence as any such quote,
never dropped — together with δ_unit^hi = 0,
rank-bound route only, provisional on B1/B2a
injection, σ untouched, GRH label not removed.
Finiteness is not discharged by literature:
`drafts/finiteness_threshold_lit.md` kills the
root-discriminant threshold route at every field
(GRH version included), and
`drafts/route_b_literature.md` kills Route B c ≥ 2
as a literature correction (it is a λ ≥ 2 tower
property); neither creates a δ_class bound.
Bridge gate 1 is now DISCHARGED in both halves:
C7 independent stoll_q_verifier PASS on record
(RESULT t=7 s=1 rankSigma=1 cond2=1 claimed=1
excluded=0 consistent=1 ok=1, VERIFY_EXIT:0,
`drafts/stoll_q_c7_verify_20261220.log`; self-test
PASS failures=0 EXIT:0; mutations M1–M4 each
EXIT:1 with binding=sigmaMatrix /
sigmaD0/pi2Gamma / testLabels / selmerSha256
respectively, quoted per-mutation never bare,
`drafts/stoll_q_c7_mutations_20261220.log`; the
s=1 Y-flip is non-binding and not counted).
Folded via the generator only, header-only diff,
68 theorems, bridge sha256 `f9bfe6b5…0d38`,
generator `19b01bad…2670`, serialized main Lean
EXIT:0 (`drafts/check_20261220_cond2_bridge_c7gate.log`),
axiom gate EXIT:0, AXIOMS total=68 none=50
propext=18 other=0
(`drafts/check_20261220_cond2_c7gate_axioms.log`);
mutations of the bridge not re-owed (bodies
unchanged). Ceilings survive: C7 verifier PASS is
validation-only corroboration — the vacuity route
remains the C7 proof, S1b n/a, `curve_B` does not
shrink on logs alone; C13 ceilings unchanged
(GRH-ambient, [269] completeness debt, do NOT gate
on --canonical, exporter-asserted certs, Stage-1
not true-annihilator); finite layer only, closes
no curve/Branch/H2. No row closed wholesale.
Dated delta 2026-12-20 ~07:32 PST (swarm57):
C7 Slot V DISCHARGED — RESULT c7_valuations
rankV=11 kerVdim=7 permBlock=1 unitValsZero=1
decPinned=1 EXIT:0
(`drafts/pari_20261220_c7_sgen_valuations.log`
sha256 `b52d5727…d0ce`; script
`drafts/c7_sgen_valuations.gp` sha256
`5ee742f4…5cc`). This discharges the C7 S-unit
identification / dec-order pin that is the G5
negative control's own Slot V precondition; it
gives no δ_class bound, moves no GRH label
(C7 is the certified-δ=0 control field), and
touches no σ row. G5 negative control
DISCHARGED on retry2 only — RESULT
c7_gs_shaving_control shave=0
reason=u0-not-in-span dclass_hi=na
finiteness=open EXIT:0
(`drafts/pari_20261220_c7_gs_control_retry2.log`
sha256 `e0aa2afc…b17`; G1a calib_calls=24
gram_hilbert_ok=1, alpha0=-3
three_property_ok=1, G2 rankA=7 rankAug=8
solvable=0). Attempt1 and retry1 are VOID
syntax-defect logs (embedded braces / Matrix
constructor) despite EXIT:0 — in particular
attempt1's printed `shave=0
reason=all-symbols-plustrail` is spurious
parser fallout and must never be quoted as a
control result; EXIT:0 alone is never a GS
discharge, RESULT + clean stages are. Control
pass means only that the pipeline does not
falsely shave at the certified field; it proves
no C13 shave, no δ_class bound, and no
finiteness. Script-identity caveat: control
retry2 ran `drafts/c13_slot_gs.gp` sha256
`a9318c66…f`, the C13 run below pins sha256
`ab0a6975…684` — byte-identity of control vs
C13 script is NOT established on record, and
whether the diff is spec-only is an owed
adjudication before the control is quoted as
covering the C13 script. C13 Slot GS obligation
remains OPEN, dead log UNDECIDED:
`drafts/pari_20261220_c13_gs_shaving.log`
(START 2026-12-20T15:24:11Z, cap600, control=
retry2 shave=0) stops after G0 clgpOrder=1
fu=12 with no G1+ stage, no RESULT, and no
EXIT at this delta. That is neither shave=1,
shave=0, a GS failure, nor a PASS — no C13
shave/δ_class quote exists, and the log must
not be read as a decided outcome in either
direction. Owed: main adjudicates dead-vs-
still-running (process state, not log silence),
preserves the log as-is, and only then decides
any rerun (same pins/cap unless a documented
decision changes them; no silent cap extension,
no auto-relaunch on an undecided log).
Finiteness conditionality (standing, restated
because the control/C13 logs now carry the
token): `finiteness=open` in a RESULT line is
a label, not evidence. Even a future decided
C13 shave=1 would state δ_class^hi = 8 ONLY
conditional on unproved 2-tower finiteness —
that hypothesis in the same sentence as any
such quote, never dropped — together with
δ_unit^hi = 0, rank-bound route only,
provisional on B1/B2a injection, σ untouched,
GRH label not removed; a decided shave=0
leaves d_GS ≤ 9, likewise finiteness-
conditional, above slack 8, so the rank-bound
leaf stays open even conditionally. Finiteness
itself remains OPEN and not literature-
dischargeable on current evidence
(`drafts/finiteness_threshold_lit.md` threshold
route killed at every field, GRH version
included; `drafts/route_b_literature.md` Route
B c ≥ 2 killed as a literature correction);
neither the C7 control pass nor any GS shave
discharges it, and no GRH label moves until
δ_class ≤ slack is paid at unconditional
strength or finiteness is proved. No row
closed wholesale.
Dated delta 2026-12-20 ~07:44 PST (swarm59):
script-identity caveat RETIRED, superseding the
swarm57 "byte-identity NOT established / owed
adjudication" lines above —
`drafts/gs_script_sha_diff_adjudication.md`
(swarm58 6/10, read-only hash-verified
reconstruction): the complete diff between
control retry2 script sha256 `a9318c66…f` and
C13 script sha256 `ab0a6975…684` is the two
provenance-pin literals at lines 86–87
(`CONTROL_LOG` → retry2 log path,
`CONTROL_LOG_SHA` → `e0aa2afc…b17`); reverting
only those two literals in the `ab0a6975…` file
reproduces `a9318c66…f` exactly. No spec data,
stage logic, assert, or RESULT shape changed;
both pins are read only inside
`if(MODE == "c13", …)` as an abort-only
provenance gate that passed in the C13 log, so
retry2 shave=0 `reason=u0-not-in-span` IS
quotable as the negative control covering the
`ab0a6975…684` script, no control re-run owed
on account of this diff. Ceilings unchanged:
pipeline validation only, no C13 shave/δ_class
evidence, C13 dead log still UNDECIDED (no
RESULT/EXIT, neither shave=1 nor shave=0 nor
FAIL/PASS), finiteness conditionality standing
(any future GS number conditional on unproved
2-tower finiteness in the same sentence).
Heartbeat/control retry3 OWED, separate debt:
the heartbeat edit prescribed in
`drafts/c13_gs_death_diagnosis.md` §4 step 2
(per-call flushed `calib j=… k=…` lines in
G1a/G1b, semantics-preserving observability
only) has landed in `drafts/c13_slot_gs.gp`
(header-noted swarm58; script now sha256
`4fd8181d…ed7`, superseding BOTH `a9318c66…f`
and `ab0a6975…684` for any future run), but
no `drafts/pari_20261220_c7_gs_control_retry3.log`
and no C13 retry1 log are on record at this
delta, and `CONTROL_LOG`/`CONTROL_LOG_SHA`
still pin retry2. Owed before any C13 retry1:
control retry3 under the heartbeat bytes
(cap600, main-held, `test ! -e` guard, START
with pid/avail/memGate/resolved gp path/script
sha; required RESULT shave=0 EXIT:0 with
per-call calib heartbeat lines present, their
absence = edit not in run bytes = defect stop;
shave≠0/FAIL = abort, C13 not run), then
re-pin `CONTROL_LOG`/`CONTROL_LOG_SHA` from
retry3 (writer scope, script sha moves again)
and record the pin-only preimage check at
fold-in (revert pins → retry3 header hash;
mismatch = not pin-only, adjudicate before
quoting the control) — the retry3/C13 hash
pair differing by exactly the two pin literals
needs no new adjudication if that check is
recorded. Only then C13 retry1 under the
standing protocol (cap600 unchanged, hard
mem gate, main-held, heartbeat polling; no
silent cap extension, no auto-relaunch).
Fallback if main refuses the edit (external
heartbeat only) would leave `ab0a6975…684`
current and retry2 already covering it per the
adjudication, but the edit is on disk and
strongly preferred, so retry3 is the owed
path unless main records the fallback choice.
φ `ker_trivial` OWED: t10 φ generator
`drafts/gen_phi_bridge.py` has landed
(implements `drafts/phi_gen_prototype_exec.md`
with G1–G8 folded), but its header records
`ker_trivial` (exec §5, gap G5) NOT emitted —
the inverse witness and `inv_ok` are emitted,
deriving ker-triviality from `inv_ok` by
applying inverse rows is owed proof work
needing a parity/popcount lemma route
(induction on bits with fuel) in import-free
Lean, priced as an unknown, NOT silently
replaced by a 1024-case decide and not
misread as a decide shape defect if it stalls;
no `drafts/h2_phi_t10_bridge.lean` is on record
at this delta either. Ceilings: t10 φ finite
layer only, δ_unit^hi = 0 conditional on the
labelled inputs (absent from the emitted
file), δ_class open at t10 (honest slack B=5,
shave 3 owed conditional on unproved 2-tower
finiteness if GS-routed), σ/cond2 at t10 not
de-conditioned, GRH label unmoved, φ zero
submittable bytes until exec §8 acceptance
passes whole; `ker_trivial` landing alone
would close no δ/GRH/curve/Branch/H2 row.
No row closed wholesale.
Dated delta 2026-12-20 ~07:50 PST (swarm60):
MEM GATE UNREACHABLE — the 2.5 GiB MemAvailable
gate on the C13 GS rerun
(`drafts/c13_gs_death_diagnosis.md` §3) is
unreachable by any repo-side action and has
never been observed on this VM
(`drafts/mem_pressure_audit.md`, swarm59 9/10,
read-only probes 15:44–15:45 UTC): virtio
balloon holds 6,443,824 kB (79% of MemTotal
8,189,764 kB, identical ~7 h apart — host-set
target), effective guest RAM ≈1.75 GB, all
processes ~0.55 GB anon, idle MemAvailable
~180–240 MiB, zero-process ceiling
≈1.5 GB < 2.5 GiB, max recorded avail in
drafts logs 1957 MiB (windows 1843/1957;
normal band 300–480 MiB). Passing needs host
balloon deflation ≳1.0 GiB best-case /
≳2.3 GiB from current idle — outside repo
control, no ETA; quiescing swarm/killing
processes/dropping cache cannot produce it,
so the gate must never be quoted as
"wait/quiesce and retry". The audit does NOT
lower the gate: it stands until Jason/main
explicitly amend it, and C13 retry1 remains
blocked on BOTH that decision and the
heartbeat/control-retry3 debt above. Options
priced, none taken: (A) keep 2.5 GiB =
indefinite deferral, δ_class unbounded, GRH
labels unmoved; (B) recommended for approval
— MemAvailable ≥1024 MiB AND SwapFree
≥512 MiB at launch minute (inside observed
window band: wait-for-deflation-window, not
never), diagnosis protocol otherwise
unchanged (heartbeat edit + control retry3
first, main-held, trap, cap600, parisize
untouched, one heavy CAS, no concurrent
Lean) plus peak-RSS recording so the next
gate is priced from measurement; residual
risk if `nfhilbert` calibration touches
≳1 GiB resident is a decidable, priced death
(heartbeat+trap+RSS), unlike the first;
(C) ≥450 MiB launchable-ish, NOT recommended
— within noise of the undecided-death band,
a second death would not separate parent-end
from OOM; (D) platform RAM/balloon change,
the only route making 2.5 GiB (or 4 GiB
parisize gates) routinely passable. parisize
is a virtual stack cap, not resident — heavy
GP completions in the 300–480 MiB band do
not clear the C13 GS rerun (it died undecided
exactly there; no peak-RSS measurement for an
`nfhilbert` workload exists). Standing
disciplines owed whichever option is picked:
every CAS START header logs `avail=`,
`balloon=`, `swapFree=` re-read at launch
minute (avail moved 470→~200 MiB in ~9 min),
every heavy-CAS log ends with peak RSS, and
no future mem gate above ~1.9 GiB without a
platform change. φ GCD + KER DEBTS —
`drafts/gen_phi_bridge_audit.md` (swarm59
6/10, static audit; generator not run, no
`drafts/h2_phi_t10_bridge.lean` on record):
(1) gcd defect BLOCKING the serialized Lean
slot — Lean `modFuel` cancels the leading
term assuming a monic divisor but `gcdFuel`
feeds it non-monic remainders (Python
`fp_divmod` correctly uses `inv_lc`; the Lean
twin does not), so the deg-17 row's
irreducibility check is expected to exhaust
fuel and return the `[]` sentinel, failing
`rows_ok` as templated. Owed: normalise the
divisor to monic in `gcdFuel` (one-line fix,
audit §2.1) + re-audit the diff BEFORE the
serialized slot, else a fuel-exhaustion
failure will be misread as a decide-shape
defect. Caveat: non-monic deg-17 remainders
are guessed, not computed (no CAS/generator
run in the audit); if every remainder happens
monic this degrades to latent fragility —
fix still owed. (2) `ker_trivial` absent AND
orientation-mismatched, refining the swarm59
"priced as unknown" line above: emitted
`inv_ok` is M·N = I with `invMasks` = columns
of N, but kernel triviality applies inverse
ROWS (needs N·M = I / transposed row masks,
neither emitted nor stated; one-sided→
two-sided inverse is not free in import-free
Lean). `drafts/phi_ker_trivial_design.md`
(swarm59 7/10) closes the G5 sketch: emit
`invMasks[i]` as row i of N in combo form
(XOR of cert rows selected by `invMasks[i]`
= 2^i, i.e. N·M = I as masks), fuel-recursive
`dotF`/`xorF`/`comboF` with no core bitwise
API, `ker_trivial` + `ker_trivial_rows`
~100–140 lines shared routine (~15/curve),
hour-scale slot item, NOT an open unknown and
NOT a 1024-case decide. But the design is
unrun/unchecked and the generator does not
yet emit it: owed generator change (transpose
at emission, header orientation verbatim,
asserts `certMasks` all nonzero + every
column of N nonzero so M4's binding label is
earned), both theorems in the axiom gate,
both-pin check. Order owed: gcd fix first,
ker statement-shape/`invRowMasks` emission
decided before-or-after prototype and
recorded, then emit → `--check` → M6 →
serialized Lean (pre-registered cap) →
M1–M5 → docs fold; no emit/check/mutation/
Lean EXIT/timing/RSS/axiom result exists yet.
Ceilings: `inv_ok` alone proves a concrete
matrix identity — "rank 10 / kernel trivial
in Lean" is not quotable until `ker_trivial`
lands; t10 φ finite layer only, δ_unit^hi = 0
conditional on labelled inputs absent from
the emitted file, δ_class open at t10
(B = 5), σ/cond2 not de-conditioned, GRH
label unmoved, φ zero submittable bytes.
No row closed wholesale.
Dated delta 2026-12-20 ~07:55 PST (swarm61):
φ REFUSE BUG (spurious, generator-side) + MEM
DECISION OWED (brief landed, pick still Jason's).
(1) First φ generator run refused at row 0 —
`REFUSE row 0: p=5 divides a coefficient
denominator (out file untouched: sha256
before=None after=None)`
(`drafts/gen_phi_t10_20261220.log`) — and the
refusal is a BUG, not a math/input failure: the
assert read `p % den != 0`, which is false for
every p when den = 1 (denominators ⊆ {1,2} had
already passed); "p does not divide den" is
`den % p != 0`. Current generator bytes carry
the corrected `den % p != 0` assert plus the
swarm60-owed fixes in-template (`monicPoly`
normalisation in `gcdFuel`; combo-form
`inv_ok` N·M = I with `ker_trivial` /
`ker_trivial_rows` emitted, per
`drafts/phi_ker_trivial_design.md`), but at
this delta there is still NO rerun log, NO
`drafts/h2_phi_t10_bridge.lean`, NO `--check`,
mutation, Lean EXIT/timing/axiom result — so
gcd/ker are fixed-in-bytes, not discharged,
and "rank 10 / kernel trivial in Lean" remains
unquotable until emit → `--check` → M6 →
serialized Lean (main only, pre-registered
cap) → M1–M5 pass. Rule from the bug (generator
friction addendum): read every divisibility
assert aloud as "Y does not divide X" for
`X % Y != 0` and test the den = 1 edge before
the first run; audit found no other inverted
refuse assert. Ceilings unchanged: t10 φ
finite layer only, δ_unit^hi = 0 conditional
on labelled inputs absent from the emitted
file, δ_class open at t10 (B = 5), σ/cond2 not
de-conditioned, GRH label unmoved, φ zero
submittable bytes; the refuse says nothing
against the t10 inputs. (2) MEM-GATE DECISION
OWED: `drafts/mem_gate_decision_brief.md`
(swarm60 3/10) prices the swarm60 unreachable-
gate finding as a one-reply Jason pick —
"A" / "B" / "C" / "D" / "B+D", recommendation
B+D (B: MemAvailable ≥1024 MiB AND SwapFree
≥512 MiB at launch minute + peak-RSS recording,
protocol otherwise unchanged; D: parallel
platform RAM/balloon ask). Until Jason replies
the 2.5 GiB gate STANDS unamended — the brief
changes no gate — and the queue stays frozen
in order: C7 control retry3 (heartbeat bytes,
re-pin `CONTROL_LOG_SHA`; shave≠0/FAIL aborts
GS under any option) → C13 GS rerun (first
δ_class bound attempt, conditional on unproved
2-tower finiteness) → W1 Lean assembly on its
separate ≥300 MiB gate + B.5 fix, serialized
against CAS. Per-reply consequences are in the
brief §4; whichever option is picked, CAS START
headers log launch-minute `avail=`/`balloon=`/
`swapFree=` and heavy logs end with peak RSS.
No row closed wholesale.
Dated delta 2026-12-20 ~07:59 PST (swarm62):
φ EMIT + `--check` LANDED — supersedes the
swarm61 "NO rerun log, NO bridge, NO `--check`"
line; Lean/axioms/M1–M6 all still owed.
(1) Retry1 refused on a second generator-side
registry defect, again not a math/input
failure: `REFUSE h degrees [2, 2, 1, 1, 17, 3,
1, 2, 2, 1] != expected [2, 2, 1, 1, 17, 3, 2,
2, 2, 1] (out file untouched: sha256
before=None after=None)`
(`drafts/gen_phi_t10_retry1_20261220.log`) —
registry expected row 6 degree 2 was copied
from the design sheet, but pinned CERT_JSON
row 6 is h=[4, 1], degree 1 (sole mismatch;
p sequence, RESULT fields, Pmax, slack,
S_fin, certifyMode, denominators, pins
re-audited agreeing). Rule (generator
addendum swarm61b): registry expected values
are derived mechanically from the pinned
CERT_JSON/RESULT/export, never transcribed
from a design sheet. (2) Retry2 emitted:
`EMITTED drafts/h2_phi_t10_bridge.lean
bytes=21247 lines=600 sha256
9d857cb22edbcbb4e6add5da439bc43e426e8e7de8f
88d082250c62c230a17c4`
(`drafts/gen_phi_t10_retry2_20261220.log`),
and `--check` passed byte-identical at the
same sha256 (`CHECK OK … byte-identical`,
`drafts/gen_phi_t10_check_20261220.log`);
both shas re-verified against the files on
disk at this fold, generator
`drafts/gen_phi_bridge.py` sha256
`79f12dbd4fe8cfc8c03efeb3d7c3093a143c14f96c7
f36a77c95ec8655721244` (1476 lines). Honest
log-shape caveat: both logs are bare
one-liners — no START header, elapsed, or
EXIT line of the launch-card
(`drafts/phi_emit_launch_card.md` §1–§2)
shape — so the quotable evidence is the
EMITTED/CHECK OK lines plus on-disk sha
match, never an EXIT:0/timing claim.
Emitted text carries `inv_ok`, `ker_trivial`,
`ker_trivial_rows`, `rows_ok`, `shape_ok`,
`a0_row_ok`, `constants_ok` (namespace
`GoormaghtighH2PhiT10`), combo-form N·M = I
orientation and `monicPoly` gcd normalisation
in the emitted bytes, no `sorry`/`axiom`
token by grep — but none of it is
Lean-checked yet, so gcd/ker are
fixed-and-emitted, not discharged, and
"rank 10 / kernel trivial in Lean" remains
unquotable. (3) Owed, in order: M6 refusal
matrix (launch card §3, /tmp sentinels,
cap120 each: M6a flipped CERT_JSON bit and
M6b changed unit coefficient binding
`generator-refusal/sha-pin` — recomputation
wording unreachable behind the pin, never
quote it — M6c header token binding
`generator-refusal/token-scan`; any case
exiting 0/writing its sentinel/refusing
unnamed = stop before Lean) → serialized
Lean, main only, cap600, ≥300 MiB
MemAvailable gate re-read at launch minute,
`time -v` peak RSS + wall time logged
(`drafts/check_20261220_phi_t10_bridge.log`,
`test ! -e` guard; EXIT:124 = shape/timing
defect to reprice, never a silent cap raise;
any elaboration/`decide +kernel`/fuel failure
fixes the generator template and reruns
emit→check→M6→Lean whole under fresh log
names, emitted `.lean` never hand-edited) →
axiom gate same slot, cap600, scratch copy
only (`drafts/check_20261220_phi_t10_axioms.log`):
`#print axioms` on all seven theorems above,
pass = axioms ⊆ {none, propext} each,
`sorryAx`/`Lean.ofReduceBool`/Classical/Quot
anywhere = FAIL; both-pin disposition
(v4.34.1 here vs submission-pin v4.33.1
check or recorded deferral) owed in the slot
report → M1–M5 mutations, serialized,
binding-labelled (exec §8: M1
rows_ok/symbolMask mask-bit flip, M2
rows_ok/irreducible reducible deg-17 h, M3
rows_ok/gcd-fuel fuel=1 sentinel, M4 inv_ok
inverse-mask bit flip, M5 unitCoeffs2
coefficient change with honest non-binding
record if symbol-invisible) → docs fold with
ceiling whole. Ceilings unchanged: t10 φ
finite layer only, δ_unit^hi = 0 conditional
on labelled inputs absent from the emitted
file (unit identification, Dedekind rows,
symbol-is-Legendre incl. inverse-of-two
scaling, δ_unit bound fields all still owed
as labelled layer), δ_class open at t10
(B = 5, shave 3 conditional on unproved
2-tower finiteness if GS-routed), σ/cond2
not de-conditioned, GRH label unmoved, φ
zero submittable bytes until exec §9
acceptance passes whole. No row closed
wholesale.
Dated delta 2026-12-20 ~08:15 PST (swarm63):
CONTROL DISCHARGED, C13 GS TIMEOUT UNDECIDED
(redesign owed), φ LEAN OOM — superseding the
swarm59/61 "control retry3 owed / C13 retry1
blocked on mem-gate decision" and swarm62
"serialized Lean owed" lines above. (1) C7
control retry3 DISCHARGED under heartbeat bytes:
START 2026-12-20T16:04:26Z cap600 avail=6275Mi
swapFree=480Mi balloon=256Mi memGate=pass
(>=2560Mi) script sha256 `4fd8181d…ed7`
(`drafts/pari_20261220_c7_gs_control_retry3.log`
sha256 `a4245a99…7b24`): per-call `calib j=… k=…`
heartbeat lines present (24 calls, G1a
gram_hilbert_ok=1; G1b alpha0=-3
three_property_ok=1; G2 rankA=7 rankAug=8
solvable=0), RESULT c7_gs_shaving_control
shave=0 reason=u0-not-in-span dclass_hi=na
finiteness=open EXIT:0. The balloon had deflated
enough that the unamended 2.5 GiB gate passed at
launch minute — no gate amendment is recorded or
needed for this run, and the swarm60
"unreachable/never observed" line is superseded
as a present-tense claim (it remains the correct
record of the earlier band). Re-pin landed:
`CONTROL_LOG`/`CONTROL_LOG_SHA` now pin retry3,
script sha256 `dd825554…424d`; pin-only check
verified at this fold (reverting exactly the two
pin literals to retry2 path/sha reproduces
`4fd8181d…ed7`), so retry3 shave=0 covers the
C13 script with no new adjudication owed.
Ceilings unchanged: pipeline validation only —
no C13 shave, no δ_class bound, no finiteness,
no GRH label moves. (2) C13 GS retry1 TIMEOUT,
math UNDECIDED: START 2026-12-20T16:04:52Z
cap600 avail=6146Mi balloon=384Mi memGate=pass
script `dd825554…424d` control=retry3 shave=0
(`drafts/pari_20261220_c13_gs_shaving_retry1.log`
sha256 `53187fb5…5df`) reached Gminus1
(rankV=32) and G0 (clgpOrder=1 fu=12,
total_ms=1577), then EXIT:124 at cap with no
`calib` heartbeat line, no G1a stage, and no
RESULT. Since the heartbeat prints after each
`nfhilbert` call, the first G1a calibration call
(j=0,k=0) is not known to have returned in
~598s — that localisation is an inference from
print placement, not a logged fact. EXIT:124 is
a decided timeout and an undecided math outcome:
neither shave=1, shave=0, GS failure, nor PASS;
no δ_class^hi quote exists (any future one
still conditional on unproved 2-tower
finiteness in the same sentence), δ_class
remains unbounded at C13, GRH label unmoved,
σ untouched. REDESIGN OWED before any rerun:
no auto-relaunch of the same design and no
silent cap extension (cap change is a
main/Jason decision); owed design work is a
start-of-call heartbeat (print before, not only
after, each `nfhilbert`), a cheaper/split G1a
calibration (per-call caps, caching, or a
local-norm route replacing raw `nfhilbert` at
deg 25), and a priced cap from a single-call
measurement — a rerun that again dies inside
call 1 with no new information is a wasted slot.
Control need not be re-run unless the redesign
changes script bytes beyond pin literals, in
which case control-first applies again. (3) φ
t10 Lean OOM-KILLED, not checked: serialized
check cap600 reqFree=300Mi memGate=PASS
avail_kb=349824, bridge sha256 `9d857cb2…7c4`
as emitted, wall_s=73.04 peak_rss_kb=6014260
(~5.7 GiB) EXIT:-9
(`drafts/check_20261220_phi_t10_bridge.log`).
No theorem-level progress is logged, so the
memory culprit (suspected `rows_ok`
decide+kernel, per static audit) is unlocated,
not established; EXIT:-9 is neither a decide
failure, a shape defect, nor a PASS, and
"rank 10 / kernel trivial in Lean" remains
unquotable. Axiom gate and M1–M5 remain owed
behind a successful check; M6 status is not
changed by this log. The 300 MiB launch gate is
now measured-inadequate for this file class
(peak ~17x launch avail): no rerun of the same
bytes under that gate; owed is a repriced gate
from the measured peak and/or a generator
redesign (per-row `rows_ok` split / cheaper
certificate) decided before the next serialized
slot, main only. Ceilings unchanged: t10 φ
finite layer only, δ_unit^hi = 0 conditional on
labelled inputs absent from the file, δ_class
open at t10 (B = 5), σ/cond2 not
de-conditioned, GRH label unmoved, φ zero
submittable bytes. No row closed wholesale.
Dated delta 2026-12-20 ~08:24 PST (swarm64):
C19 Slot V DISCHARGED (GS-mirror precondition met);
GS SIGN ADJUDICATION OWED before any redesigned
C13/C19 GS slot is spent — superseding the P7
"other fields' Slot V still owed" line as applied
to C19 and the swarm63 generic "redesign owed"
state (redesign design has since landed, unrun).
(1) C19 Slot V: attempt1
(`drafts/pari_20261220_c19_sgen_valuations.log`)
is VOID — GP `***` syntax/input errors despite a
trailing EXIT:0; never quote it. Retry1
(`drafts/pari_20261220_c19_sgen_valuations_retry1.log`
sha256 `6dcc8a1b…a72b`, START
2026-12-20T16:17:34Z, cap300, script
`drafts/c19_sgen_valuations.gp` sha256
`80bddddf…7e40`, export pin `af8a7938…3286`):
sign=[1,18], |S_K|=33 dec places pinned,
RESULT c19_valuations rankV=33 kerVdim=19
permBlock=1 unitValsZero=1 decPinned=1 EXIT:0.
kerVdim=19 is exactly the expected unit span —
no extra ker V directions, so no Route A s≥2
evidence and the at-most-one-candidate arithmetic
stands. This discharges C19 S-unit identification
+ dec-order pin + the GS-mirror Slot V
precondition only: GRH-conditional ambient
provenance unchanged, no δ_class bound (C19
still owes δ_class^hi ≤ B=9, shave 1 conditional
on unproved 2-tower finiteness in the same
sentence as any such quote, kerDimUpper=7 never
bare kerDim=6, iso row at v=2 standing), σ/cond2
untouched, no GRH label moves. Slot V does not
discharge the G5/control disposition for the
mirror, and the C19 GS mirror remains behind the
C13 chain and item (2); it inherits no script by
analogy. (2) GS sign adjudication OWED (main):
`drafts/gs_g1a_redesign.md` (swarm63, design only,
authorises no run) replaces all 70 P2 `nfhilbert`
calls (G1a/G1b/G3) with fresh norm-image gram +
fresh coords + independent product-formula
reciprocity leg + `coord2(-3)=w0`, zero
`nfhilbert` in script, expected G1a ~32s at C13
(design estimate, unrun). Its §6 corollary is
the owed adjudication: under the current sign
gate the C13 outcome is shave=0 on both G2
branches — G2 unsolvable ⇒ shave=0
u0-not-in-span; G2 solvable ⇒ sign(α)<0 forced
(product formula: B_P2(α,a13)=1 by u0
definition, odd places tame, s_13=−1), so
shave=0 reason=sign and G4 is unreachable; the
square-ideal + α>0 + coord_P2(α)=u0 conditions
are mutually inconsistent at t odd, and the C7
control (same sign/norm pattern) cannot
discriminate the sign branch. The same corollary
applies to the C19 mirror (t=19 odd, a19 norm
−2, sign −1) before its GS design inherits this
script — C19's discharged Slot V precondition
does not answer it. Main must adjudicate before
spending the redesigned slot: (a) run it anyway
to decide membership and, if solvable, record
α/c as a narrow-class datum (ordinary-vs-narrow
labelling re-derived in the adjudication); (b)
re-derive the candidate line/sign condition
first (e.g. coord=0 with odd-valuation freedom
outside ker V, which Slot V ker=unit-span then
forecloses — Route A dead a priori, effort to
Route B/certify); or (c) both, in that order.
What must not happen: another slot spent
discovering shave=0 was predetermined, or a
sign-branch RESULT quoted as a near-miss. The
corollary is a design-sheet derivation, not a
RESULT: no C13/C19 shave or δ_class quote exists,
δ_class remains unbounded at both, finiteness
remains unproved and travels with any future GS
number, σ untouched, no GRH label moves;
control-first still applies if redesigned bytes
change beyond pin literals. No row closed
wholesale.
Dated delta 2026-12-20 ~08:32 PST (swarm65):
GS SIGN QUESTION DISCHARGED by adjudication
(`drafts/gs_sign_adjudication.md`, swarm64 1/10) —
superseding every "sign adjudication OWED / run-anyway
vs re-derive / narrow-class datum" line above and in
§11 P7. Verdict is stronger than the t-odd corollary:
Route A conditions (i) square ideal + (iii)
coord_P2(α)=u0 (nontrivial unramified dyadic class)
are inconsistent for ANY α∈K× at EVERY t, odd and
even. Proof on record: pairing (α,−1) forces α>0
(u0 pairs +1 with the unit −1 at P2, tame +1 at odd
places); pairing (α,a_t), a_t=x^t/2 with (a_t)=P2,
N(a_t)=(−1)^t·2, sign(a_t)=(−1)^t, forces
Hilbert_ℝ(α,a_t)=−1 — at t odd that demands α<0,
contradicting α>0; at t even it demands a_t<0, false.
Mechanism: P2 is principal (generated by a_t), so
every everywhere-unramified quadratic in this family
has coord_P2(α)=0 and α>0; the u0 line is the wrong
line, the paying line is coord=0. Sign condition
(ii) α>0 was intended and correct for ordinary (★)
— no sign flip rescues anything (α<0 with (i) and
coord∈{0,u0} is impossible outright), and the narrow
fallback is vacuous twice over: Cl⁺=Cl at r1=1
(−α narrow-principal whenever α is), and the α<0
branch is unreachable anyway. Route A obligations
are therefore VOID as δ slots / DEFECT-ONLY as run
outcomes, at t odd in particular and in fact at all
t: G2 "solvable" (u0∈span) or G3 "sign<0" /
shave=0 reason=sign in any correct-spec run is a
defect-stop (wrong w0, gram/coord drift, α∉ker V,
sign-ladder error — material for the v=2 local rows),
never a narrow datum, never a near-miss, never a
shave. Route A s=0 a priori from computed units at
every field (C7 control u0∉span is now theorem, not
evidence; C13/C19 shave-1 GS slots cannot certify
(★) via Route A and must not be spent as δ slots;
t15 (0,2) and t16 (1,1) combos die with Route A,
c=1 alone pays nowhere; shave-needed queue order is
moot for Route A and owed re-derivation for
Route B/certify/Slot V). (★) itself is NOT
disproved: a true coord-0 α would certify it, but
exhibiting one is the δ_class information itself,
not in the computed unit span. Remaining δ_class
obligations are UNCHANGED in budget and now
Route-A-free: δ_class^hi ≤ honest slack per curve
(t9≤2, t10≤5, t11≤4, t12≤2, C13≤8, t14≤5, t15≤7,
t16≤8, t17≤7, t18≤4, C19≤9; δ_unit^hi=0 landed
swarm52), rank-bound leaf only, provisional on
B1/B2a injection, σ route still needs δ=0 total or
immunity proof, every GS d_GS/shave number still
conditional on unproved 2-tower finiteness in the
same sentence as any quote, no GRH label moves.
Live routes owed: Route B relation shave (C13 c≥2
the only field where it pays alone — a λ≥2 tower
property to prove, NOT a literature discharge,
`drafts/route_b_literature.md`; C19 c≥4 recorded
dead), Jason-gated certify (caps unchanged, EXIT:124
expiries stand, no silent extension), immunity, or
a new method. Slot V still owed per remaining field
for S-unit identification (δ_unit summation) — that
purpose is untouched; its ker V contingency is
re-registered as {α∈ker V : coord(α)=0, α
nontrivial} + Legendre sweep (explicit unramified
quadratic), never the u0 coset. Optional, main's
call only: one redesigned-script run scored as
calibration/defect-audit (legs 1–4 pin dyadic
coord/gram conventions; forced outcome G2
unsolvable, shave=0 pre-registered), or a premise
audit (signature, unique P2, (a_t)=P2, sign(a_t),
u0 characterisation — each assertable in-script);
neither is a δ slot. No C13/C19 shave or δ_class
quote exists; δ_class unbounded at every curve;
σ/cond1/cond2 untouched; no row closed wholesale.
Dated delta 2026-12-20 ~08:55 PST (swarm68):
IMMUNITY OBLIGATIONS VOID as a weakening of δ = 0 —
immunity ⟺ δ_class = 0 (hence, δ_unit^hi = 0 landed
swarm52, ⟺ δ = 0 total), modulo the B1/B2a
identifications the immunity statement itself needs.
Superseding every "σ route still needs δ = 0 total or
immunity proof / live routes include immunity /
certify/immunity/new method" line above and in §11 P7,
and the swarm66 scoping headline "immunity is a real
weakening of δ = 0" (`drafts/immunity_scoping.md`
sha256 `1ed17283…ae76`). Evidence: mechanism 4a audit
(`drafts/immunity_4a_audit.md` sha256 `02f5204d…405f`,
swarm67 1/10) §§0/3/5 — under Sel_c ↪ Sel_true with
σ_true restricting to σ_c, betaSpan_v = Im δ_v, rows =
annihilator of the local condition,
(H^1(Q_v,J[2])/L_v)^∨ ≅ L_v, exported S/M fixed, and
δ_unit^hi = 0, Poitou–Tate/reciprocity plus the
square-matrix identity (K1, already run on exports, no
CAS slot: C13 ambientDim 45, localMatrix 45×45 rank 43,
s = 2, norm rows 7/7, local rows 38, leftKernelBasis
45×2; C19 52×52 rank 46, s = 6, kerDimUpper 7
isoUsed = 1, norm rows 8/8, local rows 44,
leftKernelBasis 52×6; dim P = dim coker φ0 = s) force
ψ = 0, q := dim Sel_true/Sel_c = dim ker ψ =
dim Cl_S(K)[2] = δ_class (computed Cl_S[2] trivial at
consumers), and σ(Q) ⊆ im σ_c: every missing class
direction lifts to a true Selmer direction whose local
profile already occurs among computed directions. So
q > 0 ⇒ (I1) fails (w − c ∈ ker σ_true ∖ ⟨d0⟩), (I2)
is moot, and immunity (I1)+(I2) ⟺ q = 0 ⟺ δ_class = 0.
There is no finite check on exported data proving
immunity short of proving δ_class = 0; enlarging S to
kill Cl_S[2] is certify in Selmer clothes, not an
immunity escape. Mechanism 4b
(`drafts/immunity_4b_c13_profile.md` sha256
`fd36683d…f61a`, swarm67 2/10) arithmetic stands —
C13 dim P = 2 = s, proj(P) = im σ_c, dim Im δ₂ = 12 —
but as immunity evidence it is VOID/no-information:
that reading is automatic whether q = 0 or
q = δ_class > 0 (4a corollary, inverting the scoping
§4b pre-registered "alive" reading), P controls im
only and never (I1), and the C13 [269] h-datum slot /
per-curve profile rollout must not be staffed as an
immunity decision (the [269] completeness debt itself
is unchanged; restoring [269] reapplies the argument
to the restored S). Mechanism 4c Cassels–Tate
(`drafts/immunity_4c_cassels_tate.md` sha256
`e5b14126…a8a4fb`, swarm67 3/10) is killed
independently in both directions — wrong quotient
(Sha[2]/div, Y absent from every CT formula),
countermodels with identical CT data realising I1
failure / I2 failure / immunity, and circularity plus
forced-zero vacuity at s = 2 prototypes (C13/t10); CT
/ ρ / parity never appears as immunity evidence (CT
keeps only its separate rank/Sha role after a true
Selmer basis exists). Caveats travel with the
equivalence, all pre-existing debts: if B1/B2a fails,
4a/4b are still dead as stated and immunity must be
restated before any mechanism is staffed — no branch
resurrects a weaker check; C13 conclusion is about
exported S/M with [269] named; iso rows (C19
isoUsed = 1, t16/t17 isoUsed = 2, quote kerDimUpper
never bare kerDim) leave 4a dead as stated until iso
discharge, after which the argument applies; a
δ_unit retraction would downgrade to "unproved", still
not staffable. Disposition: NO standalone immunity
obligation, queue, kill test, or per-curve staffing
remains at any curve — consumers C13/C19/t10/t11/t12/
t14 carry immunity only at δ_class = 0 strength (a
Lean `SigmaImmunity`-style field, if ever added, is a
δ_class = 0-strength labelled hypothesis, never
priced cheaper than certify/GRH discharge); t9 stays
immunity-impossible (cond1 = 0), t15–t18 gain no
immunity slot when cond2 lands (no weakening exists
to staff), C7/t5/t6/t8 need none. Remaining σ
de-conditioning routes are exactly δ_class = 0
(Jason-gated certify, caps unchanged, EXIT:124
expiries stand / a new class bound at strength 0) or
an explicitly GRH-conditional ship decision;
δ_class^hi ≤ honest slack remains rank-bound leaf
only, provisional on B1/B2a injection, GS numbers
conditional on unproved 2-tower finiteness in the
same sentence, and never de-conditions a cond1/cond2
quote. δ_class is still unbounded at every curve, all
GRH labels stand unchanged, σ/cond1/cond2 untouched,
no row closed wholesale.
Dated delta 2026-12-20 ~09:12 PST (swarm71):
B2a/B2b DESIGN OBLIGATIONS SPLIT — design sheets
landed, nothing discharged, no Lean instance exists
for either field, no label moves. Sources:
`drafts/b2a_field_design.md` (swarm70 1/10) and
`drafts/b2b_b3_field_design.md` (swarm70 2/10),
mirroring B1-design discipline (strength named per
use, parameters not existentials, abstract true data,
no GRH in the type, per-curve/strength recording);
where older sheets differ on B2a/B2b spelling, these
sheets win. Every bare "B2a"/"B2b" obligation below
and in §11 P8 is henceforth read at the split
strength its consumer needs — a discharge at one
strength must never be quoted at the other.
B2a (exported rows = true local conditions) splits
into B2a-ker (ker M = preimage of true Selmer
condition under B1 `toTrue`; all the rank-bound /
fake-Selmer-dim route needs, with B1-weak + B2b +
B3) and B2a-rows (exported rows and Gram/pairing
data are the true local maps / Hilbert-symbol
pairings; what σ/Stoll consumes, S1a rests on it).
B2a-ker does NOT imply B2a-rows (same kernel,
different pairings); pairing calibration on
representatives is not kernel exactness. Within
either strength three sub-debts are separate fields,
failing independently: `rows_sound` (no exported
row cuts below the true condition — the sub-debt
iso-completion rows put at risk), `rows_complete`
(every true condition at an exported prime is cut
out), `omitted_complete` (primes outside exported
S impose nothing further; at C13 this is the [269]
debt as a named missing field — 269 divides poly
disc, not field disc — discharged only by 269-rule
justification for exported S or by S enlargement,
which is a new B1+B2a instance pair; an instance
for S never transfers to S∪{269}). Designed shape:
`LocalRowsExact` with S, row index set, `isoCount`
as parameters (never existentially hidden), sound/
complete/omitted as separate fields, B2a-rows a
separate structure (factorisation + pairing field),
no GRH and no B1 in the type (GRH is a property of
a discharge; B1 consumed by name/strength:
rank-bound B1-weak + B2a-ker, σ B1-strong +
B2a-rows), true local data abstract — exported
matrix never defines it, transcription never assumes
the identification definitionally. Iso rows scoped
in the statement, not flagged in a comment: where
`isoCount > 0`, `rows_sound` is unavailable for the
full M; honest instance is M with completion rows
removed, consumer quotes `kerDimUpper` (C19 1 row
v=2, true span 17/18, upper 7 never bare 6; t16
2 rows, upper 5 vs threshold 13; t17 2 rows, upper
7 vs 14); `isoUsed = 0` (t10/t11) adds no iso debt
but is NOT a B2a discharge — B2a-ker still owed
there as everywhere. Per-curve status: B2a
discharged at either strength at NO curve; certs
omit B2a deliberately, caveats live in Lean header
text and must survive every downstream copy verbatim
until instances land; C13 otherwise isoUsed=0, never
quoted at C19 iso strength or vice versa. Discharge
routes, priced: (1) Dedekind correspondence + local
Hilbert identification (both strengths; formalisation
debt, not GRH, not a CAS run; index-dividing primes
and v=2 rows need own local argument per curve);
(2) iso-row replacement by proved true rows or
written true-span justification, per curve, taking
isoCount to 0; (3) [269] justification or S
enlargement at C13; (4) certify curves C7/t6/t8
(+t4/t5) remove only the ambient half via B1-strong
— B2a-rows pairing identification stays
THEORY-BRIDGE labelled, never record B2a discharged
by combination alone; (5) no immunity-style
weakening (insensitivity to row misidentification
restates B2a at full strength). Non-discharges:
finite Lean ker M checks (cond2 bridge 68 theorems),
verifier PASS/mutations, Gram calibration on reps,
maximal-isotropy/dimension counts, iso-completion
itself, isoUsed=0, neighbour instances, B1 discharge
at same curve, dropping iso/[269] flags in a copy
(silently upgrades, reverts to provisional on sight).
B2b (fake-to-true, `selmerDim = fakeDim +
kerPsiDim`, ψ : Cl_S(K)[2] ⇢ ⊕ ker(N_v)/(Im δ_v +
loc_v(U_S ∩ ker N)), Sel/Sel_fake ≅ ker ψ) splits
into B2b-upper (`selmerDim ≤ fakeDimUpper +
kerPsiBound`, fakeDimUpper = kerDimUpper iso rows
deleted; consumed by rank-bound route, assembly
needs only fakeDimUpper + kerPsiBound ≤ t−3) and
B2b-exact (equality, all numerals pinned; owed only
by exact-dim consumers — C7 rank=1 corollary with
separate `rank_ge_one`, Sha[2] accounting, σ needing
Sel_fake = Sel on the nose). B2b-upper discharge
never quoted as B2b-exact; B2b-exact at a certify
curve never quoted at a GRH neighbour. Equality is
false as stated under a different fake normalisation
(N0–N6) — restate, do not discharge (row 102).
B3 (descent, `rank ≤ selmerDim`) splits into
B3-bound (consumed form `rank ≤ selmerBound`, then
rank ≤ t−3 / rank+2 ≤ g) and B3-exact-seq
(statement of record `rank + torsionDim ≤
selmerDim`, torsionDim = dim J(Q)[2] named
parameter, expected 0 by N3/f irreducible, never
silently 0). B3 has NO discharge route today (no
genus≥2 Jacobian / MW rank / descent API in Mathlib
at pin d13f23b7; formalising 2-descent is
library-scale): labelled theory field permanently
on current knowledge, OPEN at every curve including
C7, carried at B3-bound strength with torsionDim
recorded; never filled by `decide` on numerics
(C7 1≤1 is arithmetic, not descent), `rank` never
defined from `selmerDim`, `rank_ge_one` separate
field/provenance. Designed shapes `FakeToTrueUpper`
/ `FakeToTrueExact` / `RankLeSelmer`, same B1
discipline; budget/bound parameters explicit (∃
kerPsiBound closes at any budget), honest budgets
against kerDimUpper never bare kerDim (B =
threshold − kerDimUpper). ψ definition must be
pinned before first instantiation: reconstruction §4
(ker ψ = 0 weaker than Cl_K[2] = 0) vs 4a audit
(ψ = 0 by reciprocity + square identity modulo
B1/B2a, kerPsiDim = dim Cl_S(K)[2] = δ_class) —
header records ψ source, B1/B2a status assumed, S,
N0–N6 values, else instance ambiguous between
kerPsiDim ≤ dim Cl_S[2] and = δ_class. B2b-upper
and B1-weak share ONE δ_class budget (kerPsiDim =
δ_class modulo B1/B2a): rank-bound close
kerDimUpper + δ_class ≤ t−3 stated once per leaf,
never two independent slacks; δ_class ≤ B landing
de-conditions neither σ (δ = 0 total / B1-strong)
nor B3. Naming: canonical `fakeSelmerDim` vs landed
`fakeDim` — rename on integration, never both as
synonyms; rows 102/130 are the same B2b content and
106/131 the same B3 content, canonical rows 130/131
at merge; bare `fake_selmer` banned where Bruin–
Stoll/slice sets could be meant. B2b discharge
routes: (1) certified Cl_S(K)[2] = 0 (full
bnfcertify=1, trivial class group ⇒ ψ domain zero)
⇒ B2b-exact kerPsiDim=0 unconditional modulo
B1/B2a identification of fake itself — landed C7,
t6, t8, t4/t5 certify-backed, the only unconditional
B2b discharge on record (t6 zero slack kerDim 3 =
t−3 makes certify load-bearing); it proves neither
B1 nor B2a. (2) quotient certify giving certified
Cl_S[2] ⇒ B2b-upper at kerPsiBound = dim Cl_S[2],
B2b-exact only with ψ=0 identification or explicit
ψ computation; unattempted where caps expired,
longer runs Jason decisions, expiries stand (C13
@3600s, t9–t12 @900s). (3) δ_class bound ⇒
B2b-upper only, jointly with B1-weak, conditional
on unproved 2-tower finiteness if GS-sourced (same
sentence, conditional-permanent); never B2b-exact,
never σ. (4) explicit ψ / Cl_S[2] representatives
(Bruin–Stoll completion) ⇒ B2b-exact kerPsiDim=0 for
enlarged ambient, GRH label travelling with class
data; iso-completion rows are partial ALGEBRAIC-B2a
version and do NOT discharge B2b, quote kerDimUpper.
(5) computed clgp trivial under uncertified bnfinit
⇒ kerPsiDim=0 modulo GRH only: B2b stays OPEN,
GRH in same sentence — current status C13, C19,
t10–t18 (t9 computed clgp [2]: kerPsiDim ≤ 1 under
computed data GRH-labelled, S-killing uncomputed,
not asserted 0 or 1; t9 cond1=0-blocked on σ route
regardless). Per-curve: B2b-upper discharged at NO
GRH curve (δ_class unbounded everywhere; honest
budgets B: t9=2, t12=2, t11=4, t18=4, t10=5, t14=5,
t15=7, t17=7, t16=8, C13=8, C19=9). C7 calibration
measures field shapes/decide load/header wording/
assembly arithmetic only (fakeDim=1, kerPsiDim=0,
selmerDim=1, rank=1, ambientDim=18, localRows=18,
isoUsed=0, bnfcertify=1, slack 1+0≤4 margin 3, B3
1+0≤1 tight, torsionDim=0 recorded N3) — does NOT
measure nonzero-kerPsiDim path (ψ domain zero,
ψ ambiguity invisible), iso handling, GRH labelling,
δ_class budget consumption, torsionDim≠0, or any
B1/B2a/B3 theory discharge; green C7 with B2b/B3
carried labelled is the honest outcome, never
C7/H3 closed. Non-discharges for B2b/B3: decide on
numerics, finite Lean table checks, verifier PASS,
cond1=1/σ rank gates (S1a content, not Selmer dim),
uncertified clgpOrder=1 without GRH, neighbour
discharges, nominal-slack arithmetic, bare kerDim
where kerDimUpper owed, rank priors/point counts/
torsion data (cross-checks/`rank_ge_one` provenance,
never B3), immunity arguments (dead as weakening;
SigmaImmunity-style field only at δ_class=0
strength). Acceptance, both fields: claim sentence
names curve, strength (B2a ker/rows + sub-fields
sound/complete/omitted + S + isoCount + route;
B2b upper/exact + fakeDimUpper vs kerDim + kerPsi
budget vs honest B + S + N0–N6 + ψ source + B1/B2a
status; B3 bound/exact-seq + torsionDim value/
provenance), B1 strength consumed, GRH/finiteness/
iso/[269] conditionals in the same sentence;
STATUS/OBLIGATIONS updated in landing swarm, rows
split by strength/curve/sub-field, never wholesale,
never by neighbour analogy; a claim missing
strength/isoCount/S (B2a), strength/budget (B2b),
or torsionDim (B3) is a ceiling-drop defect and
reverts to provisional/labelled-OPEN on sight.
Design sheets authorise no run, transcription, or
label change; first consumers expected rank-bound
leaf (B1-weak + B2a-ker + B2b-upper + B3-bound) and
σ/cond2 de-conditioning (B1-strong + B2a-rows +
S1a/S1b/S1c). No row closed wholesale.
Dated delta 2026-12-20 ~09:19 PST (swarm72):
t4 selmer-only vacuity EMIT LANDED (generator +
bridge bytes), Lean/axioms/mutations OWED —
superseding every "t4 not in bridge / t4 Lean
transcription owed / emit designed not emitted"
line below (rows 16/38, §11 P3). Per
`drafts/t4_bridge_emit_design.md` (swarm70 4/10):
`drafts/gen_cond2_bridge.py` sha256
`b31c30b4…8395` now emits t4 selmer-only;
`drafts/h2_stoll_cond2_bridge.lean` sha256
`0bc6d5d3…279a`, 69 theorems (68 + exactly one,
`cond2_t4_im_eq_pi2Gamma`:
`(allCoeffs 1).map (combo sigmaCols4) =
[zero9, sigmaD0_4] ∧ sigmaD0_4 ≠ zero9`,
`decide +kernel`; not the +5 quintet), generator
`--check` PASS byte-identical
(`drafts/gen_cond2_t4_check_20261220.log`, RESULT
ends `t4(s=1,vacuous,d0Coords=[1])`, 12 warnings
as designed). Frozen t4 inputs in bridge header:
Selmer-only `drafts/t4_selmer_fast_v3.json`
sha256 `5303c364…8818` (spec-pinned), no q
export / no Y / no halving, localDim 9,
s = kerDim = 1, d0Coords = [1], tag
im_eq_pi2Gamma, GRH = false, certifyMode/Result
2/1 (`drafts/pari_20261219_t4_certify2.log`),
isoUsed = depUsed = 0; Selmer verifier PASS on
record (`drafts/t4_v3_verify.log`, 0 errors /
1 quadpair exporter-asserted warning — warning
carried in every t4 claim; generator does not
assert it). Ceilings: vacuity route, S1b n/a,
S1a/S1c + Coleman labelled OPEN, zone3 /
`closed_small_t` slice only, unconditional at
the finite layer via certify 2/1 — t4 not
closed, `closed_small_t` field untouched,
closes no curve/Branch/H2, not wired.
OWED before any "Lean-checked" t4/bridge69
claim (design §5.5, serialized main only, one
at a time, mem preflight, cap pre-registered;
no subagent Lean): (i) Lean check EXIT:0 on
the exact 69-theorem bytes above, sha256 in
the check log — generator `--check`
byte-identity is NOT a Lean check and the
68-theorem EXIT:0/axiom logs do not cover the
new bytes; (ii) axiom gate over all 69
(expectation labelled, not a result: 50 none /
19 propext, the new `≠` conjunct joining
propext as at C7; `sorryAx`/`Lean.ofReduceBool`/
`Classical.choice`/`Quot.sound` = stop, never
round propext-only to "no axioms");
(iii) /tmp mutations quoted per-mutation with
binding labels: flip one `sigmaCols4` bit
⇒ `cond2_t4_im_eq_pi2Gamma` fails;
`sigmaD0_4 → zero9` ⇒ fails. Design
§5.2 regression (no-`--t4-selmer` byte-identical
68, validate-only, `--t4` refuse) and §5.4
refusal matrix logs are likewise not on record
in `drafts/` at this fold — owed, or main to
point to the log; do not quote them as run.
Until (i)–(iii) land, quotable ceiling is
"t4 vacuity emit landed, generator --check
byte-identical, bridge 69 theorems
`0bc6d5d3…279a`, Lean/axioms/mutations owed"
— never the design §5 claim-ceiling sentence
with EXIT:0/axioms filled in. No row closed
wholesale.
Dated delta 2026-12-20 ~09:33 PST (swarm73):
bridge69 Lean/axioms/mutations DISCHARGED,
t8 finite layer CHECKED, phi t10 per-row split
EMITTED but Lean-UNCHECKED (no EXIT) —
superseding the swarm72 "Lean/axioms/mutations
OWED / quotable ceiling below EXIT:0" lines
above. (i) Lean: `drafts/h2_stoll_cond2_bridge.lean`
sha256 `0bc6d5d3…279a`, 69 theorems, check
EXIT:0 real 42.991s
(`drafts/check_20261220_cond2_bridge_t4gate.log`,
sha in log). (ii) Axioms EXIT:0
(`drafts/axioms_20261220_cond2_bridge69.log`):
51 none / 18 propext / 0 other over all 69 —
correcting the swarm72 labelled expectation
50/19: new `cond2_t4_im_eq_pi2Gamma` is
axiom-free, not propext; never round
propext-only rows to "no axioms", no
`sorryAx`/`Lean.ofReduceBool`/`Classical.choice`/
`Quot.sound` on record. (iii) Mutations both
fail as pre-registered, quoted per-mutation:
flip `sigmaCols4` (cols4) EXIT:1, `decide`
proves `List.map (combo sigmaCols4)
(allCoeffs 1) = [zero9, sigmaD0_4] ∧
sigmaD0_4 ≠ zero9` false
(`drafts/mutation_20261220_bridge69_t4_cols4.log`);
`sigmaD0_4 → zero9` (d0) EXIT:1, `… ∧
zero9 ≠ zero9` false
(`drafts/mutation_20261220_bridge69_t4_d0.log`).
Generator `--check` PASS byte-identical stands
(`drafts/gen_cond2_t4_check_20261220.log`,
`t4(s=1,vacuous,d0Coords=[1])`). Ceilings
unchanged: t4 vacuity route, S1b n/a, zone3/
`closed_small_t` slice only, unconditional at
finite layer via certify 2/1, quadpair
exporter-asserted warning carried; bridge69
finite layer only — closes no curve/slice/
Branch/H2, not wired, `closed_small_t` field
untouched. Design §5.2 regression / §5.4
refusal logs still not on record in `drafts/`
at this fold — owed or main to point to log,
do not quote as run; they do not block the
(i)–(iii) discharge above. t8 Coleman finite
layer CHECKED: `drafts/h2_coleman_t8_finite.lean`
sha256 `ba005bcd…3a78`, check EXIT:0 real
2.727s (`drafts/check_20261220_t8_finite.log`).
Finite data only (alphaFull8 length-14,
alphaHol8 prefix, ortho mod 3^10 shadow
c=19980 raw-dot, pivot/alpha0-unit, P0 gate
via alpha0-unit disjunct; c_e Newton polygon
not computed/not needed on this disjunct, j0
not used/insufficient alone): not promotion,
not true-Ann, not "t8 closed", promotions
still 0. Fused labelled field + assembly
corollary NOT in this emission — main-supplied
L1/L3/S1a/S1b/S1c + shape pins (L2 cited from
basis audit) and B1/B2 disposition still OWED.
Phi t10 per-row split EMITTED, Lean UNCHECKED:
generator EMITTED + CHECK OK byte-identical
`drafts/h2_phi_t10_bridge.lean` bytes=22781
lines=644 sha256 `e98d6cac…a053`
(`drafts/gen_phi_t10_split_20261220.log`;
per-row `row_ok_*` split replacing earlier
monolithic shape), but Lean log
`drafts/check_20261220_phi_t10_split.log`
records only START 2026-12-20T17:30:41Z +
sha + MemAvailable — NO EXIT, no elapsed:
unchecked, no Lean/axiom claim quotable for
the split bytes. Earlier phi shape sha256
`9d857cb2…7c4` EXIT:-9 (OOM, peak_rss
6014260kB, `drafts/check_20261220_phi_t10_bridge.log`)
stands — do not retry that same shape; split
check is a serialized-main slot owed, and
even EXIT:0 would be finite-layer only
(delta_unit=0 conditional on labelled fields
absent from file; unit-identification/Dedekind/
symbol-is-Legendre/delta_unit-bound fields
owed, delta_class open slack 5, GRH unmoved,
sigma/cond2 not de-conditioned). REMAINING
obligations (none closed by this delta):
S1a/S1c identification (transcribed sigma/qSet
= Stoll pairing/cond2 content; S1b residual
recompute likewise where carried), Coleman
true-Ann assembly/promotion (incl. t8 fused
labels above; Stage-1/halving necessary-not-
sufficient everywhere), delta_class^hi <=
honest slack at every GRH curve (delta_unit^hi=0
landed, delta_class unbounded everywhere,
GRH labels stand; Route A/immunity dead,
R2/R4/R6 only per prior deltas), t9 cond1=0
defect (kerSigmaDim=1, Gamma=<D0> blocked,
enlarged-Gamma/generator/true-Ann owed,
pair-check memory-blocked), t15-t18 cond2
(t15 diag EXIT:4 hidden loss 4024 fork owed,
no prod price; t16/t17 isoUsed=2 Gate A +
order gates; t18 cond2 not run; none has
prod/Q-verifier PASS). No row closed wholesale.
Rows 87–160 remain drafted in
`drafts/obligations_wall_rows.md`, unmerged; annex P-ids are
provisional to avoid number collision — do not renumber until
merge adjudicated. σ/cond1 is quoted only with its basis width s,
and only when s=kerDim (full kerBasis); an s=1 ⟨d0⟩-only σ is
never cond1, however green its RESULT/verifier lines look.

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
| 13 | `BridgeInputs.hg` (`:2809`) | formalization | row 12, `hg_proved` | spectral | DISCHARGED-ELSEWHERE — not wired into bridge copy; bridge-wiring check EXIT:0 is assembly evidence only, no upgrade unless main confirms `hg_proved` wired in the checked bridge copy (§11) |
| 14 | `BridgeInputs.closed_small` (`:2813`, `y ≤ 2000 → False`) | formalization | frontier files `h2_frontier_62_to_2000_rq.lean` + small-base certs; README/STATUS claim all `y ≤ 2000` closed | finite-curves | DISCHARGED-ELSEWHERE — RawSol-form statement match owed (`:2810-2812` says so) |
| 15 | `BridgeInputs.closed_mod4` (`:2816`, `y % 4 = 2 → False`) | formalization | `h2_y_mod4_eq2_impossible` (`h2_y_mod4_eq2_kill.lean:1938`) | finite-curves | DISCHARGED-ELSEWHERE — kill file CHECKED EXIT:0 GHA 50852376977 (`Nat.prime_three` fix); statement match/wiring + axioms scratch owed |
| 16 | `BridgeInputs.closed_small_t` (`:2820`, `y > 2000`, `4 ∣ y`, `t ≤ 5`) | hypothesis (Chabauty/Coleman) | Zone 3 / `t ∈ {3,4,5}` closures: rows 30–44, 63–65 | finite-curves | OPEN — conditional, do not discharge silently (`:2817-2819`); t4/t5 Selmer finite gate discharged incl. t4 v3 uniformity + t5 v3 s=2 (P3); t5 disk pin DISCHARGED for this `closed_small_t` slice only (`drafts/t5_disk_pin.md`: X={y≡0 mod4}, reps 4,8,…,32; not all-y `h_zone3_t5`), t5 cond2 PRODUCTION finite layer DISCHARGED (diag N=1400 pricing-only LMAX 854; prod N=900 RESULT cond2=1 depth=4 |Y|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0 EXIT:0 LMAX 851 `drafts/halving_t5_prod_v6_n900_20261220.log`, export `drafts/stoll_q_t5_export.json`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_t5_verify.log` — quote prod only; GRH=unknown is halving tag, unconditionality rests on v3 certifyMode=2/certifyResult=1; disk scope is this row's slice only); theory/identification (S1a/S1b/S1c, Coleman, second kernel vector UNIDENTIFIED) + wiring OPEN (P1); Lean L1 bridge finite layer LANDED swarm47 (40 thms, sha256 `bfa2782d…f13`, check EXIT:0, axioms ⊆{propext} — header delta ceilings: closed_small_t slice only, certify 2/1, not all-y); t3 open (P5) |
| 17 | `BridgeInputs.prime_factor` (`:2826`) | formalization | proved in `lab/tree/R1.H2.R1.lean` reduction; restate in RawSol form | bridge | DISCHARGED-ELSEWHERE — restatement owed |
| 18 | `BridgeInputs.exists_prime_two_mod_three` (`:2831`) | formalization | elementary residue-product argument; prove at integration (`:2828-2830`) | bridge | OPEN (elementary, unwired) |
| 19 | `BridgeInputs.curve_A` (`:2837`, `y % 12 = 0`, `6 ≤ t ≤ 22`) | hypothesis (finite curves) | per-curve: `t = 22` done (`h2_t22_finite.lean:110`, STATUS log `drafts/check_logs_overnight/t22v2.log`); `t ∈ {6..21}` via rows 45–52 | finite-curves | OPEN for `t ∈ {6..19}` theory fields/cond2/GRH (rows 47–50, §11 P1); t=20/21 height bounds + finite sweep + bridge wiring checked EXIT:0; `t = 22` slice DISCHARGED-ELSEWHERE; t6/t8 v3 s=3 cond1 quotable, repricing done (t6/t8 cond2 prod PASS, diag pricing-only); t5 v3 s=2 cond1 quotable, t4 v3 uniformity landed s=1=kerDim cond1 quotable; t6/t8 cond2 prod PASS (diag runs pricing-only) + bridge finite layer Lean-checked EXIT:0, axioms ⊆ {propext} (§11 P1); S1a/S1b/S1c identification, Coleman/theory, curve_A wiring OPEN; t10 v3 s=2=kerDim cond1 quotable only GRH-conditional (certifyMode=0/result=0, verifier PASS 3 warnings), t10 cond2 PRODUCTION finite layer DISCHARGED GRH-conditional (diag N=2000 pricing-only no-PASS-claim Lmax=1271; prod N=1340 RESULT cond2=1 depth=4 |Y|=4 N=1340/1350 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 LMAX 1267 `drafts/halving_t10_prod_v6_n1340_20261220.log`, export `drafts/stoll_q_t10_export.json`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_t10_verify.log` — quote prod never diag, GRH label mandatory; theory/GRH-removal/Lean OPEN); Coleman t8 p3 Stage-1 D0 row PASS_ALPHA0_UNIT/FULL_STAGE1_EXPORT (necessary-not-sufficient, not true-Ann); t9 v3 s=4=kerDim cond1=0 FAIL (kerSigmaDim=1, ker σ=⟨(1,0,1,1)⟩≠⟨d0⟩, rank σ=3, sigma_rank=19/19=rankAug only, verifier PASS 2 warnings, GRH-conditional) — Γ=⟨D0⟩ Stoll blocked at t9, cond2 halving not a PASS path until Γ enlarged/generator/true-Ann route; supersedes 2026-12-19 t9 cond1=1 line, adjudicated GENUINE (fast s=1 void vs v3 s=4, `drafts/t9_cond1_adjudication.md`; raw-nfhilbert pair-check §4B owed) (§11 P1); t11 v3 s=4=kerDim cond1=1 quotable only GRH-conditional (rank=22 kerDim=4 threshold=8 slack=4 kerDimUpper=4 certifyMode=0/result=0 sigma_rank=23/23 isoUsed=0 depUsed=0 EXIT:0, verifier PASS 2 warnings), t11 cond2 prod v7 N=4030/4040 LANDED quotable benign-tolerance (swarm48 header: RESULT cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0, export sha256 `e0eef35b…314bde`, Q-verifier ok=1 shape-only, prod losses {0:259,1:2153,2:3377,3:3918,4:3957} Lmax=3957 vs diag 3958, cert_min=90≥52, Y_equal=True — GRH-conditional Stage-1 not true-Ann, driver-trust, diag pricing-only, v6 EXIT:4 ladders superseded never cond2 failure); t12 v3 s=7=kerDim cond1=1 quotable only GRH-conditional (rank=32 kerDim=7 threshold=9 slack=2 kerDimUpper=7 certifyMode=0/result=0 sigma_rank=25/25 isoUsed=0 depUsed=0 EXIT:0, verifier PASS 3 warnings) — t12 cond2 toy/calib v7 N=160 EXIT:0, diag attempt1 N=5700 VOID (no RESULT/EXIT, process absent 12:07Z, partial NODEs establish nothing, not cond2 fail/PASS, losses≠Lmax), retry1 diag N=5700 VOID (last write 12:10:29Z, no RESULT/EXIT, pid858373 absent 12:12Z, partial NODEs establish nothing, not cond2 fail/PASS), retry2 diag N=5700 VOID (START 12:11:32Z, last write 12:28:53Z, killed by runtime restart ~12:29Z mid-stability-tree depth1, no RESULT/EXIT, first-tree depth4 loss_max_seen=1896 partial-not-Lmax, establishes nothing, not cond2 fail/PASS), retry3 diag N=5700 EXIT:0 DISCHARGED pricing (swarm40: RESULT cond2=1 depth=4 |Y|=4 N=5700/5710 stable=1 GRH=1, Lmax=L_pairing=1896 T=56, diag export sha256 `5c8cf91c…f992`, diag Q-verifier ok=1 shape-only) — diag-not-prod pricing-only; t12 prod v7 N=1970/1980 LANDED (swarm41: RESULT cond2=1 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 `drafts/halving_t12_prod_v7_n1970_20261220.log`, export `drafts/stoll_q_t12_export.json` sha256 `ea180a41…40f1`, Q-verifier ok=1 VERIFY_EXIT:0 shape-only `drafts/stoll_q_t12_prod_v7_verify_20261220.log`) BUT exact-loss gate (`drafts/t12_prod_queue_exact.md` §3.2) NOT met as written: prod per-depth losses {0:115,1:873,2:1460,3:1869,4:1889} Lmax=1889 cert_nodes=30 cert_min=100 vs diag {0:116,1:875,2:1464,3:1876,4:1896} Lmax=1896 (Y_equal=True, acceptance all True, excluded=[]); prod PASS claim ALLOWED swarm42 (benign shift reconciled, exact-loss gate superseded, GRH/Stage-1 ceilings — header delta); t14 v3 s=6=kerDim cond1=1 quotable only GRH-conditional (rank=41 kerDim=6 threshold=11 slack=5 kerDimUpper=6 certifyMode=0/result=0 sigma_rank=29/29 isoUsed=0 depUsed=0 EXIT:0, verifier PASS 3 warnings) — t14 cond2 prod retry1 N=2510/2520 LANDED quotable benign-tolerance (swarm43 header: RESULT cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0, export sha256 `44ae5462…1362`, Q-verifier ok=1 shape-only, prod Lmax=2425 vs diag 2426, minprec=95≥64, Y_equal=True — GRH-conditional Stage-1 not true-Ann, diag pricing-only); t15 v3 s=5=kerDim cond1=1 quotable only GRH-conditional (rank=33 kerDim=5 threshold=12 slack=7 kerDimUpper=5 certifyMode=0/result=0 sigma_rank=31/31 isoUsed=0 depUsed=0 EXIT:0, verifier PASS 3 warnings, norm-audit star discharged) — t15 cond2 not run, next slot diag repriced N=3460/3470 + toy/calib N=190 (`drafts/next_slots_after_t14diag.md` §2; stale N=9000 superseded, diag pricing-only, prod never auto-queued); t16 v3 s=3=kerDim cond1=1 quotable only GRH-conditional with isoUsed=2 (rank=53 kerDim=3 threshold=13 slack=10 kerDimUpper=5 gate=PASS_threshold_iso_upper certifyMode=0/result=0 sigma_rank=33/33 depUsed=0 EXIT:0, verifier PASS 4 warnings) — quote kerDimUpper=5/honest slack 8, iso rows v=2 gate exactness/cond2 trust; t16 cond2 not run, priced toy/calib N=200 + diag N=10000 conditional on iso discharge + lifting t11 veto + t12/t14/t15 order (`drafts/t16_halving_diag_pricing.md`); t17 v3 s=5=kerDim cond1=1 quotable only GRH-conditional with isoUsed=2 (rank=26 kerDim=5 threshold=14 slack=9 kerDimUpper=7 gate=PASS_threshold_iso_upper certifyMode=0/result=0 sigma_rank=35/35 depUsed=0 EXIT:0 `drafts/pari_20261220_t17_selmer_v3_retry2.log`, verifier PASS 4 warnings VERIFY_EXIT:0 `drafts/t17_v3_verify.log`) — quote kerDimUpper=7/honest slack 7, iso rows gate exactness/cond2 trust, t17 cond2 not run; t18 v3 s=11=kerDim cond1=1 quotable only GRH-conditional, iso-clean (rank=37 kerDim=11 threshold=15 slack=4 kerDimUpper=11 gate=PASS_threshold certifyMode=0/result=0 sigma_rank=37/37 isoUsed=0 depUsed=0 EXIT:0 `drafts/pari_20261220_t18_selmer_v3.log`, verifier PASS 3 warnings VERIFY_EXIT:0 `drafts/t18_v3_verify.log`) — t18 cond2 not run; halving v7 fix+regression landed, Q-verifier DISCHARGED shape-only (self-test PASS, t6/t8/t10/t11-diag ok=1 VERIFY_EXIT:0 verify2 logs; residuals NOT recomputed — S1b residual recompute owed, §11 P1); theory/GRH/Lean OPEN (§11 P1) |
| 20 | `BridgeInputs.curve_B` (`:2841`, `y % 12 = 8`, `log y ≥ 8.2`, `t ∈ {7,13,19}`) | hypothesis (finite curves) | `CurveHypotheses 7/13/19`, rows 45–52; Wall 1 + Wall 2 | finite-curves | OPEN — C7 unconditional, cond2 vacuous; C13 ker2 verifier-passed + cond2 PASS N=170, both GRH-conditional; C19 ker6/kerDimUpper7 export2 verifier-PASS GRH=1 isoUsed=1, cond2 PRODUCTION finite layer DISCHARGED (diag N=500 pricing-only no-PASS-claim Lmax=93; prod N=200 RESULT cond2=1 depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1 EXIT:0 LMAX 91 `drafts/halving_c19_prod_v6_n200_20261220.log`, export `drafts/stoll_q_c19_export.json`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_c19_verify.log` — quote prod only, and only modulo GRH ambient + ALGEBRAIC-B2a iso row v=2/kerDimUpper=7 + B2a/S1a identification), theory identification/GRH removal/iso-row resolution/wiring remain (§11 P1); Lean L1 bridge finite layer LANDED swarm47 incl. C19 (40 thms, sha256 `bfa2782d…f13`, check EXIT:0, axioms ⊆{propext} — header delta ceilings: GRH+isoUsed=1, kerDimUpper=7, never bare kerDim=6/C13 strength), finite-data ceiling, not wired into curve_B |
| 21 | `BridgeInputs.curve_B_small` (`:2848`, `log y < 8.2`, `7 ≤ t ≤ 22`, `t % 6 = 1`) | computation | frontier computation extended to `y ≲ 3641`, or sharper tail + row 20 (`:2844-2847`) | finite-curves | OPEN |
| 22 | Bridge glue: `Goormaghtigh.repunit` equation → `RawSol.heq`; `RawSol.hy_even` (`:2794`) | formalization | geometric-sum identity + parity argument at leaf interface (`:2769-2785`) | bridge | OPEN (glue owed; parity proved in reductions) |
| 23 | Bridge dispatch extra hypothesis `ht6 : y % 12 = 8 → t % 6 = 1` (`no_rawSol`, `:2963`) | formalization | leaf H2 divisor condition, rows 83, 52 | bridge | OPEN — not derivable from `RawSol` alone (`:2957-2962`) |

## 3. BHV and abc hypotheses

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 24 | `BHVOddLehmerHyp.odd_ne_pm_one` (`h2_pronic_complete_bhv.lean:208-209`, Bilu–Hanrot–Voutier 2001 Thm 1.4, `ℓ ≥ 15`) | hypothesis (published) | formalize BHV, or circumvent per-curve; consumers `h2_pronic_complete_all_k` (`:219`), `h2_pronic_quadElt_complete_all_k` (`:247`); also blocks 19 pronic bases in `h2_closed_small_52.lean:21` | pronic | OPEN-PUBLISHED — pronic closure conditional on this row; check logs `h2_pronic_complete_bhv_check*.log` (historical-exempt glob, carried pre-rule) verify only the conditional implication; pronic BHV Q≠0 repair APPLIED 2026-12-21 (source+concat, call-site `pow_ne_zero`), UNCHECKED — topo check owed; pronic19 needs no BHV (§11 P6) |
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
| 38 | `ChabautyHypothesesN8.selmer_dim_eq_one` (`:185`, with `selmer_dim` `:184`) | computation (2-Selmer) | `h_{K₈} = 1` pending `bnfcertify` (analytic 1.0001 is not a proof, `:178-179`), basis/units/saturation/local kills (`:177-184`) | finite-curves | OPEN — kerDim=1=threshold, σ s=1=kerDim, cond1 quotable (v3 uniformity re-export landed: RESULT rank=13 kerDim=1 slack=0 kerDimUpper=1 kerEqD0=1 certifyMode=2 certifyResult=1 sigma_rank=9/9 cond1=1 isoUsed=0 depUsed=0 EXIT:0, `drafts/pari_20261220_t4_selmer_v3.log`; verifier PASS 0 errors/1 quadpair exporter-asserted warning, sigmaCols=1=kerDim, VERIFY_EXIT:0, `drafts/t4_v3_verify.log`): t4 finite data unconditional, uniformity debt DISCHARGED (P1/P3); Lean transcription + rows 36–37, 39–42 theory still owed |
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
| 48 | `CurveHypotheses.selmer_dim_le` (`:81`, with `selmer_dim` `:77`: `≤ t - 3`) | computation (2-Selmer) | exact 2-Selmer in `K_{2t}`: `Cl(K_{2t})[2]` (Wall 1: `ker ψ = 0`), units mod squares, bad-prime kills, p=2 trap (`:73-80`); uniform bound gives only `≤ t - 2` | finite-curves | OPEN per t — Selmer computed all curves, kerDim at/under threshold (Branch B C7=1, C13=2, C19=6/kerDimUpper7 isoUsed=1; Branch A t6=3, t8=3, t9=4, t10=2, t11=4, t12=7, t14=6, t15=5, t16=3, t17=5/kerDimUpper7 isoUsed=2, t18=11/kerDimUpper11 isoUsed=0; t19 reuses C19); unconditional exactly t4/t5/C7/t6/t8 (bnfcertify=1, verifier-PASS ker bounds), C13/C19/t9–t18 GRH-conditional; full-basis cond1 quotable C19 s=6, t6/t8 v3 s=3, t5 v3 s=2, t4 v3 s=1=kerDim (uniformity landed), t10 v3 s=2=kerDim GRH-conditional only (rank=37 kerDim=2 threshold=7 slack=5 kerDimUpper=2 certifyMode=0 certifyResult=0 sigma_rank=21/21 cond1=1 isoUsed=0 depUsed=0 EXIT:0 `drafts/pari_20261220_t10_selmer_v3.log`, json `drafts/t10_selmer_fast_v3.json`, verifier PASS 0 errors/3 warnings VERIFY_EXIT:0 `drafts/t10_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 4 quadpair+6 divpoly exporter-asserted); t9 v3 s=4=kerDim export verifier-PASS (rank=28 kerDim=4 threshold=6 slack=2 kerDimUpper=4 certifyMode=0/result=0 sigma_rank=19/19 cond1=0 g0ok=1 isoUsed=0 depUsed=0 EXIT:0 `drafts/pari_20261220_t9_selmer_v3.log`, verifier PASS 0 errors/2 warnings VERIFY_EXIT:0 `drafts/t9_v3_verify.log`) but cond1 FAILS GENUINELY (adjudicated `drafts/t9_cond1_adjudication.md`: 2026-12-19 cond1=1 void ⟨d0⟩-only s=1, not contradicted; M/ker identical, caller Bmat sole σ-diff, basis/test-row/exporter artefacts ruled out, F2-recomputed; GRH+B2a caveats stand, raw-nfhilbert pair-check §4B owed): kerSigmaDim=1 ker σ=⟨(1,0,1,1)⟩, d0Coords=(1,0,0,1), σ(d0)≠0, rank σ=3 — ker bound PASS_threshold stands (GRH-conditional), Stoll cond1 does not; t11 v3 s=4=kerDim export verifier-PASS GRH-conditional only (rank=22 kerDim=4 threshold=8 slack=4 kerDimUpper=4 certifyMode=0/result=0 sigma_rank=23/23 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t11_selmer_v3.log`, json `drafts/t11_selmer_fast_v3.json`, verifier PASS 0 errors/2 warnings VERIFY_EXIT:0 `drafts/t11_v3_verify.log` — warnings: GRH class/units, 6 quadpair+2 divpoly exporter-asserted); t12 v3 s=7=kerDim export verifier-PASS GRH-conditional only (rank=32 kerDim=7 threshold=9 slack=2 kerDimUpper=7 certifyMode=0/result=0 sigma_rank=25/25 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t12_selmer_v3.log`, json `drafts/t12_selmer_fast_v3.json`, verifier PASS 0 errors/3 warnings VERIFY_EXIT:0 `drafts/t12_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 6 quadpair+5 divpoly exporter-asserted); t14 v3 s=6=kerDim export verifier-PASS GRH-conditional only (rank=41 kerDim=6 threshold=11 slack=5 kerDimUpper=6 certifyMode=0/result=0 sigma_rank=29/29 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t14_selmer_v3.log`, json `drafts/t14_selmer_fast_v3.json`, verifier PASS 0 errors/3 warnings VERIFY_EXIT:0 `drafts/t14_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 7 quadpair+7 divpoly exporter-asserted); t15 v3 s=5=kerDim export verifier-PASS GRH-conditional only (rank=33 kerDim=5 threshold=12 slack=7 kerDimUpper=5 certifyMode=0/result=0 sigma_rank=31/31 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t15_selmer_v3.log`, json `drafts/t15_selmer_fast_v3.json`, verifier PASS 0 errors/3 warnings VERIFY_EXIT:0 `drafts/t15_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 6 quadpair+6 divpoly exporter-asserted; norm-audit star discharged: corrected normTest `drafts/t15_selmer_fast_v3.gp:706` + isoUsed=0, supersedes 2026-12-19 s=1 cond1 shorthand); t16 v3 s=3=kerDim export verifier-PASS GRH-conditional, iso-upper only (rank=53 kerDim=3 threshold=13 slack=10 kerDimUpper=5 gate=PASS_threshold_iso_upper certifyMode=0/result=0 sigma_rank=33/33 cond1=1 g0ok=1 isoUsed=2 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t16_selmer_v3.log`, json `drafts/t16_selmer_fast_v3.json`, verifier PASS 0 errors/4 warnings VERIFY_EXIT:0 `drafts/t16_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 9 quadpair+10 divpoly exporter-asserted, 2 iso ALGEBRAIC-B2a quote kerDimUpper not bare kerDim; cond1 quotable only with s=3+isoUsed=2+GRH labels, exactness gated on iso discharge/re-export s∈[3,5], supersedes 2026-12-19 s=1 cond1 shorthand); t17 v3 s=5=kerDim export verifier-PASS GRH-conditional, iso-upper only (rank=26 kerDim=5 threshold=14 slack=9 kerDimUpper=7 gate=PASS_threshold_iso_upper certifyMode=0/result=0 sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=2 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t17_selmer_v3_retry2.log`, json `drafts/t17_selmer_fast_v3.json`, verifier PASS 0 errors/4 warnings VERIFY_EXIT:0 `drafts/t17_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 5 quadpair+7 divpoly exporter-asserted, 2 iso ALGEBRAIC-B2a quote kerDimUpper not bare kerDim; cond1 quotable only with s=5+isoUsed=2+GRH labels, exactness gated on iso discharge/re-export s∈[5,7], supersedes 2026-12-19 s<kerDim shorthand; first t17 run no-RESULT mid-gram2 + retry1 bare-gp EXIT:127 void, retry2 is the quotable run); t18 v3 s=11=kerDim export verifier-PASS GRH-conditional, iso-clean (rank=37 kerDim=11 threshold=15 slack=4 kerDimUpper=11 gate=PASS_threshold certifyMode=0/result=0 sigma_rank=37/37 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1,[],[]] EXIT:0 `drafts/pari_20261220_t18_selmer_v3.log`, json `drafts/t18_selmer_fast_v3.json`, verifier PASS 0 errors/3 warnings VERIFY_EXIT:0 `drafts/t18_v3_verify.log` — warnings: GRH class/units, fieldDisc cofactor, 6 quadpair+9 divpoly exporter-asserted; cond1 quotable only GRH-conditional s=11, kerDimUpper exact, supersedes swarm32 OWED + 2026-12-19 shorthand); t4/t5/t6/t8 v2 σ was ⟨d0⟩-only s=1, its cond1 void (superseded by v3); Lean transcription owed (§11 P1/P3) |
| 49 | `CurveHypotheses.rank_le_selmer` (`:83`) | formalization (descent theory) | as row 33 | finite-curves | OPEN per t |
| 50 | `CurveHypotheses.chabauty` (`:89`) | hypothesis (Coleman) | Exact-3 p=2 multi-differential Chabauty (algebraic cores in `ct_padic2_chabauty_exact3.lean`, `ct_phi2_formal_group.lean`, `ct_uniform_unit_selmer.lean`) or odd-p + MW sieve (`:84-88`) | finite-curves | OPEN per t — Wall 2; cond2 route: C7 vacuous, C13 PASS N=170 GRH=1, C19 cond2 PRODUCTION finite layer DISCHARGED (N=230/240 void; toy/calib EXIT:0, diag N=500 pricing-only no-PASS-claim Lmax=93, prod N=200 RESULT cond2=1 depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1 EXIT:0 LMAX 91, Q-verifier ok=1 VERIFY_EXIT:0 — quote prod only, modulo GRH+iso/B2a-S1a labels; Lean L1 bridge finite layer LANDED swarm47 (`cond2_c19`/`cond2_c19_excluded`/`im_sigma_c19_enumeration`, same 40-thm bridge/check/axioms, header ceilings kerDimUpper=7); theory/GRH/iso/wiring OPEN, §11 P1), Branch A t6 cond2 PRODUCTION PASS finite gate (diag N=600 no-PASS-claim priced Lmax=567; prod N=610=T32+Lmax+11 RESULT cond2=1 depth=4 stable=1 calib=1 EXIT:0 `drafts/halving_t6_prod_v6_n610_20261220.log`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_t6_verify.log`; bridge finite layer DISCHARGED: `cond2_t6`/`cond2_t6_excluded` in `drafts/h2_stoll_cond2_bridge.lean` Lean-checked EXIT:0 (`drafts/check_20261220_cond2_bridge_t6t8.log`), propext-only, shape/cond1/ker/sigmaD0/im-enumeration axiom-free (`drafts/check_20261220_cond2_t6t8_axioms.log`); S1a/S1b/S1c identification + Coleman/theory + curve_A wiring still owed, closes no row wholesale); t8 cond2 PRODUCTION PASS finite gate diag-vs-prod: diag N=1400 RESULT cond2=1 EXIT:0 + verifier ok=1 was no-PASS-claim pricing only (Lmax=1225), prod N=1280 (=T40+Lmax+15) RESULT cond2=1 depth=4 stable=1 calib=1 EXIT:0 `drafts/halving_t8_prod_v6_n1280_20261220.log`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_t8_verify.log` — quote prod, never diag, as the cond2 PASS; bridge finite layer DISCHARGED: `cond2_t8`/`cond2_t8_excluded` same bridge file/check EXIT:0, propext-only, shape/cond1/ker/sigmaD0/im-enumeration axiom-free (same two logs); S1a/S1b/S1c identification + Coleman/theory + curve_A wiring still owed; earlier EXIT:4 ladders superseded by repricing, do not widen tolerance or extend N by inertia; cond2 finite layer audited + axioms clean, identification-gated; t5 (Zone 3, row 16) cond2 PRODUCTION finite layer DISCHARGED diag N=1400 pricing-only LMAX 854 / prod N=900 cond2=1 depth=4 |Y|=4 N=900/910 stable=1 mod4 calib=1 GRH=unknown isoUsed=0 EXIT:0 LMAX 851, Q-verifier ok=1 VERIFY_EXIT:0, disk X={y≡0 mod4} reps 4,…,32 (`closed_small_t` slice only); Lean L1 bridge finite layer LANDED swarm47 (`cond2_t5`/`cond2_t5_excluded`/`im_sigma_t5_enumeration`, 40-thm bridge sha256 `bfa2782d…f13` EXIT:0 axioms ⊆{propext}, header ceilings) — S1a/S1b/S1c + Coleman/theory + wiring OPEN, closes no row wholesale; Coleman t8 p3 Stage-1 real row LANDED (export `drafts/coleman_t8_p3_logD0_export_v2.json` RESULT exit=0 schema=coleman_d0/v2 gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 EXIT:0 `drafts/coleman_t8_p3_export_20261220.log`, self-test EXIT:0, validator PASS_ALPHA0_UNIT/FULL_STAGE1_EXPORT shape EXIT:0 `drafts/coleman_t8_p3_validate_20261220.log`; quote only "t8 Stage-1 D0 row, α₀-unit gate PASS", never true-Ann/closed — membership promotion + Lean instantiation OPEN, P4); t9 cond2 NOT queued as PASS path: v3 cond1=0 GENUINE (adjudicated, fast s=1 void; ker σ⊄⟨d0⟩) blocks Γ=⟨D0⟩ Stoll before cond2 — halving green would not promote D0-only rows; needs enlarged Γ (extra class δ-image v=(1,0,1,1) direction)/generator search/true-Ann/MW sieve (fallback §§3–6), GRH removal alone insufficient, raw-nfhilbert pair-check owed before pairing values upgraded; t11 cond2 toy/calib EXIT:0 (pass=1/calib=1, s=4 kerSigmaDim=0 rankSigma=4 `drafts/halving_t11_{toy,calib}_v6_20261220.log`), diag N=2100 pricing-only no-PASS-claim EXIT:4, no RESULT (`drafts/halving_t11_diag_v6_n2100_20261220.log`): FAIL stage=halve rep=16 depth=1 path=root/D0 deg_a=10 min_abs_prec=1104 loss_from_N=996 T=52, deg_w=10 leading coeff abs_prec=27<T, NODE max loss 1464 ≠ Lmax; escalation diag N=4200 (`drafts/t11_diag_reprice.md`) SECOND EXIT:4, no RESULT (`drafts/halving_t11_diag_v6_n4200_20261220.log`): FAIL stage=halve rep=32 depth=1 path=root/D0 deg_a=10 min_abs_prec=2735 loss_from_N=1465 T=52, pairing vec 0, deg_w=10 leading coeff abs_prec=6<T, hidden loss 4194 saturated vs budget 4148, NODE max 3570 (rep16 d1 double, cleared) ≠ Lmax, deg_w=9 loss 1530 excluded — guard/precision refusal, never cond2 failure/PASS; one-escalation rung spent at v6 (superseded by v7 diag N=4200 pricing Lmax=3958); t11 cond2 prod v7 N=4030/4040 LANDED quotable benign-tolerance (swarm48 header: RESULT cond2=1 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 `drafts/halving_t11_prod_v7_n4030_20261220.log`, export `drafts/stoll_q_t11_export.json` sha256 `e0eef35b…314bde`, Q-verifier ok=1 VERIFY_EXIT:0 shape-only `drafts/stoll_q_t11_prod_v7_verify_20261220.log`, prod losses {0:259,1:2153,2:3377,3:3918,4:3957} Lmax=3957≤3958+15 cert_nodes=30 cert_min=90≥52 worst min_abs_prec=73 Y_equal=True acceptance overall True excluded=[] — GRH-conditional Stage-1/halving not true-Ann, driver-trust/cert witnesses unexported, quote prod never diag, theory/GRH-removal/Lean OPEN, closes no row wholesale); t10 cond2 PRODUCTION finite layer DISCHARGED GRH-conditional (toy/calib EXIT:0; diag N=2000 pricing-only no-PASS-claim Lmax=1271 `drafts/halving_t10_diag_v6_n2000_20261220.log`; prod N=1340=ceil10(1271+48+15) RESULT cond2=1 depth=4 |Y|=4 N=1340/1350 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 LMAX 1267 `drafts/halving_t10_prod_v6_n1340_20261220.log`, export `drafts/stoll_q_t10_export.json`, Q-verifier ok=1 VERIFY_EXIT:0 `drafts/stoll_q_t10_verify.log` — quote prod never diag, GRH label mandatory; S1a/S1b/S1c+Coleman/theory, GRH removal, Lean transcription/wiring OPEN, closes no row wholesale); t12 cond2 prod v7 N=1970/1980 LANDED swarm41 GRH-conditional (RESULT cond2=1 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 `drafts/halving_t12_prod_v7_n1970_20261220.log`, export `drafts/stoll_q_t12_export.json` sha256 `ea180a41…40f1`, Q-verifier ok=1 VERIFY_EXIT:0 shape-only) BUT exact-loss gate (`drafts/t12_prod_queue_exact.md` §3.2) NOT met as written (prod per-depth 115/873/1460/1869/1889 Lmax=1889 cert_min=100 vs diag 116/875/1464/1876/1896 Lmax=1896, Y_equal=True) — prod PASS claim ALLOWED swarm42 (benign shift, exact-loss gate superseded, GRH/Stage-1 ceilings — header delta); t14 cond2 prod retry1 N=2510/2520 LANDED quotable benign-tolerance (swarm43 header: diag retry1 N=2800 pricing-only Lmax=2426, prod attempt1 dead no-EXIT, prod retry1 RESULT cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 `drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`, export `drafts/stoll_q_t14_export.json` sha256 `44ae5462…1362`, Q-verifier ok=1 VERIFY_EXIT:0 shape-only, prod losses {0:134,1:1117,2:1891,3:2420,4:2425} Lmax=2425≤2426+15 minprec=95≥64 Y_equal=True — GRH-conditional Stage-1/halving not true-Ann, driver-trust, never t14/Branch/H2 closed); t15 cond2 NOT run, next slot — v3 cond1=1 s=5 GRH-conditional + norm-audit star discharged, diag repriced N=3460/3470 + toy/calib N=190 (`drafts/next_slots_after_t14diag.md` §2, stale 7180/9000 superseded, diag pricing-only no-PASS-claim, prod ceil10(68+Lmax+15) never auto-queued); no toy/calib/diag/prod/Q-verifier yet, no cond2 PASS claim; t16 cond2 NOT run — v3 cond1=1 s=3 GRH-conditional isoUsed=2 does not clear pricing sheet Gate A (iso discharge: Route A replacement re-export with s∈[3,5]/cond1 re-earned, or written B2a acceptance), and t11-veto Gate C + t12/t14/t15 order remain (`drafts/t16_halving_diag_pricing.md`: conditional toy/calib N=200 + diag N=10000/10010, no-PASS-claim pricing); no toy/calib/diag/prod/Q-verifier, no cond2 PASS claim; t17 cond2 NOT run — v3 cond1=1 s=5 GRH-conditional isoUsed=2 kerDimUpper=7 does not clear iso Gate A (Route A replacement re-export s∈[5,7]/cond1 re-earned, or written B2a acceptance), t11-veto/order gates likewise unlifted; no toy/calib/diag/prod/Q-verifier, no cond2 PASS claim; t18 cond2 NOT run — v3 cond1=1 s=11 GRH-conditional isoUsed=0 kerDimUpper=11 clears the export gate, halving still owed under rollout/veto order, no cond2 PASS claim; halving v7 fix+real-tree regression landed (t6/t8/t10 cond2=1 EXIT:0, t11 diag N=4200 cond2=1 EXIT:0 diag-not-prod); Q-verifier DISCHARGED shape-only (self-test PASS failures=0, t6 s=3/t8 s=3/t10 s=2/t11-diag s=4 ok=1 VERIFY_EXIT:0, verify2 logs) — checks HalfCert shape + exported residual >=T + F2 cond2 only, does NOT recompute residuals/halving/tree/constancy; S1b residual recompute owed (export witnesses + independent recompute or keep S1b label), PASS never residual-verified (§11 P1); Stage-1 Branch B gate rows necessary-not-sufficient; P₀ gate is α₀-unit/c_e Newton polygon (j0 insufficient) (§11 P1/P4) |
| 51 | `BranchBDivisors.dvd_mod6` (`:105`, structure `:103`) | formalization | leaf H2 divisor condition (`lab/tree/R1.H2.R1.lean:84-88` hypotheses) | bridge | DISCHARGED-ELSEWHERE as leaf hypothesis; wiring owed |
| 52 | Skeleton dispatch arithmetic `no_branchB_sol` (`:127-142`), `no_curve_sol` (`:97`), `no_branchA_sol` (`:113`) | formalization | integrate skeleton into a checked file; `interval_cases` dispatch unverified (`:133-142`) | finite-curves | DRAFT — skeleton unchecked (`:1`); bridge-wiring EXIT:0 is dispatch evidence only, skeleton still DRAFT |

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
| 69 | `BridgeInterface.aligned_eq` (`quad_ideal_bridge-skeleton.lean:309`) | formalization | prime-power: `hensel_split.lean:950` (renamed 2026-12-21, unchecked) `aligned_eq_of_prime_power`; composite pattern split + Rule A/B cert table (`quad_ideal_bridge.lean:20-22`) | H1-legacy | OPEN for composite patterns; prime-power case DISCHARGED-ELSEWHERE. `aligned_yCoeff_eq_pm_one` (`quad_ideal_bridge.lean:496`) assumes the aligned form, does not prove it |
| 70 | `QadicInterface.split_root` (`qadic_aligned.lean:90`), `.hensel_lift` (`:97`) | formalization | `hensel_split.lean` split/Hensel layer (renamed 2026-12-21, unchecked) | H1-legacy | DISCHARGED-ELSEWHERE — skeleton unchecked (`qadic_aligned.lean:6-11`), no instance |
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
at `1c3418e` (full grep list checked; extraction-time — re-grep owed at `14cc796` + drafts before claiming completeness).

## 10. Headline for OBLIGATIONS.md integration

- Fully discharged and closable with evidence: rows 1–12 (spectral),
  43, 68.
- Discharged elsewhere, wiring/statement-match owed: rows 13–15,
  17, 51, 53, 55, 58, 63–67, 70, 72 (part), 74, 81, 83, 85.
- Genuinely open on H2 critical path: rows 16, 19–23, 24 (BHV),
  30–42 (Zone 3 Chabauty), 45–50 (finite curves, Wall 1 + Wall 2,
  with §11 annotations), 54, 57, 59, 77, 79–80, 82, 84, 86,
  87-92, 94, 95 (Coleman t8 fused labels, §12; 91 OPEN-PUBLISHED).
- Disposition/decision records (discharge nothing): rows
  93, 96, 97 (§12).
- Finite-data-complete but theory/GRH/audit-gated: Selmer all
  curves, C13 cond2 (GRH), C19 export + cond2 PRODUCTION
  finite layer DISCHARGED (diag N=500 pricing-only Lmax=93;
  prod N=200/210 cond2=1 depth=1 |Y|=4 stable=1 mod8
  calib=1 GRH=1 isoUsed=1 EXIT:0 LMAX 91, Q-verifier
  ok=1 VERIFY_EXIT:0; theory/GRH/iso/Lean bridge remain),
  t6/t8 cond2 prod PASS (diag pricing-only) + bridge finite
  layer Lean-checked EXIT:0 axioms ⊆ {propext}
  (identification-gated),
  t5 v3 s=2 + disk pin + cond2 PRODUCTION finite layer DISCHARGED (diag N=1400 pricing-only LMAX 854; prod N=900/910 cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=unknown isoUsed=0 EXIT:0 LMAX 851, Q-verifier ok=1 VERIFY_EXIT:0; `closed_small_t` disk slice only; theory/identification/Lean bridge remain), t4 v3 uniformity landed, t10 v3 GRH-conditional s=2 export + verifier PASS, cond2 PRODUCTION finite layer DISCHARGED GRH-conditional (diag N=2000 pricing-only Lmax=1271; prod N=1340/1350 cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0 LMAX 1267, Q-verifier ok=1 VERIFY_EXIT:0; theory/GRH-removal/Lean remain, never quote diag as PASS), Coleman t8 p3 Stage-1 FULL_STAGE1_EXPORT PASS (not true-Ann), t9 v3 cond1=0 FAIL GENUINE (adjudicated: fast s=1 void; kerSigmaDim=1, rank σ=3<s=4; Γ=⟨D0⟩ Stoll blocked, cond2 not a PASS path, enlarged-Γ/generator route + raw-nfhilbert pair-check owed), t11 v3 GRH-conditional s=4 export + verifier PASS cond1=1, cond2 prod v7 N=4030/4040 LANDED quotable benign-tolerance swarm48 (RESULT cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0, Q-verifier ok=1 shape-only, Lmax=3957 vs diag 3958 cert_min=90≥52 Y_equal=True; GRH/Stage-1 ceilings, theory/GRH/Lean remain), t12 prod v7 N=1970/1980 LANDED swarm41 (RESULT cond2=1 depth=4 |Y|=4 stable=1 mod4 calib=1 GRH=1 isoUsed=0 EXIT:0, Q-verifier ok=1 shape-only) BUT exact-loss gate not met (prod losses 115/873/1460/1869/1889 Lmax=1889 cert_min=100 vs diag 116/875/1464/1876/1896; Y_equal=True) — PASS claim ALLOWED swarm42 (benign shift, exact-loss gate superseded, GRH/Stage-1 ceilings), t14 v3 GRH-conditional s=6 export + verifier PASS cond1=1 (rank=41 kerDim=6 threshold=11 slack=5, sigma_rank=29/29=rankAug, certifyMode=0/result=0; cond2 prod retry1 N=2510/2520 LANDED quotable benign-tolerance swarm43 Lmax=2425 vs diag 2426 verifier ok=1 GRH/Stage-1 ceilings, theory/GRH/Lean remain), t15 v3 GRH-conditional s=5 export + verifier PASS cond1=1 (rank=33 kerDim=5 threshold=12 slack=7, sigma_rank=31/31=rankAug, certifyMode=0/result=0, norm-audit star discharged; cond2 not run, next diag repriced N=3460 pricing-only, theory/GRH/Lean remain), t16 v3 GRH-conditional iso-upper s=3 export + verifier PASS cond1=1 isoUsed=2 (rank=53 kerDim=3 threshold=13 slack=10 kerDimUpper=5 gate=PASS_threshold_iso_upper, sigma_rank=33/33=rankAug, certifyMode=0/result=0, 4 warnings incl. 2 ALGEBRAIC-B2a iso rows v=2 true span 13/15; quote kerDimUpper=5/honest slack 8 never bare kerDim=3 exactness, cond2 not run priced toy/calib N=200 + diag N=10000 gated on iso discharge + lifting t11 veto + t12/t14/t15 order, theory/GRH/iso/Lean remain), cond2 finite layer
  (identification-gated), t4/t5 (finite gate discharged,
  transcription owed). No row above is closed
  wholesale by finite data alone.
- Vacuous fields that must be restated before they can mean
  anything: rows 44, 62, 71. Citing `ArchAHypotheses`,
  `WittAuditHypotheses`, or `QadicInterface` as assuming their
  named content would be a claim-discipline violation.
- Superseded conditional routes kept for honesty: rows 25–29
  (abc), 56, 60.

## 11. Post-00:32 evidence annex (provisional P-ids; not labelled Lean hypotheses yet)

Added 2026-12-20 00:32 PST (exec2 §4 over exec1 §5). Each item:
owner role + evidence link + status OPEN unless stated. Dated
post-freeze deltas (2026-12-20 ~00:40 PST, swarm11): t5 full-basis
v3 re-export LANDED (P1/P3 updated); C19 halving execution sheet
ready with toy QUEUED, not run (P1). Nothing here closes a
numbered row wholesale; sub-gates are annotated in place.

- P1 cond2 rollout (owner: finite-curves) — OPEN, sub-gates:
  - Cond2 finite-layer audit DISCHARGED at finite-data ceiling:
    `drafts/cond2_v3_audit.md` + axioms EXIT:0
    (`drafts/check_20261219_cond2_axioms.log`: 10/12 theorems no
    axioms, `cond2_c13` pair propext-only; no
    sorryAx/Classical.choice/Quot.sound). Identification gates
    OPEN: transcribed-list identification, S1a/S1c, S1b+GRH
    (C13), header verifier gates; not wired into curve_B,
    closes neither C7 nor C13. Lean transcription per
    `drafts/lean_cond2_wiring_plan.md` (C7 tag `im_eq_pi2Gamma`;
    C13 must not shrink curve_B unconditionally while GRH=1).
  - C19 exporter DISCHARGED as finite gate: export2 RESULT
    rank=46 kerDim=6/kerDimUpper=7 sigma_rank=39/39 s=6 cond1=1
    isoUsed=1 GRH=1 EXIT:0
    (`drafts/pari_20261219_c19_selmer_export2.log`), verifier
    PASS (0 errors, 4 warnings) VERIFY_EXIT:0
    (`drafts/c19_verify.log`); warnings recorded, not blockers:
    GRH-conditional class/units, fieldDisc cofactor, 2 quadpair
    + 14 divpoly exporter-asserted, 1 iso witness — quote
    kerDimUpper=7, never bare kerDim at isoUsed=0 strength.
    First C19 run died (no RESULT/EXIT/JSON), not evidence.
  - C19 cond2 PRODUCTION finite layer DISCHARGED,
    theory/GRH/iso/Lean OPEN (diag dated delta
    2026-12-20 ~01:49 PST, swarm16; prod dated delta
    ~01:59 PST, swarm17; ladder
    `drafts/c19_halving_reprice.md`, N=230/240 void,
    diag-first): toy EXIT:0 pass=1
    (`drafts/stoll_q_c19_toy_20261220.log`; first attempt
    EXIT:127 `/usr/bin/time` absent, no CAS ran, restarted
    with python RSS wrapper — not evidence either way) and
    calib EXIT:0 calib=1
    (`drafts/stoll_q_c19_calib_20261220.log`), preflight
    s=6=kerDim kerSigmaDim=0 rankSigma=6 floor T=84
    reps=[4,12,20,28]; diagnostic N=500 RESULT stoll_q t=19
    s=6 cond2=1 tag=q_computed depth=1 |Y|=4 N=500/510
    stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1 EXIT:0,
    LMAX 93 (`drafts/halving_c19_diag_v6_n500_20261220.log`,
    export `drafts/stoll_q_c19_diag_v6_n500_export.json`).
    Diag is explicitly no-PASS-claim finite-layer/pricing
    evidence (t6/t8 convention): never quote diag cond2=1
    as the C19 cond2 PASS, however green RESULT/EXIT look.
    Production DISCHARGED: (i) prod N=200
    (=ceil10(99+diagLmax93), T84+margin15) launched 01:47 PST,
    RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1
    |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1
    isoUsed=1, EXIT:0, LMAX 91, elapsed 700.3s
    (`drafts/halving_c19_prod_v6_n200_20261220.log`, export
    `drafts/stoll_q_c19_export.json`, header
    selmer_json_sha256 `af8a7938…3286`, grh=true,
    iso_used=1, N_pair [200,210]); note prod LMAX 91 ≠
    diag 93 (recorded verbatim, ≤ diag; earlier
    "changed Lmax = stop" gate superseded by this dated
    discharge — do not quote Lmax=93 for prod); (ii)
    Q-verifier PASS: RESULT stoll_q_verifier t=19 s=6
    rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1
    ok=1, VERIFY_EXIT:0 (`drafts/stoll_q_c19_verify.log`).
    Cond2 claim only at verbatim strength "cond2=1 modulo
    GRH ambient + ALGEBRAIC-B2a iso row at v=2 (true span
    17/18, kerDimUpper=7) + B2a/S1a pairing
    identification", never bare, never at C13 isoUsed=0
    strength, quote prod never diag. Remaining: (iii)
    theory: S1a/S1b/S1c identification (transcribed σ/qSet
    = actual Selmer σ / q(i(X)+Γ)), Coleman shape/vanishes,
    theory fields rows 47/49, Lean transcription + wiring
    into `curve_B` (row 20); (iv) GRH removal (P7, δ≤slack
    route; GRH=1 tag carried, not discharged by halving);
    (v) iso row: true-row replacement + re-export isoUsed=0
    (halving rerun if σ/testCoeffs change; Y reusable iff
    testLabels/testCoeffs unchanged) or written B2a
    true-annihilator justification — slack absorbs the
    bound, not the cond2 trust gap. No row closed wholesale.
  - Branch A t6/t8 v3 full-basis exports DISCHARGED as finite
    gate: s=3, RESULT + EXIT:0, certify mode=2 result=1,
    verifier PASS VERIFY_EXIT:0
    (`drafts/pari_20261220_t{6,8}_selmer_v3.log`,
    `drafts/t{6,8}_v3_verify.log`); t6 ker3=threshold slack0
    depUsed=1 carried labelled, 1 quadpair warning; t8 ker3
    threshold5 slack2, 2 warnings. Earlier halving EXIT:4
    ladders (t6 N=100/140/180, t8 N=120/160/200) superseded by
    measured-loss repricing; do not widen tolerance, do not
    extend the N ladder by inertia, do not silently extend caps.
  - t6 cond2 DISCHARGED as finite gate (production): diag
    N=600 RESULT cond2=1 EXIT:0 was no-PASS-claim pricing
    (Lmax=567, `drafts/halving_t6_diag_v6_n600_20261220.log`);
    prod N=610 RESULT stoll_q t=6 s=3 cond2=1 depth=4 |Y|=4
    N=610/620 stable=1 constancy=mod4 calib=1 GRH=unknown
    isoUsed=0 EXIT:0
    (`drafts/halving_t6_prod_v6_n610_20261220.log`,
    export `drafts/stoll_q_t6_export.json`), Q-verifier
    cond2=1 claimed=1 excluded=0 consistent=1 ok=1
    VERIFY_EXIT:0 (`drafts/stoll_q_t6_verify.log`).
    GRH=unknown is the halving tag only; unconditionality
    rests on the certifyMode=2/certifyResult=1 v3 export.
    Bridge finite layer DISCHARGED (2026-12-20 ~01:24 PST):
    regenerated `drafts/h2_stoll_cond2_bridge.lean` sha256
    `2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
    serialized check EXIT:0, 10s, Lean 4.34.1
    (`drafts/check_20261220_cond2_bridge_t6t8.log`); axiom gate
    EXIT:0 (`drafts/check_20261220_cond2_t6t8_axioms.log`):
    `shape_t6`/`cond1_t6`/`ker_sigma_t6_trivial`/
    `sigmaD0_t6_eq`/`im_sigma_t6_enumeration` no axioms,
    `cond2_t6`/`cond2_t6_excluded` propext-only (never quote
    as axiom-free); no sorryAx/Classical.choice/Quot.sound/
    ofReduceBool. Finite layer only: transcribed Bool lists
    (s=kerDim=3, |Y|=4, N_pair [610,620], constancy mod4,
    depUsed=1 quoted with every t6 claim).
    Remaining t6: S1a/S1b/S1c identification (transcribed
    σ/qSet = actual Selmer σ / q(i(X)+Γ)), Coleman
    shape/vanishes, theory fields (rows 47/49), wiring into
    `curve_A`/bridge dispatch (bridge file unchanged) — no
    row closed wholesale.
  - t8 cond2 DISCHARGED as finite gate (production),
    diag-vs-prod distinction load-bearing: diag N=1400
    RESULT cond2=1 depth=4 stable=1 calib=1 EXIT:0
    (`drafts/halving_t8_diag_v6_n1400_20261220.log`)
    + Q-verifier ok=1 (`drafts/stoll_q_t8_diag_v6_n1400_verify.log`)
    was explicitly no-PASS-claim pricing evidence (Lmax=1225),
    NOT quotable as cond2. Production N=1280 (=T40+Lmax+15;
    first attempt truncated no EXIT, restarted same N/cap)
    RESULT stoll_q t=8 s=3 cond2=1 depth=4 |Y|=4 N=1280/1290
    stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0
    EXIT:0 (`drafts/halving_t8_prod_v6_n1280_20261220.log`,
    export `drafts/stoll_q_t8_export.json`), Q-verifier
    cond2=1 claimed=1 excluded=0 consistent=1 ok=1
    VERIFY_EXIT:0 (`drafts/stoll_q_t8_verify.log`) — quote
    prod, never diag. GRH=unknown tag as t6; unconditionality
    rests on certifyMode=2/certifyResult=1 v3 export.
    Bridge finite layer DISCHARGED (same file/logs as t6):
    `shape_t8`/`cond1_t8`/`ker_sigma_t8_trivial`/
    `sigmaD0_t8_eq`/`im_sigma_t8_enumeration` no axioms,
    `cond2_t8`/`cond2_t8_excluded` propext-only; s=kerDim=3,
    |Y|=4, N_pair [1280,1290], constancy mod4, depUsed=0.
    Remaining t8: S1a/S1b/S1c identification, Coleman
    shape/vanishes, theory fields (rows 47/49), wiring into
    `curve_A`/bridge dispatch — no row closed wholesale.
  - t5 full-basis re-export DISCHARGED as finite gate (dated
    delta, post-00:32): v3 RESULT rank=13 kerDim=2
    threshold=2 slack=0 kerDimUpper=2 certifyMode=2
    certifyResult=1 sigma s=2 cond1=1 isoUsed=0 depUsed=0
    EXIT:0 (`drafts/pari_20261220_t5_selmer_v3.log`), verifier
    PASS (0 errors, 1 quadpair warning) VERIFY_EXIT:0
    (`drafts/t5_v3_verify.log`).
  - t5 disk pin + cond2 PRODUCTION finite layer DISCHARGED,
    theory/identification/bridge OPEN (disk dated delta
    2026-12-20 ~01:30 PST, swarm15; cond2 dated delta
    ~02:06 PST, swarm18): `drafts/t5_disk_pin.md`
    derives X_t5={y≡0 (mod 4)}, reps 4,8,12,16,20,24,28,32,
    `--branch zone3`, from the `closed_small_t` consumer slice
    (`y>2000`, `4∣y`, row 16) — exact for that slice, equal as a
    set to Branch A disk but not inherited from it; scope limit
    load-bearing: does not cover all-y `h_zone3_t5` (row 59),
    Branch B reps 4,12,20,28 alone would be invalid (miss
    y≡0 mod8 half). Gate G-T5-DISK recorded in every t5 log
    header. Halving then run: toy EXIT:0
    (`drafts/halving_t5_toy_v6_20261220.log`, pass=1) and calib
    EXIT:0 (`drafts/halving_t5_calib_v6_20261220.log`, calib=1),
    preflight s=2=kerDim; diagnostic (no-PASS-claim) EXIT:4 x3:
    N=460 (`drafts/halving_t5_diag_v6_n460_20261220.log`, halve
    rep16 depth1), rerun1 N=500
    (`drafts/halving_t5_diag_v6_n500_20261220.log`, rep16,
    loss_from_N=499 trust-floor), rerun2/2 N=590
    (`drafts/halving_t5_diag_v6_n590_20261220.log`, rep32
    depth1) — guard/precision refusal working, not a cond2
    failure and not a PASS; ladder exhausted at pre-registered
    max 2 reruns, then no prod run/Q-export/verifier/cond2
    claim (superseded by repriced discharge below). Next: reprice from measured loss / main-agent
    decision before any further N (do not extend ladder or
    widen tolerance by inertia, do not shrink reps/disk);
    second kernel vector still UNIDENTIFIED, theory/Coleman/
    Lean transcription still owed — no row closed wholesale.
    Superseding cond2 discharge (swarm18): repriced diag
    N=1400 RESULT cond2=1 depth=4 |Y|=4 N=1400/1410 stable=1
    constancy=mod4 calib=1 GRH=unknown isoUsed=0 EXIT:0,
    LMAX 854 (`drafts/halving_t5_diag_v6_n1400_20261220.log`,
    diag Q-verifier ok=1 VERIFY_EXIT:0) was no-PASS-claim
    pricing only — never quote diag as the PASS. Production
    N=900 (=ceil10(diagLmax854+T28+15)) RESULT stoll_q t=5
    s=2 cond2=1 tag=q_computed depth=4 |Y|=4 N=900/910
    stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0
    EXIT:0, LMAX 851 (≠ diag 854, recorded verbatim)
    (`drafts/halving_t5_prod_v6_n900_20261220.log`, export
    `drafts/stoll_q_t5_export.json`), Q-verifier
    rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1
    ok=1 VERIFY_EXIT:0 (`drafts/stoll_q_t5_verify.log`).
    GRH=unknown is the halving tag only; unconditionality
    rests on v3 certifyMode=2/certifyResult=1 export.
    Finite layer only, on pinned disk X={y≡0 mod4}
    reps 4,8,…,32: discharges cond2 finite gate for the
    `closed_small_t` slice (row 16), not all-y `h_zone3_t5`
    (row 59). Remaining: S1a/S1b/S1c identification
    (transcribed σ/qSet = actual Selmer σ / q(i(X)+Γ);
    second kernel vector UNIDENTIFIED), Coleman
    shape/vanishes + theory fields, Lean bridge
    transcription (t5 not yet in cond2 bridge; t6/t8 only)
    + wiring into `closed_small_t`/dispatch — no row
    closed wholesale.
  - t4 uniformity re-export DISCHARGED as finite gate (dated
    delta 2026-12-20 ~01:20 PST): v3 RESULT rank=13 kerDim=1
    threshold=1 slack=0 kerDimUpper=1 kerEqD0=1 certifyMode=2
    certifyResult=1 sigma_rank=9/9 cond1=1 g0ok=1 isoUsed=0
    depUsed=0 EXIT:0 (`drafts/pari_20261220_t4_selmer_v3.log`,
    json `drafts/t4_selmer_fast_v3.json`), verifier PASS
    (0 errors, 1 quadpair exporter-asserted warning)
    sigmaCols=1=kerDim s=1 VERIFY_EXIT:0
    (`drafts/t4_v3_verify.log`). Uniformity/provenance debt
    closed; cond1 quotable in uniform form. Remaining t4:
    quadpair warning as recorded, Lean transcription, theory
    rows 36–37/39–42.
  - t10 v3 full-basis export DISCHARGED as GRH-conditional
    finite gate (dated delta 2026-12-20 ~02:09 PST, swarm19):
    RESULT t10_selmer schemaVersion=2 rank=37 kerDim=2
    threshold=7 slack=5 kerDimUpper=2 gate=PASS_threshold
    Md0ok=1 kerEqD0=0 certifyMode=0 certifyResult=0
    sigma_rank=21/21 cond1=1 g0ok=1 isoUsed=0 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t10_selmer_v3.log`, json
    `drafts/t10_selmer_fast_v3.json`), verifier PASS
    (0 errors, 3 warnings: GRH-conditional class/units,
    fieldDisc cofactor, 4 quadpair + 6 divpoly
    exporter-asserted) sigmaCols=2=kerDim s=2
    VERIFY_EXIT:0 (`drafts/t10_v3_verify.log`). Quote
    cond1 only with GRH-conditional label in same
    sentence; certifyMode=0 is not unconditionality
    (t9–t12 certify EXIT:124 @900s on record, P7).
    t10 cond2 diag finite layer LANDED pricing-only
    (swarm21): toy EXIT:0 pass=1
    (`drafts/halving_t10_toy_v6_20261220.log`), calib
    EXIT:0 calib=1 (`drafts/halving_t10_calib_v6_20261220.log`),
    diag N=2000 RESULT stoll_q t=10 s=2 cond2=1
    depth=4 |Y|=4 N=2000/2010 stable=1
    constancy=mod4 calib=1 GRH=1 isoUsed=0 EXIT:0
    (`drafts/halving_t10_diag_v6_n2000_20261220.log`,
    export `drafts/stoll_q_t10_diag_v6_n2000_export.json`),
    Lmax=1271 (max loss_from_N, T=48) pricing prod
    N≈ceil10(1271+48+15)=1340. Diag is no-PASS-claim:
    never quote diag cond2=1 as the t10 PASS.
    t10 cond2 PRODUCTION finite layer DISCHARGED,
    GRH-conditional (swarm22): prod N=1340 RESULT
    stoll_q t=10 s=2 cond2=1 depth=4 |Y|=4
    N=1340/1350 stable=1 constancy=mod4 calib=1
    GRH=1 isoUsed=0 EXIT:0
    (`drafts/halving_t10_prod_v6_n1340_20261220.log`,
    export `drafts/stoll_q_t10_export.json`), LMAX 1267
    (max loss_from_N; diag Lmax was 1271 — quote prod),
    Q-verifier RESULT rankSigma=2 cond2=1 claimed=1
    excluded=0 consistent=1 ok=1 VERIFY_EXIT:0
    (`drafts/stoll_q_t10_verify.log`). Quote only with
    GRH-conditional label (v3 certifyMode=0/result=0).
    Remaining t10: S1a/S1b/S1c identification,
    Coleman/theory, GRH removal, Lean transcription/
    wiring — no row closed wholesale.
  - t9 v3 full-basis export LANDED, Stoll cond1 FAILS
    (dated delta 2026-12-20 ~02:13 PST, swarm20):
    RESULT t9_selmer schemaVersion=2 rank=28 kerDim=4
    threshold=6 slack=2 kerDimUpper=4
    gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
    certifyMode=0 certifyResult=0 sigma_rank=19/19
    cond1=0 g0ok=1 isoUsed=0 depUsed=0 clgp order 2
    EXIT:0 (`drafts/pari_20261220_t9_selmer_v3.log`,
    json `drafts/t9_selmer_fast_v3.json`), verifier
    PASS (0 errors, 2 warnings: GRH-conditional
    class/units; 4 quadpair + 2 divpoly
    exporter-asserted) sigmaCols=4=kerDim s=4
    VERIFY_EXIT:0 (`drafts/t9_v3_verify.log`).
    Finite-layer reading, load-bearing: sigmaMatrix
    (19×4) has rank σ=3, kerSigmaDim=1,
    kerSigmaBasis=(1,0,1,1), d0Coords=(1,0,0,1),
    sigmaD0≠0 (g0ok=1) — so ker σ is 1-dimensional
    but spanned by a vector outside ⟨d0⟩, i.e.
    cond1 (ker σ⊆⟨d0⟩) fails by exactly one
    dimension. sigma_rank=19/19 is rankAug/
    ambientCandidateRank, not rank σ; quoting it
    as "σ full rank" at t9 is a claim-discipline
    violation. Likewise gate=PASS_threshold is
    only kerDim=4≤6 and verifier PASS is only
    shape/kernel/witness recomputation — neither
    is a cond1/cond2/Stoll PASS. Supersedes the
    2026-12-19 `pari_20261219_t9_selmer_fast2.log`
    cond1=1 line and every "all curves cond1=1"
    summary at t9. Adjudicated GENUINE (swarm23,
    `drafts/t9_cond1_adjudication.md`): the fast
    cond1=1 was void, not contradicted — fast caller
    passed Bmat=⟨d0⟩ s=1, so cond1 held by
    construction and tested only σ(d0)≠0 (the one
    fact it did establish, sigmaD0 weight 4); v3
    Bmat=kerBasis s=4=kerDim. M/ker/d0/witnesses/
    ambient gens identical entrywise across logs,
    sigStageFast body byte-identical, caller Bmat
    the sole σ-relevant diff; F2 recomputation from
    JSON confirms Σ 19×4 rank 3, ker Σ=⟨(1,0,1,1)⟩,
    Σ·d0Coords=sigmaD0≠0. Basis-choice (GL₄-invariant),
    test-row (rankAug=19/19 complete dual), and
    exporter/JSON artefacts ruled out; no rerun of
    the Selmer exporter needed/wanted. Standing
    caveats: GRH ambient (v's Selmer existence
    GRH-conditional, clgp order 2 — cannot
    rehabilitate void fast cond1=1 at any GRH
    status) + B2a/S1a Gram pairing identification.
    Independent raw-nfhilbert pair-check owed
    (adjudication §4B: 38 calls, α_v all +1 +
    α_d0 sign control; pass upgrades pairing values
    to raw-Hilbert-certified, never the GRH label;
    any α_v −1 withdraws v3 Σ). Until it lands,
    cond1=0 quotable at v3-export strength with
    GRH+B2a labels in same sentence. Any other
    curve's fast-log cond1 still unquotable without
    its v3 s=kerDim export.
    Implications: (i) Γ=⟨D0⟩ Stoll Thm 2.1 route
    BLOCKED at t9 — cond2 halving is downstream
    of cond1, so do not launch/queue t9 halving
    as a discharge path and do not promote any
    D0-only Coleman row at t9 on cond2 alone;
    (ii) cheapest repair is enlarged Γ: one extra
    independent MW class whose Selmer coordinates
    lie in span{d0,(1,0,1,1)}\⟨d0⟩ makes
    ker σ⊆span Γ and restores cond1 (then cond2
    must be recomputed against enlarged π₂(Γ),
    |im σ|=8 vs |π₂(Γ)|=4); generator search
    targeted at those coordinates, else true-Ann
    Coleman / MW sieve / parked 4-descent/CT
    (`drafts/branchA_marginal_ker_fallback.md`
    §§3–6 — note its G1 "fail iff dim ker Σ≥2"
    shorthand is incomplete: dim=1 with wrong
    span, as here, also fails); (iii) GRH removal
    (P7) does not repair cond1 — certifying the
    same ambient preserves exported σ/ker σ;
    only a genuinely smaller true Selmer (extra
    local kill / class-group correction) or
    enlarged Γ changes the verdict, and neither
    is on disk; (iv) cond1=0 alone proves nothing
    about rational points, rank, or Sha at t9 —
    it is failure of this finite certificate
    route, not a t9 closure or obstruction proof.
    Remaining t9: raw-nfhilbert pair-check (§4B),
    generator/enlarged-Γ search (δ-image v class)
    or alternative route decision, S1a/S1b/S1c,
    Coleman/theory, GRH removal, Lean
    transcription/wiring — no row closed wholesale.
  - t11 v3 full-basis export DISCHARGED as
    GRH-conditional finite gate (dated delta
    2026-12-20 ~02:23 PST, swarm23): RESULT
    t11_selmer schemaVersion=2 rank=22 kerDim=4
    threshold=8 slack=4 kerDimUpper=4
    gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
    certifyMode=0 certifyResult=0 sigma_rank=23/23
    cond1=1 g0ok=1 isoUsed=0 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t11_selmer_v3.log`, json
    `drafts/t11_selmer_fast_v3.json` sha256
    `dc21cc7a…bc28`), verifier PASS (0 errors,
    2 warnings: GRH-conditional class/units;
    6 quadpair + 2 divpoly exporter-asserted)
    sigmaCols=4=kerDim s=4 VERIFY_EXIT:0
    (`drafts/t11_v3_verify.log`). In-log
    kerSigmaDim=0 (rank σ=4=s, σ injective on ker;
    sigma_rank=23/23 is rankAug, quote cond1 with
    s=4 + GRH label, certifyMode=0 is not
    unconditionality, t11 certify EXIT:124 @900s
    on record P7). Supersedes any 2026-12-19
    fast-log t11 cond1 shorthand (s<kerDim void).
    t11 cond2: toy EXIT:0 pass=1
    (`drafts/halving_t11_toy_v6_20261220.log`),
    calib EXIT:0 calib=1
    (`drafts/halving_t11_calib_v6_20261220.log`),
    preflight s=4 kerDim=4 kerSigmaDim=0
    rankSigma=4 sigmaD0_nonzero=1 floor T=52
    reps 4,8,…,32; diag N=2100 launched
    2026-12-20T10:23:02Z cap1800 gp-timeout600
    pricing-only no-PASS-claim
    (`drafts/halving_t11_diag_v6_n2100_20261220.log`,
    sheet `drafts/t11_halving_diag_pricing.md`)
    ended EXIT:4 with no RESULT (dated delta
    2026-12-20 ~02:26 PST, swarm24): FAIL
    stage=halve rep=16 depth=1 path=root/D0
    deg_a=10 min_abs_prec=1104 loss_from_N=996
    T=52, no verified half deg_w 0..10
    (deg_w=9 PrecisionExhaustedError Mumford
    invariant remainder vals 40..48;
    deg_w=10 pp_divmod leading coeff
    abs_prec=27 < trust_floor T=52); NODE max
    loss_from_N=1464 (rep32 depth1 pairing D0)
    is not Lmax and no Lmax/prod N is priced
    yet. EXIT:4 = guard/precision refusal,
    never a cond2 failure, no cond2=0/PASS
    claim. Reprice landed
    (`drafts/t11_diag_reprice.md`: hidden loss
    2073 saturated, one escalation N=4200);
    escalation diag N=4200 launched
    2026-12-20T10:30:35Z cap1800 gp-timeout600
    pricing-only no-PASS-claim
    (`drafts/halving_t11_diag_v6_n4200_20261220.log`)
    ended SECOND EXIT:4 with no RESULT (dated
    delta 2026-12-20 ~02:35 PST, swarm26):
    FAIL stage=halve rep=32 depth=1
    path=root/D0 deg_a=10 min_abs_prec=2735
    loss_from_N=1465 T=52, pairing vec 0
    (divisible), no verified half deg_w 0..10
    (deg_w=9 rejected candidate, embedded
    loss 1530 excluded; deg_w=10 Cantor
    leading coeff abs_prec=6 < T=52); hidden
    loss 4200−6=4194 saturated vs budget 4148
    (censored lower bound), NODE max
    loss_from_N=3570 (rep16 depth1 double —
    rep16 now cleared) is not Lmax, no Lmax/
    prod N priced. EXIT:4 = guard/precision
    refusal, never cond2 failure, no
    cond2=0/PASS claim; reprice forecast
    Lmax≳3430 falsified. One-escalation rung
    spent: STOP-AND-REPORT, no automatic
    second escalation/+60 ladder/widened
    tolerance/trust floor — further N/diag
    needs new main/Jason decision. Only after
    a successful diag: prod
    N=ceil10(52+Lmax+15) + Q-verifier.
    Remaining t11 (updated swarm48, head delta
    ~06:45 PST): v7 diag N=4200/4210 EXIT:0
    pricing DISCHARGED (Lmax=L_pairing=3958,
    diag never quoted as prod/PASS); prod v7
    N=4030/4040 LANDED quotable benign-tolerance
    (RESULT cond2=1 depth=4 |Y|=4 stable=1
    constancy=mod4 calib=1 GRH=1 isoUsed=0
    EXIT:0, export sha256 `e0eef35b…314bde`,
    Q-verifier ok=1 VERIFY_EXIT:0 shape-only,
    prod losses {0:259,1:2153,2:3377,3:3918,
    4:3957} Lmax=3957≤3958+15, cert_nodes=30
    cert_min=90≥T=52, worst min_abs_prec=73,
    Y_equal=True, acceptance overall True,
    excluded=[] — header ceilings: GRH-
    conditional, Stage-1/halving not true-Ann,
    driver-trust, S1b residual recompute owed).
    Remaining: S1a/S1b/S1c identification,
    Coleman/theory, GRH removal, Lean
    transcription/wiring — no row closed
    wholesale.
  - t12 v3 full-basis export DISCHARGED as
    GRH-conditional finite gate (dated delta
    2026-12-20 ~02:30 PST, swarm25): RESULT
    t12_selmer schemaVersion=2 rank=32 kerDim=7
    threshold=9 slack=2 kerDimUpper=7
    gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
    certifyMode=0 certifyResult=0 sigma_rank=25/25
    cond1=1 g0ok=1 isoUsed=0 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t12_selmer_v3.log`, json
    `drafts/t12_selmer_fast_v3.json` sha256
    `b5efe3fd…fb01`), verifier PASS (0 errors,
    3 warnings: GRH-conditional class/units;
    fieldDisc large cofactor unresolved against S
    by trial division; 6 quadpair + 5 divpoly
    exporter-asserted) sigmaCols=7=kerDim s=7
    ambientDim=39 VERIFY_EXIT:0
    (`drafts/t12_v3_verify.log`). In-log
    kerSigmaDim=0 (rank σ=7=s, σ injective on ker;
    sigma_rank=25/25 is rankAug, quote cond1 with
    s=7 + GRH label in same sentence;
    certifyMode=0/result=0 is not
    unconditionality, t12 certify EXIT:124 @900s
    on record P7). Rerun-after-sigterm log is the
    quotable one; the earlier sigterm-truncated
    attempt (`drafts/pari_20261220_t12_selmer_v3_sigterm.log`,
    no RESULT) establishes nothing. Supersedes
    any 2026-12-19 fast-log t12 cond1 shorthand
    (s<kerDim void). t12 cond2 halving
    (cond1=1 at s=kerDim, GRH-conditional):
    toy v7 N=160 EXIT:0 (`RESULT stoll_q_toy
    mu1_zero=1 mu_minus_z_sigmaD0=1 pass=1`,
    `drafts/halving_t12_toy_v7_20261220.log`)
    + calib v7 N=160 EXIT:0 (`calib=1`,
    `drafts/halving_t12_calib_v7_20261220.log`),
    both diag-not-prod. Diag attempt1 v7
    N=5700 (`drafts/halving_t12_diag_v7_n5700_20261220.log`,
    START 2026-12-20T11:59:48Z, last write
    12:06:38Z) VOID: no RESULT, no EXIT,
    process absent at 12:07Z, cause
    parent-run-end/unknown (per retry1
    PRIOR_ATTEMPT line); depth-1 partial NODEs
    (loss max seen 674) establish nothing —
    not a cond2 failure, not PASS, partial
    losses are not Lmax and price no prod N.
    Diag retry1 v7 N=5700
    (`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`,
    START 12:07:55Z cap1800 gp-timeout600
    memGate=PASS, same v7 sha256 `5aacec3d…a7f9`
    + json `b5efe3fd…fb01`) VOID (swarm38):
    last write 12:10:29Z, no RESULT line, no
    EXIT, pid858373 absent at 12:12Z, cause
    parent-run-end/unknown (detached died at
    parent run end, per retry2 header);
    depth-0 partial NODEs establish nothing —
    not a cond2 failure, not PASS, partial
    losses are not Lmax and price no prod N.
    Diag retry2 v7 N=5700
    (`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`,
    START 12:11:32Z cap1800 gp-timeout600,
    same v7 sha256 `5aacec3d…a7f9` + json
    `b5efe3fd…fb01`) VOID (swarm39): last
    write 12:28:53Z, killed by runtime restart
    ~12:29Z mid-stability-tree depth1 (per
    retry3 header), no RESULT, no EXIT;
    first-tree depth4 loss_max_seen=1896 is
    partial-not-Lmax and prices no prod N —
    not a cond2 failure, not PASS. Diag
    retry3 v7 N=5700 DISCHARGED as
    GRH-conditional diag-not-prod pricing
    (swarm40, START 12:29:53Z cap1800
    gp-timeout600,
    `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`):
    RESULT stoll_q t=12 s=7 cond2=1
    tag=q_computed depth=4 |Y|=4 N=5700/5710
    stable=1 constancy=mod4 calib=1 GRH=1
    isoUsed=0 EXIT:0; Lmax=L_pairing=1896
    (rep32 depth4 D0), L_half=1876,
    L_cert_res=1877, floor T=56, so prod
    priced N=ceil10(56+1896+15)=1970
    (1970/1980 pair). Diag export
    `drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json`
    sha256 `5c8cf91c…f992`, diag Q-verifier
    ok=1 VERIFY_EXIT:0 s=7 rankSigma=7
    cond2=1 claimed=1 excluded=0
    consistent=1
    (`drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`,
    shape-only scope per rollout below —
    not residual-verified, S1b still owed).
    Diag is pricing-only — never quote as
    prod/PASS. Prod v7 N=1970/1980 LANDED
    (swarm41, START 2026-12-20T12:54:32Z
    main-held cap1800 gp-timeout600
    memGate=PASS avail=464Mi,
    `drafts/halving_t12_prod_v7_n1970_20261220.log`):
    RESULT stoll_q t=12 s=7 cond2=1
    tag=q_computed depth=4 |Y|=4
    N=1970/1980 stable=1 constancy=mod4
    calib=1 GRH=1 isoUsed=0 EXIT:0;
    export `drafts/stoll_q_t12_export.json`
    sha256 `ea180a41…40f1`, Q-verifier
    ok=1 VERIFY_EXIT:0 s=7 rankSigma=7
    cond2=1 claimed=1 excluded=0
    consistent=1
    (`drafts/stoll_q_t12_prod_v7_verify_20261220.log`,
    shape-only — not residual-verified,
    S1b still owed). BUT exact-loss gate
    (`drafts/t12_prod_queue_exact.md` §3.2:
    NODE Lmax=1896, per-depth
    116/875/1464/1876/1896, any change =
    stop, quote neither run as prod until
    reconciled) NOT met as written:
    LOSSCHECK prod per_depth
    {0:115, 1:873, 2:1460, 3:1869, 4:1889}
    Lmax=1889 cert_nodes=30 cert_min=100
    (≥T=56) vs diag
    {0:116, 1:875, 2:1464, 3:1876, 4:1896}
    Lmax=1896; REPRO depth=4/4
    Y_equal=True, acceptance all True,
    excluded=[] (main NOTE 13:00Z in prod
    log). Every prod loss is ≤ diag
    (benign direction, headroom grew), but
    that reading is NOT yet adjudicated:
    prod claim wording HELD pending
    swarm41 reconciliation — benign-direction
    shift vs precision-story break — owed
    before any t12 cond2-prod/PASS claim
    and before t14 launch. Until then quote
    only "t12 prod landed, RESULT/EXIT/
    verifier as above, exact-loss gate not
    met, claim held"; never "t12 cond2
    PASS" (and never t12/Branch A/H2
    closed — GRH-conditional, Stage-1/
    halving not true-Ann regardless).
    Remaining t12: loss-shift
    reconciliation, then cond2 claim
    adjudication (both since landed, swarm42
    header delta; exact-loss gate superseded),
    S1a/S1b/S1c identification, Coleman/theory,
    GRH removal, wiring — Lean finite row LANDED
    swarm49 (header delta: bridge sha256
    `c4ce0180…bf65`, `cond2_t12`/
    `cond2_t12_excluded` propext-only, check+
    axioms EXIT:0; GRH-conditional, amended-gate,
    Stage-1-not-true-Ann, shape-only-verifier
    ceilings verbatim) — no row closed wholesale.
  - t14 v3 full-basis export DISCHARGED as
    GRH-conditional finite gate (dated delta
    2026-12-20 ~02:40 PST, swarm27): RESULT
    t14_selmer schemaVersion=2 rank=41 kerDim=6
    threshold=11 slack=5 kerDimUpper=6
    gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
    certifyMode=0 certifyResult=0 sigma_rank=29/29
    cond1=1 g0ok=1 isoUsed=0 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t14_selmer_v3.log`, json
    `drafts/t14_selmer_fast_v3.json` sha256
    `c98391f1…22a`), verifier PASS (0 errors,
    3 warnings: GRH-conditional class/units;
    fieldDisc large cofactor unresolved against S
    by trial division; 7 quadpair + 7 divpoly
    exporter-asserted) sigmaCols=6=kerDim s=6
    ambientDim=47 VERIFY_EXIT:0
    (`drafts/t14_v3_verify.log`). In-log
    kerSigmaDim=0 (rank σ=6=s, σ injective on ker;
    sigma_rank=29/29 is rankAug, quote cond1 with
    s=6 + GRH label in same sentence;
    certifyMode=0/result=0 is not
    unconditionality). Supersedes any
    2026-12-19 fast-log t14 cond1 shorthand
    (s<kerDim void). t14 cond2 prod LANDED
    quotable benign-tolerance (swarm43 header
    delta, supersedes swarm42 owed lines):
    toy/calib N=180 EXIT:0, diag N=6680
    EXIT:124 censored, diag retry1 N=2800
    pricing-only Lmax=2426, prod attempt1
    dead no-EXIT, prod retry1 N=2510/2520
    RESULT cond2=1 s=6 depth=4 |Y|=4 stable=1
    mod4 calib=1 GRH=1 isoUsed=0 EXIT:0,
    export sha256 `44ae5462…1362`, Q-verifier
    ok=1 VERIFY_EXIT:0 shape-only, prod
    Lmax=2425 vs diag 2426 minprec=95≥64
    Y_equal=True — GRH-conditional Stage-1
    not true-Ann, driver-trust, diag never
    prod's number. t12 claim ALLOWED (below).
    Remaining t14:
    S1a/S1b/S1c identification, Coleman/theory,
    GRH removal, wiring — Lean finite row LANDED
    swarm49 (header delta: bridge sha256
    `c4ce0180…bf65`, `cond2_t14`/
    `cond2_t14_excluded` propext-only, check+
    axioms EXIT:0; GRH-conditional,
    benign-tolerance, Stage-1-not-true-Ann,
    shape-only-verifier ceilings verbatim) — no
    row closed wholesale.
  - t15 v3 full-basis export DISCHARGED as
    GRH-conditional finite gate (dated delta
    2026-12-20 ~02:48 PST, swarm28): RESULT
    t15_selmer schemaVersion=2 rank=33 kerDim=5
    threshold=12 slack=7 kerDimUpper=5
    gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
    certifyMode=0 certifyResult=0 sigma_rank=31/31
    cond1=1 g0ok=1 isoUsed=0 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t15_selmer_v3.log`, json
    `drafts/t15_selmer_fast_v3.json` sha256
    `ab734961…bbd2c3`), verifier PASS (0 errors,
    3 warnings: GRH-conditional class/units;
    fieldDisc large cofactor unresolved against S
    by trial division; 6 quadpair + 6 divpoly
    exporter-asserted) sigmaCols=5=kerDim s=5
    ambientDim=38 VERIFY_EXIT:0
    (`drafts/t15_v3_verify.log`). In-log
    kerSigmaDim=0 (rank σ=5=s, σ injective on ker;
    sigma_rank=31/31 is rankAug, quote cond1 with
    s=5 + GRH label in same sentence;
    certifyMode=0/result=0 is not
    unconditionality). Norm-audit star DISCHARGED
    (corrected normTest
    `[[-1,2,5],[2,3],[11,3559559],[2,338336653],
    [5,43188611737],[11,3606249139079]]` at
    `drafts/t15_selmer_fast_v3.gp:706` + isoUsed=0,
    export queue §0/§4 gate 5 — no iso row, so no
    iso norm-constraint line owed; verifier PASS
    alone was not the discharge). Supersedes any
    2026-12-19 fast-log t15 cond1 shorthand
    (s=1 ⟨d0⟩-only, void). t15 cond2 halving NOT
    run, next slot (swarm43): diag repriced
    N=3460/3470 + toy/calib N=190
    (`drafts/next_slots_after_t14diag.md` §2;
    stale N=7180/9000 superseded) no-PASS-claim
    pricing-only, prod priced ceil10(68+Lmax+15)
    from t15's own Lmax, never auto-queued;
    no PASS claim until prod + Q-verifier ok=1
    under benign-tolerance gate + GRH/Stage-1
    ceilings (header).
    Remaining t15: cond2 diag then prod,
    S1a/S1b/S1c identification, Coleman/theory,
    GRH removal (δ≤slack=7 route, not certify),
    Lean transcription/wiring — no row closed
    wholesale.
  - t16 v3 full-basis export DISCHARGED as
    GRH-conditional, iso-upper finite gate
    (dated delta 2026-12-20 ~03:02 PST,
    swarm29; folded §10/P1 swarm30): RESULT
    t16_selmer schemaVersion=2 rank=53 kerDim=3
    threshold=13 slack=10 kerDimUpper=5
    gate=PASS_threshold_iso_upper Md0ok=1
    kerEqD0=0 certOk=1 certifyMode=0
    certifyResult=0 sigma_rank=33/33 cond1=1
    g0ok=1 isoUsed=2 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t16_selmer_v3.log`,
    json `drafts/t16_selmer_fast_v3.json`
    sha256 `dc65c5c4…bbe3a`), verifier PASS
    (0 errors, 4 warnings: GRH-conditional
    class/units; fieldDisc large cofactor
    unresolved against S by trial division;
    9 quadpair + 10 divpoly exporter-asserted;
    2 iso ALGEBRAIC-B2a, quote
    kerDimUpper=kerDim+isoUsed not bare kerDim)
    sigmaCols=3=kerDim s=3 ambientDim=56
    VERIFY_EXIT:0 (`drafts/t16_v3_verify.log`).
    In-log kerSigmaDim=0 (rank σ=3=s on the
    with-iso kernel; sigma_rank=33/33 is
    rankAug, quote cond1 only with s=3 +
    isoUsed=2 + GRH labels in same sentence;
    certifyMode=0/result=0 is not
    unconditionality). Iso star NOT discharged:
    true rows at v=2 span 13/15, last 2 rows
    iso-completion (pool rank 33/33, norm test
    {-1,2,5}, constraint rank 3/3) in a maximal
    isotropic, not proved in Im δ₂ — quote
    kerDimUpper=5 / honest slack 8, never bare
    kerDim=3 at exactness strength; s=3 kernel
    may be smaller than true Selmer, threshold
    consumer safe (5≤13), exactness/cond2-trust
    gated on Route A replacement re-export
    (s then ∈[3,5], cond1 re-earned) or written
    B2a acceptance. Supersedes any 2026-12-19
    fast-log t16 cond1 shorthand (s=1 ⟨d0⟩-only,
    void). t16 cond2 halving NOT run:
    `drafts/t16_halving_diag_pricing.md` prices
    toy/calib N=200 + one diag tree
    N=10000/10010 no-PASS-claim, but iso Gate A
    + t11-veto Gate C + t12/t14/t15 order
    remain — no toy/calib/diag/prod/Q-verifier,
    no cond2 PASS claim. Remaining t16: iso
    discharge/re-export, cond2 rollout
    (iso/veto/order-gated), S1a/S1b/S1c
    identification, Coleman/theory, GRH removal
    (δ≤honest-slack-8 route, not certify), Lean
    transcription/wiring — no row closed
    wholesale.
  - t17 v3 full-basis export DISCHARGED as
    GRH-conditional, iso-upper finite gate
    (swarm32): RESULT rank=26 kerDim=5
    threshold=14 slack=9 kerDimUpper=7
    gate=PASS_threshold_iso_upper
    certifyMode=0/result=0 sigma_rank=35/35
    cond1=1 g0ok=1 isoUsed=2 depUsed=0
    clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
    json `drafts/t17_selmer_fast_v3.json`),
    verifier PASS 0 errors/4 warnings
    sigmaCols=5=kerDim s=5 VERIFY_EXIT:0
    (`drafts/t17_v3_verify.log`). Quote
    kerDimUpper=7/honest slack 7 with
    s=5+isoUsed=2+GRH labels, never bare
    kerDim=5 at exactness strength; iso
    discharge/re-export s∈[5,7] or written B2a
    acceptance gates exactness/cond2 trust.
    t17 cond2 NOT run. Remaining t17: iso
    discharge, cond2 rollout (iso/veto/order-
    gated), S1a/S1b/S1c, Coleman/theory, GRH
    removal (δ≤honest-slack-7, not certify),
    Lean transcription/wiring — no row closed
    wholesale.
  - t18 v3 full-basis export DISCHARGED as
    GRH-conditional, iso-clean finite gate
    (swarm33): RESULT rank=37 kerDim=11
    threshold=15 slack=4 kerDimUpper=11
    gate=PASS_threshold certifyMode=0/result=0
    sigma_rank=37/37 cond1=1 g0ok=1 isoUsed=0
    depUsed=0 clgp=[1, [], []] EXIT:0
    (`drafts/pari_20261220_t18_selmer_v3.log`,
    json `drafts/t18_selmer_fast_v3.json`),
    verifier PASS 0 errors/3 warnings
    sigmaCols=11=kerDim s=11 VERIFY_EXIT:0
    (`drafts/t18_v3_verify.log`). Not
    unconditional: GRH label mandatory,
    isoUsed=0 so kerDimUpper exact. t18 cond2
    NOT run. Remaining: cond2 rollout,
    S1a/S1b/S1c, Coleman/theory, GRH removal,
    Lean transcription/wiring — no row closed
    wholesale.
  - t12–t18 cond2 rollout OPEN (t12 prod claim
    ALLOWED swarm42, exact-loss gate superseded;
    t14 prod LANDED quotable benign-tolerance
    swarm43; t15 next diag N=3460 repriced,
    t16/t17 exports landed above, halving
    owed, t16/t17
    iso+v/order-gated, t18 export landed
    swarm33, cond2 owed), as GRH
    allows. Halving v7 fix + real-tree regression
    landed (`drafts/stoll_halving_v7.py` sha256
    `5aacec3d…a7f9`): t6 N=610/620, t8 N=1280/1290,
    t10 N=1340/1350 cond2=1 EXIT:0; t11 diag
    N=4200/4210 cond2=1 EXIT:0 (diag pricing-only;
    prod v7 N=4030/4040 LANDED swarm48 quotable
    benign-tolerance, Lmax=3957 vs diag 3958,
    Q-verifier ok=1 shape-only, header ceilings,
    t12 toy/calib v7 N=160 EXIT:0, diag
    attempt1 N=5700 VOID (no RESULT/EXIT,
    process absent 12:07Z — establishes
    nothing, not cond2 fail/PASS), retry1
    diag N=5700 VOID (last write 12:10:29Z,
    no RESULT/EXIT, pid858373 absent 12:12Z —
    establishes nothing, not cond2 fail/PASS),
    retry2 diag N=5700 VOID (START
    12:11:32Z, last write 12:28:53Z, killed
    by runtime restart ~12:29Z
    mid-stability-tree depth1, no
    RESULT/EXIT, first-tree loss_max_seen
    1896 partial-not-Lmax — establishes
    nothing, not cond2 fail/PASS), retry3
    diag N=5700 EXIT:0 DISCHARGED pricing
    (swarm40: cond2=1 in-log GRH=1 depth=4
    |Y|=4 stable=1, Lmax=L_pairing=1896
    T=56, diag Q-verifier ok=1 shape-only;
    diag-not-prod pricing-only), t12 prod
    v7 N=1970/1980 LANDED (swarm41:
    RESULT cond2=1 depth=4 |Y|=4 stable=1
    constancy=mod4 calib=1 GRH=1 isoUsed=0
    EXIT:0, Q-verifier ok=1 VERIFY_EXIT:0
    shape-only) BUT exact-loss gate §3.2
    NOT met as written (prod per-depth
    115/873/1460/1869/1889 Lmax=1889
    cert_min=100 vs diag
    116/875/1464/1876/1896 Lmax=1896;
    Y_equal=True) — prod PASS claim ALLOWED
    swarm42: benign shift reconciled
    (`drafts/t12_loss_shift_reconcile.md`),
    exact-loss gate superseded by C19 §4 gate,
    GRH-conditional / Stage-1-not-true-Ann /
    shape-only-verifier ceilings (header delta).
    Q-verifier gate DISCHARGED
    **shape-only** (swarm36, `drafts/stoll_q_verifier.py`
    sha256 `0f864e91…7ee`): self-test PASS
    failures=0 (`drafts/stoll_q_verifier_selftest_v7_verify2.log`);
    t6 s=3, t8 s=3, t10 s=2, t11-diag s=4 all
    cond2=1 claimed=1 excluded=0 consistent=1
    ok=1 VERIFY_EXIT:0 (`drafts/stoll_q_t{6,8,10}_v7_verify2.log`,
    `drafts/stoll_q_t11_diag_v7_verify2.log`).
    Scope limit, quote with every PASS: verifier
    checks HalfCert shape/method/flags, exported
    `cert_residual_min_abs_prec` integer >= T=2e+10
    (T recomputed from t, trust-floor echoes exact),
    and F2 colspace/cond2 inclusion — it does NOT
    recompute residuals (full cert witnesses not
    exported), halving arithmetic, tree completeness,
    disk constancy, sigma correctness, or Newton
    cert; all remain labelled S1b. **S1b residual
    recompute OWED**: export full HalfCert witnesses
    + independent residual recomputation in verifier,
    or keep S1b label permanently; verifier PASS
    must never be quoted as residual-verified.
    Per-curve N from measured loss, explicit disk
    config, Q-verifier ok in-log still required
    for each further prod.
    Halving off s<kerDim exports is forbidden; verifier asserts
    sigmaCols=kerDim (old v2 exports FAIL that check, intended).
    t9 excluded from this rollout until cond1 repaired (above).
- P2 C13 audit debts (owner: finite-curves) — OPEN: omitted
  prime [269] justification owed (completeness debt; do
  not gate on --canonical); exporter-asserted
  square-in-extension warnings; THEORY-BRIDGE-B2a/B2b/B3
  pairing-row provenance; driver↔verifier plumbing
  (`drafts/c13_q_verify.md`). Bridge header-gate fold-in
  DISCHARGED swarm53 (gate 1 C13 half + gate 2
  adjudication, header-only, bridge sha256 `f2709ae3…84f4`,
  Lean/axioms EXIT:0 — header delta swarm53); gate 1 C7
  half DISCHARGED swarm55 (independent verifier PASS
  ok=1 + self-test PASS + mutations M1–M4 EXIT:1
  binding per-mutation, folded header-only, bridge
  sha256 `f9bfe6b5…0d38`, Lean/axioms EXIT:0 — header
  delta swarm55), so gate 1 is discharged in both
  halves; C7 PASS is validation-only corroboration,
  vacuity route remains the proof.
- P3 t4/t5 verifier gate (owner: finite-curves) — DISCHARGED as
  finite gate (v2 PASS both ker bounds; quadpair warning
  recorded; t5 second kernel vector still UNIDENTIFIED). σ/cond1
  from v2 void (s=1 ⟨d0⟩-only); t5 full-basis v3 re-export now
  landed under P1 (s=2, cond1 quotable), t4 v3 uniformity
  re-export landed under P1 (s=1=kerDim, cond1 quotable).
  Keep P-id
  retired in place, do not reuse; theory still owed under
  rows 16/38 (t4 emit LANDED swarm72, bridge 69
  theorems `0bc6d5d3…279a`, generator --check
  byte-identical; serialized main Lean EXIT:0 +
  axiom gate + mutations OWED — header delta). t5 disk pin + cond2 PRODUCTION finite layer
  DISCHARGED (diag N=1400 pricing-only LMAX 854; prod
  N=900/910 cond2=1 EXIT:0 LMAX 851, Q-verifier ok=1
  VERIFY_EXIT:0); Lean L1 bridge finite layer LANDED
  swarm47 incl. t5+C19 (40 thms, sha256 `bfa2782d…f13`,
  check EXIT:0, axioms ⊆{propext}, header ceilings);
  theory/identification/wiring OPEN — see header delta.
- P4 real Coleman row (owner: finite-curves) — OPEN,
  Stage-1 sub-gate DISCHARGED at t8 only: t8 p3 real
  Stage-1 D0 row LANDED (dated delta 2026-12-20
  ~02:09 PST, swarm19) — export
  `drafts/coleman_t8_p3_logD0_export_v2.json`
  (sha256 `3beb4c57…c768` in validate log), RESULT
  exit=0 schema=coleman_d0/v2 t=8 p=3
  gate=alpha0_hol_mod3=1 kernel_dim=13
  alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1
  ortho=1 elapsed=29.08 EXIT:0
  (`drafts/coleman_t8_p3_export_20261220.log`; first
  launch gap-PATH EXIT:1 log is not evidence),
  self-test EXIT:0
  (`drafts/coleman_t8_p3_selftest_20261220.log`),
  validator gate PASS_ALPHA0_UNIT (α₀ mod3=1,
  primitive, K=10), completeness
  FULL_STAGE1_EXPORT shape, PASS EXIT:0
  (`drafts/coleman_t8_p3_validate_20261220.log`).
  Quote only "t8 Stage-1 D0 row, α₀-unit gate PASS on
  known-pair disks, unconditional Selmer ambient
  (kerDim 3/5), prec 10/guard 15 stable" — Stage-1
  necessary-not-sufficient, membership
  "Stage-1 D0-only until cond2/Route-B promotion",
  never true-Ann, never "t8 closed"; cond2 prod
  landing does not by itself promote the row.
  Remaining: membership/identification promotion
  (steps 1–2 landed swarm50/51: pivot audit PASS,
  exact lift α = ω₀ + c·ω₁₃, basis code audit raw-dot
  c ≡ 19980 mod 3¹⁰, 49707/11880 rejected, L2 audited;
  steps 3–5 owed: S1a/S1b/S1c labels main-supplied,
  single-row fused cert full length-14, serialized main
  Lean EXIT:0 + axioms — header delta swarm52),
  Lean Coleman instantiation/wiring, t6 p5 exporter
  still unwritten (spec only
  `drafts/coleman_t6_exporter_spec.md`, vs
  `drafts/coleman_t6_validator.py`), Branch B
  Stage-1 screens (C7/C13/C19) likewise
  necessary-not-sufficient; corrected α₀-unit/c_e
  gate only, j0 rejected; c0 recomputation debt.
- P5 small-t t3 pipeline (owner: finite-curves) — OPEN
  (pre-registered cap; C19 prod/verifier now discharged,
  CAS slot no longer blocked on it; rows 30–35 unchanged OPEN).
- P6 GateCert3 shape/vanishes; pronic BHV Q≠0 repair
  applied 2026-12-21, topo check owed; assembly curve_A t≤19 + t20/21 dispatch
  (owner: bridge/pronic) — OPEN.
- P7 GRH removal t9–t18/C13/C19 via δ≤slack, `drafts/certify_one.gp`
  only, toy rung first (owner: finite-curves) — OPEN, narrowed
  swarm52: φ δ_unit^hi = 0 landed on all eleven GRH curves
  (rank φ = t, RESULT+EXIT:0 logs, header delta), so the owed
  obligation is now δ_class^hi ≤ honest slack per curve —
  t9 ≤ 2, t10 ≤ 5, t11 ≤ 4, t12 ≤ 2, C13 ≤ 8, t14 ≤ 5,
  t15 ≤ 7, t16 ≤ 8, t17 ≤ 7, t18 ≤ 4, C19 ≤ 9 — rank-bound
  leaf only, provisional on B1/B2a injection; σ route needs
  δ_class = 0 (immunity ⟺ δ_class = 0 modulo B1/B2a,
  immunity obligations VOID as a weakening — swarm68
  header delta, 4a/4b/4c dead), GRH labels unchanged until
  a δ_class RESULT lands; certify
  cliff t8→t9; certify expiries EXIT:124 on record (C13
  full+quotient @3600s; t9–t12 full, t9 quotient @900s) are
  expiry, not success; cap extensions are Jason decisions.
  t9 GRH removal, even if achieved, leaves cond1=0 standing (P1 t9 bullet) — not a t9 remedy by itself. Iso rows C19 (1), t16 (2), t17 (2) not critical-path
  for the ker bound (kerDimUpper well under thresholds);
  C19 iso row still gates cond2 at full strength (P1),
  and t16's 2 iso rows likewise gate cond2/exactness
  (s=3 kernel may undershoot true Selmer; discharge
  re-export s∈[3,5] or written B2a acceptance owed)
  even though the ker bound is safe at kerDimUpper=5≤13;
  t17's 2 iso rows likewise (v3 DISCHARGED GRH-conditional
  s=5 cond1=1 isoUsed=2, ker bound safe at
  kerDimUpper=7≤14, discharge re-export s∈[5,7] or
  written B2a acceptance owed); t18 v3 export landed
  GRH-conditional iso-clean (swarm33), φ δ_unit^hi = 0
  landed swarm52, δ_class ≤ 4 owed as above. C13 [269]
  omitted-model-bad-prime completeness debt stands
  (justify under 269 rule before import; do not gate on
  --canonical) alongside its δ_class ≤ 8 obligation.
  Shave-needed obligations priced swarm52/53
  (`drafts/delta_class_queue_v3.md`): GS d_GS − B =
  C13 1, C19 1, t16 2, t15 2, t10 3, t17 3, t11 4,
  t14 4, t18 6, t9 6 (clgp=[2] re-derive flag), t12 7 —
  every d_GS/shave number conditional on unproved
  2-tower finiteness, hypothesis in the same sentence
  as any quote; shave-needed queue order moot for
  Route A (dead a priori swarm65, s=0 everywhere,
  defect-only outcomes — header delta) and owed
  re-derivation for Route B/certify/Slot V;
  t18/t9/t12 GS-dead (strength-0 certify/new method only —
  immunity void, = δ_class = 0, swarm68; certify
  Jason-gated); paid shave = rank-bound leaf
  only, provisional B1/B2a, σ untouched. C13 Slot V
  DISCHARGED swarm55 (rankV=32 kerVdim=13 permBlock=1
  unitValsZero=1 decPinned=1 EXIT:0) and C19 Slot V
  DISCHARGED swarm64 (rankV=33 kerVdim=19 permBlock=1
  unitValsZero=1 decPinned=1 EXIT:0, retry1 only —
  attempt1 void despite EXIT:0; C13/C19 S-unit
  identification + dec pins done, C19 GS-mirror
  precondition met, other fields' Slot V still
  owed); Slot GS control DISCHARGED swarm63
  (retry3 heartbeat shave=0 EXIT:0, pin-only
  re-pin verified) and C13 retry1 EXIT:124 at
  cap600 after G0 with no G1a heartbeat — timeout
  decided, math undecided; redesign design landed
  unrun (`drafts/gs_g1a_redesign.md`, zero
  `nfhilbert`), and GS SIGN QUESTION DISCHARGED
  swarm65 (`drafts/gs_sign_adjudication.md`, header
  delta): (i) square ideal + (iii) coord_P2(α)=u0
  inconsistent for any α at every t (pairings with
  −1 and with a_t, (a_t)=P2 principal) — Route A
  dead a priori, s=0 from computed units everywhere,
  C13/C19 shave-1 GS slots void as δ slots, t15
  (0,2)/t16 (1,1) dead, sign gate (ii) correct with
  no flip available, narrow label vacuous (Cl⁺=Cl
  at r1=1, α<0 branch unreachable); G2 solvable or
  G3 sign<0 in any run is defect-stop only, never a
  narrow datum/near-miss/shave. Remaining δ_class
  obligation is the budget list above via Route B
  relation shave (C13 c≥2 pays alone, λ≥2 property
  to prove not cite; C19 c≥4 dead), Jason-gated
  certify (strength-0 for σ de-conditioning), or new
  method — immunity is not a separate route
  (⟺ δ_class = 0 modulo B1/B2a, swarm68 header);
  Slot V owed per
  remaining field for S-unit identification with
  coord-0 ker V contingency re-registered (never
  the u0 coset); optional calibration-only script
  run or premise audit is main's call, not a δ slot.
  Any future δ_class quote remains conditional on
  unproved 2-tower finiteness in the same sentence
  where GS-derived, with δ_unit^hi = 0, rank-bound /
  B1/B2a provisional, σ untouched, GRH label not
  removed; finiteness-threshold and Route B
  literature routes are killed
  (`drafts/finiteness_threshold_lit.md`,
  `drafts/route_b_literature.md`), so the finiteness
  hypothesis remains a named obligation, not a
  dischargeable citation.
- P8 LTS packaging (owner: main) — OPEN: theory fields
  B1/B2/C1/C2, R3 keep H1–H4, spectral labelled leaf; nothing
  committed/pushed/submitted without Jason approval.
  B2 split by design swarm70, folded swarm71 header
  delta (`drafts/b2a_field_design.md`,
  `drafts/b2b_b3_field_design.md`; design only, no
  instance, no discharge, no label change): B2a-ker
  (rank-bound; sound/complete/omitted sub-fields,
  S + isoCount parameters, iso rows scoped out of
  `rows_sound`, quote kerDimUpper at C19/t16/t17,
  C13 [269] = missing `omitted_complete`) vs
  B2a-rows (σ/S1a pairing identification, separate
  structure; ker does not imply rows) — B2a
  discharged at neither strength at any curve,
  certify/B1/isoUsed=0/verifier/Gram calibration
  none of them discharge it, routes are Dedekind +
  Hilbert identification / iso-row replacement /
  [269] justification-or-enlargement, no immunity
  weakening. B2b-upper (rank-bound,
  selmerDim ≤ kerDimUpper + kerPsiBound, shares the
  single δ_class budget with B1-weak, budgets B
  t9/t12=2 … C19=9, discharged at no GRH curve,
  δ_class/quotient-certify routes only, GS numbers
  conditional on unproved 2-tower finiteness in same
  sentence) vs B2b-exact (equality, exact-dim
  consumers only, N0–N6 pinned or restate; discharged
  kerPsiDim=0 unconditional modulo B1/B2a exactly at
  C7/t6/t8 + t4/t5 certify-backed; GRH clgp trivial
  is OPEN-with-GRH-label, t9 kerPsiDim ≤ 1 unasserted)
  and B3-bound vs B3-exact-seq (torsionDim named,
  never silently 0, rank never defined from
  selmerDim; no discharge route, OPEN all curves
  incl. C7, labelled field permanently on current
  knowledge, never decide-filled). ψ definition
  pinned (source + B1/B2a status + S + N0–N6) before
  first B2b instantiation; rows 102/130 = B2b,
  106/131 = B3, canonical 130/131 at merge, split by
  strength/curve at landing. Acceptance ceilings in
  header delta: missing strength/S/isoCount/budget/
  torsionDim reverts claim to provisional/OPEN.

## 12. Coleman t8 fused promotion labelled fields (adopted 2026-12-22)

One row per labelled field of the t8 fused certificate; exact
label texts are the adopted entries in
`drafts/gen_t8_promotion.py:149-326` (`MAIN_LABELS` / `MAIN_DECISIONS`;
rows 94/95 cite gen keys `fused_field_name_statement` /
`p0_gate_field_name` respectively),
drafted in `drafts/swarm117_coleman_labels.md` §1. Finite
shadows, verifier ok=1, and cond1/cond2 PASS discharge none of
these rows. Ceiling while any row is OPEN: C1-slice vanishing at
t8 (y=0 mod 12) modulo the cited labels; never "t8 closed",
"alpha in Ann", or "true-Ann done" without the label sentence. The rKnown/coeffVal fold-in
citation is NOT covered by rows 87-97: deferred to emission
(no discharge-header anchor until `emit_fused()` exists);
add row 98 then, or earlier by main decision — its absence
here is deferral, not coverage.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 87 | `L1` (t8): pinned length-14 export row `D0_log_row_mod` (prec 10/guard 15, scaling exponent 1, min valuation -1) is the common-scalar-scaled reduction mod 3^10 of the exact Coleman-log coordinates of D0 = [(0,0) - infinity] on C_8 in desk (x,y) coordinates (=[(1,0) - infinity] for X = 2x+1; gate centres (y,W) = (0,±1), not desk points), basis dual to omega_j = y^j dy/W; same divisor class as Stoll Gamma = <D0> generator (d0Coords [1,0,1]) | hypothesis (Coleman) | Mathlib Coleman-log library / formalised Coleman integration identifying the Sage export with the exact log; no finite discharge | finite-curves | OPEN — labelled theory; not discharged by finite shadow, basis audit, or verifier ok=1 |
| 88 | `L3` (t8): Coleman pairing in L1 coordinates is the plain dot product `<sum a_j omega_j, log D0> = sum a_j L_j`, no cup-product/residue matrix; `basis_factor` (length 14, entries 2*4^(i+1-8), 3-adic units) applied once to the log row only, never re-applied to alpha/kernel vectors | hypothesis (Coleman) | formalised pairing identification + Sage-basis pin X^i dX/(2V) discharged in-Lean; L2 code-trace audit (exporter L311-313 / L322-328 / L207-210) is cited evidence, not discharge | finite-curves | OPEN — labelled theory beyond the audited code trace |
| 89 | `S1a` (t8): exported sigma coordinates are Stoll's sigma coordinates (delta_2 identification; exported local rows are the true local conditions at B2a-rows strength, absorbed per row 93); computed ambient exhaustive, ambient >= Sel^(2)(J_8/Q) at B1-strong strength, unconditional at t8 via full bnfcertify=1; isoUsed=0, depUsed=0 | hypothesis (Stoll identification) | formalised Stoll sigma / Selmer identification; finite cond1 evidence cited by theorem name only | finite-curves | OPEN — identification is labelled theory, not discharged by cond1 = 1 or verifier ok=1; edit-both-or-neither with row 93 |
| 90 | `S1b` (t8): qSet >= q(i(X)+Gamma), Gamma = <D0>, Stoll disk X (y=0 mod 4), by halving completeness (depth 4 < 40), N=1280/1290 stability, Cor 3.2 constancy mod 4; cond2 tag q_computed, prod N=1280/1290, verifier ok=1 | hypothesis (Stoll identification) | formalised halving-completeness + constancy; Q-verifier PASS checks neither constancy nor residuals | finite-curves | OPEN — labelled theory; cond2_t8 is the finite intersection check Y cap im sigma <= {0, sigma(d0)} only, PASS does not imply vanishing |
| 91 | `S1c` (t8): Stoll Thm 2.1 saturation form (torsion-Gamma form inapplicable, Gamma = <D0> non-torsion): cond1 + cond2 at t8 imply i(P) in Gamma-bar for every rational slice point P (y=0 mod 12), hence F_alpha(P) = 0 given <alpha, log D0> = 0 exactly | hypothesis (published: Stoll Thm 2.1) | formalise Stoll Thm 2.1 saturation form or cite-route per LTS theory-field rules | finite-curves | OPEN-PUBLISHED — labelled theory; C1-slice vanishing on the named slice only: not alpha in Ann, not vanishing on all of J(Q), not disk-empty, not i(P) in Gamma on the nose; edit-both-or-neither with row 94 |
| 92 | `shape` (t8, C2/C3 side): Stoll disk X: y=0 mod 4, slice y=0 mod 12 subset X; Coleman disks exactly known_y0_W1 / known_y0_W-1 (y=1 pair and y=2 ramified disk slice-disjoint); one alpha_0=1 unit row gates both disks; per-disk lead c_1 = +1 / -1 (sign pin is theory; finite check needs only not 3\|c_1); c_0 = 0 exactly both centres; C2 series_tail_bounds tail = (y*3)*K and series identification labelled; C3 diskOf_spec shrunk to proved lemma if possible, else labelled field; one normalisation a_0=1 shared by shape, vanishes, P0 gate | hypothesis (Coleman) | C3 shrink-to-lemma (y%12=0 => 3\|y; x%3 in {0,2} mod 3) discharges that part only; C2 series identification needs formalised Coleman series (no Mathlib Coleman library; Sage numerics are not a shape discharge) | finite-curves | OPEN — labelled theory; any rescale of a_0=1 is a new sheet; partners rows 95, 97 |
| 93 | `b1_b2_disposition` (t8): B1 not-owed for this leaf (B1-strong finite gate discharged unconditional at t8 via full bnfcertify=1; disposition OPEN, theory_fields_b1_design.md §§3.1/5 + certify pin); B2a-rows fully absorbed by S1a (row 89), no separate B2a field/row for this leaf; B2b not consumed by the fused field (B2b-exact at t8, kerPsiDim=0, certify route modulo B1/B2a, remains for rank-bound consumers); B3 not consumed, remains OPEN globally, labelled-field only; bare "B2" banned (B2 = B2a + B2b + B3) | disposition record | n/a — records scope; discharges nothing beyond the stated t8/S scope | main | OPEN — record: t8/S only, transfers to no other curve or enlarged S, says nothing about B1-weak or B2a-ker consumers elsewhere; neither N/A record discharges, weakens, or transfers B2b/B3; edit-both-or-neither with row 89 |
| 94 | `annihilator_vanishes_of_stoll_t8` (fused field; gen key `fused_field_name_statement`, adopted block `drafts/gen_t8_promotion.py:149-326` (key subrange not re-pinned)): exists exact alpha in H^1_dR(C_8) tensor Q_3, alpha_hol = e_0 exactly, <alpha, log D0> = 0 exactly, F_alpha(P) = 0 for every rational P on slice y=0 mod 12, via c := -L_0/L_13 (unit pivot 44465; shadow c = 19980 mod 3^10, shadow only), rows 87-93, 95 as adopted, Gamma = <D0>, cond2 q_computed prod N=1280/1290 verifier ok=1, unconditional-via-certify, isoUsed=0/depUsed=0 | hypothesis (fused labelled field) | discharge of rows 87-92 and 95 finite side (row 93 is a cited disposition, intentionally excluded from discharge) plus in-Lean construction of c; until then labelled hypothesis/structure field only | finite-curves | OPEN — c in Q_3 asserted, not constructed in-Lean from the shadow; never a vacuous Prop, never sorry/axiom, never asserting only the mod-3^10 congruence; ceiling C1-slice vanishing at t8 modulo every cited label/disposition; edit-both-or-neither with row 91 |
| 95 | `p0_gate_t8` (P0 gate field; gen key `p0_gate_field_name`, adopted block `drafts/gen_t8_promotion.py:149-326` (key subrange not re-pinned), carried in the fused certificate alongside row 94, cited in its doc comment): finite side satisfied on the alpha_0-unit disjunct at t8; row remains OPEN — alpha0_hol_mod3=1, unique pass row, gate disks known_y0_W1 / known_y0_W-1, per-disk lead [0,1]/[0,-1], c_0=0 exactly both centres, finite content alpha0_unit: not 3\|1 with alpha_0 read from the pinned export; c_e Newton polygon not computed/not needed on this disjunct; j0 criterion not used, insufficient alone, no j0 constructor | hypothesis (Coleman) + finite check | finite side: alpha0_unit check on pinned export + mutation alpha_0 1->3 must bind (gate 6); exact c_0=0 / lead signs remain theory via row 92 | finite-curves | OPEN — P0 pass alone is not promotion, not true-Ann, not "t8 closed"; partner row 92 (a_0=1 normalisation) |
| 96 | `build_mechanism` (t8 fused file): standalone copy, no cross-file import — copies cond2_t8 / cond2_t8_excluded bodies it consumes (cond2 bridge Prelude-only, namespace GoormaghtighH2StollCond2, pinned sha in header, stated in header); length-14 orthogonality shadow as standalone theorems consumed by row 94 doc comment; single-row fused cert (one alpha_0-unit row + vanishes + shape, reuse series_ne_zero_known3); no second kernel row without its own C1; kerDim=3 never quoted as a rank bound | decision record | n/a — enforced at emission/review: forbidden ColemanLogCertA3.logs length-7 truncation instantiation (dot 40554 != 0 mod 3^10) and genCount=0/empty vacuous fill; full length-14 row mandatory everywhere | main | OPEN — record: kept as a ledger row under the adopted default combo (not dropped); constraint binds regardless |
| 97 | `lead_spec_source` (t8): lead_spec lives in h2_coleman_branchA_p3_bridge.lean (series lead_spec field, per-disk c_0 = 0 and not 3\|c_1, consumed at Prime3DiskA.zeroZero / Prime3DiskA.zeroNegOne; anchor :235-241); finite side checks only not 3\|c_1 per disk, exact signs c_1 = +1 / -1 are the theory pin in row 92, not read off the finite check | decision record | n/a — if the bridge file's lead_spec statement changes, this row and row 92 are re-issued together | main | OPEN — record: no silent re-pointing at another bridge's lead_spec (p3/p5/exact3 spellings are different fields); kept as a ledger row under the adopted default combo (not dropped), partner row 92 |

## Friction footer (swarm52 5/10, OBLIGATIONS.md only)

- Trouble: eleven φ RESULT lines landing at once invite a
  single "δ = 0 / GRH removed" summary, when φ pays only
  the unit half and δ_class remains unbounded everywhere;
  the honest-slack list also differs from nominal slack
  exactly where iso rows inflate kerDimUpper (t16 8 not
  10, t17 7 not 9, C19 9), so copying the export `slack`
  field would overstate three budgets. Rule applied:
  obligation stated per curve as δ_class^hi ≤ honest
  slack (threshold − kerDimUpper) with the rank-bound /
  σ-route ceilings in the same paragraph; no GRH label
  moved. Expected effect: the next δ_class slot is priced
  against the correct budget per curve, tightest t9/t12
  ≤ 2 visible at a glance.
- Trouble: C13 verifier PASS lines sit next to the [269]
  warning, inviting either "C13 clean" or a --canonical
  gate that would fail on known debt and read as a new
  failure. Rule applied: PASS and [269] completeness debt
  recorded together, canonical explicitly not gated on.
  Expected effect: import justification remains the owed
  step, not a surprise verifier failure.
- Guessed: nothing numerical — ranks/slacks from RESULT
  lines and kerDimUpper arithmetic, t8 residues from the
  audit sheet, C13 tokens from the verify logs. No Lean,
  git, or CAS run; no other file touched.

## Friction footer (swarm53 5/10, OBLIGATIONS.md only)

- Trouble: a header-gate fold-in landing invites reading
  gate 1 as discharged wholesale, when only the C13 half
  discharged and the C7 half (independent verifier PASS +
  mutation tests) is still open; likewise the shave table
  invites quoting d_GS/shave numbers as unconditional
  δ_class bounds. Rule applied: gate 1 recorded split
  (C13 discharged / C7 open obligation, in both the dated
  delta and P2), [269] debt restated in the same breath
  as the adjudication PASS, and every shave number
  carries "conditional on unproved 2-tower finiteness"
  in its paragraph. Expected effect: C7 verifier slot
  stays visible as the gate-1 remainder, and no GS
  number can be lifted from this file without its
  hypothesis.
- Guessed: nothing numerical — bridge sha/axiom counts
  from the c13gate logs, gate text from the bridge
  header, shave/B/d_GS from `delta_class_queue_v3.md`
  §1 table. No Lean, git, or CAS run; no other file
  touched.

## Friction footer (swarm55 5/10, OBLIGATIONS.md only)

- Trouble: Slot V landing at the expected shape and
  gate 1 closing in both halves both invite wholesale
  readings — "δ_class done at C13" and "C7/C13
  certificate-grade" — when Slot V gives no δ_class
  bound and the C7 PASS is validation-only beside
  the vacuity proof. Rule applied: Slot V recorded
  as S-unit identification + dec pinning only, with
  Slot GS (control-first) as the named next
  obligation and its finiteness hypothesis attached
  to the δ_class^hi = 8 quote form in both the dated
  delta and P7; gate 1 recorded discharged split
  by half with per-mutation binding labels.
  Expected effect: no GS number can be lifted from
  this file without "conditional on unproved
  2-tower finiteness", and no verifier PASS reads
  as a curve closure.
- Guessed: nothing numerical — RESULT/EXIT tokens
  and shas re-read from the retry4 Slot V log, C7
  verify/self-test/mutation logs, and c7gate
  Lean/axiom logs at write time. No Lean, git, or
  CAS run; no other file touched.

## Friction footer (swarm60 9/10, OBLIGATIONS.md only)

- Trouble: both debts read as routine waits —
  the 2.5 GiB gate as "quiesce and retry" (it is
  a host-balloon condition, never observed
  passable) and φ `ker_trivial` as a priced
  unknown (the emitted witness is the wrong
  orientation for the consumer proof, and the
  Lean gcd silently assumes a monic divisor its
  Python twin normalises). Rule applied: gate
  recorded as unreachable-with-priced-options,
  explicitly not lowered by the audit, blocking
  C13 retry1 jointly with control retry3; φ
  debts recorded as fix-before-slot (gcd) and
  design-landed/generator-owed (ker), with
  rank/kernel-trivial quotability withheld
  until `ker_trivial` actually lands. Expected
  effect: no slot burns on a gate that cannot
  pass or a template that cannot compile, and
  the Jason/main gate-amendment decision is
  priced in one place.
- Guessed: nothing new — balloon/avail figures,
  option pricing, gcd/ker findings re-read from
  `drafts/mem_pressure_audit.md`,
  `drafts/gen_phi_bridge_audit.md`, and
  `drafts/phi_ker_trivial_design.md` at write
  time (their own guesses, e.g. non-monic deg-17
  remainders and ker line counts, carried as
  guesses). No Lean, git, or CAS run; no other
  file touched.

## Friction footer (swarm61 8/10, OBLIGATIONS.md only)

- Trouble: the φ REFUSE line reads like an input
  defect (p=5 in a denominator) when it is an
  inverted-modulo generator bug that fires on
  den = 1 for every p; and the mem brief landing
  reads like the gate moved when only the pricing
  landed — the pick is still Jason's and 2.5 GiB
  stands. Rule applied: refuse recorded as
  spurious/generator-side with the corrected
  assert named and rerun/emit/Lean still owed
  (fixed-in-bytes ≠ discharged); mem recorded as
  decision-owed with gate-unamended and frozen
  queue order in the same paragraph.
  Expected effect: nobody re-audits t10 inputs
  for a denominator defect that does not exist,
  nobody launches CAS under B before Jason
  picks it, and the next φ slot is a rerun, not
  a redesign.
- Guessed: nothing numerical — REFUSE line from
  `drafts/gen_phi_t10_20261220.log`, assert/fix
  state re-read from `drafts/gen_phi_bridge.py`
  at write time (concurrently edited by a
  sibling; no bridge .lean on disk), options/
  recommendation from
  `drafts/mem_gate_decision_brief.md`. No Lean,
  git, or CAS run; no other file touched.

## Friction footer (swarm62 6/10, OBLIGATIONS.md only)

- Trouble: emit + `--check` landing invites
  "φ done / kernel trivial in Lean" when only
  generator bytes exist — no Lean EXIT, axiom
  gate, or M1–M6 result — and the bare
  one-line EMITTED/CHECK OK logs invite an
  EXIT:0/timing quote they do not contain
  (launch-card START/elapsed/EXIT shape not
  followed). Rule applied: emit/check recorded
  with retry1 registry refusal, exact
  bytes/lines/shas re-verified on disk, and
  the log-shape caveat in the same paragraph;
  quotability withheld and the owed order
  M6 → serialized Lean (cap600, mem gate, RSS)
  → axioms ⊆ {none, propext} + both-pin →
  M1–M5 binding-labelled → docs fold stated
  whole. Expected effect: the next slot is
  M6/Lean execution, not a re-audit of whether
  φ emitted, and no EXIT/timing/rank claim can
  be lifted from this file that the logs do
  not carry.
- Guessed: nothing numerical — REFUSE/EMITTED/
  CHECK OK lines from the retry1/retry2/check
  logs, theorem names by grep of the emitted
  file, shas recomputed at write time, M1–M6
  bindings from exec §8 + launch card §3–§5.
  No Lean, git, or CAS run; no other file
  touched.

## Friction footer (swarm63 7/10, OBLIGATIONS.md only)

- Trouble: three near-simultaneous resource events
  invite three wrong readings — control PASS as
  "GS works at C13" (it validates the pipeline at
  deg 13 only; C13 deg-25 G1a then timed out
  inside, apparently, its first calibration call),
  EXIT:124 as a GS failure (it is undecided math
  with a decided timeout), and φ EXIT:-9 as a
  decide/shape defect (no theorem progress logged;
  peak RSS ~5.7 GiB against a 300 MiB launch gate
  is a gate/file-class mismatch first). The
  balloon deflation (avail ~6.1–6.3 GiB at GS
  launch vs 342 MiB at φ launch minutes earlier)
  also makes every mem-gate sentence in this file
  time-stamped, not standing. Rule applied: each
  event recorded with launch-minute avail/balloon,
  exact RESULT/EXIT tokens, and its ceiling in
  the same paragraph; C13 rerun gated on redesign
  (start-of-call heartbeat, cheaper/split G1a,
  priced cap) rather than relaunch, φ rerun gated
  on repriced gate and/or per-row split, control
  discharge scoped to pipeline validation with the
  pin-only check recorded. Expected effect: no
  slot burns re-dying inside G1a call 1 or
  re-OOMing φ under a measured-inadequate gate,
  and no shave/δ_class/rank quote can be lifted
  from these logs.
- Guessed: the G1a call-1 localisation (inferred
  from heartbeat print placement after
  `nfhilbert`, flagged as inference in the delta)
  and the `rows_ok` OOM culprit (static-audit
  suspicion, flagged unlocated). Everything else
  re-read from the retry3/retry1/φ-check logs at
  write time; pin-only preimage recomputed.
  No Lean, git, or CAS run; no other file touched.

## Friction footer (swarm64 8/10, OBLIGATIONS.md only)

- Trouble: C19 Slot V landing and the GS redesign
  landing in the same band invite "C19 GS ready /
  just rerun C13 cheaper" — when Slot V discharges
  only the S-unit/dec precondition (attempt1 void
  despite EXIT:0, retry1 the quotable log) and the
  redesign's own §6 corollary makes the current
  sign gate predetermined shave=0 at both C13 and
  the C19 mirror, with the C7 control unable to
  discriminate the branch. Rule applied: C19
  discharge recorded with kerVdim=19 = unit span
  (no s≥2 evidence), B=9/finiteness/iso ceilings
  in the same paragraph, and the sign adjudication
  recorded as an owed main decision with its
  (a)/(b)/(c) options in both the dated delta and
  P7, before any redesigned slot. Expected effect:
  no slot burns rediscovering a forced sign, no
  C19 mirror inherits the script unadjudicated, and
  no Slot V RESULT can be lifted as a δ_class or
  GRH-removal quote.
- Guessed: nothing numerical — RESULT/EXIT tokens
  and shas re-read/recomputed from the C19 retry1
  log and script at write time, sign corollary and
  options from `drafts/gs_g1a_redesign.md` §6
  (design derivation, not a RESULT; ~32s G1a is
  its unrun estimate). No Lean, git, or CAS run;
  no other file touched.

## Friction footer (swarm65 7/10, OBLIGATIONS.md only)

- Trouble: the swarm64 fold recorded the sign question
  as an owed main adjudication with a reachable
  narrow-class branch, and the brief for this fold
  itself said "Route A odd obligations" — both
  understate the landed adjudication, which kills
  (i)+(iii) at every t (P2 principal), makes the
  narrow label vacuous (Cl⁺=Cl at r1=1), and turns
  solvable/sign-negative outcomes into defect signals
  rather than data. A second trap: "Route A" also
  names the unrelated iso replacement re-export
  (t16/t17 cond2 Gate A), so a blanket Route-A-dead
  edit would have killed a live obligation. Rule
  applied: adjudication folded at its own strength
  (all t, odd called out explicitly), GS Route A
  scoped by its conditions (i)/(iii)/u0 wherever
  voided, iso Route A rows untouched, and remaining
  δ_class budgets/routes restated Route-A-free with
  finiteness/B1-B2a/σ ceilings attached. Expected
  effect: no C13/C19/t15/t16 GS slot is spent on a
  predetermined shave=0, no defect outcome is banked
  as a narrow datum, and the iso re-export obligation
  survives the homonym.
- Guessed: nothing numerical — pairings, budgets,
  and route dispositions re-read from
  `drafts/gs_sign_adjudication.md` §§2–5 at write
  time (a derivation sheet, not a RESULT; no shave
  or δ_class quote created). No Lean, git, or CAS
  run; no other file touched.

## Friction footer (swarm68 5/10, OBLIGATIONS.md only)

- Trouble: "δ = 0 or immunity" was carried in every
  δ sheet (and this file's header/P7) as an unpriced
  escape hatch, and the swarm67 sheets then landed
  with apparently conflicting verdicts — 4b "alive and
  re-scoped" (dim P = s, proj clean, h slot priced)
  vs 4a "that reading is automatic, do not staff the
  prototype" — inviting either a false-alive profile
  rollout or a blanket "immunity dead" edit that
  drops the B1/B2a/[269]/iso caveats and the surviving
  [269] completeness debt. Rule applied: fold at 4a
  strength (immunity ⟺ q = 0 ⟺ δ_class = 0 modulo
  B1/B2a, ψ = 0 by reciprocity + square identity, K1
  numbers cited), 4b arithmetic kept but voided as
  evidence (h/profile/CT slots unstaffed as immunity
  decisions), 4c recorded as an independent kill,
  every live immunity route in §11 P7 rewritten in
  place, and historical header lines superseded by
  the dated delta rather than rewritten. Expected
  effect: no slot burns on a no-information profile
  pass, immunity is never again quoted as cheaper
  than δ_class = 0, and σ de-conditioning spend aims
  at strength-0 discharge or an explicitly
  GRH-labelled ship decision.
- Guessed: nothing numerical — K1 dimensions, shas,
  and route dispositions re-read/recomputed from
  `drafts/immunity_{scoping,4a_audit,4b_c13_profile,
  4c_cassels_tate}.md` at write time (paper audits,
  not RESULTs; no δ_class or immunity quote created,
  δ_class still unbounded everywhere). No Lean, git,
  or CAS run; no other file touched.

## Friction footer (swarm71 7/10, OBLIGATIONS.md only)

- Trouble: "B2a"/"B2b" were carried as single
  THEORY-BRIDGE labels in header caveats, cert
  provenance, and §11 P8, while the design sheets
  split each into strengths consumed by different
  routes (B2a-ker rank-bound vs B2a-rows σ;
  B2b-upper vs B2b-exact; B3-bound vs exact-seq
  with torsionDim) — inviting a ker/upper landing
  to be quoted as rows/exact, a certify curve's
  B2b-exact kerPsiDim=0 to be read as B2a discharged
  or quoted at a GRH neighbour, C7 calibration
  (ψ domain zero, isoUsed=0, unconditional) to
  certify paths it never exercises, and the shared
  δ_class budget to be spent twice (B1-weak +
  B2b-upper). Rule applied: split folded as a dated
  design delta superseding bare-label reading
  everywhere, sub-fields/iso/[269]/ψ-pinning/
  budgets/non-discharges/acceptance ceilings stated
  with the split, per-curve discharge status kept
  exact (B2a none anywhere; B2b-exact certify curves
  only modulo B1/B2a; B2b-upper no GRH curve; B3
  OPEN all curves), and P8 rewritten in place so
  the annex does not keep the unsplit label.
  Expected effect: first rank-bound/σ leaves carry
  named-strength fields instead of implicit
  identifications, and no design sheet is mistaken
  for a discharge or label change.
- Guessed: nothing numerical — strengths, budgets,
  C7 values, iso/[269] scope, routes, and ceilings
  re-read from `drafts/b2a_field_design.md` and
  `drafts/b2b_b3_field_design.md` at write time
  (design sheets, not RESULTs; no B2a/B2b/B3 quote
  created, δ_class still unbounded everywhere).
  No Lean, git, or CAS run; no other file touched.

## Friction footer (swarm72 7/10, OBLIGATIONS.md only)

- Trouble: the t4 emit landed in generator/bridge
  bytes between swarm71's fold and this one, while
  every doc still said "designed, not emitted /
  t4 not in bridge" — and the only new log is the
  generator `--check`, which reads like a check
  PASS but is byte-identity, not Lean. Rule
  applied: fold as dated delta naming emit bytes
  + shas, superseding the stale lines, with
  Lean/axioms/mutations (design §5.5) stated as
  owed serialized-main gates and the quotable
  ceiling explicitly below the design's
  EXIT:0 claim sentence until they land;
  §5.2/§5.4 regression/refusal logs flagged
  not-on-record rather than assumed run.
  Expected effect: no reader upgrades generator
  --check to Lean-checked, and main's next Lean
  slot has its exact bytes/gates named here.
- Guessed: nothing numerical — shas, theorem
  count/name, s/d0Coords, certify/iso tokens
  re-read from the bridge header, generator
  check log, and design §5 at write time; axiom
  split 50/19 carried as labelled expectation
  only. No Lean, git, or CAS run; no other file
  touched.

## Friction footer (swarm73 4/10, OBLIGATIONS.md only)

- Trouble: three different evidence strengths
  landed within minutes (bridge69 full
  Lean+axioms+mutations, t8 finite check,
  phi split generator-check with a Lean log
  that has START/sha but no EXIT) and the
  phi log's presence invites quoting it as
  checked, while the swarm72 axiom
  expectation 50/19 was wrong in the safe
  direction (actual 51/18, t4 axiom-free).
  Rule applied: fold each at its own ceiling
  in one dated delta — EXIT/sha/counts quoted
  per log, phi explicitly no-EXIT/unchecked
  with the prior EXIT:-9 shape not to retry,
  expectation corrected not silently replaced,
  and remaining S1a/S1c, Coleman true-Ann,
  delta_class, t9 cond1, t15-t18 cond2 listed
  as still owed so no finite-layer PASS reads
  as closure. Expected effect: main's next
  serialized Lean slot is phi split only;
  bridge69/t8 need no re-check at these shas.
- Guessed: nothing numerical — shas, EXITs,
  timings, axiom counts (51/18 counted from
  log lines), mutation propositions, phi
  bytes/lines re-read from `drafts/*20261220*`
  logs and file headers at write time.
  No Lean, git, or CAS run; no other file touched.


## Friction footer (2026-12-21 OBLIGATIONS fold)
- Trouble: rows lagged applied patches/checks (kill UNCHECKED,
  BHV repair "not applied", stale hensel filename) while prep
  sheets stacked. Rule: fold is part of the slot — same-turn
  row supersession with ceilings (checked vs applied-unchecked
  vs smoke-owed) kept distinct. Measure next swarm by artefact
  kind: gate logs/applied diffs, 0 new prep sheets per lane.
