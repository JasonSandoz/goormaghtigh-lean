# C13 δ ≤ slack — combined execution sheet (unit + GS class)

Date 2026-12-19 ~23:52 PST. Scope: this file only. No Lean, no git,
no CAS run by this agent; nothing committed/pushed. This sheet merges
`drafts/delta_unit_bound_plan.md` (δ_unit, Legendre 2-saturation) and
`drafts/delta_class_gs_shaving.md` (δ_class, GS + shave) into one
ordered execution plan with one shared artefact. It supersedes
neither sheet's mathematics; where they overlap (valuation matrix,
claim shape) this sheet is the sequencing authority. Background
accounting: `drafts/grh_delta_c13_t9.md`, `drafts/grh_slack_next.md`.

## 0. Exact arithmetic — the whole target in one place

C13: deg 25, signature (1,12), t = 13, kerDim 2, thr 10,
**slack = (t−3) − kerDim = 8**, ambientDim 45
(a0 = −1, a1..a12 = `bnf.fu`, a13 = z^13/2, a14..a44 principal gens),
|S_K| = 32 over S_fin = [2, 3, 538073, 1167482317, 3456875449,
140841385373621], computed clgp trivial, index 1101824 = 2^12·269.

Rank-bound route closes iff **δ = δ_class + δ_unit ≤ 8** with proved
upper bounds on both halves. Neither half alone closes anything
while the other is unbounded. Slack absorption never closes the
σ/Stoll route (needs δ = 0 or a cond1/cond2-immunity proof), and any
δ ≤ 8 close is **provisional** until computed-ambient injection
(bridge B1/B2a) is proved.

The two halves, as designed in the companion sheets:

- **Unit half (unconditional method, not yet run):**
  δ_unit ≤ 13 − rank φ, φ = Legendre-symbol matrix on a0..a12 at
  auxiliary prime ideals (p odd, p ∤ index — exclude p = 269 —
  p ∉ S_fin, p ∤ coefficient denominators). rank φ = 13 ⇒ δ_unit = 0.
  Identification with the S-unit defect needs S-generator valuation
  exactness (a13..a44 valuation matrix a permutation matrix, a0..a12
  valuation 0 at S_K), else the 45-column fallback
  δ_S-unit ≤ 45 − rank φ_45.
- **Class half (conditional method, not yet run):** GS + Shafarevich
  gives r − d ≤ 13 (d = dim Cl_K[2]); **if the 2-tower is finite**
  then d² < 4(d+13), so d ≤ 9 (81 < 88; 100 ≮ 92). Computed clgp
  trivial ⇒ δ_class = dim Cl_S(K)[2]_true ≤ d ≤ 9 — one over budget.
  Exactly one shave shape pays:
  - **(A) S-quotient shave ≥ 1:** dim Cl_S[2] ≤ d − 1 via (★) some
    𝔭 ∈ S_K with [𝔭] ∉ 2·Cl(K), certified by an unramified quadratic
    K(√α), α a computed-unit combo, α > 0 at the real place, α on
    the dyadic unramified line ⟨u0⟩ at P2, α non-square mod some odd
    𝔭 ∈ S_K. (Weaker "H ∩ Cl[2] ≠ 0" does **not** shave: Cl = Z/4,
    H = ⟨2⟩ counterexample — do not staff it.)
  - **(B) Relation shave ≥ 2:** r − d ≤ 11 ⇒ d ≤ 8 directly
    (81 ≮ 80). Shave 1 (r − d ≤ 12) is arithmetically useless alone
    (81 < 84 still allows d = 9) and does not stack with (A).

**The coupling that decides staffing** (new in this sheet, check
before quoting either half): Route A as designed yields shave
exactly 1 — the dyadic columns a0..a12 have rank 13 in
K_P2×/squares (already computed, §1), so at most one candidate α
exists — and Route B at its target yields d ≤ 8 exactly. Both give
δ_class ≤ 8 with **zero headroom**, so combined closure via GS
requires **δ_unit = 0 exactly**, i.e. rank φ = 13, not merely
δ_unit ≤ k:

| δ_unit^hi = k | rank φ needed | δ_class budget 8−k | (A) shave needed | (B) r−d needed |
|---|---|---|---|---|
| 0 | 13 | 8 | ≥ 1 | ≤ 11 |
| 1 | 12 | 7 | ≥ 2 (unavailable: one α) | ≤ 8 (d ≤ 7) |
| 2 | 11 | 6 | ≥ 3 (unavailable) | ≤ 5 (d ≤ 6)* |

(*r−d ≤ 13−s gives d_max: s=0→9, 1→9, 2–4→8, 5–7→7; d ≤ 6 needs
s ≥ 8.) Consequence: a rank-12 φ outcome (δ_unit ≤ 1) plus a
successful Route A shave is 8 + 1 = 9 > 8 — **not closure**, and
must not be reported as near-closure. The only recoveries then are
adjoining a proved missing unit and recomputing ambient/kerDim
(unit sheet §5), or a class bound stronger than GS+1 shave. Staff
the unit half first for exactly this reason: its outcome determines
whether the class half's designed payoff can close at all.

## 1. Proved / on record vs conditional / owed

**On record (evidence named; no new claim here):**

- kerDim 2, thr 10, slack 8, computed clgp trivial, #fu = 12,
  ambient 45, |S_K| = 32 — Selmer export
  `drafts/c13_selmer_export.json`. These are computed-ambient facts;
  the ambient itself is GRH-conditional, which is the defect δ.
- Full and quotient `bnfcertify` EXIT:124 @3600s, pre-registered
  no-rerun. Certify is a dead route at C13 under current caps; a
  timeout is no bound in either direction.
- Dyadic span: columns a0..a12 of `localRowsFast.places["2"]`
  coordGens (27 × 45) have rank 13 over F2 (light Python, GS sheet
  §2 step 2) — computed units inject into K_P2×/squares; Route A has
  at most one candidate α, existing iff u0 ∈ span{a0..a12}.
- `drafts/delta_unit_legendre.py` exists (Step-1 calibration script,
  self-describing log contract in its header). **No calibration log
  exists yet** — the method is unvalidated on any field.
- cond2 = q_computed at C13 (halving done in computed ambient);
  GRH label open. The 269-omission audit and iso debts are untouched
  by everything here.

**Conditional / owed (each must travel with any number it touches):**

1. **2-tower finiteness — unproved** at root discriminant ≈ 67.3,
   recorded as infinite-tower territory. Every GS number (d ≤ 9,
   δ_class ≤ 8 via A or B) is conditional on it until the cited
   Odlyzko/Martinet threshold check (GS sheet §3.1) lands; a
   GRH-conditional threshold is circular and is not progress. GS
   success therefore trades GRH for a named hypothesis — it does
   not by itself remove the GRH label.
2. **δ_unit bound — not yet computed.** Needs calibration (§2 step 1)
   then production rank φ at C13, plus valuation exactness or the
   45-column fallback to identify unit defect with S-unit defect.
   Theory debts: dim U_true/U_true² = 13 (Dirichlet + torsion),
   Dedekind correspondence at p ∤ index. None GRH-conditional.
3. **Route A shave — not yet tested.** Needs u0 identification in
   the export coord basis (three-property verification, not "unit
   with non-square residue" — residue field at P2 is F2), membership
   solve, sign(α) > 0, Legendre sweep over the 31 odd S_K primes.
   Any of no-solution / α < 0 / all-+1 kills Route A with computed
   units; widening to true units is circular.
4. **Route B / finiteness — literature owed.** Exact Shafarevich
   statement with correction terms for K (μ2 ⊂ K, μ4 ⊄ K, one
   dyadic prime e = 25, unit signature surjectivity certifiable
   from computed units); check which group's d any cited formula
   bounds (G_S substitution is the known trap).
5. **B1/B2a injection — provisional gate** on any δ ≤ 8 close;
   **σ route** needs δ = 0 or immunity regardless.

Strongest honest sentence available today, unchanged by this sheet:
"C13 cond2 = q_computed, GRH open, slack 8, δ_class and δ_unit both
unbounded; GS would give δ_class ≤ 8 conditional on unproved
2-tower finiteness plus a shave, and closure additionally needs
δ_unit = 0 exactly."

## 2. Execution order (merged; one shared artefact)

The valuation-parity matrix V (32 × 45, S_K dec order × a0..a44) is
needed by **both** halves — unit sheet step 3 (permutation-matrix
exactness) and GS sheet §2 step 1 (rank V = 32, ker V =
span{a0..a12}, candidate space for α) — and is absent from the
export JSON. Compute it **once**, in the first CAS slot, and cite
that single log from both halves; do not let two slots recompute it
in possibly different dec orders. All CAS below is main-agent
serialised slot only, one heavy job at a time, caps pre-registered,
missing RESULT = failure even on EXIT:0, no cap extension, no
bnfcertify anywhere in this plan.

**Step 1 — FIRST EXECUTABLE STEP (pure Python, light, no CAS slot).**
Calibrate φ on certified fields t4/t5/C7 using the existing script,
exactly as its header pre-registers:

```sh
timeout 120 python3 drafts/delta_unit_legendre.py \
    > drafts/delta_unit_legendre_calib_20261219.log 2>&1
```

Acceptance, all-or-nothing: t4 rank 4, t5 rank 5, C7 rank 7;
controls per field square-one/drop-one rank t−1, square-two t−2,
cube-one/cube-all t; provenance asserts (a0 = −1, norm(a_i) = ±1,
disc(g) = fieldDisc·index²) pass; RESULT line present. Any deviation
stops the whole plan here — diagnose, never average over fields,
never proceed on a passing subset, and do not staff Step 3+ on an
unvalidated φ. (t6/t8 coefficient export + calibration, unit sheet
step 2, cap 300s each after a 60s t4 flag-0/flag-1 toy, completes
calibration to five fields; it may run after Step 3's C13 production
only if Step 1 passed clean — C13 production does not wait on t6/t8,
but no δ_unit claim is quoted until all five pass. Main agent picks
the order; the claim gate does not move.)

**Step 2 — shared valuation artefact (main CAS slot, nf-only).**
`nfinit(g)`, `idealprimedec` over S_fin, assert |S_K| = 32, emit V
in dec order with the dec list itself, and report both verdicts in
one RESULT: (i) a13..a44 block is a permutation matrix and a0..a12
valuations all 0 (unit identification), (ii) rank V and ker V basis
(GS candidate space; extra kernel vectors, if any, join the α
candidate space and change the §0 coupling — record, re-derive
before proceeding). Cap 300s, log
`drafts/pari_20261219_c13_sgen_valuations.log`. Exact unconditional
nf arithmetic; failure of (i) reroutes unit production to the
45-column fallback, failure of (ii)'s expected kernel reopens the
Route A candidate count — neither failure blocks the other half.

**Step 3 — C13 unit production (pure Python, light).** Same script,
a0..a12 from `c13_selmer_export.json`, index 1101824 (exclude
p = 269, S_fin), Pmax = 2000, cap 300s, log
`drafts/delta_unit_legendre_c13_20261219.log`, certificate rows
(p, h, symbol vector) as JSON beside the log — rows are the
evidence, bare rank is not. Report exactly:
`RESULT delta_unit C13 rank=<r> t=13 dunit_hi=<13−r> rows=<n> pmax_used=<p> GRH_class=open slack=8`.
Decision: r = 13 ⇒ δ_unit = 0, class budget is the full 8, proceed
to Step 4. r < 13 at Pmax ⇒ bound only, never a lower bound; per
§0 coupling GS+shave can no longer close, so **pause Step 4 staffing**
and follow unit sheet §5 (one pre-registered Pmax extension, then
direct square tests of kernel combos, cap per combination) before
spending the GS slot. Expected r = 13 if δ_unit is really 0.

**Step 4 — GS class slot (main CAS slot, only if Step 3 gives
δ_unit = 0, or in parallel literature form regardless).** One
script, cap 600s, log `drafts/pari_<date>_c13_gs_shaving.log`,
stages per GS sheet §4 but consuming Step 2's V/dec artefact instead
of recomputing it: provenance asserts (clgp trivial, #fu = 12);
u0 construction + three-property verification; membership solve +
α coeffs + sign certificate; Legendre sweep over odd S_K in Step
2's dec order; C7-or-t8 negative control (a shave-positive there
contradicts certify ⇒ pipeline bug, abort the C13 claim). Binary
outcomes and kill criteria exactly as GS sheet §2 steps 4–5. In
parallel (swarm, no CAS): the two literature checks, finiteness
threshold and Shafarevich correction terms (GS sheet §3.1–3.2),
each with its kill criterion — these decide whether a Step-4 success
is unconditional or merely trades GRH for finiteness.

**Step 5 — claim assembly (main agent only).** Only the conjunction
[δ_unit = 0 by Step 3 + five-field calibration] ∧ [shave by Step 4
Route A, or r − d ≤ 11 by literature Route B] ∧ [finiteness proved
by cited threshold] gives "δ ≤ 8, rank-bound route closed modulo
B1/B2a". Drop the finiteness conjunct and the honest claim is
"…closed modulo 2-tower finiteness and B1/B2a; GRH label not
removed." Every claim sentence carries: route (A/B), shave size,
finiteness status, δ_unit status, scope (rank-bound only, σ
untouched, B1/B2a provisional). STATUS/OBLIGATIONS updated same
turn; labels shrink field-by-field, never wholesale. This C13
template then transfers per-field (C19: t = 19, honest slack 9,
δ_unit ≤ 19 − rank, coefficients not yet exported; t9–t18 as
coefficients land), re-deriving the §0 coupling table each time —
slack and shave headroom differ per field.

Killed, do not re-staff (both sheets agree): certify reruns at C13,
regulator/Minkowski/analytic/genus bounds, Buchmann index-divisor
folklore, `bnfsunit` saturation primitive, S-tower GS, d = 9 parity
exclusion without a cited theorem, Magma (no licence).

## Friction footer

- Trouble: the two companion sheets each state their half correctly
  but neither states the coupling — Route A's shave is exactly 1
  (one candidate α by the dyadic rank-13 computation) and Route B's
  target is exactly d ≤ 8, so both leave zero headroom and combined
  closure needs δ_unit = 0 exactly; read separately, "δ_unit ≤ 1"
  and "δ_class ≤ 8" each look like progress toward slack 8 while
  summing to 9. Both sheets also independently queue the same
  missing valuation matrix V in two different CAS slots, in dec
  orders neither artefact pins down. And the calibration script
  landed without its log, so φ is currently an unvalidated method
  with a production plan attached.
- Rule: every δ sheet for a field carries the coupling table
  (δ_unit^hi × shave/r−d needed vs slack) before either half is
  staffed, and a half-result is quoted only against the budget the
  other half's designed payoff leaves; shared artefacts (V/dec) are
  computed once, in the first slot that needs them, with dec order
  emitted in the same log both halves cite; a script landing
  without its pre-registered log is "unvalidated", and production
  steps depending on it are gated on the calibration RESULT, not
  on the script's existence.
- Expected effect: Step 1 either validates φ cheaply in pure
  Python or kills it before any CAS slot is spent; Step 3's rank
  then decides whether the 600s GS slot can close anything at all,
  so no slot is spent proving a shave that arithmetic already
  shows cannot pay; and no future sheet can quote 8 + 1 as
  near-closure against slack 8.
