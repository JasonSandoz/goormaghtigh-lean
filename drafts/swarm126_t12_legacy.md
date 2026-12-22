# swarm126 t12 legacy RESULT fields removed (swarm125 B5-residual)

Date: 2026-12-22. FAST: no full run/GHA/git/Lean. H2 OPEN,
span 5/7 gap 2, GRH=1, `delta_paid=0`, `closes=0`, caps frozen,
`signed=0`, dispatched=0. No waiver needed: removal did not
break self-test.

## Verdict first

**Legacy non-R3 RESULT fields removed; B5-residual cleared.**
`fold_ok` still 0 overall: B1 main signature (E1/E2) and B3
E1 wrapper remain (swarm125). Do not dispatch yet.

## Change (`drafts/t12_p2_pilot.py`)

sha256 `442ad1cd53e7130e3a42f69fb48f7e1296a857d4bfc526a65a787f6c76d2645f`,
5 assert-counted edits:

- RESULT emit: dropped `skips_prefix`, `skips_total`,
  `assigned_total`, `raw_total` — the exact four swarm125
  named. Remaining RESULT fields are R3-admitted (identifiers/
  constants, segment boundary, `raw_next`, `log_asserts_ok`,
  `elapsed_s`/`overrun_s`, R2 legacy derived
  `tested`/`tested_segment`/`last_index`/`complete`) plus
  segment counters; code-inspected against folded §5 R3.
- Internal `skips_prefix` variable + its two assignments +
  assert deleted: it was defined as `raw_next −
  segment_end_exclusive`, so the assert was tautological;
  `raw_next >= segment_end_exclusive` assert retained. No
  accounting lost (merge derives skips from `raw_next`).
- Docstring field-map note updated: legacy fields removed
  swarm126, R3-exact as folded; denominator totals
  (45900/47320/1420) remain internal constants and SELF_TEST
  pins (`assigned/raw/skips` on the SELF_TEST line, not a
  segment RESULT, so outside R3).

Grep post-edit: `skips_prefix|skips_total|assigned_total|raw_total`
in `t12_p2_pilot.py` = 0 hits. Historical mentions in
swarm122–125 mds untouched (record, not live spec).
`py_compile` EXIT:0.

## Self-test

`timeout 120 python3 drafts/t12_p2_pilot.py --self-test` EXIT:0:

```
SELF_TEST t12_p2_pilot generator_segments=14 assigned=45900 raw=47320 skips=1420 retained_m5_ternary=64 phi24_skipped=1 batch_det_vs_exact=1 seed=20261221 sample=25x_m5_8_11 primes=101,103 sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 named_gens_coords_e0=8 base_span=5/7 kerDim=7 GRH=1 qr_mask0_assert=1 ratification_substring_check=1 flush_all=1 candidate_ref=P2:<index> lane_base=0 full_run=0 delta_paid=0 closes=0 EXIT:0
```

Caveat unchanged: RESULT emit itself is code-inspected only;
first real segment still unexercised (full run refused without
main ratification, by design).

RESULT swarm126_t12_legacy pilot=drafts/t12_p2_pilot.py pilot_sha256=442ad1cd53e7130e3a42f69fb48f7e1296a857d4bfc526a65a787f6c76d2645f removed=skips_prefix,skips_total,assigned_total,raw_total internal_skips_prefix_var_deleted=tautological_assert waiver=0 B5residual=cleared fold_ok=0 blockers=B1_signature_E1E2_main,B3_no_E1_wrapper signed=0 dispatched=0 self_test_EXIT:0 span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 full_run=0 EXIT:0

## Friction footer

- Slowed by: nothing material; swarm125 named the exact four
  fields, folded R3 text confirmed no other excess.
- Guessed: SELF_TEST `assigned/raw/skips` pins kept (not a
  segment RESULT, R3 governs RESULT only) and internal
  variable deleted rather than renamed — flagged here; if a
  grep gate ever scans SELF_TEST too, rename there.
- Rule that would help: when a fold makes a field list
  normative, the same lane should grep producers for excess
  fields and either remove or explicitly queue removal, so
  residual blockers don't survive a fold as prose only.
