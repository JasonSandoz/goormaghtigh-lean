# φ t10 emit launch card — after denominator fix

Date: 2026-12-20 (H2 swarm61 4/10). Scope: this file only;
nothing here was launched by this agent (no Lean/git/CAS/
commit). Executor: main, in order, one step gating the next.
Sources: `drafts/phi_gen_prototype_exec.md` §7–§9,
`drafts/gen_phi_bridge_audit.md` §4,
`drafts/w1_preflight_audit.md` §4 (log/mem-gate discipline).

Ceiling, whole: t10 φ finite layer only; δ_unit^hi = 0
conditional on labelled inputs absent from the emitted
file; δ_class open at t10, honest slack B = 5, shave 3
owed conditional on unproved 2-tower finiteness if
GS-routed; rank-bound use provisional on the
unit-identification and true-generator fields; σ/cond2
at t10 not de-conditioned; GRH label unmoved; φ = zero
submittable bytes until exec §9 acceptance passes whole
(this card covers emit/`--check`/M6/Lean+axioms only —
M1–M5 and docs fold still owed after it).

## 0. Preconditions (all must hold; any failure = stop)

1. Denominator fix landed and diff re-audited. The defect
   (evidenced by `drafts/gen_phi_t10_20261220.log`:
   `REFUSE row 0: p=5 divides a coefficient denominator`,
   out untouched, sha before=None after=None) is the
   reversed test `all(p % den != 0 ...)` in
   `drafts/gen_phi_bridge.py`: with den = 1 in the
   denominator set, `p % 1 == 0` refuses every row. Fix
   must read `all(den % p != 0 for den in denominators)`
   (p ∤ den), nothing else changed in the same edit
   unless separately audited. Verify by grep + diff
   before §1; record the post-fix generator sha256 in
   the emit log header (pre-fix sha was
   `cf45445c…a05b1dff`; a post-fix sha equal to that
   means the fix is not in).
2. Pins unchanged, re-hashed not assumed:
   `drafts/delta_unit_legendre_t10_20261220.log` sha256
   `6f83fec2cd53e9f8c68ea3583a1e4b85b6c4d972b75f4d4d5180dffeb547918c`;
   `drafts/t10_selmer_fast_v3.json` sha256
   `339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf`.
   Drift = stop, never re-pin silently.
3. `drafts/h2_phi_t10_bridge.lean` absent. If it exists,
   stop: do not overwrite an unaccounted emitted file;
   account for its sha/provenance first.
4. Log guards: none of the five log names in §1–§4 may
   exist (`test ! -e` each, upfront). Existing log =
   stop and pick a new dated name recorded in the slot
   report; never overwrite, truncate, or `tee` over a
   log. In particular `drafts/gen_phi_t10_20261220.log`
   (the denominator REFUSE evidence) is never reused.
5. Caps pre-registered here, not raised silently:
   each Python invocation (emit, `--check`, each M6
   case) `timeout 120`; serialized Lean and axiom
   scratch `timeout 600` each (exec §7). EXIT:124 at any
   cap = shape/timing defect to diagnose and reprice,
   never a pass and never a silent cap raise.

## 1. Emit (light Python; main or generator author)

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/gen_phi_t10_emit_20261220.log
test ! -e "$LOG" || exit 9
test ! -e drafts/h2_phi_t10_bridge.lean || exit 9
{ echo "START $(date -Is) step=phi_t10_emit cap_seconds=120";
  sha256sum drafts/gen_phi_bridge.py \
    drafts/delta_unit_legendre_t10_20261220.log \
    drafts/t10_selmer_fast_v3.json; } > "$LOG"
start=$(date +%s)
timeout 120 python3 drafts/gen_phi_bridge.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out drafts/h2_phi_t10_bridge.lean >>"$LOG" 2>&1
ec=$?; echo "elapsed_seconds: $(( $(date +%s) - start ))" >>"$LOG"
echo "EXIT:$ec" >>"$LOG"
```

All four path/selector args explicit (no CLI defaults —
audit §1.1 provenance point). Pass = `EXIT:0` **and** an
`EMITTED drafts/h2_phi_t10_bridge.lean bytes=… lines=…
sha256 …` line, no `REFUSE` line. Any `REFUSE`/EXIT:2 =
stop; the named reason is the defect (a repeat
denominator REFUSE means §0.1 was not actually landed).
Missing EXIT line = failure even if output looks green.
Record emitted bytes/lines + routine-vs-data split
(exec §7/G2) in the slot report from the EMITTED line
and `wc -lc drafts/h2_phi_t10_bridge.lean`.

## 2. `--check` (immediately after emit, same inputs)

```bash
LOG=drafts/gen_phi_t10_check_20261220.log
test ! -e "$LOG" || exit 9
{ echo "START $(date -Is) step=phi_t10_check cap_seconds=120";
  sha256sum drafts/gen_phi_bridge.py \
    drafts/h2_phi_t10_bridge.lean; } > "$LOG"
start=$(date +%s)
timeout 120 python3 drafts/gen_phi_bridge.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out drafts/h2_phi_t10_bridge.lean --check >>"$LOG" 2>&1
ec=$?; echo "elapsed_seconds: $(( $(date +%s) - start ))" >>"$LOG"
echo "EXIT:$ec" >>"$LOG"
```

Pass = `EXIT:0` and `CHECK OK … byte-identical sha256 …`
with sha equal to the §1 EMITTED sha. `--check` never
writes; drift (EXIT:2, both shas printed) = stop before
M6/Lean, never hand-merge the emitted file.

## 3. M6 refusal matrix (binding=generator-refusal, /tmp only)

Log: `drafts/gen_phi_t10_m6_20261220.log` (`test ! -e`
guard first; append each case with its label, command,
sentinel sha before/after, and `M6_EXIT:<n>`). Each case:
sentinel out file pre-created in /tmp with known content,
sha256 recorded before and after; pass per case =
`M6_EXIT:2`, a `REFUSE … (out file untouched: sha256
before=X after=X)` line with X equal, sentinel bytes
unchanged. Quote per case with binding label, never bare
exit codes. Cap `timeout 120` each.

- **M6a, flipped CERT_JSON bit.** Copy the φ log to
  `/tmp/phi_m6a_log.log`; flip the first bits entry of
  row 0 (`[0,0,1,1,…]` → `[1,0,1,1,…]`, exactly one
  character, verified by diff). Run the real generator
  with `--log /tmp/phi_m6a_log.log`, real `--selmer`,
  `--out /tmp/phi_m6a_out.lean` (sentinel). Expected
  binding is **sha-pin**, not recomputation: the flipped
  copy fails the log pin before CERT_JSON parsing
  (exec §8 wording says "refuses on recomputation" —
  unreachable without re-pinning, and re-pinning a
  mutated copy is forbidden; record the binding as
  `generator-refusal/sha-pin` honestly).
- **M6b, changed unit coefficient.** Copy the export to
  `/tmp/phi_m6b_selmer.json`; change one nonzero
  `ambientGeneratorCoeffs[1]` numerator by +1 (exactly
  one value, verified by diff). Run with real `--log`,
  `--selmer /tmp/phi_m6b_selmer.json`,
  `--out /tmp/phi_m6b_out.lean` (sentinel). Expected:
  `REFUSE selmer sha256 drift …`, binding
  `generator-refusal/sha-pin`.
- **M6c, token scan (G4).** Copy the generator to
  `/tmp/gen_phi_bridge_m6c.py`; in the copy only, replace
  the single emitted-header phrase
  `t10 phi finite layer, generator emitted.` with
  `t10 phi finite layer, generator emitted, sorry.`
  (assert exactly one replacement; one-line diff).
  Run the copy with the real pinned inputs,
  `--out /tmp/phi_m6c_out.lean` (sentinel). Expected:
  `REFUSE emitted text contains forbidden token: sorry`,
  binding `generator-refusal/token-scan`. The real
  generator is never edited for this case; delete the
  /tmp copy after logging (or leave in /tmp, never in
  the repo).

Any M6 case exiting 0, writing its sentinel, or refusing
for an unnamed/other reason = stop before Lean; the
refusal matrix is not green and the slot does not
proceed on a partial matrix.

## 4. Serialized Lean + axiom gate (main only)

Preconditions: §1–§3 green; swarm quiesced, no other
Lean/heavy CAS job live (one Lean at a time, main-held);
`test -x ~/.elan/bin/lean` and `~/.elan/bin/lean
--version` = 4.34.1 recorded in the log header (bare
`lean` is not on PATH — EXIT:127 trap). The emitted file
is import-free, so no LEAN_PATH is needed or set; if
Lean asks for imports, that is a template defect, not a
reason to add a search path mid-slot.

**Memory gate (binding, exec §7 + w1 §4 discipline):**
computed from `/proc/meminfo` MemAvailable immediately
before each Lean invocation and logged in its START
header as `reqFree=300Mi memGate=PASS|FAIL
memAvailableKiB=<n>`:

```bash
awk '/^MemAvailable:/{print $2}' /proc/meminfo   # KiB
# PASS iff value >= 307200 (300 MiB)
```

Below gate = defer, never lower the gate to fit, never
launch and hope. A bare PASS in the 300 MiB–1.3 GiB band
under residual swarm/CAS load is also a defer (w1 §4:
~1.3 GiB available was already judged too low
2026-12-19; 300 Mi is exec-pinned, not a measured peak
RSS — this slot's `/usr/bin/time -v` peak RSS is the
first measurement and gets recorded for repricing).

```bash
LOG=drafts/check_20261220_phi_t10_bridge.log
test ! -e "$LOG" || exit 9
{ echo "START $(date -Is) step=phi_t10_lean cap_seconds=600 lean_path=$HOME/.elan/bin/lean";
  ~/.elan/bin/lean --version;
  sha256sum drafts/h2_phi_t10_bridge.lean;
  free -m | head -2;
  echo "reqFree=300Mi memGate=PASS memAvailableKiB=<measured>"; } > "$LOG"
  # header written only if gate passes; FAIL = no launch, report deferral
start=$(date +%s)
timeout 600 /usr/bin/time -v ~/.elan/bin/lean -j1 -s65536 \
  drafts/h2_phi_t10_bridge.lean >>"$LOG" 2>&1
ec=$?; echo "elapsed_seconds: $(( $(date +%s) - start ))" >>"$LOG"
echo "EXIT:$ec" >>"$LOG"
```

Pass = `EXIT:0` inside the 600 s cap, wall time + peak
RSS (`Maximum resident set size` from `time -v`) in the
log. EXIT:0 with only a version banner = header FAIL,
not a pass. Any error (elaboration, `decide +kernel`
failure on `rows_ok`/`inv_ok`/`ker_trivial`, fuel
sentinel) = logged shape defect naming the theorem;
fix goes in the generator template, then §1–§4 rerun
whole with fresh log names — never hand-edit the emitted
`.lean`, never patch around in the slot.

Axiom gate, same serialized slot, immediately after a
Lean pass (fresh mem-gate reading, cap 600, log
`drafts/check_20261220_phi_t10_axioms.log`, `test ! -e`
guard): scratch = copy of the emitted bytes to
`/tmp/h2_phi_t10_axioms.lean` plus appended, in the
scratch only (never the emitted file):

```lean
#print axioms GoormaghtighH2PhiT10.rows_ok
#print axioms GoormaghtighH2PhiT10.inv_ok
#print axioms GoormaghtighH2PhiT10.ker_trivial
#print axioms GoormaghtighH2PhiT10.ker_trivial_rows
#print axioms GoormaghtighH2PhiT10.shape_ok
#print axioms GoormaghtighH2PhiT10.a0_row_ok
#print axioms GoormaghtighH2PhiT10.constants_ok
```

Same invocation shape on the scratch path. Pass = each
theorem's axioms ⊆ {none, propext} (exec §7);
`sorryAx`/`Lean.ofReduceBool`/Classical/Quot anywhere =
FAIL, stop, explain — never absorb. Both-pin note
(exec §7/G8): repo Lean v4.34.1 here; submission-pin
v4.33.1 check or its recorded deferral is owed in the
slot report, not silently skipped.

## 5. Exit from this card

Exactly one of: (a) emit + `--check` + M6a/b/c + Lean +
axioms all green with logs/shas/RSS/size recorded —
next owed, in order: M1–M5 mutations (exec §8,
serialized, binding-labelled), both-pin disposition,
docs fold same turn with the ceiling whole; or
(b) a named failing stage/box above with its log —
φ stays at zero submittable bytes and the report says
so. Nothing committed/pushed/submitted without Jason
approval at any point.

## Friction footer

- Trouble: the first emit attempt died on a one-character
  class of defect (reversed `p % den` for `den % p`,
  refusing on den = 1) that no static audit caught,
  because the audit checked the assert's *intent* against
  exec §3.3, not its arithmetic direction; and exec §8's
  M6a wording ("refuses on recomputation") describes a
  path the sha pin makes unreachable, so an executor
  quoting it verbatim would mislabel the binding.
- Rule: launch cards for generator slots state the exact
  post-fix line to grep for (not just "fix landed"), give
  every step its own guarded log name + cap + EXIT-line
  requirement before anything runs, and pre-register each
  mutation's *actually reachable* binding (sha-pin vs
  recomputation vs token-scan) so the slot report cannot
  claim a stronger refusal than the one measured.
- Expected effect: the rerun after the denominator fix
  executes top-to-bottom without mid-slot improvisation;
  any failure lands in a named log at a named stage, and
  the mem gate/RSS pair from this slot prices the next
  φ Lean check from measurement instead of anecdote.
- Guessed: the 120 s Python caps (exec pins only the
  600 s Lean cap; 120 s is a judgement bound for a
  pure-Python recomputation over 10 rows, to be repriced
  from the logged elapsed times) and that `/usr/bin/time
  -v` is present on this host (verify in preflight; if
  absent, record RSS as unmeasured rather than inventing
  a wrapper mid-slot). Not guessed: pins, REFUSE
  evidence, CLI shape, theorem names, mem-gate floor —
  read from the generator, exec, and w1 audit.
