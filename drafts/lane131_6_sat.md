# Lane131-6 — SAT redispatch: killed 143 again, NO VERDICT

Verdict: **redispatched identical frozen target/caps as run
51206955234; completed/failure exit 143 ~80s into Lean, no
EXIT/axioms, t15 saturation shard still UNCHECKED.**
H2 OPEN, `closes=0`, `promotions=0`, `delta_paid` t9 only.
Scope only `drafts/lane131_6_sat.{md,log}`; no commit, no
local Lean. Head `58a1236` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`
(ls-remote = local).

```
RESULT lane131_6_sat redispatch_run=51206955234 target=drafts/lane129_5_sat.lean head=58a1236 kind=lean inner_timeout_seconds=1800 timeout_minutes=60 conclusion=failure exit=143 lean_seconds~80 EXIT=none axioms=none sorryAx=unobserved verdict=none sat_shard=UNCHECKED closes=0 promotions=0
```

## Exact target/command recovered

From `drafts/lane129_5_sat.md` dispatch card, confirmed by
`drafts/lane130_2_harvest.md` (prior run 51204019283,
target @92866b3, killed ~82s into Run slot, inner cap
1800s, not a timeout, no verdict) and agents.md
heavy-slot rule (parallel per kind+target, caps travel in
`inner_timeout_seconds`, acceptance = slot.log EXIT +
axioms, sorryAx=fail):

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_5_sat.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Target unchanged: sha256
`d24a6fd9764117edb8eaa860def905060088b30af0384f57e30e8a6fdc3c5fe0`
(matches lane129_5 card), 327 lines, t15 basis-Γ ℓ=5
witness cert, 31 theorems (25 `checkGen` big smuls +
5 `checkCoeffs` + `checkMatrix_true`), 4 `#print axioms`.

**Split decision: none this lane.** Exit 143 at ~82s with
an 1800s inner cap is a kill, not a timeout, so the
split-if-timeout condition did not trigger; and this
lane's scope (`lane131_6_sat.{md,log}` only) forbids
writing split `.lean` targets anyway. Dedupe: recent
heavy-slot runs at 58a1236 (51206336494–51206397766)
checked, none identified as this target; concurrency
group is per kind+target regardless.

## Redispatch + harvest

Dispatched 2026-12-23T00:19:45Z →
run **51206955234**
(https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/51206955234),
created 00:19:49Z, headSha 58a1236. Polled ~1min
intervals: queued 00:20:11Z, in_progress 00:21:13Z /
00:22:17Z, **completed/failure 00:23:08Z** (poll4
00:23:20Z, well inside the ~20min bound).

Harvest: `gh run download 51206955234` → no artifacts
(Upload log step skipped on failure). `--log-failed`
verbatim essentials: `kind: lean`,
`target: drafts/lane129_5_sat.lean`,
`head: 58a123625554068ef0d3e16f54e9b309f7f4aece`,
Mem 15Gi/14Gi available, Lean 4.34.1, Run slot
00:21:44Z→00:23:04Z (~80s of Lean), then
`##[error]Process completed with exit code 143.`
No EXIT line, no RESULT (lean kind emits none — never
quote one), no Lean error, no axiom lines, sorryAx
unobserved. **Proves/fails nothing.**

## Interpretation / next

Second consecutive 143 at ~80–82s into Lean on the same
target (51204019283, now 51206955234), far under the
1800s cap: not a timeout, not a Lean rejection. Pattern
is consistent with a runner kill under memory pressure
(the 25 genus-14 big smuls, W bitlen 58–84; cf. t5
monolith maxRSS 12.5GB in lane129_5 card) — cause is
judgement, not established from the log (143 = SIGTERM,
not the usual OOM 137).

Next (coordinator; needs new `.lean` files, out of this
lane's scope): **do not blind-redispatch the monolith a
third time.** Split per-prime/per-theorem-group into
separate targets per the lane129_5 card (never merge
back to one certCheck, never drop a prime — first four
rows cover only 780/781 lines) and dispatch each at the
same frozen caps; the split also localises which
prime/theorem triggers the kill. Acceptance per shard:
slot.log target+head + `EXIT:0`, axiom lines ⊆
{propext}, sorryAx=fail. Even on PASS, promotions=0
(transfer labels + t15 basis logs still owed).

Real vs prep: real = none (no verdict either way).
Prep/infra = redispatch executed + second-143 pattern
established, which is what licenses the split next.

## Friction footer
- Trouble: Upload log step is skipped when Run slot
  fails/killed, so no slot.log artifact exists exactly
  when it is most needed; harvest fell back to
  `--log-failed`, which lacks elapsed/RSS/EXIT.
  Rule candidate: heavy-slot Upload log step should be
  `if: always()` so killed runs still bank slot.log.
- Trouble: dedupe of in-flight runs by target is not
  exposed in `gh run list` JSON (no inputs/concurrency
  group); had to probe runs individually and still
  could not positively identify targets. Rule: dispatch
  lanes record run id + target in their draft (done
  here) so harvest/dedupe never relies on run titles.
- Guessed: memory-pressure cause of 143 (pattern +
  smul size only). Not verified: which theorem/prime
  was elaborating at kill (no partial output banked).
