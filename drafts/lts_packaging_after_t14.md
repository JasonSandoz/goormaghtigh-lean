# LTS packaging after t14 — B1/B2/C1/C2 refresh

Date: 2026-12-20 (swarm44 10/10). Scope: refresh of LTS packaging blockers
B1/B2/C1/C2 in light of the t14 halving production landing. Nothing
submitted, nothing committed/pushed. No Lean, git, or CAS run for this note;
all statements below are read off existing drafts/logs in this repo.

Sources read this pass: `drafts/cond2_rows_landed_v4.md` (swarm43),
`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log` tail +
`drafts/stoll_q_t14_prod_v7_verify_20261220.log`,
`drafts/lts_packaging_plan.md`, `drafts/lts_next.md`,
`drafts/lts_selmer_cert_bridge.md`, `drafts/lts_coleman_p5_bridge.md`,
`drafts/lts_gatecert_bridge.md`, `drafts/coleman_remaining.md`,
`drafts/grh_removal_queue.md`, `drafts/estimate_rejudge18_20261220.md`,
`drafts/next_slots_after_t14diag.md`, STATUS.md B1/B2/C1/C2 lines.
Supersedes the LTS-blocker wording in `lts_next.md` (2026-12-19
21:50 PST) and `coleman_remaining.md` (swarm36) where they predate
the t12/t14 prod landings; those files' sequencing otherwise stands.

## 0. Headline: t14 moves the finite layer, not B1/B2/C1/C2

t14 prod retry1 LANDED quotable: `RESULT stoll_q t=14 s=6 cond2=1
tag=q_computed depth=4 |Y|=4 N=2510/2520 stable=1 constancy=mod4
calib=1 GRH=1 isoUsed=0`, EXIT:0, Q-verifier ok=1 VERIFY_EXIT:0 on
`stoll_q_t14_export.json` sha256 `44ae5462…f1362`, loss
Lmax=2425 vs diag 2426 under the pre-registered benign-tolerance
gate, `claim=quotable_benign_tolerance GRH=1 Stage1-not-trueAnn
H2-open` (cond2 v4 §3). With t12 prod (amended gate, v4 §2), the
cond2 finite layer now reads: prod rows t6, t8, t10, t12, t14,
C13, C19; C7 vacuous (`im_eq_pi2Gamma`, validation-only q-run);
t11 diag-only (prod priced Np=4030/4040, not run); t9 none
(cond1=0 genuine, rescue route, not this queue); t15–t18 none yet
(t15 diag repriced N=3460 is next CAS slot per
`next_slots_after_t14diag.md`). C13 still has **no Q-verifier on
record** (exporter-asserted only, v4 table) — the one verifier
hole in the landed set.

None of that discharges a theory field. Every cond2 PASS is
Stage-1/halving, not true-Ann; t14's own gate line says so.
Estimate after t14: ~83% unconditional / ~56% LTS-submittable
(rejudge18, judgement; ranges 78–87 / 50–60 unchanged — the
landing touches none of the caps: GRH removal, theory, Coleman,
t9). **LTS packaging verdict unchanged in kind, improved in
inventory: the finite/data layer is increasingly packageable;
B1/B2/C1/C2 remain the honest blockers and are theory, not
packaging.** Do not let the t12+t14 prod rungs be quoted as
"t12/t14 closed", "Branch A closed", or "H2 closed" in any
header, STATUS line, or leaf statement.

## 1. Naming: B2 and C1/C2 are overloaded — freeze canonical names

STATUS/plan shorthand "B1/B2/C1/C2" collides with finer labels in
the bridge notes, and a submission header using the shorthand
will be misread. Canonical expansion to use in every LTS-facing
document from here:

- **B1** — ambient exhausts K(S,2) (computed-ambient injection,
  Selmer side). No Lean proof, no honest field type yet
  (`lts_selmer_cert_bridge.md` §0/§5).
- **B2** = **B2a** (exported rows are exactly the local
  conditions; pairing rows; iso rows at C19/t16/t17 are
  ALGEBRAIC-B2a, not exact rows) + **B2b** (`selmer_dim_eq`,
  fake-to-true via ker ψ) + **B3** (`rank_le_selmer`,
  rank ≤ Selmer dim). B2b/B3 exist as labelled theory fields;
  B1/B2a are absent fields / named obligations.
- **C1/C2** (Coleman) = GateCert3 `shape` (series shape,
  v₃(F_α(P)) = m on the endgame disk) / `vanishes` (true-Ann
  annihilator vanishes on solutions) on Branch B, and the
  p=5 bridge fields C1 `annihilator_vanishes` / C2
  `series_tail_bounds` (C3 `diskOf_spec` separately dischargeable
  elementarily) on 3∣t Branch A. Same obligation family, two
  field spellings — headers must name the spelling in the file,
  not just "C1/C2".

Packaging rule (unchanged, restated because t14 tempts
relabelling): a theory field cannot be a structure field filled
by transcription — that makes the leaf conditional while looking
proved. Each of B1/B2a/B2b/B3/C1/C2 must either (a) be proved
in-file, or (b) appear explicitly in the leaf statement so a
later per-leaf reduction discharges it. There is no spare R3
slot: R3 keeps H1–H4 exactly, is the last reduction slot, and is
spent only on Jason's explicit approval (`lts_gatecert_bridge.md`,
`lts_next.md`). Nothing in this note authorises spending it.

## 2. Per-blocker refresh after t14

### B1 (ambient exhausts K(S,2)) — untouched by t14
Still no Lean proof / field type. Consequence already recorded
and still binding: any δ≤slack GRH-removal close is PROVISIONAL
until B1/B2a injection is proved (`grh_removal_queue.md`
accounting); `ambientGeneratorCoeffs` stay out of LTS files
(provenance header names the export instead) while B1 is absent.
t14 adds one more GRH=1 export whose ambient is un-injected —
inventory up, blocker identical.

### B2a (rows = local conditions) — untouched; iso caveat unchanged
Finite verifiers recompute shape/orthogonality, not B2a. Iso
rows C19 (1), t16 (2), t17 (2) remain ALGEBRAIC-B2a: quote
kerDimUpper (7/5/7 vs thresholds 16/13/14), never bare kerDim;
replace with true rows or carry the flag into the leaf
statement. t14 isoUsed=0, so it adds no new B2a debt — the
cleanest label set of the s≥6 prod rows alongside t12.

### B2b/B3 (fake-to-true, rank ≤ Selmer) — labelled fields, still owed
Numeric instances (e.g. fake+kerPsi ≤ t−3) are not the bridge;
never fill by `decide` on numerics. Slack table unchanged by
t14 (kerDim 6, thr 11, honest slack 5; GRH δ both halves
unbounded, φ Legendre run queued after t10/t11 template).

### C1/C2 (Coleman shape/vanishes) — the binding constraint now
Exactly four Stage-1 D0 rows exist (C7, C13, C19, t8) and **zero
promotions / true-Ann assemblies** (`coleman_remaining.md`
headline, still current — no Coleman landing since). t14 has no
Coleman row at all (p3 export owed; cond2-first queueing in that
sheet is now satisfied for t14, so its row is unblocked behind
the t8-template parametrisation, not behind cond2). Updated
row-owed list vs swarm36: t12 and t14 cond2 are done, so their
p5/p3 exports are queueable on the validator/template gates
only; t11 still diag-only; t15–t18 still cond2-first. Gate
everywhere: α₀-unit or c_e Newton polygon, never j0 patterns;
Stage-1 rows necessary-not-sufficient. First assembly = t8
promotion chain (cleanest labels: unconditional, α₀-unit,
prec10/guard15), C7 calibration second — this supersedes
`lts_next.md` step 2's C7-first ordering for the calibration
artifact. Until one promotion lands end-to-end in Lean
(EXIT:0 + standard axioms, serialized main-only), H2/H3 file
sizes remain estimates, not measurements (packaging plan
decision 2), and no leaf file should be sized or split on
cond2 RESULT lines.

### GRH labelling (packaging-facing, travels with B1)
Unconditional: C7, t6, t8 (bnfcertify=1; t6/t8 log field
`GRH=unknown` is driver ignorance — do not quote as conditional),
plus t4/t5. Everything else landed, t14 included, is
GRH-conditional and must say so in the same sentence as any
PASS claim and in any file header importing its tables. A table
with a conditional GRH flag cannot enter a file whose header
claims unconditional closure. Certify past the t8/t9 cliff:
no slot on spec; longer runs are a Jason machine-commitment
decision, caps never silently extended. δ≤slack is the route;
C13 δ_unit=0 done, δ_class≤8 owed; t14 δ queue position
unchanged by its cond2 landing.

## 3. What packaging can do now (no theory required)

1. Finite-layer transcription shape is frozen and packageable:
   per curve 3 `decide +kernel` F2 matrix identities + shared
   generic finrank theorem; Branch A data ~130 KB in one file
   argues per-t/t-range reduction of H2's own step (not extra
   R3 leaves); per-curve files sit inside the ~1,300-line /
   ~130 KB soft ceiling. Largest-size (t16-shaped 56×56)
   decide timing still owed before committing the encoding.
2. Lean-ready JSON emission in the C7 schema for C13/C19/
   Branch A (schema fixes: witness length, lossy quadruple,
   drop large-prime primality field, kerDimUpper, exact GRH
   provenance header) — t14's export joins that queue with its
   sha256 pinned above; hand-copying tables into Lean remains
   forbidden, generator-asserted only.
3. C13 Q-verifier run to close the one verifier hole in the
   landed cond2 set (cheap, main-held slot; authorises nothing
   by itself).
4. R3 glue finish pass prepared but **not spent**: header
   rewrite (stale UNCHECKED), import minimisation, both-pin
   checks (repo v4.34.1, submission v4.33.1), lint on exact
   bytes, credits (Gemini Neon High everywhere; OpenAI
   `openai/math` + Tariolle only where spectral is used),
   forbidden tokens zero textually incl. comments, standard
   axioms via scratch file never submitted. Jason approval gate
   before any submission; nothing committed/pushed/submitted
   without it.
5. H4 decide-compression timing gate and Coleman-bridge dedup
   (~3,200-line bridge floor before per-curve data) still gate
   leaf-split decisions and should precede R3 submission,
   since leaf shape freezes then. H1 spectral stays a labelled
   leaf (OAI closure not inlinable).

## 4. Order from here (LTS-facing slice only)

1. t8 Coleman promotion → calibration measurement (lines/
   decides/time) → replace H2/H3 size estimates.
2. B1/B2a injection proof attempt or explicit conditional leaf
   statements (Jason decision which); B2b/B3/C1/C2 discharge or
   leaf-statement carriage, per §1 rule.
3. GRH δ≤slack queue (φ runs t10→t11→t15→t14→…; C13 class half)
   — provisional until B1/B2a.
4. Cond2 completion t15 diag (N=3460) → t16/t17/t18, t11 prod
   filler, t9 rescue — finite layer only, changes no blocker
   above except inventory.
5. R3 finish pass on Jason approval only.

## Friction footer

- Slowed by: B1/B2/C1/C2 shorthand means three different label
  sets across STATUS, the Selmer bridge (B2a/B2b/B3), GateCert3
  (shape/vanishes), and the p5 bridge (C1/C2/C3 field names);
  assembling this refresh required expanding each occurrence
  by hand, and `coleman_remaining.md`/`lts_next.md` sequencing
  (t12/t14 cond2-owed, C7-first calibration) was stale in ways
  only visible against cond2 v4.
- Guessed: nothing numerical; estimate quoted from rejudge18
  as judgement, not recomputed. Whether t8-first vs C7-first
  calibration is settled beyond `coleman_remaining.md`'s
  assertion was not independently verified.
- Rule that would help: LTS-facing docs use the expanded
  canonical names (B1, B2a, B2b, B3, shape/vanishes or the p5
  field names) at first use in every file, never bare
  "B1/B2/C1/C2"; and any sheet with a per-curve queue gets a
  dated superseding line in the same swarm that lands a RESULT
  changing a row (t12/t14 cond2, calibration order), so the
  next packaging refresh is a diff, not a re-derivation.
  Candidate for agents.md trouble log.
