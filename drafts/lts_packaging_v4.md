# LTS packaging v4 — after bridge68 + C13 gate fold + φ sweep (swarm54 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, git, or CAS
run by author; generator/bridge Lean untouched; **nothing
submitted, nothing committed/pushed.** Refresh of
`drafts/lts_packaging_v3.md` (swarm50 8/10) against
`drafts/status_2217.md` (swarm53 headline),
`drafts/estimate_rejudge24_20261220.md`,
`drafts/delta_class_queue_v3.md`, and
`drafts/next_slots_after_phi.md`. Where this note and v3 differ,
this note wins on what changed since; v3's canonical naming
(bare "B1/B2/C1/C2" banned in LTS-facing text; B2 = B2a+B2b+B3;
C1/C2 must name the spelling in the file) and packaging rules
stand unchanged and are restated only where load-bearing.

## 0. Headline: finite layer complete for landed rows; blockers unchanged in kind

Four material deltas since v3, none discharges a theory field:

1. **Bridge68 landed** (v3 §1: queued 54→68). t10/t11 finite
   rows are in `drafts/h2_stoll_cond2_bridge.lean`; the
   CAS-landed finite-Lean-owed queue is now **empty** until
   t15/t9/C13 move. Ten curves C7/C13/t6/t8/t5/C19/t12/t14/
   t10/t11, 68 theorems. Mutations per-mutation only: t10
   sigmaCols10 col1 flip EXIT:1 binding, t11 qSet11 append
   col1 EXIT:1 binding — bare "mutations EXIT:1" remains an
   overclaim. Ceilings whole: t10/t11 **GRH-conditional**,
   Stage-1/halving, not true-Ann, neither closed; t12
   amended-gate / t14 benign-tolerance asymmetry and the
   t12 length=128-only (no Nodup) vs t14 length=64 ∧ Nodup
   asymmetry from v3 stand.
2. **C13 header-gate fold landed, header-only.** Current
   bridge sha256
   `f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`
   (generator `0730899e…`), `--check` PASS byte-identical,
   serialized Lean EXIT:0 34s
   (`drafts/check_20261220_cond2_bridge_c13gate.log`), axiom
   gate EXIT:0, **50 axiom-free / 18 propext-only / 0 other**,
   no sorryAx/ofReduceBool/Classical.choice/Quot.sound.
   Diff vs bridge68 (`dd0514a3…`) is header gates 1–2 only;
   theorem bodies byte-identical, mutations not re-owed.
   Gate 1: **C13 half discharged** (stoll_q_verifier PASS
   ok=1 + self-test PASS on record), **C7 half still open**
   (no independent verifier PASS on the C7 export;
   acceptance exporter-asserted). Gate 2: C13 Selmer
   verifier adjudicated, generic default mode PASS,
   0 errors / 4 warnings. This retires v3 §0/§3.3's "C13
   still has no Q-verifier / FAIL unadjudicated" — but the
   ceilings survive verbatim into any LTS copy: **[269]
   omitted-model-bad-prime completeness debt** (do NOT gate
   on `--canonical`; canonical FAIL is that known debt),
   exporter-asserted quadpair/divpoly certs, GRH-ambient,
   Stage-1 not true-annihilator; C13 rows must not shrink
   `curve_B` on these logs alone. Quote the bridge only as
   f2709ae3… + header-only + [269]/GRH ceilings; the stale
   dd0514a3… sha and any "gate discharged = C13 closed /
   GRH-free" reading are both errors.
3. **φ δ_unit sweep complete.** Rank = t, δ_unit^hi = 0,
   RESULT + EXIT:0 on every GRH-conditional curve
   (t9–t12, t14–t18, C19 new; C13 earlier), honest slack
   B = threshold − kerDimUpper: t9/t12 = 2, t11/t18 = 4,
   t10/t14 = 5, t15/t17 = 7, t16/C13 = 8, C19 = 9.
   Ceilings in-sentence: unit half only, **δ_class still
   unbounded everywhere, no GRH label moves, no curve
   unconditional/closed**; rank-bound close needs proved
   δ_class^hi ≤ B and is provisional on B1/B2a; σ route
   still needs δ = 0 total or per-field immunity — slack
   absorption alone never de-conditions a cond2 row.
   Packaging consequence is §2 below: the certificates
   exist as log data, not yet as Lean.
4. **Estimate rejudge24: ~85% unconditional (79–88, scored
   84.75) / ~57% LTS-submittable (52–61, scored 57.0)**,
   judgement, +1.5/+0.75 on rejudge23 (φ sweep + t8 basis
   audit). v3's 83.25/56.25 is stale; do not quote it.
   δ_class unbounded is now the top GRH cap; theory +
   Coleman + packaging still caps LTS hardest.

Also since v3: **t8 basis code audit PASS** (raw-dot,
c ≡ 19980 mod 3¹⁰, shadows 49707/11880 rejected, no
re-export/hand-patch) — promotion steps 3–5 still owed,
not true-Ann, t8 not closed (v3 §2 C1/C2 ceiling stands,
half its pre-registered token paid).

**LTS verdict unchanged in kind: every CAS-landed cond2 row
now sits in checked finite Lean (68 theorems, ~69 KB,
34s check — a real size/time datum for this layer only);
B1/B2a/B2b/B3 and Coleman shape/vanishes (p=5 spelling:
`annihilator_vanishes` / `series_tail_bounds`) remain the
honest blockers, and they are theory, not packaging.** A
theory field filled by transcription makes a leaf
conditional while looking proved: each field is either
proved in-file or carried explicitly in the leaf statement.
R3 keeps H1–H4 exactly, is the last reduction slot, and is
spent only on Jason's explicit approval; nothing here
spends or authorises spending it. Standing LTS constraints
unchanged: single self-contained file per PR, no external
repo imports; forbidden sorry/admit/axiom/native_decide/
macro/syntax/elab/attribute, line-initial `#`, and any
double-quote character, zero textually incl. comments;
CI 30 min / ~7 GB per file; max 3 reductions.

Finite cond2 scoreboard: CAS prod + finite-Lean rows for
t5, t6, t8, t10, t11, t12, t14, C13, C19, C7 vacuous
(`im_eq_pi2Gamma`, validation-only q-run, gate-1 C7 half
open); no CAS row t9 (cond1=0 rescue route), t15 (diag
EXIT:4 precision exhaustion, **not landed, not cond2=0**,
fork still Jason's decision), t16–t18 (anchors
stale-adverse, iso gates blocking). Every cond2 PASS
remains Stage-1/halving, not true-Ann. No header, STATUS
line, or leaf statement may quote any prod/finite rung as
"curve/Branch A/H2 closed". **H2 open.**

## 1. What the gate fold does and does not buy packaging

- Buys: the bridge header is now quotable as-is — gate
  status, [269] debt, and GRH ceilings are in the generated
  text, so an LTS copy inherits them by transcription
  rather than by author memory. Header-only diff +
  byte-identical bodies means the 68-theorem check/axiom
  evidence chain is unbroken; no mutation re-run is owed
  or should be claimed.
- Does not buy: C7 gate-1 closure (still the one verifier
  hole in the landed set — cheapest hole-closure left,
  light main-held protocol in `drafts/c7_verifier_next.md`;
  until it lands every C7 quote carries "acceptance
  exporter-asserted, vacuity route"), C13 certificate-grade
  status ([269] + exporter-asserted certs stand), or any
  theory-field discharge. A leaf importing C13/C7 rows
  before those clear must carry the flags in its header
  verbatim; dropping them silently upgrades the row.

## 2. φ certificates: transcription debt (new since v3)

The φ evidence is currently **log-resident**: per curve a
RESULT line plus `CERT_JSON` certificate rows
`(p, h, bits)` in
`drafts/delta_unit_legendre_<curve>_20261220.log`,
recomputable from g + unit coefficients, pmax_used ≤ 31
against pre-registered Pmax=2000. That is CAS-side
evidence, not submission material. Before any δ claim can
sit in an LTS file, packaging owes, per curve:

1. **Generator transcription, never hand-copy** (same rule
   as cond2 tables): a sole-writer generator emitting the
   certificate rows as Lean data with refuse-to-emit
   asserts binding them to the pinned export sha, the
   honest slack B, and the RESULT line; `--check`
   byte-identical regeneration.
2. **In-file verification shape**: the Lean side must
   re-verify, not trust — h ∣ g mod p, h irreducible,
   Legendre symbols recomputed, F2 rank = t — by
   `decide +kernel`-class finite checks sized before
   committing to a leaf split. Row count is t per curve
   (9–19 rows, h up to degree ~17 coefficients at t10);
   volume is small next to cond2 tables, but decide timing
   at the largest curve (C19, t=19) is unmeasured and
   gates the shape choice, exactly as t16-shaped decide
   timing gates cond2 leaf splits.
3. **Unit-coefficient provenance**: certificates are
   recomputable from `ambientGeneratorCoeffs[0..t-1]`,
   which stay out of LTS files while B1 is absent (v3 §2
   B1) — so either B1/B2a injection lands, or the φ leaf
   carries the coefficient identification as an explicit
   labelled field, or the certificate is stated against
   abstract generators with the identification owed.
   Transcribing bits without that decision would bake a
   conditional claim into a proved-looking file.
4. **Ceiling carriage**: any φ theorem statement/header
   states δ_unit^hi = 0 **with** δ_class status, honest
   slack B, and route (rank-bound provisional B1/B2a vs σ
   needs δ = 0/immunity) in the same sentence. A bare
   "δ = 0" or "GRH removed" theorem name is a
   ceiling-drop defect.
5. **δ_class evidence will owe the same** when it comes:
   GS-route numbers are conditional on unproved 2-tower
   finiteness (shave needed C13/C19 = 1, t16/t15 = 2,
   t10/t17 = 3, t11/t14 = 4, t18/t9 = 6, t12 = 7;
   `drafts/delta_class_queue_v3.md`) and must carry that
   hypothesis in the leaf statement itself, not a comment
   a copy can strip. No δ_class RESULT exists yet; do not
   pre-size leaves around one.

Until 1–4 land for at least one curve end-to-end
(serialized main Lean EXIT:0 + standard axioms), φ is
priced in the estimate but contributes **zero submittable
bytes** — rejudge24's +0.5 LTS (not +1.25) for the sweep
is exactly this debt.

## 3. Per-blocker refresh (theory fields)

### B1 (ambient exhausts K(S,2)) — untouched
Still no Lean proof and no honest field type. Binding
consequences unchanged and now load-bearing twice: any
δ_class ≤ B rank-bound close is PROVISIONAL until B1/B2a
injection is proved, and φ certificates cannot enter LTS
files at full strength while B1 is absent (§2.3).
`ambientGeneratorCoeffs` stay out; provenance headers name
the export instead. Bridge68/gate-fold/φ add rows,
theorems, and certificates — no injection.

### B2a (exported rows = local conditions) — untouched; iso + [269] caveats live in Lean text
Iso rows C19 (1), t16 (2), t17 (2) remain ALGEBRAIC-B2a:
quote kerDimUpper (7/5/7 vs thresholds 16/13/14), never
bare kerDim; replace with true rows or carry the flag into
the leaf statement. C19's label sits in the bridge header
and must survive every downstream copy verbatim. C13's
[269] completeness debt is the same species: adjudicated
and recorded in the header, not discharged — justify under
the 269 rule before import, never gate on `--canonical`.
t10/t11 isoUsed=0 add no B2a debt. C7 gate-1 half-open is
verifier debt, not B2a, but travels the same way (§1).

### B2b/B3 (`selmer_dim_eq`, `rank_le_selmer`) — labelled fields, still owed
Numeric instances are not the bridge; never fill by
`decide` on numerics. Finite-Lean ker-triviality theorems
(incl. t10/t11) are σ-side identities, not
`rank_le_selmer`. Slack labels: honest B per §0.3
(threshold − kerDimUpper; t16 B=8 not nominal 10, t17
B=7 not 9, C19 B=9 not 10 — the nominal-slack misread
would fake closure and must not enter any leaf header).

### C1/C2 (Coleman shape/vanishes) — still the binding constraint
Exactly four Stage-1 D0 rows (C7, C13, C19, t8), **zero
promotions / true-Ann assemblies**. t8 basis audit PASS
retires the convention shadow only; promotion steps 3–5
(S1a/S1b/S1c + theory labels main-supplied → single-row
fused cert, full length-14 row → serialized Lean +
axioms, per `drafts/t8_promotion_exec.md`) remain the
first assembly and the calibration measurement. Gate
everywhere: α₀-unit or c_e Newton polygon, never j0
patterns; Stage-1 rows necessary-not-sufficient; S1a/S1b/
S1c labelled per curve. Until one promotion lands
end-to-end, H2/H3 file sizes are estimates, not
measurements — 68 theorems / 34s measures the finite
bridge, not Coleman.

### GRH labelling (packaging-facing, travels with B1)
Unconditional: C7, t6, t8 (bnfcertify=1), plus t4/t5 (t5
certify 2/1; driver `GRH=unknown` is ignorance, not
conditionality). Everything else landed — t10, t11, t12,
t14, C13, C19 — is GRH-conditional and must say so in the
same sentence as any PASS claim and in any file header
importing its tables; the bridge header does this and
downstream copies must not strip it. φ δ_unit^hi = 0 does
not move any of these labels (§0.3). Certify caps never
silently extended; longer runs and the t15 fork (worst-reps
diag N=6000–6200 vs full N≥5900 at cap 2700–3600s) are
Jason machine-commitment decisions.

## 4. What packaging can do now (no theory required)

1. **C7 verifier slot** (`drafts/c7_verifier_next.md`):
   closes gate 1 wholesale; fold-in via generator only,
   header-only diff, serialized Lean + axiom gate re-owed
   (expect 68/50/18/0). Cheapest quotability gain left.
2. **φ transcription prototype on one curve** (§2.1–2.4),
   smallest first (t9/t10, t=9–10 rows): generator +
   in-file re-verification + ceiling-carrying statement,
   serialized check; measures decide cost and fixes the
   shape for the other ten curves. Authorises no δ claim
   beyond δ_unit^hi = 0 with ceilings.
3. Finite-layer shape stays frozen/packageable at 10
   curves; per-curve files inside ~1,300-line / ~130 KB
   soft ceiling; largest-size (t16-shaped) decide timing
   still owed, not scheduled off stale anchor Ns.
4. Assembly W1 glue integration (copy bodies, don't
   import; fields 10→8) per `drafts/assembly_w1_exec.md` —
   packaging-adjacent, closes nothing, W2 only if import
   cost priced.
5. R3 glue finish pass prepared but **not spent**: header
   rewrite (stale UNCHECKED), import minimisation, both-pin
   checks (repo v4.34.1, submission v4.33.1), lint on exact
   bytes, credits, forbidden tokens zero textually incl.
   comments and double-quotes, standard axioms via scratch
   file never submitted. Jason approval gate before any
   submission.
6. H4 decide-compression timing gate and Coleman-bridge
   dedup still gate leaf-split decisions and precede R3
   submission, since leaf shape freezes then. H1 spectral
   stays a labelled leaf.

## 5. Order from here (LTS-facing slice only)

1. C7 verifier + gate fold (§4.1) and φ transcription
   prototype (§4.2) — light/serialized, either order.
2. t8 promotion steps 3–5 — first true-Ann template +
   Coleman size calibration.
3. Assembly W1, then W2-if-priced.
4. δ_class first slots (C13 Slot V → gated Slot GS; C19
   mirror) — any RESULT enters packaging only with
   tower-finiteness hypothesis in the leaf statement (§2.5).
5. t15 fork: Jason decision recorded pre-launch (default
   B+C cap 1800 held; T1-vs-16+32 ordering to resolve);
   t16–t18 repriced from own diags; t9 rescue — finite
   layer only.
6. B1/B2a injection proof attempt or explicit conditional
   leaf statements (Jason decision which); B2b/B3/shape/
   vanishes discharge or leaf-statement carriage, per §0
   rule.
7. R3 finish pass on Jason approval only. **Nothing
   submitted** at any step of this note.

## Friction footer

- Slowed by: v3 was stale in four places at once again
  (bridge54→68, C13 verifier hole→adjudicated, φ queue
  pending→complete, estimate 83.25/56.25→84.75/57.0), each
  delta owned by a different sheet (status_2217,
  rejudge24, delta_class_queue_v3, next_slots_after_phi);
  the v3 friction ask (one canonical slot-ordering line,
  refresh touches ≤2 authority sheets) is **not yet met** —
  this refresh diffed four. Header-only sha churn
  (dd0514a3…→f2709ae3…) additionally forces every quotable
  sentence to carry its sha or go stale silently.
- Guessed: nothing numerical; estimate quoted from
  rejudge24 as judgement, shas/counts/slacks from
  status_2217 headline sections, bridge size re-measured
  from disk (68 theorems, 68,642 bytes); φ decide timing
  and Coleman size explicitly unmeasured, not estimated.
- Rule that would help: keep the v3 ask, sharpened —
  each landing sheet names the one quotable sentence +
  sha, and refresh sheets quote that sentence instead of
  re-deriving it; plus, new from the φ sweep, any
  certificate landing names its transcription state
  (log-resident / generator-emitted / Lean-checked) in
  the same sentence as the RESULT, so packaging debt is
  visible at landing time, not discovered at refresh.
  Measure: next LTS refresh touches ≤2 authority sheets
  and every certificate it cites carries a transcription
  state.
