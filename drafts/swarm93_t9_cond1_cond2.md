# swarm93 4/10 — t9 cond1 defect + enlarged-Γ cond2 diag after cert=1 (2026-12-21)

Scope ONLY this file. No Lean/git/heavy/dispatch run by author.
Baseline `drafts/swarm92_t9_bind2.md`; re-checked on disk after
`drafts/delta_certify_verdict.md` landed.

## Verdict (quote exactly, nothing stronger)

**t9 field certified: `cert=1`, δ_class(t9)=0, GRH removed for t9
class group/units. cond1 defect under Γ=⟨D0⟩ is unchanged and now
rests on a certified ambient: cond1=0, s=4=kerDim, ker σ=⟨v⟩,
v=T1=(1,0,1,1), d0Coords=(1,0,0,1), σ(d0)≠0. Enlarged
Γ=⟨D0,D1⟩ repair is still a code/record claim: bind RESULT NOT
landed, registry NOT updated, enlarged-Γ cond2 diag NOT run
(`diag_lmax=null`, `prod_N=null`). cert=1 closes no curve/leaf;
cond2, Coleman, assembly still owed.**

## 1. What cert=1 changed — and what it did not

- Landed (`drafts/delta_certify_verdict.md`, run 50854840015,
  EXIT:0, slot.log sha256 `ead2820f…bc5b24`):
  `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`
  and monitor `verdict=CERTIFIED pct=99.98 delta_paid=1 grh=0
  closes=none`. Hence bnfcertify=1 at t9, δ_class(t9)=0 ≤ B=2
  (δ_unit=0 already), tightest remaining B=2 field is t12 alone.
- This kills the standing caveat in `t9_cond1_adjudication.md` §3
  ("GRH / fake-Selmer — open": s=4 and v's existence were
  GRH-conditional on uncertified bnfinit, clgp order 2): certified
  clgp=2, fu=8 match the v3 export exactly, so the ambient/Selmer
  dimensions the defect lives in are no longer GRH-conditional.
  Quote scope exactly as the verdict does — GRH removed for t9
  class group/units — not "t9 unconditional" full stop: theory
  labels (B2a σ identification, B2b/fake=Selmer), saturation
  UNKNOWN, and Stage-1/halving ≠ true-Ann all still travel.
- cert=1 does **not** repair cond1, move ker σ, or touch σ values.
  Defect as adjudicated (`t9_cond1_adjudication.md`, genuine; the
  2026-12-19 cond1=1 was the vacuous s=1 ⟨d0⟩-only test): v3
  export s=4=kerDim, threshold 6, slack 2, Σ 19×4 rank 3,
  kerSigmaDim=1, ker σ=⟨(1,0,1,1)⟩, σ(d0)≠0 (weight 4), verifier
  PASS 0/2; raw-Hilbert paircheck PASS on record (run 50848701579:
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1
  calls=38`, EXIT:0). Under Γ=⟨D0⟩ cond1=0 permanently; repair
  requires D1 with coords ∈ {T1=(1,0,1,1), T2=(0,0,1,0)} only
  (`t9_enlarged_gamma_plan.md` §0.1) — 12 other Selmer classes do
  not repair it. (New `banked_20261221_t9pairing_50860145612.log`
  is BDDF pairing work, not this paircheck; do not conflate.)

## 2. Enlarged-Γ state: D1 in hand, triple still 2/3, diag not run

Unchanged since swarm92 except the cert=1 label above:

- D1 candidate landed: survivor transcript `drafts/t9_survivors.md`
  (run 50855564578, EXIT:0, `RESULT t9_d1 stage=B scanned=6161972
  survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1
  status=EXHAUSTED … exact=1`; 2 records = **1 distinct** divisor,
  label T1, coords [1,0,1,1], ambient support {0,2,4,5,6,8},
  saturation UNKNOWN) + `drafts/t9_t1_record.json` +
  `drafts/t9_t1_exact_verifier.log` (thin, 2 lines) +
  `drafts/t9_t1_enlarged_config.json` (Γ=⟨D0,D1⟩, 4 cosets,
  π₂(Γ)={0,sigmaD0} RHS unchanged, `diag_N_start=1800`,
  **`diag_lmax=null`, `prod_N=null`**, prod rule
  `ceil10(44+Lmax+15)` from landed diag Lmax only) + binder
  `drafts/t9_d1_bind.py`, gate `drafts/t9_enlarged_cond2.py`,
  driver `drafts/t9_cond2_4coset_driver.py` (code only).
- **Bind RESULT owed:** no landed log contains `RESULT t9_d1_bind
  pass=1`, `gate_accept=1`, or any enlarged-cond2/driver RESULT
  (grep `drafts/*.log|*.md`: hits only in swarm88/90/92 sheets
  naming the absence; strings otherwise exist only as `print`
  templates). Quotable triple (transcript + record + bind RESULT
  log) remains 2/3. "cond1 repaired" from file presence is a
  misquote; correct form: repaired only under enlarged
  Γ=⟨D0,D1⟩ pending bind RESULT.
- **Registry owed:** `drafts/t9_all_ker_witnesses.py` still
  predates the T1 record: "NO witness claimed, incl. T1/T2;
  cond1 repair NOT claimed", template
  `targets_T1_T2_witnessed=0 cond1_repair_claimed=0 grh=1`.
  Superseded for T1 only; T2 still unwitnessed. Do not quote
  span dim 3 until registry registers T1 and reruns with a
  landed RESULT log.
- **Diag owed:** no `stoll_q_t9_enlarged*` export, diag RESULT,
  or verifier; no Y, no Lmax, no cond2 claim of any tier.
  N=1800 is a starting price (4 cosets ≈ doubles tree work vs
  ⟨D0⟩ pricing); no silent N/cap escalation. Diag buys Lmax
  pricing only — cond2 claim waits for prod at
  `ceil10(44+Lmax+15)` + same-slot verifier, then Coleman p=5
  rows annihilating log D0 **and** log D1, Lean cond1 field
  naming Γ=⟨D0,D1⟩.
- **New stale-label hazard from cert=1:** every t9 artefact above
  hardcodes the now-superseded current label — record `"GRH": 1`,
  config/driver/gate labels "GRH-conditional … certifyMode=0",
  bind output templates `GRH=1` (`t9_d1_bind.py:239,270,275,280`),
  registry `grh=1`. Historical `GRH=1` inside the survivor
  RESULT/record is provenance and stays; but a bind/registry/diag
  RESULT landed now quoting `GRH=1` as the standing label would
  re-assert a falsehood and contradict `delta_paid=1 grh=0`.
  Output labels must be patched to carry cert=1/δ_class=0 before
  those runs, not folded around afterwards.

## Labels whole (every quote)

t9 Branch A, field certified (`cert=1 clgp=2 fu=8`,
δ_class=0≤B=2, δ_unit=0, GRH removed for class group/units),
s=4=kerDim, threshold 6, slack 2, kerSigmaDim=1, ker σ=⟨v⟩,
v=T1=(1,0,1,1), d0Coords=(1,0,0,1), σ(d0)≠0, σ(D1)=0, cond1=0
under ⟨D0⟩ (genuine, paircheck PASS), repaired only under
enlarged Γ=⟨D0,D1⟩ pending bind RESULT, cond2 not run,
saturation UNKNOWN, Stage-1/halving not true-Ann, isoUsed=0,
B2a/B2b theory labels travel, H2 OPEN, closes no curve/leaf,
nothing uploadable.

## Exact next step (main-held; none run here)

1. **Label patch, then light bind (non-heavy):** patch output
   labels only in `t9_d1_bind.py` templates (keep provenance
   checks parsing survivor/record `GRH=1` verbatim) to emit
   `cert=1 delta_class=0 grh_field=0` in place of standing
   `GRH=1`; same for registry template. Then
   `python3 drafts/t9_d1_bind.py --self-test`, then
   `python3 drafts/t9_d1_bind.py` to a new refuse-overwrite log.
   Accept only EXIT:0 + `RESULT t9_d1_bind pass=1 … records=2
   distinct=1 label=T1 coords=1,0,1,1 gate_accept=1
   driver_self_test=1 driver_check=1 cond1_enlarged=1
   cond2=not_run cert=1 delta_class=0 s=4 slack=2
   saturation=UNKNOWN closes=none`. Missing RESULT = failure at
   any EXIT; drift refusal = STOP, never re-derive targets.
2. **Registry:** register T1 (exact Mumford + support
   {0,2,4,5,6,8}) in `t9_all_ker_witnesses.py`, rerun `--table`,
   land RESULT log with patched label; ceiling unchanged
   (registry pays no δ by itself — already paid by cert=1).
3. **Diag slot (one heavy CAS, mem-gated, caps frozen):**
   `python3 drafts/t9_cond2_4coset_driver.py --d1-record
   drafts/t9_t1_record.json --N 1800 --disk-reps
   4,8,12,16,20,24,28,32 --out
   drafts/stoll_q_t9_enlarged_diag_export.json`, same-slot
   verifier, RESULT+export+verifier in artefact; cap/depth hit
   = FAIL with partial Y, never truncated PASS.
4. Fold cert=1 + bind + registry + diag into
   STATUS/plan/OBLIGATIONS same turn, labels whole; strike stale
   cond1=1 shorthand (`branchA_t9t10_export_queue.md:26`,
   `lts_coleman_p5_bridge.md:24`, `lts_packaging_plan.md:29`)
   and stale GRH-conditional t9 labels in the same fold.

FOLD: Trouble: fifth consecutive t9 state sweep (swarm88–90, 92,
93) with bind RESULT + registry + diag still owed; cert=1 landed
in the interval and instantly made every hardcoded `GRH=1`
standing label in the bind/registry/config/driver templates
false, so the previously-specified bind acceptance string is now
itself a misquote if run unpatched. Rule: when a certify/delta
verdict lands, grep the affected curve's pending RESULT templates
for the superseded label token and patch output labels (never
provenance checks) before the next run; main dispatches the light
bind instead of commissioning a sixth state sheet. Measure: next
t9 artefact = `t9_d1_bind pass=1 … cert=1 delta_class=0` RESULT
log + updated registry table log, then diag RESULT+export+
verifier; intervening t9 state sheets = 0.
