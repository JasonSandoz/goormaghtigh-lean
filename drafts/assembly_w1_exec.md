# Assembly W1 exec — glue integration, fields 10 → 8, ht6 arg deleted

H2 swarm53 9/10, 2026-12-20. Author: **no Lean, no git, no CAS,
no commit/push/submit**; this file is the only file created.
Authority: `drafts/assembly_wiring_next.md` §2 W1 + §3 protocol.
Main agent executes every check below, serialized, one Lean at a
time, swarm/heavy CAS quiesced. Nothing committed, pushed, or
submitted without Jason approval. This sheet authorises no run by
itself; it pins the exact slot so main can run it without
re-deriving anchors.

**Amended swarm59 8/10, 2026-12-20** per
`drafts/w1_preflight_audit.md` (swarm58 7/10) §5.1–§5.4:
Check B.5 `branchB_t_mem` fix (no call site; in-body `have`),
`repunit_three` excluded from the copy closure, BigOperators
import candidate added, memory-gate status noted (§2). Pins
re-verified at amendment: target/glue sha256 exactly as §0.
**Do not launch yet: memGate=FAIL** (see §2).

## 0. State re-verified this draft (grep/read/sha, not memory)

- Target: `h2_spectral_bridge_full.lean`, 3379 lines, sha256
  `72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`
  at draft time. **Re-pin at preflight; drift = STOP and re-grep
  anchors, never absorb silently.**
- Source: `h2_bridge_glue.lean`, 311 lines, sha256
  `0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b`
  at draft time, check EXIT:0 6s
  (`drafts/check_20261219_h2_bridge_glue.log`). Its header still
  says "DRAFT, UNCHECKED" with pre-landing line refs — stale,
  log wins (friction rule, assembly sheet).
- Bridge wiring check on record EXIT:0, 84s
  (`drafts/check_20261219_bridge_wiring.log`); dispatch already
  discharges t=20/21/22 in-file. Never restate `curve_A` to ≤21.
- Anchors in target (re-grep before editing, lines will drift):
  `RawSol` :3012, `pronic19` :3026, `BridgeInputs` :3037 (exactly
  10 fields), `prime_factor` field :3070,
  `exists_prime_two_mod_three` field :3075, `not_mod12_four`
  :3150 (uses `H.exists_prime_two_mod_three` :3155,
  `H.prime_factor` :3158 — its only uses of `H`),
  `branchB_t_mem` :3278 (takes `(ht6 : s.t % 6 = 1)` :3281),
  `no_rawSol` :3309 (takes
  `(ht6 : s.y % 12 = 8 → s.t % 6 = 1)` :3310, uses :3351/:3356),
  `conclusion_of_no_rawSol` :3368 (same ht6 arg :3369).
  No other `.lean` file references `no_rawSol`,
  `conclusion_of_no_rawSol`, `branchB_t_mem`, or `BridgeInputs`
  (grep-verified; `h2_assembly_restatement.lean` mentions are
  comments only). Signature changes are therefore file-local.
- Glue declarations (namespace `BridgeGlueDraft`): local
  `repunit` :47, copied `RawSol` :50, helpers :62–141
  (`repunit_succ/add/two_mul/double/mod_of_one`,
  `geom_identity`, `not_nine_dvd`, `eq_repunit_of_mul`,
  `eq_repunit_of_rawSol`), `prime_dvd_x2x1` :155,
  `prime_factor_of_rawSol` :192, `dvd_x2x1_mod_three` :196,
  `exists_prime_two_mod_three` :224, `ht6_and_y36_of_rawSol`
  :253, `ht6_of_rawSol` :303, `y36_of_rawSol` :307.
  Dependency closure for W1 (use-site table:
  `drafts/w1_preflight_audit.md` §2): **16 declarations copied**
  (1 def + 15 lemmas/theorems, exactly 3 public), **5 excluded**:
  glue `RawSol`, `repunit_three` (:76; only use :148, inside
  excluded `repunit_eq_of_rawSol` — dead in closure, amended
  swarm59; this sheet originally over-included it),
  `mul_of_eq_repunit`, `repunit_eq_of_rawSol`, `y36_of_rawSol`
  (unused by the three discharge lemmas — do not copy them;
  smaller copied surface, no dead-code mutation ambiguity).
  Note `eq_repunit_of_mul` / `eq_repunit_of_rawSol` **are** in
  the closure despite the similar excluded names.
  `dvd_x2x1_mod_three` is required (ht6 proof), not optional.

## 1. Exact edit plan (one variable per serialized check)

### Check A — copy bodies in, fields untouched

1. Insert into `h2_spectral_bridge_full.lean`, inside
   `namespace GoormaghtighH2Spectral`, immediately after
   `pronic19` and before `BridgeInputs` (so `not_mod12_four`
   and dispatch see the lemmas; `RawSol` already defined):
   - `private def repunit` + the helper closure above, bodies
     copied verbatim from glue, adapted only as: delete glue's
     local `RawSol` (use target's, field-identical), keep
     `repunit` as the Finset sum (do **not** import
     `h2_bridge_glue` — duplicate-structure defeq trap and
     circularity once fields are deleted; do not replace with
     `Goormaghtigh.repunit`, which this file deliberately does
     not import).
   - Public (non-private) exactly:
     `prime_factor_of_rawSol`, `exists_prime_two_mod_three`,
     `ht6_of_rawSol`, with statements identical to the field /
     ht6 shapes they discharge:
     `prime_factor_of_rawSol (s) (p) (hp) (h) : p = 3 ∨ p % 3 = 1`;
     `exists_prime_two_mod_three (n) (hn : 1 < n) (h3 : n % 3 = 2)
     : ∃ p, p.Prime ∧ p ∣ n ∧ p % 3 = 2`;
     `ht6_of_rawSol (s) (h8 : s.y % 12 = 8) : s.t % 6 = 1`.
     All helpers `private` (incl. `ht6_and_y36_of_rawSol`).
   - Provenance comment on the block: copied from
     `h2_bridge_glue.lean` at pinned sha, R3 origin lines as in
     glue header; no "DRAFT, UNCHECKED" text carried over.
2. Imports: add **only** what Check A proves missing, one per
   re-check, from glue's import list. Expected candidates
   (six; target already has IntervalCases/NormNum/
   Factorization.Basic and ∑ notation):
   `Mathlib.Algebra.BigOperators.Group.Finset.Basic` (glue :35;
   omitted from this sheet originally, added swarm59 per
   preflight audit §5.3 — likely already transitive via the
   target's existing `∑` use, but listed so an
   unknown-notation failure is pre-registered, not a surprise),
   `Mathlib.Data.Nat.Factorization.Induction`
   (`Nat.recOnMul`), `Mathlib.Data.ZMod.Basic`,
   `Mathlib.FieldTheory.Finite.Basic`
   (`ZMod.pow_card_sub_one_eq_one`), `Mathlib.Tactic.NormNum.Prime`,
   `Mathlib.Tactic.Ring`. Never wholesale Mathlib. Record each
   added import in the log header; an import added without a
   preceding unknown-identifier failure is a protocol defect.
3. Check A green (EXIT:0) with fields still present is the
   gate for Check B. If a body breaks on the real `RawSol`:
   fix in place, one lemma per check; **never re-add or keep a
   field to make it pass**, never weaken a lemma statement to
   match a broken proof (statement shapes above are frozen).

### Check B — delete fields + ht6 args, same landing

Only after Check A EXIT:0, in one edit + one check:

1. Delete `prime_factor` and `exists_prime_two_mod_three`
   fields (with their doc comments) from `BridgeInputs`.
   Field count 10 → 8. Remaining fields, verbatim:
   `hg`, `closed_small_assembly`, `pronic_large_t`,
   `closed_mod4`, `closed_small_t`, `curve_A`, `curve_B`,
   `curve_B_small`.
2. `not_mod12_four`: drop the `(H : BridgeInputs)` argument
   (its only `H` uses were the two deleted fields); replace
   `H.exists_prime_two_mod_three` → `exists_prime_two_mod_three`,
   `H.prime_factor` → `prime_factor_of_rawSol`; update the one
   call site in `no_rawSol` (`not_mod12_four s`).
3. `no_rawSol`: delete the ht6 argument; replace
   `have ht6' := ht6 h8` with `have ht6' := ht6_of_rawSol s h8`
   and the `curve_B_small` site `(ht6 h8)` with
   `(ht6_of_rawSol s h8)`. Update the §5 dispatch comment:
   ht6 now comes from `ht6_of_rawSol`, not leaf H2 — delete the
   "NOT from RawSol alone" rationale, do not leave it stale.
4. `conclusion_of_no_rawSol`: delete ht6 argument,
   `(no_rawSol H s).elim`.
5. `branchB_t_mem` (**corrected swarm59 per preflight audit
   §5.1 — original text was wrong**): it has **no call site**
   in the target (definition :3279 only, grep-verified), so
   there is no use site to supply an argument at; and its
   body `exact ⟨by omega, by omega⟩` (:3291) consumes the
   `ht6` arg from context invisibly, so deleting the arg
   alone breaks the final `omega`. Correct edit: delete the
   `(ht6 : s.t % 6 = 1)` argument and insert inside the body,
   before the final `exact`:
   `have ht6' := ht6_of_rawSol s (by omega)`.
   The inner `by omega` must prove `s.y % 12 = 8` from
   `h4 : 4 ∣ s.y` + `h18 : s.y % 18 = 2` in context
   (arithmetically sound, y ≡ 20 mod 36, but unmeasured until
   Check B). Keep its `(H : BridgeInputs)` argument — the
   body uses `H.hg`; only `not_mod12_four` drops `H` (B.2).
   (Extension of assembly-sheet W1, same lemma, recorded here
   so the `(ht6 :` zero-hit acceptance below is honest rather
   than scoped around a surviving arg.)
6. Acceptance greps, recorded in log: field count 8 (list the
   names); `H.prime_factor`, `H.exists_prime_two_mod_three`,
   `(ht6 :` each **zero hits** in target; `sorry`, `axiom `,
   `native_decide` zero hits outside comments. Check B EXIT:0
   is the landing; docs fold same turn, never before.

### Check C — axioms scratch

Scratch file = target bytes + appended (after final `end`):
`#print axioms` for
`GoormaghtighH2Spectral.prime_factor_of_rawSol`,
`.exists_prime_two_mod_three`, `.ht6_of_rawSol`,
`.not_mod12_four`, `.no_rawSol`, `.conclusion_of_no_rawSol`.
Expect each ⊆ {propext, Classical.choice, Quot.sound};
`sorryAx` / `Lean.ofReduceBool` anywhere = FAIL, stop.
Summary line in log:
`AXIOMS total=6 standard_subset=6 other=0` (or the true count).
Scratch never lands in the repo file; target's existing
`#print axioms` block (:2931, first namespace section) is
untouched by W1 and remains LTS-strip hygiene for W8.

### Check D — mutations, pre-registered with binding labels

Each mutation applied to a scratch copy of the Check-B target,
one at a time, expect `MUT_EXIT:1`; quote per-mutation with its
binding label, never bare "mutations EXIT:1":

1. `prime_factor_of_rawSol` conclusion `p % 3 = 1` → `p % 3 = 2`
   — expect MUT_EXIT:1, binding=`prime_factor_of_rawSol`
   (proof `prime_dvd_x2x1` no longer matches; also breaks
   `not_mod12_four` omega).
2. `exists_prime_two_mod_three` conclusion `p % 3 = 2` →
   `p % 3 = 1` — expect MUT_EXIT:1,
   binding=`exists_prime_two_mod_three`.
3. `ht6_of_rawSol` conclusion `s.t % 6 = 1` → `s.t % 6 = 2`
   — expect MUT_EXIT:1, binding=`ht6_of_rawSol`
   (`ht6_and_y36_of_rawSol` projection mismatch).
4. Field-resurrection control: re-add `prime_factor` field to
   `BridgeInputs` in scratch — this **compiles** (expected
   MUT_EXIT:0, non-binding by design); it is caught by the
   Check-B field-count grep, not by Lean. Record it as
   `binding=field-count-grep (non-Lean)` so nobody later quotes
   it as a Lean mutation failure or, worse, drops the grep.

Any of mutations 1–3 returning MUT_EXIT:0 = the corresponding
lemma is not load-bearing as wired; stop, do not land docs.

## 2. Serialized Lean protocol (main only, every check)

- Preflight, logged: sha256 of target + glue (drift vs §0 =
  STOP), field-count grep before/after, `lean_path` =
  `~/.elan/bin/lean` exact path echoed (bare `lean` is not on
  PATH — known EXIT:127 trap), MemAvailable with computed
  verdict `reqFree=300Mi memGate=PASS|FAIL` (defer below gate,
  never lower it to fit), swarm/heavy CAS quiesced confirmed.
  **Gate status: FAIL, do not launch.** Preflight audit
  (2026-12-20T15:38Z, swarm running) read MemAvailable
  339MiB, then 261MiB minutes later; at this swarm59
  amendment it read 183MiB. Launch only after quiesce and a
  fresh reading in the START header of every check. Tension
  on record (audit §5.4): 300Mi is this sheet's pinned gate,
  not a measured peak RSS (the 84s wiring log records no RSS;
  its MemAvailable was 2.7Gi), and sits well under the
  agents.md anecdote that ~1.3GiB available was already too
  low (2026-12-19) — treat a bare 300Mi PASS under residual
  swarm load as a defer, not a launch.
- `LEAN_PATH` exactly as in
  `drafts/check_20261219_bridge_wiring.log` header (repo :
  oai-lean : mathlib4 build lib : packages…), copied verbatim
  into each log header; olean prebuilds for
  `h2_t20_t21_finite` / `h2_t22_y4096_ext` sha-pinned in header
  (W1 does not rebuild them; if an olean is missing/stale, that
  is a separate pre-slot, not absorbed into W1).
- Invocation shape per check:
  `timeout 900 ~/.elan/bin/lean h2_spectral_bridge_full.lean`
  (84s baseline; cap expiry = record + reprice, never silent
  raise, never a pass). Log names (never overwrite;
  `test ! -e` guard each):
  `drafts/check_20261220_assembly_w1_glue.log` (A),
  `drafts/check_20261220_assembly_w1_fields.log` (B),
  `drafts/check_20261220_assembly_w1_axioms.log` (C),
  `drafts/check_20261220_assembly_w1_mutations.log` (D).
  Each log: START, command, sha256 in/out, lean_path,
  LEAN_PATH, reqFree/memGate, mutations_pre_registered line
  (Check B/D), elapsed, EXIT matching process exit.
  Missing EXIT line = failure even if output looks green.
- One variable per check: A (bodies) → B (deletions) → C
  (axioms) → D (mutations). Do not combine A+B to save a check;
  a combined failure cannot attribute body-vs-deletion.
- Docs fold same turn as Check B EXIT:0 (STATUS / plan /
  README / OBLIGATIONS / agents.md + assembly sheet §1 table
  updated in place: fields 10→8, ht6 discharged): mark
  `h2_bridge_glue.lean` superseded in docs, **do not delete the
  file** without Jason approval. No docs claim before EXIT:0.

## 3. Claim ceilings (quote whole or not at all)

- Landed W1 quotable form: "BridgeInputs 10 → 8 fields
  (`prime_factor`, `exists_prime_two_mod_three` discharged by
  copied glue lemmas) and the `ht6` argument deleted from
  `no_rawSol`/`conclusion_of_no_rawSol`/`branchB_t_mem`
  (`ht6_of_rawSol`), bridge EXIT:0 + axioms standard-subset +
  mutations 1–3 binding MUT_EXIT:1" — with log names.
- W1 closes **no curve, no branch, not H2**; remaining 8 fields
  are all still labelled obligations (`hg` upstream,
  `closed_small_assembly`/`pronic_large_t`/`closed_mod4`/
  `closed_small_t` W2–W5, `curve_A`/`curve_B`/`curve_B_small`
  theory-gated W6/W7). Finite-layer/cond2 landings discharge
  no field by themselves; W1 discharges no cond2/Coleman gate.
- No estimate bump from wiring alone. "Field discharged" only
  for the two named fields + ht6, only after Check B EXIT:0.
  Banned: "assembly closed", "H2 modulo 8 fields" without the
  field list, any LTS-submittable claim from W1.
- Next after W1 is W2 (`closed_mod4`, fields 8 → 7) per
  assembly sheet — not staffed by this sheet.

## Friction footer

- Trouble: assembly sheet W1 acceptance grep `(ht6 :` zero hits
  was unachievable as written — `branchB_t_mem` carries its own
  ht6 arg the sheet's field table lists only under `no_rawSol`.
  Rule: acceptance greps are dry-run against the current file
  when the exec sheet is written; every surviving hit is either
  in the edit plan (here: §1 Check B.5) or the grep is rescoped
  in writing — never discovered at landing.
- Trouble: glue file contains declarations W1 does not
  need (`repunit_three`, `mul_of_eq_repunit`,
  `repunit_eq_of_rawSol`, `y36_of_rawSol`, plus its local
  `RawSol`); copying the whole file body would import
  dead code whose mutations are non-binding and invite bare
  "mutations pass" overclaims. Rule: copy the dependency
  closure of the discharge lemmas, named explicitly; unused
  glue stays in the superseded file.
- Trouble: target sha/line anchors drift between swarm sheets
  (bridge was re-checked 2026-12-20 after the assembly sheet).
  Rule: exec sheets pin sha + symbol anchors, main re-pins at
  preflight, drift = STOP + re-grep, not silent absorption.
- Guessed: import candidates in Check A.2 (which of the six
  are actually missing transitively is unmeasured — protocol
  makes each addition evidence-driven); `branchB_t_mem` ht6
  removal folded into W1 rather than deferred (same lemma,
  zero-hit honesty); timeout 900s from 84s baseline.
- Expected effect: W1 runs as four attributed serialized
  checks with pre-registered binding mutations, fields 10 → 8
  becomes a greppable fact, and no later sheet re-derives which
  glue bodies or ht6 sites were in scope.
- Trouble (swarm59 amendment, from preflight audit §5.1):
  Check B.5 as originally written supplied the discharge at
  a `branchB_t_mem` "use site" that does not exist, and
  missed that its body `omega` consumes the deleted `ht6`
  arg from context — the acceptance-grep dry-run above
  checked the signature, not the body. Rule: exec sheets
  deleting a hypothesis arg grep both call sites *and*
  in-body context uses (`omega`/`linarith` consume
  hypotheses invisibly); zero call sites + in-body use =
  insert a `have` from the discharge lemma, stated in the
  sheet (now B.5).
- Trouble (swarm59 amendment, audit §5.2/§5.3): closure was
  built by line range (:62–141), sweeping dead
  `repunit_three` in, and the import candidate list dropped
  glue's BigOperators import. Rule: closure tables are built
  from per-decl use-site greps (a decl whose only uses lie
  inside excluded decls is excluded too), and import
  candidates are diffed mechanically against the source
  file's import list, not recalled.
- Trouble (swarm59 amendment, audit §5.4): memGate=FAIL at
  audit (339→261MiB) and again at amendment (183MiB), and
  the 300Mi gate itself is pinned, not RSS-measured, under
  a 1.3GiB-too-low anecdote. Rule: gate readings are quoted
  with timestamps in the sheet until launch, and a marginal
  PASS under residual swarm load defers — the gate is never
  lowered or read around to fit a launch slot.
- Guessed (amendment): inner `by omega` proving
  `s.y % 12 = 8` from `h4`+`h18` inside `branchB_t_mem`
  (sound arithmetic, unrun until Check B); BigOperators
  import arriving transitively; 300Mi gate adequacy (no RSS
  data).
- Expected effect (amendment): main launches W1 only once
  the swarm quiesces and MemAvailable clears the gate, with
  B.5 pre-fixed, a 16-decl closure, and six pre-registered
  import candidates; a Check B failure, if any, attributes
  to bodies-vs-deletions, not to a phantom use site.
