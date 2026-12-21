# Gate exec: t9 exact-stage verifier (before any search box)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted. Exec card for
step 2 of `apply_t9_search_boxes.md` (exact-stage verifier first,
before A-int/B/E1 boxes), applying `build_t9_gen_search.md` +
`next_t9_enlarged_gamma.md` to `impl_t9_gen_search.py`
(sha256 `cac12c4f…cca1e`, calibration `CALIBRATE_OK aux=64
cond_hash=ed62d28dd5f85de4 d0Coords=1001 planted_u0=pass`).

## State quotable whole (never shorten)

t9 v3 **GRH-conditional**, kerDim s=4/threshold 6/slack 2,
cond1=0, kerSigmaDim=1, ker σ=⟨v=(1,0,1,1)⟩,
d0Coords=(1,0,0,1), isoUsed=0, clgp order 2, verifier PASS,
export sha256 `7158fdee…21944`. Paircheck PASS GHA 50848701579
(`v_all_plus=1 d0_pattern_ok=1 calls=38`) ⇒ cond1=0 genuine;
Γ=⟨D0⟩ halving blocked. Repair iff coords(D1)∈{T1=(1,0,1,1),
T2=(0,0,1,0)}; off-target = finite-index exit, never repair.
Existence ceiling r∈{2,4} (GRH+Cl_S[2]=0+B2b); exhaustion is
evidence, never `NONE-EXIST`, never an r=2 proof. Verifier PASS
here closes nothing: it only licenses opening search boxes.

## Exec order (main-held; stop at first failure)

1. **Install+recalibrate**: copy skeleton to
   `drafts/t9_gen_search.py` unchanged; re-run calibration at
   new path; record new sha256 in header. Drift ⇒ STOP, fill
   nothing on a drifted driver. Pin asserts verbatim (export
   sha, supports col0{1,2} col1{3} col2{0,4} col3{1,5,6,8},
   d0{2,5,6,8}, T1/T2 supports) — refuse on drift, never
   re-derive targets silently.
2. **Write verifier** `verify_candidate(u)` in the driver:
   input u monic, deg d≤8, string coeffs (no floats anywhere);
   generated GP recomputes (a) Mumford identity v²≡4f₉+1
   (mod u) over Q, (b) δ-coords from the pinned export.
   GP discipline binding: per-row assignments or wrapped
   `main()`, script ends `quit;`, definitions-load toy RESULT
   before any dispatch, missing RESULT = failure at any EXIT
   (GP exits 0 on syntax error — paircheck first run voided
   exactly this way). Sign `(−1)^d` applied; α_j at z=r⁻¹.
3. **Toy gate (light, local)**: u=y ⇒ coords (1,0,0,1);
   u=y² ⇒ 0; planted-u0 ⇒ its planted coords. α-sign
   convention re-verified against u=y through the verifier in
   this same step — planted test checks plumbing, not sign;
   no known D1 exists to check against, so u=y is the sign
   anchor and must pass before any box opens.
4. **Negative controls**: mutated coeff in u=y ⇒ identity or
   coords change (never silently (1,0,0,1)); non-monic u and
   d>8 refused with RESULT refusal line, rc≠0; drifted export
   sha refused. Each control logged, not asserted from memory.
5. **Only then** fill boxes in apply-sheet order: A-int
   (y∈[−10^6,10^6], exact integer square test, expected hit
   y=0 only, labelled `A-int` never "stage A done") →
   B1/B2 (H=1,2) → benchmark gate (measured tests/sec; B3
   projection over remaining cap ⇒ STOP+report, no in-slot
   extension, no silent shrink) → B3 (H=3) → E1 ([−1,1],
   6561 tests). Sieve first (2-bit mask, u(r)≡0 unknown-pass),
   exact verifier only on survivors.

## Dispatch (first search slot, after toy gate PASS)

First slot A-int+B1–B3+E1 = 8,175,095 tests, wall cap 3600s
frozen. Venue GHA heavy-slot kind=python, inner timeout=3600,
job timeout = cap+setup headroom only, per-target concurrency
(parallel with other targets OK). Outputs absent before launch
(`test ! -e`, no overwrite/`--force`); rerun = new dated
suffix. Checkpoint per (stage,d,chunk) so cap expiry exports
scanned/survivors honestly. Push of driver+verifier needs
Jason approval scope as with prior GHA wrappers (continuing
authorised queue; report hash).

## Acceptance (conjunctive, per slot)

EXIT verbatim (0/4/124, never masked) **and** RESULT (stage,
box, tests run, cond-list hash, driver sha256, head sha,
elapsed, peak RSS) **and** survivor JSON (string coeffs)
**and** verifier same slot recomputing coords of every hit.
Parse artefact `slot.log`, never run conclusion alone.
Hit counts only coords∈{T1,T2} independently recomputed;
off-target exported labelled OFF-TARGET with coords, stage
finished, then finite-index decision (never count=s shape at
count 2<s=4). Exhaustion RESULT states box exactly + ceiling
sentence; licenses only next priced stage or CT gate.
Verified D1 ⇒ stop search, pinned D1 record (saturation
UNKNOWN), generalise driver/verifier to Γ=⟨D0,D1⟩ 4 cosets,
cond2 repriced, Coleman p=5 annihilating log D0+log D1
(dim 6, six disks, α₀-unit/c_e gate, never j0), Lean field
naming D1. t9 not closed by D1 alone: δ_class≤2 + theory
fields B1/B2a/B2b/B3/C1/C2 still owed; no LTS upload.

## Friction footer

Trouble: sheet-shaped readiness twice on t9 (memory gate, then
GP multi-line literal void at EXIT:0/no RESULT); calibration
PASS checks sieve plumbing but not α-sign vs a known point.
Rule applied here: verifier+toy gate (incl. u=y sign anchor and
negative controls) is a hard precondition for opening any
search box; generated GP ships per-row + definitions-load toy
RESULT; missing RESULT = failure at any EXIT. Measure: next t9
artefact must be filled driver sha + toy-verifier RESULT log,
not another sheet; if a third sheet precedes it, prune this
lane's sheet step and staff the driver directly.
