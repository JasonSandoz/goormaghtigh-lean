# swarm122 delta-t15-harden — partial RESULTs before/during enumeration

Date: 2026-12-22. Read `drafts/swarm121_delta_t15.md`; edited only
`drafts/bddf_plateau_actual_t15_t16.py`; syntax-check + tiny smokes
only, no full run, no Lean/GHA/git. Labels whole: delta_paid=0,
poitou_owed=1, grh=1, certified=0, closes=0. Caps frozen:
BDDF B0=3e6, cap900 (not the moot cond2 halving N6200/cap1800).

## What changed in the script

Swarm109 §4c / swarm121 step 1 closed: a cap900 timeout now yields
data instead of nothing.

- `phase=start` partial RESULT prints (flush) before GP enumeration,
  carrying t/B/d/B0, density-opt params, and the exact ceiling
  (t15: 47.8360 at A=B_taper=32.5).
- During enumeration, flushed `RESULT ..._partial` lines print
  (a) exactly at each checkpoint B0 in {1e5,2.5e5,5e5,1e6,2e6}
  (excl-S ideal set is complete for norm≤checkpoint once p passes
  it, so checkpoint W is exact, not an estimate), and
  (b) every 20,000 primes or 120 s (`--partial-every-primes` /
  `--partial-every-s`, defaults frozen in the dispatch below),
  exact to `p_partial`.
- SIGTERM/SIGINT handler terminates the GP child, recomputes W from
  the live excl-S set (complete to last processed prime), prints
  `phase=signal`, exits 124/130. GNU `timeout 900` therefore leaves
  a final partial line at the kill point, not just the last emit.
- `phase=enumerated` partial prints before the actual_opt grid, and
  the density_opt RESULT now prints before `optimise_actual` runs
  (previously the grid was evaluated before any RESULT printed).
  incl-S/checkpoint RESULTs gained `flush=True`.
- Every partial line is labelled `partial=1 final=0
  mode=density_opt_partial S_excluded=1 certified=0 delta_paid=0
  grh=1` with (p_partial, primes_seen, ideals_exclS, deg1,
  W_all_partial, ceil, margin_partial, rho_needed_partial,
  elapsed_s). Partial margins are density-params slope data only —
  never quotable as the t15 envelope/actual_opt margin, which
  exists only post-enumeration. Final RESULT shapes unchanged.

## Verification (tiny smokes only)

- `python3 -m py_compile drafts/bddf_plateau_actual_t15_t16.py` OK.
- Tiny run `--t 15 --b0-15 2000 --partial-every-primes 50`: EXIT:0;
  start/enumerating×6/enumerated partials then density/actual_opt/
  incl-S/checkpoint/summary RESULTs; W_all(2000)=20.5379,
  ceil=47.8360, margin=-27.2980 (smoke scale, no t15 meaning).
- Timeout smoke `timeout -s TERM 2 ... --t 15 --b0-15 3000000`
  (defaults): EXIT:124 with checkpoint partials at 1e5
  (W=35.4946) and 2.5e5 (W=38.9197) and a `phase=signal` line at
  p_partial=479939, primes_seen=40000, W_all_partial=41.3274,
  margin_partial=-6.5086, elapsed 1.9 s. Smoke slope only — NOT
  the B0=3e6 envelope RESULT, do not extrapolate/quote as margin.
  Rate observation: ~40k primes in <2 s locally incl. W emits, so
  cap900 looks ample for pi(3e6)=216816; not a guarantee.
- Note: py_compile touched the tracked
  `drafts/__pycache__/bddf_plateau_actual_t15_t16.cpython-312.pyc`;
  exclude pycache from any commit (standing rule).

## Exact main dispatch (one slot, frozen caps)

Precondition: hardened script committed/pushed on the R1.H2 ref
first — the slot checks out the ref, so dispatching before push
runs the old unhardened script. Then, exactly:

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_plateau_actual_t15_t16.py \
  -f args="--t 15 --b0-15 3000000" \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30
```

B0=3e6 explicit in args (not just the default), cap900 =
inner_timeout_seconds=900, partial cadence at script defaults
(20k primes/120 s). No t16, no B0/cap raise, no pairing shards —
those remain Jason decisions per swarm121.

Acceptance (slot.log, RESULT+EXIT required):
- `phase=start` partial present early (proves hardened script on
  ref; its absence = wrong/stale ref, vacuous slot, do not score).
- Success = summary RESULT + EXIT:0, scored whole as (B0, A,
  B_taper, S-inclusion, W_all, ceiling, margin, rho_needed,
  slope_last, extrap_cross_B0) for actual_opt and incl-S-odd.
- EXIT:124 = cap900 expiry: score only the partial slope
  (checkpoint/enumerating/signal lines, density params); envelope
  still unmeasured, no rerun/raise without Jason.
- Missing RESULT lines entirely (e.g. numpy import failure —
  kind=python installs pari-gp only) = slot failure, not data.

Outcome tree unchanged from swarm121: incl-S margin ≥0 ⇒ pairing
priceable at frozen B0; (-2,0) ⇒ reprice one B0 step for Jason;
≤-5 / near predicted -3.76 ⇒ defer t15 delta, feed slope to
t16–C19 pricing. Exact W_S (p=2,3) remains the only parallel
light item. Jason decisions owed: B0>3e6, cap>900/shard — none
owed for this frozen measurement itself.

RESULT swarm122_delta_t15_harden hardened=1 partial_phases=start,checkpoint,enumerating,enumerated,signal partial_cadence=20000primes_or_120s partial_params=density_opt_32.5_32.5_ceil47.8360_labelled_partial1_final0 density_RESULT_before_actual_opt_grid=1 sigterm_exit=124 py_compile=OK smoke_B0_2000_EXIT0_W20.5379 timeout_smoke_2s_EXIT124_signal_p479939_W41.3274_not_envelope_RESULT full_run=0 dispatch=1_slot_kind_python_t15_B0_3000000_inner900_timeout30_R1H2_ref precondition=push_hardened_script_first B0_or_cap_raise=Jason delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0

## Friction footer

- Trouble: original script evaluated `optimise_actual` inside the
  rows list literal, so even the density RESULT was gated on the
  grid; and checkpoint RESULTs were post-enumeration only.
  Rule: in envelope scripts, print start/density RESULTs before
  any grid/enumeration they do not depend on, flush every RESULT,
  and label pre-final lines partial=1 final=0 with fixed params.
- Trouble: signal line first reported the last emitted checkpoint,
  silently discarding up to 20k primes of progress. Rule: timeout
  handlers recompute from live state, not last-emit state.
- Measure: 2 s SIGTERM smoke converted timeout=no-data into a
  checkpoint slope + live signal line; the cap900 slot can now be
  scored on any outcome except import failure.
