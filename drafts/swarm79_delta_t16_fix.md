# swarm79 2/10 — δ R2 t16: fix plan for 3 GHA blockers (exact edits, NO apply)

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS/
dispatch; **no patch applied by this agent**. Source card:
`drafts/swarm78_delta_t16_dispatch.md` §0 (three blockers).
Targets inspected read-only at writing:
`drafts/delta_r2_t16_wrapper.py` (336 lines, sha256
`dc03a03a04647d757078ee172987fec4988d61948ea7c3f6928593e72e6dcfbb`)
and `.github/workflows/heavy-slot.yml` (93 lines, sha256
`c60a078920da3859bf95549f5a4c2c8bad951cb774fe3e897ebc998d6ca330cf`).
All line numbers below are pre-patch. Main applies fixes 1+3
(wrapper-only) in the same Jason-approved push as the dispatch,
probes blocker 2, or does not dispatch. Nothing committed/pushed/
submitted without Jason approval for that push.

## 0. Summary

| # | Blocker (swarm78 §0) | Fix | File(s) edited | Local behaviour |
|---|---|---|---|---|
| 1 | `GP` hardcoded to Sage-env path, absent on runner ⇒ REFUSE rc 99 | Resolve `$GP_BIN` → Sage path if executable → `shutil.which("gp")`; log `gp_path=` in CHECK-ONLY too | wrapper only | unchanged (Sage path wins when present) |
| 2 | SwapFree ≥ 512 MiB floor unverified on runner | **No edit in first push.** `--check-only` probe answers it; contingent waiver edit spelled out in §2.2, applied only on explicit main/Jason decision after a swap REFUSE | none now; wrapper only if waived | unchanged either way (waiver is opt-in flag) |
| 3 | Artifact uploads only `slot-out/`; frozen log dies with runner | Option (a): wrapper prints full frozen log to stdout between `BEGIN-FROZEN-LOG`/`END-FROZEN-LOG` after DONE, before any DEFECT return | wrapper only (workflow untouched) | extra stdout block; log file itself byte-unchanged |

Net first push: one file changed (`drafts/delta_r2_t16_wrapper.py`),
three hunks (§1.1, §1.2, §3.1) plus one docstring hunk (§1.3).
Workflow, gate thresholds, cap, pins: untouched.

## 1. Blocker 1 — gp path

Current state: line 66 is the only definition; consumers are
preflight REFUSE (lines 146–147), START line `gp_path={GP}`
(line 238), child launch `[str(GP), "-q", str(SCRIPT)]` (line 245).
Workflow installs apt `pari-gp` for `kind != 'lean'` (workflow
lines 44–48) and `args` cannot set env (workflow lines 15–18,
76–78), so resolution must be in-wrapper, not env-only. No
`shutil`/`GP_BIN` anywhere in wrapper or workflow at writing.

### 1.1 Exact edit A — import + resolver (replaces line 66)

Insert after line 53 (`import signal`), keeping alphabetical order:

```python
import shutil
```

Replace line 66:

```python
GP = Path.home() / "miniforge3/envs/sage/bin/gp"
```

with:

```python
def _resolve_gp() -> Path:
    # $GP_BIN (explicit, no silent fallback past it) > local Sage-env gp
    # > PATH gp (GHA runner: apt pari-gp). Resolved path is logged in
    # START / CHECK-ONLY; preflight still REFUSEs if not executable.
    env = os.environ.get("GP_BIN")
    if env:
        return Path(env)
    sage = Path.home() / "miniforge3/envs/sage/bin/gp"
    if sage.is_file() and os.access(sage, os.X_OK):
        return sage
    on_path = shutil.which("gp")
    return Path(on_path) if on_path else sage


GP = _resolve_gp()
```

Semantics, deliberately: local VM unchanged (Sage gp exists ⇒ same
`GP`, same START `gp_path=`); runner falls through to apt gp on
PATH; nowhere-has-gp returns the Sage path so the existing REFUSE
(line 147, `gp-not-executable {GP}`) still names the expected
location; a wrong `$GP_BIN` REFUSEs rather than silently falling
back (provenance: what was asked for is what is reported).

### 1.2 Exact edit B — CHECK-ONLY must log the resolved path

Gap found beyond swarm78: START logs `gp_path=` (line 238) but the
`--check-only` probe output (lines 220–221) does not, so a passing
probe would not prove *which* gp the slot will use. Replace:

```python
        print(f"CHECK-ONLY pass {detail} memGate=pass({label}) cap{CAP_S} "
              f"script_sha256={SCRIPT_SHA} log={LOG.relative_to(REPO)} (absent, unburned)")
```

with:

```python
        print(f"CHECK-ONLY pass {detail} memGate=pass({label}) cap{CAP_S} "
              f"gp_path={GP} script_sha256={SCRIPT_SHA} "
              f"log={LOG.relative_to(REPO)} (absent, unburned)")
```

Probe acceptance then includes: `gp_path=` is a system PATH gp
(expect the apt location; quote the actual value, do not assume
it), never a `miniforge3` path on the runner. gp *version* is not
exec'd by the wrapper (check-only stays CAS-free); main quotes it
from the workflow install step output (`gp --version`, workflow
line 48) in the fold-in, per swarm78 §0.1 — it differs from local
Sage-env 2.17.4 and that difference rides the record, not hidden.

### 1.3 Exact edit C — docstring provenance note

Insert after line 17 (the pre-registered RESULT line), before the
blank line 18:

```python
GP resolution: $GP_BIN, else Sage-env gp, else PATH gp (GHA apt
pari-gp); resolved gp_path logged in START and CHECK-ONLY. After
DONE the full frozen log is printed to stdout between
BEGIN-FROZEN-LOG / END-FROZEN-LOG so the GHA artifact (slot-out/
only) contains the evidence acceptance is scored from.
```

## 2. Blocker 2 — swap floor: probe first, waiver only by decision

### 2.1 No edit in the first push (this is the fix)

Current gate code: constants line 72 (`BD_AVAIL_MI, BD_SWAP_MI =
1024, 512`), `gate()` lines 116–134 (`bd_ok`/`strict_ok` both
require `swap >= BD_SWAP_MI`), enforced last in preflight
(lines 164–166, after log/sha/gp/exclusivity checks). Runner
SwapFree is unverified; `meminfo_mi()` defaults a missing
SwapFree to 0 (line 119), so a swapless runner REFUSEs cleanly
pre-log — safe direction, log name unburned.

Resolution is swarm78 §2 step A unchanged: dispatch
`--check-only --variant-b-jason-approved-20261221` first. Because
the gate is checked last, that one probe simultaneously validates
fix 1 (`gp_path=` in output, §1.2), both sha pins, log absence,
and the swap question. Outcomes:

- `CHECK-ONLY pass … memGate=pass(>=1024Mi+swapFree>=512Mi)` with
  `swapFree=` ≥ 512 in the detail ⇒ blocker 2 evaporates; **no
  gate edit ever**; proceed to step B same lane turn.
- `REFUSE memGate … swapFree=<512` ⇒ STOP. Do not retry flagless
  (stricter default, lines 121/126, has the identical swap floor),
  do not trim in-slot. Escalate §2.2 as an explicit decision.
- Any other REFUSE ⇒ fix 1 or a pin is wrong at pushed head; fix
  and re-push under approval, never dispatch around it.

### 2.2 Contingent waiver edit — ONLY if probe REFUSEs on swap AND main/Jason explicitly approve a GHA swap waiver

Rationale to put to Jason: the 512 MiB swap floor is local-balloon
protection; the runner has ~15 GiB avail (avail floor 1024 MiB
still enforced and passed trivially) and no balloon. Waiver must
be opt-in, self-describing in every log line, and leave local
behaviour bit-identical. **Never** implement it as
`BD_SWAP_MI = 0` — that silently waives locally too and falsifies
the `swapFree>=512Mi` label/detail strings.

Exact contingent edits (date = approval date, spelled in flag name
like the existing variant-B flag):

1. `gate()` signature and body (lines 116–127): replace
   `def gate(variant_b: bool):` with
   `def gate(variant_b: bool, swap_waived: bool = False):`;
   replace lines 120–121 with:

   ```python
       swap_ok = swap_waived or swap >= BD_SWAP_MI
       bd_ok = avail >= BD_AVAIL_MI and swap_ok
       strict_ok = avail >= CARD_A_AVAIL_MI and swap_ok
   ```

   and in the `variant_b` branch (lines 122–124) replace the label/
   enforced assignment with:

   ```python
           ok = bd_ok
           label = (">=1024Mi+swapWaived(GHA,Jason-approved-<YYYYMMDD>)"
                    if swap_waived else ">=1024Mi+swapFree>=512Mi")
           enforced = "B+D(variant-B,Jason-approved-2026-12-21)" + (
               "+swap-waiver(GHA,Jason-approved-<YYYYMMDD>)" if swap_waived else "")
   ```

   Detail string (lines 128–133) already logs actual
   `avail=/swapFree=/balloon=` and both computed gates — with
   `swap_ok` folded in, `gateBD_computed` reflects the waiver;
   actual swapFree stays quoted, never hidden. (Optional, same
   hunk: append `swap_waived={swap_waived}` to `detail`.)
2. Thread the flag: `preflight(variant_b)` (line 137) →
   `preflight(variant_b, swap_waived=False)`, its line 164 call →
   `gate(variant_b, swap_waived)`; argparse after lines 212–214 add
   `--gha-swap-waiver-jason-approved-<YYYYMMDD>` (`action="store_true"`,
   help citing the approval and "GHA runner only; avail floor
   unchanged"); line 218 call passes it. Guard in `main()` before
   preflight: waiver without `--variant-b-jason-approved-20261221`
   ⇒ `REFUSE swap-waiver-requires-variant-b … log-not-created`,
   return 99 (waiver is scoped to the approved B+D dispatch shape,
   never a standalone gate loosening).
3. Docstring (lines 19–35 gate paragraph): append the waiver
   approval citation + date; usage lines 38–42 gain the optional
   flag. Dispatch card args for **both** probe and slot then spell
   both flags; re-run the `--check-only` probe with the waiver
   flag before the slot (probe must show `swapWaived` label +
   actual swapFree), never go straight to the slot on a new gate.
4. This is a second approved push (wrapper sha changes again,
   §4); fold-in quotes the waiver label verbatim wherever the gate
   is quoted. If Jason declines: slot stays queued for a local/
   other lane; deferral is correct, not a stall.

## 3. Blocker 3 — frozen log into the artifact

Current state: wrapper writes frozen log
`drafts/pari_20261220_t16_sgen_valuations.log` (line 61, O_EXCL
create lines 229–234, child stdout→logf lines 245–248, EXIT line
+ fsync + close lines 297–310), then re-reads it as `text`
(line 313), prints DONE + counts (lines 318–319) and only
START/RESULT/stage FAIL/EXIT lines (lines 320–322) to stdout.
Workflow redirects wrapper stdout to `slot-out/slot.log`
(lines 76–78) and uploads only `slot-out/` (lines 88–93). Stages,
40 SK lines, 40 Vrow lines never reach the artifact.

### 3.1 Exact edit D — option (a), stdout dump (preferred; replaces nothing, inserts after line 322)

Insert immediately after the lines 320–322 print loop and
**before** the DEFECT checks (lines 323–331), so the dump happens
on every outcome — EXIT:0 pass, DEFECT rc 3, EXIT:124 timeout,
signal — not only on success:

```python
    # GHA artifact is slot-out/ only: emit the full frozen log on stdout
    # (delimited) or the evidence dies with the runner. Unconditional:
    # defect/timeout logs are evidence too. See swarm79_delta_t16_fix.md.
    print(f"BEGIN-FROZEN-LOG {LOG.relative_to(REPO)}", flush=True)
    sys.stdout.write(text)
    if not text.endswith("\n"):
        print()
    print("END-FROZEN-LOG", flush=True)
```

Why this placement/shape: `text` is already the post-close,
post-EXIT-line read (line 313), so the dump is the complete final
log including EXIT; no heartbeat can splice into it (heartbeats,
lines 285–291, ended with the child loop; workflow runs
`python3 -u`, line 77, and delimiters flush explicitly);
`/usr/bin/time -v` output lands in `slot.log` only after process
exit, i.e. after `END-FROZEN-LOG`. Keep the lines 320–322 summary
prints (cheap grep surface in `slot.log` head). Size is trivial
(40 SK + 40 Vrow + stages). Caveat, stated: `text` is read with
`errors="replace"` (line 313), so the dump is byte-exact for the
expected ASCII gp output but would substitute U+FFFD for any
non-UTF-8 byte — acceptance is textual (stages/SK/Vrow/RESULT),
so this is acceptable; if byte-exactness ever becomes a
requirement, that is the trigger for option (b), not a silent
switch. Delimiter collision: gp script output containing a line
exactly `END-FROZEN-LOG` would break extraction — it cannot (fixed
script, sha-pinned, output vocabulary is stage/SK/Vrow/RESULT);
extraction below takes first BEGIN to **last** END regardless.

Extraction recipe for main's fold-in (from downloaded
`slot-out/slot.log`, reconstructing the frozen log locally, never
overwriting an existing one):

```sh
awk '/^BEGIN-FROZEN-LOG /{f=1;next} /^END-FROZEN-LOG$/{f=0} f' slot.log \
  > drafts/pari_20261220_t16_sgen_valuations.log   # only if absent
```

then score swarm78 §3 acceptance from the reconstructed log
(EXIT:0; stage order; 40 SK dec types; 40 Vrow length 56; exact
RESULT final) — never from wrapper rc, and check counts 39/40
against heartbeat-splice in the *summary* prints before declaring
defect (dump itself cannot be spliced, §above).

### 3.2 Option (b) — workflow upload path (fallback only, do NOT also apply)

If (a) is rejected, the exact workflow edit is lines 92–93:

```yaml
          name: heavy-slot-log
          path: |
            slot-out/
            drafts/pari_20261220_t16_sgen_valuations.log
```

Not preferred: touches the shared workflow for every future slot;
multi-path upload changes artifact layout (least-common-ancestor
becomes repo root, so `slot-out/slot.log` nests instead of sitting
at artifact root — every consumer's download path changes); on
pre-log REFUSE the log path is absent (upload warns, still uploads
`slot-out/`). Pick (a) xor (b); applying both is redundant surface.

## 4. Combined apply order + verification (main only)

1. Apply edits A+B+C+D to `drafts/delta_r2_t16_wrapper.py` only.
   No workflow edit, no gate edit, no script/export edit.
2. Static check without running the wrapper/CAS:
   `PYTHONDONTWRITEBYTECODE=1 python3 -c "compile(open('drafts/delta_r2_t16_wrapper.py').read(),'wrapper','exec')"`
   (avoids `__pycache__` litter), review the diff hunk-by-hunk
   against §1/§3, grep that `GP_BIN`/`shutil.which`/
   `BEGIN-FROZEN-LOG`/`gp_path={GP}` each appear as specified.
3. Pins: script sha `ac991143…` and export sha `dc65c5c4…`
   unchanged (wrapper lines 63/65 untouched); frozen log still
   absent locally (verified at writing) and absent from the pushed
   tree; wrapper sha **changes** from `dc03a03a…` — record the new
   sha256 in the dispatch card / fold-in (only swarm78 cites the
   old one; swarm77 audit + queue cite the path, not the sha).
   Optional local sanity (main only, not swarm): `--check-only`
   locally — a memGate REFUSE there still proves gp/sha/grep
   preflight passed, since gate is checked last; a local pass is
   not required and proves nothing about the runner.
4. Push only under Jason approval for that push (wrapper + script
   + export + cards at branch head), then swarm78 §2 step A probe
   verbatim. Probe must show `CHECK-ONLY pass`, `gp_path=` =
   system gp, `memGate=pass(>=1024Mi+swapFree>=512Mi)`, actual
   avail/swapFree quoted. Any REFUSE ⇒ §2.1 branches; no slot.
5. Step B slot verbatim (gate flag spelled out). Acceptance per
   swarm78 §3 scored from the §3.1-extracted log; classification
   by RESULT values, never rc 3/"DEFECT"; fold-in same turn
   (run id, head sha, new wrapper sha, script sha, gate label +
   avail/swapFree, gp path + apt gp version, wall, peak RSS,
   honest B = 8, labels riding every number).
6. Rollback: before dispatch, revert the wrapper patch (single
   file) and the slot simply stays queued; after dispatch there
   is nothing to roll back — the artifact is the evidence, kept
   whatever it says. §2.2 waiver, if ever needed, is a separate
   approved push + re-probe, never bundled silently into step 4.

## 5. Non-goals / do-not-touch

Cap 300 s + 10 s grace, parisize 2000000000, pre-registered RESULT
(`rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`,
s = 0, honest B = 8), avail floors (1024/2560), `BD_SWAP_MI`
constant, no-bnfinit/bnfcertify grep, O_EXCL no-overwrite log,
heartbeat cadence, workflow concurrency/timeout/install steps,
queue order. No GS/certify/Route-A revival off this slot; GHA
success closes only this slot's artefact, not δ_class.

## Friction footer

- Trouble: three runner-environment defects (Sage gp path, swap
  floor of unknown satisfiability, evidence log outside the
  artifact) were found by the dispatch card, not by the wrapper's
  own audit — and a fourth, smaller gap surfaced here: CHECK-ONLY
  didn't log `gp_path=`, so even the probe meant to de-risk the
  dispatch couldn't prove which gp would run. Each defect is
  safe-direction but burns the serial lane and reads as a stall;
  the tempting in-lane fixes (trim the gate, trust stdout summary
  lines) are exactly the silent-weakening moves the gate discipline
  forbids.
- Rule: every GHA-bound wrapper gets, in its dispatch card, exact
  copy-pasteable fix hunks (not prose options) for binary
  resolution, gate satisfiability, and artifact completeness —
  with probe output required to self-describe binary path + gate
  label + actual numbers, evidence dump unconditional on outcome
  (defect/timeout logs included), and any gate waiver pre-spelled
  as an opt-in, dated, self-labelling flag behind an explicit
  decision, never a constant edit. Fix plan ≠ apply: swarm writes
  hunks, main applies in the approved push.
- Expected effect: t16 spends one probe slot that proves gp path,
  pins, and swap in a single artefact, then one slot whose
  `slot.log` fully determines PASS/off-shape/defect. Measure:
  probe `gp_path=`/swapFree and extracted-log completeness quoted
  in the fold-in; any dispatch of the unpatched wrapper, waiver
  applied without the §2.2 decision record, or acceptance quoted
  from summary prints instead of the delimited log is a rule
  violation to log.
