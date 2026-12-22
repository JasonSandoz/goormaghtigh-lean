# swarm120 — t14 scorer codified (bddf_t14_ws_scorer.py)

Head ff49c35 (parent-supplied, verified). No Lean/GHA/git/long CAS.
Codifies the inline scorer of `swarm120_t14_ws_scorer.md` §2 per its
§4 step 2. Touched only `drafts/bddf_t14_ws_scorer.py` + this file.

## What landed

`drafts/bddf_t14_ws_scorer.py` (tracked-file candidate, disjoint
from t9/t12 `bddf_certified_scorer.py`): caps frozen A=B_taper=32.5,
B0=5000000, ceiling=45.9673. Inputs = 32 producer logs
`drafts/banked_t14_shard{0..31}/slot.log` (PAIRED p/r/e only; alpha
not re-verified — banked verifier PASS certifies that) + GP
`factormod(g28,p)`, p=3,487 only (gp via GP_BIN/PATH/sage-env
fallback, same as `bddf_t14_shards.find_gp`). Asserts: e=0, p∉S_fin
(double-count guard), p≤B0, dedupe (p, r mod p), Σf·e=27 per S
prime, Q=p^f>B0 and p=2 dropped from W_S, each S ideal counted once
(e does not multiply), excl-S margin must be ≤0 else STOP. Prints
the swarm120 §2 block + RESULT; expected values asserted in-file
(records/W_paired/W_S/margin/shard0_W), mismatch = nonzero exit.

Mutation self-tests run first, 10/10 pass: s_record_reject (p=3),
s487_record_reject, e_nonzero_reject, p_gt_b0_reject,
dupe_dropped_once (incl. r mod p), e2_ideal_counted_once +
Q>B0 dropped (p=487 shape), p2_omitted, sum_fe_ne_27_reject,
excl_s_positive_fail, margin_arithmetic.

## Run (local, 12s)

```
self_tests=10/10 pass
records=348145 dupes_dropped=0
W_paired_plateau=45.1027473259
W_S_odd_lb=3.0085746244 (9 ideals; (3,1,1),(3,2,1),(3,6,1)x4,
  (487,1,1),(487,1,2),(487,2,1) incl; (487,22,1) Q>B0 dropped)
margin_excl_S=-0.8646 margin_incl_S_odd=+2.1440
rho_deg1=0.9827 frac_needed_incl=0.9525 shard0_W=32.5275963745
per-shard W identical to swarm120 §2 list (all 32, 10dp)
RESULT bddf_t14_ws_scorer scorer_run=1 elapsed_s=12 records=348145 dupes=0 shard0_W_match=32.5276 W_paired_plateau=45.1027473259 W_S_odd_lb=3.0085746244 s_odd_ideals=9 margin_excl_S=-0.8646 margin_incl_S_odd=+2.1440 ceiling=45.9673 A=B_taper=32.5 B0=5000000 rho_deg1=0.9827 mutations=10/10 caveat=shards1_31_verifier_W_lines_not_banked_sumcheck_owed delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0
```

Exact reproduction of swarm120 §2 (W_paired, W_S, both margins,
records, shard0 W vs banked verifier 32.5276). Numeric gate passes
incl-S-odd-lb only; pays nothing: delta_paid=0, poitou_owed=1,
grh=1, closes=0. Always quote both margins with (A,B_taper,B0,
S-inclusion).

## Still owed (unchanged, main lane)

swarm120 §4 step 1: bank per-shard verifier RESULT lines for
shards1–31 from run ids in
`banked_20261221_bddf_t14_verify_shards1_31.log`, ΣW/Σrecords
sum-check vs this scorer; only then §4 step 3 STATUS/OBLIGATIONS
fold (W_S_and_scorer_owed=0). This lane does not discharge that
caveat. No Jason decision owed; no cap/B0 raise needed.

## Friction footer

- Trouble: none in codify; GP not on PATH locally (sage-env
  fallback needed, copied from bddf_t14_shards.find_gp). Rule:
  every GP-touching drafts script carries that 3-way find_gp,
  never bare `gp`.
- Measure: scorer now rerunnable in 12s with mutations; next t14
  artefact is the 31 banked verifier RESULT lines + sum-check,
  then STATUS fold. 0 further t14 pricing sheets.
