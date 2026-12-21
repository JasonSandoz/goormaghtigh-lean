# Branch B cond2 summary — C7 / C13 evidence chain, C19 + GRH + 269 remaining

Date: 2026-12-19 ~23:20 PST (H2 swarm6 4/10). Disjoint scope:
this file only. No Lean check, no git, no heavy CAS by author;
nothing committed/pushed/submitted. This sheet synthesises
landed logs/exports only; it computes nothing new.

**Headline.** Branch B cond2 now has real computed evidence at
both C7 (validation) and C13 (first genuine gate): both halving
runs EXIT:0 with `cond2=1`, depth 1, |Y|=4, N-stable, calibration
and constancy asserted. C7's gate proper remains the vacuity
argument (`im_eq_pi2Gamma`, unconditional); its q-run is
validation plumbing only. C13's `q_computed` PASS is genuine
cond2 evidence **but GRH-conditional and carrying the omitted-
prime [269] audit debt** — it does not close C13, H3, or H2.
C19 cond2 has not been run at all. Note `drafts/status_2217.md`
(23:07 PST) predates the 07:14–07:20 UTC halving logs below and
its "no cond2 annihilator row exists / C13 GP cost unmeasured"
lines are superseded by §2–§3 here; fold both into the next
main-agent status/md pass, do not stack another status sheet.

## 1. What cond2 is (one paragraph, exact)

Γ = ⟨D0⟩; cond1 is ker σ ⊆ ⟨d0⟩; cond2 is
`q(i(X)+Γ) ∩ im σ ⊆ π₂(Γ) = {0, σ(d0)}` with Branch B disk
X = {y ≡ 4 mod 8}, representatives y = 4, 12, 20, 28, halving
tree at p=2 (`drafts/branchB_finish.md` §1,
`drafts/cond2_vacuity_screen.md` §1). Cond2 + cond1 ⇒ every
rational endgame point lies in saturation(⟨D0⟩) ⇒ the Stage-1
Coleman D0-log row `[1,0,…,0]`, A(2)=1 is a true-Ann row for the
slice (modulo the theory-bridge fields in §4). Stage-1 rows
alone annihilate log D0 only — necessary, not sufficient —
until cond2 lands per curve.

## 2. C7 evidence chain (unconditional; vacuity is the gate)

1. **Selmer.** `drafts/pari_20261219_c7_selmer_fast16.log`:
   `RESULT c7_selmer PASS rank=17 kerDim=1 … sigma_rank=15/15
   cond1=1 g0ok=1 … isoUsed=0 depUsed=0`; bnfcertify=1
   (unconditional, `drafts/branchB_finish.md` §0). JSON
   `drafts/c7_selmer_export.json`, verifier PASS.
2. **Vacuity (the actual C7 cond2 discharge).** s=1,
   kerSigmaDim=0, rank σ=1, σ(d0)=e₁₁≠0 ⇒
   im σ = {0, σ(d0)} = π₂(Γ), tag `im_eq_pi2Gamma`, q not
   needed (`drafts/cond2_vacuity_screen.md` §2 — C7 is the
   only vacuous curve in the whole screen). Unconditional:
   certify=1, isoUsed=0, so no GRH/iso bookkeeping can revoke it.
3. **Halving validation run (plumbing licence, not the gate).**
   `drafts/stoll_q_c7_validation_20261219.log`:
   `RESULT stoll_q t=7 s=1 cond2=1 tag=q_computed_validation
   depth=1 |Y|=4 N=90/100 stable=1 constancy=mod8 calib=1
   GRH=0` + `EXIT:0`. Export `drafts/stoll_q_c7_export.json`:
   acceptance all true (N-stability, calibration, constancy,
   depth<cap 40, excluded empty, Newton cert e=13 f=1),
   `cond2_excluded_in_Y=[]`, provenance flag
   `VALIDATION-ONLY-NOT-C7-GATE` verbatim. Y is identical across
   all four representatives. This validates halve()/pairing/
   constancy plumbing at C7 scale (runtime ~7s in export header)
   and prices nothing linearly for C13/C19 (genus 6→12→18,
   e 13→25→37).

## 3. C13 evidence chain (first genuine gate; GRH + 269 attached)

1. **Selmer.** `drafts/pari_20261219_c13_selmer_fast4.log`:
   `RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27 cond1=1
   g0ok=1 isoUsed=0 depUsed=0 GRH=1`. JSON
   `drafts/c13_selmer_export.json`; generic verifier PASS after
   the f-truncation fix (verifier bug, top term 4y^(2t−1)
   dropped at two sites; `drafts/status_2217.md`). Verifier
   PASS certifies the finite matrix/kernel data only — it never
   upgrades GRH.
2. **Not vacuous.** s=2, rank σ=2, |im σ|=4 vs |π₂(Γ)|=2: two
   extra elements had to be shown absent from Y
   (`drafts/cond2_vacuity_screen.md` §2).
3. **GP Hilbert helper priced at C13 scale.** Slow helper:
   `drafts/pari_20261219_halving_gp_calib_c13.log` EXIT:124
   after the mu=1 zero PAIRVEC (expiry, not partial success).
   Fast helper: `drafts/pari_20261219_halving_gp_fast_calib_c13.log`
   `RESULT … ok=1 elapsed_ms=38103` + `EXIT:0`, PAIRVEC idx=2 =
   σ(d0) vector. Toy batch `drafts/halving_c13_toy_fast.log`:
   mu1_zero=1, mu_minus_z_sigmaD0=1, pass=1, 37.2s, EXIT:0.
   Calibration timings quote only at the t measured.
4. **First real run correctly refused.** `drafts/stoll_q_c13_20261219.log`:
   N=130, trust floor T=2e+10=60 violated at depth 1
   (min_abs_prec=57, loss_from_N=73), EXIT:4, no pairing
   consumed, no truncated Y. This is the guard working, not a
   cond2 failure.
5. **Rerun PASS.** `drafts/stoll_q_c13_20261219_n170.log`:
   `RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1
   |Y|=4 N=170/180 stable=1 constancy=mod8 calib=1 GRH=1
   isoUsed=0` + `EXIT:0` (ladder N += 40, whole tree rerun, no
   resume across N). Export `drafts/stoll_q_c13_export.json`:
   acceptance all true, `cond2_excluded_in_Y=[]`, Y identical
   across representatives 4/12/20/28, Newton cert e=25 f=1,
   runtime ~245s, header `grh: true`, selmer JSON sha256
   pinned. Y = {0, σ(d0), v, v+σ(d0)} shape with the two extra
   im-σ elements absent — exactly the §1 inclusion.
6. **Not yet on record:** an independent Q-verifier run
   (`drafts/stoll_q_verifier.py drafts/stoll_q_c13_export.json
   drafts/c13_selmer_export.json`, per `drafts/c13_halving_runbook.md`)
   recomputing cond2 from exported Y+σ. Until that RESULT line
   exists, C13 cond2 is exporter-asserted finite data, however
   clean the acceptance block. Same for the C7 validation export.

## 4. What remains

### C19 cond2 — not started, three prerequisites first
- Selmer on record only as log: `RESULT c19_selmer rank=46
  kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 GRH=1`
  (`drafts/pari_20261219_c19_selmer_fast3.log`). Quote
  kerDimUpper=7 (threshold 16), never bare 6, while isoUsed=1.
- **No Selmer JSON / verifier PASS yet** (`drafts/c19_export_fast_plan.md`
  is the plan; no `c19_selmer_export.json` in drafts/). Halving
  must not precede the JSON whose testCoeffs/testLabels it echoes.
- **Iso row at v=2** (one ALGEBRAIC-B2a row, true span 17/18):
  replace with a true row or supply B2a justification before
  cond2 is trusted — it can shrink the exported kernel below
  true Selmer, the direction that voids Route A robustness
  (`drafts/branchB_finish.md` §3). Not critical-path for the
  kerDim bound; critical for trusting im σ.
- Then halving: s=6, 62 extra im-σ elements to exclude,
  e=37, trust floor T=84, N priced from measured C13 loss
  (73 bits at N=130; do not extrapolate the old N≥84 floor
  blindly — C13 needed 170). Depth/|Y| unknown until run;
  depth cap and N-ladder pre-registered, cap hit = reported
  FAIL, never truncated Y. t19 Branch A reuses this field; no
  duplicate bnfinit.

### GRH — C13 and C19, unchanged by cond2
- C13: full + quotient bnfcertify both EXIT:124 @3600s,
  pre-registered no-rerun; δ = δ_class + δ_unit both unbounded
  `[0,∞]`, slack 8 (`drafts/grh_delta_c13_t9.md` §1). Slack is
  headroom, not progress. σ route needs δ=0 or a cond1-immunity
  proof; δ ≤ slack alone closes only the rank bound, and only
  provisionally until computed-ambient injection (B1/B2a) is
  proved. GS bound gives 9 > 8, conditional — closes nothing.
- C19: certify not attempted; C13 precedent + t9 quotient
  expiry make a speculative slot unjustified — diagnostic
  first, longer caps are a Jason machine-commitment decision.
- Consequence: C13 cond2 PASS inherits `GRH=1` from its Selmer
  ambient. A larger true ambient could enlarge s or break
  cond1 (dangerous direction); the Y computation itself is
  finite and exact at stated precision, but its interpretation
  as cond2 for the true Selmer group is GRH-conditional until
  δ is discharged or the label is carried in the H3 leaf.

### 269 — C13 omitted-prime audit, still owed
- `omittedModelBadPrimes=[269]` in `drafts/c13_selmer_export.json`,
  carried verbatim into `drafts/stoll_q_c13_export.json`
  provenance: "audit owed/deferred, omission not yet justified".
  269 is an unramified index prime (index 2^12·269), listed in
  modelBadPrimes but given no local rows; generic verifier
  emits it as a warning ("omission must be justified (269 rule)
  before import", `drafts/c13_verify_report.md`).
- Discharge = justify under the 269 rule (why no local condition
  at 269 can shrink the kernel / affect σ coordinates) or
  include/account for 269. Until then the C13 export — Selmer
  and now q — is not importable as a completed certificate,
  independent of GRH. C7 has no such omission; C19 export must
  ship with `omittedModelBadPrimes` empty or justified (269 lesson).

### Theory / Lean landing (all curves)
- Pairing rows THEORY-BRIDGE-B2a, fake-Selmer/kerPsiDim B2b,
  rank bound B3, Stoll Thm 2.1 S1a, Q-constancy Cor 3.2 label,
  J(Q₂)[2]=0 Newton cert per curve, Coleman precision-to-
  exactness: labelled fields, proved in-file or carried in the
  leaf, never transcription-filled (`drafts/branchB_finish.md` §4).
- Lean: C7 `ImEqPi2Gamma` fused field first (calibration
  artifact), then C13 `QSetInclusion` (σ 27×2, qSet=Y,
  generator-transcribed), C19 σ 39×6 after §4 prerequisites.
  Serialized, main agent only, minimal imports, EXIT:0 +
  standard axioms before any closure wording. GateCert3 finite
  EXIT:0 proves finite gate/assembly only.

## 5. Exact claims allowed / forbidden

Allowed (with paths/labels in the same sentence):
- "C7 cond2 is vacuous (`im_eq_pi2Gamma`), unconditional
  (bnfcertify=1, isoUsed=0); halving validation run EXIT:0,
  cond2=1, N=90/100 stable, validation-only."
- "C13 cond2 computed PASS: `q_computed`, depth 1, |Y|=4,
  N=170/180 stable, calib=1, EXIT:0 — GRH-conditional,
  [269] audit owed, Q-verifier recomputation not yet on record."
- "C13 Selmer kerDim=2 verifier-passed as finite data, still
  GRH-conditional; C19 kerDimUpper=7 ≪ threshold 16, isoUsed=1,
  GRH-conditional, cond2 not run."
- "Branch B Stage-1 rows exist for C7/C13/C19; C7's is
  true-Ann modulo theory fields, C13's modulo theory fields +
  GRH + 269 + Q-verifier, C19's is Stage-1 only."

Forbidden:
- "C13 closed / Branch B closed / H3 closed / H2 closed" —
  GRH, 269, Q-verifier, theory fields, and Lean instantiation
  all remain; C19 cond2 unrun.
- "C13 cond2 unconditional" or dropping `GRH=1` / [269] from
  any C13 sentence; "verifier PASS" for the q-export (only the
  Selmer export has one); quoting the N=130 EXIT:4 refusal or
  the slow-helper EXIT:124 as cond2 failures, or the mu=1 zero
  PAIRVEC as partial success.
- "C7 gate proved by halving" (gate is vacuity; q-run is
  `VALIDATION-ONLY-NOT-C7-GATE`); bare "C19 kerDim=6" without
  kerDimUpper=7/isoUsed=1; "slack 8" for C13 without
  "δ unbounded"; extrapolating C7/C13 timings, depth, or N to
  C19 as measurements.
- Any commit/push/submit wording — nothing here is approved
  for that; the 14cc796 approval was for that commit.

## Friction footer

- Trouble: the cond2 evidence landed across six files in
  ~6 minutes (fast-helper calib, toy batch, C7 validation,
  C13 refusal, C13 rerun, two exports) while the live status
  sheet still says "no cond2 row exists, C13 cost unmeasured";
  the refusal log (EXIT:4) and slow-helper expiry (EXIT:124)
  sit next to the PASS and are one careless grep away from
  being quoted as failures, and the q-exports' all-true
  acceptance blocks invite "verifier-passed" wording that no
  Q-verifier run yet supports.
- Rule: every cond2 claim states curve + tag
  (`im_eq_pi2Gamma` / `q_computed` / `q_computed_validation`)
  + GRH/iso/269 labels + Q-verifier status in the same
  sentence; halving RESULT lines land in the live status sheet
  the same turn (supersede in place, never stack); refusal/
  expiry logs are quoted only with their guard reason.
- Expected effect: C13's genuine PASS gets credited without
  laundering GRH/269, C19 prerequisites (JSON, iso row) get
  staffed before a halving slot is burned, and no future brief
  re-prices C13 halving from the stale status sheet.
