# swarm77 6/10 — delta t16 wrapper audit

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS
run. Light checks only: `ast.parse` of the wrapper (ok),
`sha256sum` of script+export, and wrapper `--check-only` under
both gate variants (creates no log, runs no CAS — verified).
Audited: `drafts/delta_r2_t16_wrapper.py` (336 lines, swarm76
8/10) vs `drafts/r2_slotv_t16_run_card.md` (swarm73 10/10) and
`drafts/delta_t16_slotv_exact.md`, with
`drafts/delta_r2_next_exact.md` §1 as tie-breaker on the gate.

## 1. Verdict

**Launchable by main, with one mandatory flag and two
classification caveats. No threshold is weakened anywhere.**
The wrapper faithfully implements every pin, refusal, cap, and
the pre-registered RESULT. Its one deliberate deviation is
conservative: by default it enforces a gate *stricter than
both* card variants, and variant B (the gate the exact sheet
says is in force) requires the explicit
`--variant-b-jason-approved-20261221` flag. Main must either
pass that flag (citing Jason's 2026-12-21 defaults approval,
recorded in the fold-in) or accept deferral until
MemAvailable ≥ 2560 MiB. Launching flagless while believing
"B is in force" will refuse at 1024–2559 MiB — a correct
refusal, but a wasted launch minute if unplanned.

At audit time both variants correctly refused pre-log:
`avail=294Mi swapFree=694Mi balloon=6292Mi`,
`gateBD_computed=FAIL`, `stricter_computed=FAIL`, rc 99, log
still absent. Because the memory gate is the last preflight
check, this also proves script/export shas, script greps, and
exclusivity all passed at audit minute. Slot stays queued;
deferral is the correct outcome, not a stall.

## 2. Pins — exact agreement (all three sources)

| Item | Card §0 / exact §0 | Wrapper | Match |
|---|---|---|---|
| Script | `drafts/t16_sgen_valuations.gp`, sha256 `ac991143…abb30` | `SCRIPT_SHA` same | ✓ (re-hashed, matches) |
| Export | `drafts/t16_selmer_fast_v3.json`, sha256 `dc65c5c4…bbe3a` | `EXPORT_SHA` same | ✓ (re-hashed, matches) |
| Log | `drafts/pari_20261220_t16_sgen_valuations.log`, frozen, never overwrite | same, `O_EXCL` create | ✓ absent at audit |
| Cap | 300 s frozen | `CAP_S = 300` | ✓ |
| parisize | `default(parisize, 2000000000)` pinned, never shrink | grep-enforced pre-log | ✓ |
| Expected RESULT | `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1` | `EXPECTED_RESULT` identical | ✓ |
| gp | `$HOME/miniforge3/envs/sage/bin/gp -q`, stdin `/dev/null` | same path, `stdin=DEVNULL` | ✓ |
| Refusals | exit 99 pre-log, name unburned | `preflight()` exits 99, log created only after | ✓ |
| Honest slack | B = 8 (never nominal 10), kerDimUpper 5 | docstring/expected only; no slack quoted in output | ✓ |

Wrapper preflight additionally enforces what the card's shell
left to main: exclusivity (no `gp`/`sage`/`lean`/`lake` comm
in `/proc`, self+ancestors excluded) is checked in-code, not
just card §1.2 prose. Script-contract greps (export sha
asserted in-script, zero single-backslash comment lines, zero
`bnfinit(`/`bnfcertify(`, parisize pin) are byte-equivalent to
the card §2 shell greps. Line-count/coeff/stage contract is
not re-grepped, which is sound: the sha pin makes it moot.

## 3. Gate B thresholds — the one real divergence

Three statements of the gate exist, and they do not coincide:

- **Run card §1.3**: Variant A in force unless Jason amends
  (MemAvailable ≥ 2560 MiB, `SWAP_REQ_MI=0`, label
  `>=2560Mi`); Variant B only if Jason approves, recorded
  (MemAvailable ≥ 1024 MiB **and** SwapFree ≥ 512 MiB, label
  `>=1024Mi+swapFree>=512Mi`).
- **Exact sheet §0/§2 + delta_r2_next_exact §1**: Jason
  approved defaults 2026-12-21 including mem gate B+D, so
  **variant B is the gate in force**; launch = card §2 with
  the three VARIANT lines replaced by B.
- **Wrapper**: default enforces MemAvailable ≥ 2560 MiB
  **and** SwapFree ≥ 512 MiB — componentwise stricter than
  A (adds the swap floor A lacks) and stricter than B
  (avail floor 2560 vs 1024). The B thresholds are enforced
  exactly, but only behind
  `--variant-b-jason-approved-20261221`.

Assessment:

1. **No silent weakening — the safety property holds.** Every
   reachable wrapper configuration is ≥ B componentwise, and
   the flag name itself carries the authorisation citation.
   Both computations (`gateBD_computed`, `stricter_computed`)
   plus `enforced=…` are logged in START or the REFUSE line,
   so the log self-describes its gate better than the card
   required. `avail=` is MemAvailable (never MemFree),
   integer MiB via `kB // 1024`, matching the card's awk.
2. **But "in force" is now ambiguous at the launch minute.**
   The exact sheet tells main B is in force; the wrapper
   defaults to stricter-than-A. If main pastes the docstring
   usage without the flag at, say, avail = 1500 MiB, the slot
   refuses despite Jason's approval — safe, but it reads as
   a stall and invites exactly the gate-trimming pressure
   the cards warn against. Fix is documentary, not numeric:
   the launch command in the fold-in/queue must spell the
   flag, or main explicitly decides to hold for 2560.
3. **Default-mode START label deviates from card A**:
   wrapper logs `memGate=pass(>=2560Mi+swapFree>=512Mi)`,
   card A label is `>=2560Mi`. The B label matches the card
   exactly. Any downstream parser keying on the exact A
   label would miss a default-mode pass; grep-based scoring
   (`^(START|RESULT|stage FAIL|EXIT)`) is unaffected. Minor,
   but quote the label verbatim in the fold-in either way.
4. Balloon is read and logged (`balloon=6292Mi` at audit)
   but not gated — correct per B+D (D is the parallel
   platform ask, not a numeric term). SwapFree 694 MiB at
   audit already clears the 512 floor; MemAvailable is the
   binding constraint under either variant.

## 4. Acceptance criteria — wrapper rc is necessary, not sufficient

Card §3 / exact §3 PASS is conjunctive: EXIT:0; stages
`V0_provenance`/`V1_dec`/`V2_valuations` in order, no
`stage FAIL`, no GP `***`; 40 `SK[` dec lines of the right
types (1 above 2, e = 31, f = 1; 39 odd); 40 `Vrow`
bit-strings of length 56; final line exactly the
pre-registered RESULT. Missing RESULT = failure even on
EXIT:0.

Wrapper post-run scoring enforces a strict subset: EXIT:0,
exactly one RESULT line and it equals `EXPECTED_RESULT`,
`SK=40`, `Vrow=40`, `gp_err=0`, `stage_FAIL=0`; otherwise
rc 3 (defect) or the child rc. Gaps vs the card, all of
which main must still check from the log before quoting PASS:

- **Stage presence/order not checked** — a log with no stage
  lines at all passes wrapper scoring if RESULT+counts are
  right. (Sha-pinned script makes this near-impossible, but
  the card's PASS definition includes it; score it anyway.)
- **SK dec types and Vrow length 56 not checked** — counts
  only. `decPinned=1` in RESULT is the script's own claim;
  the card wants the 40-line dec list eyeballed/parsed.
- **RESULT need not be the final line** — wrapper accepts it
  anywhere with trailing lines after. Card says final line.
- **Off-shape RESULT is misclassified**: EXIT:0 with
  `kerVdim>16` (the only paying surprise, card §4 "decided
  off-shape, stop and re-derive") prints
  `DEFECT … do not quote as pass` and returns 3. Not quoting
  it as pass is right; calling it a defect is wrong — it is
  a decided outcome needing basis re-derivation, not a
  writer-fix defect stop. Same for `kerVdim<16` /
  `permBlock=0` (ambient-shape defect, reroutes to the
  56-column fallback — decided, not a syntax defect).
  Whoever folds in must classify from the RESULT values per
  card §4, never from wrapper rc 3 alone.

Exit-code map otherwise matches the card: 99 REFUSE pre-log;
124 cap300 timeout; 128+sig trapped signal (wrapper writes
`SIGNAL=SIGTERM` where the card shell wrote `SIGNAL=TERM` —
grep `SIGNAL=` still matches; quote verbatim); child rc
otherwise. Two wrapper behaviours differ from the card shell
and are acceptable if known: timeout sends TERM then allows
10 s grace before KILL, so wall can reach ~310 s while
EXIT:124 still means cap300 ate the slot; and a trapped
signal whose child ignores TERM is only escalated at the
cap, so a signalled run may not write EXIT until cap300 —
main holding foreground must not mistake that for a hang
beyond the cap.

Heartbeat: wrapper writes a `heartbeat wrapper …` line into
the log every 30 s (elapsed, stage, log bytes, peak RSS) —
the card shell had script heartbeats plus main polling
instead. Extra evidence, one risk: the line is written
through the same open file description gp writes to, so it
can in principle land mid-line if gp flushes a partial line,
splitting an `SK[`/`Vrow`/RESULT line and corrupting counts.
GP output here is line-oriented and START is flushed+fsynced
before spawn, so risk is low; if counts come back 39/40 with
exact RESULT, check for a heartbeat splice before declaring
defect. Peak RSS (sampled tree + `RUSAGE_CHILDREN`) is
logged in EXIT — beyond card requirements, useful for the
gate-B arithmetic post-mortem.

One more robustness gap vs the card shell: no EXIT trap. If
the wrapper itself dies unexpectedly after log creation
(exception, SIGKILL, OOM group kill), no EXIT line is
written — which the card already defines as the
silent-death class ("report exactly that"), so the outcome
is classifiable, just not self-annotating. Acceptable;
do not relaunch off a no-EXIT log.

`--check-only` caveat: it runs full preflight including
exclusivity and the memory gate, so it can REFUSE (rc 99)
on transient memory/busy state — it is a launch-minute
gate probe, not a static lint. That is how it behaved at
audit (both variants refused on memory, log unburned).
Static soundness was verified separately via `ast.parse`.

## 5. Launch checklist for main (exact)

1. Serial lane clear: no gp/sage/lean/lake running, no
   higher-priority CAS owed first (R2 order t16 first;
   R4b t9 diag / t15 B+C ordering is main's call), foreground
   held to EXIT, never detached.
2. Decide the gate explicitly and write it in the fold-in:
   either B+D under Jason's 2026-12-21 approval —
   `python3 drafts/delta_r2_t16_wrapper.py --main-agent-held --variant-b-jason-approved-20261221`
   (≥1024 MiB avail **and** ≥512 MiB SwapFree) — or hold for
   the stricter default (≥2560 + ≥512). No third option, no
   in-slot change.
3. On REFUSE: record the line verbatim, log name unburned,
   slot stays queued, swarm fills with non-CAS work. Do not
   lower the gate or shrink parisize.
4. On completion: score PASS from the log per card §3 whole
   (stages in order, SK types, Vrow length 56, RESULT final
   line), not wrapper rc. Classify off-shape RESULT per
   card §4 (kerVdim>16 = decided surprise → re-derive before
   quoting; kerVdim<16/permBlock=0 = ambient defect →
   56-column fallback), ignoring the wrapper's blanket
   "DEFECT" label.
5. Quote RESULT + EXIT verbatim with log path, script sha,
   gate variant + avail from START, wall time; honest B = 8;
   s = 0 recorded as identification landed, not near-miss;
   no GS/certify/Route-A revival off this slot; nothing
   committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: three documents state the t16 memory gate three
  ways (card: A in force; exact sheet: B in force per Jason
  defaults; wrapper: stricter-than-both by default, B
  behind a flag), and the wrapper's blanket rc-3 "DEFECT"
  label blurs the card's REFUSE/decided/defect-stop trichotomy
  for the one outcome (kerVdim>16) that would pay. Both are
  safe-direction divergences that read as stalls or failures
  at the launch/fold-in minute — the exact misreading the
  pre-registration exists to prevent.
- Rule: when a wrapper implements a gated card, the audit
  (or the wrapper docstring) must state in one line which
  gate variant a flagless invocation enforces vs which
  variant the authorising sheet says is in force, and the
  launch command must be quoted with its gate flag spelled
  out; post-run classification is always from RESULT values
  against the card's decision tree, never from wrapper rc
  or its DEFECT label alone.
- Expected effect: main launches t16 once, under a named
  gate, at a passing launch-minute reading; s = 0 lands as
  identification, kerVdim>16 (if it ever appears) triggers
  accounting re-derivation instead of a defect-fix loop, and
  no refusal is misread as a stall to be trimmed around.
  Measure: next t16 launch/fold-in quotes the exact command
  incl. gate flag and classifies the outcome by RESULT
  values; any flagless launch attempt at avail < 2560 MiB
  is a rule violation to log.
