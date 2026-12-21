# Mechanism 4a audit — q = 0 via Poitou–Tate dual computability

Date: 2026-12-20 (H2 swarm67 1/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Paper audit of
`drafts/immunity_scoping.md` §4a (and its §4b shadow),
per its §6.1 kill-first sequence. Light F2 rank reads of
two existing JSON exports only (below); no new computation
authorised. If a newer RESULT line contradicts a number
here, the RESULT line wins.

Sources: `drafts/immunity_scoping.md` §1–§6 (statement,
consumers, kill-test design), `drafts/wall1_fake_selmer_
reconstruction.md` §3–§4 (exact sequence (3.1), ψ, (4.2),
C19 ψ = 0 brief claim), `drafts/bruin_stoll_fake_selmer.md`
§0/§5 (Sel_c ⊆ Sel_true direction, ker ψ ⊆ Cl_S(K)[2]),
`drafts/stoll_bypass_design.md` §1/§3 (σ vs condition rows
are dual data), `drafts/theory_fields_b1_design.md` §1
(B1 strengths), `drafts/lts_selmer_cert_bridge.md` §2
(all matrices square), exports `drafts/c13_selmer_
export.json`, `drafts/c19_selmer_export.json` (fields
quoted in §3).

## 0. Verdict

**4a is dead as stated, and the reason is stronger than
"dual side secretly needs Cl_S data."** Under exactly the
assumptions the immunity statement itself needs
(immunity_scoping §1: injection Sel_c ↪ Sel_true with
σ_true restricting to σ_c, δ_unit^hi = 0, exported S/M
fixed, B2a identification of rows with local conditions),
Poitou–Tate / reciprocity plus the square-matrix dimension
identity already in every export force

    ψ = 0,   q = dim ker ψ = dim Cl_S(K)[2] = δ_class

(computed Cl_S[2] is trivial at every consumer curve, so
δ_class is the full true dim). I.e. **every** missing
class direction lifts to a true Selmer direction whose
local profile already occurs among computed directions;
in particular σ(w) ∈ im σ_c for every missing w, so if
q > 0 then (I1) fails (w − c ∈ ker σ_true ∖ ⟨d0⟩ for the
computed c with the same profile). Hence, modulo those
same labelled identifications,

    immunity (I1)+(I2)  ⟺  q = 0  ⟺  δ_class = 0.

There is no weakening to collect: 4a's "strictly weaker
than δ_class = 0" (scoping §4a) is false in this setup,
and no finite check on exported data can prove q = 0
without proving δ_class = 0. The dual side *is*
computable — it is already exported as `leftKernelBasis`
— and computing it is precisely what kills the route:
its dimension is s, it is spanned by computed profiles,
and ψ^∨ vanishes on it by reciprocity.

Two caveats travel with the verdict, both pre-existing
debts, not new ones created here:

- The argument is conditional on B1/B2a identifications
  (betaSpan_v = Im δ_v, rows = annihilator of the local
  condition, H^1(Q_v, J[2])/L_v ≅ (Im δ_v)^∨ via local
  Tate duality + principal polarisation, Sel_c ↪ Sel_true).
  If those fail, 4a is still dead as stated — the dual
  object is then not the PT dual of ker ψ at all — and
  the immunity statement itself must be restated before
  any mechanism is staffed. Either branch kills 4a; the
  branches differ only in what else they kill.
- C13's omitted prime [269] and iso rows (C19, t16, t17)
  break the reciprocity/profile step at exactly the
  omitted/defective place (§4). At those curves the
  conclusion is about the exported S/M only, with the
  [269]/iso debt named, same discipline as scoping §5.

Corollary for §4b (same duality, other side — scoping
§4b already suspects this): the allowed-profile space P
is the left kernel, dim P = s **automatically**, and its
2-projection is im σ_c under the identification. The
pre-registered §4b reading "dim P = s and projection
clean ⇒ route alive" is therefore inverted: that reading
is the generic outcome whether q = 0 or q = δ_class > 0,
and it distinguishes nothing. **Do not staff the §6.2
C13 profile prototype as designed**; §5 below replaces
it with the only check that still has content.

This also retro-explains the one data point on record:
the brief claim "C19 Poitou–Tate detector ψ = 0, recorded
as dead end" (wall1 §4; provenance still owed,
branchB_wall1 §1 — not in dead_end.md). On the argument
below ψ = 0 is not a C19 accident; it is the general
shape, and importing it with provenance would import a
theorem that closes 4a/4b everywhere, not a per-curve
obstruction computation.

## 1. Setup in PT coordinates

Per consumer curve (C13, C19, t10, t11, t12, t14; scoping
§5), S and M as exported. Notation:

- A0 := U_S ∩ ker N, computed ambient norm kernel.
  δ_unit^hi = 0 (landed, scoping §1) identifies the
  exported generator span with U_S/U_S², so A0 is known:
  dim A0 = ambientDim − rank(norm rows), and norm rows
  have full rank |S_fin| + 1 at C13/C19 (§3), i.e.
  N : U_S → Q(S,2) is surjective on the computed span,
  hence on U_S given δ_unit = 0.
- A := K(S,2) ∩ ker N ≅ H^1(G_S, J[2]) under B1/B2a
  (descent identification; the H^1 vs ker N_v discrepancy
  at v = 2 is part of B2a, see §4). Exact (wall1 (3.1)
  restricted to norm kernel; surjectivity of N on U_S
  makes the restriction exact on the right):

      0 → A0 → A → Cl_S(K)[2] → 0.                    (1.1)

  (Given α ∈ K(S,2), adjust by an S-unit with prescribed
  norm in Q(S,2) to land in ker N without changing the
  class in Cl_S[2]. So the norm-kernel defect that could
  have made q < δ_class is zero — this is the first
  place 4a's hoped-for weakening dies.)
- L_v := Im δ_v ⊆ H^1(Q_v, J[2]), v ∈ S_fin, the local
  Selmer condition; L_v is maximal isotropic for local
  Tate duality (dual abelian variety via principal
  polarisation), so (H^1_v/L_v)^∨ ≅ L_v.
- φ0 : A0 → ⊕_{v∈S_fin} H^1_v/L_v, localisation mod L_v.
  ker φ0 = Sel_c (this equality *is* B2a: exported rows
  are pairings against a betaSpan_v basis, and
  ker M = ker φ0 iff betaSpan_v = L_v and the pairing
  identifies the quotient dual as claimed).
- φ : A → ⊕ H^1_v/L_v likewise; ker φ = Sel_true.
- ψ : Cl_S(K)[2] → coker φ0 is the snake-lemma
  obstruction (wall1 §4 target
  ⊕ ker N_v/(Im δ_v + loc_v(A0)) is coker φ0 in
  ker-N coordinates). Q := Sel_true/Sel_c ≅ ker ψ,
  q = dim ker ψ. 4a asks: prove ψ injective by computing
  the dual side. Dualising, q = 0 ⟺ ψ injective ⟺
  ψ^∨ : (coker φ0)^∨ → Cl_S(K)[2]^∨ surjective. The
  codomain and the map are the unknown side; the audit
  question is whether PT identifies them with exported
  data. It identifies the domain — and that is enough
  to kill, via dimension.

## 2. The dual side, term by term

P := (coker φ0)^∨ = ker(⊕_v L_v → A0^∨), the map being
sum of local Tate pairings against localisations of
S-units (plus the ∞/sign component, carried in exports
by the norm_sign row). This is exactly scoping §4b's
abstract profile space: tuples (l_v ∈ L_v) satisfying
Hilbert reciprocity against every computed S-unit.
Classification of every term in the PT picture:

| term | status | evidence / debt |
|---|---|---|
| A0, dim A0, norm surjectivity | exported, given δ_unit = 0 | ambientDim, norm rows full rank (§3) |
| L_v dims (= betaSpanDims), witnesses | exported dims; equality betaSpan_v = L_v is B2a-labelled | betaSpanDims, localWitnesses, isotropyChecks; iso rows defect at C19/t16/t17 |
| φ0 as matrix | exported as M (norm rows + pairing rows vs betaSpan) | kernelCert.localMatrix, rowLabels |
| coker φ0, P = (coker φ0)^∨ | **already exported**: leftKernelBasis, dim = s (§3) | square matrix identity, §3 |
| profile map Sel_c → P, c ↦ (loc_v c) | defined iff loc_v(c) ∈ L_v ∀v, i.e. iff Sel_c ⊆ Sel_true (B1/B2a injection, scoping §1 assumption); injective given computed kerSigmaDim = 0 (loc_2 = σ injective) | cond1 rows landed; injection owed as labelled theory |
| A = H^1(G_S, J[2]), dim A = dim A0 + δ_class | **unknown**: representatives are Cl_S[2] lifts (mechanism 4d = certify) | δ_class unbounded at all consumers |
| Cl_S(K)[2], ψ, ψ^∨ codomain/map | **unknown**; PT gives coker ψ^∨ ≅ Q^∨ tautologically, no exported model | this is the term 4a needed to be computable; it is not |
| Sel_true, Q, σ(Q) | unknown; §3 shows σ(Q) ⊆ im σ_c under identifications | — |
| Sha^2_S / H^2(G_S, J[2]) defect term | unknown, dual to locally-trivial-at-S Selmer classes; not needed for the kill (dimension argument bypasses it) | do not staff |
| σ_c, im σ_c, Y, forbidden cosets | exported at cond2 prod rows | cond2_rows_landed_v10, scoping §1 |
| dim Im δ_2 | exported: betaSpanDims['2'] = g = t−1 (C13: 12) | scoping §3's owed measurement is already in the export; effective quotient Im δ_2/im σ_c has dim g − s (C13: 10), so the heuristic quotient is neither tiny nor usable — §3 shows profiles land in im σ_c regardless |

So the scoping §4a question — "whether the dual side is
computable from current exports or secretly needs Cl_S
data" — has a split answer: the dual *domain* P is
exported and computable; the dual *map* ψ^∨ and its
codomain need Cl_S data, and dimension counting shows
the map is zero on all of P anyway. There is no finite
surjectivity check to run: surjectivity onto an unknown
codomain by a map that vanishes on its whole (known)
domain holds iff the codomain is zero, i.e. δ_class = 0.

## 3. Dimension identity and ψ = 0

Measured on existing exports (F2 ranks, this audit):

- C13: ambientDim 45, localMatrix 45×45, rank 43,
  kerDim s = 2, norm rows 7 rank 7, local rows 38
  (= Σ betaSpanDims 12+8+5+5+3+5), leftKernelBasis
  45×2. A0 dim = 45 − 7 = 38 = Σ_v dim L_v.
- C19: ambientDim 52, localMatrix 52×52, rank 46,
  kerDim s = 6 (kerDimUpper 7, isoUsed = 1 — quote
  honest), norm rows 8 rank 8, local rows 44
  (= 18+2+6+4+5+5+4), leftKernelBasis 52×6.
  A0 dim = 52 − 8 = 44 = Σ_v dim L_v.

Square matrices are family-wide (lts_selmer_cert_bridge
§2: localRows = ambientDim; t12/t14 pipeline targets sum
the same way), and left-kernel dim = ker dim is already
a verifier sanity check (branchA_marginal_ker_fallback
§1b). In PT terms this identity is the Greenberg–Wiles
Euler characteristic for the self-dual local conditions
L_v: dim A0 = Σ_v dim L_v, φ0 is a square map
A0 → ⊕ H^1_v/L_v (both sides dim Σ dim L_v, using
dim H^1_v/L_v = dim L_v), hence

    dim P = dim coker φ0 = dim ker φ0 = s.            (3.1)

Now the profile map Sel_c → P (defined under the §1
injection assumption; ∞ component supplied by the sign
coordinate, since reciprocity against a ∈ U_S reads
Σ_{v∈S_fin} ⟨loc_v a, loc_v c⟩ = −⟨a_∞, c_∞⟩ with
outside-S terms vanishing: a, c unramified outside S,
unramified local classes pair trivially at odd v ∤ S,
and 2 ∈ S) is injective because its v = 2 component is
σ_c, injective at every consumer curve (kerSigmaDim = 0,
scoping §1). By (3.1) it is an isomorphism: **P is
exactly the set of computed profiles.** Every abstract
reciprocity-satisfying profile is loc(c) for a unique
c ∈ Sel_c. In particular the §4b space contains no
extra directions to test — dim P > s, the §4b kill
reading, cannot occur unless the square identity or
B2a fails, in which case it diagnoses export/B2a defect,
not immunity failure.

ψ^∨ vanishes on P: for p = loc(c), c ∈ Sel_c, and a
class direction with lift w ∈ A, ψ^∨(p) evaluated on
the class is Σ_{v∈S_fin} ⟨loc_v w, loc_v c⟩ (+ sign
term), which is 0 by global reciprocity applied to the
pair (w, c): sum over all places is 0, places outside
S_fin ∪ {∞} contribute 0 (both classes satisfy the
unramified local condition there — w by Selmer
definition, c because c ∈ U_S), and the ∞ term is the
sign component built into p. Hence ψ^∨ = 0, ψ = 0, and

    q = dim Cl_S(K)[2] = δ_class,                     (3.2)
    σ(w) = σ(c) for the computed c with loc(c) = loc(w)
    profile-wise; in particular σ(Q) ⊆ im σ_c.        (3.3)

(3.3): w ∈ Sel_true has profile loc(w) ∈ P (reciprocity
against A0), so loc(w) = loc(c) for some c ∈ Sel_c by
the isomorphism; a fortiori at v = 2. If q > 0 pick
w ∉ Sel_c; then w − c ∈ ker σ_true, w − c ∉ ⟨d0⟩
(σ(d0) ≠ 0 and w ∉ Sel_c), so (I1) fails. Contrapositive:
(I1) ⇒ q = 0 ⇒ δ_class = 0. The converse is scoping §2
(q = 0 ⇒ immunity). So immunity ⟺ δ_class = 0 under the
identifications, and (I2) is moot: (I1) already forces
the full strength. Note this does not contradict
scoping §2's "(I1) and (I2) are independent" as abstract
statements about hypothetical W; it says the actual W
arising from Cl_S[2] in this descent is never in the
(I1)-holds-but-q > 0 regime, because reciprocity pins
its profile to a computed one. The hypothetical-W
freedom scoping §2 prices is not available.

Sanity check against certified curves: C7/t6/t8,
δ_class = 0, q = 0, dim P = s — consistent, and the
argument gives no false positive there. Sanity check
against the C19 brief claim ψ = 0: consistent, and now
explained rather than imported.

## 4. Where the argument can break — and why each break
## still kills 4a as stated

1. **betaSpan_v ⊊ L_v or rows insufficient (B2a).**
   Exported rows test ⟨loc_v a, β⟩ = 0 for β ∈ betaSpan_v.
   In ker-N coordinates the annihilator of betaSpan_v is
   bigger than L_v by the radical/diagonal defect
   (C13: annihilator∩ker N_v has dim betaSpan + 1 at odd
   v, betaSpan + 2 at v = 2, from coordDims vs
   betaSpanDims). So ker M ⊆ Sel_true is not a finite
   check on M alone; it is the B1/B2a labelled debt.
   If it fails, Sel_c ⊄ Sel_true, the profile map is
   undefined, P = left kernel is not (coker φ0)^∨, and
   4a's dual is not identified — dead as stated, and
   immunity must be restated (scoping §1 already makes
   the injection load-bearing). No version of this break
   resurrects a q = 0 finite check weaker than δ = 0:
   repairing it means proving B2a, after which §3 applies.
2. **Omitted prime [269] at C13.** Reciprocity sum over
   exported S_fin misses the 269 term: w satisfies
   L_269, c ∈ U_{S_exp} is unramified at 269, pairing
   need not vanish. So (3.2) at C13 is a statement about
   exported S/M: q_exp = dim Cl_{S_exp}(K)[2] for the
   exported-S Selmer problem, with [269] restoration
   owed exactly as scoping §5 states. It does not give
   a C13-specific escape: restoring [269] enlarges S,
   the square identity and §3 reapply to the restored
   problem, and immunity for the restored problem is
   again δ_class(restored S) = 0.
3. **Iso rows (C19 isoUsed = 1; t16/t17 isoUsed = 2).**
   A defective row means betaSpan_2 ≠ L_2 as exported;
   profile map / Φ identification fails at v = 2.
   Same disposition as (1): 4a dead as stated there
   until iso discharge, after which §3 applies. Quote
   kerDimUpper, never bare kerDim, in any of this.
4. **δ_unit > 0.** Would break A0 identification and
   norm surjectivity (1.1). δ_unit^hi = 0 is landed
   (scoping §1); if that landing is ever retracted, this
   audit's verdict downgrades to "4a unproved and dual
   domain also unknown" — still not staffable.
5. **Enlarging S to kill Cl_S[2].** Adding primes shrinks
   Cl_S[2]; adding all primes below a Minkowski/GRH
   generation bound makes Cl_S[2] = 0 by construction.
   This is bnfcertify Phase 1 in Selmer clothes (prime
   scan wall, certify caps Jason-gated, expiries stand),
   ambient and matrix grow by the added primes, and it
   proves δ_class = 0 rather than circumventing it.
   Recorded so it is not re-proposed as 4a-with-bigger-S;
   cf. scoping §4d (4d = certify in different clothes —
   same verdict here).

## 5. Kill test, pre-registered (replaces scoping §6.1–6.2)

Already run, on existing exports, no CAS slot:

- **K1 (dimension identity).** localRows = ambientDim,
  norm rows full rank |S_fin| + 1, left-kernel dim =
  kerDim, Σ betaSpanDims = ambientDim − |S_fin| − 1.
  Reading at C13/C19: **pass** (§3 numbers). Family-wide
  square identity on record (lts bridge §2). If a future
  consumer export fails K1, that export has a row/ambient
  defect or B2a break — diagnose as export bug first
  (marginal fallback §1b already treats left-kernel
  mismatch as bug, not data); it does not reopen 4a
  unless the failure is proved to be genuine
  dim P > s with B2a intact, which would contradict
  Greenberg–Wiles and should be treated as an error
  until independently verified.
- **K2 (profile identification).** The only remaining
  content: verify loc_v(kernel basis) ∈ L_v, i.e.
  Sel_c ⊆ Sel_true on the computed kernel, per consumer
  curve. This is B1/B2a debt already owed for *any*
  consumption of cond1/cond2, not 4a-specific spend.
  Readings: pass ⇒ §3 applies, immunity = δ_class = 0,
  4a/4b closed. Fail ⇒ immunity statement restated
  before any mechanism work; 4a still closed as stated.
  Either reading closes 4a; K2 must not be budgeted as
  an immunity prototype.
- **No K3.** Constructing P (§4b prototype), projecting
  to v = 2, or checking forbidden cosets in P is
  pre-registered as **no-information**: P = computed
  profiles, projection = im σ_c, forbidden cosets
  avoided by computed cond2 — all already known, none
  bears on q. A slot spent there measures the left
  kernel the verifier already checks.

Acceptance for closing 4a/4b in STATUS/OBLIGATIONS
(main-held md update, not this file): cite this audit
§0/§3, K1 numbers, B2a/[269]/iso caveats in the same
sentence; immunity thereafter quoted only as
"immunity ⟺ δ_class = 0 modulo B1/B2a (4a/4b dead,
ψ = 0 by reciprocity + square identity)", never as an
available weakening. A Lean `SigmaImmunity`-style field
(scoping §2) remains legitimate as a labelled hypothesis
but must be documented as δ_class = 0 strength, not
weaker, so nobody prices it as cheaper than certify/GRH
discharge. Remaining σ de-conditioning routes are then
exactly: δ_class = 0 (Jason-gated certify / new class
bound at strength 0), GRH-conditional ship, or §4c
Cassels–Tate — which this audit does not kill, but note
CT pairing on Sel_true now faces q = δ_class missing
directions with computed profiles, so §4c's lemma must
be checked against (3.3) before staffing: any pairing
argument that only sees profiles sees Sel_c.

## Friction footer

- Trouble: scoping §4a/§4b priced PT duality as a possible
  finite check for q = 0 / immunity, with kill readings
  (dim P = s, clean projection) that turn out to be
  automatic consequences of the square-matrix identity
  every export already satisfies — the prototype would
  have "passed" at C13 regardless of δ_class, inviting
  a false alive reading and per-curve rollout spend.
  The C19 ψ = 0 dead-end was on record only as an
  unprovenanced brief claim, so its generality (ψ = 0
  is the reciprocity theorem, not a C19 accident) was
  invisible to the scoping sheet.
- Rule: before staffing any duality/profile mechanism,
  write the dimension identity first (rows vs ambient,
  left kernel vs ker) and check whether the proposed
  finite check is already implied by it; a kill test
  whose pass reading is forced by existing verifier
  sanity checks is no-information and must be replaced
  before spending a slot. Brief-claim dead ends with
  PT/reciprocity content get provenance or a paper
  derivation before the next scoping round, since they
  may be theorems that close whole mechanism families.
- Expected effect: 4a/4b closed for ~1 paper slot total
  instead of prototype + rollout; immunity stops being
  quoted as weaker than δ_class = 0; δ spend is aimed
  at strength-0 discharge or explicitly GRH-labelled
  ship, and §4c is checked against σ(Q) ⊆ im σ_c before
  any CT slot.
- Guessed: B2a identifications as labelled (betaSpan_v =
  L_v, quotient-dual iso, Sel_c ↪ Sel_true) — the verdict
  is conditional on them in the precise sense of §4,
  and each failure mode still kills 4a as stated.
  Not guessed: K1 numbers at C13/C19 (read from exports),
  square identity on record, norm-row full rank,
  dim P = s arithmetic, reciprocity vanishing on
  computed profiles given the identifications.
