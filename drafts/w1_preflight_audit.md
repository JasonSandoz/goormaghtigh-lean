# Assembly W1 preflight audit (swarm58 7/10)

Scope: ONLY this file. No Lean/git/CAS/commit run by this agent.
Read-only audit (grep/read/sha256/`free`) of assembly W1 against
`drafts/assembly_w1_exec.md` (swarm53 9/10, authority) and
`drafts/assembly_wiring_next.md` §2 W1. Audit time
2026-12-20T15:38Z. Verdict up front: **W1 not landed, preflight
pins still exact, but do not launch yet** — memory gate FAILs at
audit time (§4) and exec §1 Check B.5 needs the one-line fix in
§5.1 before Check B. Everything else is copy-paste ready for main.

## 1. What W1 is; state re-verified

W1 = glue integration into `h2_spectral_bridge_full.lean`:
copy the dependency closure of `prime_factor_of_rawSol`,
`exists_prime_two_mod_three`, `ht6_of_rawSol` from
`h2_bridge_glue.lean`, then delete the two `BridgeInputs` fields
`prime_factor`/`exists_prime_two_mod_three` (10 → 8) and the
`ht6` arguments of `no_rawSol`/`conclusion_of_no_rawSol`/
`branchB_t_mem`. W1 closes no curve/branch/H2 (exec §3 ceilings
stand verbatim).

Re-verified this audit, all matching exec §0 exactly (no drift):

- Target `h2_spectral_bridge_full.lean`: 3379 lines, sha256
  `72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`.
- Source `h2_bridge_glue.lean`: 311 lines, sha256
  `0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b`;
  check on record EXIT:0, 6s, `drafts/check_20261219_h2_bridge_glue.log`
  (header still "DRAFT, UNCHECKED" :1 — stale, log wins).
- Bridge wiring baseline EXIT:0, elapsed 84s,
  `drafts/check_20261219_bridge_wiring.log` (MemAvailable 2.7Gi in
  its header; Lean 4.34.1 commit `5045d0056…`, Mathlib `d13f23b7…`).
- None of the four W1 logs exist yet (absence-checked by name):
  `drafts/check_20261220_assembly_w1_glue.log`,
  `drafts/check_20261220_assembly_w1_fields.log`,
  `drafts/check_20261220_assembly_w1_axioms.log`,
  `drafts/check_20261220_assembly_w1_mutations.log`.
- Anchors: second `namespace GoormaghtighH2Spectral` :2990,
  `RawSol` :3012, `pronic19` :3026, `BridgeInputs` :3037,
  `not_mod12_four` :3151 (only `H` uses :3155/:3158),
  `branchB_t_mem` :3279 (ht6 arg :3281), `no_rawSol` :3309
  (ht6 arg :3310, uses :3351/:3356), `conclusion_of_no_rawSol`
  :3368 (ht6 arg :3369, call :3371), final `end` :3379.
  Existing `#print axioms` block :2931–2956 (31 hits) untouched.
- No other `.lean` file references `no_rawSol`,
  `conclusion_of_no_rawSol`, `branchB_t_mem`, or `BridgeInputs`
  as code (only comments in `h2_bridge_glue.lean:4,28,153,218,247`
  and `h2_assembly_restatement.lean:37,85,99,105,111`) — signature
  changes are file-local, as exec §0 claims.
- Forbidden tokens: `sorry`/`axiom `/`native_decide` zero hits in
  both files outside comments (target :20,:2962 are prose).

## 2. Dependency closure (exact copy list)

Copy into target inside `namespace GoormaghtighH2Spectral`,
after `pronic19` :3026–3029 and before `BridgeInputs` :3037.
Glue line → disposition (use-sites grep-verified in glue):

| Glue decl | Lines | Copy? | Why |
|---|---|---|---|
| `repunit` (def) | :47 | yes, `private def` | Finset-sum body; target does not import `Goormaghtigh.repunit`; do not import `h2_bridge_glue` (duplicate-`RawSol` defeq trap) |
| `RawSol` (structure) | :50–59 | **no** | field-identical to target :3012–3020; use target's |
| `repunit_succ` | :62 | yes, private | used :86,:87,:100,:108 |
| `repunit_add` | :67 | yes, private | used :92 |
| `repunit_three` | :76 | **no** | used only :148, inside excluded `repunit_eq_of_rawSol` — dead in closure (exec §0 over-includes it, §5.2) |
| `repunit_two_mul` | :81 | yes, private | used :259 (`ht6_and_y36_of_rawSol`) |
| `repunit_double` | :90 | yes, private | used :261 |
| `repunit_mod_of_one` | :95 | yes, private | used :277 |
| `geom_identity` | :103 | yes, private | used :126,:136 |
| `not_nine_dvd` | :111 | yes, private | used :271,:283 |
| `eq_repunit_of_mul` | :123 | yes (private ok) | used :144 — **in** closure, despite the similar excluded name below |
| `mul_of_eq_repunit` | :133 | **no** | zero use-sites |
| `eq_repunit_of_rawSol` | :142 | yes (private ok) | used :249,:256 |
| `repunit_eq_of_rawSol` | :146 | **no** | zero use-sites |
| `prime_dvd_x2x1` | :155 | yes, private | used :194,:205; needs `ZMod.pow_card_sub_one_eq_one` :182 |
| `prime_factor_of_rawSol` | :192 | yes, **public** | discharges field `prime_factor` |
| `dvd_x2x1_mod_three` | :196 | yes, private | used :273,:289,:299; `Nat.recOnMul` :198 |
| `exists_prime_two_mod_three` | :224 | yes, **public** | discharges field of same name; `Nat.recOnMul` :227 |
| `ht6_and_y36_of_rawSol` | :253 | yes, private | projection source for ht6 |
| `ht6_of_rawSol` | :303 | yes, **public** | discharges all three ht6 args |
| `y36_of_rawSol` | :307 | **no** | zero use-sites outside its own body |

Count: 16 declarations copied (1 def + 15 lemmas/theorems,
exactly 3 public), 5 excluded (`RawSol`, `repunit_three`,
`mul_of_eq_repunit`, `repunit_eq_of_rawSol`, `y36_of_rawSol`).
Name collisions in target: none as code — `repunit` occurs only
in comments/qualified `GoormaghtighH2T20T21Finite.repunit` (:3181)
etc.; theorem `exists_prime_two_mod_three` vs projection
`BridgeInputs.exists_prime_two_mod_three` are distinct names, so
Check A (fields still present) is not blocked by the shared name.

Imports. Target already has (:1–13): OAI Cyclic.Global/Local,
`Mathlib.Data.Nat.Factorization.Basic`, IsAlgClosed.Basic,
GCongr/Linarith/LinearCombination/NormNum/IntervalCases,
ExponentialBounds, Jets.Cast, and local `h2_t20_t21_finite` +
`h2_t22_y4096_ext`. Glue imports (:35–42) not in target:
`Mathlib.Algebra.BigOperators.Group.Finset.Basic`,
`Mathlib.Data.Nat.Factorization.Induction`,
`Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
`Mathlib.Tactic.NormNum.Prime`, `Mathlib.Tactic.Ring`.
Exec Check A.2 lists five candidates and omits BigOperators;
target already uses `∑` notation (:2064 etc.), so it likely
arrives transitively — but it belongs on the candidate list
(§5.3). Protocol stands: add only on unknown-identifier failure,
one per re-check, record in log header, never wholesale Mathlib.

Olean dependencies (W1 does not rebuild; missing/stale = separate
pre-slot): `h2_t20_t21_finite.olean` sha256
`1a689fd47101cd86b193aa83e8b94bd8a4bfb843dc37c6b12b7927ba0576c3e3`
(11,403,896 B, newer than its .lean 2026-12-19 20:57Z),
`h2_t22_y4096_ext.olean` sha256
`caec2c0b007b1d76d0de6d3f875545bf33b3edf7215e9ad5eca8100ebbd02d87`
(312,288 B, newer than its .lean). Pin both shas in each log header.

## 3. Field count

`BridgeInputs` :3037–3105, exactly **10 fields** (grep
`^  [A-Za-z0-9_]+ :` over the structure = 10):
`hg` :3041, `closed_small_assembly` :3047, `pronic_large_t` :3056,
`closed_mod4` :3060, `closed_small_t` :3064, `prime_factor` :3070,
`exists_prime_two_mod_three` :3075, `curve_A` :3084,
`curve_B` :3088, `curve_B_small` :3095.
After Check B: **8** — `hg`, `closed_small_assembly`,
`pronic_large_t`, `closed_mod4`, `closed_small_t`, `curve_A`,
`curve_B`, `curve_B_small`. Acceptance greps (Check B log):
field count 8 with names listed; `H.prime_factor`,
`H.exists_prime_two_mod_three`, `(ht6 :` each zero hits;
`sorry`/`axiom `/`native_decide` zero outside comments.
Pre-edit hit counts for those three greps today: 1, 1, 3
(:3281,:3310,:3369) — the `(ht6 :` zero is only honest because
`branchB_t_mem` is in the edit plan (exec B.5, fixed per §5.1).

## 4. Main Lean checks A–D: exact commands, logs, memory gate

Main agent only, serialized, one Lean at a time, swarm/heavy CAS
quiesced (agents.md memory rule: pre-flight free memory before
every Lean check; ~1.3GiB available was already judged too low
2026-12-19). One variable per check: A bodies → B deletions →
C axioms → D mutations. Never combine A+B.

**Memory gate (binding):** `reqFree=300Mi memGate=PASS|FAIL`
computed from MemAvailable in the START header of every check;
below gate = defer, never lower the gate to fit. At audit time
MemAvailable was 339MiB, then 261MiB minutes later (swarm
running) — **memGate=FAIL right now**; launch only after quiesce
and a fresh reading. Note the tension (§5.4): 300Mi is exec-pinned,
not a measured peak RSS (wiring log records no RSS; its
MemAvailable was 2.7Gi), and sits well under the 1.3GiB anecdote —
main should treat a bare 300Mi PASS under residual swarm load as
a defer, not a launch.

**Preflight (logged, before Check A):** sha256 target+glue vs §1
(drift = STOP, re-grep anchors); field-count grep = 10;
`test -x ~/.elan/bin/lean` and echo resolved path (bare `lean`
not on PATH, EXIT:127 trap); `~/.elan/bin/lean --version` =
4.34.1 `5045d0056…` (verified this audit); olean shas per §2;
`test ! -e` guard on each of the four log names (never overwrite).

**LEAN_PATH** (verbatim from `drafts/check_20261219_bridge_wiring.log`
header; copy into every W1 log header):
`LEAN_PATH=/home/hatch/workspace/goormaghtigh-lean:/home/hatch/workspace/oai-lean:/home/hatch/workspace/mathlib4/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/LeanSearchClient/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/Qq/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/aesop/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/batteries/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/importGraph/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/plausible/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/proofwidgets/.lake/build/lib/lean`

Invocation reconciliation (§5.5): exec §2 says
`timeout 900 ~/.elan/bin/lean h2_spectral_bridge_full.lean`;
`h2_check.sh` instead runs `timeout 3600 lean -j1 -s65536` with
its own LEAN_PATH construction and `tee` (overwrites log, no
`test ! -e`, also runs git). Use neither verbatim; exact form
per check X ∈ {A,B} (84s baseline, cap 900s, expiry = record +
reprice, never silent raise, never a pass):

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/check_20261220_assembly_w1_glue.log   # A; B: ..._fields.log
test ! -e "$LOG" || exit 9
export LEAN_PATH=<verbatim string above>
{ echo "START $(date -Is) check=A lean_path=$HOME/.elan/bin/lean";
  sha256sum h2_spectral_bridge_full.lean h2_bridge_glue.lean \
    h2_t20_t21_finite.olean h2_t22_y4096_ext.olean;
  echo "LEAN_PATH=$LEAN_PATH"; free -m | head -2;
  echo "reqFree=300Mi memGate=PASS"; } > "$LOG"   # only if gate passes
start=$(date +%s)
timeout 900 ~/.elan/bin/lean -j1 -s65536 h2_spectral_bridge_full.lean >>"$LOG" 2>&1
ec=$?; echo "elapsed_seconds: $(( $(date +%s) - start ))" >>"$LOG"
echo "EXIT:$ec" >>"$LOG"
```

Missing EXIT line = failure even if output looks green; EXIT:0
with only a version banner = header FAIL, not a measure PASS.

- **Check A** (`drafts/check_20261220_assembly_w1_glue.log`):
  after copying §2 closure + provenance comment (glue sha, R3
  origin; no "DRAFT, UNCHECKED" carried over), fields untouched.
  EXIT:0 gates B. Body breaks on real `RawSol` → fix in place,
  one lemma per check; never keep/re-add a field, never weaken
  the three frozen public statements (exec §1 Check A.1).
- **Check B** (`drafts/check_20261220_assembly_w1_fields.log`):
  one edit (exec B.1–B.5 with §5.1 fix) + one check, same command
  shape. Log carries `mutations_pre_registered` line + §3
  acceptance greps. EXIT:0 = landing; docs fold same turn
  (STATUS/plan/README/OBLIGATIONS/agents.md, fields 10→8, ht6
  discharged, glue marked superseded, file not deleted without
  Jason approval). No docs claim before EXIT:0.
- **Check C** (`drafts/check_20261220_assembly_w1_axioms.log`):
  scratch = Check-B target bytes + appended after final `end`
  (:3379) `#print axioms` for the six
  `GoormaghtighH2Spectral.{prime_factor_of_rawSol,
  exists_prime_two_mod_three,ht6_of_rawSol,not_mod12_four,
  no_rawSol,conclusion_of_no_rawSol}`; same invocation on the
  scratch path. Expect each ⊆ {propext, Classical.choice,
  Quot.sound}; `sorryAx`/`Lean.ofReduceBool` anywhere = FAIL,
  stop. Log summary `AXIOMS total=6 standard_subset=6 other=0`
  (or true count). Scratch never lands in the repo file.
- **Check D** (`drafts/check_20261220_assembly_w1_mutations.log`):
  scratch copies of Check-B target, one mutation at a time,
  same invocation, quote per-mutation with binding label:
  1. `prime_factor_of_rawSol` concl `p % 3 = 1`→`= 2`,
     expect MUT_EXIT:1, binding=`prime_factor_of_rawSol`;
  2. `exists_prime_two_mod_three` concl `p % 3 = 2`→`= 1`,
     expect MUT_EXIT:1, binding=`exists_prime_two_mod_three`;
  3. `ht6_of_rawSol` concl `s.t % 6 = 1`→`= 2`,
     expect MUT_EXIT:1, binding=`ht6_of_rawSol`;
  4. re-add `prime_factor` field — expected MUT_EXIT:0,
     `binding=field-count-grep (non-Lean)`; never quote as a
     Lean mutation failure, never drop the grep.
  Any of 1–3 returning MUT_EXIT:0 = lemma not load-bearing as
  wired; stop, do not land docs.

## 5. Gaps / discrepancies found

1. **Exec B.5 is wrong as written (fix before Check B).**
   `branchB_t_mem` has **no call site** in the target (grep: def
   :3279 only), so "supply `ht6_of_rawSol s (by omega)` at its
   use site" has nowhere to go; and its body `exact ⟨by omega,
   by omega⟩` (:3291) consumes the ht6 arg from context, so
   deleting the arg alone breaks the final omega. Correct edit:
   delete arg, insert `have ht6' := ht6_of_rawSol s (by omega)`
   inside the body before the final `exact` (the `by omega`
   must prove `s.y % 12 = 8` from `h4 : 4 ∣ s.y` + `h18 :
   s.y % 18 = 2` in context — arithmetically sound, y ≡ 20
   mod 36, but unmeasured until Check B).
2. **Exec §0 closure over-includes `repunit_three`** (:76; only
   use :148 in excluded `repunit_eq_of_rawSol`). Copying it adds
   dead code with non-binding mutations — the exact failure exec's
   own friction footer warns against. §2 table above excludes it;
   copied count 16, not 17.
3. **Import candidate list incomplete:** exec A.2 omits
   `Mathlib.Algebra.BigOperators.Group.Finset.Basic` (glue :35).
   Likely transitive via target's existing `∑` use, but list it
   so an unknown-notation failure is pre-registered, not a surprise.
4. **Mem gate tension:** `reqFree=300Mi` (exec §2) vs agents.md
   1.3GiB-too-low anecdote; no measured peak RSS for the bridge
   check exists in any log. Gate FAILs at audit time anyway
   (261MiB available, swarm running). Main: quiesce, re-read,
   and do not launch on a marginal PASS.
5. **Invocation shape conflict:** exec `timeout 900 ~/.elan/bin/lean
   <file>` vs `h2_check.sh` `timeout 3600 lean -j1 -s65536` +
   self-built LEAN_PATH + overwriting `tee` + git calls. §4
   reconciles: exec's 900s cap and log names, script's `-j1
   -s65536`, verbatim LEAN_PATH, `test ! -e` guard. Running
   `h2_check.sh` as-is would silently overwrite a W1 log and
   raise the cap to 3600.
6. **Stale repunit instructions in older sheets:**
   `drafts/assembly_wiring_next.md` W1.1 says delete glue's local
   `repunit`; glue header :16–18 says replace with
   `Goormaghtigh.repunit`. Both superseded by exec (keep
   `private def repunit`; target deliberately does not import
   that module). Exec wins; older text should be marked
   superseded in the docs fold, not followed.
7. No other gaps: shas, anchors, field count, closure use-sites,
   olean freshness, log-name absence, and claim ceilings all
   verified as exec states. Import necessity (which of the six
   candidates are actually missing transitively) remains
   unmeasured by design — Check A protocol makes each addition
   evidence-driven.

## Friction footer

- Trouble: exec B.5's "use site" for `branchB_t_mem` does not
  exist and its body omega silently depends on the arg being
  deleted — an acceptance-grep-driven edit plan that never
  dry-ran the body. Rule: exec sheets deleting a hypothesis arg
  grep both call sites *and* in-body context uses (omega/linarith
  consume hypotheses invisibly); zero call sites + in-body use =
  insert a `have` from the discharge lemma, stated in the sheet.
- Trouble: closure list copied by line range (:62–141) instead of
  use-site graph, sweeping in dead `repunit_three`. Rule: closure
  tables are built from per-decl use-site greps (as §2), and any
  decl whose only uses lie inside excluded decls is excluded too.
- Trouble: three different invocation shapes for the same check
  (exec sheet, `h2_check.sh`, wiring log header) differing in cap,
  flags, LEAN_PATH source, and log-overwrite behaviour. Rule: one
  canonical check command lives in agents.md; sheets cite it and
  state only deltas (cap, log name), never restate a variant.
- Guessed: `by omega` proving `s.y % 12 = 8` from `h4`+`h18`
  inside `branchB_t_mem` (sound arithmetic, unrun); BigOperators
  import arriving transitively; 300Mi gate adequacy (no RSS data).
- Expected effect: main can launch W1 the moment the swarm
  quiesces and MemAvailable clears the gate, with B.5 pre-fixed,
  a 16-decl closure, and no log/cap accidents; Check B failure,
  if any, attributes to bodies-vs-deletions cleanly.
