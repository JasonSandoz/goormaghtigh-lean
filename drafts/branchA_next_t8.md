# Branch A next: t=8 pilot — execution plan

Date: 2026-12-19 ~13:05 PST. Swarm 6/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS run. Inputs:
`branchA_t8_selmer_pipeline.md` (full spec),
`selmer_local_rows_fast.md`, `selmer_mu_restriction.md`,
`cas_queue_reorder_1137.md`, `branchA_marginal_ker_fallback.md`.

## 0. Why t=8 is next on Branch A

- t=20/21 are off the CAS queue: height corollary
  (constA=202/100, bridge_full EXIT:0) + finite certificate
  (`h2_t20_t21_finite.lean` EXIT:0) close them modulo assembly
  wiring. No C70 ECM, no deg-41 bnfinit.
- Remaining Branch A: t∈{6,8,9,10,11,12,14,15,16,17,18}
  (7/13/19 shared with Branch B). t=8 is the pilot: genus 7,
  deg-15 field, 3 unramified, S={2,3,107,6357811,7446626992967},
  |S_K|=20, ambient 28, M 28×28, threshold ker≤5 (=t−3),
  unit bound 6 (=t−2). Zero-slack prior: ker=6 marginal is a
  live outcome, pre-registered in pipeline §5.
- Queue position: after C7 calibration export passes and
  C13/C19 exports (Q4/Q5), per cas_queue_reorder §3 (Q7 slot).
  Do not jump t=8 ahead of C7: C7 is where exporter bugs are
  cheapest to find (h_K certified, expected ker=1 known).

## 1. Prerequisite: fast local rows (hard gate)

C7 export v3 timed out at 1800s still at v=2 beta span 2/6:
`nfhilbert` per candidate rebuilds wild-ramified local
structure every call. At t=8 (e=15 at 𝔓₂, ambient 28, beta
targets 7/5/3/3/4) legacy mode would be worse. **Do not launch
t=8 on legacy exporter.**

Gate G-fast, in order:
1. Implement `selmer_local_rows_fast.md`: coordinates once per
   generator/candidate, Gram matrix H_v once per place
   (nfhilbert only on basis reps), rows/isotropy/span by F₂
   dot product. Odd v explicit coords; v=2 idealstar coords
   shared with σ block.
2. Toy t=3: legacy vs fast identical matrix.
3. C7 calibration: ker=1, σ rank 15/15, cond1=1, g0ok=1,
   spans 6/2/2/3, verifier PASS, timing logged.
Only then t=8. Any mismatch reverts that curve to legacy
spot-check rows, not silent acceptance.

## 2. t=8 run spec (serialized, one heavy CAS at a time)

Pre-flight: free memory, script sha256, GP version recorded
(sage-env gp; PATH=$HOME/miniforge3/envs/sage/bin:$PATH),
timeout + RESULT/EXIT, verifier same slot.

Exploratory first (zero-slack rule): export ker whatever it
is; never assert ker≤5 in-script.

    SELMER_T=8 SELMER_BRANCH=A \
    SELMER_S=2,3,107,6357811,7446626992967 \
    SELMER_THRESHOLD=5 SELMER_CERTIFY_MODE=0 \
    timeout 3600 gp -q drafts/selmer_export_general.gp \
      > drafts/pari_20261219_t8_selmer.log 2>&1
    python3 drafts/generic_selmer_verifier.py \
      drafts/t8_selmer_export.json

Stages/assertions (pipeline §§3–5): nfinit d_K/index128/
sign[1,7]; bnfinit clgp+7 units GRH-labelled; ambient 28
(a8=z^8/2, a9=−1−z pinned), valuation identity on S_K;
d0≠0, d0∈ker M; norm rank 6; beta spans 7/5/3/3/4 with
isotropy; minimal-S (drop 3) 22×22 same ker; σ block
exported (gate rank 2t+1=17 augmented), cond1 recomputed
by verifier; slice-restricted Sel^A rows (μ₂/μ₃, Σ₃ block)
exported as rectangular add-on, labelled not-a-rank-bound.

Certify: quotient-first capped attempt only after export,
separate slot; GRH label never hand-upgraded. If clgp
nontrivial: fake dim only, ker ψ budget = 5−fakeDim recorded.

## 3. Pre-registered outcomes

- ker≤5 PASS: threshold met. If Cl[2]=0 certified, dim Sel≤5
  unconditional-on-computation. Next: Coleman p=3 (§4) +
  generator/Stoll input; template transfers t=10,11,14.
- ker=6 MARGINAL: unit bound sharp. Order: enlarged-S audit
  → slice restriction + Stoll cond1 on Sel^A → parity/CT read
  → generator search (t≤12 feasible) → rank-6=g−1 Coleman
  (annihilator dim 1, lead gate 3∤a0, no slack) → sieve.
  Per marginal fallback; do not repeat Selmer at larger t
  until marginal machinery chosen — pilot's whole point.
- ker≥7 STOP: contradicts unit bound if normalisations
  match; diagnose beta span/pairing/S omission. No conclusion.
- d0∉ker or span short: pipeline bug; fix exporter, rerun
  C7 calibration first if shared code changed.

## 4. Coleman p=3 (after Selmer, gated)

Two known-centre disks (0,0)/(0,−1), #C(F₃)=6, good
reduction. Lead gate: annihilator row with 3∤a0 gives
v3(F_α)=v3(y) on endgame disk. No subdisk/Hensel needed.
Bottleneck is MW generators spanning J(Q)⊗Q (rank≤5) or
Stoll σ cond1 bypass (Γ=⟨D0⟩, fake-Selmer robust) — decide
from ker/cond1 data, not before. Sage log-only prec10 first,
Frobenius cache per (t,p,prec), one long-lived process.

## 5. Bookkeeping

STATUS/OBLIGATIONS same turn as each gate outcome; RESULT
quoted verbatim with stage reached; exploratory ker labelled
exploratory until verifier+certify flags settle. Nothing
committed until both walls finished (Jason 2026-12-19).

## Friction footer

- Slowed by: t=8 spec scattered across pipeline/fast-rows/
  μ-restriction/queue drafts; no single launch checklist.
- Guessed: fast-rows timing at deg15 (unmeasured; C7 gate
  prices it), h_K/clgp, ker outcome — all gated above.
- Rule: pilot briefs state prerequisite exporter gate +
  pre-registered ker outcomes + exact env command in one
  place; legacy nfhilbert mode is banned above deg13
  without call-count×per-call-price budget in brief.
