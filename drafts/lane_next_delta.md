# lane_next delta — t11/C13 chunked hC prepared (not dispatched: not on ref, no commit)

Verdict: H2 OPEN, closes=0, delta_paid=t9 only. The delta2 t11/C13
files (slot PASS EXIT:0, lane123-3) left margin #eval-only on the
non-K checker. This lane ports the slot-proven t10 pattern
(lane122_poitou_fix, run 51171411826 EXIT:0): K kernel-reducible
checker base verbatim through Lane116Poitou (file-level
set_option maxRecDepth 100000 / maxHeartbeats 0 — the
maxRecDepth/instance fix; no set_option after any doc comment,
asserted in generator), priced-subset witnesses literal in
chunks of ≤50, each chunk FP fold `decide +kernel`, combined via
List.foldl_append + foldl_add_init, then check_/margin_/
delta_le_/budget_ theorems. No local Lean run (serialized rule);
no commit/push per brief.

## Artefacts (generator drafts/lane_next_delta_gen.py, log .log, EXIT:0)
Exact Fraction replication of witnessTermLowerK + ceiling FP,
asserted equal to banked #eval values before emitting:
- drafts/lane_next_delta_t11.lean 5740L sha256
  576eed52d1df8d358c9f3ccfc8984797bddc799df2d416bcf8e41b06d8209adc
  subset 3375 entries (p≤53987<2^20), 68 chunks,
  W_fp=32475945 C_fp=31427312 margin_scaled=1048633,
  B=4, budget 4+delta≤11-3, 75 decide+kernel, sorry/native_decide 0.
- drafts/lane_next_delta_c13.lean 3024L sha256
  6acd1448bf4305fc59573de9c1843415883c322bfbaa9e5373dc641866adcd41
  subset 1187 entries (p≤16073<2^20), 24 chunks,
  W_fp=29297118 C_fp=28245526 margin_scaled=1051592,
  B=8, budget 2+delta≤13-3, 31 decide+kernel, sorry/native_decide 0.
Each file: 5 #print axioms (checkBDDFMargin_spec, check_, margin_,
delta_le_, budget_) + linkage/budget axioms from base.
Risk noted: check_ clauses 2-3 (all-valid, ∀p<2^20) are whole-list
decide+kernel over 3375/1187 entries (t10 did 790); linear scaling
expected, slot stack -s65536; if t11 clause decide blows stack,
chunk those two clauses per-chunk next iteration.

## Dispatch: NOT done — targets not on ref
`git ls-tree HEAD drafts/lane_next_delta_*.lean` empty (untracked);
brief forbids commit, so dispatching --ref R1.H2 would check a
nonexistent target. Parent, after committing these 2 files (+gen/md):
  gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane_next_delta_t11.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180
  gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane_next_delta_c13.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180
Acceptance: slot.log RESULT+EXIT:0, target/head match, all
#print axioms [propext, Classical.choice, Quot.sound], no sorryAx.
Even PASS: hC discharged at t11/C13 subsets only; delta_paid=0
(gamma/arch/m1/linkage fields still owed), closes=0.

RESULT lane_next_delta prepared=2 t11_chunks=68 t11_W=32475945 t11_C=31427312 c13_chunks=24 c13_W=29297118 c13_C=28245526 gen_EXIT=0 lean_checked=0 dispatched=0 not_on_ref=1 committed=0 delta_paid=t9_only closes=0
EXIT:0

## Friction
- Trouble: brief "dispatch if on ref else prepare" — new chunked
  files by construction cannot be on ref without commit, and
  no-commit was explicit; dispatch path is therefore always
  prepare-only for new-file lanes. Rule: state commit+dispatch as
  parent step with exact commands (done above), don't rediscover.
- Trouble: delta2 base is non-K (Finset sums, fuel-p dyadic) so
  chunking it directly would kernel-stick; had to rebase witnesses
  onto lane122_poitou_fix K base. Rule: chunked hC work must start
  from the K base, never delta2/PoitouBDDFCert copies.
- What worked: exact Fraction FP replication matched banked
  W/C at both slices first try (7.5s), so chunk literals are
  priced, not guessed.
