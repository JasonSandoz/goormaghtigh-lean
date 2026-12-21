# Coleman t6 p5 exporter — write spec (t8-fix analogue)

Date: 2026-12-20. H2 swarm18 10/10, this file only. No Lean, no git,
no heavy CAS, no code run by author; nothing committed/pushed/submitted.
Tuple: t=6, p=5 (3∣t, so p=3 bad), genus g=5, Branch A slice
`y≡0 mod 12`, Selmer kerDim=3 = threshold 3, **zero slack,
unconditional** (bnfcertify=1). Gate disks = all 3 affine disks
`#C6(F5)=3`: known pair `(y,W)=(0,±1)` + ramified `(1,0) mod 5`;
c0 owed for the ramified disk only. Consumer:
`drafts/coleman_t6_validator.py --strict`. Companion exec sheet:
`drafts/coleman_t6_real_row_exec.md` (slot commands/failure routing);
this sheet is the *code-writing* spec for the still-unwritten
exporter `drafts/coleman_t6_export.py`. A PASS is
`FULL_STAGE1_EXPORT` at best — Stage-1, necessary-not-sufficient,
closes nothing, no true-Ann claim (membership promotion + Lean
instantiation are separate).

## 0. Template: copy the t8 fix, port the deltas — nothing else

Start from `drafts/coleman_t8_export_fix.py` as the skeleton
(it landed 2026-12-20: `RESULT exit=0 … kernel_dim=13
alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1
elapsed=29.08`, Sage 10.10). Keep its architecture verbatim where
possible: pure-pin helpers + `build_export` as a pure function of
computed data + Sage confined to `compute_at_prec`/`main` (imported
only after the `--self-test` return, so self-test is Sage-free) +
RESULT line last on every exit path. Forbidden templates:
`sage_coleman_general_script.py` (old `--guard` semantics, c0-lead
gate, hol/full confusion), Branch B logD0 JSON shape (guard<prec,
negative scaling), `make_exporter.py` output unreviewed.

The three t8 fixes carry over unchanged in spirit, re-instantiated
at p=5:

1. **Guard.** `--internal-guard` (default 8, working digits only,
   exported under that name) vs `--guard-prec` (default 15, a full
   rerun of log+kernel+c0 in the same process). Never a bare
   `--guard` flag; never export internal digits as `guard`.
   Congruence of the named row **and c0** mod 5^prec asserted;
   mismatch = `UNCERTIFIED_GUARD_DRIFT`, stable=0, exit 1, JSON
   still written as evidence. Never rename a different row into
   the named row, never relax to mod 5, never compute once at
   guard prec and truncate (vacuous guard).
2. **Scaling.** `D0_log_scaling_exponent s = max(0,-mv) ≥ 0`,
   `exported_row = 5^s · true_row`, mv also exported
   (`D0_log_min_valuation`) so s is auditable; s computed from the
   run, never hardcoded (t8 observed mv=-1, s=1; t6 mv unknown).
3. **A_hol selection.** Gate functionals screened on
   `alpha_hol = alpha[:5]` only; a row primitive only in its
   non-holomorphic tail never qualifies. At t6 selection is the
   clean intersection (below), not t8's first-pass-row rule.

## 1. PATH pin (the t8 lesson, now load-bearing)

The t8 exec/audit sheets pinned the interpreter
(`~/miniforge3/envs/sage/bin/python`) but **not PATH**, and the
first launch died at `from sage.all import …` with
`FileNotFoundError: 'gap'` (Sage imports gap at startup; gap lives
in the env `bin/`, found only via PATH) —
`drafts/coleman_t8_p3_export_20261220_gap_path_fail.log`, EXIT:1,
no RESULT line. The rerun with PATH pinned succeeded in 29.08s.
Therefore every Sage invocation in the t6 slot, and the usage
string in the exporter docstring, must read exactly:

```sh
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
    ~/miniforge3/envs/sage/bin/python \
    drafts/coleman_t6_export.py \
    --prec 10 --guard-prec 15 --internal-guard 8 \
    --out drafts/coleman_t6_p5_logD0_export.json
```

Pre-flight (light, same turn as launch): `test -x
~/miniforge3/envs/sage/bin/python`, `test -x
~/miniforge3/envs/sage/bin/gap`, output JSON absent, `free -h`
sane, one heavy CAS machine-wide (main owns slot order). The
exporter's Sage-import failure message must name the PATH/gap
cause (`sage=missing` RESULT token retained, exit 2), and the
import must be wrapped so a gap-style `FileNotFoundError` cannot
escape as a bare traceback with no RESULT line — t8's failure
mode. Bare `python3` is correct **only** for `--self-test` and
the validator; bare `sage` is never the pinned interpreter.

## 2. Precisions (explicit in command, never defaults relied on)

- `--prec 10`, `--guard-prec 15`, `--internal-guard 8`, mirroring
  t8 exactly so the two unconditional Branch A rows are
  precision-comparable. Working prec = prec+8 = 18 primary,
  15+8 = 23 guard. Validation: `guard_prec > prec ≥ 1`,
  `internal_guard ≥ 0`, else exit 2 `bad_prec=1`.
- One long-lived process computes primary then guard rerun; do
  not split into two launches (basis-drift matching, §4, needs
  both kernels in one process, and a second Sage startup re-pays
  the gap-import risk).
- Cap: outer `timeout 1800` as in the exec sheet — a ceiling, not
  an estimate. Pricing note: t8 genus 7, one Coleman call per
  precision, took 29.08s; t6 is genus 5 but **two** calls per
  precision (D0 log + c0 integral, §3) plus an endpoint probe, so
  do not shrink the cap on genus grounds; record `elapsed=` to
  price t9/t12/t15/t18 p5. EXIT:124 = record + diagnose;
  extension is Jason's decision, never silent.
- Endpoint probe before production (exec sheet Step B):
  `--probe-endpoint` flag doing only the c0 call at prec 4,
  cap 300s, same PATH pin. The Weierstrass-endpoint call
  `D0→P*` is expected-but-unobserved at p=5; fallbacks
  pre-registered in the exec sheet, not improvised.

## 3. Model pins and the two Coleman calls per precision

- Pins: `T,P,G = 6,5,5`; `KERDIM,THR = 3,3`; provenance string
  contains `unconditional` (validator checks);
  `selmer.log_pointer = drafts/pari_20261219_t6_selmer_fast2.log`,
  `certify_log_pointer = drafts/pari_20261219_t6_certify.log`.
  Grep-pin both pointers in the launch turn (t8 lesson: sheets
  said patch a stale pointer that was already patched — grep
  only, sha256 the exporter, any drift = STOP and re-audit).
- Model: `W^2 = g_6(y) = 4·R_12(y) − 3`, `W = 2x+1`, basis
  `omega_j = y^j dy/W`, full length 2g=10, holomorphic = first 5.
  Scaled monic Sage model: variable `"x"`, `X = y/4`,
  `V = W/4^6`, `HK = H.change_ring(Qp(5, prec_int))` before
  `coleman_integrals_on_basis`,
  `omega_i = 2·4^(i+1−6)` × Sage basis_i, per-index
  `basis_factor` list of `[num,den]` (i=0..9, each a 5-adic
  unit — eyeball-checked, validator skips this shape, §5).
  `K(5)**int(...)`, never float `5**negative`. Assert genus 5,
  monic, basis length 10.
- Call (a) D0 log row: conjugate pair desk `(0,-1)→(0,0)`,
  halved, as t8. Row 0-to-precision = raise (model/input wrong).
  Kernel = `right_kernel` of the 1×10 scaled row,
  primitive-normalised basis rows; `kernel_dim` reported as-is,
  expected 9 = 2g−1 for a rank-1 D0 row, **not** asserted =
  Selmer kerDim 3; any other value = STOP-and-explain even if
  the validator passes.
- Call (b) c0 vector: `I_j = ∫_{D0}^{P*} omega_j`, j=0..4
  (Sage returns 10; apply basis factors, then truncate).
  `P* = (r,0)`, r the Hensel root of g_6 with r≡1 mod 5
  (not y=1: g_6(1)=45), lifted mod 5^(working prec), asserted
  `g_6(r)≡0`, `g_6'(r)` a 5-adic unit; scaled coords
  `X = r/4, V = 0`. Basepoint D0 = desk (0,0) = (y,W)=(0,1),
  stated in JSON. Per-basis-row `c0_i = Σ_j alpha_ij·I_j`
  mod 5^prec, aligned with `kernel_basis_hol_mod`.
  Negative-valuation entry reaching export = raise, never ship
  nulls (t8 `padic_to_int_mod` discipline, p=5).

## 4. Named row: clean intersection + guard matching (t6-specific)

- Selection: replicate/import validator
  `intersection_search(kernel_hol, kernel_c0 mod 5)` — one row
  with α₀ a 5-adic unit (known pair) **and** c0 a 5-adic unit
  (ramified), normalised α₀≡c0≡1 mod 5. `combo_coeffs` = the
  F5 coefficients lifted to 0..4; `alpha_full/alpha_hol/c0` =
  that exact combo mod 5^prec, `mode "mod"`, `K = prec`
  (validator rechecks combo→row and combo→c0 mod 5^K). Never a
  per-disk row (proves nothing), never a j0 pattern (validator
  rejects any `j0` key at any depth; self-test asserts absence).
- Empty intersection: JSON still written with basis + c0s +
  functional values, `named_gate_row: null`,
  `gate_status: NOT_CERTIFIED_INTERSECTION_EMPTY`, exit 1.
  Routing (polygon rows → subdisk mod 25 → more rows → Route B;
  no backup prime at t6) is the parent's, per exec sheet §5 —
  the exporter must not switch prime, widen disks, or rerun
  hoping for a new basis.
- Guard matching: guard kernel basis may drift, so the same
  combo coeffs on guard rows need not reproduce the named row.
  Match each guard basis row to a primary row up to a unit
  u∈{1,2,3,4} congruent mod 5^prec on all 10 entries, scale its
  c0 by the same u, then `alpha_hol_guard/c0_guard` = combo over
  matched guard rows. Any unmatched row ⇒
  `UNCERTIFIED_GUARD_DRIFT`, stable=0, exit 1. (t8 needed only
  single-row matching with scale ∈{1,2}; the combo/unit version
  is the one genuinely new piece of code — unit-test it hardest.)

## 5. Export shape and acceptance gates

Schema decision (exec sheet §0.2, do not relitigate mid-write):
emit validator-native `coleman_branchA_t6_p5/v1` — scalar int
`named_gate_row.c0`, flat int list `kernel_basis_c0_mod` — plus
additive v2 metadata (`branch`, `slice`, `gate_disks`,
`internal_guard`, `kernel_dim`, `D0_log_min_valuation`,
`gate_status`, `guard_stable`, `ortho_mod_ok`); deviation logged
in JSON `schema_note`. Do not emit contract-v2 dict-c0 (validator
rejects it) and do not patch the validator in this slot.
Refuse-overwrite `--out`, no `--force`. RESULT line last on
every exit path; missing RESULT = failure regardless of exit code.

Write-plan order (light swarm slot, then main-owned CAS slot):
(1) skeleton ported from t8 with pins swapped; (2) pure helpers
(disks, monic coeffs, basis factors, scaling, Hensel r,
intersection, guard match) + synthetic-fixture `build_export`;
(3) `--self-test`: disk table `[(0,1),(0,4),(1,0)]`, monic
model + known points, basis-factor 5-units, Hensel r mod 5^6,
scaling s=max(0,−mv), tail-primitive trap skipped,
intersection found/empty fixtures, guard match incl. unit
scaling + drift fixture, combo reproduces row+c0, j0-key
absence, functional-zero rejection — `RESULT exit=0 self_test=1`;
(4) Sage `compute_at_prec` + `--probe-endpoint`; (5) docstring
usage with the §1 PATH-pinned command verbatim.

Acceptance (all required; validator PASS necessary, not
sufficient): exporter RESULT exactly of the form
`RESULT exit=0 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=<n>
prec=10 guard_prec=15 stable=1 ortho=1 elapsed=<s>`, EXIT:0,
`kernel_dim` manually gated to 9-or-explain; validator
`--strict` EXIT:0 with `PASS_ALL_DISKS` + `FULL_STAGE1_EXPORT`
(bare `GATE_ONLY` under `--strict` = slot FAIL); Step-D eyeball
pins the validator does not enforce: schema string +
`schema_note`, `branch "A"`, `slice "y = 0 mod 12"`,
`gate_disks` = all three disks, every `basis_factor[i]`
num/den ≢ 0 mod 5 (10 pairs), `membership` contains `Stage-1`,
basepoint/centre stated, selmer pointers per §3. Export sha256
in the validation log; docs updated same turn by main; nothing
committed/pushed without Jason approval. Quote a PASS as "t6
Stage-1 D0 row, α₀-unit + c0-unit gate PASS all 3 disks,
unconditional Selmer ambient, zero slack" — never "t6 closed".

Failure tokens pre-registered: exit 2 `bad_prec=1` /
`out_exists=1` / `sage=missing` (launch error, fix pins, rerun
once — `out_exists` after a crash may be partial JSON: inspect,
removal only on main's say-so); exit 1 `gate=coleman` (model/API
drift, capture exception, code-diagnosis slot);
`NOT_CERTIFIED_INTERSECTION_EMPTY`; `UNCERTIFIED_GUARD_DRIFT`;
`ortho=0` (export invalid even if gate passes; never hand-patch
JSON). Validator REJECT on an exporter-exit-0 JSON = contract
breach, quote error lines verbatim, fix exporter, rerun whole
slot under a fresh output name.

## Friction footer

- Friction: the t8 slot's first launch burned a CAS-slot opening
  on `FileNotFoundError: 'gap'` because both sheets pinned the
  interpreter path but not PATH, and the failure escaped as a
  traceback with no RESULT line — indistinguishable at a glance
  from a mathematical failure. Rule: every Sage command in every
  exec sheet and exporter docstring carries the
  `PATH=$HOME/miniforge3/envs/sage/bin:$PATH` prefix verbatim,
  pre-flight tests `bin/gap` as well as `bin/python`, and the
  exporter wraps the Sage import so import failure still prints
  a RESULT line. Expected effect: launch is copy-paste; an
  environment failure can never masquerade as a gate verdict.
- Friction: t6 has three schema shapes in play (validator v1
  scalar c0 / contract v2 dict c0 / t8 v2 empty c0) and the
  validator silently rejects the contract shape, so "port the
  t8 exporter" is true for architecture and false for the c0
  fields. Rule: the write spec names the consuming validator
  and exact c0 shape up front (§5) and lists schema
  harmonisation as separate priced work. Expected effect: the
  first real t6 row is judged by the validator that exists,
  deviation on the record.
- Guessed: wall time (1800s cap retained as ceiling; t8's 29.08s
  at genus 7 does not price t6's second Coleman call or the
  unobserved ramified-endpoint call), `kernel_dim=9` (expected
  for rank-1 D0, asserted by neither exporter nor validator —
  hence the manual STOP-and-explain gate), and whether the
  clean α₀∩c0 intersection is nonempty at all.
