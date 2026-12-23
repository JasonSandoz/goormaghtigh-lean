# lane130-8 t18 binding — brief stale: chunk0/maxRecDepth + cond2-tree already banked; binding shard on-ref, slot owed; chunked fallback exact-verified

Verdict: H2 OPEN, closes=0, delta_paid=t9 only, fields=6,
~86% unconditional / ~60% LTS (unchanged; prep/audit, no new
banked math). The brief's "chunk0 EXIT:1 maxRecDepth fix owed"
is superseded many waves ago — do not re-fix or redispatch it.
No git/commit/push/dispatch/local-Lean this lane; caps frozen.

RESULT lane130_8_t18_binding chunk0_maxRecDepth=FIXED_banked_nodup8of8 cond2_tree=51192864282_EXIT0_no_axioms binding=lane129_6_on_ref_ba7e9c1_slot_owed set_option_chain=4of4_clean chunked_fallback_mirror=rev8of8_fwd8of8_EXIT0 closes=0 delta_paid=t9_only EXIT:0

## Verified current state (tree + logs + gh, head ba7e9c1)

- chunk0 maxRecDepth: original B0 `swarm122_t18_chunk0.lean`
  run 51136872751 EXIT:1 (5s, literal elaboration, default
  maxRecDepth; lane114). Fix `set_option maxRecDepth 10000`
  measured sufficient (lane115: B0 whole file 8s). Nodup-pi
  8/8 banked EXIT:0 (c0 51168286359; c1–c7 51168875296 /
  51168885516 / 51168895733 / 51168907988 / 51168917222 /
  51168927279 / 51168936985).
- cond2 tree form BANKED: lane125_6 merged, 51192864282
  EXIT:0, `cond2_t18_tree` no axioms, shape-rest/nodup
  [propext, Quot.sound]. Quotable in tree form.
- S1c concrete (lane127_4): only slot found is 51192362018
  SIGTERM 143, no artifact, NO VERDICT (lane128_1 harvest);
  deps 3/3 EXIT:0 there. Not quotable in S1c/bundle form yet.
- Binding (lane129_6: pi/im enum↔tree 4 decides +
  `t18_bridge_integrated`): ON REF at ba7e9c1 (git ls-files),
  Lean NOT_RUN, mirror re-run here EXIT:0. Its slot also
  re-checks lane127_4 as repo_dep, so one EXIT:0 covers both
  S1c and binding — dispatching lane127_4 separately first
  is optional sequencing, not a prerequisite.
- kerDim/span mirror re-verified: σ 11×37, γ 11×11, span
  image 2048/2048, ker σ = {0} only (cond1 mirror),
  pi/im/tree set-equal 2048/2048, rowlen 37.

## set_option placement / doc-comment trap audit (exact, .py)

Chain lane123_8 / lane125_6 / lane127_4 / lane129_6: each
exactly one top-level `set_option maxRecDepth 10000`, before
the first def/theorem, with zero `/--` doc comments before
it (plain `/- -/` header blocks above it are fine — they do
not attach). No doc-orphan trap, no `set_option … in` needed,
no placement fix owed in any dispatch-ready t18 file.
lane126_4 (abstract, no literal/decide) correctly has none.

## Dedupe target+head (checked 2026-12-22 ~16:07 PST)

Completed recent targets harvested from logs: 51204008962
lane129_4_coleman EXIT:0, 51204065246 lane129_9_assembly
EXIT:0, 51204053167 lane129_8_pronic, 51204019283
lane129_5_sat, 51203996586 lane129_3_delta — none t18.
In flight at check: 51204205704 @ba7e9c1, 51204041058 +
51204030200 @92866b3 — targets not yet in logs, UNKNOWN;
coordinator must confirm none is lane129_6/lane127_4 before
dispatching either (lane129_6 md said coordinator dispatching
S1c "this cycle"). Redispatching lane125_6 alone duplicates
51192864282; lane124_t18_d (51187581721 EXIT:1, List.get?)
is RETIRED, do not patch.

## Dispatch card (coordinator; already on ref, no commit needed)

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_6_t18.lean -f repo_deps="drafts/lane123_8_t18bridge.lean drafts/lane125_6_t18.lean drafts/lane126_4_t18.lean drafts/lane127_4_t18.lean" -f inner_timeout_seconds=720 -f timeout_minutes=30
```

Accept: REPO_DEP EXIT:0 ×4 + slot.log target/head/EXIT:0 +
axioms ⊆ {propext, Quot.sound, Classical.choice}, sorryAx =
fail. On EXIT:0: S1c + set-level pi↔γ / im↔σ binding +
integrated bundle quotable. Would NOT close t18/H2, pay
delta_class, remove GRH/Stage-1 labels, pin σ/γ entrywise
(set binding invariant under surjective γ / same-span σ —
lane129_6 mutations), or prove saturation/Coleman fusion.

## Chunked fallback, dispatch-ready statements (only if the
## 4×2048 decide slot SIGTERMs/times out — do not retry same shape)

Exact-verified here (`lane130_8_t18_binding.py` EXIT:0):
reverse chunks 8/8, forward blocks 8/8, all statements true.
Scan-work model (exact inner positions): full 4 decides =
8,392,704 row-compares (~2.1M/decide); chunked max =
262,272/decide (8× smaller per decide, same total). Split
into 2 files (pi, im) so one SIGTERM doesn't void both.
Reverse (k=0..7, tree chunk literal → enum):
`theorem piChunk{k}_subset_piEnum : ∀ v ∈ Lane1256T18.pi18_{k}, v ∈ piEnum18 := by decide +kernel`
(and `imChunk{k}_subset_imEnum` with im18_{k}/imEnum18).
Forward (k=0..7; allCoeffs head-fastest, block k fixes last
3 coords to bits of k — mirror-asserted):
`theorem piEnumBlock{k}_subset_piTree : ∀ c ∈ allCoeffs 8, combo sigmaCols18 (combo gammaCoords18Enlarged (c ++ [b0,b1,b2])) ∈ Lane1256T18.pi2Gamma18EnlargedTree := by decide +kernel`
with (b0,b1,b2) = bits (k&1,k&2,k&4) as false/true; im form
drops the γ combo. Assembly glue (NOT_RUN, pure list logic):
reverse via `List.mem_append` rcases over the tree def's
append tree + chunk thms; forward via writing any
c ∈ allCoeffs 11 as c' ++ [b0,b1,b2] (length-11 split,
8-case on last 3) + block thms. Names audited collision-free
against the chain. Fallback file must keep the audited
header shape: imports, blank line, top-level
`set_option maxRecDepth 10000`, then namespace — no doc
comment above set_option.

## Friction footer
- Slowed by: brief census ~16 lanes stale (chunk0 fix,
  cond2 quotability, binding emission all already done);
  in-flight slot targets invisible until logs land, so
  dedupe has an irreducible UNKNOWN window. Rule (repeat):
  briefs should name latest run id + target checked, and
  coordinators should log dispatched target+head in drafts
  at dispatch time, not harvest time.
- Guessed: 2048-decide slot cost (scan-work model only);
  chunked fallback pre-priced so a SIGTERM costs one lane,
  not a re-derivation. My first mirror assert assumed
  allCoeffs head-slowest — actually head-fastest; caught by
  exact check before writing statements.
- Rule that would help: fold "cond2 tree quotable; S1c+
  binding = one lane129_6 slot owed" into STATUS top.
