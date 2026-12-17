# bgk2.lean design — Module B (Pade, Q1 odd, 4 ∣ t)

Zero Lean checks. Skeleton: `~/workspace/goormaghtigh/bgk2.lean`.
Supersedes `lab/bgk2-draft.lean` (stale: a ≥ 101 crude, λ = 2/7,
P1-ratio form of t). Current target: a ≥ 40, λ ≈ 0.295, convolution C0P1.

## Notation / contract
H1: R_M(a) = R_3(b), M = 2m0+1, a smaller/longer, b larger/shorter.
Desk R1.H1.R2.H2 flips (x=b, y=a, n=M). Assembly range a ≥ 40, m0 ≥ 7
(M ≥ 15; M ∈ {5,7,9,11,13} already Runge/chunk1, a=2 Ramanujan–Nagell).
Bridge target is bgk1-jay `q1_lower_bound_of_four_dvd`: needs Odd Q1,
∃ t, C0P1 = a^m0 * t ∧ 4 ∣ t, |delta| ≤ 1/6. Module B supplies the
first two; hm0 : 2 ≤ m0 is carried explicitly for 4 ∣ t.

## Parameters
m1 = ceil(59 m0/200) ≈ 0.295 m0 (λ=2/7 gives E_delta(40) < 0, retuning
essential), m2 = m0 + m1, gap m2−m1 = m0 exact. C(k) = 2^(k+v2(k!)) in
Legendre product form for kernel evaluation; v2-form identity is a
Module B lemma. Margins at a=40: E_Q ≈ +0.0427, E_delta ≈ +0.0229
nats/m0 (audited, jay-three-claims-audit.md).

## Definitions in skeleton
repunit (local, standalone), m1Of, m2Of, C2, Tcoeff
(= C(m2)·binom(m1−1/2,k)·binom(m1+m2−k,m1) over ℚ), Q1rat
(= ∑ (−1)^k a^(m2−k) T_k), qTilde (generalized second binomial),
Fconv (convolution with binom(1/2,·)), C0P1rat
(= ∑_{N≤m1} (−1)^N a^(m2−N) C(m2) F_N; no BGK P-polynomial
identification needed).

## Written (unchecked) elementary parts
m1Of_bounds, m2Of_sub_m1Of, four_dvd_t_of_two_pow (t = 2^m0·s, m0 ≥ 2),
and the full bridge assembly `no_solution_a_ge_40` consuming
ModuleB + ModuleD + ModuleE + LowerBound hypotheses. LowerBound is a
labelled structure mirroring bgk1's theorem because files are standalone;
in assembly it is replaced by the proved bgk1 theorem verbatim.

## Labelled unproved interfaces (structure fields, no sorry)
- ModuleB: T_int, T_parity, Q1_odd, C0P1_form
  (C0P1rat = a^m0·(2^m0·s)). Hard core T_int odd primes: AP valuation
  counting v_p(P_k) ≥ v_p(k!), no Mathlib API; p=2 via
  v2(T_k) = m2−k+v2(m2!/k!)+v2(binom(m1+m2−k,m1)) ≥ m2−k, giving
  Q1 odd termwise (k=m2 odd, k<m2 even). Est. 180–300 lines.
- ModuleC: F_eq_zero (N>m1; falling factorials + generalized
  Chu–Vandermonde, Ring.choose API names to probe), delta_series
  (Cauchy product at z=−1/a, positive regrouped tail). Est. 130–220.
- ModuleD: delta_le at a≥40, m0≥7 (AM-GM remainder, no Beta).
- ModuleE: Q1_upper (all-positive Pfaff identity, Q/binom ≤ 1, kills
  (1+1/a)^m1; sharp binomial bound) + numerics
  (2·binom·C2(m2) < a^(m0−m1); internally table m0∈[7,4999] + tail
  induction, bgk3/bgk4 split). Note Q1_upper as stated has no extra
  factor — that is the Pfaff-strength claim, audited on paper, and is
  exactly what Module E must prove; do not weaken silently.

## Risks / first-check probes
Ring.choose over ℚ elaboration and API names; C2 product vs padicValNat
identity; nlinarith assembly step (nonlinear products of hypotheses —
may need explicit mul_le_mul chain); push_cast/ring in hC0rat;
omega after Nat division by 200. Suggested order: check skeleton as-is
(1 check), then T_int spike at odd prime, then Q1_odd/C0P1_form,
in parallel with Module C convolution prototype.
