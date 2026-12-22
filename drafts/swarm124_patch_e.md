# Swarm124 verifier Patch E — exact-component divpoly branch

Date: 2026-12-22. Spec: `swarm122_exact_square_cert_port.md` §6.
Scope: `drafts/generic_selmer_verifier.py` only (+ this file).
No GHA/git/Lean. Ceilings whole: C19 span 5/6, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0. H2 OPEN; this
closes nothing, it only stops the verifier rejecting the
exact-cert rows a future C19 v4 slot would emit.

## Landed

- Divpoly branch: `exact = "exact-component ideallog" in
  cert_text` parsed first. Exact ⇒ require v==2,
  `"Q_v[y]/(P)"` + `"exporter-asserted"` in text, `"Hensel"`
  NOT in text; m∈3..6 allowed at v=2 (m5/6 opening);
  `hensel_square_cert` re-search skipped; monic/separable/
  norm-square (exact resultant, Q_v-square) still enforced.
- Non-exact: unchanged, incl. v=2,m>4 hard reject + Hensel
  text requirement. Norm-failure message generalised
  ("square certificate cannot hold").
- Exporter-asserted warning wording extended to
  ideallog/Hensel/exact-component; header docstring updated
  to match. Honesty unchanged in kind: exact-component
  ideallog is exporter-asserted like quadpair ideallog;
  verifier recomputes shape + norm-square only.
- Step-0 recomputation NOT bundled by this lane (already in
  tree from swarm122 lane; working-tree diff vs HEAD is
  larger than this patch for that reason — do not attribute
  the whole diff to Patch E).

## Self-test (light, this lane)

`python3 drafts/generic_selmer_verifier.py --self-test`
⇒ PASS, EXIT:0. New cases (6, spec asked 5 mutations —
accept m3 + m5 counted separately):

- exact-component m3 accepted (fixture coeffs [-3,-3,-2,1])
- exact-component m5 at v=2 accepted (coeffs
  [-3,-3,-3,-2,-3,1], norm Q_2-square, t=5 fixture)
- exact text missing `exporter-asserted` rejected
- exact text claiming `Hensel` rejected
- Hensel text at v=2,m=5 rejected
- exact text at v=3 rejected (coeffs [-3,-3,-3,1] chosen
  norm-Q_3-square so odd-v is the sole rejection reason;
  iso bookkeeping neutralised in the mutation)

Regression: pinned `drafts/c19_selmer_export.json` still
PASS (0 errors, 4 warnings, isoUsed=1 ALGEBRAIC-B2a warning
intact, kerDimNoIsoRows recomputed=6), EXIT:0.

RESULT swarm124_patch_e state=landed_in_working_tree branch=exact_component_ideallog_v2_only_m3to6_hensel_skipped_shape_norm_enforced nonexact=unchanged_m5m6_hensel_rejected warning=ideallog_Hensel_exact_component mutations=6of6_pass_m3accept_m5accept_missing_asserted_reject_hensel_claim_reject_hensel_m5_reject_exact_v3_reject self_test=PASS c19_pinned_json=PASS_0err_4warn isoUsed=1 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: m5/v3 fixtures needed norm-square coeffs found
  by brute force over verifier primitives (first v=3 candidate
  had non-square norm, which would have made the mutation pass
  for the wrong reason — caught by checking, not assumed).
- Guessed: nothing; exact text string taken verbatim from
  swarm122 §4/§6 (`f mod P square in Q_v[y]/(P),
  exact-component ideallog, exporter-asserted`).
- Rule that would help: mutation fixtures state why their
  coefficients isolate the rejection reason (norm-square
  pre-checked), else a mutation can pass vacuously; measure:
  next verifier mutation lands with isolation note, zero
  wrong-reason passes.
