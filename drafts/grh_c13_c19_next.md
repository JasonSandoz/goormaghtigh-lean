# GRH removal C13/C19 — δ budgets after C13 cond2

Date 2026-12-19 ~23:20 PST. Scope: this file only. No Lean, no git,
no heavy CAS; light Python only (below). Nothing committed/pushed.
Companions: `drafts/grh_delta_c13_t9.md`, `drafts/grh_delta_rest.md`,
`drafts/grh_removal_plan.md`, `drafts/branchB_finish.md` §3.

## 0. What changed, and what did not

C13 cond2 is now computed: `drafts/stoll_q_c13_20261219_n170.log`
`RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1 |Y|=4
N=170/180 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=0 EXIT:0`,
export `drafts/stoll_q_c13_export.json` (acceptance.overall=true,
excluded=[]). Note `GRH=1` in that very RESULT line: cond2 was
computed inside the GRH-conditional computed ambient and inherits
the flag. **cond2 pays no part of δ.** Slack, δ bounds, and certify
status below are exactly as in the companion sheets; what cond2
changes is payoff ordering (§3), not arithmetic.

C19 cond2 is not done (no `stoll_q_c19_export.json`; 1 iso row still
owed, `branchB_finish.md` §3), so C19 carries three separate debts
(cond2, iso, GRH); neither debt pays another.

Light runs this agent (accounting only, upgrades no label):

```sh
python3 drafts/grh_delta_unit.py --what-if C13 --dclass 0 --dunit 8
python3 drafts/grh_delta_unit.py --what-if C19 --dclass 0 --dunit 9 --ker-upper
python3 drafts/grh_delta_unit.py --gs   # C13/C19 rows quoted in §2
# + JSON read of stoll_q_c13_export.json: Y, pi2Gamma, imSigmaBasis
```

## 1. Honest slack and δ state

δ = δ_class + δ_unit (ambient defect). Rank-bound route closes iff
δ ≤ slack, slack = (t−3) − kerDim, quoted on kerDimUpper (iso rows
deleted) until iso rows land. σ/Stoll route needs δ = 0 or a
cond1/cond2-immunity proof (§2) — slack absorption alone never
closes it. Any δ ≤ slack close is PROVISIONAL until
computed-ambient injection (bridge B1/B2a) is proved.

| field | deg | log10\|d_K\| | kerDim (upper) | thr | slack (honest) | δ_class | δ_unit | certify on record |
|---|---|---|---|---|---|---|---|---|
| C13 | 25 | 45.7 | 2 (2) | 10 | **8** (8) | [0,∞] | [0,∞] | full + quotient EXIT:124 @3600s, pre-registered no-rerun |
| C19 (=t19) | 37 | 82.6 | 6 (7) | 16 | 10 (**9**) | [0,∞] | [0,∞] | unattempted |

Both: `OPEN-UNBOUNDED` (rank-bound), `OPEN` (σ/Stoll). Computed
clgp trivial at both, so dim Cl[2]_computed = 0 and a class bound
reads directly as δ_class ≤ (bound on dim Cl_S(K)[2]_true).
Never quote C19 slack 10 without "(honest 9, iso row owed)";
never quote either slack without "δ unbounded" — slack is
headroom, not progress. No half of δ is bounded at either field.

## 2. δ budgets

Closing (rank-bound) needs proved upper bounds with
**δ_class^hi + δ_unit^hi ≤ honest slack**:

| field | honest slack | quotient=1 (δ_class=0): δ_unit^hi ≤ | saturation/index δ_unit=0: δ_class^hi ≤ | interior splits |
|---|---|---|---|---|
| C13 | 8 | 8 | 8 | any a+b ≤ 8, e.g. 4+4 |
| C19 | 9 | 9 | 9 | any a+b ≤ 9, e.g. 4+5 (10 only once iso row lands) |

Neither half alone closes anything while the other is unbounded.
(0,0) additionally closes σ/Stoll. Route semantics, unblurred:
full `bnfcertify=1` ⇒ δ=0, both routes; quotient
`bnfcertify(bnf,1)=1` ⇒ δ_class=0 only, never "field certified";
2-saturation of computed S-units ⇒ δ_unit=0; proved unit index
with v2 ≤ k ⇒ δ_unit ≤ k (odd index ⇒ 0).

**GS closes nothing here.** Conditional on unproved 2-tower
finiteness, GS bounds dim Cl_K[2] (not δ) and leaves δ_unit
untouched; script `--gs`: C13 d≤9 vs slack 8 and C19 d≤10 vs
honest slack 9 — **off by exactly 1 at both** on honest slack
(C19 nominal 10 vs 10 is exact only if the iso row lands *and*
δ_unit=0 *and* tower finiteness holds). An S-class shaving of ≥1
plus finiteness plus a unit bound would be needed; none is on
record. Regulator/Minkowski/analytic/genus routes stay killed
(`grh_removal_plan.md` §4–§5); Magma stays pruned (no licence).

**Stoll-route immunity, now concrete at C13 but still unproved.**
With cond2 done, |Y|=4 and Y = {0, σ(d0)} ∪ {two further classes};
im σ_computed = {0, col0, col1, σ(d0)}. If the true ambient is
larger by missing directions W, cond2 survives iff W mod
im σ_computed avoids the cosets of those two extra Y classes, and
cond1 survives iff no missing Selmer direction has σ-image 0
outside ⟨d0⟩. So a Stoll-route GRH discharge could in principle
be weaker than δ=0 — but it is a statement about the σ-images of
*hypothetical missing* directions, for which no bound or argument
is on record. Do not budget it as available; δ ≤ 8 closes the
rank-bound route only, and the C13 leaf must say which route its
GRH label was discharged for.

## 3. Cheapest route now

**No certify slot at either field.** C13 full+quotient already
expired @3600s with a no-rerun; C19 is far larger (82.6 vs 45.7)
and unattempted past a mapped cliff. The t9 diagnostic
(`drafts/pari_20261219_t9_diag.log`, EXIT:124) shows why blind
reruns are dead: certify Phase 1 (class-group generation check,
"Testing primes <= 47685028") reached only passing p = 12,502,027
≈ 26% of the prime scan before expiry, at log10|d_K| = 30.7 —
the generation check, not unit saturation, eats the cap, and
quotient certify pays the same Phase 1. Any longer run is a Jason
machine-commitment decision with cap/log pre-registered,
`certify_one.gp` only; this sheet authorises none.

Cheapest live order — **develop a δ-bound method at small fields,
consume it at C13 first, then C19**:

1. **δ_unit bound first (research, toy-calibrated).** 2-saturation
   primitive or citable index-prime-divisor bound (v2 of computed
   unit index), calibrated positive/negative/odd-index on the
   certified fields t4, t5, C7, t6, t8 (δ=0 known) before any
   large-field claim. Targets are generous: δ_unit ≤ 8 − δ_class^hi
   at C13, ≤ 9 − δ_class^hi at C19. This is the half no certify
   variant short of full ever pays, and Phase-1 evidence says
   certify will not pay the other half either — so a unit bound
   plus *any* class bound inside the split table is the only
   non-machine-commitment path.
2. **δ_class bound second.** S-class shaving of the GS bound
   (needs ≥1 at both fields, §2) or any dim Cl_S[2] bound
   ≤ slack − δ_unit^hi. Ranked below δ_unit because GS carries
   the unproved tower-finiteness condition even if shaved.
3. **C13 is the first consumer, ahead of C19** — reversing the
   naive slack order (9 > 8). Reasons: cond2 done, so a δ ≤ 8
   discharge finishes C13's GRH debt with immediate leaf payoff;
   C19 still owes cond2 + iso row, so GRH closure there does not
   finish its Branch B leaf; and C13 is the far cheaper field to
   run anything computational on (45.7 vs 82.6). Exception: if
   the method is size-independent theory proving uniform δ ≤ k,
   it closes C13 (k ≤ 8) and C19-honest (k ≤ 9) together, and
   C19's closure additionally pays the t19 Branch A rank bound —
   then order between them is moot. If 8 < k ≤ 9, C19 closes and
   C13 does not; quote that asymmetry, don't round k down.
4. **C19 GRH spend waits** for (a) a method proved at C13 or
   smaller fields, or (b) its cond2/iso debts clearing, whichever
   first — except the uniform-theory case in 3. No speculative
   quotient/full slot at 82.6 on C13 precedent.

Acceptance for any resulting claim: log self-describes (tool/
version, command/flags, START/stage/RESULT, EXIT; missing RESULT
= failure even on EXIT:0); clgp/#fu asserts passed; claim states
δ_class + δ_unit against honest slack and names the route
(rank-bound vs σ/Stoll, §2 immunity caveat); STATUS/OBLIGATIONS
updated same turn; labels shrink field-by-field, never wholesale.

## Friction footer

- Trouble: C13 cond2 RESULT carries `GRH=1` in the same line as
  `cond2=1`, inviting "C13 done" readings although δ is still
  unbounded and both certify routes expired @3600s; C19 nominal
  slack 10 and GS d≤10 look exact until the iso row (honest 9)
  and δ_unit are remembered; companion sheets predate cond2, so
  their C13-vs-C19 ordering prices slack/size but not the fact
  that C13's other gates have now cleared while C19's have not.
- Rule: every C13/C19 claim states cond2 tag + GRH/δ status +
  honest slack in one sentence ("C13 cond2=q_computed, GRH open,
  slack 8, δ unbounded"); budgets always on honest slack with
  nominal parenthesised; GS numbers travel with finiteness +
  δ_unit caveats; consumption order is re-priced whenever a
  non-GRH gate clears at either field.
- Expected effect: cond2 progress is banked without silently
  upgrading the GRH label, the next δ-bound method is aimed at
  C13 where payoff is immediate, and no certify slot is spent
  re-learning the Phase-1 prime-scan wall at larger size.
