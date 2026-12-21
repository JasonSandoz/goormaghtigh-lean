# t9 cond1 repair design — options consolidated, next diagnostic exact (swarm56 6/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted.

**Anti-churn compliance (`t9_gamma_v2.md` §7).** That sheet forbids
a further design layer before a gate artefact exists. Checked on
disk at writing: `drafts/pari_t9_paircheck.log`,
`drafts/pari_20261220_t9_paircheck.log`, and
`drafts/t9_gen_search.py` are all still absent. This file therefore
adds **no new mathematics, boxes, or queue layers**: it is a
one-page consolidation of the repair options already designed
(`t9_cond1_adjudication.md`, `t9_enlarged_gamma_plan.md`,
`t9_d1_search_exec.md`, `t9_gamma_v2.md`,
`t9_paircheck_queue.md`) so the next slot can be launched without
re-reading four sheets. If it is ever cited as progress in place
of the paircheck log, that citation is the process defect §7
names. The next t9 artefact must be a gate log or a driver sha.

## 1. Defect, quotable only whole

**t9 v3 cond1=0 at s=4=kerDim, kerDim 4 / threshold 6 / slack 2,
kerDimUpper=4, kerSigmaDim=1, isoUsed=0, GRH-conditional
(certifyMode=0, certify EXIT:124 on record, clgp order 2),
verifier PASS (0 errors / 2 warnings)**
(`t9_selmer_fast_v3.json` sha256 `7158fdee…21944`, re-hashed at
writing; `t9_v3_verify.log`). Adjudicated genuine: ker σ = ⟨v⟩,
v=(1,0,1,1) in kernel-basis coords, d0Coords=(1,0,0,1),
σ(d0)≠0 (weight 4, 1s at j=12,13,17,19), so ker σ ⊄ ⟨d0⟩ in
the strong form. The 2026-12-19 cond1=1 was void (σ restricted
to ⟨d0⟩, s=1), not contradicted. Basis / candidate-pool /
exporter artefact hypotheses are ruled out; GRH ambient and the
B2a/S1a pairing identification remain standing labels. A cond1
quote without `s=4=kerDim` + GRH label in the same sentence is
void on sight. Halving/cond2 and Γ=⟨D0⟩ Stoll stay blocked.

Targets, exact (do not travel across exports): a second
generator D1 repairs cond1 under Γ=⟨D0,D1⟩ **iff** its Selmer
coords are T1=v=(1,0,1,1) (ambient α1=a0·a2·a4·a5·a6·a8) or
T2=v+d0=(0,0,1,0) (α2=−a4). Pure units; no S-prime generator.
On a hit π₂(Γ) is unchanged (σ(v)=0) but Y is recomputed over
4 cosets and Coleman rows must annihilate log D0 and log D1
(annihilator dim 6, p=5, six disks).

## 2. Repair options, ordered

1. **Enlarged Γ by search (main route, gated).** Sieve search
   for a rational point/divisor class with coords T1/T2, per
   `t9_enlarged_gamma_plan.md` + `t9_d1_search_exec.md` boxes
   and `t9_gamma_v2.md` §3 queue contract verbatim: paircheck
   gate → driver build+pin (`t9_gen_search.py`, calibration
   u=y⇒(1,0,0,1), u=y²⇒0) → first slot A-int+B1–B3+E1
   (8,175,095 tests, wall cap 3600s, benchmark gate for B3) →
   C1a/C1b/C2/D/E2 separately priced, C/D ≤2h then escalation
   review. A-rat is not designed; "stage A done" after A-int is
   a false claim. Existence ceiling: parity gives r∈{2,4} under
   standing labels; r=4 ⇒ D1 exists at unknown height, r=2 may
   miss v ⇒ no D1 at any height. Box exhaustion is evidence,
   never `NONE-EXIST`/r=2 proof.
2. **Off-target class → finite-index Coleman (fallback exit).**
   Any independent class D′≠D0: if r=2, Γ′=⟨D0,D′⟩ has finite
   index and classical Chabauty (annihilator dim 6) closes t9
   with no Stoll — but r=2 must be certified (parity + s=4,
   labels travelling); if r=4 the annihilator rows are false
   data. Off-target hits are labelled OFF-TARGET, never
   "cond1 fixed", and never discarded. Two independent
   off-target classes ⇒ r=4 territory, target existence
   guaranteed (height unknown), widen to full-generator
   Coleman (three extra classes, all 14 non-span classes).
3. **CT / image determination (decision gate, research).**
   im(δ) or Cassels–Tate rank (s−r = 2 if r=2, 0 if r=4)
   decides whether v is in the image before more search spend.
   Fisher-formula implementation is a timeboxed research task;
   no PARI implementation in repo; Magma is a Jason licence
   decision (no licence on record). This is the only route
   converting exhaustion from evidence into a decision.
4. **Coleman true-Ann for t9 without Stoll repair.** Standing
   alternative named in adjudication; needs the same
   finite-index/rank input as option 2 in practice — not a
   shortcut around the missing generator.
5. **Park t9.** GRH removal via δ≤slack=2 is independent of
   cond1 (δ_unit^hi=0 already landed; δ_class≤2 still open,
   GS shave 6 — GS-dead, certify/immunity only) and may change
   s, voiding §1 targets (re-derive first). 4-descent/Sha[2]
   parked (no Magma). Parking blocks no other Branch A curve.

Downstream ceiling, all options: even a T1/T2 hit owes driver/
verifier generalisation to Γ=⟨D0,D1⟩ (pinned D1 record, no
hand-edited cond1), 4-coset halving diag+prod at repriced N,
Coleman two-log rows, Lean instantiation naming Γ, and the
standing GRH/theory labels. None of that is built before a hit;
hit interface is pinned in `t9_gamma_v2.md` §5.

## 3. Exact next diagnostic — paircheck, nothing before it

The cheapest blocking slot in the route, and the only next
step: raw-`nfhilbert` paircheck per `t9_paircheck_queue.md`
(governs launch mechanics) + `t9_paircheck_sheet.md`
(mathematics/template). Summary, not a re-specification:

- **Preflight (main, foreground, abort on any failure):** pins
  `t9_selmer_fast_v3.json` `7158fdee…21944`, exporter
  `791a3df1…9f6df`; RESULT/verify greps; no live heavy CAS/Lean
  (`pgrep -af 'stoll_halving|/bin/gp|lean|lake'`); outputs
  absent (`test ! -e`, never overwrite); wrappers exact-path
  (`$HOME/miniforge3/envs/sage/bin/gp`, never bare `gp`).
- **Memory gate: MemAvailable ≥ 2GiB, logged in START header;
  below gate = defer, never shrink parisize.** At writing
  MemAvailable was 1,722,112 kB (~1.64 GiB) — **gate not met**;
  recheck at launch minute. This, not design, is the current
  blocker.
- **Generation in-slot:** main writes `drafts/make_t9_paircheck.py`
  (stdlib only, F2 gate asserted in-generator: s=4, Σ rank 3,
  ker Σ=⟨v⟩, Σ·d0Coords=sigmaD0; failure = stop, no GP emitted),
  emits `drafts/t9_paircheck.gp`, records its sha256,
  stale-constant-greps it (no `bnfinit|bnfsunit|idealstar|gram`).
- **Run:** one light GP job, cap 300s, `nfinit(g)` +
  `idealprimedec(nf,2)` + exactly 38 `nfhilbert` calls
  (α_v and α_d0 against γ_1..γ_19), stdin closed
  (`< /dev/null`), log `drafts/pari_20261220_t9_paircheck.log`
  (re-date if launched later), verifier held in same run.
- **Acceptance, conjunctive:** EXIT:0 **and** exactly
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`,
  with `vsigns` all +1 and `dsigns` −1 exactly at 12,13,17,19
  (flags alone are not the certificate).
- **Interpretation:** PASS ⇒ cond1=0 genuine modulo GRH ambient
  + B2a, pairing values raw-Hilbert-certified; licenses Gate 2
  (driver build), nothing else — no GRH upgrade, halving still
  blocked. Any α_v sign −1 or d0-pattern failure ⇒ Gram/
  coordinate bug, v3 Σ withdrawn, σ rerun via legacy `sigStage`
  nfhilbert path before any t9 σ claim; all search sheets void
  until rerun lands. EXIT:124 ⇒ record + diagnose + reprice,
  never silently extend.

Only after the paircheck RESULT is on disk does Gate 2
(driver build + sha pin + calibration) become queueable, and
only after that the first search slot (`t9_gamma_v2.md` §3.3
verbatim, scanned counts exact or slot failed).

## 4. Do-not list

- No search/driver spend before paircheck PASS; no halving/
  cond2/Coleman queueing off the current export.
- No off-target class quoted as cond1 repair; no exhaustion
  quoted as nonexistence/r=2; no cap extension (paircheck,
  search, certify) without a new priced sheet / Jason decision.
- No target vectors carried across a re-export; re-derive from
  the new kernel basis first.
- Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: this is the fifth t9 sheet over zero gate artefacts;
  the route's critical path is a 300s light GP job blocked at
  writing only by the 2GiB memory gate, while design depth
  keeps reading as readiness. This consolidation exists because
  swarm56 briefed it; its honest content is "run the paircheck
  when memory allows, then the already-written queue".
- Guessed: nothing numeric new — targets, boxes, caps, sign
  positions, and ceilings are carried from adjudication/plan/
  exec/gamma_v2/paircheck sheets; MemAvailable reading and
  artefact absence checked on disk at writing. No success
  probability asserted for any option.
- Rule: repair-option sheets must open with gate-artefact
  existence (checked, dated) and the exact next diagnostic's
  launch gate; measure is unchanged from gamma_v2 §7 — next
  t9 artefact is the paircheck log with its RESULT line or a
  withdrawal record, and this file is pruned into the exec
  sheet when Gate 1 lands.
