# swarm103 — orbit_cond2 integration: C13 + t15 enlarged-Γ cond2

Date: 2026-12-21. Scope ONLY this file. Light only: no git/Lean/heavy/
GHA run by author. Verified by reading `drafts/orbit_cond2.py` (and
`orbit_coords.py` header, `cond2_vacuity_screen.md`,
`swarm96_cond2_t15_t18_gates.md`, bridge header/generator greps) and
one light run: `python3 drafts/orbit_cond2.py`, ~4.5s, EXIT:0,
RESULT line quoted §1. H2 OPEN; `delta_paid=0`, `closes=0`.

## 0. Headline

**Enlarged-Γ cond2 is vacuous at both C13 and t15, relative to the
exported σ / computed (fake) Selmer kernel, tag
`im_eq_pi2Gamma_enlarged`, q not computed, no halving owed for
cond2 at either slice — if the enlarged Γ is accepted as the Γ in
Stoll's theorem (S1c restatement, §3) and the orbit coordinates get
an independent verifier + Lean row (§4–§5).** For t15 this retires
the cond2 halving fork (subset diag EXIT:4 at N=6200 ceiling,
prod cap/N-ceiling Jason decisions — all moot *for cond2*). For
C13 it is a second, independent route beside the already-landed
`q_computed` row (verifier PASS on record); it deletes nothing
already landed and must not replace that row until §4–§5 land.
It closes no curve/leaf/Branch/H2: GRH ambient at both slices,
C13 `[269]` debt, Coleman true-Ann, S1a/S1c identification, and
Lean wiring all stand (§2).

## 1. What was verified (exact)

Run output (EXIT:0):

```
t=13 branch=B kerDim=2 span_enlarged=2 basis=['D0','D5'] rank_sigma=2
  kerSigmaDim=0 cond1_enlarged=1 |pi2_enlarged|=4 |im_sigma|=4
  pi2_eq_im_sigma=1 cond2_vacuous=1 q_computed=0 extra_old_Gamma_D0=2
  mutations_rejected=4 isoUsed=0 certifyResult=0 GRH=1
  omittedModelBadPrimes=[269] export_sha256=b7140d9146ae…
t=15 branch=A kerDim=5 span_enlarged=5 basis=['D0','D3','D6','D9','D15']
  rank_sigma=5 kerSigmaDim=0 cond1_enlarged=1 |pi2_enlarged|=32
  |im_sigma|=32 pi2_eq_im_sigma=1 cond2_vacuous=1 q_computed=0
  extra_old_Gamma_D0=30 mutations_rejected=10 isoUsed=0
  certifyResult=0 GRH=1 omittedModelBadPrimes=[]
  export_sha256=ab73496125d1…
RESULT orbit_cond2 C13_ker=2 C13_span=2 C13_basis=D0,D5 t15_ker=5
  t15_span=5 t15_basis=D0,D3,D6,D9,D15 cond1_enlarged=1,1
  cond2_vacuous_enlarged=1,1 tag=im_eq_pi2Gamma_enlarged
  q_computed=0 halving_needed=0 extra_old=2,30
  mutations_rejected=14 isoUsed=0,0 certifyResult=0,0 GRH=1,1
  c13_omitted269_debt=1 t15_omitted_none=1
  stage1_not_true_ann=1 delta_paid=0 closes=0
```

Coordinates (unique, ambiguity dim 0 asserted): C13 `D0=[1,1]`
(export `d0Coords`, calibration), `D5=[1,0]`, `D23=[1,1]`,
`D25=[0,1]`. t15 `D3=[0,1,1,1,0]`, `D6=[1,0,0,0,0]`,
`D9=[0,0,0,1,1]`, `D15=[0,0,1,0,0]`, `D27=[0,0,0,1,0]`,
`D29=[0,1,1,1,1]`, `D30=[1,1,0,0,0]` (D0 from export).

Code-verified chain, per slice, from the sha256-pinned Selmer
export (asserted in-script): exact `Phi_d | v^2 - f_t` over Z for
every orbit family (A: `d|2t-1,v=1`; B: `d|2t-3,v=2y+1`;
C: `d|2t,3|d,v=2y^(d/3)+1`); δ(D_d) coordinates via dyadic local
square-class log + exported pairing matrix P (no CAS/nfhilbert);
D0 calibration `δ(D0)=-z` reproduces `d0Coords`/`sigmaD0`;
relations `sum_A coords = sum_B coords = d0Coords`;
`sigmaMatrix == P * kernelBasis`; `ker(Aamb) ⊆ ker(P)` (pairing
vector well-defined); `kerDim == kerDimUpper`, `isoUsed=0`,
`certifyResult=0` pinned by assert. Then π₂(Γ_enlarged) and
im(σ) are enumerated as explicit sets (4 / 32 elements) and
asserted equal. Logic: cond2 is
`q(i(X)+Γ) ∩ im(σ) ⊆ π₂(Γ)`; generator coords spanning all of
F₂^kerDim gives π₂(Γ)=im(σ) as sets, so the inclusion holds for
every q-set Y, computed or not. This generalises
`cond2_vacuity_screen.md` §1 (Γ=⟨D0⟩, only C7 vacuous) to any Γ.
Cond1 enlarged also holds, but trivially: `kerSigmaDim=0` at
both slices, so cond1 was already automatic before enlargement —
enlargement buys cond2, not cond1, here.

## 2. What this does / does not close

Closes (finite layer, labels §3 riding every claim):

- **t15 cond2 obligation** in its halving form: the 30 elements
  of `im(σ) ∖ {0,σ(D0)}` no longer need exclusion from a computed
  Y. No diag rerun, no N>6200, no prod wrapper/cap decision is
  owed *for cond2*. (swarm96 §4.1 fork: moot for cond2; do not
  spend the slot, do not quote EXIT:4 as cond2 evidence either
  way.) S1b (qSet ⊇ q(i(X)+Γ)) becomes not-applicable at t15,
  as at C7/t4, *provided* Γ_enlarged is the Γ wired in S1c.
- **C13 cond2, second route**: vacuity beside landed
  `q_computed` (N=170/180, verifier ok=1, bridge row `cond2_c13`).
  Value is redundancy / S1b-free alternative, not new closure.
  Keep the landed row primary until §4–§5 land; then main
  decides which row S1c consumes (enlarged route drops S1b,
  keeps GRH + `[269]`).

Does not close:

- **No curve/leaf/Branch/H2.** `closes=0` in the RESULT is exact.
- **Rank equality / δ_class.** Span-full is in the *computed*
  kernel. If the true Selmer group exceeds it (GRH ambient,
  `certifyResult=0` both; δ_class owed, rank needs ≤slack,
  σ-identification needs =0), span-fullness does not by itself
  give rank=s, Sha[2]=0, or 2-saturation of Γ_enlarged. Those
  conclusions are exactly as GRH-conditional as the export.
- **Coleman true-Ann.** Stage-1 / not true-Ann. Logs of the
  enlarged generators and true-Ann assembly are still owed
  (α₀-unit/c_e Newton gate, never j0). F₂ span-full does not
  exhibit an annihilator row; expected Ann dim g−s (C13: 12−2,
  t15: 14−5) is a dimension expectation, not a certificate.
- **q / halving data.** q is not computed; no Y, no depth, no
  constancy partition exists for this route. Do not fabricate a
  q-export or run `stoll_q_verifier.py` on it — that verifier
  checks q-exports and cannot verify vacuity.
- **Other slices.** Nothing here transfers to t16/t17 (iso-gated)
  or t18 (diag EXIT:4) cond2; each needs its own enlarged-Γ
  screen (orbit span vs kerDim) before any halving slot is
  priced — that screen is the generalisable output, cf. friction
  footer.

## 3. Exact remaining gates (labels whole)

1. **GRH ambient, both slices.** `certifyResult=0`, `isoUsed=0`,
   `kerDim=kerDimUpper` (C13 s=2, t15 s=5). Every quotable
   sentence carries GRH-conditional; δ_class removal is the
   existing R2/R4/R6 lane, unchanged by this note, R4/cap
   decisions still Jason's. No bare "cond2=1" / "t15 cond2 PASS"
   without `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1`.
2. **C13 `[269]` completeness debt stands.**
   `omittedModelBadPrimes=[269]`; Selmer default-mode verifier
   PASS (0 err/4 warn) with ceilings, `--canonical` FAIL is the
   known debt, do not gate on it. If `[269]` discharge finds
   dim Sel=3, kerDim/σ/span all reopen and this vacuity verdict
   is void until recomputed. t15: `omittedModelBadPrimes=[]`,
   no such debt; t15 v3 export+verifier PASS already on record
   (swarm96 §1) — but that verifier does not cover orbit coords.
3. **S1c restatement: Γ := Γ_enlarged.** Stoll cond1/cond2 are
   stated for a known subgroup Γ ⊆ J(Q) (mw_generators §5:
   "enlarge Γ with any classes found"); repo wiring currently
   pins Γ=⟨D0⟩ (`lean_cond2_wiring_plan.md` S1c). Accepting this
   route requires S1c/obligations text to name the enlarged
   generators, their rationality (u=Φ_d, v explicit, identity
   exact — in-script), δ-formula/sign convention, and
   saturation status (2-saturation only via span-full +
   Selmer identification, i.e. GRH-labelled; 3-saturation not
   claimed, matters for Coleman log primitivity, not cond2).
   **Basis-only definition recommended:** Γ_enlarged :=
   ⟨D0,D5⟩ (C13), ⟨D0,D3,D6,D9,D15⟩ (t15). Basis φ(d) ≤ 8 < g
   (12 / 14), so no Mumford reduction is owed; defining Γ by
   *all* orbit divisors imports D23/D25 (φ=22/20>g=12) and
   D27/D29 (φ=18/28>g=14) reduction debt for zero gain — the
   basis subset already spans, π₂ equality already follows.
   Non-basis coords stay as relation/calibration checks only.
4. **S1a identification unchanged.** σ = localisation,
   pairing-matrix provenance, kernel-basis identification with
   Sel⁽²⁾: labelled obligations outside the finite layer, as
   for every existing bridge row. Orbit coords inherit them.
5. **Independent verifier (§4) and Lean row (§5)** — neither
   exists yet. Until both land, status is "producer script
   EXIT:0, self-checked", quotable only as such.

## 4. Verifier gate (owed, priced light)

`orbit_cond2.py` is producer + internal asserts + 14 mutation
controls (drop/zero each basis generator must break span-full
and π₂=im σ — all rejected). That is not an independent
verifier: it imports `orbit_coords.py` for the local log,
pairing solve, and family enumeration, so a bug there is
common-mode. Owed, mirroring the stoll_q verifier pattern:

- Export artefact first: `orbit_cond2` JSON per slice (basis
  generator list with d/family/φ/coords, all-orbit coords,
  span/π₂/im-σ enumerations or their hashes, Selmer export
  sha256, labels GRH/`[269]`/isoUsed/certifyResult,
  tag=`im_eq_pi2Gamma_enlarged`, `q_computed=0`). Producer
  asserts alone are not a foldable artefact.
- Independent verifier: recompute from the pinned Selmer export
  without importing `orbit_coords` (own cyclotomic, identity
  check, local log or an algebraically independent δ-coordinate
  route, own F₂ solve), check D0 calibration, A/B relations,
  coord uniqueness, span-full, π₂=im σ enumeration, label pins.
  Acceptance: `RESULT orbit_cond2_verifier t=… ok=1` + EXIT:0,
  self-test PASS, mutations §6 all EXIT≠0 with binding labels.
- Price: 1 light coding slot + minutes-scale runs (producer is
  4.5s for both slices); no CAS, no cap decision, no Jason gate.

## 5. Lean bridge shape (owed, generator-only)

Existing bridge (`h2_stoll_cond2_bridge.lean`, generated by
`gen_cond2_bridge.py`, 11 curves incl. t4 vacuity row) has
π₂(Γ)={0,σ(D0)} baked into every row shape; enlarged rows
cannot reuse it. Generator extension, no hand-edit:

- New spec kind: tag `im_eq_pi2Gamma_enlarged`, no q export,
  refuse-to-emit if a qSet/Y is supplied (S1b must stay n/a);
  pin Selmer sha256 (C13 `b7140d91…`, t15 `ab734961…`),
  basis coords, GRH=true both, C13 `[269]` gate text, t15
  omitted=[]; generator re-derives span/π₂/im-σ in Python and
  simulates every emitted theorem before emitting (existing
  A1–A6 pattern), `--check` byte-identical regeneration.
- Data per curve: `sigmaCols` (localDim×s; C13 27×2, t15 31×5),
  `gammaCoordsEnlarged` (basis list), `pi2GammaEnlarged`
  enumeration (4 / 32 vectors), `imSigma` enumeration.
- Theorems per curve (names illustrative, main/generator
  decides): shape guards; `cond1_<t>_enlarged`
  (ker σ ⊆ span Γ_enlarged — here ker σ=0, keep the general
  statement so the row shape survives a kerSigmaDim change);
  `span_gamma_enlarged_eq_univ`; headline
  `cond2_<t>_im_eq_pi2Gamma_enlarged : imSigma = pi2GammaEnlarged`
  (set equality as sorted/nodup list equality, `decide +kernel`,
  never `native_decide`, Init.Prelude only, no wholesale Mathlib
  import — existing bridge discipline). 32×31-bit enumeration
  at t15 is small; no OOM-shape risk expected (judgement, cf.
  phi-t10 precedent — if the check balloons, split per-row,
  do not retry same shape).
- Header gates: add C13-enlarged and t15 rows with ceilings
  verbatim (GRH, `[269]` C13 only, Stage-1 not true-Ann,
  verifier log cited, S1a/S1c labelled, S1b n/a); C13 header
  must state both cond2 routes and which is primary.
- Price: 1 light generator-coding slot; serialized Lean check
  + axioms gate main-agent only (precedent ~34s for bridge
  gate folds; t15 enumeration larger, still judgement-minutes).
  No GHA/heavy slot, no cap decision.

## 6. Mutation tests needed (beyond the 14 in-script)

In-script already: drop each basis generator, zero each basis
coord vector (C13 4, t15 10) — span and π₂=im σ must break.
Verifier/generator must additionally reject (EXIT≠0 / refuse,
each labelled binding vs non-binding, never bare counts):

1. Flip one bit in one basis coord (rejection by recomputation;
   note span may stay full — binding is to coords, not span).
2. Swap two d labels / coord vectors (D5↔D23 at C13 is the
   trap: coords differ, relation checks must catch).
3. Flip one σMatrix / pairing-matrix entry; flip `sigmaD0`.
4. Perturb Φ_d or v (identity `Phi_d | v^2-f_t` must fail).
5. Break relation A or B sum; break D0 calibration.
6. Wrong Selmer sha256; label flips: certifyResult 0→1,
   isoUsed 0→1, C13 omitted [269]→[], t15 []→[269],
   GRH true→false, tag →`q_computed` with no Y.
7. Substitute old π₂(⟨D0⟩) (2 elements) for π₂_enlarged;
   drop/duplicate one π₂ or im-σ enumeration element.
8. Basis replaced by non-spanning subset of same size;
   kerDim s±1 in spec vs export.

## 7. Priced next steps (in order)

1. **Fold this verdict into queue/status sheets** (main, light):
   t15 cond2 halving fork retired-for-cond2, C13 second route;
   supersede swarm96 §4.1 t15 fork and vacuity-screen headline
   ("only C7") with dated lines. No slot spent on t15 halving.
2. **Export + independent verifier** (§4): 1 light slot,
   minutes runtime, mutations §6. Gate for any quotable PASS.
3. **Generator extension + bridge rows** (§5): 1 light slot +
   serialized Lean/axioms (main only). Gate for finite-Lean row.
4. **S1c restatement** Γ_enlarged basis-only (§3.3): desk/light,
   obligations text; gate for wiring either row into assembly.
5. **Coleman logs of basis generators** (C13: D5 new; t15:
   D3/D6/D9/D15 new): separate Sage/CAS slot, price unrecorded
   here — do not invent; needed for true-Ann, not for cond2.
   3-saturation/primitivity status must ride the log export.
6. **Unchanged expensive lanes**: δ_class/GRH removal and C13
   `[269]` discharge (R4/caps = Jason decisions, frozen caps);
   enlarged-Γ screen for t16/t17/t18 before pricing their
   cond2 halving (light, same script shape — orbit span vs
   kerDim, iso labels whole for t16/t17).

RESULT swarm103_orbit_cond2_integration C13_cond2_vacuous_enlarged=1 t15_cond2_vacuous_enlarged=1 tag=im_eq_pi2Gamma_enlarged q_computed=0 halving_needed_C13_t15=0 basis_C13=D0,D5 basis_t15=D0,D3,D6,D9,D15 GRH=1,1 c13_omitted269_debt=1 verifier_owed=1 lean_row_owed=1 s1c_restatement_owed=1 coleman_true_ann_owed=1 delta_paid=0 closes=0 EXIT:0

Friction footer: cond2 was staffed as halving at t15 (and priced
as a Jason fork after EXIT:4 at N=6200) because Γ was quoted as
⟨D0⟩ from rational points only, and the vacuity screen was run
once, for that Γ, then treated as a permanent curve property.
Orbit divisors enlarge Γ to full span at C13/t15 and cond2 is
vacuous there. Smallest fixing rule: vacuity is a property of
(curve, Γ), not of the curve — before pricing any cond2 halving
slot, recompute known span including orbit divisors and rerun
π₂(Γ)=?im(σ) for the enlarged Γ; halving is owed only where
span is not full or ker σ ⊄ span. Measure: next cond2 queue
sheet quotes enlarged span/kerDim per curve, and no halving
slot is priced for a full-span curve.
