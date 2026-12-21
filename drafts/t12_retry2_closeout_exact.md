# t12 retry2 closeout — exact light procedure on EXIT (swarm38 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This is slot 0
of `drafts/next_serial_slot_order.md`, re-pointed from retry1 to
retry2: light grep/Python only, run by main immediately when
retry2 exits, before any heavy slot. It gates t14's price; it
must not be deferred behind Lean L1 or a CAS tree.

## 0. State at writing (measured 2026-12-20T12:12:17Z)

- Retry2 log `drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`:
  START 2026-12-20T12:11:32Z, IN-RUN main-held (detached died
  twice at parent run end: attempt1 pid857206, retry1 pid858373,
  last_write 2026-12-20T12:10:29Z, no RESULT/no EXIT either time).
  GRH-conditional diag-not-prod, cap1800, gp-timeout600,
  N=5700/5710, s=kerDim=7, T=56, reps=[4,8,12,16,20,24,28,32],
  loss_budget=5644. Header shas: driver
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
  Hilbert gp
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
  Selmer `drafts/t12_selmer_fast_v3.json`
  `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
  Launch memory: avail 337Mi, swap 335Mi/1.0Gi used, RAM 7.8Gi.
- At writing: 31 lines, 22 NODE lines, last line
  `NODE stage=halve rep=4 depth=0 … role=input` — still depth 0.
  **No RESULT, no EXIT, no t12 export yet** (`drafts/stoll_q_t12*`
  absent). Nothing below is a result; every number is extracted
  on exit by §1–§3 verbatim. Partial losses in attempt1/retry1/
  retry2-so-far are censored data, never an Lmax.
- Expected export on success (priced name,
  `drafts/t12_v7_diag_reprice_after_t11.md` §3):
  `drafts/stoll_q_t12_diag_v7_n5700_export.json`. If a different
  export name appears, stop and record it — do not guess which
  file the verifier should read.

## 1. RESULT/EXIT grep (first, before anything else)

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/halving_t12_diag_v7_n5700_retry2_20261220.log
grep -E '^(START|RESULT|EXIT)' "$LOG"; echo "grep_exit=$?"
tail -n 5 "$LOG"; free -h; date -u +%FT%TZ
```

Acceptance shape (drift on any token = stop, §4):

```
RESULT stoll_q t=12 s=7 cond2=1 tag=q_computed depth=<d> |Y|=<n> N=5700/5710 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
```

- Missing RESULT = failure regardless of EXIT (incl. EXIT:0).
- `GRH≠1` = provenance break, stop; never quote as upgrade.
  Every t12 quote carries **GRH-conditional** (certifyMode=0/
  certifyResult=0; t9–t12 certify EXIT:124 @900s on record),
  diag-not-prod, Stage-1 not true-Ann.
- Record avail/swap at exit next to the launch values (§0):
  first memory/wall-clock datum at N≥5700, s≥7; it is the only
  evidence for whether t14 N=6680/s=6 fits the same envelope
  (`next_serial_slot_order.md` §3). Mid-run avail below the
  300Mi launch gate is envelope data, not a gate violation.
- Diag RESULT alone closes neither t12, Branch A, nor H2:
  no cond2 claim until §2 verifier ok=1, and even then only
  GRH-conditional Stage-1/halving wording.

## 2. Q-verifier (same slot, new log, never overwrite)

Only if §1 shape passes and the export exists:

```bash
cd ~/workspace/goormaghtigh-lean
EXP=drafts/stoll_q_t12_diag_v7_n5700_export.json
VER=drafts/stoll_q_t12_diag_v7_n5700_retry2_verify.log
test -e "$EXP" || { echo "STOP: export absent"; exit 1; }
test ! -e "$VER" || { echo "STOP: $VER exists; pick a new name, never overwrite"; exit 1; }
{ sha256sum "$EXP"
  echo "CMD python3 drafts/stoll_q_verifier.py $EXP drafts/t12_selmer_fast_v3.json"
  python3 drafts/stoll_q_verifier.py "$EXP" drafts/t12_selmer_fast_v3.json
  echo "VERIFY_EXIT:$?"
} > "$VER" 2>&1
cat "$VER"
```

Expected (t11 verify2 shape, `drafts/stoll_q_t11_diag_v7_verify2.log`):

```
RESULT stoll_q_verifier t=12 s=7 rankSigma=7 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

`consistent=1 ok=0` (honest cond2=0) and `consistent=0`
(malformed/contradictory) are different failures — quote which
one verbatim; both flip the order (§4), neither is retried by
re-running the verifier.

## 3. Lmax extraction (both stability trees, all stages)

Definition (t11 precedent, `drafts/t11_prod_price.md` §1):
Lmax = max NODE `loss_from_N` over the whole log (both trees;
loss is N-independent, so 5700/5710 tables should agree).
Report per-depth, per-stage, and the argmax node:

```bash
cd ~/workspace/goormaghtigh-lean
python3 - drafts/halving_t12_diag_v7_n5700_retry2_20261220.log <<'EOF'
import re, sys, math
rows = []
for line in open(sys.argv[1]):
    if not line.startswith("NODE "):
        continue
    d = dict(re.findall(r"(\w+)=([^\s]+)", line))
    if "loss_from_N" in d and "depth" in d:
        rows.append((int(d["loss_from_N"]), int(d["depth"]),
                     d.get("stage", "?"), line.strip()))
assert rows, "no NODE loss rows: censored log, no Lmax"
L = max(r[0] for r in rows)
print(f"nodes={len(rows)} Lmax={L}")
for dep in sorted({r[1] for r in rows}):
    print(f"depth {dep}: {max(r[0] for r in rows if r[1] == dep)}")
for st in sorted({r[2] for r in rows}):
    print(f"stage {st}: {max(r[0] for r in rows if r[2] == st)}")
print("argmax:", next(r[3] for r in rows if r[0] == L))
print(f"binding min_abs_prec at N=5700: {5700 - L} (floor T=56, budget 5644)")
print(f"t12 prod forecast Np=ceil10(56+{L}+15)={math.ceil((71 + L) / 10) * 10}")
print(f"t14 N_final=max(6680, ceil10(64+1.3*27/23*{L}))="
      f"{max(6680, math.ceil((64 + 1.3 * 27 / 23 * L) / 10) * 10)}")
EOF
```

Record into the status sheet same turn: RESULT line, EXIT,
verifier RESULT + VERIFY_EXIT, export sha256, depth, |Y|,
per-depth/per-stage Lmax table, argmax node, exit memory.
Then fold the one-line gate outcome into
`drafts/next_serial_slot_order.md` slot 0 (see Friction).

Derived prices (formulas pre-registered; substitution only):

- t12 prod forecast `Np = ceil10(56 + Lmax + 15)`, pair
  Np/Np+10 — forecast until a prod sheet + main/Jason decision;
  diag is never relabelled prod.
- t14 diag `N_final = max(6680, ceil10(64 + 1.3·(27/23)·Lmax))`
  (`drafts/t14_diag_queue_exact.md` §2 gate 1): 6680 stands iff
  **Lmax ≤ 4335**; repriced number governs above that; crosses
  the 8000 ceiling iff **Lmax > 5200**.

## 4. Order flips (pre-registered, from next_serial_slot_order §2)

Baseline on full pass (§1 shape + EXIT:0 + verifier ok=1 +
measured Lmax): **L1 → t14 diag at N_final → t11 prod
Np=4030/4040**, each launch separately authorised, memGate
avail ≥300Mi rechecked fresh at each CAS launch.

- **EXIT:4 / censored loss / stable=0 / no RESULT / cond2=0 /
  verifier ok=0:** t14 cancelled as priced — no downstream N
  inherits from a censored loss. Order becomes
  **L1 → t11 prod → t14 reprice decision** (fresh main/Jason
  call; t12 next N ≥ ceil10(3/2·5700)=8550 or worst-reps alone,
  per `drafts/cond2_remaining_queue.md` §2). t12 diagnosis is
  light reading riding along, not a serial slot. If retry2 died
  with no EXIT (third parent-run death), it is a dead attempt:
  named retry3 with fresh log/export names + PRIOR_ATTEMPT line,
  never relaunch over the same filenames.
- **4335 < Lmax ≤ 5200:** t14 runs at the repriced N_final
  (≤8000, inside ceiling, no new Jason decision); order
  unchanged. Never trim the 1.3 factor to fit 6680.
- **Lmax > 5200 (N_final > 8000):** t14 needs its own explicit
  Jason ceiling decision for that exact N_final, recorded as
  `jasonCeiling=<ref>` in its START header before launch; until
  then **t11 prod takes slot 2** and t14 waits.
- **Depth ≠ 4 or constancy split:** stop the t14 queue for
  reprice (`t14_diag_queue_exact.md` gate 1); L1 unaffected.
- **L1 pin drift / matrix red:** L1 re-queues; t14 (if slot-0
  gates passed) takes the next slot — CAS lane not held hostage.
- **Main/Jason judge t11 diag+verifier sufficient:** t11 prod
  slot dropped, not deferred; record the decision.

## 5. What this closeout does not do

No curve, Branch, or H2 closure; no prod claim; no GRH removal;
no Coleman true-Ann; no Lean instantiation. It produces exactly
four things: verified RESULT/EXIT, verifier verdict, measured
Lmax, and the resulting slot order. Nothing committed/pushed/
submitted without Jason approval.

## Friction

- Friction: slot 0 was written against retry1
  (`next_serial_slot_order.md`) and retry1 died with no
  RESULT/EXIT, so the closeout target silently moved to retry2
  with no sheet naming the new log/export/verifier names — this
  file is that re-pointing, done by hand. Rule candidate: every
  retry launch header names its closeout sheet (or "closeout:
  <sheet> §N, log name substituted"), so a dead attempt never
  orphans the procedure written for it.
- Friction: three attempts, two parent-run deaths, zero RESULTs
  so far — detached CAS does not survive parent run end, yet
  each relaunch re-derives names/gates from prose. Rule
  candidate (already in retry2 header, keep): IN-RUN main-held
  for any tree expected to outlive the launching run, with
  PRIOR_ATTEMPT line citing pid/last_write/no_RESULT_no_EXIT.
- Guessed: export filename (priced name; §0 stop-if-different
  covers drift); depth=4 expectation in §4 flip (t11 anchor,
  not a t12 measurement); verifier RESULT token order (t11
  verify2 shape). Acceptance gates rest on measured tokens,
  not these guesses.
