# swarm122 — t18 chunk generator (implements swarm121 resplit §2/§4)

Status: generator written + `--check` run only. No Lean, no GHA,
no git. Chunk `.lean` files are NOT emitted by `--check`; main
emits them with the default mode when dispatching pilot B0/C0.

## Inputs (pinned)

- Source literals: `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
  - `pi2Gamma18Enlarged` def line 1777, rows lines 1779–3826
    (2,048 rows × 37 `Bool`, one row per line).
  - `imSigma18` def line 3831, rows lines 3833–5880 (same shape).
- Hash pins: `drafts/swarm111_t18_orbit_cond2_verify.json`,
  `slices.18.pi2_sha256` = `slices.18.im_sigma_sha256` =
  `a5bacb3458c1620a5bb47fb7a76067bb5b1cd99cc802c46c080ac9691c37d71b`,
  with `pi2_enlarged`/`im_sigma` row data in the same JSON, so the
  generator can check parsed Lean rows against JSON rows directly
  (order-sensitive), not just against a hash of unknown encoding.

## Generator: `drafts/t18_chunk_gen.py`

- Parses the two literals by locating each `def <name>` and reading
  the bracketed row list that follows (row = `[true|false, …]`);
  asserts exactly 2,048 rows × 37 entries, entries ∈ {true,false}.
  No hand-copied rows; row order preserved verbatim.
- Default mode emits 8 chunk files
  `drafts/swarm122_t18_chunk{k}.lean` (k=0..7), each containing
  `pi18_{k}` and `im18_{k}` = rows 256k…256k+255 of the respective
  literal (256×37 each), plus
  `theorem eq_chunk{k} : im18_{k} = pi18_{k} := by decide +kernel`
  (swarm121 target B{k}), and a manifest
  `drafts/swarm122_t18_chunk_manifest.json` with per-chunk row
  counts and SHA-256 hashes (canonical encoding below).
  C{k}/D targets reuse the same chunk defs; their theorems are
  not emitted here (separate spec step, avoids baking unpriced
  `Nodup`/`Disjoint` decides into the B pilot files).
- Canonical hash encoding: SHA-256 of the UTF-8 string of rows
  joined by `\n`, each row its 37 bits as `0`/`1` characters,
  with a trailing `\n`. Applied per chunk (pi and im separately)
  and to each full 2,048-row list. This encoding is ours, defined
  here; it is not claimed to match the swarm111 JSON pin encoding
  (checked separately by direct row comparison to JSON data).
- `--check` mode (the only mode run in this slot): parse + build
  chunks in memory, write nothing. Verifies:
  1. counts 2,048×37 for both literals; 8 chunks × 256 rows;
  2. concatenation of chunks reconstructs each literal exactly;
  3. parsed pi rows == JSON `pi2_enlarged` rows and parsed im rows
     == JSON `im_sigma` rows (order-sensitive, bit-exact);
  4. per-chunk pi vs im equality (list equality, order-sensitive);
  5. global Nodup of each list and pairwise chunk disjointness
     (Python-side, prices swarm121 C/D feasibility);
  6. row sortedness (lexicographic) of each list — if sorted, the
     D disjointness targets can be replaced by a sortedness bridge
     per swarm121 §2;
  7. if chunk files/manifest already exist on disk, they match the
     in-memory emission byte-for-byte (absent = reported, not error).
  Prints per-chunk hashes/counts and a final `CHECK PASS/FAIL`,
  exit 0 iff all checks pass.

## Results (--check run, EXIT:0, CHECK PASS)

- Both literals parse as 2,048×37; parsed rows are bit-exact,
  order-sensitive equal to the JSON `pi2_enlarged`/`im_sigma` rows
  (stronger than matching the `a5bacb34…d71b` pin hashes, whose
  encoding is not reproduced here — canonical full-list hash below
  is a different encoding of the same rows).
- `pi2Gamma18Enlarged` and `imSigma18` are equal **as ordered
  lists**, hence per chunk: every `eq_chunk{k}` is a true
  256-row literal equality, no permutation hidden anywhere.
- Both lists are lexicographically sorted and Nodup; pi chunks are
  pairwise disjoint (28/28 pairs, Python-side). Sortedness means
  swarm121's D0–D6 disjointness targets can be replaced by a
  sortedness bridge (chunk-internal sortedness + 7 boundary
  comparisons) if main prefers — not assumed, now measured.
- Full-list canonical SHA-256 (both lists, identical):
  `8f35bbb44b479c32b64fc0a5f351dd480eb9de0c36ac0b97702fd45edb1f4849`
- Per-chunk canonical SHA-256 (pi = im in every chunk, 256 rows each):

  | k | rows | sha256 |
  |---|---|---|
  | 0 | 0–255 | `106b5c13c5584948d46258f15e33c25772ab08a99bfb98797ee1a3d70e5b5272` |
  | 1 | 256–511 | `a1d5147bfb31f0d6e2ed7ad5c38c0aa64c2d0fac34705d36ce532673ab17253b` |
  | 2 | 512–767 | `a17d2d978a3126046f8c422b7584d4eb745937b3076eea61ca25082862d37f7f` |
  | 3 | 768–1023 | `1334d9849c5352e6180c87afb5d12f797dd288242f74358e36e66fc4dfff1983` |
  | 4 | 1024–1279 | `ccc61008ae9506aca8e01036e723539786386cee9ea602805b033d1a8b8dc1a4` |
  | 5 | 1280–1535 | `98a1f0987f16ac08cf796df8f733dbe0e190ec5431e15cb23dcba4c8def15674` |
  | 6 | 1536–1791 | `113328fc7274063550481ef08e653eb7865d8bc72c50b89fa37995d8a29a5467` |
  | 7 | 1792–2047 | `fa7b22592690f3fc8a5d97425a8263ba57f25cf9bced72e3fcb900cac8552f45` |

- Chunk `.lean` files deliberately not emitted (`--check` only, per
  slot brief); default mode emits them + manifest when main
  dispatches pilot A1/B0/C0. No Lean/GHA/git run; nothing here
  closes or re-prices t18 mathematically.

## Friction footer

- Slowed by: one unbounded `sed`+`cat` inspection dumped ~1.3 MB
  of literal/JSON into the tool result (truncated by runtime);
  recovered by switching to Python summary probes. Rule: never
  `sed`/`cat` ranges of the swarm111 monolith or its verify JSON —
  probe with a script that prints shapes/hashes only.
- Guessed: nothing load-bearing; parser asserts the exact
  one-row-per-line format and would fail loudly otherwise. The
  swarm111 JSON pin-hash encoding was not reverse-engineered —
  direct row comparison against JSON data made it unnecessary.
- Rule that would help: generators that split literals should
  always ship a `--check` that compares against the producer JSON
  rows (not just hashes) and reports sortedness/disjointness, since
  that one measurement can delete whole target classes (here D).
