# Finish t9 — exact remaining route (H2 3/10)

Date: 2026-12-21. Scope: this file only. No Lean check, no git,
no heavy CAS run by author; nothing committed/pushed/submitted.
This sheet does not authorise any run: main/Jason do, in a free
serialized slot. It consolidates `t9_cond1_adjudication.md`,
`t9_paircheck_queue.md` (launch mechanics govern),
`t9_paircheck_sheet.md` (mathematics/template govern),
`t9_cond1_repair_design.md`, `t9_enlarged_gamma_plan.md`,
`t9_d1_search_exec.md`, and `t9_gamma_v2.md`; it adds no new
mathematics, boxes, or queue layers.

**Anti-churn warning.** t9 already has multiple design sheets
over zero gate artefacts. Checked on disk 2026-12-21:
`drafts/t9_gen_search.py` and every paircheck generator/GP/log/
verify artefact are still absent; only the two paircheck sheets
exist. The next t9 artefact must therefore be the paircheck log
(with RESULT or an explicit withdrawal/failure record), not
another design sheet. If this file is cited as progress in place
of that log, that citation is the process defect.

## 1. State, quotable only whole

**t9 v3, GRH-conditional, kerDim 4 / threshold 6 / slack 2,
kerDimUpper=4, s=4=kerDim, cond1=0, kerSigmaDim=1, isoUsed=0,
depUsed=0, certifyMode=0/certifyResult=0, clgp order 2,
verifier PASS (0 errors, 2 warnings).**

Evidence on disk: `drafts/pari_20261220_t9_selmer_v3.log`
(`RESULT t9_selmer schemaVersion=2 rank=28 kerDim=4 threshold=6
slack=2 kerDimUpper=4 ... sigma_rank=19/19 cond1=0 ...
isoUsed=0`), `drafts/t9_v3_verify.log` (`sigmaCols=4 kerDim=4
s=4`, `PASS (0 errors, 2 warnings)`, `VERIFY_EXIT:0`), export
`drafts/t9_selmer_fast_v3.json` sha256
`7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`.

Adjudicated genuine (`t9_cond1_adjudication.md`): ker σ = ⟨v⟩,
v=(1,0,1,1) in kernel-basis coords, d0Coords=(1,0,0,1),
σ(d0)≠0 with 1s exactly at j=12,13,17,19, rank σ=3 < s=4.
The 2026-12-19 cond1=1 was void (σ restricted to ⟨d0⟩, s=1),
not contradicted. Basis/candidate-pool/exporter artefacts are
ruled out; GRH ambient and B2a/S1a pairing identification remain
standing labels. A cond1 quote without `s=4=kerDim` + GRH label
in the same sentence is void on sight.

Consequence: Γ=⟨D0⟩ Stoll is blocked at t9 before cond2.
Halving/cond2 is not a PASS path on the current export — a green
halving run would not promote D0-only rows. GRH removal alone
does not repair cond1. t9 is not closed; Branch A/H2 are not
closed.

## 2. What "finished" means for t9

All of the following, in order; no step substitutes for another:

1. Paircheck gate PASS (or a sign failure forcing σ rerun, §3).
2. A repair input: either a target class D1 with Selmer coords
   T1=v=(1,0,1,1) (ambient α1=a0·a2·a4·a5·a6·a8) or
   T2=v+d0=(0,0,1,0) (α2=−a4) for enlarged Γ=⟨D0,D1⟩, or a
   certified finite-index alternative (§4 options 2–3). Pure
   units; no S-prime generator. Targets do not travel across a
   re-export — re-derive from the new kernel basis first.
3. Driver/verifier generalisation to the enlarged Γ (pinned D1
   record, no hand-edited cond1), 4-coset halving diag+prod at
   repriced N with Q-verifier, Coleman rows annihilating both
   log D0 and log D1 (annihilator dim 6, p=5, six disks;
   corrected α₀-unit/c_e Newton-polygon gate, never j0 alone),
   and Lean instantiation naming Γ.
4. Standing labels discharged or carried honestly: GRH
   (δ_class≤slack=2 for the rank bound; δ_unit^hi=0 already
   landed, δ_class still open — GS shave is dead at t9, so
   certify/immunity routes only, and σ needs δ_class=0 outright
   under the immunity accounting) and theory fields
   B1/B2a/B2b/B3/C1/C2. Note δ work may change s and void the
   §2 targets; re-derive before spending search slots after any
   ambient change.

## 3. Gate 1 — paircheck, the only next diagnostic

Exact slot: `t9_paircheck_queue.md` verbatim. Summary only:

- One light GP job, main-held to EXIT and to verifier in the
  same run: `nfinit(g)`, g = x^17 + 4·sum(i=0,16,x^i),
  `idealprimedec(nf,2)`, exactly 38 raw `nfhilbert` calls
  (α_v and α_d0 against γ_1..γ_19). No
  `bnfinit`/`bnfsunit`/`idealstar`/Gram path — independence from
  the fast path is the point.
- Cap 300s, never silently extended; expiry = record EXIT:124,
  diagnose, reprice. Never concurrent with live heavy CAS or a
  Lean check.
- **Memory gate: MemAvailable ≥ 2GiB at launch minute, logged
  in the START header; below gate = defer, never shrink
  parisize.** At writing (2026-12-21) MemAvailable was
  522,168 kB — gate not met. This, not design, is the blocker.
- Preflight pins (abort on drift, never adapt constants):
  JSON sha256 `7158fdee…21944`, exporter sha256
  `791a3df1…9f6df` (provenance only), RESULT/verify greps,
  outputs absent (`test ! -e`, never overwrite), exact-path
  wrappers (`$HOME/miniforge3/envs/sage/bin/gp`, never bare
  `gp`; `/usr/bin/timeout`; `/usr/bin/python3`).
- Generation in-slot: main writes `drafts/make_t9_paircheck.py`
  (stdlib only, F2 gate asserted in-generator: s=4, Σ rank 3,
  ker Σ=⟨v⟩, Σ·d0Coords=sigmaD0; failure = stop, no GP
  emitted), emits `drafts/t9_paircheck.gp`, records sha256,
  stale-constant-greps it empty of
  `bnfinit|bnfsunit|idealstar|localRows|gram`.
- Acceptance is conjunctive: EXIT:0 **and** exactly
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`,
  `vsigns` all +1, `dsigns` −1 exactly at 12,13,17,19, verifier
  `ok=1`/`VERIFY_EXIT:0` in its saved log. GP can exit 0 on
  error — EXIT:0 alone is never acceptance; RESULT flags alone
  are not the certificate.

Outcomes, pre-registered:

- **PASS:** cond1=0 genuine modulo GRH ambient + B2a; pairing
  values raw-Hilbert-certified. Licenses Gate 2 (driver build)
  and nothing else — no GRH upgrade, halving still blocked.
  Main folds PASS into STATUS/OBLIGATIONS same turn.
- **Sign failure:** Gram/coordinate (or d0/Gram) bug; v3 Σ
  withdrawn; no t9 σ claim either way until σ rerun via legacy
  `sigStage` nfhilbert path under a new priced sheet. Do not
  cherry-pick the v half; do not rerun hoping for new signs.
- **VOID (EXIT:124/no RESULT/death/abort):** establishes
  nothing; cond1=0 quotable only at v3-export strength. One
  retry only for a diagnosed cause, new log name, same
  cap/pins; second VOID = stop and reprice with main.

## 4. Repair options after Gate 1, ordered

1. **Enlarged Γ by search (main route).** Per
   `t9_enlarged_gamma_plan.md` + `t9_d1_search_exec.md` boxes
   and `t9_gamma_v2.md` §3 queue contract verbatim: driver
   build+pin (`t9_gen_search.py`, calibration u=y⇒(1,0,0,1),
   u=y²⇒0) → first slot A-int+B1–B3+E1 (8,175,095 tests, wall
   cap 3600s, benchmark gate for B3) → C1a/C1b/C2/D/E2
   separately priced, C/D ≤2h then escalation review. A-rat is
   not designed; "stage A done" after A-int is a false claim.
   Existence ceiling: parity gives r∈{2,4} under standing
   labels; r=4 ⇒ D1 exists at unknown height, r=2 may miss v ⇒
   no D1 at any height. Box exhaustion is evidence, never
   `NONE-EXIST`/r=2 proof.
2. **Off-target class → finite-index Coleman (fallback exit).**
   Any independent D′≠D0: if r=2 is certified (parity + s=4,
   labels travelling), Γ′=⟨D0,D′⟩ has finite index and
   classical Chabauty (annihilator dim 6) closes t9 with no
   Stoll; if r=4 those rows are false data. Off-target hits are
   labelled OFF-TARGET, never "cond1 fixed", never discarded.
   Two independent off-target classes ⇒ r=4 territory, target
   existence guaranteed (height unknown), widen to
   full-generator Coleman.
3. **CT / image determination (decision gate, research).**
   im(δ) or Cassels–Tate rank (s−r = 2 if r=2, 0 if r=4)
   decides whether v is in the image before more search spend.
   Fisher-formula implementation is a timeboxed research task;
   no PARI implementation in repo; Magma is a Jason licence
   decision (no licence on record). Only route converting
   exhaustion from evidence into a decision.
4. **Coleman true-Ann without Stoll repair.** Needs the same
   finite-index/rank input as option 2 in practice — not a
   shortcut around the missing generator.
5. **Park t9.** δ/GRH work is independent of cond1 and may
   change s (re-derive targets first). 4-descent/Sha[2] parked
   (no Magma). Parking blocks no other Branch A curve.

## 5. Do-not list

- No search/driver spend before paircheck PASS; no halving/
  cond2/Coleman queueing off the current export.
- No off-target class quoted as cond1 repair; no exhaustion
  quoted as nonexistence/r=2; no cap extension (paircheck,
  search, certify) without a new priced sheet / Jason decision.
- No target vectors carried across a re-export; no cond1 quote
  without s=4=kerDim + GRH label; no 2026-12-19 cond1=1 quote.
- Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: t9's critical path is a 300s light GP job blocked
  only by the 2GiB memory gate (522,168 kB at writing), while
  design sheets keep accumulating over zero gate artefacts and
  read as readiness. This sheet exists because swarm briefed
  it; its honest content is "run the paircheck when memory
  allows, then the already-written queue".
- Guessed: nothing numeric new — targets, boxes, caps, sign
  positions, hashes, and ceilings are carried from the
  adjudication/paircheck/repair sheets and re-checked against
  the v3 RESULT/verify logs on disk; artefact absence and
  MemAvailable checked 2026-12-21. No success probability
  asserted for any option.
- Rule: finish sheets for a blocked curve must open with
  gate-artefact existence (checked, dated), the exact next
  diagnostic's launch gate with a fresh resource reading, and
  the anti-churn measure — next artefact is the gate log or a
  withdrawal record; prune this file into the exec sheet when
  Gate 1 lands.
