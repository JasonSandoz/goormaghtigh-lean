# cond1/cond2 immunity to δ_class — scoping

Date: 2026-12-20 (H2 swarm66 5/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Paper scoping sheet only — it
authorises no run, no cap change, and no label change.
If a newer RESULT line contradicts a row here, the RESULT
line wins and this sheet is superseded in place, not stacked.

Sources: `drafts/delta_class_alternatives_after_routeA.md`
§2 R3 (immunity unpriced, scope before staffing — this sheet),
`drafts/grh_c13_c19_next.md` §2 (C13 immunity made concrete,
unproved), `drafts/theory_fields_b1_design.md` §1/§3.5
(B1-strong vs immunity), `drafts/bruin_stoll_fake_selmer.md`
§0/§5 (repo Sel_fake ⊆ Sel_true, ker ψ ⊆ Cl_S(K)[2]),
`drafts/stoll_bypass_design.md` §3–§4 (cond1/cond2 shapes),
`drafts/cond2_rows_landed_v10.md` (per-curve cond2 state),
`drafts/t9_cond1_repair_design.md` (t9 cond1=0),
OBLIGATIONS δ budgets (δ_unit^hi = 0, B = honest slack).

## 0. Headline

- **Immunity is a real weakening of δ = 0, and is not
  implied by δ_class ≤ B.** δ = 0 ⇒ immunity ⇒ nothing
  about the rank bound; δ_class ≤ B (rank-bound close,
  provisional on B1/B2a) ⇒ nothing about σ. The three
  statements are pairwise non-substitutable in claim
  sentences; every quote names which one it holds.
- **No immunity argument is on record at any curve.** The
  exact statement (§2) is a statement about σ-images of
  hypothetical missing Selmer directions. §4 lists the
  only candidate mechanisms found in repo sources; each
  has a cheap pre-registered kill test, and none should
  be staffed per-curve before its kill test runs at C13.
- **t9 is immunity-impossible, not immunity-owed.** Its
  computed cond1 already fails (kerSigmaDim = 1 at s = 4);
  missing directions only enlarge ker σ_true / im σ_true,
  so no δ outcome repairs t9's σ route. t9 needs the
  cond1=0 repair route (Γ enlargement / other prime /
  Coleman), never an immunity slot.
- **t15–t18 immunity is premature**: cond2 has not landed
  there (t15 EXIT:4, t16/t17 iso-gated, t18 owed), so Y —
  half the immunity statement — does not yet exist.
  Scope now, staff only after their cond2 prod rows.
- **C7/t5/t6/t8 need no immunity** (unconditional /
  certify-backed, δ = 0 in effect). Immunity consumers
  are exactly the six GRH-labelled cond2 prod rows:
  C13, C19, t10, t11, t12, t14.

## 1. Setup — what the missing directions are

Per curve, with S and the exported local-condition rows M
fixed exactly as in the landed export (any change to S or
M restates the problem; see C13 [269] note in §5):

- `Sel_c = ker M` inside the computed ambient (S-unit span
  plus principal S-prime generators), dim `s = kerDim`.
  Computed cond1: `ker σ_c ⊆ ⟨d0⟩`; in fact every landed
  row has **kerSigmaDim = 0** and σ(d0) ≠ 0, i.e. σ_c is
  injective. Computed cond2: `Y ∩ im σ_c ⊆ {0, σ(d0)}`,
  with **|Y| = 4**, `Y = {0, σ(d0), v, v+σ(d0)}`, at every
  landed prod row (cond2_rows_landed_v10 §1; q-exports).
- `Sel_true` = true 2-Selmer group, `σ_true` its 2-adic
  σ-map (same local identification, target
  `K_2*/K_2*²` in pairing coordinates, dim 2t+1),
  `Y` unchanged (Y is 2-adic halving data for Γ = ⟨D0⟩;
  it does not depend on the ambient).
- Injection direction (B1/B2a, owed as labelled theory,
  not proved by any export): `Sel_c ↪ Sel_true` and
  σ_true restricts to σ_c. This direction is load-bearing
  for everything below: immunity is meaningless if the
  computed kernel is not a subspace of the true one.
  (Omitted local rows, e.g. C13's [269], enlarge Sel_c —
  the safe direction for cond1/cond2, but they change
  which Sel_c the statement is about; quote S/M with it.)
- Missing directions: `Q := Sel_true / Sel_c`,
  `q := dim Q`. Repo accounting (fake-selmer §0/§5):
  `Q ≅ ker ψ ⊆ Cl_S(K)[2]`, so with δ_unit^hi = 0 already
  landed everywhere (φ rank = t), **`q ≤ δ_class`**,
  with equality only if every missing class direction
  also passes all local conditions. δ_class itself is
  unbounded at all eleven GRH curves; GS bounds on it
  (d_GS ≈ 8–10) are conditional on unproved 2-tower
  finiteness and bound q only through that hypothesis.
- Iso rows (C19 isoUsed=1; t16/t17 isoUsed=2) are
  unresolved computed directions: until discharged, an
  immunity statement at those curves must either carry
  the iso validity as a named hypothesis or treat the
  iso directions as part of the unknown W below. Quoting
  bare kerDim there fakes the statement, same trap as
  kerDim vs kerDimUpper in the rank bound.

## 2. The exact statement needed

**Immunity(curve)** is the conjunction, given computed
cond1/cond2 as landed and the injection direction above:

- **(I1) cond1-immunity:** `ker σ_true ⊆ ⟨d0⟩`.
  Since ker σ_c = 0 and σ(d0) ≠ 0 at every consumer
  curve, this is equivalent to: **σ_true is injective**,
  i.e. no missing direction w ∈ Sel_true ∖ Sel_c has
  σ(w) ∈ im σ_c with the correcting computed element
  forced to 0 — cleanly: no w ∉ Sel_c with σ(w) = 0
  after quotienting, i.e. `σ|_Q` composed with
  `F2^{2t+1} → F2^{2t+1}/im σ_c` has trivial kernel
  **and** the lift condition holds (a w with
  σ(w) = σ(c), c ∈ Sel_c, c ≠ 0, gives w+c ∈ ker σ_true
  ∉ ⟨d0⟩ unless w+c ∈ ⟨d0⟩, impossible since σ(d0) ≠ 0
  and w ∉ Sel_c). So (I1) ⟺ the induced map
  `Q → F2^{2t+1}/im σ_c` is injective.
- **(I2) cond2-immunity:** `Y ∩ im σ_true ⊆ {0, σ(d0)}`.
  Equivalent: for every missing direction w,
  `σ(w) mod im σ_c ∉ {v, v+σ(d0)} mod im σ_c` — the two
  forbidden cosets. (σ(w) ∈ im σ_c is allowed by (I2)
  alone; (I1) is what forbids it for w ∉ Sel_c.)

(I1) and (I2) are independent: an injective σ_true can
still hit a forbidden coset (I2 fails, I1 holds), and
σ_true can avoid Y while having kernel (I1 fails,
I2 holds). Both are needed; neither is a corollary of
the other, of δ_class ≤ B, or of q ≤ B for any B ≥ 1.
Note q = 0 (ker ψ = 0) ⇒ immunity, and δ_class = 0 ⇒
q = 0, but immunity allows q > 0: that gap is the whole
value of the route, and also why it cannot be proved by
dimension counting alone.

**Non-tautology requirement.** (I1)/(I2) quantify over
hypothetical w. A discharge must derive them from inputs
that do not restate them: local-condition structure of
Q (§4a), reciprocity constraints on local profiles (§4b),
pairing constraints (§4c), or explicit representatives
(§4d). A Lean field that merely carries (I1)/(I2) as a
hypothesis makes the σ leaf conditional on immunity —
legitimate as a labelled field (B1 design §3.5 shape),
but it must be named `SigmaImmunity`-style, never
recorded as a B1 discharge, and the GRH label is replaced
by an immunity label, not removed, until proved.

**What immunity buys, exactly:** de-conditioning of that
curve's cond1/cond2 σ consumption (Stoll bypass step)
without δ_class = 0 and without tower finiteness.
**What it does not buy:** rank-bound close (needs
δ_class ≤ B separately), B1 for φ/rank consumers,
Coleman true-annihilator assembly (Stage-1 ceiling on
t10/t11/t12/t14/C13/C19 prod rows stands), S1a/S1b/S1c,
bridge wiring, or any neighbour curve. Claim sentence
shape: "cond1/cond2 at <curve> de-conditioned via proved
immunity (I1)+(I2); δ_class still unbounded, rank bound
still GRH-conditional, Stage-1 ceiling stands" — all
clauses, same sentence.

## 3. Why the obvious shortcuts do not work

- **Slack absorption.** q ≤ δ_class ≤ B bounds the number
  of missing directions, not their σ-images. One missing
  direction (q = 1 ≤ B everywhere) already breaks (I1)
  or (I2) if its σ-image is wrong. Killed as a route;
  do not re-propose.
- **Heuristic dimension count.** The forbidden set is 2
  cosets in a quotient of dim 2t+1−s (18–33 at consumer
  curves), so a *random* W would very likely be immune.
  But W is not random: σ(w) ∈ Im δ_2 (the 2-adic Selmer
  condition), Y ⊆ Im δ_2, and im σ_c ⊆ Im δ_2, so the
  effective quotient is `Im δ_2 / im σ_c`, whose dim is
  **not on record** and could be small. First measurement
  owed before any heuristic quote: dim Im δ_2 per curve
  from the v=2 rows of M (orthogonal complement), light
  linear algebra on existing exports. If
  dim Im δ_2 = s + 1, the forbidden cosets are a large
  fraction of the effective quotient and the heuristic
  inverts. No probability quote until that number exists.
- **GS / tower bounds.** Even conditional on finiteness,
  d_GS bounds δ_class, hence q, not σ(Q). Same kill as
  slack. GS numbers must never appear in an immunity
  claim sentence except to say they do not apply.
- **Neighbour analogy.** Y, im σ_c, and Q are per-field;
  immunity at C13 implies nothing at C19. Labels shrink
  field-by-field (standing rule).

## 4. Candidate mechanisms, ranked, with kill tests

Cost unit: one swarm slot ≈ one agent paper/light-CAS
session. Heavy CAS is not needed by any candidate below
except §4d; Lean transcription is separate and main-held.

### 4a. Prove q = 0 (ker ψ = 0) via local-obstruction injectivity

Strictly weaker than δ_class = 0: class directions that
fail some local condition are allowed. Statement: the
obstruction map `Cl_S(K)[2] → ⊕_{v∈S} (local condition
quotients)` is injective. Problem: the domain is exactly
what is unknown — injectivity of a map out of an
uncomputed group needs a bound on the domain or a
duality argument (Poitou–Tate identifies the dual of
ker ψ with a computable local/global quotient; if that
dual computes to 0 from exported data, q = 0 follows).
This is the most promising shape because PT duality is
precisely the tool that turns "no missing Selmer
directions" into finite linear algebra — but whether
the dual side is computable from current exports
(S-unit span + local rows, δ_unit = 0) or secretly needs
Cl_S data is **the** scoping question. Kill test (1 slot,
paper): write the PT exact sequence for this S, identify
each term as exported / derivable / unknown; if any term
needs Cl_S(K)[2] generators, 4a is dead as stated and
collapses to 4d. Payoff if alive: q = 0 at every curve
where the finite check passes — family argument, per-curve
instantiation is F2 linear algebra on existing exports.

### 4b. Reciprocity allowed-profile space

A missing direction w has local profiles
`w_v ∈ Im δ_v` (v ∈ S), norm-square, and Hilbert-symbol
reciprocity against every computed S-unit (δ_unit = 0
says computed units span U_S/U_S², so these are all the
unit constraints). The set P of abstract profiles
satisfying all of these is finite F2 linear algebra from
exported local data. If the projection of P to the
2-component satisfies (I1)/(I2) shapes (injective mod
im σ_c on the quotient P/P_c, avoiding forbidden
cosets), immunity follows without computing Q.
Risk, stated plainly: by PT duality P may just *be*
Sel_true in profile coordinates, in which case dim P =
s + q and the test is circular — the computation would
show dim P > s with forbidden projections, which is the
pre-registered kill reading, not a near-miss. Kill test
(1–2 slots, light CAS at C13 only, s = 2 smallest):
construct P from C13 exports; readings: dim P = 2 and
projection clean ⇒ route alive, price family rollout;
dim P > 2 or forbidden coset hit ⇒ 4b dead, recorded,
no per-curve retries. Prerequisite measurement from §3
(dim Im δ_2) comes free inside this construction.
Note 4a and 4b are likely the same duality seen from two
sides; the C13 prototype should be designed to kill or
confirm both in one construction, not staffed twice.

### 4c. Cassels–Tate / pairing constraints on Q

CT pairing on Sel_true restricts which extensions
Sel_c ⊂ Sel_true are possible (isotropic/lagrangian
conditions relative to Sha[2]). If σ(w) for w ∈ Q is
linked to CT pairings against computed classes (via
local Tate duality at 2), (I1)/(I2) might follow from
pairing nondegeneracy on the computed side. No repo
sheet develops this; literature-first (1 slot): exact
statement needed, whether Sha[2] input is required
(if yes: dead — that is class-group information again),
and whether the pairing sees σ at all. Expected outcome
is a cited kill or a precise lemma statement; do not
staff computation before the lemma exists on paper.
Magma-free constraint applies (no licence; CT machinery
in available systems is part of the literature check).

### 4d. Explicit Cl_S(K)[2] representatives (ambient completion)

Bruin–Stoll §6 algorithm: add ideal representatives for
Cl_S(K)[2] to the ambient, recompute ker M and Σ on the
completed ambient; cond1/cond2 then check directly.
This is not immunity-by-argument, it is δ_class computed
rather than bounded — and computed class group is
trivial at every consumer curve, so representatives exist
only under the same GRH assumption being discharged.
Circular unless representatives are certified, which is
the certify wall (Jason-gated caps, expiries stand).
Recorded here so it is not re-proposed as an immunity
route: 4d = certify in different clothes.

### 4e. Enlarge Γ (not immunity)

Finding extra MW generators enlarges Γ, changes Y and
relaxes cond1 (ker σ ⊆ Γ-image). That is the Coleman /
generator-search route and the t9 repair shape; it
changes the statement rather than proving immunity for
Γ = ⟨D0⟩. Out of scope here; do not merge budgets.

## 5. Per-curve readiness and cost

| curve | s | iso | B | cond1/cond2 state | immunity status | marginal cost if §4a/4b alive |
|---|---|---|---|---|---|---|
| C13 | 2 | 0 | 8 | cond2 prod, \|Y\|=4, verifier PASS; [269] omission debt | **prototype curve** (smallest s, Y known, Slot V landed) | prototype itself (§4b kill test) |
| t10 | 2 | 0 | 5 | cond2 prod v7, \|Y\|=4, Stage-1 | ready consumer | finite check on exports, light |
| t11 | 4 | 0 | 4 | cond2 prod v7, \|Y\|=4, Stage-1 | ready consumer | finite check, light |
| t14 | 6 | 0 | 5 | cond2 prod retry1, \|Y\|=4, Stage-1 | ready consumer | finite check, light |
| C19 | 6 | 1 | 9 | cond2 prod, \|Y\|=4, kerDimUpper=7 | consumer + iso hypothesis owed (§1) | finite check + iso discharge |
| t12 | 7 | 0 | 2 | cond2 prod v7, \|Y\|=4, Stage-1 | ready consumer; note B=2 makes rank route GS-dead, immunity relatively more valuable here | finite check, light |
| t15 | 5 | 0 | 7 | cond1=1, cond2 EXIT:4 not landed | premature — no Y | after cond2 prod |
| t16 | 3 | 2 | 8 | cond1=1, cond2 iso-gated | premature — no Y, iso owed | after cond2 + iso |
| t17 | 5 | 2 | 7 | cond1=1, cond2 iso-gated | premature — no Y, iso owed | after cond2 + iso |
| t18 | 11 | 0 | 4 | cond1=1, cond2 owed | premature — no Y | after cond2 prod |
| t9 | 4 | 0 | 2 | **cond1=0**, kerSigmaDim=1 | **impossible** (§0) | — |
| C7/t5/t6/t8 | — | — | — | unconditional / certify-backed | not needed | — |

C13 [269] note: the omitted model-bad prime means Sel_c
as exported is cut by fewer rows than the canonical S
would give. For immunity this is the safe direction
(more computed directions already checked), but the
statement proved would be about the exported S/M; if
[269] is later restored, Sel_c shrinks and immunity must
be re-stated (Q grows by the directions the restored row
would have killed — those directions have known σ-images,
so re-check is finite, but it is owed, not automatic).

Relative value: immunity payoff is highest where the
rank-bound route is deadest (t12 B=2, t11/t18 B=4) and
where cond2 already landed; but mechanism development
is cheapest at C13/t10 (s=2). Develop at C13, consume
in B-ascending order among ready consumers if alive.

## 6. Recommended sequence (decision-grade, kill-first)

1. **Paper (1 slot, parallel-safe):** §4a PT-sequence
   audit — every term classified exported/derivable/
   unknown. Unknown term needing Cl_S data kills 4a/4b
   on paper before any CAS.
2. **Light CAS prototype at C13 (1–2 slots, cap
   pre-registered, main-held heavy slot not required):**
   dim Im δ_2 measurement + allowed-profile space P
   (§4b), readings pre-registered as in §4b. This is
   the single experiment that prices the whole route.
3. **Literature (1 slot, parallel with 1–2):** §4c CT
   lemma existence check; cited kill is a deliverable.
4. **Only if 1–2 alive:** family statement written once,
   per-curve finite checks in §5 order, Lean labelled
   field per B1 design §3.5, STATUS/OBLIGATIONS updated
   same swarm, claim sentences per §2 shape.
5. **If 1–3 all kill:** immunity joins certify/GS as a
   priced-but-dead route; σ de-conditioning then needs
   δ_class = 0 (Jason-gated certify) or the GRH-conditional
   ship decision — recorded as such so immunity is not
   re-scoped every swarm. Total cost to that decision:
   ~3–4 slots, no heavy CAS, no Jason decision needed
   to start.

Acceptance for any immunity claim: curve + S/M version +
(I1)/(I2) both named, mechanism (§4a/4b/4c) and its
finite-check RESULT cited, iso/[269]/Stage-1 ceilings in
the same sentence, δ_class status stated as still
unbounded unless separately landed, no rank-bound or
neighbour-curve implication.

## Friction footer

- Trouble: "immunity" has been carried in every δ sheet
  as an unpriced escape hatch ("δ = 0 or immunity"),
  inviting it to be read as available slack; the C13
  concrete form (grh_c13_c19_next §2) shows it is a
  statement about hypothetical directions with no
  argument on record, t9's cond1=0 makes immunity
  impossible there rather than owed, and t15–t18 have
  no Y yet so half the statement does not exist. The
  heuristic "forbidden cosets are rare" also silently
  uses the wrong quotient (full F2^{2t+1}/im σ_c instead
  of Im δ_2/im σ_c, dim unrecorded).
- Rule: immunity quotes name curve, (I1) and (I2)
  separately, mechanism, and S/M version, with δ_class
  status and Stage-1/iso/[269] ceilings in the same
  sentence; no probability/heuristic quote before
  dim Im δ_2 is measured; no per-curve immunity staffing
  before the C13 kill test (§6.1–6.2) returns alive;
  t9 never appears in an immunity queue.
- Expected effect: immunity becomes a priced route with
  a ~3–4 slot kill-or-confirm decision instead of a
  permanent rhetorical alternative to δ_class = 0, and
  no slot is spent proving immunity at curves where it
  is impossible (t9) or not yet statable (t15–t18).
- Guessed: that §4a/§4b are the same PT duality from two
  sides (prototype designed to test both), dim Im δ_2
  being extractable from exported v=2 rows without new
  CAS stage, and slot costs. Not guessed: (I1)/(I2)
  equivalence, t9 impossibility, per-curve s/iso/B/Y
  state, and the slack/GS kills — all read from cited
  sheets/exports.
