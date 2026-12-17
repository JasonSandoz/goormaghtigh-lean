# Track C audit + quad_ideal_bridge design (2026-12-16, zero Lean checks)

## 1. Track C: already closed, no gaps

Notation Jay: R_M(a)=R_N(b), a smaller/longer M. Scratch files use x=a.

### M ∈ {7,11,13}, a ≥ 40 — discharged for ALL a ≥ 2
- M=7: `chunk1.lean:126 case37` — R_7(x)=R_3(y) → False, x,y ≥ 2. Complete.
- M=11: `runge2.lean:1004 case311` — complete, ceiling L_5=512, decide+kernel check_m11.
- M=13: `runge2.lean:1014 case313` — forces x=2,y=90. Complete.
- M=5,9 likewise case35/case39. So small-M edge needs nothing new;
  BGK m0=6 (m1,m2)=(2,8) numeric is redundant (spot-check: Q-ratio at
  a=40 ≈ 1354, comfortably clear, but moot).
- Correction to brief ceilings: rungeL k = 2^(2k-1), M=2k+1, so
  M=7→32, M=11→512, M=13→2048 (not 8/128/512). Completeness unaffected.
- Jacobi files are H2 (even exponent) only; irrelevant to Track C.

### a = 2 Ramanujan–Nagell — on main, covers exactly the edge
- `lab/tree/proofs-R1.H1.R2.H1.lean` (484 lines, @mjkang-estrella):
  OMA.solution proves R1.H1.R2.H1: x≥3, n≥5 odd, n≠5,13,
  x²+x+1=2^n−1 → False. Desk-flipped: x=b, n=M, a=2 implicit.
  Parent R1.H1.R2 main stitches n=5→31, n=13→8191.
  No standalone file needed; reuse as-is.

Track C verdict: CLOSED by existing verified/main material.

## 2. quad_ideal_bridge.lean skeleton (185 lines, unchecked, 0 sorry)

File: ~/workspace/goormaghtigh/quad_ideal_bridge.lean
Design: elementary order ℤ[θ], θ²=tθ+n, elements pairs (u,v)=u+vθ.
Covers maximal order both parities (t=1 if D₀≡1 mod 4 else t=0,
D₀ squarefree kernel of -(a-1)(3a+1)). No ClassGroup/Minkowski.

Proved-in-skeleton (still unchecked): norm_mul, mul_conj,
conj_conj, norm_conj, norm_eq_one_of_isUnit (norm ∣ 1),
four_mul_norm (4N = tr² − D v²), eq_zero_of_sq_add_lt
(numeric core of non-principality).

INTERFACE (labelled hypotheses, BridgeInterface structure):
- gamma_norms: N(γ₁)=d·a, N(ᾱ)=a²
- aligned_eq: solution γ_u = ζ·γ₁·ᾱ^k or conjugate, N(ζ)=1
  (pattern split + ideal separation inside; spike at a=6 first)
- units: ζ=±1 with Q(i) a∈{5,65,901} patch (3a+1∣4) and
  Q(√-3) gcd patch
- nonprincipal_of_small_norm: primitive 𝔍, 1<N, 4N<|D| →
  not principal (sharpen bound per certificate if needed)

IdealCert: norm + mem predicate + primitivity + norm_dvd only —
certificates exhibit explicit ψ and reduced primitive 𝔍;
no class-group computation anywhere.

Hook: qadic_aligned.lean must turn aligned_eq+units into
c_k recurrence + c_k=±1 feeding small_bases eq_seqC. Not in skeleton.

Risks: gamma1/alphaBar explicit formulas per a-parity not yet fixed
(spike decides); aligned_eq statement may need non-aligned pattern
as separate field for composite certs; eq_zero_of_sq_add_lt uses
nlinarith (one call, flagged).
