# swarm127 t12 coords — T12_PRODUCER_COORDS pass-through wrapper→verifier

Date: 2026-12-22. FAST implement + self-tests only: no full run,
no GHA, no git. H2 OPEN, span 5/7 gap 2, GRH=1, `delta_paid=0`,
`closes=0`, caps frozen. Input: `drafts/swarm126_t12_verifier.md`
gap (`coords_mismatch_needs_hook_passthrough=1`: wrapper hook
forwarded no producer coords, so `coords_mismatch` could not
fire through it).

## Verdict first

**Gap closed; a latent verifier bug found and fixed on the way.**
The wrapper now forwards producer coords to the verifier as
comparison-target metadata only, and `coords_mismatch` fires
end-to-end through the real hook (wrong coords → mismatch,
correct coords → `e_zero`). Wiring it up exposed that the
verifier parsed `--producer-coords`/`T12_PRODUCER_COORDS`
through its polynomial parser, which trims trailing zeros:
`[0,1,0,0,0,0,0]` became length 2 and refused
(`producer_coords_not_7_bits`, EXIT:2, no RESULT) — i.e. almost
every real producer coords vector would have gone
`wrapper_unverified` the moment pass-through landed. Fixed with
an exact 7-bit parser. No hit confirmed, span stays 5/7, dispatch
still gated elsewhere (sign-off/`fold_ok` untouched).

## Changes

- `drafts/t12_p2_wrapper.py` (sha256 `5533a046…0b3a`, 650 lines):
  `HIT_RE` captures optional `coords=[...]` after `v=` (pilot
  format `coords={kernel}`; whitespace-normalised, `''` if
  absent, never invented). `VerifierHook._run_one` exports
  `T12_PRODUCER_COORDS=<coords>` explicitly — overriding any
  inherited stale value, `''` when the HIT carried none — and
  substitutes `{producer_coords}` (shlex-quoted) in
  `--verifier-cmd`. H2 preserved: coords are comparison target
  only, consulted by the verifier after recomputation; producer
  `e_type` still never forwarded (queue order only), no
  `T12_COORDS`. RESULT line gains
  `producer_coords_passthrough=T12_PRODUCER_COORDS`.
- `drafts/t12_hit_verifier.py` (sha256 `69a80dfb…9995`, 799
  lines): new `parse_producer_coords` (exactly 7 tokens, each
  `0`/`1`, no poly trim) used by `main` for
  `--producer-coords`/`T12_PRODUCER_COORDS`; stale docstring
  ("hook forwards no producer coords") updated. Recomputation,
  check order, RESULT fields unchanged.

## Self-tests (only modes run)

- `python3 drafts/t12_hit_verifier.py --self-test` → **30/30
  PASS, EXIT:0**, ~3.2s (was 25/25; +5: trailing-zero parse
  `[0,1,0,0,0,0,0]`/`[0]*7`, short-vector refusal, and env-only
  contract via `main([])` with `T12_*` env — wrong coords →
  `coords_mismatch` coords `[1,0,1,1,0,1,1]`, right coords →
  `e_zero`, empty env → no compare `e_zero`; env restored).
- `python3 drafts/t12_p2_wrapper.py --self-test` → **21/21
  PASS, EXIT:0**, ~6.8s (was 17/17; +4:
  `producer_coords_passthrough_per_hit` — distinct coords per
  HIT reach fake verifier via env and `{producer_coords}` argv,
  `T12_COORDS`/`T12_E_TYPE` absent;
  `producer_coords_absent_scrubs_stale_env` — coordless HIT +
  stale inherited `[9,9,…]` forwards `''`;
  `real_verifier_coords_mismatch_via_hook` — Φ7 HIT with
  producer coords `[0]*7` through real
  `t12_hit_verifier.py {u} {v} {candidate_ref} {sha256}` →
  `reject_reason=coords_mismatch`, recomputed
  `coords=[1,0,1,1,0,1,1]`, `unverified=0`;
  `real_verifier_coords_match_e_zero_via_hook` — Φ12 HIT with
  correct trailing-zero coords `[0,1,0,0,0,0,0]` →
  `reject_reason=e_zero`). Pilot `--self-test` via wrapper
  still PASS. No full run.

Dispatch shape unchanged from swarm126 (coords now flow
automatically; no `--producer-coords` needed in verifier-cmd).

RESULT swarm127_t12_coords wrapper=drafts/t12_p2_wrapper.py wrapper_sha256=5533a046a88d00bb203417ec227769cbbc1f5f61544d3ae2bdc64097c09b0b3a verifier=drafts/t12_hit_verifier.py verifier_sha256=69a80dfb4d5f9f33830eeee2ce2f11c99c60819e5d29e49dab43c30b52a9995 passthrough=T12_PRODUCER_COORDS_env_plus_producer_coords_placeholder comparison_target_only=1 e_type_forwarded=0 stale_env_scrubbed=1 absent_coords_empty_not_invented=1 trailing_zero_coords_parse_bug_fixed=1 coords_mismatch_via_hook=1 wrapper_self_test=21of21_EXIT0 verifier_self_test=30of30_EXIT0 full_run=0 fold_ok=unchanged_main_gated span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the verifier's producer-coords CLI parse had never
  been exercised end-to-end (swarm126 tested `verify()` directly
  with a list, bypassing parse), so the trailing-zero trim bug
  hid until pass-through actually delivered coords; first
  env-mode self-test failed `producer_coords_not_7_bits` and
  needed diagnosis before the one-function fix.
- Guessed: `{producer_coords}` placeholder added alongside the
  env var (symmetric with `{u}`/`{v}`, harmless if unused);
  absent coords forwarded as `''` rather than omitting the env
  var, specifically to scrub inherited stale values.
- Rule that would help: every pass-through/metadata field gets
  one CLI/env-level (not function-level) self-test with a
  literal wire-format value incl. edge shapes (trailing zeros,
  empty), since function-level tests bypass the parse layer
  where format bugs live.
