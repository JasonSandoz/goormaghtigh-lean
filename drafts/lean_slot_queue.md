# Lean slot queue — serialized, main only (swarm72 9/10)

Scope: ONLY this file created. No Lean/git/CAS/commit/push/submit
by this agent. This sheet queues; it authorises nothing. Main runs
every check below serialized, one Lean at a time, swarm/heavy CAS
quiesced, caps pre-registered and never silently extended,
missing RESULT/EXIT line = failure even on process exit 0,
nothing committed/pushed/submitted without Jason approval.
Authorities: `drafts/t4_bridge_emit_design.md` §5,
`drafts/gen_cond2_t4_check_20261220.log`,
`drafts/phi_split_static_audit.md` §5,
`drafts/phi_lean_oom_redesign.md` §§5–7,
`drafts/check_20261220_phi_t10_bridge.log`,
`drafts/w1_assembly_prep2.md`, `drafts/lean_mem_gate_audit.md`,
`drafts/t8_promotion_next_exec.md` §4,
`drafts/t8_promotion_audit_prep.md`, `agents.md` deflation-window
+ gate-ceiling rules.

## 0. Snapshot at writing (re-read at every launch; not a licence)

2026-12-20 ~09:2x PST, swarm running: MemAvailable 274,560 kB
(≈268 MiB), SwapFree 818,340 kB, Balloon 6,443,824 kB.
**Every gate below FAILS at this reading, including nominal
300 Mi Lean.** Defer; never lower a gate to fit. Avail has moved
470→~200 MiB in ~9 min before — a snapshot, bare clearance, or a
PASS printed over a sub-gate figure is no launch licence; the
verdict is computed from the launch-minute figure logged in
START (swarm36 counterexample).

## 1. The queue at a glance

| # | slot | ready? | class / memGate | cap | first log |
|---|---|---|---|---|---|
| L1 | bridge69 check+axioms+mutations | **yes, emitted** | I / `reqFree=300Mi` | main pins, 600s proposed | `drafts/check_20261220_cond2_bridge_t4gate.log` |
| L2 | W1 Checks A–D | edit-ready, **gate call owed** | M / 300Mi pinned + bare-PASS-defer rider; 1024Mi+SwapFree≥512Mi split **not approved** | `timeout 900` each | `drafts/check_20261220_assembly_w1_glue.log` |
| L3 | t8 finite Check A → fused B | **no: steps 3–4 emit owed** | A import-free / 300Mi; B per its imports, main pins | main pins before launch | `drafts/check_20261220_t8_promotion_finite.log` |
| L4 | φ t10 split check | **no: split emit owed** | I in shape, OOM class in fact / **≥2 GiB** until peak <1 GiB measured | 600s (existing) | `drafts/check_20261220_phi_t10_split.log` |

Class I = import-free generated bridge (EXIT:0 precedent at avail
313–875 MiB, 10–38s). Class M = Mathlib/OAI-importing (successful
checks launched 1.9–3.8 GiB; ~1.3 GiB judged too low 2026-12-19;
no peak-RSS history for either class — record it from L1 on,
§5). φ is Class I by imports but its monolith peaked
`peak_rss_kb 6014260` (≈5.7 GiB), `EXIT:-9` at 73.04s under a
300Mi PASS (`drafts/check_20261220_phi_t10_bridge.log`): the
300Mi gate is void for φ until the split's peak is measured.

## 2. Order — by avail band, highest eligible gate first

Prerequisites excepted, a passed gate not launched in that same
check is a missed window (agents.md): log avail/balloon/swapFree
+ reason. Do not spend a window re-deriving or swarm-first.

- **Avail <300 MiB (now):** nothing launches. Fill with low-memory
  swarm scopes + the light pre-staging in §3–§4 (φ emit, t8
  generator, Bool.true_and grep) so the next window is spendable
  on Lean, not prep.
- **Normal band, avail ≥300 MiB quiesced with margin:**
  **L1 bridge69 first** (only fully-ready slot, ~38s precedent),
  then L3 t8 finite if emitted by then. L2 W1 in this band only
  on main's explicit recorded gate call (§4 L2a) — a bare
  301 MiB PASS under residual load is a defer, not a launch.
  L4 φ never in this band.
- **Deflation window, avail ≥1024 MiB:** if the Class-M split is
  approved (or main records acceptance), **L2 W1 jumps L1/L3**
  (highest eligible gate); re-read the gate before each of
  Checks A–D, stop between checks if it fails — a landed check
  stands, the next waits. If W1's gate call is still unmade, do
  not burn the window deciding: run L1 (+L3 if ready) and make
  the call in parallel.
- **Deflation window, avail ≥2 GiB:** **L4 φ is head of queue**
  (highest gate, transient window), provided the split emit +
  static greps (§4 L4 steps 1–5) are already done; if not, do
  that light emit immediately, then φ — still before L1/L2/L3.
  One φ attempt per window at cap600; an OOM localised to
  `row_ok_4` is the slot's deliverable (→ redesign 3A/3C), not a
  retry and not a cap/gate raise.
- Tie-break inside a band: cheapest wall first (L1 ~38s, L2
  ~84s-class/check, L3 unknown, L4 unknown/OOM-priced), because
  windows are host-timed and a finished check banks.

## 3. Common launch discipline (every slot)

1. Quiesce swarm + heavy CAS; confirm no other Lean/CAS live.
2. `test -x ~/.elan/bin/lean` (bare `lean` is not on PATH,
   EXIT:127 trap); echo resolved `lean_path=` in START.
   `/usr/bin/time` does not exist here — peak RSS via python
   `resource.getrusage(RUSAGE_CHILDREN).ru_maxrss` wrapper,
   semantics stated in log; never prescribe `/usr/bin/time -v`.
3. START header, computed not asserted: timestamp, step, cap,
   `avail=`/`balloon=`/`swapFree=` (launch minute, from
   `/proc/meminfo`), `reqFree=`, `memGate=PASS/FAIL` computed
   from that avail, sha256 of exact bytes checked,
   `mutations_pre_registered=`. FAIL = defer, log it, stop.
4. `test ! -e` guard on the exact log name before launch; never
   overwrite a prior log (φ monolith OOM log especially). New
   attempt = new log name, date adjusted only if run date
   differs, recorded in header.
5. End of log: wall, peak RSS, `EXIT:<n>` mandatory. EXIT:0 with
   only a version banner / no resolved-path token = header FAIL
   (fix wrapper, do not rerun proof), never a PASS.
6. Stop on first non-EXIT:0 in a slot's sequence; one variable
   per check; docs fold same turn as EXIT:0, never before; no
   estimate bump from wiring/finite-layer alone.

## 4. Slots in detail

### L1 — bridge69 (head of normal-band queue; emitted, unchecked)

State re-verified this draft: `drafts/h2_stoll_cond2_bridge.lean`
now **69 theorems**, sha256
`0bc6d5d3301e2249be89bfe5f67d83b640273588199d528ea82171f6b778279a`,
`cond2_t4_im_eq_pi2Gamma` at :1435 (mirror of C7 vacuity,
`sigmaCols4`/`sigmaD0_4`/`zero9` data). Generator `--check`
already PASS byte-identical, RESULT ending
`t4(s=1,vacuous,d0Coords=[1])`
(`drafts/gen_cond2_t4_check_20261220.log`). No t4 Lean check /
axioms / mutations log exists yet (absence-checked this draft:
`drafts/check_20261220_cond2_bridge_t4gate.log` and siblings
absent). Emit design + claim ceiling:
`drafts/t4_bridge_emit_design.md` §§1,5 — +1 theorem, not the
+5 quintet; never quote t4 as having shape/cond1/ker theorems.

Sequence (each its own serialized check, gate re-read each time):
1. Check: exact 69-theorem bytes above → EXIT:0 expected,
   ~38s precedent (68-thm c7gate check 38.5s at avail 875 MiB).
   Sha mismatch at slot start = STOP, re-pin; never hand-edit
   the generated bridge, never hand-add t4.
2. Axioms over all 69 → expectation labelled, not a result:
   50 none / 19 propext (new `≠` conjunct joins propext class,
   as `cond2_c7_im_eq_pi2Gamma`). Red flags
   `sorryAx`/`Lean.ofReduceBool`/`Classical.choice`/`Quot.sound`
   = stop.
3. Mutations on /tmp copies, binding-labelled, quoted
   per-mutation: flip one `sigmaCols4` bit ⇒
   `cond2_t4_im_eq_pi2Gamma` fails; `sigmaD0_4 → zero9` ⇒
   fails. MUT_EXIT:0 on either = shape defect, stop.
4. Docs fold same turn as EXIT:0 (STATUS/plan/README/
   OBLIGATIONS; supersede stale S1 wording in place). Ceiling:
   t4 cond2 vacuous Lean-transcribed, unconditional
   (bnfcertify=1, isoUsed=depUsed=0, quadpair warning carried),
   S1b n/a, S1a/S1c + Coleman labelled, zone3/`closed_small_t`
   slice only — t4 not closed, field untouched.
   Note for L3: bridge pin moves `f9bfe6b5…` (68) →
   `0bc6d5d3…` (69); t8 sheets citing the old pin need the
   adjudicated-fold treatment (t8 frozen inputs unchanged,
   superseded sha named), not blind drift=STOP and not silent
   re-quote.

### L2 — W1 assembly Checks A–D (gate call is the blocker)

State: not landed, no `drafts/check_20261220_assembly_w1_glue.log`
(absence-checked); target `h2_spectral_bridge_full.lean` sha256
`72dc569a…` re-verified this draft, no drift vs prep2 §0;
`BridgeInputs` 10 fields. Full card `drafts/w1_assembly_prep2.md`
§3 (exec + preflight authorities there). W1 closes no curve;
fields 10→8, remaining 8 stay labelled; no estimate bump.

Gate call (main/Jason, recorded in Check A header, before edit):
(a) pinned 300Mi + rider honestly applied — quiesce, re-read,
launch only on comfortable margin, never 301 MiB under load; or
(b) approve Class-M `reqFree=1024Mi` + SwapFree ≥512 MiB and
wait for a deflation window. Neither silently reinterpret nor
lower. This sheet takes neither option.
Then, in order, never combined: preflight pins/oleans/log guards
(`timeout 900 ~/.elan/bin/lean -j1 -s65536`, verbatim LEAN_PATH
from wiring log, not `h2_check.sh` as-is) → Check A glue copy
(16 decls, fields untouched; imports one-at-a-time on
unknown-identifier only, never wholesale Mathlib, never import
`h2_bridge_glue`) → Check B field/ht6 deletion incl. in-body
`have ht6' := ht6_of_rawSol s (by omega)` in `branchB_t_mem`
(acceptance greps: 8 fields named; `H.prime_factor`,
`H.exists_prime_two_mod_three`, `(ht6 :` zero hits;
`sorry`/`axiom `/`native_decide` zero outside comments) →
Check C axioms, six decls each ⊆ {propext, Classical.choice,
Quot.sound}, `sorryAx`/`Lean.ofReduceBool` = FAIL → Check D
mutations 1–3 binding MUT_EXIT:1, mutation 4 (re-add field)
expected MUT_EXIT:0 `binding=field-count-grep (non-Lean)`, never
quoted as a Lean mutation failure. Docs fold same turn as
Check B EXIT:0, never before. Cap expiry = record + reprice,
never silent raise, never a pass. Record peak RSS: this slot is
where the Class-M gate gets its first measurement.

### L3 — t8 finite Check A → fused B (not Lean-ready)

State: promotion steps 3–5 not started; no promotion artefact /
generator / check log on disk (`drafts/t8_promotion_audit_prep.md`
§0; `drafts/check_20261220_t8_promotion_finite.log`
absence-checked this draft). Counts: Stage-1 = 4 (C7/C13/C19/
t8), promotions/true-Ann = 0, Coleman-closed = 0. P₀ gate is
α₀-unit / c_e Newton polygon, discharged at t8 on the α₀-unit
disjunct (unique pass row); j0 insufficient, never the gate;
gate necessary-not-sufficient. Finite layer already in bridge
(`cond1_t8`/`sigmaD0_t8_eq`/`cond2_t8`) is finite data only —
never "t8 closed".

Before any Lean slot: step-3/4 generator + fused certificate
emit per `drafts/t8_promotion_next_exec.md` §§2–3 with audit-prep
§§2–3 asserts (basis-factor/pivot values, `p0_gate_t8` field as
specified there; main pins names), generator `--check`
byte-identical, bridge pin adjudicated 68→69 per L1.4. Only then:
Check A finite layer only (import-free, 300Mi) → Check B full
file only after A EXIT:0 at identical finite-layer bytes (any
byte change re-owes A; if B imports modules, main pins exact
LEAN_PATH + its memGate in header before launch, minimal
imports) → axioms (finite none/propext per theorem; assembly
exactly as pre-stated; `sorryAx`/`ofReduceBool`/unexpected
`Classical.choice`/`Quot.sound` = STOP; fused field in an axiom
list = wrong shape) → mutations 1–6 binding-labelled
(next_exec §4; MUT_EXIT:0 = logged shape defect, reprice,
never silently drop). Failure routing next_exec §5 verbatim:
generator refusal = transcription bug, never weaken assert;
finite `decide +kernel` failure = regenerate, never hand-merge.

### L4 — φ t10 split (deflation-window only; emit owed)

State: `drafts/h2_phi_t10_bridge.lean` on disk is still the
monolith (`rows_ok` decide at :575), sha256 `9d857cb2…a17c4`,
21247B/600 lines; per-row split is in `drafts/gen_phi_bridge.py`
only, not emitted (`drafts/phi_split_static_audit.md` §0).
Pre-emit `--check` refusing is expected, not a defect. Zero
checked φ bytes; emitted ≠ checked; no φ/t10/δ_class/GRH claim
moves. δ_class unbounded everywhere; any eventual GS bound
conditional on unproved 2-tower finiteness in the same sentence.

Light pre-staging (do before the window, main-held):
1. Grep pinned toolchain/Mathlib for `Bool.true_and` declaration
   (zero repo occurrences; name unverified at pin). Absent ⇒
   generator edit to `rw [row_ok_0, …, row_ok_9]; rfl`
   contingency first (split audit §3).
2. Emit: `python3 drafts/gen_phi_bridge.py --curve t10 --log drafts/delta_unit_legendre_t10_20261220.log --selmer drafts/t10_selmer_fast_v3.json --out drafts/h2_phi_t10_bridge.lean`
   Expect exit 0 `EMITTED … sha256 <new>` superseding
   `9d857cb2…`; REFUSE exit 2 leaves out byte-untouched — report,
   don't retry blind.
3. Diff vs monolith confined to `row_ok_i` block + doc comment +
   `rows_ok` proof; any other hunk = stop and audit before Lean.
4. Static greps: exactly ten `theorem row_ok_`, order
   2,3,6,9,0,1,7,8,5,4 with `row_ok_4` (deg-17, last) ;
   `rows_ok` = `show …` + `simp only […, Bool.true_and]`; no
   decide on `certRows.all`.
5. `--check` byte-identical at the new sha.
6. Update mutation-card bindings for per-row failure points
   before acceptance (`drafts/phi_m1_m6_mutation_card.md`).

Lean slot: **MemAvailable ≥2 GiB at launch** (redesign §5; not
300Mi) until peak measured <1 GiB, cap600 unchanged, peak RSS +
per-theorem localisation in log. Read failure by location:
cheap `row_ok_i` = template/row defect; `row_ok_4` OOM = split
worked as localisation → redesign 3A/3C, not re-monolith, not
cap raise; `rows_ok` error/hang after `row_ok_4` passed =
assembly defeq (`show` eager-whnf) or `Bool.true_and` name —
fix assembly only, never misread as "split didn't help".
After EXIT:0: axioms (expectation pre-stated in header before
run; red flags as L1) then M1–M6 mutations per updated card,
binding-labelled. Ceiling unchanged: finite layer only, GRH
label unmoved, δ_class open at t10. Do not extrapolate t10
timings to C19; no `native_decide`.

## 5. What main records so this sheet dies

After L1 (+ first L2/L3/L4 check): peak RSS per class in the log
ends the gate-by-convention era — reprice gates as measured
peak + margin in agents.md one line (Class I 300Mi; Class M
priced; φ ≥2 GiB until <1 GiB measured), and delete/refresh
this queue at the same fold. A queue sheet whose pins/gates are
not refreshed at each landing is the stale-text trap prep2 §4.4
names. Until then: re-read avail at launch, highest eligible
gate first in a window, L1 first in the normal band, φ only
≥2 GiB, W1 only on a recorded gate call, t8 finite only after
its emit — and nothing launches below its gate.

## Friction footer

- Slowed by: the four slots' launch state lived in four sheets
  at four ages, and two pins moved under this draft — bridge
  68→69 emitted between the t4 design sheet (09:10 PST) and
  this queue, invalidating t8's `f9bfe6b5…` bridge pin and the
  status title's "bridge still 68 thm" in the same hour; φ's
  gate is 300Mi in one sheet and ≥2 GiB in the redesign that
  measured the 5.7 GiB peak. Joining class + gate + readiness
  per slot, not any single sheet, is what makes the order
  decidable.
- Guessed: L1 cap 600s and log names
  `check_20261220_cond2_bridge_t4gate{,_axioms}.log` /
  `check_20261220_phi_t10_split.log` are queue proposals for
  main to pin (precedent-shaped, `test ! -e` guarded), not
  sheeted facts; L1 axiom split 50/19 is the design sheet's
  labelled expectation; band order assumes deflation windows
  stay transient/host-timed per agents.md — if avail ≥2 GiB
  becomes routine, L4-first should be repriced, not inherited.
- Rule that would help: one queue sheet of record for the
  serialized Lean slot — slot, readiness (emitted vs emit-owed),
  class, memGate, cap, exact log name, pin sha — refreshed at
  every landing/fold that touches a queued slot, with superseded
  pins named in place; exec sheets then cite the queue row
  instead of each restating a gate that drifts. Measure: slots
  launched on a stale pin/gate, or windows spent deciding order
  instead of checking = 0.
