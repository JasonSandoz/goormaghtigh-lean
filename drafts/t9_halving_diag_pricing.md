# t9 halving diagnostic pricing — BLOCKED on cond1=0; conditional diag N=1800 (swarm20 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing: **t9 halving must not be queued off the landed
v3 export** (`drafts/status_2217.md` swarm20 delta, STATUS.md
discrepancy flag). It prices the diagnostic that becomes
queueable only after main adjudicates cond1 (Gate 0, §3), so
the CAS slot is not re-priced from scratch if/when that clears.

Sources: `drafts/t9_selmer_fast_v3.json` (sha256
`7158fdee…21944`) + `drafts/pari_20261220_t9_selmer_v3.log`
(EXIT:0) + `drafts/t9_v3_verify.log` (PASS, 0 errors, 2
warnings); superseded 2026-12-19 run
`drafts/pari_20261219_t9_selmer_fast2.log`; driver
`drafts/stoll_halving.py` (sha256 `82e9b5ec…e7bd`) + helper
`drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…da07`);
anchors `drafts/t10_halving_diag_pricing.md`,
`drafts/t5_diag_reprice.md`, `drafts/cond2_rollout_remaining.md`
§2/§2.1, `drafts/stoll_bypass_design.md` §3–§4. No
`drafts/halving_t9*` / `drafts/stoll_q_t9*` existed at check.

**Verdict: NO-GO today at every N. Conditional price, once a
cond1=true export lands and passes Gate 0: toy+calibration at
N=130, then ONE diagnostic tree at N=1800 (stability pair
1800/1810), outer cap 1800s, `--gp-timeout 600`. Diag = pricing
data only, no PASS claim, never quoted as prod. The stale
`t9 N_start 130/140` in `branchA_t9t10_export_queue.md` §4 is
pre-v6 genus pricing, void for the tree (130 survives only as
the toy/calib N, §2).**

## 1. t9 inputs and what cond1=0 means for halving

From the landed JSON / RESULT, verbatim: Branch A, t=9, genus 8,
degree e=17, ambientDim=32, S_fin=[2,3,71,131,9311,32939,548201]
(= modelBadPrimes, omitted=[]; 3 ramified, `minimalS=null`),
rank=28, kerDim=4 < threshold=6, slack=2, kerDimUpper=4,
Md0ok=1, kerEqD0=0, clgpOrder=2 / fuCount=8, isoUsed=0,
depUsed=0, gate=PASS_threshold. stollSigma: prime 2,
localDim=19, rankAug=19/19, complete, s=kerDim=4,
kerSigmaDim=1, cond1=false, g0ok=1, d0Coords=[1,0,0,1],
kerSigmaBasis=[[1],[0],[1],[1]] (column v=(1,0,1,1)),
sigmaD0=[0,0,0,0,0,0,0,0,0,0,0,1,1,0,0,0,1,0,1] (weight 4).
Trust floor T=2e+10=4t+8=**44**; loss budget at N is N−44.
Disk (when unblocked): Branch A mod-4, reps 4,8,12,16,20,24,28,32,
`--branch A` (measured t5/t6/t8 constancy shape; never Branch B
mod-8 reps).

**cond1=0, exactly.** Stoll condition (1) is
ker σ ⊆ δ(π(Γ)) = {0, d0Coords} for Γ=⟨D0⟩
(`stoll_bypass_design.md` §3; exporter formula
`kerDim==0 ∨ (kerDim==1 ∧ kerBasis==d0coords)`). Here
ker Σ = ⟨v⟩, v=(1,0,1,1) ∉ {0,(1,0,0,1)} — indeed
v+d0Coords=(0,0,1,0), and σ(d0)=sigmaD0≠0 so d0∉ker Σ at all.
So condition (1) fails in the strong form: there is a Selmer
direction (v, GRH-conditional export) localising to 0 at 2 that
Γ does not account for. Consequences for halving, in order:

1. **The driver refuses before anything runs.**
   `validate_selmer` (`stoll_halving.py:1911`) hard-fails
   `cond1=False is not true` → `CONFIG/VALIDATION ERROR`,
   EXIT:2, before preflight, toy, calibration, GP helper, or
   tree. Toy/calib are equally blocked — there is no "just run
   the toy to check the pairing" slot off this JSON, and no N
   (diag or otherwise) changes that. Do not patch the JSON,
   the driver gate, or `--force` around it: `--force` does not
   bypass validation, and a hand-edited cond1 would be exactly
   the vacuous-cond1 failure the full-basis gate exists to stop.
2. **Even a computed Y would conclude nothing.** Cond2's shape
   Y ∩ im σ ⊆ {0, sigmaD0} only promotes to the Stoll
   conclusion together with (1); with ker σ ⊄ ⟨d0⟩ the
   both-cosets/exclusion argument has an unaccounted kernel
   class, and `stoll_q_verifier.py:315` likewise errors
   `selmer.cond1: not true`. A cond2=1-shaped tree off this
   export would be unquotable at any strength.
3. **It contradicts the prior run, so artefact vs genuine is
   open.** 2026-12-19: same rank=28/kerDim=4/clgp,
   `kerSigmaDim=0 cond1=1`. ker σ dimension and
   ker σ = ⟨d0⟩-or-not are basis-invariant given the Selmer
   subspace, so the two runs cannot both be right as shaped —
   basis/exporter/ambient-candidate artefact vs genuine extra
   direction is main's adjudication (status_2217), not this
   sheet's. `sigma_rank=19/19` is rankAug (test elements span
   K₂*/K₂*²), not rank Σ (=3 here); it does not rescue cond1.
   `gate=PASS_threshold` is the kerDim≤threshold gate only —
   never quote it as a cond1/cond2 PASS.
4. **If genuine, the fix is not halving.** Routes are enlarge
   Γ by a class with δ-image v (generator search) or leave
   the Stoll route for t9 (Coleman true-Ann); both are
   separate priced sheets. If artefact, the fix is a corrected
   re-export with cond1=true, fresh sha + verifier PASS — only
   then does §2–§4 below activate, with the new JSON path/sha
   substituted in exactly one place (§3).
5. **Labels that travel regardless:** GRH-conditional in every
   claim, same sentence (certifyMode=0, certifyResult=0,
   clgpOrder=2 is GRH; t9 certify EXIT:124 on record; fake=
   selmer identity rests on Cl_S[2]=0 + B2b). Verifier warnings
   travel too: 4 quadpair + 2 divpoly witnesses are
   exporter-asserted (shape + norm-square + bounded Hensel
   only). isoUsed=0 is clean; a halving PASS would upgrade none
   of these labels.

## 2. Conditional pricing N=1800 (overshoot, not interpolation)

Measured Branch A depth-4 anchors (diag Lmax = max NODE
loss_from_N over both stability trees):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| t10 | 9 | 19 | 48 | 2 | 2000 | running, no RESULT at check | — |
| **t9** | **8** | **17** | **44** | **4** | **1800** | **?** | ceil10(44+Lmax+15) |

- Genus interpolation is void (`t5_diag_reprice.md` §2.1: loss
  is per-curve conditioning, not a genus function; s=4 buys
  nothing predictable about tree shape/depth). N is deliberate
  overshoot from the worst anchor: t8 Lmax=1225 scaled by
  degree ratio 17/15 ≈ 1388, +T 44 ⇒ ≈1432 before conditioning
  surprise. **N=1800** (budget 1756 = 1.43× t8 Lmax, 2.06× t5
  Lmax) leaves ≈368 bits headroom over the degree-scaled
  anchor — the t5 sheet's "~300 bits wrong and still measure
  the tree in one rung" standard, and one rung below t10's
  N=2000 in line with e=17<19. t10's in-flight diag is not an
  anchor until it lands a RESULT; if it lands with Lmax
  materially above t8's before t9 unblocks, reprice from it
  (Gate 0 includes this check) rather than inheriting 1800.
- Depth is a measurement, not an assumption: Branch A rows are
  depth 4 / |Y|=4 so far; `--depth-cap 40` stays a FAIL cap.
- Toy/calib N=130 = T+86, in line with t5 (100=T+72), t8
  (120=T+80), t10 (140=T+92). Toy/calib PASS says nothing
  about tree N — and neither runs until Gate 0 passes.
- Caps: outer **1800s**, `--gp-timeout 600` (t10's caps;
  rollout §2.1 expects at least t8 scale for t≥9, and t9 is
  e=17/N=1800 with two stability trees). Caps are ceilings,
  not predictions; expiry = record + diagnose, never silently
  extend — beyond cap is a Jason machine-commitment decision.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop — this is the cond1 gate):**
(i) main's adjudication of the ker-σ direction is on record;
(ii) a Selmer JSON for t9 with `stollSigma.cond1=true`,
s=kerDim, verifier PASS (0 errors) exists — if it is not
`drafts/t9_selmer_fast_v3.json` (it cannot be, as landed),
substitute its path for `SELMER_JSON` below and record its
sha256; every other token in §3–§4 is unchanged;
(iii) t10 diag has not landed an Lmax that reprices §2;
(iv) no other heavy GP/Sage/Lean job live, `free -h` recorded,
outputs absent, driver/helper shas match §0 pins or stop and
reprice. No `--force`, no `--allow-partition-union`, no
re-selected test elements — the JSON is echoed verbatim. The
python pre-check below enforces (ii) mechanically: against
the landed v3 JSON it exits 1 by design today, before any
driver/CAS invocation — that refusal is the correct current
behaviour, not a bug to route around.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t9_selmer_fast_v3.json   # Gate 0: substitute adjudicated cond1=true export
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE0 FAIL: cond1 not true / shape drift; t9 halving stays blocked"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 9 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"][0]) == d["kerDim"], "s != kerDim"
assert s["localDim"] == s["rankAug"] == 19 and s["complete"] is True
assert any(s["sigmaD0"]), "sigmaD0 zero"
print("GATE0 OK cond1=true s=kerDim=%d kerSigmaDim=%s" % (d["kerDim"], s["kerSigmaDim"]))
EOF
test ! -e drafts/halving_t9_toy_v6_20261220.log
test ! -e drafts/halving_t9_calib_v6_20261220.log
test ! -e drafts/halving_t9_diag_v6_n1800_20261220.log
test ! -e drafts/stoll_q_t9_diag_v6_n1800_export.json

# Step 1 — toy (cap 600s; only after Gate 0)
{ echo "START t9 toy v6 $(date -u +%FT%TZ) pricing drafts/t9_halving_diag_pricing.md GRH-conditional cond1-adjudicated"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t9_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 9 \
  --selmer-json "$SELMER_JSON" --N 130 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t9_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t9_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t9 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t9_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 9 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 130 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t9_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t9_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t9 DIAGNOSTIC v6 N1800 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t9_halving_diag_pricing.md overshoot-from-t8-Lmax1225 no-PASS-claim GRH-conditional"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t9_diag_v6_n1800_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 9 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 1800 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t9_diag_v6_n1800_export.json \
  >> drafts/halving_t9_diag_v6_n1800_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t9_diag_v6_n1800_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export.)

## 4. Gates (conditional on Gate 0; s/kerSigmaDim from the adjudicated export)

- **Toy gate:** preflight `t=9 s=<s> kerDim=<s>
  kerSigmaDim=<k> rankSigma=<s−k> sigmaD0_nonzero=1
  mode=toy_batch … N=130 floor=44`, RESULT `stoll_q_toy t=9
  s=<s> mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=17
  newton_f=1 nprimes=1 pass=1`, EXIT:0. Anything else = stop;
  do not run calib/tree on a failed toy. A
  `CONFIG/VALIDATION ERROR: … cond1=… is not true` + EXIT:2 at
  any step means Gate 0 was bypassed or the JSON drifted —
  stop, quote nothing, return to adjudication; it is never a
  cond2 failure and never answered by editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=9 s=<s> y0=4
  calib=1 N=130 newton_e=17 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=9 s=<s> kerDim=<s> kerSigmaDim=<k>
  rankSigma=<s−k> sigmaD0_nonzero=1 mode=tree
  cond2_tag=q_computed N=1800 floor=44
  reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=44 N=1800 loss_budget=1756`; anything else =
  stop before tree. (If adjudication lands s≠4, the exclusion
  count 2^s−2 and every s-token update from that export; N,
  T, caps, and disk do not.)
- **Diag success:** RESULT `stoll_q t=9 s=<s> cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=1800/1810 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` + EXIT:0.
  (`GRH=1` is the expected token — driver derives it from
  "GRH" in provenance flags, C19/t10 pattern; `GRH=unknown`
  or `GRH=0` would mean provenance drift = stop and diagnose,
  never quote as an upgrade.) Record Lmax = max NODE
  loss_from_N over **both** stability trees, depth, |Y|;
  label **diag** in every quote, never prod. Then prod is
  priced, not auto-queued: `Np = ceil10(44 + Lmax + 15)`,
  fresh tree, export `drafts/stoll_q_t9_export.json`,
  Q-verifier (`drafts/stoll_q_verifier.py`) ok=1 same slot;
  claim wording carries GRH-conditional + clgpOrder=2 +
  isoUsed=0 + witness-warning labels in one sentence. Cond2
  alone closes neither t9, Branch A, nor H2 (Coleman true-Ann,
  GRH removal via δ≤slack=2, theory identification, Lean
  wiring remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=8=g diagnostic,
  `1800 − abs_prec` for any negative-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<8
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule).
  Record failing rep/depth/path, stop, reprice from per-depth
  increments + remaining tree; **no automatic rerun, no +60
  ladder, no widened tolerance/trust floor.** An EXIT:4 at
  budget 1756 would mean t9 conditioning is >1.43× t8's — a
  finding to report, and the one-escalation-rung-max rule
  (rollout §2.1) applies before any second diag.
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never
  by adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| into STATUS/status sheet with GRH +
  clgp-2 labels; rollout table t9 row updated (its §2
  "all rows cond1=1" premise is falsified by the v3 export and
  must not be quoted for t9 until adjudication lands).
  Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: the rollout/queue sheets' shared premise "landed
  RESULT cond1=1 kerSigmaDim=0" (true 2026-12-19) was
  falsified by the v3 export hours later, so the pricing task
  inverted from "queue the diag" to "price a blocked diag
  without making it look queueable"; pinning that required
  reading the driver's validation order (cond1 gate precedes
  even the toy) and the Q-verifier's cond1 check, not just
  the RESULT line.
- Guessed: N=1800 itself (degree-scaled t8 anchor + ~368
  headroom), depth-4/|Y|=4 shape by Branch A analogy, caps
  1800/gp600 inherited from t10's sheet, and that adjudication
  — if it clears — leaves e/T/disk/s-shape close enough that
  only the JSON path/sha changes. All labelled forecasts;
  Gate 0(iii) forces a reprice if t10's diag lands hot, and
  §4 treats depth, Lmax, s, and elapsed as measurements.
- Rule: a diag-pricing sheet for a curve whose export fails a
  driver validation gate must lead with the block, name the
  exact refusal (file:line, EXIT code, which steps it precedes),
  and gate its own commands mechanically (pre-check that fails
  on the landed JSON) — a priced N next to runnable commands
  otherwise reads as queueable, and the next slot will run it.
