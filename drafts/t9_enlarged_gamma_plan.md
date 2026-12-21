# t9 enlarged-Γ plan — extra-class search if cond1 failure is genuine (swarm21 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no heavy
CAS run by author; nothing committed/pushed/submitted. This is a
**conditional** plan: it activates only if main's adjudication
(`drafts/status_2217.md` flag, `drafts/t9_halving_diag_pricing.md` §1)
concludes the v3 cond1=0 is genuine, not an exporter/basis artefact.
If artefact, this file is void and the halving pricing sheet's
Gate 0 route applies instead. No class is claimed found, no rank
claimed; every target below is pre-registered from the landed export.

Inputs: `drafts/t9_selmer_fast_v3.json` (sha256 `7158fdee…21944`,
verifier PASS 0 errors / 2 warnings) +
`drafts/pari_20261220_t9_selmer_v3.log` (EXIT:0);
`drafts/branchA_t9_pipeline.md` (field/S/dims, p=5 disks);
`drafts/stoll_bypass_design.md` §§1,3,4 (Thm 2.1, σ export, halving);
`drafts/c13_generator_search_design.md` (Mumford sieve template,
adapted §4 below — not copied blindly, genus/box/targets differ);
`drafts/branchA_marginal_ker_fallback.md` §§3–4 (enlarged Γ);
`drafts/t9_halving_diag_pricing.md` (blocked halving, N=1800 pricing
reused in §7 with Γ-coset delta).

## 0. Headline

1. **One extra class suffices, and the target is exactly 2 classes.**
   Landed v3 (GRH-conditional, clgpOrder=2): t=9, g=8, ambientDim=32,
   rank(M)=28, kerDim s=4 < threshold 6 (slack 2), Md0ok=1,
   `d0Coords=(1,0,0,1)`, `kerSigmaDim=1`,
   `kerSigmaBasis` column `v=(1,0,1,1)`, `sigmaD0≠0` (weight 4),
   localDim=rankAug=19/19 complete, isoUsed=0. So
   ker σ = {0, v}, v ∉ {0, d0Coords}, and d0 ∉ ker σ at all.
   For Γ=⟨D0, D1⟩, cond1 `ker σ ⊆ δ(π(Γ)) = span{d0Coords,
   coords(D1)}` holds **iff** `coords(D1) ∈ {v, v+d0Coords}
   = {(1,0,1,1), (0,0,1,0)}`. Any other independent class — 12 of
   the 14 Selmer classes outside span{d0} — does **not** repair
   cond1 (it may still serve the finite-index fallback, §8).
   Search must be targeted at these two classes, not at "any
   generator"; an untargeted search that finds a class and declares
   cond1 fixed would be a category error.
2. **Cond2's RHS is unchanged; its LHS grows.** σ(v)=0, so
   σ(D1) ∈ {0, sigmaD0} and π₂(Γ) = {0, sigmaD0} exactly as for
   Γ=⟨D0⟩. The inclusion to check stays
   `Y ∩ im σ ⊆ {0, sigmaD0}` — but `Y = q(i(X)+Γ)` must be
   recomputed with 4 Γ/2Γ coset reps {0, D0, D1, D0+D1} instead of
   2 (§7). The current halving driver cannot do this: it hard-fails
   cond1=false and has no D1 input. Driver/verifier generalisation
   is part of this route's cost, priced in §7, not an afterthought.
3. **Coleman cost rises by one log, still comfortable.** Stoll then
   gives i(P) ∈ saturation(⟨D0,D1⟩); annihilator rows must
   annihilate log D0 **and** log D1. Annihilator space dim
   g−2 = 6 (vs 7 for ⟨D0⟩), p=5 six-disk gates as in pipeline §6.
   This is still far more rows than rank-4 classical Chabauty
   (dim 4) and needs no finite-index/saturation certificate.
4. **Existence is not guaranteed — plan for the miss.** If
   fake=true (GRH + Cl_S[2]=0 + B2b, §2 labels) then s=4 and
   Cassels–Tate parity gives r ∈ {2,4} (r≥1, s−r even). If r=4,
   δ(J(Q)/2J(Q)) = all of Sel and a D1 with coords v exists
   (height unknown). If r=2, the image is a 2-dim isotropic
   subspace containing d0Coords and it may or may not contain v;
   if it misses v, **no D1 exists at any height** and enlarged-Γ
   Stoll is dead for t9 — but then any one extra class (the other
   image direction) gives finite index at rank 2 and classical
   Coleman true-Ann closes instead (§8). The search therefore has
   two success exits (target hit → Stoll; off-target hit →
   finite-index route) and exhaustion is evidence, never proof.

## 1. Gate 0 — genuine-cond1 adjudication before any search spend

All required, main agent only; search queues behind this, not beside it:

- (i) Independent recomputation of ker σ from exported
  `sigmaPairingMatrix` + `kernelBasis` (verifier already recomputes;
  adjudication needs a second path, e.g. fresh GP σ from ambient
  generators, not the same exporter code path that produced v3 —
  the 2026-12-19 run gave kerSigmaDim=0/cond1=1 at same
  rank/kerDim/clgp, and ker σ is basis-invariant given the Selmer
  subspace, so exactly one of the two σ computations is wrong
  **or** the Selmer subspace/ambient identification differs).
- (ii) Shape checks on whichever export is declared canonical:
  s=kerDim=4, localDim=rankAug=19, complete=true, g0PairVecEqual
  (pairVecMinusZ = pairVec4MinusTheta), sigmaD0≠0, d0Coords as
  above, kernelBasis columns as §2. If adjudication lands different
  s / d0Coords / v, §2 targets are recomputed from that export by
  the formulas in §0.1 — the two target vectors in this file do not
  travel to a different export.
- (iii) Labels recorded with the adjudication: GRH-conditional
  (certifyMode=0, clgpOrder=2 GRH, t9 certify EXIT:124 on record),
  fake=selmer identity rests on Cl_S[2]=0 + B2b, 4 quadpair +
  2 divpoly witnesses exporter-asserted. Enlarged Γ upgrades none
  of these; a found D1 is exact data, its cond1 interpretation
  inherits them.

Stop rule: if (i) instead restores cond1=true, stop — do not run
the search "for insurance"; halving sheet Gate 0 governs.

## 2. Targets in ambient coordinates (from v3 export, verbatim-derived)

kernelBasis (32×4) column supports in ambient coords
(a0=−1, a1..a8 fundamental units, a9=π_{P2}, a10..a31 S-prime
generators; pipeline §3):

    col0 {1,2}   col1 {3}   col2 {0,4}   col3 {1,5,6,8}
    d0 ambient {2,5,6,8}   (= col0+col3, coords (1,0,0,1) ✓)

Target classes (Selmer-basis coords → ambient support → element):

    T1  v        (1,0,1,1)  col0+col2+col3  {0,2,4,5,6,8}
                             α1 = a0·a2·a4·a5·a6·a8
    T2  v+d0     (0,0,1,0)  col2            {0,4}
                             α2 = a0·a4 = −a4

Both targets — indeed all four kernel columns — are supported on
a0..a8 only: **pure units, no S-prime generator appears.** Two
consequences used below: (a) δ(D1) must be a unit mod squares, so
the S-prime valuation parities of δ(D1) are all even (strong cheap
sieve conditions at ramified primes, §4); (b) the S-unit exponent
stage (§5 stage E) searches only the 8-dim unit lattice, no
S-prime exponents to fix. Driver must assert this support property
from the canonical export and refuse to run if it fails (support
drift = export/basis mismatch, not a search variant).

Normalisation pinned as pipeline §1 / C13 design §1 adapted:
model X²=4f₉(y)+1, f₉=y+…+y¹⁷, θ=1/z root of f₉-side descent field
K=Q[z]/(g18), deg 17, δ(D)=(−1)^d·u(θ) for Mumford (u,v), deg u=d,
u monic, u | v²−(4f₉+1). Calibration before any stage (§6):
u=y ⇒ coords d0Coords; u=y² ⇒ coords 0. Sign/reciprocal-variable
confusion is the known silent failure (C13 friction); calibration
is the gate, not a comment.

## 3. What D1 must satisfy (acceptance criteria, all exact)

A candidate is D1 iff **all** hold, verified from exported data only:

1. Mumford pair (u,v), u monic, 1≤d=deg u≤8=g, v²≡4f₉+1 (mod u)
   exactly over Q (Python fractions identity — the certificate,
   independent of how v was found). d=1 is a rational point
   (known points are only (0,0),(0,−1),∞ per known-points table;
   a new d=1 hit is a finding in itself, record separately).
2. δ-coords recomputed in GP: δ=(−1)^d·u(θ) ∈ K*, idealfactor of
   (δ) has even exponents outside S_K (assert; odd exponent =
   sieve false positive or α mismatch, discard with reason),
   S-prime parities + bnfisunit unit coords give the 32-bit ambient
   vector, projected to Selmer coords = T1 or T2 exactly.
   Independence from D0 is then automatic (coords ∉ {0,d0Coords});
   assert anyway.
3. Export record: mumford_u/v coeff lists, descent coords (ambient
   32-bit + Selmer 4-bit), target id (T1/T2), found_by stage/box,
   Selmer export sha256, sieve-conditions hash, saturation status
   UNKNOWN (not needed for Stoll; never silently upgraded).
   log D1 for Coleman is computed later from (u,v) in Sage (§7);
   search export must carry enough to recompute it (u,v exact).

Off-target exact classes (coords outside span{d0} but not T1/T2)
are **kept and exported the same way**, labelled OFF-TARGET: they
trigger the §8 finite-index branch, and discarding them would waste
the only other success exit. Classes in span{d0} are recorded as
calibration/noise counts only.

## 4. Sieve (C13 §4 adapted to t9 targets)

Mumford u ∈ Z[y] first, c0=u(0)≠0 (else D=±D0+D′, same coset mod
⟨d0⟩ at smaller degree — T1/T2 are cosets mod ⟨d0⟩ by construction,
so nothing is lost), 2≤d≤8.

- Auxiliary primes ℓ ∉ S_fin={2,3,71,131,9311,32939,548201}, ℓ odd,
  f-side polynomial has a root r mod ℓ (θ≡r mod prime above ℓ,
  residue field F_ℓ), ℓ divides no denominator of ambient generator
  coeffs. Condition per (ℓ,r): u(r)≡0 mod ℓ ⇒ unknown-pass
  (never reject); else legendre(u(r),ℓ) must equal
  legendre((−1)^d·α_{j,λ},ℓ) for at least one target j∈{1,2},
  α_j evaluated mod ℓ from exported ambient coeffs at z=r⁻¹
  (never form α exactly). Target mask is 2 bits; expected
  conditions per candidate ≈2 (mask halves per condition from 2),
  cheaper per candidate than C13's 6-target mask. k=64 conditions
  ⇒ false survivors ~2N/2⁶⁴, negligible at every box in §5;
  availability of ≥64 root conditions below ℓ=1000 must be
  recomputed for t9's polynomial in prep (C13 count does not
  transfer), denominator exclusions applied, order by decreasing ℓ.
- Ramified-prime parity conditions (t9-specific, from §2 unit
  support): at each odd S prime, target valuation parity is 0 at
  every prime above it. Where a prime above p has f=1 (θ≡r0 mod P),
  parity 0 gives only u(r0)≠0 or v_P≥2: u(r0)≡0 mod p is
  unknown-pass, weak filter — include after auxiliary conditions,
  do not oversell. (Contrast C13, where parity-1 targets gave
  1/p kill conditions; t9 has none. Prep must branch on exported
  coords, and if Gate 0 export changes support, this paragraph is
  recomputed, not assumed.) At P2: no condition (valuation always
  even). At 3: both primes f=1, (e,f)=(8,1),(9,1); same weak form,
  and the mod-3 shadow makes square tests 3-adic — sieve uses only
  the u(r0) mod 3 unknown-pass form, no Legendre claim at 3.
- Norm pre-filter is **not** in the inner loop (resultant per
  candidate too expensive; implied for true D1, checked exact §3).

## 5. Stages and budgets (pre-registered; main queues, one heavy job)

Box sizes (2H+1)^d summed d=2..8, c0≠0 ignored (small correction):

    H=1: ~9.8k      H=2: ~0.49M     H=3: ~6.7M
    H=5: ~235M (d=8 term 214M dominates)
    H=10, d≤6: ~1.9M (11^6=1.77M dominates; d=7,8 excluded)
    H=20, d=5 alone: 41^5=116M — cap stages by cumulative box

Height-first staging, cumulative box ≤ ~3e8 per stage (C13 standard):

    A   d=1 rational-point sweep y=a/b, height ≤1e6, modular sieve;
        expected none beyond y=0; exact bound recorded.
    B1  H=1, d=2..8            (~9.8k, seconds; also benchmark box)
    B2  H=2, d=2..8            (~0.49M)
    B3  H=3, d=2..8            (~6.7M)
    C1  H=5, d=2..7 (~21M) then H=5, d=8 (~214M) as separate chunk
    C2  H=10 d=2..6; H=20 d=2..4; H=50 d=2..3; H=700 d=2
        (each chunk ≤2e8; large-H small-d covers quadratic/cubic
        points of moderate height)
    D   denominators m=2..8: u=U/m, U leading coeff m,
        gcd(m, coeffs)=1, H=1,2, d capped per m to ≤3e8 cumulative;
        sieve sign adjusts by legendre(m), ℓ∤m required.
    E   unit-exponent stage (only if B–D exhausted): w=α_j·s²,
        s in unit group, exponents of a1..a8 in [−1,1] (3⁸=6561,
        trivial) then [−2,2] (5⁸=390625) — test whether w, as element
        of K in θ-basis, lies in span{1,θ,…,θ^d} for some d≤8 with
        leading coeff ±1 (then u read off, exact §3 check).
        Modular-coords implementation (mod auxiliary ℓ, Gray-code
        update) per C13 stage E sketch; t9's 8-dim lattice makes
        E cheap enough to run **before** C1's d=8 chunk if prep
        cost is low — main decides at queue time, record decision.
        Completeness only inside exponent box; label as such.

Throughput: compiled sieve required beyond B3 (C, gcc -O3, odometer
over coeffs, mask decision tree, no inner-loop allocation);
benchmark gate on B1 + synthetic 1e7 box, candidates/sec measured
before C-stage budgets are promised. 1 thread, nice, counts as the
one heavy job; ≤4 threads only machine-idle + main approval, split
by c_{d−1}, deterministic merge. Checkpoint per (stage,d,chunk):
survivors JSONL + progress (scanned, rate, ETA from measured rate
only); resume never rescans/skips; chunk id in every survivor record.
Suggested wall budget: B1–B3 + E([−1,1]) in one slot (minutes-scale
expected, measured not promised); C/D stages ≤2h combined before
escalation review (§8). Caps are ceilings; expiry = record +
diagnose, never silently extend.

Kill/escalation, pre-registered:
- T1/T2 hit exact-verified: stop search, §7 activates.
- Off-target independent hit: do **not** stop immediately — finish
  current stage (a target hit may be in the same box), then §8
  branch decision with both data points. Second off-target hit
  independent of first and D0 ⇒ r=4 territory, target existence
  then guaranteed modulo §2 labels; raise budget priority.
- B–E exhausted, nothing: evidence for r=2-misses-v or large
  height, **not proof**. Escalate §8 in order; do not rerun wider
  boxes without a new priced sheet.

## 6. Driver shape (future files, not created here)

`drafts/t9_gen_search.py` (Python prep + generated C), mirroring
C13 §7 with t9 pins: args `--selmer-json --stage --H --dmax --m
--threads 1 --out --checkpoint --self-test --benchmark`. Prep
validates Gate 0 shape + §2 support assertion + calibration
(u=y→d0Coords, u=y²→0, planted-u0 sieve self-test) in the same run
before any search stage; refusal on shape drift is correct
behaviour. Exact stage: generated GP (polfactor, idealfactor,
bnfisunit; quit;, timeout, RESULT line) + Python fractions
divisibility. Every run: provenance header (script sha, Selmer
sha, stage params, sieve hash, tool versions), RESULT line with
scanned/survivors/target-hits/off-target-hits/budget status
(`EXHAUSTED-BUDGET` ≠ `NONE-EXIST`), GRH label in same sentence as
any cond1 claim, friction footer.

## 7. After D1: enlarged-Γ cond2 + Coleman (what changes, what doesn't)

- **Driver generalisation (blocking, priced here):**
  `stoll_halving.py` validate_selmer cond1 check becomes
  `kerSigma ⊆ span{d0Coords, d1Coords}` with D1 record as explicit
  input (path + sha, echoed verbatim, no hand-edited cond1);
  Γ/2Γ reps {0,D0,D1,D0+D1} in halving recursion; Mumford data for
  D1 (and D0+D1 via Jacobian addition) at 2-adic precision;
  `stoll_q_verifier.py` cond1 check likewise. Toy/calib must be
  re-run under enlarged Γ (calibration constancy is per-Γ-shape);
  a toy PASS under ⟨D0⟩ does not transfer.
- **Cond2 pricing:** halving sheet's N=1800 diag (T=44, caps
  1800s/gp600, disk y≡0 mod 4 reps 4..32, Branch A) is the starting
  price, **not** inherited silently: 4 cosets vs 2 roughly doubles
  tree work and may change Lmax/depth; Gate 0 of that sheet gains
  (v) D1 record present + generalised driver/verifier shas pinned,
  and its §4 gates update s/kerSigmaDim tokens (s=4, kerSigmaDim=1,
  rankSigma=3) and exclusion RHS {0,sigmaD0} unchanged (§0.2).
  If diag Lmax reprices prod N, formula stays ceil10(44+Lmax+15).
- **Coleman p=5:** rows annihilate log D0 and log D1 (Sage, genus 8;
  scaling measured at t6 first per pipeline §6 — do not promise t9
  Sage cost from t6 alone). Six disks (0,0),(0,4) a0-unit gate;
  (1,1),(1,3),(2,1),(2,3) v5(c0)=0 gate; some row per disk from
  6-dim annihilator space. Gate failure continuations as pipeline
  §6 (subdisk mod 25/125 capped, MW sieve; no silent prime switch).
- **Lean shape:** Stoll sub-fields S1a–S1c with Γ=⟨D0,D1⟩:
  cond1 finite check `kerSigmaBasis ⊆ span{d0Coords,d1Coords}`,
  cond2 Y-inclusion with 4-coset Y, Coleman rows annihilate two
  logs. No bridge rewrite expected (rank/Γ as parameters), but the
  cond1 field statement must name D1 — a Γ=⟨D0⟩-shaped field
  discharged with enlarged-Γ data would be unsound labelling.
  Obligations: one row per gate invoked (search outcome, cond1-Γ,
  cond2, lead gate per disk), GRH/clgp-2 labels travel.

## 8. If search misses: ordered fallbacks (decision points, not defaults)

1. **Off-target class in hand → finite-index Coleman.** Γ'=⟨D0,D′⟩
   with D′ off-target: if r=2 this is finite index and classical
   Chabauty (annihilator dim 6, rows annihilate log D0, log D′)
   applies **without Stoll at all** — but finite-index claim needs
   r=2 certified, i.e. parity (labelled theory) + s=4 true
   (GRH/clgp labels) + independence; saturation p-part status
   recorded (2-saturation free at count=s only when count reaches
   s; here count 2 < s=4, so index/saturation argument must be
   written out, not borrowed from C13 count=s shape). If r=4,
   Γ' is infinite index and its annihilator rows are false data —
   the r=2-vs-4 distinction is therefore a gate, not a footnote:
   CT computation (Fisher local symbols; naive Hilbert product is
   reciprocity-zero, C13 §0.1 correction) or a second independent
   class decides it.
2. **CT / image determination.** Computing im(δ) or CT rank
   (rank = s−r: 2 if r=2, 0 if r=4) tells whether v is in the
   image before more search spend. No PARI implementation in repo;
   Fisher-formula implementation is a research task, Magma is a
   Jason licence decision (no licence on record). Timebox as gate,
   not plan.
3. **Coleman true-Ann with full generators** (r=4 case): needs
   3 extra independent classes total; search targets widen to all
   14 classes outside span{d0}, then outside span of found — this
   file's sieve/driver generalise by mask width only, repriced.
4. **Park t9, escalate:** 4-descent/Sha[2] (no Magma — parked),
   GRH removal via δ≤slack=2 route (independent of cond1; may
   change s and hence this whole sheet — if s drops, re-derive §0
   before searching). Parking t9 does not block other Branch A t;
   cond1 genuine at t9 with kerSigmaDim=1/wrong-generator shape is
   a data point for σ heuristics at s=4, record it as such.

## Friction footer

- Slowed: cond1 failure shape is kerSigmaDim=1 with the **wrong**
  generator (d0∉ker σ, sigmaD0≠0), so every sheet phrasing cond1
  as "dim ker Σ≤1 spanned by d0" misleads pricing here; deriving
  that π₂(Γ) is unchanged under enlargement (§0.2) while Y grows
  required redoing the coset count rather than inheriting the
  halving sheet's shape. Target ambient supports (§2) had to be
  extracted from the JSON kernelBasis — no sheet lists them.
- Guessed: stage box throughputs (benchmark gate §5, no rate
  claimed), r∈{2,4} parity reading under fake=true labels,
  stage-E-before-C1 ordering benefit, N=1800 survival under
  4-coset halving (§7 explicitly reprices), Sage genus-8 cost.
  All labelled forecasts; gates measure them.
- Rule: an enlarged-Γ sheet must state the exact target cosets
  (coords + ambient support), prove what happens to π₂(Γ)/cond2
  RHS under enlargement, and name the off-target success exit —
  "find an extra generator" without the coset list invites a
  search that succeeds at the wrong problem and a cond1 claim
  the data does not support.
