# swarm126 t12 verifier — R10 HIT verifier implemented (H2 inputs only)

Date: 2026-12-22. FAST implement + self-test only: no full run,
no GHA, no git. H2 OPEN, span 5/7 gap 2, GRH=1, `delta_paid=0`,
`closes=0`, caps frozen. Input: `drafts/swarm125_t12_wrapper.md`
(verifier script absent; hook contract), `swarm125_t12_fold.md`,
dispatch spec R10/H1/H2 + §6 check order.

## Verdict first

**Verifier exists and passes; dispatch still gated elsewhere.**
`drafts/t12_hit_verifier.py` (sha256 `01e9e9ff…a0081`, 735 lines)
recomputes coords/`e_type`/span exactly from H2 inputs only
(`u v candidate_ref sha256`, positional or wrapper env
`T12_U/T12_V/T12_CANDIDATE_REF/T12_SHA256`), self-test 25/25
EXIT:0 in ~0.9s, and runs through the swarm125 wrapper hook
(fake HIT → verifier RESULT passed through, `unverified=0`).
This does not sign R1–R10, does not make `fold_ok=1`, and
confirms no hit: every known generator is `e=(0,0)`, span stays
5/7. No raising candidate is known to confirm against.

## What it does

- **Independence:** imports no producer code (no pilot/crack19/
  mumford_gap/orbit_coords). Own exact poly arithmetic over Q,
  dyadic local square-class log (`R2/8R2`, π=z¹²/2), F2
  solve/rank, export parse. Pinned export
  `drafts/t12_selmer_fast_v3.json` sha256 asserted on raw bytes
  and supplied sha must equal the pin `b5efe3fd…fb01`;
  kerDim=kerDimUpper=7, isoUsed=0, omitted=[], σ=P·kernelBasis,
  d0Coords pinned. Calibration every invocation: 8 named gens
  D0/D3/D6/D7/D12/D21/D23/D24 reproduce pinned coords, e=0,
  dependencies D21=D0+D3+D7, D23=D0, D24=D0+D3+D6+D7+D12; base
  {D0,D3,D6,D7,D12} rank 5.
- **Checks in §6 order:** monic → 1≤deg_u≤11 → c0≠0 →
  squarefree (gcd(u,u′)) → deg_v<deg_u → exact `u | v²−f12`
  over Q → coords recomputed (β=(−1)^m rev(u)·z^[m odd], local
  log, ambient solve, pairing, σ solve) → producer-coords match
  → `e(c)=(c[4],c[3]^c[5])≠(0,0)` → rank cross-check
  `(e≠0)==(rank(base+[c])==6)`. Span recomputed in the
  cross-check/asserts; R10's exact field list has no span field,
  so none is emitted.
- **RESULT exact R10 fields/order:** `lane=verifier
  candidate_ref also_refs u v [coords e_type] deg_u
  reduction_debt export_sha256 verdict [reject_reason]
  elapsed_s overrun_s GRH=1 delta_paid=0 closes=0
  log_asserts_ok=1 [owner_lane factor_subset v_mod]`.
  H1: coords/e_type present iff coords stage reached
  (coords_mismatch/e_zero/rank_crosscheck/confirmed), absent
  otherwise. Pass-through only: `also_refs`
  (`T12_ALSO_REFS`), producer coords
  (`--producer-coords`/`T12_PRODUCER_COORDS`, consulted after
  recomputation), P4 owner/factor_subset/v_mod. v coeffs parse
  as ints, `a/b`, or `Fraction(a, b)` (producer print form).
  Exit 0 whenever a RESULT is emitted (confirmed or rejected);
  exit 2, **no RESULT**, on parse/sha/P4-pass-through/
  calibration refusal, so the wrapper authors
  `wrapper_unverified` (fail closed, no invented verdict).
  No cap override; 300s hard kill stays the wrapper's.

## Self-test (only modes run)

`python3 drafts/t12_hit_verifier.py --self-test` → 25/25 PASS,
EXIT:0, ~0.9s: Φ3/Φ6/Φ7/Φ12/Φ24 (v reduced mod u) through the
full verifier → `rejected/e_zero`, exact pinned coords, span
5/7; D21 `deg_u_range`, D0 `c0_zero`, no coords (H1);
mutations `not_monic`, `not_squarefree`, `deg_v_range`,
`not_divisor`, `coords_mismatch` (+ match-then-e_zero);
labelled **synthetic** confirmed (e=(1,0), rank 6),
outside_ambient, and rank_crosscheck via test-only overrides
the CLI cannot set (no known raising hit exists); P4
pass-through, Fraction/ratio v parse, sha refusal. CLI
positional + env modes spot-checked (Φ7/Φ12 RESULTs, sha and
incomplete-P4 refusals EXIT:2). Wrapper-hook integration:
fake HIT (Φ7, producer e_type deliberately wrong) spawned via
`VerifierHook` with the dispatch cmd below → verifier RESULT
`rejected/e_zero` coords `[1,0,1,1,0,1,1]`, `unverified=0`,
EXIT:0. Untested: a real raising HIT (none known), real 300s
kill (wrapper's, already self-tested swarm125).

## Judgement pins for main to ratify

- `reject_reason=outside_ambient` — R10's list has no token for
  kernel None; coords/e_type absent per H1. Extension, flagged.
- `also_refs=[]` empty form; compact no-space u/v/coords;
  exit 0 on rejected-with-RESULT, 2/no-RESULT on refusal.
- P4 pass-through required iff ref starts `P4` or any P4 field
  supplied; incomplete ⇒ refusal (unverified), never invented.
- Wrapper hook forwards no producer coords, so
  `coords_mismatch` cannot fire through it as-is; main must add
  `T12_PRODUCER_COORDS` pass-through to the hook (H2-legal:
  comparison target only) or accept coords are verifier-only.

## Dispatch shape for main (after sign-off + fold_ok=1)

```bash
cd ~/workspace/goormaghtigh-lean && python3 drafts/t12_p2_wrapper.py \
  --run --start-index 0 --log drafts/t12_p2_pilot_run.log \
  --verifier-cmd 'python3 drafts/t12_hit_verifier.py {u} {v} {candidate_ref} {sha256}' \
  --ratification '<main sign line>'; echo EXIT:$?
```

RESULT swarm126_t12_verifier verifier=drafts/t12_hit_verifier.py verifier_sha256=01e9e9ff522e0bd2e105384236ae079b88887be170c5d7430be10e52333a0081 H2_inputs_only=u_v_candidate_ref_sha256 producer_imports=0 coords_recomputed=local_log_ambient_pairing_sigma e_type_recomputed=1 span_recomputed=rank_crosscheck_no_span_field_R10_exact checks_sec6_order=1 RESULT_fields_R10_exact_order=1 H1_coords_presence=1 named_gens_coords_e0=8 base_span=5/7 kerDim=7 self_test=25of25_EXIT0_0.9s wrapper_hook_integration=EXIT0_unverified0 synthetic_confirmed_labelled=1 outside_ambient_token=extension_flagged coords_mismatch_needs_hook_passthrough=1 full_run=0 fold_ok=unchanged_main_gated span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: R10 field list has no span field and no
  outside-ambient reject token, and the wrapper hook forwards
  no producer coords — three places where the verifier contract
  is under-specified relative to §6/H2; each needed a flagged
  judgement pin instead of a copy. A coords-trimming bug
  (`[0,1,0,0,0,0,0]`→`[0,1]`) was masked by the self-test
  comparing through the same formatter; CLI spot-check caught
  it, self-test now pins literal coord strings.
- Guessed: pins listed above (outside_ambient token,
  also_refs=[] form, exit codes, P4-required rule).
- Rule that would help: verifier RESULT specs ship with a
  literal template line incl. empty-field forms and a token
  for every §6 outcome (incl. outside_ambient); self-tests
  assert literal expected record strings, never values routed
  through the code's own formatter.
