# Route A death — consequences for the δ_class parity queue

Date: 2026-12-20 (H2 swarm65 1/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Source adjudication:
`drafts/gs_sign_adjudication.md`; queue arithmetic:
`drafts/delta_class_queue_v3.md` §1; Route B status:
`drafts/route_b_literature.md`; finiteness status:
`drafts/finiteness_threshold_lit.md`. Planning sheet only —
it authorises no run; every slot named below is main-held,
serialised, caps pre-registered, Jason-gated where stated.

**Correction to the brief that commissioned this sheet:**
the brief paraphrased the adjudication as "shave = 0 forced
at t odd." The adjudication is stronger: **Route A shave
s = 0 is forced at every t, both parities, both branches**
(adjudication §2.1–2.2). Parity changes the *mechanism* of
the contradiction, not the outcome. There is no even-t
Route A queue to protect. Any sheet, brief, or mirror that
keeps an even-t u0-line slot alive on parity grounds is
superseded by this sheet + the adjudication.

## 1. Why s = 0 at both parities (one paragraph, for quoters)

Route A candidate α needed (i) (α) a square ideal,
(ii) α > 0 at the unique real place, (iii) coord_{P2}(α) =
u0, the nonzero unramified dyadic class, (iv) Legendre −1
at some odd 𝔭 ∈ S_K, certifying (★) [𝔭] ∉ 2Cl. Pairing α
against −1 (Hilbert product formula; odd places tame +1 by
(i), P2 symbol +1 since −1 is a unit and u0 pairs trivially
with units) forces α > 0 at every t. Pairing α against
a_t = x^t/2 — which generates P2 exactly, since
N(a_t) = (−1)^t·2, and has sign(a_t) = (−1)^t since the
real root r < 0 — forces the real Hilbert symbol
(α, a_t)_ℝ = −1, i.e. α < 0 **and** a_t < 0. At t odd
(a_t < 0) this demands α < 0, contradicting α > 0. At
t even (a_t > 0) the required real symbol −1 cannot occur
at all. Either way (i) + (iii-nontrivial) has **no solution
α ∈ K×, computed or not**: P2 principal is the whole
input, and every finite-unramified quadratic in this family
is a local square at P2 (coord = 0) with α > 0. Corollaries
that bind all downstream sheets: G2 membership (u0 ∈ span)
is predetermined unsolvable everywhere; a script outcome of
"solvable" or "sign < 0" at **any** t is a defect signal
(coord/gram/unit-identification/sign-ladder), routed as
defect-stop, never banked as a narrow-class datum — the
narrow label is vacuous here anyway, since r1 = 1 gives
Cl⁺ = Cl (adjudication §3). Sign condition (ii) was correct
for ordinary (★); the u0 line was the wrong line. (★)
itself is **not** disproved: a true coord-0 α could still
certify it, but exhibiting one is class-group information
of exactly the kind δ_class measures (§4 below).

## 2. Per-curve parity queue impact

B = honest slack (δ_class^hi ≤ B closes the rank-bound
route, given δ_unit^hi = 0 already landed at every
GRH-conditional field). d_GS and shave-needed are
queue-v3 §1 arithmetic; **every d_GS / shave figure in this
table is conditional on unproved 2-tower finiteness, and
must not be quoted without that hypothesis in the same
sentence.** "c-alone" is derived here: with s = 0 forced,
Route B alone pays iff c ≥ B + 1 + t − (B+1)²/4 (so that
d = B+1 fails d² < 4(d + t − c)), i.e. Minkowski rank
λ ≥ c in the sense of `route_b_literature.md` §2 — again
conditional on unproved 2-tower finiteness in the same
sentence as any such bound.

| field | t | parity | status before | Route A now | B | d_GS (cond. finiteness) | shave needed | c-alone (λ ≥) |
|---|---|---|---|---|---|---|---|---|
| t5 | 5 | odd | certified, δ = 0 | moot — no δ queue | — | — | — | — |
| t6 | 6 | even | certified (bnfcertify=1), δ = 0 | moot — no δ queue | — | — | — | — |
| C7 (= t7) | 7 | odd | certified control, δ = 0 | shave outcome theorem-predetermined; retry3 u0 ∉ span is consistency, not evidence | — | — | — | — |
| t8 | 8 | even | certified (bnfcertify=1), δ = 0 | moot — no δ queue; even-t "escape" never existed | — | — | — | — |
| t9 | 9 | odd | GRH-cond.; GS already dead (shave 6, clgp=[2] accounting flag) | s = 0 a priori; nothing staffed to kill | 2 | 8 | 6 | 10 |
| t10 | 10 | even | GRH-cond.; GS only via large ker V | s = 0 a priori; (2,2) combo dead | 5 | 8 | 3 | 7 |
| t11 | 11 | odd | GRH-cond.; GS effectively dead | s = 0 a priori; (3,3) combo dead | 4 | 8 | 4 | 10 |
| t12 | 12 | even | GRH-cond.; GS dead (shave 7) | s = 0 a priori; nothing staffed to kill | 2 | 9 | 7 | 13 |
| C13 (= t13) | 13 | odd | GRH-cond.; **shave-1 head of queue, Slot GS staffed** | **Slot GS killed as a δ slot** — predetermined shave = 0; optional calibration rerun only (§5) | 8 | 9 | 1 | 2 |
| t14 | 14 | even | GRH-cond.; GS effectively dead | s = 0 a priori; (3,3) combo dead | 5 | 9 | 4 | 8 |
| t15 | 15 | odd | GRH-cond.; (0,2) GS design | (0,2) dead; Route A half of t15 GS design killed in writing | 7 | 9 | 2 | 7 |
| t16 | 16 | even | GRH-cond.; (1,1) combo was the even-t hope | **(1,1) dead** — s = 0 at t even too; c = 1 alone pays nowhere | 8 | 10 | 2 | 5 |
| t17 | 17 | odd | GRH-cond.; GS behind t10 | s = 0 a priori; (2,2) combo dead | 7 | 10 | 3 | 9 |
| t18 | 18 | even | GRH-cond.; GS dead (shave 6) | s = 0 a priori; nothing staffed to kill | 4 | 10 | 6 | 16 |
| C19 | 19 | odd | GRH-cond.; **shave-1, GS mirror queued behind C13** | **GS mirror killed as a δ slot**; do not inherit the u0 design by mirror | 9 | 10 | 1 | 4 |

Reading of the table, parity-first:

- **Odd t (t5, C7, t9, t11, C13, t15, t17, C19):** the
  sign contradiction (α > 0 from −1, α < 0 from a_t) is
  the mechanism the redesign §6 half-caught. Staffed
  losses: C13 Slot GS and the C19 mirror (the only two
  shave-1 slots), t15 (0,2). t9/t11/t17 were already
  GS-dead or combo-only; their rows change label, not
  staffing.
- **Even t (t6, t8, t10, t12, t14, t16, t18):** no
  viability survives. The a_t pairing excludes (i)+(iii)
  outright because a_t > 0 cannot supply the required
  real symbol −1; sign (ii) at t even is a defect assert,
  not a gate. Staffed loss: t16 (1,1), which was the sole
  even-t combo that paid. t10/t14 combos die on paper;
  t12/t18 were already dead; t6/t8 are certified and were
  never δ queue.
- **Certified fields (t5, t6, C7, t8):** untouched as
  results (δ = 0 by certify, not by shaving). What
  changes is control semantics: no control at either
  parity can validate a shave-positive path that cannot
  occur; C7/t8 controls validate pipeline mechanics
  (coord/gram/reciprocity calibration) only, and a
  shave-positive outcome there is a defect, full stop.
- **Queue order by shave-needed is moot for Route A** and
  must be re-derived for whatever replaces it (§4). In
  particular B-order or shave-order staffing that puts
  C13/C19 first *as GS slots* is dead; C13 remains first
  only for the surviving routes below.

## 3. Even-t viability, stated exactly

There is none for Route A as designed (u0 line, computed
units or any α). The three even-t hopes and their fates:

1. "Sign is automatic at t even, so the gate opens" —
   true that (ii) is automatic given (i)+(iii); irrelevant,
   because (i)+(iii) is empty at t even for the a_t reason
   above. Automatic sign ≠ existent candidate.
2. "t16 (1,1) / t10,t14 combos" — dead: every combo with
   s ≥ 1 is dead at every field; c = 1 pays nowhere alone,
   and c-alone thresholds are λ ≥ 5 (t16) to λ ≥ 16 (t18),
   conditional on unproved 2-tower finiteness in the same
   sentence as any bound so derived.
3. "Extra ker V vectors at even t" — the only surviving
   shape, and it is parity-blind: extra ker V vectors
   cannot pay via coord = u0 (adjudication §2 covers all
   α), only via coord = 0, α > 0 (automatic), Legendre −1
   somewhere — an explicit unramified quadratic from
   computed ambient data, i.e. Route A′ in §4. Under
   expected ker V = unit span + dyadic injection that set
   is {1}; nothing about t even makes ker V larger.

## 4. What δ_class routes remain

In order of what can actually be staffed:

1. **Slot V per field (still owed, purpose unchanged).**
   S-unit identification for the δ_unit = 0 summation, dec
   order / V / dyadic rank pinned. Its ker V contingency
   is re-registered as the coord-0 sweep
   {α ∈ ker V : coord(α) = 0, α nontrivial} + Legendre
   sweep (Route A′), **not** the u0 coset. Expected
   outcome {1} = nothing pays; a nontrivial hit would be
   a genuine (★) certificate (shave 1) and simultaneously
   a computed Cl[2]-dual datum forcing δ accounting
   re-derivation before any quote. Legendre positive
   control (known non-square unit) is the G4 guard if this
   sweep is ever staffed.
2. **Certify, Jason-gated (δ_class = 0 outright).**
   Quotient `bnfcertify(bnf,1)=1` ⇒ δ_class = 0, the only
   outcome that also feeds the σ route. Standing state
   (queue v3 §3): C13 quotient/full expired at caps
   (3600 s), t9–t12 full and t9 quotient expired at 900 s;
   t10 quotient unattempted but cliff-adverse; no cap
   extension, longer runs, or Hecke/KASH install without
   Jason's machine-commitment decision. This sheet queues
   no certify run.
3. **Route B only as a λ-certificate hunt, C13 only.**
   `route_b_literature.md` killed Route B as a correction
   term: c ≥ 2 at C13 ⟺ λ ≥ 2 / 2-dim universal-norm
   subspace, a field-specific tower property heuristics
   say is usually absent; no cited theorem gives c ≥ 1
   from signature/μ/dyadic data. Staff only if someone
   produces a λ ≥ 2 certificate (kill criteria there §5);
   do not re-staff as literature lookup. At every other
   field c-alone needs λ ≥ 4 (C19) to λ ≥ 16 (t18) —
   recorded dead for queue purposes, conditional on
   unproved 2-tower finiteness in the same sentence as any
   δ_class bound a λ certificate would yield. Finite-layer
   snapshots can kill Route B (t_n ≤ 1 ⇒ c ≤ 1 at C13
   scale) but never prove it.
4. **Immunity (σ route, not a δ_class bound).** Slack
   absorption never closes σ/Stoll; that still needs
   δ = 0 total or a per-field cond1/cond2 immunity proof.
   Route A death neither helps nor hurts immunity, except
   that a coord-0 α symbol vector (Route A′ by-product)
   is a φ_α-on-S-classes datum a future immunity argument
   could consume.
5. **Calibration rerun (optional, not a δ slot).**
   Adjudication §5(b): the redesigned GS script legs 1–4
   (fresh coords, gram equality, reciprocity sign table,
   coord(−3) = w0) still pin dyadic conventions other
   consumers (Selmer local rows at v = 2) rely on, ~32 s
   expected at C13, outcome pre-registered forced
   (G2 unsolvable, shave = 0). Scored as defect-audit: a
   solvable outcome localises a real coord/gram defect
   with material consequences for the v = 2 rows.
6. **New method / Jason decisions.** Anything beyond the
   above is a new-method proposal or a Jason decision
   point (longer certify, GRH-conditional submission vs
   waiting, Hecke/KASH). Killed routes stay killed:
   Minkowski/analytic/genus bounds, S-tower GS,
   2-part-only Chebotarev enumeration, subfield/norm
   tricks, Magma (no licence), finiteness-threshold
   literature as a closer (unconditional threshold ~23 vs
   root discriminants ≥ 63.48 — finiteness alone closes
   nothing in any case, since d_GS > B at every field,
   conditional on unproved 2-tower finiteness in the same
   sentence as that comparison).

Net queue after this sheet: Slot V runs (S-unit purpose,
coord-0 contingency) and the C13 λ-certificate question
are the only δ_class-adjacent work staffable without a
Jason decision; everything else is certify/immunity/new
method. No slot is spent rediscovering shave = 0.

## 5. Ceilings (bind every quote downstream of this sheet)

- **GS numbers are conditional on unproved 2-tower
  finiteness; never quote a GS δ_class bound without that
  hypothesis in the same sentence.** GS trades GRH for a
  named hypothesis; it does not remove the GRH label.
  Route A death does not change this — it removes the
  shave that would have made the conditional bound pay.
- δ_unit^hi = 0 landed; the rank-bound close at each
  GRH-conditional field is exactly δ_class^hi ≤ B, zero
  headroom beyond B, and PROVISIONAL until
  computed-ambient injection (bridge B1/B2a) is proved.
- σ/Stoll route untouched by any δ_class ≤ B close:
  needs δ = 0 total or cond1/cond2 immunity. A shave,
  had it existed, would not have de-conditioned any
  cond2 prod row; its absence de-conditions nothing
  either.
- Labels shrink field-by-field, never by analogy; parity
  is not an analogy axis anymore — both parities are
  s = 0, for different stated reasons (§1–2).
- "Solvable", "sign < 0", or shave ≥ 1 from any u0-line
  script at any t = defect-stop (coord/gram/unit/sign
  defect hunt, v = 2 rows implicated), never a narrow
  datum, never a near-miss. Narrow language is deleted
  from exec/queue semantics in the next status pass
  (Cl⁺ = Cl at r1 = 1).
- t9 accounting flag stands: computed clgp = [2], so any
  t9 δ_class quote needs re-derivation; t9 σ repair
  (cond1 = 0) is owed regardless and is not δ work.
- Nothing committed/pushed/submitted without Jason
  approval; no certify cap grows by queue pressure.

## Friction footer

- Trouble: the commissioning brief itself paraphrased the
  adjudication as "shave = 0 forced at t odd," preserving
  an even-t escape (t16 (1,1), t10/t14 combos) that the
  adjudication §2.1–2.2 explicitly closed; briefs that
  compress a verdict to its parity-special case re-staff
  dead slots at the other parity. Underneath: three queue
  sheets ordered fields by shave-needed for a shave that
  reciprocity forbids at every field, because nobody
  paired the candidate against −1 and a_t on paper before
  staffing binary-test slots.
- Rule: briefs and mirrors quote an adjudication's
  strongest stated form, with parity/mechanism split
  preserved ("s = 0 all t; odd = sign contradiction, even
  = a_t > 0 impossibility"); before staffing any
  binary-test slot, pair the candidate object against
  every explicit global element with known local symbols
  (−1, uniformizer generators, S-prime generators) and
  relabel corollary gates as defect-asserts; queue order
  is re-derived in the same swarm that kills its ordering
  quantity, not left standing for the next sheet to
  inherit.
- Expected effect: C13/C19 GS slots and t15/t16 Route A
  designs are killed in writing at both parities, no
  even-t slot is staffed on a paraphrase, Slot V keeps
  its S-unit purpose with the coord-0 contingency
  correctly pre-registered, δ effort redirects to the
  C13 λ-certificate question and Jason-gated
  certify/immunity decisions, and any future
  solvable/sign-negative outcome is routed as a
  coord/gram defect instead of banked as progress.
