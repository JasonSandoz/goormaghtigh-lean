# Apply: t9 search boxes (fill impl_t9_gen_search.py stubs)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted. Applies
`build_t9_gen_search.md` + `next_t9_enlarged_gamma.md` to the
landed skeleton `drafts/impl_t9_gen_search.py`
(sha256 `cac12c4f…cca1e` at writing; calibration
`CALIBRATE_OK aux=64 cond_hash=ed62d28dd5f85de4 d0Coords=1001
planted_u0=pass` EXIT:0). Stubs to fill, nothing else:
`stage_a_int()` :137, `stage_b(deg,H)` :138, `stage_e()` :139.

## State quotable whole (never shorten)

t9 v3 **GRH-conditional**, kerDim s=4/threshold 6/slack 2,
cond1=0, kerSigmaDim=1, ker σ=⟨v=(1,0,1,1)⟩,
d0Coords=(1,0,0,1), isoUsed=0, clgp order 2, verifier PASS,
export sha256 `7158fdee…21944`. Paircheck PASS GHA 50848701579
(`v_all_plus=1 d0_pattern_ok=1 calls=38`) ⇒ cond1=0 genuine;
Γ=⟨D0⟩ halving blocked. Repair iff coords(D1)∈{T1=(1,0,1,1),
T2=(0,0,1,0)}; off-target = finite-index exit, never repair.
Existence ceiling r∈{2,4} (GRH+Cl_S[2]=0+B2b); exhaustion is
evidence, never `NONE-EXIST`, never an r=2 proof.

## Fill order (each step: light self-test, then stop)

1. **Rename/install**: copy skeleton to `drafts/t9_gen_search.py`
   unchanged first; re-run calibration at new path, record new
   sha256 in header. Any calibration drift ⇒ STOP, do not fill
   boxes on a drifted driver. Pin asserts (export sha, supports
   col0{1,2} col1{3} col2{0,4} col3{1,5,6,8}, d0{2,5,6,8},
   T1/T2 supports) stay verbatim — refuse on drift, never
   re-derive targets silently.
2. **Exact-stage verifier first** (before any box): given
   candidate u (monic, deg d≤8, string coeffs), generated GP
   recomputes Mumford identity v²≡4f₉+1 (mod u) over Q and
   δ-coords from pinned export; per-row assignments or wrapped
   main(), `quit;`, definitions-load toy RESULT before dispatch,
   missing RESULT = failure at any EXIT. Toy gate: u=y ⇒
   (1,0,0,1), u=y² ⇒ 0, planted-u0 ⇒ its planted coords.
   α-sign convention re-verified here against u=y through the
   verifier same slot (planted test checks plumbing, not sign).
3. **A-int**: integer y∈[−10^6,10^6], exact square test on
   4f₉(y)+1 (Python integers, no float sqrt); expected known
   hit y=0 only. RESULT carries scanned count + hits; label
   `A-int`, never "stage A done" (A-rat undesigned, unqueued).
4. **B1/B2/B3**: u monic 2≤d≤8, coeffs in [−H,H], c0≠0,
   H=1,2,3; per-degree count 2H·(2H+1)^{d−1} quoted c0≠0.
   Sieve first (`sieve_mask`, 2-bit target mask, u(r)≡0 mod ℓ
   unknown-pass, (−1)^d applied, α_j at z=r⁻¹ mod ℓ), exact
   stage only on survivors. Benchmark gate before B3 box opens:
   measured tests/sec from B1/B2 recorded; if projection
   exceeds remaining cap, STOP and report — no in-slot cap
   extension, no silent box shrink.
5. **E1**: unit-exponent box [−1,1] (6561 tests), same
   sieve→exact chain, labelled E1.

First slot total: A-int+B1–B3+E1, 8,175,095 tests, wall cap
3600s frozen. Venue GHA heavy-slot kind=python, inner timeout
=3600, job timeout = cap+setup headroom only. Outputs absent
before launch (`test ! -e`, no overwrite/`--force`); rerun =
new dated suffix. Checkpoint per (stage,d,chunk) so a cap
expiry still exports scanned/survivors honestly.

## Acceptance (conjunctive)

Per slot: EXIT verbatim (0/4/124, never masked) **and** RESULT
(stage, box, tests run, cond-list hash, driver sha256, head
sha, elapsed, peak RSS) **and** survivor JSON (string coeffs)
**and** verifier same slot recomputing coords of every hit.
Hit counts only coords∈{T1,T2} independently recomputed;
off-target exported labelled OFF-TARGET with coords, stage
finished, then finite-index decision (never count=s saturation
shape at count 2<s=4). Exhaustion RESULT states box exactly +
ceiling sentence; licenses only next priced stage (C/D ≤2h
then review) or CT gate. Verified D1 ⇒ stop search, pinned D1
record (saturation UNKNOWN), driver/verifier generalise to
Γ=⟨D0,D1⟩ 4 cosets, cond2 repriced, Coleman p=5 annihilating
log D0+log D1 (dim 6, six disks, α₀-unit/c_e gate, never j0),
Lean field naming D1. t9 not closed by D1 alone: δ_class≤2 +
theory fields B1/B2a/B2b/B3/C1/C2 still owed.

## Do-not

No halving/cond2/Coleman off v3 export; no off-target as
repair; no exhaustion as nonexistence; no cap/box change
in-slot; no targets across a re-export; no cond1 quote without
s=4+GRH label; driver+sheet push together or not at all,
Jason approval for push/dispatch.

## Friction footer

- Trouble: readiness was sheet-shaped twice (memory gate, then
  GP parse-fail EXIT:0/no RESULT); skeleton now calibrates, but
  boxes are stubs — next artefact must be filled driver sha +
  toy-verifier RESULT, not another design sheet.
- Guessed: nothing numeric new; counts/caps/targets carried
  from build/next sheets, skeleton sha + stub lines measured
  at writing. No success probability asserted.
- Rule: exact verifier + toy gate land before any search box;
  benchmark before B3; RESULT+export+verifier same slot,
  missing RESULT = failure at any EXIT.
