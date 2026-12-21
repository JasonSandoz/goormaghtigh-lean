# δ_class queue v3 — all φ landed, class half is the whole debt

Date: 2026-12-20 (H2 swarm52 7/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself; every slot below is main-held,
serialised (one heavy CAS at a time), caps pre-registered.

Supersedes the δ_class staffing in `grh_removal_v2.md` §2–§5
(φ queue now exhausted) and extends
`gs_delta_class_c13_exec.md` (C13 exact experiment, still
authoritative for C13) to all fields. If a newer RESULT line
contradicts a row here, the RESULT line wins.

## 0. Landed input and claim ceilings

**δ_unit^hi = 0 at every GRH-conditional field.** φ Legendre
rank = t, EXIT:0, in `drafts/delta_unit_legendre_<field>_20261220.log`
for t9, t10, t11, t12, C13, t14, t15, t16, t17, t18, C19
(rank/t = 9/9, 10/10, 11/11, 12/12, 13/13, 14/14, 15/15,
16/16, 17/17, 18/18, 19/19). So the rank-bound close at each
field is now exactly **δ_class^hi ≤ B**, B = honest slack
(threshold − kerDimUpper), zero headroom beyond B:

| field | deg | B | log10\|d_K\| | root disc | computed clgp |
|---|---|---|---|---|---|
| t9 | 17 | 2 | 30.64 | 63.48 | [2] |
| t12 | 23 | 2 | 45.46 | 94.70 | trivial |
| t11 | 21 | 4 | 40.43 | 84.14 | trivial |
| t18 | 35 | 4 | 77.16 | 160.12 | trivial |
| t10 | 19 | 5 | 35.48 | 73.72 | trivial |
| t14 | 27 | 5 | 55.76 | 116.18 | trivial |
| t15 | 29 | 7 | 60.06 | 117.78 | trivial |
| t17 | 33 | 7 | 71.72 | 149.03 | trivial |
| t16 | 31 | 8 | 66.34 | 138.01 | trivial |
| C13 | 25 | 8 | 45.71 | 67.36 | trivial (log; export omits) |
| C19 | 37 | 9 | 82.64 | 171.25 | not in export |

Ceilings that bind every row (from grh_removal_v2 §0, unchanged):

- Rank-bound close is PROVISIONAL until computed-ambient
  injection (bridge B1/B2a) is proved. σ/Stoll route still
  needs δ = 0 total or a cond1/cond2 immunity proof; a
  δ_class ≤ B close never de-conditions a cond2 prod row.
- **GS numbers are conditional on unproved 2-tower
  finiteness.** Never quote a GS δ_class bound without that
  hypothesis in the same sentence. GS trades GRH for a named
  hypothesis; it does not remove the GRH label.
- S-unit identification (C13 sheet §2 stage V1 analogue) is
  owed per field before the δ_unit = 0 half and any δ_class
  half can be summed in one claim.
- No certify cap extension (Jason machine-commitment decision;
  t9 diagnostic first). Killed routes stay killed:
  Minkowski/analytic/genus bounds, S-tower GS, Magma (no licence).
- Labels shrink field-by-field, never by analogy.

## 1. GS arithmetic, all fields (the queue-ordering computation)

Every field: signature (1, t−1), deg 2t−1, μ2 ⊂ K, μ4 ⊄ K.
Shafarevich on record (C13 sheet §0): r − d ≤ r1 + r2 − 1 + 1
= t, where d = dim Cl_K[2]. **If the 2-tower is finite**, GS
d² < 4r ≤ 4(d + t) gives the d_GS column. δ_class ≤ d_GS
(computed clgp trivial ⇒ δ_class = dim Cl_S[2]_true ≤ d;
t9 exception flagged below). Needed shave = d_GS − B, payable
by Route A (S-quotient shave s: dim Cl_S[2] ≤ d − s via s
independent (★)-type characters) and/or Route B (relation
shave c: r − d ≤ t − c), combos checked arithmetically:

| field | t | B | d_GS (cond. finiteness) | shave needed | cheapest (c,s) combos |
|---|---|---|---|---|---|
| C13 | 13 | 8 | 9 | **1** | (0,1) or c≥2 alone |
| C19 | 19 | 9 | 10 | **1** | (0,1) or c≥4 alone |
| t16 | 16 | 8 | 10 | 2 | (0,2) or (1,1) |
| t15 | 15 | 7 | 9 | 2 | (0,2); (1,1) does **not** pay |
| t10 | 10 | 5 | 8 | 3 | (0,3) or (2,2) |
| t17 | 17 | 7 | 10 | 3 | (0,3) or (2,2) |
| t11 | 11 | 4 | 8 | 4 | (3,3) at best in range |
| t14 | 14 | 5 | 9 | 4 | (3,3) at best in range |
| t18 | 18 | 4 | 10 | 6 | none with c,s ≤ 3 |
| t9 | 9 | 2 | 8 | 6 | none with c,s ≤ 3 |
| t12 | 12 | 2 | 9 | 7 | none with c,s ≤ 3 |

Two structural caps on Route A, to verify per field before
staffing any s ≥ 2 (generalising C13 sheet §1):

1. **Dyadic candidate cap.** Candidate α for (★) lie in
   ker V (valuation-parity kernel of the computed ambient),
   expected = span{a0..a_{t−1}} (computed units). If the unit
   columns inject into K_{P2}×/squares (C13: dyadic rank 13,
   verified), at most **one** unit combo lands on the 1-dim
   unramified line ⟨u0⟩, so s ≤ 1 from computed units alone.
   s ≥ 2 therefore requires ker V ⊋ units, evidenced by that
   field's Slot V — never assumed. Extra ker V vectors are
   computed Cl[2]-dual candidates and force re-derivation of
   the δ_class accounting before any quote.
2. **Sign cut.** α < 0 at the real place is a narrow-class
   shave only; it does not pay δ_class, and −1 = a0 cannot
   fix the sign without leaving the dyadic line.

Route B reality check: c = 1 is arithmetically useless at
C13 and pays nowhere alone; c ≥ 2 is a literature question
(C13 sheet §3.2), c ≥ 4 (C19 alone, t11/t14 combos) has no
known mechanism — treat Route B as a C13/t16 adjunct only,
never a queue backbone. The G_S-bound trap (bounding
d(G_S) ≠ d(Cl[2])) applies at every field.

t9 accounting flag: computed clgp = [2], so δ_class may be
dim Cl_S[2]_true minus the computed contribution rather than
dim Cl_S[2]_true itself; re-derive before quoting any t9
shave number. Either way shave ≥ 5: GS route dead at t9
(and t12, t18) for practical purposes — those fields close
δ only via δ_class = 0 outright (certify/immunity), not GS.

## 2. Queue order (shave needed, then degree/root-disc)

1. **C13** — shave 1, deg 25, root disc 67.36, experiment
   already exact (`gs_delta_class_c13_exec.md`). First slot §4.
2. **C19** — shave 1, B = 9 (largest budget), deg 37.
   Needs its own exact sheet mirroring C13 (dec/V, dyadic
   rank, u0, sign, Legendre sweep over S_K odd primes;
   export omits fu/clgp like C13 — do not assume schema).
   Root disc 171.25: finiteness threshold will not save it;
   success is conditional-only unless §3.1 surprises.
3. **t16** — shave 2 but (1,1) combo pays; deg 31.
   Gate: Slot V first (ker V ⊋ units? dyadic rank?) — if
   s ≤ 1 cap binds and c = 1 literature fails, t16 GS is dead,
   say so same swarm.
4. **t15** — shave 2, (0,2) only; deg 29, B = 7. Same Slot V
   gate; (1,1) explicitly does not pay, do not staff it.
5. **t10** — shave 3, but smallest deg (19) / root disc
   73.72 of the s ≥ 3 fields and quotient certify unattempted
   (§3). Best non-GS candidate; GS only if Slot V shows a
   large ker V.
6. **t17** — shave 3, deg 33. Behind t10 on size.
7. **t11, t14** — shave 4, (3,3) combos only: GS effectively
   dead unless Slot V reveals unexpected structure. Staff
   only the cheap Slot V + dyadic-rank diagnostic, no GS slot.
8. **t18, t9, t12** — shave 6–7: GS dead. No δ_class slot
   beyond Slot V/S-unit identification (owed anyway for the
   δ_unit sum). Their GRH labels move only via certify
   (Jason-gated), immunity proof, or a new method. t9 σ
   repair (cond1=0) is owed regardless and is not δ work.

Budget-tightness vs degree is already encoded above: pure
B-order would staff t9/t12 first, which is exactly wrong —
shave needed (= d_GS − B) is the binding quantity, degree
breaks ties.

## 3. Non-GS routes, assessed

- **Quotient certify `bnfcertify(bnf,1)=1` ⇒ δ_class = 0.**
  Expired: C13 @3600s, t9 @900s (pre-registered no-rerun).
  Unattempted: t10, t11, t12 full-only @900s; t14+ never
  attempted. Cliff evidence (full certify success ≤ log10|d_K|
  25.9; t9 quotient dead at 30.64) says t10 (35.48) quotient
  is unlikely but is the cheapest δ_class = 0 test in the
  queue — and δ_class = 0 is the only outcome that also
  feeds the σ route. **Jason-gated**: any quotient slot is a
  machine-commitment decision with cap + log name
  pre-registered, `certify_one.gp` only, stage prints
  mandatory, t9 diagnostic before production fields per
  standing rule. This sheet queues no certify run.
- **Finiteness thresholds (literature, parallel, no CAS).**
  Exact unconditional Odlyzko/Martinet root-discriminant
  bound for infinite 2-towers at each field's r1/n = 1/(2t−1),
  cited statement + hypotheses. Only t9 (63.48), C13 (67.36),
  t10 (73.72) are within plausible range of known thresholds;
  companion sheets record C13 as infinite-tower territory, so
  expect kills — the check replaces folklore with a cited
  number. GRH-conditional Odlyzko is circular, never progress.
  Note finiteness alone closes nothing (d_GS > B everywhere);
  it only de-conditions a shave already landed.
- **2-part-only verification via small prime ideals**
  (φ-dual: prime-ideal classes spanning Cl/2Cl). Bounding
  the codimension needs a least-inert-prime / effective
  Chebotarev bound for unramified quadratics; unconditional
  bounds are astronomically beyond feasible PARI/Sage search,
  GRH bounds are circular here. Killed on feasibility, do
  not staff; reopening needs a cited explicit bound with
  feasible norm cap, not a slot.
- **Unramified-quadratic enumeration from computed ambient**
  gives lower bounds on d (characters found), never the
  upper bound δ_class needs; saturation is δ itself.
  Circular as an upper-bound route — it is exactly Route A's
  candidate space, already counted there.
- **Subfield/norm tricks:** stem fields of deg 2t−1 with
  (expected) full symmetric Galois group have no subfields;
  a Galois-group computation is a design check only if a
  future sheet cites a mechanism that needs it. Not queued.
- **Hecke/KASH install:** Jason decision point (standing);
  would reopen certify-class verification at larger degree.
  Not staffed here.

## 4. Exact first slot — C13 Slot V (then gated Slot GS)

Unchanged from `gs_delta_class_c13_exec.md` §2; restated so
this queue has one executable head. Scripts do not exist yet;
writing them is a separate scope from running them. Log
contract: tool/version, command/flags, START/stage/RESULT,
EXIT; **missing RESULT = failure even on EXIT:0**; never
overwrite a log (`test ! -e` guard); no `bnfcertify` anywhere.

```sh
test ! -e drafts/pari_20261220_c13_sgen_valuations.log && \
timeout 300 gp -q drafts/c13_sgen_valuations.gp \
    > drafts/pari_20261220_c13_sgen_valuations.log 2>&1; echo EXIT:$?
```

Stages: V0 provenance (`nfinit(g)`, deg 25, signature (1,12),
fieldDisc/index 1101824 = 2^12·269 asserted; 269 ∉ S_K);
V1 `idealprimedec` over S_fin in S_fin order, assert |S_K| = 32,
emit full dec list (pins dec order for all later consumers);
V2 valuation-parity matrix V (32 × 45, dec order × a0..a44),
RESULT line
`RESULT c13_valuations rankV=<r> kerVdim=<45−r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1`.
Expected rankV=32, kerVdim=13, permBlock=1, unitValsZero=1 —
which also discharges C13 S-unit identification. Any deviation:
record ker V basis verbatim, re-derive candidate count, do
not proceed to Slot GS on the expected-space script.

Slot GS (cap 600s) runs only if Slot V is as expected, per
C13 sheet §2 G0–G5 verbatim (u0 three-property verification,
membership, sign, 31-prime Legendre sweep, G5 negative
control at C7/t8 first if cheap). Success line shape and
claim assembly: C13 sheet §4, finiteness hypothesis in the
same sentence as any δ_class ≤ 8 quote.

Immediately behind it, in order: (a) C19 exact-sheet design
(mirror C13, numbers redone — |S_K|, dyadic rank, dec order
all field-specific); (b) Slot V analogues for t16, t15, t10
(nf-only, cap 300s each, serialised) as the s ≥ 2 gate and
S-unit identification; (c) finiteness-threshold literature
check for t9/C13/t10; (d) Route B c ≥ 2 literature check
(C13 sheet §3.2) — c = 1 recorded as useless, not half a shave.

## 5. Acceptance for any δ_class claim

Log self-describes; provenance asserts before computation;
claim states δ_class^hi against B, δ_unit^hi = 0 with its φ
RESULT cited, route (rank-bound only, σ untouched, B1/B2a
provisional), shave size/mechanism, and — for any GS-derived
number — **conditional on 2-tower finiteness (unproved)** in
the same sentence. STATUS/OBLIGATIONS and this queue's row
updated in the swarm that lands the RESULT; supersede in
place, no v4 stacked beside v3.

Fallback unchanged: if δ_class lands nowhere, GRH-conditional
H2 labelled as such, per-field labels shrink only as fields
close, Jason decision points (longer certify, GRH-conditional
submission vs waiting, Hecke/KASH) explicitly his.

## Friction footer

- Trouble: δ_unit^hi = 0 everywhere makes "δ_class ≤ B" look
  like one uniform last step, but shave-needed ranges 1–7
  and the dyadic candidate cap (s ≤ 1 from computed units,
  if units inject dyadically) silently kills GS at every
  field except C13/C19 unless ker V is unexpectedly large;
  B-order staffing would burn slots on t9/t12 (B = 2, shave
  6–7, GS-dead) first; every GS number invites being quoted
  without its finiteness hypothesis once it sits in a table.
- Rule: order by shave needed, degree tie-break; Slot V
  (dec + V + dyadic rank + S-unit identification) gates every
  s ≥ 2 field before any GS slot is staffed; finiteness
  hypothesis travels in the same sentence as any GS bound;
  quotient certify stays Jason-gated with t9 diagnostic first,
  no cap grows by queue pressure.
- Expected effect: C13 Slot V/GS and the C19 mirror are the
  only staffed shave-1 attacks; t16/t15/t10 get one cheap
  nf-only diagnostic each that either opens s ≥ 2 or kills
  GS there in writing; t11/t14/t18/t9/t12 stop consuming
  δ_class slots their arithmetic cannot pay for.
