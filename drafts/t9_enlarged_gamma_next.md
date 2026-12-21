# t9 enlarged-Γ / generator route — next design, genuine ceilings (H2 swarm44 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet is
the **next-step design** on top of `t9_enlarged_gamma_plan.md`
(mathematics/targets) and `t9_d1_search_exec.md` (exact stages
A–E): it fixes execution order, decision points, and — the point
of the sheet — the **genuine ceilings** of the route, i.e. what
even complete success does *not* buy. No class is claimed found,
no rank claimed, no slot launched here.

Checked on disk at writing: `drafts/pari_t9_paircheck.log` absent,
`drafts/t9_gen_search.py` absent. Both gates below are therefore
still blocking, exactly as `coleman_remaining.md` §3 recorded;
"priced/spec'd" must not be quoted as "ready".

## 0. Standing state (quotable only whole)

**t9 v3 cond1=0 at s=4=kerDim, kerDim 4 / threshold 6 / slack 2,
kerSigmaDim=1, GRH-conditional (certifyMode=0, certify EXIT:124
on record, clgp order 2), isoUsed=0, verifier PASS (0 errors /
2 warnings)** (`pari_20261220_t9_selmer_v3.log` EXIT:0,
`t9_selmer_fast_v3.json` sha256 `7158fdee…21944`,
`t9_v3_verify.log`). Adjudicated **genuine**
(`t9_cond1_adjudication.md`): ker σ = ⟨v⟩, v=(1,0,1,1),
d0Coords=(1,0,0,1), σ(d0)≠0 (weight 4), so d0 ∉ ker σ and
ker σ ⊄ ⟨d0⟩ in the strong form. The 2026-12-19 cond1=1 was
void (σ restricted to ⟨d0⟩, s=1), not contradicted; basis /
candidate-pool / exporter artefact hypotheses are ruled out.
Family context: t9 is the sole cond1=0 among measured curves
(`cond1_family_complete_next.md`, t18 since landed cond1=1 per
`status_2217.md` fold) — a single-curve repair, not a
family-wide hazard, and the only measured curve with nontrivial
clgp. That correlation is one positive; it explains nothing yet
and must not be used to predict search success.

Consequences already in force: no t9 halving/cond2/Coleman row
queues off this export; stale cond1=1 shorthand
(`branchA_t9t10_export_queue.md:26`, `lts_coleman_p5_bridge.md:24`,
`lts_packaging_plan.md:29`) is struck on next docs fold-in.

## 1. The route in one paragraph

Enlarge Γ = ⟨D0, D1⟩. Cond1 repairs **iff**
coords(D1) ∈ {T1=v=(1,0,1,1), T2=v+d0=(0,0,1,0)} (ambient
supports {0,2,4,5,6,8} / {0,4}, α1=a0·a2·a4·a5·a6·a8,
α2=−a4; pure units, no S-prime generator). The other 12 Selmer
classes outside span{d0} do **not** repair cond1 — an off-target
hit is a different success exit (finite-index/classical Coleman,
§5), never a cond1 claim. If D1 lands, cond2's RHS is unchanged
(π₂(Γ)={0,sigmaD0}, since σ(v)=0) but Y must be recomputed over
4 Γ/2Γ cosets {0,D0,D1,D0+D1}; Coleman rows must annihilate
log D0 **and** log D1 (annihilator dim g−2=6, p=5 six disks).
Search design (sieve, stages, exact verification) is already
pinned in plan §§2–6 / exec §§1–4 and is not re-derived here.

## 2. Genuine ceilings — read before staffing anything

These are ceilings, not risks to be managed away. Each caps what
a quotable claim can say even if every slot below succeeds.

### 2.1 Mathematical ceiling: existence is not guaranteed

Under the standing labels (GRH + Cl_S[2]=0 + B2b, so fake=true,
s=4), Cassels–Tate parity gives r ∈ {2,4} (r≥1, s−r even).

- r=4 ⇒ δ(J(Q)/2J(Q)) = all of Sel, a D1 with coords v exists —
  at **unknown height**. Existence gives no box; every stage
  bound is a budget, not a completeness claim.
- r=2 ⇒ the image is a 2-dim isotropic subspace containing
  d0Coords; it may miss v, in which case **no D1 exists at any
  height** and enlarged-Γ Stoll is dead for t9 outright. The
  consolation is real but different: one extra class then gives
  rank-2 finite index and classical Coleman true-Ann closes
  without Stoll (§5.1) — provided r=2 is certified, which is
  itself a gate (CT/image computation or a second independent
  class; naive Hilbert product is reciprocity-zero, Fisher local
  symbols needed, no PARI implementation in repo, Magma is a
  Jason licence decision, no licence on record).

So the search has a hard ceiling: **exhaustion of any finite
box set is evidence, never proof** — of nonexistence, of r=2,
or of r=2-misses-v. RESULT status vocabulary already enforces
this (`EXHAUSTED-BUDGET` ≠ `NONE-EXIST`); no summary may upgrade
it. Conversely a T1/T2 hit proves existence of that class only;
it does not determine r, saturation, or finite index, and none
is needed for the Stoll exit — do not claim them anyway.

### 2.2 Epistemic ceiling: GRH / clgp-2 / B2a labels travel

cond1=0, kerDim=4, s=4, and the very existence of v as a Selmer
direction are GRH-conditional (uncertified bnfinit, clgp order
2; t9 certify full+quotient+diag all EXIT:124 on record — do
not silently extend caps; longer certify is a Jason
machine-commitment decision). fake=Selmer rests on Cl_S[2]=0 +
THEORY-BRIDGE-B2b; the σ pairing identification rests on
B2a/Stoll-S1a (Gram path, g0ok=1). A found D1 is exact data
(Mumford pair + exact coords), but its cond1 interpretation
inherits every label above. Enlarged Γ upgrades none of them.
GRH removal at t9 runs through the independent δ≤slack=2 route
(`grh_delta_c13_t9.md`, `grh_delta_t9t10_next.md`); if that ever
changes s, §1 targets are re-derived from the new export before
any further search — target vectors do not travel across exports.
Paircheck (§3, Gate 1) upgrades pairing values to raw-Hilbert
strength; it never touches the GRH label.

### 2.3 Computational ceiling: boxes, throughput, A-rat

- Stage boxes are exact and capped (exec §3): first slot
  A-int+B1–B3+E1 = 8,175,095 tests; C1a 19,487,160; C1b
  194,871,710; C2 chunks ≤85,766,100; D rows pre-gcd ≤3×10^8
  per (m,H); E2 shell 768,128. C/D combined ≤2h before
  escalation review (plan §5). No wider boxes without a new
  priced sheet; expiry = record + diagnose, never extend.
- Throughput is unmeasured until the benchmark gate runs
  (synthetic 10^7 box; B3 launches only if rate ≥4804/s predicts
  B3 ≤1200s). Compiled sieve required beyond B3. 1 thread,
  `nice -n 10`, one heavy job machine-wide; ≤4 threads only
  machine-idle + main approval, split by c_{d−1}, deterministic
  merge. Restart exposure applies (no resume claim without
  checkpoint proof; checkpoint per (stage,d,chunk) is in the
  design, its survival is measured, not assumed).
- **A-rat is not designed.** Plan stage A (y=a/b, height ≤10^6)
  is ~10^12 pairs naive; exec split off A-int (2,000,001 values)
  and A-rat needs its own segmented-sieve design + benchmark
  sheet before queueing. "Stage A done" after A-int is a false
  claim; report the A-int bound. A d=1 hit beyond y=0 would be
  a finding in itself, recorded separately.
- Sieve strength at t9 is weaker than C13's by structure: pure-
  unit targets give only weak ramified-parity unknown-pass
  conditions (no 1/p kill conditions, no Legendre claim at 3);
  the 64 auxiliary conditions carry the filtering
  (~2N/2^64 false survivors) and their availability below
  ℓ=1000 must be recomputed for t9's polynomial in prep —
  C13's count does not transfer; short list ⇒ extend bound
  deterministically or STOP, never search short.

### 2.4 Downstream ceiling: D1 ≠ t9 closed

Even on a T1/T2 hit, t9 still owes, in order: (i) halving
driver/verifier generalisation (cond1 check becomes
kerSigma ⊆ span{d0Coords,d1Coords} with D1 record as pinned
input — path+sha echoed, no hand-edited cond1; 4-coset halving
recursion; D1 and D0+D1 Mumford data at 2-adic precision;
toy/calib re-run under enlarged Γ — a ⟨D0⟩ toy PASS does not
transfer); (ii) cond2 diag+prod at repriced N (halving sheet
N=1800/T=44 is a starting price, not inherited: 4 cosets
roughly double tree work and may move Lmax/depth; prod formula
ceil10(44+Lmax+15) stands); (iii) Coleman p=5 rows annihilating
two logs, six-disk gates, Sage genus-8 cost measured, not
promised from t6; (iv) Lean instantiation with Γ=⟨D0,D1⟩ named
in the cond1 field (a ⟨D0⟩-shaped field discharged with
enlarged-Γ data is unsound labelling), obligations row per gate,
labels travelling; (v) GRH removal / theory fields / true-Ann
assembly as for every curve. Estimate language follows
`estimate_rejudge18_20261220.md` §4: paircheck PASS small,
D1 hit +~2–3, exhaustion −~2–3 — judgement, pre-registered, not
a result; this sheet itself moves no estimate.

## 3. Execution order (main-serialized; nothing beside a gate)

1. **Gate 1 — paircheck (light, first).** Spec
   `t9_paircheck_sheet.md`: raw `nfhilbert`, 38 calls, cap 300s,
   acceptance `RESULT t9_cond1_paircheck v_all_plus=1
   d0_pattern_ok=1 calls=38` + EXIT:0 in
   `drafts/pari_t9_paircheck.log`. Pass ⇒ cond1=0 genuine modulo
   GRH ambient + B2a identification of σ itself; proceed.
   Any α_v sign −1 (or d0-pattern failure) ⇒ Gram/coordinate
   bug, v3 Σ withdrawn, σ rerun via legacy `sigStage` nfhilbert
   path, **this sheet and the exec sheet void until then** — no
   search spend on a withdrawn Σ. This is the cheapest slot in
   the whole t9 route and the critical path; it queues ahead of
   heavier rollout slots on value-per-minute, main's call.
2. **Gate 2 — driver build + pin.** Main creates
   `drafts/t9_gen_search.py` (Python prep + generated C, plan §6
   shape), records sha256 in the run log before any stage.
   Prep asserts Gate-0 shape from the pinned JSON (s=4=kerDim,
   kernelBasis supports col0{1,2} col1{3} col2{0,4}
   col3{1,5,6,8}, d0 {2,5,6,8}, T1/T2 pure-unit supports),
   collects ≥64 auxiliary conditions (hash recorded), and runs
   calibration in-run before searching: u=y ⇒ (1,0,0,1),
   u=y² ⇒ 0, planted-u0 sieve self-test. Refusal on shape drift
   is correct behaviour. If E1 modular-coords is not in the
   pinned driver, main records **before launch** that E1 moves
   to slot 2; no mid-slot improvisation.
3. **First search slot** (exec §5 verbatim): self-test +
   benchmark (caps 300s each), benchmark gate decides B3,
   then A-int (600s), B1 (300s), B2 (600s), B3 (1800s), E1
   (900s), exact-verify all survivors (1800s); total wall cap
   3600s, one heavy job, outputs absent before launch, no
   overwrite/`--force`, rerun = new dated suffix. Acceptance
   per stage conjunctive: EXIT:0 **and**
   `RESULT t9_d1 stage=<S> scanned=<n> survivors=<n>
   target_hits=<n> offtarget_hits=<n> s=4 cond1=0 GRH=1
   status=<EXHAUSTED|EXHAUSTED-BUDGET>` with scanned exactly
   the exec §3 box count. Short scanned + EXHAUSTED = driver
   bug, slot failed, no conclusion.
4. **Later slots, in order, each separately priced from the
   measured rate:** C1a → C1b → C2 chunks → D rows (all H=1
   m=2..8, then H=2) → E2. C/D ≤2h combined, then escalation
   review (§5) before any further box. A-rat only after its
   own design sheet. Exact verification (exec §4) precedes any
   hit claim at every stage: Mumford identity over Q, GP
   δ-coords = T1/T2 exactly (even exponents outside S_K
   asserted), export record with Selmer sha + sieve hash +
   saturation UNKNOWN.

## 4. Decision points inside the search

- **T1/T2 exact-verified:** stop search (finish exact
  verification of collected survivors only). Route switches to
  §2.4 downstream list; first downstream slot is driver/
  verifier generalisation + toy/calib under Γ=⟨D0,D1⟩, not a
  halving run. Quote: "D1 found, coords T1/T2, cond1 repairs
  under enlarged Γ — GRH-conditional, cond2/Coleman/Lean owed",
  never "t9 closed".
- **Off-target independent hit:** do not stop mid-stage (a
  target may sit in the same box); finish the stage, then §5.1
  branch decision with both data points. Keep/export the class
  labelled OFF-TARGET; discarding it wastes the second exit.
- **Second off-target, independent of first and D0:** r=4
  territory modulo labels ⇒ target existence guaranteed (height
  still unknown); raise budget priority, queue C1a next, and
  widening targets to full-generator Coleman (§5.3) enters the
  decision set.
- **First slot / B–E exhausted, nothing:** evidence only
  (§2.1). Escalate §5 in order; do not rerun wider boxes
  without a new priced sheet and a stated reason the new box
  changes the odds (height distribution guess labelled as such).
- **Any gate/calibration/assertion failure:** stop, report
  verbatim, no σ/cond1 conclusion beyond v3-export strength.

## 5. Fallbacks if the search misses (ordered, decision points)

1. **Off-target class in hand → finite-index Coleman.**
   Γ′=⟨D0,D′⟩: if r=2, finite index, classical Chabauty
   (annihilator dim 6) with **no Stoll at all** — but the
   finite-index claim needs r=2 certified (parity + s=4 true,
   labels travelling) and the index/saturation argument written
   out (count 2 < s=4; the C13 count=s shape does not borrow).
   If r=4, Γ′ is infinite index and its annihilator rows are
   false data. r=2-vs-4 is a gate, not a footnote: CT/image
   computation or a second independent class decides it.
2. **CT / image determination before more search spend.**
   im(δ) or CT rank (s−r: 2 if r=2, 0 if r=4) says whether v
   is in the image at all. Fisher-formula implementation is a
   research task, timeboxed as a gate; Magma = Jason licence
   decision. This is the only route that can convert exhaustion
   from evidence into a decision.
3. **Full-generator Coleman (r=4 case).** Three extra
   independent classes total; targets widen to all 14 classes
   outside span{d0}, then outside span of found. Sieve/driver
   generalise by mask width only, repriced as a new sheet.
4. **Park t9.** 4-descent/Sha[2] (no Magma — parked), GRH
   removal via δ≤slack=2 (independent of cond1; may change s
   and void §1 targets — re-derive first). Parking t9 blocks no
   other Branch A curve; record cond1-genuine/kerSigmaDim=1/
   wrong-generator shape as the σ-heuristic data point it is.

## 6. Do-not list (t9-specific)

- No cond1 quote without `s=4=kerDim` + GRH label in the same
  sentence; no resurrection of the void s=1 cond1=1.
- No "extra generator found ⇒ cond1 fixed" for off-target
  classes; only T1/T2 repair cond1 (§1).
- No exhaustion-as-proof, no `NONE-EXIST`, no "stage A done"
  for A-int, no silent cap extension (search, certify, or
  paircheck), no search beside/behind a failed paircheck.
- No halving/cond2/Coleman queueing off the current export;
  no Coleman export for t9 before the rescue exit (Stoll
  enlarged-Γ vs finite-index) is known — the annihilation
  target differs between exits.
- Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: the route is fully spec'd at three levels (plan,
  exec, paircheck sheet) yet both gate artefacts are absent on
  disk, so every queue sheet reads "t9 priced" while the actual
  critical path is a 300s light GP job with no slot. Spec depth
  is masking execution debt; §2.4 shows the same pattern
  downstream (driver generalisation priced in prose, unbuilt).
- Guessed: nothing numeric new — box counts, caps, and targets
  are carried from plan/exec/adjudication; r∈{2,4} parity
  reading under fake=true labels; estimate deltas quoted from
  rejudge18 §4 as judgement. Ceilings in §2 are structural
  (existence/labels/boxes/downstream), not forecasts.
- Rule: a rescue sheet must state gate-artefact existence
  (checked on disk, dated) next to every gate and name the
  route's ceilings in the same sheet that prices it — otherwise
  "next step" sheets accumulate while the cheapest blocking
  slot never runs, and success gets quoted past what it buys.
  Measure: next t9 sheet opens with paircheck RESULT or driver
  sha, not another design layer. Prune this sheet into the
  exec sheet once Gate 1 lands.
