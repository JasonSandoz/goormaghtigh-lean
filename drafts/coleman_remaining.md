# Coleman rows remaining — Branch A / Branch B + t9 rescue (swarm36 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Synthesis of
landed drafts/logs only; authorises no run (main owns the serial
slot, one heavy CAS at a time, Lean checks main-only serialized).

**Headline: exactly four Stage-1 Coleman D0 rows exist on disk —
C7, C13, C19 (Branch B) and t8 (Branch A) — and zero promotions /
true-Ann assemblies. Every other curve owes its row, and the row
is only one of five assembly parts** (Stage-1 gate row + exact
lift + Stoll cond1/cond2 membership + shape C2/C3 + Lean
instantiation EXIT:0; `drafts/coleman_assembly_next.md` §0, the
live sheet this note updates, not replaces). A banked row with no
cond2 closes nothing; Stage-1 ≠ true-Ann; dimension counting
never yields a gate row; kernel_dim=2g−1 (D0-log) ≠ Selmer kerDim.
Gate everywhere: corrected P₀ gate α₀-unit or c_e Newton polygon,
never j0 sets; Branch B p3 A(2) gate; 3∣t p5 one row must gate
**all** unknown disks (intersection dimension reported before the
named row).

Updates since `coleman_assembly_next.md` (~02:37 PST), folded in
below: v7 verifier patch landed — `stoll_q_t{6,8,10}_v7_verify2.log`
and `stoll_q_t11_diag_v7_verify2.log` all `consistent=1 ok=1`
VERIFY_EXIT:0, so v7 exports are verifier-consumable again and
the verifier-first gate in `drafts/t11_prod_price.md` §3 is
cleared (prod decision itself still main/Jason); t11 v7 diag
EXIT:0 Lmax=3958 (diag, not prod, GRH-conditional — no cond2 row);
t12 v7 diag N=5700 **in flight at writing, no RESULT/EXIT yet**
(`drafts/halving_t12_diag_v7_n5700_20261220.log`, mid-tree) — no
claim quotable from it. H2 open (~82%/~55% judgement,
`drafts/estimate_rejudge11_20261220.md`; that sheet counted no
Coleman landing).

## 1. Branch B (C7 / C13 / C19) — rows exist, promotion owed

All three Stage-1 rows on disk (`coleman_t7_p3_logD0_export.json`,
`coleman_t13_p3_logD0_export.json`, `coleman_t19_p3_logD0_export.json`);
no new Branch B Coleman export is owed unless a promotion audit
demands a refresh. What is owed is promotion + labels, per curve:

| curve | cond2 | row | labels (same sentence, never dropped) | owed |
|---|---|---|---|---|
| C7 | vacuous `im_eq_pi2Gamma`, validation PASS | Stage-1 `[1,0,…]`, A(2)=1 | unconditional, bnfcertify=1, isoUsed=0 | GateCert3 shape/vanishes fields; calibration assembly (Branch B template, second after t8) |
| C13 | PASS N=170, Q-verifier ok | Stage-1 | **GRH**, [269] completeness audit owed, δ_unit=0, δ_class unbounded, slack 8 | promotion writeup; [269] discharge before import; δ_class≤8 for GRH removal |
| C19 | PASS N=200, Q-verifier ok | Stage-1 | **GRH**, isoUsed=1, quote kerDimUpper=7 (never bare 6) | iso-row trust gate (true row or B2a justification) before quoting cond2 as more than finite data; promotion after |

Do not flatten the three strengths (vacuous-unconditional /
q_computed-GRH-[269] / q_computed-GRH-iso); C7 gate was vacuity,
never "proved by halving" (validation run is plumbing licence
only). Theory identification S1a/S1b/S1c + B1/B2/C1/C2 owed for
all three; finite bridge layer EXIT:0 is transcribed-Bool ceiling,
not wired into `curve_B`, closes neither C7 nor C13
(`drafts/branchB_cond2_closeout.md` §3).

## 2. Branch A — one row exists (t8), eleven rows owed

Row on disk: t8 only (`coleman_t8_p3_logD0_export_v2.json`,
schema `coleman_d0/v2`, `RESULT … gate=alpha0_hol_mod3=1
kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1
ortho=1 elapsed=29.08` EXIT:0; Stage-1 α₀-unit, prec10/guard15
stable, unconditional, cleanest labels). **t8 promotion §2 chain
is the first assembly and the template** — basis-factor/pivot
audit → exact lift α=ω₀+c·ω₁₃ (c≡19980 mod 3^10) → S1a/S1b/S1c
labels → single-row fused cert (no vacuous log fill, no two-row
rank substitution) → serialized Lean EXIT:0 + standard axioms.
Do not parallel-staff a second promotion shape before it lands.

Rows owed (no export on disk for any of these; prime/gate shape
from `coleman_assembly_next.md` §0–1, `coleman_branchA_next.md`,
`coleman_t11_t12_next.md`):

| curve | cond2 / membership state | row owed | labels | queue note |
|---|---|---|---|---|
| t4 | not yet | Sage export (shape per branchA sheet) | unconditional, ker at threshold | halving + export both owed |
| t5 | PASS N=900 | p5 export (multi-disk) | unconditional, certify v3 | export queue after t10 |
| t6 | PASS (v7 regression N=610 EXIT:0, verify2 ok=1) | p5 export — **no exporter exists**, validator + spec only (`coleman_t6_real_row_exec.md`); ramified disk (1,0) mod 5, schema v1/v2 collision to decide pre-coding | unconditional, bnfcertify=1, depUsed=1, zero slack (kerDim=3=thr) | write exporter first; empty clean intersection possible, no backup prime |
| t9 | **cond1=0 genuine** (§3) | none — do not queue | GRH, clgp order 2, s=4=kerDim, kerSigmaDim=1 | rescue first; row shape depends on rescue exit |
| t10 | PASS prod N=1340, verify2 ok=1 | p3 export | GRH | **first export slot** (cond2-done, promotable) |
| t11 | diag EXIT:0 Lmax=3958, **no prod, no cond2 row**; prod priced Np=4030/4040, verifier gate now cleared, decision main/Jason | p3 export (t8-template parametrisation; exporter currently t=8-hardcoded) | GRH, s=4, slack 4 | bank row as gate de-risking only, default behind cond2-done exports; closes nothing until prod cond2 |
| t12 | cond1=1 s=7 verifier PASS; diag N=5700 in flight, no RESULT | p5 export, Exact-3 (2 known disks, cheapest gate on Branch A) | GRH, slack 2 | after p5 validator shape (t6/t5) or accept writing it twice; diag outcome prices prod, not the row |
| t14 | cond1=1 s=6 verifier PASS, no cond2 | p3 export | GRH, slack 5 | cond2 diag→prod queue first (`cond2_queue_after_t18.md` / swarm36 7/10 sheet) |
| t15 | cond1=1 s=5 verifier PASS, no cond2 | p5 export (4 disks; backup p11 Exact-3 only if p5 gate fails) | GRH, slack 7; norm-audit discharge to record | as t14 |
| t16 | cond1=1 s=3 (upper 5), isoUsed=2 | p3 export | GRH, quote kerDimUpper=5 | iso gate (Route A exact square cert or written Route C) before cond2; star-defer behind t18 if undis-charged |
| t17 | cond1=1 s=5 (upper 7), isoUsed=2 | p3 export | GRH, quote kerDimUpper=7 | as t16 |
| t18 | cond1=1 s=11 verifier PASS, no cond2 | p5 export, last (g=17, y≡1 disks) | GRH, slack 4 (binding for δ≤slack) | critical-path (no spectral height bound): last must not starve |

t19 reuses C19 (no duplicate slot); t20/t21 height+finite and
t22 eliminated are wiring only, no Coleman slot. Export cost
anchor: t8 29.08s at prec10/guard15; budget one serialized CAS
slot per curve, cap 900s judgement (~30× anchor; expiry = record
+ reprice, never silent extension), validator `--strict` +
eyeball pins (basis_factor shape, branch/slice/gate_disks values
are validator gaps) + sha256 in the same slot, or it did not
happen. Gate-failure routing pre-registered: c_e polygon rows →
subdisk refinement → backup prime (new bridge cost) → Route B
generator search for that curve only, on a logged Route-A
failure — a precision EXIT:4 is not that failure, and Route B
(3 extra classes t11, 6 at t12, no Magma) is unpriceable
research, not a slot.

Order (unchanged from assembly sheet, verifier update noted):
t8 promotion → C7 calibration → exports t10 p3 → t5 p5 → t6 p5
(t11/t12 rows banked behind these by default) → cond2 rollout
t12→t14→t15→t16/t17 (iso-gated)→t18, t11 prod on main/Jason
decision at Np=4030 → promotion per curve on t8 template,
labels travelling, never imported across curves → bridge
landing (`curve_A ≤19`, LTS/R3 leaves H1–H4 kept, submission
needs Jason approval).

## 3. t9 rescue — cond1=0 genuine, both gates still blocking

State, quotable only whole: **t9 v3 cond1=0 at s=4=kerDim,
kerDim 4 / threshold 6 / slack 2, kerSigmaDim=1, GRH-conditional
(certify EXIT:124, clgp order 2), verifier PASS 0/2**
(`drafts/t9_cond1_adjudication.md`). The 2026-12-19 cond1=1 was
void, not contradicted: that run restricted σ to ⟨d0⟩ (s=1), so
cond1 tested only σ(d0)≠0. v3 finds ker σ=⟨v⟩, v=(1,0,1,1) ∉
{0, d0Coords=(1,0,0,1)}, σ(d0)≠0; basis/pool/exporter artefact
hypotheses ruled out. Stale cond1=1 shorthand still in
`branchA_t9t10_export_queue.md:26`, `lts_coleman_p5_bridge.md:24`,
`lts_packaging_plan.md:29` — strike on next docs fold-in. No t9
halving/cond2/Coleman row queues off this export.

Rescue = enlarged Γ=⟨D0,D1⟩, and the target is exactly two
classes: cond1 repairs iff coords(D1) ∈ {v=(1,0,1,1),
v+d0=(0,0,1,0)} (ambient supports {0,2,4,5,6,8} / {0,4}); any of
the other 12 Selmer classes outside span{d0} does **not** repair
cond1 (off-target hit instead feeds the finite-index/classical
Coleman exit). Existence not guaranteed: under GRH+Cl_S[2]=0+B2b
labels r∈{2,4}; r=4 ⇒ D1 exists (height unknown), r=2 image may
miss v ⇒ no D1 at any height and enlarged-Γ Stoll is dead, but
then one extra class gives rank-2 finite index and classical
true-Ann closes. Exhaustion is evidence, never proof. If D1
lands: cond2 RHS unchanged (π₂(Γ)={0,sigmaD0}) but Y recomputed
over 4 coset reps {0,D0,D1,D0+D1} — driver/verifier
generalisation is part of the cost (current driver hard-fails
cond1=false, no D1 input); Coleman rows must annihilate log D0
**and** log D1 (annihilator dim g−2=6, p5 six-disk gates).

Two blocking gates, neither landed at writing (checked on disk):
1. **G-paircheck**: `drafts/pari_t9_paircheck.log` absent; only
   the queue-ready spec `drafts/t9_paircheck_sheet.md` exists
   (light GP job, cap 300s, main-serialized, raw nfhilbert,
   38 calls, acceptance `RESULT t9_cond1_paircheck
   v_all_plus=1 d0_pattern_ok=1 calls=38` + EXIT:0). Pass ⇒
   cond1=0 genuine modulo GRH ambient + B2a; any α_v sign −1 ⇒
   Gram bug, v3 Σ withdrawn, σ rerun via legacy path, rescue
   sheet void until then. First search slot queues behind this,
   never beside it.
2. **G-driver**: `drafts/t9_gen_search.py` does not exist.
   Main creates it (Python prep + generated C per
   `t9_enlarged_gamma_plan.md` §6 / `t9_d1_search_exec.md`
   stages A–E), sha256 pinned in the run log before any stage;
   calibration in-run (u=y ⇒ (1,0,0,1), u=y² ⇒ 0, planted-u0
   self-test) is the gate against sign/reciprocal confusion.
   One heavy job machine-wide, 1 thread `nice -n 10`, outputs
   absent before launch, no overwrite.

Next t9 step is therefore paircheck (light, main slot), then
driver creation, then first search stage — in that order; no
Coleman export for t9 is owed or useful before the rescue exit
(Stoll enlarged-Γ vs finite-index) is known, since the row's
annihilation target differs between exits.

## 4. Do-not list (Coleman-specific)

- No "curve closed" / unqualified "true-Ann" / % bump from any
  single half (row, cond2, diag, or finite Lean).
- No t11 diag or t12 in-flight diag quoted as cond2 row/PASS;
  no GRH/iso/[269]/depUsed label dropped or imported across
  curves; no bare C19 kerDim=6, t16 kerDim=3, t17 kerDim=5
  while iso rows stand.
- No vacuous fills, hand-edited JSON, or hand-copied row tables
  into Lean — generator-transcribed, byte-identical regeneration.
- No silent cap extension on EXIT:4/124; longer runs are Jason
  machine-commitment decisions.
- Nothing committed/pushed/submitted without Jason approval
  (14cc796 was that commit, not a licence).

## Friction footer
- Trouble: "Coleman rows owed" reads as one queue but is three
  different debts (row absent / row present-promotion owed /
  membership absent) with different prices — Branch B owes zero
  exports and three promotions, Branch A owes eleven exports
  but only t10/t5/t6 rows can promote on landing, t11/t12 rows
  banked early close nothing. Assembly sheet §0 already encodes
  this; the friction is that its table went stale within hours
  (verifier FAIL→ok=1, t11 diag, t12 diag launch) while still
  reading as live. Rule: §0 table gets a same-turn landed-state
  stamp per RESULT/verify log (as cond2 queue sheet proposed);
  measure: next Coleman sheet needs zero state reconstruction
  from log tails. Prune if stamp discipline lapses twice.
- Trouble: t9 rescue is gated on two artifacts that are fully
  spec'd but unbuilt (paircheck GP, search driver), so "t9
  rescue priced" overstates readiness — the cheap 300s
  paircheck is the critical path and has no slot yet. Rule:
  rescue/queue sheets state gate-artifact existence (checked on
  disk, dated) next to every gate, not just its spec pointer.
- Guessed: 900s export slot caps (30× t8 anchor, inherited);
  t4 row shape left to branchA sheet (not re-derived here);
  t12 diag state is a mid-tree snapshot at writing and will be
  stale on landing — quoted as in-flight/no-RESULT for exactly
  that reason.
