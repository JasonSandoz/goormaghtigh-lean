# LTS packaging v3 — refresh after bridge54 / t11 prod (swarm50 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, git, or CAS run
by author; generator/bridge Lean untouched; **nothing submitted,
nothing committed/pushed.** Refresh of
`drafts/lts_packaging_v2.md` (swarm46 7/10) against
`drafts/cond2_rows_landed_v8.md`, `drafts/estimate_rejudge22_20261220.md`,
`drafts/next_slots_after_bridge54.md`,
`drafts/bridge_t10t11_queue_exact.md`, and
`drafts/status_2217.md`. Where this note and v2 differ, this note
wins on what changed since; v2's canonical naming (bare
"B1/B2/C1/C2" banned in LTS-facing text; B2 = B2a+B2b+B3; C1/C2
must name the spelling in the file) and packaging rules stand
unchanged and are restated only where load-bearing.

## 0. Headline: finite layer grew twice, blockers did not move

Three material deltas since v2, none discharges a theory field:

1. **t11 prod CAS landed** (v2: diag-only). Prod v7
   N=4030/4040, cond2=1, depth4, |Y|=4, EXIT:0, Lmax=3957
   benign-tolerance, Q-verifier ok=1 on export sha
   `e0eef35b…4bde` (cond2 v8 §1). Labels whole: **GRH-conditional**
   (`GRH=1`, isoUsed=0, certify EXIT:124 @900s on record),
   Stage-1/halving, not true-Ann, t11 not closed.
2. **Bridge54 landed** (v2: L1 t5/C19 pending, 26 theorems).
   `drafts/h2_stoll_cond2_bridge.lean`, **54 theorems**, eight
   curves C7/C13/t6/t8/t5/C19/t12/t14, sha256
   `c4ce01802c420cbf211972fef6c6e9719fb941d81bb0aec6246b1b4232d7bf65`;
   main serialized check EXIT:0 36s
   (`drafts/check_20261220_cond2_bridge_t12t14.log`), axiom gate
   EXIT:0 30s, **40 axiom-free / 14 propext-only**, no sorryAx
   (cond2 v8 §2; rejudge22 §1). So L1 (t5/C19) and the t12/t14
   extension both landed; v2 §1's "pending / do not assume 40
   theorems" is retired. Mutations, per-mutation labels only:
   t12 col4 flip EXIT:1 binding, t14 qset append EXIT:1 binding,
   col1 flip EXIT:0 **non-binding** — bare "mutations EXIT:1" is
   an overclaim (rejudge22 §1); mutation evidence is
   status-recorded, no drafts/ log, one rung below check/axiom
   logs. Ceilings in-sentence: t12/t14 **GRH-conditional**
   (GRH=true, certify 0/0), t12 amended-gate (exact-loss NOT met
   as written) / t14 benign-tolerance, Stage-1 only; t5 zone3/
   closed_small_t slice only (y>2000, 4∣y), second kernel vector
   UNIDENTIFIED; C19 GRH + ALGEBRAIC-B2a iso row, **kerDimUpper=7,
   never bare kerDim=6**; C13 finite row **not certificate-grade**
   (below); `curve_B` unchanged; **no curve closed, H2 open.**
   Asymmetry not to flatten: t14 enumeration is length=64 ∧ Nodup,
   t12 enumeration is length=128 **only, no Nodup conjunct**
   (cond2 v8 §2).
3. **Estimate rejudge22: ~83% unconditional (78–87, scored
   ~83.25) / ~56% LTS-submittable (51–60, scored ~56.25)**,
   judgement, +0/+~0.25 from rejudge21 — the pre-registered
   bridge54 token fired as written; ceilings (t9, t15 fork, GRH
   removal, theory, Coleman) untouched. v2's 82/55 (rejudge19)
   is stale; do not quote it.

Finite cond2 scoreboard now (cond2 v8 §3): CAS prod rows t5, t6,
t8, t10, t11, t12, t14, C13, C19, C7 vacuous
(`im_eq_pi2Gamma`, validation-only q-run); finite-Lean rows
landed for 8 of those (all but **t10, t11 — CAS-complete,
finite-Lean owed**, grep `cond2_t10`/`cond2_t11`=0 at v8 writing);
no CAS row t9 (cond1=0 rescue route), t15 (diag retry1 N=3460
EXIT:4, precision exhaustion, **not landed, not cond2=0, not a
PASS**, fork undecided — v2 §0 stands), t16–t18 (anchors
stale-adverse). **C13 still has no Q-verifier on record** and its
Selmer verifier FAIL is unadjudicated — still the one verifier
hole in the landed set; its finite row must not shrink `curve_B`
or be quoted certificate-grade. Every cond2 PASS remains
Stage-1/halving, not true-Ann. No header, STATUS line, or leaf
statement may quote any prod/finite rung as "curve/Branch A/H2
closed".

**LTS verdict unchanged in kind: the finite/data layer is now
substantially packageable (8/10 CAS-landed rows in checked Lean);
B1/B2a/B2b/B3 and Coleman shape/vanishes (p=5 spelling:
`annihilator_vanishes` / `series_tail_bounds`) remain the honest
blockers, and they are theory, not packaging.** A theory field
filled by transcription makes a leaf conditional while looking
proved: each field is either proved in-file or carried explicitly
in the leaf statement. R3 keeps H1–H4 exactly, is the last
reduction slot, and is spent only on Jason's explicit approval;
nothing here spends or authorises spending it.

## 1. Next finite step — bridge t10+t11 (54→68), queued, not landed

Queue-exact sheet exists (`drafts/bridge_t10t11_queue_exact.md`,
swarm49 9/10); execution is one serialized main-only slot
(generator edit → staged emits/refusals → diff audit → Lean check
+ axiom gate), swarm quiesced, plain `lean` 4.34.1 import-free,
no Mathlib/`lake build`, `--allow-synthetic` /
`--allow-y-missing-pi2` / `--t4-selmer` banned, never hand-edit
the generated `.lean` or any JSON, any pin drift = stop/re-queue.
Frozen inputs pinned there: t10 s=2 localDim21 N=[1340,1350],
t11 s=4 localDim23 N=[4030,4040], both GRH=true, isoUsed=depUsed=0,
certify 0/0, Q-verifier ok=1 binding the prod export shas
(t10 `stoll_q_t10_verify.log` on `e432f263…`, **not** the v7
regression-export verify2 log; t11
`stoll_q_t11_prod_v7_verify_20261220.log` on `e0eef35b…`);
`enum_nodup=True` both (s≤6 precedent), registry append after t14
(t4 last; non-numeric ORDER deliberate, do not "fix"), target
**68 theorems**, 54 existing theorems byte-identical in diff.
Slot order (`next_slots_after_bridge54.md`): slot 1 t8 Coleman
promotion, slot 2 this bridge, slot 3 t15 fork execution; main
may swap 1/2 recorded, without re-pricing. Pre-registered token:
standalone t10/t11 extension **+0/+0, not a move** (template value
already paid at bridge54), +~0.25 LTS only if it completes the
finite layer as last curve (rejudge22 §3) — it does not, while
t9/t15/t16–t18 lack rows, so quote no estimate bump for it.

Packaging consequences: landing 68 extends the **finite** bridge
only — discharges none of B1, B2a, B2b, B3, shape/vanishes;
"t10/t11 in bridge" must never be quoted as "t10/t11 closed" or
theory progress; GRH-conditional ceilings travel into the file
header. Until its check+axiom logs exist at the new sha, LTS
file-size/leaf-split planning assumes 54 theorems, not 68; after
it lands, those logs + new sha are the only quotable evidence.
This note authorises no execution.

## 2. Per-blocker refresh

### B1 (ambient exhausts K(S,2)) — untouched
Still no Lean proof and no honest field type. Binding
consequences unchanged: any δ≤slack GRH-removal close is
PROVISIONAL until B1/B2a injection is proved;
`ambientGeneratorCoeffs` stay out of LTS files while B1 is absent
(provenance header names the export instead). Bridge54/t11-prod
add rows and theorems, no injection — inventory moves, blocker
identical.

### B2a (exported rows = local conditions) — untouched; iso caveat live in Lean text
Iso rows C19 (1), t16 (2), t17 (2) remain ALGEBRAIC-B2a: quote
kerDimUpper (7/5/7 vs thresholds 16/13/14), never bare kerDim;
replace with true rows or carry the flag into the leaf statement.
C19's label now sits in bridge54's header/sections — it survived
transcription and must survive every downstream copy verbatim; a
leaf or STATUS line dropping it silently upgrades C19. t10/t11/
t12/t14 isoUsed=0 add no B2a debt. C13's unadjudicated Selmer
verifier FAIL is B2a-adjacent debt of a different kind: finite
row present, certificate-grade status withheld (§0).

### B2b/B3 (`selmer_dim_eq`, `rank_le_selmer`) — labelled fields, still owed
Numeric instances are not the bridge; never fill by `decide` on
numerics. Slack labels unchanged by bridge54 (t14 kerDim 6,
thr 11, honest slack 5; t15 slack=7 is a Selmer label, not a
cond2/GRH result, diag unlanded). Finite-Lean ker-triviality
theorems (incl. new `ker_sigma_t12/t14_trivial`) are σ-side
identities, not `rank_le_selmer`.

### C1/C2 (Coleman shape/vanishes) — still the binding constraint
Exactly four Stage-1 D0 rows (C7, C13, C19, t8) and **zero
promotions / true-Ann assemblies**; no Coleman landing since v2.
t11 prod joining t10/t12/t14 as "cond2 done, Coleman row owed"
changes queue membership only. Gate everywhere: α₀-unit or c_e
Newton polygon, never j0 patterns; Stage-1 rows are
necessary-not-sufficient; S1a/S1b/S1c identification remains
labelled per curve. First assembly remains slot 1, the t8
promotion chain (unconditional, α₀-unit, prec10/guard15; ceiling
until it closes: "both halves landed, promotion owed", not
true-Ann, not "t8 closed"; full predicate +~0.5/+~0.5
pre-registered, desk work alone not a move). Until one promotion
lands end-to-end in Lean (EXIT:0 + standard axioms, serialized
main-only), H2/H3 file sizes are estimates, not measurements, and
no leaf file is sized or split on cond2 RESULT lines or bridge
theorem counts — 54 (soon 68) measures finite-bridge size, not
Coleman size.

### GRH labelling (packaging-facing, travels with B1)
Unconditional: C7, t6, t8 (bnfcertify=1), plus t4/t5 (t5 certify
2/1; driver `GRH=unknown` is ignorance, not conditionality).
Everything else landed — t10, t11, t12, t14, C13, C19 — is
GRH-conditional and must say so in the same sentence as any PASS
claim and in any file header importing its tables; bridge54's
header does this and downstream copies must not strip it. A
conditional table cannot enter a file whose header claims
unconditional closure. Certify past the t8/t9 cliff: no slot on
spec, caps never silently extended, longer runs are a Jason
machine-commitment decision — same rule governs any t15 cap raise
(2700–3600s form) and subset-diag acceptance. δ≤slack remains
the GRH-removal route (provisional until B1/B2a; slack absorption
alone never de-conditions a cond2 prod row — name the route);
C13 δ_unit=0 done, δ_class≤8 owed; queue unchanged by bridge54.

## 3. What packaging can do now (no theory required)

1. Finite-layer transcription shape frozen/packageable at 8
   curves: per curve shape/cond1/ker/σ(D0)/cond2/excluded/
   enumeration via sole-writer generator, `decide +kernel`,
   Prelude-only, propext-only cond2/excluded axioms — measured
   check 36s at 54 theorems is the first real size/time datum
   for this layer (not for Coleman). Branch A data ~130 KB
   argues per-t/t-range reduction of H2's own step (not extra R3
   leaves); per-curve files inside ~1,300-line / ~130 KB soft
   ceiling. Largest-size (t16-shaped 56×56) decide timing still
   owed; t16 cond2 pricing stale-adverse, do not schedule the
   timing gate off the old table N.
2. Lean-ready JSON emission in the C7 schema for remaining
   curves (witness length, lossy quadruple, kerDimUpper, exact
   GRH provenance header); t11/t12/t14 exports join with shas
   pinned in §0/§1. Hand-copying tables into Lean remains
   forbidden, generator-asserted only — bridge54 is the worked
   example (byte-identical regression, refusal matrix, diff
   audit).
3. C13 Q-verifier run + Selmer-FAIL adjudication: still the
   cheapest hole-closure in the landed set (light, main-held;
   authorises nothing); until then every C13 quote carries
   "finite row transcribed, not certificate-grade,
   GRH-conditional".
4. Bridge t10+t11 execution when main takes slot 2 (§1 gates);
   packaging treats it as queued until its logs exist. Do not
   pre-write STATUS/leaf text assuming 68 theorems.
5. Mutation-log hygiene: bridge54's binding/non-binding mutation
   results live only in status prose — future serialized slots
   log mutations (command, mutation, EXIT, expected failing
   theorem) to a drafts/ check log (rejudge22 friction rule);
   packaging quotes mutations per-mutation until then.
6. R3 glue finish pass prepared but **not spent**: header
   rewrite (stale UNCHECKED), import minimisation, both-pin
   checks (repo v4.34.1, submission v4.33.1), lint on exact
   bytes, credits (Gemini Neon High everywhere; OpenAI
   `openai/math` + Tariolle only where spectral is used),
   forbidden tokens zero textually incl. comments, standard
   axioms via scratch file never submitted. Jason approval gate
   before any submission.
7. H4 decide-compression timing gate and Coleman-bridge dedup
   (~3,200-line bridge floor before per-curve data) still gate
   leaf-split decisions and precede R3 submission, since leaf
   shape freezes then. H1 spectral stays a labelled leaf (OAI
   closure not inlinable).

## 4. Order from here (LTS-facing slice only)

1. Slot 1 t8 Coleman promotion (desk parallel now; serialized
   Lean instantiation main-only) — first true-Ann template +
   calibration measurement; or recorded 1/2 swap.
2. Slot 2 bridge t10+t11 54→68 (main-only serial slot, §1) —
   finite layer then covers every CAS-landed cond2 row; changes
   no blocker above except inventory.
3. Slot 3 t15 fork: Jason decision recorded pre-launch (full
   tree N≥5190 only with explicit cap raise 2700–3600s /
   worst-reps-only diag N=6200/6210 cap 1800, export discarded /
   structural-park; default B+C desk in parallel), then at most
   one CAS slot; EXIT:4/124 returns to the fork, never
   auto-escalates N or cap. Fork undecided across further swarms
   −~0.25, armed (rejudge22 §3).
4. B1/B2a injection proof attempt or explicit conditional leaf
   statements (Jason decision which); B2b/B3/shape/vanishes
   discharge or leaf-statement carriage, per §0 rule.
5. GRH δ≤slack queue (φ runs t10→t11→t15→t14→…; C13 class
   half) — provisional until B1/B2a; t15's φ position does not
   imply its cond2 row exists.
6. Cond2 completion beyond slot 3: t16–t18 repriced from own
   diags, not the falsified anchor; t9 rescue (pair-check/D1/
   enlarged-Γ before any halving) — finite layer only.
7. R3 finish pass on Jason approval only. **Nothing submitted**
   at any step of this note.

## Friction footer

- Slowed by: v2 was stale in four places at once (L1 pending →
  landed inside bridge54; t11 diag-only → prod landed; t12/t14
  finite rows owed → landed; estimate 82/55 → 83.25/56.25), each
  delta owned by a different sheet (cond2 v8, rejudge22, queue
  sheets, status_2217), so the refresh was a four-way diff, not
  a read. Mutation evidence for bridge54 exists only as status
  prose with binding/non-binding labels — quotable, but one rung
  below the sha-pinned check/axiom logs for the same landing.
- Guessed: nothing numerical; estimate quoted from rejudge22 as
  judgement, shas/counts from cond2 v8 / queue sheets, not
  re-hashed this pass (generator/bridge untouched by
  instruction). Whether slot 1/2 swap is taken is main/Jason
  sequencing — recorded as allowed, not decided here.
- Rule that would help: keep the v2 friction ask — one canonical
  slot-ordering line (predecessor → slot → successor, mode +
  landed/pending token per slot) updated in the swarm that lands
  or kills a slot; `next_slots_after_bridge54.md` is close, but
  LTS refreshes still diff four sheets because estimate, row
  table, and queue each restate the landing. Smallest fix: each
  landing sheet names the one quotable sentence + sha, and
  refresh sheets quote that sentence instead of re-deriving it.
  Measure: next LTS refresh touches ≤2 authority sheets.
