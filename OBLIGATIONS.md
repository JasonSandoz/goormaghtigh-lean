# Obligations ledger — R1.H2.R1.H1

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 1 | `hg : Global Shape.Local` | hypothesis | 798-module openai/math closure build (running 446/798 2026-12-18 23:49 PST) then `global_of_spectral @Spectral.inequality localBridge`, serialized check + #print axioms | orchestrator | OPEN |
| 2 | Adapter v2 check (13 nlinarith replaced) | formalization | serialized check after hg; regenerate hg concatenation from v2 | coordinator | OPEN, draft unchecked |
| 3 | Adapter generalization y≥72 (t≤25) for 52-base/pronic | formalization | tens of lines per drafts/h2_pronic_small_tbound.md + serialized check | coordinator | OPEN, analysis done |
| 4 | `no_t22` sieve | formalization | check drafts/h2_t22_finite_v2.lean.txt serialized | coordinator | OPEN, draft unchecked |
| 5 | `log_lt_82_y_le_3640` glue | formalization | numeric lemma in assembly check | coordinator | OPEN |
| 6 | Leaf transport local repunit ↔ Goormaghtigh.repunit / OMA H1 | formalization | defeq identification + transport lemma | coordinator | OPEN |
| 7 | `closed_small_rest` assembly (y≤2000 minus 52) | formalization | assemble trackB/frontier/mod4/prime-power; fix missing hensel_split import | coordinator | OPEN |
| 8 | `closed_small_52_cover` certificates | formalization | complete kill_cover + dispatch in drafts/h2_closed_small_52.lean.txt (2 sorries), check | coordinator | OPEN |
| 9 | `pronic_residual` | hypothesis | superseded by #3+#8 modulo hg; BHV repair A fallback only (BHV as formalized false, Q=0) | coordinator | OPEN, route changed |
| 10 | Zone3 t=3 | hypothesis | rank/Selmer/Coleman discharge; h_K=1 certified PARI | swarm | OPEN |
| 11 | Zone3 t=4 | hypothesis | u3 Selmer kills + S-unit cut; Coleman direction verify (Kedlaya) | swarm | OPEN |
| 12 | Zone3 t=5 | hypothesis | no labelled structure; c5 sieve wrong (dead_end); rank/Coleman verify; h_K=1 certified | swarm | OPEN |
| 13 | curve_t6 | hypothesis | Selmer dim recompute (PARI, h=1 certified) → exact-3 / MW sieve | swarm | OPEN, recon running |
| 14 | curve_t7 | hypothesis | h=1 certified deg13; dim Sel≤4 go/no-go; Eisenstein sieve draft (5 sorries) | swarm | OPEN |
| 15 | curve_t8,t10,t12,t14,t16,t18,t20 (even composite) | hypothesis | Eisenstein-norm Thue coupling / MW sieve per drafts/h2_composites_plan.md | swarm | OPEN |
| 16 | curve_t9,t15,t21 (3∣t composite) | hypothesis | mixed-β coupling (norm-only dead, dead_end.md) | swarm | OPEN |
| 17 | curve_t11 | hypothesis | deg21 field recon; p=23 MW fallback | swarm | OPEN, recon running |
| 18 | curve_t13 | hypothesis | deg25 field; dim Sel≤10; GRH label if uncertified | swarm | OPEN, recon running |
| 19 | curve_t17 | hypothesis | deg33; sieve/Eisenstein lead, class group time-capped GRH-labelled | swarm | OPEN, recon running |
| 20 | curve_t19 | hypothesis | deg37; dim Sel≤16; GRH protocol | swarm | OPEN, recon running |
| 21 | Import-minimized files re-check | formalization | drafts/check_queue.sh serialized dependencies-first after hg | orchestrator | OPEN |
| 22 | Push + Left-to-Solve submission | process | only on kernel-checked exact statement, standard axioms; detailed commit, docs updated | parent | BLOCKED on 1-20 |

Rules: every labelled hypothesis in Lean gets a row; closing a row requires evidence link (check log / PARI output / proof file); new hypotheses discovered get rows immediately, not at the end.
