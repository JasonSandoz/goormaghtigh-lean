# t9 D1 search — exact execution sheet, stages A–E + first slot (swarm24 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no heavy
CAS run by author; nothing committed/pushed/submitted. This sheet
operationalises `drafts/t9_enlarged_gamma_plan.md` §§2–6 (targets,
sieve, stages) into a queue-ready first slot plus exact later-stage
definitions. No class is claimed found; existence is not guaranteed
(plan §0.4: r∈{2,4} under GRH+Cl_S[2]=0+B2b labels, and if r=2 the
image may miss v, in which case no D1 exists at any height).

## 0. Pinned inputs and hard gates (abort on drift, do not adapt)

- Selmer export `drafts/t9_selmer_fast_v3.json`, sha256
  `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`
  (verifier PASS 0 errors / 2 warnings, `drafts/t9_v3_verify.log`).
  Facts: t=9, g=8, ambientDim=32, rank(M)=28, kerDim s=4 <
  threshold 6 (slack 2), `d0Coords=(1,0,0,1)`, `kerSigmaDim=1`,
  ker σ=⟨v⟩, v=(1,0,1,1), sigmaD0≠0 (weight 4),
  localDim=rankAug=19/19 complete, isoUsed=0, certifyMode=0
  (**GRH-conditional**; clgpOrder=2 GRH). Quote cond1=0 only with
  s=4=kerDim and the GRH label in the same sentence.
- **Gate G-paircheck (blocking, not yet landed at drafting):**
  `drafts/pari_t9_paircheck.log` must exist with EXIT:0 and exact
  line `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1
  calls=38` per `drafts/t9_paircheck_sheet.md` §4. At drafting
  only the sheet exists — the first search slot queues **behind**
  paircheck, never beside it. Paircheck failure ⇒ v3 Σ withdrawn,
  this sheet void until σ is rerun (paircheck sheet §5).
- **Gate G-driver (blocking):** `drafts/t9_gen_search.py` does not
  exist at drafting. Main creates it (Python prep + generated C,
  plan §6 shape) and records its sha256 in the run log before any
  stage runs. Driver creation is light prep, not the search slot;
  no stage may run from an unpinned driver.
- One heavy job machine-wide (sieve counts); 1 thread, `nice -n 10`;
  ≤4 threads only machine-idle + main approval, split by c_{d−1},
  deterministic merge. All output files below must be absent before
  launch (no overwrite, no `--force`); a rerun uses a new dated
  suffix recorded in the log header.

## 1. Targets (exact; any other class does not repair cond1)

cond1 for Γ=⟨D0,D1⟩ holds iff coords(D1) ∈ {T1,T2} (plan §0.1):

    T1  v      (1,0,1,1)  ambient support {0,2,4,5,6,8}
                           α1 = a0·a2·a4·a5·a6·a8
    T2  v+d0   (0,0,1,0)  ambient support {0,4}
                           α2 = a0·a4 = −a4

Driver asserts from the pinned JSON, before searching: s=4=kerDim,
kernelBasis column supports col0{1,2} col1{3} col2{0,4}
col3{1,5,6,8}, d0 support {2,5,6,8}, T1/T2 supports as above
(pure units a0..a8, no S-prime generator). Support drift =
export/basis mismatch ⇒ refuse to run, report; never re-derive
targets silently from a different export (plan §1(ii)).

Model pinned: X²=4f₉(y)+1, f₉=y+…+y¹⁷, θ=1/z, K=Q[z]/(g18),
deg 17, δ(D)=(−1)^d·u(θ) for Mumford (u,v), u monic, deg u=d≤8,
u | v²−(4f₉+1). Calibration in the same run, before any stage:
u=y ⇒ coords (1,0,0,1); u=y² ⇒ coords 0; planted-u0 sieve
self-test (target signs set from u0 itself, sieve must return u0).
Any calibration failure stops the slot — sign/reciprocal confusion
is the known silent failure, calibration is the gate.

## 2. Sieve (plan §4, pinned for the driver)

Candidates B/C: u∈Z[y] monic, 2≤d≤8, coeffs c0..c_{d−1}∈[−H,H],
c0≠0 (coset reps mod ⟨d0⟩; nothing lost for T1/T2).

- Auxiliary conditions: primes ℓ∉S_fin={2,3,71,131,9311,32939,
  548201}, ℓ odd, f-side polynomial has a root r mod ℓ, ℓ divides
  no denominator of ambient generator coeffs. Prep collects
  conditions (ℓ,r) with ℓ<1000 first; if fewer than 64, extend the
  bound deterministically (ℓ<2000, then <5000) until ≥64 or STOP
  and report the count found — do not search with a short list and
  do not borrow C13's count. Order by decreasing ℓ; record the
  condition list hash in every RESULT header.
- Rule per (ℓ,r): u(r)≡0 mod ℓ ⇒ unknown-pass (never reject);
  else legendre(u(r),ℓ) must equal legendre((−1)^d·α_{j,λ},ℓ)
  for ≥1 target j∈{1,2}, α_j evaluated mod ℓ from exported
  ambient coeffs at z=r⁻¹ (never form α exactly). 2-bit target
  mask; k=64 ⇒ false survivors ~2N/2⁶⁴, negligible at all boxes.
- Ramified parity (weak, after auxiliary conditions): at odd S
  primes target valuation parity is 0 everywhere above p; where
  f=1, u(r0)≡0 mod p is unknown-pass only — no Legendre claim,
  in particular none at 3. At P2: no condition.
- Norm/resultant test is **not** in the inner loop; exact stage
  only (§4).

## 3. Stages A–E (exact boxes; c0≠0 counts, not (2H+1)^d)

Per-degree count at height H is 2H·(2H+1)^{d−1}. Stage totals:

    A-int  integer y∈[−10^6,10^6]: 2,000,001 values, exact test
           4f₉(y)+1 a rational square (integer square test).
           Known hits y=0 only expected. This is a SUBSET of
           plan stage A — see A-rat warning below.
    A-rat  y=a/b, b≥1, gcd(a,b)=1, max(|a|,b)≤10^6 (plan §5 A).
           NOT in the first slot and not slot-feasible naively
           (~10^12 pairs, estimate): requires its own segmented-
           sieve design + benchmark sheet before queueing. Never
           report "stage A done" after A-int; report A-int bound.
    B1  H=1, d=2..8: 6,558        B2  H=2, d=2..8: 390,620
    B3  H=3, d=2..8: 5,764,794    (B1+B2+B3 = 6,161,972)
    C1a H=5, d=2..7: 19,487,160   C1b H=5, d=8: 194,871,710
    C2  four separate chunks, in order:
        H=10,d=2..6: 85,766,100;  H=20,d=2..4: 2,825,720;
        H=50,d=2..3: 1,030,200;   H=700,d=2: 1,961,400
    D   denominators m=2..8, u=U/m, U leading coeff m,
        |coeffs of U|≤H·m, c0(U)≠0, gcd(m, coeffs of U)=1,
        ℓ∤m required, sieve sign adjusts by legendre(m).
        Exact (m,H,dmax) caps — cumulative pre-gcd upper bound
        ≤3×10^8 per (m,H), d capped, never widened mid-run:
          m=2: H=1 d≤8 (390,620),    H=2 d≤8 (43,046,712)
          m=3: H=1 d≤8 (5,764,794),  H=2 d≤7 (62,748,504)
          m=4: H=1 d≤8 (43,046,712), H=2 d≤6 (24,137,552)
          m=5: H=1 d≤8 (214,358,870),H=2 d≤6 (85,766,100)
          m=6: H=1 d≤7 (62,748,504), H=2 d≤6 (244,140,600)
          m=7: H=1 d≤7 (170,859,360),H=2 d≤5 (20,511,120)
          m=8: H=1 d≤6 (24,137,552), H=2 d≤5 (39,135,360)
        Order within D: all H=1 rows m=2..8, then all H=2 rows.
        Scanned count reported is post-gcd actual, bound is cap.
    E1  unit exponents e∈[−1,1]^8 (a1..a8), both targets:
        2·3^8 = 13,122 tests of w=α_j·(∏a_i^{e_i})².
    E2  e∈[−2,2]^8 shell only (E1 not rescanned):
        2·(5^8−3^8) = 768,128 tests. Later slot, only if B–D
        exhausted or main reorders per plan §5 with decision
        recorded before launch.

E test, exact form: w as element of K in θ-basis must lie in
span{1,θ,…,θ^d} for some d≤8 with θ^d-coeff ±1 (modular-coords
prefilter mod auxiliary ℓ not dividing denominators, Gray-code
update, per plan §5; modular vanishing is necessary, so no loss;
every modular pass is exact-confirmed). Candidate u read off as
u(y)=(−1)^d·w_poly(y) when monic; sign-mismatched ±1 leading
coeff is still exported as a candidate for exact coords (it may
be off-target), never discarded silently. Completeness only
inside the exponent box; label as such in RESULT.

## 4. Exact verification of survivors (all, before any claim)

A survivor is D1 iff all hold, from exported data only (plan §3):
(1) Mumford (u,v), u monic, 1≤d≤8, v²≡4f₉+1 (mod u) exactly over
Q (Python fractions identity — the certificate); (2) δ-coords
recomputed in GP (idealfactor of (δ), even exponents outside S_K
asserted, S-prime parities + bnfisunit unit coords → 32-bit
ambient vector → Selmer coords) equal T1 or T2 exactly,
independence from D0 asserted anyway; (3) export record:
mumford_u/v coeff lists, ambient 32-bit + Selmer 4-bit coords,
target id, found_by stage/box/chunk, Selmer sha256, sieve hash,
saturation status UNKNOWN. GP exact stage: generated script,
`quit;`, per-survivor cap 300s, RESULT line; GP exit 0 without
RESULT = failure. Off-target exact classes (coords outside
span{d0}, not T1/T2) are kept/exported identically, labelled
OFF-TARGET (finite-index exit, plan §8.1); span{d0} classes are
calibration/noise counts only. A d=1 hit beyond y=0 is recorded
separately as a finding in itself.

## 5. First search slot (exact; main-serialized, one heavy job)

Preconditions: G-paircheck PASS landed, G-driver sha recorded,
§1 assertions + calibration + planted self-test pass in-run,
outputs absent, machine otherwise idle. If E1 modular-coords is
not implemented in the pinned driver, main records **before
launch** that E1 moves to slot 2 — the slot then is A-int+B1–B3
only; no mid-slot improvisation either way.

Commands (repo root, in order; caps are ceilings, expiry =
record + diagnose, never silently extend; total slot wall cap
3600s, stage caps within it):

```sh
timeout 300 python3 drafts/t9_gen_search.py \
  --selmer-json drafts/t9_selmer_fast_v3.json \
  --self-test --threads 1 \
  > drafts/t9_d1_selftest_20261220.log 2>&1; echo EXIT:$? \
  >> drafts/t9_d1_selftest_20261220.log
timeout 300 python3 drafts/t9_gen_search.py \
  --selmer-json drafts/t9_selmer_fast_v3.json \
  --benchmark --threads 1 \
  >> drafts/t9_d1_selftest_20261220.log 2>&1; echo EXIT:$? \
  >> drafts/t9_d1_selftest_20261220.log
# benchmark gate: synthetic 10^7 box; launch B3 only if measured
# rate predicts B3 (5,764,794) in <=1200s, i.e. rate >= 4804/s.
# Below that: run A-int+B1+B2 only, stop, reprice (compiled
# sieve required beyond B3 in any case, plan §5).
timeout 600  python3 drafts/t9_gen_search.py --stage A-int \
  --selmer-json drafts/t9_selmer_fast_v3.json --threads 1 \
  --out drafts/t9_d1_Aint_survivors.jsonl \
  --checkpoint drafts/t9_d1_Aint_checkpoint.json \
  > drafts/t9_d1_Aint_20261220.log 2>&1; echo EXIT:$? \
  >> drafts/t9_d1_Aint_20261220.log
timeout 300  python3 drafts/t9_gen_search.py --stage B1 ... # as A-int shape
timeout 600  python3 drafts/t9_gen_search.py --stage B2 ...
timeout 1800 python3 drafts/t9_gen_search.py --stage B3 ...
timeout 900  python3 drafts/t9_gen_search.py --stage E1 ...
# exact-verify ALL survivors of the slot before any hit claim:
timeout 1800 python3 drafts/t9_gen_search.py --exact-verify \
  --selmer-json drafts/t9_selmer_fast_v3.json --threads 1 \
  --out drafts/t9_d1_firstslot_exact.json \
  > drafts/t9_d1_firstslot_exact_20261220.log 2>&1; echo EXIT:$? \
  >> drafts/t9_d1_firstslot_exact_20261220.log
```

(`...` = identical `--selmer-json/--threads/--out/--checkpoint`
shape with stage name substituted in every filename; driver must
refuse a stage whose out/checkpoint files already exist.)
First-slot candidate total: A-int 2,000,001 + B1–B3 6,161,972 +
E1 13,122 = 8,175,095 tests. Checkpoint per (stage,d,chunk):
survivors JSONL + progress (scanned, measured rate, ETA from
measured rate only); resume never rescans/skips; chunk id in
every survivor record.

Acceptance per stage, conjunctive: EXIT:0 **and** exact RESULT
line `RESULT t9_d1 stage=<S> scanned=<n> survivors=<n>
target_hits=<n> offtarget_hits=<n> s=4 cond1=0 GRH=1
status=<EXHAUSTED|EXHAUSTED-BUDGET>` with scanned equal to the
§3 box count for that stage (E1: 13,122; A-int: 2,000,001).
`EXHAUSTED-BUDGET` ≠ `NONE-EXIST`; a short scanned count with
status EXHAUSTED is a driver bug, slot failed, no conclusion.

## 6. Kill / escalation (pre-registered, plan §5)

- T1/T2 exact-verified: stop search immediately (finish exact
  verification of already-collected survivors only); enlarged-Γ
  cond2 + Coleman route activates (plan §7: driver generalisation
  to 4 Γ/2Γ cosets is blocking cost, RHS {0,sigmaD0} unchanged).
- Off-target hit: finish current stage, then plan §8.1 branch
  decision. Second off-target independent of first and D0 ⇒ r=4
  territory (modulo labels), target existence then guaranteed;
  raise budget priority, queue C1a next.
- First slot exhausted, nothing: evidence only. Next queue order:
  C1a → C1b → C2 chunks → D rows → E2, each its own slot with
  measured-rate pricing from the benchmark/B3 rate; C/D combined
  ≤2h before escalation review (plan §5). No wider boxes without
  a new priced sheet. B–E exhausted ⇒ plan §8 fallbacks in order
  (off-target finite-index, CT/image, full-generator Coleman,
  park t9) — exhaustion is never proof of r=2-misses-v.
- Any gate/calibration/assertion failure: stop, report verbatim,
  no σ/cond1 conclusion either way beyond v3-export strength.

## Friction footer

- Slowed: plan stage A ("y=a/b, height ≤10^6") is not an
  executable slot as written (~10^12 pairs naive) and its box
  counts ignore c0≠0; this sheet had to split A-int/A-rat, pin
  exact c0≠0 counts, and invent D's (m,H,dmax) caps from plan's
  "d capped per m" — all labelled here so no RESULT can overclaim
  "stage A done" or a D box that was never defined. Driver and
  paircheck log both absent at drafting, so the first slot is
  doubly gated, not launchable on this sheet alone.
- Guessed: stage wall caps and the 4804/s B3 benchmark threshold
  (ceilings/gates, not rate claims — benchmark measures), A-rat
  pair count order of magnitude, E1 readiness in the first driver
  version (pre-launch decision rule given instead of assuming).
- Rule: every search exec sheet must state exact scanned counts
  per stage (c0≠0 applied), name which plan stages are subsets
  vs complete, and gate launch on named landed artefacts
  (paircheck RESULT, driver sha) — a stage letter without a
  count and a gate is how "searched A" becomes a false claim.
