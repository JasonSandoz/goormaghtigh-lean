# t5 production sheet — PREDRAFT, formula only, pending diag Lmax (swarm17 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no
heavy CAS run by author; nothing committed/pushed/submitted.
Sources: `drafts/t5_halving_queue.md` (§0 inputs, §1 formula,
§4–§5 slots/gates), `drafts/t5_diag_reprice.md` (N=1400 diag,
hidden-loss extraction, prod formula), `drafts/t5_n1400_gate_audit.md`
(§3 corrected command discipline), `drafts/t5_disk_pin.md`
(disk pin + scope limit), `drafts/c13_prod_pricing_v6.md`
(prod-gate shape: Lmax-equality, verifier bundle).

**Status: NOT RUNNABLE AS WRITTEN. This is a fill-in predraft.**
No t5 prod `N` exists until the N=1400 diagnostic lands with
RESULT + EXIT:0 and its measured `Lmax` is substituted in §1.
Every `<...>` below is a blank to be filled from that diag log
by the main agent at integration; a sheet with any blank left
is not a queue entry. No number in this file is a t5 prod
price, a forecast promoted to a price, or a cond2 claim.

## 0. Preconditions (all must hold before §1 is even filled)

1. Diag landed clean: `drafts/halving_t5_diag_v6_n1400_<date>.log`
   carries RESULT `stoll_q t=5 s=2 cond2=1 tag=q_computed
   depth=<d> |Y|=<n> N=1400/1410 stable=1 constancy=mod4
   calib=1 GRH=unknown isoUsed=0` **and** `EXIT:0`, and the
   diag Q-verifier log (`stoll_q_t5_diag_v6_n1400_verify.log`)
   is saved. Diag is labelled diag in every quote, never prod.
2. If instead diag EXIT:4 / EXIT:124 / missing RESULT /
   constancy split: **this sheet is void** — no prod is priced
   from a failed diag. Route per `t5_diag_reprice.md` §4 /
   gate-audit tail: extract hidden loss (max of embedded
   deg_w=4 `loss_from_N=`, `1400 − abs_prec`; never NODE max
   alone, never deg_w<4), record rep/depth, stop, reprice.
   No automatic rerun, no margin-only ladder.
3. Pins unchanged: driver `drafts/stoll_halving.py` sha256
   `82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd`,
   Selmer `drafts/t5_selmer_fast_v3.json` sha256
   `61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b`.
   Either sha differing reprices this sheet (toy/calib owed
   again); do not run prod on stale pins.
4. Input labels travelling with every t5 number (queue §0):
   s=2=kerDim, kerSigmaDim=0, rankSigma=2, sigmaD0_nonzero=1,
   cond1=1, slack=0, isoUsed=0, depUsed=0, certify mode=2
   result=1 (unconditional curve; driver RESULT still prints
   `GRH=unknown` — quote the tag exactly, cite unconditionality
   from the v3 certify/verifier pair). Second kernel vector
   UNIDENTIFIED (never label d3). Exclusion set 2^2−2 = 2.
5. Disk/scope (disk pin, load-bearing): X = {y ≡ 0 mod 4},
   reps 4,8,12,16,20,24,28,32, `--branch zone3 --sqrt-sign 1
   --d0-a 0,1 --d0-b 1`; scope is the `closed_small_t` slice
   (y>2000, 4∣y) only, not all-y `h_zone3_t5`.

## 1. Fill-in worksheet (main agent, from diag log only)

```
diag log path        = <...>
diag RESULT verbatim = <...>
diag EXIT            = <must be 0>
diag verify log      = <...>   VERIFY_EXIT = <must be 0>
depth <d>            = <from RESULT>
|Y| <n>              = <from RESULT>
Lmax                 = <max NODE loss_from_N over BOTH stability
                        trees (N=1400 and N=1410), all stages:
                        pairing / pairing_result / halve / double>
argmax node          = rep <..> depth <..> stage <..>
per-depth Lmax       = d0 <..> d1 <..> ... (every depth present)
T                    = 28   (trust floor 4t+8; e=2t-1=9, guard 10)
Nprod                = ceil10(Lmax + T + 15) = ceil10(Lmax + 43)
                     = <computed integer, multiple of 10>
stability pair       = <Nprod>/<Nprod+10>
prod log             = drafts/halving_t5_prod_v6_n<Nprod>_<date>.log
prod export          = drafts/stoll_q_t5_export.json
prod verify log      = drafts/stoll_q_t5_verify.log
```

Extraction rules (the reprice sheet's lesson, binding here):

- `Lmax` is read from NODE `loss_from_N` lines of a **completed**
  diag tree. On a completed tree there is no hidden loss to
  reconstruct; if any node is missing/truncated, precondition 1
  has failed and this sheet is void, not patched.
- Never feed a deg_w<4 rejected-candidate loss, a pairing-only
  subset, or one stability tree alone into the formula. The
  binding node at t5 so far is a `double` verification loss
  (reprice §1) — it is priced even though the half is what the
  next depth consumes.
- Sanity bounds, checked before launch (arithmetic, not
  forecasts): a completed N=1400 diag implies
  `Lmax ≤ 1400 − 28 = 1372`, hence `Nprod ≤ 1420`; and
  `Nprod − 28 − Lmax ∈ [15, 24]` by construction of ceil10.
  A filled worksheet violating either has an extraction or
  arithmetic error — stop, do not launch. `Nprod` may exceed
  or undershoot 1400; both are fine (fresh tree, t6 precedent
  prod 610 > diag 600). The reprice forecast (Lmax ~850–1050,
  Nprod ~900–1100) is **not** a check: a measured Lmax outside
  it is a finding to record, not a reason to override the
  formula in either direction.
- Formula provenance: margin 15 is the t8/C13 margin
  (t6 used 11); it is judgement, stated once here, not
  re-derived at fill-in time. Changing the margin is a new
  sheet, not an edit to a filled worksheet.

## 2. Exact prod command (main agent, heavy slot, after §1 filled)

Adapted from gate-audit §3 (the corrected diag command) with
only N/log/export/label changed — same caps, same discipline.
Run only when: no other heavy GP/Sage/Lean job live, memory
gate passes at the launch minute, neither output file exists.
If run on a later date, redate the log filename; never reuse
or overwrite an existing log/export, never `--force`, never
`--allow-partition-union`, no tolerance/trust-floor widening,
whole fresh tree (no resume from diag).

```sh
cd ~/workspace/goormaghtigh-lean
NPROD=<Nprod from §1>
LOG=drafts/halving_t5_prod_v6_n${NPROD}_<yyyymmdd>.log
OUT=drafts/stoll_q_t5_export.json
test ! -e "$LOG" && test ! -e "$OUT" || { echo "REFUSE: log/export exists"; exit 99; }
pgrep -ax 'gp|lean|lake|sage' && { echo "REFUSE: heavy job live"; exit 99; }
pgrep -af '[s]toll_halving' && { echo "REFUSE: halving already live"; exit 99; }
awk '/MemAvailable/{a=$2} /SwapFree/{s=$2} END{exit !(a>=262144 && s>=524288)}' /proc/meminfo \
  || { echo "REFUSE: memory gate MemAvailable>=256MiB SwapFree>=512MiB"; free -h; exit 99; }
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
{ echo "START t5 PRODUCTION halving v6 N${NPROD} cap900 pid=$$ $(date -u +%FT%TZ) Lmax<Lmax>@1400diag T28 margin15 predraft drafts/t5_prod_sheet_predraft.md"; \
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
  --N "$NPROD" --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output "$OUT" >> "$LOG" 2>&1
RC=$?
kill $HB 2>/dev/null; trap - INT TERM
echo "EXIT:$RC" >> "$LOG"
grep -E '^RESULT|^FAIL' "$LOG" || echo "NO RESULT/FAIL LINE: failure regardless of EXIT:$RC"
```

Caps: 900s outer / `--gp-timeout 300`, unchanged from diag —
no cap is extended by this sheet; expiry (EXIT:124) =
record + diagnose, beyond-cap is a Jason machine-commitment
decision. Toy/calib are not rerun (same shas, calib EXIT:0
already landed); a sha change voids that exemption (§0.3).

## 3. Acceptance gates (all required; no single leg suffices)

1. Preflight in prod log reads `t=5 s=2 kerDim=2 kerSigmaDim=0
   rankSigma=2 sigmaD0_nonzero=1 … N=<Nprod> floor=28`.
   Anything else = stop, quote nothing.
2. RESULT `stoll_q t=5 s=2 cond2=1 tag=q_computed depth=<d>
   |Y|=<n> N=<Nprod>/<Nprod+10> stable=1 constancy=mod4
   calib=1 GRH=unknown isoUsed=0` **and** `EXIT:0`. Missing
   RESULT = failure regardless of EXIT.
3. `<d>` and `<n>` equal the diag depth/|Y| from §1, and prod
   NODE `Lmax` (both stability trees, all stages) **equals**
   diag `Lmax` — loss is N-independent (t6 567 at 600/610,
   t8 1225 at 1400/1280). Any mismatch = stop and diagnose;
   the precision story is broken, do not quote either run as
   prod until reconciled. Append prod Lmax + per-depth Lmax
   to the prod log tail before quoting (C13 sheet rule).
4. Export `drafts/stoll_q_t5_export.json`: acceptance block
   all true, `cond2_excluded_in_Y=[]`, Selmer sha pinned in
   header. Until gate 5 lands, wording is "exporter-asserted",
   never "verifier-passed".
5. Q-verifier same turn (light; saved log or it did not happen):

```sh
{ sha256sum drafts/stoll_q_t5_export.json; \
  python3 drafts/stoll_q_verifier.py \
    drafts/stoll_q_t5_export.json drafts/t5_selmer_fast_v3.json; \
  echo "VERIFY_EXIT:$?"; } > drafts/stoll_q_t5_verify.log 2>&1
```

   Gate: `RESULT stoll_q_verifier t=5 s=2 rankSigma=2 cond2=1
   claimed=1 excluded=0 consistent=1 ok=1` + `VERIFY_EXIT:0`.
   Verifier scope limit (S1b) stands: no check of halving
   arithmetic beyond doubling flags, tree completeness, disk
   constancy, σ correctness, or Newton cert.

Failure routing: EXIT:4 at prod (trust floor, despite formula
margin) = record failing rep/depth + hidden loss, stop,
reprice — never add a fixed guard and rerun in-slot.
Constancy split = queue §2 rules (mod-8 split only via
recorded main-agent partition decision; finer = subdivide,
reprice; never truncated Y). cond2=0 inclusion = genuine
outcome, diagnose per queue §5, not a precision rerun cue.

## 4. Claim wording (only after §3 all-pass; labels in one sentence)

"t5 cond2 q_computed PASS, depth=<d>, |Y|=<n>,
N=<Nprod>/<Nprod+10> stable=1, constancy=mod4, calib=1,
EXIT:0, Q-verifier ok=1, unconditional via v3 certify=1
(driver tag GRH=unknown), isoUsed=0 depUsed=0, disk
y≡0 mod 4 / closed_small_t slice only, second kernel vector
UNIDENTIFIED."

Cond2 PASS alone closes no curve and no slice: theory-bridge
fields, Coleman true-Ann assembly, second-kernel-vector
identification, and Lean instantiation remain (queue §5).
Never "t5/H2 closed" from this rung. Fold-in owed on landing
(main agent): STATUS/plan/OBLIGATIONS/README/agents.md as
applicable, citing prod RESULT + verify log; diag
log/export kept as provenance, never renamed into prod;
this predraft marked superseded by the filled worksheet.

## 5. Unknowns at predraft time (none may be guessed)

1. Diag outcome itself (RESULT vs EXIT:4/124/split) — §0.2.
2. Measured `Lmax`, argmax node, per-depth losses, depth, |Y|.
3. Hence `Nprod` (formula only until then) and prod wall time
   under the unchanged 900s cap.
4. Whether prod reproduces diag depth/|Y|/Lmax exactly (§3.3).

## Friction footer

- Slowed: the prod command/gates had to be re-assembled from
  four sheets (queue formula+gates, reprice extraction rules,
  gate-audit corrected command, disk-pin scope) because no
  single t5 sheet carries the post-diag prod rung end-to-end;
  each source also carries now-superseded numbers (queue
  Lmax 240–400, diag N=460) that must not leak into the prod
  sheet as prices.
- Guessed: nothing numeric — by design. Margin 15 and the
  256/512 MiB memory gate are inherited judgements (t8/C13,
  C19 precedent via gate audit), flagged as such in §1/§2
  rather than re-derived; prod runtime at the unknown Nprod
  is unmeasured and the 900s cap is a hang-guard, not a price.
- Rule: when a diag reprice supersedes a queue sheet's pricing,
  the same swarm writes the formula-only prod predraft (fill-in
  worksheet + corrected command + acceptance gates) so the
  post-diag slot is one substitution, not a re-assembly under
  time pressure; predrafts carry a NOT-RUNNABLE header and
  void-on-diag-failure clause so a blank can never be launched
  or quoted as a price.
