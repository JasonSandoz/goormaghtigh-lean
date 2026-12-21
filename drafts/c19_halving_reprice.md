# C19 halving reprice — N=230/240 VOID, diag-first ladder

Date: 2026-12-20 (PST). Scope: this file only (H2 swarm14 9/10).
No Lean, no git, no heavy CAS run in this slot, nothing
committed/pushed/submitted. Supersedes the N choice (only) in
`drafts/c19_halving_runbook.md` §4 and `drafts/c19_halving_exec.md`
§§1,3–5; their pins, disk, caps discipline, stop rules and quoting
rule otherwise stand. Sources: `drafts/halving_t8_diag_v6_n1400_20261220.log`,
`drafts/halving_t8_prod_v6_n1280_20261220.log`,
`drafts/halving_t6_prod_v6_n610_20261220.log`,
`drafts/c13_prod_pricing_v6.md`, `drafts/halving_diag_analysis.md`,
`drafts/c19_toy_queue.md`, `drafts/c19_halving_exec.md` §0 pins.

## 0. Verdict

**N=230/240 is void as a pre-registered production price. Do not
run it.** Replacement: **diag-first** — toy + calibration, then a
diagnostic tree at **N=500** (no-PASS-claim) that measures C19's
own `Lmax`, then production at
**Np = ceil10(99 + Lmax)** (= T 84 + Lmax + margin 15) from the
measured loss, one escalation rung max (§3.3). The prod number may
land near 230 again — if it does, it will be measured, not scaled.
That distinction is the whole point of this sheet.

## 1. Why 230/240 is void

Old derivation (runbook §4): C13 depth-1 loss 73 (N=130 abort,
`min_abs_prec=57 < T=60`), genus-scaled 18/12 ⇒ L≈110, budget
146 = 2×73, N = 84+146 = 230. Three defects, exposed by t6/t8 v6:

1. **The anchor was a lower bound treated as a measurement.**
   C13's exact Lmax is unmeasured: 73 ≤ Lmax ≤ 110 (N=170 passed,
   budget 110; v4 log has no NODE lines). Scaled honestly,
   C19 depth-1 loss is 110–165, and budget 146 sits *inside* that
   interval — the old price could abort on the expected tree, not
   just on a surprise.
2. **Loss is priced by (v₂(rep), depth, genus) jointly, and depth
   is the expensive axis.** t8 (g=7, reps 4..32, s=3): Lmax =
   **1225** at depth 3 of a depth-4 tree, prod N=1280
   (= 40+1225+15), RESULT cond2=1 EXIT:0. t6: Lmax 567, depth 4,
   prod 610. Per-extra-depth increments at t8: +290, +308.
   A genus-ratio scaling from a depth-1 curve prices none of this.
3. **C19's depth is unknown.** C7/C13 both terminated at depth 1
   (|Y|=4), but s=6 at C19 (excluded set up to 62 elements) vs
   s=1/2 there; depth 1 at C19 is evidence-based hope, not a fact.
   One extra depth at anything like t8 increments, scaled to
   g=18, eats the entire 146 budget several times over.

What does **not** transfer: t8's 1225 itself. C19 reps 4,12,20,28
are all v₂=2 (Branch B disk y≡4 mod 8); t6/t8 Lmax is set by
rep 32 (v₂=5), and their v₂=2 slice loses only 21/27. Quoting
1225 (or a g-scaled ~3000+) as C19's price would repeat the old
error with the sign flipped. Correct use of t8: it kills
confidence in scaling, so C19 must measure its own Lmax — hence
diag-first, with the diag sized from C19's own anchors (§2).

Anchors (loss L = max NODE `loss_from_N`, T = 2e+10, e = 2t−1):

| curve | g | e | T | s | reps (v₂) | depth | Lmax | prod N |
|---|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 4..32 (≤5) | 4 | 567 | 610 |
| t8 | 7 | 15 | 40 | 3 | 4..32 (≤5) | 4 | **1225** | 1280 |
| C13 (v4) | 12 | 25 | 60 | 2 | 4,12,20,28 (2) | 1 | 73–110 | 170 |
| C19 | 18 | 37 | 84 | 6 | 4,12,20,28 (2) | ? | ? | formula §3.2 |

C19 pins (exec §0, re-verify at launch): Selmer
`drafts/c19_selmer_export.json` sha256
`af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`,
verifier PASS (`drafts/c19_verify.log`), kerDimUpper=7,
isoUsed=1, GRH-conditional, σ 39×6, kerSigmaDim=0, rankSigma=6,
sigmaD0_nonzero=1, d0Coords `[1,0,1,0,0,0]`. No
`drafts/stoll_q_c19*` export/log exists yet (checked this slot) —
first-run commands, no `--force` anywhere. Driver at writing
sha256 `82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd`
(v6b), fast helper `drafts/stoll_halving_hilbert_fast.gp` sha256
`a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`;
re-hash both into every START header — a changed driver/helper
reprices this sheet.

## 2. Diag size: N=500

Expected depth-1 loss, C13 bracket genus-scaled: 110–165.
Diag budget at N=500 is 500−84 = **416** ≈ 2.5× the scaled upper
end: the whole expected tree is measured in one rung with ~250
bits of headroom for a worse-conditioned node or the start of a
depth-2 level. Deliberate overshoot is cheap (pairing precision
inside one run); undershoot is expensive — t8 burned five diag
rungs (600→1400) and the old C19 ladder (+40 steps) would burn
deg-37 batches the same way. N=500 is still well under half of
t8's Lmax, reflecting v₂=2 reps; it is a measurement rung, not a
stress price. If it aborts on precision, the aborting NODE's
`loss_from_N` is a C19 lower bound that feeds §3.3 — information
the 230 run would also have produced, but as a failed prod
instead of a labelled diag.

## 3. Ladder (exact; main-agent CAS slot only)

Standing discipline: one heavy CAS job machine-wide, no
concurrent Selmer/certify/Lean; Lean serialized main-only;
missing RESULT = failure regardless of EXIT; cap expiry = record
+ diagnose, never silently extend (beyond-cap = Jason
machine-commitment decision); whole tree rerun per rung, no
resume across N; never widen tolerance/trust floor; fast helper
explicit on every command (omission defaults to the naive helper
— a void run, not a slow one); no `--force`, no
`--allow-partition-union`, no `--validation-only` on any rung.
Log filenames carry the actual run date; do not backdate, never
overwrite an existing log/export.

### 3.0 Memory gate (before every rung — read first)

Helper sets `default(parisize, 4000000000)` (4 GB stack cap, not
resident need). The literal inherited gate "free memory ≥ 4 GB"
is **unpassable on this VM** (host balloon ≈6.44 GB of 8.19 GB;
MemAvailable measured 324 MiB, `drafts/c19_toy_queue.md` §1) and
must not be silently waived or reinterpreted. Gate for this
ladder, requiring explicit main approval as a gate amendment
(parisize itself untouched):

- no other heavy job: `pgrep -af 'gp|sage|lean|lake|stoll_halving'`
  empty (modulo pgrep itself);
- **MemAvailable ≥ 256 MiB and SwapFree ≥ 512 MiB** at the launch
  minute (not an hour earlier — available drifted 370→324 MiB
  within an hour), snapshot `free -m` + `grep -E
  'MemAvailable|Balloon|SwapFree' /proc/meminfo` into the log
  header;
- every rung wrapped in `/usr/bin/time -v`; record
  `Maximum resident set size` — the toy's peak RSS becomes the
  priced number for calibration/tree gates, replacing the 4 GB
  guess. OOM/killed (EXIT 137 / no RESULT) = record + stop;
  it falsifies the precedent argument (deg-37 exporter and t6
  diag both ran EXIT-clean under this balloon) and reinstates
  the literal gate pending a Jason machine decision.

If main does not approve the amendment, the ladder stays queued
— that is a scheduling outcome, not a licence to shrink parisize.

### 3.1 Gate G0 — pins + toy + calibration (at diag N=500)

Pins STOP if any differs: Selmer sha above, verifier PASS on
record, output/log files absent, driver/helper sha recorded.
Toy/calibration run at N=500 so their wall times price deg-37
batches at diag precision. Caps: outer `timeout 900` each,
per-batch `--gp-timeout 600` (exec §1 precedent; the argparse
default 3600 must never be inherited).

```sh
cd ~/workspace/goormaghtigh-lean
timeout 900 /usr/bin/time -v python3 drafts/stoll_halving.py --toy-batch \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --N 500 --guard 10 --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  > drafts/stoll_q_c19_toy_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_toy_20261220.log

timeout 900 /usr/bin/time -v python3 drafts/stoll_halving.py --calibration-only \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 500 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  > drafts/stoll_q_c19_calib_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_calib_20261220.log
```

(No disk flags/`--output` in toy, no `--output` in calibration —
driver refuses them.) Gates: preflight `t=19 s=6 kerSigmaDim=0
rankSigma=6 sigmaD0_nonzero=1 … floor=84` on both; toy RESULT
`mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=37 newton_f=1
nprimes=1 pass=1` + EXIT:0; calibration `calib=1` + EXIT:0
(vec(i(P₄))=σ(d0), vec(i(P₄)+D0)=0, length 39). Either failure =
stop curve, diagnose normalisation/helper; no N change fixes a
calibration failure. If either batch exceeds ~300 s wall, stop
and reprice §3.2 caps from the measured batch price before the
tree slot — do not just raise caps.

### 3.2 Rung D1 — diagnostic tree N=500 (no-PASS-claim), then P1 prod

D1 caps: outer `timeout 3600`, per-batch `--gp-timeout 900`
(exec §1 tree precedent; hang-guards, not budgets to spend).
Internal stability pair 500/510. START header first, same log:
`START C19 DIAGNOSTIC v6 N500 cap3600 gp-timeout900 <UTC>
L110-165scaled depth? no-PASS-claim` + memory snapshot + sha256
pins (driver/helper/Selmer).

```sh
timeout 3600 /usr/bin/time -v python3 drafts/stoll_halving.py \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 500 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 900 \
  --output drafts/stoll_q_c19_diag_v6_n500_export.json \
  > drafts/halving_c19_diag_v6_n500_20261220.log 2>&1; \
  echo "EXIT:$?" >> drafts/halving_c19_diag_v6_n500_20261220.log
```

Expected preflight: `mode=tree cond2_tag=q_computed N=500
floor=84 reps=[4, 12, 20, 28]`, trust floor `T=84
loss_budget=416`. Any mismatch = stop before tree.
D1 success gate (all): RESULT present, EXIT:0, `cond2=1
tag=q_computed depth=<d> |Y|=<n> N=500/510 stable=1
constancy=mod8 calib=1 GRH=1 isoUsed=1` (`GRH=unknown` or
`isoUsed=0/unknown` = provenance break, stop — exec §7). Depth
and |Y| are measurements, not expectations. Then compute
`Lmax` = max NODE `loss_from_N` over the whole log (incl.
`double` stage) + per-depth Lmax; append both to the log tail.
Diag export is labelled diag in all quoting, even though the
driver tag reads q_computed (t8 N=1400 convention).

**P1 production:** `Np = ceil10(99 + Lmax)` (T 84 + margin 15,
the t8 margin; worked: Lmax=110⇒210, 131⇒230, 165⇒270,
250⇒350). If Np > 500, D1's budget was too tight to trust the
margin — do not prod, go to §3.3. Same command as D1 with
`--N <Np>`, output `drafts/stoll_q_c19_export.json` (must be
absent; never `--force` over it), log
`drafts/halving_c19_prod_v6_n<Np>_20261220.log`, START header
`START C19 PRODUCTION halving v6 N<Np> cap3600 Lmax<Lmax>@500diag
T84`, same caps 3600/900, depth-cap 40.

P1 success gate (all): RESULT + EXIT:0 with `cond2=1
N=<Np>/<Np+10> stable=1 constancy=mod8 calib=1 GRH=1
isoUsed=1`; NODE Lmax at prod equals diag Lmax (loss is
N-independent — t6 567 at 600 and 610, t8 1225 at 1400 and
1280; a changed Lmax = stop, precision story broken); then
verifier in the same slot:

```sh
python3 drafts/stoll_q_verifier.py \
  drafts/stoll_q_c19_export.json drafts/c19_selmer_export.json \
  > drafts/stoll_q_c19_verify.log 2>&1; \
  echo "VERIFY_EXIT:$?" >> drafts/stoll_q_c19_verify.log
```

Gate: verifier PASS + VERIFY_EXIT:0. Claim allowed then, and
only then, at exec §7 strength verbatim: **"cond2=1 modulo GRH
ambient + ALGEBRAIC-B2a iso row at v=2 (true span 17/18,
kerDimUpper=7) + B2a/S1a pairing identification"**, with
depth/|Y|/N-pair/Lmax attached — never bare "cond2=1", never at
C13 isoUsed=0 strength, never "C19/Branch B/H2 closed".

### 3.3 Escalation (precision abort only; max 1 rung)

Trigger: D1 (or P1) EXIT:4 trust-floor / PrecisionExhausted /
halve-no-verified-half with pairing vector 0. **Not** triggers
(stop + diagnose per exec §8 instead): calibration FAIL,
constancy FAIL exit 3 (briefed subdivision decision, never
same-slot `--allow-partition-union`), cond2=0 inclusion (genuine
outcome: recheck calib + precision once at Np+20, then Route B
generator search/parity at kerDimUpper=7), instability N vs
N+10 (+20 once, then stop), GP-helper FAIL, depth-cap 40 hit
(record partial path; Y never truncated/reconstructed by hand).

- **E1: N=1300** (= 500+800; step = t8 per-depth increment
  ~308 × g-ratio 18/7 ≈ 792, rounded up — one newly revealed
  depth per rung, coarse by design), diag labelling, same
  command/caps/output pattern (`…_diag_v6_n1300_…`, output
  `drafts/stoll_q_c19_diag_v6_n1300_export.json`). Memory gate
  §3.0 re-checked at launch; peak RSS from D1 must be recorded
  and sane before E1 is authorised. If E1 completes: prod from
  its Lmax by the §3.2 formula (Np will exceed 500; that is
  expected on this path), same P1 gates + Lmax-equality vs E1.
- If E1 aborts on precision again, or depth ≥3 appears with
  loss still climbing: **stop, no E2** — reprice from logged
  per-depth loss; anything beyond N=1300 is a Jason
  machine-commitment decision (deg-37 batches at four-digit
  precision), exactly as certify caps are handled.

Worst-case authorised spend: G0 ≤1800 s + D1 3600 s + P1 3600 s
(+ verifier, light); escalation adds ≤3600 s + prod 3600 s.
Expected spend on scaled anchors: G0 + D1 + P1 only, each rung
Gram-dominated at deg 37, well under caps if G0 batch prices
behave.

## 4. Run-time unknowns (none may be guessed)

1. C19 Lmax, depth, |Y|, constancy at mod 8 — D1 measures all.
2. Deg-37 GP per-batch price and peak RSS at N=500 — G0 measures;
   caps are precedent hang-guards until then.
3. Whether the §3.0 memory-gate amendment is approved — main's
   call; unapproved ⇒ ladder queued, gate not waived.
4. Driver/helper sha at run time (record in START; §1 shas are
   writing-time only). Selmer change ⇒ re-pin, this sheet void.

## Friction footer

- Trouble: three C19 prices coexisted — runbook 230/240 (scaled
  from a C13 lower bound), the t8 headline 1225 that naively
  scales to four digits at g=18, and the v₂=2 slice (≤27) that
  underpredicts C13 itself. Each is one axis of
  (v₂, depth, genus) quoted as the whole price; the old ladder
  (+40 steps, max 2) would have spent deg-37 slots discovering
  depth one abort at a time. Separately, the inherited
  "free ≥ 4 GB" memory gate is unpassable under the host
  balloon and was silently unmet by every run that proceeded.
- Guessed: diag N=500 (2.5× scaled upper loss, judgement),
  margin 15 (t8's), escalation step +800 (t8 increment ×18/7),
  memory thresholds 256/512 MiB (from `c19_toy_queue.md`'s
  observed band, pending measured RSS). All stated as judgement;
  §4 unknowns are not guessed.
- Rule: no production N is pre-registered from another curve's
  loss — diag measures Lmax (NODE + per-depth, appended to the
  log tail) and prod is one formula substitution,
  `Np = ceil10(T + Lmax + 15)`; every pricing sheet states
  (reps v₂, depth, s) next to any loss it transfers, and every
  CAS log header carries MemAvailable/Balloon + peak RSS so
  memory gates are priced from logs, never from parisize.
