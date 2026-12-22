# lane121-7 — t12/t17 cond2 assembly consumption: apply-ready patch

2026-12-22, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head
`caec247`. Writes only `drafts/lane121_cond2consume*`; canonical assembly
NOT edited (lane6 owns bridge), no local Lean, no commit (no GIT LOCK
protocol found in agents.md/STATUS — grep 0 hits), no dispatch (below).
H2 OPEN ~86%/~60% judgement, closes=0, delta_paid unchanged. This is
wiring/consumption prep, not new math: both rows already Lean-checked.

## Verdict

**Exact next consumption patch ready and apply-verified in scratch:**
`drafts/lane121_cond2consume.patch` inserts both enlarged rows, purely
additively (+474 lines, 0 deletions), into the enlarged cond2 venue
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` (5968L,
sha256 `afa12638…d7e`, currently C13+t15+t18 enlarged) immediately
before `end GoormaghtighH2StollCond2` (line 5911). Patched result
6442L, sha256 `d6d23a0a02133354c236e555c74c057c0efa85a2f32c438d682b07345daa5a73`.
It does **not** shrink `BridgeInputs`: `curve_A` (t∈6..19, y%12=0,
`h2_spectral_bridge_full.lean:3137`) stays open — S1a/S1c identification,
Coleman logs/shape, saturation, delta_class still owed per curve.
Consumption here = rows enter the venue namespace where the S1c layer
can cite them; field count unchanged (8 on ref, 7 post-step4).

Why not `import` the standalone files: both reuse namespace
`GoormaghtighH2StollCond2` and helpers `xorVec/combo/allCoeffs`
(t12 also `zero25/sigmaCols12/sigmaD0_12/testLabels12`, already in
venue) — import = duplicate-definition collisions. Fragment insertion
is the only clean consumption shape; t12 fragment already existed
(`lane119_t12_row.txt`), t17 fragment is new here
(`lane121_cond2consume_t17_row.txt`, verbatim
`lane116_t17_only.lean:49-185`, helpers omitted).

## Rows, provenance whole (never bare "cond2=1")

| row | quotable form | s=kerDim | evidence |
|---|---|---|---|
| t12 | tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous enlarged, GRH=1, certify 0/0, isoUsed=depUsed=0, kerDim=kerDimUpper=7, span 7/7, π₂=im σ 128=128, Stage-1 not true-annihilator, 5-saturation UNKNOWN | 7 | GHA 51156480742 EXIT:0, axioms 3 none/2 propext |
| t17 | tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous enlarged, GRH=1, certify 0/0, isoUsed=0 (discharged 51136831968), kerDim=kerDimUpper=5, span 5/5, π₂=im σ 32=32, Stage-1 not true-annihilator | 5 | GHA 51154123260/51154130775 EXIT:0, axioms 2 none/2 propext |

Correction to brief shorthand: t12 row is enlarged-vacuous too
(q_computed=0), not only "GRH Stage1"; its older q_computed
`cond2_t12` row remains in venue — enlarged row retires S1b/halving
dependence, does not replace/delete it.

## Verification (generator `lane121_cond2consume_gen.py` → `.log`, EXIT:0)

- Source shas pinned+asserted: t17 `dfc7126c…252e`, t12 row
  `9dccd0ad…243e4`, venue `afa12638…d7e`; fragments verbatim substrings.
- 17 new def/theorem names, **0 collisions** in venue, 0 duplicate
  def/theorem names in patched file; sorry=0, imports=0,
  native_decide in patch=0 (sole venue hit is header comment :312),
  #print axioms added=0.
- Scratch apply (pathspec copy, removed after): `git apply --check`
  EXIT:0, apply EXIT:0 → sha = `d6d23a0a…a73` = generator's patched
  sha, 6442L; second apply `--check` EXIT:1 (refused, idempotence
  probe); reverse `--check -R` EXIT:0. Both
  `cond2_t12/t17_im_eq_pi2Gamma_enlarged` present exactly once.
- Artefacts: patch sha256 `5ee4e663…f601`, t17 row `be094794…5088f6a4a5`,
  gen `92f0e372…611`, patched-sha file `2adb2ea6…3946c8c`.

## Dispatch decision: none — ready card for lane6/coordinator

No dispatch: (1) patched venue is not committed and no GIT LOCK
protocol exists to commit under; (2) dispatching the 6442L patched
monolith re-checks C13/t15/t18 (t18 = 2048-enumeration) — the shape
that SIGTERMed at 6146L (51148214964/51148230432), do not retry;
(3) dedupe: rows already slot-checked standalone verbatim, helpers
definitionally identical in venue, names disjoint — a monolith slot
buys only name-resolution, already checked statically above.
GHA at write time: 6 heavy-slots in_progress (targets unexposed),
0 queued — another reason not to queue a duplicate monolith.

Ready card (lane6/coordinator, exact-path only, never `git add -A`):
```sh
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# must be afa12638...d7e else STOP/regenerate via lane121 gen
git apply --check drafts/lane121_cond2consume.patch   # EXIT:0
git apply drafts/lane121_cond2consume.patch
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# must be d6d23a0a...a73, 6442 lines
git add -- drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
  drafts/lane121_cond2consume.md drafts/lane121_cond2consume.patch \
  drafts/lane121_cond2consume_gen.py drafts/lane121_cond2consume_gen.log \
  drafts/lane121_cond2consume_t17_row.txt \
  drafts/lane121_cond2consume_patched_sha.txt
git commit -m "H2 cond2 consumption: t12+t17 enlarged rows into swarm111 venue (lane121 patch)"
git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
```
Same turn as apply: venue header curve list (C13,t15,t18 →
+t12,t17 enlarged) + STATUS/OBLIGATIONS consumption line — docs
scope, deliberately not in patch (keeps it purely additive).
If a Lean slot is nevertheless demanded: commit first, dedupe
recheck, `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
kind=lean, target=venue, caps frozen; accept only slot.log
kind+target+head+EXIT:0+axioms (lean slots carry no RESULT token);
SIGTERM = shape failure, not row failure — fall back to split rows.
Next consumption row after this: S1a/S1c identification statement
citing `cond2_t12/t17_im_eq_pi2Gamma_enlarged` (needs Coleman logs
of basis generators; not dispatchable as finite decide).

RESULT lane121_cond2consume patch_ready=1 venue=swarm111_enlarged_t18 insert_before=end_namespace_line5911 added_lines=474 deletions=0 patched_lines=6442 patched_sha=d6d23a0a new_names=17 collisions=0 duplicate_names=0 sorry=0 imports=0 apply_check_EXIT:0 apply_EXIT:0 second_apply_EXIT:1 reverse_check_EXIT:0 t12_s_kerDim=7 t17_s_kerDim=5 GRH=1/1 q_computed=0/0 vacuous_enlarged=1/1 Stage1=1/1 bridgeinputs_fields_changed=0 dispatch=0 dispatch_reason=uncommitted_no_git_lock+monolith_SIGTERM_shape+rows_already_checked closes=0 H2_open
EXIT:0

Friction footer: (1) Brief "dispatch if standalone target committed
via GIT LOCK" — no GIT LOCK protocol exists in repo docs; lanes
cannot commit under a lock that isn't defined. Rule: coordinator
either publishes the lock protocol in agents.md or briefs say
"ready card only". (2) "RESULT+EXIT" acceptance repeated in brief;
lean-kind slots emit no RESULT (lane119/120 flagged) — acceptance
above is kind-specific. (3) t12/t17 "assembly consumption owed" has
spawned harvest lanes while the actual blocker was trivial fragment
insertion + name-collision analysis; measure: patch applied +
venue sha d6d23a0a on ref ⇒ consumption lanes stop, next is S1a/S1c.
