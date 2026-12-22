# swarm116 lane6 — enlarged-Γ axioms slot prep (audit, light)

Date: 2026-12-21. Read-only except this note. NO dispatch/git/Lean run.
Source lane: `drafts/swarm116_next_critical.md` §6; prep
`drafts/swarm110_enlarged_axioms_prep.md`; preflight
`drafts/swarm108_enlarged_promotion_preflight.md`.
Ceiling unchanged: `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1`
(+`[269]` C13), cond2 vacuous at C13+t15 only, closes=0, H2 OPEN.
t17/t18/C19 enlarged NO, t16 structurally NO — not this lane.

## Verified this run (re-hashed / re-diffed, EXIT:0)

- Staging `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`:
  sha256 `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`
  (matches swarm108/110/116 pins `de60d0e1…6389`), 1748 lines,
  95229 bytes, 77 `^theorem` (vs landed 69 per swarm108; landed
  file not re-hashed this run).
- Scratch `drafts/cond2_enlarged_axioms_scratch.lean`:
  sha256 `a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08`
  (matches swarm110/116 pin `a8e75ebe…be08`), 1756 lines, 95749 bytes.
- `diff staging scratch`: exactly 8 added lines (1749–1756), 0
  removed/changed — the 8 `#print axioms` below, nothing else.
  No `sorry`/`sorryAx`/`^axiom` in staging; sole `native_decide`
  hit is header comment line 273 ("never native_decide").
- 8 enlarged theorems present at staging lines
  1528/1539/1544/1552 (C13) and 1663/1674/1679/1687 (t15):
  `shape_c13_enlarged`, `span_gamma_c13_enlarged_eq_univ`,
  `cond1_c13_enlarged`, `cond2_c13_im_eq_pi2Gamma_enlarged`,
  `shape_t15_enlarged`, `span_gamma_t15_enlarged_eq_univ`,
  `cond1_t15_enlarged`, `cond2_t15_im_eq_pi2Gamma_enlarged`;
  scratch prints each fully qualified under
  `GoormaghtighH2StollCond2.` in that order.
- Binding verifiers exist (not run — read-only audit):
  `drafts/swarm112_c13_enlarged_binding_verify.py` (16186 B),
  `drafts/swarm112_t15_enlarged_binding_verify.py` (18359 B).
- Workflow `.github/workflows/heavy-slot.yml` exists locally and
  declares inputs `kind`, `target`, `inner_timeout_seconds`,
  `timeout_minutes`, `oai` (lines 9/13/24/28/32); pins Lean
  v4.34.1 / Mathlib d13f23b7 per swarm110 (header line 5 seen).
- Taken on trust, NOT re-verified (no gh in this slot): staging
  bridge GHA run 50894385955 EXIT:0 (swarm110), generator
  `--check` byte-identical + mutations 51/51 (swarm108).

## Exact axioms slot command for main (NOT dispatched here)

Prereq: scratch committed/pushed on the R1.H2 ref first — dispatch
checks the ref, not the working tree; guard refuses a target absent
on that ref. `oai` stays false/default (no OAI imports).

```bash
cd ~/workspace/goormaghtigh-lean
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_axioms_scratch.lean \
  -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Caps: inner 1800s is headroom over swarm107's 600s local cap, not
a Jason-frozen CAS cap raise (identical body already EXIT:0 in
50894385955; marginal cost = 8 axiom prints). Main may substitute
`inner_timeout_seconds=600` verbatim — pick one, record it; no
other field changes. Wrong-ref runs are vacuous.

## sorryAx fail criterion / acceptance (all from one slot.log)

PASS requires ALL of:
1. `slot.log` retrieved with `target:
   drafts/cond2_enlarged_axioms_scratch.lean`, head sha, RESULT
   and `EXIT:0` lines present.
2. Exactly 8 axiom reports, one per theorem above.
3. **Any `sorryAx` in any report = FAIL** — no promotion, bridge
   returns to generator, no hand patch. (Also FAIL: missing/extra
   report, EXIT≠0, wrong target/ref.)
4. Expected 8× "does not depend on any axioms" (all
   `decide +kernel`, no `native_decide`). Standard-axiom
   dependence (propext/Classical.choice/Quot.sound) is not a
   failure but must be recorded per theorem, never rounded to
   "none"; `Lean.ofReduceBool` would contradict the no-native_decide
   claim and must be flagged, not silently accepted.

On PASS only: promote staging over landed bridge (diff = enlarged
rows only, existing rows byte-unchanged), main folds status/
obligations same turn. Semantics unchanged: GRH=1, Stage-1,
`q_computed=0`, C13 `[269]`/q-row-primary, Coleman logs of new
basis generators, delta_class/GRH removal remain owed.

RESULT swarm116_enlarged_axioms_prep staging_sha256=de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389 scratch_sha256=a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08 staging_lines=1748 scratch_lines=1756 theorems=77 print_axioms=8 diff_added=8 diff_removed=0 sorryAx_fail=1 dispatch=0 lean_run=0 git_run=0 delta_paid=0 closes=0 EXIT:0

Friction footer: lane6's 600-vs-1800 inner-timeout choice is left
open across swarm110/116 ("main picks, recorded"), so two prep
sheets now quote two caps for one slot and a dispatcher copying
either looks compliant. Smallest fixing rule: prep sheet states
ONE cap as the dispatch value and names the alternative only as
rejected-with-reason. Measure: next axioms/prep sheet contains a
single `inner_timeout_seconds=` value in its command block.
