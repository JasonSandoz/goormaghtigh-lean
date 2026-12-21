# Swarm89 9/10 — pronic topo path: ok 0→4/9, remaining fails, next gate

Scope: synthesis only, from `drafts/swarm85_new_runs.md`,
`swarm86_latest_runs.md`, `swarm87_latest2.md`,
`swarm88_latest3.md`, banked logs
`banked_20261221_pronic_50854066306.log` /
`banked_20261221_pronic2_50855570104.log`, and the TOPO table in
`drafts/impl_pronic_topo.py`. No Lean/git/heavy/dispatch this slot.

FOLD: pronic topo is a genuine, non-vacuous progression
0/9 → 2/9 → 3/9 → 4/9, failure moving one module downstream each
run; dispatch still `ok=0 fail=topo`, EXIT:1 every time. No
pronic / general-k / `pronic_large_t` claim is bankable yet.
Next gate = `h2_free_kills` (module 5/9) alone, then re-run the
same one-job topo harness; downstream modules stay untested
until reached in-chain.

## 1. Progression (all `pronic_topo_dispatch.py --run-slot`, upto=9)

| run | head | RESULT | fail module (pos) | slot / maxRSS |
|---|---|---|---|---|
| 50854066306 | a550d3c | `ok=0/9 fail=quad_ideal_bridge` | quad_ideal_bridge (1) | 96s |
| 50854757312 | 78f404a7 | `ok=2/9 fail=small_bases_3_4_7` | small_bases_3_4_7 (3) | 104s / 2.1GB |
| 50855570104 | 4754ede7 | `ok=3/9 fail=qadic_aligned_jay` | qadic_aligned_jay (4) | 128s / 2.12GB |
| 50856563133 | 6f1106bd | `ok=4/9 fail=h2_free_kills` | h2_free_kills (5) | 103s / 2.11GB |

Every run: `RESULT pronic_topo_dispatch mode=run_slot ok=0
fail=topo`, EXIT:1, real Lean builds (not vacuous/false-green).
Note the 0→2 jump: no 1/9 run exists — fixing module 1 also
cleared `hensel_split` (2) in the same step, so `hensel_split`
has never been the named failure.

## 2. What each failure was, and how it cleared

1. **quad_ideal_bridge (0/9):** `unknown tactic` at
   :329/:368/:426/:453 (+ cascading unsolved goals) —
   `linear_combination` used 6×, `Mathlib.Tactic.LinearCombination`
   not imported (banked log 50854066306; root-cause comment now
   in `impl_pronic_topo.py`). Import added; module builds in
   5.0s in the 3/9 run's banked log.
2. **small_bases_3_4_7 (2/9):** same class — `ring` used 15×,
   `Mathlib.Tactic.Ring` not imported (`unknown tactic`
   :54/:57/:60/…, per `impl_pronic_topo.py` comment). Import
   added; builds in 3.2s in the 3/9 run.
   - Both are now preflight-linted: `tactic_import_lint` in
     `impl_pronic_topo.py` refuses before bootstrap with the
     exact one-line remedy (only `linear_combination`/`ring`
     listed — tactics proven not to arrive transitively;
     `ext`/`norm_num` deliberately excluded to avoid
     false-refusal). This is the durable fix: the ~96s
     bootstrap burn per missing-import discovery should not
     recur for these two tactics.
3. **qadic_aligned_jay (3/9):** real proof error, not imports —
   `error: unsolved goals` at :489:6, case `h.inr.inr.inr`
   with `hp : Nat.Prime 4`, `hp_eq : p = 4` in context
   (banked log 50855570104): the `p < 5` prime case split left
   the impossible `p = 4` branch undisposed. Also visible in
   that log: `sorryAx` in the axiom lists of
   `seqC_ne_pm_one_all` / `aligned_impossible` /
   `prime_power_impossible` / `six_impossible` at that head —
   i.e. even a green build at 4754ede7 would not have been
   sorry-free. Cleared by head 6f1106bd (module 4 green in
   4/9 run); whether the sorryAx is gone at 6f1106bd is NOT
   recorded in swarm88 (no axiom lines quoted) — check the
   50856563133 log's `#print axioms` output before quoting
   qadic as clean.
4. **h2_free_kills (4/9, current):** `BUILD end h2_free_kills
   rc=1 elapsed=2.4s` (swarm88). Root-cause error text is not
   in any local sheet/banked log — swarm88 quotes only the
   BUILD/RESULT lines, and there is no banked log for
   50856563133 in drafts/. Do not guess: `h2_free_kills.lean`
   imports no local module (Mathlib only, incl. Ring/
   LinearCombination/IntervalCases/Zify/Positivity), so this
   is a standalone-module failure, not a dep-olean artifact —
   but which error class (unknown tactic/identifier, unsolved
   goals, deprecation-turned-error) is unrecorded.

## 3. Remaining fails / untested (topo order, `impl_pronic_topo.py`)

Core 9 (`--upto 9` default):
1. quad_ideal_bridge — green (since 2/9 run)
2. hensel_split — green (cap 1800, 14.7s observed; long pole
   that wasn't)
3. small_bases_3_4_7 — green (since 3/9 run)
4. qadic_aligned_jay — green at 6f1106bd (sorryAx status at
   that head unverified, §2.3)
5. **h2_free_kills — FAILING, current gate** (rc=1, 2.4s)
6. h2_trackB_engine — never reached in-chain (imports
   quad/hensel/h2_free_kills)
7. h2_trackB_ruleB — never reached (imports qadic_aligned_jay
   + engine chain)
8. h2_trackB_helpers — never reached
9. h2_trackB_closed — never reached (88KB, the assembly-side
   end of the core chain)

Beyond core, not yet in any dispatched run:
10. composite_helpers, 11. composite_certs (cap 1800, decide
    cost = named risk) — need `--include-composite`.
12. h2_pronic_bridge — `--include-bridge`; note
    `h2_pronic_bridge.lean` does not exist in repo root at
    writing (present instead: `h2_pronic_complete_bhv.lean`,
    `h2_pronic_universal.lean` + `_check` copies). Preflight
    will refuse `h2_pronic_bridge.lean absent` until the file
    lands or TOPO is repointed — resolve before dispatching
    `--include-bridge`, or that slot burns on a known refusal.

Expectation-setting: each fix so far exposed exactly the next
module, and 6–9 have never elaborated in this chain at this
Mathlib pin (d13f23b7 / Lean 4.34.1) — budget for the same
one-module-per-run cadence (≈100s slot each) rather than
assuming 4/9 → 9/9 in one step. The import-lint only covers
two tactics; unknown-identifier / renamed-lemma failures in
6–9 would not be caught preflight.

## 4. Next gate (exact)

1. **Extract the error first:** pull the `error:` lines for
   `h2_free_kills` from run 50856563133's log (and the qadic
   `#print axioms` lines, §2.3) and bank them
   (`banked_20261221_pronic3_50856563133.log` or equivalent)
   before editing anything. No fix brief should be written
   from the BUILD line alone.
2. **Fix that module only** (main-agent edit; if it's another
   missing tactic import, extend `TACTIC_IMPORTS` in
   `impl_pronic_topo.py` in the same commit so preflight
   catches the class next time).
3. **Re-run the identical one-job harness**
   (`pronic_topo_dispatch.py --run-slot`, upto=9) on the new
   head. Acceptance for this gate: `ok≥5/9` with failure (if
   any) strictly downstream of `h2_free_kills`, or
   `ok=9/9 fail=none` + EXIT:0. A repeat `fail=h2_free_kills`
   means the fix didn't land on the dispatched head — check
   head sha in the log before re-editing.
4. **Only after core 9/9:** dispatch `--include-composite`
   (10–11), then bridge (12) once `h2_pronic_bridge.lean`
   exists / TOPO repointed. Still owed after topo green, per
   standing sheets: general-k bridge check, BHV `Q ≠ 0`
   labelling, `pronic_large_t` wiring — topo PASS alone
   discharges none of those (harness header says so explicitly).
5. Do not parallel-dispatch modules 6–9 as separate targets:
   fresh runners share no oleans, so they'd fail on missing
   dep oleans and pollute the ledger with non-evidence.

Friction: FOLD: (1) The 4/9 run's root-cause error text never
reached drafts/ — swarm88 banked RESULT/BUILD lines only, so
the next fix brief cannot be written from local artefacts;
rule: whoever folds a topo run banks the full log (or at least
all `error:` + `#print axioms` lines) in the same step, as was
done for 50854066306/50855570104 but not 50854757312/50856563133.
Measure: next pronic fold cites a banked log path. (2) qadic
green at 6f1106bd is being carried without its axiom status,
while the previous head showed sorryAx in four named theorems
— rule: a module counts "green" in fold sheets only with its
axiom line quoted or explicitly marked unchecked.
