# swarm83 10/10 — critical path to H2 close + % estimate audit

Date: 2026-12-21 ~08:59 PST. Scope ONLY this file.
NO Lean/git/heavy/dispatch run by author. Evidence: `drafts/now_*.md`
(16:59Z), `drafts/swarm82_status_check.md`, `drafts/swarm82_queue_v3.md`,
`drafts/now_coleman.md`, `drafts/now_delta.md`, `drafts/now_t18.md`.
Parallel swarm83 sheets were still stubs at writing; no gate result
beyond the `now_*` sheets is claimed here.

## Headline

H2 OPEN. **~81% unconditional / ~55% LTS-submittable — HOLD, do not move**
(judgement estimates, not measurements). Nothing solved, nothing
uploadable to Left to Solve. Leaf order (Jason, one reduction at a time):
R1.H2.R1.H1 (Branch A, y≡0 mod 6) → R1.H2.R1.H2 (Branch B) →
R1.H2.R2 → R1.H2.R3 last/held (spend/submit needs Jason approval).
Defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`; caps frozen;
acceptance = artefact `slot.log` RESULT+EXIT+head sha, never run colour.

## Critical path (in dependency order; Branch A first)

0. **In-flight gates — unlock/price only, none closes anything.**
   Assembly-kill rerun GHA 50852376977 (prior 50851678582 EXIT:1, sole
   error missing `Nat.prime_three` extension at :130:47, fix in
   `6034bfd`; kill unchecked until rerun EXIT:0 + axioms scratch
   ⊆ {propext, Classical.choice, Quot.sound}). φ t10 Lean check
   (per-row split, `--check` PASS, Lean-unchecked; prior SIGTERM
   inconclusive, same-shape retry banned). R4b t9 certify diag
   50850919084 cap600 (cert=1 pays t9 δ_class only; EXIT:124 prices
   R4d, authorises nothing). Sage-kind + OAI-input workflow patches
   still unapplied at last grep (sage=0, oai=0).
1. **Coleman template — first true-annihilator.** Sage-on-GHA smoke
   (t8 re-export, cap900: EXIT:0 + RESULT + JSON sha + kernel_dim=13 +
   alpha0_hol_pass_rows=1; rollback after two toolchain failures) →
   main fills t8 MAIN_LABELS (2 label fixes + 11 picks, verbatim) →
   fused emit `--check` → serialized EXIT:0 → axioms + binding
   mutations. Until then promotions/true-Ann/Coleman-closed = 0,
   Stage-1 exports = 4 (C7/C13/C19/t8), t8 finite layer EXIT:0 only.
   Gate = α₀-unit/c_e Newton polygon; j0 banned.
2. **Coleman replication.** Stage-1 exports t10 p=3 → t5/t6 p=5
   multi-disk → t12 p=5 → t14/t11 p=3 (all four currently absent),
   then a promotion per curve on the t8 template. Cond2 already
   landed (verifier ok=1, Stage-1 not true-Ann): t5/t6/t8
   certify-backed; C13/C19/t10/t11/t12/t14 GRH-conditional.
3. **Remaining cond2 / defects (Branch A).** t15: B diag EXIT:4 at
   N=6200 ceiling (50850926820, precision exhaustion, loss 6306
   censored, export DISCARD, no cond2 claim) — Jason decision priced
   (structural-loss vs raise-ceiling vs defer/leapfrog; default
   defer-then-structural), C1 moot. t18 leapfrog diag (kerDim=11,
   slack=4, 2046 exclusions, no spectral fallback; DIAG_N=7500 band-top
   judgement pick, wrapper unarmed at writing). t16/t17 isoUsed=2
   discharge before halving. t9: cond1=0 genuine (paircheck PASS
   50848701579, kerSigmaDim=1, s=4, B=2, GRH-conditional) →
   enlarged-Γ repair + Coleman p=5; D1 alone closes nothing.
4. **δ_class ≤ slack — GRH removal.** δ_unit=0 everywhere measured;
   δ_class unbounded; tightest slacks t9/t12 B=2. Route A dead every t,
   immunity R3 dead, R1 literature + all R5 dead, R6 deferred.
   Live only: R2 Slot V identification (C7 11/7, C13 32/13, C19 33/19,
   t16 40/16, t15/t10 success — all s=0, pays NOTHING toward δ_class;
   t12 script not yet built, expected rankV=27/kerVdim=12) and
   R4 certify diag (step 0). No live route guarantees the bound.
5. **Assembly + small pieces.** Assembly fields 6→7→4 (10→7),
   `curve_A ≤19` only after δ_class + true-Ann; OAI bridge check
   (7× sha256 + 7× OAI EXIT:0) venue-only; pronic hensel/BHV Q≠0;
   small-t t3 G2 (disc adjudicated d_K=89424 vs disc(g)=1430784,
   ratio 16=index²; exporter .gp absent; rank-1 + p13 Coleman,
   not Exact-3); φ fold after step 0.
6. **Then the rest of H2.** Branch B (C13/C19 promotions label-gated,
   GRH-conditional, certify timeouts stand; C7 calibration first),
   then R2, then R3 held. Branch A closing ≠ H2 closing.
7. **LTS packaging per leaf** (the 81→55 gap): exact statement,
   EXIT:0 log+sha, standard axioms only, LTS token lint, single-file
   minimal imports in CI budget, zero labelled/GRH/CAS debt, credits,
   docs folded same turn. Jason 2026-12-21: if solved, upload to LTS.

Venue note: heavy work now runs on GitHub Actions heavy-slot
(parallel per-target, ~15 GiB runners); local VM balloon ~6.15 GiB
makes local heavy gates possibly never-passable. This removes a
*venue* blocker, not any mathematical one.

## Hardest remaining (ranked)

1. **δ_class ≤ slack at B=2 (t9/t12).** Unbounded today, every
   structural route dead (A/immunity/R1/R5), R6 deferred, certify
   timeouts on record. Even with perfect Coleman + cond2, GRH debt
   survives without this. Least bounded, no priced guarantee.
2. **Coleman true-Ann at scale.** Promotions = 0; the t8 template
   (MAIN_LABELS → fused → EXIT:0) is unproven, and ~10 curves must
   replicate it (incl. p=5 multi-disk, t6 zero-slack depUsed=1).
   Template failure stalls the whole lane, not one curve.
3. **cond2 precision wall t15/t18.** EXIT:4 censored at the ceiling;
   t18 is harder on every axis (e=35, T=80, s=11). Structural fix
   unknown; raising N is a Jason decision, not authorised.
   (t9 enlarged-Γ is bounded work by comparison — defect measured.)

## % audit: ~81 / ~55 — HOLD

What landed since the estimate was set, and its sign:
- Venue (+, operational): GHA heavy-slot proven (smoke EXIT:0,
  2.03 GB RSS), parallel per-target; local-balloon blocker bypassed.
- t3 false-kill adjudicated (+, small): probe printed the expected
  field disc; no math lost. Exporter still absent.
- t9 paircheck PASS (−/0): confirms cond1=0 defect is genuine —
  removes uncertainty, adds enlarged-Γ work. No halving, no GRH drop.
- t15 B EXIT:4 (−): cond2 route blocked at ceiling, decision owed.
- Assembly kill EXIT:1 (0): one-line import fix, rerun unchecked.
- Slot V s=0 landings (0): identification only, δ_class untouched.
- Promotions, δ bounds, new cond2, closed curves/leaves: **zero**.

Net: operational unblocking ≈ offsets confirmed defects; no
critical-path item 1–7 above has crossed a gate. Moving up would
price venue as math; moving down would double-count defects already
in the 81. Sensitivity band ~79–82 / ~53–56, point unchanged.

What would move it (pre-registered): t8 promotion EXIT:0 + axioms
(+2–3 unconditional, template proven); δ_class bound at a B=2 curve
(+3–5, route exists); cond2 t18/t16/t17 landed (+1–2 each);
Branch A leaf checked EXIT:0 (re-base estimate on remaining leaves).
Down: R4b EXIT:124 *and* t15 structural route fails (−3–4);
Sage smoke double-failure/rollback (−2); φ SIGTERM repeat on new
shape (−1). LTS % moves only on packaging evidence (axioms-clean
single-file leaf in CI budget), not on CAS landings.

## FOLD: H2 open ~81%/~55% HOLD; critical path = in-flight gates → Coleman t8 template (promotions=0) → replication → cond2 t15(Jason decision)/t18/t16/t17 + t9 enlarged-Γ → δ_class≤slack B=2 (hardest, unbounded, routes A/R3/R5 dead) → assembly/pronic/t3 → Branch B → R2 → R3 held → LTS packaging; recent landings are venue/identification/confirmed-defects, zero gates crossed, so % unchanged.

## Friction footer
- Trouble: prep:gate stacking across lanes (≥6 sheets/lane vs few
  gate logs), STATUS.md stale by one venue-change + ~10 GHA runs,
  φ run-id contradiction (50847253259 void vs in-flight) unresolved
  in sheets. This sheet is itself prep — it must expire, not stack.
- Rule: no further critical-path/% sheet until a step-0/1 gate log
  lands (assembly rerun, φ, R4b, or Sage smoke slot.log); next
  artefact in each lane is a gate log or dated STOP. % quoted only
  with denominators + "judgement, unchanged" + what would move it.
- Measure: next swarm artefact kinds per lane (target ≥1 gate log,
  0 new status/critical-path sheets); keep/revise/prune after.
