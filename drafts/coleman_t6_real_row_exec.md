# Coleman t6 p5 — exact steps to a real named row vs validator

Date: 2026-12-20. H2 swarm15 8/10, this file only. No Lean, no git,
no heavy CAS run by author; nothing committed/pushed/submitted.
Tuple: t=6, p=5 (p=3 bad, 3∣t), genus g=5, Branch A slice
`y≡0 mod 12` (no mod-5 restriction), Selmer kerDim=3 = thr t−3
**zero slack, unconditional** (bnfcertify=1), gate_disks = all 3
affine disks `#C6(F5)=3`: known pair `(y,W)=(0,±1)` + ramified
`(1,0) mod 5`, c0 disks = ramified only. Consumer:
`drafts/coleman_t6_validator.py --strict`. A PASS is
`FULL_STAGE1_EXPORT` at best — Stage-1, necessary-not-sufficient,
closes nothing (membership promotion + Lean instantiation separate).

## 0. State / blockers up front

1. **No t6 exporter and no real data exist.** Only the validator
   (self-tested, synthetic fixture shape-only) and its `OWED_DATA`.
   `drafts/coleman_t6_p5_logD0_export.json` verified absent
   2026-12-20. Step 1 below is writing the exporter; there is
   nothing to "just run" yet.
2. **Schema collision, decide before coding:** validator expects
   its native `coleman_branchA_t6_p5/v1` shape — scalar
   `named_gate_row.c0` (int), `kernel_basis_c0_mod` a flat int
   list. Contract `coleman_export_contract.md` §1–§2 wants
   `coleman_d0/v2` with `c0` a per-disk dict; the validator
   **rejects** a dict c0 (`c0 must be an int rep`). Decision for
   this slot: exporter emits validator-native v1 fields **plus**
   additive v2 metadata (`branch`, `slice`, `gate_disks`,
   `internal_guard`, `kernel_dim`; validator ignores extras),
   deviation logged in the JSON `schema_note`. Do not patch the
   validator mid-slot to chase v2; parameterising validators is
   contract §6 work, separately priced.
3. **Ramified endpoint unverified at p=5.** Centre is the
   Weierstrass point `P*=(r,0)`, `r≡1 mod 5`, `g_6(r)=0`
   (not y=1, `g_6(1)=45`). C7 evidence
   (`coleman_ramified_disk_route.md` §0): direct integral to a
   ramified-disk centre fails in Sage, but Weierstrass-endpoint
   `coleman_integrals_on_basis(W,P0)` works both algorithms.
   Here P* itself is Weierstrass, so `D0→P*` is the analogue —
   expected to work, **not yet observed**. Probe gate in Step 3
   exists for exactly this; fallbacks pre-registered there, not
   improvised in-slot.
4. **Clean intersection may be empty.** Whether functionals
   `α↦α₀`, `α↦c0` on the D0 kernel mod 5 jointly hit units is
   unknown until data exists. Empty ⇒ evidence JSON + routing
   (§5), not a failed curve, not a prime switch (no backup prime
   at t6: `#C(F7)=13`, `#C(F11)=12` rejected).
5. Membership (cond2 halving / finite-index log matrix) and Lean
   p5 `diskOf_spec` are **not** this slot and remain owed after
   any PASS. Zero slack: rank≤3 is exactly threshold.

## 1. Step 1 — write exporter `drafts/coleman_t6_export.py` (light, swarm)

Adapt `drafts/coleman_t8_export_fix.py` (the conforming shape:
`--prec/--guard-prec/--internal-guard`, scaling `s≥0`, A_hol
screening, refuse-overwrite, RESULT line every exit). Do **not**
use `sage_coleman_general_script.py` (old `--guard` semantics,
c0-lead gate, hol/full confusion) or Branch B JSON shape.
Deltas from t8, all mandatory:

- Pins: T,P,G=6,5,5; KERDIM,THR=3,3; provenance string must
  contain `unconditional` (validator checks); selmer pointers
  `drafts/pari_20261219_t6_selmer_fast2.log` (RESULT kerDim=3,
  GRH=1 in that log — certify is what upgrades it) +
  `drafts/pari_20261219_t6_certify.log`. Both verified present.
- Model: scaled monic, variable `"x"`, `u=y/4`, `V=W/4^6`,
  `omega_i = 2·4^(i+1−6)` × Sage basis_i, i=0..9 (per-index
  `basis_factor` list of [num,den], each a 5-adic unit);
  `K(5)**int(...)`, never float `5**negative`.
- Per precision (prec, then guard_prec, same long-lived process,
  working prec = prec+internal_guard): two Coleman calls.
  (a) D0 log row via conjugate pair desk `(0,-1)→(0,0)`, halved,
  length 2g=10, scaled `exported = 5^s·true`, `s=max(0,-mv)`;
  kernel = right_kernel of 1×10 row, primitive-normalised rows;
  `kernel_dim` reported as-is (expected 9=2g−1 for rank-1 D0;
  **not** asserted = Selmer kerDim 3; other value = STOP-explain).
  (b) c0 integral vector `I_j = ∫_{D0}^{P*} omega_j`, j=0..4
  (holomorphic only; Sage returns 10, truncate after applying
  basis factors), endpoint P* in scaled coords `X=r/4, V=0`,
  r = Hensel root of g_6 mod 5^(working prec), r≡1 mod 5,
  asserted `g_6(r)≡0`, `g_6'(r)≡4 mod 5` unit. Basepoint
  D0 = desk (0,0) = (y,W)=(0,1); state it in JSON.
  Per-basis-row `c0_i = Σ_j alpha_ij·I_j` mod 5^prec, aligned
  with `kernel_basis_hol_mod`. Negative-valuation c0_i or I_j
  reaching export = raise, never ship null (t8 `padic_to_int_mod`
  discipline).
- Named row = clean intersection, deterministic: import/replicate
  validator `intersection_search(kernel_hol, kernel_c0 mod 5)`;
  if found, `combo_coeffs` = its F5 coeffs lifted to 0..4,
  `alpha_full/alpha_hol/c0` = that exact combo mod 5^prec
  (validator rechecks combo→row and combo→c0 mod 5^K, K=prec,
  mode `"mod"`). Normalisation α₀≡c0≡1 mod 5 by construction.
  If not found: still write JSON with basis + c0s + functional
  values, `named_gate_row: null`, `gate_status:
  NOT_CERTIFIED_INTERSECTION_EMPTY`, exit 1. Never pick a
  per-disk row instead (proves nothing, branchA_next §3).
- Guard matching (the t6-specific trap): guard kernel basis may
  drift from primary, so applying the same coeffs to guard rows
  need not reproduce the named row mod 5^prec. Exporter must
  match each guard basis row to a primary row: guard row scaled
  by a unit u∈{1,2,3,4} congruent to primary row mod 5^prec on
  all 10 entries, c0_guard scaled by same u; then
  `alpha_hol_guard/c0_guard` = combo over matched guard rows.
  Any unmatched row ⇒ `UNCERTIFIED_GUARD_DRIFT`, stable=0,
  exit 1, JSON written as evidence. Never rename a different
  row, never relax congruence to mod 5, never compute once at
  guard prec and truncate (that makes the guard vacuous).
- Forbidden: any `j0` key at any depth; hand-edited JSON after
  the run; `--force` overwrite path.
- `--self-test` (light, no Sage): disk table = [(0,1),(0,4),(1,0)],
  monic coeffs, basis factors 5-units, Hensel r mod 5^6,
  intersection found/empty fixtures, guard-match incl. unit
  scaling + drift fixture, combo reproduces row+c0 on synthetic
  basis, j0-key absence. RESULT line + exit 0.

## 2. Step 2 — pre-flight (same turn as launch, light, all must hold)

1. One heavy CAS machine-wide (no concurrent Sage/PARI/Lean/
   halving/certify); main owns slot order vs t8 export / halving.
2. `test ! -e drafts/coleman_t6_p5_logD0_export.json`.
3. `test -x ~/miniforge3/envs/sage/bin/python` (verified present
   2026-12-20; bare `python3`/`sage` is not the pinned interpreter).
4. `free -h` sane; script sha256 recorded in run log header.

## 3. Step 3 — commands (exact, repo root, in order; `<rundate>`=run date)

Step A, light self-tests, cap 60s each, both EXIT:0 or stop
(code-fix slot, no Sage):

```sh
timeout 60 python3 drafts/coleman_t6_export.py --self-test \
  > drafts/coleman_t6_p5_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t6_p5_selftest_<rundate>.log
timeout 60 python3 drafts/coleman_t6_validator.py --self-test \
  >> drafts/coleman_t6_p5_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t6_p5_selftest_<rundate>.log
```

Step B, endpoint probe (inside the CAS slot, before production):
exporter flag `--probe-endpoint` doing only call (b) at prec 4,
cap **300s**. Acceptance: 10 basis values returned, no exception,
holomorphic valuations recorded. Pre-registered fallbacks, in
order, each logged: (i) reversed `P*→D0`, negate; (ii) conjugate
split `∫_{D0}^{P*} = ½(∫_{(0,-1)desk}^{P*} + ∫_{(0,0)desk}^{P*})`
only if both endpoints individually work and the identity is
stated in JSON. All fail ⇒ STOP, capture exception verbatim,
boundary-point route (`coleman_ramified_disk_route.md` §0.2
fallback) is a new design slot — do not burn the production cap.

Step C, production export (the one heavy CAS job), outer cap
**1800s** (genus 5, two precisions × two Coleman calls; t8 sheet
pre-registered the same cap at genus 7 — ceiling, not estimate;
EXIT:124 = record + diagnose, extension is Jason's decision):

```sh
timeout 1800 ~/miniforge3/envs/sage/bin/python \
    drafts/coleman_t6_export.py \
    --prec 10 --guard-prec 15 --internal-guard 8 \
    --out drafts/coleman_t6_p5_logD0_export.json \
  > drafts/coleman_t6_p5_export_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t6_p5_export_<rundate>.log
```

Step D, strict validation + hash, light, cap 60s:

```sh
timeout 60 python3 drafts/coleman_t6_validator.py --strict \
    drafts/coleman_t6_p5_logD0_export.json \
  > drafts/coleman_t6_p5_validate_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t6_p5_validate_<rundate>.log
sha256sum drafts/coleman_t6_p5_logD0_export.json
```

Step E, eyeball pins validator does not enforce: schema string +
`schema_note` deviation, `branch "A"`, `slice "y = 0 mod 12"`,
`gate_disks` = all three disks, `membership` contains `Stage-1`,
basepoint/centre stated, selmer pointers per §1.

## 4. Acceptance gates (all required for "t6 real row done")

- Exporter RESULT present (missing = failure regardless of exit):
  `RESULT exit=0 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=<n>
  prec=10 guard_prec=15 stable=1 ortho=1 elapsed=<s>`, EXIT:0;
  `elapsed` recorded to price t9/t12/t15/t18 p5 exports.
- Validator `--strict` EXIT:0: `PASS_ALL_DISKS`
  (`PASS_ALPHA0_UNIT` known pair + `PASS_C0_UNIT` ramified on the
  **same** row) + `FULL_STAGE1_EXPORT` — gate recomputed from
  exported integers (c_e, d_e, Hensel r all validator-side; c0
  the only trusted Coleman number), D0-orthogonality mod 5^10,
  hol=full[:5], combo→row+c0, guard row/c0 unchanged mod 5^10
  with same verdict, disks = recomputed table, provenance exact.
  `GATE_ONLY` under `--strict` = slot FAIL, not a partial pass.
- sha256 in validation log; docs (STATUS/plan/README/
  OBLIGATIONS/agents.md) updated same turn by main; nothing
  committed/pushed without Jason approval.
- Quoting rule: "t6 Stage-1 D0 row, α₀-unit + c0-unit gate PASS
  all 3 disks, unconditional Selmer ambient, zero slack" — never
  "t6 closed" / true-Ann until membership + Lean EXIT:0.

## 5. Failure routing (pre-registered; log evidence, don't stall)

- `exit=2` launch errors (bad prec / out exists / sage missing):
  fix pins, rerun once; not a mathematical result.
- Probe all-fallbacks-fail: §3 Step B stop; boundary-point design
  slot. Do not switch prime, do not recentre at y=1.
- `NOT_CERTIFIED_INTERSECTION_EMPTY`: log α₀/c0 functional values
  + kernel_dim. Route in order: (1) polygon rows — light search
  over exported basis combos against validator `gate_row`
  (basis rows + pairwise/small-support combos first; exhaustive
  F5^9 is not the plan, and polygon passes depend on lifts
  mod 25, so state search space honestly); (2) subdisk mod 25
  refinement of ramified disk; (3) more rows via Stoll/parity;
  (4) Route B for t6 only. A tie verdict
  (`NOT_CERTIFIED_TIE`) on any candidate is not a zero-existence
  proof — quote it as such.
- `UNCERTIFIED_GUARD_DRIFT` / `ortho=0` / validator REJECT on
  exporter-exit-0: convention or precision breach; quote error
  lines verbatim, fix exporter, rerun whole slot under a fresh
  output name (no hand-patching JSON, no deleting evidence
  without main's say-so).
- `UNCERTIFIED_PRECISION` from validator: only possible off the
  clean path (unit gates need K≥1); raise prec in a repriced
  rerun stating what changed — never silently.

## Friction footer

- Friction: the validator, the export contract, and the t8
  exporter each encode a different schema for the same object
  (scalar c0 v1 / dict c0 v2 / v2-with-empty-c0), and the
  validator silently rejects the contract's shape. An exporter
  written contract-first would burn the CAS slot producing a
  JSON its own consumer refuses. Rule: every exec sheet names
  the consuming validator + exact c0 shape in §0 and treats
  schema harmonisation as separate priced work, never mid-slot.
  Expected effect: first real t6 row is judged by the validator
  that exists, deviation on the record.
- Friction: guard-prec stability is trivial for t8's single
  basis row but not for t6's combo row — basis drift between
  precisions breaks combo reproduction even when every integral
  is correct, and the tempting fix (compute at guard, truncate)
  destroys the guard's evidential value. Rule: combo-row
  exporters match guard basis rows to primary rows (unit scaling
  recorded) and fail loud on drift. Expected effect: guard
  verdict means precision stability, not arithmetic identity.
- Guessed: nothing about real data — α₀/c0 functionals, kernel
  dim, endpoint-call success, membership all explicit unknowns
  above; caps are pre-registered ceilings, not estimates.
