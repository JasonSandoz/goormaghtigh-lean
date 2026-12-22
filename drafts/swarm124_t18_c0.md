# swarm124 — t18 C0 shape chunk0 emitted

Status: C0 pilot file emitted. No Lean run, no GHA, no git.
Nothing closes t18; this unblocks the C0 third of the
A1/B0/C0 pilot (A1 still owed, B0 ready per swarm123).

## Artefact

- `drafts/swarm121_t18_shape_chunk0.lean` — 540 lines, 133,161 B,
  sha256 `afced44ca38231597b711b050aa6851ee52589b30173ca0fdc2e06acb8ab2e91`
  (verify before push; slot.log does not print target hash).
- Contents per swarm121 C0 spec: `pi18_0`/`im18_0` literals
  (256×37 each, rows 0..255) + 3 theorems, all `decide +kernel`,
  no imports/sorry/`native_decide`:
  - `shape_chunk0_lengths` — `(∀ v ∈ pi18_0, v.length = 37) ∧
    pi18_0.length = 256 ∧ (∀ v ∈ im18_0, v.length = 37) ∧
    im18_0.length = 256`
  - `nodup_pi_chunk0 : pi18_0.Nodup`
  - `nodup_im_chunk0 : im18_0.Nodup`
  Split into 3 theorems (cheap lengths first, then each Nodup)
  rather than one conjunction, for fault localisation within
  the slot; assembly can cite each name separately.

## Provenance / verification (Python only, EXIT:0)

- Def blocks script-extracted verbatim from
  `drafts/swarm122_t18_chunk0.lean` (B0, sha256 `43a1af10…49c0f`
  per swarm123) — asserted byte-identical substring of both
  files; no hand-copying. Only header + theorems are new.
- Parsed back: pi18_0 rows=256, all row lengths 37, 256 distinct
  (Nodup true in Python); same for im18_0; pi rows == im rows
  (consistent with B0 `eq_chunk0` and chunk hash `106b5c13…b5272`).
- RESULT: EMIT C0 PASS (Python checks only; Lean truth of the
  three `decide +kernel`s is exactly what the C0 slot prices).

## Dispatch (main only, NOT dispatched here)

Precondition: commit/push on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` first (dispatch
checks pushed ref); verify sha256 above. Acceptance: slot.log
contains `RESULT` + `EXIT:<code>`, artefact `if: always()`.
Gate (swarm121 §3): C0 >~10 min or OOM ⇒ re-chunk 16×128,
do not fan out C1–C7.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm121_t18_shape_chunk0.lean  # expect afced44c…b2e91, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_shape_chunk0.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

## Friction footer

- Slowed by: nothing; extraction + parse-back checks <1 s.
- Guessed: 3-theorem split vs single conjunction (spec lists
  facts, not theorem packaging); names `shape_chunk0_lengths`/
  `nodup_{pi,im}_chunk0` are new — assembly spec must use these
  exact names or rename before dispatch. Pilot timeouts copied
  from swarm123 C0 block.
- Rule that would help: chunk generator should emit B_k and C_k
  together from the same rows (swarm123 friction, repeated) —
  C0 here was a trivial re-wrap of B0 and should never have
  been a separate owed file.
