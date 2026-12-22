# Swarm121 C19 iso — audit, exact next discharge step, gap-1 dependencies

Date: 2026-12-22. Audit only; no Lean/GHA/git/CAS; this file only write.
Sources: `swarm116_c19_iso_pricing.md`, `swarm116_c19_iso_step0.md`,
`swarm118_c19_next.md`, `swarm119_c19_crack102_construction.md`,
`iso_row_replacement_plan.md`, `generic_selmer_verifier.py` (grep this lane).
Ceilings whole: span 5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7
(arithmetic field), GRH=1, delta_paid=0, closes=0. H2 OPEN.

## Verdict

Iso is **half-discharged on paper, not discharged**: Step 0 verified, so
the quotable interval is already s∈{5,6}, not {5,6,7}. What remains owed
is exactly one of two independent events — (A) one certified true v=2
local row (span 17/18→18/18), or (B) the gap-1 closing generator
(c5+c6=1) plus a main rule amendment. Neither waits on the other; do not
serialise them. No standalone Route A slot (t17 `genuine_routeA_closed`,
0/63 exact-accept, controls 7/7 — bundle C19's 92 candidates as Route B
baseline instead).

## Audit of record

- State: kerDim=6 computed, isoUsed=1 (ALGEBRAIC-B2a, v=2, norm test set
  {-1,2,5} rank 3/3), kerDimUpper=7, v=2 true-row span 17/18, all other
  places span-full on certified rows, known-generator span 5/6 in computed
  kernel, cond2 landed via `q_computed` row (GRH=1, isoUsed=1) — must not
  be displaced by any iso slot. Never bare kerDim=6.
- Step 0 DONE/VERIFIED (`swarm116_c19_iso_step0.md`, EXIT:0): from pinned
  `c19_selmer_export.json` sha256 `af8a7938…c3286`, rank(full M)=46,
  rank(M minus iso row `loc2_18`)=46, kerDimNoIsoRows=6 recomputed, iso
  row = XOR of 19 named non-iso rows, kernel unchanged. Hence s≤6,
  s∈{5,6} (lower bound = known span 5, quoted not recomputed there).
  Does NOT discharge iso: missing true row could still cut s to 5.
- Gap in the chain (checked this lane): verifier still only range-checks
  `kerDim ≤ kerDimNoIsoRows ≤ kerDimUpper`
  (`generic_selmer_verifier.py` ll.984–988); Step 0's suggested
  recomputation + sensitive-site mutations (flip iso col 0 → rank 47;
  delete `norm_sign` → rank 45; 33/52 flips and 37/51 deletions are
  vacuous) are **not landed**. Until they are, s≤6 rests on one audit
  note, not on the verifier gate every re-export passes through.
- Candidate pool (fast3, v=2): m3 uncertifiedIndependent=81, m4 =11
  (total 92), accepted 9+3=12 (= positive controls), m5/m6 skipped
  (Hensel cap 8^m). Quad families saturated (accepted 1+1+0+0+0); widening
  Amax not staffed. Exactly 1 independent true row owed (vs 2 at t17).
- No C19 exact-cert code exists (grep this lane: no `exactSquareCert` in
  `drafts/c19*`); it lives only in t16/t17 v4 exporters. That port is the
  real prep cost; t17 has paid it, C19 has not.

## Exact next discharge step (in order; each gates its successor)

1. **Land Step-0 recomputation in verifier** (1 light slot, main, no Jason
   ask): recompute rank of M minus iso-labelled rows from
   `localMatrix`/`localWitnesses`, require
   `ambientDim − rank == kerDimNoIsoRows`, mutations at sensitive sites
   only (flip iso row at first column with nonzero kernelBasis row;
   delete first essential non-iso row), each required to change the
   recomputed value. Acceptance: verifier PASS on pinned JSON + both
   mutations detected. This makes s∈{5,6} gate-enforced and is a
   precondition for route (B) below counting as discharge.
2. **Prep port** (1–2 light slots, no CAS): port `exactSquareCert` from
   t17 v4 (component-field square test, prec40, error-contained), 12
   accepted v=2 divpoly rows as permanent positive controls (all must
   exact-accept), per-test reason logging, fail-closed acceptance,
   verifier m5/6-at-v=2 exact-only branch, pins updated same edit,
   toy/self-test/parse preflight. C19 re-derivation, not search-replace:
   ambient 52, witnesses 44, places 7, sigma 39×6, d0Coords
   `[1,0,1,0,0,0]`, testLabels/testCoeffs drift check vs sha
   `af8a7938…c3286`.
3. **One GHA heavy slot, exact cap 400 — Jason/main decision owed**
   (standing defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` do not name
   it; do not dispatch without explicit yes). Pool order load-bearing,
   stop at v=2 span 18/18: baseline 92 m3/m4 uncertifiedIndependent + 12
   controls = 104 exact tests, then m5 (972 tried) before m6 (2916),
   exact-cert only at m5/m6, no bounds widening, no m>6. Caps frozen:
   toy120 / exporter1800 / verifier300 / inner2400 / timeout60, ref
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT in slot.log
   required, wrong-ref = vacuous. Cap120 fallback truncates inside m5,
   proves nothing — not recommended, never quote as exhaustion.
   - Discharged iff all: RESULT+EXIT:0 correct ref, isoUsed=0,
     kerDimUpper=kerDim=6, v=2 span 18/18 certified,
     exactCertAccepted≥1, exactTests≤400 with cap token, controls 12/12,
     verifier PASS 0 errors no ALGEBRAIC-B2a warning, fresh JSON+sha256,
     sigma/testCoeffs/d0Coords drift explicitly reported. kerDim≠6 or
     moved coords voids cond2/orbit pins — stop, re-spec dated.
   - Kill (pre-registered): cap400 exhausted (capHit=0, controls 12/12),
     0 accepts ⇒ m≤6 divpoly at current bounds lacks the missing row;
     accept isoUsed=1 quoting s∈{5,6}, enlarged route becomes
     generator-only, no widening/m>6/second tranche without fresh
     Jason/main decision. capHit=1 proves nothing. Controls <12/12 or
     exactErrors>0 = incomplete, one fix-confirm rerun max.

## Dependencies on gap 1 (span 5/6, c5+c6=1)

- **Independent, parallel**: iso slot and generator hunt neither block nor
  feed each other computationally. Gap-1 lanes (crack73 rerun per
  swarm118; deg17 pilot blocked on crack102 construction per swarm119)
  proceed regardless of iso state; iso prep (steps 1–2) proceeds
  regardless of gap-1 hits. Only step 3 needs a Jason cap decision.
- **Substitution**: if closing generator lands first (exact (u,v,coords),
  c5+c6=1) AND step 1 above is landed, span 6 with s≤6 ⇒ s=6 exact, iso
  moot for enlarged vacuity/saturation — generator *is* the discharge,
  step 3 never bought. Requires main design decision amending the
  enlarged-emit refusal rule (currently isoUsed≠0 refuses) to accept
  `kerDimNoIsoRows=kerDim (verifier-recomputed) + span-full`; flag
  Jason-visible, do not silently generalise. Without step 1 landed, this
  substitution rests on an audit note — land step 1 first, it is cheap.
- **Converse**: if iso discharges first (s=6 exact), gap 1 becomes a
  well-posed hunt in a known 6-dim kernel (closing generator provably
  exists in computed kernel iff span is to reach 6/6 — actually existence
  in true Selmer still needs the generator itself; s=6 + span 5 means
  exactly one dimension of true Selmer is ungenerated). Saturation A/B
  and Coleman fusion unblock only when BOTH span 6/6 and iso discharged
  (either route); enlarged-Γ emit likewise blocked by whichever of the
  two is missing. C (saturation index) stays UNKNOWN/R5 either way.
- **Futility risk priced**: if Route B exhausts with no closing generator,
  s∈{5,6} unresolved; s=5 would make gap-1 search futile (span already
  full in true Selmer) but no artefact may assert that. Route C (prove
  iso beta ∈ Im δ₂) unstaffable: codim-1 quotient 2-dim symplectic, 3
  isotropic lines, norm constraints don't distinguish; parity/CT doesn't
  decide on current pins. This asymmetry is the argument for buying step 3
  in parallel rather than waiting on gap 1: it is the only priced
  s-decider, and a negative result caps gap-1 spend expectations.
- Discharge by either route closes no leaf; GRH/delta labels unchanged;
  landed `q_computed` cond2 row retired only by successor spec.

## Jason decisions owed

- Exact cap400 dispatch (step 3): explicit yes/no, one line, no bundling.
- Enlarged-emit rule amendment (route B substitution): main design
  decision, Jason-visible.
- Not Jason asks: step 1 verifier landing, step 2 prep port, quoting
  s∈{5,6}. Any second tranche / cap>400 / widening / m>6 / prec>40:
  fresh ask each. R6 deferred, R3 held, saturation/fusion spend 0 until
  closing gen + iso discharge.

RESULT swarm121_c19_iso state=isoUsed1_kerDimUpper7_arithmetic_s_in_5_6_step0_verified span=5/6_gap1_c5c6eq1 v2span=17/18_owed1row verifier_recompute=not_landed_range_check_only_ll984_988 exactSquareCert_c19=absent_port_owed next=step1_verifier_land_light_then_step2_prep_port_1to2light_then_step3_GHA_exactcap400_JASON_DECISION pool=92_uncertifiedIndependent_plus12controls_m5_972_m6_2916 gap1_dependency=parallel_independent_closing_gen_plus_step1_substitutes_for_iso_both_needed_for_saturation_fusion_enlarged_emit routeA_standalone=do_not_buy grh=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

## Friction footer

- Slowed by: three ceilings for one slice (kerDimUpper=7 arithmetic,
  kerDimNoIsoRows=6 audit-verified, s∈{5,6} quotable) with the verifier
  still enforcing only the weakest; had to grep verifier + c19 drafts to
  confirm Step-0 landing and exact-cert port both still owed, since
  pricing/step0 notes predate any landing and don't self-update.
- Guessed: nothing numeric; cap400 arrival/cost extrapolations quoted
  from pricing (t17 rates), not re-derived. Gap-1 lane state quoted from
  swarm118/119, sibling swarm121 gap1 lane not read (disjoint scope).
- Rule that would help: every audit note that specifies a verifier/code
  landing gets a one-line "landed: <commit/file>" amendment appended by
  the landing lane; measure: next iso audit needs zero greps to state
  what is gate-enforced vs note-asserted.
