# Build t9 generator search — driver spec after paircheck PASS

Date: 2026-12-21. Scope: this file only. No Lean, no git, no
heavy CAS run by author; nothing committed/pushed/submitted.
This sheet authorises no run: main/Jason dispatch, on GitHub
Actions heavy-slot (parallel per-target) or a free local slot.

## 0. Gate state — paircheck PASS landed

Gate 1 is discharged: GHA run 50848701579,
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`,
EXIT:0, elapsed 3s. (Earlier run 50846501482 was void: GP
multi-line top-level matrix parse-fail, no RESULT; fixed by
per-row assignments, coefficient sequence identical,
definitions-load toy RESULT ok. GP EXIT:0 alone was never
acceptance — missing RESULT was the failure signal.)

Consequence, quotable only whole: **t9 v3 GRH-conditional,
kerDim 4 / threshold 6 / slack 2, s=4=kerDim, cond1=0,
kerSigmaDim=1, isoUsed=0, clgp order 2, verifier PASS** —
cond1=0 is genuine modulo GRH ambient + B2a identification,
pairing values raw-Hilbert-certified. Γ=⟨D0⟩ Stoll remains
blocked; halving/cond2 on the current export is not a PASS
path. This sheet builds the repair input search; it does not
repair cond1 by itself.

Pinned inputs (abort on drift, never adapt constants):
export `drafts/t9_selmer_fast_v3.json` sha256
`7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`,
verifier PASS 0 errors / 2 warnings (`drafts/t9_v3_verify.log`),
d0Coords=(1,0,0,1), ker σ=⟨v⟩, v=(1,0,1,1), σ(d0) −1s exactly
at j=12,13,17,19.

## 1. Targets (exact; anything else does not repair cond1)

cond1 for enlarged Γ=⟨D0,D1⟩ holds iff coords(D1) ∈ {T1,T2}:

    T1  v      (1,0,1,1)  ambient support {0,2,4,5,6,8}
                           α1 = a0·a2·a4·a5·a6·a8
    T2  v+d0   (0,0,1,0)  ambient support {0,4}, α2 = −a4

Pure units; no S-prime generator. Targets do not travel across
a re-export: any ambient/δ change that moves s or the kernel
basis voids T1/T2 until re-derived. Off-target independent
classes are recorded OFF-TARGET (finite-index Coleman fallback
input), never quoted as "cond1 fixed", never discarded. Two
independent off-target classes ⇒ r=4 territory, target
existence guaranteed at unknown height.

Existence ceiling, stated before any spend: parity gives
r∈{2,4} under standing labels (GRH + Cl_S[2]=0 + B2b). r=4 ⇒
D1 exists at unknown height; r=2 may miss v ⇒ no D1 at any
height. Box exhaustion is evidence, never `NONE-EXIST` and
never an r=2 proof. No success probability is asserted.

## 2. Driver build — `drafts/t9_gen_search.py` (does not exist yet)

Main creates it; sha256 recorded in every run log header before
any stage runs. No stage runs from an unpinned driver. Shape:
Python prep + generated inner loop (C via cc on runner, or
numpy-vectorised if benchmark gate passes — benchmark decides,
recorded, not assumed).

Driver must, in order, before searching:

1. Load pinned JSON; assert sha256, s=4=kerDim, kernelBasis
   column supports col0{1,2} col1{3} col2{0,4} col3{1,5,6,8},
   d0 support {2,5,6,8}, T1/T2 supports as §1. Drift ⇒ refuse,
   report; never re-derive targets silently.
2. Calibration, same run: model X²=4f₉(y)+1, f₉=y+…+y¹⁷,
   θ=1/z, K=Q[z]/(g18) deg 17, δ(D)=(−1)^d·u(θ), u monic
   deg d≤8, u | v²−(4f₉+1). Assert u=y ⇒ coords (1,0,0,1);
   u=y² ⇒ coords 0; planted-u0 sieve self-test (target signs
   set from u0, sieve must return u0). Any calibration failure
   stops the slot — sign/reciprocal confusion is the known
   silent failure.
3. Auxiliary conditions: primes ℓ∉S_fin={2,3,71,131,9311,
   32939,548201}, ℓ odd, f-side root r mod ℓ, ℓ dividing no
   ambient-coefficient denominator. ℓ<1000 first; if <64
   conditions, extend deterministically ℓ<2000, then <5000,
   until ≥64 or STOP and report count. Order decreasing ℓ;
   condition-list hash in every RESULT header. Do not borrow
   another curve's condition count.
4. Sieve rule per (ℓ,r): u(r)≡0 mod ℓ ⇒ unknown-pass (never
   reject); else legendre(u(r),ℓ) must equal
   legendre((−1)^d·α_{j,λ},ℓ) for ≥1 target j∈{1,2}, α_j
   evaluated mod ℓ at z=r⁻¹ (never formed exactly). 2-bit
   target mask; k=64 ⇒ false survivors negligible at all boxes.
   Ramified parity weak, after auxiliary: odd S primes target
   valuation parity 0; f=1 u(r0)≡0 unknown-pass only, no
   Legendre claim (in particular none at 3); P2 no condition.
   Norm/resultant test exact-stage only, never inner loop.
5. GP discipline for any generated GP: per-row assignments or
   function-wrapped main(), definitions-load toy RESULT before
   dispatch, `quit;`, missing RESULT = failure regardless of
   EXIT. (Paircheck void run is the measured precedent.)

## 3. Stages and caps (frozen; no in-slot extension)

Per `t9_d1_search_exec.md` + `t9_gamma_v2.md` queue contract:

- First slot: A-int + B1–B3 + E1, 8,175,095 tests, wall cap
  3600s, benchmark gate for B3 before its box opens.
  A-int: integer y∈[−10^6,10^6], exact square test on
  4f₉(y)+1; known hit y=0 only expected. A-int is a subset of
  stage A — "stage A done" after A-int is a false claim.
  A-rat (~10^12 pairs naive) is not designed; needs its own
  segmented-sieve + benchmark sheet before queueing.
- Later, separately priced: C1a/C1b/C2/D/E2; C/D ≤2h then
  escalation review with main/Jason. Candidates B/C: u monic
  2≤d≤8, coeffs in [−H,H], c0≠0 (coset reps mod ⟨d0⟩);
  per-degree count 2H·(2H+1)^{d−1}, counts quoted c0≠0.
- Venue: GitHub Actions heavy-slot, kind=python, inner timeout
  = stage cap, job timeout = cap + setup headroom only (never
  an inner-cap extension). Parallel per-target concurrency:
  independent stages may run on separate runners; same stage
  serializes. Local venue only under gate B+D (MemAvailable
  ≥1024 MiB + SwapFree ≥512 MiB at launch minute, logged).
  Runner GP is apt version ≠ local Sage-env 2.17.4; version
  rides the log.
- Outputs absent before launch (`test ! -e`, no overwrite, no
  `--force`); rerun = new dated suffix in log header. One
  heavy job per runner; deterministic merge if split by
  c_{d−1} (≤4 threads, main approval).

## 4. Acceptance (conjunctive; RESULT alone is never done)

Per stage slot: EXIT recorded (0/4/124 verbatim, never masked)
**and** RESULT line with stage, box, tests run, condition-list
hash, driver sha256, head sha, elapsed, peak RSS **and**
survivor export (JSON, string coefficients) **and** verifier
same slot recomputing coords of every claimed hit from the
pinned export. A hit counts only with coords ∈ {T1,T2}
recomputed independently; off-target hits exported labelled
OFF-TARGET with coords. Exhaustion RESULT states box exactly
and the §1 ceiling sentence; it licenses only the next priced
stage or the CT decision gate, nothing else.

On a verified T1/T2 hit, next work (not this sheet): pinned D1
record, driver/verifier generalisation to Γ=⟨D0,D1⟩ (no
hand-edited cond1), 4-coset halving diag+prod at repriced N
with Q-verifier, Coleman rows annihilating log D0 and log D1
(annihilator dim 6, p=5, six disks, α₀-unit/c_e Newton-polygon
gate, never j0 alone), Lean instantiation naming Γ. Standing
labels remain: GRH δ_class≤2 (δ_unit^hi=0 landed, δ_class
open; GS shave dead at t9) and theory fields B1/B2a/B2b/B3/
C1/C2. t9 is not closed by a D1 hit alone.

## 5. Do-not list

- No halving/cond2/Coleman queueing off the current export.
- No off-target class as cond1 repair; no exhaustion as
  nonexistence/r=2; no cap extension without new priced sheet
  / Jason decision; no A-rat queueing undesigned.
- No targets across a re-export; no cond1 quote without
  s=4=kerDim + GRH label; no 2026-12-19 cond1=1 quote.
- Nothing committed/pushed/submitted without Jason approval;
  driver + this sheet push together or not at all.

## Friction footer

- Trouble: paircheck gate sat behind a never-passing local
  memory gate while design sheets accumulated; when finally
  dispatched to GitHub, first run voided on GP multi-line
  top-level matrix parse-fail with EXIT:0 and no RESULT —
  readiness was sheet-shaped, not artefact-shaped, twice.
- Guessed: nothing numeric new. Targets, supports, boxes,
  caps, hashes, ceiling carried from `finish_t9.md`,
  `t9_d1_search_exec.md`, `t9_enlarged_gamma_plan.md` and the
  paircheck RESULT (GHA 50848701579) in parent context;
  driver absence and stage definitions checked against those
  sheets, not re-measured. No success probability asserted.
- Rule: generated GP ships per-row assignments (or wrapped
  main) + definitions-load toy RESULT before dispatch, and
  missing RESULT is failure at any EXIT; blocked-curve sheets
  open with gate-artefact existence + fresh venue/gate
  reading, and the next artefact after this sheet must be the
  pinned driver or a dated refusal — not another design sheet.
