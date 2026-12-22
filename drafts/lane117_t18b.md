# lane117-2 — t18 B wave harvest: B0–B7 = 8/8 PASS

Verdict: H2 still OPEN, closes=0, delta_paid=0. This harvest closes
the t18 B group (eq_chunk0–7) only; C nodup_pi, saturation, Coleman
fusion and assembly remain owed. No redispatch was needed (no
vacuous/infra/genuine B failure).

RESULT lane117_t18b B_wave=8/8 B1-B7_EXIT:0_at_b314a9f B0_EXIT:0_at_7a4d9f3 redispatch=none closes=0 delta_paid=0 EXIT:0

## Verification (artifact slot.log target+head+EXIT binding)

All 22 wave-1 runs identified by slot.log `target:` (not assumed
from dispatch order). B runs, head
`b314a9f0eae6c5510b9d923a23749f57119fcc8b`, kind=lean,
`timeout 720 lean -j1 -s65536` (inner720/timeout15 per lane116):

| chunk | run id | target | elapsed | slot.log |
|---|---|---|---|---|
| B0 | 51140591008 | drafts/lane114_t18_b0.lean (head 7a4d9f3) | 8s | EXIT:0 |
| B1 | 51148263484 | drafts/lane116_t18_b1.lean | 7s | EXIT:0 |
| B2 | 51148281493 | drafts/lane116_t18_b2.lean | 7s | EXIT:0 |
| B3 | 51148300400 | drafts/lane116_t18_b3.lean | 7s | EXIT:0 |
| B4 | 51148317350 | drafts/lane116_t18_b4.lean | 6s | EXIT:0 |
| B5 | 51148334583 | drafts/lane116_t18_b5.lean | 7s | EXIT:0 |
| B6 | 51148355443 | drafts/lane116_t18_b6.lean | 4s | EXIT:0 |
| B7 | 51148367489 | drafts/lane116_t18_b7.lean | 7s | EXIT:0 |

Each B1–B7 proves `eq_chunk{k} : im18_{k} = pi18_{k}` by
`decide +kernel` with the lane116 `maxRecDepth 10000` fix — the
lane114/115 maxRecDepth failure is discharged at ~B0 cost (4–7s,
~0.95GB RSS), far under the 720s cap. No errors/warnings in B
slot.logs. Note: heavy-slot.yml never emits a `RESULT` line into
slot.log (workflow inspected); acceptance binding is
target+head+EXIT:0, which all 8 satisfy. The RESULT line above is
this report's.

## Rest of wave 1 (identification only, other lanes own these)

- 51148214964 `lane116_t17_bridge.lean` failure exit 143 (SIGTERM,
  slot ~146s), no artifact.
- 51148230432 `lane116_t17_axioms.lean` failure exit 143 (SIGTERM,
  slot ~97s), no artifact.
- 51148246381 `lane116_poitou.lean` EXIT:0 8s (axioms propext/
  Classical.choice/Quot.sound).
- C0–C7 shape 51148382244/51148403205/51148419423/51148437301/
  51148455847/51148473355/51148489254/51148504584: all EXIT:0, 4–6s.
- A1 inv_eq 51148525044 EXIT:0 7s; inv_len 51148539183 EXIT:0 4s;
  mem_lemma 51148556650 EXIT:0 1s; assembly 51148574359 EXIT:0 9s.
  (Inverse-witness route worked; wave-3 direct chunks unnecessary.)

So t18 remaining from lane116 plan: wave-2 C nodup_pi ×8 only
(nodup_im already dropped, follows from B eq_chunk{k}).

Head moved b314a9f → 35a99e1 during harvest (parallel lane);
B bindings above are at dispatch head b314a9f as required.

## Friction footer

- Slowed by: `gh run download` of 22 artifacts filled the 512MB
  /tmp tmpfs — each heavy-slot-log artifact is ~48MB uncompressed
  (10.7MB zip) because the workflow copies all `drafts/*.log|json`
  into slot-out. Recovered by streaming `unzip -p slot.log` from
  the artifact zip via `gh api`, one at a time, deleting each zip.
- Guessed: nothing load-bearing; every B binding read from slot.log.
- Rule that would help: (1) harvest briefs should prescribe
  slot.log-only streaming extraction, never bulk `gh run download`;
  (2) heavy-slot workflow should copy only slot.log (or emit a
  RESULT line) instead of all drafts logs/json — artifact bloat
  also risks masking the binding file; (3) t17 bridge/axioms
  exit-143 pattern (~90–150s SIGTERM, no artifact) recurred —
  protected-slot/no-cancel rule still open (lane114/115/116).
