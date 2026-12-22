# t14 verifier trace-Newton implementation (swarm120)

Implemented per `drafts/swarm120_t14_verifier_optimise.md` section 4.1.
Touched ONLY `drafts/bddf_prime_witness.py` (+ this note). No Lean/GHA/git,
no long CAS. delta_paid=0, GRH label whole, closes=0.

## Change (`drafts/bddf_prime_witness.py`, +88/-4)

- New `_power_traces(n)`: `[Tr(z^j)]_{j<n}` derived in-code from g's
  coefficients (`c_j=4` for `j<n`, `e_k=(-1)^k c_{n-k}`, Newton for g
  itself), cached per n. Check: n=27 gives `27,-4,8,-28,...`;
  n=5 gives `[5,-4,8,-28,80]`. No hardcoded trace table.
- New `integral_via_traces(A, den, n)`: general n (=2t-1). Iterates
  `B_k = A^k mod g` over Z (convolution + existing `reduce_mod_g`),
  `p_k = Tr(alpha^k) = (sum_j B_k[j] Tr(z^j)) / den^k`, Newton
  `e_k = (1/k) sum_{i<=k} (-1)^{i-1} e_{k-i} p_i`, returns False on
  first `e_k` with denominator != 1 (exact charpoly-integrality
  test; `p_i in Z` alone would not suffice). den=+-1 shortcut
  (alpha in Z[z] subset O_K); den=0 raises.
- `verify()` now calls `integral_via_traces` instead of
  `charpoly_integral` when den>1. Nothing else in verify changed:
  prime/root/index/alpha-in-prime/Bareiss norm checks untouched.
- `charpoly_integral` (Faddeev-LeVerrier) kept, docstring marked
  SELF-TEST REFERENCE ONLY.
- `self_test()` extended: trace values asserted; 10-case cross-check
  new vs old incl. den=2 integral (`[-2,-2,-2,-2,1]/2`, n=5, not in
  Z[z]) and den=2 non-integral (`[-1,-1]/2`, n=5; `1/2`, n=27), den=3/6
  cases, n=5/7/27; den=2 non-integral mutation asserted REJECTED with
  reason `alpha_not_integral` specifically (not via norm).

## Measured (local VM CPU, small prefix only)

Self-test: `RESULT bddf_prime_witness self_test=1 cases=10
mutations_rejected=7 parse_ok=1 trace_newton_cross=10 ...` EXIT:0.
Existing 10 cases / 7 mutations unchanged in verdict.

Cross-check, first 200 records of banked shard0
(`drafts/banked_t14_shard0/slot.log`, p=11..1459, den: 195x den=2,
5x den=1), integrality verdict new vs old (`charpoly_integral`):

- agree **200/200**, new_true=200, old_true=200.
- Full new `verify(t=14,index=8192)`: **VERIFIED 200/200**.
- Integrality stage: new **8.200 ms/rec** vs old **974.657 ms/rec**
  local (118.9x on this stage; local CPU is ~3x slower than the GHA
  runner that measured 326.3 ms/rec whole-verifier, so do not
  transplant the 974 figure -- transplant the ratio/headroom).
- Full new verify: **10.849 ms/rec** (200 rec, 2.170 s), projecting
  shard0 (14165 rec) to ~154 s at local speed; `plateau_weight`
  adds 0.101 ms/rec and parse ~0.08 ms/rec, so verify_logs shape
  ~11.0 ms/rec, ~156 s/shard0 local-equivalent. That is 5.8x under
  the 63.5 ms/rec cap900 threshold even with zero GHA speed
  advantage, and inside the optimise note's predicted 10-20 ms/rec.
- Caveat: prefix = smallest p in shard0; later records may carry
  larger alpha coefficients and cost somewhat more. Acceptance
  remains the parent-dispatched shard0 GHA rerun (EXIT:0,
  verified=14165, rejected=0, ms_per_rec<=63.5) per optimise
  section 4.3 -- not run here.

## Mutations (from shard0 record 0, p=11; new vs old integrality + full verify)

All 8 agree new=old on integrality and all REJECTED:
scale2 (norm_mismatch), halve den=4 (alpha_not_integral),
c0+1/2 den=2 (alpha_not_integral), c0+1 (alpha_not_in_prime),
r+1 (r_not_root_mod_p), alpha=1/2 den=2 (alpha_not_integral),
alpha=1 (alpha_not_in_prime), alpha=0 (alpha_zero).

RESULT swarm120_t14_verifier_impl file=drafts/bddf_prime_witness.py change=integral_via_traces_trace_power_sums_newton_general_n traces_derived_from_g_coeffs_cached old_charpoly_kept_self_test_reference self_test=1 cases=10 mutations_rejected=7 trace_newton_cross=10 prefix200_agree=200/200 prefix200_verified=200/200 dens=195x2+5x1 integral_new_ms_per_rec_local=8.200 integral_old_ms_per_rec_local=974.657 stage_speedup=118.9x full_verify_ms_per_rec_local=10.849 plateau_ms_per_rec=0.101 proj_shard0_s_local_equiv=156 cap900_threshold_ms_per_rec=63.5 headroom=5.8x mutations8_all_rejected_new_eq_old=1 next=parent_dispatch_shard0_gha_rerun_cap900 lean_run=0 gha_run=0 git_run=0 cas_run=0 delta_paid=0 grh=1 closes=0 EXIT:0

Friction footer: the cross-check itself was the long pole -- running
the OLD path on just 200 records took ~195 s locally (974 ms/rec),
longer than the projected full 14165-record shard at the new rate;
any future old-vs-new agreement check must be sized by the old
path's cost, not the new one's, and capped before dispatch, or the
validation of an optimisation costs more than the optimisation
saves on its first shard. Rule: prefix size = time budget /
old_ms_per_rec, stated in the brief. Measure: shard0 GHA rerun
ms_per_rec vs 63.5 threshold and vs 11.0 local figure above.
