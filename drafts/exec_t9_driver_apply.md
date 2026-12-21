# Exec apply: t9 generator-search driver (install → verifier → boxes → dispatch)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted. This is the
main-held execution sequence applying `apply_t9_search_boxes.md`
+ `gate_t9_verifier_exec.md` to the landed skeleton
`drafts/impl_t9_gen_search.py`. It supersedes no cap, box, or
target; it only orders the apply so the next artefact is a
filled driver + toy-verifier RESULT log, not another sheet.

Measured at writing (re-measure at exec; drift = STOP):
skeleton sha256
`cac12c4f94d57564aa236277ca403e6d97fc5389b7608198b60aa878d40cca1e`,
stubs `stage_a_int()` :137, `stage_b(deg,H)` :138,
`stage_e()` :139, `drafts/t9_gen_search.py` **absent**,
calibration on record `CALIBRATE_OK aux=64
cond_hash=ed62d28dd5f85de4 d0Coords=1001 planted_u0=pass`.

## State quotable whole (never shorten)

t9 v3 **GRH-conditional**, kerDim s=4/threshold 6/slack 2,
cond1=0, kerSigmaDim=1, ker σ=⟨v=(1,0,1,1)⟩,
d0Coords=(1,0,0,1), isoUsed=0, clgp order 2, verifier PASS,
export `drafts/t9_selmer_fast_v3.json` sha256
`7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`.
Paircheck PASS GHA 50848701579 (`v_all_plus=1
d0_pattern_ok=1 calls=38`) ⇒ cond1=0 genuine; Γ=⟨D0⟩
halving blocked. Repair iff coords(D1)∈{T1=(1,0,1,1),
T2=(0,0,1,0)}; off-target = finite-index exit, never repair.
Existence ceiling r∈{2,4} (GRH+Cl_S[2]=0+B2b); exhaustion is
evidence, never `NONE-EXIST`, never an r=2 proof. A verified
D1 alone closes nothing: δ_class≤2 + theory fields
B1/B2a/B2b/B3/C1/C2 still owed; no LTS upload from this lane.

## Exec sequence (main-held; stop at first failure)

### 0. Preflight asserts (before touching anything)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/impl_t9_gen_search.py   # must equal cac12c4f…cca1e
test ! -e drafts/t9_gen_search.py        # absent, or STOP+report
sha256sum drafts/t9_selmer_fast_v3.json # must equal 7158fdee…21944
```

Any mismatch ⇒ STOP, record verbatim, do not "fix" pins to
match a drifted file and do not re-derive T1/T2/supports
silently. Targets are valid only against this export.

### 1. Install + recalibrate (byte-identical first)

```sh
cp drafts/impl_t9_gen_search.py drafts/t9_gen_search.py
python3 -u drafts/t9_gen_search.py --calibrate
```

Accept: EXIT:0 **and** exact RESULT shape `CALIBRATE_OK
aux=64 cond_hash=ed62d28dd5f85de4 d0Coords=1001
planted_u0=pass`. Missing RESULT = failure at any EXIT.
Only after this passes may the header be edited to record the
installed path + new sha256; pin asserts (export sha, kernel
col supports {1,2}/{3}/{0,4}/{1,5,6,8}, d0 {2,5,6,8}, T1
support {0,2,4,5,6,8}, T2 support {0,4}, S=[2,3,71,131,
9311,32939,548201]) stay verbatim.

### 2. Exact-stage verifier before any box

Add `verify_candidate(u_coeffs)` to the installed driver
only (skeleton stays as the calibration record):

- Input contract: monic u, deg d≤8, integer coeffs passed as
  strings to GP; no floats anywhere in the chain. Non-monic
  or d>8 ⇒ RESULT refusal line, rc≠0.
- Generated GP recomputes (a) Mumford identity
  v²≡4f₉+1 (mod u) over Q, f₉=y+…+y¹⁷, and (b) δ-coords
  from the pinned export, `(−1)^d` applied, α_j at z=r⁻¹,
  T2 sign −a₄ as in `SUPPORT`/mask code.
- GP discipline binding: per-row assignments or wrapped
  `main()`, no multi-line top-level literals, script ends
  `quit;`, definitions-load toy RESULT printed before any
  candidate is checked. GP exits 0 on syntax error, so
  missing RESULT = failure at any EXIT (paircheck first run
  voided exactly this way).

Toy gate (light, local, all four logged):

| case | required |
|---|---|
| u=y | coords (1,0,0,1) — α-sign anchor |
| u=y² | coords 0 |
| planted-u0 | its planted coords |
| mutated coeff in u=y | identity or coords change, never silently (1,0,0,1) |

Plus refusals: non-monic u, d>8, drifted export sha each
refused with RESULT line. The u=y case is load-bearing:
planted-u0 checks sieve plumbing, not the α-sign convention,
and no known D1 exists to check against. **No search box
opens until this gate passes in full.**

### 3. Fill boxes in order (light self-test after each)

1. **A-int**: integer y∈[−10⁶,10⁶], exact Python-integer
   square test on 4f₉(y)+1 (no float sqrt). Expected known
   hit y=0 only. RESULT carries scanned count + hits; label
   `A-int`, never "stage A done" (A-rat undesigned).
2. **B1/B2**: monic u, 2≤d≤8, coeffs in [−H,H], c₀≠0,
   H=1,2; per-degree count 2H·(2H+1)^{d−1}. Sieve first
   (`sieve_mask`, 2-bit mask, u(r)≡0 mod ℓ unknown-pass),
   exact verifier only on survivors.
3. **Benchmark gate before B3**: record measured tests/sec
   from B1/B2; project B3 (H=3) against remaining cap.
   Projection over cap ⇒ STOP+report. No in-slot cap
   extension, no silent box shrink, no H reduction relabelled
   as B3.
4. **B3** (H=3) only if benchmark gate passes.
5. **E1**: unit-exponent box [−1,1], 6561 tests, same
   sieve→exact chain, labelled E1.

CLI: unknown args refuse with RESULT line (skeleton
behaviour preserved); each stage flag names stage+box
exactly. Checkpoint per (stage,d,chunk) so cap expiry
exports scanned/survivors honestly instead of nothing.

### 4. Dispatch (first search slot)

First slot A-int+B1–B3+E1 = 8,175,095 tests, wall cap
**3600s frozen**. Venue GHA heavy-slot, kind=python,
target `drafts/t9_gen_search.py`, inner timeout 3600, job
timeout = cap + setup headroom only, per-target concurrency
(parallel with other targets OK). Preconditions: driver +
this sheet pushed together under Jason's authorised-queue
scope (report hash; no push = no dispatch, since the runner
checks out the pushed tree); outputs absent before launch
(`test ! -e`, no overwrite/`--force`); rerun = new dated
suffix, never reuse a slot's output names.

## Acceptance (conjunctive, per slot)

EXIT verbatim (0/4/124, never masked) **and** RESULT (stage,
box, tests run, cond-list hash, driver sha256, head sha,
elapsed, peak RSS) **and** survivor JSON (string coeffs)
**and** verifier same slot recomputing coords of every hit.
Parse artefact `slot.log`, never run conclusion alone;
missing RESULT = failure even at EXIT:0.

Routing, pre-registered:

- **Hit coords∈{T1,T2}**, independently recomputed ⇒ stop
  search, pinned D1 record (saturation UNKNOWN), generalise
  driver/verifier to Γ=⟨D0,D1⟩ 4 cosets, cond2 repriced,
  Coleman p=5 annihilating log D0+log D1 (dim 6, six disks,
  α₀-unit/c_e gate, never j0), Lean field naming D1. t9
  still not closed (see state ceiling).
- **Off-target hit** ⇒ exported labelled OFF-TARGET with
  coords, stage finished, then finite-index decision; never
  count=s saturation shape at count 2<s=4, never cond1
  repair.
- **Exhaustion** ⇒ RESULT states box exactly + ceiling
  sentence; licenses only next priced stage (C/D ≤2h then
  review) or CT gate. Never `NONE-EXIST`.
- **EXIT:124 / checkpoint partial** ⇒ scanned/survivors as
  exported, expiry recorded as expiry; no cap raise in-slot
  or by relaunch under a new name without a fresh decision.

## Do-not

No halving/cond2/Coleman off the v3 export; no box before
the toy gate; no benchmark-free B3; no cap/box/target change
in-slot; no targets carried across a re-export; no cond1
quote without s=4 + GRH label; no hand-edited survivor JSON;
driver+sheet push together or not at all.

## Friction footer

- Trouble: t9 readiness was sheet-shaped twice (never-passing
  local memory gate, then GP multi-line-literal void at
  EXIT:0/no RESULT); skeleton calibrates but boxes are stubs,
  and three sheets (build/apply/gate) now precede the filled
  driver. This exec sheet is the last sheet in this lane
  before code.
- Guessed: nothing numeric new — caps/boxes/counts/targets
  carried verbatim from build/apply/gate sheets; skeleton
  sha, stub lines, and absence of `t9_gen_search.py` measured
  at writing. No success probability asserted; r∈{2,4}
  ceiling stands.
- Rule applied: preflight sha asserts → byte-identical
  install+recalibrate → verifier+toy gate (u=y sign anchor,
  negative controls) as hard precondition → boxes in order
  with benchmark gate before B3 → conjunctive acceptance
  parsed from `slot.log`. Measure: next t9 artefact must be
  filled driver sha + toy-verifier RESULT log; if another
  sheet precedes it, prune this lane's sheet step and staff
  the driver directly.
