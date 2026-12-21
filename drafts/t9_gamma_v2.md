# t9 enlarged-Γ route v2 — queue contract and cond1=0 ceilings (H2 swarm46 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted; generator and
bridge Lean untouched. This v2 **supersedes
`t9_enlarged_gamma_next.md` as the queue-facing sheet**; it does
not re-derive the mathematics (`t9_enlarged_gamma_plan.md`), the
search boxes (`t9_d1_search_exec.md`), or the paircheck
(`t9_paircheck_sheet.md`). Its job is narrower: fix what may be
queued, in what order, what each outcome licenses one to say, and
where the route's hard ceilings sit. No class is claimed found,
no rank claimed, no slot launched here.

Checked on disk at writing: `drafts/pari_t9_paircheck.log`
absent, `drafts/t9_gen_search.py` absent — unchanged since the
swarm44 sheet. Both gates below are still blocking. "Priced /
spec'd" must not be quoted as "ready", and **no v3 design sheet
is to be written until at least one gate artefact exists on
disk** (§7); further design layers are now the failure mode, not
the remedy.

## 0. Verdict in one paragraph

t9 is a single-curve repair problem, not a family hazard: the
sole measured cond1=0, with a genuine extra ker-σ direction
that the standing generator D0 does not span. Enlarging
Γ = ⟨D0, D1⟩ repairs cond1 **iff** D1 has Selmer coordinates
T1 = v = (1,0,1,1) or T2 = v + d0 = (0,0,1,0). Everything else
— the other 12 Selmer classes outside span{d0}, any amount of
box exhaustion, any downstream preparation — either buys a
different exit or buys nothing quotable. The cheapest blocking
slot in the whole route is the 300s paircheck; until it runs,
all search spend is spend on an uncertified Σ.

## 1. Pinned state (quotable only whole)

**t9 v3 cond1=0 at s=4=kerDim, kerDim 4 / threshold 6 /
slack 2, kerSigmaDim=1, GRH-conditional (certifyMode=0, certify
EXIT:124 on record, clgp order 2), isoUsed=0, verifier PASS
(0 errors / 2 warnings)** (`pari_20261220_t9_selmer_v3.log`
EXIT:0, `t9_selmer_fast_v3.json` sha256 `7158fdee…21944`,
`t9_v3_verify.log`). Adjudicated **genuine**
(`t9_cond1_adjudication.md`): ker σ = ⟨v⟩, v=(1,0,1,1),
d0Coords=(1,0,0,1), σ(d0)≠0 (weight 4), so d0 ∉ ker σ and
ker σ ⊄ ⟨d0⟩ in the strong form. The 2026-12-19 cond1=1 was
void (σ restricted to ⟨d0⟩, s=1), not contradicted; basis /
candidate-pool / exporter artefact hypotheses are ruled out.
t9 is the only measured curve with nontrivial clgp; that
correlation with cond1=0 is one positive, explains nothing yet,
and must not be used to predict search success.

Targets, exact: T1 ambient support {0,2,4,5,6,8},
α1 = a0·a2·a4·a5·a6·a8; T2 support {0,4}, α2 = −a4. Pure units;
no S-prime generator is involved. If D1 lands, cond2's RHS is
unchanged (π₂(Γ) = {0, sigmaD0}, since σ(v)=0) but Y must be
recomputed over the 4 Γ/2Γ cosets {0, D0, D1, D0+D1}, and
Coleman rows must annihilate log D0 **and** log D1
(annihilator dim g−2 = 6, p=5, six disks).

## 2. Ceilings — what complete success does not buy

These are ceilings, not risks. Each caps the quotable claim
even if every slot in §3 succeeds.

### 2.1 Existence ceiling (mathematical)

Under the standing labels (GRH + Cl_S[2]=0 + B2b, so fake=true,
s=4), Cassels–Tate parity gives r ∈ {2,4} (r≥1, s−r even).

- r=4 ⇒ δ(J(Q)/2J(Q)) is all of Sel; a D1 with coords v exists
  at **unknown height**. Existence gives no box; every stage
  bound is a budget, not a completeness claim.
- r=2 ⇒ the image is a 2-dim isotropic subspace containing
  d0Coords; it may miss v, in which case **no D1 exists at any
  height** and enlarged-Γ Stoll is dead for t9 outright. The
  consolation is a different exit: one extra class then gives
  rank-2 finite index and classical Coleman true-Ann closes
  without Stoll — provided r=2 is certified, itself a gate
  (CT/image computation or a second independent class; naive
  Hilbert product is reciprocity-zero, Fisher local symbols
  needed, no PARI implementation in repo, Magma is a Jason
  licence decision, no licence on record).

Consequence: **exhaustion of any finite box set is evidence,
never proof** — of nonexistence, of r=2, or of r=2-misses-v.
`EXHAUSTED-BUDGET` ≠ `NONE-EXIST`; no summary may upgrade it.
Conversely a T1/T2 hit proves existence of that class only; it
does not determine r, saturation, or finite index, and none is
needed for the Stoll exit — do not claim them anyway.

### 2.2 Label ceiling (epistemic)

cond1=0, kerDim=4, s=4, and the existence of v as a Selmer
direction are GRH-conditional (uncertified bnfinit, clgp order
2; t9 certify full+quotient+diag all EXIT:124 — do not silently
extend caps; longer certify is a Jason machine-commitment
decision). fake=Selmer rests on Cl_S[2]=0 + THEORY-BRIDGE-B2b;
the σ pairing identification rests on B2a/Stoll-S1a (Gram path,
g0ok=1). A found D1 is exact data (Mumford pair + exact
coords), but its cond1 interpretation inherits every label.
Enlarged Γ upgrades none of them. Paircheck upgrades pairing
values to raw-Hilbert strength; it never touches the GRH label.
GRH removal at t9 runs through the independent δ≤slack=2 route
(`grh_delta_c13_t9.md`, `grh_delta_t9t10_next.md`); if that ever
changes s, §1 targets are re-derived from the new export before
any further search — **target vectors do not travel across
exports**.

### 2.3 Budget ceiling (computational)

- Stage boxes are exact and capped (exec §3): first slot
  A-int+B1–B3+E1 = 8,175,095 tests; C1a 19,487,160; C1b
  194,871,710; C2 chunks ≤85,766,100; D rows pre-gcd ≤3×10^8
  per (m,H); E2 shell 768,128. C/D combined ≤2h before
  escalation review. No wider boxes without a new priced sheet
  stating why the new box changes the odds (height-distribution
  guess labelled as such); expiry = record + diagnose, never
  extend.
- Throughput is unmeasured until the benchmark gate runs
  (synthetic 10^7 box; B3 launches only if rate ≥4804/s predicts
  B3 ≤1200s). Compiled sieve required beyond B3. One thread,
  `nice -n 10`, one heavy job machine-wide; ≤4 threads only
  machine-idle + main approval, split by c_{d−1}, deterministic
  merge. No resume claim without checkpoint proof.
- **A-rat is not designed.** Plan stage A (y=a/b, height ≤10^6)
  is ~10^12 pairs naive; exec split off A-int (2,000,001
  values). A-rat needs its own segmented-sieve design +
  benchmark sheet before queueing. "Stage A done" after A-int is
  a false claim; report the A-int bound.
- Sieve strength at t9 is weaker than C13's by structure:
  pure-unit targets give only weak ramified-parity unknown-pass
  conditions (no 1/p kill conditions, no Legendre claim at 3);
  the 64 auxiliary conditions carry the filtering
  (~2N/2^64 false survivors) and their availability below
  ℓ=1000 must be recomputed for t9's polynomial in prep —
  C13's count does not transfer; short list ⇒ extend bound
  deterministically or STOP, never search short.

### 2.4 Downstream ceiling (D1 ≠ t9 closed)

Even on a T1/T2 hit, t9 still owes, in order: (i) halving
driver/verifier generalisation (cond1 check becomes
kerSigma ⊆ span{d0Coords, d1Coords} with the D1 record as
pinned input — path+sha echoed, no hand-edited cond1; 4-coset
halving recursion; D1 and D0+D1 Mumford data at 2-adic
precision; toy/calib re-run under enlarged Γ — a ⟨D0⟩ toy PASS
does not transfer); (ii) cond2 diag+prod at repriced N (the
⟨D0⟩ halving price N=1800/T=44 is a starting point, not
inherited: 4 cosets roughly double tree work and may move
Lmax/depth; prod formula ceil10(44+Lmax+15) stands);
(iii) Coleman p=5 rows annihilating two logs, six-disk gates,
Sage genus-8 cost measured, not promised from t6; (iv) Lean
instantiation with Γ=⟨D0,D1⟩ named in the cond1 field (a
⟨D0⟩-shaped field discharged with enlarged-Γ data is unsound
labelling), obligations row per gate, labels travelling;
(v) GRH removal / theory fields / true-Ann assembly as for
every curve. None of (i)–(v) is to be **built** before a hit;
only the interface in §5 is pinned now, so a hit does not
strand on format decisions.

### 2.5 Claim ceiling (the one that gets violated in summaries)

| Outcome | Licensed claim | Forbidden upgrade |
|---|---|---|
| Paircheck PASS | cond1=0 genuine modulo GRH ambient + B2a; pairing values raw-Hilbert-certified | "cond1 settled", any GRH upgrade, halving unblocked |
| Paircheck any sign failure | v3 Σ withdrawn; σ rerun via legacy `sigStage` nfhilbert path | cherry-picking the v half; any search spend |
| T1/T2 exact-verified | "D1 found, coords T1/T2, cond1 repairs under enlarged Γ — GRH-conditional, cond2/Coleman/Lean owed" | "t9 closed", r/saturation/finite-index claims |
| Off-target independent hit | second exit in hand (§4.1), labelled OFF-TARGET | "cond1 fixed"; discarding the class |
| Box exhaustion | evidence, budget spent, escalate §4 | `NONE-EXIST`, r=2, "stage A done" for A-int |
| Gate/calibration failure | stop, report verbatim | any σ/cond1 conclusion beyond v3-export strength |

## 3. Queue contract (main-serialized; nothing beside a gate)

Slots run strictly in order; a slot's entry condition is the
previous slot's acceptance line on disk, not a summary of it.

1. **Gate 1 — paircheck (light, first, ahead of heavier rollout
   slots on value-per-minute).** Spec `t9_paircheck_sheet.md`:
   generator asserts the pinned JSON shape in pure Python, emits
   GP with no `bnfinit|bnfsunit|idealstar|localRows|gram`, raw
   `nfhilbert`, 38 calls, cap 300s. Acceptance conjunctive:
   EXIT:0 **and** exactly `RESULT t9_cond1_paircheck
   v_all_plus=1 d0_pattern_ok=1 calls=38` in
   `drafts/pari_t9_paircheck.log`, with `vsigns` all +1 and
   `dsigns` −1 exactly at 12,13,17,19 (flags alone are not the
   certificate). Any α_v sign −1 or d0-pattern failure ⇒ Gram/
   coordinate bug, v3 Σ withdrawn, **this sheet and the exec
   sheet void until the σ rerun lands**.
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
   benchmark (caps 300s each), benchmark gate decides B3, then
   A-int (600s), B1 (300s), B2 (600s), B3 (1800s), E1 (900s),
   exact-verify all survivors (1800s); total wall cap 3600s,
   one heavy job, outputs absent before launch, no
   overwrite/`--force`, rerun = new dated suffix. Acceptance
   per stage conjunctive: EXIT:0 **and** `RESULT t9_d1
   stage=<S> scanned=<n> survivors=<n> target_hits=<n>
   offtarget_hits=<n> s=4 cond1=0 GRH=1
   status=<EXHAUSTED|EXHAUSTED-BUDGET>` with scanned exactly
   the exec §3 box count. Short scanned + EXHAUSTED = driver
   bug, slot failed, no conclusion.
4. **Later slots, in order, each separately priced from the
   measured rate:** C1a → C1b → C2 chunks → D rows (all H=1
   m=2..8, then H=2) → E2. C/D ≤2h combined, then escalation
   review (§4) before any further box. A-rat only after its own
   design sheet. Exact verification (exec §4) precedes any hit
   claim at every stage: Mumford identity over Q, GP δ-coords =
   T1/T2 exactly (even exponents outside S_K asserted), export
   record with Selmer sha + sieve hash + saturation UNKNOWN.

## 4. Decision points and fallbacks (ordered)

- **T1/T2 exact-verified:** stop search (finish exact
  verification of collected survivors only). First downstream
  slot is driver/verifier generalisation + toy/calib under
  Γ=⟨D0,D1⟩, not a halving run (§2.4).
- **Off-target independent hit:** do not stop mid-stage (a
  target may sit in the same box); finish the stage, then the
  §4.1 branch decision with both data points.
- **Second off-target, independent of first and D0:** r=4
  territory modulo labels ⇒ target existence guaranteed (height
  still unknown); raise budget priority, queue C1a next, and
  widening targets to full-generator Coleman (§4.3) enters the
  decision set.
- **First slot / B–E exhausted, nothing:** evidence only
  (§2.1). Escalate in the order below; no wider rerun without
  a new priced sheet.

1. **Off-target class in hand → finite-index Coleman.**
   Γ′=⟨D0,D′⟩: if r=2, finite index, classical Chabauty
   (annihilator dim 6) with **no Stoll at all** — but the
   finite-index claim needs r=2 certified (parity + s=4 true,
   labels travelling) and the index/saturation argument written
   out (count 2 < s=4; the C13 count=s shape does not borrow).
   If r=4, Γ′ is infinite index and its annihilator rows are
   false data. r=2-vs-4 is a gate, not a footnote.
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
   other Branch A curve; record cond1-genuine / kerSigmaDim=1 /
   wrong-generator shape as the σ-heuristic data point it is.

## 5. Hit interface (pinned now, built only on a hit)

A D1 export record must carry, at minimum: Mumford pair over Q;
exact δ-coords (T1 or T2, not "target-like"); Selmer JSON
path+sha256 (`7158fdee…21944` or its successor, named);
sieve-condition hash; stage/box provenance with scanned count;
saturation UNKNOWN; labels GRH=1, s=4=kerDim, cond1=0 (pre-
repair) in the same record. Downstream consumers (halving
driver, Coleman export, Lean cond1 field) read Γ from this
record; none hard-codes ⟨D0⟩ or ⟨D0,D1⟩. No Coleman export for
t9 before the rescue exit (Stoll enlarged-Γ vs finite-index)
is known — the annihilation target differs between exits.

## 6. Do-not list (t9-specific)

- No cond1 quote without `s=4=kerDim` + GRH label in the same
  sentence; no resurrection of the void s=1 cond1=1.
- No "extra generator found ⇒ cond1 fixed" for off-target
  classes; only T1/T2 repair cond1 (§1).
- No exhaustion-as-proof, no `NONE-EXIST`, no "stage A done"
  for A-int, no silent cap extension (search, certify, or
  paircheck), no search beside/behind a failed paircheck.
- No halving/cond2/Coleman queueing off the current export.
- Nothing committed/pushed/submitted without Jason approval.

## 7. Anti-churn rule

This route now has four design layers (plan, exec, paircheck
sheet, this v2) and zero gate artefacts. The next t9 artefact
must be one of: `drafts/pari_t9_paircheck.log` with its RESULT
line, `drafts/t9_gen_search.py` with recorded sha256, or a
withdrawal/rerun record after a paircheck failure. A further
design sheet written before any of those exist is to be treated
as a process defect and folded back into this file, not queued
as progress. When Gate 1 lands, prune this sheet and the swarm44
sheet into the exec sheet and delete the duplication.

## Friction footer

- Trouble: unchanged since swarm44 and now measured across two
  swarms — the route is spec'd at four levels while both gate
  artefacts remain absent, so queue sheets read "t9 priced"
  while the critical path is a 300s light GP job with no slot.
  Spec depth is masking execution debt; §2.4 shows the same
  pattern downstream. This sheet's only new content over
  swarm44 is the claim-ceiling table (§2.5), the hit interface
  (§5), and the anti-churn rule (§7) — deliberately, because
  the mathematics did not move.
- Guessed: nothing numeric new — box counts, caps, targets, and
  sign positions are carried from plan/exec/adjudication/
  paircheck sheet; r∈{2,4} parity reading under fake=true
  labels. Ceilings in §2 are structural (existence / labels /
  boxes / downstream / claims), not forecasts; no success
  probability is asserted anywhere in this sheet.
- Rule: a rescue sheet must state gate-artefact existence
  (checked on disk, dated) next to every gate, name the route's
  ceilings in the same sheet that prices it, and carry a
  claim-ceiling table so summaries cannot quote past what an
  outcome buys. Measure: next t9 artefact is a gate log or a
  driver sha, not a design layer (§7). Prune on Gate 1 landing.
