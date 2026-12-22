# swarm125 — t18-A2 cond1 shard emitted

Status: `drafts/swarm121_t18_cond1.lean` emitted (swarm121 target
A2, per the closing note in `drafts/swarm124_t18_a1.md`). No Lean
run, no GHA, no git. Nothing here closes t18; A2 is dispatchable
once committed/pushed, alongside A1 (span) / B0–B7 / C0.

Filename note: swarm124's note names A2
`swarm121_t18_core_cond1.lean`; this slot's brief specified
`drafts/swarm121_t18_cond1.lean`, which is what was emitted.
Main: pick one name before dispatch/commit so manifests agree.

## Artefact

- File: `drafts/swarm121_t18_cond1.lean`, 106 lines, 7,001 B.
- SHA-256: `806603cd70c6637bd18158697862a163e6a557f3c5606be92c434c6896025384`
  (verify before push; slot.log does not print target hash).
- Contents, verbatim extraction (script-sliced, byte-identical
  fragments verified in output; joins byte-identical to A1's
  reconstruction) from
  `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`:
  - header comment (new, 9 lines: provenance + do-not-hand-edit);
  - prelude, monolith lines 325–376: `namespace
    GoormaghtighH2StollCond2`, `xorVec`, `combo`, `allCoeffs`,
    `zero15/27/13/17/11/39/25/29/21/23/9/31/37`;
  - core, monolith lines 1738–1773: `sigmaCols18` (11×37),
    `sigmaD0_18` (37), `gammaCoords18Enlarged` (11×11), with
    their doc comments;
  - sole theorem, monolith lines 5899–5902:
    `cond1_t18_enlarged :
    ∀ c ∈ allCoeffs 11, combo sigmaCols18 c = zero37 →
      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by
    decide +kernel`;
  - `end GoormaghtighH2StollCond2`.
- No big literals: no `pi2Gamma18Enlarged`/`imSigma18` defs
  (names appear only in the header comment), no `native_decide`,
  exactly 1 theorem. Span theorem deliberately not bundled
  (that is A1; merging doubles the 2,048-combo enumeration and
  defeats fault localisation, per swarm124). `sigmaD0_18` unused
  by cond1, kept as shared core per A1 spec.

## Checks done (no Lean)

- Fragment identity: prelude/core/cond1 slices each verified
  byte-identical substrings of the emitted file; slice endpoints
  asserted (`namespace …` … `zero37`, `theorem
  cond1_t18_enlarged :` … `decide +kernel`). Same semantic
  boundaries as A1 (325–376 / 1738–1773), not the stale
  325–380 / 1739–1776 spec ranges.
- Python simulation of the theorem statement: sigmaCols 11×37,
  gammaCoords 11×11, gamma's 2,048 combos distinct (= all of
  F₂¹¹, as in A1); exactly 1 of 2,048 coefficient vectors lies
  in ker(sigmaCols18) (the zero vector, so sigma is injective
  on coefficients), and cond1 holds for it. Statement true as
  stated; kernel `decide +kernel` cost is what the slot prices
  (same enumeration shape as A1).

## Dispatch (main only, NOT dispatched here)

Precondition: commit/push on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` first (dispatch
checks the pushed ref). Acceptance: slot.log contains `RESULT`
+ `EXIT:<code>`, artefact `if: always()`, pilot timeout ≤15 min.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm121_t18_cond1.lean  # expect 806603cd…25384, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_cond1.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

## Friction footer

- Slowed by: filename mismatch between swarm124's note
  (`swarm121_t18_core_cond1.lean`) and this brief
  (`swarm121_t18_cond1.lean`); followed the brief, flagged
  above. A first A1-join reconstruction split the header on
  `namespace` and matched the word inside the header comment;
  fixed by taking the first 10 lines, then reconstruction was
  byte-identical to A1.
- Guessed: header wording mirrored from A1 with A1/A2 and
  span/cond1 swapped, plain `/- -/` not `/-- -/`; dispatch
  timeouts copied from swarm124's A1 pilot.
- Rule that would help: shard briefs should quote the exact
  target filename from the spec sheet (or the sheet should be
  updated when a name changes) — two names for one shard will
  split manifests/dispatches.
