# Coleman true-Ann assembly gates after t14 — next gates + Stage-1 ceilings (swarm44 6/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Synthesis of
landed drafts/logs only; authorises no run (main owns the serial
slot, one heavy CAS at a time, Lean checks main-only serialized).
Updates `drafts/coleman_remaining.md` (swarm36, ~12:02) for the
two cond2 landings since it was written; it does not replace
`drafts/coleman_assembly_next.md` §0 or
`drafts/coleman_promotion_next.md` (t8 promotion argument).

**Headline: t12 and t14 cond2 prod rows landed, and that moves
exactly one true-Ann gate — t12/t14 join t10 in the
"cond2-done, Coleman row owed, promotable on row landing" class.
Nothing else moved. Coleman Stage-1 exports on disk are still
exactly four (C7, C13, C19, t8; rechecked this turn, newest
export log is still the t8 one), promotions / true-Ann
assemblies are still zero, and H2 is open.** A cond2 PASS is
the membership half only; a Stage-1 row is the annihilator half
only; both halves together still are not a true annihilator
until the five assembly parts close per curve (§2). No curve
closed, no % bump from t12/t14 cond2 alone.

## 0. What changed since `coleman_remaining.md`

| curve | was (swarm36) | now | quotable ceiling (labels same sentence) |
|---|---|---|---|
| t12 | diag in flight, no RESULT; p5 Exact-3 row owed after cond2 | cond2 **prod** `halving_t12_prod_v7_n1970_20261220.log`: cond2=1 depth4 \|Y\|=4 N=1970/1980 stable mod4 calib=1 EXIT:0, Q-verifier ok=1 on prod export; exact-loss gate superseded, amended benign gate (`t12_loss_shift_reconcile.md`, prod Lmax=1889 vs diag 1896) | "t12 cond2 q_computed PASS (v7 prod), GRH-conditional, Stage-1/halving not true-Ann, isoUsed=0, halve acceptance driver-trust, amended-gate wording" — never bare PASS (`cond2_rows_landed_v4.md` §2) |
| t14 | cond1=1 s=6, no cond2; "cond2 diag→prod queue first" | cond2 **prod retry1** `halving_t14_prod_v7_n2510_retry1_20261220.log`: `RESULT stoll_q t=14 s=6 cond2=1 … N=2510/2520 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0` EXIT:0, Q-verifier ok=1 (`stoll_q_t14_prod_v7_verify_20261220.log`, export sha256 `44ae5462…f1362`), benign-tolerance loss gate satisfied (prod Lmax=2425 vs diag 2426, minprec=95≥64, Y_equal=True) | "t14 cond2 q_computed PASS (v7 prod retry1), GRH-conditional, Stage-1/halving not true-Ann, isoUsed=0, driver-trust, `claim=quotable_benign_tolerance`" — tail itself says Stage1-not-trueAnn, H2-open (`cond2_rows_landed_v4.md` §3) |
| t15 | cond2 diag→prod queue | diag queue-ready at repriced **N=3460** (`t15_diag_queue_exact.md`, swarm43; stale N=7180/9000 must not launch), not yet run at writing | diag = pricing only when it lands; GRH, s=5, slack 7, norm-audit discharge owed — no PASS/cond2 claim from a diag |
| Coleman rows | 4 Stage-1 rows, 0 promotions | unchanged: C7/C13/C19/t8 exports only; no t10/t12/t14 (or any new) Coleman export on disk | §1 ceilings apply verbatim |

Consequence for ordering: the swarm36 queue note "t14: cond2
first" and "t12: diag outcome prices prod" are spent. Both
curves now wait only on (a) their Coleman row slot and (b) the
shared promotion template — same position t10 already occupied.
The cond2 lane's next items (t15 diag N=3460, t11 prod
Np=4030/4040 on main/Jason decision, C13 Q-verifier light run,
t16/t17 iso-gated, t18) are a separate lane from the Coleman
export lane; neither lane's landing substitutes for the other.

## 1. Stage-1 ceilings — what each landed piece may be quoted as

These ceilings are the claim limits until the §2 gates close.
Exceeding one in any status/estimate/docs sentence is the error
this sheet exists to prevent.

1. **Stage-1 Coleman row alone** (C7, C13, C19, t8): a finite
   named row annihilating log D0 to exported precision, gate
   certified on the named row (α₀-unit or c_e Newton polygon,
   never j0 sets; Branch B p3 A(2) gate; 3∣t p5 one row must
   gate **all** unknown disks, intersection dimension reported
   before the named row). Ceiling wording: "Stage-1 row on
   disk, necessary-not-sufficient". It is not an exact
   differential, not membership, not a true annihilator.
   kernel_dim=2g−1 (D0-log, e.g. t8 kernel_dim=13) ≠ Selmer
   kerDim (t8: 3); dimension counting never yields a gate row.
2. **cond2 prod PASS alone** (now t6, t8, t10, t12, t14, C13,
   C19; C7 vacuous `im_eq_pi2Gamma`; t11 diag-only): finite
   Stoll membership data Y ∩ im σ ⊆ π₂(Γ) at exported depth/N,
   Q-verifier ok=1 where on record (**C13 still has no
   Q-verifier RESULT** — exporter-asserted only,
   `cond2_rows_landed_v4.md` §1/§4). Ceiling: "cond2
   q_computed PASS, Stage-1/halving not true-Ann" + per-curve
   labels (GRH except t6/t8/C7 unconditional; isoUsed C19=1
   quote kerDimUpper=7 never bare 6; halve acceptance
   driver-trust, cert witnesses unexported; t12 amended-gate /
   t14 benign-tolerance loss wording). Diag rows (t11, future
   t15) ceiling lower: pricing data, never PASS.
3. **Row + cond2 both on disk** (today: C7, C13, C19, t8):
   ceiling is "both halves landed, promotion owed". Still not
   true-Ann: exact lift, theory identification S1a/S1b/S1c,
   shape fields, and Lean instantiation are separate parts
   (§2), and per-curve labels (C13 GRH + [269] completeness
   audit + δ_class≤8 slack; C19 GRH + iso-row trust gate;
   C7 GateCert3 shape/vanishes) travel until discharged.
4. **Finite Lean layer EXIT:0** (transcribed Bool data, e.g.
   Branch B bridge, t6/t8 cond2 bridge propext-only): ceiling
   is "finite-data ceiling, audited, axioms as recorded, not
   wired into `curve_A`/`curve_B`". It closes no curve and
   discharges no identification field.
5. **True-Ann** may be quoted for a curve only when all five
   parts in §2 are closed for that curve with labels stated;
   "curve closed" additionally needs the bridge/LTS wiring.
   Labels never import across curves; unconditionality of
   t6/t8/C7 (bnfcertify=1) lends nothing to GRH neighbours.

## 2. Next true-Ann assembly gates, in order

Five parts per curve (unchanged from assembly sheet §0):
**(i)** Stage-1 gate row, **(ii)** exact lift, **(iii)** Stoll
cond1/cond2 membership, **(iv)** shape C2/C3 (+ theory
S1a/S1b/S1c, B1/B2/C1/C2), **(v)** Lean instantiation EXIT:0
with standard axioms. Gates below are the next instances;
main sequences slots, this sheet authorises none.

- **G1 — t8 promotion (template, first, do not parallel-staff
  a second shape before it lands).** Basis-factor/pivot audit
  → exact lift α=ω₀+c·ω₁₃ (c≡19980 mod 3^10) → S1a/S1b/S1c
  labels → single-row fused cert (no vacuous log fill, no
  two-row rank substitution) → serialized Lean EXIT:0 +
  standard axioms (`coleman_remaining.md` §2,
  `coleman_promotion_next.md`). t8 is the cleanest instance:
  row `coleman_t8_p3_logD0_export_v2.json`, gate
  alpha0_hol_mod3=1, prec10/guard15 stable, unconditional,
  cond2 prod + verifier ok=1. Every later promotion copies
  this shape; a shape defect found at t14 instead of t8 costs
  a GRH curve's slot to debug.
- **G2 — C7 calibration assembly (second).** Cond2 vacuous
  (never "proved by halving"; validation run is plumbing
  licence only), Stage-1 row `[1,0,…]` A(2)=1, unconditional
  isoUsed=0; owed: GateCert3 shape/vanishes fields. Branch B
  template for C13/C19.
- **G3 — Coleman exports for cond2-done curves, in slot
  order: t10 p3 → t5 p5 → t6 p5, with t12 p5 / t14 p3 now
  promotable-on-landing behind them** (t11/t12-row-banking
  note from swarm36 is superseded for t12: its row now
  promotes on landing like t10's; t11 row still banks only,
  no prod cond2). Per curve: t10 p3 GRH; t5 p5 multi-disk
  unconditional; t6 p5 **no exporter exists yet** (validator +
  spec only, ramified disk (1,0) mod 5, schema v1/v2 decision
  pre-coding, depUsed=1, zero slack kerDim=3=thr, empty clean
  intersection possible, no backup prime); t12 p5 Exact-3
  (2 known disks, cheapest Branch A gate, GRH slack 2 — write
  the p5 validator shape once for t6/t5/t12 or accept writing
  it twice); t14 p3 GRH slack 5 s=6 (exporter currently
  t=8-hardcoded; parametrise on the t8 template, as priced
  for t11). Slot discipline per export: one serialized CAS
  slot, cap 900s judgement (~30× t8's 29.08s anchor; expiry =
  record + reprice, never silent extension), validator
  `--strict` + eyeball pins (basis_factor shape,
  branch/slice/gate_disks are validator gaps) + sha256 in the
  same slot, or it did not happen. Gate-failure routing
  pre-registered: c_e polygon rows → subdisk refinement →
  backup prime (new bridge cost) → Route B generator search
  for that curve only on a logged Route-A failure (precision
  EXIT:4 is not that failure; Route B unpriceable, no Magma).
- **G4 — Branch B promotions C13 then C19, label gates
  first.** C13: Q-verifier run on the q-export (light, still
  owed) + [269] completeness discharge before import +
  δ_class≤8 for GRH removal (δ_unit=0, slack 8); promotion
  writeup on C7 template. C19: iso-row trust gate (true row
  or B2a justification) before cond2 is quoted as more than
  finite data; quote kerDimUpper=7 throughout. Do not flatten
  C7/C13/C19 strengths (vacuous-unconditional /
  q_computed-GRH-[269] / q_computed-GRH-iso).
- **G5 — Remaining membership + rows (cond2 lane feeding
  G3-style exports):** t15 diag N=3460 → prod priced from its
  own Lmax (never auto-queued) → p5 export (4 disks; backup
  p11 Exact-3 only if p5 gate fails; norm-audit discharge
  recorded); t11 prod Np=4030/4040 main/Jason decision →
  p3 export; t16/t17 iso gate (Route A exact square cert or
  written Route C; quote kerDimUpper 5/7) before cond2, then
  p3 exports, star-defer behind t18 if undischarged; t18 p5
  export last (g=17, y≡1 disks, GRH slack 4 binding for
  δ≤slack, no spectral height bound — last must not starve);
  t4 halving + export both owed (unconditional, ker at
  threshold). t19 reuses C19; t20/t21 height+finite and t22
  eliminated are wiring only, no Coleman slot.
- **G6 — t9 rescue (separate, blocks only t9).** cond1=0
  genuine at s=4=kerDim, kerSigmaDim=1, GRH, clgp order 2;
  no Coleman row queues until the rescue exit (enlarged-Γ
  Stoll vs finite-index classical) is known, since the
  annihilation target differs (log D0 and log D1, dim g−2=6,
  vs classical). Blocking gates unchanged from swarm36 §3:
  G-paircheck (`drafts/pari_t9_paircheck.log` absent, spec
  only, cap 300s main slot) then G-driver
  (`drafts/t9_gen_search.py` absent, main creates, sha256
  pinned pre-run). Stale cond1=1 shorthand in
  `branchA_t9t10_export_queue.md:26`,
  `lts_coleman_p5_bridge.md:24`, `lts_packaging_plan.md:29`
  still to strike on next docs fold-in.
- **G7 — GRH removal + theory + bridge landing.** δ≤slack
  route per GRH curve (certify timeouts on record; longer
  certify runs are Jason machine-commitment decisions, caps
  never silently extended); theory fields B1/B2/C1/C2 and
  S1a/S1b/S1c per curve; bridge landing `curve_A ≤19`, LTS/R3
  leaves H1–H4 kept; nothing submitted without Jason
  approval (14cc796 was that commit, not a licence).

## 3. Do-not list (unchanged, restated for the t14 state)

- No "t12/t14 closed", "Branch A closed", unqualified
  "true-Ann", or % bump from cond2 landings; no diag quoted
  as prod/PASS (t11 now, t15 next).
- No GRH/iso/[269]/depUsed/norm-audit label dropped or
  imported across curves; no bare C19 kerDim=6, t16=3, t17=5
  while iso rows stand; no exact-loss wording resurrected
  for t12/t14.
- No vacuous fills, hand-edited JSON, hand-copied row tables
  into Lean — generator-transcribed, byte-identical
  regeneration; no second promotion shape staffed before G1.
- No silent cap extension on EXIT:4/124; no Coleman export
  slot spent on t9 before G6 exit is known.

## Friction footer
- Trouble: "after t14" invites reading the cond2 lane's
  progress as true-Ann progress — two prod landings changed
  queue membership (t12/t14 promotable-on-row) but zero
  assembly parts closed, and the four-row/zero-promotion
  Coleman state is identical to swarm36. Rule: every
  post-landing sheet opens with the unchanged-counts line
  (exports / promotions / curves closed) before the delta
  table, as §0 does here; measure: next sheet's headline
  needs no correction pass. Prune if two sheets in a row
  carry it unprompted.
- Trouble: ceilings live in five different sheets (assembly
  §0, promotion §0–1, cond2 v4 §2–4, remaining §4, t15 queue
  header) with per-curve label strings that must be quoted
  whole; reconstructing t12/t14 quotable wording required
  cond2 v4, not the Coleman sheets. Rule: §1 here is the
  single ceiling index — future landed-row sheets append
  their quotable string to it same-turn rather than minting
  a new wording home.
- Guessed: export slot order t10→t5→t6→(t12,t14) inherits
  swarm36 ordering with t12/t14 inserted by promotability,
  not re-priced; 900s export caps inherited judgement;
  t15 diag state is queue-ready/not-run at writing and will
  be stale on landing.
