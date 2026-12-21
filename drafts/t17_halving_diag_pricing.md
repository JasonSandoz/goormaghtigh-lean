# t17 halving diagnostic pricing — s=5 landed, isoUsed=2 star open, diag N=11000, t11 veto FIRED (swarm32 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing by itself; main agent owns the slot decision, one
heavy CAS at a time, and t17 queues behind t12/t14/t15/t16 in
rollout order (anchors `drafts/t12_halving_diag_pricing.md`
N=5000, `drafts/t14_halving_diag_pricing.md` N=8000,
`drafts/t15_halving_diag_pricing.md` N=9000,
`drafts/t16_halving_diag_pricing.md` N=10000 — all veto-gated;
t17 does not leapfrog any of them).

Sources: `drafts/pari_20261220_t17_selmer_v3_retry2.log` (RESULT
+ EXIT:0, supersedes the no-RESULT state in
`drafts/status_2217.md` — first v3 run died at gram2 idx17,
retry1 EXIT:127 gp-not-on-PATH, retry2 landed),
`drafts/t17_selmer_fast_v3.json` (sha256 `7c4f7f18…d12ad`),
`drafts/t17_v3_verify.log` (PASS 0 errors / 4 warnings),
`drafts/t17_selmer_fast_v3.gp` (sha256 `2dfc778f…503e`,
normTest line 700), `drafts/iso_routeA_t16t17_plan.md`,
`drafts/iso_row_replacement_plan.md` (Route A/B/C),
`drafts/t16_halving_diag_pricing.md` (template + t11 veto
mechanics), `drafts/t11_diag_reprice.md`,
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4,
hidden ≥2073), `drafts/halving_t11_diag_v6_n4200_20261220.log`
(EXIT:4, hidden ≥4194), `drafts/status_2217.md` (t11 STOP
ruling), `drafts/halving_t10_diag_v6_n2000_20261220.log`
(Lmax=1271); driver `drafts/stoll_halving.py` (sha256
`82e9b5ec…43126`) + helper
`drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…4886`),
shas rechecked at writing. Note `drafts/stoll_halving_v7.py`
(`93922266…5303`, cert driver, self-test 17/17 per status_2217)
exists but is **not** the driver priced here; adopting v7
changes the sha pin and reprices toy/calib/diag (§3 Gate 0(ii)).
No `drafts/halving_t17*` / `drafts/stoll_q_t17*` existed at check.

**Verdict: conditional price only, currently NO-GO two ways
(iso star + t11 veto); cond1 is no longer one of them. Exact
price, once all gates clear: toy+calibration at N=210, then ONE
diagnostic tree at N=11000 (stability pair 11000/11010), outer
cap 1800s, `--gp-timeout 600`. What changed vs the t16 sheet:
the v3 export has landed with cond1=true at the full s=5
with-iso kernel basis (sigmaCols=5, localDim=rankAug=35,
kerSigmaDim=0, verifier PASS), so t17's cond1 exposure is
retired at s=5 — but only for the with-iso kernel. Gate A
(iso star, the defining t17 gate): the 2 iso-completion rows
at v=2 must be discharged — replaced by certified true rows
with a re-export (Route A, preferred; candidate budget
≤63 = 27 m3 + 36 m4 uncertifiedIndependent), or B2a-justified
and accepted by main in writing (Route C) — before any halving
result is trusted; a diag run on the un-discharged s=5 kernel
would price a kernel that may be smaller than true Selmer,
the direction that voids cond2 (t16 sheet §0, rollout §2.1).
Cond1 wrt the with-iso ker s=5 does not transfer if Route-A
replacement changes the ker basis; it must be re-earned on
the re-export. Gate B (t11 veto, §3 Gate 0(iii)): FIRED —
t11's N=4200 escalation EXIT:4'd saturated again (hidden loss
≥4194 > budget 4148, rep32/depth1), STOP per
`drafts/t11_diag_reprice.md` / `drafts/status_2217.md`: no
ladder, no widened tolerance, no cond2 claim; t12/t14/t15/t16
diag prices are vetoed as written ahead of t17. Until the iso
star is discharged *and* the t11 stop is lifted by a documented
main/Jason decision of the form §3 specifies, the commands in
§3 must not run at any N. Diag = pricing data only, no PASS
claim, never quoted as prod.**

## 1. t17 inputs (pinned from landed v3; discharge-dependent tokens marked)

- Branch A, t=17, genus 16, degree e=33, ambientDim=31,
  localRows=31, S_fin = [2, 3, 3405562174779838581949267,
  35742965420537345919218091786679028107] (3 is the unramified
  anchor, the rest model-bad), modelBadPrimes = [2, P25, P35],
  omitted=[], targets [16,2,5,3] (betaSpanDims 2:16, 3:2,
  P25:5, P35:3), minimalS {size 28, rank 23, kerDim 5}
  (minimalS kerDim inherits the iso upper-bound status while
  iso rows stand), index 65536.
- Landed v3 measurement (retry2 RESULT, EXIT:0):
  rank=26, **kerDim=5 (= s)**, threshold=14, nominal slack=9,
  **kerDimUpper=kerDim+isoUsed=7, honest slack=14−7=7**,
  isoUsed=2, depUsed=0, clgp=[1,[],[]], Md0ok=1, kerEqD0=0,
  gate=`PASS_threshold_iso_upper`, sigma_rank=35/35, cond1=1,
  g0ok=1; sigmaMatrix 35×5 (full ker basis, not `<d0>`-only —
  contrast t16's v1), kerSigmaDim=0, sigmaD0 weight 5 (nonzero,
  read off JSON at writing). Verifier PASS 0 errors, 4
  warnings (GRH class/units; fieldDisc cofactor unresolved by
  trial division; 5 quadpair + 7 divpoly square-in-extension
  exporter-asserted; 2 iso ALGEBRAIC-B2a — quote kerDimUpper,
  not bare kerDim).
- **Iso star (`t17*`), status: open, and it changes what s
  means.** True rows at v=2 reached span 14/16 (point 2 +
  quadpair 5 + divpoly m=3: 5, m=4: 2; reserve=0;
  uncertifiedIndependent m3:27, m4:36 — the Route-A candidate
  pool, ≤63); the last 2 rows are iso-completion (pool rank
  35/35, npool=77, norm test set {-1,2,5}, constraint rank
  3/3 — correct spanning set for Q_2^*/sq; every odd place
  reached target on certified true rows, no odd-place iso).
  Iso rows are ALGEBRAIC-B2a: in some maximal isotropic of
  ker N_2 containing the true rows, not proved in Im δ_2,
  never witnesses. Consequences, fixed in advance:
  - While the star is open, quote **kerDimUpper=7** (honest
    slack 7), never bare kerDim=5 at exactness strength, and
    gate token `PASS_threshold_iso_upper`, never
    `PASS_threshold`. Threshold consumers are safe
    (dim Sel ≤ 7 ≤ 14); exactness consumers — parity/CT,
    generator search, cond2 halving trust — may not use s=5.
  - **s at halving time is discharge-route-dependent.**
    Route A (exact square certs for the ≤63
    uncertifiedIndependent divpoly candidates, only 2
    independent rows needed; Route B pool widening only if A
    fails, never chained in the same slot) re-exports with
    true rows: ker basis changes, s ∈ **5 ≤ s ≤ 7** (s=5 if
    true rows cut the same 2 dims, up to kerDimUpper=7 if
    they cut none beyond the 14/16 span), exclusions
    2^s−2 ∈ {30,62,126}, slack 14−s ∈ {9,8,7}. If Route A
    yields only 1 of 2 rows, quote improved kerDimUpper=6
    and stop (iso plan §3) — star still open, halving still
    gated. N/T/caps/disk in §2–§3 do not depend on s;
    every s token in §4 is read off the discharged export,
    Gate 0 enforces s∈[5,7] mechanically. s outside [5,7]
    = STOP: s<5 contradicts the with-iso ker, s>7
    contradicts kerDimUpper; suspect port drift first.
  - Route C (B2a justification accepted by main, no
    replacement): s=5 and isoUsed=2 stand, every claim
    carries ALGEBRAIC-B2a + kerDimUpper=7 alongside
    GRH-conditional, Gate 0 requires the written acceptance
    named in the START header (`ISO_JUSTIFIED=1` is that
    record, not a flag to flip casually). Not staffed
    without a named extra local condition; silence is not
    acceptance. (Iso plan: Route A is not critical-path for
    threshold purposes — but cond2 halving *is* an exactness
    consumer, so for this sheet discharge is a hard gate,
    not an optimisation.)
  - Cond2 is not vacuous on any route (s≥5≥2), not
    pre-settled. Exclusion count (≤126) is F₂ bookkeeping,
    not the cost axis — degree/depth/precision loss are.
- **Norm-audit:** generating `.gp` normTest (line 700) =
  `[[-1,2,5],[-1,3],[2,P25],[2,P35]]`; the v=2 entry is the
  correct {-1,2,5} and is the only iso call that fired, so
  the landed export is uncontaminated whatever the odd
  entries' residue status. Landing half for any re-export:
  no odd-place iso, or `iso norm constraint rank=2/2` at
  that place plus STOP/reprice — and before any odd-place
  iso is trusted, the `[2,P25]`/`[2,P35]` entries must be
  residue-audited (2 must be a non-residue at that place;
  t16's v1 defect was exactly this shape). Un-audited odd
  iso = star reopens.
- **GRH-conditional, in every claim, same sentence:**
  certifyMode=0/certifyResult=0 by construction; clgp
  trivial is GRH (`bnfinit` uncertified, certify owed).
  Verifier warnings travel too; a missing iso warning at
  isoUsed=2, or any warning outside the landed 4-warning
  family on a re-export, = stop and classify. Halving PASS
  and iso discharge upgrade none of these labels. GRH
  removal is the δ≤slack route with **honest slack 7**
  (not nominal 9; after Route A, slack=14−s as landed) for
  the rank-bound claim; the σ/cond2 route needs δ=0 or a
  per-field missing-directions argument. Never a blind
  certify rerun.
- Trust floor T = 2e+10 = 4t+8 = **76**. Loss budget at N
  is N−76.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 —
  measured constancy shape at t5/t6/t8/t10 and through t11
  depth 1 (reuse until a curve splits; never Branch B
  mod-8). `--branch A`.

## 2. Pricing N=11000 (off t11's second censored loss, iso+veto-gated)

Measured/forecast Branch A anchors (diag Lmax = max NODE
loss_from_N over both stability trees, unless censored):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| t10 | 9 | 19 | 48 | 2 | 2000 | 1271 | 1340 |
| t11 | 10 | 21 | 52 | 4 | 2100 | ≥2073 censored, d1 rep16 | — |
| t11 esc. | 10 | 21 | 52 | 4 | 4200 | **≥4194 censored, d1 rep32, EXIT:4** | — |
| t12 | 11 | 23 | 56 | 7 | 5000 priced | vetoed, not run | ? |
| t14 | 13 | 27 | 64 | 6 | 8000 priced | vetoed, not run | ? |
| t15* | 14 | 29 | 68 | 5 | 9000 priced | vetoed, not run | ? |
| t16* | 15 | 31 | 72 | 3–5 | 10000 priced | vetoed, not run | ? |
| **t17*** | **16** | **33** | **76** | **5–7** | **11000** | **?** | ceil10(76+Lmax+15) |

- The t11 veto is inherited, not re-litigated (t16 sheet
  §2): hidden ≥4194 at N=4200 exceeds budget 4148 at
  depth 1, tree incomplete; binding loss **grew with N**
  (≥2073 @2100 → ≥4194 @4200) while non-binding nodes were
  N-invariant — consistent with a structural mechanism
  (degree drop in the true half, deg_w=g leading
  coefficient exactly zero) as well as extreme
  conditioning. If structural and shared at high-v₂ reps,
  no N prices t17. Hence Gate B: t11 stop diagnosed/lifted
  first; N=11000 is the price *conditional on that
  diagnosis*, not a substitute for it. Iso gate is
  additional, not a substitute: discharging the star does
  not lift the veto, lifting the veto does not discharge
  the star, and cond1=1 landing (already true) lifts
  neither.
- Sizing, conditional on Gate B clearing with t11 explained
  as conditioning: t11-equivalent forecast ≳5130 (censored
  ≥4194 + two remaining depths at +468, t11_diag_reprice
  §4), degree-scaled 33/21 ≈ 8061, +T 76 ⇒ ≈8137 floor
  before censoring excess. Cross-check: t16's priced 10000
  scaled by 33/31 ≈ 10645. **N=11000** (budget 10924 =
  1.34× the degree-scaled forecast, 2.60× t11's censored
  4194, 1.10× t16's vetoed 10000) leaves ≈2863 bits
  headroom over that floor, absorbing (a) censoring excess
  in ≥4194, (b) a t11→t17 conditioning step across four
  unmeasured rungs (t12/t14/t15/t16, all vetoed — no
  intermediate Lmax to interpolate from), (c) s-uncertainty
  from iso discharge (s up to 7, 126 exclusions vs t11's
  14) priced as headroom, not a loss formula. Loss is
  per-curve conditioning; degree scaling sizes overshoot
  off the worst anchor only, it is not a prediction.
- Overshoot is cheap vs a burned slot: t11 failed in ~76s
  @N=2100, ~205s @N=4200; t10's full diag @N=2000 took
  ~166s vs an 1800s cap. One rung at N=11000 is the cheap
  option even if Lmax lands near t10's 1271; a saturated
  EXIT:4 here is itself the finding (loss >1.34× the
  degree-scaled t11 forecast). Route-A iso discharge work
  is *not* priced by this sheet and must not fold into the
  diag slot — its own pre-registered slot ahead of t17's
  halving turn (candidate budget ≤63 exact-cert tests +
  re-export; iso plan §§3,5), staffable in parallel swarm
  scope while the veto stands, one heavy CAS at a time.
- Toy/calib N=210 = T+134, on the ladder (…t15 190, t16
  200, +10/rung). Toy/calib PASS says nothing about tree
  N, and must run on the *discharged* export — a toy PASS
  on the with-iso s=5 JSON does not carry to a Route-A
  re-export with a different ker basis.
- Caps: outer **1800s**, `--gp-timeout 600`, explicitly
  retained as ceilings (not predictions) at e=33 given the
  elapsed anchors; a larger cap is a Jason
  machine-commitment decision made *before* the run and
  recorded in the START header, never an in-slot extension.
  `--depth-cap 40` stays a FAIL cap, not a target.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop):** (i) **iso + cond1 gate:**
a schema-v2 export landed *and* the iso star discharged, in
one of exactly two recorded forms — (R) Route-A replacement
re-export with isoUsed=0 and true-row span 16/16 at v=2 stated
in its log (s re-derived, 5≤s≤7, §1); or (J) Route-C B2a
justification accepted by main in writing, named in the START
header, s=5/isoUsed=2 standing with ALGEBRAIC-B2a labels on
the landed v3 JSON. (No form (V): v3 already landed with
isoUsed=2, that door is closed.) In all forms: RESULT line +
EXIT:0 in the export log, verifier PASS 0 errors (iso warning
present iff isoUsed>0), norm-audit landing half satisfied
(§1), and the pre-check below re-enforces cond1=true at the
discharged export's full kernel basis, localDim=rankAug=35,
sigmaD0≠0 mechanically. If the discharged export lands
cond1=false (the t9 outcome) or rankAug<35, this sheet stays
blocked — no N or `--force` fixes it; fix is
adjudication/re-export or a non-Stoll route. `SELMER_JSON`
below is the discharged export's path (default shown is the
v3 path, correct only under form (J); under (R) substitute
the replacement export's path, record its sha256, re-derive
every s/kerSigmaDim/isoUsed/slack token in §4 from it).
N/T/caps/disk do not change across forms.
(ii) driver/helper shas match §0 pins or stop and reprice
(adopting `stoll_halving_v7.py`, or any driver fix for the
t11 mechanism, changes the sha and reprices everything,
including toy/calib reruns).
(iii) **t11 veto — FIRED at writing, must be lifted in
writing before any step runs:** t11 N=4200 EXIT:4, hidden
≥4194 > budget 4148 (`drafts/halving_t11_diag_v6_n4200_20261220.log`,
`drafts/status_2217.md` STOP ruling). Lifts only by a
documented main/Jason decision recording one of:
(a) t11 diag landed RESULT with measured Lmax_t11 satisfying
Lmax_t11·33/21 + 76 ≤ 11000−1000, i.e. **Lmax_t11 ≤ 6315** —
record Lmax_t11 in the diag START header; if Lmax_t11 > 6315
or t11 saturates EXIT:4 again, N=11000 is vetoed as priced,
reprice from that measurement;
(b) a written diagnosis of the loss-grows-with-N mechanism
(structural degree-drop vs conditioning) showing why t17 is
not subject to it, or a driver fix under (ii) with its own
validation; or (c) an explicit main/Jason override accepting
a possibly-saturated rung, recorded as such. Silence, elapsed
time, cond1 landing, or iso discharge do not lift it.
(iv) t12/t14/t15/t16 vetoed diag prices have been
repriced/run or main records why t17 goes first (rollout
order); if any predecessor diag lands saturated EXIT:4
before t17 runs, that reprices §2 the same way.
(v) no other heavy GP/Sage/Lean job live, `free -h` recorded,
outputs absent. No `--force`, no `--allow-partition-union`,
no re-selected test elements — JSON echoed verbatim. Never
hand-edit cond1, isoUsed, or kerDim.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t17_selmer_fast_v3.json   # form (J) only; form (R): substitute replacement export
ISO_JUSTIFIED=0   # set to 1 ONLY under Gate 0(i) form (J), with the written acceptance named in START headers
python3 - "$SELMER_JSON" "$ISO_JUSTIFIED" <<'EOF' || { echo "GATE0 FAIL: export/iso shape drift; t17 halving not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]; justified = sys.argv[2] == "1"
assert d["t"] == 17 and s["cond1"] is True, s.get("cond1")
ker = d["kerDim"]
assert len(s["sigmaMatrix"]) == 35 and len(s["sigmaMatrix"][0]) == ker, "sigma not on full ker basis"
assert 5 <= ker <= 7, f"s={ker} outside [5,7] (with-iso ker / kerDimUpper bounds)"
assert s["localDim"] == s["rankAug"] == 35 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["depUsed"] == 0 and d["slack"] == 14 - ker, "depUsed/slack drift"
if justified:
    assert d["isoUsed"] == 2 and ker == 5 and d["kerDimUpper"] == 7, "form (J) shape drift"
else:
    assert d["isoUsed"] == 0, "iso star open: discharge (R) or record form (J) first"
print(f"GATE0 OK cond1=true s=kerDim={ker} kerSigmaDim=0 isoUsed={d['isoUsed']} slack={d['slack']} justified={justified}")
EOF
test ! -e drafts/halving_t17_toy_v6_20261220.log
test ! -e drafts/halving_t17_calib_v6_20261220.log
test ! -e drafts/halving_t17_diag_v6_n11000_20261220.log
test ! -e drafts/stoll_q_t17_diag_v6_n11000_export.json

# Step 1 — toy (cap 600s; only after Gate 0, incl. iso discharge + t11 veto lift)
{ echo "START t17 toy v6 $(date -u +%FT%TZ) pricing drafts/t17_halving_diag_pricing.md GRH-conditional cond1=true iso-discharged-form=<R|J+acceptance-ref>"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t17_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 17 \
  --selmer-json "$SELMER_JSON" --N 210 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t17_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t17_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t17 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t17_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 17 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 210 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t17_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t17_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t17 DIAGNOSTIC v6 N11000 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t17_halving_diag_pricing.md overshoot-off-t11-censored4194 t11-veto-lifted-per-Gate0iii iso-discharged-form=<R|J+acceptance-ref> no-PASS-claim GRH-conditional cond1=true"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t17_diag_v6_n11000_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 17 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 11000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t17_diag_v6_n11000_export.json \
  >> drafts/halving_t17_diag_v6_n11000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t17_diag_v6_n11000_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export. Replace `<R|J+acceptance-ref>` with the
actual Gate 0(i) form before running — a literal placeholder
in a START header is a Gate 0 failure, not a formality.)

## 4. Gates

(`s` below = kerDim of the discharged export as enforced by
Gate 0, 5≤s≤7; s=5 under form (J).)

- **Toy gate:** preflight `t=17 s=<s> kerDim=<s> kerSigmaDim=0
  rankSigma=<s> sigmaD0_nonzero=1 mode=toy_batch … N=210
  floor=76`, RESULT `stoll_q_toy t=17 s=<s> mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=33 newton_f=1 nprimes=1
  pass=1`, EXIT:0. Anything else = stop; do not run
  calib/tree on a failed toy. `CONFIG/VALIDATION ERROR: …
  cond1=… is not true` + EXIT:2 at any step = JSON drifted
  from the Gate 0 pin — stop, quote nothing, return to
  adjudication; never a cond2 failure, never answered by
  editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=17 s=<s> y0=4
  calib=1 N=210 newton_e=33 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=17 s=<s> kerDim=<s> kerSigmaDim=0
  rankSigma=<s> sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=11000 floor=76 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=76 N=11000 loss_budget=10924`; anything else
  = stop before tree.
- **Diag success:** RESULT `stoll_q t=17 s=<s> cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=11000/11010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=<0, or 2 under form (J)>`
  + EXIT:0. (`GRH=1` expected; `GRH=unknown`/`GRH=0` =
  provenance drift, stop, never quote as upgrade. Under (J),
  `isoUsed=2` expected and ALGEBRAIC-B2a + kerDimUpper=7
  labels travel in the claim sentence; `isoUsed=0` under (J)
  or `isoUsed>0` under (R) = not the Gate-0-pinned JSON,
  stop.) Record Lmax = max NODE loss_from_N over **both**
  stability trees, depth, |Y|; label **diag** in every quote,
  never prod. Then prod is priced, not auto-queued:
  `Np = ceil10(76 + Lmax + 15)`, fresh tree, export
  `drafts/stoll_q_t17_export.json`, Q-verifier
  (`drafts/stoll_q_verifier.py`) ok=1 same slot; claim wording
  carries GRH-conditional + iso-discharge form (R: isoUsed=0
  true span 16/16; J: ALGEBRAIC-B2a, kerDimUpper=7,
  acceptance ref) + verifier-warning labels in one sentence.
  Cond2 alone closes neither t17, Branch A, nor H2 (Coleman
  true-Ann, GRH removal via δ≤honest-slack / δ=0 for the σ
  route, theory identification, Lean wiring remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=16=g diagnostic,
  `11000 − abs_prec` for any negative/low-abs_prec leading
  coefficient) — not NODE max alone, not deg_w<16
  rejected-candidate losses. Record failing rep/depth/path,
  stop, reprice from per-depth increments + remaining tree;
  **no automatic rerun, no ladder, no widened
  tolerance/trust floor.** A saturated EXIT:4 at budget
  10924, after the t11 veto was lifted under §3(iii)(a)/(b),
  falsifies that lift's premise — report as such
  (structural-mechanism evidence), one-escalation-rung-max
  before any second diag, sized by a reprice sheet off the
  extracted hidden loss. EXIT:4 does not reopen the iso
  star; iso discharge does not soften an EXIT:4.
- **Constancy split** (reps disagree mod 4): stop;
  partition-union only under its own priced sheet/main
  decision, never `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record +
  diagnose; never export truncated Y, never extend caps
  in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| + iso-discharge form into
  STATUS/status sheet with GRH labels (plus
  ALGEBRAIC-B2a/kerDimUpper under (J)); rollout t17 cell
  updated (star removed only with §3(i) discharge evidence
  cited — form (J) keeps the B2a label in the cell). Also
  fold the already-landed t17 v3 RESULT (cond1=1 s=5
  isoUsed=2 kerDimUpper=7, verifier PASS 0/4,
  GRH-conditional) into the next status sheet — status_2217
  still quotes t17 as running/no-RESULT. Nothing
  committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: status_2217 (latest status sheet) still describes
  t17 v3 as running/no-RESULT while retry2 has since landed
  RESULT+EXIT:0 with verifier PASS — cond1 exposure had to
  be re-derived from the retry2 log/JSON/verify log directly,
  and any sheet quoting status_2217 for t17 is now stale;
  iso_routeA_t16t17_plan likewise predates the t17 landing
  ("pending: no v3 RESULT yet") though its Route-A numbers
  (27+36 candidates, span 16/16, kerDimUpper 7) check out
  against the landed log. The v6-vs-v7 driver question is
  unresolved in the sheets: v7 cert driver exists with
  self-test 17/17 but every priced diag command still pins
  v6 `stoll_halving.py` — this sheet pins v6 and makes v7
  adoption a reprice trigger rather than guessing. A first
  JSON field dump printed the full testCoeffs matrix
  (44k chars) before the pinned fields; read sigma fields
  selectively.
- Guessed: N=11000 itself (degree-scaled t11 censored
  forecast ≈8137 floor + ≈2863 headroom; cross-check t16's
  10000·33/31≈10645), depth-4/|Y|=4 shape by Branch A
  analogy, caps 1800/gp600 explicitly retained at e=33,
  s-uncertainty priced as headroom, toy/calib 210 by ladder
  — all labelled; s/depth/Lmax/elapsed are measurements,
  EXIT:4 extraction pre-registered so a saturated rung
  still yields a repriceable number. Odd-place normTest
  entries `[2,P25]`/`[2,P35]` residue status not checked
  (no CAS by scope); gated instead of asserted.
- Rule: when a curve's export lands between status sheets,
  the next pricing sheet must cite the RESULT log + verify
  log directly and flag the status sheet stale in its
  bookkeeping gate (done §4), because "running/no-RESULT"
  prose otherwise keeps vetoing cond1 claims that are
  already measured — and conversely cond1 landing must not
  be read as lifting the iso star or the t11 veto: t17 now
  has cond1=1 at s=5 *and* both vetoes fully in force, so
  Gate 0 keeps the three gates (iso discharge, t11 veto
  lift, queue order) mechanically separate with numeric
  thresholds (s∈[5,7], Lmax_t11≤6315), neither one's
  clearing evidence about another. Driver-version pins
  (v6 vs v7) belong in every diag sheet's Gate 0 until main
  records which driver is canonical.
