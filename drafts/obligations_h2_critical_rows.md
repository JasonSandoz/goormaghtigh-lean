# Obligations — H2 critical path only (2026-12-19)

FOCUS H2 (Jason). Only rows whose discharge closes H2; peripheral
rows (LTS packaging, D12/Pham, references, import polish) excluded.
Supersedes status in `drafts/obligations_wall_rows.md` rows 87-160
where serialized checks have since landed. Conditional computation
never DISCHARGED. Closing = evidence named in criterion exists in
repo (check log EXIT:0 / computation log with RESULT / proof file).
Uncommitted until walls finished.

## Already closed on critical path (evidence in repo)

| Item | Evidence |
|---|---|
| Spectral tail t≤22/t≤21 unconditional, hg discharged | STATUS overnight; `h2_spectral_hg_check.log` |
| Branch A t=22 eliminated | `h2_t22_finite.lean` CHECKED, STATUS |
| R3 glue, standard axioms | `drafts/check_20261219_r3_glue.log`, `..._r3_axioms.log` EXIT:0 |
| F2 kernel cert generic theorem + toy (rows 124-127 shape) | `h2_selmer_kernel_cert.lean`, `drafts/check_20261219_h2_selmer_kernel_cert.log` EXIT:0 |
| Coleman p=2 bridge shape C1-C3 + Layer B (rows 113-122 shape) | `h2_coleman_exact3_bridge.lean`, check log EXIT:0 |
| Coleman p=3 bridge shape | `h2_coleman_p3_bridge.lean`, `drafts/check_20261219_h2_coleman_p3_bridge.log` EXIT:0 |
| General Branch B certs assembly (row 87) | `h2_branchB_certs.lean`, check log EXIT:0 (decide counts dropped, ct_mod2 covers) |
| Bridge glue ht6/y%36, prime_factor, exists_prime (rows 17,18,22,23 shape) | `h2_bridge_glue.lean`, check log EXIT:0; wiring into bridge copy still owed below |
| C7 h_K=1 certified, units (rows 140-142) | `drafts/pari_20261219_c7_bnfcertify.log` bnfcertify=1 |
| C13/C19 field data, disc/index/sign (rows 144,145,148,149) | pari bnfinit logs; zk export owed |
| Branch A field data t=6,8-15,18-21 factored | `drafts/branchA_t*_field_data.md` |

## Critical open rows

### Wall 1 — Selmer data (binds first: C7 pilot, then C13, C19)

| # | Obligation | Status | Closing evidence required |
|---|---|---|---|
| W1.1 | C13 bnfcertify (full or quotient) =1; h_K=1 unconditional, Cl[2]=0, unit generation | OPEN — running, log clgp only (`pari_20261219_c13_bnfcertify.log`) | completed log RESULT bnfcertify=1; until then GRH-conditional, classTwoRank may not instantiate |
| W1.2 | C19 bnfcertify/quotient =1 | OPEN — no log; bnfinit trivial GRH-conditional 112.9s | certify log =1 with time/memory budget stated; quotient direction already verified (`wall1_bnfcertify_semantics.md`) |
| W1.3 | Normalisation N0-N6 pinned (model, S incl. model-bad primes e.g. C13 269, D0 counted, torsion) rows 153-159 | OPEN — reconstruction only | written declaration in export JSON + C7 dim reproduced under it |
| W1.4 | C7 Selmer matrix: S={2,3,17,P}, 18x18 rank17 ker=<d0>, fake=true=1 | OPEN — pipeline designed (`wall1_c7_selmer_pipeline.md`), verifier ready, no export | `c7_selmer_export.json` + verifier PASS + F2KernelCert instance check EXIT:0 |
| W1.5 | C13 Selmer matrix 45x45 rank42 ker3 (269 enlarged-S resolved first) | OPEN — designed | export + verifier + instance check; fake+ker≤10 evidenced, ker=0 only if W1.1 |
| W1.6 | C19 Selmer matrix 52x52 rank46 ker6 | OPEN — designed | as W1.5, fake+ker≤16 |
| W1.7 | B1 ambient exhaustiveness, B2a local identification, B2b fake=true, B3 rank≤Selmer (rows 128-131) | OPEN labelled — Mathlib SelmerGroup exact seq TODO, no Jacobian API | external computation provenance per place + labelled fields accepted as Wall residue; never placeholder/vacuous fields |
| W1.8 | Unit/zk coefficient exports C7/C13/C19 with provenance flags (rows 89,96,152) | OPEN — counts known, coefficients not exported | exported rows + Lean instances check EXIT:0 |

### Wall 2 — Coleman data

| # | Obligation | Status | Closing evidence required |
|---|---|---|---|
| W2.1 | Sage install + C7 p=3 probe (genus6, prec, RSS/time) | OPEN — conda-forge route (`sage_availability.md`), install in progress main | sage version log + C7 Coleman log vector computed, stability prec+8 |
| W2.2 | C7 p=3 lead gate v3(c0)=0 some annihilator row; ortho_mod 3^prec | OPEN — redesign `coleman_p3_redesign.md`, bridge checked | Sage data export + Python verifier + p3 bridge instance check EXIT:0 |
| W2.3 | C13/C19 Coleman p=3 data (genus12/18 scaling risk) | OPEN | as W2.2 per t; generator import from W1 prerequisite |
| W2.4 | C1/C2/C3 theory fields per t (annihilator vanishes, series=integral+tail, disk) | OPEN labelled — shapes checked, data absent; p=2 tail form amended in p3 shape | concrete data tied fields + provenance; theory stays labelled, not silently discharged |
| W2.5 | Rank input rank≤t-3 per t from W1 (4/10/16) | OPEN — arithmetic assembly checked | Selmer instance + assembly check EXIT:0, standard axioms scratch |

### Branch A — 13 distinct new curves t=6,8,9,10,11,12,14,15,16,17,18,20,21

| # | Obligation | Status | Closing evidence required |
|---|---|---|---|
| A.1 | Field data t=16,17 complete (disc/index/basis) | OPEN — pipeline note says disc computed, drafts pending | `branchA_t16_t17_field_data.md` factored + index |
| A.2 | Per-t bnfinit GRH + bnfcertify/quotient, h_K / Cl_S[2] | OPEN all t — zero/negative slack prior (`branchA_pipeline_generalization.md`) | certify log per t; any Cl_S[2]≠0 triggers fallback decision, not silent Exact-3 |
| A.3 | Per-t Selmer matrix fake dim ≤t-3, S={2,3}∪disc primes | OPEN all t | export+verifier+instance per t, easiest-first order 8,10,11,14,16/17,20,6,9,12,15,18,21 |
| A.4 | Per-t Coleman: 3∤t p=3 two disks c1-unit; 3\|t (6,9,12,15,18,21) p=2 or alt good prime | OPEN all t | data export + bridge instance per t; 3\|t prime choice evidenced per t |
| A.5 | curve_A field restated t≤21 (t22 wiring) + per-t closure assembly | OPEN — t22 discharged-elsewhere | bridge instance check EXIT:0 |

### Small-t / small-base / assembly

| # | Obligation | Status | Closing evidence required |
|---|---|---|---|
| S.1 | C3/C4/C5 closures (closed_small_t); t=3 threshold fails Exact-3, p=13 route; t4/t5 zero slack (`zone3_t4_t5_pipeline.md`) | OPEN | per-t Selmer+Coleman/sieve data + exhaustiveness field (rational_points gap in n6/n8) + check logs |
| S.2 | closed_small restatement: assembly concludes pronic19 ∧ t%2520=1, pronic_large_t BHV field; as-stated y≤2000→False cannot discharge | OPEN — audit `closed_small_assembly_audit.md`, coverage exact otherwise | restated bridge + generated dispatch check EXIT:0; hensel_split rename fix first |
| S.3 | closed_mod4 statement match, curve_B_small log y<8.2 slice | OPEN discharged-elsewhere pieces | wiring check EXIT:0 |
| S.4 | BHV pronic hypothesis row 24 | OPEN-PUBLISHED labelled | formalize/circumvent per-curve, or H2 stated conditional on BHV — Jason decision if reached |
| S.5 | Final assembly: R3 leaves H1-H4 all discharged in-repo, axioms standard | OPEN — H1 tail in-repo only, H2/H3 data above, H4 S.2 | assembly check log EXIT:0 + axiom scratch; no conditional absorbed |

## Friction footer
- Slowed: status scattered STATUS/wall-rows/logs; several shapes
  checked since wall-rows drafted, had to re-verify EXIT lines.
- Guessed: nothing numerical; Sage install state from parent context.
- Rule: critical-path rows file updated same turn a check/CAS log
  lands; STATUS alone is not the ledger.
