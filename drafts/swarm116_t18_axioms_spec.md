# swarm116 t18 axioms scratch — spec (canonical: 81-theorem file)

Date: 2026-12-21. Light audit only: NO edits elsewhere, NO
git/Lean/GHA/dispatch in this lane; this file is the only write.
Source: `drafts/swarm116_t18_next.md` (span 11/11, verifier done,
Lean slot is the lane) + `drafts/swarm112_axioms_harness.md`
(full 81-line print block, parser, mutations — this spec adopts
it, does not replace it). H2 OPEN, closes=0, delta_paid=0.
Ceiling whatever axioms return: tag `im_eq_pi2Gamma_enlarged`,
GRH=1, Stage-1, q_computed=0; never bare "t18 cond2=1". Axioms
cleanliness is finite-layer hygiene, not math progress.

## Canonical decision: 81-file wins, 77-file retired from queue

Re-verified read-only this lane:

- **Canonical body** `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`:
  sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
  (matches swarm116_t18_next pin), 5,968 lines, 1,157,405 B,
  81 theorems / 80 defs, namespace `GoormaghtighH2StollCond2`
  (:325–:5911), imports=0, `#print axioms`=0, sole
  `native_decide` hit is prose at :312. No
  `drafts/cond2_enlarged_t18_axioms_scratch.lean` exists yet —
  scratch is still to be built by main.
- **Retired body** `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`:
  sha256 `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`,
  1,748 lines, 77 theorems (C13+t15 enlarged only). Its scratch
  `drafts/cond2_enlarged_axioms_scratch.lean`
  (sha256 `a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08`)
  appends exactly 8 `#print axioms` lines (C13+t15 quartets).
- **Strict extension, theorem-wise**: first 77 `^theorem` lines of
  the 81-file are identical, in order, to the 77-file's; theorems
  78–81 are exactly the t18 quartet below. (Not a byte-prefix:
  t18 defs/literals and header differ — do not diff bodies.)
  The 77-scratch's 8 prints are a subset of the 81-harness's 12
  enlarged prints. Dispatching both scratches would re-elaborate
  the C13/t15 layer twice and bank two competing enlarged
  bridges. **Recommendation to main: name the 81-file canonical,
  retire the 77 body+scratch from the dispatch queue** (keep on
  disk as provenance; do not delete, do not dispatch). Escalate
  to Jason only if promotion over the landed bridge is contested
  (per swarm116_t18_next). Main dedupes with `gh run list`
  (same kind+target) before dispatch either way — dispatch state
  of both files is UNKNOWN to this light lane.

## The t18 quartet (minimum print set)

Theorems 78–81, all `decide +kernel`, at :5883/:5894/:5899/:5907:

```lean
#print axioms GoormaghtighH2StollCond2.shape_t18_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t18_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t18_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t18_im_eq_pi2Gamma_enlarged
```

Floors: **4** (t18 only) is the brief's minimum; **12** (add the
C13+t15 enlarged quartets, theorems 70–77 — the same 8 names the
77-scratch prints) is the honest floor, since C13/t15 binding
PASSes quote from this same file; **81** (all theorems, verbatim
block in swarm112_axioms_harness) is recommended — 69 extra print
lines against a full re-elaboration of a 1.16 MB kernel-decide
body is cheap, and it re-banks the whole bridge profile in the
same slot.log. Main picks 81 unless it records why not.

## Scratch construction (main-held; not executed here)

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# expect afa12638…d7e, STOP on mismatch
cp drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
   drafts/cond2_enlarged_t18_axioms_scratch.lean
cat >> drafts/cond2_enlarged_t18_axioms_scratch.lean <<'EOF'
<81-line print block from swarm112_axioms_harness.md, verbatim>
EOF
grep -c '^#print axioms' drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect 81 (or the recorded 12/4 floor)
diff drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
     drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect: only added print lines, 0 removed/changed
diff <(grep -oP '^theorem \K[A-Za-z0-9_]+' \
        drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean | sort) \
     <(grep -oP '^#print axioms GoormaghtighH2StollCond2\.\K[A-Za-z0-9_]+' \
        drafts/cond2_enlarged_t18_axioms_scratch.lean | sort)
# expect: no output (name-set equality, both directions)
sha256sum drafts/cond2_enlarged_t18_axioms_scratch.lean
# record scratch sha; commit/push on the ref, record pushed head
# (GHA checks the ref, not the working tree)
```

Prints go in the scratch copy only, appended at EOF after
`end GoormaghtighH2StollCond2` (fully-qualified names; 77-scratch
precedent) — never in the bridge/submission file, never by
hand-editing the generated body.

## Dispatch shape (main's call, one slot preferred)

Option A (recommended, swarm112): dispatch the scratch as the
single Lean slot — EXIT:0 and axioms from one elaboration.
Option B: plain 81-file first, scratch as a second identical slot
after EXIT:0 — only if the plain slot is already dispatched or
main wants the plain EXIT banked separately. Either way exactly
one cap set in the command (1800/60 enlarged-bridge precedent;
main confirms at dispatch, confirming is not a raise; no cap
raise / same-shape OOM retry without Jason):

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_t18_axioms_scratch.lean \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

Wrong-ref runs are vacuous. OOM/timeout ⇒ split per-theorem/
per-row (phi precedent), caps frozen; shard print sets must
union to exactly the chosen name set, no gaps/duplicates.

## Acceptance / sorryAx FAIL criterion (one banked slot.log)

PASS requires ALL of:

1. slot.log banked with `target:` = scratch path, head sha =
   pushed head, `EXIT:0`, elapsed, peak RSS (kind=lean emits no
   RESULT; this bundle is the evidence). Missing any = not banked.
2. Exactly as many axiom reports as prints dispatched (81/12/4),
   name-set equality with the print block — count alone is not
   enough (duplicate+delete keeps count).
3. Every reported axiom ∈ {`propext`, `Classical.choice`,
   `Quot.sound`}. **Any `sorryAx` in any report = hard FAIL** —
   no promotion, no quotation, body returns to the generator, no
   hand patch. Same hard FAIL: `Lean.ofReduceBool`
   (native_decide leak), any other axiom name, missing/extra
   report, EXIT≠0, wrong target/ref/head.
4. Predicted profile at 81: 63 none / 18 `[propext]` / 0 choice /
   0 Quot.sound (banked 69-theorem profile 51/18 + 12 enlarged
   pure `decide +kernel` predicted none; swarm112 basis). A
   standard-axiom deviation (e.g. propext on a t18 theorem) is
   not a failure — rule 3 governs — but must be named per theorem
   in the bank note, never rounded to "none".
5. Parser + mutations: swarm112_axioms_harness regex/RESULT line
   and its 10 parser mutations (delete/duplicate/rename report,
   inject sorryAx/ofReduceBool/unknown axiom, EXIT/head/target
   tamper, truncation, silent profile drift) must all be REJECTED
   by the acceptance check on a copy of the banked log before
   quoting. Static preflight failures (print count, body diff,
   name-set diff) STOP dispatch.

Quotation unlock only on 1–3 green, jointly with the swarm112
t18 verifier RESULT (span 11/11, mutations 136/136), ceilings
riding. Until then: "enlarged t18 bridge emitted, verifier PASS,
Lean+axioms slot owed".

RESULT swarm116_t18_axioms_spec canonical=swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e theorems=81 retired77=swarm107_de60d0e1_scratch_a8e75ebe first77_identical=1 t18_quartet=shape,span_gamma,cond1,cond2_enlarged print_floor=4 honest_floor=12 recommended=81 predicted_none=63 predicted_propext=18 subset={propext,Classical.choice,Quot.sound} sorryAx_fail=1 ofReduceBool_fail=1 scratch_built=0 dispatched=0 lean_run=0 git_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: two dispatch-ready enlarged bridges (77 vs 81) and
  two axioms sheets (swarm116_enlarged_axioms_prep for the 77,
  swarm112_axioms_harness for the 81) coexisted, so this lane
  first had to adjudicate canonical-vs-retired before specifying
  anything; swarm116_t18_next already flagged both sheets stale
  on t18.
- Rule that would help: one canonical artefact per layer named in
  the dispatch queue; when a slice closes (t18 span 11/11), same
  turn add a supersede/retire banner to every sheet quoting the
  old artefact, instead of leaving retirement to the next lane.
- Measure: next dispatch note names exactly one enlarged bridge
  target; zero dispatches of `cond2_enlarged_axioms_scratch.lean`
  (77) after this spec.
