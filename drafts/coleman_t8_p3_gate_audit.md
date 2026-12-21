# Coleman t8 p3 — next-slot gate audit: GO, with 3 stale-sheet corrections

Date: 2026-12-20 (~02:00 PST). H2 swarm17 9/10, this file only.
No Lean, no git, no heavy CAS run by author (read/grep/`test`/
`sha256sum` only; self-tests not run — they are Step A of the
slot); nothing committed/pushed/submitted.
Audited: `drafts/coleman_t8_p3_exec.md` (swarm12 sheet) against
`drafts/coleman_t8_export_fix.py` +
`drafts/coleman_t8_p3_validator.py` as on disk, and against
`drafts/next_cas_lane_order.md` (swarm16) queue state.
Verdict: **GO as the next heavy-CAS slot**, commands verbatim
from the exec sheet, subject to the corrections in §1 and the
extended eyeball pins in §3. A PASS is `FULL_STAGE1_EXPORT` at
best — Stage-1, necessary-not-sufficient, closes nothing, no
true-Ann claim. H2 remains open.

## 0. Queue gate: this really is the next slot now

Lane order was C19 prod → t5 diag N=1400 → (slot 1b t5 prod
jumps ahead on diag PASS) → **Coleman t8 p3** → t10 v3 export.
All predecessors have landed since that sheet was written:

- C19 prod N=200: `RESULT stoll_q t=19 s=6 cond2=1 …
  N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`,
  `EXIT:0` (`halving_c19_prod_v6_n200_20261220.log`), Q-verifier
  `ok=1 VERIFY_EXIT:0` (`stoll_q_c19_verify.log`). No
  EXIT:4/124 preemption; §2 order proceeds as written.
- t5 diag N=1400 PASS (`cond2=1 … N=1400/1410 … EXIT:0`,
  `LMAX 854`), so slot 1b fired at
  `Nprod = ceil10(854+28+15) = 900` and landed: t5 prod N=900
  `cond2=1 … stable=1 constancy=mod4 GRH=unknown isoUsed=0`,
  `EXIT:0`, verifier `ok=1` (sha256 `ca570485…` pinned in
  `stoll_q_t5_verify.log`). Diag/prod labels as in those logs;
  neither is quoted further here.
- Therefore nothing jumps ahead of Coleman t8 p3; t10 v3 export
  stays behind it (GRH-conditional prerequisite, payoff two
  slots away). Do not bundle t10 generation's PARI run, t6 p5
  (exporter still unwritten), or any Lean check into this slot:
  one heavy CAS at a time, main agent only, `free -h` sane
  before launch (C19 prod header showed MemAvailable ≈450 MB
  under load — never launch into swap).

## 1. Corrections to the exec sheet (apply at launch, do not edit it mid-slot)

1. **Stale-pointer patch is already done — do NOT patch.**
   Exec §0 / lane-order §2 say the exporter hardcodes
   `selmer.log_pointer = drafts/pari_20261219_t8_selmer_fast1.log`
   and main should patch it to the v3 log in the launch turn.
   On disk today the exporter already reads
   `"log_pointer": "drafts/pari_20261220_t8_selmer_v3.log"`
   (certify pointer `drafts/pari_20261219_t8_certify.log`,
   correct). Launch-turn action is reduced to a grep pin
   (§2 Step 0); editing the exporter now would only invalidate
   the sha256 pin below for no gain.
2. **Membership wording is stale; ceiling is not.** Exec
   header/§3 say membership half (cond2 halving) is "at the
   EXIT:4 repricing stop" / "until cond2 membership lands".
   Superseded: t8 prod halving N=1280 landed `cond2=1`,
   Q-verifier `ok=1`, and the cond2 Lean bridge checked
   EXIT:0 (status_2217). That does **not** promote a Coleman
   row: the export is still Stage-1 until the identification/
   membership promotion + Lean Coleman instantiation EXIT:0.
   Quote a PASS as: "t8 Stage-1 D0 row, α₀-unit gate PASS on
   known-pair disks, unconditional Selmer ambient (kerDim 3/5),
   prec 10/guard 15 stable" — never "t8 closed", never true-Ann.
3. **Validator does not check basis-factor units for the
   actual shape.** Exec §3 claims the validator recomputes
   "basis factors 3-adic units". In code it only checks
   `basis_factor` if it is an `int` or a length-2 int list;
   the exporter emits a length-14 list of `[num, den]` pairs,
   which passes through unchecked. Same class of gap as the
   schema string (completeness checks presence, not value),
   `branch`, `slice`, `gate_disks`, `kernel_basis_c0_mod`,
   `named_gate_row.c0`, and the exact `log_pointer` value
   (non-placeholder only). All are covered by the extended
   Step D eyeball pins in §3 — validator PASS alone is not
   the acceptance gate.

Everything else in the exec sheet verified against code:
argparse flags (`--prec/--guard-prec/--internal-guard/--out/
--self-test`, no `--guard`, no `--force`), defaults 10/15/8,
refuse-overwrite, exit codes 2 (`bad_prec=1` / `out_exists=1` /
`sage=missing`) and 1 (`gate=coleman`, functional-zero,
guard-drift, ortho), RESULT-line forms, validator `--strict`
PASS string exactly
`PASS: gate certified on named row; FULL_STAGE1_EXPORT shape (Stage-1 until membership promotion)`,
j0-key rejection at any depth, A_hol-only screening with
α₀ normalised ≡1 mod 3, guard row matched on the full 2g row
by the exporter (validator rechecks hol part only — trust
`stable=1` for the full-row match, do not re-derive it).

## 2. Commands (exact; repo root; main agent only)

Pins at audit time (re-verify in launch turn; any drift =
STOP and re-audit, not a silent proceed):

- `sha256sum drafts/coleman_t8_export_fix.py` =
  `340da9239418ea9017cb301328b0defe181bee9367c2b5d135563e9e8de669ad`
- `sha256sum drafts/coleman_t8_p3_validator.py` =
  `8fa0dc6a7baa02f1a1f3fd78e4c296637e42d29793c7b9534aef876fc24b7f63`
- Output and all three run logs absent:
  `drafts/coleman_t8_p3_logD0_export_v2.json`,
  `drafts/coleman_t8_p3_{selftest,export,validate}_20261220.log`
  (if the slot slips past midnight PST, `<rundate>` = actual
  run date, never backdated; re-check absence under that name).
- `test -x ~/miniforge3/envs/sage/bin/python` holds; bare
  `python3`/`sage` is not the pinned interpreter for Step B.

Step 0 — light pins (seconds):

```sh
grep -n 'log_pointer' -A1 drafts/coleman_t8_export_fix.py
# must show pari_20261220_t8_selmer_v3.log, not fast1
test ! -e drafts/coleman_t8_p3_logD0_export_v2.json
free -h   # sane, no other heavy GP/Sage/Lean job live
```

Step A — self-tests, cap 60s each, both EXIT:0 or it becomes a
code-fix slot (no Sage run). `python3` is correct here: the
exporter imports Sage only inside `main()` after the
`--self-test` return, so the self-test is Sage-free by design.

```sh
timeout 60 python3 drafts/coleman_t8_export_fix.py --self-test \
  > drafts/coleman_t8_p3_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log
timeout 60 python3 drafts/coleman_t8_p3_validator.py --self-test \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log
```

Acceptance: `RESULT exit=0 self_test=1` and
`SELF-TEST PASS: …`, EXIT:0 both.

Step B — the one heavy CAS job, outer cap **1800s** (ceiling,
not estimate; no timed precedent for this exporter — record
`elapsed=` to price t6 p5; expiry EXIT:124 = record +
diagnose, extension is Jason's decision, never silent).
Precisions explicit, never defaults; one process does prec 10
then guard-prec 15 rerun internally — do not split, do not
add `--guard` (no such flag), do not substitute
`sage_coleman_general_script.py` or the Branch B logD0 shape.

```sh
timeout 1800 ~/miniforge3/envs/sage/bin/python \
    drafts/coleman_t8_export_fix.py \
    --prec 10 --guard-prec 15 --internal-guard 8 \
    --out drafts/coleman_t8_p3_logD0_export_v2.json \
  > drafts/coleman_t8_p3_export_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_export_<rundate>.log
```

Step C — strict validation, light, cap 60s. Flag order is
load-bearing: the validator's argv parse requires `--strict`
as `argv[1]` with exactly one file argument; file-first order
exits 2 with usage text, which is a launch error, not a FAIL.

```sh
timeout 60 python3 drafts/coleman_t8_p3_validator.py --strict \
    drafts/coleman_t8_p3_logD0_export_v2.json \
  > drafts/coleman_t8_p3_validate_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_validate_<rundate>.log
sha256sum drafts/coleman_t8_p3_logD0_export_v2.json \
  >> drafts/coleman_t8_p3_validate_<rundate>.log
```

## 3. Acceptance gates (all required; validator PASS is necessary, not sufficient)

- Step B RESULT line present (missing RESULT = failure
  regardless of exit code) and exactly:
  `RESULT exit=0 schema=coleman_d0/v2 t=8 p=3
  gate=alpha0_hol_mod3=1 kernel_dim=<n> alpha0_pass_rows=<k>
  prec=10 guard_prec=15 stable=1 ortho=1 elapsed=<s>`, EXIT:0.
  Manual value gates the code does not assert: `kernel_dim`
  expected **13** (= 2g−1 for a rank-1 D0 row; **not** Selmer
  kerDim 3 — any other value is STOP-and-explain, not a
  relabel, even if the validator passes) and
  `alpha0_pass_rows ≥ 1`.
- Step C EXIT:0 with the exact PASS string in §1, gate
  recomputed from the exported row (α₀-unit / c_e polygon,
  never j0), D0-orthogonality mod 3^10, hol = full[:7], combo
  reproduces row, guard hol row unchanged mod 3^10, disks =
  recomputed #C8(F3)=5 table. Bare `GATE_ONLY` under `--strict`
  is a FAIL of this slot, not a partial pass to quote.
- Step D eyeball pins (fields the validator does not enforce,
  §1.3): `schema == "coleman_d0/v2"`, `branch == "A"`,
  `slice == "y = 0 mod 12"`,
  `gate_disks == ["known_y0_W1","known_y0_W-1"]`,
  `kernel_basis_c0_mod == {}`, `named_gate_row.c0 == {}`,
  `gate_status == "PASS_ALPHA0_UNIT"`,
  `selmer.log_pointer == "drafts/pari_20261220_t8_selmer_v3.log"`,
  `membership` contains `Stage-1`, and **every**
  `basis_factor[i] = [num, den]` has `num % 3 != 0` and
  `den % 3 != 0` (14 pairs; the validator skips this shape).
  Do not hand-edit the JSON to satisfy any pin — a mismatch
  is an exporter fix + fresh slot.
- Export sha256 in the validation log; docs
  (STATUS/plan/README/OBLIGATIONS/agents.md) updated same turn
  by main; nothing committed/pushed/submitted without Jason
  approval. Record `elapsed=` in the status sheet to price
  the next Coleman export (t6 p5).

## 4. Failure routing (pre-registered; additions to exec §4 in bold)

- `exit=2 bad_prec=1 / out_exists=1 / sage=missing`: launch
  error, fix pins, rerun Step B once — not a mathematical
  result. **`out_exists` after a prior EXIT:124 or crash may
  mean a partial JSON from a kill during write (the exporter
  writes in one `json.dump` after both precisions compute):
  inspect before any removal; removal/rename only on main's
  explicit say-so, never `--force` (none exists by design).**
- `exit=1 gate=coleman`: model/API drift; capture exception
  line, stop, code-diagnosis slot. Do not switch exporter or
  drop precisions mid-slot. **An uncaught exception in
  export assembly/write (outside the compute try-block) prints
  a traceback with no RESULT line — same routing; missing
  RESULT is never read as a gate verdict.**
- `NOT_CERTIFIED_FUNCTIONAL_ZERO` (**RESULT token
  `gate=alpha0_hol_mod3=-1`, `alpha0_pass_rows=0`**, named row
  null, exit 1, JSON still written as evidence; validator will
  REJECT on the missing alpha_hol — that REJECT is expected,
  not a contract breach): no α₀-unit combination exists.
  Route per `coleman_branchA_next.md` §3 in order: polygon
  rows on kernel combinations (light, on exported basis) →
  more rows via Stoll/parity → subdisk mod 9/27 → backup
  prime / Route B for t8 only. Do not rerun Sage hoping for a
  new basis; do not switch prime or widen disks in-slot.
- `UNCERTIFIED_GUARD_DRIFT` (`stable=0`, exit 1,
  `alpha_hol_guard: null` ⇒ validator reports INCOMPLETE
  under `--strict`): STOP — never rename a different row,
  never relax to mod 3. A repriced rerun must state in its
  log header what changed.
- `ortho=0`: export invalid even if gate passes; stop, do
  not patch JSON by hand.
- Validator REJECT on an exporter-exit-0 JSON (other than the
  functional-zero case above): contract breach, quote error
  lines verbatim; fix exporter, rerun whole slot under a
  fresh output name or after main-approved removal.
- EXIT:124: record + diagnose; t10 slot proceeds; Coleman
  retry needs a repriced sheet stating what changed.

## Friction footer

- Slowed: the exec sheet and lane-order sheet both still
  instruct a launch-turn patch of the stale Selmer
  `log_pointer`, but the exporter on disk was already patched
  to the v3 log — following the sheets literally would have
  main edit a correct file, breaking the sha pin and burning
  slot-opening time re-verifying. Rule: exec sheets that
  pre-register a code patch must be re-grepped at audit time
  and the audit verdict states "patch already landed, grep
  only" with the exporter sha256 pinned, so launch is
  copy-paste, not archaeology. Expected effect: no
  launch-turn edits to audited code; any sha drift is a
  deliberate STOP.
- Friction: the validator's coverage claims (exec §3) exceed
  its code for exactly the fields this exporter emits in
  non-scalar shapes (`basis_factor` as 14 [num,den] pairs,
  schema/branch/slice/gate_disks/c0/log_pointer as unchecked
  strings) — a PASS could have been quoted as full
  recomputation when several pins were never read. Rule:
  gate audits check each claimed validator check against the
  shape the exporter actually emits, and every unchecked
  field lands in an explicit Step D eyeball list in the same
  sheet that queues the slot. Expected effect: acceptance
  gates match code reality; no silent unchecked-field PASS.
- Guessed: wall time (1800s cap is a ceiling with no timed
  precedent; `elapsed=` capture is the pricing mechanism for
  t6 p5) and `kernel_dim=13` (expected for a rank-1 D0 row,
  asserted by neither exporter nor validator — hence the
  manual STOP-and-explain gate rather than an assumption
  baked into the PASS wording).
