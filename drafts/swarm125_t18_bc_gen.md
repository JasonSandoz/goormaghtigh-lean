# swarm125 — t18 B+C generator: C1–C7 shape emission added

Status: `drafts/t18_chunk_gen.py` extended; `--check` run only
(CHECK PASS, EXIT:0). No Lean, no GHA, no git. C1–C7 `.lean` files
are NOT on disk yet — default mode emits them (below). Nothing here
closes t18; this removes the "C_k files still owed" stall
(swarm123/124 friction) for the post-pilot fan-out.

## Change

- New `shape_file(k, pi, im)` + default-mode emission of
  `drafts/swarm121_t18_shape_chunk{k}.lean` for k=1..7 (swarm121
  C{k} targets), from the same parsed rows as B{k}: `pi18_k`/`im18_k`
  literals (256×37, rows 256k…256k+255) + 3 theorems, all
  `decide +kernel`, no imports/`sorry`/`native_decide`, names exactly
  following the C0 pilot pattern:
  `shape_chunk{k}_lengths` (row lengths 37, list lengths 256),
  `nodup_pi_chunk{k}`, `nodup_im_chunk{k}`.
- C0 deliberately excluded from emission: the existing
  `swarm121_t18_shape_chunk0.lean` (sha256 `afced44c…b2e91`, pinned
  in swarm124) is never overwritten. `--check` instead verifies its
  parsed rows == chunk0 rows and its 3 theorem names.
- B emission unchanged: `--check` byte-matches all 8 on-disk
  `swarm122_t18_chunk{k}.lean` against in-memory emission, and the
  manifest format is untouched, so swarm123 hashes still hold.
- New `--check` coverage (all ok): per-chunk im Nodup + all row
  lengths 37 (the C{k} facts, Python-side, k=0..7); shape k=1..7
  round-trip (emitted text re-parsed, rows == chunk rows) and
  theorem-name/no-`sorry`/no-`native_decide` checks; C0 row/name
  check; on-disk C1–C7 byte-match if present (currently absent,
  reported not error). All prior checks still pass: 2,048×37,
  JSON row equality, sorted, Nodup, per-chunk im=pi, reconstruction,
  28/28 disjoint; full-list canon sha256 `8f35bbb4…4849` unchanged.

## Expected C1–C7 files (in-memory emission; verify after emit)

| file | bytes | sha256 |
|---|---|---|
| `swarm121_t18_shape_chunk1.lean` | 132435 | `c26c40c982389a04ef05bfe916b09fbe1ae9154bfabfa070ed8c2819638ba4d2` |
| `swarm121_t18_shape_chunk2.lean` | 132435 | `3c7a178adf2a2f91c4759be76bd442a0cc6d1a2f804dd93f9b603cc90db92a05` |
| `swarm121_t18_shape_chunk3.lean` | 131924 | `7ff164dcd1d1b4ea801d6f979db0da081771d54554ab10a53e4ea7450ffab9d7` |
| `swarm121_t18_shape_chunk4.lean` | 132437 | `65aa7d8ed2dec4f8dff96b8fb0963fed202cb16c3506017c9213e14c7075560b` |
| `swarm121_t18_shape_chunk5.lean` | 131925 | `4f7ceccb2e91a034856f54e560533cd02414341467b3a341aa7b9efc40b8ba3a` |
| `swarm121_t18_shape_chunk6.lean` | 131925 | `a2a9c987638e0c7829ddeec8285f0e7e269c3a284e5f472868c106faeca5fe34` |
| `swarm121_t18_shape_chunk7.lean` | 131413 | `ad578480b95dc45f6cd79cb556cfa46192e8e71b91c4877e4118847954961a5e` |

## Next (main only)

```bash
cd ~/workspace/goormaghtigh-lean
python3 drafts/t18_chunk_gen.py          # B0-7 + manifest + C1-7 (C0 untouched)
python3 drafts/t18_chunk_gen.py --check  # expect CHECK PASS, no "absent" lines
sha256sum drafts/swarm121_t18_shape_chunk{1,2,3,4,5,6,7}.lean  # vs table above
```

Gate unchanged (swarm121 §3): do not dispatch C1–C7 until the
A1/B0/C0 pilot prices the 256-row Nodup `decide +kernel`; C0
>~10 min or OOM ⇒ re-chunk 16×128 instead of fanning out. Dispatch
(when gated through) is per-file `heavy-slot.yml`,
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT in
slot.log required.

RESULT: generator extended, CHECK PASS EXIT:0 (Python only; Lean
truth/cost of the C{k} decides is what the C0 pilot prices).

## Friction footer

- Slowed by: nothing; extension + check <1 s. Main design choice was
  protecting the pinned C0 pilot file from regeneration.
- Guessed: C1–C7 header wording (new, generator-stamped, unlike
  C0's hand header — hence C0 checked by rows/names, not bytes);
  theorem packaging/names copied from C0 so assembly cites one
  uniform pattern for k=0..7.
- Rule that would help: when a pilot file is hand-emitted ahead of
  its generator, the generator slot should land in the same swarm
  round (swarm123/124 friction, now closed for B+C) — and generators
  must never silently overwrite a hash-pinned pilot artefact.
