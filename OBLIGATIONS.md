# Obligations ledger — R1.H2.R2.H2

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 1 | hg : Global Shape.Local (openai/math d8a83e95) | hypothesis | 798-module closure build (3-wide) → hg_proved check | parent build | running 435/798 |
| 2 | closed_mod4 (y%4=2) | formalization | match h2_y_mod4_eq2_impossible statement | bridge agent | statement matched, unchecked glue |
| 3 | closed_small_assembled (y≤2000 minus 52) | formalization | generated dispatch trackB+mod3+538 frontier+mod4+128/512 | unassigned | open |
| 4 | closed_small_52 | formalization/hypothesis | 33 QR-cover draft check; 19 pronic t≥2521 BHV-repair/Eisenstein | swarm | draft unchecked; pronic conditional |
| 5 | zone3 t=3,4,5 (y>2000) | hypothesis | Coleman/descent; h_K=1 certified PARI all three | zone3 agent | conditional; c5 sieve wrong |
| 6 | prime_factor glue | formalization | restate from R1.H2.R1 reduction | bridge | open |
| 7 | exists_prime_two_mod_three | formalization | elementary | bridge | open |
| 8-23 | curve_6 … curve_21 (branch A; branch B only 7,13,19 by derived t≡1 mod 6) | hypothesis | per-curve Selmer/Chabauty/Thue; C6/C7 h_K=1 certified, C13 h_K=1 GRH-conditional (certify pending) | curve agents | open |
| 24 | curve_22_finite (log y<8.2) | formalization | t22 v2 draft branch A 27 goals; branch B 27 values certs owed; log→y≤3640 | t22 agent | draft unchecked |
| 25 | BHV repair Q≠0 | formalization | patch A drafted, apply + serialized check | bhv agent | draft |
| 26 | branch-B preload derivation formalization (S_t factorisation, divisor mod-3, y≡20 mod 36) | formalization | leaf map §7 delta; rest in h2_free_kills | unassigned | math done, Lean owed |
| 27 | assembly check (exact statement, narrow branch B) | formalization | drafts/h2_r2h2_assembly.lean.txt after hg | this coordinator | draft 385 lines unchecked |

Rules: every labelled hypothesis in Lean gets a row; closing a row requires evidence link (check log / PARI output / proof file); new hypotheses discovered get rows immediately, not at the end.
