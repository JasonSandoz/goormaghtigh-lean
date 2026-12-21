# next: t9 enlarged Γ (keep-going 2/10)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted. This is the
immediate next-step sheet after the paircheck gate landed; the
mathematics is pinned in `t9_enlarged_gamma_plan.md`, execution
in `t9_d1_search_exec.md`, ceilings in
`t9_enlarged_gamma_next.md` — none of it re-derived here.

## State quotable whole

t9 v3: **GRH-conditional** (certifyMode=0, clgpOrder=2 GRH,
certify EXIT:124 on record), kerDim s=4 / threshold 6 / slack 2,
cond1=0, kerSigmaDim=1, ker σ=⟨v⟩, v=(1,0,1,1),
d0Coords=(1,0,0,1), sigmaD0≠0, isoUsed=0, verifier PASS.
Export `t9_selmer_fast_v3.json` sha256 `7158fdee…21944`.

**Gate G-paircheck is now LANDED**: GHA heavy-slot run
50848701579, `RESULT t9_cond1_paircheck v_all_plus=1
d0_pattern_ok=1 calls=38`, EXIT:0 (fixed script; the earlier
run's GP syntax errors / missing RESULT counted as failure and
were repaired, per-row assignments). So cond1=0 is genuine,
not an exporter artefact, and the enlarged-Γ route is the live
t9 route. Paircheck PASS repairs nothing by itself: no D1 is
found, cond1 stays 0 for Γ=⟨D0⟩, no halving/cond2/Coleman row
queues off the v3 export.

Target, exact: Γ=⟨D0,D1⟩ repairs cond1 **iff**
coords(D1) ∈ {T1=v=(1,0,1,1), T2=v+d0=(0,0,1,0)} (ambient
supports {0,2,4,5,6,8} / {0,4}, α1=a0·a2·a4·a5·a6·a8,
α2=−a4; pure units, no S-prime generator). The other 12
Selmer classes outside span{d0} do not repair cond1; an
off-target hit is the finite-index/classical-Coleman exit,
never a cond1 claim. Existence not guaranteed: r∈{2,4} under
GRH+Cl_S[2]=0+B2b labels; if r=2 and im δ misses v, no D1
exists at any height and exhaustion is evidence, never proof.

## Next steps in order

1. **Build the driver** (blocking gate G-driver):
   `drafts/t9_gen_search.py` does not exist yet. Python prep +
   generated C per plan §6 / exec §0: pinned-JSON shape and
   support asserts (refuse on drift), calibration in-run
   (u=y ⇒ (1,0,0,1); u=y² ⇒ 0; planted-u0 sieve self-test),
   sieve per exec §2 (auxiliary ℓ∉S_fin root conditions,
   2-bit target mask, ramified-parity weak filters), exact
   stage via generated GP (`quit;`, RESULT required —
   missing RESULT = failure, GP exits 0 on syntax error).
   Record driver sha256 before any stage runs. Light prep;
   definitions-load / self-test only locally.
2. **First search slot** (exec stages, caps frozen):
   A (d=1 sweep, height ≤1e6) + B1 H=1 + B2 H=2 + B3 H=3
   (d=2..8, ~6.7M box) + E([−1,1] unit exponents, 6561) in
   one slot, benchmark-measured rate before any C-stage
   budget is promised. Venue: GHA heavy-slot (parallel
   per-target; local VM balloon leaves ~1.8 GiB effective).
   Output files absent before launch; checkpoint per
   (stage,d,chunk); RESULT line with scanned / survivors /
   target-hits / off-target-hits / budget status
   (`EXHAUSTED-BUDGET` ≠ `NONE-EXIST`).
3. **Route on outcome** (pre-registered, plan §5):
   - T1/T2 exact-verified hit (Mumford pair, v²≡4f₉+1 mod u
     over Q, δ-coords recomputed = T1/T2, export record with
     saturation UNKNOWN): stop search → step 4.
   - Off-target independent hit: finish current stage, export
     labelled OFF-TARGET, then finite-index branch decision
     (r=2-vs-4 gate: CT or second independent class; never
     borrow count=s saturation shape at count 2 < s=4).
   - B–E exhausted, nothing: escalate in order — C/D stages
     (≤2h combined before review, compiled sieve, chunk
     ≤3e8) → CT/image determination → park t9 (δ_class≤2
     route is independent and may change s; re-derive targets
     before searching if it does). No wider boxes without a
     new priced sheet; caps never silently extended.
4. **After D1** (plan §7): generalise halving driver/verifier
   to Γ=⟨D0,D1⟩ (cond1 check `ker σ ⊆ span{d0Coords,
   d1Coords}`, 4 cosets {0,D0,D1,D0+D1}, D1 record path+sha
   echoed verbatim; toy/calib re-run under enlarged Γ —
   ⟨D0⟩ toy PASS does not transfer). Cond2 RHS unchanged
   {0,sigmaD0}, Y recomputed over 4 cosets; diag price
   starts at N=1800, repriced from measured Lmax, prod
   N=ceil10(44+Lmax+15). Coleman p=5: rows annihilate
   log D0 **and** log D1, annihilator dim 6, six disks,
   α₀-unit / v5(c0)=0 gates per disk, never j0.
5. **Lean/docs**: cond1 field statement must name D1 (a
   Γ=⟨D0⟩-shaped field discharged with enlarged-Γ data is
   unsound labelling); one OBLIGATIONS row per gate invoked;
   GRH/clgp-2 labels travel with every t9 number; STATUS /
   plan / status sheet folded same turn as each RESULT.

Parallel note: R4b t9 certify diag (cap600) is a separate
δ_class slot, already dispatched on GHA; it neither gates
nor is gated by the D1 search, and a certify result changes
no cond1 label by itself.

## Acceptance

- Driver: sha pinned, shape/support asserts refuse on drift,
  calibration + planted-u0 self-test PASS in the same run
  before any stage; no stage from an unpinned driver.
- Search slot: RESULT + survivors/checkpoint export +
  provenance header (script sha, Selmer sha, stage params,
  sieve hash, tool/GP version) same slot; RESULT alone is
  not done; missing RESULT = failure regardless of EXIT.
- D1 claim: exact Mumford identity over Q + GP-recomputed
  δ-coords = T1 or T2 + export record; saturation stays
  UNKNOWN until separately certified.
- Ceilings quoted with any success: GRH-conditional,
  fake=true rests on Cl_S[2]=0+B2b, cond2/Coleman/Lean/LTS
  still owed after D1; t9 closure needs all of them plus
  δ_class≤2.

## Friction footer

- Slowed: paircheck gate sat unrun behind the local memory
  balloon while design sheets accumulated; GHA heavy-slot
  removed the gate, and the first dispatched script then
  failed on GP multi-line top-level literals with EXIT:0 and
  no RESULT — caught only by reading the log.
- Rule: generated GP ships per-row assignments (or
  function-wrapped main) plus a definitions-load toy RESULT
  before dispatch; acceptance is RESULT + export + verifier
  same slot, and missing RESULT is failure even at EXIT:0.
  Next t9 artefact must be the driver sha / first search
  RESULT log, not another design sheet.
