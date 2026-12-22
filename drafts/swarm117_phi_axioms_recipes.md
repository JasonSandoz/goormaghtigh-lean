# swarm117 lane29 — phi t10 axioms scratch build recipes (exact, predicted)

Prep only, in-memory: no scratch created, no Lean, no GHA, no git
by this lane. Source: `drafts/swarm117_phi_post12.md` §1 (3
scratches, 10 prints, after 12/12 banked green, before mutations).
Base shas re-verified on disk this lane against
`drafts/phi_t10_split/MANIFEST.sha256`; predicted scratch
sha256/bytes/lines below were computed in memory as
`sha256(base_bytes + append_bytes)` — if main builds with the
exact append blocks in §2, the on-disk scratch must hash to the
predicted value, else stop (base drifted or append differs) and
do not dispatch. Ceiling: t10 phi finite layer, piecewise;
delta_class/GRH unmoved, closes=0. Stale
`drafts/phi_axioms_scratch.lean` (monolith, prints `rows_ok`,
which no split file has) is never dispatched.

## 1. The 3 scratches at a glance

| Scratch (main builds later) | Base file | Base sha256 | Base bytes/lines | Prints | Predicted scratch sha256 | Predicted bytes/lines |
|---|---|---|---|---|---|---|
| `drafts/phi_t10_axioms/common_axioms.lean` | `drafts/phi_t10_split/common.lean` | `cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7` | 21405 / 603 | 6 | `a403131e0678f42305c8cb6b8a0fec0efb5fcd8ec2fd9d86450daecaa227bd2b` | 21684 / 610 |
| `drafts/phi_t10_axioms/row4_axioms.lean` | `drafts/phi_t10_split/row4.lean` | `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d` | 20822 / 584 | 1 | `2487c4ead1f083c389d4a1be96b1092e4f306eadccaf00fa385bcacfdfd724b6` | 20867 / 586 |
| `drafts/phi_t10_axioms/assembly_axioms.lean` | `drafts/phi_t10_split/assembly.lean` | `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1` | 21975 / 608 | 3 | `f5e5e50f17752d04c3ea0cddf5484ef551310150ee4ad0ac5733651f39d85ee6` | 22116 / 612 |

All three bases: import-free, namespace `GoormaghtighH2PhiT10`
(line 69), final line `end GoormaghtighH2PhiT10` + `\n` (common
603, row4 584, assembly 608). Prints are appended **after** that
`end`, fully qualified; prints never enter the emitted split
files, and no split file is overwritten or edited.

## 2. Exact build recipes (main runs after 12/12; not run here)

From repo root. Each recipe is `mkdir -p` + byte copy + one
appended block (one blank line, then the `#print axioms` lines,
each `\n`-terminated, nothing else — append sizes 279 / 45 / 141
bytes respectively). The heredoc body must be copied verbatim,
including the leading blank line.

```bash
mkdir -p drafts/phi_t10_axioms
cp drafts/phi_t10_split/common.lean drafts/phi_t10_axioms/common_axioms.lean
cat >> drafts/phi_t10_axioms/common_axioms.lean <<'EOF'

#print axioms GoormaghtighH2PhiT10.inv_ok
#print axioms GoormaghtighH2PhiT10.ker_trivial
#print axioms GoormaghtighH2PhiT10.ker_trivial_rows
#print axioms GoormaghtighH2PhiT10.shape_ok
#print axioms GoormaghtighH2PhiT10.a0_row_ok
#print axioms GoormaghtighH2PhiT10.constants_ok
EOF
```

```bash
cp drafts/phi_t10_split/row4.lean drafts/phi_t10_axioms/row4_axioms.lean
cat >> drafts/phi_t10_axioms/row4_axioms.lean <<'EOF'

#print axioms GoormaghtighH2PhiT10.row_ok_4
EOF
```

```bash
cp drafts/phi_t10_split/assembly.lean drafts/phi_t10_axioms/assembly_axioms.lean
cat >> drafts/phi_t10_axioms/assembly_axioms.lean <<'EOF'

#print axioms GoormaghtighH2PhiT10.inv_ok
#print axioms GoormaghtighH2PhiT10.ker_trivial_rows
#print axioms GoormaghtighH2PhiT10.rows_ok_of
EOF
```

Pre-dispatch verification (all must hold, else stop, no slot):

```bash
sha256sum -c drafts/phi_t10_split/MANIFEST.sha256   # 12/12 OK, bases undrifted
sha256sum drafts/phi_t10_axioms/common_axioms.lean  # a403131e… (full in §1)
sha256sum drafts/phi_t10_axioms/row4_axioms.lean    # 2487c4ea…
sha256sum drafts/phi_t10_axioms/assembly_axioms.lean # f5e5e50f…
wc -c -l drafts/phi_t10_axioms/*.lean               # 21684/610, 20867/586, 22116/612
grep -c '^#print axioms ' drafts/phi_t10_axioms/common_axioms.lean   # 6
grep -c '^#print axioms ' drafts/phi_t10_axioms/row4_axioms.lean     # 1
grep -c '^#print axioms ' drafts/phi_t10_axioms/assembly_axioms.lean # 3
diff drafts/phi_t10_split/common.lean drafts/phi_t10_axioms/common_axioms.lean
diff drafts/phi_t10_split/row4.lean drafts/phi_t10_axioms/row4_axioms.lean
diff drafts/phi_t10_split/assembly.lean drafts/phi_t10_axioms/assembly_axioms.lean
# each diff: exactly one append hunk (blank line + print lines), no other change
```

The scratch sha match subsumes prefix identity (scratch =
base bytes + append bytes); the diffs are the human-readable
cross-check. Then main records the 3 scratch shas in
`drafts/swarm117_phi_banked12.md`, commits+pushes (standing H2
scope) so the dispatched head carries the scratches at the §1
shas, and dispatches one slot per scratch, cheapest-first
(common, assembly, row4 last — row4 re-runs the deg-17
`decide +kernel`, it is the expensive slot):

```bash
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_axioms/common_axioms.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_axioms/assembly_axioms.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_axioms/row4_axioms.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
```

Caps frozen (inner 600 / timeout_minutes 30 / oai=false); wrong
ref = vacuous run. Bank each slot.log verbatim as
`drafts/banked_<yyyymmdd>_phi_t10_<common|assembly|row4>_axioms_<runid>.log`
with EXIT + elapsed + peak RSS + head sha + scratch sha in the
fold sheet; kind=lean emits no `RESULT` line.

## 3. Predicted prints (10, in file order)

Prediction basis, read off the proof bodies this lane:
`inv_ok`, `shape_ok`, `a0_row_ok`, `constants_ok`, `row_ok_4`
are each proved by bare `decide +kernel` (kernel reduction, no
`native_decide`, so no `Lean.ofReduceBool`) over Nat/List/Bool
equalities — predicted axiom-free. `ker_trivial` /
`ker_trivial_rows` sit on the L1–L6 lemma stack (`simp` /
`simp only` with `List.mem_cons`-class iff lemmas, decidable
`by_cases`, `omega`, induction) — `simp` proposition rewriting
is predicted to pull in `propext` and nothing else (no
`Classical` name, no quotient anywhere in the stack).
`rows_ok_of` is `unfold certRows; simp only [List.all, h0..h9,
Bool.true_and]` — same `simp only` mechanism, predicted
`propext` only. Format matches prior banked cond2 prints
(`'Name' does not depend on any axioms` /
`'Name' depends on axioms: [propext]`).

`common_axioms.lean` (6):

```
'GoormaghtighH2PhiT10.inv_ok' does not depend on any axioms
'GoormaghtighH2PhiT10.ker_trivial' depends on axioms: [propext]
'GoormaghtighH2PhiT10.ker_trivial_rows' depends on axioms: [propext]
'GoormaghtighH2PhiT10.shape_ok' does not depend on any axioms
'GoormaghtighH2PhiT10.a0_row_ok' does not depend on any axioms
'GoormaghtighH2PhiT10.constants_ok' does not depend on any axioms
```

`row4_axioms.lean` (1):

```
'GoormaghtighH2PhiT10.row_ok_4' does not depend on any axioms
```

`assembly_axioms.lean` (3):

```
'GoormaghtighH2PhiT10.inv_ok' does not depend on any axioms
'GoormaghtighH2PhiT10.ker_trivial_rows' depends on axioms: [propext]
'GoormaghtighH2PhiT10.rows_ok_of' depends on axioms: [propext]
```

Predicted tally over the 10 prints: none 6, `[propext]` 4,
`Classical.choice` 0, `Quot.sound` 0. Distinct theorems: 8
(`inv_ok` and `ker_trivial_rows` are printed in two files each;
the assembly copies are byte-identical prefix code, so their
prints must match the common prints exactly — a mismatch means
the files were not built from the §1 bases).

## 4. Acceptance / failure reading

- **Green:** banked log with `EXIT:0` + elapsed + RSS + head
  carrying the scratch at its §1 sha, and all 6/1/3 predicted
  print lines present (order as §3), each axiom set
  ⊆ {propext, Classical.choice, Quot.sound}. Fold per-theorem
  counts (none/propext/choice/Quot) into the banked12 sheet.
- **Prediction miss, still green:** a print differing from §3
  but staying inside the standard subset (e.g. `ker_trivial`
  axiom-free, or `rows_ok_of` picking up `Classical.choice`)
  is recorded as measured counts, not a failure — §3 is a
  prediction from proof-body reading, the log is the evidence.
  Exception: common-vs-assembly mismatch on `inv_ok` /
  `ker_trivial_rows` is a build defect (see §3), stop and
  re-check bases before quoting either.
- **Fail:** `sorryAx`, `Lean.ofReduceBool`, or any axiom outside
  the standard three, anywhere = FAIL, back to generator, no
  hand patch. Missing print line, `EXIT:1` (e.g. unknown-name
  error if a theorem was renamed), `EXIT:124/-9`, or head/scratch
  sha mismatch = not banked, never quoted as axioms-clean.
- **Scope honesty (post12 §1):** quote as "axioms printed for
  common six + row_ok_4 + assembly three ⊆ standard", never
  "all theorems axioms-clean" — `row_ok_i` for i≠4 are not
  individually printed by this minimum set; that stronger claim
  needs 9 more one-print scratches `row<i>_axioms.lean`, same
  recipe (base row<i> sha from the manifest, append blank line +
  `#print axioms GoormaghtighH2PhiT10.row_ok_<i>`, predicted
  axiom-free by the same `decide +kernel` argument), main
  decides if wanted. `grep` for sorry/native_decide/axiom = 0
  is not the proof; the prints are.

RESULT swarm117_phi_axioms_recipes scratches=3 prints=10 common_base=cd791036_scratch_pred=a403131e_21684B_610L_6prints row4_base=6b701ab6_scratch_pred=2487c4ea_20867B_586L_1print assembly_base=ad4cde04_scratch_pred=f5e5e50f_22116B_612L_3prints predicted_tally=none6_propext4_choice0_quot0 distinct_theorems=8 dispatch_order=common,assembly,row4_last caps=inner600_timeout30_oai_false ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 stale_scratch=phi_axioms_scratch.lean_do_not_dispatch closes=0 scratch_created=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Slowed by: nothing material — post12 §1 already fixed the
  scratch set; the work was pinning exact append bytes so the
  scratch shas are predictable before any file exists.
- Guessed: the §3 axiom sets are predictions from proof bodies
  (`decide +kernel` → none; `simp`/`simp only` stack →
  `[propext]`), not measurements; §4 explicitly makes an
  in-subset miss a recording event, not a failure, so the
  guess cannot mis-bank a slot. Whether `omega`/core simp
  lemmas drag in `Classical.choice` is the main uncertainty.
- Rule that would help: axioms/mutation scratch recipes should
  always carry the in-memory predicted scratch sha256 (base +
  append) so build correctness is checkable before dispatch,
  not reconstructed from the slot log afterwards.
