# swarm84 6/10 — δ Slot V trio t10/t15/t16 synthesis

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy/
dispatch. Sources: `drafts/swarm82_new_runs.md`,
`drafts/swarm83_runs2.md`, `drafts/swarm83_bank_ledger.md`,
`drafts/final_delta.md`, design sheets
`drafts/t{10,15,16}_slot_v_design.md`, script headers
`drafts/t{10,15,16}_sgen_valuations.gp`. RESULT lines below
are as recorded in those run sheets; artefact `slot.log`s are
still UNBANKED (bank ledger #11/#12/#14, expire
2027-03-21) — banking, not re-dispatch, is the owed step.

## 1. Landed trio — all expected shape, all pay nothing

| field | run | RESULT (verbatim) | B | d_GS* | shave needed |
|---|---|---|---|---|---|
| t16 | 50851319589 EXIT:0 0.5s | `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1` | 8 | 10 | 2: (0,2) or (1,1) |
| t15 | 50851564083 EXIT:0 | `RESULT t15_valuations rankV=23 kerVdim=15 permBlock=1 unitValsZero=1 decPinned=1` | 7 | 9 | 2: (0,2) only |
| t10 | 50851706711 EXIT:0 | `RESULT t10_valuations rankV=29 kerVdim=10 permBlock=1 unitValsZero=1 decPinned=1` | 5 | 8 | 3: (0,3) or (2,2) |

\* d_GS conditional on unproved 2-tower finiteness — never
quote without that hypothesis in the same sentence; it
trades GRH for a named hypothesis, removes no GRH label.
B = honest slack (t16 kerDimUpper=5, never nominal 10).
δ_unit^hi = 0 already landed at all three
(`delta_unit_legendre_t{10,15,16}_20261220.log`), so the
remaining debt is exactly δ_class ≤ B, zero headroom.
First t16 attempt 50850933151 EXIT:99 (missing
`--main-agent-held`) is void/superseded, never quoted.

Common content of the three PASSes, exactly: ker V =
span{computed units} (kerVdim = t), permBlock=1,
unitValsZero=1, dec order pinned. That discharges S-unit
identification (GRH-conditional ambient provenance
unchanged: clgpOrder=1/fu counts are computed, uncertified)
so δ_unit^hi=0 and any future δ_class half may be summed
in one claim. No paying surprise occurred anywhere:
kerVdim > t at none of the three, so no extra computed
Cl[2]-dual candidate directions exist in these ambients
and no δ re-derivation is triggered.

## 2. s identifications — two different s, do not blur

- **Route A (★) s** (independent S-quotient characters):
  dyadic injection caps s ≤ 1 from computed units wherever
  measured — t10 dyadic rank 10 (design §1, light Python on
  `coordGens2`), t16 dyadic rank 16 (design §1). Against
  shave-needed 3 (t10) and 2 (t16 (0,2) form) that is a
  kill, and Route A is in any case dead at every t in its
  reciprocity form (shave forced 0). t16's surviving (1,1)
  combo additionally needs a c=1 relation-shave mechanism
  that does not exist on record; s ≤ 1 alone leaves
  δ_class ≤ 9 > B=8 and is never half-closure.
- **R2 coord-0 s** (α ∈ ker V, coord_P2(α)=0, α>0,
  Legendre −1 at some odd 𝔭 ∈ S_K): t16 recorded **s=0**
  (bank ledger #11; pre-registered expectation met —
  ker V = units + dyadic injection ⇒ coord-0 set = {1}).
  Same logic is available at t10 from its measured dyadic
  rank, but no sheet has recorded an R2 s value for t10;
  do not back-fill one by analogy — if R2 bookkeeping
  needs it, record it as a derived line citing design §1,
  not as a run result.
- **t15 is the one open micro-item:** its script split V3
  (dyadic rank of a0..a14, expected 15) into its own capped
  slot in writing; V3 is unmeasured and absent from the
  RESULT, so **no s ≤ 1 cap verdict may be quoted for t15
  from this run alone** (script header, verbatim rule).
  ker V = units is landed; the (0,2) kill at t15 is
  conditional on V3 = 15 until that micro-slot runs.
  (1,1) never paid at t15 regardless.

Net: the trio closes the R2/Route-A shave question at
t16 (s=0, dead) and t10 (s ≤ 1 < 3, dead), and at t15
modulo the unmeasured V3. None of this bounds δ_class.

## 3. What remains for a δ_class bound at the trio

Unchanged by Slot V, in full: δ_class ≤ 5 (t10) / ≤ 7
(t15) / ≤ 8 (t16) is still **unbounded**; GRH labels stay
on all three fields and their cond2 rows (t15 cond2 not
landed, Jason fork pending; t16 cond2 owed behind iso
gate; t10 cond2 row GRH-labelled regardless of slack).
GS even with finiteness granted gives d = 8/9/10 > B —
finiteness alone closes nothing at any of the three.
Live routes to an actual bound are only: **R4 certify**
(bnfcertify, Jason-gated caps — timeouts stand, never
silently extended; quotient certify at t10 unattempted,
Jason-gated) and **R6 new mathematics** (deferred, Jason
decision). Ambient injection B1/B2a remains the standing
provisionality on every slack-absorption claim. No GS
slot is staffed off s=0/s ≤ 1 at any of the three; no
re-dispatch of t10/t15/t16 Slot V.

## 4. Next slot

1. **Bank + fold the trio first** (main-held, no CAS):
   artefacts 50851319589 / 50851564083 / 50851706711 are
   UNBANKED; fold slot.log RESULT+EXIT+head+GP-version
   verbatim into STATUS/plan/OBLIGATIONS with labels
   whole, t15 line carrying the V3-unmeasured caveat.
2. **Next δ CAS slot: t12 Slot V** (B=2, tightest with t9;
   `final_delta.md` order t12 → t11/t18 → t14 → t17).
   Script `drafts/t12_sgen_valuations.gp` now exists in
   drafts (as do t11/t14/t17/t18 — superseding
   final_delta's "absent" line; re-hash + definitions-load
   toy RESULT before dispatch), GHA kind=gp, inner cap300
   frozen, pre-registered rankV=27/kerVdim=12, s=0
   identification expected, pays nothing.
3. t15 V3 dyadic micro-slot only if formal (0,2)-kill
   closure is wanted for the record; it pays nothing and
   must not displace t12. R4b t9 diag (50850919084,
   completed/failure) fold is a separate lane, not trio
   business.

## Friction footer

Trouble: three PASSes in one hour invite "δ progress"
quoting when each was pre-registered as a kill/identification;
t15's RESULT silently lacks the dyadicRank field its design
sheet promised (split in script header only), so sheet-vs-
script RESULT-shape drift is exactly where an s ≤ 1 verdict
could get quoted unmeasured; trio artefacts still UNBANKED
while prep sheets multiply.
Rule: every Slot V fold line carries (a) "identification
only, δ_class still unbounded, B=…" and (b) the s verdict
with its dyadic evidence named or marked UNMEASURED;
RESULT-shape changes vs design must be flagged in the fold,
not only in script headers; banking precedes the next
dispatch in the same lane.
Expected effect/measure: next δ fold quotes no s for t15
without V3, trio banked before t12 dispatch RESULT lands;
prep sheets in δ lane = 0 until then. Keep/revise/prune at
next swarm review per agents.md loop.

FOLD: main to bank+fold trio RESULTs (50851319589 t16 s=0,
50851564083 t15 V3-unmeasured caveat, 50851706711 t10) into
STATUS/plan/OBLIGATIONS labels-whole, mark 50850933151 void,
then dispatch t12 Slot V cap300 (script now present, re-hash
first); no re-dispatch of t10/t15/t16 Slot V, no GS slot
staffed, δ_class ≤ 5/7/8 still unbounded, GRH labels unchanged.
