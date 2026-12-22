# swarm132 t16-shards-emit

Command (emit only; no GP shard run, no dispatch):

```sh
python3 drafts/bddf_t16_shards.py --t 16 --index 32768
```

Pre-check: `drafts/bddf_t16_shard*.gp` count was 0 (script is
refuse-overwrite). Repo head at emit: `3204691`.

Output (verbatim RESULT line):

```
RESULT bddf_t16_shards_emit t=16 index=32768 lo=0 cutoff=6000000 shards=32 width=187500 A=65 B_taper=60 ceiling=55.9937 W_S=9.1879288114 gp_run=0 certified=0 delta_paid=0 grh=1
EXIT:0
```

Independent verify: count=32, names exactly
`drafts/bddf_t16_shard{0..31}.gp`, contiguous bounds
`(187500k, 187500(k+1)]` for k=0..31 partitioning `(0,6000000]`,
cutoff=6000000 in every header, `UNRUN` in every shard,
total_bytes=66798. All 32 shards + `drafts/bddf_t16_shards.py`
are untracked (`??`) — parent must push before any GHA dispatch
(wrong-ref runs are vacuous; require RESULT+EXIT in slot.log).

| shard | lo | hi | bytes | sha256 |
|---:|---:|---:|---:|---|
| 0 | 0 | 187500 | 2058 | a0fa9f3145e1b5dd82da5e36518c3fdb6be703650fb61ba457158c09e35a7364 |
| 1 | 187500 | 375000 | 2078 | c17df504f6512364dab008d477f7b766f7b4e7ef7c889bd2107aeca5a1a98c95 |
| 2 | 375000 | 562500 | 2078 | d3b0ee0b2c9a28758473fbce13aaf210fb6f27b619d76012f57cca40d9594be5 |
| 3 | 562500 | 750000 | 2078 | 837968e98ebe67c52698e1a529a0f04f269c434232534eb7a5227791f7c2ecfa |
| 4 | 750000 | 937500 | 2078 | 2133d6f6319ad49592accd17fcce74df906a861097683c362ac08adf86c9fab4 |
| 5 | 937500 | 1125000 | 2082 | 72566acbce04b97fe7473dc8f3319c22362272b1b50cefbc36a36c48eaac102a |
| 6 | 1125000 | 1312500 | 2086 | d440aea1a94e4ac457eb303fa4d81cb7e173eebdef0d9417d878a090550f6ca0 |
| 7 | 1312500 | 1500000 | 2086 | 6c7e0a3e507374b248898eb12929bce2e460e3de0b3639f1296e6e8dff384e51 |
| 8 | 1500000 | 1687500 | 2086 | 4c4768ffb5f4db9107c25525e5f5d17bdd6831eea8e2d5556356349b912665fc |
| 9 | 1687500 | 1875000 | 2086 | a3236745311b29e813ae35bcffb68bddc3d23697bd50b4bf60e9adb9ceade360 |
| 10 | 1875000 | 2062500 | 2091 | 6a9007e2c289e45ccaa757ad6c70cd1390ea3774410b747aceb9db6afe331563 |
| 11 | 2062500 | 2250000 | 2091 | 40bb13329aaabb935c4fabc58c0280b0c537259f27e9937ff7d170704c873053 |
| 12 | 2250000 | 2437500 | 2091 | 3ea1f50302ea8de2089f4166d01ddd6f1e88cb8e6ca4e944f24e67b0b7746c8c |
| 13 | 2437500 | 2625000 | 2091 | fb618f5617e1e3cf68f09b3db31e1d3911dcc1d0d18312db92584144bbd94609 |
| 14 | 2625000 | 2812500 | 2091 | 175463473fc5aa5d607119f6a8846cbff0989eb4d36d306d3903b6a91030471f |
| 15 | 2812500 | 3000000 | 2091 | 4e303ac5018a8a040ee4b801a477c317238f5f077bee230f666f14e4e3e32a10 |
| 16 | 3000000 | 3187500 | 2091 | 224289bf734cc86efeaa58992fad59d9f65fda1278b106512c152623dd818b48 |
| 17 | 3187500 | 3375000 | 2091 | 0dc65d816f0305b6d80eaf24f8e8c6a520a70f7f1be87122da52d5ee1973e1b2 |
| 18 | 3375000 | 3562500 | 2091 | d414312dd28095ff6ea02105da43f0d0e8fc413c201e5ad80f7c1dbb73f29dd1 |
| 19 | 3562500 | 3750000 | 2091 | f4b02c52daddbbd558fc849b20e90047a0391d4cffd4e0ee0ef9fb6657294ea9 |
| 20 | 3750000 | 3937500 | 2091 | 0d1a74dd1d55091f80ad8d0da1e73dac77dd17a14d2521ba984cc7e6fe539f31 |
| 21 | 3937500 | 4125000 | 2091 | 4cc40071c9e4e4f5dbc27f9ffa13d2d5cc100aa7b963d3a4b02b029d17fbac35 |
| 22 | 4125000 | 4312500 | 2091 | e42e2dd0bab5dff3a4c2efd5791bc2542a8f8fde78047ce0fa2849d9279eea0b |
| 23 | 4312500 | 4500000 | 2091 | e29060f2fc8e4ae923ea50de6e97e8ca6d60cbd3ac349864874fce07935b4f1d |
| 24 | 4500000 | 4687500 | 2091 | 6bcf3b630bb17f2d82615bc670c4ef68360994bd44d53b67e1573ab3d49afa8c |
| 25 | 4687500 | 4875000 | 2091 | 0452c782d17759ac2e9e4bd5c37a72d7de50a6f19d97fb1bd1b98197950c2f74 |
| 26 | 4875000 | 5062500 | 2091 | ed48f44da3660f6f67825ee08929a17cfeeec2248dddea7559144f797c224d6b |
| 27 | 5062500 | 5250000 | 2091 | 381f09e9ebe63b5ed33297b256c3cb11ef0280cd72201b28d67a8fbad9233039 |
| 28 | 5250000 | 5437500 | 2091 | 542bf7250bfc4b380cc367325a36f8097c092f8b20e62f1fae0364b3a42fbce5 |
| 29 | 5437500 | 5625000 | 2091 | ab26a08f1915d6fccdebbd5d8f2e5704b5f2b08d19863118d36ff26e9125ae7f |
| 30 | 5625000 | 5812500 | 2091 | f61790956a0c2eed99d38ac9dcdb154cc255bf931cc6f96dea1e39696e4271a0 |
| 31 | 5812500 | 6000000 | 2091 | 5e360d004d05d8c2ea528c5b987a38b2b296e2d851471666776ed7ce3ff897e5 |

Labels unchanged: GRH ambient, delta_class<=5 OPEN,
delta_paid=0, certified=0, closes=0. Emit alone buys no margin;
acceptance needs all 32 shard logs exact-verified
(`--t 16 --index 32768 --verify-log ...`), deduped, margin
incl-all-S >= +1.0 (priced +2.2168) per script docstring.
No extension beyond frozen B0=6000000 in-cap.

Friction: none in emit itself (0.5s, refuse-overwrite clean
because count was 0). Standing traps carried forward: (1)
verifier must carry `--t 16 --index 32768` explicitly — index
defaults only for t=12, omission looks like mass UNVERIFIED;
(2) shards are untracked, so dispatch before push is vacuous;
(3) shard logs priced ~7-10 MB each (~250 MB total) — check
artifact retention before dispatch, producer logs are the
witness record.
