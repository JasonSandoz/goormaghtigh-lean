# t16 halving diagnostic pricing — conditional on iso discharge + cond1, diag N=10000, t11 veto FIRED (swarm28 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing by itself; main agent owns the slot decision, one
heavy CAS at a time, and t16 queues behind t12/t14/t15 in rollout
order (`drafts/cond2_rollout_remaining.md` §2 row `t16*`, order 6,
excl 6 nominal, e=31/T=72, amb 56, slack 10 (8 honest);
`drafts/t16_export_queue.md` header counts it order 7 after
t10→t9→t11→t12→t14→t15* — either way it does not leapfrog
t12/t14/t15).

Sources: `drafts/t16_export_queue.md` (pinned constants, iso star
§0, norm-audit §0, acceptance gates §4),
`drafts/pari_20261219_t16_selmer_fast1.log` (v1),
`drafts/t16_selmer_fast_v3.gp` (generated, sha256
`ae95bb15…e73ca7f`, rechecked at writing; corrected normTest at
line 709, as-executed residue entries absent — see §1),
`drafts/pari_20261220_t16_selmer_v3.log` (in flight at check:
START 2026-12-20T10:48:20Z, disc/index/sign/clgp/dec lines match
export queue §1, ends in gram2 b idx=4, no RESULT, no EXIT, no
`drafts/t16_selmer_fast_v3.json`, no verify log yet); anchors
`drafts/t15_halving_diag_pricing.md` (N=9000, veto+norm-audit
gated), `drafts/t14_halving_diag_pricing.md` (N=8000, veto-gated),
`drafts/t12_halving_diag_pricing.md`, `drafts/t11_diag_reprice.md`,
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4,
hidden ≥2073), `drafts/halving_t11_diag_v6_n4200_20261220.log`
(EXIT:4, hidden ≥4194), `drafts/status_2217.md` (t11 STOP
ruling), `drafts/halving_t10_diag_v6_n2000_20261220.log`
(Lmax=1271), `drafts/iso_row_replacement_plan.md` (Route A/B/C);
driver `drafts/stoll_halving.py` (sha256 `82e9b5ec…e7bd`) +
helper `drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…da07`),
shas rechecked at writing. No `drafts/halving_t16*` /
`drafts/stoll_q_t16*` existed at check.

**Verdict: conditional price only, and currently NO-GO three
ways. Exact price, once all gates clear: toy+calibration at
N=200, then ONE diagnostic tree at N=10000 (stability pair
10000/10010), outer cap 1800s, `--gp-timeout 600`. Gate A
(iso star, the defining t16 gate): the 2 iso-completion rows at
v=2 must be discharged — replaced by certified true rows with a
re-export (Route A, preferred), or B2a-justified and accepted by
main in writing (Route C) — before any halving result is trusted;
the v3 export alone does not discharge it, and a diag run on the
un-discharged s=3 kernel would price a kernel that may be smaller
than true Selmer, the direction that voids cond2 (export queue
§0, rollout §2.1). Gate B (cond1): a schema-v2 export must land
with cond1=true at the full kernel basis of the *discharged*
export and verifier PASS — at check the v3 run had produced no
export, and the v1 `cond1=1` is not canonical (sigma wrt `<d0>`
only, s=1, not the 3-dim kernel — export queue §0); cond1 wrt
the with-iso ker s=3 does not transfer if replacement changes
the ker basis, it must be re-earned on the re-export. Gate C
(t11 veto, §3 Gate 0(iii)): FIRED — t11's N=4200 escalation
EXIT:4'd saturated again (hidden loss ≥4194 > budget 4148,
rep32/depth1), which under `drafts/t11_diag_reprice.md` /
`drafts/status_2217.md` is STOP: no ladder, no widened tolerance,
no cond2 claim; t12's N=5000, t14's N=8000 and t15's N=9000 are
vetoed as priced ahead of t16, and t16 does not leapfrog them.
Until the iso star is discharged *and* the t11 stop is lifted by
a documented main/Jason decision of the form §3 specifies, the
commands in §3 must not run at any N, even if cond1 lands true
tomorrow. Diag = pricing data only, no PASS claim, never quoted
as prod.**

## 1. t16 inputs (pinned; export-/discharge-dependent tokens marked)

- Branch A, t=16, genus 15, degree e=31, ambientDim=56,
  S_fin = [2,3,7,101,107,8651143,
  3093114177462977494686107993820441047204845537] (3 is the
  unramified anchor, the rest model-bad),
  modelBadPrimes = [2,7,101,107,8651143,P46], omitted=[]
  required, targets [15,7,6,5,2,4,9], M 56x56, sigma
  localDim=33=2t+1, minimalS non-null expected
  {size 48, rank 45, kerDim 3} (3 unramified anchor; a null
  minimalS is a generator/verifier mismatch = STOP, contrast
  t9/t12/t15 — export queue §1; minimalS kerDim inherits the
  iso upper-bound status while iso rows stand).
- Expected from v1 measurement (to be re-earned by v3, not
  assumed): rank=53, kerDim=3, nominal slack=10,
  **kerDimUpper=kerDim+isoUsed=5, honest slack=13−5=8**,
  isoUsed=2 (both at v=2; true-row span 13/15 before
  completion), depUsed=0, clgp=[1,[],[]], fu=15,
  d0=[0,1,0,0,1,1,0,1,1,0,0×46] (56 entries, export queue §1).
  d0Coords / kerSigmaDim / sigmaD0 weight are **unknown until
  the v3 JSON lands** — §4 gates read them off the export,
  never off v1.
- **Iso star (`t16*`), status at check: open, and it changes
  what s means.** True rows at v=2 reached span 13/15 in v1
  (point 3 + quadpair 2 + divpoly m=3: 5, m=4: 3; reserve=0);
  the last 2 rows are iso-completion (pool rank 33/33,
  norm test set {-1,2,5}, constraint rank 3/3 — the correct
  spanning set for Q_2^*/sq; every odd place reached target on
  certified true rows, no odd-place iso). Iso rows are
  ALGEBRAIC-B2a: in some maximal isotropic of ker N_2
  containing the true rows, not proved in Im δ_2, never
  witnesses. Consequences for this sheet, fixed in advance:
  - While the star is open, quote **kerDimUpper=5** (honest
    slack 8), never bare kerDim=3 at exactness strength, and
    gate token `PASS_threshold_iso_upper`, never
    `PASS_threshold`. Threshold consumers are safe
    (dim Sel ≤ 5 ≤ 13); exactness consumers — parity/CT,
    generator search, and cond2 halving trust — may not use
    s=3.
  - **s at halving time is discharge-route-dependent, not
    pinned to 3.** Route A (replacement: exact square certs
    for the uncertifiedIndependent divpoly candidates, v1
    counts m3:81, m4:39, only 2 independent rows needed; Route
    B pool widening only if A fails) re-exports with true rows:
    the ker basis changes and s can land anywhere in
    **3 ≤ s ≤ 5** (s=3 if the true rows cut the same 2 dims,
    up to kerDimUpper=5 if they cut none beyond the true
    13/15 span), exclusion count 2^s−2 ∈ {6,14,30}, slack
    13−s ∈ {10,9,8}. N/T/caps/disk in §2–§3 do not depend on
    s (s has bought no tree-shape change so far; priced as
    headroom), but every s token in §4 must be read off the
    discharged export — §3 Gate 0 enforces s∈[3,5]
    mechanically rather than asserting s=3, so a replacement
    landing s=4/5 is a reprice of tokens, not a sheet failure.
    If s lands outside [3,5], STOP: s<3 contradicts the
    with-iso ker, s>5 contradicts kerDimUpper; suspect port
    drift first (export queue §4 failure routing).
  - Route C (B2a justification accepted by main, no
    replacement): s=3 and isoUsed=2 stand in the JSON, every
    claim carries ALGEBRAIC-B2a + kerDimUpper=5 alongside
    GRH-conditional, and §3 Gate 0 requires the written
    acceptance to be named in the START header
    (`ISO_JUSTIFIED=1` below is that record, not a flag to
    flip casually). Route C is not staffed without a named
    extra local condition (iso plan); silence is not
    acceptance.
  - If the in-flight v3 run itself lands isoUsed=0 with true
    span 15/15, that discharges the star directly (s=3 exact);
    record the span provenance. isoUsed=1 improves
    kerDimUpper to 4, star still open. isoUsed>2 or any
    odd-place iso = STOP/reprice (contradicts v1).
  - Cond2 is not vacuous on any route (s≥3≥2) and not
    pre-settled.
- **Norm-audit (secondary, generation half discharged):** the
  generated v3 exporter carries the corrected norm tests
  `[[-1,2,5],[2,3],[3,7],[2,101],[2,107],[3,8651143],[5,P46]]`
  (line 709, grep-verified at writing; the v1 as-executed
  residue entries `[2,8651143]`, `[2,P46]` — 2 is a quadratic
  residue at both — are absent; v1 non-contamination: normTest
  is read only inside `isoComplete` and the only iso call was
  at v=2 with the correct {-1,2,5}). Landing half owed: the
  landed export must show no odd-place iso, or, if one appears,
  `iso norm constraint rank=2/2` at that place plus the §1
  STOP/reprice — a v3/replacement run needing iso at
  8651143/P46 with the corrected set is exactly the case the
  correction exists for, and it still reopens the star.
- **GRH-conditional, in every claim, same sentence:** certify
  mode=0/result=0 by construction; clgp trivial / fu=15 are
  GRH (`bnfinit` uncertified; certify unattempted at t16, no
  certify log exists, log10|d_K|≈66.3 past the mapped cliff —
  export queue §5). Verifier warnings travel too (expect the
  t10-v3 family plus the ALGEBRAIC-B2a iso warning while
  isoUsed>0; a missing iso warning at isoUsed=2, or any warning
  outside that family, = stop and classify). A halving PASS
  upgrades none of these labels, and neither does iso
  discharge. GRH removal is the δ≤slack route with **honest
  slack 8** (not nominal 10; after Route A, slack=13−s as
  landed) for the rank-bound claim; the σ/cond2 route needs
  δ=0 or a per-field missing-directions argument — slack alone
  does not close it. Never a blind certify rerun.
- Trust floor T = 2e+10 = 4t+8 = **72** (driver `trust_floor`,
  checked before any pairing vector is consumed). Loss budget
  at N is N−72.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 — measured
  constancy shape at t5/t6/t8/t10 and through t11 depth 1
  (rollout §2.1: reuse until a curve splits; never Branch B
  mod-8 reps 4,12,20,28). `--branch A`.

## 2. Pricing N=10000 (off t11's second censored loss, iso+veto-gated)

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
| t14 | 13 | 27 | 64 | 6 exp. | 8000 priced | vetoed, not run | ? |
| t15* | 14 | 29 | 68 | 5 exp. | 9000 priced | vetoed, not run | ? |
| **t16*** | **15** | **31** | **72** | **3–5** | **10000** | **?** | ceil10(72+Lmax+15) |

- The t11 veto is inherited, not re-litigated: the t12 sheet's
  Gate 0(iii) required stopping if t11's N=4200 diag measured
  Lmax ≳4060 or EXIT:4'd saturated again. It did both
  (hidden ≥4194 = max(NODE max 3570, 4200−6 from the
  deg_w=10=g leading coefficient at abs_prec=6), exceeding
  budget 4148 at depth 1, tree incomplete). t12 N=5000,
  t14 N=8000 and t15 N=9000 are therefore vetoed as written;
  t16 inherits the same veto (§3), it does not leapfrog any
  of them. The iso gate is *additional* to the veto, not a
  substitute: discharging the star does not lift the veto,
  and lifting the veto does not discharge the star.
- Why N alone cannot fix t11, and why t16 is veto-gated
  rather than merely upsized: t11's binding loss **grew with
  N** (hidden ≥2073 at N=2100 rep16 → ≥4194 at N=4200
  rep32; rep16 d1 double-back NODE loss 3570 at N=4200 vs
  d0 double 898 at N=2100), while non-binding nodes were
  N-invariant (rep8 d1 double 895→897, rep32 d1 input
  1464→1465). A censored loss that tracks the censoring
  point is consistent with a structural mechanism (e.g.
  degree drop in the true half, so the deg_w=g leading
  coefficient is exactly zero and abs_prec stays ~0 at any
  N) as well as with extreme conditioning. If structural
  and shared across Branch A at high-v₂ reps, no N prices
  t16 — a bigger rung just saturates later. Hence Gate C:
  the t11 stop must be diagnosed/lifted first (§3), and
  N=10000 is the price *conditional on that diagnosis*, not
  a substitute for it.
- Sizing, conditional on Gate C clearing with t11 explained
  as conditioning (not structural): t11 depth-1 censored
  ≥4194 + two remaining halve depths at the largest observed
  t11 increment +468 (`t11_diag_reprice.md` §4, no decay
  assumed) ⇒ t11-equivalent forecast ≳5130; degree-scaled
  31/21 ≈ 7573, +T 72 ⇒ ≈7645 floor before censoring
  excess. (Cross-check: t15's priced 9000 scaled by 31/29
  ≈ 9621.) **N=10000** (budget 9928 = 1.30× the
  degree-scaled forecast, 2.37× t11's censored 4194, 1.11×
  t15's vetoed 9000) leaves ≈2355 bits headroom over that
  floor, absorbing (a) censoring excess in ≥4194, (b) a
  t11→t16 conditioning step across three unmeasured rungs
  (t12/t14/t15, all vetoed — no intermediate Lmax exists to
  interpolate from), and (c) s-uncertainty from the iso
  discharge (s up to 5, 30 exclusions vs t11's 14) priced as
  headroom, not as a loss formula — s has bought no tree
  shape change so far, but depth/|Y| for t16 are
  measurements, not claims. Genus/degree interpolation is
  still not a formula (loss is per-curve conditioning);
  degree scaling sizes overshoot off the worst anchor only.
- Overshoot is cheap relative to a burned slot: t11 failed
  in ~76s at N=2100 and ~205s at N=4200 (START-to-mtime),
  t10's full diag at N=2000 took ~166s against an 1800s
  cap. One rung at N=10000 is the cheap option even if Lmax
  lands near t10's 1271; a saturated EXIT:4 here would
  itself be the finding (conditioning/structural loss
  >1.30× the degree-scaled t11 forecast). Note the iso
  discharge work (Route A cert strengthening) is *not*
  priced by this sheet and must not be folded into the diag
  slot — it is its own pre-registered slot ahead of t16's
  halving turn (export queue §§3,6), staffable in parallel
  swarm scope while the veto stands.
- Toy/calib N=200 = T+128, on the t9–t15 ladder
  (130/140/150/160/180/190, +10/rung): enough for calibration
  pairing at y0=4, far below any tree budget. Toy/calib
  PASS says nothing about tree N, and toy/calib must run on
  the *discharged* export — a toy PASS on the with-iso s=3
  JSON does not carry over to a Route-A re-export with a
  different ker basis.
- Caps: outer **1800s**, `--gp-timeout 600` (t9–t15 caps,
  unchanged). Rollout §2.1 warns depth-4 caps at e≥27
  deserve explicit main pricing rather than inherited
  defaults: this sheet explicitly retains 1800/600 as
  ceilings (not predictions) given the elapsed anchors
  above; if main wants a larger cap at N=10000/e=31, that
  is a Jason machine-commitment decision made *before* the
  run and recorded in the START header — never an in-slot
  extension. `--depth-cap 40` stays a FAIL cap, not a target.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop):** (i) **iso + cond1 gate:**
a schema-v2 export landed *and* the iso star discharged, in
one of exactly three recorded forms — (R) Route-A replacement
re-export with isoUsed=0 and true-row span 15/15 at v=2 stated
in its log (s re-derived, 3≤s≤5, §1); (V) the v3 export itself
landing isoUsed=0 / true span 15/15 (s=3); or (J) Route-C B2a
justification accepted by main in writing, named in the START
header, s=3/isoUsed=2 standing with ALGEBRAIC-B2a labels.
In all forms: RESULT line + EXIT:0 in the export log, verifier
PASS 0 errors in its verify log (iso warning present iff
isoUsed>0), norm-audit landing half satisfied (§1: corrected
normTest grep on the generating `.gp`, no odd-place iso or
rank-2/2 evidence + STOP), and the pre-check below re-enforces
cond1=true at the discharged export's full kernel basis,
localDim=rankAug=33, sigmaD0≠0 mechanically. If the discharged
export lands cond1=false (the t9 outcome) or rankAug<33, this
sheet stays blocked — driver validation refuses before
toy/calib/tree, no N or `--force` fixes it, and the fix is
adjudication/re-export or a non-Stoll route, not halving.
`SELMER_JSON` below is the discharged export's path (default
shown is the v3 path, correct only under forms (V)/(J); under
(R) substitute the replacement export's path, record its
sha256, and re-derive every s/kerSigmaDim/isoUsed/slack token
in §4 from it). N/T/caps/disk do not change across forms.
(ii) driver/helper shas match §0 pins or stop and reprice
(a driver fix for the t11 mechanism changes the sha and
reprices everything, including toy/calib reruns).
(iii) **t11 veto — FIRED at writing, must be lifted in
writing before any step runs:** t11 N=4200 EXIT:4, hidden
≥4194 > budget 4148
(`drafts/halving_t11_diag_v6_n4200_20261220.log`,
`drafts/status_2217.md` STOP ruling). The veto lifts only
by a documented main/Jason decision recording one of:
(a) t11 diag landed RESULT with measured Lmax_t11 satisfying
the headroom check Lmax_t11·31/21 + 72 ≤ 10000−1000, i.e.
**Lmax_t11 ≤ 6048** — record Lmax_t11 in the diag START
header; if Lmax_t11 > 6048 or t11 saturates EXIT:4 again,
N=10000 is vetoed as priced, reprice from that measurement;
(b) a written diagnosis of the loss-grows-with-N mechanism
(structural degree-drop vs conditioning) showing why t16
is not subject to it, or a driver fix under (ii) with its
own validation; or (c) an explicit main/Jason override
accepting a possibly-saturated rung, recorded as such.
Silence, elapsed time, cond1 landing, or the iso star
discharging do not lift it. (iv) t12's vetoed N=5000,
t14's vetoed N=8000 and t15's vetoed N=9000 have been
repriced/run or main records why t16 goes first (rollout
order); if a t12/t14/t15 diag lands saturated EXIT:4 before
t16 runs, that reprices §2 the same way. (v) no other heavy
GP/Sage/Lean job live, `free -h` recorded, outputs absent.
No `--force`, no `--allow-partition-union`, no re-selected
test elements — the JSON is echoed verbatim. Never hand-edit
cond1, isoUsed, or kerDim.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t16_selmer_fast_v3.json   # forms (V)/(J) only; form (R): substitute replacement export
ISO_JUSTIFIED=0   # set to 1 ONLY under Gate 0(i) form (J), with the written acceptance named in START headers
python3 - "$SELMER_JSON" "$ISO_JUSTIFIED" <<'EOF' || { echo "GATE0 FAIL: export/iso shape drift; t16 halving not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]; justified = sys.argv[2] == "1"
assert d["t"] == 16 and s["cond1"] is True, s.get("cond1")
ker = d["kerDim"]
assert len(s["sigmaMatrix"]) == 33 and len(s["sigmaMatrix"][0]) == ker, "sigma not on full ker basis"
assert 3 <= ker <= 5, f"s={ker} outside [3,5] (with-iso ker / kerDimUpper bounds)"
assert s["localDim"] == s["rankAug"] == 33 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["depUsed"] == 0 and d["slack"] == 13 - ker, "depUsed/slack drift"
if justified:
    assert d["isoUsed"] == 2 and ker == 3 and d["kerDimUpper"] == 5, "form (J) shape drift"
else:
    assert d["isoUsed"] == 0, "iso star open: discharge (R)/(V) or record form (J) first"
print(f"GATE0 OK cond1=true s=kerDim={ker} kerSigmaDim=0 isoUsed={d['isoUsed']} slack={d['slack']} justified={justified}")
EOF
test ! -e drafts/halving_t16_toy_v6_20261220.log
test ! -e drafts/halving_t16_calib_v6_20261220.log
test ! -e drafts/halving_t16_diag_v6_n10000_20261220.log
test ! -e drafts/stoll_q_t16_diag_v6_n10000_export.json

# Step 1 — toy (cap 600s; only after Gate 0, incl. iso discharge + t11 veto lift)
{ echo "START t16 toy v6 $(date -u +%FT%TZ) pricing drafts/t16_halving_diag_pricing.md GRH-conditional cond1=true iso-discharged-form=<R|V|J+acceptance-ref>"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t16_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 16 \
  --selmer-json "$SELMER_JSON" --N 200 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t16_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t16_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t16 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t16_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 16 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 200 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t16_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t16_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t16 DIAGNOSTIC v6 N10000 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t16_halving_diag_pricing.md overshoot-off-t11-censored4194 t11-veto-lifted-per-Gate0iii iso-discharged-form=<R|V|J+acceptance-ref> no-PASS-claim GRH-conditional cond1=true"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t16_diag_v6_n10000_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 16 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 10000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t16_diag_v6_n10000_export.json \
  >> drafts/halving_t16_diag_v6_n10000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t16_diag_v6_n10000_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export. Replace `<R|V|J+acceptance-ref>` with the
actual Gate 0(i) form before running — a literal placeholder in
a START header is a Gate 0 failure, not a formality.)

## 4. Gates

(`s` below = kerDim of the discharged export as enforced by
Gate 0, 3≤s≤5; s=3 under forms (V)/(J).)

- **Toy gate:** preflight `t=16 s=<s> kerDim=<s> kerSigmaDim=0
  rankSigma=<s> sigmaD0_nonzero=1 mode=toy_batch … N=200
  floor=72`, RESULT `stoll_q_toy t=16 s=<s> mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=31 newton_f=1 nprimes=1
  pass=1`, EXIT:0. Anything else = stop; do not run calib/tree
  on a failed toy. A `CONFIG/VALIDATION ERROR: … cond1=… is not
  true` + EXIT:2 at any step means the JSON drifted from the
  Gate 0 pin — stop, quote nothing, return to adjudication;
  never a cond2 failure, never answered by editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=16 s=<s> y0=4
  calib=1 N=200 newton_e=31 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=16 s=<s> kerDim=<s> kerSigmaDim=0
  rankSigma=<s> sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=10000 floor=72 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=72 N=10000 loss_budget=9928`; anything else =
  stop before tree.
- **Diag success:** RESULT `stoll_q t=16 s=<s> cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=10000/10010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=<0, or 2 under form (J)>`
  + EXIT:0. (`GRH=1` is the expected token — driver derives it
  from "GRH" in provenance flags, C19/t10 pattern;
  `GRH=unknown`/`GRH=0` means provenance drift = stop, never
  quote as an upgrade. Under form (J), `isoUsed=2` in the
  RESULT is expected and the ALGEBRAIC-B2a + kerDimUpper=5
  labels travel in the claim sentence; `isoUsed=0` under (J)
  or `isoUsed>0` under (R)/(V) means the JSON is not the
  Gate-0-pinned one = stop.) Record Lmax = max NODE
  loss_from_N over **both** stability trees, depth, |Y|;
  label **diag** in every quote, never prod. Then prod is
  priced, not auto-queued: `Np = ceil10(72 + Lmax + 15)`,
  fresh tree, export `drafts/stoll_q_t16_export.json`,
  Q-verifier (`drafts/stoll_q_verifier.py`) ok=1 same slot;
  claim wording carries GRH-conditional + the iso-discharge
  form (R/V: isoUsed=0 true span 15/15; J: ALGEBRAIC-B2a,
  kerDimUpper=5, acceptance ref) + the verifier-warning labels
  in one sentence. Cond2 alone closes neither t16, Branch A,
  nor H2 (Coleman true-Ann, GRH removal via δ≤honest-slack /
  δ=0 for the σ route, theory identification, Lean wiring
  remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=15=g diagnostic,
  `10000 − abs_prec` for any negative/low-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<15
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule; t11
  understated by ≥609 bits on NODE max alone at N=2100 and
  ≥624 at N=4200). Record failing rep/depth/path, stop,
  reprice from per-depth increments + remaining tree; **no
  automatic rerun, no +60 ladder, no widened tolerance/trust
  floor.** A saturated EXIT:4 at budget 9928, after the t11
  veto was lifted under §3(iii)(a)/(b), would falsify that
  lift's premise — report it as such (structural-mechanism
  evidence), one-escalation-rung-max (rollout §2.1) before
  any second diag, sized by a reprice sheet off the extracted
  hidden loss, not by doubling reflexively. An EXIT:4 does
  not reopen the iso star, and iso discharge does not soften
  an EXIT:4 — the two gates are independent (§2).
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never by
  adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| + iso-discharge form into STATUS/status
  sheet with GRH labels (plus ALGEBRAIC-B2a/kerDimUpper under
  form (J)); rollout table t16 cell updated (star removed only
  with the §3(i) discharge evidence cited — form (J) keeps the
  B2a label in the cell even though the gate is discharged).
  Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: three gates stack on one price, and the iso gate is
  the only one that changes the *object* being priced — s is
  3 only under forms (V)/(J) and anywhere in [3,5] under
  Route-A replacement, so every s/excl/slack token had to be
  written route-conditionally instead of pinned (contrast
  t15, where s=5 was merely unlanded); t16's v3 export was
  still mid-run (gram2 stage, no RESULT/JSON) so cond1 at
  full ker is unmeasured and the v1 cond1 is `<d0>`-only;
  the norm-audit is half-discharged (corrected normTest
  grep-verified in the generated `.gp`, residue entries
  absent, but landing half needs the landed export's
  no-odd-iso evidence); and t11's N=4200 EXIT:4 (hidden
  ≥4194) vetoes t12/t14/t15 ahead of t16, so this sheet
  prices off a censored, N-tracking loss with three
  unmeasured rungs between anchor and curve — Gate 0(iii)
  carries the load that N cannot. Rollout order for t16 is
  stated as both 6 (rollout table) and 7 (export-queue
  header); harmless here since both queue it behind
  t12/t14/t15, but the discrepancy cost a check.
- Guessed: N=10000 itself (degree-scaled t11 censored
  forecast ≳7573 + ~2355 headroom; cross-check t15's
  9000·31/29≈9621), depth-4/|Y|=4 shape by Branch A analogy,
  caps 1800/gp600 explicitly retained at e=31, s-uncertainty
  priced as headroom rather than loss, toy/calib 200 by
  ladder — all labelled; s/depth/Lmax/elapsed are
  measurements, and §4's EXIT:4 extraction rule is
  pre-registered so a saturated rung still yields a
  repriceable number.
- Rule: iso-starred curves need their halving sheets priced
  route-conditionally — discharge form (replacement
  re-export / clean landing / accepted B2a justification)
  named in Gate 0 with the s-range each form permits
  (here [3,5], enforced mechanically, not s=3 by inertia),
  because a diag run on an un-discharged iso-shrunk kernel
  spends the slot pricing the wrong kernel and its Lmax
  would not transfer to the discharged one; and when a
  saturated EXIT:4's hidden loss tracks N (4194≈4200−6 after
  2073≈2100−27), downstream diag sheets must gate on a
  written mechanism diagnosis / veto lift with a numeric
  headroom threshold (here Lmax_t11 ≤ 6048), not just a
  larger N — otherwise each successive curve spends its slot
  re-measuring the same censoring point at a higher price,
  and the queue mistakes overshoot for progress. Iso
  discharge and veto lift are independent gates: neither
  one's clearing may be read as evidence about the other.
