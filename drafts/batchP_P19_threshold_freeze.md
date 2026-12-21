# Batch P P19 — Deferred-batch spec freeze: spectral/QR/kernel/height thresholds (t05, t06, t11, t19, t20)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run; no
computation. `delta_paid=0`, closes=0, GRH/certify labels unchanged.
Every external claim in the source theories is a **lead**, not a fact,
until statement + pin + axioms + licence audit passes (P00 sheet).
Sources: `drafts/swarm97_theories_batch_p.md` P19 row;
`drafts/batchP_P00_comparator.md` (output contract);
`drafts/theories/t05.md`, `t06.md`, `t11.md`, `t19.md`, `t20.md`
(read-only). Thresholds below are **copied, not re-judged** — Batch
Q/R agents execute against this freeze without re-deriving; any
threshold change is a new parent-authorised row, not an in-flight edit.

## Verdict

Kill criterion, quoted verbatim from the P19 row:

> Kill this row's spec if any threshold cannot be traced to its theory
> file section; thresholds are copied, not re-judged, in Batch P.
> Δ_loc subtraction = double-count unless re-derived in hg — automatic
> reject, noted in spec.

**Verdict: PASS** — every threshold in the P19 row traces to a named
theory-file section (evidence table below, file:line each), and the
Δ_loc automatic-reject rule is frozen in §6. One transcription nuance
is recorded, not silently smoothed: t11's "B-mining ≥2x yield + ≥20%
bits" is two separate sub-gates in the source (T2 yield/time, T3 coeff
bits) and is frozen as such in §3. A PASS here means only "spec
survives to Batch Q/R execution", never delta payment.

## Ceiling / venue

Per the P19 row, restated with venue (never quote without it):

- **t05/t06/t20: BYPASS C19, possibly t18, never t17 (t20).**
  In-repo: a landed spectral ΔF + QR sweep closes C19 (and t18 only
  at the much larger ΔF below) unconditionally, delta moot there.
  LTS: only if the sweep fits single-file budget (30 min / ~7 GB,
  t06) — sharded completion is in-repo unconditional but **not**
  LTS-submittable; label strength exactly, never bare "promoted".
- **t11: partial (relation half).** INDIRECT/PAY-enabling for the
  relation half of `delta_class` only; pays nothing alone, both
  venues, until composed with the generation half and checked.
- **t19: ceiling <1 margin + dual kill theorem.** INDIRECT at best;
  most likely buys a permanent kernel kill at t17, not closure.
  Closure still needs Poitou (t10–t16) and a non-kernel exit
  (spectral/QR or R6 decision) for t17–t19.
- This freeze itself: INDIRECT, both venues, `delta_paid=0`. It
  prices nothing and closes nothing; it removes re-derivation cost
  and threshold drift from Q/R execution.

## 1. t05 — Spectral ΔF thresholds (Batch Q: M5.4 ceiling, then M5.1/M5.5/M5.3)

Frozen success thresholds (ΔF over current assembled F; current
F(17)=−0.08433, F(18)=−0.00870, F(19)=+0.06629, M19=35.45):

| Target | Success | Meaning |
|---|---|---|
| C19 | ΔF(19) ≥ 0.0071 | M19 ≤ 32, C19 unconditional path (with t06 sweep) |
| t18 | ΔF(18) ≥ 0.078 | M18 ≤ 29 (ΔF>0.0087 alone only makes M18 finite-but-huge — not success) |
| t17 | ΔF ≥ 0.154 | M17 ≤ 29; below this t17 spectral is presumed dead, R6/GRH(ζ_L) remains fallback |

- M5.1 (two-orientation/conjugate-pair averaging) kill: **ΔS < 0.001**
  on symmetrized S,R recompute (C19 needs slope +0.0008, t18 +0.0044
  for M≤29). Kill is on ΔS, success is on ΔF — report both, do not
  convert one into the other without the assembled recompute.
- Execution order frozen from t05 §3: M5.4 ceiling computation first
  (kills/confirms all spectral), then M5.1, M5.5 local-interval audit,
  M5.3 cover optimizer N∈{6,12} at t19 only, M5.6 exact joint QR×Φ
  count. Each: RESULT with ΔF(t), M_t, closes=0/1, delta_paid=0.
- Guards: never 2^{-K} QR pricing (exact per-prime survival, joint
  QR×Φ); balance rule — any profile with one line > half weight is
  invalid under Thm 3.3, optimizer must enforce it; Pham n≥16 is the
  n=2t slice, not our t≥17 (do not import as t17 kill).

Evidence: `drafts/theories/t05.md:15-21` (F values, ΔF gaps),
`:163-165` (success criteria verbatim), `:82-91` (M5.1, ΔS<0.001
kill), `:157-162` (test order + RESULT shape).

## 2. t06 — QR sieve kernel throughput + bench spec (Batch R: C19QRSieveBench variant 1; Batch Q: surv(p) table p≤10^5)

Frozen throughput gate (measured kernel ms/block, Lean 4.34.1):

| Measured | Verdict |
|---|---|
| ≤ 0.1 ms/block | M=35.45 single-file is live; C19 sieve becomes main line |
| ≥ 0.5 ms/block, no spectral tightening | C19 sieve is shard-only; R6(19) stays the LTS route |
| (0.1, 0.5) ms/block | **Unspecified in source — freeze as inconclusive:** report exact number + block count at current M19, price sharding vs spectral ΔM, parent re-ranks. Do not round into either verdict. |

Context frozen with it: LTS single-file budget 30 min / ~7 GB;
blocks ≈3.1e7 at M19=35.45, ≈9.8e5 at M19=32.0; each ΔM=−1 is 2.72×
fewer blocks; sieve closes C19 iff (a) spectral M19≤~32, or (b)
throughput beats 0.1 ms/block at M=35.45, or (c) sharding accepted
outside single-file LTS. t17/t18 untouched by the sieve regardless.
Known point y=0 carved out explicitly; sweep is over the bounded
interval only.

Bench spec frozen (variant 1, `drafts/C19QRSieveBench.lean`):
soundness lemma proved once (mask bit j = QR condition at
y = r + W*j); masks generated in-kernel from prime list / packed
single Nat literals (no giant `List Int/Nat` literals — AST/RAM OOM);
binary splitting tree over blocks, depth ≤25 (unary `Nat.rec`
stack-overflows); `decide +kernel` at 10^3/10^4/10^5 blocks; report
wall, peak RSS, per-block ms. Mutations must each fail: flipped mask
bit, wrong branch class, dropped prime.

Acceptance record must state: tactic form (`decide +kernel`, not bare
`decide` — elaborator evaluation blows stack/RAM differently), wall,
peak RSS, head sha, EXIT, and axioms. **Axioms whitelist exactly:
propext, Classical.choice, Quot.sound.** `native_decide`/`bv_decide`
(Lean.ofReduceBool) forbidden — grep is not sufficient, whitelist the
`#print axioms` output. Prime selection (variant 2, light Python):
exact surv(p) counts only, p up to ~10^5, ordered by kill rate;
surv=1 primes (p=7, 37 at t18) are pure overhead, excluded.

Soundness-lemma pinning list (all five, verbatim from t06 §5):
(1) branch class (B for C19); (2) Jacobi sign convention with
gcd(y−1,149)>1 kept, not silently dropped; (3) known-point carve-out;
(4) interval endpoints Y = floor(e^{M19}) derived from the spectral
theorem statement actually proved, not the audit float; (5) mask-bit
↔ QR-condition identity at y = r + W*j. Any unpinned item = bench
result is a lead, not evidence.

Evidence: `drafts/theories/t06.md:80-95` (block table, iff (a)/(b)/(c),
y=0 carve-out), `:103-110` (bench spec + mutations), `:144-156`
(acceptance, whitelist, pinning list), `:163-171` (0.5/0.1 gate).

## 3. t11 — LLL/BKZ certificate thresholds (Batch Q: T1/T3 probes, T2; Batch R: T4 checker, T5 toy)

Frozen kills/successes:

- **T1 / Moonshot A (certified 2-saturation):** kill if estimated
  Fincke–Pohst **nodes > 10^8 at t11 after BKZ-30**, or balancing
  constant C needs regulator precision we cannot certify. Success =
  node estimate **≤ 10^6 at t11**, scaling measured to t14. If
  presented-group 2-torsion s=0 at t10–t16, A is vacuous — record
  and stop (not a kill of the design, a vacuity exit). Note the
  (10^6, 10^8] band is neither success nor kill in source: report
  exact estimate + scaling, parent re-ranks; do not round.
- **Certificate size cap:** cert **> 10 MB/field** ⇒ A is a CAS proof,
  not an LTS proof (venue downgrade, recorded as such, not a kill of
  the in-repo route).
- **T2 / B-mining (BKZ witness mining, t14 sample, 1,000 candidate
  primes near B0=5e6):** kill if **yield or time is not ≥2x better**
  than current pairing, or coeff bits not smaller. Metrics frozen:
  witnesses found, wall time, mean coeff bits, both arms; PARI/Sage
  versions logged; RESULT mandatory, missing RESULT = failure.
- **T3 / coefficient shrinking (t12 chunk, 512 witnesses):** kill if
  **mean coeff bits drop < 20%** after unit-balancing + coefficient
  LLL; Kronecker identity re-verified exact. (Queue's "B-mining ≥2x
  yield + ≥20% bits" = T2 gate ∧ T3 gate; frozen as two sub-gates so
  a T2 pass cannot mask a T3 kill or vice versa.)
- **T4 (Lean checker prototype, Batch R):** HexLLL-style `certCheck`
  on integer matrices, toy basis + mutations (non-unimodular U,
  failed Lovász, wrong Gram), minimal imports, no sorry/native_decide;
  kill/park if kernel time on dimension-31 Gram check exceeds ~60 s.
  Lean check serialized per repo rules (parent slot, not Q).
- **T5 (end-to-end toy, C7):** pipeline must certify non-principality
  of the right cosets (or s=0 vacuity) and agree with bnfcertify=1;
  any disagreement = design bug, stop and re-derive.
- Order frozen: T1+T3 cheap probes first, T2 next, T4/T5 only if a
  probe survives. Caps frozen, no silent retries; each test states
  finite space, per-call price, RESULT format up front.
- Guards: Gram integrality — Minkowski T2 Gram in power basis is
  rational, not integral; trace form or scaled basis, denominators
  tracked exactly, mutation-tested. No native_decide, ever.

Evidence: `drafts/theories/t11.md:288-306` (T1 nodes>1e8 / ≤1e6,
T2 ≥2x, T3 <20%), `:307-317` (T4 ~60 s, T5 C7 agreement),
`:329-331` (10 MB/field cap), `:266` (≥20% bits ⇒ gate cost).

## 4. t19 — Kernel SDP gain thresholds (Batch Q: kernel SDP audit)

Frozen kill (Moonshot A, finite-B0 SDP-optimal discrete kernel +
dual kill certificate), gain = eigenvalue margin − plateau margin at
same (B0, S accounting), actual certified/paired records where
available, density-proxy runs labelled proxy, never certified:

- Kill A **as a closer** if **gain < 0.5 at t14–t16 and gain < 2 at
  t17**. (Conjunctive as written in source: both bands must be
  reported; a t17 gain ≥2 with t14–t16 gain <0.5 is not killed by
  this clause and goes to parent re-rank, not auto-PASS.)
- Keep A **as dual-kill** if eigenvalue bound + discretisation error
  still < 0 at t17 for B0 up to feasible witness counts — i.e.
  `sup_f margin(t17,B0) < 0` for all admissible f is a permanent
  kill theorem and counts as success of the dual half even when the
  primal closer dies.
- Build set frozen: P−C for t12 (known close, calibration), t14/t15/
  t16 (feasible), t17 (deficit). Lean artefact shape (Batch R, only
  if Q survives): integer g vector, exact R_k, margin rational, PSD/
  autocorr positivity by construction; dual needs rational PSD
  decomposition of λI−(P−C).
- Sibling kills frozen so Q does not re-litigate: B (character
  multi-kernel) kill if density-model gain <1 at t17/t18/C19;
  C (signed/low-zero) kill if gain <2 before negative mass exceeds
  plausible zero-density payment; D (Gaussian import) kill as closer
  if loss >0.5 vs plateau, keep as formalisation fallback if
  loss < slack. Every kernel artefact states (support, shape,
  constant, prime-sum model, S included/excluded, gain).
- Ceiling honesty frozen: expected gain over plateau is small
  (actual-opt plateau already beat naive kernels by ~0.06–0.20
  margin in source history); <1 margin + dual kill is the realistic
  ceiling, not closure.

Evidence: `drafts/theories/t19.md:120-135` (dual-kill statement,
build set, gain<0.5/<2 kill, Lean shape), `:232-242` (rank/kill
table, honest ceiling), `:244-248` (RESULT + artefact tuple).

## 5. t20 — Height/slope thresholds (Batch Q: H20.3 ledger, H20.1 F(t); H20.2 SDP after)

Execution order frozen: **H20.3 before H20.2** (cheapest); H20.1
alongside H20.3. No Lean unless a threshold is met.

- **H20.3 (cost-side surgery, 7/6 and R/(2t−1) terms):** success =
  exact recomputation **cutting constant by ≥0.013 at t19**
  (equivalent ΔS 0.0004) **or ≥0.15 at t17**. Kill: term-by-term
  ledger shows every constant tight to <0.005. Audit script + bridge
  constants; branch-specific local factors (v2(y)≥2, v3(y)≥1 Branch
  A; y≡20 mod 36 Branch B) checked for double-charge in C vs F —
  see §6 before claiming any cut.
- **H20.1 (two-orientation averaging):** success iff **ΔS ≥ 0.0004**
  (C19→M≤32); stretch ΔS≥0.004 (t18 finite+useful). Kill: ΔS<0.0002
  after exact local-factor accounting. Band [0.0002, 0.0004) is
  neither in source: report exact ΔS, parent re-ranks. Exact
  rational/mpmath arithmetic, t=17,18,19; 1 script, no Lean.
  (Distinct from t05 M5.1's ΔS<0.001 kill — same idea family,
  different accounting; Q reports both numbers under their own
  labels, never merged.)
- **H20.2 (non-cyclic cover optimisation):** success = any profile
  with **S ≥ 0.7368 (C19)** or **S ≥ 0.7404 (t18 M≤32)**. Kill: SDP
  optimum over enlarged class < 0.7370 ⇒ slope route provably
  exhausted for this cover family, record as no-go. (Note frozen
  as-written: kill bound 0.7370 sits above C19 success 0.7368 —
  optimum in [0.7368, 0.7370) is C19-success but not t18-success;
  report S(18) and S(19) separately, objective is S at t=18,19 not
  asymptotic.) Cover search space frozen: dihedral D_N, N∤36
  (N=20,24,28,30,42,60), mixed-frequency profiles; balance rule
  applies.
- **Never t17:** no t20 variant claims t17 closure; H20.6 Vojta
  ineffective / do-not-staff, H20.5 Dobrowolski 1-page arithmetic
  kill if ever touched (per Batch P do-not-staff list).

Evidence: `drafts/theories/t20.md:84-93` (H20.1 ΔS≥0.0004, kill
<0.0002), `:95-105` (H20.2 S≥0.7404/0.7368, kill <0.7370),
`:107-116` (H20.3 ≥0.013 t19 / ≥0.15 t17, kill tight <0.005,
do-before-H20.2).

## 6. Δ_loc automatic reject (binding on all Q/R spectral/height work)

**Δ_loc subtraction = double-count unless re-derived in hg —
automatic reject.** The local lift Δ_loc ≥ 2ln2+ln3 is not free: C
is already assembled, so subtracting Δ_loc from C double-counts and
cannot fix F≤0. Any Q/R artefact whose ΔF/ΔS/constant-cut includes
a Δ_loc (or equivalent local-factor) subtraction without an hg-level
re-derivation showing the term was charged twice is rejected on
sight, however large the claimed gain; the burden is the
re-derivation, not the reviewer's. M5.5/H20.3 local-factor audits
exist precisely to test double-charge claims term-by-term — their
output is the only admissible evidence for such a cut.

Evidence: `drafts/theories/t05.md:21-23` (not free, double-counts),
`:173` (automatic-reject rule verbatim), `t06.md:141` (same),
`t20.md:33` (same).

## 7. Traceability index (P19 row → source)

| P19 threshold | Source |
|---|---|
| t05 ΔF(19)≥0.0071 / ΔF(18)≥0.078 / t17 ΔF≥0.154 | t05.md:163-165 |
| t05 M5.1 ΔS<0.001 kill | t05.md:90-91 |
| t06 throughput ≥0.5 vs ≤0.1 ms/block | t06.md:167-170 |
| t06 axioms whitelist + soundness pinning list | t06.md:146-156 |
| t11 nodes >10^8 kill / cert >10 MB cap | t11.md:292-294, 330-331 |
| t11 B-mining ≥2x yield + ≥20% bits | t11.md:300-301 (T2), 306 (T3) |
| t19 gain <0.5 (t14–16) / <2 (t17) kills | t19.md:127-128 |
| t20 H20.3 cut ≥0.013 t19 | t20.md:113-114 |
| t20 H20.1 ΔS≥0.0004 C19 | t20.md:91 |
| t20 H20.2 S≥0.7368 C19 / ≥0.7404 t18 | t20.md:102 |
| Δ_loc double-count automatic reject | t05.md:173; t06.md:141 |

No threshold in the P19 row lacked a source; none was re-judged.
Unspecified middle bands (t06 throughput, t11 nodes, t20 ΔS) are
frozen as report-and-re-rank, not filled by interpolation.

RESULT batchP_P19=1 verdict=PASS delta_paid=0

Friction footer: three sources freeze a success and a kill bound
with an unspecified middle band (t06 0.1–0.5 ms/block, t11 10^6–10^8
nodes, t20 ΔS 0.0002–0.0004) and t20's kill bound (0.7370) overlaps
its C19 success bound (0.7368); copying verbatim without naming the
bands invites Q agents to round into a verdict — rule: every frozen
threshold pair states its middle band explicitly as
report-and-re-rank. Queue compression merged t11 T2+T3 into one
phrase; frozen as two sub-gates — rule: queue shorthand never merges
two kill criteria into one gate. Memory-tight respected: two queue/
template reads, five bounded theory greps/seds, one write; no
git/Lean/heavy/GHA/download, no computation.
