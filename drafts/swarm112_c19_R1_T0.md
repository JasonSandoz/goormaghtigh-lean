# swarm112 — C19 R1 T0: B≤100 controls + timing calibration

Date: 2026-12-21. Light execute per `swarm112_c19_R1_ideal.md` T0
(B_max=100, H=8). Script: `drafts/swarm112_c19_R1_T0.py`, exact integer
arithmetic only, wall 3.12 s, EXIT:0. No git/Lean/GHA. H2 OPEN.
Ceilings on every label: **GRH=1, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0.** This is calibration/prep, not math progress
toward closing; no sweep verdict at any (B,H) is claimed.

## Environment fact that bounds T0

No `gp`/PARI and no Sage on this host. The ideal sheet's calibration
gate — time `bnfisprincipal` on ≥20 prime ideals in one bnf session —
**cannot be measured here and is UNDISCHARGED**. `bnfinit ≈113 s` is
recorded elsewhere, not re-measured. Consequently T1 is not
dispatchable on this evidence; the gate needs a GHA gp slot (parent
dispatch, correct ref, RESULT+EXIT in slot.log) or equivalent.
Everything below is the exact-Python-measurable part of T0.

## Controls executed

**(ii) Norm calibration — PASS.** Exact resultants, B=|Res(u,v)| (m
even), B=2|Res(u,v)| (m odd):
- D0: u=y, m=1, v=1, Res=1, **B=2**.
- D14: u=Φ₁₄=y⁶−y⁵+y⁴−y³+y²−y+1, m=6, v=1+2y²+2y⁴,
  u | v²−f exact, Res(u,v)=29, **B=29**.
- crack20: u=y⁷−y⁶−1, m=7, Res(f,u)=**−**21537² (sign: ideal sheet
  wrote +21537²; |Res| is the square), **B=43074** — outside T0/T1,
  inside T2 as priced.

**(i) Planted recovery — PASS (arithmetic/shape path only).**
r = rev(Φ₁₄) shape element (deg_z=6, top17=0, endpoints rigid);
β=a19 (exact |N(β)|=2) and β=a19·a1 (unit twist, B=2);
α_plant=r/β² exact in K (denom_exp=2, height_bits 3 / 8);
α_plant·β²=r exactly, shape test recovers m=6, u=Φ₁₄, and
v²≡f (mod u) re-verified. This validates shape/recovery code, not
the sieve: no Babai/box code exists yet, so no survivor rate at
H=6/8/10 was measured.

**(iii) B=1 exclusion — by reference only, NOT re-run.** K1a's landed
plateau ≥17 bits (no height≤16 representative for α itself) stands;
the sieve that control (iii) is meant to catch bugs in does not exist
yet, so (iii) remains owed at sieve implementation time.

**Ambient norm sanity:** all 52 export generators normed exactly
(1.91 s): a1..a18 units |N|=1, a19 N=−2, a20 N=−3; no other ambient
generator has |N|≤100. So at B≤100 the only known-generator β's are
unit twists of a19/a20-type primes — consistent with T0 being
controls-only, not a search.

## Enumeration counts at B≤100 (exact, odd p)

Prime ideals NP≤100 by factoring gpoly=z³⁷+4Σ_{i<37}zⁱ mod p
(Dedekind exact at odd p, index 2¹⁸): **20** odd prime ideals, norms
[3,7,11,13,17,17,19,29,29,37,41,41,43,47,49,53,73,79,79,83]
(49=7² is the sole f=2 entry; no ramification multiplicities seen).
p=2: gpoly mod 2 = z³⁷, Dedekind inapplicable; a19 certifies ≥1 prime
ideal of norm 2, uniqueness not asserted here.
Composite ideals N(a)≤100 by exponent-vector DFS: **37** (odd only),
**79** including one NP=2 prime ideal. T0's full ideal list is thus
≤79 — trivially enumerable; the tier's cost was never enumeration.

## Timing calibration (this host, exact Python)

| op | measured |
|---|---|
| K mul (scaled-integer, dense-ish) | 0.256 ms/op |
| K norm via resultant (a20) | 2.35 ms/op |
| shape test | 0.003 ms/op |
| gpoly mod-p factorisation, deg 37 | 40 ms/prime avg (24 odd p≤100 in 0.96 s) |
| ideal DFS N(a)≤100 | <1 ms |
| `bnfisprincipal` / prime ideal | **NOT MEASURED — no gp** |
| Babai+box survivor rate H=6/8/10 | **NOT MEASURED — no sieve code** |
| exact-stage nodes/survivor | **NOT MEASURED — no survivors defined** |

Steps 1/3/4-side exact ops are confirmed negligible at T0 scale;
the priced bottleneck (step 2, one `bnfisprincipal` per prime ideal,
~π(B) calls) remains unmeasured, so T1/T2 pricing stays conditional
exactly as the ideal sheet warned. Extrapolation from the Python
numbers above to bnf cost would be fabrication and is not offered.

## What T0 does / does not buy

Does: controls (i)+(ii) green in executable form; B≤100 ideal census
(20 odd prime ideals, ≤79 ideals); exact-op timings; sign correction
Res(f,u_crack20)=−21537². Does not: discharge the calibration gate,
measure any survivor rate, test control (iii), or produce any
(B_max,H) absence statement. Next step is unchanged from the ideal
sheet: one medium slot with gp access running bnfinit once +
`bnfisprincipal` timing on ≥20 prime ideals (p∈[10³,2·10³] per sheet,
or NP≤100 first if shard economics prefer) + sieve implementation
with control (iii) wired in, before any T1 dispatch. Ceiling
accounting unchanged: T0+T1 = 1 medium slot, T2 = 1 medium sharded,
then R1 spend needs re-decision.

RESULT swarm112_c19_R1_T0 controls_ii=PASS_B2_29_43074 control_i=PASS_planted_B2 control_iii=by_reference_K1a_not_rerun odd_prime_ideals_NPle100=20 ideals_Nle100_odd=37_incl2=79 bnfisprincipal_timing=NOT_MEASURED_no_gp gate=UNDISCHARGED_T1_not_dispatchable_on_this grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: T0 was dispatched as a light local slot but its
defining measurement (`bnfisprincipal` timing) needs gp, which this
host lacks — the same class of friction as K1a's float64-roots trap:
the brief assumed a tool the environment doesn't provide, discovered
only at execution. Two transcription traps also bit inside the slot:
Φ₁₄ expanded from memory (wrong coefficients; correct Φ₁₄=Φ₇(−y),
palindromic) failed the exact-division assert loudly — the assert
did its job — and Res(f,u_crack20) is negative, contra the ideal
sheet's unsigned square. Rule: T0-style calibration briefs must name
the required CAS binary and assert its presence in the first command,
and cyclotomic/norm identities quoted in headers get control-asserted
in the first script that uses them (extending the ideal sheet's own
rule). Measure: next calibration slot either runs where gp exists or
is re-scoped before dispatch, not during.
