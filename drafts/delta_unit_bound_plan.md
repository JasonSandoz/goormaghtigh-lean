# δ_unit bound plan — Legendre-symbol saturation, calibrated first

Date 2026-12-19 ~23:25 PST. Scope: this file only. No Lean, no git,
no CAS run by this agent; every computation below is proposed, with
caps/log names pre-registered, for the main agent's serialised slot
(or pure-Python light runs where stated). Nothing committed/pushed.
Companions: `drafts/grh_c13_c19_next.md` §3 item 1 (this is that
item, made concrete), `drafts/grh_delta_unit.py` (accounting +
toy-calibration spec), `drafts/grh_removal_plan.md` §2/§4,
`drafts/grh_slack_next.md` §2.

## 0. Claim shape, stated before any computation

This plan pays **the unit half of δ only**. Even a perfect result
(δ_unit = 0) leaves δ_class unbounded at C13/C19, so neither field's
GRH label moves on this plan alone: C13 still needs δ_class ≤ 8,
C19 δ_class ≤ 9 (honest slack, iso row owed), and the σ/Stoll route
still needs δ = 0 in total or a cond1/cond2-immunity proof
(`grh_c13_c19_next.md` §1–§2). Quote results as e.g. "C13 cond2=
q_computed, GRH open, slack 8, δ_class unbounded, δ_unit ≤ k".

Method in one line: **2-saturation of the computed units is tested
by Legendre symbols at auxiliary prime ideals** — a computed-unit
combination that is a square in K is a square mod every odd prime
ideal, so if the symbol matrix has full rank no nontrivial
combination is a square, and in general δ_unit ≤ t − rank. No class
group, no generation check, no `bnfcertify`, no Buchmann
index-prime-divisor folklore, no Magma. This is the
"2-saturation primitive" of `grh_removal_plan.md` §4 item 1, realised
elementarily instead of via an unexposed PARI/Sage saturation call.

## 1. The mathematics (exact statement to calibrate against)

Field K = Q[z]/(g), g = z^{2t−1} + 4(z^{2t−2} + … + 1), signature
(1, t−1) (asserted in exporter logs, e.g. C13 `sign=[1,12]`),
computed unit generators a_0 = −1, a_1..a_{t−1} = `bnf.fu` in
exporter order. Target dimension: dim_{F2} U_true/U_true² = t,
since unit rank is t−1 (Dirichlet, from signature) and torsion is
{±1} (odd degree ⇒ no other roots of unity; exporter `tu=[2,-1]`).

Define φ: (Z/2)^t → (Z/2)^{rows} by, for each chosen prime ideal
𝔭 of odd norm at which every a_i is a local unit,

  φ(e)_𝔭 = 0 if (∏ a_i^{e_i} / 𝔭) = +1, 1 if = −1

(Legendre symbol in the residue field). Then:

- ker((Z/2)^t → U_true/U_true²) ⊆ ker φ: a combination square in
  U_true is square in K, hence symbol +1 at every such 𝔭.
- δ_unit = dim coker(computed → true) = dim ker((Z/2)^t →
  U_true/U_true²), because domain and target both have dimension t.
  (Holds even if computed generators were dependent mod squares.)
- Therefore **δ_unit ≤ t − rank φ**, and **rank φ = t ⇒ δ_unit = 0**
  (computed units 2-saturated; stronger than any slack needs).
  Partial rank still pays: C13 needs δ_unit ≤ 8 − δ_class^hi, i.e.
  rank ≥ 5 + δ_class^hi; C19 rank ≥ 10 + δ_class^hi (honest slack 9,
  t = 19). Expected outcome if δ_unit is really 0: full rank after
  roughly t + O(1) prime ideals (rows are near-random subject to one
  norm-parity relation per rational prime, §2).

S-unit reduction (needed to identify this δ_unit with the ambient
defect half): computed S-unit generators are a_0..a_{t−1} plus one
principal generator per S prime ideal (C13: a_13 = z^13/2,
a_14..a_44, ambientDim 45, |S_K| = 32). **If** each S generator has
valuation exactly 1 at its own S prime and 0 at the other S primes
(exact nf arithmetic, check in §4 step 3 — not yet on record as a
standalone log), then dividing a true S-unit by S generators kills
its S valuations and reduces to a true unit, so S-unit defect =
unit defect exactly. Fallback if that check stalls: apply φ to all
ambient generators (C13: 45 columns, primes outside S_fin) and use
δ_S-unit ≤ 45 − rank φ directly; no valuation input needed, only
that computed generators lie in true S-units (provenance + norm
asserts) and dim target = 1 + (t−1) + |S_K|. Unit-only is primary:
13 columns at C13, not 45.

Theory debts this creates for the bridge (name them, do not bury):
(i) dim U_true/U_true² = t (Dirichlet + torsion); (ii) Dedekind
prime correspondence at p ∤ index (§2); (iii) S-generator valuation
exactness, or the 45-column fallback; (iv) computed-ambient
injection B1/B2a still gates any δ ≤ slack *close* (provisional
until proved, per `grh_delta_unit.py`). None of (i)–(iii) is
GRH-conditional; they are ordinary theory/formalisation debts.

## 2. Computing a row without CAS trust

Choose rational primes p in ascending order with p odd,
p ∤ index [O_K : Z[z]], p ∉ S_fin, p ∤ any coefficient denominator
of a_0..a_{t−1}. For such p, Dedekind: prime ideals above p ↔
irreducible factors h of g mod p, residue field F_p[z]/(h), and
a_i mod 𝔭 is its coefficient polynomial (ascending powers of z, as
exported; C13 a_13 coeff[13] = 1/2 confirms the convention) reduced
mod h over F_p. Symbol = (a_i mod h)^{(p^{deg h} − 1)/2} ∈ {±1} by
polynomial powmod. A zero or non-±1 result aborts that prime (it
would mean v_𝔭(a_i) ≠ 0 or a bug — never silently drop a column).
Greedy-keep only rank-increasing rows, so the certificate is a
minimal list of (p, h, symbol vector) triples a verifier recomputes
from g and the a_i coefficients alone: h | g mod p, h irreducible
(x^{p^i} gcd tests), symbols by powmod, rank over F2. Prime *search*
is untrusted; only the kept rows are evidence.

Index values on record (Selmer logs / export JSON): t4 8, t5 16,
t6 96, C7 64, t8 128, C13 1101824 = 2^12·269 (so exclude p = 269;
note 269 is also the omitted model bad prime), C19 262144 = 2^18.
Script must assert disc(g)/fieldDisc = index² in exact integer
arithmetic before trusting any index (fieldDisc from export JSON;
C7 from its Selmer log disc=2112431718589188788224, its export JSON
carries no fieldDisc/index — provenance gap, assert catches slips).

Killed alternatives, do not re-staff: regulator lower bounds,
Minkowski generation, analytic h_K, genus theory (reasons in
`grh_removal_plan.md` §4–§5); Buchmann index-prime-divisor bound
(no citable statement on record, and §1 makes it unnecessary);
`bnfsunit` saturation primitive (existence/semantics unverified,
also unnecessary). Direct square tests (factor X² − a over K for
kernel combinations) are reserved as the diagnostic if rank stalls
(§5), not the primary method: 2^t combinations vs ~t rows.

## 3. Calibration on certified fields (before any large-field claim)

Certified δ = 0 set: t4, t5, t6, C7, t8 (full `bnfcertify=1`;
t4 sole record `pari_20261219_t4_certify2.log`, the no-RESULT first
t4 log stays discarded). Per `grh_delta_unit.py` toy-calibration
spec, adapted to φ: positive control rank = t exactly; negative
controls square-one / drop-one ⇒ rank = t−1 and bound δ ≤ 1 (true
perturbed δ = 1, kernel contains the squared/dropped direction);
square-two ⇒ rank = t−2, bound 2; odd-index controls cube-one /
cube-all ⇒ rank = t unchanged (symbol of a³ = symbol of a — a test
that flags these is an index test, not a δ test). Same prime budget
for controls as positive; a control rank below expectation is
search insufficiency or bug — stop and diagnose, never average
over fields, never proceed on a passing subset.

| field | deg | t = rank target | a_0..a_{t−1} coeffs source | index |
|---|---|---|---|---|
| t4 | 7 | 4 | `drafts/t4_selmer_fast_v2.json` ambientGeneratorCoeffs[0..3] | 8 |
| t5 | 9 | 5 | JSON line embedded in `drafts/pari_20261219_t5_selmer_fast1.log` [0..4] | 16 |
| C7 | 13 | 7 | `drafts/c7_selmer_export.json` [0..6] (strip leading `json` line before parsing) | 64 |
| t6 | 11 | 6 | **not exported** — step 2 below | 96 |
| t8 | 15 | 8 | **not exported** — step 2 below | 128 |

Provenance asserts per field before any row: a_0 = −1 coefficient
vector; norm(a_i) = ±1 exact (resultant/Bareiss in Python);
#fu = t−1 and clgp trivial match Selmer log; disc/index assert
above. Mismatch = stop; do not calibrate on different generators
than the exporter used. (t4/t5 schema-v2 verifier debt is untouched
by this: calibration uses their coefficients + certify δ = 0 only.)

## 4. Exact first computations, in order

**Step 1 (pure Python, light, no CAS slot).** Write
`drafts/delta_unit_legendre.py`: self-contained (finite-field poly
arithmetic, deterministic factorisation of g mod p via
distinct-degree + equal-degree splitting with fixed seed, Bareiss
resultant for norms/disc, F2 rank). Inputs: the t4/t5/C7 coefficient
sources in §3. Prime loop p ascending, exclusions §2, stop at
rank = t or p > 500 (pre-registered; expected stop p ≪ 500).
Run positive + all §3 controls per field. Log contract:
`drafts/delta_unit_legendre_calib_20261219.log`, START (python
version, fields, Pmax), one stage line per field/control (rank,
rows kept, max p used), RESULT line, EXIT; missing RESULT =
failure even on EXIT:0. Cap 120s wall. Acceptance: t4 rank 4,
t5 rank 5, C7 rank 7; controls exactly t−1 / t−1 / t−2 / t / t.
Anything else stops the plan at this step.

**Step 2 (main CAS slot, light, only after step 1 passes).** t6/t8
coefficients with δ = 0 for the *same* generators: first a t4 toy
(cap 60s) deciding the route — `bnfinit(g)` flag-0 + `bnfcertify`
on that same bnf + print fu coefficients, vs flag-1 compact units
expanded to coefficients — since certify-on-record used flag 1
(`certify_one.gp`) while exporters used flag 0, and compact-unit
expansion semantics are unverified in-repo. Then t6, t8 in that
route, caps 300s each pre-registered (t6 certify <1s, C7 3.8s on
record; expiry = record and stop, no silent extension), logs
`drafts/pari_20261219_t{6,8}_fu_coeffs.log` with START/stage/RESULT
including cert=1, clgp, #fu, and the coefficient JSON. Feed coeffs
through step-1 script unchanged: acceptance rank 6 (t6, slack-0
sharp case) and rank 8 (t8), controls as §3. Calibration is
complete only when all five fields pass.

**Step 3 (main CAS slot, nf-only, no bnfinit).** S-generator
valuation exactness at C13 from exported coefficients
(`c13_selmer_export.json` a_13..a_44): `nfinit(g)`,
`idealprimedec` over S_fin = [2,3,538073,1167482317,3456875449,
140841385373621], assert |S_K| = 32 and `idealval` matrix of
a_13..a_44 is a permutation matrix, a_0..a_12 valuation 0 at all
S primes. Cap 300s, log `drafts/pari_20261219_c13_sgen_valuations.log`,
RESULT with matrix rank/permutation verdict. This is exact
unconditional nf arithmetic; failure reroutes production to the
45-column fallback (§1), it does not block step 4's unit bound.

**Step 4 (pure Python, production, C13 first).** Same script,
C13 coeffs a_0..a_12 from `c13_selmer_export.json`, index 1101824
(exclude p = 269 and S_fin), Pmax = 2000 pre-registered, cap 300s,
log `drafts/delta_unit_legendre_c13_20261219.log`, certificate rows
written as JSON beside the log. Report exactly:
`RESULT delta_unit C13 rank=<r> t=13 dunit_hi=<13−r> rows=<n> pmax_used=<p> GRH_class=open slack=8`.
Expected r = 13 ⇒ δ_unit = 0, leaving δ_class ≤ 8 as C13's sole
GRH debt (rank-bound route; σ route still needs δ_class = 0 or
immunity). C13 before C19 per `grh_c13_c19_next.md` §3 (cond2 done,
cheaper field); C19 additionally needs its a_0..a_18 coefficients
exported first (not in any JSON/log on record; `bnfinit` flag-0
~113s observed in `c19_selmer_export.gp`, cap 900s pre-registered,
provenance asserts clgp trivial / #fu = 18 / index 262144), then
identical run, t = 19, honest slack 9, report δ_unit ≤ 19 − rank.
Same script then serves t9–t18 field-by-field as coefficients are
exported; labels shrink per field, never wholesale, and each claim
states δ_class + δ_unit against honest slack and names the route.

## 5. If rank stalls

Rank < t at Pmax is a bound (δ_unit ≤ t − rank), never a lower
bound: kernel combinations are *candidates* for true squares, not
proved ones. Ordered responses: (1) extend Pmax once, pre-registered
(each nonsquare kernel combination is detected by ~half of prime
ideals by Chebotarev in K(√a)/K, so a stall at large Pmax is itself
evidence the kernel combination may be a genuine square — evidence,
not proof); (2) square-test each kernel basis combination directly
(factor X² − a over K, main CAS slot, cap pre-registered per
combination): a found root proves δ_unit ≥ 1 for that direction and
the root is a missing unit to adjoin and rerun; irreducibility
proves the combination nonsquare despite symbol stall, and the
prime search, not the method, was unlucky; (3) if δ_unit > 0 is
proved at some field, adjoin roots, recompute ambient/kerDim
impact before quoting any slack — the exported kerDim was computed
in the smaller ambient. Do not respond to a stall with a certify
rerun: Phase-1 generation-check evidence (`grh_c13_c19_next.md` §3)
already prices that wall.

## Friction footer

- Trouble: calibration coefficients exist in three different shapes
  (clean JSON t4, log-embedded JSON t5, `json`-prefixed JSON C7) and
  not at all for t6/t8; C7 export lacks fieldDisc/index; certify
  used flag-1 bnf while exporters used flag-0, so "the certified
  generators" is ambiguous until step 2's toy; δ_unit = 0 is
  quotable-sounding while δ_class remains unbounded at exactly the
  fields (C13/C19) where payoff is wanted.
- Rule: coefficient source + index/disc assert named per field
  before rows are computed; generators are certified in the same
  run that prints them or not at all; every δ_unit claim travels
  with δ_class status, honest slack, and route in one sentence;
  prime-search output is evidence only as recomputable (p, h,
  symbols) rows, never as a bare rank.
- Expected effect: calibration either validates φ on five known-δ=0
  fields with exact control ranks or kills it cheaply in pure
  Python; C13's unit half is then settled (expected δ_unit = 0)
  without touching the certify cliff, isolating δ_class ≤ 8 as the
  single remaining GRH debt there.
