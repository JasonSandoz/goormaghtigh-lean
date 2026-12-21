# LTS packaging v2 — B1/B2/C1/C2 blockers refresh (swarm46 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, git, or CAS run
by author; generator/bridge Lean untouched; **nothing submitted,
nothing committed/pushed.** Refresh of
`drafts/lts_packaging_after_t14.md` (swarm44 10/10) against
`drafts/cond2_rows_landed_v5.md`, `drafts/t15_exit4_fork.md`,
`drafts/estimate_rejudge19_20261220.md`, and
`drafts/lean_L1_after_t15.md`. Where this note and the after-t14
note differ, this note wins on what changed since; the after-t14
note's canonical naming (§1 there) and packaging rules stand
unchanged and are restated only where load-bearing.

## 0. Headline: inventory moved, blockers did not

Two material deltas since after-t14, neither discharges a theory
field:

1. **t15 diag NOT landed.** Attempt1 died silently (no
   RESULT/EXIT); retry1 at N=3460 `EXIT:4`, precision-exhaustion
   FAIL at depth1 (rep32 root/D0, loss_from_N=2717, hidden
   deg_w=14 loss 4024 vs budget 3392, T=68), no RESULT, no
   q-export, no Q-verifier, no prod (cond2 v5 §3). EXIT:4 is
   **not** cond2=0 and not a PASS; toy/calib PASSes are
   preflight only. The 1.3× loss anchor is falsified at its
   first out-of-sample curve; t15 is in a priced fork
   (full tree N≥5190/cap1800 doubly marginal; worst-reps-only
   diag N=6000–6200 measuring Lmax, export discarded; structural
   desk audit) with **no auto-rerun authorised** — cap/subset/
   driver decisions are Jason's (`t15_exit4_fork.md` §5).
   t16–t18 table Ns are stale-adverse by re-anchor.
2. **Estimate rejudge19: ~82% unconditional (77–87) / ~55%
   LTS-submittable (49–60)**, judgement, down ~1.25/~1.25 from
   rejudge18's 83.5/56.0 (EXIT:4 −0.5 by cap-hit analogy + third
   silent death −0.75). Floors drop, ceilings unchanged: no
   ceiling cap (GRH removal, theory, Coleman, t9) was touched.

Finite cond2 layer otherwise as after-t14: prod rows t6, t8,
t10, t12 (amended gate), t14 (benign-tolerance, export sha256
`44ae5462…f1362`), C13, C19; C7 vacuous (`im_eq_pi2Gamma`,
validation-only q-run); t11 diag-only (prod priced Np=4030/4040,
not run); t9 none (cond1=0 rescue route); t15 now attempted-
not-landed (above); t16–t18 none. **C13 still has no Q-verifier
on record** — still the one verifier hole in the landed set.
Every cond2 PASS remains Stage-1/halving, not true-Ann. No
header, STATUS line, or leaf statement may quote t12/t14 (or
any prod rung) as "curve/Branch A/H2 closed"; H2 is open.

**LTS verdict unchanged in kind: the finite/data layer is
increasingly packageable; B1/B2a/B2b/B3 and Coleman
shape/vanishes (p=5 spelling: `annihilator_vanishes` /
`series_tail_bounds`) remain the honest blockers, and they are
theory, not packaging.** Bare "B1/B2/C1/C2" is banned in
LTS-facing text (after-t14 §1): B2 expands to B2a+B2b+B3, and
C1/C2 must name the spelling in the file (GateCert3
`shape`/`vanishes` on Branch B vs the p=5 bridge fields on
3∣t Branch A). A theory field filled by transcription makes a
leaf conditional while looking proved: each field is either
proved in-file or carried explicitly in the leaf statement.
R3 keeps H1–H4 exactly, is the last reduction slot, and is
spent only on Jason's explicit approval; nothing here spends
or authorises spending it.

## 1. L1 t5/C19 bridge — PENDING, and it is finite-layer only

L1 (combined t5 + C19 cond2 bridge extension via
`drafts/gen_cond2_bridge.py`, Stages 0–7 per
`drafts/lean_L1_after_t15.md`) has **not landed**: no
`drafts/check_*t5c19*` log exists, and the authority sheet
records the patch unlanded with generator/bridge pins
re-verified at its writing (generator sha256 `230c9264…2b8c`,
`ORDER = ["c7","c13","t6","t8"]`; bridge sha256 `2f5b94d1…231`,
26 theorems; target 40 theorems / warnings=8). Its predecessor
slot was the t15 diag chain; that chain has now ended
(attempt1 dead, retry1 EXIT:4 — §0), so the serial slot is no
longer CAS-occupied on t15's account, but L1 itself remains
**queued, main-agent-only, foreground in-run, one serialized
Lean slot** (swarm quiesced, computed `reqFree=300Mi` memory
gate before Stage 5/6a/6b/each 6c mutation, import-free plain
`lean` 4.34.1, no Mathlib/`lake build`; any pin drift = stop
and re-queue, never improvise; `--allow-synthetic` /
`--allow-y-missing-pi2` / `--t4-selmer` banned; never hand-edit
the generated `.lean` or any JSON). A t15 failure does not
cancel L1 (independent inputs) and L1 adds nothing to t15; do
not fold a t15 section into the patch. This note authorises
no L1 execution — it records the pending state for packaging.

Packaging consequences, stated so L1's eventual landing is not
over-read:

- L1 extends the **finite** bridge (shape/cond1/ker-σ/σD0/
  cond2/excluded/enumeration identities for t5 and C19). It
  discharges **none** of B1, B2a, B2b, B3, shape/vanishes:
  finite verifiers recompute shape/orthogonality, not the
  injection or the annihilator. "Bridge extended to t5/C19"
  must never be quoted as "t5/C19 closed" or as theory-field
  progress.
- Claim ceilings travel with the rows (L1 sheet): t5 quoted
  separately as zone3/`closed_small_t` slice only (y>2000,
  4∣y), second kernel vector UNIDENTIFIED, unconditional via
  certify 2/1 (driver `GRH=unknown` is ignorance, not
  conditionality), isoUsed=depUsed=0, quadpair warning carried;
  C19 modulo GRH + ALGEBRAIC-B2a iso row, **kerDimUpper=7,
  never bare kerDim=6**, never at C13 strength. S1a/S1b/S1c +
  Coleman remain labelled; t4 vacuity recorded, not in bridge.
- Until Stage 6 is green (6a EXIT:0 at the Stage-5 sha, 6b
  axioms ⊆ {propext} with `cond2_*` propext quoted as-is, four
  mutations EXIT:1), LTS file-size/leaf-split planning must
  not assume the 40-theorem bridge; after it lands, the two
  check logs + new bridge sha are the only quotable evidence,
  and docs update at Stage 7 only.

## 2. Per-blocker refresh

### B1 (ambient exhausts K(S,2)) — untouched
Still no Lean proof and no honest field type
(`lts_selmer_cert_bridge.md` §0/§5). Binding consequences
unchanged: any δ≤slack GRH-removal close is PROVISIONAL until
B1/B2a injection is proved; `ambientGeneratorCoeffs` stay out
of LTS files while B1 is absent (provenance header names the
export instead). t15's EXIT:4 adds no export and L1's pending
t5/C19 sections add no injection — inventory moves, blocker
identical.

### B2a (exported rows = local conditions) — untouched; iso caveat unchanged
Iso rows C19 (1), t16 (2), t17 (2) remain ALGEBRAIC-B2a: quote
kerDimUpper (7/5/7 vs thresholds 16/13/14), never bare kerDim;
replace with true rows or carry the flag into the leaf
statement. L1 makes this concrete for C19: its bridge section
will carry the ALGEBRAIC-B2a label into Lean-adjacent text, so
the label must survive transcription verbatim — a generated
section that drops the iso flag would silently upgrade C19's
strength. t12/t14 isoUsed=0 add no B2a debt.

### B2b/B3 (`selmer_dim_eq`, `rank_le_selmer`) — labelled fields, still owed
Numeric instances (e.g. fake+kerPsi ≤ t−3) are not the bridge;
never fill by `decide` on numerics. Slack table unchanged by
t15/L1 (t14: kerDim 6, thr 11, honest slack 5; GRH δ both
halves unbounded there, φ Legendre run queued after t10/t11
template). t15 slack=7 (kerDimUpper=5, isoUsed=0) is a Selmer
label, not a cond2 or GRH-removal result, while its diag is
unlanded.

### C1/C2 (Coleman shape/vanishes) — still the binding constraint
Exactly four Stage-1 D0 rows (C7, C13, C19, t8) and **zero
promotions / true-Ann assemblies**; no Coleman landing since
after-t14. t12/t14 p5/p3 exports are queueable on
validator/template gates only (their cond2 is done); t14 has
no Coleman row yet; t11 diag-only; t15–t18 cond2-first, and
t15's fork now gates even its cond2. Gate everywhere: α₀-unit
or c_e Newton polygon, never j0 patterns; Stage-1 rows are
necessary-not-sufficient. First assembly remains the t8
promotion chain (unconditional, α₀-unit, prec10/guard15), C7
calibration second. Until one promotion lands end-to-end in
Lean (EXIT:0 + standard axioms, serialized main-only), H2/H3
file sizes are estimates, not measurements, and no leaf file
is sized or split on cond2 RESULT lines — L1's 26→40 theorem
growth included (it measures finite-bridge size, not Coleman
size).

### GRH labelling (packaging-facing, travels with B1)
Unconditional: C7, t6, t8 (bnfcertify=1; t6/t8 log field
`GRH=unknown` is driver ignorance), plus t4/t5. Everything
else landed — t10, t11 diag, t12, t14, C13, C19 — is
GRH-conditional and must say so in the same sentence as any
PASS claim and in any file header importing its tables; t15's
labels (GRH-conditional, s=5, isoUsed=0) attach to a non-row
and license no claim at all. A conditional table cannot enter
a file whose header claims unconditional closure. Certify past
the t8/t9 cliff: no slot on spec, caps never silently
extended, longer runs are a Jason machine-commitment decision
— the same rule now also governs any t15 cap raise
(2700–3600s form) and any subset-diag acceptance. δ≤slack
remains the GRH-removal route; C13 δ_unit=0 done, δ_class≤8
owed; queue positions unchanged by t15 EXIT:4 or L1 pending.

## 3. What packaging can do now (no theory required)

1. Finite-layer transcription shape stays frozen/packageable:
   per curve 3 `decide +kernel` F2 matrix identities + shared
   generic finrank theorem; Branch A data ~130 KB argues
   per-t/t-range reduction of H2's own step (not extra R3
   leaves); per-curve files inside the ~1,300-line / ~130 KB
   soft ceiling. Largest-size (t16-shaped 56×56) decide timing
   still owed before committing the encoding — and t16's own
   cond2 pricing is now stale-adverse (§0), so do not schedule
   the timing gate off the old table N.
2. Lean-ready JSON emission in the C7 schema for C13/C19/
   Branch A (witness length, lossy quadruple, drop large-prime
   primality field, kerDimUpper, exact GRH provenance header);
   t14's export joins with sha pinned in §0. Hand-copying
   tables into Lean remains forbidden, generator-asserted only
   — L1 is the worked example of the rule (sole-writer
   generator, byte-identical regression, refusal matrix).
3. C13 Q-verifier run: still the cheapest hole-closure in the
   landed set (light, main-held slot; authorises nothing).
4. L1 execution when main takes the serial slot (§1 gates);
   packaging treats it as pending until its two check logs
   exist. Do not pre-write STATUS/leaf text assuming 40
   theorems.
5. R3 glue finish pass prepared but **not spent**: header
   rewrite (stale UNCHECKED), import minimisation, both-pin
   checks (repo v4.34.1, submission v4.33.1), lint on exact
   bytes, credits (Gemini Neon High everywhere; OpenAI
   `openai/math` + Tariolle only where spectral is used),
   forbidden tokens zero textually incl. comments, standard
   axioms via scratch file never submitted. Jason approval
   gate before any submission.
6. H4 decide-compression timing gate and Coleman-bridge dedup
   (~3,200-line bridge floor before per-curve data) still gate
   leaf-split decisions and precede R3 submission, since leaf
   shape freezes then. H1 spectral stays a labelled leaf (OAI
   closure not inlinable).

## 4. Order from here (LTS-facing slice only)

1. L1 t5/C19 bridge (main-only serial slot, §1) — finite-layer
   completion; changes no blocker above except inventory.
2. t8 Coleman promotion → calibration measurement (lines/
   decides/time) → replace H2/H3 size estimates.
3. B1/B2a injection proof attempt or explicit conditional leaf
   statements (Jason decision which); B2b/B3/shape/vanishes
   discharge or leaf-statement carriage, per §0 rule.
4. GRH δ≤slack queue (φ runs t10→t11→t15→t14→…; C13 class
   half) — provisional until B1/B2a; t15's φ position does not
   imply its cond2 row exists.
5. Cond2 completion: t15 fork decision (Jason: cap / subset
   diag / driver audit / ordering / N ceiling) before any
   rerun; t11 prod filler; t16–t18 repriced from own diags,
   not the falsified anchor; t9 rescue — finite layer only.
6. R3 finish pass on Jason approval only. **Nothing submitted**
   at any step of this note.

## Friction footer

- Slowed by: "after t15" changed meaning between the two
  authority generations — L1's sheet sequences it after a t15
  chain that has since ended in death + EXIT:4, so "pending"
  had to be established by absence (no `check_*t5c19*` log)
  plus the sheet's unlanded pins, not by a status line; and
  the after-t14 note's forward queue (t15 diag next, estimate
  83/56) was stale in three places at once (cond2 v5, fork,
  rejudge19), each in a different file.
- Guessed: nothing numerical; estimate quoted from rejudge19
  as judgement. Whether the freed t15 slot should go to L1
  before t11 prod / t15-fork options is main/Jason sequencing
  — recorded as pending, not decided here. L1 pin values are
  quoted from `lean_L1_after_t15.md`, not re-hashed this pass
  (generator/bridge untouched by instruction).
- Rule that would help: one canonical slot-ordering line kept
  current in a single file (predecessor → slot → successor,
  execution mode + reqFree + landed/pending token per slot),
  updated in the same swarm that lands or kills a slot; LTS
  refreshes then diff one line instead of re-deriving order
  from queue sheets, absence greps, and estimate sheets.
  Candidate for agents.md trouble log (second occurrence of
  this friction family: after-t14 §friction, L1 sheet
  §friction).
