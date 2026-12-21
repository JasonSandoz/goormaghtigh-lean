# swarm110 — Poitou formalisation / Lean consumption: remaining steps to pay WEAK delta

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Inputs: `swarm110_bdf08_eq3.md`, `swarm110_miller_scope.md`,
`swarm109_hughes_lemma_verbatim.md`, `swarm106_poitou_c0_pole.md`,
`swarm95_poitou_lemma_spec.md`, `swarm99_poitou_linkage_bridge.md`,
`swarm108_delta_decisions_update.md`, `drafts/bddf_poitou_lemma.lean`,
`drafts/PoitouBDDFCert.lean` (checker shape, swarm98/99 line refs).
Pays nothing: `delta_paid=0 poitou_owed=1` throughout. WEAK only:
conclusion is `delta_class <= B` (rank-bound leaf), never `=0`,
never cond2 de-conditioning, never GRH removal by laundering.

## Where we actually are (post swarm109/110 fetches)

Numeric gate closed, formal gate untouched, for four fields
(scorer 4/4, swarm108): t10 margin +9.544615 excl-S (B=5, d=64),
t11 +3.777349 excl-S (B=4, d=32), t12 +2.183851 incl-S_lb
(B=2, d=8, tightest), C13 +8.647360 excl-S (B=8, d=512).
t14 pending: 32 shards ready, undispatched; expected excl-S
-0.0706 / incl-S-odd +2.9419 (swarm109) — t14 pays only on the
incl-S accounting, so its S-quotient step (step 6 below) is
load-bearing there in a way it is not at t10/t11/C13.
All margins >1, so all four survive the a=0 real-split fallback
ceiling (gap 1-I_r in (0,1), swarm106) — real-split is a
formalisation debt, not a numeric kill risk, at these four.

Constants debt is now the smallest it has ever been: BDF08
eq.(3)/(16)/(20) read in author preprint, c0=r1 and pole=4∫f
primary-printed in eq.(20), H=n/sinh+r1/(1+cosh) confirmed,
Thm 5.1 unconditional (§§1-2 GRH — per-theorem labels),
zero-discard cited as eq.(18)+maximum principle termwise,
NOT eq.(19) (contradiction-context). Miller Lemma 5.1 is
totally-real only: method precedent, zero constants transfer;
Miller §4 general-r1 Poitou quote corroborates eq.(3).
Hughes Lemma 3 (inferred numbering) anchors (24,2,11) only;
-2 never at r1=1. Pole/d is repo L-adaptation, not in BDF08.

What does NOT exist yet: any Lean proof of the explicit-formula
ceiling, any concrete `cert` with proved `checkBDDFMargin=true`
(swarm99 P7), any linkage of cert fields to K/L/S/deltaClass,
any class-field step. `bddf_poitou_lemma.lean` is statement-only
with free parameters; `PoitouBDDFHyp` body links neither K nor
deltaClass to its docstring (swarm99 §0). That is the whole debt.

## Remaining steps, ordered (dependency order; cheapest first within tier)

### Tier 0 — decisions and pins (light, no Lean, do first)

1. **Freeze P1-P6** (swarm99 §5): separate `PoitouLinkage`
   structure vs editing `PoitouBDDFHyp` (recommend separate,
   preserves freeze); `cert.B = B` required; d=2^(B+1) confirmed
   per field (t12 d=8/B=2 is the calibration anchor — a wrong d
   is charged against +2.183851); S and delta_class definitions
   pinned incl. dyadic/real places; witness semantics (w.p =
   ideal norm vs rational prime; principal/sPaired ideal
   identities, integrality of alpha/beta); f-route (a) fStep
   C0 / (b) plateau autocorrelation / (c) independent f.
   Cost: one parent decision sheet. Blocks everything below —
   every later artefact is shaped by P3/P5/P6.
2. **Journal-version spot check** BDF08 Math.Comp. 77 (2008)
   vs 2005 author preprint: numbering/constants unchanged,
   eq.(21) printed form, eq.(3) F-regularity hypotheses exact.
   Closes swarm110's UNVERIFIED flags. Light fetch.
3. **f-regularity check**: scored step-autocorrelation f (and
   plateau f if route (b)) against eq.(3) hypotheses —
   continuity ok; (F(0)-F)/x bounded variation at tent kinks /
   support endpoint, 1-f=O(x) at 0 for n-arch integrability,
   f>=0 (repo extra hypothesis, prime-subset discard),
   fhat>=0 (autocorrelation), support S vs BDF08 log T
   identification pinned. Pure analysis on paper; if C0 fStep
   fails eq.(3) regularity, route (a) dies here cheaply instead
   of after a Lean build.

### Tier 1 — Lean statement layer (statement-only, serialized checks)

4. **Linkage structure** `PoitouLinkage K B cert deltaClass`
   with fields LNK-K1..K3 (cert.n=finrank, cert.r1=nrRealPlaces=1,
   K=K_t identification), D1..D5, R1..R2, W1..W6, F1..F4
   (swarm99 §2) as named fields — no opaque Prop that unfolds
   to the conclusion (swarm95 §6.3 non-circularity). Instantiate
   `PoitouCeiling (2t-1) 1 (2^(B+1))` with archTerm :=
   n(gamma+log 4pi)+1, poleTerm := (4∫f)/d (swarm106 values,
   now primary-pinned). Fix stale header in bddf_poitou_lemma.lean
   (BDF08 GRH label per-theorem, c0 pinned) in same pass.
5. **Per-field literal data**: S_fin Finset literal (t12 must
   contain 1677323, counted once via W_S; shard exclusion set
   is not S_fin), H_known generating list (S-prime classes only
   at t10/t11/t12/C13, cComp=0, trivial computed clgp — as
   definition, not hypothesis), B from honest table
   (5/4/2/8; never kerDim slack). t14 row added only after its
   shard margin banks; do not pre-staff.

### Tier 2 — bridge inequalities L/M/R (the real formalisation)

6. **Quotient / H_known accounting** (swarm95 §2): ClS = ClK /
   S-prime classes, cComp exact (0 at the four fields),
   quotient 2-rank to dim_F2 ClS[2] identity proved or named
   theory field. Includes real-split pin: ordinary=narrow at
   r1=1 (alpha,-alpha same ideal) or explicit a=0 fallback
   ceiling carried (margins survive it; carrying a=0 may be
   cheaper than proving ordinary=narrow in Lean — price both,
   a=0 first). Cl_S/H_known version needs its own pin either way.
7. **Class-field step**: B<deltaClass => exists L/K elementary
   abelian 2-extension, unramified finite+infinite, splitting
   S, real places, and every witness prime; cert.d=[L:K].
   This + step 6 is where delta_class meets the ceiling;
   absent from Mathlib in usable form — expect named theory
   fields (Tier 1) unless a formalisation is separately priced.
   Honest tier declaration decides LTS-submittability (swarm95
   §5: any unproved theory field = Tier 1, not submittable;
   Tier-1-as-basis is Jason decision D4, not agent assumption).
8. **RHS bridge R1-R3** (analytic ceiling <= poitouCeilingUpper):
   R1 log|D_K| <= logDKUpper (natural log, not log rd — factor-n
   slip kills t12); R2 pole integral identity 4∫f/d =
   2h(Σg)^2/(d·R0) for the chosen f-route; R3 archimedean:
   -n(gamma+log4pi)-1 absorption sign, Hughes bound
   1-f <= (1-fRat 1)(x/h+(x/h)^2) for actual f_analytic
   (in-tree one_sub_fStep_le covers fStep only), moment
   constants c_*_upper really bounding pi^2/4, 2log2,
   (7/2)zeta3, pi^2/3 (file comment is not a proof term).
   Self-contained analysis; no CAS, no field data. Cheapest
   Tier-2 block — do before LHS.
9. **LHS bridge L1-L5** (certWeightLower <= analytic prime sum):
   L3 log-bound soundness vs Real.log (atanh bounds; owed,
   cite by name when proved) first — pure, reusable; L4 f
   comparison at witness arguments (endpoint-min if route (a),
   domination lemma + margin charge if (b)/(c)); L1 per-witness
   coefficient 4·mult·log p/(p^m+1) traced to eq.(20) prime
   term; L2 dropped terms >=0 (f>=0, all classes incl.
   ramified/inert/S/dyadic); L5 foldl=sum assembly, casts
   explicit, LNK-W5 no-double-count.
10. **Middle M1-M2**: P<=A is the explicit formula itself
    applied to L, divided by d: eq.(20) at (n_L=d·n, r1_L,
    log|D_L|=d·log|D_K|), zero sum discarded via eq.(18)
    RePhi>=0 termwise, W_L>=d·W_P. In Lean this is either
    (i) one isolated named analytic lemma with BDF08 Thm 5.1 /
    eq.(20) citation + Tier-1 label, or (ii) full formalisation
    of Poitou explicit formula (absent from Mathlib at pin —
    research-scale, price separately, do not start by default).
    Cheapest honest path is (i) with tier declared; (ii) only
    on Jason direction. Gamma/zeta normalisation match
    (dedekindZeta, Gamma_R^r1·Gamma_R(2s)^r2) stated in M1.
11. **Witness linkage W1-W6** per field: prime ideal with
    absNorm=w.p, splitting in the same L, principal identity
    (alpha)=p up to stated convention (alphaNorm=p alone
    insufficient), sPaired identity, mult/disjointness.
    Most expensive per-field block (148992-record scale at t12);
    kernel-cost/venue decision (30min/7GB LTS cap) priced
    before building. Tier-2 = kernel-checkable alpha identities;
    Tier-1 = labelled scorer-verification field. Say which.

### Tier 3 — concrete certs and consumption

12. **Concrete cert per field** with proved
    `checkBDDFMargin cert = true`, exact-rational margin,
    provenance (scorer RESULT+EXIT+log sha, input shas) in
    adjacent comment; margin arithmetic with all charges
    (swarm99 §4 table) shown >0 at t12 first — any single
    constant slip >=2.18 kills t12, so t12 is the acceptance
    field; t10 (+9.54) is the cheapest first instantiation
    if kernel cost binds, t12 the binding one. Order fields
    by margin for debugging (t10, C13, t11, t12), accept on t12.
13. **Consumption theorem** swarm95 §2 shape:
    `delta_class_le_of_bddf_margin` concluding
    `finrank (ZMod 2) (twoTorsion (SClassGroup K Sfin)) <= cComp+B`
    per field, via delta_class_le_of_bddf_cert projection;
    no stronger conclusion in same theorem. LTS greps clean
    (sorry/native_decide/double-quote), minimal imports,
    #print axioms banked, tier + theory fields in header.
14. **Label flip** only after 1-13 pass conjunctively per field
    (swarm95 §6.1-6.8): poitou_owed discharged and delta_paid
    for WEAK leaf at that field, in STATUS/plan/OBLIGATIONS/
    README same turn with RESULT+EXIT+sha. Other fields flip
    only on own instantiation. t14 joins only after shard
    margin banks incl-S with S-accounting labelled; until then
    t14 stays numeric-pending, poitou_owed=1.

## Cheapest next step

Step 1+2+3 as one light swarm batch (decision sheet P1-P6,
journal spot check, f-regularity vs eq.(3)): zero Lean, zero
CAS, and it can kill route (a)/reprice Tier 2 before any
serialized Lean time is spent. First Lean spend after that:
step 4 linkage statement + step 8 R3 moment constants /
step 9 L3 log soundness (pure, field-independent, reusable at
all four fields + t14). Do NOT start witness linkage (11) or
explicit-formula formalisation (10ii) before Tier 0-1 freeze.

## Ceilings (unchanged by this sheet)

delta_paid=0, poitou_owed=1, grh=1 at t10/t11/t12/C13/t14.
Numeric margins are not delta payment; BDF08 Thm 5.1
unconditional does not de-condition any field; Miller/Hughes
constants never quoted at (1,t-1); WEAK delta<=B only.

RESULT swarm110_poitou_lean_consumption fields=t10_B5_d64_+9.544615,t11_B4_d32_+3.777349,t12_B2_d8_+2.183851_inclS,C13_B8_d512_+8.647360 t14=pending_shards_exclS-0.0706_inclS+2.9419 steps=14_tier0_decisions_journal_fregularity,tier1_linkage_literals,tier2_quotient_classfield_R_L_M_witness,tier3_certs_consumption_labelflip cheapest_next=P1-P6_freeze+journal_check+f_regularity explicit_formula_lean=absent_named_lemma_or_research_scale concrete_cert=0 delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: three spec generations (swarm95 lemma, swarm98/99
  cert/linkage, swarm106-110 constants) each name the Poitou
  debt differently, so briefs risk staffing the same step
  twice or quoting swarm95's pre-scorer t12-only framing after
  four margins banked. Rule: this sheet's step numbers are the
  single queue; cite step + tier in briefs, retire per-spec
  debt lists on integration.
- Trouble: bddf_poitou_lemma.lean header still says BDF08
  GRH-conditional / c0 unpinned, contradicting swarm110 pins —
  stale headers get quoted. Rule: step 4 updates that header in
  the same pass as the linkage structure; grep headers on any
  constants upgrade.
- Measure: Tier-0 batch returns P1-P6 decisions + journal
  verdict + f-route verdict; 0 Lean checks spent before that;
  next sheet is a step-4/8/9 artefact, not another audit.
