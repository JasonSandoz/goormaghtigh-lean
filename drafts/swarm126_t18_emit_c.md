# swarm126 — t18 emit C1–C7

Ran (no Lean, no GHA, no git):

```bash
cd ~/workspace/goormaghtigh-lean
python3 drafts/t18_chunk_gen.py          # EMIT PASS, EXIT:0
python3 drafts/t18_chunk_gen.py --check  # CHECK PASS, EXIT:0, no "absent" lines
```

Emit wrote 8 B chunk files + manifest + 7 C shape files (k=1..7; C0
untouched). `--check` all ok: 2048×37, JSON row equality, sorted,
Nodup, per-chunk im=pi, reconstruction, 28/28 disjoint, shape
round-trip/theorem names, C0 rows/names, and on-disk byte-match for
B0–B7 and C1–C7. Full-list canon sha256
`8f35bbb44b479c32b64fc0a5f351dd480eb9de0c36ac0b97702fd45edb1f4849`
(both pi/im, unchanged).

## C1–C7 vs swarm125 sheet — all exact (bytes + sha256)

| file | bytes | sha256 | vs swarm125 |
|---|---|---|---|
| `swarm121_t18_shape_chunk1.lean` | 132435 | `c26c40c982389a04ef05bfe916b09fbe1ae9154bfabfa070ed8c2819638ba4d2` | match |
| `swarm121_t18_shape_chunk2.lean` | 132435 | `3c7a178adf2a2f91c4759be76bd442a0cc6d1a2f804dd93f9b603cc90db92a05` | match |
| `swarm121_t18_shape_chunk3.lean` | 131924 | `7ff164dcd1d1b4ea801d6f979db0da081771d54554ab10a53e4ea7450ffab9d7` | match |
| `swarm121_t18_shape_chunk4.lean` | 132437 | `65aa7d8ed2dec4f8dff96b8fb0963fed202cb16c3506017c9213e14c7075560b` | match |
| `swarm121_t18_shape_chunk5.lean` | 131925 | `4f7ceccb2e91a034856f54e560533cd02414341467b3a341aa7b9efc40b8ba3a` | match |
| `swarm121_t18_shape_chunk6.lean` | 131925 | `a2a9c987638e0c7829ddeec8285f0e7e269c3a284e5f472868c106faeca5fe34` | match |
| `swarm121_t18_shape_chunk7.lean` | 131413 | `ad578480b95dc45f6cd79cb556cfa46192e8e71b91c4877e4118847954961a5e` | match |

## C0 unchanged

`swarm121_t18_shape_chunk0.lean`: sha256
`afced44ca38231597b711b050aa6851ee52589b30173ca0fdc2e06acb8ab2e91`
before and after, 133161 bytes, mtime unchanged
(2026-12-22 11:16:18 UTC). B0–B7 chunk files and
`swarm122_t18_chunk_manifest.json` also byte-identical to pre-emit
hashes (rewritten with identical content).

Gate reminder (swarm121/125): C1–C7 on disk does not clear dispatch —
still gated on A1/B0/C0 pilot pricing the 256-row Nodup
`decide +kernel`; no Lean truth/cost claimed here.

RESULT: C1–C7 emitted, hashes exact vs swarm125, C0 unchanged,
EMIT PASS / CHECK PASS, EXIT:0 / EXIT:0.

## Friction footer

- Slowed by: nothing; emit+check ~3 s total.
- Guessed: nothing; expected hashes taken verbatim from
  `drafts/swarm125_t18_bc_gen.md`, C0 pre-hash/mtime captured before
  emit for the unchanged proof.
- Rule that would help: none new — swarm125's "next" command block
  was exactly sufficient; keep that pattern.
