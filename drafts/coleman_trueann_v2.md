# Coleman true-Ann assembly v2 — next steps, per-curve gates, Stage-1 ceilings (swarm46 5/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; generator/bridge Lean untouched; nothing
committed/pushed/submitted. Derived from
`drafts/coleman_trueann_after_t14.md` (swarm44 6/10), which
remains the detailed source for log names, quotable strings, and
slot pricing. This sheet authorises no run: main owns sequencing,
Lean checks are main-only serialized, one heavy CAS at a time.

**Unchanged counts first (per swarm44 friction rule): Coleman
Stage-1 exports on disk = 4 (C7, C13, C19, t8); promotions /
true-Ann assemblies = 0; curves closed by Coleman = 0; H2 open.**
t12/t14 cond2 prod landings changed queue membership only —
they join t10 as "cond2 done, Coleman row owed, promotable on
row landing". No assembly part closed thereby, no % bump.

## 1. Stage-1 ceilings (claim limits until §3 gates close)

Quote labels in the same sentence as any claim; never import a
label (or unconditionality) across curves.

1. **Stage-1 Coleman row alone** (C7, C13, C19, t8): "Stage-1
   row on disk, necessary-not-sufficient". A finite named row
   annihilating log D0 to exported precision, gate certified on
   the named row (α₀-unit or c_e Newton polygon — never j0 sets;
   Branch B p3 A(2) gate; 3∣t p5: one row must gate **all**
   unknown disks, intersection dimension reported before the
   named row). Not an exact differential, not membership, not a
   true annihilator. kernel_dim = 2g−1 (D0-log; t8: 13) ≠ Selmer
   kerDim (t8: 3); dimension counting never yields a gate row.
2. **cond2 prod PASS alone** (t6, t8, t10, t12, t14, C13, C19;
   C7 vacuous `im_eq_pi2Gamma`; t11 diag-only): "cond2
   q_computed PASS, Stage-1/halving not true-Ann" + per-curve
   labels whole (GRH except t6/t8/C7 unconditional; C19
   isoUsed=1, quote kerDimUpper=7 never bare 6; halve acceptance
   driver-trust, cert witnesses unexported; t12 amended-gate /
   t14 benign-tolerance loss wording, never exact-loss; C13
   still no Q-verifier RESULT — exporter-asserted only). Diag
   rows (t11, future t15) ceiling lower: pricing data, never
   PASS.
3. **Row + cond2 both on disk** (today C7, C13, C19, t8): "both
   halves landed, promotion owed". Still not true-Ann: exact
   lift, theory identification S1a/S1b/S1c, shape fields, and
   Lean instantiation are separate parts (§2). Per-curve labels
   travel until discharged (C13 GRH + [269] completeness audit +
   δ_class≤8 slack; C19 GRH + iso-row trust gate; C7 GateCert3
   shape/vanishes).
4. **Finite Lean layer EXIT:0** (transcribed Bool data): "finite-
   data ceiling, audited, axioms as recorded, not wired into
   `curve_A`/`curve_B`". Closes no curve, discharges no
   identification field.
5. **True-Ann** for a curve only when all five parts in §2 close
   for that curve with labels stated; "curve closed" additionally
   needs bridge/LTS wiring. Unconditionality of t6/t8/C7
   (bnfcertify=1) lends nothing to GRH neighbours.

## 2. Assembly template — five parts per curve, in order

**(i)** Stage-1 gate row → **(ii)** exact lift → **(iii)** Stoll
cond1/cond2 membership → **(iv)** shape C2/C3 (+ theory
S1a/S1b/S1c, B1/B2/C1/C2) → **(v)** Lean instantiation EXIT:0
with standard axioms. Parts (i)/(iii) may land in either order
(cond2-first is the t10/t12/t14 position); promotion is the act
of closing (ii)+(iv)+(v) on top of both halves. No part
substitutes for another: a cond2 PASS is membership only, a
Stage-1 row is annihilator only.

Slot discipline for every Coleman export below: one serialized
CAS slot, cap 900s judgement (~30× t8's 29.08s anchor; expiry =
record + reprice, never silent extension), validator `--strict`
+ eyeball pins (basis_factor shape, branch/slice/gate_disks are
validator gaps) + sha256 in the same slot, or it did not happen.
Gate-failure routing pre-registered: c_e polygon rows → subdisk
refinement → backup prime (new bridge cost) → Route B generator
search for that curve only on a logged Route-A failure (precision
EXIT:4 is not that failure; Route B unpriceable, no Magma).

## 3. Next steps, gated in order

- **Step 1 — G1 t8 promotion (template; first; do not
  parallel-staff a second shape before it lands).** Basis-factor/
  pivot audit → exact lift α=ω₀+c·ω₁₃ (c≡19980 mod 3^10) →
  S1a/S1b/S1c labels → single-row fused cert (no vacuous log
  fill, no two-row rank substitution) → serialized Lean EXIT:0 +
  standard axioms. Cleanest instance: row
  `coleman_t8_p3_logD0_export_v2.json`, gate alpha0_hol_mod3=1,
  prec10/guard15 stable, unconditional, cond2 prod + verifier
  ok=1. Every later promotion copies this shape; a shape defect
  found at t14 instead of t8 costs a GRH curve's slot to debug.
  *Exit criterion:* t8 true-Ann quotable under §1.5, or a logged
  shape defect that reprices Steps 2–5 before any of them start.
- **Step 2 — G2 C7 calibration assembly.** Cond2 vacuous (never
  "proved by halving"; validation run is plumbing licence only),
  Stage-1 row `[1,0,…]` A(2)=1, unconditional, isoUsed=0; owed:
  GateCert3 shape/vanishes fields. Branch B template for C13/C19.
- **Step 3 — G3 Coleman exports for cond2-done curves, slot
  order t10 p3 → t5 p5 → t6 p5, then t12 p5 / t14 p3
  (promotable on landing).** t11 row still banks only (no prod
  cond2). Per-curve gates in §4. Write the p5 validator shape
  once for t6/t5/t12 or accept writing it twice; t14 exporter is
  t=8-hardcoded, parametrise on the t8 template.
- **Step 4 — G4 Branch B promotions C13 then C19, label gates
  first** (§4). Do not flatten C7/C13/C19 strengths
  (vacuous-unconditional / q_computed-GRH-[269] /
  q_computed-GRH-iso).
- **Step 5 — G5 remaining membership + rows** (cond2 lane feeding
  Step-3-style exports): t15, t11, t16/t17, t18, t4 (§4). t19
  reuses C19; t20/t21 height+finite and t22 eliminated are
  wiring only, no Coleman slot.
- **Step 6 — G6 t9 rescue (separate; blocks only t9).** No
  Coleman row queues until the rescue exit is known — the
  annihilation target differs by exit. Blocking gates:
  G-paircheck then G-driver (§4). No Coleman slot spent on t9
  before exit known.
- **Step 7 — G7 GRH removal + theory + bridge landing.**
  δ≤slack route per GRH curve (certify timeouts on record;
  longer certify runs are Jason machine-commitment decisions,
  caps never silently extended); theory fields B1/B2/C1/C2 and
  S1a/S1b/S1c per curve; bridge landing `curve_A ≤19`, LTS/R3
  leaves H1–H4 kept; nothing submitted without Jason approval
  (14cc796 was that commit, not a licence).

## 4. Per-curve gates

| curve | halves on disk | next gate (in order) | labels that must travel |
|---|---|---|---|
| t8 | row + cond2 prod, verifier ok=1 | Step 1 promotion (template) | unconditional; alpha0_hol_mod3=1; prec10/guard15 |
| C7 | row + cond2 vacuous | GateCert3 shape/vanishes (Step 2) | unconditional, isoUsed=0, A(2)=1; never "proved by halving" |
| t10 | cond2 prod | p3 Coleman export, first in Step 3 | GRH |
| t5 | cond2 (per queue) | p5 export, multi-disk gate | unconditional; one row gates all unknown disks |
| t6 | cond2 prod | p5 exporter does not exist yet: validator + spec, schema v1/v2 decision pre-coding, then export | unconditional but depUsed=1, zero slack kerDim=3=thr, ramified disk (1,0) mod 5, empty clean intersection possible, no backup prime |
| t12 | cond2 prod v7 (N=1970/1980, depth4, \|Y\|=4, calib=1, verifier ok=1) | p5 Exact-3 export (2 known disks, cheapest Branch A gate), promotable on landing | GRH slack 2; amended benign loss gate (prod Lmax=1889 vs diag 1896), never exact-loss; isoUsed=0, driver-trust |
| t14 | cond2 prod retry1 v7 (N=2510/2520, s=6, stable mod4, calib=1, verifier ok=1, export sha256 `44ae5462…f1362`) | p3 export (parametrise t=8-hardcoded exporter), promotable on landing | GRH slack 5, s=6; benign-tolerance loss gate (prod Lmax=2425 vs diag 2426, minprec=95≥64), `claim=quotable_benign_tolerance`; isoUsed=0, driver-trust |
| C13 | row + cond2 (exporter-asserted) | Q-verifier light run on q-export → [269] completeness discharge before import → δ_class≤8 (δ_unit=0, slack 8) for GRH removal → promotion on C7 template | GRH + [269] until discharged; no Q-verifier RESULT yet |
| C19 | row + cond2 | iso-row trust gate (true row or B2a justification) before cond2 quoted beyond finite data → promotion | GRH, isoUsed=1, kerDimUpper=7 never bare 6 |
| t15 | none (diag queue-ready N=3460, stale N=7180/9000 must not launch) | diag (pricing only) → prod priced from its own Lmax, never auto-queued → p5 export, 4 disks (backup p11 Exact-3 only if p5 gate fails) | GRH, s=5, slack 7; norm-audit discharge owed; no PASS from diag |
| t11 | diag only | prod Np=4030/4040 on main/Jason decision → p3 export; row before prod banks only | diag ceiling until prod lands |
| t16/t17 | none | iso gate (Route A exact square cert or written Route C) before cond2 → cond2 → p3 exports; star-defer behind t18 if undischarged | quote kerDimUpper 5/7, never bare 3/5 while iso rows stand |
| t18 | none | p5 export last (g=17, y≡1 disks); last must not starve | GRH slack 4 binding for δ≤slack; no spectral height bound |
| t4 | none | halving + export both owed | unconditional, ker at threshold |
| t9 | cond1=0 genuine (s=4=kerDim, kerSigmaDim=1) | G-paircheck (`drafts/pari_t9_paircheck.log` absent, spec only, cap 300s main slot) → G-driver (`drafts/t9_gen_search.py` absent, main creates, sha256 pinned pre-run) → rescue exit decides target (log D0+D1, dim g−2=6, vs classical) | GRH, clgp order 2; stale cond1=1 shorthand in `branchA_t9t10_export_queue.md:26`, `lts_coleman_p5_bridge.md:24`, `lts_packaging_plan.md:29` to strike on next docs fold-in |
| t19 / t20 / t21 / t22 | — | t19 reuses C19; t20/t21 wiring only; t22 eliminated | no Coleman slot |

## 5. Do-not list

- No "t12/t14 closed", "Branch A closed", unqualified "true-Ann",
  or % bump from cond2 landings; no diag quoted as prod/PASS
  (t11 now, t15 next).
- No GRH/iso/[269]/depUsed/norm-audit label dropped or imported
  across curves; no bare C19 kerDim=6, t16=3, t17=5 while iso
  rows stand; no exact-loss wording resurrected for t12/t14.
- No vacuous fills, hand-edited JSON, hand-copied row tables into
  Lean — generator-transcribed, byte-identical regeneration; no
  second promotion shape staffed before Step 1 lands.
- No silent cap extension on EXIT:4/124; no Coleman export slot
  spent on t9 before Step 6 exit is known; no stale t15
  N=7180/9000 launch.

## Friction footer
- Trouble: a "v2" sheet derived from one source risks becoming a
  second wording home competing with swarm44 §1 ceilings and
  cond2 v4 quotable strings — the exact failure swarm44's friction
  footer flagged. Rule applied here: this file indexes and orders
  (steps, gates, ceilings in compressed form) and points back to
  `coleman_trueann_after_t14.md` for log names/quotable strings;
  when a row lands, append its quotable string to swarm44 §1
  same-turn and update only the §4 row here. Measure: next landed
  row needs edits in at most those two places.
- Trouble: Step 3 slot order (t10→t5→t6→t12/t14) is inherited,
  not re-priced, and t6 has no exporter while t12 is the cheapest
  Branch A gate — promotability and cost pull opposite ways.
  Rule: main reprices Step 3 order explicitly when Step 1 lands
  (template cost known then), rather than letting inherited order
  silently become the queue.
- Guessed: nothing new measured; all counts, caps (900s export,
  300s paircheck), N values, and label strings are inherited from
  swarm44 at writing and go stale on the next landing (t15 diag
  first). t5 "cond2 (per queue)" is the least-grounded cell in §4
  — verify against the cond2 sheet before quoting it.
