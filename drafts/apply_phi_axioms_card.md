# φ t10 axioms card — apply when GHA run 50847253259 lands

Date: 2026-12-21 (H2 swarm3 8/10). Scope: ONLY this file.
No Lean/git/heavy CAS run by this agent. Executor: main.

## State, quoted whole

- Target: `drafts/h2_phi_t10_bridge.lean`, 644 lines,
  sha256 `e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053`
  (re-measured at writing), generator `--check` PASS,
  namespace `GoormaghtighH2PhiT10`, do-not-hand-edit header.
- Lean check in flight on GHA: run **50847253259**
  (timeout 120m). Prior attempt 50845845193 died exit 143
  SIGTERM ~3m48s, no log artifact — inconclusive, not
  OOM/syntax. Local monolith OOM-killed EXIT:-9 earlier;
  do not retry that shape locally (balloon ~6.15 GiB).
- Ceiling: t10 φ finite layer only. δ_unit^hi=0 conditional
  on labelled inputs absent from the file; δ_class open,
  honest slack B=5, shave 3 owed conditional on unproved
  2-tower finiteness if GS-routed; rank-bound use provisional
  on unit-identification + true-generator fields; σ/cond2
  not de-conditioned; GRH label unmoved; zero submittable
  bytes until full acceptance (check + axioms + M1–M6
  mutations + docs fold) passes whole.

## Gate 0 — φ check must land first

Do not dispatch axioms until 50847253259 completes and its
artifact `slot.log` is downloaded and folded same turn:
acceptance = `EXIT:0` line + elapsed + peak RSS + head sha
in the log, not the run conclusion alone (GP/Lean green
without EXIT line = failure; killed run = inconclusive).
If SIGTERM again: apply swarm78/79 fixes first (progress
markers/tee, split `row_ok_4`, timeout ≥60) via
`drafts/swarm79_phi_t10_fix.md` / `swarm80_phi_gen_patch.md`
— generator patch, never hand-edit the emitted file — then
re-dispatch check before axioms.

## Axioms scratch (main builds, GHA checks)

`#print axioms` never goes in the bridge/submission file.
Build scratch = byte copy of bridge + appended prints
(outside the namespace end, fully qualified):

```bash
cd ~/workspace/goormaghtigh-lean
cp drafts/h2_phi_t10_bridge.lean drafts/phi_t10_axioms_scratch.lean
cat >> drafts/phi_t10_axioms_scratch.lean <<'EOF'

#print axioms GoormaghtighH2PhiT10.inv_ok
#print axioms GoormaghtighH2PhiT10.ker_trivial
#print axioms GoormaghtighH2PhiT10.ker_trivial_rows
#print axioms GoormaghtighH2PhiT10.rows_ok
#print axioms GoormaghtighH2PhiT10.shape_ok
#print axioms GoormaghtighH2PhiT10.a0_row_ok
#print axioms GoormaghtighH2PhiT10.constants_ok
EOF
sha256sum drafts/h2_phi_t10_bridge.lean drafts/phi_t10_axioms_scratch.lean
```

Theorem inventory grep-verified at writing: `inv_ok`,
`exists_of_mem_map`, `mem_map_of_mem`, `dotF_*`,
`eq_zero_of_dotF_units`, `ker_trivial`, `ker_trivial_rows`,
`row_ok_0..9` (emission order 2,3,6,9,0,1,7,8,5,4 — log
order, never sorted), `rows_ok`, `shape_ok`, `a0_row_ok`,
`constants_ok`. No `sorry`/`axiom`/`native_decide` tokens
found by grep at writing — axioms print is the proof, grep
is not. If inventory drifted at apply time: STOP, re-grep,
update this card; do not print a stale list.

## Dispatch (parallel-safe, per-target concurrency)

Scratch must be committed+pushed first (Jason-approved
scope: continuing H2/GHA queue). Then:

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/phi_t10_axioms_scratch.lean \
  -f timeout_minutes=120
```

Pins: Lean v4.34.1, Mathlib d13f23b7 (workflow-enforced).
One dispatch per target; other targets may run in parallel
on separate runners. Local Lean stays serialized/balloon-
gated — this card is GHA-venue only.

## Acceptance bundle (all, same slot)

1. Artifact `slot.log` downloaded; `EXIT:0` + elapsed +
   peak RSS + head sha present.
2. Every printed axiom set ⊆ {propext, Classical.choice,
   Quot.sound}; `sorryAx` anywhere = FAIL, bridge returns
   to generator, no hand patch.
3. Counts recorded per theorem (none/propext/…), quoted
   whole with the ceiling above — axioms-clean finite layer
   ≠ δ_class, ≠ GRH removal, ≠ t10 closed.
4. Then M1–M6 mutations per `drafts/phi_m1_m6_mutation_card.md`
   (bindings must fail EXIT:1), docs fold same turn
   (STATUS/plan/OBLIGATIONS/status sheet), scratch file
   either deleted or kept clearly named non-submission.
5. Nothing uploaded to Left to Solve from φ alone; upload
   only on a genuinely solved leaf (checked EXIT:0 +
   standard axioms + LTS lint + zero labelled debt).

## Friction footer

- Trouble: φ check burned three venues (local OOM EXIT:-9,
  GHA SIGTERM no artifact, rerun long in-flight) while prep
  sheets stacked; axioms step had no single apply card.
- Rule: every generated-certificate check ships its axioms
  scratch + mutation card in the same commit as the emit,
  with theorem inventory grep-verified and sha-pinned;
  acceptance parses `slot.log` EXIT/RESULT, never the run
  conclusion; killed run = inconclusive, fix shape before
  retry, never retry identical shape.
- Measure: next φ artefact must be a gate log (check,
  axioms, or mutation), not another design sheet.
