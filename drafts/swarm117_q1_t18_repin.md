# swarm117 lane7 — Q1 t18 enlarged 81-file re-pin at acb792a

2026-12-21. Read-only verification; this file is the only write.
NO dispatch/Lean/git-writes in this lane (read-only `git show`/
`ls-remote` + `gh run list` only). H2 OPEN, closes=0, delta_paid=0.
Re-pins swarm116 Q1 (`swarm116_final_dispatch_checklist.md` §3,
written at `850d7101`) to HEAD `acb792abf7a683c12f85bda88d98048f481df59e`.

## Verdict: one build+commit step left, smaller than sheeted

- Local HEAD = local upstream = `ls-remote origin` =
  `acb792a…` on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
  (remote verified this lane, unlike swarm116 checklist §0).
- Delta vs checklist: source 81-file AND axioms harness are now
  COMMITTED on the ref (both added in `acb792a` itself), so
  checklist "Commit B (scratch + source + harness, +~2.3 MB)"
  shrinks to **scratch only (~1.16 MB)**. Q1 is still NOT
  dispatch-ready: scratch remains absent (below).
- Ceiling unchanged: tag `im_eq_pi2Gamma_enlarged`, GRH=1,
  Stage-1 (not true-annihilator), q_computed=0, isoUsed=0,
  kerDimUpper=11. Never bare "t18 cond2=1". Lean+axioms green
  banks finite-layer hygiene only; delta_class/certify,
  saturation, Coleman logs, S1a/S1c remain owed.

## Artefacts verified at acb792a (committed sha = worktree sha, clean)

| Artefact | sha256 at acb792a | State |
|---|---|---|
| `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` | `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e` | 5,968 lines, 1,157,405 B, 81 theorems, `#print axioms`=0, sorry/admit/native_decide code=0 (prose hits :257/:312 only) |
| `drafts/swarm112_axioms_harness.md` | `c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86` | 81-line print block contiguous at :93–:173 |
| `drafts/cond2_enlarged_t18_axioms_scratch.lean` | — | **ABSENT** at acb792a and in worktree (Q1 target, to build) |
| `drafts/crack24.py` | `09d53a4de197e82b3eaad5de9f536cebc20ac6cd39f53e7aa4e945017eaa3a36` | added `e8a4fa0` |
| `drafts/swarm111_t18_enlarged_recompute.py` | `1476fb9528b994f05696d98e500d9ad666a0962a710d899ef663111cb6039daa` | producer |
| `drafts/swarm111_t18_orbit_cond2_verify.json` | `bfc8839c707b553482ce1d3205f5f0e369bd266099a463fe4448c052cdef808d` | producer artefact (pin `bfc8839c707b…`) |
| `drafts/swarm112_t18_enlarged_independent_verify.py` | `679d3abb3955ac5ef3908949ecc1f547a01bf638f2af5a69d1d84a2b05bbc78a` | verifier, imports_producer=0 |
| `drafts/swarm112_t18_enlarged_independent_verify.log` | `07a60ae0297b61dfc5c80f71cf267da8e68653ac70517442fdaa914e3130709b` | RESULT EXIT:0 (below) |
| `drafts/swarm112_t18_enlarged_independent_verify.json` | `7792d36efd7a02ce5f612ece77e8bc2db0dcf750453b1385652850186b6782ff` | verifier output |
| `drafts/t18_selmer_fast_v3.json` | `4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850` | selmer pin `4ae025ab3243…` |
| `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean` (77-thm) | `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389` | RETIRED (Q6), do not dispatch |
| `drafts/cond2_enlarged_axioms_scratch.lean` (77-scratch) | `a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08` | RETIRED, one-infix name trap vs Q1 target |

t18 quartet = theorems 78–81 at :5883/:5894/:5899/:5907
(`shape_t18_enlarged`, `span_gamma_t18_enlarged_eq_univ`,
`cond1_t18_enlarged`, `cond2_t18_im_eq_pi2Gamma_enlarged`).
One enlarged slot total: never also dispatch Q6 77-scratch or
the plain 81-file alongside the Q1 scratch.

## crack24 span 11/11 evidence chain (all links on ref at acb792a)

1. **Producer hit** `crack24.py` RESULT (EXIT:0, 174.3 s):
   tested=52,977,698, hits=1, c11eq1_hits=1, base_span=10/11
   (={c11=0}), combined_span=11/11. Hit deg14:
   u=`[1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]`,
   v=`[7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2]`,
   kernel_coords=`[1,1,1,1,1,1,1,1,1,0,1]`, c11=1, exact
   division u | v²−f₁₈ verified in-run.
2. **Enlarged recompute** `swarm111_t18_enlarged_recompute.py`
   RESULT: crack24_exact_division=1, separable=1,
   norm_square=1, coords_recomputed=`[1,1,1,1,1,1,1,1,1,0,1]`,
   span_old=10/11 → span_new=11/11, pi2_old=1024 →
   pi2_new=im_sigma=2048, index 2→1,
   cond2_enlarged_vacuous=1, basis
   `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24`,
   mutations=64/64, EXIT:0. Artefact pin `bfc8839c707b…` ✓.
3. **Independent verifier** `swarm112_…_verify.log` RESULT:
   span=11/11, span_without_crack24=10, crack24_c11=1,
   mumford_exact=3/3, orbit_exact=11/11,
   coords_recomputed=15/15, pi2=im_sigma=2048, pi2_eq_im=1,
   cond1=1, lean_binding=1, imports_producer=0,
   mutations=136/136, GRH=1, stage1=1, q_computed=0, EXIT:0.
   Pins in log (selmer `4ae025ab3243`, producer `bfc8839c707b`,
   lean `afa126388405`) all match acb792a shas above — the
   claim attaches to the exact Lean bytes Q1 will elaborate.
4. **Lean slot = only missing link**: no banked slot.log for
   the 81-file/scratch exists; quotation unlock requires Q1
   EXIT:0 + axioms gate jointly with link 3.

## Dedupe (read-only, this lane)

- `gh run list --workflow heavy-slot.yml --limit 50`: 50/50
  completed, 0 queued/running in window, newest run
  50900521298 at head `850d7101…`, **zero runs at acb792a**.
- Stronger: Q1 scratch target has never existed on the ref and
  the plain 81-file landed only at acb792a with no run at that
  head, so no prior Q1 slot exists in evidence. Residual: a
  queued run older than the 50-window cannot be excluded by
  list alone, but its target guard (`test -f`) would fail on
  the absent scratch; main re-runs dedupe after the push to H1
  regardless (concurrency group = kind+target, args excluded).
- Workflow inputs at acb792a are exactly
  kind/target/args/env/inner_timeout_seconds/timeout_minutes/
  oai (no `repo_deps`); args/env default empty.

## Exact build + commit + dispatch (main-held)

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# expect afa12638…d7e, STOP on mismatch
cp drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
   drafts/cond2_enlarged_t18_axioms_scratch.lean
sed -n '93,173p' drafts/swarm112_axioms_harness.md \
  >> drafts/cond2_enlarged_t18_axioms_scratch.lean
grep -c '^#print axioms' drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect 81; STOP otherwise
diff drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
     drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect: only the 81 added print lines, 0 removed/changed
diff <(grep -oP '^theorem \K[A-Za-z0-9_]+' \
        drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean | sort) \
     <(grep -oP '^#print axioms GoormaghtighH2StollCond2\.\K[A-Za-z0-9_]+' \
        drafts/cond2_enlarged_t18_axioms_scratch.lean | sort)
# expect: no output (name-set equality both directions)
sha256sum drafts/cond2_enlarged_t18_axioms_scratch.lean  # record
# Commit ONLY drafts/cond2_enlarged_t18_axioms_scratch.lean
# (path-scoped, never git add -A; source+harness already at
# acb792a), push, confirm ls-remote = new head H1, re-dedupe.
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_t18_axioms_scratch.lean \
  -f args= -f env= \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

Caps 1800/60 = enlarged-bridge precedent (main confirms at
dispatch; confirming is not a raise). Wrong-ref runs are
vacuous. OOM/timeout ⇒ split per-theorem/per-row (phi
precedent), caps frozen, no same-shape retry without Jason.

## Acceptance (conjunctive, one banked slot.log)

1. slot.log banked verbatim same turn: `target:` = scratch
   path, head = pushed H1, `EXIT:0`, elapsed, peak RSS
   (kind=lean emits no RESULT; this bundle is the evidence).
   Truncated log / no `EXIT:` = job-killed, not a verdict.
2. Exactly 81 axiom reports, name-set equal to the print block
   (count alone insufficient: duplicate+delete keeps 81).
3. Every axiom ∈ {`propext`, `Classical.choice`, `Quot.sound`}.
   Any `sorryAx`/`Lean.ofReduceBool`/other axiom, missing or
   extra report, EXIT≠0, wrong target/ref/head = hard FAIL:
   no promotion, no hand patch, body returns to generator.
4. Predicted profile 63 none / 18 `[propext]` / 0 choice /
   0 Quot.sound; standard-axiom deviations named per theorem,
   never rounded to "none" (rule 3 governs pass/fail).
5. Harness parser RESULT line emitted into bank note; its 10
   parser mutations all REJECTED on a copy of the banked log
   before quoting. Static gates (print count/diff/name-set)
   STOP dispatch, not just quoting.
6. Quotation only jointly with swarm112 verifier RESULT,
   ceilings riding; until then "enlarged t18 bridge emitted,
   verifier PASS, Lean+axioms slot owed".

Jason flags: none to build/commit/dispatch as sheeted; cap
raise, same-shape OOM retry, or contested promotion over the
landed bridge only.

RESULT swarm117_q1_t18_repin head=acb792abf7a683c12f85bda88d98048f481df59e remote_eq_local=1 source_sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e source_committed=1 harness_committed=1 scratch_absent=1 commit_owed=scratch_only crack24_span=11/11 chain=crack24_EXIT0,recompute_mut64,verifier_mut136_lean_binding,lean_slot_owed dedupe=gh50_all_completed_0_at_acb792a_0_queued_running dispatch=lean_scratch_1800_60_oai_false_args_env_empty_at_H1 retired77=de60d0e1_a8e75ebe GRH=1 stage1=1 q_computed=0 dispatched=0 lean_run=0 git_writes=0 delta_paid=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: swarm116 checklist §3 still prices Commit B as
  scratch+source+harness (+~2.3 MB) because it was pinned at
  850d7101; at acb792a source+harness are already on the ref,
  so following it literally re-commits landed bytes and
  misstates the H1 diff. Rule: every dispatch sheet carries
  its pin head in the title/first line and main re-pins (this
  lane's job) when HEAD moves past it before acting.
  Measure: zero dispatches briefed from a sheet whose pin
  head ≠ current HEAD without a re-pin note.
- Trouble: dedupe by `gh run list` shows no inputs/target, so
  kind+target identity must be inferred; here absence of the
  target on the ref + zero runs at acb792a made it airtight,
  but that argument is Q1-specific. Rule: ledger records
  run-id→kind+target+head+all-inputs at dispatch time (per
  swarm116 §0); list-only dedupe is a fallback, never primary.
  Measure: next batch ledger rows complete before download.
- Guessed: nothing load-bearing; shas/heads/dedupe verified
  in-lane. Not verified: scratch contents (absent — main
  builds), H1 (does not exist yet), runs beyond the 50-window.
