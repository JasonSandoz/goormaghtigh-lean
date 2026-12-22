# swarm112 phi t10 split — next slot after assembly fix2

Light lane: no git/Lean/GHA run, nothing dispatched. This sheet
states the post-fix2 position and the exact next heavy slot for
main to dispatch.

## State after assembly fix2

- Split: 12 import-free files in `drafts/phi_t10_split/`
  (common, row0–row9, assembly), namespace
  `GoormaghtighH2PhiT10`, no `native_decide` (grep count 0 in
  assembly). Ceiling unchanged: t10 φ finite layer only;
  δ_class/GRH unmoved, closes=0 whatever this slot returns.
- Prefix bug (`dotF_succ_double` missing closing `simp`) patched
  in source + all 12 split files (swarm110_phi_prefix_fix).
  Common/row shas have not changed since that patch, so any
  post-prefix GHA pass at the manifest shas below still banks;
  pre-prefix passes do not.
- Assembly has failed twice since, both times in `rows_ok_of`
  only, neither time on a row computation:
  1. GHA 50896158696 EXIT:1 maxRecDepth at the old `show`
     chain (defeq check evaluated every `rowOk` in the
     elaborator). Fix1 (swarm110_phi_assembly_fix): proof is now
     `unfold certRows; simp only [List.all, h0..h9,
     Bool.true_and]`, no `show`, no row evaluation.
  2. GHA 50897891524 FAILURE syntax, `assembly.lean:579
     unexpected token set_option` (doc comment cannot attach to
     `set_option ... in`). Fix2 (swarm111_phi_assembly_fix2):
     `set_option maxRecDepth 8192 in` moved before the
     `/-- -/` doc comment (now assembly.lean:576, theorem at
     :581, 608 lines); proof body verbatim from fix1.
- Current assembly sha256
  `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`.
  Re-verified this lane: `sha256sum -c
  drafts/phi_t10_split/MANIFEST.sha256` from repo root, 12/12
  OK, EXIT:0 (manifest paths carry the `drafts/phi_t10_split/`
  prefix; cwd must be repo root).
- NOT verified in drafts/: whether common + row0–row9 are
  banked green at current shas post-prefix-fix. No fold sheet
  in drafts/ records their slot.log EXIT/RSS/head. Main must
  confirm from the run artefacts before treating assembly as
  the only outstanding file; any of the 11 without a banked
  `EXIT:0` + RSS at the manifest sha is still owed a slot
  (same dispatch shape, cheap-first common, row2, row3, row6,
  row9, row0, row1, row7, row8, row5, row4 per swarm108 §3).

## Next slot needed (one, if the other 11 are banked)

Assembly only. It is the sole file changed by fix1+fix2 and the
sole known-red target; re-running banked rows buys nothing.
Preconditions (main-held): fix2 assembly + regenerated
MANIFEST committed and pushed on the working branch (GHA checks
out the ref; uncommitted bytes are invisible), push within
Jason's approval scope. Then exactly:

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/phi_t10_split/assembly.lean \
  -f inner_timeout_seconds=600 \
  -f timeout_minutes=30 \
  -f oai=false
```

Per agents.md heavy-slot rule: `--ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2` is mandatory
(wrong-ref runs are vacuous; swarm108 §3's snippet omits it and
must not be copied bare). `inner_timeout_seconds=600` is the
frozen cap, `timeout_minutes=30` is headroom only, never a cap
extension. `oai=false`: file is import-free (Mathlib cache step
still runs in the workflow, unused — accept, do not amend the
workflow). `args`/`env` omitted (defaults empty). Concurrency
group is per kind+target, so this serializes against any other
assembly slot and parallelizes against everything else.
Workflow pins Lean v4.34.1 / Mathlib d13f23b7 and runs
`lean -j1 -s65536` under `/usr/bin/time -v`.

Acceptance = artefact bundle, never run colour: download
`heavy-slot-log`, quote `slot.log` head sha (must equal the
pushed head carrying sha `ad4cde04…` assembly), `EXIT:0`,
`elapsed_seconds`, and `/usr/bin/time -v` Maximum resident set
size. Caveat: the lean branch of heavy-slot.yml emits no
`RESULT` line of its own (it echoes kind/target/head/elapsed/
EXIT), so a RESULT+EXIT acceptance test cannot be satisfied
literally for kind=lean; main should record EXIT+RSS+head as
the bank criterion (as swarm108 §3 specifies) rather than
fail the slot for a missing RESULT the workflow never prints,
and note the discrepancy in the fold.

On EXIT:0 with the other 11 banked: 12/12 piecewise green, then
owed in order — axioms scratch (`#print axioms` on `row_ok_4`,
`rows_ok_of`, `ker_trivial_rows` in a scratch copy, never in
emitted files; expect only propext/Classical.choice/Quot.sound),
mutations M1–M6, integrated single-file confirmation, docs fold
same turn. Claim wording until then: "φ t10 split assembly
fix2 emitted, manifest 12/12 OK, Lean re-check owed" — never
"phi split checked".

## Risks

1. Fix2 parse is grammar-reasoned, not machine-checked:
   `set_option ... in /-- -/ theorem` may still be rejected by
   Lean 4.34. Fallback if so: convert `/-- -/` to plain
   `/- -/` (zero semantics); do not drop the `set_option`.
2. Fix1 proof shape is likewise untested (both post-fix1 runs
   died before/at parse of the declaration head, so
   `unfold certRows` + `simp only [List.all, …]` has never
   elaborated). Failure would be fast and named (equation-lemma
   shape), not maxRecDepth/OOM; fallback is nested `cases` on
   membership via core lemmas only (assembly has no imports —
   no Mathlib/Batteries names).
3. Generator drift: `drafts/gen_phi_bridge.py` still emits the
   pre-prefix-fix source and knows neither fix1 nor fix2;
   generator `--check` REFUSE EXIT:2 is the drift alarm. Any
   re-emit before the port (prefix `simp` line + assembly
   proof + set_option placement) silently reverts all three
   fixes. Port is main-owed, before any re-emission.
4. Banking gap above: if common/rows are not in fact banked at
   current shas, assembly green alone does not make 12/12;
   row4 remains the memory-risk row (degree-17 literal) and an
   OOM/timeout there is localisation, not a reason to retry
   same-shape or raise the 600 s cap without Jason.
5. Provenance traps: wrong `--ref` (vacuous green), slot.log
   head sha ≠ pushed fix2 head (stale checkout), manifest
   checked from inside the split dir (false drift alarm).

RESULT swarm112_phi_next state=assembly_fix2_emitted_manifest12of12_OK assembly_sha=ad4cde04 next_slot=assembly_only_if_other11_banked kind=lean inner_timeout_seconds=600 timeout_minutes=30 oai=false ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 dispatched=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Slowed by: no draft records whether common/row0–row9 banked
  green post-prefix-fix, so "assembly only" had to be stated
  conditionally instead of as fact. Rule: every heavy-slot
  batch fold writes one line per target (run id, EXIT, RSS,
  head sha, file sha) into a drafts/ sheet the same turn;
  absence of that sheet is what forces the next lane to hedge.
- Guessed: nothing about file contents (manifest re-checked,
  assembly tail read verbatim); the RESULT-line caveat is read
  directly off `.github/workflows/heavy-slot.yml`, not assumed.
- Rule that would help: reconcile agents.md's RESULT+EXIT
  acceptance wording with kind=lean reality (workflow prints
  no RESULT) — either emit a RESULT line in the lean branch or
  scope the RESULT requirement to gp/python/sage, so lanes stop
  re-flagging it per dispatch.
