# t5 N=1400 gate audit — GO, with command fixes (swarm16 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Audits
`drafts/t5_diag_reprice.md` (one diag at N=1400, cap 900s) against
`drafts/t5_halving_queue.md`, `drafts/t5_disk_pin.md`, agents.md
brief-checklist item 6 + swarm15 saturated-loss rule, and the
three EXIT:4 logs `halving_t5_diag_v6_n{460,500,590}_20261220.log`.

**Verdict: GO for exactly one diagnostic rung at N=1400, cap
900s outer / `--gp-timeout 300`, main agent only, one heavy CAS
at a time — but run the corrected command in §3, not the
reprice sheet's block verbatim.** The pricing, cap, disk, pins,
and stop rules all pass (§1–§2); the sheet's command block has
five logging/gate gaps (§2, rows 8–12) that the corrected block
closes without changing N, cap, config, or claim scope. No Jason
cap decision is needed: no cap is extended. The queue's
"max 2 diag reruns" is not silently waived — see row 2.

## 1. Pricing audit (recomputed from logs, not the sheet)

- Hidden loss at N=590 failure (rep32, depth1): deg_w=4 leading
  coeff `abs_prec=-26` ⇒ L ≥ 590−(−26) = **616**, vs budget
  N−T = 562. Saturated (`loss_from_N ≥ N−T`), so agents.md
  swarm15 rule applies: next N ≥ ceil10(3/2·590) = **890**, or
  worst-reps probe; fixed-guard `Lmax+T+60` banned. N=1400
  satisfies the multiplicative jump with room; it is also priced
  from the per-(rep,depth) table (616 + 2×216 max observed
  double increment + T=28 + ~324 headroom = 1400, budget 1372),
  exactly the form the rule demands. The deg_w=3 loss 322 is a
  rejected candidate and correctly excluded from pricing.
- Arithmetic checks: rep16 d1 double−d0 double = 499−283 = 216;
  rep32 ≥ 616−405 = 211; forecast Lmax ≲ 616+432 = 1048 is a
  forecast (t6 tree shape, depth 4), not a bound — N=1400
  tolerates it being wrong by ~324 bits, and an EXIT:4 there
  falsifies the shape forecast and stops for reprice (sheet §4),
  with no automatic ladder. That stop is load-bearing: this GO
  is for one rung only.
- Runtime vs cap: the three failed t5 rungs each finished in
  seconds (START 09:28:52/09:29:19/09:29:29Z, sequential);
  t8 diag N=1400 (g=7, incl. 1400/1410 stability pair) ran
  09:11:53Z→mtime 09:16:51Z ≈ 298s under the same 900s cap;
  t6 N=600 ≈ 47s. t5 at g=4, same reps/depth shape, N=1400 is
  credibly inside 900s; if not, EXIT:124 = record + diagnose,
  never extend (queue §1/§5). Overshoot in N is cheap here;
  undershoot costs a whole heavy slot per node (sheet §2.3) —
  the asymmetry argument stands.

## 2. Caps / rules checklist

| # | Rule (source) | Proposal | Verdict |
|---|---|---|---|
| 1 | Cap pre-registered, expiry never silently extended; beyond-cap = Jason decision (queue §1, agents.md) | 900s / gp 300, unchanged from queue diag slot; expiry gated record+diagnose | PASS — no Jason decision needed |
| 2 | Max 2 diag reruns, then stop and reprice (queue §1) | Reruns exhausted (500, 590 after 460); sheet *is* the prescribed reprice, superseding for one rung only, then re-reprice on EXIT:4 | PASS — this is the rule working, not a waiver; main adopting this audit is the recorded supersession |
| 3 | Saturated loss ⇒ N ≥ ceil10(3/2·N_failed), per-(rep,depth) pricing, no fixed guard (agents.md swarm15) | 1400 ≥ 890; priced 616+2×216+T+headroom | PASS |
| 4 | Disk pin recorded in header, exact config, scope = closed_small_t slice only (t5_disk_pin.md G-T5-DISK) | DISK-PIN line verbatim; `--disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1` | PASS |
| 5 | Pins: driver/Selmer sha in header, changed sha reprices; preflight s=2 etc. (queue §0/§5) | Shas `82e9b5ec…e7bd` / `61e42358…54b` match all three logs + queue; preflight gate stated; calib EXIT:0 already landed, toy/calib rerun correctly not owed | PASS on values; enforcement gap → row 10 |
| 6 | No `--force`, no `--allow-partition-union`, no tolerance/trust-floor widening; whole tree, no resume across N (queue §2/§4) | All honoured; fresh tree at N=1400 | PASS |
| 7 | Claim discipline: diag labelled diag, never prod; RESULT+EXIT both required; labels in one sentence; cond2 alone closes nothing; second kernel vector UNIDENTIFIED (queue §5) | Sheet §4 gates state all of these; prod priced only after measured Lmax via `ceil10(Lmax+28+15)` | PASS |
| 8 | Never overwrite existing log/export (queue §4) | Guards export (`test ! -e`) but header block `> log` **overwrites an existing log** | FIX in §3: guard both, refuse if either exists (neither exists at audit time) |
| 9 | Background CAS: START carries `pid=` + heartbeat ≤60s, EXIT by trap incl. signals (agents.md item 6, swarm13) | No `pid=`, no heartbeat, plain `echo EXIT:$?` (lost if shell killed) | FIX in §3 |
| 10 | Heavy CAS states required free memory; main checks before launch, defers below it (agents.md item 6) | Only `free -h` logged, no threshold — prior rungs ran at MemAvailable ≈414–425 MiB, SwapFree ≈757–761 MiB, so a threshold is measurable, not hypothetical | FIX in §3: MemAvailable ≥256 MiB and SwapFree ≥512 MiB at launch minute (C19 reprice §3.0 precedent; the inherited ≥4 GB gate is unpassable under this VM's balloon and is *not* silently waived — main launching under the stated 256/512 gate is the recorded amendment for this rung) |
| 11 | Sha mismatch = stop (sheet §4 parenthetical) | Stated in prose, not enforced by the command; a changed driver would run and only be caught at integration | FIX in §3: assert both shas in-command, abort before tree |
| 12 | RESULT/EXIT + verifier log path named up front; missing RESULT = failure regardless of EXIT (agents.md item 6) | RESULT gate stated, but no RESULT grep and no diag verifier log named (queue Slot V owes verifier on diag export too, diag-labelled) | FIX in §3: grep RESULT in-slot; verifier log `drafts/stoll_q_t5_diag_v6_n1400_verify.log` |
| 13 | One heavy CAS at a time, main only; exact gp path `~/miniforge3/envs/sage/bin/gp` (agents.md) | Stated; PATH export + `command -v gp` check present | PASS, §3 adds live-job pgrep so "no other job" is checked, not assumed |

Not audited / not owed: driver logging patch (sheet §3 correctly
defers it — patching now changes the sha and reprices); prod
rung (priced only from measured Lmax after this diag lands).

## 3. Exact command (main agent, heavy slot)

Run only when: no other heavy GP/Sage/Lean job live, memory gate
below passes at the launch minute, and neither output file
exists. If run on a later date, redate both filenames together;
never reuse an existing name.

```sh
cd ~/workspace/goormaghtigh-lean
LOG=drafts/halving_t5_diag_v6_n1400_20261220.log
OUT=drafts/stoll_q_t5_diag_v6_n1400_export.json
test ! -e "$LOG" && test ! -e "$OUT" || { echo "REFUSE: log/export exists"; exit 99; }
pgrep -ax 'gp|lean|lake|sage' && { echo "REFUSE: heavy job live"; exit 99; }
pgrep -af '[s]toll_halving' && { echo "REFUSE: halving already live"; exit 99; }
awk '/MemAvailable/{a=$2} /SwapFree/{s=$2} END{exit !(a>=262144 && s>=524288)}' /proc/meminfo \
  || { echo "REFUSE: memory gate MemAvailable>=256MiB SwapFree>=512MiB"; free -h; exit 99; }
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
{ echo "START t5 DIAGNOSTIC v6 N1400 cap900 pid=$$ $(date -u +%FT%TZ) reprice drafts/t5_diag_reprice.md audit drafts/t5_n1400_gate_audit.md hidden616+2x216+T28+headroom no-PASS-claim"; \
  echo "DISK-PIN drafts/t5_disk_pin.md X={y==0 mod4} reps=4,8,12,16,20,24,28,32 scope=closed_small_t slice (y>2000,4|y) only, not all-y h_zone3_t5"; \
  free -h; grep -E 'MemAvailable|SwapFree' /proc/meminfo; \
  sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json; } > "$LOG"
test "$(sha256sum drafts/stoll_halving.py | cut -d' ' -f1)" = \
  82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd \
  && test "$(sha256sum drafts/t5_selmer_fast_v3.json | cut -d' ' -f1)" = \
  61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b \
  || { echo "ABORT sha mismatch: repriced, no tree run" >> "$LOG"; exit 99; }
HB=
trap 'echo "EXIT:signal" >> "$LOG"; kill $HB 2>/dev/null; exit 130' INT TERM
( while sleep 60; do echo "HEARTBEAT $(date -u +%FT%TZ) stage=tree" >> "$LOG"; done ) &
HB=$!
timeout 900 python3 drafts/stoll_halving.py \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 1400 --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output "$OUT" >> "$LOG" 2>&1
RC=$?
kill $HB 2>/dev/null; trap - INT TERM
echo "EXIT:$RC" >> "$LOG"
grep -E '^RESULT|^FAIL' "$LOG" || echo "NO RESULT/FAIL LINE: failure regardless of EXIT:$RC"
```

On RESULT `stoll_q t=5 s=2 cond2=1 tag=q_computed depth=<d>
|Y|=<n> N=1400/1410 stable=1 constancy=mod4 calib=1
GRH=unknown isoUsed=0` + EXIT:0, same turn (diag-labelled,
never quoted as prod):

```sh
{ sha256sum drafts/stoll_q_t5_diag_v6_n1400_export.json; \
  python3 drafts/stoll_q_verifier.py \
    drafts/stoll_q_t5_diag_v6_n1400_export.json \
    drafts/t5_selmer_fast_v3.json; \
  echo "VERIFY_EXIT:$?"; } \
  > drafts/stoll_q_t5_diag_v6_n1400_verify.log 2>&1
```

Then record Lmax (max NODE loss over both stability trees),
price prod `ceil10(Lmax+28+15)` as a fresh rung. On EXIT:4:
extract hidden loss per sheet §4 (max of embedded deg_w=4
`loss_from_N=`, `1400 − abs_prec`; never NODE max alone, never
deg_w<4), record rep/depth, stop, reprice — no automatic rerun.
On EXIT:124 / missing RESULT / constancy split: record +
diagnose; never export truncated Y, never widen tolerance.

## Friction footer

- Slowed: the reprice sheet's pricing is fully rule-compliant,
  but its command block silently drops five standing logging
  rules (log-overwrite guard, pid/heartbeat/trap, memory
  threshold, sha enforcement, verifier log) that prior rung
  headers partially carried — each had to be re-derived from
  agents.md item 6 + C19 precedent instead of copied.
- Guessed: memory threshold 256/512 MiB imported from the C19
  reprice precedent, not measured for t5 at N=1400 (prior t5
  rungs ran at ~420 MiB available, seconds-long; the full
  N=1400 tree's peak RSS is unmeasured — EXIT:137/no-RESULT
  would falsify it and must be recorded as such, per C19 §3.0).
- Rule: a reprice/queue sheet's command block is audited
  against agents.md brief-checklist item 6 as a checklist
  (cap, RESULT/EXIT, log+verifier paths, memory threshold,
  pid/heartbeat/trap, overwrite guards, sha asserts) before
  the slot is taken; prose gates that the command does not
  enforce ("stop if sha differs") count as absent.
