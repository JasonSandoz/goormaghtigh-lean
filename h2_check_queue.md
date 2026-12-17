# H2 Check Queue (serial, in order)
1. h2_free_aligned Check5+ (Check4: 2 errors)
2. h2_trackB_ruleB_check
3. h2_trackB_closed_check
4. c3_mod13_sieve
5. c4_mod5_sieve / h2_n8_chabauty
6. h2_n6_chabauty
7. h2_ct_algebra
Patch/restart each, commit h2 before+after green detailed+README.
8. c5_mod3_sieve
9. h2_p2_trap_core
10. h2_architectureA_hypotheses
11. h2_abc_reduction
12. h2_witt_audit
13. h2_zone_carve
14. ct_uniform_unit_selmer
15. h2_pronic_universal
16. c4_mod5_sieve (PDF version, recheck)
17. c5_mod3_sieve (PDF version, recheck; subgroup claim 36 vs verified 72 flagged)
18. h2_zones1_to_4_master
19. ct_padic2_chabauty_exact3
20. ct_phi2_formal_group
21. h2_dual_number_sign_lock (T1-4/T1-5, UNCHECKED)
22. h2_zone5_cuts_pdf_draft (PDF Write_the_lean_files final File 1, UNCHECKED; weaker than existing remote h2_zone5_cuts.lean 477 lines, do not overwrite it)
23. h2_theory1_sign_and_sqbase (PDF final File 2, UNCHECKED, contains real sorry in h2_square_base_odd_u0_eq_two_z; T1-5 not proved)
24. h2_small_unit_and_squares (PDF Bank_them_1_mkdg, UNCHECKED, 1400 lines; imports h2_real_quad_theory1 which is not a repo module and itself unchecked — needs concatenation/module setup + narrow imports; one real nlinarith use despite zero-nlinarith claim; no sorry in code)
