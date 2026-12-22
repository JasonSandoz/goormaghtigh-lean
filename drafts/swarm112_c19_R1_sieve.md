# swarm112 — C19 R1 sieve half-gate: survivor-rate / exact-stage / control (iii) design

Date: 2026-12-21. Light design only: no git/Lean/GHA/CAS run by author;
only file written is this sheet. Inputs: `swarm112_c19_R1_ideal.md`
(§2 steps 3–4, §3 tiers/calibration gate, §4 kills),
`swarm112_c19_R1_gp_slot.md` (timing half of gate, spec only),
`swarm112_c19_R1_T0.md` (controls (i)+(ii) PASS, gate UNDISCHARGED,
no sieve code exists), `swarm112_c19_R1_lll.py` (K1a: LLL δ=0.99 on
2L, 50-digit embeddings, anisotropic box, Fincke–Pohst sphere
enumeration; plateau ≥17 bits). H2 OPEN. Ceilings on every label:
**GRH=1, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0.** This is
calibration/prep design, not math progress; it produces no (B_max,H)
absence statement and no hit probability claim.

## 0. Headline correction: Babai-only step 3 is not a sieve

Ideal sheet §2 step 3 as written (one Babai nearest-plane point per
ideal, box-test it) **cannot support a (B_max,H) absence claim and
would very likely false-negative the true ideal**. Arithmetic
(judgement-grade constants, O(1) covolume factor uncertainty only):
regulator R_K = 7.529e26 (recorded, GRH), so covol(2L) ≈
2^18·√37·R_K ≈ 1.2e33 (ln ≈ 76.2); Gram–Schmidt lengths of 2L have
geometric mean e^(76.2/18) ≈ 69. The H-box
(|y_real| ≤ H·ln2+20.9, |y_complex| ≤ H·ln2+3.14, unweighted) has
hyperplane-section volume / covol(2L) =: λ(H) ≈

| H | 6 | 8 | 10 | 12 | 16 |
|---|---|---|---|---|---|
| λ(H) | 2e-10 | 4e-9 | 6e-8 | 5e-7 | 2e-5 |
| box sphere radius √(br²+36bc²) | 50.5 | 58.4 | 66.5 | 74.7 | 91.2 |

λ is the random-coset expected number of coset points in the box.
Two consequences. (a) A Babai residual (coordinates ~half GS lengths,
typical norm ≫ box radius 58 at H=8) lands in the box with
probability ~λ even when a shape point exists in that coset: Babai
hit rate on a true positive is ≈0, not ≈1. (b) Enumeration
survivors across a whole tier are expected ≈0 under the random-coset
heuristic (T2: ~κ·5e4 ideals × λ(10) ≈ 1e-3–3e-3 for κ~0.5–1), so
"survivor rate at H=6/8/10" as a gate measurement will read 0 and
calibrate nothing about the exact stage. Both the sieve and its
calibration must be redesigned around **per-ideal enumeration** and
**synthetic positives**, below. Any tier RESULT claiming absence
from Babai-only filtering is void (kill K-sieve-0, §5).

Note the box is only a necessary height condition, far weaker than
shape (top17=0 + rigid endpoints); λ prices the sieve, not the
existence of a closing generator, which is one specific algebraic
object, not a random coset. No hit-probability inference is drawn.

## 1. Corrected sieve (per ideal a, N(a)=B≤B_max)

Precompute once (reuse K1a code path): 50-digit embeddings (float64
roots banned, K1a friction), L (19×18 weighted), LLL basis of 2L
(δ=0.99) with QR (Q,R) and unimodular U, log|α| place vector.
Per ideal: centre c_a = log|α| + 2·log|β_a| (weighted place coords;
Σ mult·c_a = 2·log B exactly as a check), then **Fincke–Pohst
enumeration of all n with y = c_a + 2L·n, ‖y‖ ≤ R_H** (sphere radius
above, +1.0 margin as K1a), box-test each enumerated y exactly as
K1a (`excess_H`, `lbH` proxy). Survivor := enumerated y with
excess_H ≤ 0. This is complete for height ≤H modulo GRH lattice
completeness and float error ≪ margins (assert min |excess| over
enumerated points > 1e-6 or re-run that ideal at higher precision;
K1a margin was >0.1). Babai is retained only as a cheap ranking
statistic (lbH of Babai point), never as a filter.

Why enumeration is plausibly affordable: sphere radius 58 (H=8) vs
GS geometric mean 69 — the DFS tree is heavily pruned; K1a already
enumerated radius 91.2+1 for the single α coset inside a light
slot. But per-ideal node count is **unmeasured** (K1a node count is
not banked in the sheets read) and the ideal count is κ·B_max, not
π(B_max): step 2 prices prime ideals, the sieve prices composite
ideals. κ is unmeasured asymptotically; T0 census (79 ideals
N≤100 incl. one NP=2 prime) suggests κ~0.5–1 at small B, judgement
only. Exact ideal counts at B=5e3/5e4 come from step-1 DFS over the
prime-ideal list (cheap, exact) and must be printed before pricing.

Data-flow gap vs gp_slot spec: that slot times `bnfisprincipal` and
prints generator height bits but **exports no generator data**, so
log|β_a| cannot be assembled from it. Sieve dispatch needs, per
prime ideal P (NP≤B_max), either π_P coefficients (exact, for
survivor/top-k exact stage) or its 19 weighted log-embeddings at
≥25 digits (sieve only), with per-P asserts |N(π_P)|=NP and
|Σ mult·log|π_P| − log NP| < 1e-20. Recommendation: gp exports
log-vectors for all P (5133×19 numbers at T2, trivial size) plus
coefficients on demand for survivors/top-k only (second small gp
call or same-slot dump of the ≤~50 needed π_P); composite
log|β_a| = Σ e_P·log|π_P| assembled as sparse exponent matrix ×
log matrix in numpy. A timing-only slot therefore discharges only
the timing half; the sieve half needs this export added to the same
or a successor slot — do not dispatch T1 on timing alone.

## 2. Survivor-rate measurement, redesigned

Report per tier, at H ∈ {6,8,10} from one enumeration pass at the
largest H (smaller-H survivors are subsets; lbH recorded per point):
(i) ideals enumerated, total/mean/p99/max DFS nodes, wall per ideal;
(ii) survivor count (expected 0; see §0 — 0 is the null, not a
signal and not flatness evidence); (iii) distribution of min-lbH per
ideal (best enumerated point; ideals with no point in the H=10
sphere get lbH > 10 by construction — record the sphere-entry
radius actually searched, and optionally one widened pass at
lbH ≤ H+4, radius ≈ R_{H+4}, on T1 only to get a non-degenerate
min-lbH distribution); (iv) Babai lbH distribution, for the
false-negative audit in §4. Null calibration: same statistics on
≥200 synthetic random cosets (random centre with Σ mult·c = 2·log B
for B sampled from the tier's ideal norms) — this is what
K1b-signal must be compared against (§5), replacing the ideal
sheet's survivor-shape signal, which §0 shows will almost surely
have no survivors to inspect.

## 3. Exact stage (survivors + top-k near-misses)

Exact-check set := all survivors **plus** top-20 ideals by min-lbH
(near-miss signal needs exact representatives; survivors alone will
be empty). Per checked ideal, for its best enumerated n (and every
survivor n): build r = α·β_a²·∏a_i^{2n_i} in exact scaled-integer
arithmetic (R1/T0 `mul` pattern, 0.256 ms/op dense at T0 scale),
test top17=0 + endpoint rigidity exactly; on shape hit recover u,
v with v²≡f (mod u), verify B=|Res| / 2|Res| parity relation,
explicit β and unit exponents, independent Selmer coords c5+c6=1
(ideal sheet §2 step 4, unchanged; header-only hits not quotable).
Cost risk is intermediate height blow-up: β_a² and unit powers
|n_i| can be large even when final r is small. Mitigations, in
order: exponentiate by squaring with common-2 stripping each mul
(T0 `norm`); cap intermediate height and abort-to-modular-check
(top17=0 tested mod several primes first — a nonzero top17 mod p
kills the candidate without full exact r; only mod-p survivors get
full exact construction). Price: exact sec/candidate measured on
synthetic positives (§4), where n and heights are realistic;
budget line in §5. Record per candidate: deg_z, top17 height bits,
height_bits(r), |n|_∞ — these feed the redefined signal (§5).

## 4. Controls (all must pass before any tier counts as run)

- **(iii) B=1 exclusion, through the sieve path:** a=(1), β=1,
  centre log|α|. Enumeration at H=16 (radius 91.2+1, K1a's sphere)
  must return 0 survivors with min excess_16 > 0.1, reproducing
  K1a's plateau ≥17 bits; node/sol counts recorded as the
  enumeration cost anchor (this also banks the K1a node count the
  sheets lack). Any survivor ⇒ bug, stop; do not "fix" by shrinking
  H. Also run H=6/8/10 radii on this coset for nodes-vs-radius.
- **Synthetic positives (the real exact-stage calibration):**
  ≥20 planted cosets: choose β = ∏π_P^{e_P}·(unit combo) with
  B spanning tier range (incl. B≈2, 29, and ≥1e4 if π_P available;
  T0's planted β=a19, B=2, r=rev(Φ₁₄) is instance #1 and must be
  recovered at H=0), choose random shape r (deg_z≤19, rigid
  endpoints, height ≤H_tier), set α_synth = r/β² exactly, run
  sieve+exact on α_synth. Required: enumeration recovers a survivor
  and exact stage recovers shape in 20/20. Record Babai hit rate
  on the same 20 (predicted ≈0/20 per §0; if Babai instead hits
  ≥18/20, §0's heuristic is wrong for this lattice and Babai
  filtering may be re-priced — evidence, not assertion, decides).
  Record nodes/ideal and exact sec/candidate distributions here;
  these, not T1 survivors, price step 4.
- **(i)/(ii) inherited:** T0 planted recovery and B=2/29/43074 norm
  calibration already PASS; re-assert in sieve script header
  (ideal-sheet friction rule: pricing identities control-asserted
  in the script that quotes them — λ table above is judgement and
  excluded from kill criteria except via the synthetic-positive
  Babai audit).
- **Log-vector integrity:** per π_P asserts in §1; plus α centre
  check Σ mult·log|α| ≈ 0 (unit) and c_a sum = 2·log B per ideal,
  tolerance 1e-18 relative; failure ⇒ export bug, stop.

## 5. Pricing and kill criteria

Tier cost = π(B)·(bnfisprincipal sec, gp_slot gate; kill line mean
>1.40 s/call for T2 step 2) + κB·(enumeration sec/ideal, §4 anchor
+ synthetic distribution) + (survivors+20)·(exact sec/candidate,
§4). Shardable by prime range (step 2) and ideal-norm range
(sieve); bnfinit ~113 s per shard, shards ≥500 prime ideals.
Illustrative only, pending §4 anchors: at 1–10 ms/ideal enumeration
(T0 exact-op scale), T2 sieve ≈ 40–400 s single-core — negligible
next to step 2; at ≥100 ms/ideal it rivals step 2 and T2 needs
sharding/re-pricing. Ceiling accounting unchanged from ideal
sheet: T0+T1 = 1 medium slot, T2 = 1 medium sharded, then
re-decision; sieve implementation + §4 controls ride inside the
T0+T1 slot, they are not a new medium slot, but if enumeration
anchors blow the slot the tier label does not shrink silently.

Kills / stops:
- **K-sieve-0 (design, immediate):** Babai-only filtering for any
  absence claim — void RESULT, redesign to §1. (This sheet.)
- **K-sieve-cost:** extrapolated T2 enumeration κB·sec/ideal
  > ~2 core-hours (same line as K1b-cost for step 2), or exact
  sec/candidate > 60 s after modular pre-check ⇒ do not dispatch
  T2 as designed; redesign options priced before any dispatch:
  stronger one-off basis reduction (BKZ on 2L, amortised over all
  ideals; venue/cost unmeasured, no fplll/Sage locally) or stop R1.
- **K-sieve-bug (stop, not route-kill):** control (iii) survivor
  at H≤16, synthetic-positive recovery <20/20, or log-integrity
  assert failure ⇒ sieve/export bug; fix offline, re-run controls,
  no tier counts.
- **K-sieve-anomaly:** T1/T2 survivor count ≫ λ-null (e.g. ≥3
  survivors at H=8, null mean ~1e-5) ⇒ box/log/centre bug or α
  genuinely special; investigate exact representatives before any
  escalation — survivors are candidates, not hits, until §3 exact
  shape test passes.
- **K1b-signal, redefined:** T3 gated on min-lbH over T2 ideals
  beating the synthetic-null distribution (e.g. min-lbH ≤ H+2 with
  null p<0.01) or an exact near-miss (top17 height ≤4 bits among
  top-20). Flat min-lbH vs null at T2 kills R1 as in ideal sheet
  §4; survivor count alone is not the signal (§0).
- **Inherited:** K1b-T per-tier (B_max,H) joint quoting, K1b-cost
  step-2 line, K0 iso/kerDim change re-derives α before any tier,
  caps frozen, no bnfcertify at deg 37.

## 6. What this buys

A sieve whose negative at (B_max,H) is actually an absence statement
(enumeration-complete, control-(iii)-anchored), whose exact stage is
priced on positives that exist by construction instead of survivors
that §0 predicts will not occur, and whose signal statistic
(min-lbH vs null) can distinguish "orbit family approaches shape"
from flatness. It does not raise hit probability, discharge the
gp timing gate, or move any ceiling: hit still gives span 6/6 in
the computed kernel only, GRH=1, isoUsed=1, delta_paid=0, closes=0.

RESULT swarm112_c19_R1_sieve babai_only_sieve=INVALID_false_negative~1-lambda lambda_H8=4e-9_H10=6e-8_covol2L~1.2e33 sieve=per_ideal_FinckePohst_box_RH58.4@H8 survivor_null_expected~0_exact_priced_on_synthetic_positives20 control_iii=H16_zero_survivors_min_excess>0.1 gp_slot_gap=no_generator_export_log_vectors_owed pricing=piB_bnf_plus_kappaB_enum_plus_top20_exact kill=K-sieve-0_cost_bug_anomaly_K1b-signal_redefined_minlbH_vs_null dispatched=0 git_run=0 lean_run=0 gha_run=0 cas_run=0 grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: the ideal sheet's step 3 specified Babai+box as
"the sieve" and its calibration gate asked for a survivor rate —
both inherited from K1a, where Babai/enumeration served a single
coset and the box was the exclusion device, without checking the
box volume against covol(2L) (regulator 7.529e26 was already in
the repo). One λ computation shows the filter false-negatives
positives and the gate statistic is degenerate at 0. Rule: any
filter specified for a sweep must carry its volume/covolume λ and
its behaviour on a planted positive in the same sheet that
specifies it; a calibration statistic whose null is degenerate
(0 survivors) must be replaced by a planted-positive or
null-distribution statistic before dispatch. Measure: next sweep
sheet quotes λ and a synthetic-positive recovery requirement, or
labels the filter heuristic-only with no absence claim.
