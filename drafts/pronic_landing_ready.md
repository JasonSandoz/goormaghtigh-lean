# Pronic BHV `Q ≠ 0` repair — landing-ready, post-bridge (swarm7 7/10)

Date: 2026-12-19 ~23:25 PST. Spec only: no Lean, no git, no heavy
CAS by author; only this file edited; nothing committed. All
anchors/counts below grep/read-verified live this session.
Supersedes the apply-order parts of `drafts/pronic_bhv_repair_ready.md`,
`drafts/pronic_apply_review.md`, and `drafts/assembly_landing_order.md`
Step 3 where they conflict (one guard count there is wrong, §1);
the defect analysis there stands: `BHVOddLehmerHyp` is false as
quantified at `(R,Q,ℓ) = (-1,0,15)`, BHV Thm 1.4 needs `Q ≠ 0`.

Claim discipline (unchanged): the pronic route does **not** consume
BHV before or after repair. Sequence kill is unconditional
(`h2_pronic_universal_non_wieferich`, `h2_pronic_universal.lean:391`;
QuadElt `:474`). This landing makes the labelled hypothesis left
standing true; it does not advance `pronic_large_t` (m=1
solution→sequence bridge still owed) and must not displace
critical-path checks. Slot in a serialized-check gap only.

## 0. Post-bridge state (why this sheet differs from Step 3)

Bridge wiring has landed in the working tree (uncommitted):
`drafts/check_20261219_bridge_wiring.log` = `EXIT:0`,
`elapsed_seconds: 84`, file `h2_spectral_bridge_full.lean`
(3379 lines). Live anchors there:

- `def pronic19` `:3026-3028` (canonical copy now in bridge).
- `pronic_large_t` field `:3056-3057`, doc `:3049-3055` correctly
  says NOT BHV / false as quantified / never "closed modulo BHV".
- Sole dispatch use `H.pronic_large_t` `:3314` (in `no_rawSol` `:3309`).

Consequences for this landing:

1. No bridge *code* edit is needed or permitted here. But bridge doc
   `:3052-3054` ("false as quantified (Q=0 counterexample); never
   wire it unrepaired") becomes stale the moment the repair checks
   green — Phase 2 (§4) rewrites it, gated on Phase 1 green, and
   that comment edit invalidates the bridge-wiring log for the exact
   file, so the bridge must be rechecked (§5, command 3).
2. `h2_assembly_restatement.lean` is now a superseded draft (its
   shapes landed in the bridge) and still carries the stale labels
   Step 3 deferred to "the bridge task": `:4` "(BHV-labelled)",
   `:46-49` "LABELLED, BHV-conditional", `:113` "pronic_large_t
   (BHV)". Phase 2 fixes them exactly (§4); editing it invalidates
   `drafts/check_20261219_assembly_restatement.log` (EXIT:0, 4s),
   hence command 4 in §5. Alternative main may choose instead:
   delete/retire the file as superseded — but do not leave the stale
   labels standing either way.
3. Consumer census re-verified across `*.lean` (excluding `_check`
   copies): `BHVOddLehmerHyp` occurs only in
   `h2_pronic_complete_bhv.lean` (5 hits: `:29,208,217,219,247`),
   bridge doc `:3052` (1 hit, comment only), and nowhere else.
   No external Lean consumer; sole call site per BHV file (§2).

## 1. Pre-apply guards (run first; abort on mismatch = drift)

```bash
cd ~/workspace/goormaghtigh-lean
grep -c 'Q ≠ 0'      h2_pronic_complete_bhv.lean        # expect 0
grep -c 'Q ≠ 0'      h2_pronic_complete_bhv_check.lean  # expect 0
grep -c 'pow_ne_zero' h2_pronic_complete_bhv.lean       # expect 0
grep -c 'pow_ne_zero' h2_pronic_complete_bhv_check.lean # expect 42
grep -c 'BHVOddLehmerHyp' h2_pronic_complete_bhv.lean h2_pronic_complete_bhv_check.lean
                                                        # expect 5 and 5
grep -n 'odd_ne_pm_one M' h2_pronic_complete_bhv.lean h2_pronic_complete_bhv_check.lean
                                                        # expect :231 and :5638 only
```

Correction to prior sheets: "post-patch `grep -c pow_ne_zero` = 1
per file" is **wrong for the check copy** — it already contains 42
uses in the concatenated dependencies. Correct post-patch counts:
source `pow_ne_zero` 0→1, check copy 42→43; `Q ≠ 0` 0→3 in each
(2 docstring + 1 structure). A guard expecting 1 in the check copy
would false-abort a correct patch.

## 2. Phase 1 — exact edits (4 hunks, 2 files; apply bottom-up per file)

Apply the call-site hunk before the structure hunk in each file so
the structure anchors do not shift. Net +4 lines per file
(docstring +2, structure +1, call site +1): source 271→275 lines,
`#print axioms` `:262-269`→`:266-273`; check copy 5678→5682,
`#print axioms` `:5669-5676`→`:5673-5680`. Imports unchanged
(source `:1-8`, incl. `import h2_pronic_universal` at `:8`; check
copy imports `:1-18` are broader — see §5 caveat). No new import.

### Hunk B1 — source call site, `h2_pronic_complete_bhv.lean:231-232`

Current (`hy2 : 2 ≤ y` in scope from `:226`):

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Replace with (inserted argument second, after coprimality,
matching Hunk A order; `Q = y^2`, `y ≥ 2` so `Q ≥ 4 ≠ 0`):

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

### Hunk A1 — source docstring + structure, `h2_pronic_complete_bhv.lean:205-214`

Replace those 10 lines with:

```lean
/-- Explicitly labelled hypothesis for **Bilu–Hanrot–Voutier (2001, Theorem 1.4)** on odd-index
    Lehmer sequences: every coprime, negative-discriminant, non-degenerate Lehmer pair `(R, Q)`
    with `Q ≠ 0` satisfies `|L_{2ℓ+1}(√R, Q)| > 1` (i.e. `L_{2ℓ+1} ≠ ±1`) for every `ℓ ≥ 15`
    (`2ℓ + 1 ≥ 31`). The `Q ≠ 0` hypothesis is essential: without it the statement is false at
    `(R, Q, ℓ) = (-1, 0, 15)`, where `lehmerOddSeq (-1) 0 15 = -1`. -/
structure BHVOddLehmerHyp : Prop where
  odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
    IsCoprime R Q →
    Q ≠ 0 →
    R - 4 * Q < 0 →
    (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
    15 ≤ ℓ →
    lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

Field/structure names unchanged; no consumer statement changes.
`pronic_lehmer_coprime/disc_neg/nondeg` (`:68/:75/:82`),
`h2_pronic_le_14_unconditional` (`:181`), QuadElt form (`:247`,
delegates `:260`) untouched.

### Hunks B2/A2 — check copy, same text verbatim

`h2_pronic_complete_bhv_check.lean`: call site `:5638-5639`
(inside `h2_pronic_complete_all_k` `:5626`, `hy2` from `:5633`),
then docstring + structure `:5612-5621`. Identical replacement
blocks as B1/A1. Regenerating the concatenation from patched
source is preferred if reproducible; if hand-patched, say so in
the new log header. Patching source only leaves the false
hypothesis in a file named "check" — the easiest way to botch this.

### Pre-check sanity (before spending the serialized slot)

Post-patch counts per §1 (source `Q ≠ 0`=3, `pow_ne_zero`=1;
check copy `Q ≠ 0`=3, `pow_ne_zero`=43); eyeball both call sites
for argument order (greps catch counts, not order — inserting
elsewhere elaborates against wrong hypothesis types); diff adds
no `sorry`/`admit`/`axiom`/`native_decide` tokens (`#print axioms`
lines are pre-existing and stay out of any submission file).

Pre-registered fallback if `pow_ne_zero` fails to elaborate in the
**source** closure (unverified by author, no Lean): replace
`(pow_ne_zero 2 (by omega : y ≠ 0))` with
`(by intro h; exact absurd (pow_eq_zero h) (by omega : y ≠ 0))`
in both files; if that name also fails, stop and report — at most
one targeted module import may be added (minimal-imports rule),
named in the log. Note the check copy's broader imports make it
likelier to pass there than in source; a green check copy does
not retire this fallback.

## 3. What Phase 1 green proves / does not prove

Proves: the strengthened, now-true labelled hypothesis is the one
consumed by `h2_pronic_complete_all_k` /
`h2_pronic_quadElt_complete_all_k`, `Q = y^2 ≠ 0` discharged at
the sole call site, standard axioms only; `ℓ ≤ 14` unconditional
part untouched. Does not prove BHV (still labelled published,
OPEN-PUBLISHED, OBLIGATIONS row 24, never instantiated), does not
advance `pronic_large_t` or the bridge, and does not make old
logs citeable for the new statement (pre-repair logs 1–3 contain
`sorryAx`, never cite; `h2_pronic_complete_bhv_check4.log` is
superseded by the §5 command-1 log).

## 4. Phase 2 — stale-label sweep (only after Phase 1 green; comment-only)

Do not apply any of these before Phase 1 checks green: until then
the current wording is the true one. All replacements are
comment/docstring-only, zero code change, same line counts.

### 4a. Bridge doc, `h2_spectral_bridge_full.lean:3049-3055`

Replace:

```lean
  /-- LABELLED: pronic base at `t ≥ 2521` impossible. Discharge
  route: m=1 pronic bridge (solution → `pronicSeq = ±1`, owed)
  + checked unconditional non-Wieferich sequence kill
  (`h2_pronic_universal.lean`). NOT BHV: `BHVOddLehmerHyp` is
  false as quantified (Q=0 counterexample); never wire it
  unrepaired, never write "closed modulo BHV". OBLIGATIONS row
  required; never absorb silently. -/
```

with:

```lean
  /-- LABELLED: pronic base at `t ≥ 2521` impossible. Discharge
  route: m=1 pronic bridge (solution → `pronicSeq = ±1`, owed)
  + checked unconditional non-Wieferich sequence kill
  (`h2_pronic_universal.lean`). NOT BHV: `BHVOddLehmerHyp`
  (Q ≠ 0 repaired, labelled published, not wired here) is not
  consumed by this route; never write "closed modulo BHV".
  OBLIGATIONS row required; never absorb silently. -/
```

### 4b. Assembly restatement (superseded draft; or retire file instead)

- `:4`: `pronic_large_t (BHV-labelled)` →
  `pronic_large_t (labelled, NOT BHV)`.
- `:46-49` replace with:

```lean
  /-- LABELLED, NOT BHV (discharge: m=1 pronic bridge + checked
  unconditional non-Wieferich kill; BHVOddLehmerHyp Q ≠ 0
  repaired but not consumed): pronic base at large t impossible.
  Never absorb silently; OBLIGATIONS row required. -/
```

  (4 lines → 4 lines; the old "only conditionality entering the
  small-base region" claim is dropped — false post-bridge.)
- `:75`: `Bounded-t form needs no BHV:` →
  `Bounded-t form needs no pronic_large_t:` (BHV was never the
  input; the field is).
- `:113`: `new rows pronic_large_t (BHV), assembly,` →
  `new rows pronic_large_t (NOT BHV), assembly,`.

### 4c. Not edited here (flagged, separate owners)

`h2_closed_small_52.lean:21` "pronic/BHV or Eisenstein route
still owed" — same stale implication, but that file's check
evidence is not this landing's to invalidate; main decides
whether to fold it into a future recheck of that file.
Docs same turn Phase 1 lands: `OBLIGATIONS.md:52` row 24 (drop
"also blocks 19 pronic bases", state Q≠0-repaired + not consumed
by `pronic_large_t`, cite new log), `dead_end.md:8` resolution
note, `STATUS.md:56-57,282-298`, `plan.md:24-28,126,144,159`,
`README.md:134` wording — per ready sheet §6 / patch doc §5.
Nothing committed/pushed/submitted without Jason approval.

## 5. Check commands for main (serialized, one Lean at a time)

Pre-flight per `agents.md`: quiesce swarm, confirm no other
Lean/heavy CAS running. All four log names verified non-existent
this session. Run in order; stop at first red.

```bash
cd ~/workspace/goormaghtigh-lean
# 1. Phase 1, concatenated check copy (the citable BHV log):
./h2_check.sh h2_pronic_complete_bhv_check.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_qrepair.log; echo EXIT:$?
# 2. Phase 1, source file (needs h2_pronic_universal.olean, absent
#    live; build it under h2_check.sh's LEAN_PATH, then check):
export PATH="$HOME/.elan/bin:$PATH"
DEPS=$(ls -d "$HOME"/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd: -)
export LEAN_PATH="$HOME/workspace/goormaghtigh-lean:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$DEPS"
timeout 3600 lean -j1 -s65536 -R . -o h2_pronic_universal.olean h2_pronic_universal.lean; echo EXIT:$?
./h2_check.sh h2_pronic_complete_bhv.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_source.log; echo EXIT:$?
# 3. Phase 2a comment edit only, bridge recheck (supersedes
#    check_20261219_bridge_wiring.log for the exact file):
./h2_check.sh h2_spectral_bridge_full.lean \
  drafts/check_20261219_bridge_pronic_bhv_wording.log; echo EXIT:$?
# 4. Phase 2b comment edits only (skip if file retired instead):
./h2_check.sh h2_assembly_restatement.lean \
  drafts/check_20261219_assembly_restatement_bhv_wording.log; echo EXIT:$?
```

Acceptance: each `EXIT:0`. Command 1 log: `#print axioms` for
`h2_pronic_complete_all_k` and `h2_pronic_quadElt_complete_all_k`
only `[propext, Classical.choice, Quot.sound]`, no `sorryAx`.
Caveat that must be recorded wherever cited: command 1 elaborates
only the concatenated `_check` copy (imports `:1-18`, broader
than source `:1-8`) and does **not** prove `pow_ne_zero` resolves
through the source closure — that is command 2's job; never claim
both files checked on one log. If main skips command 2, record
explicitly that source elaboration remains unverified. Commands
3–4 prove only that comment edits did not break elaboration;
they discharge nothing. Failure diagnosis pre-registered: Phase 1
elaboration failure at the call site = `pow_ne_zero` name/shape
(§2 fallback), not the hypothesis change; unrelated name failures
in command 1 = concatenation drifted, regenerate, don't patch
around it.

## Friction footer

- Trouble: three prior sheets (queue → patch → ready → review →
  landing order) restated this repair, and the wrong guard
  "`pow_ne_zero` = 1 per file" propagated through two of them
  because nobody re-grepped the check copy's concatenated body
  (42 pre-existing uses). Rule: every guard count in a landing
  sheet is a live `grep -c` result quoted with its pre-patch
  value, and reviewers re-run the guard, not the prose.
- Trouble: bridge landing silently changed this task's scope —
  the deferred "BHV-conditional" label fix and the bridge's own
  "false as quantified" doc both flip truth value when the repair
  lands, so a BHV-only patch would leave two stale labels in
  checked files. Rule: when a landing makes another checked
  file's comment false, the landing sheet carries the exact
  comment hunks plus that file's recheck command, gated after
  the substantive check — never "docs later".
- Guessed: command 2's olean build invocation mirrors
  `h2_check.sh`'s environment/flags but was not run by author
  (no Lean); if `-R .` module naming differs, main adapts and
  records the working form in the source log header.
