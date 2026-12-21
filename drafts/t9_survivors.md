# t9 box B survivors — rerun 50855564578

Source: GitHub Actions run 50855564578, completed/success, head
`4754ede78b4f30b2d8ebe61b693126d3777ec479`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, target
`drafts/t9_box_search.py`, args `--stage B`.
Authoritative artefact `heavy-slot-log/slot.log`, sha256
`6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b388f19f2621ec8b7`.
Peak RSS 23776 kB, elapsed_seconds 8, `EXIT:0`.

Verbatim RESULT lines:

```text
RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all
RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED cond_hash=2e91be995e2beee6 elapsed=7.9s rate=775897/s exact=1
EXIT:0
```

Verbatim SURVIVOR lines:

```text
SURVIVOR {"stage": "B2", "u": [1, -1, -1, 1, 0, 1, -1, -2, 1], "sieve_mask": 1, "status": "ok", "label": "T1", "coords": [1, 0, 1, 1], "v": ["-7", "2", "8", "-2", "-2", "-10", "-2", "12"], "ambient": [1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "selmer_sha256": "7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944", "saturation": "UNKNOWN", "sieve_hash": "2e91be995e2beee6"}
SURVIVOR {"stage": "B3", "u": [1, -1, -1, 1, 0, 1, -1, -2, 1], "sieve_mask": 1, "status": "ok", "label": "T1", "coords": [1, 0, 1, 1], "v": ["-7", "2", "8", "-2", "-2", "-10", "-2", "12"], "ambient": [1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "selmer_sha256": "7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944", "saturation": "UNKNOWN", "sieve_hash": "2e91be995e2beee6"}
```

## Reading

- **2 survivor records, 1 distinct survivor.** The B2 and B3 records are
  identical in `u`, `v`, `label`, `coords`, `ambient`, hashes and status;
  only `stage` differs. Quote as one distinct D1 candidate rediscovered
  in overlapping substages, never as two independent D1s.
- Coefficients are low-to-high. Distinct candidate:
  - `u = 1 - y - y^2 + y^3 + y^5 - y^6 - 2y^7 + y^8` (deg 8)
  - `v = -7 + 2y + 8y^2 - 2y^3 - 2y^4 - 10y^5 - 2y^6 + 12y^7` (deg 7)
  - `label=T1`, `coords=[1,0,1,1]`, `status=ok`, `sieve_mask=1`
  - ambient support `{0,2,4,5,6,8}`
  - `selmer_sha256=7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`
  - `saturation=UNKNOWN`
- Checkpoint in artefact (final substage only):
  `{"stage": "B3", "scanned": 5764794, "survivors": 1, "ts": 1797873342.407437, "deg_done": 8}`

## Ceiling, labels whole

t9 remains GRH-conditional (`GRH=1`), `s=4`, `cond1=0` as printed
(pre-enlargement), saturation UNKNOWN. This extraction alone claims no
cond1 repair and closes no curve/leaf. Next artefact: exact re-verification
record for this distinct `(u,v)` bound to this slot.log, then enlarged
Gamma=<D0,D1> cond2 gate/driver. Nothing uploadable.

## Friction footer

- Trouble: `survivors=2 target_hits=2` counts records across overlapping
  B2/B3 substages; the distinct survivor count is 1. Rule: survivor
  acceptance deduplicates on `(u,v,coords,label)` before any
  "two hits" quote; RESULT counts are records, not distinct divisors.
- Trouble: previous run lost survivor identities to the artefact copy
  glob (`.jsonl` not copied); this rerun prints SURVIVOR lines into
  `slot.log`, which is authoritative. Rule: hit-bearing acceptance
  requires survivor identities verbatim in an uploaded artefact file.
- Measure: next t9 artefact is the exact-verifier/enlarged-cond2 gate
  log naming this `(u,v)` and coords T1, 0 new survivor-count sheets.
