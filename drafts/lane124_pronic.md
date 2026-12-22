# Lane124-10 pronic/assembly wiring EXECUTED (labelled routes)

2026-12-22, head `03f0dea`. No commit. Owned:
`drafts/lane124_pronic.{md,lean,py,log}` only.
Verdict: H2 OPEN, closes=0, delta_paid=0 this lane (t9 only
overall), judgement ~86%/~60% unchanged. `pronic_large_t` still
LABELLED/undischarged, supplier_wired=0 in bridge. This lane
wires both labelled routes to the exact field shape and
GHA-verifies the BHV consumer at current head; it discharges
neither label.

## Executed

1. GHA heavy-slot 51183150927 (ref
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head 03f0dea):
   kind=lean target=`h2_pronic_complete_bhv.lean`,
   repo_deps topo [quad_ideal_bridge, small_bases_3_4_7,
   h2_free_kills, hensel_split, qadic_aligned_jay,
   h2_trackB_engine, h2_trackB_ruleB, h2_pronic_universal].
   RESULT: FAIL EXIT:1 in repo-deps
   (`drafts/lane124_pronic_gha51183150927_repo-deps.log`):
   quad_ideal_bridge+small_bases_3_4_7 EXIT:0, then
   `h2_free_kills.lean:96:58` unsolved `Nat.Prime 3` from
   `(by norm_num)` — import-minimized file lacks norm_num
   prime extension; downstream sorryAx in
   h2_not_mod_three_eq_two/h2_odd_t_of_mod_three_eq_two.
   One-line main fix: `(by norm_num)` -> `Nat.prime_three`
   at h2_free_kills.lean:96 (same pattern bridge:3046,3070
   check there too), then redispatch topo. BHV consumer
   NOT verified at head 03f0dea by this route.
1b. Fallback GHA 51183932807 target=
   `h2_pronic_complete_bhv_check.lean` (concat): FAIL
   EXIT:1, 48 error lines
   (`drafts/lane124_pronic_gha51183932807_slot.log`):
   IsCoprime.pow_left x24/pow_right x9/isCoprime x7 invalid
   field (missing imports at pin), Nat.prime_iff_prime_int
   unknown x3, ZMod.pow_card_sub_one_eq_one +
   sub_dvd_pow_sub_pow unknown, unsolved Nat.Prime 3
   (:3629) + Nat.Prime 4 case (:3457). Axioms:
   h2_pronic_complete_all_k + quadElt form carry sorryAx
   (upstream errors), le_14_unconditional standard-only.
   Concat is stale at pin; do not quote historical BHV
   check as current-head evidence.
2. `drafts/lane124_pronic.lean` (NEW, Lean-unchecked: no-commit
   lane, GHA guard refuses uncommitted target; exact dispatch
   in Next): `MatveevPronicHyp` (external Matveev 3-log BMS
   D=2 + exact LLL, gamma_total=62, bnfcertify=1, worst
   T0=7.966e16, worst t_red≤11.21 ⇒ t≤11; no Lean Matveev on
   pin v4.34.1/Mathlib d13f23b7, LABELLED external) ⇒
   `pronic_large_t_of_matveev`; and `BHVOddLehmerHyp`
   (BHV 2001 Thm 1.4, Q≠0 repaired, OPEN-PUBLISHED) +
   `PronicSeqBridgeHyp` (owed m=1 orientation bridge,
   survivors (380,5),(552,8),(600,8),(1892,11)) ⇒
   `pronic_large_t_of_bhv` via checked
   `h2_pronic_complete_all_k`. Both conclude exact field
   shape `∀ s, s.y ∈ pronic19 → 2521 ≤ s.t → False`;
   `#print axioms` both. Copies of RawSol/pronic19 are
   verbatim (bridge import pulls OAI closure), gate-checked.
3. Gate `drafts/lane124_pronic.py` -> `drafts/lane124_pronic.log`
   RESULT+EXIT:0: BridgeInputs exact fields
   [hg, closed_small_assembly, pronic_large_t, closed_small_t,
   curve_A, curve_B] (6), pronic19_match=1 (19 bases, ks
   8..44 all k(k+1)), rawsol_match=1, bhv_Q_ne_zero=1,
   pdf_matveev re-run bases=19 gamma_total=62 certify_all=1
   worst_T0=7.966e+16 worst_t_red=11.21 <<2521.
   (Supersedes solve121 gate fields=7 assert, still stale in
   tree: lane_next patch A unapplied; patch B bridge-doc
   Matveev mention + patch C float-margin also unapplied.)

## Next (main)

- Commit lane124 files, then dispatch (repo_deps as in 1.):
  `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane124_pronic.lean -f repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean h2_free_kills.lean hensel_split.lean qadic_aligned_jay.lean h2_trackB_engine.lean h2_trackB_ruleB.lean h2_pronic_universal.lean h2_pronic_complete_bhv.lean" -f inner_timeout_seconds=1800 -f timeout_minutes=90`
  Acceptance: slot.log EXIT:0 + axioms standard-only both thms.
- Real discharge still: m=1 orientation bridge (then BHV or
  non-Wieferich kill, no Matveev needed) OR Lean Matveev port
  + gamma/interval certs. Do not staff another pronic audit.

RESULT lane124_pronic gha_bhv_topo=51183150927_EXIT1_free_kills96 gha_bhv_concat=51183932807_EXIT1_48err sorryAx_complete_all_k=1 lean_wiring=2routes_unchecked fields=6 pronic19_match=1 rawsol_match=1 bhv_Q_ne_zero=1 matveev_bases=19 gamma_total=62 worst_t_red=11.21 pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 delta_paid=0 closes=0
EXIT:0 gate; GHA EXIT:1 x2 (above)

## Friction footer
- Trouble: no-commit lane cannot GHA-check its own new Lean
  file (guard: target must exist on ref), so wiring lands
  unchecked while BHV consumer checks on committed target.
- Rule: pronic/assembly lanes either (a) dispatch committed
  consumer + land wiring with exact post-commit dispatch, as
  here, or (b) main pre-commits skeleton; never quote wiring
  as checked from gate EXIT:0.
- Measure: main commits + dispatches Next command same cycle;
  slot EXIT:0/axioms folded, else wiring stays unchecked-labelled.
