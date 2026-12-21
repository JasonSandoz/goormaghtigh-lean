# φ t10 M1–M6 mutation card — exact commands, logs, bindings

Date: 2026-12-20 (H2 swarm67 5/10; bindings updated
for the per-row split per `drafts/phi_split_static_audit.md`
§0–§5, swarm66 7/10). Scope: this file only;
nothing here was run by this agent (no Lean/git/CAS/commit).
Sources: `drafts/phi_emit_launch_card.md` §3/§5 (M6 exact,
order, caps, mem gate), `drafts/phi_gen_prototype_exec.md`
§7–§9 (M1–M5 bindings, serialized discipline, acceptance),
`drafts/gen_phi_bridge_audit.md` §2.1 (M2 catcher honesty),
`drafts/phi_split_static_audit.md` (split state, emission
order, assembly risks).
Executor: main only for every Lean step, serialized, swarm
quiesced, one Lean job at a time.

Ceiling, whole: t10 φ finite layer only; δ_unit^hi = 0
conditional on labelled inputs absent from the emitted file;
δ_class open at t10, honest slack B = 5, shave 3 owed
conditional on unproved 2-tower finiteness if GS-routed;
rank-bound use provisional on the unit-identification and
true-generator fields; σ/cond2 at t10 not de-conditioned;
GRH label unmoved; φ = zero submittable bytes until exec
§9 acceptance passes whole (emit/`--check`/M6/Lean+axioms
per launch card, then M1–M5 here, both-pin disposition,
docs fold). Mutations passing/failing move no estimate by
themselves. Nothing committed/pushed/submitted without
Jason approval.

## 0. Order and preconditions (any failure = stop)

Order is launch-card order, not numeric: **M6 first**
(launch §3, before Lean), then serialized Lean + axiom gate
(launch §4), then **M1–M5** (launch §5 / exec §8). If M6
already ran in the launch slot, do not rerun it: cite its
existing log below and proceed to M1–M5 only after the
Lean + axiom gate is green. A mutation run against a file
whose unmutated Lean check is not green proves nothing.

Pins, re-hashed at slot start, never assumed, drift = stop
(never re-pin silently, never hand-edit the emitted file;
every mutation is a `/tmp` copy with exactly one replacement
(count = 1, except M1/M2 row literals at three emitted
sites, count = 3; §3), shown by `diff` in its log):

- `drafts/h2_phi_t10_bridge.lean`: the sha256
  `9d857cb22edbcbb4e6add5da439bc43e426e8e7de8f88d082250c62c230a17c4`
  is the **pre-split monolith** (`rows_ok` decide at its
  line 575) and is superseded (audit §0): the generator now
  emits ten `row_ok_i` decides (cheap-first emission order
  2, 3, 6, 9, 0, 1, 7, 8, 5, 4; `row_ok_4` = deg-17, last)
  plus `rows_ok` assembled by `show (rowOk … && true) = true`
  + `simp only [row_ok_0, …, row_ok_9, Bool.true_and]`.
  Mutations run only against the post-split emitted file:
  emit + `--check` byte-identical + serialized Lean/axiom
  gate green first (audit §5), record that slot's EMITTED
  sha256 in every log header, and re-hash it at mutation
  slot start. Pre-emit `--check` refusing against the
  monolith is expected, not a defect. An unmutated failure
  at `rows_ok` alone (show-defeq eager-whnf or
  `Bool.true_and` name, audit §2/§3) is an assembly defect:
  stop, no mutation binding can be earned against it.
- `drafts/gen_phi_bridge.py`: the sha256
  `79f12dbd4fe8cfc8c03efeb3d7c3093a143c14f96c7f36a77c95ec8655721244`
  (post-denominator-fix) predates the swarm65 split edit;
  re-hash the split generator at emit-slot start, record
  the new sha256 in every log header, drift thereafter =
  stop. M6c's old/new string is re-asserted count = 1
  against that generator; if the assert fails, stop and
  re-register — never improvise a substitute token site.
- Inputs: `drafts/delta_unit_legendre_t10_20261220.log`
  `6f83fec2cd53e9f8c68ea3583a1e4b85b6c4d972b75f4d4d5180dffeb547918c`;
  `drafts/t10_selmer_fast_v3.json`
  `339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf`.

Log guards: every log name below gets `test ! -e` upfront,
all of them, before anything runs. Existing log = stop and
pick a new dated name recorded in the slot report; never
overwrite, truncate, or `tee` over a log. Caps pre-registered,
never raised silently: Python (M6) `timeout 120` each; Lean
(M1–M5) `timeout 600` each. EXIT:124 = shape/timing defect
to diagnose, never a pass, never a silent cap raise.
Missing EXIT line = failure even if output looks as expected.
Quote every result with its binding label, never bare exit
codes (exec §8).

Memory gate before **each** Lean invocation (launch §4,
binding): MemAvailable from `/proc/meminfo` logged in the
START header as `reqFree=300Mi memGate=PASS|FAIL
memAvailableKiB=<n>`; PASS iff KiB ≥ 307200. Below gate, or
a bare PASS in the 300 MiB–1.3 GiB band under residual
swarm/CAS load = defer, never lower the gate. Lean path is
`~/.elan/bin/lean` (bare `lean` not on PATH, EXIT:127 trap);
`--version` = 4.34.1 recorded in each header; import-free
file, no LEAN_PATH set.

## 1. Binding labels (pre-registered; earned, not assumed)

| ID | binding label | expected | log |
|---|---|---|---|
| M1 | `row_ok_0/symbolMask` | Lean EXIT:1, `row_ok_0` decide fails | `drafts/check_20261220_phi_t10_m1.log` |
| M2 | `row_ok_4/irreducible` | Lean EXIT:1, `row_ok_4` fails; catcher recorded (see §3) | `drafts/check_20261220_phi_t10_m2.log` |
| M3 | `row_ok_i/gcd-fuel` | Lean EXIT:1, first failing `row_ok_i` (emission order) via fuel sentinel, recorded | `drafts/check_20261220_phi_t10_m3.log` |
| M4 | `inv_ok` | Lean EXIT:1, `inv_ok` decide fails | `drafts/check_20261220_phi_t10_m4.log` |
| M5 | `row_ok_i/unitCoeffs2` | Lean EXIT:1, first detecting `row_ok_i` (emission order) recorded; EXIT:0 = non-binding, recorded, not counted | `drafts/check_20261220_phi_t10_m5.log` |
| M6a | `generator-refusal/sha-pin` | `M6_EXIT:2`, REFUSE, sentinel untouched | `drafts/gen_phi_t10_m6_20261220.log` |
| M6b | `generator-refusal/sha-pin` | `M6_EXIT:2`, REFUSE, sentinel untouched | same M6 log |
| M6c | `generator-refusal/token-scan` | `M6_EXIT:2`, REFUSE, sentinel untouched | same M6 log |

A mutation exiting 0 (M5 excepted, as non-binding), failing
only at `rows_ok` (assembly: show-defeq/`Bool.true_and`,
audit §2/§3 — never a mutation binding), failing at an
unnamed/other theorem, or refusing for an unnamed
reason = stop; the matrix is not green on a partial result
and acceptance exec §9.3 is not met.

## 2. M6 refusal matrix (launch §3 verbatim discipline)

One log, `drafts/gen_phi_t10_m6_20261220.log`, `test ! -e`
guard first; append each case with its label, exact command,
sentinel sha256 before/after, and `M6_EXIT:<n>`. Sentinel:
pre-created in `/tmp` with known content; pass per case =
`M6_EXIT:2`, a `REFUSE … (out file untouched: sha256
before=X after=X)` line with X equal, sentinel bytes
unchanged. Cap `timeout 120` each. All path/selector args
explicit, no CLI defaults.

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/gen_phi_t10_m6_20261220.log
test ! -e "$LOG" || exit 9
{ echo "START $(date -Is) step=phi_t10_m6 cap_seconds=120";
  sha256sum drafts/gen_phi_bridge.py \
    drafts/delta_unit_legendre_t10_20261220.log \
    drafts/t10_selmer_fast_v3.json; } > "$LOG"
```

M6a — flipped CERT_JSON bit, binding
`generator-refusal/sha-pin` (the flipped copy fails the log
pin before CERT_JSON parsing; exec §8's "refuses on
recomputation" is unreachable without re-pinning a mutated
copy, which is forbidden — record sha-pin honestly):

```bash
cp drafts/delta_unit_legendre_t10_20261220.log /tmp/phi_m6a_log.log
python3 - <<'EOF'
p = "/tmp/phi_m6a_log.log"
s = open(p).read()
old = "[5,[3,3,1],[0,0,1,1,"
new = "[5,[3,3,1],[1,0,1,1,"
assert s.count(old) == 1
open(p, "w").write(s.replace(old, new))
EOF
diff drafts/delta_unit_legendre_t10_20261220.log \
  /tmp/phi_m6a_log.log >>"$LOG" 2>&1   # exactly one character
printf 'SENTINEL phi m6a do not overwrite\n' > /tmp/phi_m6a_out.lean
sha256sum /tmp/phi_m6a_out.lean >>"$LOG"
timeout 120 python3 drafts/gen_phi_bridge.py --curve t10 \
  --log /tmp/phi_m6a_log.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out /tmp/phi_m6a_out.lean >>"$LOG" 2>&1
echo "M6_EXIT:$?" >>"$LOG"
sha256sum /tmp/phi_m6a_out.lean >>"$LOG"
```

M6b — changed unit coefficient, binding
`generator-refusal/sha-pin`, expected
`REFUSE selmer sha256 drift …`. Exactly one value changed:
`ambientGeneratorCoeffs[1][0]` numerator `"-1"` → `"0"`
(+1; a₁ constant term, scaled row `[-2, -2, …]` in the
emitted file). Verified by semantic diff (reload both,
assert the single changed path), since a JSON rewrite is
not a one-line textual diff:

```bash
python3 - <<'EOF'
import json
src = "drafts/t10_selmer_fast_v3.json"
d = json.load(open(src))
assert d["ambientGeneratorCoeffs"][1][0] == ["-1", "1"]
d["ambientGeneratorCoeffs"][1][0][0] = "0"
json.dump(d, open("/tmp/phi_m6b_selmer.json", "w"),
          separators=(",", ":"))
a, b = json.load(open(src)), json.load(open("/tmp/phi_m6b_selmer.json"))
b["ambientGeneratorCoeffs"][1][0][0] = "-1"
assert a == b   # exactly one value differs
EOF
printf 'SENTINEL phi m6b do not overwrite\n' > /tmp/phi_m6b_out.lean
sha256sum /tmp/phi_m6b_out.lean >>"$LOG"
timeout 120 python3 drafts/gen_phi_bridge.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer /tmp/phi_m6b_selmer.json \
  --out /tmp/phi_m6b_out.lean >>"$LOG" 2>&1
echo "M6_EXIT:$?" >>"$LOG"
sha256sum /tmp/phi_m6b_out.lean >>"$LOG"
```

M6c — token scan (G4), binding
`generator-refusal/token-scan`, expected
`REFUSE emitted text contains forbidden token: sorry`.
Generator copy in `/tmp` only; the real generator is never
edited for this case; delete the copy after logging (or
leave in `/tmp`, never in the repo):

```bash
cp drafts/gen_phi_bridge.py /tmp/gen_phi_bridge_m6c.py
python3 - <<'EOF'
p = "/tmp/gen_phi_bridge_m6c.py"
s = open(p).read()
old = "t10 phi finite layer, generator emitted."
new = "t10 phi finite layer, generator emitted, sorry."
assert s.count(old) == 1
open(p, "w").write(s.replace(old, new))
EOF
diff drafts/gen_phi_bridge.py /tmp/gen_phi_bridge_m6c.py \
  >>"$LOG" 2>&1   # one line
printf 'SENTINEL phi m6c do not overwrite\n' > /tmp/phi_m6c_out.lean
sha256sum /tmp/phi_m6c_out.lean >>"$LOG"
timeout 120 python3 /tmp/gen_phi_bridge_m6c.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out /tmp/phi_m6c_out.lean >>"$LOG" 2>&1
echo "M6_EXIT:$?" >>"$LOG"
sha256sum /tmp/phi_m6c_out.lean >>"$LOG"
```

## 3. M1–M5 Lean mutations (serialized, /tmp copies only)

Common harness per mutation `N` ∈ {1,2,3,4,5}, run in
numeric order, each gating the next only in the sense that
an unnamed failure stops the slot (§1): copy the pinned
emitted file to `/tmp/phi_m<N>.lean`, apply the single
asserted replacement below, `diff` into the log (exactly
one line differs, except M1/M2 below: the row literal is
emitted at three sites — `certRows`, `row_ok_i`, and the
`rows_ok` show-chain (audit §1) — so those diffs show
exactly three hunks, one per site, all the same
replacement; pre-split line numbers 368/575 are void,
locate failures by theorem name, never by line), fresh
mem-gate reading, then:

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/check_20261220_phi_t10_m<N>.log
test ! -e "$LOG" || exit 9
cp drafts/h2_phi_t10_bridge.lean /tmp/phi_m<N>.lean
# ... single asserted replacement for this N (below) ...
diff drafts/h2_phi_t10_bridge.lean /tmp/phi_m<N>.lean >>"$LOG" 2>&1
{ echo "START $(date -Is) step=phi_t10_m<N> binding=<label> cap_seconds=600 lean_path=$HOME/.elan/bin/lean";
  ~/.elan/bin/lean --version;
  sha256sum drafts/h2_phi_t10_bridge.lean /tmp/phi_m<N>.lean;
  free -m | head -2;
  echo "reqFree=300Mi memGate=PASS memAvailableKiB=<measured>"; } >>"$LOG"
  # header/launch only if gate passes; FAIL = defer, report
start=$(date +%s)
timeout 600 /usr/bin/time -v ~/.elan/bin/lean -j1 -s65536 \
  /tmp/phi_m<N>.lean >>"$LOG" 2>&1
ec=$?; echo "elapsed_seconds: $(( $(date +%s) - start ))" >>"$LOG"
echo "EXIT:$ec" >>"$LOG"
```

Pass per mutation = `EXIT:1` inside the 600 s cap with the
decide failure located at the pre-registered theorem (grep
the log for the theorem name; record wall time and
peak RSS from `time -v`). Assembly reading (audit §2/§3/§5.7):
failure at the named `row_ok_i` = binding earned, and a
co-failure at `rows_ok` in the same log (simp cannot close
over the errored/mutated row) is expected co-failure, not
an assembly defect and not a substitute; failure at
`rows_ok` **without** the named `row_ok_i` failure =
assembly defect, stop. `inv_ok` still precedes the
`row_ok_i` block and `shape_ok`/`a0_row_ok`/`constants_ok`
still follow `rows_ok` (audit §1(b)), so a kill/OOM at
`row_ok_4` leaves those unchecked that run — record, do
not claim them. EXIT:-9/124 at `row_ok_4` = inconclusive
(split localised the deg-17 cost; it is not a deg-17 fix,
audit §1), never a binding, never a silent cap raise. EXIT:0 with only a version banner
= header FAIL, not a pass. EXIT:124, a parse/elaboration
error at the mutated line (i.e. the replacement broke
syntax rather than the check), or failure only at a
different theorem = named defect, stop, do not count.

- **M1, binding=`row_ok_0/symbolMask`.** Flip bit 0 of the
  row-0 mask, 620 → 621, at **all three** emitted sites
  (`certRows`, `row_ok_0`, show-chain; audit §1):
  replace `    (5, [3, 3, 1], 620),` with
  `    (5, [3, 3, 1], 621),` and the same literal at its
  other two sites in whatever indentation/comma form the
  emitted file uses (assert total count = 3, one per site,
  shown by the three-hunk diff; mutating only one site
  would test literal-mismatch/assembly, not the row check,
  and is not this binding). Expected: `row_ok_0` decide
  fails (recomputed symbol mask ≠ 621); the deg-1 rows
  emitted before it (2, 3, 6, 9) pass first. Honest
  co-failures: `rows_ok` assembly over the errored
  `row_ok_0`, and `inv_ok` if it consumes the mutated mask
  via `certMasks` — either may appear, neither substitutes;
  the binding is earned only if the `row_ok_0` failure is
  present; quote all failures by theorem name.
- **M2, binding=`row_ok_4/irreducible`.** Replace the
  degree-17 row's h with the reducible monic degree-17
  `x^17 + 1` over F₇ (root −1, coeffs in [0,7)):
  replace
  `    (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637),`
  with
  `    (7, [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], 637),`
  at all three emitted sites (`certRows`, `row_ok_4`,
  show-chain; assert total count = 3, three-hunk diff, as
  M1). Expected: `row_ok_4` fails — it is emitted last, so
  the nine cheap rows pass first and the failure is
  localised to the deg-17 row; EXIT:-9/124 there is
  inconclusive (audit §1/§5.7), not this binding. Catcher
  honesty (exec §8 + audit §2.1): `rowOk` tests divisibility
  (`modPoly p g h == []`) before `irreducible p h`, and
  `x^17 + 1 ∤ g mod 7` (g(−1) ≡ 3), so the row failure is
  caught by divisibility first even though the polynomial
  is genuinely reducible — no reducible degree-17 divisor
  of g exists to isolate the conjunct (factor degrees
  17 + 2). Record the catcher as measured: append to the
  `/tmp` copy only, after the last theorem,
  `#eval irreducible 7 [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]`
  and quote its `false` output in the log as the
  irreducibility-conjunct evidence; label the result
  `row_ok_4/irreducible` only with that diagnostic attached,
  otherwise `row_ok_4/divisibility` and flag exec §9.3
  wording for main/Jason adjudication — never claim the
  stronger catcher than the one measured.
- **M3, binding=`row_ok_i/gcd-fuel`.** Gcd fuel set to 1:
  replace `  gcdFuel (h.length + 1) p a h` with
  `  gcdFuel 1 p a h` (assert count = 1; the comment above
  `gcdPoly` is not edited). Expected: at least one
  `row_ok_i` fails via the sentinel path — fuel exhaustion
  returns `[] ≠ [1]`, so `irreducible` is false
  (fail-closed, gen audit §2.1). Which row fails
  first is **not** pre-registered to a single index: fuel 1
  may suffice for the deg-1 rows emitted first (2, 3, 6, 9),
  so record the first failing `row_ok_i` in emission order
  2, 3, 6, 9, 0, 1, 7, 8, 5, 4 and quote the binding as
  `row_ok_<i>/gcd-fuel` with that measured `i`; later
  `row_ok_i` co-failures and a `rows_ok` assembly
  co-failure are expected, not substitutes. No `row_ok_i`
  failure (failure only at `rows_ok`/`inv_ok`/elaboration)
  = not this binding, stop and name it.
- **M4, binding=`inv_ok`.** Flip bit 0 of the first inverse
  mask, 330 → 331: replace
  `def invMasks : List Nat := [330, 585, 63, 193, 347, 65, 76, 969, 124, 242]`
  with
  `def invMasks : List Nat := [331, 585, 63, 193, 347, 65, 76, 969, 124, 242]`
  (assert count = 1). Expected: `inv_ok` decide fails
  (combo of selected cert masks ≠ unit mask); `inv_ok`
  precedes the `row_ok_i` block (audit §1(b)), so the row
  decides may still run after it — `row_ok_i`/`rows_ok`
  outcomes in this log are recorded but not counted here. `ker_trivial`/`ker_trivial_rows` derive from
  `inv_ok`, so downstream errors naming them are
  co-failures, not substitutes — binding earned by the
  `inv_ok` failure itself.
- **M5, binding=`row_ok_i/unitCoeffs2`.** Change one nonzero a₁
  coefficient: in the a₁ row of `unitCoeffs2` (second row),
  the `z^10` entry −3 → −2: replace
  `    [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0],`
  with
  `    [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -2, -1, 0, 0, 0, 0, 0, 0, 0],`
  (assert count = 1). Expected: some `row_ok_i` fails by
  symbol mismatch; which row detects it first is not
  pre-registered to an index — record the first failing
  `row_ok_i` in emission order 2, 3, 6, 9, 0, 1, 7, 8, 5, 4
  and quote `row_ok_<i>/unitCoeffs2` with that measured
  `i` (a `rows_ok`-only failure is assembly, §1, and earns
  nothing). Pre-registered escape (exec §8): if
  EXIT:0, this coefficient is symbol-invisible at these
  primes — record M5 as non-binding with that reason, do
  not count it, and do not silently pick a different
  coefficient in the same slot; a replacement M5 is a new
  pre-registered card/log name.

Replacement mechanism for M3–M5, exact shape (one per
mutation, `old`/`new` from the bullets above); M1/M2 use
the same shape with `assert s.count(old) == 3` over the
three emitted sites (adjusting only indentation/comma per
site, each site's exact old/new recorded in the log):

```bash
python3 - <<'EOF'
p = "/tmp/phi_m<N>.lean"
s = open(p).read()
old = "<exact old line>"
new = "<exact new line>"
assert s.count(old) == 1
open(p, "w").write(s.replace(old, new))
EOF
```

(M2 additionally appends its `#eval` diagnostic line to
the copy before the Lean run; that append is shown in the
M2 log diff as a fourth, labelled hunk. Permitted diff
shapes, whole: M1 three hunks, M2 four, M3–M5 one.)

## 4. Exit from this card

Exactly one of: (a) M6a/b/c green in
`drafts/gen_phi_t10_m6_20261220.log` (or cited from the
launch slot) and M1–M5 each EXIT:1 with binding label as
pre-registered in §1, against the post-split emitted sha
recorded in §0 — M1 at `row_ok_0`, M2 at `row_ok_4` with
its catcher/diagnostic recorded, M3/M5 with the measured
first-failing `row_ok_i` index, M5 non-binding outcome
recorded honestly if it occurs — logs/shas/wall/RSS in
the slot report; next owed:
both-pin disposition, docs fold same turn with the ceiling
whole (exec §9.4); or (b) a named failing mutation/box
above with its log — φ stays at zero submittable bytes and
the report says so. No estimate moves on mutations alone.

## Friction footer

- Trouble: exec §8 names bindings abstractly ("flip one
  bit", "generator constructs it") and two of its wordings
  describe unreachable or un-isolable paths — M6a
  "refuses on recomputation" (sha pin fires first, launch
  §3) and M2 `rows_ok/irreducible` (divisibility conjunct
  fires first, and no reducible degree-17 divisor of g
  exists); M1/M4 co-failures (`inv_ok` consuming
  `certMasks`, `ker_trivial` deriving from `inv_ok`) would
  let a bare EXIT:1 be quoted for the wrong theorem.
- Rule: mutation cards pin the exact old/new line, log
  name, cap, and mem gate per mutation before anything
  runs, pre-register co-failures and the actually reachable
  catcher per binding, and attach a diagnostic (`#eval` on
  the `/tmp` copy) wherever the row check cannot isolate
  the named conjunct — so the slot report quotes the
  binding that was measured, not the one that was hoped.
- Expected effect: M1–M6 execute top-to-bottom in launch
  order without mid-slot improvisation or coefficient
  shopping (M5); any failure lands in a named log at a
  named theorem, and acceptance exec §9.3 can be judged
  from the logs alone.
- Guessed: the specific mutated values (mask 620→621,
  `x^17 + 1` for M2, invMask 330→331, a₁ `z^10` −3→−2,
  M6b numerator `"-1"`→`"0"`) — each is one valid instance
  of the exec/launch prescription, chosen for uniqueness of
  the replaced line, not from a source pin; M5 visibility
  of that coefficient is genuinely unknown until run,
  which is why its non-binding escape is pre-registered.
  Not guessed: bindings, order, caps, mem gate, log names
  for M6, pins, theorem/line locations — read from the
  launch card, exec, audit, and emitted file.

- Trouble (swarm67 update): the per-row split moved every
  `rows_ok` mutation failure point, voided the pre-split
  emitted/generator pins and line numbers, and tripled the
  row literal across `certRows`/`row_ok_i`/show-chain — a
  stale card would have asserted count = 1 against a
  three-site literal, quoted `rows_ok` for what is now a
  `row_ok_i` failure, and conflated assembly failure
  (show-defeq/`Bool.true_and`) with a mutation binding.
- Rule: when an emitted proof is split/assembled, the
  mutation card is updated in the same turn the split is
  audited — bindings renamed to the actual failing
  theorem, multi-site literals mutated at all sites with
  the site count asserted, first-failing index measured
  (not pre-registered) where emission order + cost make it
  genuinely unknown (M3/M5), and assembly-only failure
  pre-registered as a defect class disjoint from bindings.
- Expected effect: post-split M1–M5 logs localise by
  theorem name alone; a `rows_ok`-only failure routes to
  the audit §2/§3 assembly fixes, a `row_ok_4` kill routes
  to redesign 3A/3C, and neither is misquoted as a binding.
- Guessed: that mutating all three literal sites is the
  intended M1/M2 semantics (consistent corrupted data vs
  single-site mismatch) and that fuel 1 may pass deg-1
  rows in M3 — both flagged in-line; main adjudicates
  before the slot. Not guessed: emission order, three-site
  literal identity, assembly shape/risks, superseded pins —
  read from `phi_split_static_audit.md`.
