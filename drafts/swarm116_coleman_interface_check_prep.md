# swarm116 — ColemanTrueAnnihilator interface check prep (UNCHECKED)

Date: 2026-12-21. Light read-only audit; this note is the only write.
No dispatch/git-write/Lean/GHA/CAS run by author. H2 OPEN,
`true_ann=0`, promotions=0; a PASS here checks an interface only and
discharges no curve, disk, row, or delta.

## 1. Artefact verified (sha)

- `drafts/ColemanTrueAnnihilator.lean`: 428 lines, 18273 bytes,
  sha256 `bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`
  (recomputed this slot; matches the truncated `bea56a38…5cf` quoted
  in `drafts/swarm116_coleman_fused_prep.md`).
- Worktree bytes = HEAD bytes (empty diff for this path; local HEAD
  `850d7101c2459149b9d47b394e498366632b617b`, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`). File is tracked
  (blob `284c68333a4da5d62159affb99b5df2ddca19a82`, landed
  `afe6554` 2026-12-21). No `.olean` beside it; header/footer say
  INTERFACE ONLY / UNCHECKED, and no check log for this target was
  found by repo grep — status remains UNCHECKED until §3 evidence.
- Shape inventory: **zero imports**, namespace
  `ColemanTrueAnnihilator` (:42–412), 5 structures
  (`SelmerRankBound` :60, `FormalLogInterface` :124,
  `JetPromotion` :172, `NewtonGate` :273,
  `TrueAnnihilatorPackage` :341), 1 inductive (`GateKind` :265,
  alpha0Unit/newtonPolygon only — no j0 constructor), 2 defs
  (`annDimLower`, `tailHorizon`), 11 theorems (incl.
  `package_at_most_e_zeros` :371, `package_true_jet` :392).
  Package carries 13 Nat params + `gateKind` + `coeffVal` + 15
  abstract Prop params + internal `same_row : Prop` field.
  Grep clean: no `sorry`/`admit`/`axiom`/`native_decide`/#-commands.

## 2. Predicted failure — decide before spending the slot

`gate_dominance` (:313) uses `rcases … with h | h`. `rcases` is a
Mathlib tactic, and this file has **zero imports** (companion
`theory_c2_disk.lean`, which also uses `rcases`, does import
Mathlib). Prediction: as-is dispatch fails EXIT:1, unknown tactic
at :313, before any interface content is checked. Secondary risk:
core `Nat.mul_le_mul_left` argument shape at :258 (signature has
drifted across Lean versions); `omega` (:96 etc.) is Lean core and
not a risk.

Main picks one, recorded before dispatch:

- (a) **Pre-fix (recommended, zero-import preserved):** replace
  :313–316 with core `cases Nat.le_or_lt m (tailHorizon p V) with
  | inl h => exact c2.checked m hm h | inr h => exact
  c2.tail_beats m h`. Any byte change = new sha256; recompute and
  quote the new sha everywhere `bea56a38…` now appears (fused prep
  §0/§2) before dispatch — the old sha's check, if any, is void.
- (b) Add minimal `import Mathlib.Tactic.RCases` (never wholesale
  `import Mathlib`); same new-sha rule; slot then also pays Mathlib
  import load, still inside caps below.
- (c) Dispatch as-is to confirm the failure on record. Costs one
  slot to learn what reading already predicts; only if main wants
  the EXIT:1 artefact for the ledger.

## 3. Exact slot command + caps (main dispatches; not run here)

Precondition: the exact bytes to be checked are committed **and
pushed** on the R1.H2 ref (workflow guard refuses a target absent
on the ref, EXIT:2; wrong-ref runs are vacuous). Verify pushed
state main-side; this audit did not query GitHub.

```
gh workflow run heavy-slot.yml --repo JasonSandoz/goormaghtigh-lean \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/ColemanTrueAnnihilator.lean \
  -f inner_timeout_seconds=600 \
  -f timeout_minutes=30 \
  -f oai=false
```

(`args`/`env` omitted = workflow defaults `""`; lean mode ignores
them.) Workflow runs `/usr/bin/time -v timeout 600 lean -j1
-s65536 drafts/ColemanTrueAnnihilator.lean` with LEAN_PATH over the
Mathlib pin (Lean v4.34.1, Mathlib `d13f23b7…`), concurrency group
`heavy-slot-lean-drafts/ColemanTrueAnnihilator.lean` (parallel-safe
vs other targets; queues behind any identical kind+target run).

Caps, honestly labelled: **no Coleman-interface cap is
pre-registered** in the Coleman sheets (swarm116 fused prep §6).
600s inner / 30min job is the phi-assembly/enlarged-axioms
precedent, proposed for main to adopt explicitly at dispatch, not
a frozen cap. 600s is generous for a 428-line zero-import file;
`timeout_minutes=30` mostly covers elan + Mathlib clone/cache
install, which the workflow performs for `kind=lean` even though
this target imports nothing. Inner timeout is the cap;
`timeout_minutes` is headroom only, never a cap extension.
EXIT:124 = cap expiry: record + reprice, no silent raise/retry of
identical shape. EXIT:1 = fix-or-STOP at this shape (see §2).

## 4. Evidence required to flip UNCHECKED → CHECKED

From the run's `heavy-slot-log` artefact, `slot.log` must show:
`kind: lean`, `target: drafts/ColemanTrueAnnihilator.lean`,
`head: <sha>`, Lean 4.34.1 version line, `elapsed_seconds: <n>`,
`EXIT:0`, and `/usr/bin/time -v` peak RSS. Binding step (the
workflow does **not** hash the target): main verifies the logged
head's blob is the checked artefact —
`git show <head>:drafts/ColemanTrueAnnihilator.lean | sha256sum`
must equal the sha quoted at dispatch (`bea56a38…5cf` as-is, or
the post-fix sha under §2a/b). Head/sha mismatch = run checks
some other bytes; verdict void.

RESULT gap, named: a Lean target emits no RESULT line, so
`slot.log` will carry EXIT but no RESULT. Per standing rule
(missing RESULT = unverified), main's integration entry must
supply the RESULT line citing run id + slot.log path + head +
target sha256 + EXIT:0 + elapsed/RSS; EXIT:0 quoted alone does
not flip the status. On PASS, update the file header/footer
UNCHECKED → checked-at-sha in the same turn (that edit itself
changes bytes: record checked sha first, header edit re-owes only
if main's rule requires byte-identical checked artefact — decide
and state; safer: annotate status in STATUS/OBLIGATIONS and leave
checked bytes untouched).

Ceiling on PASS, whole: interface typechecks at that sha. It
instantiates nothing, discharges no Prop field, moves
`true_ann`/`delta_paid`/promotions by 0, and does not substitute
for the fused t8 Check B slot (separate target, separate EXIT).
Axiom gate is a separate scratch step if main wants it
(`#print axioms` on the 11 theorems; expect none/propext-only —
any `sorryAx` = STOP, though grep says none is present).

RESULT swarm116_coleman_interface_check_prep target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf head_local=850d7101c2459149b9d47b394e498366632b617b worktree_eq_head=1 imports=0 structures=5 theorems=11 sorry_axiom_grep=clean status=UNCHECKED predicted_fail=rcases_Mathlib_tactic_zero_imports_line313 fix_options=core_cases|import_Mathlib.Tactic.RCases|dispatch_as_is slot=gh_workflow_run_heavy-slot_ref_R1.H2_kind_lean_oai_false caps_proposed_not_frozen=inner600_job30 evidence=slot.log_EXIT0+head_blob_sha256_match+main_RESULT_line true_ann=0 promotions=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the interface's only Mathlib dependency is invisible —
  zero imports reads as "core-only, trivially checkable", but
  `rcases` at :313 silently assumes Mathlib, so the first slot
  spent on this file would likely buy a tactic-not-found EXIT:1
  that says nothing about the interface. Rule: any zero-import
  Lean artefact gets a tactic-provenance grep (`rcases`/`rintro`/
  `obtain`/`norm_num` = Mathlib) in its check-prep sheet before
  dispatch; measure = prep sheet names each non-core tactic or
  states grep-clean.
- Trouble: `slot.log` binds head+target+EXIT but never hashes the
  target, and Lean targets emit no RESULT, so the two standing
  evidence rules (RESULT+EXIT, sha-bound artefact) both fail by
  default on exactly the cheapest checks. Rule: lean-slot
  acceptance always includes the `git show <head>:<target> |
  sha256sum` binding line and a main-supplied RESULT citing run
  id; measure = integration entry carries both, or status stays
  UNCHECKED.
- Guessed: caps 600/30 (precedent, flagged not frozen); that
  `rcases` is absent from Lean 4.34.1 core (Mathlib provenance,
  not run-verified — no Lean run this slot per brief); pushed
  state of HEAD (not queried). Measured/read: file bytes/sha/
  decl inventory/greps, HEAD blob equality, workflow inputs and
  lean command line, fused-prep sha quote. Not verified: actual
  compilation, axiom list, GitHub-side ref state.
