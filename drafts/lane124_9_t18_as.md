# lane124_9 t18 AS assembly — wiring theorem emitted, A3/D pending

Verdict: H2 OPEN, closes=0, delta_paid=t9 only. Prep-with-real-lemma:
the AS list-algebra assembly is now a single Lean file whose only
inputs are explicit hypotheses for the banked/pending rows; it does
not discharge t18 shape/cond2, because A3 harvest and the D bounds /
merged chunk files do not exist yet. No A3 dispatch from this lane
(lane124_1 owns harvest; dedupe).

## Census (head 03f0dea verified, pull ff-only already up to date)

- A1 span assembly 4/4 EXIT:0 (lane117_t18c). A2 cond1 EXIT:0
  51174872995 11s (lane123_8). B eq_chunk 8/8, C shape lengths 8/8
  (lane117_t18b/c). C nodup_pi code-segment 8/8 EXIT:0 axioms
  [propext, Quot.sound] (lane122_t18).
- A3 `shape_t18_enlarged_core` (drafts/lane123_8_t18bridge.lean):
  on ref at 03f0dea, slot harvest PENDING by lane124_1 — treated as
  hypothesis `hA3`, not claimed EXIT:0.
- Sat: t18 ell=5 11/11 EXIT:0 hits 157,181,197,199,263,281
  (lane123_4). CAS certificate, no Lean row; not an input to
  shape/cond2 list equality — feeds Coleman fusion downstream.
- Cond2-vacuous (enlarged-Gamma index 1): S1c-side consumption
  fact, not a discharge of the Lean row `imSigma18 =
  pi2Gamma18Enlarged`; AS still owes that equality, here as
  `cond2_tree` from B rows.
- D cross-chunk bounds: not emitted; bit-tree p23/p22/p19
  Python-verified only (lane_next_t18). Exact remaining obligation
  = 24 bound decides (3/chunk) inside merged namespaced chunk
  files, which are also still owed (existing B/C/nodup files
  collide on `pi18_{k}`/`im18_{k}` and cannot co-import).

## Artefact

`drafts/lane124_9_t18_as.lean` (12,275B, sha256
02a15de3e1743973cac3dd1e7c5521889ea512fb1e647ae982d744dff77c25bc,
core only, no decide/sorry/native_decide):

- `nodup_append_of_pred` generic-alpha form of lane122's Nat-code
  lemma; `forall_append`.
- `nodup_tree`: chunk nodups + 24 D predicate bounds (negation
  pattern p23 odd-fail / p22 {2,3,6,7}-fail / p19 {4..7}-fail) →
  global nodup of tree concat ((0,1),(2,3)),((4,5),(6,7)).
- `cond2_tree`: B equalities → tree-concat im = tree-concat pi.
- `t18_as_bundle`: hA3 (pending) + hA2/hSpan re-export + hB + hC
  lengths/row-lengths + hn + hb0..7 → 9-conjunct shape for
  tree-concat pi/im (2048, nodup both, im nodup by rw cond2) ∧
  cond2 equality ∧ cond1 ∧ span.
- Canonical-def caveat in file header: tree concats are not proved
  equal to monolith literals (2048-row decide banned,
  50969258636); concat defs become canonical at instantiation,
  S1c consumes them.
- Instantiation recipe in header: apply `t18_as_bundle` in a file
  importing core + 8 merged chunks, dispatch with
  repo_deps="<core> <chunk0> ... <chunk7>", only after A3 banks
  EXIT:0 and D bounds land in the chunk files.

Verifier `drafts/lane124_9_t18_as.py` EXIT:0 (theorem census,
forbidden tokens outside comments, D negation pattern, pending
markers, referenced artefacts exist).

## Slot

Run 51183946832, head e4cf5f7, target drafts/lane124_9_t18_as.lean,
elapsed 1s, EXIT:0; axioms nodup_tree [propext], cond2_tree none,
t18_as_bundle [propext] (slot excerpt
drafts/lane124_9_t18_as.slot.log). Lean kind emits no RESULT token;
acceptance target+head+EXIT:0 satisfied. This banks the wiring
lemma only — A3/D hypotheses remain undischarged, closes=0.

RESULT lane124_9_t18_as slot=51183946832_EXIT0_1s axioms=propext,none,propext A3=pending_lane124_1 D_bounds=24_owed merged_chunks=owed sat=11of11_external cond2_vacuous=S1c_only closes=0 delta_paid=t9_only EXIT:0

## Exact blockers to a true AS discharge (in order)

1. lane124_1 banks A3 slot EXIT:0 (or reports failure).
2. Merged namespaced chunk0 pilot (pi/im once, eq+shape+nodup+D
   bounds) slot EXIT:0, then chunks1-7 parallel.
3. Core file (A1+A2+A3 over one sigma/gamma copy) slot EXIT:0.
4. Instantiation file applying `t18_as_bundle`, dispatched with
   repo_deps; only its EXIT:0 lets t18 cond2 be quoted.

## Friction footer

- Brief census was accurate this time (A3 pending, sat done);
  lane_next_t18 D/AS design reused verbatim, no re-derivation.
- Verifier false-failed twice on `decide`/`decides` inside
  comments; fixed by stripping doc comments + word-boundary match.
- Rule that would help: AS-shaped lanes should state up front
  whether abstract-hypothesis wiring counts as the deliverable
  when co-import is blocked, vs waiting for merged chunks.
