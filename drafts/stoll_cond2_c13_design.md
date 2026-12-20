# Stoll condition (2) for C13 — design

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Uncommitted.

## 0. Headline

**C13 is the first genuine cond2 gate.** Landed data
(`drafts/pari_20261219_c13_selmer_fast3.log`):
`RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27
cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1`.
So s=2, kerSigmaDim=0, rank σ=2, im σ has 4 elements,
π₂(Γ)={0,σ(d0)} has 2. Vacuity screen
(`stoll_cond2_c7_design.md` §4) fails: cond2
`q(i(X)+Γ) ∩ im σ ⊆ π₂(Γ)` requires computing the
halving set Y=q(i(X)+Γ) in pairing coordinates and
checking the other two im-σ elements are absent from Y.
No dimension-counting shortcut exists.

Caveats travelling with every claim: GRH-conditional
ambient (bnfcertify full and quotient both EXIT:124 at
3600s; do not rerun without Jason machine commitment);
isoUsed=0 (all local rows true rows); σ identification
labelled B2a/S1a. JSON/verifier for C13 still owed —
halving export must not precede/fake it; testCoeffs/
testLabels must come from the C13 Selmer export verbatim
once emitted, else Y vectors are incomparable to
colspace(sigmaMatrix). **Blocking dependency: emit C13
JSON first.**

## 1. Setup pinned

- Curve C13, genus 12, model W²=g₁₃(y)=4R₂₆(y)−3, W=2x+1.
  Disk X={y≡4 mod 8} (Branch B y≡20 mod36 lands here).
  Representatives y=4,12,20,28, Hensel sqrt branches recorded.
- K₂=Q₂[z]/(g₂₆), g₂₆=z²⁵+4(z²⁴+…+1), e=25 totally
  ramified, θ=1/z, localDim=27=2t+1. J(Q₂)[2]=0 by Newton
  segment; export Newton data as certificate, per-curve.
- Pairing vector μ=(−1)^d a(θ), entries vs exported γ_j
  verbatim; calibration asserts: vec(i(P₄))=σ(d0) (G0),
  vec(D0)=σ(d0), vec(i(P₄)+D0)=0. Fail = stop, fix
  normalisation, no tree.
- Precision N≥2e+guard=60; run N=70, rerun N=80, assert Y,
  depth, node vectors identical. Depth cap 40 pre-registered;
  cap hit = reported FAIL, never truncated Y.
- Halving: divisible iff pairing vector 0; unique half;
  per-node Mumford-doubling verification assert mandatory;
  exact Stoll (5.1) form recorded in code header, guarded
  by doubling assert not memory.

## 2. Acceptance / failure routing

- PASS: calibration green, Y stable N=70→80, constancy on
  representatives or finite partition exported (Cor 3.2
  labelled S1b), Y∩imσ⊆{0,σ(d0)} recomputed by independent
  verifier from Y+sigmaMatrix. Consequence: Stoll cond1+cond2
  complete for C13 modulo GRH ambient + B2a/S1a/S1c labels;
  Coleman Stage-1 rows then give true-Ann vanishing route.
- FAIL inclusion (extra im-σ element in Y): genuine
  mathematical outcome, not bug by default — recheck
  calibration/precision once, then route C13 to Route B
  generator search / parity (s=2) per coleman_true_ann_plan;
  do not widen partition to make it pass.
- Precision instability / depth cap / partition explosion:
  as C7 design §3.5; log ν/depth evidence, reprice C19+
  (s=6, e=37, N≥84) before staffing.
- Validation order: C7 halving validation run first
  (plumbing only, C7 cond2 vacuous), then C13. Measured
  C7 depth/|Y|/runtime are C13 budget inputs; C13 genus 12
  vs 6 and e 25 vs 13 — do not extrapolate linearly in brief.

## 3. Export / verifier / Lean shape

Export `drafts/stoll_q_c13_export.json`: header (t, model,
disk, representatives, testLabels echo + Selmer export
filename, Hilbert implementation choice, tool/version, N),
tree nodes (parent, coset, Mumford coeffs mod 2^N as strings,
pairing vector length 27, divisible + doubling flags), Y,
imSigmaBasis (4 vectors from sigmaMatrix colspace),
pi2Gamma={0,sigmaD0}, cond2 with tag `q_computed`,
provenance flags GRH-AMBIENT, HALVING-PRECISION-N,
Q-CONSTANCY-COR3.2 or partition, J_Q2_2TORSION-ZERO.
Verifier: F2/shape only, recompute inclusion, mutation tests
(flip Y entry to extra im-σ element must fail; truncate node
must fail); header states what it cannot check (halving
arithmetic, completeness, constancy — labelled S1b).
Lean: `QSetInclusion` constructor of Cond2Evidence
(C7 design §5); sigmaMatrix 27×2, qSet=Y, finite membership
decide/F2KernelCert; generator-transcribed, never hand-copied;
minimal imports; serialized main-only check.

## Friction footer

- Slowed by: C13 JSON/verifier still owed, so testCoeffs
  cannot be pinned from an export yet — halving design has a
  hard upstream dependency invisible in RESULT line alone.
- Guessed: depth/|Y| small, constancy at mod 8, N=70 margin,
  global-lift Hilbert stability — all gated by asserts above.
- Rule: cond2 briefs state s, kerSigmaDim, rank σ, sigmaD0,
  justification tag, and JSON-export existence up front;
  never staff halving before the Selmer JSON it must match.
