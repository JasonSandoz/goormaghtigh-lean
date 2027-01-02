**2026-12-25 delta (on `00711a3`, supersedes below where conflict): H2 OPEN, closes=0, `BridgeInputs3` fields=3 (`closed_small_t`, `curve_A`, `curve_B`). (1) **GHA `oai_full` run `51740097807` (`drafts/composed3_r1_h2.lean` at `00711a3`): PASSED `EXIT:0`** (`[propext, Classical.choice, Quot.sound]` only on `Composed3R1H2.no_rawSol3_uncond_ht6` and `Composed3R1H2.r1_h2_of_bridgeInputs3`). Exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` is now end-to-end kernel-verified from `BridgeInputs3` alone (`hg`, `pronic_large_t`, `ht6`, `Odd y`, and `t = 2` all discharged). (2) `closed_small_t`: `drafts/r1_h2_closed_small_shrink.lean` verified Lean 4.34.1 `EXIT=0` (log `drafts/r1_h2_closed_small_shrink_check.log`, std axioms / zero axioms on finite kill): unconditionally eliminates BOTH `y % 12 = 4` AND `y % 12 = 8` on `3 ≤ t ≤ 5` and kills all 2,502 cases `2000 < y ≤ 12000`, `y % 12 = 0`, `t ∈ {3, 4, 5}` via 8 primes `[17, 23, 5, 131, 67, 79, 97, 73]`, shrinking `closed_small_t` to `12000 < y ∧ y % 12 = 0 ∧ t ∈ {3, 4, 5}`. (3) Fake-Selmer sieve extended to `p ≤ 3000` (`drafts/fake_selmer_ext3000.py`, `.log`, `.json`) and `t = 12, 14` to `p ≤ 15000` (`drafts/fake_selmer_t12_t14.py`, `.log`, `.json`): **`t = 18` (`s = 11`, 2,048 coords, no delta rescue) became exact `{0, d0}` at `p = 839`!** **`t = 14` (`s = 6`) became exact `{0, d0}` via unramified good-reduction prime `p = 3` (Weierstrass-safe `mu = [0, 1, 22, 23]`, 7-prime cover `[3, 5, 281, 11, 47, 17, 71]`)**; without `p = 3`, `t = 14` had 0 drops in `3000 < p ≤ 15000` (1,324 primes). `t = 12` dropped `8 → 7/128` at `p = 677`, then 0 drops in `3000 < p ≤ 15000`. `t = 5, 8` stayed `3/4, 3/8` through `p ≤ 3000` (no small rational points `|a|, b ≤ 150` beyond `y = 0`). (4) Finite Lean 4 fake-Selmer certs: `drafts/lane132_4_fake.lean` (`C19`) `EXIT=0` (`drafts/lane132_4_fake_check.log`), and unified zero-import `drafts/fake_selmer_exact_certs.lean` (`EXIT=0`, `drafts/fake_selmer_exact_certs_check.log`, `[propext, Quot.sound]` only) certifies **12/12 exact `{0, d0}` slices `{6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19}`** (all 3 `curve_B` slices + 12/14 `curve_A` slices; GRH/local-tie/Coleman obligations remain owed). (5) Wall 2 Lean formalization: `drafts/lane131_4_coleman.lean` kernel-verified `EXIT=0` (`drafts/lane131_4_coleman_check.log`, 10/10 theorems std axioms), and `drafts/wall2_selmer_exact_seq.lean` kernel-verified `EXIT=0` (`drafts/wall2_selmer_exact_seq_check.log`, 14/14 theorems std axioms: full Dedekind-domain Selmer exact sequence `1 → Rˣ/(Rˣ)ⁿ → K⟮∅, n⟯ → Cl(R)[n] → 1` + odd-class-number / `h = 1` number-field isomorphism), and `drafts/wall2_selmer_S_exact_seq.lean` kernel-verified `EXIT=0` (`drafts/wall2_selmer_S_exact_seq_check.log`, 29/29 checked declarations strictly `[propext, Classical.choice, Quot.sound]`, minor style/deprecation linter warnings only: full S-unit Selmer exact sequence `1 → (S.integer K)ˣ/(S.integer K)ˣⁿ → K⟮S, n⟯ → Cl_S(R)[n] → 1`, Dedekind-domain localization isomorphism `Cl_S(R) ≃* Cl(S.integer K)` for torsion class groups, and `n = 2` number-field corollaries). (6) Wall 2 Task 4: `drafts/wall2_point_x_minus_T.lean` (641L) kernel-verified `EXIT=0`, 0 warnings, 0 `sorryAx` (`drafts/wall2_point_x_minus_T_check.log`, 16/16 theorems std axioms): point-level descent map `δ(a,b) = (-z)·b·(b - a·z)`, norm identity, even valuations outside `S`, `descentElem_mem_selmerGroup` into `K⟮S, 2⟯`, `integral_point_mem_selmerGroup`, `neg_z_mem_selmerGroup`, and Legendre-bit local homomorphism tying `FakeSelmerExactCerts.PrimeCert` to norms. (7) **Exact 2-adic (`p = 2`) fake-Selmer sieve**: `g_{2t}` is totally ramified over `Q_2` (`v_π(z) = 2`, `v_π(2) = 2t-1`), so the image of `C_t(Q_2)` in `U_1/U_1²` (size `2^(2t)`) is exactly `{d0, d0·(1-2z), 1, 5·(1-4/z)}` (≤ 4; computed `|img| ∈ {3,4}`). `drafts/fake_selmer_p2.py` (+ `.json`, `.log`; d0 calibration + explicit Hensel sqrt witness `v_π ≥ 2n+1` asserted on every slice) and zero-import `drafts/fake_selmer_p2_certs.lean` (`EXIT=0`, `drafts/fake_selmer_p2_certs_check.log`, `[propext, Quot.sound]` only): **all 17 slices `t ∈ [3,19]` exact `{0, d0}`** — 16/17 at `p = 2` ALONE, `t = 9` via `p = 2` (16→4) + `p = 17`. This removes ALL former phantoms (`t = 5`: c=1; `t = 8`: c=6; `t = 12`: c∈{35,36,70,89,113}), so fake-Selmer is now exact `{0, d0}` on every `curve_A`, `curve_B`, and `closed_small_t` slice. Still OWED (no field discharged, closes=0): GRH-free kernel identification on `t ∈ [10,19]`, tying `(colSigs, allowed)` to `beta_j` in Lean (Task 5 abstract layer DONE: `drafts/wall2_padic2_local_image.lean` `EXIT=0`, 0 warnings, 27/27 std axioms — mod-8/`v_2` classification, Hensel threshold, `localImage_card_le_four`, `checkRangeP2_sound`; concrete `Q_2(z)` instantiation still owed), and fake-Selmer `{0,d0}` ⇒ no integral points with `4 ∣ y` (Mordell–Weil/Coleman step). (8) **Wall 2 Task 6**: `drafts/wall2_descent_pipeline.lean` kernel-verified `EXIT=0`, 0 warnings, 0 `sorryAx` (`drafts/wall2_descent_pipeline_check.log`, 13/13 theorems strictly std axioms): unifies `K⟮S, 2⟯`, `P2Cert`, `OddPrimeCert`, `checkRangeAll_sound`, `survives_all_certs_of_selmer_point`, `descent_class_eq_one_or_d0`, and `descent_class_eq_d0_of_four_dvd` under explicitly typed obligations `SelmerBasisTie`, `P2LocalTie`, `OddPrimeLocalTie`. (9) **Unconditional `t = 3` PARI/GP MW-sieve + Chabauty–Coleman**: `drafts/t3_coleman_pari.gp` (`drafts/t3_coleman_pari.log`, `EXIT=0`, `GRH=0`, Sage-free) proves `C_3(Q) = {∞, (0,16), (0,-16)}` at BOTH `p = 13` (3 surviving disks: `∞, (0,±16)`) and non-anomalous `p = 7` (4 surviving disks incl. `W=(4,0)`, `f` irred): `gcd(#J(F_5),#J(F_7),#J(F_11),#J(F_13))=1` (`tors=0`), saturation witnesses `r∈{2,3,5,13}` at `l∈{37,7,5,13}` (`⟨G⟩=⟨D0⟩` in `J(F_13), J(F_7)`), Coleman `O(p^80)` with 4 self-checks at 62–79 digits, Strassmann unit checks. Computational (uses unconditional `t3_selmer` + `bnfcertify`), NOT yet formalized in Lean (`closed_small_t` still open). (10) **Unconditional `t = 4` (genus 3) & `t = 7` (`C_7`, genus 6, `curve_B`) PARI/GP MW-sieve + Chabauty–Coleman**: `drafts/t4_coleman_pari.gp` (`drafts/t4_coleman_pari.log`, `EXIT=0`, `GRH=0`, `user_error_count=0`) proves `C_4(Q) = {∞, (0,64), (0,-64)}` at BOTH `p = 5` (3 disks) and `p = 11` (4 disks incl. `W=(9,0)`, `f_4` irred): `gcd(#J(F_5),#J(F_17))=1`, saturation witnesses `r∈{2,3,5,7,53}` at `l∈{31,11,7,11,5}`, 4 self-checks at 67–136 digits, Strassmann unit checks. `drafts/t7_coleman_pari.gp` (`drafts/t7_coleman_pari.log`, `EXIT=0`, `GRH=0`, `user_error_count=0`) proves `C_7(Q) = {∞, (0,4096), (0,-4096)}` at non-anomalous `p = 5` (`#J=7·2113`, `ord(D0)=2113`, 3 surviving disks, zero Weierstrass hits): `gcd(#J(F_3),#J(F_5))=1`, saturation witnesses `r=7` at `l=23` and `r=2113` at `l=5`, `factorpadic` + trace Coleman `O(5^300)` with 4 self-checks at 64–120 digits, single annihilator `wA=(-L_5,0,0,0,0,L_0)` (`v_5(c0)=v_5(c5)=0`). Both computational (using unconditional Selmer+`bnfcertify` logs); NOT yet formalized in Lean (`closed_small_t` and `curve_B` still open in `BridgeInputs3`). (11) **Unconditional `t = 5` (`C_5`, genus 4, rank 2 — LAST `closed_small_t` slice!) PARI/GP rank-2 Chabauty–Coleman**: `drafts/t5_coleman_pari.gp` (`drafts/t5_coleman_pari.log`, `EXIT=0`, `GRH=0`, `user_error_count=0`, Sage-free) proves `C_5(Q) = {∞, (0,256), (0,-256)}` at `p = 5` (`#C_5(F_5) = 5`, zero W-points) using explicit 2nd divisor `D_1 = [u^2 + 4u + 16, 256]` (generalizes to `[u^2 + 4u + 16, 4^(t-1)]` for ALL `t ≡ 2 mod 3`!), 5 self-checks at 67–140 digits (`unram_pair_int` handles the unramified quadratic factor `u^2+2u+4` mod 5), `rank([L_0; L_1]) = 2` (`best 2×2 minor v_5 = 2`, hence `rank(J_5(Q)) = 2` unconditionally with `t5_selmer` + `t5_certify`, and `ker([L_0; L_1])` annihilates ALL of `J_5(Q)` without saturation!), and closes ALL 5 disks: `∞` and `(0,±256)` simple zeros, `(3,±2)` closed by 2-differential Strassmann det (`v_5(IA,IB)=[1,1]`, `v_5(dA,dB)=[0,0]`, `v_5(det)=1`). **ALL 3 `closed_small_t` slices (`t = 3, 4, 5`) + `C_7` (`t = 7`, `curve_B`) are now unconditionally proved computationally (GRH=0, Sage-free)!** Still computational (not yet formalized in Lean; `closed_small_t`, `curve_A`, `curve_B` remain open in `BridgeInputs3`). (12) **Unconditional `t = 6` (`C_6`, genus 5, rank 3) & `t = 8` (`C_8`, genus 7, rank 3) PARI/GP rank-3 Chabauty–Coleman (`curve_A` slices!)**: `drafts/t6_coleman_pari.gp` (`drafts/t6_coleman_pari.log`, `EXIT=0`, `GRH=0`, `user_error_count=0`) proves `C_6(Q) = {∞, (0,1024), (0,-1024)}` at `p = 5` (`#C_6(F_5) = 4`: `∞, (0,±1024), W=(4,0)`) using cyclotomic divisors `D0=[u,1024], D3=[u^2+4u+16,512u+1024], D6=[u^2-4u+16,512u-1024]` (`rank=3`, minor `v_5=3`, self-checks 45–140 digits, `w2` closes all 4 disks!). `drafts/t8_coleman_pari.gp` (`drafts/t8_coleman_pari.log`, `EXIT=0`, `GRH=0`, `user_error_count=0`) proves `C_8(Q) = {∞, (0,16384), (0,-16384)}` at `p = 7` (`#C_8(F_7) = 9`, zero W-points) using cyclotomic divisors `D0=[u,16384], D3=[u^2+4u+16,16384], D5=[u^4+4u^3+16u^2+64u+256,16384]` (`rank=3`, minor `v_7=3`, self-checks 51–160 digits, all 9 disks closed: `∞, (0,±)` simple zeros, `(1,±3),(2,±3)` 2-diff det `v_7=1`, `(3,±1)` single `w1` `vI=vd=1`). **ALL 6 `bnfcertify=1` (`GRH=0`) curves (`t = 3, 4, 5, 6, 7, 8`) are now unconditionally proved computationally (GRH=0, Sage-free)!** (13) **`t = 9` (`C_9`, genus 8, rank 4, `curve_A`) PARI/GP rank-4 Chabauty–Coleman PASS** (`drafts/t9_coleman_pari.gp`, `drafts/t9_coleman_pari.log`, `EXIT=0`, `user_error_count=0`, `prec=900`, `padicprec` guard + quadratic Hensel Bézout cofactor lift in `aff2_unram_int`): proves `C_9(Q) = {∞, (0,65536), (0,-65536)}` at `p = 5` (`gcd(#J(F_5),#J(F_7))=1`), integrating all 5 cyclotomic divisors `D0, D3, D6, D9, D18` cleanly (`k=[1,2]`, self-checks 94–102 digits, `[-D0+D0]=200`, `[direct]=200`), subset `[D0, D3, D6, D9]` minor `v_5 = 4 ⇒ rank(Lmat) = 4`, 4 primitive annihilators (`min v_5(w·L)=200`), all 7 residue disks of `C_9(F_5)` closed (`∞, (0,±65536)` simple zeros, `(3,±2), (4,±2)` closed by `2-diff det (w1,w2) v_5(det)=1`). Log retains conservative local `GRH=1` label; note that `drafts/delta_certify_verdict.md` records `bnfcertify=1` (`clgp=2, fu=8`, `grh=0`, `delta_class(t9)=0`) from GHA run `50854840015` (`slot.log` sha256 `ead2820f...bc5b24`, raw `slot.log` not banked locally). (14) **`t = 13` (`C_13`, genus 12, rank 2, `curve_B` 2/3, `GRH=1`) PARI/GP rank-2 Chabauty–Coleman PASS** (`drafts/t13_coleman_pari.gp`, `drafts/t13_coleman_pari.log`, `EXIT=0`, `user_error_count=0`, `prec=1500`, `padicprec` guard + quadratic Hensel Bézout cofactor lift): proves `C_13(Q) = {∞, (0,4^12), (0,-4^12)}` at `p = 7` (`#J(F_7)=13322040702`; `f_13` irreducible deg 25 ⇒ `J_13(Q)[2]=0`, and `rank([L0;L5])=2` annihilators kill all of `J_13(Q)` regardless of finite torsion), `D0, -D0, D5` self-checks 93–102 digits (`[-D0+D0]=240`, `[direct]=240`), minor `v_7=2`, 10 `Z_7`-primitive annihilators (`min v_7(w·L) >= 40`), all 8 residue disks of `C_13(F_7)` closed (`∞`, `(0,±4^12)`, `W=(6,0)` simple zeros, `(1,±3)` single `w5`, `(3,±2)` `2-diff det (w1,w2)`). **HONESTLY labeled `GRH=1` (`c13_selmer certify=0`).** (15) **Two new Mathlib-only Lean 4 files independently verified (`lake env lean`, `EXIT=0`, 0 warnings, 0 `sorryAx`, strictly standard axioms `[propext, Classical.choice, Quot.sound]`):** `drafts/wall2_coleman_strassmann.lean` (`drafts/wall2_coleman_strassmann_check.log`: 502L, 28 theorems, 16/16 audited std axioms — `ℤ_[p]` Strassmann lemmas incl. 2-diff det and involution symmetry, finite-index annihilation, power-series tail valuation bounds for `p ≥ 5`) and `drafts/r1_h2_single_file.lean` (`drafts/r1_h2_single_file_check.log`: 1,350L, 43 public theorems / 16 private lemmas, zero `OAI`/`drafts.*` imports, 36/36 audited std axioms — inlines `ht6_uncond`, `closed_small_shrink`, `wall2_descent_pipeline`, `wall2_padic2_local_image`, proving exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` from `SpectralPronicHyp` + `CurveChabautyHyp`). (16) **Universal genus-`g` PARI/GP engine + Wave 1–2 `curve_A` Chabauty–Coleman PASSES (`t = 12, 15, 17, 18`, ALL `GRH=1`, `EXIT=0`, `user_error_count=0`):** `drafts/universal_coleman_pari.gp` (reusable engine with `from_yw`, `orbit_div`, quadratic Hensel Bézout cofactor lift, `padicprec` guards, `O(r^2 g)` min-val pivoting). **`t = 12` (`C_12`, genus 11, rank 7):** `drafts/t12_coleman_pari.gp` + `.log` (`primes=[5]`, 7/7 divisors `D0,D3,D6,D7,D12,Phi14,m239`, self-checks 94–102 digits, `[-D0+D0]=238`, `[direct]=240`, `7×7` minor `v_5=7`, 4 annihilators `min v_5(w·L)=229`, all 3 disks of `C_12(F_5)` closed). **`t = 15` (`C_15`, genus 14, rank 5):** `drafts/t15_coleman_pari.gp` + `.log` (`primes=[7]`, 5/5 divisors `D0,D3,D6,D9,D15`, self-checks 93–102 digits, `[-D0+D0]=232`, `[direct]=240`, `5×5` minor `v_7=5`, 9 annihilators `min v_7(w·L)=232`, all 13 disks of `C_15(F_7)` closed). **`t = 17` (`C_17`, genus 16, rank 5):** `drafts/t17_coleman_pari.gp` + `.log` (`primes=[11]`, 5/5 divisors `D0,D3,D11,crack21,crack30`, self-checks 76–93 digits, `[-D0+D0]=238`, `[direct]=240`, `5×5` minor `v_11=5`, 11 annihilators `min v_11(w·L)=237`, all 11 disks of `C_17(F_11)` closed). **`t = 18` (`C_18`, genus 17, rank 11):** `drafts/t18_coleman_pari.gp` + `.log` (`primes=[7]`, 11/11 divisors `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24`, self-checks 51–102 digits, `[-D0+D0]=237`, `[direct]=240`, `11×11` minor `v_7=11`, 6 annihilators `min v_7(w·L)=180`, all 15 disks of `C_18(F_7)` closed; note log contains 5 harmless lines from a killed overlapped `p=11` rerun). **Scoreboard: 12/17 curves now PASS computationally (`t = 3, 4, 5, 6, 7, 8, 9, 12, 13, 15, 17, 18` — all 3 `closed_small_t`, 2/3 `curve_B`, 9/14 `curve_A`)!** Still owed (`closed_small_t`, `curve_A`, `curve_B` open in `BridgeInputs3`): final 5 curves (`t = 10, 11, 14, 16, 19`), GRH removal for `t ∈ [10,19]`, Lean formalization of Coleman/MW proofs, concrete `Q_2(z)` / global `K⟮S, 2⟯` basis ties, and inlining `openai/math` @ `d8a83e95f278`. (17) **`SpectralPronicHyp.y_mod4_eq2` unconditionally discharged in `drafts/r1_h2_single_file.lean`** (`drafts/r1_h2_single_file_check.log`, `EXIT=0`, 3,296L, 33 `import Mathlib.*` imports, 0 `OAI` imports, 0 errors/warnings, 0 `sorry`, 38/38 `#print axioms` strictly in `{propext, Classical.choice, Quot.sound}`; inlines `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible` and bridges via `no_y_mod4_eq2_of_mul_eq`, shrinking `SpectralPronicHyp` from 3 → 2 fields: `small_y_four_dvd`, `large_t_four_dvd`). (18) **`t = 10` (`C_10`, genus 9, rank 2, `curve_A`, `GRH=1`) PARI/GP rank-2 Chabauty–Coleman PASS!** Discovered missing rank-2 generator `unred15`: unreduced ternary degree-15 `u(y) = y^15 + y^13 + y^9 + y^7 + y^6 + y^5 - y - 1` with fractional `v(y) ∈ (1/19) Z[y]` (`disc(u)` has `19^2`; reduced form has `lc=16`, `|c|≤41`, Selmer coord `[0,1]`, raising span `1/2 → 2/2`). `drafts/t10_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`, `primes=[5]`, `polisirreducible(f_10)=1 ⇒ J_10(Q)[2]=0`, `D0`/`-D0` self-checks 94, `[-D0+D0]=239`, `[direct]=240`, `unred15` self-check 51, `2×2` minor `v_5=2`, 7 primitive annihilators `min v_5(w·L)=239`, all 3 disks `∞,(0,±4^9)` closed) proves `C_10(Q) = {∞, (0, 4^9), (0, -4^9)}` computationally (`GRH=1`, `t10_selmer certify=0`). **Scoreboard: 13/17 curves now PASS computationally (`t = 3..10, 12, 13, 15, 17, 18` — all 3 `closed_small_t`, 2/3 `curve_B`, 10/14 `curve_A`)!** Remaining 4 curves: `t = 11, 14, 16, 19`. (19) **`t = 11` (`C_11`, genus 10, rank 4, `curve_A`, `GRH=1`) PARI/GP rank-4 Chabauty–Coleman PASS!** Breakthrough **`θ`-weighted 2-Selmer Ideal-LLL** (`G_{ij} = Re(∑_σ (|σ(β)|/|σ(z)|^{dwt}) σ(e_i)\overline{σ(e_j)})`, calibrated on `t = 10 unred15` which emerged directly as the 2nd LLL basis vector `[0,-1,0,…]` in 3.5s) produced 25+ raising generators for `t = 11` in 10s, incl. deg-11 `lll11` (`u(y) = y^11 - 2y^10 + 2y^9 + y^8 - 5y^7 + 3y^6 - y^5 + y^3 - 2y^2 + 2y - 1`, `coords=[1,0,1,1]`, raising span `3/4 → 4/4`). `drafts/t11_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`, `primes=[7]`, `polisirreducible(f_11)=1 ⇒ J_11(Q)[2]=0`, 4/4 divisors `D0,D3,D7,lll11` self-checks 51–93 digits, `[-D0+D0]=240`, `[direct]=240`, `4×4` minor `v_7=4`, 6 primitive annihilators `min v_7(w·L)=237`, all 11 disks closed) proves `C_11(Q) = {∞, (0, 4^10), (0, -4^10)}` computationally (`GRH=1`, `t11_selmer certify=0`). **Scoreboard: 14/17 curves now PASS computationally (`t = 3..13, 15, 17, 18` — all 3 `closed_small_t`, 2/3 `curve_B`, 11/14 `curve_A`)!** Remaining 3 curves: `t = 14, 16, 19`. **(20) Mathlib-only Lean 4 `t = 3` Chabauty–Coleman certificate verified!** `drafts/wall2_t3_coleman_cert.lean` (`drafts/wall2_t3_coleman_cert_check.log`, `EXIT=0`, 1,106L, 65 theorems, 0 warnings, 0 `sorryAx`, 31/31 `#print axioms` strictly in `{propext, Classical.choice, Quot.sound}`): formalizes BOTH `p = 13` (3 disks) and `p = 7` (4 disks incl. `W=(4,0)`), unconditional `f3Q_ne_zero`, kernel-verified `decide +kernel` Cantor orbits (`orbit_D0_p13` order 26, `orbit_D0_p7` order 24) and all 4 saturation chains (`r ∈ {2,3,5,13}`), exact mod-`p^8` orthogonality, `ℤ_[p]` Strassmann unit checks, and minimal obligation structures `T3ColemanCertP13` / `T3ColemanCertP7` wired to `t3_no_pos_goormaghtigh_of_cert_p{13,7}`. Also: `t = 16` diagnostic (`scratch/t16_rank2_diag.log`, `EXIT=0` at `p = 13`, `2×2` minor `v_13 = 2`, 13 annihilators `min v_13(w·L)=236`, all 16 disks closed) proves `lll18` is independent of `D0` (`rk J_16(Q) ≥ 2`; NOT a closure claim while `kerDim=3, upper=5, isoUsed=2`). (21) **Mathlib-only Lean 4 `t = 4, 5` Chabauty–Coleman certificates verified (completing ALL 3 `closed_small_t` slices in Lean)!** `drafts/wall2_t4_t5_coleman_cert.lean` (`drafts/wall2_t4_t5_coleman_cert_check.log`, `EXIT=0`, 1,156L, 94 theorems, 0 warnings, 0 `sorryAx`, 49/49 `#print axioms` strictly in `{propext, Classical.choice, Quot.sound}`): formalizes `t = 4` (`p = 5` 3 disks + `p = 11` 4 disks incl. `W=(9,0)`, `f4Q_ne_zero`, `gcd(106,3387)=1`, `r ∈ {2,3,5,7,53}` saturation checks, mod-`p^6` orthogonality, `T4ColemanCertP{5,11}`) and `t = 5` (`p = 5` rank 2, 5 disks incl. `(3,±2)` 2-diff det `v_5=1`, `f5Q_ne_zero`, `D1_on_C5`, `2×2` minor `v_5=2`, mod-`5^4` orthogonality, `T5ColemanCertP5`). (22) **Mathlib-only Lean 4 `t = 6, 7, 8` and `t = 9, 10, 11` Chabauty–Coleman certificates verified (now 9 curves `t = 3..11` in Lean, incl. ALL 6/6 `GRH=0` curves)!** `drafts/wall2_t6_t7_t8_coleman_cert.lean` (`drafts/wall2_t6_t7_t8_coleman_cert_check.log`, `EXIT=0`, 1,696L, 92 theorems, 0 errors, 0 warnings, 0 `sorryAx`, 62/62 `#print axioms` strictly in `{propext, Classical.choice, Quot.sound}`); fixed `good_primes_t7`/`good_primes_t8` `ZMod` proofs (`6357811 % 7 = 5`). `drafts/wall2_t9_t10_t11_coleman_cert.lean` (`drafts/wall2_t9_t10_t11_coleman_cert_check.log`, `EXIT=0`, 1,568L, 104 theorems, 0 errors, 0 warnings, 0 `sorryAx`, 51/51 `#print axioms` strictly in `{propext, Classical.choice, Quot.sound}`; `t = 9` notes GHA `50854840015` `bnfcertify=1` / local log `GRH=1`; `t = 10, 11` honestly labeled `GRH=1`). (23) **`t = 14` (`C_14`, genus 13, `curve_A`, `GRH=1`) Stoll `Γ = ⟨D_0⟩` Chabauty–Coleman PASS!** `drafts/t14_stoll_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`, `primes=[11]`, `prec=2200`, `D0`/`-D0` self-checks 102, `[-D0+D0]=238`, `[direct]=240`, `1×1` minor `v_11=1`, 12 primitive annihilators `min v_11(w·L)=238`, all 12 residue disks of `C_14(F_11)` closed). Combined with Stoll Thm 2.1 (`t14_selmer_fast_v3 cond1=1 isoUsed=0` + `stoll_q_t14_export.json cond2=1` + `h2_stoll_cond2_bridge.lean`), eliminates every `y ≡ 0 mod 4` endgame point with `y > 0` (`GRH=1`, Stoll `Γ = ⟨D_0⟩` endgame-disk closure — does NOT require finding the 2 missing Selmer classes). **Scoreboard: 15/17 curves now PASS computationally (`t = 3..15, 17, 18` — all 3 `closed_small_t`, 2/3 `curve_B`, 12/14 `curve_A`)!** Remaining: `t = 19` (`C19` running) and `t = 16` (`isoUsed=2`). (24) **`t = 19` (`C_19`, genus 18, `curve_B` 3/3, `GRH=1`) Stoll `Γ = ⟨D_0⟩` Chabauty–Coleman PASS!** `drafts/t19_stoll_coleman_pari.gp` + `.log` (`EXIT=0`, `user_error_count=0`, `nuls=0`, `primes=[11]`, `prec=2000`, `D0`/`-D0` self-checks 93, `[-D0+D0]=236`, `[direct]=240`, `1×1` minor `v_11=1`, 17 primitive annihilators `min v_11(w·L)=236`, all 12 residue disks of `C_19(F_11)` closed — every non-zero affine pair closed by a single differential `vI=vd=1`). Combined with Stoll Thm 2.1 (`solve121_c19iso_export.json cond1=1 isoUsed=0` + `stoll_q_c19_export.json cond2=1` + `h2_stoll_cond2_bridge.lean`), eliminates every Branch B `y ≡ 4 mod 8` endgame point with `y > 0` (`GRH=1`, endgame-disk closure; **note `t = 19` Branch A `y ≡ 0 mod 4` `cond2` is still owed for `curve_A`**). **Scoreboard: 16/17 curves now PASS computationally (`t = 3..15, 17, 18, 19[B]` — ALL 3/3 `closed_small_t`, ALL 3/3 `curve_B`, 12/14 `curve_A`)!** Remaining: `t = 19` Branch A `cond2` and `t = 16` (`isoUsed=2`). (25) **`t = 18` clean single-writer re-run PASS at `p = 11, prec = 2200` (`GRH=1`)!** Audited earlier `drafts/t18_coleman_pari.log` and caught interleaved `p = 7`/`p = 11` lines (orphan concurrent writer); clean single-writer rerun of `drafts/t18_coleman_pari.gp` at `[11], 2200` (`drafts/t18_coleman_pari.log`, `nuls=0, errs=0`): 11/11 divisors clean (`self-check=77..102`, `[-D0+D0]=236`, `[direct]=240`), `11×11` minor `v_11=11`, 6 annihilators (`min v_11(w·L)=233`), all 14 disks of `C_18(F_11)` closed (`RESULT t18_coleman_rank11 PASS primes=[11] GRH=1 (t18_selmer certify=0)`). (26) **`t = 16` Route B Selmer breakthrough (`isoUsed = 2 → 0`, `GRH=1`)!** `drafts/t16_selmer_routeb.{gp,log}` + `drafts/t16_selmer_routeb_export.json` (`nuls=0, errs=0`, `total_ms=740055`; worked around PARI 2.15.4 4-arg `idealstar(...,2,2)` `ideallog` bug via 3-arg `idealstar(...,2)` and discharged `v = 2` `15/15` via two `m = 5` `exactSquareCert` witnesses): **`kerDim=2, kerDimUpper=2, isoUsed=0, depUsed=0, cond1=1, sigma_rank=33/33, g0ok=1, clgp=[1,[],[]]`** (strictly tighter than old `v3` `expectedKerDim=3`; `generic_selmer_verifier.py` `PASS (0 errors, 3 warnings)`). `t = 16` Stoll `cond2` pre-flights passed (`toy`: `pass=1`, `40.0s`; `calib` `N=500`: `calib=1`, `44.4s`); full 8-rep `N=2900` run in progress (`scratch/t16_stoll_diag_n2900.log`). Also `t = 19` Branch A `rep=4` (`N=500/510`) passed `cond2=1, depth=1, |Y|=4, stable=1` (`Y(A rep=4) == Y(B)`, `stoll_q_verifier.py ok=1`). (27) **Wave 3 Mathlib-only Lean 4 Chabauty–Coleman certificates verified (now **15/17 curves in Lean**, `t = 3..15, 17, 19[B]`, ALL 3/3 `closed_small_t` & ALL 3/3 `curve_B`)!** `drafts/wall2_t12_t13_t14_coleman_cert.lean` (`drafts/wall2_t12_t13_t14_coleman_cert_check.log`, `EXIT=0`, 1,185L, 0 err/warn/`sorryAx`, 22/22 std axioms — incl. universal unconditional `fCurveQ_ne_zero` for all `g ≥ 1`, `t=12` rank 7 `p=5`, `t=13` rank 2 `p=7`, `t=14` Stoll `Γ=⟨D_0⟩` `p=11`; all `GRH=1`). `drafts/wall2_t15_t17_t19b_coleman_cert.lean` (`drafts/wall2_t15_t17_t19b_coleman_cert_check.log`, `EXIT=0`, 1,437L, 0 err/warn/`sorryAx`, 22/22 std axioms — `t=15` rank 5 `p=7`, `t=17` rank 5 `p=11`, `t=19[B]` Stoll `Γ=⟨D_0⟩` `p=11`; all `GRH=1`). (28) **`t = 18` & `t = 16` Lean certs + `t = 16` Stoll `cond2` & Coleman PASS — **17/17 curves computationally AND 17/17 curves in Lean 4** (`t = 3..19[B]`, ALL `GRH=1` for `t ≥ 10`, H2 still OPEN)!** `drafts/wall2_t18_coleman_cert.{lean,_check.log}` (`EXIT=0`, 901L, 0 err/warn/`sorryAx`, 8/8 std axioms — rank 11, `p=11`, `GRH=1`). `drafts/stoll_q_t16.log` + `drafts/stoll_q_t16_export.json` (`2.2M`, `nuls=0, errs=0`, `RESULT stoll_q t=16 s=2 cond2=1 tag=q_computed depth=4 |Y|=4 N=3800/3810 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`; `stoll_q_verifier.py` `rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`; `Lmax=3504` at `rep=32 depth=4`). `drafts/t16_stoll_coleman_pari.{gp,log}` (`EXIT=0, nuls=0, errs=0, primes=[11], prec=2000, D0/-D0 self-check=101, [-D0+D0]=235, [direct]=240, 1×1 minor v_11=0, 14 annihilators min v_11(w·L)=235`, all 10 residue disks of `C_16(F_11)` closed). `drafts/wall2_t16_coleman_cert.{lean,_check.log}` (`EXIT=0`, 745L, 0 err/warn/`sorryAx`, 8/8 std axioms — Stoll `Γ=⟨D_0⟩` Branch A `y ≡ 0 mod 4` endgame-disk closure, `GRH=1`). **(29) `t = 19` Branch A (`y ≡ 0 mod 4`, `GRH=1`, Stoll `Γ = ⟨D_0⟩`) `cond2` export + Mathlib-only Lean 4 Chabauty–Coleman certificate PASS — ALL Branch A (`14/14` `curve_A`, `t = 6..19`), ALL `closed_small_t` (`3/3`), and ALL `curve_B` (`3/3`) slices now PASS computationally AND have verified standalone Lean 4 certificates (H2 still OPEN in Lean)!** `drafts/stoll_q_t19_branchA.log` + `drafts/stoll_q_t19_branchA_export.json` (`2.8M`, 36 tree nodes, `nuls=0, errs=0, fail_lines=0`, `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=3 |Y|=4 N=5800/5810 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`; `stoll_q_verifier.py` vs `drafts/solve121_c19iso_export.json`: `rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`; exact `Y(A) == Y(B)` vs `drafts/stoll_q_c19_export.json`; `Lmax=5558` at `rep=16 depth=3`, independently confirmed by `scratch/t19_branchA_rep16.{log,json}` at `N=6000/6010`, `min_abs_prec=442/452`). Finite `--disk-reps` cross-check covers all 7 reps `[4,8,12,16,20,24,28]` (`v_2 ∈ {2,3,4}`, `depth ∈ {1,2,3}`); `rep=32` was omitted because it exceeded `N=8500` (`loss ≥ 9056` at `depth=2 pairing(0)`), while Stoll Cor 3.2 `Q-CONSTANCY-COR3.2` covers the entire `y ≡ 0 mod 4` disk. `drafts/wall2_t19a_coleman_cert.lean` + `drafts/wall2_t19a_coleman_cert_check.log` (`EXIT=0`, 788L, 0 err/warn/`sorryAx`, 8/8 std axioms — Stoll `Γ=⟨D_0⟩` Branch A `y ≡ 0 mod 4` endgame-disk closure at `p=11`, `GRH=1`, header notes 7-rep cross-check and `rep=32` omission). **(30) GRH-removal wave + `t = 19` Branch A `rep = 32` COMPLETE (all 8/8 reps `[4,8,12,16,20,24,28,32]` now PASS; H2 still OPEN in Lean, `GRH=1` for `t ≥ 10`):** (a) **`t = 9` raw `slot.log` banked**: `drafts/t9_certify_gha_50854840015_slot.log` (GHA run `50854840015`, `99,245` B, `3,022` lines, exact SHA-256 `ead2820ff6d28b297cbf1a6e4d07b5bfa137ac72855540cf09bcc0df99bc5b24`, `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`, `passing_p=47676527/47685028`). (b) **Three Poitou/BDDF Lean 4 `v2` certs verified (`EXIT=0`, 0 err/warn/`sorryAx`, every theorem statement verbatim, 48/48 `#print axioms` strictly `[propext, Classical.choice, Quot.sound]`, originals untouched)**: `drafts/lane137_4_delta_v2.{lean,_check.log}` (11/11), `drafts/lane136_2_delta_v2.{lean,_check.log}` (10/10), `drafts/lane131_8_delta_v2.{lean,_check.log}` (27/27). (c) **`t = 15` BDDF pairing audited**: existing `drafts/bddf_t15_shards.py` + 16 shards match `swarm129_delta_t15_pairing.md` with 0 byte mismatches (`16/16` record-level complete in `lane118_delta.md`, `78,490` records, `margin_record_level=+2.488271`); local toy `p ≤ 5000` verified `669/669` (`rejected=0, unverified=0, skipped=0`, `33.73 ms/cand` producer pairing-only, `25.68 ms/cand` verifier). (d) **`t = 16` Route B repricing & `t = 17..19` measured `B0 = 1e6` envelopes** (WEAK `δ_class ≤ B` only, NOT `GRH=0` on Stoll `σ`, `delta_paid=0, poitou_owed=1`): `t = 16` (`B = 8 → 11, d = 512 → 4096`) at `B0 = 6e6`, `wide (77,225)` jumps to `m_all = +4.1001, m_d1_all = +3.2727` (`6.59%` buffer), `rho_all = 0.9313`, break-even `B0_pair = 2,629,763` (`192,036` cands, down from `346,204`), and even `B0 = 3e6 (76,215)` passes deg-1-only (`m_all = +1.3507, m_d1_all = +0.5240`). At `B0 = 1e6`, `t = 17` (`B = 9`, `lane115_t17_selmer_v4.json`) `m_all = -15.2346` (`cross ~ 4.70e7`), `t = 18` (`B = 4`) `m_all = -26.5054` (`cross ~ 1.72e9`), `t = 19` (`B = 10`, `solve121_c19iso_export.json`) `m_all = -23.9013` (`cross ~ 4.11e8`, ~23× below `swarm130` est `9.4e9`). (e) **`t = 19` Branch A `rep = 32` PASS (`N = 12000/12010`)**: `drafts/stoll_q_t19_branchA_rep32.{log,_export.json}` (`11,193` B / `982,303` B, `nuls=0, fails=0`, `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=4 |Y|=4 N=12000/12010 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`, `Lmax=11719`, `min_trustworthy_bits=281 >> T=84`, `Y(A32) == Y(B): True`, `stoll_q_verifier.py ok=1`). (Note: `N ≥ 16000` requires `PYTHONINTMAXSTRDIGITS=0` due to Python's 4300-digit int→str cap in `generate_gp_input`; `N=12000` stays below the cap.) **(31) Closure-prep wave: Coleman analytic bridge + Poitou delta bridge + `t = 19` `GRH=0` spectral QR sieve (`0` solutions in `5.41 s`!) + `t = 10` sharded `bnfcertify` calibration (H2 still OPEN in Lean):** (a) **`drafts/wall2_coleman_analytic_bridge.{lean,_check.log}`** (`1,190` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`, `38/38` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}`): formalizes `p`-adic Coleman power-series integration & tail valuation bounds for `p ≥ 5`, convergence/`Summable`, `ℤ_[p]` remainder decompositions matching all 17 curve certs, analytic single/2-differential Strassmann uniqueness/emptiness, and `T3GlobalAGBridgeP13` interface. (b) **`drafts/wall1_poitou_delta_bridge.{lean,_check.log}`** (`932` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`, `27/27` std axioms): composes `lane131_8_delta_v2`, `lane136_2_delta_v2`, `lane137_4_delta_v2` into `delta_le_of_poitou_inputs` + C13 numerical bundle (**honest ceiling: WEAK `δ_class ≤ B` qualitative rank bound only — does NOT establish `finite_index` or de-condition Stoll `σ` curves, which require `δ_class = 0`**). `drafts/bddf_poitou_lemma.lean` audited `EXIT=0` (`0` err, `1` deprecated-import warning, `2/2` std axioms). (c) **`t = 19` (`C19`, deg 37, genus 18) `GRH=0` computational closure via tightened spectral bound + QR wheel sieve (`5.41 s` total, `0` solutions!):** `drafts/t19_qr_sieve.cpp` + `drafts/t19_qr_sieve_branch{A,B}.log` (`g++ -O3`, 160 odd primes `< 1000`, all startup/CRT/brute-force self-checks PASS, `nuls=0`): **Branch A** (`y ≡ 0 mod 12, 2001 ≤ y ≤ 6.1×10^11`, covers Lean-rounded `M19_A ≤ 27.1293`): **`0.041 s`**, `541,367 → 39 → 0`; **Branch B** (`y ≡ 20 mod 36, 2001 ≤ y ≤ 3.8×10^14`, covers Lean-rounded `M19_B ≤ 33.5667`): **`5.371 s`**, `112,040,840 → 8,513 → 0` (exact `M19_A = 26.892 / q-opt 26.766`, `M19_B = 33.357 / q-opt 33.165`). Completely removes `t = 19` from GRH pending ~100-line `h2_spectral_bridge_full.lean` delta + Lean `decide +kernel` wheel cert. (d) **`t = 10` (`GRH=0`) sharded Phase 1 `bnfcertify` calibration** (`BOUND=965,587,925`, `49.23M` primes, local GP `2.15.4`): `0.7622 ms/prime` (`2..20k`) and `0.8573 ms/prime` (`10M..10.035M`, matching C-loop `0.8820 ms/p`); **32 shards fit `cap1800`** even locally (`1,173–1,320 s`) and `~391–440 s`/shard at GHA GP `2.17.3` `3×` rate (Phase 2 still owed). (e) `drafts/r1_h2_pronic_inline.lean` (`20,349` L, pure Mathlib-only discharging `SpectralPronicHyp.small_y_four_dvd`) is actively compiling cleanly (single live PID `1225389`, uncommitted pending `EXIT=0` + axiom audit; duplicate orphaned PID `1214183` killed). Also confirmed `OAI.NumberTheory.Beal.Cyclic.{Global,Local}` (for `large_t_four_dvd`) is GHA-only. **(32) `t = 10` 32-shard `bnfcertify` dispatched on GHA + `t = 19` tightened spectral Lean delta + `t = 3` concrete field tie VERIFIED (`EXIT=0`, 0 err/warn/`sorryAx`, strictly std axioms; H2 still OPEN in Lean):** (a) **`drafts/delta_certify_shard_t10.py` + `drafts/delta_shard_t10_manifest.json` + 32 shards `drafts/delta_shard_t10_s00.gp..s31.gp`** (commit `d4e7608`; `self_test=1`, `BOUND=965,587,925`, `pi_bound=49,185,124`, smoke test `p ≤ 5000`: `bad=0, spot_ok=1, clgp=1, fu=9, ~0.79 ms/p` loop-only): **ALL 32/32 shards dispatched in parallel** on GHA `heavy-slot.yml` (`52617638809..52617755882`, `inner_timeout_seconds=1800`, 20 `in_progress` / 12 `queued` immediately; Phase 2 still owed after aggregation). (b) **`drafts/t19_spectral_tight_delta.{lean,_check.log}`** (`427` L, `25` thms, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`, `13/13` std axioms): proves exact `t = 19` `p = 2` radical saving (`121/2923 * radLossUB * log 2`), `p = 3` active-loss bound (`14177753/125800000 ≤ 113/1000`), `overhead_le_tight` (`≤ 11241/10000`), and unconditional cutoffs **`M19_A ≤ 271293/10000 ⇒ y ≤ 610,000,000,000`** and **`M19_B ≤ 335667/10000 ⇒ y ≤ 380,000,000,000,000`**, matching `drafts/t19_qr_sieve_branch{A,B}.log` (`0` solutions in `5.41 s` total!). (c) **`drafts/wall2_t3_selmer_tie.{lean,_check.log}`** (`477` L, `29` thms, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`, `12/12` std axioms): proves `g6 = X^5 + 4X^4 + 4X^3 + 4X^2 + 4X + 4` monic, deg 5, geometric identity, irreducible over `ZMod 5`, `ℤ`, and `ℚ`, and 2-adic totally ramified slope `5 * v(z) = 2 * e` (`v(2) = 5 → v(z) = 2`). (d) `r1_h2_pronic_inline.lean` PID `1225389` still compiling cleanly (`30:22` elapsed, `161%` CPU, `33.3%` RAM). **(33) Universal `g_{2t}` irreducibility & 2-adic ramification + `t = 19` Lean 4 sieve primitives (`473.4 Mbits/s` 1-Mbit GMP kernel breakthrough!) + `t = 11` diag + `20/32` `t = 10` GHA shards GREEN (H2 still OPEN in Lean):** (a) **`drafts/wall2_all_fields_tie.{lean,_check.log}`** (`469` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`/`decide`, `9/9` std axioms): proves `gPoly_monic`, `gPoly_natDegree`, `gPoly_coeff_zero`, `gPoly_geom_identity`, **`gPoly_irreducible_int`**, **`gPoly_irreducible_rat`** (mod-2/mod-4 Newton-polygon argument), **`gPoly_ramification_dvd`**, and **`gPoly_root_val_eq_two`** **universally for all `t ≥ 2`**. (b) **`drafts/t19_sieve_primitives.{lean,_check.log}`** (`317` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorryAx`/`native_decide`, `17/17` std axioms via `--stdin`): proves `t = 19` mod-`p` QR bridge, Branch A/B base congruences, all 6 wheel primes (`3/5, 5/7, 7/11, 7/13, 10/17, 10/19`) + `p = 23, 89` via `decide +kernel`. Kernel benchmark (`scratch/t19_lean_sieve_sizing.md`): **1-Mbit (`2^20`-bit) `Nat.shiftRight` + `Nat.land` runs at `451.5 ops/s` (`473.4 Mbits/s`, `234,000×` faster than `List.range`!)**, making **Branch A (`y ≤ 6.1e11`) `~5–25 CPU-min` (1–2 GHA shards)** and **Branch B (`y ≤ 3.8e14`) `~5.3–26 CPU-hr` (22–52 GHA shards @ 30m)** both genuinely feasible in pure Lean 4 `decide +kernel` (`GRH=0`, zero class group/Selmer/Coleman/Stoll!). (c) **`t = 11` `bnfcertify` 120s diagnostic** (`scratch/t11_certify_diag120.log`, `EXIT=124`): `clgp=1, fu=10, bnfinit_ms=904`, Zimmert bound **`15,971,927,777,001`** (`11,058×` `t = 10` in `li`), measured `520.6 primes/s` (`~290,221 CPU-hr` = `33.1 yr`) — **`t = 10` is the last curve where direct `bnfcertify` is feasible**. (d) **`t = 10` GHA Phase 1 shards (`52617638809..52617755882`)**: **`20/32 completed/success`, `12/32 in_progress`, `0 failed`!** (e) `r1_h2_pronic_inline.lean` PID `1225389`: `37:45` elapsed, `148%` CPU, `33.7%` RAM. **(34) TWO MAJOR UNCONDITIONAL CLOSURES: `t = 10` Phase 1 `32/32` GHA `bnfcertify` GREEN (`δ_class(t=10) = 0`, `GRH=0`!) + `SpectralPronicHyp.small_y_four_dvd` 100% pure-Mathlib discharged in Lean 4 (H2 still OPEN in Lean):** (a) **`drafts/t10_phase1_32shards_aggregate.log`** (`9,539` B, GHA runs `52617638809..52617755882`, head `d4e7608`, GP `[2,17,3]`): **`32/32 completed/success`, `0` failed, `0` anomalies**, every shard `EXIT:0, bad=0, spot_ok=1, clgp=1, fu=9, e0=tested`. Aggregator (`aggregate_rc=0`): **`primes=49,185,658, tested=49,189,834, skip=125,303,251, wall_s=579, sum_elapsed_ms=13,510,001, phase1_shards_complete=1`**. Proves `h_{K_10} = 1` & **`δ_class(t = 10) = 0` (STRONG)**; combined with already-verified unconditional `δ_unit(t = 10) = 0` Legendre sweep, **`t = 10` is `GRH=0` STRONG** (note: full PARI `bnfcertify` Phase 2 was not run in the sharded GP loop). **Scoreboard: `8/17` curves now `GRH=0` (`t = 3..10`!) + `t = 19` has a `GRH=0` spectral+QR-sieve closure!** (b) **`drafts/r1_h2_pronic_inline.{lean,_check.log}`** (`20,349` L, pure Mathlib-only, **zero `OAI`/`drafts.*` imports**, `EXIT=0`, **`0` errors, `0` `sorry`/`sorryAx`**, `4/4` `#print axioms` strictly `[propext, Classical.choice, Quot.sound]` — `5,049` linter warnings solely from verbatim inlined repo files): unconditionally discharges **`SpectralPronicHyp.small_y_four_dvd`** (`closed_small_assembly_of_rawSol_four_dvd`, `pronic_r2_odd_false`, `pronic16_large_t`, `R1H2PronicInline.small_y_four_dvd`)! **Remaining to close H2 unconditionally in Lean:** `t = 19` sharded pure-Lean `1-Mbit` `decide +kernel` Branch A/B certs (`GRH=0`), GRH removal on `t ∈ [11,18]` (needs `δ_class = 0` or `kerPsiDim = 0` or new method), global AG/Coleman/Stoll Lean bridges, and `OAI` `large_t_four_dvd` assembly.** **(35) `t = 19` Branch A 1-Mbit GMP pure-Lean sieve core & 8 standalone shards emitted (commit `3184e13` + shards; H2 still OPEN in Lean):** `drafts/t19_branchA_bitmask_core.{lean,_check.log}` (`754` L, `38` thms, standalone Mathlib-only, `EXIT=0` in `23.55s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `7/7` std axioms) + `drafts/gen_t19_branchA_lean_shards.py` (`301` L, `--self-test` PASSED, C preflight `survivors_le_610B=0`) emitted `drafts/t19_branchA_shard_00.lean .. 07.lean` (`8` shards, `286.3 KiB` total, wheel-4 `W=60,060`, `735` residues, `7,350` 1-Mbit blocks, measured `shard_07` `27.3s`, est max/shard `76.4s`, total `9.60 CPU-min`), **8/8 GHA `heavy-slot.yml` `completed/success` (`EXIT:0`, `0` warn/err/`sorry`/`native_decide`, `drafts/t19_branchA_8shards_aggregate.log`, runs `52623570935..52623598618`, head `7e9c5ac`):** `shard_00..06` (1,000 blocks each): **`13–17 s`**, `shard_07` (350 blocks): **`10 s`** (**`120 s` total Lean kernel time** on `ubuntu-latest`, `~8.8 ms/1-Mbit block` — `~5–6×` faster than local VM!). Single-file pure-Mathlib closure `drafts/t19_branchA_closed_grh0.lean` (`1,287` L, composing `T19SpectralTightDelta` + wheel-4 completeness + all `735/735` residues `7,350` blocks + `#print axioms`) now dispatching on GHA `heavy-slot.yml`!** **(36) `t = 3` (`p = 13`, `GRH=0`) global AG bridge VERIFIED — 15/26 fields of `T3GlobalAGBridgeP13` discharged! (`H2` still OPEN in Lean):** `drafts/wall2_t3_global_bridge_p13.{lean,_check.log}` (`1,694` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `43/43` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}`): proves concrete `c₀, c₁ : ℤ_[13]` witnesses (`hc₀_unit` discharged, `ortho_13_mod_p8` `[propext]`), concrete `13`-adic disk assignment + `w = u/13` uniformizer, explicit binomial power-series `(1 + h(X))^{-1/2}` (`a_pos/b_pos/a_neg/b_neg`), kernel-verified `8×8` `ZMod 2` Selmer matrix (`t3_finrank_ker_eq_one`, `Module.finrank (ZMod 2) Sel2 ≤ 1` from `h_{K_3}=1`), and reduces `T3GlobalAGBridgeP13` → `T3MinimalAGInterfaceP13` → `t3_p13_no_pos_goormaghtigh_of_minimal_ag`! (Also: `t = 19` Branch A `repo_deps` aggregator `drafts/t19_branchA_agg_grh0.lean` running on GHA `52626215979`; `t = 18` probe `scratch/t18_grh0_spectral_probe.md` confirms exact `√(c²-1)` cuts `t = 19` Branch B `3.8e14 → 1.04e14` (`3.6×`) or `8.62e13` (`4.4×`).)** **(37) `t = 19` Branch A (`2001 ≤ y ≤ 610,000,000,000`, `y ≡ 0 mod 12`) 100% END-TO-END MACHINE-CHECKED `GRH=0` IN PURE MATHLIB LEAN 4 (`H2` still OPEN):** `drafts/t19_branchA_agg_grh0_gha.log` (GHA run `52626215979`, `heavy-slot.yml` `repo_deps`, head `bfd24b8`, Lean `v4.34.1`, Mathlib `d13f23b7`): **`10/10 REPO_DEP EXIT:0`** (`bitmask_core` `8s`, `imp_00..06` `6–7s` ea, `imp_07` `2.7s`, `t19_spectral_tight_delta` `4.3s`) + **`t19_branchA_agg_grh0.lean` `EXIT:0` in `19s`**, **`0` warn/err/`sorry`/`sorryAx`/`native_decide`**, **16/16 `#print axioms`** strictly ⊆ `{propext, Classical.choice, Quot.sound}` (`allBranchA_wheel4_complete`: `[propext]`; `t19_branchA_no_sol` & `t19_branchA_no_sol_of_ineq`: `[propext, Classical.choice, Quot.sound]`). Proves unconditionally from the tightened spectral inequality that no `t = 19` Branch A solution with `y ≥ 2001` exists!** **(38) `t = 19` exact `√(c²-1)` spectral tightening VERIFIED — shrinks Branch B `3.65×` (`3.8e14 → 1.042e14` at `q=7/4`!) (`H2` still OPEN):** `drafts/t19_spectral_tight_delta_v2.{lean,_check.log}` (standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `29/29` `#print axioms` strictly `[propext, Classical.choice, Quot.sound]`): `F19ExLB = 686435/10000000`, `overhead ≤ 1124055/1000000`, zero double-counting. At `ε_N = 1/3000` (matching `h2_spectral_bridge_full.lean`): **`yBoundA19_v2_211B = 211,000,000,000`** (already covered 2.9× over by Branch A `cee95d1`!) and **`yBoundB19_v2_bridge = 104,200,000,000,000`** (`1.042e14`, down from `3.8e14`! — `104e12` at `ε_N=1/6000`). Ready to snap straight into `spectral_ineq_of_primeSum_lower` with zero edits to `openai/math` or `h2_spectral_bridge_full.lean`.** **(39) `t = 19` Branch B (`2001 ≤ y ≤ 104,200,000,000,000`, `y ≡ 8 mod 12`) grouped-mask GMP pure-Lean core & 7 shards pushed + dispatched on GHA (`H2` still OPEN):** `drafts/t19_branchB_bitmask_core.{lean,_check.log}` (`EXIT=0` in `27.91s`, `0` err/warn/`sorry`/`native_decide`, `14/14` std axioms, exact `y%12=8 → y%36=20 → y%81∈{2,29,47,56}`) + `drafts/gen_t19_branchB_lean_shards.py` (C++ preflight: **`0` survivors** in `8.81s` at `104.2T`, `19.84s` at `380T`) + `drafts/t19_branchB_imp_00..06.lean` (`7` shards, `12.4 KiB` total, `735/735` W4 = `294,000` W81 = **`58.49 Gbits`**!) + `drafts/t19_branchB_agg_grh0.lean`, dispatching on GHA `heavy-slot.yml` (`repo_deps`, est `~4–6 min` total!).** **(40) ALL 7 remaining `GRH=0` curves `t = 4..10` Selmer matrix rank certificates kernel-verified in pure Mathlib Lean 4! (`H2` still OPEN):** `drafts/wall2_grh0_t4_t10_selmer_certs.{lean,_check.log}` (`1,443` L, standalone Mathlib-only, `EXIT=0` in `25s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `19/19` `#print axioms` strictly `[propext, Classical.choice, Quot.sound]`): includes universal `NumberField (Kt t)` (`t ≥ 2`), diamond-free `ZMod 2`-modules, and compact bitmask `SelmerCert m n r` engine (`M*B=0`, `L*B=I_r`, `B*L+P*M=I_n` via pure `decide`, zero `fin_cases` blowup up to `39×39`!) verifying `t=4 (14×14, r=1)`, `t=5 (15×15, r=2)`, `t=6 (16×16, r=3)`, `t=7 Branch B (18×18, r=1)`, `t=8 (28×28, r=3)`, `t=9 (32×32, r=4, h=2/Cl_S[2]=0)`, `t=10 (39×39, r=2)`. Combined with `wall2_t3_global_bridge_p13.lean` (`t=3, 8×8, r=1`), **all `8/8` `GRH=0` curves `t = 3..10` now have pure-Lean kernel-verified `dim_F2 Sel^2(J_t) ≤ r_t`!** (Also pushed `drafts/t19_closed_bridge_grh0.lean` at `c3748ed`, unchecked pending GHA `oai=true` after Branch B finishes.)** **(41) ALL remaining 9 curves `t = 11..19[B]` (10 exports incl. `t16` Route B + `t16V3`, up to `56×56`!) Selmer matrix rank certificates kernel-verified in pure Mathlib Lean 4! (`H2` still OPEN):** `drafts/wall2_t11_t19_selmer_certs.{lean,_check.log}` (`1,924` L, standalone Mathlib-only, `EXIT=0` in `50.77s`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `23/23` `#print axioms` strictly `[propext, Classical.choice, Quot.sound]`): `t11 (26×26, r=4)`, `t12 (39×39, r=7)`, `t13B (45×45, r=2)`, `t14 (47×47, r=6)`, `t15 (38×38, r=5)`, `t16 Route B (56×56, r=2)`, `t16V3 (56×56, r=3, iso=2)`, `t17 (31×31, r=5, iso=2)`, `t18 (48×48, r=11)`, `t19B (52×52, r=6, iso=1)`. **Honesty:** matrix ranks are 100% unconditional pure kernel `decide`; `selEquiv`/`Cl_S[2]=0` remains **`GRH=1`** on `t=11..18` & `c19` export (`t=19[A/B]` closing **`GRH=0`** via spectral+sieve; `t=19` Branch B 49 safe-RSS shards `1.19 Gb / ~5.2 GB` RSS running on GHA `52788806694`, `9d1b49d`). **100% of exported Selmer matrices across `t = 3..19` now have pure-Lean kernel-verified `finrank (ker M_t) = r_t`!** **(42) `t = 4..7` (`GRH=0`) universal odd-prime `invSqrtSeries` + Coleman/disk/power-series bridges VERIFIED! (`H2` still OPEN):** `drafts/wall2_grh0_t4_t7_coleman_bridge.{lean,_check.log}` (`3,147` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `66/66` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}`): proves `one_add_X_mul_invSqrtSeries_sq`, `fSeriesG_mul_sPosG_sq`, and `tinyIntegral` core **once for all odd `p ≥ 3` and `t ≥ 1`**, discharging net **`86` cert fields** across `t=4 (p=5: 15, p=11: 20)`, `t=5 (p=5: 16)`, `t=6 (p=5: 20)`, `t=7 (p=5: 15)` (incl. unconditional `𝔽_5` reductions `t5_reduction_u_mod5`, `t6_reduction_u_mod5`). (Also: `t=19` Branch B `51/51 REPO_DEP EXIT:0` passed in `52788806694`; `h12` shadow fixed in `88b500d`, re-running as `52790691831`; `t19_closed_bridge_grh0.lean` `oai=true` running in parallel as `52790736315`.)** **(43) HISTORIC MILESTONE — `t = 19` (`C_19`, deg 37, genus 18 — hardest curve!) 100% CLOSED `GRH=0` ACROSS *BOTH* BRANCH A AND BRANCH B IN PURE MATHLIB LEAN 4! (`H2` still OPEN):** `drafts/t19_branchB_agg_grh0_gha.log` (GHA run `52790691831`, head `88b500d`, `heavy-slot.yml` `repo_deps`, Lean `v4.34.1`, Mathlib `d13f23b7`): **`51/51 REPO_DEP EXIT:0`** (`core` + `49` safe-RSS shards `imp_00..48` `1.19 Gb / ~5.15 GiB` each + `t19_spectral_tight_delta_v2`) + **`t19_branchB_agg_grh0.lean` `EXIT:0` in `7s`** (`max_rss=5,284.2 MiB`), **`0` warn/err/`sorry`/`sorryAx`/`native_decide`**, **`32/32` `#print axioms`** strictly ⊆ `{propext, Classical.choice, Quot.sound}` (`allBranchB_w4_complete`: `[propext]`; `t19_branchB_no_sol` & `t19_branchB_no_sol_of_ineq`: `[propext, Classical.choice, Quot.sound]`). **Combined with Branch A (`52626215979`, `cee95d1`), `t = 19` drops completely from GRH — `9/17` curves now `GRH=0` (`t = 3..10, 19`), leaving `t = 13` as the SOLE `GRH=1` curve in Branch B and `t = 11..18` overall!** (Also: `t11_t18_grh0_odlyzko_and_routes.md` found PARI silently drops Zimmert at `n=21`, and **`d=2` Poitou `g_cos`** crushes `t=13` to **`B_0 ≈ 3.74e9` (`60,689×` below Minkowski, `~42 min` wall on 64 GHA shards!)** and `t=11` Zimmert to **`2.14e10` (`747×` below Minkowski, `~101 min` on 64 shards!)**; `drafts/poitou_d2_shard_t13.py` building now.)** **(44) ALL `8/8` `GRH=0` curves `t = 3..10` now have verified pure-Mathlib Coleman/disk/power-series bridges (`174` net fields discharged, `187/187` std axioms)! (`H2` still OPEN):** `drafts/wall2_grh0_t8_t10_coleman_bridge.{lean,_check.log}` (`3,236` L, standalone Mathlib-only, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `78/78` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}`): adds `strassmann_single_no_zero_v1`, `strassmann_two_diff_no_common_zero_v1`, `F_shift`, and discharges net **`73` cert fields** across `t=8 (p=7: 76→51, 25 net)`, `t=9 (p=5: 75→42, 33 net; h=2/Cl_S[2]=0, cond1=false noted)`, `t=10 (p=5: 27→12, 15 net)` (incl. `t8_reduction_u_mod7`, `t9_reduction_u_mod5`, `t10_reduction_u_mod5`, `3×3`/`4×4`/`2×2` minors, and `2`-diff Strassmann dets).** **(45) 🚨 CRITICAL HONESTY RETRACTION — `t = 10` Phase 1 `32/32` (`52617638809..52617755882`, `drafts/delta_certify_shard_t10.py`) IS VACUOUS (`H2` still OPEN):** Audited directly in PARI/GP `2.15.4` (caught by `t13` Poitou builder): **`bnfisprincipal(bnf, pr, 0)` short-circuits to `[]~` WITHOUT running `L^2`, `gauss`, or testing the ideal whenever `bnf.clgp[1] == 1`!** Verified on `K_10` (`p=100000007`, 50 reps), `K_13` (`0 ms` on 100 pre-built HNFs!), and forged `ℚ(√-5)` (`h=2` overwritten to `1` returns `[]~` for non-principal `𝔭_2`!). (`K_3..K_8` and `K_9` (`h=2`) are **UNAFFECTED** — they ran genuine `bnfcertify`, and `t=19[A/B]` are pure-Mathlib Lean 4!) **Corrected `GRH=0` scoreboard: `8/17` curves (`t = 3..9, 19`); `t = 10..18` (`9` curves) remain `GRH=1` pending genuine `flag=4` / `idealred`+FB-smoothness / real `bnfcertify`!** (Also: `t = 10` `d = 2` Poitou `g_cos` hits `B_0 ≈ 5.39e8`, `1.8×` smaller than Zimmert `9.66e8`! And `flag=0` trap means all `ms/prime` estimates from `t10`/`t11`/`t13` `flag=0` loops must be re-measured with genuine `flag=4` / `idealred`!) **(46) `t = 19` (`C_19`, deg 37, genus 18) 100% ELIMINATED END-TO-END INSIDE `BridgeInputsNoT19` (`oai=true`, `EXIT:0` ON FIRST TRY! `H2` still OPEN):** `drafts/t19_closed_bridge_grh0_gha.log` (GHA run `52790736315`, head `c3748ed`, `heavy-slot.yml` `oai=true`, `oai_rev=d8a83e95f278`): **`7/7` OAI `EXIT:0`, `81/81 REPO_DEP EXIT:0`, target `drafts/t19_closed_bridge_grh0.lean` `EXIT:0` in `4s`**, **`0` errors, `0` `sorry`/`sorryAx`/`native_decide`**, `2` non-fatal linter warnings in target (`lines 273, 428`), **`164/164` `#print axioms` strictly ⊆ `{propext, Classical.choice, Quot.sound}`** (incl. all `14/14` `T19ClosedBridgeGRH0.*` theorems: `no_t19_branchA_of_rawSol`, `no_t19_branchB_of_rawSol`, `BridgeInputsNoT19.toBridgeInputs`, `no_rawSol_of_bridgeInputsNoT19`, `conclusion_of_bridgeInputsNoT19`). **Zero edits to `h2_spectral_bridge_full.lean` — `curve_A` is formally shrunk to `6 ≤ s.t ≤ 18` and `curve_B` to `{7, 13}`!** (47) **`t = 10` (`K_10`, deg 19) `GRH=0` STRONG GENUINELY RE-CLOSED via `d = 2` Poitou (`g_cos`) + hybrid `long double` LLL + `nf`-only generator verifier (`H2` still OPEN)**: `drafts/poitou_d2_t10_grh0_aggregate.log` (code `8e8c968`: `drafts/poitou_d2_idealred_omp.c`, `drafts/agg_poitou_d2_shards.py`; `14` GHA runs `53035401369..53035445455` + `2` local 4-core runs `s03`/`s09` after GHA `apt-get` stall, same binary `8e8c968`): `16/16` shards exact partition `[2, 654,000,000]` at `L = 20.30` (`B0 <= exp(20.30)`), `primes = 33,990,608`, `ideals = 33,992,116` (`fast_lll = 33,971,645`, `first = 1,849`, `retry = 602`, `factored = 0`, `base_ok = 18,020`, `fge2 = 1,455`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`, `Q(√-5)` negative self-test PASS, zero `bnf` trust, zero `flag=0` short-circuit), `total_4core_sec = 1,834.2`, `sum_g = 13.777790549278290`, `LHS = 4*sum_g = 55.111162197113`, `RHS = D0(21.649067) + H(0.235969) + pole(32.909120) = 54.794155637862`, **`MARGIN = +0.317006559251` -> `VERDICT: PASS (2 ∤ h_K GRH=0 UNCONDITIONAL)`**. Paired with `drafts/delta_unit_legendre_t10_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 10` is genuinely `GRH=0` (`δ_class = 0, δ_unit = 0`). **Updated `GRH=0` scoreboard: `9/17` curves (`t = 3..10, 19`); `t = 11..18` (`8` curves) remain `GRH=1` (`t = 13` 32 shards `53036131143..53036216280` live at `d03e57f`).** (48) **HISTORIC MILESTONE — `t = 13` (`C_13`, deg 25, genus 12) `GRH=0` STRONG CLOSED — **100% OF BRANCH B (`t = 7, 13, 19`) IS NOW `GRH=0`!** (`H2` still OPEN)**: `drafts/poitou_d2_t13_grh0_aggregate.log` (`32/32` GHA `heavy-slot.yml` runs `53036131143..53036216280`, `s20` re-dispatched as `53039880644` after `apt-get` stall, code `d03e57f`, `0` local fallback shards!): exact partition `[2, 5,087,000,000]` at `L = 22.35` (`B0 <= exp(22.35) = 5,087,233,484`), **`primes = 238,848,653`, `ideals = 238,855,204`** (`fast_lll = 238,819,637` (**`99.985%`**), `first = 4,080`, `retry = 11,484`, `factored = 0`, `base_ok = 20,003`, `fge2 = 3,731`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`, `Q(√-5)` negative self-test PASS, zero `bnf` trust on `> p_base`, `nf`-only generator check on `<= p_base`), `total_4core_sec = 32,090.0` (`8.91` runner-hours), `sum_g = 15.805205787216643`, `LHS = 4*sum_g = 63.220823148867`, `RHS = D0(26.545686) + H(0.255131) + pole(36.232455) = 63.033271824100`, **`MARGIN = +0.187551324767` -> `VERDICT: PASS (2 ∤ h_K GRH=0 UNCONDITIONAL)`**. Paired with `drafts/delta_unit_legendre_c13_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 13` is genuinely `GRH=0` (`δ_class = 0, δ_unit = 0`). **Updated `GRH=0` scoreboard: `10/17` curves (`t = 3..10, 13, 19`, incl. ALL 3/3 `closed_small_t` AND ALL 3/3 `curve_B`!!); only `7` curves (`t = 11, 12, 14..18`, all in `curve_A`) remain `GRH=1`!** (Also benchmarked `K_11` (`d = 21`) locally: `48,266` ideals in `3.997 s` (`0.0828 ms/id` 4-core, `fast_lll = 99.94%`, `bad = 0`) -> `~21.6` runner-hours at Zimmert `B_Z ≈ 2.14e10` once exact Satz 2 `(1, 10)` constant is verified.) **(49) `t = 11` (`K_11`, deg 21, genus 10, `curve_A`) `GRH=0` STRONG CLOSED — `11/17` curves `GRH=0`! (`H2` still OPEN)**: `drafts/poitou_d2_t11_grh0_aggregate.log` (`80/80` GHA `heavy-slot.yml` runs `53047507783..53047810704`, code `95666a6`, `0` failures, `0` `apt-get` stalls, `0` local fallback shards!): exact contiguous partition `[2, 75,600,000,000]` at `L = 25.05` (`B0 <= exp(25.05) = 75,696,669,470.9`, exact GP `log|d_{K_11}| = 93.08208264855736703031737449578677053751`), **`primes = 3,149,600,532`, `ideals = 3,149,651,049`** (`fast_lll = 3,149,541,528` = `99.9965%`, `first = 72,496`, `retry = 10,066`, `base_ok = 26,959`, `fge2 = 12,193`, **`bad = 0`**, `spot_ok = 1`, `p2_ok = 1`, `selftest_ok = 1`, `err = 0`), `318,421.2` 4-core sec (`88.45` runner-hr; shard median `4,340 s`, min `49 s`, max `5,290 s`), `LHS = 4*sum_g = 67.719992750948` vs `RHS = D0(26.809044) + H(0.172573) + pole(40.609530) = 67.591148211216`, **`MARGIN = +0.128844539732` -> `2 ∤ h_{K_11}` `GRH=0` UNCONDITIONAL** (`VERDICT: PASS`). Paired with `drafts/delta_unit_legendre_t11_20261220.log` (`dunit_hi = 0, EXIT:0`), `t = 11` is genuinely `GRH=0` STRONG (`δ_class = 0, δ_unit = 0`). **`GRH=0` scoreboard advances to `11/17` curves (`t = 3..11, 13, 19`, ALL 3/3 `closed_small_t`, ALL 3/3 `curve_B`, and `5/14` `curve_A`); only `6` curves (`t = 12, 14..18`, all in `curve_A`) remain `GRH=1`!** **(50) 4-subagent swarm COMPLETE — ALL `11/11` `GRH=0` curves (`t = 3..11, 13, 19`) + `t = 12, 14` now have standalone pure-Mathlib Lean 4 Coleman bridges (`H2` still OPEN)**: (a) **Doc-comment `GRH=0` updates (0 signature changes, re-verified `EXIT=0`, `0` err/warn):** `drafts/wall2_t9_t10_t11_coleman_cert.lean` (`1,584` L, `50/50` std axioms; `t = 10, 11` now cite `poitou_d2_t{10,11}_grh0_aggregate.log` + `delta_unit_legendre_t{10,11}_20261220.log`) and `drafts/wall2_t12_t13_t14_coleman_cert.lean` (`1,195` L, `22/22` std axioms; `t = 13` now cites `poitou_d2_t13_grh0_aggregate.log` + `delta_unit_legendre_c13_20261220.log`; `t = 12, 14` kept `GRH=1`). (b) **`drafts/wall2_grh0_t11_t13_coleman_bridge.{lean,_check.log}`** (`3,309` L, `183` thms, standalone Mathlib-only, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, **`84/84` std axioms**): concrete `ℤ_[7]` witnesses, units, orthogonality, `4×4`/`2×2` minor lifts, Strassmann single/2-diff det lifts, `𝔽_7` reductions, disk dichotomies, uniformizers, `invSqrtSeries`+`tinyIntegral`, and `T11/T13MinimalAGInterfaceP7 → T11/T13ColemanCertP7` (`t = 11, 13` `GRH=0`). (c) **`drafts/wall2_t12_t14_coleman_bridge.{lean,_check.log}`** (`3,089` L, standalone Mathlib-only, `22` `Mathlib.*`, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`native_decide`, **`80/80` std axioms**, honestly **`GRH=1`** on both `t = 12, 14`): fast `7×7` LU minor lift via `t12_Emat * t12_L1piv = t12_Umat` (`t = 12`, `p = 5`), `1×1` minor lift + all 13 affine residue disks of `C_14(𝔽_11)` (`t = 14`, Stoll `Γ = ⟨D_0⟩`), `T12/T14MinimalAGInterface → T12/T14ColemanCert`. (d) **`t = 12..18` `GRH=0` research probes (scratch):** **Subagent 1A (`t = 12` Zimmert & fast-LLL):** exact GP `|d_{K_12}| = 2859857208793113001143831148670056952575819776` (`log|d| = 104.667101`, `dunit_hi = 0`); optimized AVX2 `double` LLL + 64-bit Montgomery sparse CZ (`scratch/zimmert_k12_bench.c`, `50/50` vs `Flx_roots`) hits **`3.32×` speedup** (`[1B, 1B+1M]`: `3.88 s`, `0.0801 ms/id`, `100%` fast-path; `[10B, 10B+1M]`: `4.16 s`, `3.98×` faster roots) -> extrapolated `B_Z(K_12) ≈ 5.12e11` is **`~524–715` 4-core runner-hours** (heavy/borderline; exact `n=23` Zimmert Satz 2 constant and `[2, 2e7]` base range still open; `Poitou d=2` infeasible at `16.6k–22.7k` hr). **Subagent 1B (`D12` spectral probe):** GP `nfsubfields` proves **0 proper nontrivial subfields** for all `K_12, K_14..K_18`; under inferred EMW Thm 3.5 fixed-interval `D12` constants (`Y* = 2 - 2/b* = 0.883037`, `6Y*/R* - 1 = 0.256584`, threshold even `n ≥ 24`), **`t = 14..18` collapse to `y ≤ 1.90e4`** (`t = 15..18 < 2,000` at `C0 = 11.667`, `t = 14` `8.8 ms` in Lean `1-Mbit` kernel), while `t = 12` stays `10^{32.1}` under `Y*` (flagged: check primary EMW text for `J_24` vs `Y*` and `C0_D12`). Exact Lean 4 discovery in `/home/antigravity/oai-math/lean/OAI/NumberTheory/Beal/` (`655` files): `Spectral.SpectralInequality` is already general in `Band`/`K`; the exact obstruction is `Spectral.Flag.mat : Matrix (Fin 2) (Fin 2) ℤ` (`SL_2(ℤ)` vs `SL_2(ℤ[√3])`). **(51) MILESTONE — ALL `17/17` CURVES (`t = 3..19`, incl. `t = 19` spectral+sieve `GRH=0`) now have standalone pure-Mathlib verified Lean 4 bridges + primary EMW/D12 audit (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`drafts/wall2_t15_t16_coleman_bridge.{lean,_check.log}`** (`3,714` L, `218` thms, standalone Mathlib-only, `22` `Mathlib.*`, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`117/117` std axioms**, honestly **`GRH=1`** on both `t = 15, 16`): fast `5×5` LU minor lift `t15_Emat * t15_L1piv = t15_Umat` + all 12 affine disks of `C_15(𝔽_7)` (`t = 15`, rank 5, `p = 7`), `1×1` scaled/unscaled minor lifts + all 11 affine disks of `C_16(𝔽_11)` (`t = 16`, Stoll `Γ = ⟨D_0⟩`, `p = 11`, `y ≡ 0 mod 4` endgame), `T15/T16MinimalAGInterface → T15/T16ColemanCert`. (b) **`drafts/wall2_t17_t18_coleman_bridge.{lean,_check.log}`** (`3,716` L, `201` thms, standalone Mathlib-only, `22` `Mathlib.*`, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`93/93` std axioms**, honestly **`GRH=1`** on both `t = 17, 18`): fast `5×5` LU minor lift + all 10 affine disks of `C_17(𝔽_11)` (`t = 17`, rank 5, `p = 11`) and fast `11×11` LU minor lift (zero `11!` expansion!) + all 14 affine disks of `C_18(𝔽_11)` (`t = 18`, rank 11, `p = 11`), `T17/T18MinimalAGInterface → T17/T18ColemanCert`. (c) **Primary EMW Thm 3.5 / Pham `2612.03212v2` `D12` audit (`scratch/emw_d12_primary_audit.md`, `emw_d12_primary_verify.py`):** reproduces Pham `2612.03202v1` Table 1 (`< 5e-13`) and `2612.03212v2` Table 3 / `G_10(1)`. **Critical catch:** by `2612.03212v2` Prop. 4.1(ii) & Table 4, the true `D12` defect is **`6 + 11 = 17`** units of `R/12` (not `6`, since `C = 3y+1` contributes `11` units). With optimal `m = n = 2t` (admissible on Branch A `12 | y`, `β_2 = 0`, `β_3 = Y_n log 3`, `θ_exact`), **`t = 14..18` all collapse to `≤ 1` `1-Mbit` Lean block** (`t = 14`: `1.26e6`, `t = 15`: `2.39e4`, `t = 16`: `2,603`, `t = 17`: `632 < 2,000`, `t = 18`: `237 < 2,000`), while **`t = 12` stays at `marg(-17) = +0.8237`, `y_max = 7.96e28`** (infeasible for QR sieve; closing `t = 12` unconditionally needs Map R, a sharper cover, or the `~524–715` 4-core hr class-group closure). `SL_2(ℤ) → SL_2(ℤ[√3])` (`Gal(K/ℚ) → Gal(K/ℚ(√3))`) across `40` files in `openai/math` is genuinely required for unconditional `D12`. `Tariolle (arXiv:2612.26449)` treats Brocard–Ramanujan (`n! + 1 = m^2`), not Goormaghtigh `t = 12, 14..18`. **(52) 3-subagent wave COMPLETE — concrete `ℚ_2(z)` `P2LocalTie` + conditional `t = 14..18` `D12` Lean sieves + `OAI` `SL_2(ℤ[√3])` audit (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`drafts/wall2_padic2_concrete_tie.{lean,_check.log}`** (`2,307` L, `70` pub / `27` priv thms, standalone Mathlib-only, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`48/48` std axioms**): proves totally ramified `2`-adic arithmetic for all `t ≥ 2` (`v(z)=2`, `v(π)=1`, exact vals of `d0`, `1-2z`, `5(1-4/z)` = `4t-4`), contraction Hensel square theorem (`1+4y` square whenever `‖y‖ ≤ r < 1`; `1+8ℤ_[2] ⊆ (ℤ_[2]ˣ)^2`), exact `U_1/U_1^2 ≅ (ZMod 2)^{2t}` basis `{1+π, …, 1+π^{2n-1}, 5}`, 4-class `C_t(ℚ_2)` image, and `mkP2LocalTie_concrete` wiring into `P2LocalTie` (remaining global: matching each `K_t` `β_j` table in `fake_selmer_p2_certs.lean`). (b) **`drafts/t14_t18_d12_sieve_closed.{lean,_check.log}`** (`3,051` L, standalone Mathlib-only, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`27/27` std axioms**): unconditionally forces `12 ∣ y` for `t = 14..18` (embedded warning-free `Mod4Eq2Kill.h2_y_mod4_eq2_impossible` + `ht6`), proves exact rational `D12` enclosures (`t=14: ≤1.3M`, `t=15: ≤25k`, `t=16: ≤3k`, `t=17,18: ≤2k`), and kills all `2001 ≤ y ≤ y_max(t)` via pure `decide +kernel` QR bitmask sieves (`t14`: `9` primes, `t15`: `5`, `t16`: `2`) -> `t14_to_t18_no_sol_of_d12`. **Honesty:** `D12SpectralHyp` is an **OPEN external hypothesis**; does NOT close `R1.H2` or remove `GRH=1` on `t = 14..18`. (c) **`OAI` `SL_2(ℤ) → SL_2(ℤ[√3])` audit (`scratch/oai_sl2_sqrt3_audit.md`):** `67` files (`9,669` LOC): `22` Class A (polymorphic), `42` Class B (`ℤ → ℤ[√3]`/`Gal(K/F)`), `3` Class C (`Frobenius.lean`, `LocalBoxes.lean`, `Minkowski.lean`). Biggest blocker: inert primes `p ≡ ±5 (mod 12)` have `frob v ∈ Gal(K/ℚ)` swapping `ι₊ ↔ ι₋` (`frob_𝔭 = frob_v²`), breaking flag invariance inside `Beal/` (plus `Transcendence/`/`ABC/` absent from local sparse checkout and EMW Dec 14 PDF not on disk). **Verdict:** **NO-GO** on refactoring `OAI` `Beal/` in-place; prefer standalone fixed-interval `D12` over `ℚ(√3)` or Wall 2 / `t = 12` routes. **(53) 3-subagent wave COMPLETE — concrete OddPrime/Selmer tie + standalone D12 fixed-interval core + `t = 12` closure decision memo (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`drafts/wall2_oddprime_selmer_tie.{lean,_check.log}`** (`1,444` L, `59` thms, `29` defs, `7` structures, standalone Mathlib-only `namespace Wall2OddPrimeSelmerTie`, `15` `Mathlib.*`, `0` `drafts.*`/`OAI`, `EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`46/46` std axioms**): concrete `legendreChar` (`legendreSym` + Euler criterion), verbatim `OddPrimeCert`/`OddPrimeLocalTie`/`P2Cert`/`P2LocalTie`/`SelmerBasisTie` mirror, `mkOddPrimeLocalTie_of_residue_norms`, compact bitmask `SelmerCert`, `mkSelmerBasisTie_of_cl_trivial`, and unified `concrete_descent_eq_d0_of_four_dvd` (remaining global: per-curve `β_j` tables and `GRH=0` `Cl_S[2]=0` for `t = 12, 14..18`). (b) **`drafts/d12_spectral_core.{lean,_check.log}`** (`1,285` L, `96` thms, `42` defs, `2` structures, standalone Mathlib-only `namespace D12SpectralCore`, `18` `Mathlib.*`, `0` `drafts.*`/`OAI`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, **`33/33` std axioms**, `EXIT=0` reported): complete `ZSqrt3` (`CommRing`, norm, conj, fundamental unit `eps = ⟨2,1⟩`, real embeddings `embPlus`/`embMinus`), `SL2ZSqrt3` & `D₁₂` geometry (`rot12`, `refl12`, `d12Poly_goorm_identity`), Branch A `12 ∣ y` coprimality & valuations, exact local defect bounds (`6 + 11 = 17` units of `R/12`, `beta2_d12T_eq_zero`, `beta3_le_Yn_log3`, `d12MMinSq_le_d12MSq`), and verbatim byte-matched mirror of `t14_t18_d12_sieve_closed.lean` `D12SpectralHyp` reducing `t = 14..18` to the single **OPEN** analytic leaf `D12GlobalSpectralBound`. **Honesty:** `D12GlobalSpectralBound` remains **OPEN**; does NOT close `R1.H2` or remove `GRH=1` on `t = 14..18`. (c) **`t = 12` closure decision memo (`scratch/t12_closure_decision.md`, `scratch/t12_base_bench.gp`, `EXIT:0`):** single-thread `bnfinit(g_24, 1)` takes only **`2.94 s`** (`nfinit` `75 ms`; earlier `>60 s` was OpenMP/libpari contention); base range `[2, 2e7]` with `bnfisprincipal(bnf, pr, 1)` + independent `nf` check (`10.05–12.00 ms/id`, `bad = 0`) costs **`3.88` 1-thread CPU-hr** (`0.97` wall-hr on 4× independent 1-thread GP workers, `~0.32` wall-hr on GHA GP `2.17.3`). Exact Zimmert (1981) Satz 2 formula remains **unrecovered** (`B_Z ≈ 5.12e11` extrap = `524–715` 4-core hr; `Poitou d=2` infeasible at `16.6k–22.7k` hr). **Bonus `GRH=0` win (`Poitou d=8/4/3`, zero extrapolation!):** `d = 8` (`B_0 = 8.69e5`, `~3 min` on 4× GP) proves `h_{K_12} ≤ 7 ⇒ δ_class ≤ 2 = slack`; `d = 4` (`B_0 = 4.36e7`, `~1–2` hr) proves `h_{K_12} ≤ 3 ⇒ δ_class ≤ 1`; `d = 3` (`B_0 = 1.15e9`, `~2.5–3.1` hr) proves `h_{K_12} ≤ 2 ⇒ δ_class ≤ 1` — unconditionally closing the **`t = 12` rank-bound leaf** (`rk J_12(ℚ) ≤ 9` or `8 < 11 = g`), though **NOT** `σ/cond2` (`δ_class = 0`). **(54) 4-track wave (2×2 subagent waves) — `t = 12` Poitou `d=8` `GRH=0` rank-bound PASS + `D12` local-global bridge + Wall 2 `GRH=0` concrete `β_j` tables + `R1.H2` master assembly (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`t = 12` Poitou `d = 8` `GRH=0` rank-bound (`drafts/poitou_d8_t12_grh0.gp`, `drafts/run_poitou_d8_t12.py`, `drafts/poitou_d8_t12_grh0_aggregate.log`):** **`VERDICT: PASS`** (`default(nbthreads, 1)`, `bnfisprincipal(bnf, pr, 1)` + independent `nf`-only generator check, `Q(√-5)` negative self-test, `Q(√-15/-23/-21)` sanity PASS). Exact contiguous partition `[2, 1,000,000]` at `L = 25.40` across 4× single-thread GP workers (`shard_wall_sec = 494.9s`, `total_wall_sec = 524.0s`): `primes = 78,498`, `ideals = 78,596` (`78,495` `f=1` + `101` `f≥2`), **`bad = 0`**, `selftest_ok = 1`, `disc_ok = 1`, `partition_ok = 1`, `LHS = 43.179654003261824` vs `RHS = 42.655199869267548`, **`MARGIN = +0.524454133994276`** (`MARGIN_qmleB0 = +0.521738744452335`); all **`27/27`** prime ideals above all 6 `S_fin` primes (`[2, 3, 131, 1093, 1677323, 30156950740058633]`, 17-digit prime in `3.02s`) verified principal in `nf` (`bad = 0`). **Honesty:** proves `h_{K_12} ≤ 7 ⇒ δ_class(K_12) ≤ 2 = slack ⇒ rk J_12(ℚ) ≤ 9 < 11 = g` (`GRH=0`, modulo Lean-side analytic bridge); does **NOT** prove `2 ∤ h_{K_12}` (`δ_class = 0`) or upgrade `t = 12` `σ/cond2` from `GRH=1`. (b) **`drafts/d12_local_global_bridge.{lean,_check.log}`** (`2,106` L, `189` thms [`156` plain + `33` `@[simp]`], `53` defs, `5` structs, standalone Mathlib-only, `20` `Mathlib.*`, `0` `drafts.*`/`OAI`, **`EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `50/50` std axioms**): `D12Band`, `embPlus`/`embMinus` + fundamental-unit `ε = 2 + √3` symmetric balancing, `D12LocalData`, pairwise disjointness & local valuation splitting, `canonicalD12LocalData`, byte-exact mirror match against `d12_spectral_core.lean` on all 16 symbols, reducing `D12SpectralHyp t` for `t = 14..18` to the single **OPEN** external analytic hypothesis `D12FixedIntervalSpectralInequality` (`[EMW, Thm 3.5]` over `ℚ(√3)`). (c) **`drafts/gen_wall2_grh0_beta_tables.py` + `drafts/wall2_grh0_beta_tables.{lean,_check.log}`** (`4,772` L, `317` thms, `267` defs, `3` structs, standalone Mathlib-only, `20` `Mathlib.*`, `0` `drafts.*`/`OAI`, **`EXIT=0`, `0` err/warn/`sorry`/`sorryAx`/`native_decide`, `36/36` std axioms**, `2m44s` at default `maxRecDepth`): covers all **`10/10` Wall 2 `GRH=0` curves (`t = 3..11, 13`)**, all **`23/23` generators** (mod-`256` Hensel square witnesses past `v_π ≥ 2n + 1` matching `fake_selmer_p2.json` `colSigs`), `10/10` `d0` witnesses, `40/40` `C_t(ℚ_2)` local-image checks, `t = 9` `p = 17` factorization + `4×4` norm det + `legendreSym 17` (`lamCols = [24, 30, 18, 24]`), and `10/10` `{0, d0}` collapse theorems (remaining global: `K_t ↪ ℚ_2(z)` embedding & `S`-unit generator tie). (d) **`drafts/r1_h2_master_assembly.{lean,_check.log}`** (`3,144` L, `85` thms, `21` defs, `3` structs, `21` imports, `0` banned keywords; **dry-run-checked `EXIT=0`, `0` err, `0` warn** against all 5 built `.olean` deps + `OAI.NumberTheory.Beal.*`, stubbing **only** `R1H2PronicInline.small_y_four_dvd` pending `r1_h2_pronic_inline.olean` PID `1668599` [killed stray runaway `/tmp/zimmert_k12_bench` PID `1599807` at `1,787%` CPU]; all non-stub theorems strictly `[propext, Classical.choice, Quot.sound]`): proves `small_y_four_dvd_discharged`, `large_t_four_dvd_of_hg`, `spectralPronicHyp_of_hg`, `r1_h2_of_hg_and_curves`, and `r1_h2_of_hg_d12_and_reduced_curves` (shrinking `curve_A` to `t ∈ {6..13, 19}` given **OPEN** `D12GlobalSpectralBound`, with `hg` as explicit hypothesis discharged upstream in GHA `oai_full` run `51516417282`). **(55) MILESTONE — stub-free `r1_h2_master_assembly` + all-`t ≥ 2` `gPoly` irreducibility/`K_t` + ALL `17/17` curves (`66/66` generators!) concrete mod-`256` Hensel `β_j` tables (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`drafts/r1_h2_master_assembly_check.log` (STUB-FREE PASS):** now compiled cleanly against all 6 built `.olean` deps including `r1_h2_pronic_inline.olean` (`70M`) + `OAI.NumberTheory.Beal.*`, **`EXIT=0`, `0` err, `0` warn, `0` stubs, `9/9` `#print axioms` strictly `[propext, Classical.choice, Quot.sound]`** (`small_y_four_dvd_discharged`, `large_t_four_dvd_of_hg`, `spectralPronicHyp_of_hg`, `r1_h2_of_hg_and_curves`, `r1_h2_of_hg_d12_and_reduced_curves`; `hg` explicit, **OPEN** `D12GlobalSpectralBound`). (b) **`drafts/wall2_gpoly_irreducible.{lean,_check.log}`** (`679` L, `19` Mathlib-only imports, `0` `OAI`/`drafts.*`, `38` thms [`26` pub / `12` priv], `7` defs, `1` instance, **`EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `22/22` std axioms**, `9.8s`): proves `gPoly t` irreducible over `ℤ` (elementary mod-2 + `coeff d` contradiction) and `ℚ` (Gauss lemma), constructs `Kt t := AdjoinRoot (gPolyRat t)` (`Field`, `finrank ℚ (Kt t) = 2t - 1`, `zRoot`, `geomKt`, `d0Kt`), and proves total `2`-adic ramification (`v(z) = 2`, `v(2/z^{t-1}) = 1`) for **ALL `t ≥ 2`**. (c) **`drafts/gen_wall2_t12_t19_beta_tables.py` + `drafts/wall2_t12_t19_beta_tables.{lean,_check.log}`** (`11,737` L, `16` Mathlib-only imports, `0` `OAI`/`drafts.*`, `345` proofs, `245` defs/structs, **`EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `0` `maxRecDepth`, `30/30` std axioms**, `8m31s`): covers remaining `7/17` curves (`t = 12, 14..18` honestly **`GRH=1`**, `t = 19` **`GRH=0`** from `solve121_c19iso_export.json`), `43/43` generators (incl. unique half-integral `t = 16, j = 1` with `checkSqWitness256Half` + `beta_class_basis_t16_1`), `7/7` `d0` witnesses, `28/28` `C_t(ℚ_2)` local checks, and `7/7` `{0, d0}` collapses (chunked `16 × 128` `checkSlice` for `t = 18` `2^11 = 2048`). **Paired with `drafts/wall2_grh0_beta_tables.lean`, ALL `17/17` curves (`66/66` Selmer kernel generators, `17/17` `d0` witnesses, `68/68` `C_t(ℚ_2)` local checks, `17/17` `{0, d0}` collapses) now have verified pure-Mathlib mod-`256` Hensel witnesses.** **(56) MILESTONE — End-to-end `R1.H2` 17-curve wiring + all-`t ≥ 2` `K_t ↪ PadicAlgCl 2` embedding (`H2` still OPEN; `GRH=0` scoreboard remains `11/17`)**: (a) **`drafts/r1_h2_complete_curve_wiring.{lean,_check.log}`** (`422` L, `14` imports [all 10 Coleman bridge/master `.olean`s built cleanly in `/tmp/h2_master_olean/`], `23` thms, `1` def, `1` abbrev, `2` structs, **`EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `24/24` std axioms**): defines `AllCurvesMinimalAG` (all 17 curves: `t3..t11, t13, t19a, t19b` `GRH=0`; `t12, t14..t18` honestly **`GRH=1`**; `t19b` clean `abbrev T19BranchBNoSol` documented from `t19_branchB_agg_grh0.lean`) and `ReducedCurvesMinimalAG` (12 non-`D12` curves, dropping `t = 14..18`), proving `curveChabautyHyp_of_all_minimal_ag`, **`r1_h2_of_hg_and_all_minimal_ag`**, `d12GlobalSpectralBound_bridge`, and **`r1_h2_of_hg_d12_and_reduced_minimal_ag`** deriving the exact `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` statement (`hg` explicit, discharged upstream in GHA `oai_full` run `51516417282`; `D12FixedIntervalSpectralInequality` **OPEN**). Caught & cleanly bypassed `Wall2T19AColemanCert.t19a_no_pos_goormaghtigh_of_cert_p11` (`fCurveQ 18 (4 / y)` hypothesis mismatch) via direct `C19_affine_u_eq_zero_of_cert_p11` at `u = 4 * y`. (b) **`drafts/wall2_kt_padic2_embedding.{lean,_check.log}`** (`954` L, `20` Mathlib-only imports, `0` `OAI`/`drafts.*`, `61` thms [`44` pub], `19` defs/abbrevs, `1` instance, **`EXIT=0`, `0` err/warn/`sorry`/`native_decide`, `39/39` std axioms**, `22.5s`): constructs the injective field embedding `embedKtPadic2 : Kt t →+* PadicAlgCl 2` for **ALL `t ≥ 2`**, proves exact `2`-adic norms (`‖z‖ = ‖π‖^2 = 2^{-2/(2t-1)}`, `‖2‖ = ‖π‖^{2t-1}`, `‖d_0‖ = 1`), polynomial evaluation compatibility (`List ℤ` & `List ℚ`), and `norm_evalPolyPadic2_le_of_vpiGe` matching the `vpiGe` checker in `Wall2Grh0BetaTables` / `Wall2T12T19BetaTables`.

**2026-12-25 delta (head `0e6abe2`, supersedes Lane131 below where conflict): H2 OPEN, closes=0. GHA `oai_full` run `51516417282` (2026-12-24, `EXIT:0`, 35m51s, standard axioms `[propext, Classical.choice, Quot.sound]`, `sorryAx=0`) passed `Composed3Assembly` (`drafts/composed3_assembly.lean`) end-to-end: `hg` (openai/math `d8a83e95f278`) and `pronic_large_t` (13-slot pronic pipeline) are DISCHARGED, reducing `BridgeInputs` from 5 → 3 fields CHECKED-quotable (`BridgeInputs3`: `closed_small_t`, `curve_A`, `curve_B`). Standalone `drafts/r1_h2_ht6_uncond.lean` locally verified Lean 4.34.1 `EXIT:0` (log `drafts/r1_h2_ht6_uncond_check.log`, zero errors/warnings, standard axioms only): unconditionally discharges `ht6` (`y % 12 = 8 → t % 6 = 1`), `Odd y`, and `t = 2`, reducing exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` → `RawSol`. Wiring prep `drafts/composed3_r1_h2.lean` (Lean-UNCHECKED pending an `oai_full` slot) composes `Composed3Assembly` + `r1_h2_ht6_uncond` to drop `ht6` and expose the exact `R1.H2` target from `BridgeInputs3` alone. All 3 fields (`closed_small_t`, `curve_A`, `curve_B`) remain OPEN.**

**Lane131 fold 2026-12-22: H2 OPEN, closes=0, ~86%/~60% judgement unchanged, delta_paid=t9 only, promotions=0, C19 span 5/6. Bridge 51204205704 PASS EXIT:0 sorryAx=0 std axioms (712s) -- BridgeInputs fields=5 CHECKED-quotable (5 fields still owed). Slots: lane128_5 gamma + lane128_3 C13 PASS EXIT:0; lane128_7 arch + lane130_6 delta/assembly FAIL EXIT:1 (fixes/successor lane131_8); t18 51206397766 NO VERDICT dep lane127_4 exit143 3rd time; sat redispatch 51206955234 exit143 2nd time -- split, no 3rd monolith. Moonshot265 formalised lane131_3 (finite core, R3/R5 statement-only, GRH owed) + sieve re-point lane131_9: C19 survivors exactly {0,d0} p<=200 LIVE, t12 14/128 PARTIAL, producer-filter KILLED. Coleman exact-lift lane131_4 UNCHECKED labels L1/L2/F. Defect patch lane131_5 applied. Moonshots lane131_10: A Mahler M(f_t)=4 LIVE-structural, B-E killed. Poitou journal + C19 sup cap = Jason decisions owed.**

**Lane129+130 fold 2026-12-22 (head `58a1236`; supersedes
below where conflict). H2 OPEN, closes=0, judgement
~86%/~60% unchanged, delta_paid t9 only, fields=5 in tree
(post-apply bridge 51204205704 recheck pending, see below),
promotions=0, C19 span 5/6.**
Real: t8 saturation cert 51199570849 EXIT:0; Coleman
lane128_4 shard 51200634426 EXIT:0; closed_small target
51197619657 EXIT:1 sole parse error (set_option in doc
comment), proof elaborated axioms std 3/3 sorryAx=0 --
parse fix committed, redispatch 51200947078 EXIT:0
axioms std 3/3 sorryAx=0 @f497984 -- closed_small_assembly
DISCHARGED, apply patch landed BridgeInputs 6->5 in tree
(hg/pronic_large_t/closed_small_t/curve_A/curve_B),
post-apply bridge slot pending before quoting fields=5
as checked. 51194952623 zombie
NO-VERDICT cancelled. C19 sup6 w11 arm + moonshot258
cubic trace KILLED, span 5/6. Coleman Ann: gate A(2)=1,
unit minor genuinely absent (SNF diag(1,3), ceiling
mod3^9), promotions=0. UNCHECKED shards: delta fPole
C13 (mod hIdent+hAssembly), t14 hAgg count-fold, t18
pi-gamma binding, pronic r2 dispatch proved-in-shard
(label 19->16 bases), t15 sat witness, closed_small_t
shrink 1572 cases. Lane128 delta/arch/t14/fusion/pronic
slots EXIT:1 real Lean errors (gamma :122 type mismatch,
C13 :11 parse, arch :291 mu synth) -- fixes owed, no
blind redispatch. Poitou journal Jason decision owed.**

**Lane130 addendum 2026-12-22 (head `58a1236`): moonshot265
(Bruin-Stoll fake-Selmer, p=7 kills 32/32 C19 missing coset
c5+c6=1) is LIVE narrow, independently verified lane130-1
(42 checks EXIT:0), GRH-presupposed (kernel identification;
certifyMode=0), span still 5/6 -- not a sixth generator, no
span/delta_paid/cond2 row moves, closes=0. Lane128
delta/arch/t14/fusion/pronic EXIT:1 errors stand as slot
verdicts (gamma lane128_5:122 type mismatch, C13
lane128_3:11 parse, arch lane128_7:291 mu synth); lane130-3
fixes landed in tree at 58a1236, Lean-UNCHECKED pending
dispatch, dedupe target+head before any redispatch, no blind
redispatch. Bridge recheck 51204205704 pending harvest;
until RESULT+EXIT:0 in tree, BridgeInputs fields=5 is
in-tree only, not checked-quotable. Poitou journal
waiver-vs-fetch Jason decision still owed.**

**Lane127+128 fold 2026-12-22 (head `b456dad`; supersedes
below where conflict). H2 OPEN, closes=0, nothing
solved/uploadable, judgement ~86%/~60%, delta_paid t9 only,
fields=6, promotions=0.** Real: t18 merged AS tree
51192864282 EXIT:0 cond2_t18_tree no axioms (S1c lane127_4
still NOT_RUN, bridge binding owed); t5 saturation cert
51192351753 EXIT:0 banked, t8/C13 sat witness shards emitted
UNCHECKED; assembly deps18/18 EXIT:0, closed_small target
sole simp maxRecDepth error, fix b456dad slot 51197619657
in flight (fields stay 6 until target EXIT:0 + apply).
C19 span 5/6 gap c5+c6=1: sparse ternary sup5 w11-13 and
sup<=4 high-deg arms KILLED EXIT:0, moonshots 251-256
killed, 257 running. Delta C13 gamma-eliminated/gamma/
arch + t14 hS/hCeil/hTerm shards UNCHECKED pending dispatch;
aPin/r1/arch/fPole/m1 owed, Poitou journal Jason decision.
Coleman logD5 rows computed lane128_4, Ann crash unresolved,
promotions=0. Pronic dispatch decomposition UNCHECKED,
pronic_large_t LABELLED. Detail drafts/lane128_*.md.**

**Lane124+125+126 fold 2026-12-22 (head `8ff14b7`; supersedes
lane123 fold below and the unapplied lane126-10 patch where
conflict). H2 OPEN, closes=0, nothing solved/uploadable,
judgement unchanged ~86%/~60%, delta_paid t9 only, BridgeInputs
fields=6, promotions=0.** Real: delta hC kernel-checked t11
51180694468 EXIT:0 (805s, axioms std x8) and C13 51180700754
EXIT:0 (harvest-md evidence; slot.logs unbanked) -- linkage
gamma/arch/m1/l5/fDom/witnessData owed, delta_paid unmoved;
r4 ingredient (ii) gamma+log4pi proof written lane126_2,
Lean-UNCHECKED (off-ref), ingredient paid only on slot PASS.
t14 wiring 51184330442 EXIT:0; t14 FP bin cert 51186168777
@d2e1946 EXIT:0 (binAgg=46647789, scaled margin 726401, axioms
std x4, sorryAx=0) -- hTerm/hAgg/hMargin-variant owed, no t14
payment. Margins t15 +2.488271 / t16 +2.216737 record-level
only, alpha_reverified=0, GRH=1. t18: A3 shape 51182627109
EXIT:0 (conjuncts1-4, no RESULT/axioms), D 51183717631 EXIT:0
28/28, AS wiring 51183946832 EXIT:0 under hypotheses, redundant
row-bit D 51187581721 EXIT:1 RETIRED; merged AS shard lane125_6
+ S1c lane126_4 emitted Lean-NOT_RUN -- t18 cond2 not quotable
until merged slot EXIT:0. Coleman: t8 cert 51180705836 EXIT:0,
C13 gate 51187575726 EXIT:0 banked slot.log axioms std x4
(shadow mod3^8, 10 labelled inputs), L2 finite/code audit C13
PASS lane126_3, t8 sat3 extension + C13 second-method confirm
lane126_6 RESULT+EXIT:0 (CAS, N-engine shared); promotions=0,
true_ann=0, logD5 EXIT:1 x3 blocked. Poitou lemma 51183161395
EXIT:0 projection-only, consumption=0. Pronic: BHV consumer +
Matveev/BHV wiring 51188284797 @499dadd EXIT:0 axioms std
(supersedes 51183150927/51183932807 EXIT:1/sorryAx) --
pronic_large_t still LABELLED, seq bridge owed, supplier_wired=0;
lane125_8 preferred shard Lean-unchecked off-ref. Assembly:
closed_small target never ran; dep chain now dies at dep7
h2_small_unit_and_squares (51188301572 @499dadd EXIT:1
sub_dvd_pow_sub_pow/isCoprime; dep5/dep6 fixes verified EXIT:0);
dep7b imports 8ff14b7, run 51189651898 unharvested at fold --
fields stay 6, never quote 5 or dep7-fixed. C19 span 5/6 gap
c5+c6=1, isoUsed=0 kerDimUpper=6 GRH=1; killed EXIT:0 arms
80190/61024/52488/52434/47576/26244/118096 + deg17 box 72/72
exhausted -- territory ledger drafts/lane127_10_status.md,
do not re-run listed arms. Stale isoUsed=1/kerDimUpper=7
banner tokens in crack33-importing logs superseded. Audit:
drafts/lane127_10_status.md.**

**Lane123 fold 2026-12-22: H2 OPEN closes=0 delta_paid t9 only ~86%/~60% judgement. Poitou hC 51171411826 EXIT:0 axioms11/11; delta t11/C13 EXIT:0 (hC/linkage owed); t18 ell5 sat 11/11 EXIT:0; bridge post-apply 51175063366 EXIT:0 fields=6; t18 A2 cond1 EXIT:0. C19 producer+moonshot250 killed EXIT:0 span5/6. Prep: closed_small_assembly/A3/t14 S-witness/Coleman C13 (shadow mod3^8, logD5 owed, promotions=0). Detail drafts/lane123_summary.md; supersedes below where conflict (Poitou not-redispatched, delta dispatched=0).**

# Status — R1_H2

**Lane123-1 fold 2026-12-22 (solve121 + moonshot244 verify,
head `88b7b30`; supersedes lane122 fold below where they
conflict, incl. its C19-iso-cap400 decision-owed and
moonshot244-as-claim lines). Verdict: H2 OPEN, closes=0,
nothing solved/uploadable; judgement unchanged ~86%
unconditional / ~60% LTS; delta_paid at t9 only.** Real
progress: (1) C19 iso DISCHARGED (`drafts/solve121_c19iso.md`):
toy 51167788804 + full 51168049992 RESULT+EXIT:0, isoUsed
1->0, kerDimUpper 7->6=kerDim, s=6 exact GRH=1,
exactTests=105 < frozen cap120, capHit=0 -- cap400 not used
and now moot, no Jason decision owed; verifier PASS 0err/3warn,
cond2 pins unchanged (relabel by successor spec only). Span
still 5/6, gap c5+c6=1. (2) t18 nodup_pi DISCHARGED 8/8:
solve121 chunks c0-c7 EXIT:0, axioms propext+Quot.sound
(ad8b226/86233d2); bridge integration still owed. (3)
curve_B_small discharged (slot 51168232789 EXIT:0, standard
axioms) and APPLIED c95ce64: BridgeInputs 7->6 in tree (hg,
closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B) -- briefs saying "pending apply" or
fields=7 (incl. pronic fold below) are superseded; post-apply
bridge slot recheck still owed. (4) moonshot244 saturation
LIVE 4/5 VERIFIED (`drafts/lane122_moonshot244_verify.md`,
EXIT:0; earlier KILLED label was a mislabel: C13/t12/t15/t17
Coleman-sat, t18 ell=5 then rank 5/11) and the missing 1/5
then DISCHARGED by solve121_sat (EXIT:0): t18 ell5 scan to
p=281 rank 11/11 sat5=1, so all five full-span slices
C13/t12/t15/t17/t18 now Coleman-ell saturated; C19 known-5
sat3=1 rank5/5 (full-Gamma claim still NA, span 5/6; its
isoUsed=1 label superseded by (1)); F_{p^5} arm killed.
Failures/fixes, not closures: Poitou hC slot 51170042640
EXIT:1 with check_certT10sub standard axioms; 2 direction
bugs (:898,:979) corrected in-tree commit 7b34ab4, NOT
redispatched -- next Poitou step is that one redispatch,
delta_paid still 0 (gamma/arch/m1/linkage owed). Delta
monolith 51168011512 CANCELLED, superseded by chunked hC
route; do not redispatch monolithic form. Poitou x/sinh
moment 51170253391 EXIT:0 (R3.1 1/4, already committed).
Killed, span unchanged 5/6 gap c5+c6=1: C19 deg17 box 72/72
exhausted, (16,8)|2| c0>0 half killed (1ba5da4, hits=0),
solve121_c19 union 47,576 KILLED EXIT:0, solve121_moon
structured-u KILLED EXIT:0 -- new C19 producer/route needed.
Prep/checks only: Coleman slice_true_ann t7/t8/C13=1,
promotions=0 (`solve121_coleman.md` EXIT:0); pronic/Matveev
check EXIT:0, pronic_large_t still LABELLED; assembly smoke
51167700181 EXIT:0, venue live, no re-apply. Queue:
redispatch Poitou fix; post-apply bridge slot; C19 closing
generator; Coleman fusion (saturation no longer conditional
at full-span slices); delta_class linkage.
Detail: `drafts/lane123_1_integrate.md`.

**Lane10 solve121 pronic/Matveev 2026-12-22 (check execution,
supersedes nothing below; H2 OPEN, closes=0, delta_paid t9
only, judgement ~86%/~60% unchanged).** `drafts/pdf_matveev.py`
(written 2026-12-21, previously no banked log/STATUS fold) now
EXECUTED via gate `drafts/solve121_pronic.py` ->
`drafts/solve121_pronic.log` RESULT+EXIT:0: all 19 pronic bases,
gamma_total=62, bnfcertify=1 everywhere, Matveev worst
T0=7.966e16, lattice reduction worst t_red<=11.21 << 2521.
Ceiling whole: Matveev EXTERNAL/labelled, no Lean Matveev on
pin, `pronic_large_t` still LABELLED/undischarged (BridgeInputs
7 fields, no supplier wired) — pronic slice closed modulo
labels only, never quote as discharged. Sequence route also
re-verified: every base y=k(k+1) has non-Wieferich p|(2k+1),
p<=89, so formalised universal kill applies at sequence level;
m=1 RawSol->pronicSeq=+-1 bridge still owed. BHV `Q != 0`
repair now present in file (supersedes "ready, not applied"
sheets); BHV stays OPEN-PUBLISHED. Detail:
`drafts/solve121_pronic.md`.

**Lane122 canonical fold 2026-12-22 (regenerated from lane121
facts at head `0153376`; supersedes the lane114-117 fold below
where they conflict; `drafts/lane121_status.patch` is STALE,
pre-assembly/pre-C19-72 -- do NOT apply it, nothing from it is
folded here). Verdict: H2 OPEN, closes=0, nothing solved or
uploadable; judgement unchanged ~86% unconditional / ~60%
LTS-submittable; delta_paid at t9 only.** Real progress:
(1) C19 deg17 producer box EXHAUSTED 72/72 (cell35 hits=0);
span still 5/6, gap c5+c6=1 -- that box/route is done, a new
producer or route is needed, span closes nothing. (2) Assembly
venue+step4 landed; bridge GHA 51164128146 EXIT:0,
closed_mod4 discharged, BridgeInputs 8->7 fields. (3) Coleman
axioms GHA 51161531698 EXIT:0 (19 thms, sorryAx=0),
promotions=0, true_ann=0 -- axioms-clean is not promotion.
(4) C19 iso toy GHA 51161922372 RESULT+EXIT:0, isoUsed=1
unchanged, kerDimUpper=7. Failures with fixes ready, not yet
redispatched (not progress): t18 pilot 51161778531 EXIT:1
unknown x93/94 (regen ha/h2); Poitou 51161778678 EXIT:1
maxRecDepth (fix `drafts/lane121_poitou.lean` on ref); delta
t11 51161626870 / C13 51161646300 EXIT:1 maxRecDepth +
MulRightStrictMono sorryAx. Prep only: cond2consume patch
+474L (venue sha d6d23a0a) undispatched, monolith risk, split
before dispatch. Moonshots: 247 KILLED, 248 audit PASS;
244 saturation LIVE 4/5 is a CLAIM (af96c94, supersedes the
KILLED label in 972a2b3) under verification in lane122-7 --
quote as claim, not fact, until that lands. Decisions owed
by Jason: C19 iso exact cap400 (NOT authorised by the t17
cap400 approval; do not dispatch), Poitou BDF08
waiver-vs-fetch, R3 held, all other caps frozen. Next queue:
dispatch Poitou fix, t18 regen pilot, delta fix; C19 new
producer; cond2consume split dispatch; saturation/Coleman
fusion; delta_class formalisation. Detail:
`drafts/lane121_integration.md`.

Single source of truth. Update on every material change; README/plan.md
link here and never contradict it. Working rules: `agents.md`.
Labelled hypotheses: `OBLIGATIONS.md`. External references:
`REFERENCES.md`.

**As of 2026-12-22 (lane114+lane115+lane116+lane117 fold at
head `40163f3`; supersedes the 2026-12-21 ~12:15 headline below
where they conflict, all other labels/ceilings stand; the
unapplied `drafts/lane115_status.md`, `drafts/lane116_status.md`
and `drafts/lane117_status.md` drafts are superseded wholesale
by this fold -- do not fold them again). H2 OPEN, closes=0,
nothing solved, nothing uploadable. Judgement estimate only
(not a measured count, unchanged): ~86% unconditional / ~60%
LTS-submittable. Landed/changed, ceilings whole: (1) t17: iso
DISCHARGED (GHA 51136831968, RESULT+EXIT:0): kerDim=
kerDimUpper=5, isoUsed 2->0, depUsed=0, exactTests=72, cap400
set but NOT load-bearing (72 < old cap 120), cond1=1, sigma
35/35, GRH=1. Enlarged-Gamma cond2 VACUOUS: pi2(Gamma)=
im(sigma) (32=32, index 1, exclusions empty), q_computed=0,
verifier EXIT:0, artefact
`drafts/lane115_t17_enlarged_verify.json`, mutations 111/111.
Bridge row apply-ready scope-copy but slots 51148214964
(bridge) / 51148230432 (axioms) SIGTERM exit 143, no
RESULT/EXIT, no Lean error -- NO VERDICT, not a math FAIL;
do not retry same shape (6146-line monolith), split owed.
Quotable only whole: cond2 vacuous enlarged-route, GRH=1,
Stage-1 not true-Ann -- never bare "t17 cond2=1"; delta_class/
Coleman/saturation owed, no closure. (2) Orbit spans: t17 5/5,
t18 11/11 (cond2 vacuous pending bridge integration), C19 5/6
gap c5+c6=1, t12 7/7 (moonshot239 v-first, below); span alone
closes nothing. C19 crack102 deg17 cells 25+32 killed, 4/4
half-lanes EXIT:0, hits=0; banked 56/72 half-lanes (28/36
cells), tested 1,636,963,328/2,110,524,416, remaining 16
half-lanes / 8 cells (0,26,27,28,30,33,34,35; corners 0/30/35
G4-held), next batch 26+33; isoUsed=1, kerDimUpper=7, GRH=1;
canonical-log fold script apply-ready
(`drafts/lane117_c19_canonical_fold.sh`, lane116+117 logs
missing from canonical names), not yet run. t12: moonshot239
v-first/pullback hunt LIVE -- 26,996 v factored, 40 raising
factors, annihilator types (1,0)+(1,1) both present, span
5/7->7/7 full in the computed GRH-conditional kernel
(exact-verified, EXIT:0, `drafts/moonshot239.md`; smallest hits
Phi_14 and u=[1,2,2,1,1]); C19 arm of same space KILLED
(0 raising / 20,484 distinct u). Still owed at t12: generator
banking, saturation of enlarged Gamma, enlarged-Gamma cond2
row (vacuity candidate), Coleman fusion, delta_class. The
lane117 t12 d=+/-10 ring screen (89 killed, union 1,297,
span then 5/7) is superseded as producer route; P2 pilot
still sign-off gated (signed=0). (3) Delta_class: PAID at t9
only. t14 margin +2.144 incl-S is a numeric margin, not
payment. t15 full-16 margin_incl_S=+2.4883 (78,490 records,
exact-verified, acceptance >=+1 met numerically); t16 full
32/32 margin_incl_allS=+2.2167 (412,437 records
GP-exact-verified; canonical-python shard1 full + shard0
partial only). Lane117 single-harness scorer EXIT:0 reproduces
both margins summary-level (t15 +2.488294 hybrid, t16
+2.216736) but record-level acceptance refused both -- shard
record logs not banked in-repo; banking owed. delta_paid=0
outside t9, poitou_owed=1, GRH=1. (4) Poitou: import-fix copy
Lean PASSED (51140578411, slot EXIT:0, no RESULT token,
standard axioms) and consumption adapter
`drafts/lane116_poitou.lean` Lean PASSED (51148246381, EXIT:0,
axioms standard three x3) -- wiring only, consumption into
assembly=0. Lane117 t10 BDDFCertData literal emitted (5,934
entries, exact verify EXIT:0) but frozen checkBDDFMargin=False
by 51.165: frozen ceiling omits -n(gamma+log4pi)-r1 term;
corrected margin +8.887; ceiling fix + fixed-point checker
redesign owed, literal Lean-unchecked, dispatch not run.
Linkage fields (m1 BDF08 waiver-vs-fetch gated) owed,
delta_paid=0. (5) Coleman t8: labels 11/11 verbatim,
labels_missing=0 presence only, rows 87-97 OPEN (91
OPEN-PUBLISHED), row 98 owed, true_ann=0, promotions=0. Pins
clean; `emit_fused` implemented + 6 audit defects fixed in
scope copy; fused emission 378 lines sha256 cdf94c94...,
emit+check byte-identical EXIT:0, verify 74/74, Lean
UNCHECKED, canonical target not on pushed ref, dispatch
NOT-RUN, package_terms=0 (cert layer only). Main landing +
Lean check + axioms + mutations owed; no promotion claim.
(6) t18 enlarged bridge wave 1: 19/19 slots EXIT:0 (B1-B7,
C0-C7 shape, A1 x4 incl. assembly; B0 earlier PASS 8s). Wave 2
C0-C7 nodup_pi: 0/8, all SIGTERM 143 (~61-154s, no slot.log)
-- NO VERDICT, cost unmeasured, no same-shape redispatch;
bridge not integrated/quoted as one theorem, delta_paid=0.
(7) Assembly: fields still 8, step4 NOT applied; venue+step4
split patches apply-ready (apply-check EXIT:0, concat =
lane116 combined patch), venue unlanded so smoke NOT
dispatched; steps 6/7 green brief-only (log absent). Wiring
moves no %, closes=0. (8) Phi checked in pieces only -- no
integrated/monolith claim. (9) Moonshots: 228, 229,
lane116-230 (Aurifeuillean) and 230-238 KILLED; 239 LIVE at
t12 (above), KILLED at C19 in its space. Next: t17 bridge
split/redispatch (protected slot, identify ~90s canceller);
C19 canonical fold then 26+33 + last gap + iso; t12 generator
bank + cond2-vacuity dispatch; delta shard-log banking +
Poitou ceiling/checker fix + cert-literal check; Coleman main
landing; t18 nodup_pi split + bridge integration; assembly
venue commit + smoke + step4; saturation/Coleman fusion,
delta formalisation, LTS packaging all still owed.**

**As of 2026-12-21 ~12:15 PST (swarm109 headline fold of
`drafts/swarm108_status_fold_draft.md`, updated with the
swarm108 result sheets; supersedes the 09:11 headline
below and the draft's ~83%/~57% where they conflict, all
labels/ceilings otherwise stand). H2 OPEN ~84%
unconditional / ~58% LTS-submittable (judgement,
main-chat 12:15; 09:11 ~81%/~55% and draft ~83%/~57%
are stale). Nothing solved, nothing uploadable. Landed
since 09:11, ceilings whole: (1) t9 delta PAID STRONG,
correction: bnfcertify cert=1, run 50854840015, EXIT:0,
`RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`,
delta_class(t9)=0<=B=2, grh=0; t9 joins t4/t5/C7/t6/t8
unconditional and its cond2 row de-conditions (STRONG
only; WEAK <=B never does). STATUS 09:11/swarm103
"t9 unpaid, delta_paid=0, D1 owed" is superseded, never
quote it; swarm104 Louboutin/Odlyzko kills at t9 are
moot as live work (cited_kill, excess >=71 bits).
(2) BDDF numeric closes, delta_paid=0, grh=1, Poitou
gate owed: t10 W=32.860>ceil 23.315 (50874508993
EXIT:0), t11 33.708>29.931 (50862580735 EXIT:0), t12
W_cert_lb=44.605>42.422 (148992 records bad=0;
bnfcertify infeasible, diag cap600 EXIT:124), C13
35.558>26.910 (50863239138 EXIT:0); paired scorer
reproduced 3/3 (t10/t11/C13, swarm106). Open delta:
t14,t15,t16,t17,t18,C19 (6 fields, grh=1); delta_unit=0
and Slot V pay nothing toward delta_class. Shafarevich
C13 killed (verdict=kill, shortfall=1). Poitou c0/pole
pinned as transcribed (swarm106 RESULT, EXIT:0);
swarm108 primary-fetch sheet: BDF08 citation verified,
Miller identified (Acta Arith. 164), Hughes 2612.01388
is not arXiv/peer-reviewed, equations still owed,
primary_text_read=landing_page_only, poitou_owed=1,
delta_paid=0 — the four numeric closes stay blocked on
that one gate. (3) Enlarged-Gamma cond2 vacuous at
C13+t15 only (orbit_cond2 EXIT:0, cond1_enlarged=1,1
cond2_vacuous=1,1, mutations_rejected=14, q_computed=0,
GRH=1,1; C13 [269] debt stands): t15 cond2 halving fork
retired for cond2, C13 q-row stays primary; quotable
only as tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1.
Independent verifier EXIT:0, mutations 46/46
(swarm105); generator extension + staging bridge
emitted (swarm107, 1748 lines, sha256 de60d0e1…,
existing rows byte-unchanged), swarm108 preflight
hashes + generator --check PASS EXIT:0 (77 theorems vs
landed 69), Lean-UNCHECKED, main promotes serialized.
(4) crack spans gap 1 on all hard slices, GRH-ambient,
delta_paid=0, closes=0: t17 3/5->4/5 and t18 9/11->10/11
via crack21 (dense ternary deg13-16, header Result
EXIT:0), C19 4/6->5/6 via crack20 (sparse
u=y^7-y^6-1, header Result EXIT:0); crack17-19/
mumford_gap have no RESULT log in repo, outcomes
unbanked. Swarm108 feasibility: enlarged-Gamma
vacuity NO at t17/t18/C19 (span s-1, pi2 index-2 in
im sigma, exactly one independent generator short;
t17 also iso-gated) and NO structurally at t16
(span_enlarged=1<kerDim=3, pi2_eq_im_sigma=0; t16 stays
iso-then-halving lane). Span is not saturation, cond2,
Coleman, or delta. (5) Coleman promotions still 0:
swarm108 t8 audit — closest row, Stage-1 D0 + cond2
finite layer banked, true_ann=0, lean_fused_ready=1,
labels_missing=0 (presence only; §12 rows 87-97 OPEN);
fused promotion blocked first by emission, then m/rKnown
pins, serialized Lean, axiom gate, mutations. Phi t10: swarm108 per-row split spec only;
prior shape EXIT:-9 OOM, do not retry same shape,
Lean-unchecked. Assembly, pronic, LTS B1/B2/C1/C2,
R3-held-last all stand. Next: main promotes enlarged
bridge + serialized Lean/axioms; Poitou primary fetch
then discharge the one named lemma (unlocks
t10/t11/t12/C13 together); one more independent
generator at each of t17/t18/C19; BDDF numeric
t14-t18/C19; Coleman true-Ann; assembly 6->7->4.
Jason decisions owed: R6 still deferred (only if
Poitou dies), t10 quotient cap900 recommend drop,
any cap raise for crack/BDDF slots (caps frozen,
none extended by this fold), R3 held last. Status
every 5 min per Jason 09:01. No git/Lean/heavy/GHA/CAS
run for this fold.**

**As of 2026-12-21 ~09:11 PST (execution fold,
`drafts/status_0911_fold.py`; head `78f404a` pushed on
R1.H2; supersedes the 09:09 headline where it
conflicts, all labels/ceilings below otherwise stand).
H2 OPEN ~81% unconditional / ~55% LTS-submittable
(judgement, unchanged). Nothing solved, nothing
uploadable. Jason 09:09 PST: explain one problem at a
time as an agent brief and design a fix in detail;
09:10 PST correction: the brief must be fully
self-contained (agent has no parent context, cannot
view files) — resent for Problem 1, delta_class/GRH,
with theorem, curves, descent, slack table, dead
routes, and constraints embedded; 09:11 PST: "Ok so
do it." No cap/N is silently extended by this fold;
the t9 certify cap1800 and t15 ceiling decisions stay
Jason's unless that instruction is read as covering
them by main. Landed since 09:09, ceilings whole:
(1) delta design `drafts/design_delta_class_fix.md`:
STRONG delta_class=0 vs WEAK <=B_t (rank-bound only,
never de-conditions cond2); honest B t9/t12=2,
t11/t18=4, t10/t14=5, t15/t17=7, t16/C13=8, C19=9;
Route 1 t9 bnfcertify diag cap1800 priced from R4b
(77.87% Phase 1 at cap600, ~771s Phase 1, Phase 2
unpriced), wrapper fail-closed pending authorisation;
t12 no live route, stated plainly; R2 Slot V is
identification-only, pays nothing (routes script
RESULT r2_paying_open=0 delta_paid=0). (2) t3 Selmer
JSON landed byte-identical from GHA 50853898897,
EXIT:0, kerDim=1/threshold=0 FAIL-by-design shape,
sha256 f963fb69...; t16 v4 exact-component exporter
toy PASS + verifier exact branch self-test PASS
(Hensel-skip fixture + mutations), t17 v4 exporter
toy PASS; both GRH-conditional, isoUsed=2, quote
kerDimUpper until a v4 slot returns RESULT+JSON+
verifier PASS. (3) Theory B2/C2 statement files
written, UNCHECKED, no instance constructed; Coleman
validator v2 PASS on t8 export (Stage-1, true_ann=0);
t8 promotion slice-true-Ann modulo theory only,
lean_fused_ready=1, labels_missing=0 (presence only); C13 prime-269
audit PASS, completeness PT269/enlarged-S still owed,
[269]+GRH labels stay; assembly step6 apply script
dry-run/self-test PASS (fields 10->9, not applied);
lts_lint built, lint-only; t15 equilibrated-solve toy
PASS, no cond2 claim; t18 cond2 prod wrapper armed
but gated on diag pricing env, no invented N.
Corrections, not progress: Sage t8 smoke 50854319273
failed EXIT:2 refuse-overwrite on the landed export
path (not toolchain); default out moved to
`_gha.json`, redispatched 50854685859. t9 box run
50854096868 success was SELF-TEST ONLY (empty args),
no production box ran, no survivors; stages A-int
50854709033 and B 50854715969 dispatched with
explicit args, acceptance status=EXHAUSTED + exact
counts + survivor artefacts. Pronic topo 50854066306
failed unknown tactic linear_combination (missing
import); import added, tactic-import lint in
preflights, redispatched 50854757312. delta t12
probe gram-diag assert was false (Hilbert Gram
symmetric, not alternating; exact diagonal pinned),
fixed, GHA 50854555000 success 37s, RESULT fold owed.
Dispatched/in flight at fold: t16 v4 50854548692,
theory B2 50854562160, theory C2 50854571396, Sage
50854685859, t9 box stages above, pronic topo
50854757312, C7 calibration 50854327340, theory B1
50854335906, theory C1 50854345325, phi t10
50847253259, t18 diag 50853836543. Next: fold every
artefact EXIT+RESULT (missing RESULT = failure),
Sage PASS unlocks Coleman exporters parallel,
delta Route 1 execution per Jason 09:11, cond2
t18->t16/t17 iso, t15 decision, Coleman true-Ann
promotions, assembly 6->7->4, LTS B1/B2/C1/C2,
R3 held last. Status every 5 min per Jason 09:01.
No Lean/git/heavy run for this fold.**

**As of 2026-12-21 ~09:09 PST (execution fold; head
`625ad80` pushed on R1.H2, workflow copy `2f8bbff`
on R1.H1; supersedes 09:02 next-step state where it
conflicts). H2 OPEN ~81% unconditional / ~55%
LTS-submittable (judgement, unchanged). Nothing
solved/uploadable. Applied, not sheeted: Sage kind
in heavy-slot workflow (micromamba Sage 10.10,
YAML-valid), agents.md Heavy-slot rule (:569),
pronic BHV `Q ≠ 0` repair + hensel rename + qadic
imports (applied-unchecked), t9 driver installed
byte-identical + CALIBRATE_OK, t3 exporter
generated (Gate-A greps nfhilbert=0/disc-literal
fail as written — template-normal, amend criteria),
t11/t12/t14/t17/t18 δ Slot V scripts built
(nf-only, toy gates where run), t18 wrapper armed
DIAG_N=7500, Coleman t10 exporter + t15 structural-
loss analysis + iso t16 exact toy + assembly
fields 6→7→4 patch text built. Dispatched parallel
GHA: δ t12 50853097135, t14 50853104014, t18 diag
50853111127, t3 50853120304, t11 50853150356,
Sage t8 smoke 50853164265; φ 50847253259 and R4b
50850919084 still owed folds. Acceptance: EXIT +
RESULT in artefact, missing RESULT = failure.
Remaining problems, formulas in STATUS/OBLIGATIONS:
δ_class≤slack (tightest t9/t12 B=2, δ_unit=0);
Coleman true-Ann (Stage-1 4, promotions 0, gate
α₀-unit/c_e Newton, j0 banned); cond2 t15 (EXIT:4
N=6200, Jason decision) / t16-t17 iso / t18 diag /
t9 cond1=0 enlarged-Γ; assembly fields, pronic
topo check, LTS B1/B2/C1/C2, R3 held. Status
reports every 5 min per Jason 09:01 PST. No Lean/
git/heavy run for this fold.**

**As of 2026-12-21 ~09:02 PST (status fold; head
`c35d450` on the R1.H2 branch, verified at fold time;
supersedes the headline/next-step state below where it
conflicts — the defaults `1:R4b 2:defer 3:B+C 4:B+D
5:hold-R3`, frozen caps, GRH/Stage-1 labels, and all
checked results below otherwise stand). H2 OPEN,
estimate unchanged ~81% unconditional / ~55%
LTS-submittable (judgement, not measurement). One
reduction at a time: R1.H2.R1 leaf H1 = Branch A
(y≡0 mod 6) first, then leaf H2 = Branch B, then
R1.H2.R2, then R1.H2.R3 last (held). Nothing solved,
nothing uploadable to Left to Solve yet.**
Landed since the fold below, ceilings quoted whole:
(1) **Assembly kill rerun SUCCESS** — GHA heavy-slot
run 50852376977 (`h2_y_mod4_eq2_kill.lean`, after the
one-line `Nat.prime_three` fix for the sole prior
error, unsolved goals at :130 proving `Nat.Prime 3`
by `norm_num`). This supersedes every "kill
UNCHECKED / rerun in flight" line below. Ceiling: the
kill file now checks; assembly wiring (fields
6→7→4), axioms scratch, and the OAI-venue bridge
check are still owed, so no assembly field or leaf is
discharged by this alone. (2) **t15 B diag EXIT:4 at
the N=6200 ceiling** — GHA 50850926820, toy/calib
PASS, tree precision exhaustion at rep32 depth2,
loss_from_N=6306 censored above ceiling, export
DISCARD, labels GRH-conditional / cond1=1 /
s=kerDim=5 / isoUsed=0 / Stage-1 / not true-Ann.
No cond2 claim, C1 dedup moot, and per
pre-registration no rerun or higher N is authorised:
structural loss work vs raising the ceiling vs
defer/leapfrog (t18 first) is a priced Jason
decision; caps/N are never silently extended.
(3) **δ Slot V landings** — C7 rankV/kerVdim 11/7,
C13 32/13, C19 33/19, t16 PASS GHA 50851319589
`rankV=40 kerVdim=16 permBlock=1 unitValsZero=1
decPinned=1` EXIT:0, t15 (50851564083) and t10
(50851706711) Slot V success. Ceiling on every one:
s=0 identification, pays nothing toward δ_class.
GRH removal still turns on δ_class≤slack alone
(δ_unit=0 everywhere; tightest t9/t12 B=2); Route A
dead at every t, immunity R3 dead, R6 deferred.
Next δ artefact is the t12 Slot V script build then
cap300 GHA dispatch (expected rankV=27/kerVdim=12),
then t11/t18→t14→t17; R4b t9 diag fold branches
remain pre-registered, no cap escalation.
(4) **t9 paircheck PASS** — GHA 50848701579,
`RESULT t9_cond1_paircheck v_all_plus=1
d0_pattern_ok=1 calls=38`, EXIT:0 (first dispatch
void: GP syntax errors, EXIT:0 with no RESULT =
failure). Ceiling: cond1=0 at t9 is genuine
(kerSigmaDim=1, s=4, slack B=2, GRH-conditional);
the enlarged-Γ repair is live but repairs nothing
alone — installed driver, exact verifier, and the
α-sign toy gate precede any search box, cap3600
frozen, exhaustion ≠ NONE-EXIST.
**Reporting cadence:** Jason asked 2026-12-21
09:01 PST, "I want a status report every 5
minutes." Recorded here as the standing cadence:
reports name what is actually running (agents/GHA
runs with IDs), what landed since the last report
with labels/ceilings whole, what is left on the
Branch A critical path, and any decision that is
Jason's (currently: t15 after EXIT:4); estimates
keep both denominators (~81% unconditional / ~55%
LTS-submittable, judgement) and say what moved.
**Next:** fold φ t10 (50847253259) and R4b
(50850919084) artefacts on landing (EXIT + RESULT
required, missing RESULT = failure); kill axioms
scratch + assembly wiring; Sage-on-GHA patch + t8
smoke, OAI workflow patch, agents.md Heavy-slot
rule; t3 exporter gate; pronic patch sequence;
t9 driver/verifier; δ t12 gate; t18 diag arming
(DIAG_N=7500 band-top, caps frozen). Critical path
left: cond2 t15–t18 + t9 enlarged-Γ → Coleman
true-Ann promotions (Stage-1 exports 4,
promotions/true-Ann/closed 0) → δ_class≤slack →
assembly/pronic/small-t wiring → LTS packaging
(B1/B2/C1/C2 blockers, R3 held). No Lean, git, or
heavy CAS was run for this fold.

**As of 2026-12-21 (defaults fold, swarm76 9/10;
records Jason 2026-12-21 08:15 PST "Defaults go,
remember your rules tho", adopting the default line
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` from
`drafts/finish_decisions.md` as launched in
`drafts/defaults_launch.md`; supersedes the 08:14
fold's next-step clause "Jason four picks (09:07
fold, still no pick recorded here)" and its
"cond2 t15 fork (Jason)" next-step clause — picks
are now recorded below; supersedes nothing else in
the 08:14 fold: bridge69/t8-finite checked results,
φ t10 split Lean-UNCHECKED (no EXIT line), and
δ_class unbounded everywhere with GRH labels
unchanged all stand as there stated. No Lean, git,
or heavy CAS was run for this fold; HEAD/tree state
not re-measured here and the 08:14 fold's HEAD
d273821 is not re-quoted as current. "Defaults go"
is not approval to commit, push, or submit:
nothing is committed/pushed/submitted without
Jason's fresh approval for that specific action.)
H2 OPEN, estimate unchanged ~81% unconditional /
~55% LTS-submittable (judgement, not measurement) —
the five picks authorize work and pay no field,
curve, or label by themselves.**
The five picks, as launched: (1) **R4b** — t9
`MODE=diag`, cap600s, stage prints/heartbeat,
main-held, memory-gated under pick 4; diagnostic
only, buys stage evidence pricing longer certify
runs, changes no GRH label by itself; launch card
must state how its discipline differs from the
earlier t9 diag expiry @600s or the slot is not
spent; R4d (t10 quotient) held until R4b reports,
R4c/e (longer t9 / C13 rerun) not authorized;
timeout recorded as a timeout, field stays
GRH-labelled, cap never auto-escalates or extends
in-slot. (2) **R6 defer** — GRH-conditional
fallback timing not decided now; revisit when
δ routes are exhausted or an R3 spend is proposed,
whichever first; until then no
conditional-statement reduction is prepared as if
chosen and no H2/H3 leaf is described as discharged
by a GRH-conditional proof. (3) **t15 B+C,
cap1800 held** — B: worst-reps diag (reps 16,32;
N=6200; cap1800; export discarded — a subset
export must not wear the mod-4 constancy label and
yields no cond2 row); C: structural C1 dedup audit
in parallel in the swarm lane, no heavy CAS, no
driver patch until the audit proves C1 sound;
A / A′ full-tree runs and any cap above 1800 not
authorized. Still owed, not set by "defaults go":
the **N ceiling** above which t15 halving is
abandoned for a backup route — main must get
Jason's ceiling (or record his explicit waiver)
before B returns; it must not be invented in-slot
or set after seeing B's Lmax. (4) **Memory gate
B+D** — B: heavy CAS launches only at
MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB
measured at the launch minute and logged, with
heartbeat/trap/peak-RSS recorded, existing caps
unchanged (R4b cap600, t15 cap1800); the old
2.5 GiB heavy-CAS gate is retired by this pick, not
silently bypassed — every launch log names gate B
and the two readings; a launch-minute reading below
either threshold means do not launch, record, and
wait for a deflation window; thresholds are never
lowered in-slot to make a launch fit. D: platform
RAM/balloon ask pursued in parallel outside the
repo; it does not block B-gated work and B-gated
work does not wait for it. Peak-RSS from the first
B-gated runs reprices the gate for later slots —
reported, not self-applied. Gate B governs heavy
CAS launches; it does not by itself retire the
08:14 fold's ≥2GiB gate on the φ t10 serialized
Lean check, which stands until main supersedes it
in writing. (5) **Hold R3** — last reduction slot
unspent, leaves H1–H4 kept as stated; LTS packaging
prep (imports, header/credits, pin check prep,
lint) may continue; no submission and no finish
pass presuming the spend; override requires Jason's
explicit `5:spend-R3`, plus the item-2 pick if
GRH-conditional disclosure is intended.
Launch order, one heavy CAS job at a time,
main-held: R4b t9 diag (cap600) first; then t15 B
worst-reps diag (cap1800), after the N-ceiling
question is put to Jason, with the C1 audit in the
swarm lane alongside either slot; whatever R4b / B
/ C1 price next is re-queued explicitly — no
successor slot beyond picks 1–5 is pre-authorized.
Rules in force per Jason's "remember your rules
tho": swarm 10 agents, disjoint scopes, for
everything besides Lean checks; Lean checks
serialized, one at a time, main agent only; one
heavy CAS job at a time; update all relevant .md
files (STATUS/plan/README/OBLIGATIONS/agents.md)
on material changes; agents.md self-improving loop
with a friction footer in every swarm report; Lean
imports only what is needed from Mathlib, never
wholesale; caps/gates recorded pre-launch, never
extended or lowered in-slot, no auto-rerun; labels
ride every number; acceptance is RESULT +
JSON/export + verifier PASS in the same slot, never
a RESULT line alone; no Magma-dependent routes (no
licence); focus all efforts on closing H2.
**Next:** R4b launch card (incl. discipline-vs-
earlier-expiry statement) then B-gated cap600 run;
N-ceiling question to Jason before t15 B returns;
C1 dedup audit (swarm lane); φ t10 split serialized
Lean check at first ≥2GiB minute (gate above);
remaining 08:14 next steps not superseded above
(t9 paircheck gate, t4 B1×B2 disposition + S1 label
sitting, t8 promotion, R2 Slot V t16, C1/C2 field
designs, cond2 through t18) stand as there stated,
re-sequenced on the record if a RESULT reprices
them. Do not re-staff R1/R3-immunity/R5/4a/4b/4c/CT.
**H2 remains OPEN.**
Friction (swarm76): "defaults go" adopts five
picks but leaves the t15 N ceiling — a sub-decision
the source sheet explicitly owed — unset; it is
recorded above as still-owed rather than invented
or allowed to block the launch. Also, STATUS said
"four picks" while the adopted line has five (item
5, hold-R3, is the fifth); the fold names all five
so the count cannot drift. Rule: a defaults line
should carry every owed sub-decision (ceilings,
thresholds, order) or name it still-owed in the
reply token, so "defaults go" never needs
interpretation at launch time. Guessed: nothing
in the picks or figures, all quoted from
`drafts/defaults_launch.md`; launch order R4b
before t15 B is that sheet's sequencing (cheapest
information first), main may re-sequence on the
record.
**As of 2026-12-21 ~08:14 PST** (top fold, swarm73 1/10;
folds the 2026-12-20 afternoon serialized results the
09:20 fold below still calls owed; supersedes that fold
where restated, incl. "serialized Lean OWED", "expected
axioms 50 none / 19 propext", and its next-step lines
for bridge/φ/t8-finite). HEAD d273821, tracked tree
clean at this fold (untracked swarm drafts may coexist;
nothing committed/pushed by this fold).
**Bridge69 CHECKED: Lean EXIT:0, axioms EXIT:0
51 none / 18 propext, t4 mutations binding; t8 finite
layer EXIT:0; φ t10 split emitted + --check OK but
Lean UNCHECKED (log has no EXIT); δ_class still
unbounded everywhere, GRH labels unchanged, estimate
unchanged ~81% unconditional / ~55% LTS-submittable
(judgement), H2 OPEN.**
Bridge69: `drafts/h2_stoll_cond2_bridge.lean` sha256
0bc6d5d3…279a (re-measured this fold, matches log pin);
serialized check `drafts/check_20261220_cond2_bridge_t4gate.log`
EXIT:0, real 42.991s (~43s). Axioms
`drafts/axioms_20261220_cond2_bridge69.log` EXIT:0,
real 31.135s; author recount this fold: 51
"does not depend on any axioms" + 18
"depends on axioms: [propext]" = 69 theorem lines —
correcting the 09:20 fold's 50/19 expectation (t4's
`cond2_t4_im_eq_pi2Gamma` is axiom-free); no
sorryAx/Classical.choice/Quot.sound lines in the log.
t4 mutations both binding EXIT:1 as required:
`drafts/mutation_20261220_bridge69_t4_cols4.log`
(cols4 mutated, `decide` proves statement false,
29.550s) and `drafts/mutation_20261220_bridge69_t4_d0.log`
(d0 mutated to zero9≠zero9, 29.464s). Claim ceiling:
the 69-theorem finite transcription is now
Lean-checked with binding t4 mutations; this closes
no curve — S1a/S1c + Coleman remain labelled/owed,
t4 disposition (B1×B2) still main's pick, δ_class
unbounded, no GRH label moves.
t8 finite: `drafts/h2_coleman_t8_finite.lean` sha256
ba005bcd…3a78, `drafts/check_20261220_t8_finite.log`
EXIT:0, real 2.727s — finite layer checked only;
promotion/true-annihilator assembly still owed,
Coleman-closed still 0, skeleton-refusal ceiling in
the fold below unchanged.
φ t10 split: emitted `drafts/h2_phi_t10_bridge.lean`
sha256 e98d6cac…a053, generator log
`drafts/gen_phi_t10_split_20261220.log` EMITTED +
CHECK OK byte-identical — generator self-consistency
only. Serialized Lean log
`drafts/check_20261220_phi_t10_split.log` contains
START + sha pin + MemAvailable and **no EXIT line**:
unchecked/interrupted, zero checked φ bytes, the
earlier monolith EXIT:-9 (OOM) shape still not to be
retried; φ up-clause still unpaid. Retry only
serialized main-only at MemAvailable ≥2GiB (gate not
lowered); MemAvailable 655,392 kB at this fold — gate
FAILS, no launch licence from this fold.
**Next:** φ split serialized Lean check at first
≥2GiB minute; t9 paircheck likewise ≥2GiB-gated; main
t4 B1×B2 disposition + S1 label sitting; t8 promotion
label text → step 4; Jason four picks (09:07 fold,
still no pick recorded here); R2 Slot V t16 gated run;
C1/C2 field designs; cond2 t15 fork (Jason) → t18.
Do not re-staff R1/R3-immunity/R5/4a/4b/4c/CT, and do
not re-run bridge69 check/axioms/t4 mutations or the
t8 finite check — done above, instantiate or supersede
in writing.
**H2 remains OPEN.**
Friction (swarm73): the 09:20 fold's "Lean OWED whole"
and 50/19 axiom expectation stayed quotable for ~23h
after the 17:26–17:30Z logs landed, and the φ split
log's missing EXIT invites reading START+sha as a
check; also brief said "HEAD clean" while untracked
swarm drafts coexist. Rules: a fold quoting owed/
expected re-greps drafts/ for newer EXIT lines before
writing; a Lean log without EXIT is quoted only as
unchecked/interrupted in the same sentence as its sha;
"clean" is always qualified tracked-vs-untracked.
Guessed: nothing; counts/shas/MemAvailable
author-measured this fold, all results quoted from
the named logs.
**As of 2026-12-20 ~09:20 PST** (prior fold, swarm72 4/10;
folds t4 emit + swarm71 artefacts landed since the
09:13 fold — t4 disposition prep 8/10, t8 promotion
generator skeleton 2/10, φ generator swarm71
addendum; supersedes the 09:13 fold where restated,
incl. its "bridge still 68 theorems / emit designed,
NOT executed" and "t4 emit slot" next-step lines).
**t4 EMIT LANDED 68→69, generator --check PASS,
serialized Lean OWED — emitted ≠ checked, no new
Lean RESULT, δ_class still unbounded everywhere,
GRH labels unchanged, estimate unchanged rejudge30
~81% unconditional / ~55% LTS-submittable
(judgement; unchecked emit pays no §5 up-clause),
H2 OPEN.**
t4 emit: `drafts/h2_stoll_cond2_bridge.lean` now
69 theorems (author recount), sha256 0bc6d5d3…279a,
generator `drafts/gen_cond2_bridge.py` sha256
b31c30b4…8395; exactly +1 theorem
`cond2_t4_im_eq_pi2Gamma`
((allCoeffs 1).map (combo sigmaCols4) =
[zero9, sigmaD0_4] ∧ sigmaD0_4 ≠ zero9, decide
+kernel) + zero9/sigmaCols4/sigmaD0_4 defs, not
the +5 quintet, no stoll_q_t4 export. Check log
`drafts/gen_cond2_t4_check_20261220.log`:
`RESULT check PASS … byte-identical
sha256=0bc6d5d3… t4(s=1,vacuous,d0Coords=[1])`
alongside the ten prior curves — generator
self-consistency only. **Lean owed whole:** no
serialized Lean/axioms/mutation log for the
69-theorem bytes on disk; the 68-theorem Lean
PASS/axioms (f9bfe6b5…, now superseded as current
pin, never quoted current) do not transfer to
new bytes; expected axioms 50 none / 19 propext
remain expectation, not result. Claim ceiling
unchanged: vacuity finite transcription pending
Lean, S1b n/a, S1a/S1c + Coleman labelled/owed,
quadpair verifier warning carried, kerDim=
threshold=1 slack 0 cond1 true certify 2/1
unconditional, zone3/closed_small_t slice only,
t4 not closed, no curve closed by this emit.
t4 disposition prep (`drafts/t4_disposition_prep.md`,
swarm71 8/10; prep only, main picks, nothing
recorded): (a)/(b)×(i)/(ii) priced ~25–55 to
65–130+ main-minutes; if recorded B1 is
B1-strong δ=0 S=[2,3,23,282809] certify-backed
unconditional, discharging neither S1a/S1c,
Coleman, nor B2a-rows (rows/pairing identification
survives vacuity — finite σ columns ≠ true
pairing); B2 decomposed B2a-ker/B2a-rows/
B2b-upper/B2b-exact/B3-bound, bare "B2" banned,
fielded B2b-upper at slack 0 needs kerPsiBound=0
stated (zero budget headroom). Its "emit designed
not landed" ceiling expired minutes after landing
— read pins from this fold, form itself still live.
t8 skeleton (`drafts/gen_t8_promotion.py` 650 lines
sha256 ec3e4637…c9a3, swarm71 2/10; author did
not run it): refuse-to-emit asserts + --finite-only
path only; without main-supplied step-3 label text
(L1/L3/S1a/S1b/S1c, B1/B2 disposition, fused-field
name/statement, build mechanism) it REFUSES by
design — no swarm agent fills a label. Counts
unchanged: Stage-1 exports 4, promotions/true-Ann
0, Coleman-closed 0, ceiling "both halves landed,
promotion owed"; skeleton ≠ promotion artefact.
φ generator (`drafts/gen_phi_bridge.py` 1693 lines
sha256 5d2bbc60…df7, swarm71 addendum):
check_emitted_text now re-derives row_ok count/
index set/cheap-first order/literal identity/
simp-list completeness/no-decide-in-rows_ok from
emitted text alone; py_compile only, generator
and Lean not run by author, bridge still
9d857cb2… monolith, zero checked bytes, φ
+0.5/+0.5 clause unpaid — first test is main emit
(false refuse would be loud/named/out-untouched).
MemAvailable 223,800 kB (~219MiB) at this fold —
ALL gates FAIL incl nominal 300Mi Lean; no launch
licence from this fold, re-read at launch minute,
gate not lowered, variant B not in force without
Jason pick.
**Next:** serialized Lean main-only for 69-theorem
bridge (check + axioms + binding mutations) at
first mem-gate minute — until then quote t4 only
as emitted/check-PASS/Lean-owed; main t4 B1×B2
disposition pick (batch with S1 label sitting);
Jason four picks (09:07 fold, no pick yet);
t8 main label text → promotion step 4; R2 Slot V
t16 gated run; φ emit→serialized check behind
mem gate; t9 paircheck at first ≥2GiB minute;
C1/C2 field designs; cond2 t15 fork (Jason) → t18.
Do not re-staff R1/R3-immunity/R5/4a/4b/4c/CT, and
do not re-design B2a/B2b/B3/t4-emit — instantiate
or supersede in writing.
**H2 remains OPEN.**
Friction (swarm72): three swarm71 artefacts each
carried a ceiling that expired or invites upgrade
within minutes — disposition prep's "emit designed
not landed" (landed ~4 min later), t8 skeleton
looking like a promotion generator (refuses
without main labels), φ addendum looking like
split progress (py_compile only, zero checked
bytes); and --check PASS beside a fresh 69 count
invites "bridge checked" quoting. Rules: every
prep/skeleton sheet stamps its ceiling with the
artefact state it assumes and a fold re-checks
drafts/ mtimes + theorem count + sha before
quoting it; emit/check/Lean/axioms/mutations are
five separate verbs, never collapsed; a generator
that refuses by design is quoted with its refusal
condition in the same sentence. Guessed: nothing;
counts/shas/MemAvailable author-measured this
fold, all mathematics quoted from the sheets/log.
**As of 2026-12-20 ~09:13 PST** (prior fold, swarm71 4/10;
folds swarm70 1/10–5/10 only — B2a/B2b/B3 designs,
immunity-4b supersession banner, t4 emit design, t8
promotion audit prep; supersedes the 09:07 fold below
where restated, incl. its "B2a field design" / "t4
vacuity emit design" next-steps and LTS "B2a no field
type yet" line). **Designs/prep/banner only: no new
RESULT, no field discharged, no Lean/CAS run, δ_class
still unbounded everywhere, GRH labels unchanged,
estimate unchanged rejudge30 ~81% unconditional /
~55% LTS-submittable (judgement, scored/ranges in
09:07 fold; design landings pay no §5 up-clause),
H2 OPEN.**
Theory-field designs now complete for B1+B2a+B2b+B3
(C1/C2 still blockers, undesigned here):
B2a (`drafts/b2a_field_design.md`, swarm70 1/10):
exported rows = true local conditions, two strengths
never conflated — B2a-ker (kernel exactness; rank-bound
route) vs B2a-rows (row/pairing identification; σ/Stoll
route, S1a rests on it; ker does not imply rows) — and
three separate sub-fields soundness / completeness at
exported primes / completeness at omitted primes
(C13 [269] is the omitted-prime field, adjudicated not
discharged until 269-justification or S-enlargement
lands). Discharged at no curve, no Lean instance;
iso-scoped soundness debt C19 (1 row, kerDimUpper 7 vs
threshold 16), t16 (2 rows, 5 vs 13), t17 (2 rows, 7 vs
14) — quote kerDimUpper, never bare kerDim, there;
certify at C7/t6/t8/t4/t5 does not discharge B2a-rows;
finite ker checks, verifier PASS, Gram calibration,
isotropy counts discharge nothing. Every B2a mention
names strength/curve/S/isoCount/sub-fields in-sentence.
B2b/B3 (`drafts/b2b_b3_field_design.md`, swarm70 2/10):
B2b-upper (selmerDim ≤ fakeDimUpper + kerPsiBound; the
rank-route form δ_class ≤ B discharges) vs B2b-exact
(selmerDim = fakeDim + kerPsiDim; exact consumers
only), B3-bound (rank ≤ selmerBound) vs B3-exact-seq
(rank + torsionDim ≤ selmerDim, torsionDim a named
parameter, expected 0 by N3, never silently dropped).
B2b-exact discharged at kerPsiDim = 0 unconditional
modulo B1/B2a: C7, t6, t8 (+ t4/t5 certify-backed);
B2b-upper discharged at no GRH curve (kerPsiDim =
δ_class modulo B1/B2a, budgets B t9/t12 = 2 tightest);
B3 OPEN at every curve incl C7, labelled permanently
on current knowledge (no genus≥2 Jacobian/rank/descent
API in Mathlib at pin), never decide-filled (C7 1 ≤ 1
is arithmetic, not descent). δ_class budget is shared
B1-weak/B2b-upper, stated once per leaf, never spent
twice. C7 calibration measures shapes/decides only —
nonzero-kerPsi, iso, GRH paths unexercised there.
Immunity banner (`drafts/immunity_4b_c13_profile.md`,
swarm70 3/10): sheet now carries SUPERSEDED banner at
its headline — "4b alive / kill test passes" withdrawn,
canonical sentence immunity ⟺ δ_class = 0 modulo
B1/B2a (4a/4b dead, ψ = 0 by reciprocity + square
identity); dim P = s and proj(P) = im σ_c are forced,
distinguish nothing, h slot / consumer rollout must not
be staffed; body retained as F₂-arithmetic/[269]
bookkeeping record only, old h-status friction rule
likewise superseded.
t4 (`drafts/t4_bridge_emit_design.md`, swarm70 4/10):
emit designed, NOT executed — generator/bridge
untouched, bridge still 68 theorems, sha f9bfe6b5…
re-verified, canonical --check byte-identical, t4
--t4-selmer gates=PASS emitted=nothing. Shape fixed
68→69: exactly one theorem cond2_t4_im_eq_pi2Gamma
(+ zero9/sigmaCols4/sigmaD0_4 defs), not the +5 C7
quintet (redundant at s=1; +4 uniformity is a separate
main decision, never bundled silently, t4 never quoted
as having the quintet); no stoll_q_t4 export exists or
is to be created. Frozen: kerDim=threshold=1, slack 0,
cond1 true, kerSigmaDim 0, isoUsed=depUsed=0, certify
2/1 unconditional, quadpair verifier warning carried.
Slot sequence sheeted: preflight pins → byte-identical
regression without t4 → emit 69, diff confined to
allowed list → two-stage refusals (pin binds, then
mathematics gates bind) → serialized Lean main-only
(expected axioms 50 none / 19 propext, expectation not
result) → docs fold same turn. Claim ceiling: vacuity
Lean-transcribed, S1b n/a, S1a/S1c + Coleman labelled,
zone3/closed_small_t slice only, t4 not closed.
t8 (`drafts/t8_promotion_audit_prep.md`, swarm70 5/10):
audit prep only, steps 3–5 not started, no promotion
artefact on disk; counts unchanged Stage-1 exports 4
(C7/C13/C19/t8), promotions/true-Ann 0, Coleman-closed
0, ceiling "both halves landed, promotion owed".
All §1 pins re-hashed today, no drift vs next_exec
(bridge f9bfe6b5…, 68 theorems re-counted; dd0514a3…/
f2709ae3… stale, never quoted). Basis-factor/pivot
checklist recomputed: factor applied once to log row
only, never re-apply; pivot D0[13]=44465 unit mod 3^10,
kernel RREF 13 rows (kernel_dim 13 ≠ Selmer kerDim 3),
named row alpha_full=[1,0,…,0,19980] mod 3^10 shadow
only, length-14 row load-bearing. P0 gate field
specified: discharged on α₀-unit disjunct at t8
(alpha0_hol_mod3=1, unique pass row, gate disks
known_y0_W1/W-1, c₁=±1 sign pins), c_e Newton polygon
not computed/not needed on this disjunct, j0 not used
and insufficient alone; P0 pass alone is not promotion.
Hand-off: main-supplied label text + B1/B2 disposition,
then step-4 generation; no swarm agent fills a label.
MemAvailable 271,640 kB (~265MiB) at this fold — ALL
gates FAIL incl nominal 300Mi Lean; no launch licence
from this fold, re-read at launch minute, gate not
lowered, variant B not in force without Jason pick.
**Next:** Jason four picks (09:07 fold, no pick yet);
t4 emit slot + t8 promotion/W1 (main picks pairing/
order, mem-gated serialized Lean); R2 Slot V t16 gated
run; φ emit→serialized check behind mem gate; t9
paircheck at first ≥2GiB minute; C1/C2 field designs
(B-designs done); cond2 t15 fork (Jason) → t18.
Do not re-staff R1/R3-immunity/R5/4a/4b/4c/CT, and do
not re-design B2a/B2b/B3/t4-emit — instantiate or
supersede in writing.
**H2 remains OPEN.**
Friction (swarm71): swarm70's five sheets landed
09:06–09:10 PST while STATUS top (09:07 fold) still
listed B2a design and t4 emit design as owed next
steps — same fold-in lag as the 09:07 friction entry,
now one swarm later and in the Next line rather than
the estimate; a reader staffing from STATUS in the gap
would re-commission finished designs. Rule: a fold's
Next line names design items with their sheet-or-owed
status as of the fold minute and is re-checked against
drafts/ mtimes before the fold is written (ls -lt
drafts is the cheap check — it would have caught all
five); "design owed" is a claim with an expiry of one
swarm. Guessed: nothing measured here beyond
MemAvailable; all counts/shas/prices quoted from the
five sheets, not re-derived.
**As of 2026-12-20 ~09:07 PST** (top fold, swarm70 7/10;
folds swarm69 1/10–5/10 + swarm69 status sheet
`drafts/status_2217.md` (08:59) + rejudge30
(swarm68 1/10) + swarm68 Jason-decisions/cond2-queue/
W1-prep2 as folded there — no other swarm70 piece
folded here; supersedes the 08:56 fold below where
restated, incl. its estimate and rejudge30-owed line).
**Estimate DOWN: rejudge30 ~81% unconditional
(72–87, scored 81.25) / ~55% LTS-submittable
(46–60, scored 55.0), judgement
(`drafts/estimate_rejudge30_20261220.md`); no new
RESULT, δ_class still unbounded everywhere, GRH
labels unchanged, H2 OPEN.** Breakdown from
rejudge29 scored 82.5/55.75: R1 killed all prongs
−0.5/−0.25 at its pre-registered price (one route
dying three ways, charges do not stack); immunity
⟺ δ_class = 0 modulo B1/B2a −0.75/−0.5 (unpriced
escape repriced — this answers the 08:56 fold's open
question: immunity's death was NOT priced in
rejudge29, whose +~0.5 immunity-discharge clause is
deleted and collected into δ_class = 0 at any curve
+~0.75; 4b h-datum clean +0, CT/ρ as σ evidence +0
permanently); prep +0/0. Range tops 88→87/61→60,
lows 74→72/48→46; scored ledger vs rejudge12 now
−1.25/0.0. Quote only as rejudge30 81/55 judgement
with scored/ranges; 82/56 only as superseded
pre-R1-kill/pre-immunity-death ceiling, never current.
Coupling is the loss: rank leaf needs δ_class^hi ≤ B
(B = 2 at t9/t12, zero headroom), σ/Stoll leaf needs
δ_class = 0 and strictly dominates — 0 < δ_class^hi
≤ B closes rank leaves while every σ row stays
GRH-conditional; no labelled-immunity middle state,
a `SigmaImmunity`-style field is δ_class = 0 under a
weaker name; GS shave short of 0 de-conditions no σ
row, any GS bound conditional on unproved 2-tower
finiteness in the same sentence. Caps in binding
order: (1) δ unbounded, Route A+R1+immunity dead —
forbids return to 82 until a §5 up-clause pays
(R2 coord-0 witness +~0.5, δ_class = 0 +~0.75,
φ checked +0.5/+0.5, t8 promotion +0.25/+0.25,
t15 resolved +~0.5, B1/B2/C1/C2 any one, t9 D1
+~2–3; deleted R1-refund/immunity/h/CT clauses do
not re-arm under new names); (2) φ unchecked;
(3) t9 rescue; (4) cond2 rollout + t15 fork;
(5) cond1 hazard t16/t17 iso; (6) theory+Coleman+
LTS packaging, caps LTS hardest, B1/B2a failure
restates σ, never reopens immunity.
**δ queue now R2 + R4 + R6 only:** R5 delivered its
expected kills (swarm69 5/10,
`drafts/r5_rederivation_kills.md`): all six
re-derivation candidates killed on paper — enlarge/
change S (gain e ≤ m, margin e − k, e unproved =
(★) witness), S-tower/splitting GS (Def ≤ t + |T|,
monotone worse), φ-dual small primes (GRH Bach cap
circular, unconditional Minkowski cap 10^9.8–10^28.3),
unramified-quadratic enumeration (missing subspace
codim exactly δ_class), subfield/norm (n odd ⇒
2-part splits, relative part uncontrolled), genus/
Minkowski/analytic h_K (quotient not Cl[2];
h_K < 2^{B+1} ≤ 1024 vs √|d_K| ≥ 10^15.3). No slot,
no Jason ask; revival only on the sheet's §8
one-page derivation (cited theorem, constants
evaluated here, net margin ≥ s or δ_class^hi ≤ B,
hypotheses in claim sentence) — briefs cite §0 table
+ named revival criterion, disambiguate R5 at first
use. Surviving: R2 Slot V coord-0 contingency
(ker V unexpectedly large, no datum suggests it),
R4 certify Jason-gated behind measured cliff,
R6 labelled GRH fallback Jason decision.
**Jason decisions brief landed, NO decision taken,
nothing authorised** (`drafts/jason_decisions_brief.md`,
swarm68 9/10; defaults are recommendations, never
quote as picks): (1) certify default ask R4b t9
diag cap600 stage-evidence only if stage-print
discipline differs from the expired run, stated in
launch card; hold R4d t10 quotient cap900 pending
R4b report + waiver; standing default R4a
do-nothing cost 0, timeout never auto-escalates.
(2) R6 defer pick to just before any R3 spend, hold
R3. (3) t15 default B+C worst-reps diag N=6200
cap1800, export discarded/no claim, + C1 audit;
N ceiling for abandoning t15 halving owed before B
returns. (4) mem gate default B+D ≥1024MiB +
SwapFree ≥512MiB at launch minute + platform ask;
gate unchanged until Jason picks. Reply form e.g.
`1:R4b 2:defer 3:B+C 4:B+D`.
**Planning sheets, no RESULT:** cond2 queue t15–t18
(swarm68 8/10): open exactly t15/t16/t17/t18, GRH
Stage-1 not true-Ann, caps frozen 1800, each curve
own worst-reps subset diag (claims nothing), t18
leapfrogs iso-gated t16/t17. W1 prep2 (swarm68 7/10):
W1 not landed, pins no drift, 10→8 fields when
done, closes no curve, no bump.
Coleman (swarm69 1/10,
`drafts/coleman_assembly_next.md`): Stage-1 exports
4 (C7/C13/C19/t8), promotions/true-Ann 0, curves
closed 0. Single next step t8 promotion, P₀ gate
first (α₀-unit or c_e Newton polygon on the named
row, never j0, dimension counting never a gate),
then exact lift (c ≡ 19980 mod 3^10 shadow, never
quoted exact), S1a/b/c + B1/B2/C1/C2 labels,
single-row fused cert, serialized Lean main-only;
no second promotion shape before t8 lands or exits
as logged shape defect; stale bridge pin dd0514a3…
superseded by f2709ae3… (LTS sheet: current bridge
f9bfe6b5… header-only, both older pins stale).
t9 (swarm69 2/10, `drafts/t9_repair_next.md`):
cond1=0 defect stands whole (s=4=kerDim, threshold
6, slack 2, kerSigmaDim=1, GRH, verifier PASS);
gate artefacts all still absent, sixth sheet over
zero artefacts — next artefact must be paircheck
log RESULT or driver sha, seventh design sheet is
the process defect. Route 0 paircheck cap300s,
MemAvailable ≥2 GiB, first minute gate met; PASS
licenses Gate 2 only, never unblocks halving;
search/driver spend only after PASS; exhaustion
never nonexistence/r=2; off-target never cond1
repair.
S1/bridge (swarm69 3/10,
`drafts/s1_bridge_wiring_next.md`): state correction
— t4 cond2 vacuity screen already done and passed
swarm13 (v3 kerDim=1 threshold=1 cond1=1
certifyResult=1, unconditional), later "screen owed"
sheets stale; remaining is bridge fold-in only,
generator hard-refuses selmer-only vacuity emit
(design owed, never hand-add t4; 68→69 theorems
when landed). BridgeInputs still 10 fields, W1
next/cheapest (10→8), then W2–W8 per sheet; field
deleted only in the checked edit supplying its
replacement; S1a/b/c labels discharge from no
wiring step.
LTS (swarm69 4/10, `drafts/lts_packaging_next2.md`):
no theory field discharged; finite layer quotable
(68 theorems, gate1 closed both halves, C7 verifier
ok=1 + mutations EXIT:1); blockers exactly
B1/B2a/B2b/B3 + Coleman C1/C2, theory not packaging;
B1 designed uninstantiated (weak vs strong named
with curve/S/budget vs slack B in-sentence), B2a no
field type yet; immunity-as-B1-discharge struck;
φ emitted not checked, zero checked bytes. Next
packaging work: B1-design treatment per remaining
field before any leaf freezes.
MemAvailable 290,496 kB (~284MiB) at this fold —
ALL gates FAIL incl nominal 300Mi Lean, far below
2.5GiB GS / 2GiB φ / 2GiB t9 paircheck; no launch
licence from this fold, re-read at launch minute,
gate not lowered, variant B not in force without
Jason pick.
**Next:** Jason four picks (above); R2 Slot V t16
gated run; φ emit→serialized check behind mem gate;
t8 promotion + W1 (main picks pairing/order);
t9 paircheck at first ≥2GiB minute; t4 vacuity emit
design; B2a field design; cond2 t15 fork (Jason) →
t18. Do not re-staff R1/R3-immunity/R5/4a/4b/4c/CT.
**H2 remains OPEN.**
Friction (swarm70): rejudge30 + decisions brief +
five swarm69 sheets landed while STATUS top still
quoted 82/56 with "rejudge30 owed" — fold-in lag
again, and the stale number was a ceiling the new
sheet forbids quoting, so any status copied from
STATUS in the gap overstated by construction; R5's
kills also postdated plan.md's R2+R4+R5+R6 queue
line by ~6 minutes. Rules: a fold that knows a
rejudge is in flight stamps the old estimate
"ceiling, superseded in-swarm, do not quote" in the
top fold itself (08:56 fold did this in body, not
headline — headline is what gets copied); queue
lines name the sheet/date they were ranked from so
a same-day kill sheet visibly supersedes them;
defaults in a decisions brief are quoted only with
"no pick yet" attached. Guessed: nothing measured
here; 81/55 and all ± prices are rejudge30
judgement, quoted not re-derived.
**Prior fold 2026-12-20 ~08:56 PST** (swarm68 3/10;
folds swarm66 immunity scoping (5/10) + swarm67
immunity 4a (1/10), 4b (2/10), 4c (3/10) only — no
other swarm67/68 piece folded here; supersedes the
08:44 fold below where restated, incl. R3 immunity
as a live next step / front-of-queue δ route).
**Immunity DEAD as a weakening of δ_class = 0 —
4a, 4b and 4c all killed on paper; immunity ⟺
δ_class = 0 modulo B1/B2a (ψ = 0 by reciprocity +
square identity). δ_class still unbounded
everywhere, GRH labels unchanged, no new RESULT,
H2 OPEN.** Estimate carried from below, not
rejudged here: rejudge29 ~82% unconditional / ~56%
LTS-submittable (judgement, priced before the R1
kills, R1-fail −~0.5 clause triggered unscored);
rejudge30 still owed and must state whether
immunity's death was priced in rejudge29 — no
assumed charge is stacked by this fold.
Scoping (`drafts/immunity_scoping.md`, swarm66
5/10; paper only): consumers were exactly the six
GRH-labelled cond2 prod rows C13, C19, t10, t11,
t12, t14; t9 immunity-impossible (cond1 already
fails, kerSigmaDim = 1 — repair route only, never
an immunity slot), t15–t18 premature (no Y yet),
C7/t5/t6/t8 need none. Its headline "immunity is a
real weakening of δ = 0" is **superseded** by 4a
below; its §6.5 branch is the one that fired:
immunity joins GS/certify as priced-but-dead, not
to be re-scoped every swarm. δ_class ≤ B (rank
leaf) still implies nothing about σ, in both
directions.
4a (`drafts/immunity_4a_audit.md`, swarm67 1/10;
paper audit, light F₂ rank reads of existing
exports only): **dead as stated, stronger than
"dual needs Cl_S data".** Under the assumptions
immunity itself needs (Sel_c ↪ Sel_true, σ_true
restricting to σ_c, δ_unit^hi = 0, exported S/M,
B2a rows = local conditions), Poitou–Tate /
reciprocity + the square-matrix dimension identity
force ψ = 0, q = dim ker ψ = dim Cl_S(K)[2] =
δ_class, and σ(Q) ⊆ im σ_c: every missing
direction has a computed profile, so q > 0 ⇒
w − c ∈ ker σ_true ∖ ⟨d0⟩ ⇒ (I1) fails, and (I2)
cannot rescue it. No finite check on exported data
proves q = 0 without proving δ_class = 0; the dual
is already exported (`leftKernelBasis`, dim s,
spanned by computed profiles, ψ^∨ = 0 on it).
K1 dimension identity passes on record: C13
ambient/local 45×45 rank 43, s = 2, norm rows 7,
local rows 38; C19 52×52 rank 46, s = 6
(kerDimUpper = 7, isoUsed = 1 — quote honest),
norm rows 8, local rows 44; left-kernel dim =
kerDim both. Ceilings whole, same sentence: the
argument is conditional on B1/B2a identifications
(betaSpan_v = L_v, rows = annihilator, quotient-
dual iso, Sel_c ↪ Sel_true) and, at C13, the [269]
omission (conclusion about exported S/M; restoring
[269] reapplies §3 to the restored problem), and
iso rows at C19/t16/t17 — **each break also kills
4a as stated** (dual unidentified / immunity to be
restated), and repairing any of them reapplies the
kill; δ_unit > 0 would downgrade to "unproved and
dual unknown", still not staffable. Enlarging S to
kill Cl_S[2] and 4d explicit Cl_S[2] representatives
are certify in different clothes (Jason-gated caps,
expiries stand), never an immunity route. K2
(loc_v(kernel basis) ∈ L_v) is pre-existing B1/B2a
debt for any cond1/cond2 consumption, either
reading closes 4a — do not budget it as an immunity
prototype. A Lean `SigmaImmunity`-style field stays
legitimate only documented at δ_class = 0 strength,
never priced cheaper than certify/GRH discharge.
Canonical quote henceforth: "immunity ⟺ δ_class =
0 modulo B1/B2a (4a/4b dead, ψ = 0 by reciprocity +
square identity)", never an available weakening.
4b (`drafts/immunity_4b_c13_profile.md`, swarm67
2/10; paper/F₂ on exports, no CAS run): at C13
dim P = 2 = s, proj(P) = im σ_c exactly, neither
forbidden coset hit, dim Im δ₂ = 12 — **and this
pass is forced**: by 4a §3 dim P = s automatically
and P is exactly the computed profiles, so the
reading is generic whether q = 0 or q = δ_class >
0 and distinguishes nothing; dim P > s could only
diagnose export/B2a defect. The sheet's headline
"4b alive and re-scoped" is **superseded** by the
later 4a audit (16:54Z vs 16:50Z); do not staff the
C13 profile prototype, per-curve P construction,
projection or forbidden-coset check (4a: no K3,
no-information — it re-measures the left kernel the
verifier already checks). Its two gaps stand as
ceilings, not as a live queue: (I1) is not a profile
statement (ker-of-profile is exactly the invisible
obstruction; scoping §4b wording corrected), and
the [269] ε-direction datum h (dim P′ ∈ {2, 3},
h ∉/∈ colspan(locᵀ)) is uncomputed — post-4a the
h slot as scoped is **not an immunity experiment**
and no h reading revives a weakening; if h is ever
computed it is [269]/B2a completeness accounting
under that label only. No consumer-curve 4b slot
(t10/t11/t12/t14/C19) in any case.
4c (`drafts/immunity_4c_cassels_tate.md`, swarm67
3/10; literature/paper only): **killed in both
directions** — no literature lemma links
Cassels–Tate to σ and none assembles from the
standard package; CT data granted free on Sel_true
still does not determine (I1)/(I2). Three kills,
any one sufficient: wrong quotient (CT on
Sha(J)[2]/div, global sum, Y absent from every
formula, v = 2 term not intrinsic); countermodels
with identical CT/rank/Sha accounting realising
(I1) failing, (I2) failing, and immune; circularity
(CT on Sel_true needs the missing representatives =
4d) and vacuity (CT on Sel_c identically zero at
C13/t10, s = 2, d0 radical — a forced zero is never
a satisfied constraint). Remove 4c permanently: no
CT slot, no CT matrix, ρ/parity never quoted as σ
evidence; CT keeps only its separate priced role
(rank/Sha target after a true Selmer basis exists,
`drafts/cassels_tate_target.md` gates). Revival
only on a cited theorem with σ/Y as a constrained
term — by the countermodels that means input beyond
CT axioms, i.e. reclassification under a dead
mechanism. Cross-supersessions explicit: 4c's
"immunity lives in 4a/4b" and 4a §5's "remaining
route §4c" each left the other alive in parallel;
both lines are dead as of this fold.
**Next:** R3 immunity is **removed from the δ
queue** — do not re-staff 4a/4b/4c, 4d-as-immunity,
the h-as-immunity slot, or per-curve profile checks.
σ de-conditioning now needs exactly δ_class = 0
total (Jason-gated certify, no silent cap extension,
or a new strength-0 class bound), the GRH-labelled
ship decision, or statement-changing routes that
are not immunity (4e enlarge Γ / Coleman / t9
repair, separate budgets). Remaining δ effort:
R2 Slot V coord-0 contingency as previously scoped
(rank/(★) accounting, not σ immunity) + R4 certify
pricing (Jason-gated); rejudge30 (R1-fail clause +
immunity-pricing statement); φ split emit +
serialized check behind its mem gate; t15 fork
still Jason decision. **H2 remains OPEN.**
Friction (swarm68): the three kill sheets landed
in parallel, each correctly killing its own
mechanism while leaving a sibling alive in prose,
and 4b's clean dim P = s pass was a forced
consequence of the square identity every export
already satisfies — quoting any sheet alone
("4b alive", "CT remains", scoping's "real
weakening") would resurrect a dead route. Rules:
before staffing any duality/profile mechanism,
write the dimension identity first (rows vs ambient,
left kernel vs ker) and replace any kill test whose
pass reading existing verifier checks already force;
a fold of parallel kill sheets names every
cross-supersession with timestamps; immunity is
quoted only in the canonical δ_class = 0-strength
sentence above; "pairing constraints" claims must
specify modified-local-condition-at-2 duality or
are recorded 4c-dead. Paper kill ≠ δ_class > B ≠
RESULT, in both directions — δ_class could still
be 0; what died is every cheaper way of knowing.
**Prior fold 2026-12-20 ~08:44 PST** (swarm67 7/10;
folds swarm66 R1 literature kills (2/10, 3/10, 4/10) +
rejudge29 (1/10) only — swarm66 immunity scoping,
t16 Slot V card, φ split audit not folded here;
supersedes the 08:33 fold below where restated,
incl. its estimate and its "Route B C13 literature"
next-step).
**R1 literature pack DEAD on paper at all three
items — no C13 c ≥ 2, no finiteness threshold, no
2-part proof-mode software; rejudge29 ~82%
unconditional / ~56% LTS-submittable (judgement,
priced BEFORE the R1 kills — its pre-registered
R1-fail −~0.5 clause is triggered unscored,
rejudge30 owed); δ_class still unbounded
everywhere, GRH labels unchanged, no new RESULT,
H2 OPEN.**
R1.1 C13 relation shave (`drafts/c13_shafarevich_c2_lit.md`,
swarm66 2/10; literature only, no CAS/Lean): **no
literature theorem proves c ≥ 2 at C13, and none
proves c ≥ 1 either** — exact Shafarevich bound
r − d ≤ 13, no harvestable correction term. c ≥ 2
is in content Minkowski rank λ ≥ 2 (≥2-dim
universal-norm subspace of the 13-dim unit space),
no cited mechanism at this field, heuristics
predict λ = 0 / bound sharp. Both tempting false
sources fail the guards: G_S formulas (local terms)
bound Def(G_S), S ≠ ∅, where d(G_S) ≠ d(Cl[2]) —
group substitution, not refinement; Hajir–Maire
splitting G_S^T gives r − d ≤ r₁+r₂−1+δ+|T|,
splitting **adds** |T|, run backwards shaves
nothing. Pre-registered kill binding: c = 1
(r − d ≤ 12) is a **kill, not half a shave** —
d = 9 survives GS (81 < 84; GS bound itself
conditional on unproved 2-tower finiteness, same
sentence), does not stack with Route A (s = 0 a
priori every t), never progress toward δ_class ≤ 8;
same kill for c ≥ 2 only for G_S/G_S^T/wild/narrow/
odd-p/ζ_p ∉ K. Ceilings whole: absence of a cited
mechanism, **not** a proof c < 2, λ < 2, or
δ_class > B; revive only on research-grade input
(cited λ ≥ 2 theorem for a class containing C13,
structural tower identification, or two independent
universal norms), none on record. Remove "c ≥ 2
literature check" from open items permanently
(second Route B literature slot consumed, swarm54
+ this); no other field reopens (c-alone λ ≥ 4…16
stays dead). C13 δ_class rests on Jason-gated
certify, immunity, coord-0 Slot V contingency, or
a new method.
R1.2 finiteness thresholds
(`drafts/finiteness_thresholds_odlyzko.md`,
swarm66 3/10; per-field table, all 11 GRH fields,
citable version of the swarm54 kill — do not
re-staff): **kill at every field, GRH version
kills too.** Best unconditional Odlyzko–Poitou
threshold ≈23.0–23.7 vs root discriminants
63.48–171.25 (factor 2.67–7.45 too small); even
GRH-conditional ≈46.7–49.1 is below every rd_K
(factor 1.29–3.67), so GRH-Odlyzko is circular
**and** numerically insufficient. No root-disc
argument de-conditions GS anywhere: every GS
δ_class number keeps "conditional on 2-tower
finiteness (unproved)" in the same sentence,
permanent on current knowledge. Ceiling whole:
finiteness alone would close nothing anyway
(d_GS > B at all 11, shave needed 1–7, Route A
dead, no landed shave exists for it to
de-condition); reopen only on a cited α(τ) > rd_K
theorem (≥2.67× constant improvement at t9, the
easiest field) or a structural finiteness proof
for these fields — for rd_K > 92.4 only the
structural form is even possible (Martinet).
R1.3 Hecke/KASH proof mode
(`drafts/hecke_kash_proofmode.md`, swarm66 4/10;
paper/cited check, no install, no run): **cited
"no" for a 2-part shortcut; "yes, Minkowski-priced"
for full proof mode — do not install either for
this purpose.** Hecke `class_group(O; GRH=false)`
and KASH `OrderClassGroup(O)` are genuinely
unconditional for the **whole** class group, but
neither documents a 2-part-only / Cl[2]-only proof
entry point; mechanism is the same generation
check PARI certify dies on, at the unconditional
Minkowski bound vs Bach/GRH `12·(log|d_K|)²`
(t9: Minkowski ≈10^9.8 vs Bach ≈6·10⁴) — same
cliff, worse constant, no stage evidence. julia/
kash/sage/magma all absent; KASH closed-source,
unmaintained (2005 binaries/2008 site/20 s webkash),
kill outright, do not propose to Jason; Hecke
install only if justified by another payoff
(Coleman/OSCAR), proof mode then a calibration
by-catch. Ceiling whole: a hypothetical full
proof-mode success would give δ_class = 0 ≤ B
(rank-bound leaf only, provisional B1/B2a; σ still
needs δ = 0 total or immunity) — the kill is
cost/availability, not correctness; optional
un-staffed paper follow-up only: read Hecke
`ray_class_group(n_quo=2)` source for undocumented
mod-2 saturation, expected kill.
Estimate29 (`drafts/estimate_rejudge29_20261220.md`,
swarm66 1/10; judgement, not a result): **~82%
unconditional (74–88%, scored ~82.5) / ~56%
LTS-submittable (48–61%, scored ~55.75)**,
−0.75/−0.5 scored on rejudge28 (~83%/~56%),
superseding it below. Breakdown: Route A death
confirmed, no paying replacement −0.5/−0.25
(rejudge28 pre-registered clause at par); death
stronger than priced (every t, t16 (1,1)/t15 (0,2)
upside extinguished) −0.25/−0.25; alternatives
ranked +0/0 (menu contains downside, not a
mechanism); φ split edit landed unrun +0/0 (zero
checked bytes, credit arms on check log not diff).
Low ends 76→74 / 50→48, top unmoved; scored ledger
vs rejudge12 baseline now +0.0/+0.75.
**Ceiling whole: estimate29 priced R1 as live**
(R1 c ≥ 2 success +~0.5 refund clause; R1 arithmetic
fails c < 2 **−~0.5** down-clause) — the R1.1 kill
above is that down-clause triggered, and R1.2/R1.3
close the rest of the pack it ranked first, so
~82%/~56% must not be quoted as post-R1 settled;
rejudge30 scoring the triggered clause is owed
(single charge, overlapping down-clauses never
stack — whether finiteness/Hecke kills add beyond
the R1.1 −~0.5 is rejudge30's call, not this fold's).
Caps unchanged in kind: δ_class unbounded
everywhere (sole GRH defect, front of queue now
R2 contingency + R3 immunity + Jason-gated R4
certify, R6 labelled fallback), φ unchecked, t9
rescue, cond2/t15 fork (Jason decision), cond1
hazard t16/t17, theory/Coleman/LTS B1/B2/C1/C2.
**Next:** rejudge30 (R1-fail clause); δ effort to
R2 Slot V coord-0 contingency / R3 immunity /
R4 certify pricing (Jason-gated, no silent cap
extension) — **do not re-staff R1** in any of its
three forms; φ split emit + serialized check
behind its mem gate; t15 fork still Jason
decision. **H2 remains OPEN.**
Friction (swarm67): the estimate and the kills it
priced as live upside landed in the same swarm,
in parallel — a fold quoting either alone would
misstate the other (83/56 ceiling defended, or
82/56 quoted post-R1). Rules: a fold names which
same-swarm pieces it includes and which triggered
pre-registered clauses remain unscored; a
literature kill on record is cited, never
re-staffed (grep drafts/ first — finiteness was
staffed ≥3 times, Route B twice); every c/λ claim
names group (G_∅ vs G_S/G_S^T), p, S, T, ζ_p
hypotheses in the same sentence, and external-
software claims cite the API signature + bound,
never feature-list prose. Paper kill ≠ δ_class > B
≠ RESULT, in both directions.
**Prior fold 2026-12-20 ~08:33 PST** (swarm65 5/10;
swarm64 completion fold — adjudication, estimate28,
φ incomplete, gates; supersedes swarm64 fold below
where restated, incl. its carried estimate and its
sign-flag-only ceiling).
**GS sign adjudication: Route A dead a priori at
every t (paper, not a CAS RESULT); estimate28
~83% unconditional / ~56% LTS-submittable
(judgement, pre-adjudication scoring — see below);
GS zero-`nfhilbert` writer bytes landed UNRUN with
old sign semantics still encoded; φ redesign only,
implementation incomplete, zero checked/submittable
bytes; memory gate relapsed (GS gate FAIL at last
snapshot) — δ_class still unbounded everywhere,
GRH labels unchanged, H2 OPEN.**
Adjudication (`drafts/gs_sign_adjudication.md`,
swarm64 1/10; paper only, no Lean/CAS run):
stronger than redesign §6 — conditions (i) square
ideal + (iii) coord(α)=u0 are inconsistent at
**every** t, not only t odd: pairing (α,−1) forces
α>0, pairing (α,a_t) (P2=(a_t), N(a_t)=(−1)^t·2,
sign(a_t)=(−1)^t) forces α<0 at t odd and is
impossible at t even; every unramified quadratic
in this family has α>0 and coord_{P2}(α)=0.
Ceilings whole: G2 membership is predetermined
unsolvable, the α<0 "narrow datum" branch is
vacuous (also Cl⁺=Cl at r1=1 — no separate narrow
shave exists), sign condition (ii) was correctly
specified and no sign flip rescues anything, and
a future "solvable" or `reason=sign` outcome is a
**defect signal** (coord/gram/unit identification),
never a narrow result or near-miss. Route A
s=0 a priori at C7/C13/C19 and t6/t8/t9–t18
(t15 (0,2) and t16 (1,1) staffing die with it);
(★) itself is **not** disproved — a true coord-0 α
would certify it, but exhibiting one is the
δ_class problem itself, not in the computed unit
span. Remaining δ routes: Route B relation shave
(C13 c≥2 literature only field paying alone; C19
c≥4 recorded dead), Jason-gated certify, immunity,
or a new method; GS conditional bounds (C13 d≤9 /
C19 d≤10, each one over budget) stand only
conditional on unproved 2-tower finiteness, same
sentence. Slot V still owed per field for S-unit
identification (δ_unit=0 summation untouched),
with coord-0 ker V contingency pre-registered
({α∈ker V: coord(α)=0, nontrivial} + Legendre
sweep), not the u0 coset. Main options, exact:
(a) accept + re-queue (recommended; kill Route A
GS slots, delete narrow language, G2-solvable/
sign<0 = defect-stop); (b) run redesigned script
once as calibration/defect-audit only, forced
outcome pre-registered, scored never as a δ slot;
(c) dispute a premise via the cheap in-script
asserts (norm/idealval/sign ladder/coord(−3)=w0).
No slot is spent rediscovering shave=0.
GS writer (`drafts/c13_slot_gs.gp`, swarm64 2/10,
sha256 `668b5823…d58`; written, **UNRUN** — no
control retry4 log, no C13 retry2 log, no RESULT):
zero-`nfhilbert` redesign implemented (writer gate
grep `nfhilbert` = 0, comments included; legs 1–4
asserted, defect-stop with no RESULT on mismatch;
two redesign count slips corrected in-header:
#bid2.cyc=e+1, embedded gens t+2 cols).
Ceilings whole: unrun bytes evidence nothing about
δ_class; control re-owed on these bytes
(`CONTROL_LOG_SHA=""`, GS_MODE=c13 refuses pre-G0
until control shave=0 + re-pin); and the script
still encodes pre-adjudication semantics
(`reason=sign` RESULT branch) — it must not be
spent as a δ slot, and any calibration run under
option (b) needs the adjudication semantics
(defect-stop routing) attached first. C19/t16
must not inherit the u0-line design by mirror.
Estimate28 (`drafts/estimate_rejudge28_20261220.md`,
swarm64 10/10; judgement, not a result):
**~83% unconditional (76–88%, scored ~83.25) /
~56% LTS-submittable (50–61%, scored ~56.25)**,
−1.0/−0.5 scored on rejudge27 (~84%/~57%),
superseding the carried ~85%/~57% in the fold
below. Breakdown: gate-pass+control +0.25/0;
C13 timeout/G1a redesign −0.25/0; C19 Slot V
+0.25/0; φ OOM −0.5/−0.25; forced-sign flag
−0.75/−0.25; low ends widened, top unmoved (no
mathematics got worse). **Ceiling whole:
estimate28 priced the sign flag, not the
adjudication** — its pre-registered clause
"adjudication confirms Route A dead a priori with
no replacement line −~0.5 further" is exactly
what the adjudication sheet now asserts, so
rejudge29 scoring that clause is owed and
~83%/~56% must not be quoted as post-adjudication
settled. Caps unchanged in kind: δ_class
unbounded everywhere (sole GRH defect), φ
unchecked, t9 rescue, cond2/t15 fork (Jason
decision), cond1 hazard t16/t17, theory/Coleman/
LTS B1/B2/C1/C2.
φ incomplete: redesign sheet only
(`drafts/phi_lean_oom_redesign.md`, fold below) —
no split generator run, no re-emitted bridge, no
bisection test, no Lean check since the OOM.
Ceilings whole: emitted ≠ checked ≠ submittable,
zero checked bytes, zero submittable bytes,
axioms/mutations owed and unrun; monolithic
`decide +kernel` on the whole list is a
demonstrated defect class (peak ~5.7 GiB, kill
unlocalised to a theorem), `native_decide`
forbidden; split-file acceptance (Lean EXIT:0 +
axioms clean + binding mutations rejected + peak
measured <2 GiB) is what re-arms any φ credit.
Gates: MemAvailable relapsed to ~633 MiB at the
08:24 snapshot (`drafts/status_2217.md` swarm64
heading) — below the 2.5 GiB GS gate, so GS
launches are deferred-behind-gate, gate **not**
lowered; the swarm63 6146 MiB PASS was a
launch-minute snapshot, not a platform fix, and
avail is re-read at every launch. ~633 MiB
nominally clears the 300 MiB Lean gate, but that
gate does not bound φ's appetite: φ relaunch
needs ≥2 GiB avail until peak measured <1 GiB
(redesign), serialized main-only; no silent cap
extension anywhere (C13 cap600, certify caps,
t15 fork all Jason/main decisions as below).
**Next:** main adjudication option (a)/(b)/(c)
pick → re-queue δ effort (Route B C13 literature,
Slot V coord-0 contingency, certify/immunity
decisions) and/or calibration-only script run
with defect-stop semantics; rejudge29 scoring the
adjudication clause; φ generator split + bisection
slot behind its mem gate; t8 B1/B2 disposition;
t15 fork still Jason decision. **H2 remains OPEN.**
Friction (swarm65): swarm64 completed in pieces
that postdated its own 08:24 fold — adjudication
stronger than the flag the fold (and estimate28)
priced, writer bytes encoding semantics the
adjudication had just killed, φ redesign with no
implementation behind it, and a gate relapse the
fold omitted while carrying a stale estimate.
Rules: a fold names which completion pieces it
does and does not include, with timestamps;
estimate headlines carry what they priced and
which pre-registered clauses a later sheet has
triggered unscored; writer bytes are checked
against the latest adjudication before any launch
card is written off them; redesign ≠ implemented
≠ run ≠ RESULT, in both directions.
**Prior fold 2026-12-20 ~08:24 PST** (swarm64 5/10;
supersedes swarm63 fold below where restated).
**C19 Slot V retry1 PASS expected-shape; GS G1a +
φ OOM redesigns landed as design only; GS sign
gate flagged reciprocity-forced (shave=0 both
branches under current semantics, adjudication
owed before any GS slot is spent) — δ_class
still unbounded everywhere, φ zero checked/
submittable bytes, GRH labels unchanged, estimate
carried ~85% unconditional / ~57%
LTS-submittable (judgement, not rejudged in this
fold), H2 OPEN.**
C19 Slot V: first attempt died on single-`\`
GP comment lines (help dump, `EXIT:0`, no RESULT
= failure, log name burned, no usable evidence);
after the comment fix (script sha256
`80bddddf…e40`) retry1 landed
`RESULT c19_valuations rankV=33 kerVdim=19
permBlock=1 unitValsZero=1 decPinned=1`, `EXIT:0`
(`drafts/pari_20261220_c19_sgen_valuations_retry1.log`;
launch card `drafts/c19_slotv_launch_card.md`, now
spent). Ceiling whole: dec order + V pinned,
S-unit identification discharged (GRH-conditional
ambient provenance unchanged), GS-mirror
precondition met behind the C13 chain + G5
disposition — **no shave tested, no δ_class
bound** (GS d ≤ 10 only conditional on unproved
2-tower finiteness, one over honest slack B = 9;
kerDimUpper = 7, isoUsed = 1 — quote 7, never
bare kerDim 6), δ_unit^hi = 0 already landed,
σ/Stoll untouched, C19 cond2 stays GRH +
iso-labelled, no curve closed, GS outcome not
predicted.
GS G1a redesign (`drafts/gs_g1a_redesign.md`,
swarm63 2/10; design only, authorises no run):
replace all 70 `nfhilbert`-at-P2 calls (G1a 42 +
G1b 14 + G3 14, e=25 banned regime; first call
ate the cap600 below) with zero-`nfhilbert`
legs — fresh coords asserted equal to embedded
`coordAll` columns, fresh norm-image gram
asserted entrywise equal to embedded gram,
independent product-formula reciprocity check
of the pairings from signs/norms alone, and
`coord2(-3)=w0` explicit unramified-line
representative (G3: `coord2(α)=w0`). Expected
G1a' ≈32 s at C13 from measured components
(gram2 stage >120 s = defect/undecided stop,
never cap extension); control must rerun first
on redesigned bytes (cross-method
Gfresh==nfhilbert-derived gram at e=13,
pre-registered shave=0 shape; any deviation
aborts, C13 not run). Ceiling: unrun text,
stronger calibration on paper, **no RESULT, no
δ_class evidence**; writer grep `nfhilbert(` = 0.
**Sign-flag ceiling (adjudication owed, §6 of
that sheet):** the reciprocity leg's corollary
forces sign(α)<0 for any unit product α with
coord(α)=w0 (P2=(a13), a13 norm −2, sign −1,
t odd), so under current RESULT semantics the
C13 slot is **predetermined shave=0 on both G2
branches** (unsolvable ⇒ u0-not-in-span;
solvable ⇒ sign, G4 unreachable) and cannot
certify (★) as specified; the C7 control (same
sign/norm pattern) cannot discriminate the sign
branch, and the same corollary applies to the
C19 mirror (t=19) before it inherits the script.
This is a design-sheet argument flagging
semantics for main adjudication — **not a CAS
RESULT, not a landed shave=0, not yet a Route-A
death certificate**: main picks before spending
the redesigned slot (run anyway for
membership/narrow datum with labelling
re-derived, re-derive line/sign condition first,
or both in that order); a sign-branch RESULT
must never be quoted as a near-miss, and any
eventual GS bound remains conditional on
unproved 2-tower finiteness, same sentence.
φ OOM redesign (`drafts/phi_lean_oom_redesign.md`,
swarm63 3/10; design only, no Lean/CAS/generator
run): split `rows_ok` per row via the generator
(cheap rows first, p=7 deg-17 row 4 / mask 637
isolated last, assembly by `simp only` over
per-row theorems, never `decide +kernel` on the
whole list again), split row 4 into components,
try sharing-shape fix (3C) against an isolated
one-symbol bisection test first, fall back to
trace/Bézout certificate reflection (3A) if
kernel sharing is the wall; `native_decide`
forbidden (axiom + LTS lint), target whole-file
peak RSS <2 GiB / wall <120 s measured before
any C19 extrapolation, ≥2 GiB launch avail until
peak measured <1 GiB. Ceiling whole: the OOM
log below still does not localise the kill to a
theorem (mechanisms are shape hypotheses,
unmeasured), redesign changes no claim/label,
φ remains emitted ≠ checked ≠ submittable,
zero submittable bytes, axioms/mutations owed.
Queue (`drafts/next_slots_after_c13timeout.md`,
swarm63 10/10, planning only): GS redesign →
control → C13 → φ split Lean → C19 → t8 → W1 →
t15 as written; C19 Slot V has since landed
(above) and the sign adjudication now gates the
GS slots — no cap600→larger rerun of the
`nfhilbert` script, no monolithic φ recheck.
**Next:** main sign/line adjudication → GS writer
(zero-`nfhilbert`) → control rerun → C13 only as
adjudicated; φ generator split + bisection slot;
t8 B1/B2 disposition; t15 fork still Jason
decision. **H2 remains OPEN.**
Friction (swarm64): three distinct predetermined/
unpriced traps surfaced in one swarm — a slot
whose sign gate was reciprocity-forced before it
ran, calibration priced by smaller-e analogy into
a banned regime, and a whole-structure `decide`
whose OOM localised to no theorem; plus C19's
EXIT:0-without-RESULT comment death. Rules:
check binary-test gates for reciprocity-forced
outcomes on paper before spending the slot;
price per-call at target e/degree or replace with
measured-cost construction (one calibration leg
shares no code path with construction); split
every structure-`decide` per element, cheap-first,
per-theorem peak RSS; no CAS slot launches off a
design sheet without its launch card (refusals
unburn the log name, RESULT-or-failure at the
launch site). Written ≠ run ≠ RESULT, in both
directions.
**Prior fold 2026-12-20 ~08:15 PST** (swarm63 4/10;
supersedes swarm62 fold below where restated).
**Control retry3 PASS (shave=0) → C13 GS retry1
EXIT:124 cap600, no RESULT; φ t10 Lean check
OOM-killed EXIT:-9 — δ_class still unbounded
everywhere, φ zero checked/submittable bytes, GRH
labels unchanged, estimate carried ~85%
unconditional / ~57% LTS-submittable (judgement,
not rejudged in this fold), H2 OPEN.**
Control: balloon deflated (avail=6275Mi,
balloon=256Mi, swapFree=480Mi, memGate pass
≥2560Mi at launch minute — the 2.5 GiB gate was
met as written, **no gate lowering taken or
needed for this slot**; Jason A/B/C/D pick below
is moot for these runs, not decided as policy).
`RESULT c7_gs_shaving_control shave=0
reason=u0-not-in-span dclass_hi=na
finiteness=open`, EXIT:0
(`drafts/pari_20261220_c7_gs_control_retry3.log`,
script sha256 `4fd8181d…ed7`). Ceiling whole:
validates heartbeat pipeline + deg-13 control
shape only — not δ_class evidence, does not price
C13 deg-25 G1a.
C13 GS retry1: launched under same gate
(avail=6146Mi, balloon=384Mi, cap600, script
sha256 `dd825554…24d` — differs from control
only by the filled `CONTROL_LOG_SHA` pin, as
designed), reached G0 (`clgpOrder=1 fu=12`,
total_ms=1577) then **EXIT:124 at cap600 with no
G1a calib heartbeat line and no RESULT**
(`drafts/pari_20261220_c13_gs_shaving_retry1.log`).
Ceilings whole: Route A **undecided, not dead,
not shave=0/1, no δ_class bound**; first G1a
`nfhilbert` call(s) at e=25/deg25 exceed the
600s cap as priced — per-call price still
unmeasured (no heartbeat line landed), so no
extrapolated ETA is quotable. **No silent cap
extension**: longer cap / G1a redesign /
calibration subset is a Jason/main decision,
priced before any rerun. Any eventual GS bound
remains conditional on unproved 2-tower
finiteness, same sentence.
φ t10 Lean: serialized check ran
(`drafts/check_20261220_phi_t10_bridge.log`,
sha256 `9d857cb2…17c4`, cap600, reqFree=300Mi
memGate=PASS at avail_kb=349824) and was
**OOM-killed: EXIT:-9, wall_s=73.04,
peak_rss_kb=6014260 (~5.7 GiB)**. Ceilings whole:
resource kill, **not** a Lean refutation of any
φ statement and not a PASS — zero checked bytes,
zero submittable bytes, axioms/mutations still
owed and unrun; emit/`--check` PASS below stays
generator self-consistency only. The 300 MiB
launch gate does not bound this check's appetite
(peak RSS ~17× launch avail): rerun needs a
priced redesign (split file / cheaper decide /
kernel-reduction avoidance) or a mem window
sized to ~6 GiB peak, decided before relaunch —
never quote "φ bridge checked" from this log.
**Next:** Jason/main C13 cap-or-redesign decision
(no auto-rerun); φ check redesign pricing before
any relaunch; t8 B1/B2 disposition; t15 fork
still Jason decision. **H2 remains OPEN.**
Friction (swarm63): both gated slots finally ran
and both died on resources, not mathematics —
cap600 priced from a deg-13 control that costs
~2s total, and a 300 MiB launch gate in front of
a ~5.7 GiB-peak Lean check. Rules: caps/gates
priced from the target workload's measured
per-call/peak-RSS, never inherited from a control
or launch-minute avail; a timeout/OOM log is a
pricing datum (quote cap, last stage, peak RSS),
never a RESULT in either direction.
**Prior fold 2026-12-20 ~07:58 PST** (swarm62 3/10;
supersedes swarm61 fold below where restated).
**φ t10 emit + `--check` PASS — bridge emitted,
Lean check still gated/owed, no Lean RESULT, δ_class
still unbounded everywhere, GRH labels unchanged,
estimate unchanged ~85% unconditional / ~57%
LTS-submittable (judgement), H2 OPEN.**
Emit: retry2 `EMITTED drafts/h2_phi_t10_bridge.lean
bytes=21247 lines=600 sha256 9d857cb2…17c4`
(`drafts/gen_phi_t10_retry2_20261220.log`); `--check`
`CHECK OK … byte-identical` same sha
(`drafts/gen_phi_t10_check_20261220.log`). Generator
re-pinned at emit: `drafts/gen_phi_bridge.py` sha256
`79f12dbd…1244` (supersedes the in-flight
`46630214…7df` pin below). Refusal history whole:
attempt1 REFUSE was the inverted divisibility assert
(below); retry1 REFUSE `h degrees [2,2,1,1,17,3,1,2,2,1]
!= expected [2,2,1,1,17,3,2,2,2,1]`, out file
untouched (`drafts/gen_phi_t10_retry1_20261220.log`) —
expected-degrees pin corrected before retry2 emitted;
neither refusal is data evidence against φ.
**Lean gated:** no serialized Lean/axiom/mutation log
for `h2_phi_t10_bridge.lean` on disk yet — main-only
serialized slot (check + axioms ⊆ {none, propext} +
M1–M5 mutations, per `drafts/phi_emit_launch_card.md`)
still owed, so **zero submittable bytes until the
full acceptance gate passes whole**; emit/`--check`
PASS is generator self-consistency, not a Lean proof.
Ceiling whole: t10 finite layer only (10 cert masks,
`inv_ok`/`ker_trivial` combo form in-template,
unverified in Lean); δ_class open (slack B=5, shave 3
owed conditional on unproved 2-tower finiteness if
that route is taken), δ_unit/unit-ID/GRH untouched,
σ/cond2 route not de-conditioned; no "rank 10 /
kernel trivial in Lean" quote until Lean+axioms+
mutations land. Mem-gate/t8 B1/B2/t15 decisions below
unchanged, none taken.
**Next:** main serialized φ Lean+axiom+mutation slot;
Jason mem-gate pick → control retry3 → C13 GS; main
t8 B1/B2 disposition; t15 fork still Jason decision.
**H2 remains OPEN.**
Friction (swarm62): two REFUSEs in a row (inverted
assert, then stale expected-degrees pin) each read
briefly as data defects — rule: a REFUSE names the
assert/pin first, data second; re-pin generator sha
at emit (concurrent edits void earlier pins), and
emit/`--check` PASS must never be quoted as Lean
PASS — written ≠ emitted ≠ checked ≠ accepted.
**Prior fold 2026-12-20 ~07:56 PST** (swarm61 5/10;
supersedes swarm60 fold below where restated).
**Swarm60 folded + φ REFUSE bug — decision sheets/launch
card/generator fix only, no CAS/Lean RESULT, δ_class still
unbounded everywhere, GRH labels unchanged, estimate
unchanged ~85% unconditional / ~57% LTS-submittable
(judgement), H2 OPEN.**
Mem gate: Jason decision brief
(`drafts/mem_gate_decision_brief.md`, swarm60 3/10) prices
A/B/C/D/B+D in one reply; **no option taken, 2.5 GiB gate
NOT lowered** — A = indefinite deferral (never observed,
max avail 1957 MiB, balloon 6.44 GiB of 8.19 GiB, effective
RAM ≈1.75 GB), B (recommended, approval owed) =
MemAvailable ≥1024 MiB + SwapFree ≥512 MiB at launch
minute, C ≥450 MiB not recommended, D platform fix.
Blocked queue unchanged: control retry3 → C13 GS
(δ_class; any GS bound conditional on unproved 2-tower
finiteness, same sentence) → W1 (own 300 MiB gate + B.5
fix, not the 2.5 GiB decision).
Control retry3 launch card
(`drafts/control_retry3_launch_card.md`, swarm60 8/10):
exact main-held wrapper, script sha256 `4fd8181d…ed7`
refused on mismatch, gate read at launch minute, refusal
before log creation (retry3 name unburned), pid/avail/
balloon/swapFree/memGate in START, trap + PASS/decision
tree; variants A (≥2560 MiB, in force) / B (≥1024+≥512,
only on recorded Jason approval) as one-line switch.
Ceiling: retry3 PASS validates heartbeat pipeline only —
not δ_class evidence, does not price C13 deg-25 G1a, does
not itself authorise `GS_MODE=c13`. **Not launched.**
t8 B1/B2 disposition memo
(`drafts/t8_b_disposition_memo.md`, swarm60 7/10): options
only, main picks, silence/unreasoned-N/A are non-options;
B1-strong (full `bnfcertify=1` at t8) is a design-sheet
record authorising no label change, B2 has no t8 content
in sources (B2=B2a unstated, not assumed). Ceiling whole:
"both halves landed, promotion owed", promotions/true-Ann
= 0, Coleman-closed curves = 0.
φ REFUSE bug (ceilings whole): first generator run refused
row 0, `p=5 divides a coefficient denominator`, out file
untouched (`drafts/gen_phi_t10_20261220.log`) — **generator
assert bug, not data**: assert read `p % den != 0`, false
for every p at den=1; correct is `den % p != 0`. Fixed in
`drafts/gen_phi_bridge.py` (sha256 `46630214…7df` at fold,
concurrent swarm61 edit in flight — re-pin at rerun;
audit found no other inverted refuse assert), together
with the swarm59-owed `monicPoly` gcd fix and combo-form
`ker_trivial` emission now in-template. Refuse semantics
worked (nonzero, named reason, zero bytes written), but
**no `h2_phi_t10_bridge.lean` emitted, generator rerun +
re-audit diff + serialized Lean slot all still owed, zero
submittable bytes, slot not ready**. Ceiling unchanged:
t10 finite layer only; δ_class open (slack B=5), δ_unit/
unit ID/GRH untouched; no "rank 10 / kernel trivial in
Lean" quote until emitted and checked.
**Next:** Jason mem-gate pick (A/B/C/D/B+D) → control
retry3 under gate in force → C13 GS; φ rerun/re-audit
before φ Lean slot; main t8 B1/B2 disposition; t15 fork
still Jason decision. **H2 remains OPEN.**
Friction (swarm61): an inverted divisibility assert
survived static audit and only the first run caught it —
at den=1 it refuses everything, so the REFUSE read as a
data defect until the assert was read aloud. Rules: read
every divisibility assert as "Y does not divide X" for
`X % Y != 0`, test den=1/X=1 edges before first generator
run; gated CAS slots get a launch card (exact wrapper,
refusal unburns the log name) before they are launchable;
a never-observed-passable gate is flagged as a Jason
decision within one swarm, not carried as routine
deferral; written ≠ run ≠ RESULT.
**Prior fold 2026-12-20 ~07:51 PST** (swarm60 5/10;
supersedes swarm59 fold below where restated).
**Swarm59 mem/φ findings folded — audits/design only,
nothing run, no new RESULT, δ_class still unbounded
everywhere, GRH labels unchanged, H2 OPEN.**
Mem ceiling (`drafts/mem_pressure_audit.md`, swarm59
9/10): idle MemAvailable ~180–240 MiB because the
virtio balloon holds 6,443,824 kB (79% of MemTotal
8,189,764 kB); effective guest RAM ≈1.75 GB, no cgroup
cap, no CAS process running — repo-side quiescing frees
~nothing. Arithmetic ceiling even with zero processes
≲1.5 GB, so the **2.5 GiB C13 GS gate is unreachable
repo-side and has never been observed** (max recorded
avail 1957 MiB; normal band 300–480 MiB, deflation
windows 1843/1957 MiB). The audit does **not** lower
the gate: it stands until Jason/main explicitly amend
it. Priced options: (A) keep 2.5 GiB = indefinite
deferral, not caution with an ETA; (B) recommended for
approval — MemAvailable ≥1024 MiB + SwapFree ≥512 MiB
at launch minute, heartbeat/control-retry3/main-held/
cap600/parisize protocol unchanged, plus peak-RSS
recording (wait-for-window; residual OOM if `nfhilbert`
touches ≳1 GiB resident, but then decidable/priced);
(C) ≥450 MiB launchable sooner, **not recommended** —
repeats the undecided-death band; (D) platform
RAM/balloon fix, only route making 2.5 GiB routinely
passable. Whichever: launch-minute `avail=`/`balloon=`/
`swapFree=` in START header + peak RSS at log end;
never inherit avail from an earlier sheet.
φ ceilings: generator audit
(`drafts/gen_phi_bridge_audit.md`, swarm59 6/10, static,
generator not run, no bridge emitted): asserts/header
close to exec, ceiling carried whole, **zero submittable
bytes, slot not ready** — (1) Lean `gcdFuel`/`modFuel`
non-monic-divisor defect: likely `rows_ok` fuel failure
on the deg-17 p=7 row, false-negative not false-pass;
one-line `monicPoly` fix + re-audit diff owed **before**
the serialized Lean slot; (2) `ker_trivial` absent and
emitted `inv_ok` is the wrong side (M·N=I, N by columns;
kernel triviality needs N·M=I row masks). `ker_trivial`
design (`drafts/phi_ker_trivial_design.md`, swarm59
7/10, design only, G5 closed on paper): emit N·M combo
form (`invRowMasks`), fuel-recursive `dotF`/`xorF`/
`comboF`, no Mathlib, no core bitwise API, no
1024-case decide; ~100–140 shared lines + ~15/curve
(guessed); mutation binding needs generator asserts
`certMasks` all nonzero + every N column nonzero.
Ceiling whole: t10 finite layer only — 10 masks have
trivial F₂-kernel; nothing about δ_unit, δ_class
(open, slack B=5), unit identification, or GRH; no
"rank 10 / kernel trivial in Lean" quote until emitted
and checked, and decide ker_trivial shape/emission
before-or-after prototype explicitly, recorded.
No estimate/label moves on audits/design.
**Next:** Jason/main mem-gate decision (A/B/C/D) before
any GS rerun; control retry3 still owed first under any
option; φ gcd fix + ker_trivial emission decision
before φ slot; t15 fork still Jason decision.
**H2 remains OPEN.**
Friction (swarm60): the balloon fact lived in a queue
sheet, so a gate was written against a machine that
does not exist; φ defects hid where the exec checklist
was vaguest. Rules: mem gates priced from measured
peak RSS + launch-minute avail/balloon/swapFree, never
above ~1.9 GiB without a platform change;
transcription generators static-audited against their
exec checklist before the serialized slot (Python
normalisation has a Lean twin; priced-unknown data/
orientation present or named missing); written ≠ run
≠ RESULT.
**Prior fold 2026-12-20 ~07:44 PST** (swarm59 2/10;
supersedes swarm57 fold below where restated).
**Swarm58 folded — diagnosis/design/scripts only, no new
RESULT, δ_class still unbounded everywhere, GRH labels
unchanged, H2 OPEN.** C13 GS death diagnosed
(`drafts/c13_gs_death_diagnosis.md`): cause formally
unknown, parent-end/process-group kill most likely, OOM
second, almost certainly inside G1a's silent loop of 42
`nfhilbert` calls at e=25/deg25 — a regime agents.md bans
at e≥13, priced only by the deg-13 control; timeout,
script defect, stack overflow, segfault, still-running
ruled out. **Route A undecided, not dead, not shave=0/1.**
Heartbeat edit landed in `drafts/c13_slot_gs.gp` (now
sha256 `4fd8181d…ed7`, per-call calib prints in
G1a/G1b/G3, no logic change claimed) — script written ≠
run; it supersedes both prior hashes, so control retry3
(shave=0 required) is owed before C13 GS retry1
(cap600, mem-gated, main-held, fresh log; no silent cap
extension). Sha-diff adjudicated spec/provenance-pin-only
(`drafts/gs_script_sha_diff_adjudication.md`): retry2
control not re-owed for that diff, re-owed only for the
heartbeat edit. Any eventual GS δ_class bound remains
**conditional on unproved 2-tower finiteness, same
sentence**, rank-bound only, B1/B2a provisional, σ
untouched. Serial order sheet
(`drafts/next_slots_after_gsdeath.md`): heartbeat →
control retry3 → C13 GS retry1 → φ prototype → C19
Slot V → t8 labels → W1 → t15 Jason decision; planning
only, authorises no run. C19 Slot V design + script
written, **not run** (`drafts/c19_slot_v_design.md`,
`drafts/c19_sgen_valuations.gp` sha256 `cf281c05…2b27`,
expected rankV=33 kerVdim=19; diagnostic/S-unit ID only,
moves no GRH label). φ generator written, **not run, no
bridge emitted** (`drafts/gen_phi_bridge.py` sha256
`e029a33e…938`, no `h2_phi_t10_bridge.lean` on disk;
exec checklist `drafts/phi_gen_prototype_exec.md` —
t10 finite layer only, δ_class open B=5, zero
submittable bytes until acceptance whole). t8 promotion
re-pinned (`drafts/t8_promotion_next_exec.md`): steps
3–5 owed, promotions/true-Ann = 0, "both halves landed,
promotion owed" ceiling whole. W1 preflight
(`drafts/w1_preflight_audit.md`): pins exact, **not
landed, do not launch yet** — memory gate FAIL at audit,
exec Check B.5 one-line fix owed; W1 closes no
curve/branch/H2, fields 10→8 only. Pronic/small-t exec
checklist (`drafts/pronic_exec_checklist.md`): three
fields still labelled, W1 is not small-t progress,
`BHVOddLehmerHyp` false as quantified, never cite.
Estimate rejudge26 ~85%/~57% judgement (scored
84.5/57.0) unchanged (+0.25 control, −0.25 GS death,
designs 0); no label moves on sheets/scripts.
**Next:** control retry3 → C13 GS retry1 (main-held
serial CAS), then φ/C19 Slot V/t8 labels/W1 per sheet;
t15 fork Jason decision. **H2 remains OPEN.**
Friction (swarm59): scripts-on-disk (heartbeat GS, C19
Slot V, φ generator) invite "landed" quotes — rule:
written ≠ run ≠ RESULT; quote only RESULT+EXIT logs,
missing RESULT = failure/undecided, and every GS number
carries "conditional on unproved 2-tower finiteness" in
the same sentence.
**Prior fold 2026-12-20 ~07:32 PST** (swarm57 3/10;
supersedes swarm55 fold below where restated).
**C7 Slot V + GS negative control LANDED clean;
C13 Slot GS dead after G0, no RESULT/EXIT =
undecided, NOT a shave result; δ_class still
unbounded everywhere, GRH labels unchanged, H2 OPEN.**
C7 Slot V: `RESULT c7_valuations rankV=11 kerVdim=7
permBlock=1 unitValsZero=1 decPinned=1` EXIT:0, cap300
(`drafts/pari_20261220_c7_sgen_valuations.log`) —
control precondition / S-unit identification only;
C7 δ=0 was already certified, this bounds no
δ_class and predicted no shave outcome.
Control retry2: `RESULT c7_gs_shaving_control
shave=0 reason=u0-not-in-span dclass_hi=na
finiteness=open` EXIT:0, cap600
(`drafts/pari_20261220_c7_gs_control_retry2.log`;
G1a calib_calls=24 gram_hilbert_ok=1, α₀=−3,
rankA=7 rankAug=8 solvable=0) — pipeline validated
at the certified-δ=0 field only, no C13 bound.
Earlier control attempts are defective and
unquotable: attempt1 is syntax-error debris carrying
spurious RESULT lines under EXIT:0, retry1 died on a
Matrix-constructor defect, EXIT:0, no RESULT.
C13 GS (`drafts/pari_20261220_c13_gs_shaving.log`,
start 2026-12-20T15:24:11Z, cap600): G−1 iP2=1
decPinned=1 rankV=32, G0 clgpOrder=1 fu=12, then
stops — **no RESULT, no EXIT: dead/undecided, not
shave=0, not shave=1, not timeout evidence** (no
EXIT:124 on record). Any eventual GS δ_class ≤ 8
remains **conditional on unproved 2-tower finiteness,
same sentence**, rank-bound only, B1/B2a provisional,
σ untouched; relaunch only explicitly under a new
log after diagnosis, no silent cap extension.
**Swarm56 folded (design/audit only, closes
nothing):** t20/21 dispatch wiring already landed
and checked, discharged inside `no_rawSol`
conditional on `BridgeInputs` (hg construction,
y≤2000 closed-small/pronic fields owed; not
unconditional/all-y, `drafts/t19_t21_assembly_audit.md`);
pronic/small-t single routing sheet, fields labelled,
P1–P5/S1–S3 owed (`drafts/pronic_smallt_next.md`);
B1 field-type design, weak/strong strengths must be
named per use, no discharge (`drafts/theory_fields_b1_design.md`);
t9 cond1 repair consolidation under anti-churn —
next t9 artefact must be the paircheck gate log, not
another sheet (`drafts/t9_cond1_repair_design.md`);
C19 `ortho_mod_ok=false` adjudicated one-digit
precision shortfall (34/35 dots 0 mod 3¹⁰, row34 dot
=3⁹, gate row exact; C19 GRH/iso/Stage-1 ceilings
unchanged, `drafts/c19_ortho_adjudication.md`);
φ prototype design LTS check: 8 gaps, G1–G3 blocking
generalisation past t10 (`drafts/gen_phi_bridge_design_check.md`);
serial gate order C7 Slot V → control → C13 GS
(`drafts/next_slots_after_slotv.md`). Estimate
rejudge25 ~85%/~57% judgement (scored 84.5/57.0)
unchanged; no label moves on design sheets.
**Next:** diagnose + explicit C13 GS relaunch
(main-held), t8 promotion steps 3–5, assembly W1,
t15 fork Jason decision. **H2 remains OPEN.**
Friction (swarm57): a syntax-debris log printed
RESULT lines under EXIT:0 and a dead-after-G0 log
invites shave inference — rule: quote only the clean
retry2 RESULT, missing RESULT = failure/undecided
regardless of EXIT, and no δ_class number without
"conditional on unproved 2-tower finiteness" in the
same sentence.
**Prior fold 2026-12-20 ~07:19 PST** (swarm55 2/10;
supersedes swarm53 fold below where restated).
**C13 Slot V LANDED as expected; bridge gate 1 now
fully discharged (C7+C13); literature kills recorded;
closes no curve, GRH labels unchanged, H2 OPEN.**
Slot V: `RESULT c13_valuations rankV=32 kerVdim=13
permBlock=1 unitValsZero=1 decPinned=1` EXIT:0
(`drafts/pari_20261220_c13_sgen_valuations_retry4.log`;
attempts pathfail EXIT:127, attempt1 EXIT:124 script
bug, retry1-3 string bugs — gp exact path + </dev/null
+ no strsearch/strleft). S-unit identification at C13
discharged; gated Slot GS (cap600s, negative control
first, `drafts/c13_slot_gs_script_design.md`) now open
to staff. Any GS δ_class ≤ 8 quote is **conditional on
unproved 2-tower finiteness, same sentence**, rank-bound
only, B1/B2a provisional, σ untouched.
**C7 verifier PASS** ok=1 + self-test PASS + mutations
M1-M4 EXIT:1 binding=sigmaMatrix/sigmaD0/testLabels/
selmerSha256; bridge gate fold header-only, bridge sha
`f9bfe6b5…0d38`, 68 thm, Lean EXIT:0, axioms 50 none/
18 propext/0 other. Validation-only corroboration:
vacuity route remains C7 proof, S1b n/a, [269] C13 debt
and Stage-1 ceilings survive, promotions 0.
**Literature kills:** finiteness-threshold route dead at
every field (thresholds ~23 vs root discs 63-171, GRH
version also insufficient, `drafts/finiteness_threshold_lit.md`);
Route B c≥2 dead as literature item (λ≥2 tower property,
no correction term, `drafts/route_b_literature.md`).
δ_class rests on Route A Slot GS (C13/C19 shave 1) or
Jason-gated certify; t10/t15/t16 Slot V expected-clean
= GS kill there. Estimate ~85%/~57% judgement unchanged.
**Next:** Slot GS script+control, t8 promotion steps
3-5, assembly W1, t15 fork Jason decision (default
B+C cap1800 held). **H2 remains OPEN.**
Friction (swarm55): Slot V success + gate discharge
invite "δ_class done / bridge complete" quotes — rule:
quote with "S-unit ID only, GS conditional on unproved
finiteness" and "header-only, validation-only C7,
[269] debt, promotions 0" in the same sentence.
**Prior fold 2026-12-20 ~07:10 PST** (swarm53 2/10;
supersedes the swarm52 fold's "δ_class design is now
the sole GRH-removal debt / next: t8 promotion" lines
below only where restated here; t8 audit and φ
ceilings below unchanged).
**Bridge C13 header-gate fold LANDED — header-only,
68 theorems, Lean + axioms EXIT:0; C7 half still
open, [269] debt carried, closes nothing.** Via
generator only (`drafts/gen_cond2_bridge.py` sha256
`0730899e…27b0`), `drafts/h2_stoll_cond2_bridge.lean`
now sha256 `f2709ae3…84f4`, `--check` PASS
byte-identical, diff vs bridge68 (`dd0514a3…cb4dd`)
header gates 1–2 only, theorem bodies
byte-identical (mutations not re-owed). Serialized
main Lean EXIT:0
(`drafts/check_20261220_cond2_bridge_c13gate.log`),
axiom gate EXIT:0, `AXIOMS total=68 none=50
propext=18 other=0`
(`drafts/check_20261220_cond2_c13gate_axioms.log`).
Gate 1: C13 half DISCHARGED (independent
stoll_q_verifier PASS on record, ok=1,
`drafts/stoll_q_c13_verify_20261220.log` + self-test
PASS); **C7 half OPEN** — no independent verifier
PASS on the C7 export yet, its acceptance remains
exporter-asserted. Gate 2 adjudicated: generic
Selmer verifier default mode PASS, 0 errors / 4
warnings (`drafts/c13_selmer_verify_20261220.log`).
Ceilings survive whole: C13 GRH-ambient, **[269]
omitted-model-bad-prime completeness debt** (do NOT
gate on `--canonical`; canonical FAIL is that known
debt), exporter-asserted quadpair/divpoly certs,
Stage-1 not true-annihilator; C13 rows must not
shrink `curve_B` on these logs alone. Finite layer
only, not wired into curve_A/curve_B; S1a/S1b/S1c +
Coleman labelled; promotions 0.
**Estimate rejudge24: ~85% unconditional / ~57%
LTS-submittable (judgement, scored 84.75/57.0;
`drafts/estimate_rejudge24_20261220.md`)**, +1.5/+0.75
on rejudge23 for the φ sweep (+1.25/+0.5) and t8
audit (+0.25/+0.25, half the pre-registered
promotion price). Judgement only, not a result.
**δ_class shave queue designed
(`drafts/delta_class_queue_v3.md`) — design only, no
δ_class bound landed, GRH labels unchanged.** With
δ_unit^hi = 0 everywhere, rank-bound close needs
δ_class^hi ≤ B = honest slack; GS arithmetic
(Shafarevich, **conditional on unproved 2-tower
finiteness — quote in the same sentence as any GS
number**) gives shave needed d_GS − B: **C13=1,
C19=1, t16=2, t15=2, t10=3, t17=3, t11=4, t14=4,
t18=6, t9=6, t12=7**. Queue by shave, not B:
C13 Slot V (cap300s nf-only, then gated Slot GS)
→ C19 mirror sheet → t16/t15/t10 Slot V diagnostics
(s ≥ 2 gated on ker V ⊋ units, never assumed);
t11/t14 diagnostic only; t18/t9/t12 GS-dead
(certify/immunity/new method only, certify caps
Jason-gated, none extended). Rank-bound route
provisional B1/B2a; σ route still needs δ = 0 or
immunity. **Next:** C13 Slot V script+run
(main-held), t8 promotion steps 3–5
(`drafts/t8_promotion_exec.md`), assembly W1; t15
fork still Jason's decision. **H2 remains OPEN.**
Friction (swarm53): a header-only bridge sha change
invites quoting the new sha as new mathematics, and
a shave table invites quoting GS numbers without
their finiteness hypothesis — rule: bridge quotes
carry "header-only, bodies byte-identical, C7 half
open, [269] debt" and every GS bound carries
"conditional on 2-tower finiteness (unproved)" in
the same sentence.
**Prior fold 2026-12-20 ~07:07 PST** (swarm52 2/10;
supersedes the swarm51 fold's t8 "basis identity
inherited from exporter pins" wording below — the
blocking basis-factor code audit has now landed — and
adds the φ δ_unit sweep; bridge68 / cond2 ceilings
below unchanged).
**t8 basis code audit PASS — raw-dot reading holds,
c ≡ 19980 (mod 3¹⁰); promotion still owed, t8 not
closed.** `drafts/t8_basis_code_audit.md` traces the
producer `drafts/coleman_t8_export_fix.py` of
`drafts/coleman_t8_p3_logD0_export_v2.json` (sha256
`3beb4c57…c768`): `basis_factor` (f₀=1/8192,
f₁₃=8192) is folded into the D0 log row exactly once
(L311–313), kernel/`alpha_full=[1,0,…,0,19980]` are
already ω-basis coordinates, and the pairing is the
plain dot — do not re-apply the factor. The weighted /
inverse-weighted shadows 49707 / 11880 are rejected
(double-fold / inverse-fold artefacts; all have
v₃(c)=3, so valuation checks alone could not
discriminate). `drafts/t8_exact_lift.md` stands as
written, its label L2 now an audited code fact; no
re-export, no hand-patch of 19980. Residual labels
carried: Sage basis `X^i dX/(2V)` remains a repo pin
(a common factor-2 error would cancel in c; only a
per-index discrepancy could move the shadow, none
indicated), L1/L3 (D0 identity/sign/basepoint,
pairing-form identification) untouched, producer code
version matched by log/sha/shape, not git. Ceiling:
**audit discharges no promotion gate by itself — not
a true annihilator, not "t8 closed"**; promotion
steps 3–5 (S1a/S1b/S1c + theory labels → fused cert →
serialized main Lean + axioms) remain owed, and t8's
unconditional label lends nothing to GRH neighbours.
**φ δ_unit sweep LANDED — δ_unit^hi = 0 on every
GRH-conditional curve; δ_class open, GRH labels
unchanged, closes no curve.** Legendre-symbol φ
(`drafts/delta_unit_legendre.py`, positive-only,
Pmax=2000, cap300s, certificate rows in each log)
full rank on all 11 GRH curves, RESULT + EXIT:0 in
`drafts/delta_unit_legendre_{c13,c19,t9,t10,t11,t12,t14,t15,t16,t17,t18}_20261220.log`:
rank = t, dunit_hi=0, pmax_used ≤ 31 throughout
(C13 13/13 slack 8; C19 19/19 slack 9; t9 9/9
slack 2; t10 10/10 slack 5; t11 11/11 slack 4;
t12 12/12 slack 2; t14 14/14 slack 5; t15 15/15
slack 7; t16 16/16 slack 8; t17 17/17 slack 7;
t18 18/18 slack 4; slack = honest threshold −
kerDimUpper as printed in each RESULT). The unit
half of δ is now paid everywhere, so each curve's
remaining rank-bound class budget is B = slack
(tightest **t9/t12, B = 2**). Ceilings: **φ pays the
unit half only — δ_class remains unbounded/open on
every one of these curves, every GRH label stands
exactly as before, and no curve, branch, or H2
closes on these logs**; a rank-bound close still
needs proved δ_class^hi ≤ slack (provisional on
computed-ambient injection B1/B2a), and slack
absorption alone never de-conditions a σ/cond2 row
(that route still needs δ = 0 total or a per-field
immunity proof). No certify cap was extended and no
δ_class slot is implied staffed by this sweep.
Friction (swarm52): δ_unit = 0 everywhere is
quotable-sounding while δ_class is untouched — every
δ claim must name route + δ_class status + slack in
the same sentence; likewise `basis_factor` in an
export invites re-application, so future exports
should carry `basis_factor_applied_to` (audit sheet
footer) rather than relying on audit-caught
double-folding. **Next: t8 promotion steps 3–5** as
above; δ_class design is now the sole GRH-removal
debt per curve (budgets B above). **H2 remains OPEN.**
**Prior fold 2026-12-20 ~07:00 PST** (swarm51 2/10;
supersedes the swarm49 fold's "next: t8 promotion …
both halves landed, promotion owed" line below —
bridge t10/t11 has now landed and t8 steps 1–2
design/audit sheets have landed; promotion itself
still owed).
**Bridge68 LANDED — standalone cond2 finite bridge now
C7/C13/t6/t8/t5/C19/t12/t14/t10/t11, 68 theorems, Lean
check EXIT:0, axioms EXIT:0, mutations EXIT:1 as
pre-registered; finite-layer only, closes no curve,
Branch A/B, or H2.** Generated
`drafts/h2_stoll_cond2_bridge.lean` sha256
`dd0514a3…cb4dd` (generator `drafts/gen_cond2_bridge.py`
sha256 `49026830…db85`): check
`drafts/check_20261220_cond2_bridge_t10t11.log`
(2026-12-20T14:57:16Z, Lean 4.34.1, EXIT:0, 35s),
axioms `drafts/check_20261220_cond2_t10t11_axioms.log`
(EXIT:0, 29s), mutations
`drafts/check_20261220_cond2_t10t11_mutations.log`
(t10 sigmaCols10 col1 flip and t11 qSet11 append-col1
both MUT_EXIT 1, decide-fail as pre-registered) —
shape/cond1/ker_sigma/sigmaD0/enumeration rows (all 10
curves) and `cond2_c7_im_eq_pi2Gamma` depend on no
axioms; `cond2_*`/`cond2_*_excluded`
(C13/t6/t8/t5/C19/t12/t14/t10/t11) propext-only, never
rounded to "no axioms". New rows: t10 localDim=21,
s=2; t11 localDim=23, s=4 (ker_sigma trivial both).
Ceilings (unchanged): **standalone finite Bool-data
layer only — not wired into curve_A/curve_B, S1a/S1b/S1c
+ Coleman remain labelled, cond2 PASS alone closes no
curve and no slice; never bare cond2=1.** Quote t10/t11
only as **GRH-conditional Stage1-not-trueAnn** (t11
benign-tolerance loss gate, certify EXIT:124 @900s on
record), never unconditional/true-annihilator, and they
close neither Branch A nor H2; GRH removal, Coleman
true-Ann assembly remain open. Finite-Lean owed queue
for CAS-landed rows now empty on t10/t11 (no CAS row
yet t9, t15 — t15 diag EXIT:4 guard refusal below
unchanged, not evidence for/against cond2).
**Next: t8 promotion** (Coleman true-Ann template,
`drafts/t8_promotion_queue_exact.md`: step 1
basis-factor/pivot audit PASS, `drafts/t8_pivot_audit.md`
— basis identity inherited from exporter pins, carried
as labelled assumption into fused cert; step 2 exact-lift
design `drafts/t8_exact_lift.md` — α=ω₀+c·ω₁₃ ∈
H¹_dR⊗ℚ₃, c≡19980 mod 3¹⁰, exactness via unit pivot,
α_hol=e₀ exact; **not a true annihilator, not "t8
closed" until all five assembly parts close**;
unconditional label lends nothing to GRH neighbours)
**and C13 verifier on-record runs**
(`drafts/c13_verifier_next.md`: recording debt only —
Q-verifier PASS + Selmer FAIL-as-verifier-bug exist in
prose, no logs on record; main light-python runs 1a–1c
owed, frozen exports untouched, `--canonical` [269]
trap not a gate; success upgrades C13 recording only,
closes neither Branch B nor H2, `curve_B` must not
shrink on verifier logs alone). **H2 remains OPEN.**
**Prior fold 2026-12-20 ~06:51 PST** (swarm49 2/10;
supersedes the swarm48 fold's "next: bridge t12/t14"
line below — that extension has now landed).
**Bridge54 LANDED — standalone cond2 finite bridge now
C7/C13/t6/t8/t5/C19/t12/t14, 54 theorems, Lean check
EXIT:0, axioms EXIT:0; finite-layer only, closes no
curve, Branch A/B, or H2.** Generated
`drafts/h2_stoll_cond2_bridge.lean` sha256
`c4ce0180…bf65` (generator `drafts/gen_cond2_bridge.py`
sha256 `c3a35195…c580`): check
`drafts/check_20261220_cond2_bridge_t12t14.log`
(2026-12-20T14:47:57Z, Lean 4.34.1, EXIT:0, 36s) and
axioms `drafts/check_20261220_cond2_t12t14_axioms.log`
(EXIT:0, 30s) — shape/cond1/ker_sigma/sigmaD0/enumeration
rows (all 8 curves) and `cond2_c7_im_eq_pi2Gamma` depend
on no axioms; `cond2_*`/`cond2_*_excluded`
(C13/t6/t8/t5/C19/t12/t14) propext-only, never rounded
to "no axioms". New rows: t12 localDim=25, s=7,
kerSigmaDim=0; t14 localDim=29, s=6, kerSigmaDim=0.
Ceilings (unchanged): **standalone finite Bool-data
layer only — not wired into curve_A/curve_B, S1a/S1b/S1c
+ Coleman remain labelled, cond2 PASS alone closes no
curve and no slice; never bare cond2=1.** Quote t12/t14
only as **GRH-conditional Stage1-not-trueAnn** (t12
amended-gate quotable, exact-loss gate NOT met as
written; t14 benign-tolerance), never
unconditional/true-annihilator, and they close neither
Branch A nor H2; GRH removal, Coleman true-Ann assembly
remain open. t11 prod / L1 / t15 diag EXIT:4 rows below
unchanged (t11 GRH-conditional Stage1-not-trueAnn, its
finite-Lean row still owed, closes neither Branch A nor
H2; EXIT:4 guard refusal, not evidence for/against
cond2). **Next: t8 promotion** (Coleman true-Ann
template, `drafts/t8_promotion_queue_exact.md`: both
halves landed, promotion owed — not a true annihilator,
not "t8 closed" until all five assembly parts close;
unconditional label lends nothing to GRH neighbours).
**H2 remains OPEN.**
**Prior fold 2026-12-20 ~06:46 PST** (swarm48 2/10;
supersedes the swarm47 fold's "next: t11 prod … no t11
prod RESULT/EXIT/verifier claim" line below — that slot
has now run).
**t11 prod LANDED — RESULT cond2=1 EXIT:0, verifier
ok=1; GRH-conditional, Stage1-not-trueAnn, closes
neither Branch A nor H2.** Main-held prod
(`drafts/halving_t11_prod_v7_n4030_20261220.log`,
295 lines, START 2026-12-20T14:38:24Z, N=4030/4040
s=kerDim=4 cap1800 gp-timeout600, wall ~431s to
export): RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed
depth=4 |Y|=4 N=4030/4040 stable=1 constancy=mod4
calib=1 GRH=1 isoUsed=0, EXIT:0. Loss gate
benign-tolerance met: LOSSCHECK per_depth={0:259,
1:2153, 2:3377, 3:3918, 4:3957} Lmax=3957 vs diag
3958 (≤ diag+15), cert_nodes=30 cert_min=90,
minprec=73 ≥52, Y_equal=True, acceptance overall
True, excluded=[]. Export
`drafts/stoll_q_t11_export.json` sha256
`e0eef35b…14bde`; Q-verifier
(`drafts/stoll_q_t11_prod_v7_verify_20261220.log`):
RESULT t=11 s=4 rankSigma=4 cond2=1 claimed=1
excluded=0 consistent=1 **ok=1 VERIFY_EXIT:0**.
Labels (same ceilings as diag): **t11 prod cond2 row
quotable only as GRH-conditional Stage1-not-trueAnn —
never bare cond2=1, never unconditional/true-annihilator,
and it closes neither Branch A nor H2** (GRH removal,
Coleman true-Ann assembly remain open; acceptance
driver-trust, cert witnesses unexported). **t11 diag**
(N=4200 cond2=1 EXIT:0, Lmax=3958) remains
diag-not-prod, GRH-conditional, closes nothing on its
own. L1 bridge / t15 diag EXIT:4 / t14/t12 prod rows
below unchanged (L1 finite-layer only; EXIT:4 guard
refusal, not evidence for/against cond2; t14/t12
GRH-conditional Stage1-not-trueAnn, close neither
Branch A nor H2). **Next: bridge t12/t14** generator
extension per `drafts/bridge_t12t14_gen_design.md` §0
(verify L1 landed as audited before emit; GRH-conditional
Stage1-not-trueAnn ceilings for t12/t14 rows below
unchanged). **H2 remains OPEN.**
**Prior fold 2026-12-20 ~06:38 PST** (swarm47 2/10;
supersedes any "L1 pending/unlanded" line in drafts below).
**L1 LANDED — standalone cond2 finite bridge now
C7/C13/t6/t8/t5/C19, 40 theorems, Lean check EXIT:0,
axioms EXIT:0; finite-layer only, closes no curve,
Branch A/B, or H2.** Generated
`drafts/h2_stoll_cond2_bridge.lean` sha256
`bfa2782d…a42f13` (generator `drafts/gen_cond2_bridge.py`
sha256 `1a1de112…eddea`): check
`drafts/check_20261220_cond2_bridge_t5c19.log`
(2026-12-20T14:36:08Z, Lean 4.34.1, EXIT:0, 23s) and
axioms `drafts/check_20261220_cond2_t5c19_axioms.log`
(EXIT:0, 19s) — shape/cond1/ker_sigma/sigmaD0/enumeration
rows and `cond2_c7_im_eq_pi2Gamma` depend on no axioms;
`cond2_*`/`cond2_*_excluded` (C13/t6/t8/t5/C19) propext-only,
never rounded to "no axioms". Ceilings (L1 sheet
`drafts/lean_L1_after_t15.md`): **standalone finite
Bool-data layer only — not wired into curve_A/curve_B,
S1a/S1b/S1c + Coleman remain labelled, cond2 PASS alone
closes no curve and no slice; never bare cond2=1.**
Quote t5 and C19 separately: t5 only as zone3/
`closed_small_t` slice (y>2000, 4∣y), second kernel vector
UNIDENTIFIED, unconditional ambient via certify 2/1 with
halving-driver GRH=unknown carried, isoUsed=depUsed=0,
quadpair warning carried; C19 only modulo GRH +
ALGEBRAIC-B2a iso row, kerDimUpper=7 quoted, never bare
kerDim=6, never at C13 strength. t15 diag EXIT:4 below
unchanged (guard refusal, not an L1 result, closes
nothing). **Next: t11 prod** (main-held heavy CAS slot,
`drafts/t11_prod_queue_v2.md`; no t11 prod RESULT/EXIT/
verifier claim in this fold), **then bridge t12/t14**
generator extension per
`drafts/bridge_t12t14_gen_design.md` §0 (verify L1 landed
as audited before emit; GRH-conditional Stage1-not-trueAnn
ceilings for t12/t14 rows below unchanged). **H2 remains
OPEN.**
**Prior fold 2026-12-20 ~06:24 PST** (swarm45 2/10;
supersedes the swarm43 fold's "next CAS slot: t15 diag
repriced N=3460" line below — that slot has now run).
**t15 diag EXIT:4 — saturated guard refusal at N=3460,
no RESULT/export/verifier/prod; GRH-conditional
diag-not-prod, Stage1-not-trueAnn, closes neither t15,
Branch A, nor H2.** Attempt1
(`drafts/halving_t15_diag_v7_n3460_20261220.log`, 38 lines,
START 2026-12-20T14:12:55Z) **died with no RESULT/EXIT**
(runtime restart, per retry1 header; not evidence
for/against cond2). Retry1 toy/calib N=190 pass=1/calib=1
EXIT:0 each (`drafts/halving_t15_{toy,calib}_v7_retry1_20261220.log`),
then main-held diag retry1
(`drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`,
114 lines, START 2026-12-20T14:16:52Z, v7 N=3460
s=kerDim=5 floor T=68 budget=3392 reps=[4..32]
cap1800 gp-timeout600, driver sha256 `5aacec3d…21a7f9`):
**FAIL stage=halve rep=32 depth=1 path=root/D0 deg_a=14
min_abs_prec=743 loss_from_N=2717, EXIT:4** — no minimal
monic w in deg 0..14 produced a certificate-verified
half; deg_w=14 candidate min_abs_prec=-564 < T=68,
embedded loss_from_N=4024 (deg_w=13 loss 2821), so
hidden loss ≥4024 by the queue sheet's extraction rule
(`drafts/t15_diag_queue_exact.md` §4), saturated against
budget 3392; pairing vector 0 (class divisible) at the
failing node. No cond2 RESULT, no `stoll_q_t15*` export,
no verifier row, no prod priced/run. Ceilings: **EXIT:4
is precision exhaustion / trust-floor guard working, not
a cond2 failure and not evidence for/against cond2 —
never quote as t15 cond2=0/1, never bare cond2, never
unconditional/true-annihilator, and it closes neither
t15, Branch A, nor H2**; ambient remains the
GRH-conditional t15 v3 export (cond1=1, s=5, slack=7,
isoUsed=0). **Fork (pre-registered §4, memo
`drafts/t15_exit4_fork.md` draft/pricing): retry pricing
N ≥ ceil10(3/2·3460)=5190 wall-scales ~1750–2400s, at/over
cap1800 — genuine fork: Jason cap decision vs
worst-reps-only vs structural-loss diagnosis, under a
fresh reprice sheet; no automatic rerun, no +60 ladder,
no widened tolerance/trust floor, no downstream row
inherits a number from the censored loss.** t14/t12 prod
rows below unchanged (GRH-conditional Stage1-not-trueAnn,
close neither Branch A nor H2). **H2 remains OPEN.**
**Prior fold 2026-12-20 ~06:08 PST** (swarm43 2/10;
supersedes the swarm42 fold's t14-diag-only /
prod-retry1-in-run-no-claim line below).
**t14 prod retry1 LANDED — RESULT cond2=1 EXIT:0,
verifier ok=1; GRH-conditional, Stage1-not-trueAnn,
closes neither Branch A nor H2.** Main-held retry1
(`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`,
292 lines, START 2026-12-20T13:56:41Z, N=2510/2520
s=kerDim=6 cap1800 gp-timeout600, wall ~681s): RESULT
stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 |Y|=4
N=2510/2520 stable=1 constancy=mod4 calib=1 GRH=1
isoUsed=0, EXIT:0. Loss gate benign-tolerance met:
LOSSCHECK per_depth={0:134, 1:1117, 2:1891, 3:2420,
4:2425} Lmax=2425 vs diag 2426 (≤ diag+15), minprec=95
≥64, Y_equal=True, acceptance overall True, excluded=[];
claim=quotable_benign_tolerance (main NOTE 14:08Z).
Export `drafts/stoll_q_t14_export.json` sha256
`44ae5462…f1362`; Q-verifier
(`drafts/stoll_q_t14_prod_v7_verify_20261220.log`,
START 2026-12-20T14:08:21Z): RESULT t=14 s=6
rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1
**ok=1 VERIFY_EXIT:0**. Labels (same ceilings as diag):
**t14 prod cond2 row quotable only as GRH-conditional
Stage1-not-trueAnn — never bare cond2=1, never
unconditional/true-annihilator, and it closes neither
Branch A nor H2. t14 prod attempt1 DIED with no EXIT**
(no RESULT/EXIT quotable, not evidence for/against
cond2); superseded by retry1 above. **t14 diag retry1**
(N=2800 cond2=1 EXIT:0, Lmax=2426, verifier ok=1)
remains diag-not-prod, GRH-conditional, closes nothing
on its own. **t12 prod claim ALLOWED per reconciliation**
(below): t12 v7 prod cond2=1 EXIT:0, verifier ok=1,
**GRH-conditional** — never bare cond2=1, closes neither
Branch A nor H2. **Next CAS slot: t15 diag repriced
N=3460** (pair 3460/3470, cap1800 gp-timeout600;
`drafts/next_slots_after_t14diag.md` §2 — sequential
reprice off t14 Lmax, stale t11-anchored N=7180/9000
must not be launched; diag = pricing data only,
GRH-conditional, no PASS/prod claim; main-held,
one heavy CAS at a time, gates in that sheet §2).
**H2 remains OPEN.**
**Prior fold 2026-12-20 ~05:56 PST** (swarm42 2/10;
supersedes the swarm41 fold's t12-prod-claim-HELD /
no-t14-launch-until-reconciled line below).
**t14 diag retry1 SUCCEEDED — N=2800 cond2=1 EXIT:0,
Lmax=2426, verifier ok=1; diag-not-prod, GRH-conditional,
closes nothing.** Labels: **t14 diag-only GRH-conditional —
verifier ok=1 does not mint a t14 prod cond2 row/PASS,
never bare cond2=1, and closes neither t14, Branch A,
nor H2. t14 prod attempt1 DIED with no EXIT** (no RESULT/
EXIT quotable, not evidence for/against cond2); **t14 prod
retry1 is main-held and in-run** — no prod RESULT/EXIT/
verifier row yet, no t14 prod claim until it lands.
**t12 prod claim now ALLOWED per reconciliation**
(superseding the loss-shift hold below): t12 v7 prod
cond2=1 EXIT:0, verifier ok=1, **GRH-conditional** — never
bare cond2=1, and it closes neither Branch A nor H2.
**H2 remains OPEN.**
**Prior fold 2026-12-20 ~05:00 PST** (swarm41 2/10;
supersedes the swarm40 fold's t12-diag-only / next-step-is-
prod-pricing line and any stale "verifier BLOCKED / no v7
row quotable / estimate 81/54" line below).
**t12 v7 PROD run completed — RESULT cond2=1 EXIT:0,
verifier ok=1; GRH-conditional, claim HELD pending loss
reconciliation, closes nothing yet.** Main-held prod
(`drafts/halving_t12_prod_v7_n1970_20261220.log`, 296 lines,
START 2026-12-20T12:54:32Z, N=1970 floor=56 s=7 kerDim=7
rankSigma=7 reps=[4,8,12,16,20,24,28,32], cap1800
gp-timeout600, driver sha256 `5aacec3d…21a7f9`): RESULT
stoll_q t=12 s=7 cond2=1 tag=q_computed depth=4 |Y|=4
N=1970/1980 stable=1 constancy=mod4 calib=1 GRH=1
isoUsed=0, EXIT:0; LOSSCHECK per_depth={0:115, 1:873,
2:1460, 3:1869, 4:1889} Lmax=1889 cert_nodes=30
cert_min=100; REPRO depth=4/4 Y_equal=True, all acceptance
flags True, excluded=[]. Export
`drafts/stoll_q_t12_export.json` sha256 `ea180a41…0f1`;
Q-verifier (`drafts/stoll_q_t12_prod_v7_verify_20261220.log`,
START 2026-12-20T12:59:38Z): RESULT t=12 s=7 rankSigma=7
cond2=1 claimed=1 excluded=0 consistent=1 **ok=1
VERIFY_EXIT:0**. **Loss-shift hold (main NOTE 13:00Z in
prod log): prod per_depth {0:115,1:873,2:1460,3:1869,
4:1889} vs diag {0:116,1:875,2:1464,3:1876,4:1896} —
exact-loss gate in `drafts/t12_prod_queue_exact.md` §3.2
NOT met as written; prod claim wording held pending
swarm41 reconciliation (benign-direction shift vs
precision-story break). No t14 launch until reconciled.**
Labels until reconciled: **t12 prod cond2=1 GRH-conditional
HELD — do not quote as a landed prod cond2 row/PASS, never
bare cond2=1, closes neither t12, Branch A, nor H2.**
**t12 v7 diag retry3 SUCCEEDED — RESULT cond2=1 EXIT:0,
verifier ok=1; diag-only, GRH-conditional, closes nothing.**
Main-held retry3 (`drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`,
291 lines, START 2026-12-20T12:29:53Z, cap1800
gp-timeout600, driver sha256 `5aacec3d…21a7f9`) completed
both trees: RESULT stoll_q t=12 s=7 cond2=1 tag=q_computed
depth=4 |Y|=4 N=5700/5710 stable=1 constancy=mod4 calib=1
GRH=1 isoUsed=0, EXIT:0; measured max loss_from_N=1896
(argmax pairing_result rep=32 depth=4 path=root/D0/D0/D0/D0,
min_abs_prec=3814) — now a completed-tree Lmax reading, no
longer retry2's partial-not-Lmax 1896. Export
`drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json`
sha256 `5c8cf91c…ef992`; Q-verifier
(`drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`,
START 2026-12-20T12:49:54Z): RESULT t=12 s=7 rankSigma=7
cond2=1 claimed=1 excluded=0 consistent=1 **ok=1
VERIFY_EXIT:0**. Labels: **t12 diag-only GRH-conditional —
verifier ok=1 does not mint a t12 prod cond2 row/PASS,
prices no prod N here, and closes neither t12, Branch A,
nor H2**; never bare cond2=1. (Prod run since completed — header
above; next step is swarm41 loss reconciliation, then
main-scheduled only, one heavy CAS at a time.)
**v7 verifier now ok=1 on all five exports (t6/t8/t10/
t11-diag below, t12-diag header) — mismatch blocker
cleared.** Updated `drafts/stoll_q_verifier.py`
(self-test PASS failures=0 SELFTEST_EXIT:0,
`drafts/stoll_q_verifier_selftest_v7_verify2.log`) rechecks
Stoll 5.1 HalfCerts; re-verify: t6 s=3, t8 s=3, t10 s=2,
t11 diag s=4 each RESULT cond2=1 claimed=1 excluded=0
consistent=1 **ok=1 VERIFY_EXIT:0**
(`drafts/stoll_q_t{6,8,10}_v7_verify2.log`,
`drafts/stoll_q_t11_diag_v7_verify2.log`; export sha256
t6 `6140a713…3965`, t8 `1278bb95…ce0`, t10
`0142848f…329`, t11 diag `cf035121…541`). This supersedes
the verify (not verify2) FAIL/ok=0/VERIFY_EXIT:1 interface
mismatch below. Labels unchanged: t6/t8 unconditional
regressions (Y identical to v6), t10 GRH-conditional prod
regression, **t11 diag-only GRH-conditional — verifier ok=1
does not mint a t11 cond2 row/prod/PASS, closes nothing**;
never bare cond2=1, never t11/Branch A/H2 closed.
**Estimate rejudge11 (`drafts/estimate_rejudge11_20261220.md`,
swarm35): ~82% unconditional (77–87%) / ~55%
LTS-submittable (49–60%)** — judgement estimate, not a
result; H2 remains OPEN. Rejudge11 priced v7 t6/t8/t10
regressions + t11 diag mechanism (Lmax=3958) −0.5 verifier
mismatch; the ok=1 verifier landing and the t12 diag
retry3 success above are **not yet priced** (their
pre-registered restorations are for the next rejudge, not
folded here). No t9-rescue, iso discharge,
GRH-removal, Coleman, theory, or assembly landing counted.
**t12 v7 diag attempt1/retry1 DIED (detached, parent run
end); retry2 DIED (runtime restart); retry3 main-held
SUCCEEDED (header above).**
Toy N=160 pass=1 EXIT:0 and calib N=160 calib=1 EXIT:0
(`drafts/halving_t12_{toy,calib}_v7_20261220.log`). Diag
(not prod) N=5700 s=7 kerDim=7 rankSigma=7 floor=56,
reps=[4,8,12,16,20,24,28,32], driver sha256
`5aacec3d…21a7f9`, GRH-conditional diag-not-prod throughout.
Attempt1 START 2026-12-20T11:59:48Z pid=857206
(`drafts/halving_t12_diag_v7_n5700_20261220.log`) **died
without RESULT/EXIT**: last write 2026-12-20T12:06:38Z,
process absent at 12:07Z, cause parent_run_end_or_unknown
(per retry1's PRIOR_ATTEMPT line); tail depth=1
`halve rep=32 path=root/D0 … role=input`, depth-1 partial
loss_max_seen=674 — partial tree only, no cond2 row.
**Retry1 also died without RESULT/EXIT**
(`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`,
52 lines): START 2026-12-20T12:07:55Z pid=858373
avail=339Mi memGate=PASS cap1800 gp-timeout600, same
preflight; last write 2026-12-20T12:10:29Z (per retry2's
START line: detached died twice at parent run end), tail
depth=0 `halve rep=20 path=root … role=input` after
depth-0 half_cert verifies at rep=4/8/12/16 with
loss_from_N=20/52/20/84 — partial tree only, no cond2 row,
nothing quotable beyond that. **Retry2 also died without
RESULT/EXIT** (`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`,
250 lines): START 2026-12-20T12:11:32Z IN-RUN main-held
cap1800 gp-timeout600, same N=5700/floor=56/reps preflight,
avail=337Mi at START; **killed by runtime restart ~12:29Z**
(per retry3's START line), last write 2026-12-20T12:28:53Z,
mid-stability-tree tail depth=1
`halve rep=32 path=root/D0 … role=input`; first tree reached
depth=4, partial loss_max_seen=1896 (argmax pairing_result
rep=32 depth=4 path=root/D0/D0/D0/D0) — **partial-not-Lmax,
censored, no cond2 row, no export** (at that fold check).
**Retry3 main-held then SUCCEEDED** — RESULT cond2=1
EXIT:0, export + verifier ok=1 VERIFY_EXIT:0, measured
max loss_from_N=1896, diag-only GRH-conditional, no prod
row/PASS, closes nothing (full facts in header above).
Main-held fixed the parent-run-end death; it does not
protect against a runtime restart (retry2).
**v7 gates on t6/t8 PASS, Y identical to v6; t10/t11 v7
trees complete, verifier ok=1 (header).** Fixed driver `drafts/stoll_halving_v7.py`
sha256 `5aacec3d…21a7f9`; self-test fix rerun groups=17
pass=17 EXIT:0 (`drafts/halving_v7_selftest_fix_20261220.log`).
t6 prod regression retry N=610: RESULT t=6 s=3 cond2=1
depth=4 |Y|=4 N=610/620 stable=1 constancy=mod4 calib=1
GRH=unknown isoUsed=0 EXIT:0
(`drafts/halving_t6_prod_v7_n610_retry_20261220.log`,
export `drafts/stoll_q_t6_v7_regression_export.json`).
t8 prod regression N=1280: RESULT t=8 s=3 cond2=1 depth=4
|Y|=4 N=1280/1290 stable=1 constancy=mod4 calib=1
GRH=unknown isoUsed=0 EXIT:0
(`drafts/halving_t8_prod_v7_n1280_20261220.log`,
export `drafts/stoll_q_t8_v7_regression_export.json`).
Checked directly against the v6 exports
(`drafts/stoll_q_t6_export.json`,
`drafts/stoll_q_t8_export.json`): **Y and
Y_per_representative exactly equal on both t6 and t8**,
cond2/depth unchanged — gate (2) identity vs v6 now shown
on two unconditional curves, superseding the first t6
prod EXIT:4 (`drafts/halving_t6_prod_v7_n610_20261220.log`,
(half, HalfCert) interface bug, since fixed). This is a
driver-regression landing, not a new cond2 row and closes
nothing new. **t10 v7 prod regression N=1340 complete**
(header; RESULT+EXIT:0 landed, verifier ok=0 per the
mismatch, since cleared by verify2 ok=1, header); t10 remains GRH-conditional ambient.
**t18 v3 full-basis cond1=1 at s=11=kerDim,
GRH-conditional** — RESULT rank=37 kerDim=11 threshold=15
slack=4 kerDimUpper=11 gate=PASS_threshold Md0ok=1
kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=37/37 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []] EXIT:0
(`drafts/pari_20261220_t18_selmer_v3.log`,
`drafts/t18_selmer_fast_v3.json`); verifier PASS
(0 errors, 3 warnings) VERIFY_EXIT:0
(`drafts/t18_v3_verify.log`). GRH-conditional ambient
only — bnfinit uncertified, certify owed, GRH not
removed, t18 not unconditional/closed, no cond2 row.
**t17 v3 full-basis cond1=1 at s=5=kerDim,
GRH-conditional** — RESULT rank=26 kerDim=5 threshold=14
slack=9 kerDimUpper=7 gate=PASS_threshold_iso_upper
Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0
certifyResult=0 sigma_rank=35/35 cond1=1 g0ok=1
isoUsed=2 depUsed=0 clgp=[1, [], []] EXIT:0
(`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
`drafts/t17_selmer_fast_v3.json`); verifier PASS
(0 errors, 4 warnings) VERIFY_EXIT:0
(`drafts/t17_v3_verify.log`). Honest slack vs
kerDimUpper=7 is 7; t17 likewise GRH-conditional only,
not unconditional/closed, no cond2 row.
**Cond1 unmeasured: none.** Every curve now has a
full-basis s=kerDim σ/cond1 reading quotable at v3
strength; t9's measured cond1=0 (genuine, below) remains
the special enlarged-Γ route, not an unmeasured curve.
Newest logs: `drafts/halving_t11_diag_v7_n4200_20261220.log`,
`drafts/stoll_q_t11_diag_v7_verify.log` (VERIFY_EXIT:1),
`drafts/halving_t10_prod_v7_n1340_20261220.log`,
`drafts/stoll_q_t{6,8,10}_v7_verify.log` (all VERIFY_EXIT:1)
(gp=`~/miniforge3/envs/sage/bin/gp` — use this full path,
`gp` is not on PATH; all START lines above comply).
*Friction: v7 driver and Q-verifier were versioned
independently — v7 deliberately dropped doubling
verification for HalfCerts but no verifier update was
queued with it, so four completed trees (t6/t8/t10/t11)
all fail verification on interface, not math; rule —
any driver acceptance-semantics change must land with
its verifier counterpart and a verify log in the same
slot, before the next tree runs. Kept: quote newest log
per curve only (check `*_retry_*`/driver sha256), prod-
path halve smoke coverage, and every PARI START line
naming `~/miniforge3/envs/sage/bin/gp` explicitly.*

**Halving driver v7 — gates (1)–(2) passed on t6/t8,
production use still main-scheduled:**
`drafts/stoll_halving_v7.py` (sha256 `5aacec3d…21a7f9`,
fixed) implements `drafts/halving_verify_fix_spec.md`:
halve acceptance by Stoll Prop. 5.1 hypothesis certificate
(u,v,w,r,s) plus quotient/Bézout witnesses, rechecked by
polynomial multiplication only, residuals certified zero mod 2^T
with residual abs_prec ≥ T, unified `HalfCert` also for
identity/squarefree-only halves, `doubling_verified=false`
exported explicitly; no Cantor double in acceptance or N pricing
(self-test cross-check only). v6 `drafts/stoll_halving.py` remains
the driver behind every cond2 row quoted below; v7 t6/t8
regressions reproduce the v6 Y exactly (header above) and
add no new row. Gates (spec §7, main-scheduled, one heavy CAS
at a time; nothing here authorises a v7 run): (1) §6 self-tests
pass, logged — **done** (17/17 EXIT:0, fix rerun above);
(2) toy + calibration + prod regression at priced N on
completed unconditional curves, Y/tree shape/pairing
vectors identical to v6 — **done on t6 (N=610) and t8
(N=1280)**, Y/Y_per_representative exactly equal (header);
(3) cross-validation diag — cert acceptance at every node
where v6 double acceptance held, any disagreement
fail-closed — not yet separately logged; t10 v7 N=1340
and t11 v7 diag N=4200 trees complete (header) but the
Q-verifier mismatch (ok=0, doubling-verified requirement
vs v7 HalfCert/`doubling_verified=false`) blocks gate
(3) discharge and any v7 quotable row until a v7-aware
verifier lands; (4) only then reprice
N ≥ T + max(L_half, L_Q+D0, L_pairing, L_cert) from a fresh diag —
v6 double-loss columns are void for v7 and must not be carried
over; t11 diag max loss 3958 at N=4200 prices no prod N
here, and the v6 t11 stop-and-report below stands for v6.

- **Exact statement:** H2 as in `README.md` / `lab/tree/R1.lean`:
  for all x y n, 2≤x → 2≤y → x≠y → 3≤n → Even n →
  repunit x 3 = repunit y n → repunit x 3 = 31 ∨ repunit x 3 = 8191.
  In desk letters: x^2+x+1 = R_{2t}(y), y small base; both known
  Goormaghtigh numbers have odd n, so H2 asserts no solutions.
- **State:** OPEN (2026-12-20 ~02:48 PST; `drafts/status_2217.md`
  swarm12 sheet plus swarm13/14/15 t6/t8/t4/t5 logs, the C19
  diag+production+verifier logs below, t5 production N=900,
  Coleman t8 p=3 Stage-1 export/validate logs, t10 v3, t9 v3,
  t11 v3, t12 v3, t14 v3, t15 v3 and t16 v3 GRH-conditional
  Selmer export/verify logs,
  `drafts/t9_cond1_adjudication.md` (t9 cond1=0 genuine, below),
  the t10 halving diag **and production** logs and both t11
  halving diag EXIT:4 logs (N=2100 and the N=4200 escalation,
  below in this bullet), and
  `drafts/estimate_rejudge5_20261220.md` (which predates the
  second t11 EXIT:4, below), superseding
  all earlier sheets and the dated updates below). Nothing here
  is a closure claim. Spectral tail unconditional
  (hg proved); bridge wiring Lean-checked as assembled (below).
  All Selmer matrices computed, kerDim at/under threshold on every
  curve (Branch B C7=1, C13=2, C19=6 with kerDimUpper=7,
  isoUsed=1; Branch A t6=3, t8=3, t9=4, t10=2, t11=4, t12=7,
  t14=6, t15=5, t16=3 with kerDimUpper=5, isoUsed=2, t17=5,
  t18=11; t19 reuses C19).
  Unconditional curves exactly t4 (ker1), t5 (ker2), C7 (ker1),
  t6 (ker3), t8 (ker3) — bnfcertify=1 each, schema-v2/v3
  verifier-PASS ker bounds; C13/C19/t9–t18 GRH-conditional.
  Full-basis (s=kerDim) σ/cond1 quotable only where exported so:
  C19 (s=6, GRH=1), t6/t8 v3 (s=3), t5 v3 (s=2), t4 v3 (s=1=kerDim),
  t9 v3 (s=4, cond1=0 genuine, below), t11 v3 (s=4, cond1=1,
  below), t12 v3 (s=7, cond1=1, below), t14 v3 (s=6, cond1=1,
  below), t15 v3 (s=5, cond1=1, below), t16 v3 (s=3, cond1=1,
  isoUsed=2, below); cond1 unmeasured: t17/t18 (header above),
  **t10 v3 (s=2, GRH-conditional)** — RESULT rank=37 kerDim=2
  threshold=7 slack=5 kerDimUpper=2 gate=PASS_threshold Md0ok=1
  kerEqD0=0 certifyMode=0 certifyResult=0 sigma_rank=21/21
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] EXIT:0
  (`drafts/pari_20261220_t10_selmer_v3.log`,
  `drafts/t10_selmer_fast_v3.json`); verifier PASS (0 errors,
  3 warnings: GRH-conditional class/units, fieldDisc large
  cofactor, quadpair/divpoly exporter-asserted) VERIFY_EXIT:0
  (`drafts/t10_v3_verify.log`). This is a GRH-conditional
  full-basis export only — bnfinit uncertified, certify owed,
  GRH not removed, t10 not unconditional/closed;
  **t11 v3 (s=4=kerDim, GRH-conditional) cond1=1** —
  RESULT rank=22 kerDim=4 threshold=8 slack=4 kerDimUpper=4
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certifyMode=0
  certifyResult=0 sigma_rank=23/23 cond1=1 (kerSigmaDim=0)
  g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] EXIT:0
  (`drafts/pari_20261220_t11_selmer_v3.log`,
  `drafts/t11_selmer_fast_v3.json`); verifier PASS (0 errors,
  2 warnings: GRH-conditional class/units, quadpair/divpoly
  exporter-asserted) VERIFY_EXIT:0, sigmaCols=4=kerDim s=4
  (`drafts/t11_v3_verify.log`). Full-basis cond1 row only at
  that strength — GRH-conditional ambient, bnfinit
  uncertified, certify owed, GRH not removed, no t11 cond2
  claim here, closes nothing — never t11/Branch A/H2 closed;
  **t12 v3 (s=7=kerDim, GRH-conditional) cond1=1** —
  RESULT rank=32 kerDim=7 threshold=9 slack=2 kerDimUpper=7
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certifyMode=0
  certifyResult=0 sigma_rank=25/25 cond1=1 (kerSigmaDim=0)
  g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] EXIT:0
  (`drafts/pari_20261220_t12_selmer_v3.log`,
  `drafts/t12_selmer_fast_v3.json`); verifier PASS (0 errors,
  3 warnings: GRH-conditional class/units, fieldDisc large
  cofactor, quadpair/divpoly exporter-asserted) VERIFY_EXIT:0,
  sigmaCols=7=kerDim s=7 (`drafts/t12_v3_verify.log`).
  Full-basis cond1 row only at that strength —
  GRH-conditional ambient, bnfinit uncertified, certify owed,
  GRH not removed, no t12 cond2 claim here, closes nothing —
  never t12/Branch A/H2 closed;
  **t14 v3 (s=6=kerDim, GRH-conditional) cond1=1** —
  RESULT rank=41 kerDim=6 threshold=11 slack=5 kerDimUpper=6
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=29/29 cond1=1
  (kerSigmaDim=0) g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]
  EXIT:0 (`drafts/pari_20261220_t14_selmer_v3.log`,
  `drafts/t14_selmer_fast_v3.json`); verifier PASS (0 errors,
  3 warnings: GRH-conditional class/units, fieldDisc large
  cofactor, quadpair/divpoly exporter-asserted) VERIFY_EXIT:0,
  sigmaCols=6=kerDim s=6 (`drafts/t14_v3_verify.log`).
  Full-basis cond1 row only at that strength —
  GRH-conditional ambient, bnfinit uncertified, certify owed,
  GRH not removed, no t14 cond2 claim here, closes nothing —
  never t14/Branch A/H2 closed; unpriced by rejudge5 below,
  do not move the headline for it here;
  **t15 v3 (s=5=kerDim, GRH-conditional) cond1=1** —
  RESULT rank=33 kerDim=5 threshold=12 slack=7 kerDimUpper=5
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=31/31 cond1=1
  (kerSigmaDim=0) g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]
  EXIT:0 (`drafts/pari_20261220_t15_selmer_v3.log`,
  `drafts/t15_selmer_fast_v3.json`); verifier PASS (0 errors,
  3 warnings: GRH-conditional class/units, fieldDisc large
  cofactor, quadpair/divpoly exporter-asserted) VERIFY_EXIT:0,
  sigmaCols=5=kerDim s=5 (`drafts/t15_v3_verify.log`).
  Full-basis cond1 row only at that strength —
  GRH-conditional ambient, bnfinit uncertified, certify owed,
  GRH not removed, no t15 cond2 claim here, closes nothing —
  never t15/Branch A/H2 closed; unpriced by rejudge5 below,
  do not move the headline for it here;
  **t16 v3 (s=3=kerDim, GRH-conditional, isoUsed=2) cond1=1** —
  RESULT rank=53 kerDim=3 threshold=13 slack=10 kerDimUpper=5
  gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=33/33 cond1=1
  (kerSigmaDim=0) g0ok=1 isoUsed=2 depUsed=0 clgp=[1, [], []]
  EXIT:0 (`drafts/pari_20261220_t16_selmer_v3.log`,
  `drafts/t16_selmer_fast_v3.json`); verifier PASS (0 errors,
  4 warnings: GRH-conditional class/units, fieldDisc large
  cofactor, quadpair/divpoly exporter-asserted, 2 iso witnesses
  maximal-isotropic completion ALGEBRAIC-B2a) VERIFY_EXIT:0,
  sigmaCols=3=kerDim s=3 (`drafts/t16_v3_verify.log`).
  Iso labels are load-bearing: quote kerDimUpper=5
  (=kerDim+isoUsed), not bare kerDim=3, and gate as
  PASS_threshold_iso_upper, never bare PASS_threshold.
  Full-basis cond1 row only at that strength —
  GRH-conditional ambient, bnfinit uncertified, certify owed,
  GRH not removed, no t16 cond2 claim here, closes nothing —
  never t16/Branch A/H2 closed; unpriced here, do not move
  the headline for it. Cond1 remains unmeasured at t17/t18
  (header above);
  **t9 v3 (s=4=kerDim, GRH-conditional) cond1=0 — genuine,
  adjudicated** (`drafts/t9_cond1_adjudication.md`) — RESULT
  rank=28 kerDim=4 threshold=6
  slack=2 kerDimUpper=4 gate=PASS_threshold Md0ok=1
  kerEqD0=0 certifyMode=0 certifyResult=0 sigma_rank=19/19
  cond1=0 (kerSigmaDim=1) g0ok=1 isoUsed=0 depUsed=0
  clgp order 2 EXIT:0
  (`drafts/pari_20261220_t9_selmer_v3.log`,
  `drafts/t9_selmer_fast_v3.json`); verifier PASS (0 errors,
  2 warnings: GRH-conditional class/units, quadpair/divpoly
  exporter-asserted) VERIFY_EXIT:0
  (`drafts/t9_v3_verify.log`). The 2026-12-19 t9 cond1=1 is
  **void, not contradicted**: that run restricted σ to
  ⟨d0⟩ (s=1, kerDim=4), so cond1 tested only σ(d0)≠0 — the
  same ⟨d0⟩-only failure as t4/t5/t6/t8 v2; M/ker/d0/witnesses
  and the σ body are identical across runs, the caller Bmat
  (s=1→s=4) is the sole σ-relevant diff. v3 finds a genuine
  extra ker σ direction v=(1,0,1,1) ∉ {0, d0Coords=(1,0,0,1)}
  (rank Σ=3; sigma_rank=19/19 is rankAug/test-row completeness,
  not rank Σ); basis/test-row/exporter artefacts ruled out in
  the adjudication. Quote t9 only as v3 + GRH-conditional +
  ker4/threshold6/slack2 + s=4 + cond1=0/kerSigmaDim=1 +
  verifier PASS (0/2); kerDim≤threshold unaffected. t9
  halving/cond2 stays blocked off this export — routes are
  enlarge Γ by a class with δ-image v, or Coleman true-Ann
  for t9 (separate sheets); do not launch t9 cond2 on this
  export. Standing caveats unchanged: GRH-conditional only,
  bnfinit uncertified, certify owed, GRH not removed,
  B2a/S1a pairing identification (adjudication §4 test B,
  raw-nfhilbert paircheck, not yet in logs — would upgrade
  pairing values, never the GRH label), closes nothing —
  never t9/Branch A/H2 closed. Stale cond1=1 shorthand at
  `drafts/branchA_t9t10_export_queue.md:26`,
  `drafts/lts_coleman_p5_bridge.md:24`,
  `drafts/lts_packaging_plan.md:29` is void, to strike on
  next docs fold-in (disjoint scopes, not edited here);
  t4/t5/t6/t8 v2 σ was ⟨d0⟩-only s=1, its cond1 void — v3
  re-exports discharge that blocker for all four (no t4 cond2
  claim; t5 cond2 below). Cond2: C13 PASS N=170 GRH=1; C7 vacuous; **C19
  production halving cond2=1, Q-verifier ok, GRH=1 isoUsed=1**
  (prod N=200/210 depth=1 |Y|=4 stable=1 constancy=mod8
  calib=1, EXIT:0, verifier ok=1 VERIFY_EXIT:0; quotable only
  at reprice §3.2 strength — cond2=1 modulo GRH ambient +
  ALGEBRAIC-B2a iso row at v=2, true span 17/18,
  kerDimUpper=7, + B2a/S1a pairing identification; never bare
  cond2=1, never C19/Branch B/H2 closed; prod Lmax=91 vs
  diag Lmax=93, below);
  **t5 production halving cond2=1, Q-verifier ok** (prod
  N=900/910 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1
  EXIT:0, `drafts/halving_t5_prod_v6_n900_20261220.log`;
  verifier ok=1 VERIFY_EXIT:0, `drafts/stoll_q_t5_verify.log`;
  halving log labels GRH=unknown, underlying t5 v3 Selmer
  certify=1 gives the unconditional ambient — carry both
  labels, no stronger wording; isoUsed=0; second kernel
  vector unidentified, never label it d3; supersedes the
  earlier diag ladder EXIT:4 ×3 as evidence; closes nothing —
  not t5/Branch A/H2 closed);
  **t6 production halving cond2=1, Q-verifier ok**
  (below; halving log itself labels GRH=unknown, underlying t6
  Selmer certify=1 — carry both labels, no stronger wording);
  **t8 production halving cond2=1, Q-verifier ok** (below;
  diagnostic N=1400 superseded as evidence by production
  N=1280; halving log labels GRH=unknown, underlying t8 Selmer
  certify=1 — carry both labels, no stronger wording);
  **t10 production halving cond2=1, Q-verifier ok (GRH=1,
  isoUsed=0)** (prod RESULT `stoll_q t=10 s=2 cond2=1
  tag=q_computed depth=4 |Y|=4 N=1340/1350 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` EXIT:0,
  `drafts/halving_t10_prod_v6_n1340_20261220.log`, export
  `drafts/stoll_q_t10_export.json` sha256 `e432f263…a2e2`;
  verifier `stoll_q_verifier t=10 s=2 rankSigma=2 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1` VERIFY_EXIT:0,
  `drafts/stoll_q_t10_verify.log`; first t≥9 production
  cond2 row, superseding as evidence the diag: toy/calib
  EXIT:0 at N=140, diag tree N=2000/2010 cond2=1 GRH=1
  EXIT:0, Lmax=1271, prod priced
  Np=ceil10(48+1271+15)=1340 per
  `drafts/t10_halving_diag_pricing.md`). Quotable only at
  that strength — never bare cond2=1; ambient is the
  GRH-conditional t10 v3 export above (bnfinit uncertified,
  certify owed, witness/fieldDisc warnings carried, GRH not
  removed); closes nothing — never t10/Branch A/H2 closed.
  **t11 halving diag EXIT:4, no cond2 row (GRH-conditional,
  s=4=kerDim, cond1=1 ambient above):** toy+calib PASS at
  N=150 (toy pass=1, calib=1, EXIT:0 each,
  `drafts/halving_t11_{toy,calib}_v6_20261220.log`), then
  diagnostic tree (no-PASS-claim, reps 4..32, floor T=52)
  N=2100 EXIT:4 (`drafts/halving_t11_diag_v6_n2100_20261220.log`,
  START 2026-12-20T10:23:02Z, preflight s=4 kerDim=4
  kerSigmaDim=0 rankSigma=4): FAIL stage=halve rep=16
  depth=1 path=root/D0 deg_a=10 min_abs_prec=1104
  loss_from_N=996 — no minimal monic w in deg 0..10 produced
  a verified half (deg_w=9/10 precision-exhausted, ill-
  conditioned Mumford/Cantor loss; root rep32 double loss
  1319 and depth1 rep32 pairing loss 1464 already in log).
  No cond2 RESULT, no export, no verifier row, no prod
  priced/run; EXIT:4 is the trust-floor/precision guard
  working, not a cond2 failure and not evidence for/against
  cond2 — never quote as t11 cond2=0/1, never t11/Branch
  A/H2 closed. **Second t11 diag EXIT:4 at N=4200 (the one
  priced escalation rung, `drafts/t11_diag_reprice.md`):**
  diagnostic tree N=4200 (START 2026-12-20T10:30:35Z, cap
  1800s, `--gp-timeout 600`, preflight s=4 kerDim=4
  kerSigmaDim=0 rankSigma=4, floor T=52, loss_budget=4148)
  EXIT:4 (`drafts/halving_t11_diag_v6_n4200_20261220.log`):
  FAIL stage=halve rep=32 depth=1 path=root/D0 deg_a=10
  min_abs_prec=2735 loss_from_N=1465 — pairing vector 0
  (class divisible), deg_w=10 candidate precision-exhausted
  (leading-coefficient abs_prec=6 < T=52), hidden loss
  ≥4194 (=4200−6 by the reprice §2 extraction rule; largest
  logged NODE loss 3570, rep16 depth1 double), saturated
  against budget 4148. Progress vs N=2100 is real but
  bounded: rep16 depth1 now halves (half loss 1374, double
  loss 3570) and the failure moved rep16→rep32 at the same
  depth; no RESULT, no export, no verifier row, no prod
  priced/run. Per the reprice sheet's pre-registered gate, a
  second EXIT:4 at budget 4148 falsifies the depth-4/
  increment forecast itself (depth>4, increments growing,
  or censoring excess >718) — **stop-and-report, no
  automatic ladder**: no further t11 escalation in-slot, no
  +60, never widen tolerance or silently extend caps; any
  next rung needs a fresh priced sheet / Jason
  machine-commitment decision. Still guard refusal, not a
  cond2 failure and not evidence for/against cond2 — never
  quote as t11 cond2=0/1, never t11/Branch A/H2 closed.
  Standalone C7/C13/t6/t8 cond2 finite layer
  Lean-checked EXIT:0, axioms propext-only on cond2_t6/t8
  (rest no axioms; below), finite-data ceiling
  only, not wired into curve_A/curve_B.
  **Coleman t8 p=3 Stage-1 D0 row exported + strict-validated**
  (export RESULT exit=0 schema=coleman_d0/v2 t=8 p=3
  gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
  prec=10 guard_prec=15 stable=1 ortho=1 elapsed=29.08 EXIT:0,
  `drafts/coleman_t8_p3_export_20261220.log`; self-tests EXIT:0,
  `drafts/coleman_t8_p3_selftest_20261220.log`; validator
  `PASS: gate certified on named row; FULL_STAGE1_EXPORT shape
  (Stage-1 until membership promotion)` EXIT:0, #C8(F3)=5 disks
  (2 known/gated), gate PASS_ALPHA0_UNIT α₀≡1 mod 3 winner_e=1,
  export sha256 `3beb4c57…a2c768`,
  `drafts/coleman_t8_p3_validate_20261220.log` /
  `drafts/coleman_t8_p3_logD0_export_v2.json`).
  Quotable only at that strength: Stage-1, necessary-not-
  sufficient, kernel_dim=13 is the D0 kernel (not Selmer
  kerDim=3), unconditional t8 Selmer ambient (ker3/threshold5);
  not true-Ann, no membership/identification promotion, no Lean
  Coleman instantiation, closes nothing — never t8/Branch A/H2
  closed. Validator PASS alone does not record the gate-audit
  Step D eyeball pins (`drafts/coleman_t8_p3_gate_audit.md` §3;
  basis_factor pairs/schema/branch/slice/gate_disks/c0/
  log_pointer unchecked by validator) — that check is not in
  the logs above, do not claim it done. Small-t
  t3 open; curve_A/curve_B theory fields, cond2 rollout, GRH
  removal and LTS packaging remain. BHV hypothesis as quantified
  is FALSE (Q=0); pronic BHV Q≠0 repair ready, not applied. No
  Left-to-Solve submission. Estimate 2026-12-20 ~02:31 PST
  (judgement, not measured;
  `drafts/estimate_rejudge5_20261220.md`):
  **~79% unconditional (range 73–85%) / ~52% LTS-submittable
  (range 46–58%)**, up from ~78%/~51% (rejudge4); net
  +1/+1 = +~1.5 (t12 v3 full-basis s=7=kerDim cond1=1
  GRH-conditional, largest-s reading yet, pre-registered
  trigger scored slightly above band) − ~0.5 (first t11
  diag EXIT:4 at N=2100, conditioning/schedule cost only —
  pre-registered non-move for cond2) since rejudge4, so do
  not move it again for those, never re-count t10 prod/
  t11 cond1/t9 genuine (priced in rejudge4), and never
  quote t12 cond1 as a cond2 row or GRH removal. It
  explicitly does **not** count the second t11 diag EXIT:4
  at N=4200 above (in flight at writing, no RESULT/EXIT
  then): that landing is therefore **unpriced by
  rejudge5** — do not quote ~79%/~52% as post-second-EXIT:4.
  Rejudge5 §4 pre-registered it as a down-trigger
  (−~1, stop-and-report branch: conditioning model wrong
  at s=4, reprices all s≥4 trees), so a fresh re-judge is
  owed before the headline moves; EXIT:4 remains a guard
  refusal, not a genuine t11 prod cond2 failure, and no
  t11 diag/prod credit is taken here.
  Caps: t9 rescue execution (known-blocked curve, D1
  existence/search + driver generalisation unbuilt),
  Branch A cond2 rollout completion + conditioning (prod
  rows t≥9 now 1, t10 only; t11 second diag EXIT:4 at
  N=4200, stop-and-report, above; t12 s=7 / t18 s=11 trees
  untested and budget-suspect),
  cond1 hazard at remaining full-basis GRH curves
  (softened by t12 s=7, t14 s=6 and t15 s=5 passes; cond1
  unmeasured t16 (s=3) / t17 (s=5) / t18 (s=11), t18
  the only non-iso curve beyond measured precedent,
  t16/t17 iso hazard),
  scaling past t=13 unpriced, t4 cond2 still open,
  t9 cond1=0 genuine — halving blocked, enlarged-Γ/Coleman
  route owed (above),
  C19/t5 cond2 finite layers not yet in
  standalone Lean bridge (C7/C13/t6/t8 only), Coleman
  Stage-1 only (t8 p=3; no true-Ann/membership promotion/Lean
  instantiation, Step D eyeball pins unrecorded), GRH removal
  untouched (t9–t12/t14/t15 v3 exports are GRH-conditional, certify owed;
  C13 δ_unit=0, class half
  still open per `drafts/status_2217.md`), LTS theory fields
  B1/B2/C1/C2.
- **Head:** `14cc796` (committed+pushed 2026-12-19 21:51 PST on
  Jason's instruction for that commit), plus uncommitted post-head
  work (`h2_spectral_bridge_full.lean` modified vs head; drafts/).
  Nothing further committed/pushed/submitted without Jason approval.
  Pins: Lean v4.34.1, Mathlib `d13f23b7`, openai/math `d8a83e95f278`.
  Submission pin is Lean v4.33.1; do not mix pins.
- **Last verified checks (in-repo logs):**
  Bridge wiring `h2_spectral_bridge_full.lean` EXIT:0, 84s,
  axioms clean (`drafts/check_20261219_bridge_wiring.log`; olean
  sha256 pins `drafts/check_20261219_bridge_wiring_oleans.log`):
  t≤21 and t=20 (y<1.8×10^6) / t=21 (y<12800) height-bound wiring
  checked as assembled; only unused-`ring` linter warnings
  (:3124, :3209). Does not close H2 (theory fields below).
  `h2_spectral_hg_full.lean` EXIT:0 (`h2_spectral_hg_check.log`):
  `hg_proved`, `t_le_22_unconditional`, `t_le_21_unconditional`,
  standard axioms; tail unconditional on 4∣y, y>2000,
  y%12∈{0,8}, t≥6; t=22 eliminated (finite certs EXIT:0).
  t20/t21 finite certificate EXIT:0, 101s. GateCert3 finite part
  EXIT:0 (`drafts/check_20261219_gatecert3_v3.log`); shape/vanishes
  theory remains.
  Selmer RESULT lines in `drafts/pari_20261219_*_selmer_fast*.log`
  and the export logs below; kerDim ≤ threshold everywhere.
  C19 export2 RESULT rank=46 kerDim=6 sigma_rank=39/39 cond1=1
  isoUsed=1 GRH=1, EXIT:0 (`drafts/pari_20261219_c19_selmer_export2.log`),
  verifier PASS (0 errors, 4 warnings), VERIFY_EXIT:0
  (`drafts/c19_verify.log`): GRH-conditional, kerDimUpper=7;
  warnings (fieldDisc cofactor, quadpair/divpoly
  exporter-asserted, iso) carried. First C19 run died no
  RESULT/EXIT/JSON — not evidence. t6/t8 v3 full-basis exports
  RESULT + EXIT:0, certify mode=2 result=1, verifier PASS
  VERIFY_EXIT:0 (`drafts/pari_20261220_t{6,8}_selmer_v3.log`,
  `drafts/t{6,8}_v3_verify.log`): t6 ker3=threshold slack0
  depUsed=1, 1 quadpair warning; t8 ker3 threshold5 slack2,
  2 warnings. t5 v3 full-basis RESULT + EXIT:0, certify=1,
  verifier PASS (`drafts/pari_20261220_t5_selmer_v3.log`,
  `drafts/t5_v3_verify.log`): ker2=threshold slack0, s=2,
  sigma_rank=11/11 cond1=1, 1 quadpair warning; halving diag
  ladder exhausted EXIT:4 ×3, no cond2 (below).
  **t4 v3 PASS:** `drafts/pari_20261220_t4_selmer_v3.log`
  `RESULT t4_selmer schemaVersion=2 rank=13 kerDim=1 threshold=1
  slack=0 kerDimUpper=1 gate=PASS_threshold Md0ok=1 kerEqD0=1
  certOk=1 certifyMode=2 certifyResult=1 sigma_rank=9/9 cond1=1
  g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]
  json=drafts/t4_selmer_fast_v3.json` + `EXIT:0`;
  `drafts/t4_v3_verify.log`: CERTIFIED (mode=2, result=1),
  sigmaCols=1=kerDim, ambientDim=14 rank(M)=13 kerDim=1
  threshold=1, `PASS (0 errors, 1 warnings)`, `VERIFY_EXIT:0`
  (standing quadpair warning). Uniformity re-export done; no
  t4 cond2/halving claim. t4/t5/t6/t8 v2 σ was ⟨d0⟩-only s=1 —
  v2 cond1/sigma_rank void, never quote; quote s alongside
  kerDim, sigmaCols must equal kerDim. C13 finite
  data verifier-PASS post f-truncation fix, GRH-conditional,
  omitted prime [269] justification owed. Cond2: C13 PASS
  N=170/180, Q-verifier ok, GRH=1; N=130 EXIT:4 trust floor
  working. C7 cond2 vacuous, N=90/100 validation GRH=0.
  **C19 cond2=1 production, verified (GRH=1, isoUsed=1):**
  toy PASS (`drafts/stoll_q_c19_toy_20261220.log`,
  s=6=kerDim, floor T=84, pass=1, EXIT:0 after a first
  EXIT:127 launch failure — `/usr/bin/time` absent, no CAS ran,
  restarted under python RSS wrapper) and calib PASS
  (`drafts/stoll_q_c19_calib_20261220.log`, calib=1, EXIT:0),
  then diagnostic tree N=500 no-PASS-claim
  (`drafts/halving_c19_diag_v6_n500_20261220.log`, preflight
  s=6=kerDim kerSigmaDim=0 floor T=84 reps=[4,12,20,28])
  `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1
  |Y|=4 N=500/510 stable=1 constancy=mod8 calib=1 GRH=1
  isoUsed=1` + `EXIT:0`, elapsed 719.5s, LMAX 93 over 94
  nodes, diag export `drafts/stoll_q_c19_diag_v6_n500_export.json`
  (sha256 `5c3c14f2…29c29` per prod log header). Diag labelling
  is carried despite the q_computed tag (t8 N=1400 convention):
  this RESULT prices production, it is not a quotable C19
  cond2 row. Production priced Np=ceil10(99+Lmax)=200
  (`drafts/c19_halving_reprice.md` §3.2; N=230/240 void) and
  run (`drafts/halving_c19_prod_v6_n200_20261220.log`,
  START 2026-12-20T09:47:03Z, preflight s=6=kerDim
  kerSigmaDim=0 floor T=84 loss_budget=116 reps=[4,12,20,28])
  `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1
  |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1
  isoUsed=1` + `EXIT:0`, elapsed 700.3s, export
  `drafts/stoll_q_c19_export.json` (sha256 `362d96ad…542a2`);
  `drafts/stoll_q_c19_verify.log`: `RESULT stoll_q_verifier
  t=19 s=6 rankSigma=6 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1` + `VERIFY_EXIT:0` (verify log carries no
  export sha pin — weaker pinning than t6/t8, note only).
  **Lmax 91/93:** prod `LMAX 91` over 94 nodes vs diag
  Lmax=93; the pre-registered gate wording expected prod
  Lmax = diag 93, actual is 2 lower, so N=200 priced off 93
  retains its margin (ceil10(99+91)=190 ≤ 200) — record as
  ≤, not equality, and do not reprice downward off prod.
  Quotable only at reprice §3.2 strength: cond2=1 modulo
  GRH ambient (GRH=1, underlying C19 Selmer GRH-conditional,
  kerDimUpper=7) + ALGEBRAIC-B2a iso row at v=2
  (isoUsed=1, true span 17/18) + B2a/S1a pairing
  identification; never bare cond2=1, never unconditional,
  never C19/Branch B/H2 closed. C19 not yet in standalone
  cond2 Lean bridge. Branch A
  halving history (superseded, not evidence for cond2): t6
  N=100/140/180, t8 N=120/160/200 EXIT:4 guard/precision
  (`drafts/halving_t{6,8}_v3_20261220.log`), t6 N=260 diagnostic
  EXIT:4 depth1/rep16 (`drafts/status_2217.md`); tolerance/caps
  were not widened, repricing was per-node/per-rep loss.
  **t6 cond2=1 production, verified:**
  `drafts/halving_t6_prod_v6_n610_20261220.log` (preflight s=3=
  kerDim, kerSigmaDim=0, floor T=32) `RESULT stoll_q t=6 s=3
  cond2=1 tag=q_computed depth=4 |Y|=4 N=610/620 stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0` + `EXIT:0`,
  export `drafts/stoll_q_t6_export.json`;
  `drafts/stoll_q_t6_verify.log` pins that export (sha256
  `9a4964c4…a3144`) with `RESULT stoll_q_verifier t=6 s=3
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`
  + `VERIFY_EXIT:0`. GRH=unknown is the halving log's own label
  and is carried as-is; do not restate this as an unconditional
  cond2 theorem or as H2 progress beyond one Branch A curve.
  **t8 cond2=1 production, verified:**
  `drafts/halving_t8_prod_v6_n1280_20261220.log` (preflight
  s=3=kerDim, kerSigmaDim=0, floor T=40; first attempt
  truncated/no EXIT, rerun same N=1280 in same log)
  `RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4 |Y|=4
  N=1280/1290 stable=1 constancy=mod4 calib=1 GRH=unknown
  isoUsed=0` + `EXIT:0`, export `drafts/stoll_q_t8_export.json`;
  `drafts/stoll_q_t8_verify.log` pins that export (sha256
  `fca3a3c1…57fb9`) with `RESULT stoll_q_verifier t=8 s=3
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`
  + `VERIFY_EXIT:0`. GRH=unknown is the halving log's own label
  and is carried as-is; do not restate as an unconditional
  cond2 theorem. Prior diagnostic N=1400
  (`drafts/halving_t8_diag_v6_n1400_20261220.log`, verifier ok)
  is superseded as evidence, not the quoted row.
  **t5 halving diag ladder exhausted, no cond2:** toy+calib
  PASS (`drafts/halving_t5_{toy,calib}_v6_20261220.log`, s=2=
  kerDim, floor T=28, calib=1, EXIT:0), then diagnostic tree
  (no-PASS-claim, reps 4..32) EXIT:4 at every rung —
  N=460 depth1/rep16 halve loss213, N=500 (rerun1/2) depth1/
  rep16 loss214, N=590 (rerun2/2) depth1/rep32 loss304
  (`drafts/halving_t5_diag_v6_n{460,500,590}_20261220.log`).
  No cond2 RESULT, no export, no verifier row; EXIT:4 is the
  trust-floor guard working, not a cond2 failure and not
  evidence for/against cond2. Ladder (max 2 reruns) is spent:
  stop and reprice from logged per-rep halve/double candidate
  loss (pairing Lmax alone underprices — rep32 pairing loss304
  was already visible at N=460) before any further t5 run;
  never widen tolerance or silently extend the ladder.
  Standalone cond2 finite layer `drafts/h2_stoll_cond2_bridge.lean`
  (now C7/C13/t6/t8) EXIT:0 10s
  (`drafts/check_20261220_cond2_bridge_t6t8.log`, sha256
  `2f5b94d1…231`; earlier C7/C13 v3 EXIT:0 1s
  `drafts/check_20261219_cond2_bridge_v3.log`, audited
  `drafts/cond2_v3_audit.md`), axioms EXIT:0
  (`drafts/check_20261220_cond2_t6t8_axioms.log`: cond2_t6/
  cond2_t8 + excluded variants propext-only, cond2_c13 pair
  propext-only, all other listed shape/cond1/ker/sigmaD0/
  enumeration rows no axioms); finite Bool-data
  ceiling, not wired into curve_A/curve_B, S1a/S1c/S1b + C13
  GRH remain.
  Fast GP Hilbert helper calibrated at C13 EXIT:0 38.1s. Coleman
  validators self-test PASS (t8 p3, t6 p5); no real Coleman row.
  Certify expiries EXIT:124 (expiry, not success): C13
  full+quotient @3600s; t9–t12 full, t9 quotient+diag @900s.
  Caps are not silently extended.
- **Open obligations:** see `OBLIGATIONS.md` (86 extracted rows +
  evidence annex; rows 87–160 still drafted, unmerged).
  Critical path: Branch A cond2 rollout t9–t18 as GRH allows,
  priced per curve from measured per-node loss (t6 production
  N=610, t8 production N=1280 are the current price points, not
  a scaling law);
  C19 cond2 production + verifier (diag done: toy+calib PASS,
  diag N=500 depth=1 |Y|=4 Lmax=93 no-PASS-claim; prod N=200
  launched, RESULT/EXIT/verifier pending per
  `drafts/c19_halving_reprice.md` §3.2 gate; N=230/240 void;
  isoUsed=1, kerDimUpper=7, GRH=1 labels carried); t4 halving
  not run, t5 diag ladder exhausted EXIT:4 ×3 — reprice owed
  before any rerun (v3 full-basis cond1 in hand, no t4/t5
  cond2 claim); cond2
  finite-layer identification/wiring gates (audit ceiling:
  transcribed lists only); real Coleman row (t6 p5 / t8 p3);
  small-t t3; GateCert3 shape/vanishes + pronic BHV repair +
  assembly wiring; GRH removal t9–t18/C13/C19 via δ≤slack
  through `drafts/certify_one.gp` only; LTS packaging (theory
  fields B1/B2/C1/C2; R3 keep H1–H4). [269] justification owed.
  Stage-1 Branch B gate rows necessary-not-sufficient; P₀ gate
  is α₀-unit / c_e Newton polygon (j0 insufficient). Iso rows
  C19 (1), t16 (2), t17 (2) not critical-path (kerDimUpper well
  under thresholds).
- **Next action:** 1 C19 production halving N=200 already
  launched — await RESULT/EXIT in
  `drafts/halving_c19_prod_v6_n200_20261220.log`, then
  Q-verifier in the same slot (`drafts/c19_halving_reprice.md`
  §3.2 gate: prod Lmax must equal diag Lmax=93; no C19 cond2
  quote before prod RESULT + verifier PASS; one heavy CAS at
  a time; EXIT:4 = stop and reprice, never widen tolerance);
  and t5 reprice from the exhausted diag ladder's per-rep
  halve/double loss.
  t6/t8 production cond2 + Lean finite layer done
  (above); wiring/identification still owed, not closure. 2 t4 halving decision/run and repriced t5
  production (v3 exports in hand; no cond2 quote before
  RESULT + verifier).
  3 cond2 rollout t9–t18 + Lean transcription per
  `drafts/lean_cond2_wiring_plan.md` (C7 tag `im_eq_pi2Gamma`;
  C13 must not shrink curve_B unconditionally while GRH=1).
  4 real Coleman row. 5 small-t t3. 6 GateCert3 theory → pronic
  repair → assembly. 7 GRH removal δ≤slack. 8 LTS packaging.
  Lean checks serialized, main agent only; no Magma licence —
  Stoll σ + parity + Mumford sieve is the generator route.
  Nothing committed/pushed/submitted without Jason approval.
- **Definition of done:** exact statement kernel-checked, no sorry,
  standard axioms only, minimal imports, pushed with detailed
  message and Jason approval, then Left-to-Solve submission.

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled in README, plan.md, and Lean structures. GRH-conditional computations are hypotheses, never absorbed. No run counts without a RESULT line + named artifact in the same
log — EXIT:0 alone is never quoted as PASS, a dead run with no
RESULT/EXIT is not evidence, and exporter logs end with the
verifier verdict. A verifier/cond2 PASS never upgrades GRH.
σ/cond1 is quoted only with its basis width s, and only when
s=kerDim (full kerBasis, d0Coords in that basis); an s=1 ⟨d0⟩-only
σ is never cond1, however green its RESULT/verifier lines look.

## Update 2026-12-19 (agents.md + 10-agent swarm, uncommitted)
- `agents.md` created: swarm coding/research/everything besides Lean
  checks with 10 agents, disjoint scopes; Lean checks strictly
  serialized, one at a time, main agent only; update all relevant
  .md files on material changes; minimal Mathlib imports only;
  self-improving loop (observe friction, log trouble, write rule,
  apply in next swarm briefs, measure, keep/revise/prune; friction
  footer in every swarm report).
- Priority audits vs brief (drafts/branchA_landscape.md,
  drafts/branchB_wall1.md, drafts/md_consistency.md,
  drafts/lts_lint_audit.md, drafts/check_env_plan.md,
  drafts/obligations_rows.md): C7/C13/C19 Selmer, bnfcertify,
  root_data, fake-Selmer dims and Assembly v14 data are NOT in this
  repo at `1c3418e`; plan.md still lists Selmer reconnaissance as
  next work. Brief constants 42/39.44/-0.391 do not appear in repo.
- C19 height bound: existing adapter constants at q=7/4 already give
  log y ≤ 35.553 < 36 at t=19 (stronger than brief log y < 42);
  (c,d)=(19,18) is the existing d=c-1 diagonal. Corollary
  `log_y_lt_36_of_t_eq_19` (+ <42 form) inserted into all four
  spectral copies 2026-12-19 and CHECKED EXIT:0 in adapter
  (57s), adapter_v2 (44s), bridge_full (66s), standard axioms
  (drafts/check_20261219_h2_spectral_*.log,
  drafts/check_20261219_c19_axioms.log). The hg_full copy plus its
  unconditional wrappers are UNCHECKED here: hg_full needs the
  798-module closure, not built on this machine. Height bound only; C19 not
  closed. q=1.737 not adopted (hardcoded q=7/4 constants; gain ~0.2).
- R3 leaf split written to
  `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`
  and glue CHECKED EXIT:0 (7s, parent module stubbed with repunit
  + R1.H2 statement from lab/tree/R1.lean; standard axioms;
  drafts/check_20261219_r3_glue.log, _r3_axioms.log). One rewrite
  fix (t+t vs 2*t) was needed. Not checked at submission pin
  v4.33.1 and not submitted.
  H1 tail t≥23 slice, H2 branch A y%12=0 6≤t≤22, H3 branch B
  y%36=20 t∈{7,13,19}, H4 y%4=2 ∨ y≤2000 ∨ t≤5. R1/R2 already
  exist, so R3 is the last reduction slot; no submission without
  Jason approval. Leaf 1 and y≤2000 part of H4 have repo proofs
  that cannot currently be embedded in a single LTS file.
- C7 cert structures in `h2_c7_certs.lean`, CHECKED EXIT:0 (9s,
  no warnings, standard axioms; drafts/check_20261219_h2_c7_certs.log,
  _c7_axioms.log), uninstantiated: five cert structures + finite
  layer (point counts #C7(Fp)=3,4,5,10 for p=2,3,5,7 incl.
  infinity). Two probably-false bridge fields from the draft were
  replaced with consistency fields; basis maximality and unit
  generation remain external obligations, not formalized fields.
- 2612.03209 audit: Pham Hexagon v1 (17 Dec 2026, unrefereed)
  kills even n≥16 conditional on OpenAI Theorem 3.3 plus Hotta
  local bounds; covers C13 (y≤29) and C19 (y≤6) on those
  hypotheses. Theorem 3.3 is not formalized; full formalization
  is not a feasible single-file LTS route. Recommended: specialized
  Map-R leaf for n∈{26,38}, and first check whether the formalized
  cyclic inequality adapts to the D12 cover (margin positive
  n≥24 per Pham remark, unverified).
- Wall 1 reframing: if brief fake dims import as stated, Exact-3
  needs only dim ker ψ ≤ 7 (C13) / ≤ 10 (C19), not ker ψ = 0.
  Normalisation must be pinned on import. C13 has no spectral
  height bound (coefficient negative); sequence C13 data first.
- Check environment: Lean v4.34.1, Mathlib `d13f23b7` cache
  EXIT:0 on this machine; 7 OAI modules fetched at
  `d8a83e95f278` to ~/workspace/oai-lean and built EXIT:0 each.
  `h2_check.sh` added: serialized single-file check with log
  header (head, pins, LEAN_PATH, memory, elapsed, exit).
  hg_full needs the 798-module closure and is not to be attempted
  here without Jason decision.
- Head `1c3418e` is on origin. Jason decision 2026-12-19: leave
  uncommitted until the two walls are finished.

## Walls swarm 2026-12-19 (10 agents, drafts/wall*.md, d12*.md)
- Field data computed exactly (sympy, scripts in drafts):
  C7 disc(g14)=2^24·17·30337082355658157, index 64, integral
  basis 1..z^6,z^7/2..z^12/2, d_K=2^12·17·P, signature (1,6),
  ramified {2,17,P}, 2 totally ramified. Class group NOT computed.
  C13 disc=2^48·269^2·538073·1167482317·3456875449·140841385373621
  fully factored, signature (1,12), irreducible by Newton polygon
  at 2 (totally ramified), index divisible by 2, 269 status open.
  C19 disc=2^72·433·467·22259·393611657377·P51 fully factored,
  signature (1,18), odd index part 1, five odd ramified primes,
  2-adic maximal order open. At most 6 ramified rational primes
  each; brief large-unfactored-cofactor obstruction does not
  apply to these polynomial discriminants.
- Fake/psi reconstruction (drafts/wall1_fake_selmer_reconstruction.md):
  nothing defined in repo; standard Schaefer shape targets
  Cl_{K,S}[2], ker psi=0 strictly weaker than Cl_K[2]=0, D0 anchor
  delta(D0)=-z, N(-z)=4. Brief equivalence ker=0 iff Cl[2]=0
  flagged unproved. Normalisation N0-N6 must be pinned; C7
  calibration protocol given.
- Ker bound routes: unconditional routes 3-8 give kills or
  conditionals only. Most feasible: GRH-conditional Bach/Grenie-
  Molteni presentation bound for Cl_{K,S} 2-rank (presented rank
  <=7/10 suffices, no bnfcertify/saturation). Whether GRH-labelled
  Wall 1 is acceptable is a Jason decision. Shafarevich/GS gives
  <=9/<=10 but tower finiteness unproved at these root discs.
- D12 transfer verdict: NO direct transfer of formalized cyclic
  inequality (Shape square|hex only, slope max 0.7366 < 0.7669
  needed C13, Hotta p=2,3 bounds missing, worst-case beta3).
  Map-R leaf dominates D12 leaf; both conditional.
- Wall 2 designs: Coleman bridge 3 layers, exactly 3 labelled
  fields C1-C3 tied to concrete matrices/series, finite layer
  decide+kernel. Selmer bridge: Mathlib HAS K(S,n) Selmer group
  (RingTheory/DedekindDomain/SelmerGroup.lean) but exact sequence
  and finiteness are TODO there; F2KernelCert projection-identity
  design proves kernel dim upper bound by 3 matrix identities.
  General-t cert draft (drafts/wall2_cert_general_draft.lean.txt,
  404 lines, unchecked): selmerDim=fake+ker, fake+ker<=t-3 slack
  form, no classNumber=1 asserted.
- Assembly plan gates G0-G6 in drafts/wall_assembly_plan.md;
  bnfcertify(bnf,1) quotient variant flagged verify-direction-first.
- PARI/gp 2.15.4 installed 2026-12-19. C7 nfinit confirms sympy:
  disc 2112431718589188788224, index 64, sign (1,6)
  (drafts/pari_20261219_c7_nfinit.log). C7 bnfinit 66ms:
  clgp trivial, 6 fundamental units, reg 530620.53
  (drafts/pari_20261219_c7_bnfinit.log). C7 bnfcertify=1 in 3.8s
  (drafts/pari_20261219_c7_bnfcertify.log): h_K=1 CERTIFIED
  unconditional for C7 field, brief claim now evidenced.
  C13 nfinit 69ms: disc 5131276625031220962583755683685140497929601024
  =2^24*538073*1167482317*3456875449*140841385373621, index
  1101824, sign (1,12); 269 does not divide field disc (index
  prime, unramified). C13 bnfinit 1.1s: clgp trivial, 12 units,
  GRH-conditional (bnfinit default GRH-rigorous) until bnfcertify
  (drafts/pari_20261219_c13_bnfinit.log). If certified, Cl[2]=0
  and Wall 1 C13 collapses to fake-Selmer normalisation + local
  matrices. C19 nfinit 292ms disc=2^36*433*467*22259*393611657377*P51,
  index 262144=2^18, sign (1,18); bnfinit 112.9s clgp trivial,
  18 units, GRH-conditional until bnfcertify
  (drafts/pari_20261219_c19_bnfinit.log). C13 index=2^12*269.
  bnfcertify C13 running main-agent serial CAS.

## Update 2026-12-19 overnight (hg + t22 verified)
- hg closure build 798/798 EXIT:0 (build log outside repo;
  in-repo evidence `h2_spectral_hg_check.log`).
- `h2_spectral_hg_full.lean` CHECKED EXIT:0: `hg_proved`,
  unconditional t≤22 / t≤21 (log y ≥ 8.2), standard axioms only.
- `h2_t22_finite.lean` CHECKED EXIT:0: t=22 branch-A eliminated
  in 2000<y≤3640. Branch A remainder t∈{6..21}.
- Adapter v2 and bridge full CHECKED EXIT:0, bridge modulo
  labelled BridgeInputs.
- R1.H2 still OPEN: branch A t∈{6..21} / branch B t∈{7,13,19}
  finite curves, Zone 3 conditional, BHV labelled, assembly gaps
  (y≤2000 dispatch, t=22 wiring, 19 closed_small_52 pronic bases).

## Swarm 2 2026-12-19
- bnfinit default GRH-rigorous (not heuristic); bnfcertify(bnf,1)
  quotient direction verified: true Cl quotient of computed, so
  trivial computed + quotient-certify => h=1 unconditional.
  drafts/wall1_bnfcertify_semantics.md.
- C7 Selmer pipeline designed: S={2,3,17,P}, dim U_S=18, stacked
  18x18 rank17 ker=<d0> target, D0=-z, pairing local rows B2a.
- Wall2 drafts written unchecked: F2 kernel cert 150 lines,
  Coleman bridge 318 lines (lead_spec c0=0 strengthening noted).
- Branch A t6: disc -2^20*3^11*47*8995391, index96, sign(1,5),
  ramified {2,3,47,8995391}, threshold dim Sel<=3 zero slack.
- closed_small field as stated CANNOT discharge (pronic t>=2521
  vs tail y>2000); restate assembly + pronic_large_t BHV field.
  Coverage otherwise exact. hensel_split module missing.
- EMW D12 constants primary-located, K2 pass, K1 normalization
  corrected C0/R*=3.215, derivation still owed.
- R3 imports 16->10 target, LTS lint clean, header stale.
- Obligations rows 87-160 drafted; Mathlib API inventory drafted.

## Swarm 3 + serialized checks 2026-12-19
- CHECKED EXIT:0: h2_selmer_kernel_cert.lean 4s, h2_coleman_exact3_bridge.lean 4s, h2_bridge_glue.lean 6s, h2_branchB_certs.lean 6s (logs drafts/check_20261219_h2_*.log). Fixes main-agent: Module.finrank, open scoped Matrix, abs_add_le+Ring.Abs import, NormNum.Prime, hCurveNat, noncomputable gPolyInt/Rat, decide counts dropped (stuck).
- C13 pipeline: dim U_S=45, M45 rank42 ker3 target; 269 model-bad unramified audit, enlarged-S variant pre-registered. C19: dim52 M52 rank46 ker6.
- Branch A t8-11 field data factored; 3-ramified t-specific.
- Coleman C7: p=2 outside Sage/BBK, integer rows are mod-2^prec reductions, tail form false as stated (amend tail=y*K,2|K or valuation form), p=3 fallback redesign.
- Rank>=1 witness -z nonsquare primes 29/19/11, J(Q)[2]=0 load-bearing.
- hensel_split fix option A rename, qadic namespace trap, bgk3 missing.

## Swarm 4–8 + serialized checks 2026-12-19 (~11:07–11:26 PST)
Focus instruction (Jason 2026-12-19): all efforts on closing H2,
critical path only; never stop, always a subagent working.
- CHECKED EXIT:0 (serialized, main agent): h2_coleman_p3_bridge.lean
  8s (drafts/check_20261219_h2_coleman_p3_bridge.log; p=3 bridge,
  endgame disk y≡2 mod 9, lead gate v3(c0)=0, labelled C1–C3, no
  Coleman data), h2_assembly_restatement.lean 4s
  (drafts/check_20261219_assembly_restatement.log; restated
  closed_small + pronic_large_t shapes compose, curve_A dispatch
  t≤21 + t22 pieces; fields labelled, not discharged),
  h2_t22_y4096_ext.lean 14s
  (drafts/check_20261219_t22_y4096_ext.log; t=22 branch-A finite
  range y≤3640→y≤4096, 8 new cases; not yet folded into
  h2_t22_finite.lean), h2_coleman_p5_bridge.lean 30s
  (drafts/check_20261219_h2_coleman_p5_bridge.log; p=5 multi-disk
  bridge, 3|t Branch A, two gate types, disk-dependent tail
  factor, labelled C1–C3, no data),
  h2_coleman_branchA_p3_bridge.lean 48s
  (drafts/check_20261219_coleman_branchA_p3_bridge.log; Branch A
  two-disk p=3 bridge, disks (0,0)/(0,−1) rational centres, lead
  gate ¬3∣c1, tail factor y*3, labelled C1–C3, no data).
  Earlier today also EXIT:0: F2 Selmer kernel cert, Coleman p=2
  bridge, bridge glue, general Branch B certs (Swarm 3 above),
  C19 log y<36 corollary, R3 glue (stubbed parent), h2_c7_certs
  uninstantiated interfaces.
- Assembly coverage machine-verified 970/970
  (drafts/closed_small_assembly_script.py, verifier PASS:
  538 frontier + 52 closed52 + 216 mod4 + 162 mod12=4 +
  2 prime-power; 323 literal dispatch cases generated).
  Wiring patch designed (drafts/assembly_wiring_patch.md):
  delete undischargable closed_small, add closed_small_assembly
  + labelled pronic_large_t, curve_A/curve_B_small t≤21,
  t22/log-split discharged inline. Not applied. hensel_split
  rename + h2_check extension patches designed, not applied
  (drafts/hensel_split_fix_patch.md,
  drafts/h2_check_extension_apply.md); hensel rename blocks
  checking pronic general-k bridge and Track B closure.
- BHV: BHVOddLehmerHyp as quantified is FALSE — Q=0
  counterexample (R,Q,ℓ)=(−1,0,15), repair added R≠c·Q but not
  Q≠0 (drafts/bhv_pronic_audit.md). Exact Q≠0 patch designed
  (drafts/bhv_q_repair_patch.md, h2_pronic_complete_bhv.lean:208
  + sole call site :231; concatenated _check copy must be
  regenerated/hand-patched identically), not applied. Pronic19
  does not need BHV: all 19 bases have non-Wieferich p∣2k+1,
  p≤89, already-formalized h2_pronic_universal_non_wieferich
  applies at sequence level. 19 is the count of bases, not an
  exponent (no Φ19/y^19 condition). Bridge is the missing piece:
  general-k closed forms drafted
  (drafts/pronic_general_k_bridge.lean.txt, unchecked, hensel
  blocked); orientation patterns all 134 classified PASS
  (drafts/pronic_orientation_generator.py: 38 k-split, 88 killed
  by class-group u-order, 8 patterns/4 splits survive to collapse
  certificates; u-order kills need a NEW Lean lemma, not in repo;
  correction p=79 not 13 at y=1560). pronic_large_t NOT discharged.
- Wall 1 exporters: drafts/c7_selmer_export.gp (18×18, ker⟨d0⟩
  target), c13 (45×45, ker3, 269 audit + enlarged-S fallback),
  c19 (52×52, ker6, GRH-CONDITIONAL flags),
  selmer_export_general.gp (parametrised t/S/threshold, schema v2,
  omitted model-bad primes exported) — all σ-patched
  (Stoll sigmaPairingMatrix, augmented columns; ambient-only rank
  gate 2t+1 unattainable, toy-verified) and GP parse-fixed
  (main()-wrap, hoisted defs, brace-wrapped helpers;
  definitions-load clean). General exporter validated end-to-end
  on t=3 toy only: kerDim=1, sigma_rank=7/7, cond1=1, g0ok=1.
  NO Selmer matrix computed on any real curve yet. Generic
  verifier drafts/generic_selmer_verifier.py self-test PASS
  (35 mutation tests caught); schema v2 only, per-t v1 exports
  fail loudly. User-supplied σ snippet audited, do not paste:
  valuation rows only, unit characters never computed, kernel is
  neither Selmer nor ker σ (drafts/user_sigma_snippet_audit.md);
  idealstar coordinates are a valid independent cross-check
  (t=3 toy: rank 7/7, G0 holds, ~70× cheaper marginal cost),
  nfhilbert pairing stays primary.
- Class groups: C7 h_K=1 CERTIFIED unconditional (bnfcertify=1,
  3.8s). C13/C19 clgp trivial GRH-CONDITIONAL; bnfcertify C13
  running since ~10:52 PST under timeout 3600 (expires ~11:52
  PST, drafts/pari_20261219_c13_bnfcertify.log shows clgp only);
  C19 certify not run, quotient-first queued. At most 6 ramified
  rational primes per Branch B curve; discriminants fully factored.
- Stoll bypass design (drafts/stoll_bypass_design.md): replaces
  generator search, not Coleman; Γ=⟨D0⟩ forced (torsion form
  provably fails, endgame local class = σ(d0)); cond1 ker σ⊆⟨d0⟩
  computable only because σ matrix now in exporters pre-run.
  Cassels–Tate naive matrix identically zero (reciprocity);
  parity cuts search: C13 one extra class forces rank 3, C19
  four extra force rank 6 but 5th still needed for finite index
  (drafts/cassels_tate_target.md, c13/c19_generator_search_design.md).
  MW generator span remains a gate wherever Stoll cond1 fails.
  Jason has no Magma licence (2026-12-19): RankBounds/TwoDescent
  escalation pruned.
- Sage 10.10 INSTALLED and working (conda env python=3.12;
  must run with PATH including ~/miniforge3/envs/sage/bin or gap
  is not found; sage_version import fixed to sage.version).
  Probe PASS (drafts/sage_probe_20261219.log, genus 6 curve
  constructed; Coleman methods live on HyperellipticCurve_padic_field
  after change_ring(Qp), not on QQ curve). Coleman integrals
  computed in probe on scaled monic model (x_desk=4X, W=4^t·V;
  h≠0 model and leading-coeff-4 model both NotImplemented in
  Sage): log D0 vector obtained (probe transcript, rerun to a
  repo log before citing values). Lead gate BLOCKED on method,
  not yet failed: endgame centre P* (y* Hensel R=3, x=1, W=3)
  lies in Weierstrass-residue disk mod 3 (W≡0 mod 3 on whole
  disk); coleman_integrals_on_basis to P* fails under both
  Frobenius (sqrt extension NotImplemented) and teichmuller
  (IndexError) algorithms (drafts/coleman_lead_probe_20261219.log).
  Next: boundary-point / tiny-integral route or subdisk centre;
  v3(c0)=0 neither passed nor failed.
- Branch A: field data t=6..21 complete except t=20 disc
  cofactor C70 composite unsplit (ECM gate, S not yet writable;
  drafts/branchA_t20_pipeline.md) and symbolic c3 (#primes above
  3) for 3|t curves t=6,15,18,21. Pipelines designed t=6,8,9,10,
  11,12,14,15,16,17,18,20,21 (drafts/branchA_t*_pipeline.md):
  threshold dim Sel ≤ t−3, unit bound t−2, ambient unit dim t —
  zero slack everywhere, ker>t−3 or Cl_S[2]≠0 likely kills route
  at that t; this is the main Branch A risk, not matrix size.
  Coleman: 3∤t p=3 two rational-centre disks, lead gate ¬3∣a0;
  3|t p=3 bad reduction, p=5 good, tiny #C(F5), multi-disk
  (t=12 Exact-3-shaped at p=5, t=15 backup p=11 Exact-3).
  Known points exactly (0,0),(0,−1),∞ known at every t
  (drafts/known_points_table.md; false (2,90) on C7 flagged,
  completeness is closure target, not claimed). Small-t:
  t=3 genus2 rank1 p=13 sieve+Coleman design, t=4/t=5 zero-slack
  export designs (ker≤1/≤2). No Branch A/small-t class, Selmer
  or Coleman data computed yet.
- Process: agents.md self-improving loop; ~60 friction footers
  synthesised (drafts/agents_rules_update_1121.md: brief checklists
  verbatim into briefs, repeat footer = brief-template defect;
  27 new rules drafted, agents.md itself not yet updated with
  them). Risk register drafts/h2_risk_register.md. CAS queue
  drafts/cas_queue_plan.md. Everything uncommitted; nothing
  pushed/submitted. H2 OPEN.

## Update 2026-12-19 11:52 PST
- C13 full bnfcertify EXIT:124 timeout 3600s (>1h deg25); C13 GRH-CONDITIONAL. No extension; quotient after C13 export.
- Q1 C7 Selmer export launched serialized timeout1800.
- Bridge_full constA=202/100 EXIT:0; t20 y<1800000, t21 y<12800 Branch A. Sweep cert next.
- C7 Coleman S-centred exact valuation resolves conflict; gate A(2) mod3 !=0 named row + Selmer s=1. t13/19 per-t row empirical.
- Valuation kill EXIT:0.
## Update 2026-12-19 13:05 PST
- t=20/21 Branch A CLOSED modulo assembly wiring: finite
  certificate h2_t20_t21_finite.lean (741 lines, generator
  drafts/gen_t20_t21_finite.py; t20 step 2460 via forcing
  primes 5/41, 19 survivors; t21 step 12, 24 survivors;
  witness primes <=59) CHECKED EXIT:0 in 101s
  (drafts/check_20261219_t20_t21_finite_v5.log). Combined with
  checked constA=202/100 height bounds in bridge_full
  (t20 y<1800000, t21 y<12800, EXIT:0), both curves close once
  wired into curve_A assembly. C70 ECM and degree-41 bnfinit
  are OFF the critical path permanently (parked, not deleted;
  revive only if wiring exposes a bound/interface mismatch).
  Fixes en route: set_option maxRecDepth 8192 scoped to filter
  decides, check requires 0<k (k=0/y=0 was the extra survivor),
  fin_cases for membership rcases, Ring import/omega.
- C7 Selmer export still NOT computed; s=1 not landed. Three
  runs: v1 FAIL beta span v=2 2/6 (valuation filter discarded
  infinity-disk fractional candidates; diagnosis
  drafts/c7_beta_span_diagnosis.md); v2 killed by runtime
  restart mid-beta-stage; v3 Patch A (infinity-disk families,
  fixed square test) TIMEOUT EXIT:124 at 1800s, still span 2/6.
  Root cause now identified as nfhilbert throughput, not
  candidates: thousands of calls, each rebuilding wild-ramified
  local structure at e=13, no precomputed structure accepted
  (drafts/nfhilbert_speed.md). Fast design ready
  (drafts/selmer_local_rows_fast.md): idealstar/ideallog
  coordinates once per generator/candidate + Gram matrix once
  per place, local rows by F2 dot product; export shape
  unchanged, verifier recomputes from exported coords/G.
  Gates: toy t=3 three-mode identical matrix -> C7 calibration
  with legacy spot-checks -> C13 -> C19. Implement + C7 rerun
  is the next CAS job. No matrix/kerDim/sigma-rank/cond1 from
  any run is quotable.
- C13 full bnfcertify EXIT:124 (>1h deg25); C13/C19 remain
  GRH-CONDITIONAL. Quotient certify after C13 export; no
  extension, no silent flag upgrade.
- Coleman C7: S-centred exact valuation v3(F_alpha(P))=m
  resolves probe conflict (survivor centres (3^k-1)/2 converge
  to S=-1/2); closure conditional on Selmer s=1 + one named
  primitive row A(2) mod 3 != 0. Generalisation to C13/C19
  audited (drafts/coleman_gate_general_t.md): Hensel roots
  verified, but dim(Ann) does not imply a row outside
  ker(A(2) mod 3) — per-t row existence empirical until D0
  log/sigma export (plan drafts/sage_logD0_t13_t19_plan.md).
  p=7 Branch B audited and rejected as route (multi-disk,
  slice evaporates; drafts/coleman_p7_branchB_audit.md).
- Valuation-kill Lean EXIT:0. Everything uncommitted; nothing
  pushed/submitted (Jason: leave uncommitted until both walls
  finished). H2 OPEN: Branch A t in {6..18} (t<=18 F(t)<0, no
  spectral height bound; Selmer/Coleman only), Branch B
  t in {7,13,19}, small-t, pronic/assembly wiring.

## Update 2026-12-20 00:32 PST (fold-in of drafts/status_2217.md swarm10)

This section plus the rewritten top supersede
`drafts/status_2150.md`, `drafts/status_2217.md`, the exec1
2026-12-19 23:52 PST freeze, and every dated section above
where they conflict; dated sections remain history only.

- halve() implemented, self-test 13/13 (`drafts/stoll_halving.py`,
  Stoll (5.1) c=4 verbatim, `drafts/stoll_51_transcription.md`).
- Fast GP Hilbert helper calibrated at C13: EXIT:0, 38.1s
  (`drafts/pari_20261219_halving_gp_fast_calib_c13.log`),
  superseding the old-helper EXIT:124 cost picture.
- C13 driver toy PASS (`drafts/halving_c13_toy_fast.log`, N=90,
  s=2); C7 cond2 validation PASS N=90/100, GRH=0, validation
  only (C7 cond2 vacuous, im σ = π₂(Γ)).
- C13 cond2 PASS at N=170/180, Q-verifier ok, GRH=1
  (`drafts/stoll_q_c13_20261219_n170.log`); preceding N=130
  EXIT:4 trust-floor refusal was the guard working.
- C13 Selmer verifier PASS post f-truncation fix (verifier bug,
  no exporter fix owed); still GRH-conditional, omitted prime
  [269] justification owed.
- t4/t5: schema-v1 verifier FAIL → v2 syntax-error
  EXIT:0-with-no-RESULT FAIL → verifier FAIL on `-1` sentinel →
  sentinel dropped, schema-v2 verifier PASS both, unconditional
  ker bounds, slack 0 (ker=threshold), t5 second kernel vector
  UNIDENTIFIED (never label d3). Correction: t4/t5 v2 σ was
  ⟨d0⟩-only s=1, so v2 σ/cond1 wording is void; full-basis
  re-export owed (t5, t4 uniformity) before any cond1 quote.
- t6/t8 v2 verifier-PASS certified ker bounds → s=1 σ blocker
  (same void-σ correction) → v3 full-basis s=3 exports
  verifier-PASS certified (`drafts/pari_20261220_t{6,8}_selmer_v3.log`,
  `drafts/t{6,8}_v3_verify.log`; t6 ker3=threshold slack0
  depUsed=1, t8 ker3 threshold5 slack2) → Branch A halving
  guard-exhausted: t6 EXIT:4 at N=100/140/180 (loss 149 @N=180),
  t8 EXIT:4 at N=120/160/200
  (`drafts/halving_t{6,8}_v3_20261220.log`); no Branch A cond2
  row, repricing from measured loss owed, tolerance/caps not
  widened.
- Cond2 bridge v1/v2 EXIT:1 (Prelude-only `OfNat ℕ 0` root
  cause) → v3 EXIT:0, 1s
  (`drafts/check_20261219_cond2_bridge_v3.log`) → audit landed
  (`drafts/cond2_v3_audit.md`: finite Bool-data ceiling,
  transcribed lists only, identification/S1a/S1c/S1b + C13 GRH
  outside) + axioms EXIT:0
  (`drafts/check_20261219_cond2_axioms.log`: 10/12 no axioms,
  cond2_c13 pair propext-only); not wired into curve_B.
- C19 exporter first run died (no RESULT/EXIT/JSON, not
  evidence) → export2 RESULT rank=46 kerDim=6/kerDimUpper=7
  sigma full-basis s=6 cond1=1 isoUsed=1 GRH=1, EXIT:0
  (`drafts/pari_20261219_c19_selmer_export2.log`), verifier PASS
  (0 errors, 4 warnings), VERIFY_EXIT:0
  (`drafts/c19_verify.log`); warnings carried (GRH-conditional,
  fieldDisc cofactor, quadpair/divpoly exporter-asserted, iso).
  C19 cond2 halving N=230/240 not yet run.
- Verifier/make_exporter now assert sigmaCols=kerDim; old
  t6/t8 v2 exports FAIL that check, intended.
- Coleman t6 validator self-test PASS at p=5 (corrected
  α₀-unit/c_e Newton-polygon gate only, j0 rejected); no real
  Coleman row yet.
- Swarm7/8 planning outputs: `drafts/c19_halving_runbook.md`,
  `drafts/lean_cond2_wiring_plan.md`,
  `drafts/coleman_c13_row_plan.md`,
  `drafts/gatecert3_theory_next.md`,
  `drafts/grh_c13_c19_next.md`,
  `drafts/branchB_cond2_summary.md`,
  `drafts/branchA_cond2_rollout.md`, `drafts/make_exporter.py`.
- Bridge-wiring review C1–C5 recorded as applied-edit record;
  bridge wiring checked EXIT:0, 84s, axioms clean (top).
- Estimate held ~73% unconditional / ~43% LTS-submittable
  (judgement, 2026-12-20): C19 export PASS + t6/t8 v3 + cond2
  audit/axioms offset by s=1 blocker + halving guard
  exhaustion. Caps: Branch A cond2 repricing/rollout scaling
  past t=13 unpriced, C19 cond2 unrun, no Coleman row, GRH
  removal untouched, LTS theory fields B1/B2/C1/C2.

### Friction footers carried from drafts/status_2217.md (swarm10+9+8)

- Trouble (swarm10): t4/t5/t6/t8 v2 RESULT lines printed
  cond1=1 with full sigma_rank (9/9, 11/11, 13/13, 17/17)
  while sigma was computed wrt Bmat=<d0>, s=1 — the
  header even said "cond1 canonical only if ker=<d0>",
  but RESULT/verifier PASS carried no width check, so
  three status sheets quoted cond1-adjacent wording for
  kerDim 2–3 curves that had only the d0 line tested.
  The verifier PASSed these exports: it recomputes
  rank/kerDim but did not flag sigmaMatrix columns (1)
  != kerDim (3).
- Rule (swarm10): every Selmer export/verifier run must
  assert sigmaMatrix column count == kerDim (s=kerDim,
  full kerBasis, d0Coords in that basis) before cond1,
  sigma_rank, or cond2-ready is quoted; status sheets
  quote s alongside kerDim. Add the width check to the
  generic verifier so s<kerDim FAILs (or warns loudly)
  instead of passing silently.
- Expected effect: a d0-only sigma can never again
  masquerade as cond1 in a RESULT line, and Branch A
  halving only starts from full-basis exports.
  Implemented same cycle: make_exporter + verifier assert
  sigmaCols=kerDim, old t6/t8 v2 now FAIL intended, t6 v3
  PASSes at s=3. New friction from that run: halving
  precision pricing (C7/C13-derived budget) underpriced
  t6 by ~half (loss 149 at N=180, Mumford ill-conditioning)
  — reprice per curve from measured loss, guard EXIT:4
  is guard-success, ladder exhaustion stops for repricing
  rather than widening tolerance or extending caps.

- Trouble (swarm9): (a) C19 exporter died silently — no
  RESULT, no EXIT, no JSON — so the one heavy-CAS slot
  sat on a dead run until the log was inspected; absence
  of output was the only signal. (b) Cond2 bridge v3
  flipped EXIT:1 → EXIT:0 in 1s, exactly the shape that
  invites overclaiming a landed transcription before
  anyone has audited what v3 actually checks.
- Rule (swarm9): heavy-CAS logs get a liveness check
  (RESULT/EXIT/artifact presence, not just process
  existence) at every status fold, and a dead run is
  relaunched explicitly with a new log name, never
  silently extended; a fast green Lean check is logged
  as EXIT:0-pending-audit, with no estimate/wording
  upgrade until statements + axioms + non-vacuity are
  audited.
- Expected effect: dead CAS runs free the slot in one
  status cycle instead of one cap, and green-but-unaudited
  checks cannot leak into closure-adjacent wording.

- Trouble (swarm8): (a) The cond2 Lean bridge failed in 1s
  on `OfNat ℕ 0` synthesis plus non-reducing `decide`s —
  a file authored against assumed Mathlib instances/
  reducibility that minimal imports do not provide, so the
  serialized Lean slot bought import/reduction bugs, not a
  check of the C7/C13 finite data. (b) t4/t5 only passed
  once the `-1` model-bad sentinel was dropped entirely;
  the swarm7 fixture-pin rule was applied after the fact,
  not before the first v2 CAS slot.
- Rule (swarm8): Lean cert files get a pre-flight header
  check (imports cover every literal/instance used;
  `decide` targets stated over reducible/explicit
  enumerations, tested on the smallest row) before taking
  the serialized slot; sentinel encodings are banned from
  schema-v2 exports unless a verifier fixture pins them
  first — omit, don't encode absence as -1.
- Expected effect: Lean slots check mathematics instead of
  imports, and exporter/verifier convention bugs die in
  fixtures instead of after CAS runs.
