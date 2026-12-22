# swarm123 — t18 chunk emission (executes swarm122 default mode)

Status: chunks emitted + `--check` re-run. No Lean, no GHA, no git.
Nothing here closes t18; B0–B7 are now dispatchable files, A1/C0
pilot files still do not exist (see pilot section).

## Runs

```
$ python3 drafts/t18_chunk_gen.py
... (all ok lines, see below)
wrote 8 chunk files + manifest
EMIT PASS
EXIT:0

$ python3 drafts/t18_chunk_gen.py --check
... (all ok lines + 8× "chunk{k} on-disk file matches emission")
CHECK PASS
EXIT:0
```

RESULT: EMIT PASS + CHECK PASS, both EXIT:0.

## Emitted artefacts

8 chunk files `drafts/swarm122_t18_chunk{k}.lean` (k=0..7), each
524 lines, ~131–133 KB, containing `pi18_{k}`, `im18_{k}`
(256×37 each, rows 256k…256k+255) and
`theorem eq_chunk{k} : im18_{k} = pi18_{k} := by decide +kernel`
(swarm121 target B{k}), plus manifest
`drafts/swarm122_t18_chunk_manifest.json` (2,038 B).

File SHA-256 (`sha256sum`, for pre-push verification — slot.log
does not print target hash):

| file | sha256 |
|---|---|
| `swarm122_t18_chunk0.lean` | `43a1af106237eb37aab1676cf0890ac680d5293fb12052a60f0f47203a149c0f` |
| `swarm122_t18_chunk1.lean` | `12d74c303aeb8b2b9a5bdcaca3be21ebeb5ee4c2a58bf7545f55440f89002283` |
| `swarm122_t18_chunk2.lean` | `a0471417c6c7f61246421190688eff442657c33b86d33988dc4a14f3c48c21f8` |
| `swarm122_t18_chunk3.lean` | `ca5838a08fcd88b2c0bd7367655c4c15d6d5f94c872b65d6da0a46ffcb3ce59b` |
| `swarm122_t18_chunk4.lean` | `73f6b0f462dc08aea12d0d92a565ca5af062bc58116c03c498c75bb694e849ea` |
| `swarm122_t18_chunk5.lean` | `a92069bc7713fa5e0e5aa476070447f1e1d8c6795cf038502201152e60e48fd4` |
| `swarm122_t18_chunk6.lean` | `f8c6d649ff333a3c6e9f3a98bfb9cfe26e563c2958f2b34c81ed049783470381` |
| `swarm122_t18_chunk7.lean` | `9d1cfff0de75670247e91c7094f2c835e4a9ca03cc8f0178f4f6422aab88ddfd` |
| `swarm122_t18_chunk_manifest.json` | `e1f4d2af2b8f94d25bbab82295f14ceaac9fbfeed31c302cfb830820b7e942b3` |

## Hash verification vs swarm122 sheet

All match exactly (canonical encoding per swarm122 sheet):

- Full-list (both literals): `8f35bbb44b479c32b64fc0a5f351dd480eb9de0c36ac0b97702fd45edb1f4849` ✓
- Per-chunk pi = im, k=0..7: `106b5c13…b5272`, `a1d5147b…253b`,
  `a17d2d97…7f7f`, `1334d984…1983`, `ccc61008…c1a4`,
  `98a1f098…5674`, `113328fc…5467`, `fa7b2259…2f45` — all 8
  identical to the swarm122 table, and manifest `pi_sha256` =
  `im_sha256` per chunk ✓.
- `--check` additionally re-verified: both literals 2,048×37,
  bit-exact order-sensitive vs swarm111 JSON rows, Nodup, sorted,
  per-chunk im=pi, concatenation reconstructs, pi chunks pairwise
  disjoint (28/28), and now all 8 on-disk files byte-match the
  in-memory emission.

## Pilot dispatch (A1/B0/C0) — main only, NOT dispatched here

Preconditions: dispatch checks the pushed ref, not the working
tree, so chunk files (+ A1/C0 files once written) must be
committed/pushed on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
first; verify `sha256sum` against the table above before push.
Acceptance per slot: slot.log contains `RESULT` + `EXIT:<code>`
(no such lines = vacuous/failed), artefact uploaded `if: always()`.
Pilot timeout ≤15 min (swarm121 §3): `inner_timeout_seconds=720`,
`timeout_minutes=15` leaves room for artefact upload after an
inner kill. Gate: B0/C0 >~10 min or OOM ⇒ re-chunk 16×128, do
not fan out.

**B0 — ready** (file emitted this slot, `eq_chunk0`):

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm122_t18_chunk0.lean   # expect 43a1af10…49c0f, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm122_t18_chunk0.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

**A1 — BLOCKED, file does not exist yet.** swarm121 spec:
`drafts/swarm121_t18_core_span.lean` = prelude (monolith lines
325–380) + `sigmaCols18`,`sigmaD0_18`,`gammaCoords18Enlarged`
(1739–1776), theorem `span_gamma_t18_enlarged_eq_univ` only.
Once emitted + pushed:

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_core_span.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

**C0 — BLOCKED, file does not exist yet.** swarm121 spec:
`drafts/swarm121_t18_shape_chunk0.lean` = `pi18_0`,`im18_0`
literals + lengths=256, all rows length 37, `pi18_0.Nodup`,
`im18_0.Nodup`. Note the emitted B0 file already contains the
exact `pi18_0`/`im18_0` defs (hash `106b5c13…b5272`), so C0 can
be generated from the same rows; do not hand-copy. Once emitted
+ pushed:

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_shape_chunk0.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

So the 3-parallel pilot is really 1-ready + 2-to-emit: next step
is a generator slot for A1 core + C0 shape (or main emits C0
theorems into a sibling file reusing chunk0 rows), then commit/
push, then dispatch all three.

## Friction footer

- Slowed by: nothing in emission (both runs <0.2 s, first try).
  Pilot-command prep needed a check of `.github/workflows/
  heavy-slot.yml` inputs + swarm121 target table to avoid
  inventing dispatch syntax or filenames.
- Guessed: pilot `inner_timeout_seconds=720` within swarm121's
  ≤15 min pilot cap (spec gives cap, not inner value). A1/C0
  filenames taken verbatim from swarm121 §2 table; both verified
  absent on disk, hence BLOCKED rather than silently assumed.
- Rule that would help: generator slots should emit every file
  the next dispatch step names (here A1/C0 alongside B chunks),
  or the sheet should carry an explicit "files still owed" line —
  a pilot described as 3-parallel but 1-ready is a stall
  discovered at dispatch time.
