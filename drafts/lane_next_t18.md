# lane_next t18 — bridge assembly after nodup 8/8: A3 gated, D solved as bit-tree, AS via merged chunks + repo_deps

Verdict: H2 OPEN, closes=0, delta_paid=t9 only. No dispatch this
lane, deliberately: the only emitted next chunk (A3) is not on the
ref, and dispatching it would guard-REFUSE (heavy-slot.yml
`test -f` guard, EXIT:2) — the lane118 failure shape. No commit
per brief, so the gate is the coordinator's. What is new here:
D (cross-chunk disjointness) does not need crack104d's sortedness
decide or 28 disjointness pairs — it is the same bit-predicate
tree as inside each chunk, with bits 19/22/23. Verified in
Python this lane from the lane122 literals.

RESULT lane_next_t18 census=A1_4of4,A2_EXIT0,B_8of8,Cshape_8of8,nodup_pi_8of8 A3=emitted_verifier_EXIT0_NOT_on_ref_dispatch0 D=bit_tree_19_22_23_verified_python AS=merged_namespaced_chunks_plus_repo_deps closes=0 delta_paid=t9_only EXIT:0

## Census (banked slot EXIT:0; lean kind emits no RESULT token,
## acceptance = slot.log target + head + EXIT:0)

- A1 span assembly 4/4: 51148525044/51148539183/51148556650/
  51148574359 (lane117_t18c).
- A2 cond1 `drafts/swarm121_t18_cond1.lean`: 51174872995, 11s
  (lane123_8).
- B0–B7 `eq_chunk{k} : im18_{k} = pi18_{k}`: 8/8 (lane117_t18b).
- C0–C7 shape lengths: 8/8 (lane117_t18c).
- C nodup_pi code-segment form: 8/8, c0 51168286359,
  c1–c7 51168875296–51168936985, axioms [propext, Quot.sound]
  (lane122_t18). nodup_im follows from B eq, not separate.
- Remaining: A3 core shape, D cross-chunk, AS assembly
  (`shape_t18_enlarged` 9 conjuncts +
  `cond2_t18_im_eq_pi2Gamma_enlarged` as single theorems).
  Monolith `swarm111_..._enlarged_t18.lean` redispatch banned
  (50969258636, ~48min, no artifact).

## A3 — ready, commit-gated

`drafts/lane123_8_t18bridge.lean` (6,862B, sha256
`3c17b39cf3526d4bae30cd0a0d0811cae4b8955c0754de47ccda6b953fec580c`,
`shape_t18_enlarged_core` conjuncts 1–4, `decide +kernel`,
scoped maxRecDepth 10000). Re-verified this lane:
`python3 drafts/lane123_8_t18bridge.py` →
`RESULT lane123_8_t18bridge_a3_verify sigma=11x37 gamma=11x11
defs_verbatim=1 theorems=1 EXIT:0`. Head 61206ff = origin
R1.H2; A3 files untracked (`git ls-files` empty), hence
dispatch=0 above. Coordinator, same turn as commit:

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane123_8_t18bridge.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

Expected seconds (A2 analogue 11s). Accept only slot.log
target+head+EXIT:0; then bank a RESULT line with run id.

## D — bit-tree, no sortedness decide, no 28 pairs

Python recheck this lane over `lane122_t18_c{k}_nodup_code.lean`
pi literals: 8×256 rows ×37, each chunk sorted+unique, global
2048 unique+sorted. Separating bits are constant per chunk and
encode k in binary: bit19 = k≥4, bit22 = k∈{2,3,6,7},
bit23 = k odd (bits 24/25/26 vary inside chunk — those are the
already-proved internal tree). So global codes-nodup is exactly
the lane122 assembly tree one level up, reusing
`nodup_append_of_pred` + `codes_nodup_chunk{k}`:

- pairs (0,1)(2,3)(4,5)(6,7): p a := (a / 8388608) % 2 < 1
  (2^23), left chunks satisfy, right ¬.
- quads (01,23)(45,67): p a := (a / 4194304) % 2 < 1 (2^22).
- halves (0123,4567): p a := (a / 524288) % 2 < 1 (2^19).

Per chunk only 3 new bound decides are needed, in the existing
bound_chunk{k}_* form over the chunk's code segments, e.g.
`∀ a ∈ ((codes18_0_0++…++codes18_0_7) tree), (a/524288)%2<1`
(≤256 codes each; internal bounds already priced at 4–5s/chunk
slot). This supersedes crack104d §4 D-sorted/D0–D6 fallback.
Caveat: bound decides are Python-verified, not Lean-run; pilot
chunk0 first (lane122 friction rule: pilot = one full-shape
chunk, not a toy).

## AS — merged namespaced chunks + repo_deps (now supported)

Blocker named in lane123_8 ("single-file slots can't import
chunk files") is stale: heavy-slot.yml has `repo_deps`
(builds repo .lean to .olean in-job, LEAN_PATH includes
workspace; lane122_cond2 banked EXIT:0 this way). Remaining
blocker is name collision: B, C-shape and nodup files each
define top-level `pi18_{k}` (B/C also `im18_{k}`), and core
files redefine sigma/gamma names — they cannot co-import.
Fix, crack104d §3(a) updated:

1. Emit 8 merged chunk files, `namespace T18Chunk{k}`: pi/im
   literals once, `eq_chunk{k}`, `shape_chunk{k}_lengths`,
   code defs + `codes_nodup_chunk{k}` + `nodup_pi_chunk{k}`
   (verbatim from lane122, namespaced), plus the 3 D bounds
   above. ~180KB each, every decide ≤256 rows, all shapes
   already slot-priced. Pilot k=0 alone, then k=1–7 parallel
   (distinct kind+target), inner720/timeout15, accept
   target+head+EXIT:0 + axioms ⊆ {propext, Quot.sound},
   sorryAx = fail.
2. Emit one core file (namespace GoormaghtighH2StollCond2):
   A1 assembly + A2 cond1 + A3 shape_core over one copy of
   sigmaCols18/gammaCoords18Enlarged. Dispatch alone.
3. AS file: `import drafts.<core>` + `import drafts.<chunk{k}>`
   ×8, dispatched with `-f repo_deps="<core> <chunk0> … <chunk7>"`
   (listed order). Define
   `pi2Gamma18Enlarged := ((pi18_0++pi18_1)++(pi18_2++pi18_3))++
   ((pi18_4++pi18_5)++(pi18_6++pi18_7))` (tree matching the
   D assembly; likewise imSigma18), prove the 9 shape
   conjuncts + `imSigma18 = pi2Gamma18Enlarged` by list
   algebra only (length/∀∈ append, B eq congruence,
   nodup_im by rw B eq, global nodup by D tree +
   nodup_of_map_code18). No decide >256 rows; if any AS step
   needs one, stop and report — split has failed.
   `#print axioms` both headline theorems.

Binding caveat, do not overclaim: AS pi/im are concat-defs, not
proved equal to the monolith literals (that equality is a
2048-row decide — banned shape). AS defs become canonical;
S1c must consume them, and pi-list↔gamma-enumeration binding
remains S1c-side exactly as swarm111 spec states. Until AS
banks EXIT:0, t18 cond2 stays unquoted, closes=0.

## Dispatch queue (coordinator, in order)

1. Commit A3 trio → dispatch A3 (command above), bank RESULT.
2. Emit merged chunk0 (pilot) + core → commit → dispatch both
   parallel; on EXIT:0 emit/commit/dispatch chunks1–7 parallel.
3. Emit AS → commit → dispatch with repo_deps; bank RESULT +
   axioms. Only then quote t18 enlarged bridge as checked.

## Friction footer
- Slowed by: brief said "dispatch next chunks" but no-commit +
  A3 untracked makes every next target guard-refuse; census had
  to be re-derived from lane117/122/123_8 again (3rd lane).
- Guessed: merged-chunk slot cost seconds-scale (all decide
  shapes previously 1–11s); D bound decides same class as
  internal bounds. Both falsified cheaply by chunk0 pilot.
- Rule that would help: briefs carry the A1/A2/A3/B/C/D/AS
  census with run ids + on-ref status per target; a target not
  on ref is never briefed as "dispatch", it is briefed as
  "commit+dispatch (coordinator)".
