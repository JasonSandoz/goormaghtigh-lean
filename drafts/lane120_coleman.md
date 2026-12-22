# lane120-4 — Coleman fusion: exact mutation gate + axioms scratch

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann=0.**
Advance = §4.2-style exact mutation test on the fused t8 bytes
(GHA PASS 51151868211, sha256 cdf94c94…ae51b) + a dispatch-ready
axioms scratch. Neither promotes: cert instances=0, rows 87–97
OPEN 11/11, row 98 absent, labels 11/11 presence/digest only.

Scope: wrote only `drafts/lane120_coleman.py/.log/.md` +
`drafts/lane120_coleman_axioms.lean`. No commit, no local Lean,
no dispatch (axioms target not committed/on ref; canonical
`h2_coleman_t8_promotion.lean` still absent at caec247, only old
`gen_t8_promotion.py` blob e3e2f470 on ref).

## Exact mutation test (rerun twice, EXIT:0; log lane120_coleman.log)

Data parsed from fused bytes (sha asserted), predicates evaluated
exactly in Python — this simulates which Lean theorems a mutation
would break; it is NOT a Lean mutation run.

- Base 8/8: lengths/prefix, ortho mod 3^10, pivot unit,
  alpha0 bound, leads, hol dot=40554, cond2 (8 combos), digests 11.
- Binding mutations (predicate → false, as required): alpha0 1→3
  (ortho + bound-head), c 19980→19981 (ortho), pivot 44465→44466
  (unit), lead c1 ±1→±3, hol truncation (dot 40554≠0), cond2
  adjoin-excluded-combo, cond2 flip sigmaD0 bit0. 9/9.
- Corollary load-bearing, exact witnesses at y=2016 (>2000, %12=0):
  tail factor 3→1 makes vanishes+shape consistent
  (c1=1,K=0,K'=−1: 0=y+(y·1)(−1)) — corollary would be false;
  original bracket ≡1 mod 3, no witness. c1 1→3 likewise
  consistent (K=0,K'=−1). So `(y*3)` tail and c1-unit are both
  load-bearing in `no_slice_point8_of_fused`, not decoration.
- **Non-binding gaps (2), promotion-relevant:** (i) literal
  `alpha0_unit : ¬3∣1` survives alpha0 1→3 (only bound-head/ortho
  catch it — already known, now machine-counted); (ii) flipping
  any `labelDigests8` digest *value* breaks no theorem — digests
  are presence-only in Lean; binding is enforced only by the
  Python verifier/generator, so a Lean-only consumer cannot detect
  label-text substitution. Any cert-instance packaging must add a
  digest-value theorem (e.g. `labelDigests8 = [...]` decide) or
  keep the Python gate in the acceptance conjunction explicitly.

## Axioms scratch (next distinct slot, coordinator)

`drafts/lane120_coleman_axioms.lean` = fused bytes verbatim
(prefix byte-identical asserted) + `#print axioms` for all 19
theorems, sha256
`5c903a4cfb7bd53c28c10bd068a58597173b6fd6c8850c0c1b8c16b626511cf6`.
Not dispatched: not on ref. Coordinator: commit this file (exact
path, no glob), verify on pushed ref, then
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane120_coleman_axioms.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60`;
acceptance = slot.log target+head+`EXIT:0` + 19 axiom lines
(expected none/propext/Classical.choice subset; sorryAx = fail).
Regenerate anytime: `PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane120_coleman.py`.

RESULT lane120_coleman fused_sha256=cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b base=8/8 mutations=14/14 nonbinding=2(alpha0_literal,digest_value) tail3_loadbearing=1 c1unit_loadbearing=1 cond2_mutations=2/2 axioms_scratch_theorems=19 axioms_sha256=5c903a4cfb7bd53c28c10bd068a58597173b6fd6c8850c0c1b8c16b626511cf6 gha_dispatch=NOT-RUN_not_committed cert_instances=0 rows87_97_open=11/11 row98=0 labels=11/11_presence_only promotions=0 true_ann=0 closes=0 EXIT:0

## Friction footer
- Trouble: intlist regex broke on `List Int :=` colon (first run
  EXIT:1, log overwritten on rerun — failure not preserved in log).
  Rule: parse-then-assert sha+lengths before trusting; keep first
  failure line in md when log is regenerated (done here).
- Trouble: Python mutation simulation can be overquoted as Lean
  mutation PASS. Rule: quote as predicate-level only; real §4.2
  Lean mutations still need committed targets + slots.
- Guessed: instance regex catches real constructions (as lane118).
  Not verified: axioms (slot owed), label mathematics, row 98.
