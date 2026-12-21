# Build: Coleman Sage slots on GitHub Actions

Scope: design only. No Lean/git/heavy CAS run by author.
Context: local VM balloon (~6.15 GiB held, ~1.8 GiB effective) blocks
Sage Coleman exports; heavy-slot GHA workflow exists (lean/gp/python,
per-target parallel concurrency, env + inner-timeout inputs, artifact
log copy). Sage is not yet a kind. Stage-1 exports landed locally:
C7/C13/C19/t8. Promotions/true-Ann = 0. Next exports per
finish_coleman.md: t10 -> t5 -> t6 -> t12/t14, gate= alpha0-unit or
c_e Newton polygon, never j0.

## 1. Install route (runner)

Options, in preference order:

1. **conda-forge micromamba** (matches local Sage 10.10):
   `mamba-org/setup-micromamba@v2` with `sage=10.10` from conda-forge,
   cache keyed on version. Install is several GB / minutes; cache
   restore makes repeat slots cheap. Pin exact version; log
   `sage --version` + `gp --version` (Sage-env GP 2.17.4 locally;
   runner apt GP differs — provenance rides log).
2. **apt `sagemath`** (Ubuntu): version lags, BBK Coleman API surface
   must be re-verified (`HyperellipticCurve_padic_field` via
   `H.change_ring(Qp(p,prec))` only). Only if conda cache fails.
3. Docker `sagemath/sagemath` image as job container: clean pin,
   but checkout/artifact paths and elan coexistence need care;
   viable for sage-only kind.

Recommendation: micromamba + cache, new workflow kind `sage`
running `sage -python <target> <args>` under inner timeout.

## 2. Workflow changes (exact)

- Add `sage` to kind description; install step `if: inputs.kind == 'sage'`
  (micromamba, sage=10.10, cache-environment true).
- Run step case: `sage) /usr/bin/time -v $TO sage -python "${target}" ${args} ;;`
- Artifact copy already grabs `drafts/*.log` + DISCARD json; extend to
  `drafts/coleman_*_export*.json` so exports land in artifact.
- Concurrency already per kind+target: parallel per curve, serial
  same curve. Caps frozen per dispatch inner_timeout_seconds.
- Machine report already logs free/nproc/head sha.

## 3. Script readiness (before first dispatch)

- `drafts/sage_coleman_general_script.py` self-test must pass under
  plain python3 first (toy, definitions-load discipline).
- Traps pinned in every brief/export: scaled monic model
  (u=4X, W=4^t V), variable `'x'`, basis length 2g, differential
  conversion omega_i = 2*4^(i+1-t) X^i dX/(2V), `K(p)**int(mv)`
  never float `p**negative`, A_full vs A_hol both reported, stop on
  disagreement.
- Export contract (coleman_export_contract.md): gate= field required,
  kernel_dim, A_full/A_hol pass rows, precision, model hash, sage
  version, sha256 of export in log; RESULT line mandatory —
  missing RESULT = failure even on EXIT:0.
- Ramified disk: direct Frobenius on P* fails structurally; route
  via Q_p-rational Weierstrass point W, tiny(W,P*)-coleman(W,P0).
  Do not export unit-c0 claim for C7 at P*.

## 4. Dispatch queue (parallel, caps frozen)

1. Smoke: t8 re-export (known Stage-1, alpha0_hol_mod3=1) cap900 —
   must reproduce kernel_dim/gate before any new curve is trusted.
2. t10 p3 Stage-1 cap1800; t5 p5 cap1800 (intersection dimension
   first, one row gates all disks); t6 p5 cap1800.
3. t12 p5, t14 p3, t11 p3 cap1800 each.
4. C13/C19 promotions only after label gates ([269], delta_class,
   kerDimUpper) — not Stage-1 reruns.
Acceptance per slot: RESULT + export json in artifact + sha256 +
verifier same slot; labels travel whole (GRH/Stage-1/not true-Ann).

## 5. Risks

- Conda cache miss = long install inside job timeout; set
  timeout_minutes headroom, inner cap still frozen.
- Sage version drift changes Coleman rows silently: smoke t8
  reproduction is the guard; any drift = STOP, re-pin.
- Export json not in artifact = slot wasted; §2 copy extension
  lands in same push as first dispatch.

## Friction footer

Friction: Coleman exports blocked locally by balloon while GHA route
existed for lean/gp/python only; sage kind was the missing lane.
Rule: every heavy toolchain (lean/gp/python/sage) gets a workflow
kind + smoke reproduction of a known result before new production
dispatches; export artefacts must be in the artifact copy list in
the same push.
