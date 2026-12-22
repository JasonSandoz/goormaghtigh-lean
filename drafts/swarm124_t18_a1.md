# swarm124 — t18-A1 core span shard emitted

Status: `drafts/swarm121_t18_core_span.lean` emitted (the A1 pilot
file swarm123 listed as BLOCKED/owed). No Lean run, no GHA, no git.
Nothing here closes t18; A1 is now dispatchable once committed/
pushed. C0 shape file still owed (separate lane).

## Artefact

- File: `drafts/swarm121_t18_core_span.lean`, 106 lines, 6,988 B.
- SHA-256: `5ddb87a8d6efe14a404eac3053772cbfd6d88d73051a00286cf2074b4f88495b`
  (verify before push; slot.log does not print target hash).
- Contents, verbatim extraction (script-sliced, byte-identical
  fragments verified in output) from
  `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`:
  - header comment (new, 9 lines: provenance + do-not-hand-edit);
  - prelude, monolith lines 325–376: `namespace
    GoormaghtighH2StollCond2`, `xorVec`, `combo`, `allCoeffs`,
    `zero15/27/13/17/11/39/25/29/21/23/9/31/37`;
  - core, monolith lines 1738–1773: `sigmaCols18` (11×37),
    `sigmaD0_18` (37), `gammaCoords18Enlarged` (11×11), with
    their doc comments;
  - sole theorem, monolith lines 5894–5897:
    `span_gamma_t18_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 11, c ∈ (allCoeffs 11).map
    (combo gammaCoords18Enlarged) := by decide +kernel`;
  - `end GoormaghtighH2StollCond2`.
- No big literals: no `pi2Gamma18Enlarged`/`imSigma18` defs
  (names appear only in the header comment), no `native_decide`,
  exactly 1 theorem. `sigmaCols18`/`sigmaD0_18`/`zero37` are
  unused by the span theorem but kept per swarm121 A1 spec
  (shared core defs for A1/A2/A3).

## Spec deviations (line ranges only, content exact)

swarm121 §2 / swarm123 quote prelude 325–380 and core 1739–1776;
in the current monolith those ranges overshoot: 377–380 are a
blank line, the C7 section header, and the `sigmaCols7` doc
comment (which would stack on `sigmaCols18`'s own doc comment),
and 1774–1776 are a blank line plus the `pi2Gamma18Enlarged` doc
comment (would attach to the span theorem). Emitted ranges
325–376 / 1738–1773 are the semantic boundaries of exactly the
defs the spec names. Theorem range 5894–5897 matches spec
(swarm121's 5883–5909 block).

cond1 (`cond1_t18_enlarged`) is swarm121 target A2
(`swarm121_t18_core_cond1.lean`), deliberately NOT bundled into
A1: merging would double the 2,048-combo enumeration in the
pilot slot and defeat fault localisation. A2 can be emitted by
the identical extraction swapping the theorem slice to monolith
lines 5899–5902.

## Checks done (no Lean)

- Fragment identity: prelude/core/theorem slices each verified
  byte-identical substrings of the emitted file.
- Python simulation of the theorem statement: gammaCoords is
  11×11, its 2,048 combos give 2,048 distinct vectors =
  all of F₂¹¹, so the span statement is true as stated
  (kernel `decide +kernel` cost is what the pilot prices;
  swarm121 suspect #2, gate: if A1 hangs, resplit `allCoeffs 11`
  by first 3 coefficients — separate spec).

## Pilot dispatch (main only, NOT dispatched here)

Precondition: commit/push on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` first (dispatch
checks the pushed ref). Acceptance: slot.log contains `RESULT`
+ `EXIT:<code>`, artefact `if: always()`, pilot timeout ≤15 min.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm121_t18_core_span.lean  # expect 5ddb87a8…88495b, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_core_span.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

## Friction footer

- Slowed by: spec line ranges (325–380 / 1739–1776) are stale by
  a few lines vs the monolith and would have emitted dangling
  doc comments; resolved by slicing on semantic boundaries and
  asserting slice endpoints. A first Python gamma-parse
  (comma-count filter) silently matched 1/11 rows; caught
  because the span count came out 2/2048, re-parsed by def
  boundary.
- Guessed: header as plain `/- -/` comment, not `/-- -/` (doc
  comment before `namespace` is a parse risk, untested without a
  Lean run). Unused core defs kept per spec rather than pruned.
- Rule that would help: shard specs should name slice endpoints
  by def name (first/last def) in addition to line numbers, and
  extraction scripts should assert endpoint lines — line ranges
  alone rot within one regeneration.
