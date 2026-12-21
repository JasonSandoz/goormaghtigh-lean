# GS G1a redesign — calibration with zero `nfhilbert` at P2

Date: 2026-12-20 (H2 swarm63 2/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design only — it authorises no
run and changes no RESULT semantics. Writer scope (script
edit) and run slots are separate, main-held, serialised.

Trigger: C13 retry1 (`drafts/pari_20261220_c13_gs_shaving_retry1.log`)
EXIT:124 at cap 600, last stage G0 at total_ms=1577, no `calib`
line: the **first** G1a call, `nfhilbert(nf,-1,-1,P2)` at
e=25/deg 25, did not return in ~598 s. This is the banned
regime (`agents.md`: no `nfhilbert` at P2 for e≥13) re-entered
by `drafts/c13_slot_gs_script_design.md` §G1a on the hope that
42 calls might be cheap; measured answer: one call >600 s.
Control retry3 at C7 (e=13) priced the same calls at
16–397 ms — e=13 pricing does not transfer to e=25, again.

**Headline:** replace G1a/G1b/G3 Hilbert checks by (1) fresh
norm-image gram recomputation asserted equal to the embedded
gram, (2) fresh `idealstar`/`ideallog` coords asserted equal
to embedded `coordAll`, (3) an independent product-formula
(reciprocity) check of exactly the 42 pairings G1a was
testing, computed from signs alone, and (4) `coord2(-3)=w0`
as the explicit unramified-line representative. Zero
`nfhilbert` anywhere in the script. Expected G1a cost ~32 s
at C13 (measured components below), versus >600 s for the
first old call. The replacement is strictly stronger than
the old calibration: it pins all 27×27 gram entries and the
coord convention, not 42 pairings.

**Adjudication flag for main (see §6):** the reciprocity
check in §3 has a corollary — under the current sign gate,
the C13 outcome is `shave=0` on both G2 branches. Main
should adjudicate the sign/line condition before spending
the redesigned slot; the redesign itself is needed either
way (membership decision, narrow datum, C19 mirror).

## 1. What G1a was for, and what must replace it

Embedded data: `coordAll` (27×45) and `gram` G (27×27) from
the export's `localRowsFast.places["2"]`, where the gram was
built by norm-image with 0 `nfhilbert` at P2. Downstream
logic uses exactly: A = first 13 columns of `coordAll`
(coords of units a0..a12), φ_v (valuation-parity functional),
w0 = G⁻¹φ_v (u0 coords), membership A·c = w0, and the
identification of w0 with the unramified line. Old G1a
tested G(coord a_j, coord a_k) = B(a_j,a_k) (additive Hilbert
bit at P2) for j=0..13, k∈{0,13,j} (42 calls with dupes),
G1b tested B(−3,a_j)=0 (j≤12), B(−3,a13)=1 (14 calls), G3
the same for α (14 calls). All 70 calls are at P2/e=25 and
all must go — fixing G1a alone leaves G1b/G3 to die the
same death. Replacement must therefore cover all three
stages, and must not merely re-assert the exporter's own
computation in a way that begs the convention question:
hence the independent reciprocity leg (§3), whose inputs
(signs, norms) share no code path with norm-image/ideallog.

## 2. Leg 1+2: fresh coords and fresh norm-image gram, equality-asserted

Port verbatim from `drafts/c13_selmer_fast_json.gp`:
`coord2` (lines ~309–314), `gram2NormImage` + `normGens2`
(lines ~404–455), parameterised by field (the exporter
hardcodes C13 values; the GS script is two-mode):

- e = DEG (25 C13 / 13 control), dim = e+2 (27 / 15),
  π = gens[TT+1] = x^t/2 (assert `idealval(nf,π,P2)==1`),
  P2fast := P2 (already dec-pinned in G−1).
- `bid2 = idealstar(nf, idealpow(nf,P2,2e+1), 2, 2)`
  (modulus P2^51 C13 / P2^27 control); assert `#bid2.cyc
  == 2e` and every cyc entry even (exporter shape assert;
  C13 measured cyc = 26 copies of 2).
- `coord2(a) = [v_P2(a) mod 2] ++ (ideallog(nf, a/π^v,
  bid2) mod 2)`, unit part asserted a unit. This is the
  exporter's coord convention by construction: first
  component valuation parity, then ideallog mod 2 against
  the same modulus. **Assert** `coord2(gens[j]) ==
  coordAll[·,j]` for j=1..TT+2 (a0..a13; optionally all
  45 if coeffs for a14..a44 are embedded — they are not,
  so 14 columns is the available pin; A and the uniformizer
  column are exactly what G2/G3 consume). Drift = defect
  stop, no RESULT. This kills transcription/basis-order
  drift between export and script, which the old G1a
  could not distinguish from a gram error.
- `Gfresh = gram2NormImage(e)`; **assert `Gfresh == gram`**
  entrywise (27×27). Do not silently substitute Gfresh for
  the embedded gram: equality is the calibration. Drift =
  defect stop.

Math (from `drafts/c13_v2_gram_fast.md` §1–2, restated for
the writer): V = K_P2×/squares, dim_F2 V = e+2 (totally
ramified, f=1). Sparse basis
B = [π, 5] ++ [1+π^i : i odd, 1≤i<2e], coord matrix Cb
asserted rank dim. For each basis element b (nonsquare),
χ_b := unique F2-functional on coord space annihilating
coords of explicit norms from L_b = K(√b); by local class
field theory ker χ_b = N(L_b×)/squares has codimension 1,
so the acceptance gate **image rank = dim−1 and ker dim
= 1 per b** is a certificate: any explicit norm list whose
coords span a codim-1 subspace spans the whole norm group,
hence χ_b(a) = B(a,b) exactly, with no need to prove the
norm generators complete. Norm generators (exact, in
Mod(g) arithmetic): b=π: [−π, 25] ++ [1−π^i, i odd <4e];
b=5: [−5, π², −79, −11, −1] ++ [1−5π^{2i}, 1+π^i−π^{2i},
1+3π^i+π^{2i}, i odd <2e] (the u=(1+√5)/2 F4-residue
directions are essential — omitting them gave image rank
6/15 in the C7 toy and the rank gate caught it);
b=1+π^j (j odd <2e): [−π, 25] ++ [1+T_k−π^k, k odd <4e],
T_k = Tr(π_L^k), π_L=(√b−1)/π^{(j−1)/2}, T_1=−2/π^{(j−1)/2},
T_2=T_1²+2π, T_k=T_1·T_{k−1}+π·T_{k−2}. Then
G_B[a,b]=χ_b(coord B_a), G_coord = Cb^{-T} G_B Cb^{-1};
asserts G_B, G_coord symmetric, rank dim (already in the
ported code; keep every assert, keep per-b ms prints).

Honesty label: legs 1+2 re-run the exporter's own method
fresh in-script. They pin transcription, dec order, π
choice, modulus, and GP-version drift — they do not
independently prove norm-image χ_b = Hilbert. That is
leg 3's job, plus the C7 control (§5), where the embedded
gram *was* nfhilbert-derived (121 calls, e=13), so control
equality Gfresh==gram is a genuine cross-method check at
e=13, already toy-validated exact (`c13_v2_gram_fast.md`
§3: match=1, 120 nfhilbert calls vs norm-image).

## 3. Leg 3 (independent): the 42 pairings by product formula, from signs

Claim: for j,k ∈ 0..13, B_P2(a_j,a_k) = 1 iff a_j and a_k
are both negative at the unique real place. Proof of the
formula the script asserts, with each premise asserted
in-script (cheap exact arithmetic, no `nfhilbert`):

- a0..a12 are global units: assert |norm(a_j)| = 1
  (principal fractional ideal of norm 1 is trivial, so
  v_𝔮(a_j)=0 at every finite 𝔮). a0=−1, a1..a12 = fu.
- a13 = x^t/2 has norm (−4)^t/2^{2t−1} = −2 (t odd; assert
  norm == −2 in-script) and v_P2(a13)=1 with N(P2)=2, so
  (a13) = P2 exactly: v_𝔮(a13)=0 at every odd 𝔮.
- Hence at every odd finite 𝔮, both a_j,a_k are units,
  residue characteristic odd, tame Hilbert symbol = +1.
  Complex places contribute +1. Product formula
  ∏_v (a_j,a_k)_v = 1 then gives
  (a_j,a_k)_P2 = (a_j,a_k)_real, and the real symbol is
  −1 iff both negative. ∎

Script form: compute sign vector s_j = sign(a_j(r)),
j=0..13, r the unique real root (assert exactly one;
precision ladder 100/200/400 as in current G3, sign stable;
note g has all-positive coefficients so r<0 and
s_13 = (−1)^t = −1, but compute, don't assume). Assert for
all j=0..13, k∈{0,13,j} — the exact old G1a subset, dupes
removed, 38 unique pairs; or simply all 105 pairs j≤k,
cost is F2 dot products — that
`coordAll[·,j]^T · gram · coordAll[·,k] == (s_j<0 && s_k<0)`.
Mismatch = defect stop (gram/coord/sign convention defect;
Route A undecided, not dead — same routing as old G1a).

This leg shares no machinery with legs 1+2: no idealstar,
no norm generators, no ideallog. A systematic error in
norm-image χ_b (e.g. wrong norm list passing rank gate by
spanning a wrong codim-1 subspace — impossible if the
elements are genuinely norms, which is where a formula
bug would live) would have to conspire to reproduce the
sign table on the unit+uniformizer span to pass. Combined
with full-gram equality (leg 2) and control cross-method
equality (§5), the convention is pinned at least as hard
as the old 42-call calibration intended, and in the
directions G2 actually uses (w0, A) strictly harder via §4.

## 4. G1b/G3 replacements: explicit representative −3, coord equality

- G1b: keep φ_v solve and w0 = G⁻¹φ_v as now. Add:
  `assert(coord2(Mod(-3,g)) == w0)` and, as dot-product
  form of the old three-property check,
  G(coord2(−3), coordAll[·,j]) = 0 for j=0..12 and =1 for
  j=13 (implied by coord equality + G·w0=φ_v + φ_v values,
  assert anyway — it is the old check's exact statement).
  Math: Q2(√−3) is the unramified quadratic (−3≡5 mod 8);
  base change to the totally ramified odd-degree K_P2
  stays unramified quadratic, and −3 is nonsquare in K_P2
  (an unramified quadratic cannot embed in a totally
  ramified extension, residue field F2), so coord(−3) is
  the unique nonzero unramified class u0. Optional extra
  assert, same cost: coord2(5) == w0, since 5/(−3) ≡ 1
  mod 8 is a square in Q2 hence in K_P2. Failure = defect
  stop, no α0 shopping (unchanged rule).
  Note this also makes w0 correct *independently of the
  gram*: even if leg 2 were dropped, w0 := coord2(−3)
  with A columns fresh-verified (leg 1) is a complete
  basis for G2. Leg 2 is retained because the budget
  (§5) easily affords full-gram pinning and the control
  cross-method check; if main ever needs a seconds-only
  variant, legs 1+3+4 alone are the minimal sufficient
  calibration (~1 s), with gram then used only as a
  consistency object, not as w0's definition.
- G3: replace 14 `nfhilbert(α,·,P2)` calls by
  `assert(coord2(α) == w0)` on the explicit α product
  (fresh ideallog of the emitted element, not the c-sum —
  catches product/coeff transcription bugs), plus the
  dot-product closure G(coord2(α), coordAll[·,j]) = 0/1
  pattern as in G1b, plus existing idealval parity and
  sign ladder. α/(−3) is then a local square at P2 by
  coord equality — stronger than the old pairwise closure,
  which only tested α against the 14-dim span.
- Writer gate: `grep -c nfhilbert drafts/c13_slot_gs.gp`
  == 0 after edit (comments included — reword header
  comments that mention it, or grep for `nfhilbert(`;
  pick one and state it in the header). Same for
  `bnfcertify` (existing rule).

## 5. Cost and control validation

Measured components (landed logs, not estimates):
C13 exporter v=2 setup_ms=31289/31202/31405 across runs
(`localRowsFast.setupMs`, fast logs): idealstar structure
244 ms, gram2 per-b 744–1726 ms ×27 b's ≈ 28 s, remainder
45 coordGens ideallogs. GS redesign needs structure +
gram2 + ~16 coord2 (14 gens, −3, 5; α later) + 14 norms
+ sign ladder: **expected G1a' ≈ 32 s at C13**, whole
script well under 60 s against cap 600. Pre-register:
gram2 stage >120 s = defect/undecided stop and redesign,
never cap extension (per-b ms prints identify the b).
Memory: same parisize 2 GB, mem gate unchanged; norm-gen
elements are the exporter's, already run at this size.

Control (C7, e=13, dim 15) must rerun first after the
edit (script sha changes; CONTROL_LOG_SHA re-pin protocol
unchanged). Expected, pre-registered from landed data:
structure cyc = 12 copies of 2, ~10 ms; gram2 norm-image
~0.7 s (toy measurement, `c13_v2_gram_fast.md` §3) and
**Gfresh == embedded gram**, where embedded control gram
is nfhilbert-derived — the cross-method equality;
coord2(a_j) == coordAll columns j=0..7; sign vector
s = [−,−,−,−,−,−,+,−] (a0..a5 negative, a6 positive,
a7=x^7/2 negative — read off retry3's lhs table: diag
lhs=1 for j≤5, 0 for j=6; k=7 column identical), so all
24 old calib lhs values reproduced by the sign rule;
coord2(−3) == w0 == 000000000000001 (retry3 u0_coords);
G2 unchanged rankA=7, rankAug=8, RESULT shave=0
reason=u0-not-in-span, EXIT:0. Any deviation = defect
stop, C13 mode must not start (existing control rule).
Control validates legs 1–4 and G2; it does not validate
G3/G4 (never reached, see §6) — G4a Legendre calibration
remains the G4 guard, unchanged.

C13 expected stage lines (shape; values asserted, not
assumed): `G1a coord_fresh_ok=1 cols=14`,
`gram2 b idx=…` ×27, `G1a gram_fresh_eq=1 dim=27`,
`G1a reciprocity_ok=1 pairs=105` (or 38), sign vector
emitted, `G1b coord_minus3_eq_w0=1`, then G2 as before.
RESULT shapes unchanged.

## 6. Corollary main must adjudicate: sign gate is forced

Leg 3's proof applied to (α, a13) with α any product of
a0..a12 (global unit, |norm|=1) and coord(α)=w0:
B_P2(α,a13)=1 by u0 definition; odd places tame +1
(α unit, a13 unit at odd 𝔮); product formula forces
B_real(α,a13)=1, and s_13=−1, so **sign(α)<0 forced**.
More generally any α with (α) a square ideal, α>0, and
coord_P2(α)=u0 is impossible here, because P2=(a13) is
principal with negative generator: conditions (i)+(ii)+
(iii) of `gs_delta_class_c13_exec.md` §1 are mutually
inconsistent at t odd. Consequences under current RESULT
semantics: G2 unsolvable ⇒ shave=0 u0-not-in-span; G2
solvable ⇒ α<0 ⇒ shave=0 reason=sign, G4 unreachable.
Either way shave=0 — the slot as specified cannot certify
(★), and the C7 control (t=7, same sign/norm pattern)
cannot discriminate the sign branch either.

This sheet does not change semantics (scope), but main
should decide before consuming the slot: (a) run the
redesigned script anyway to decide membership and, if
solvable, record α/c and optionally the Legendre vector
as a narrow-class datum (α<0 pays narrow only, per exec
§1(ii) — that labelling itself should be re-derived in
the adjudication, since the reciprocity computation above
is exactly where ordinary-vs-narrow well-definedness of
φ_α is decided); (b) re-derive the candidate line/sign
condition first (e.g. whether the paying α should sit on
coord=0 with odd-valuation freedom outside ker V, which
Slot V's ker=unit-span result then forecloses — i.e.
Route A dead a priori and effort moves to Route B /
certify); or (c) both, in that order. What must not
happen: another 600 s slot spent discovering shave=0
was predetermined, or a sign-branch RESULT quoted as a
near-miss. The same corollary applies to the C19 mirror
(t=19 odd, a19 norm −2, sign −1) before its GS design
inherits this script.

## 7. Failure routing summary

| deviation | branch |
|---|---|
| bid2 cyc shape wrong | defect stop, no RESULT |
| coord2(gens[j]) ≠ coordAll column | defect stop (transcription/basis drift) |
| gram2 image rank ≠ dim−1 at some b | defect stop; add norm gens for that b type in writer scope, never nfhilbert fallback |
| Gfresh ≠ embedded gram | defect stop, Route A undecided |
| reciprocity sign table ≠ gram pairings | defect stop, Route A undecided |
| coord2(−3) ≠ w0 | defect stop, no α0 shopping |
| coord2(α) ≠ w0 (G3) | defect stop (coord↔element break) |
| gram2 stage >120 s | undecided stop, redesign; cap never raised |
| control any deviation from §5 | abort, C13 not run |
| G2/G3-sign/G4 outcomes | RESULT shapes unchanged (§6 caveat) |

## Friction footer

- Trouble: G1a re-entered the agents.md-banned
  nfhilbert-at-P2 e≥13 regime because the design priced
  42 calls by control-field (e=13, 16–397 ms) analogy
  instead of the measured e=25 evidence already on record
  (378-call gram EXIT:124 at 3600 s; single call >2 min);
  first call then ate the full 600 s cap. Second trap,
  found by the replacement's own math: the sign gate is
  reciprocity-forced negative, so the experiment as
  specified was predetermined shave=0 — no calibration
  fix alone makes the slot informative.
- Rule: (i) any stage whose per-call price at target
  e/degree is unmeasured is priced by a ≤1-call probe or
  replaced by a measured-cost construction before a
  production slot; analogy from smaller e is not pricing.
  (ii) Calibration of an exported pairing/coord object
  must include one leg sharing no code path with its
  construction (here: product formula from signs/norms),
  and the writer greps the finished script for the banned
  call (`nfhilbert(` = 0 hits). (iii) Before a binary-test
  slot, check the gates for reciprocity-forced outcomes
  (sign vs dyadic line vs square-ideal) on paper; a
  predetermined branch is reported before, not after,
  the slot.
- Expected effect: G1a' decides in ~32 s with full-gram +
  coord + reciprocity pinning (stronger than the 42-call
  design it replaces), G1b/G3 lose their 28 hidden
  nfhilbert calls, control cross-validates norm-image
  against nfhilbert-derived gram at e=13, and main
  adjudicates the forced-sign corollary before the C13
  slot is spent.
