# Bridge wiring audit — closed_small / curve_A / pronic / mod4 / prime_factor / ht6

Date: 2026-12-19. Scope: read-only audit, no Lean run. Bridge file:
`h2_spectral_bridge_full.lean`, `RawSol` :2818-2826, `BridgeInputs`
:2843-2889, dispatch `no_rawSol` :3001-3030. Line numbers are current
(uncommitted) file; OBLIGATIONS.md rows 14-23 cite pre-C19-corollary
numbers (38 lines earlier).

## 0. Headline findings

1. **closed_small as stated cannot be discharged by the pieces.**
   Field: `∀ s : RawSol, s.y ≤ 2000 → False` (:2851), t unbounded
   (RawSol only `3 ≤ t`, :2823). The 19 pronic bases survive with
   `t % 2520 = 1`, i.e. `t ≥ 2521` (`h2_closed_small_52.lean:1674`).
   Spectral tail `t ≤ 22` applies only on slice `2000 < y`
   (`Sol.hy` :82), so "close pronic against t≤22" does **not** close
   y≤2000 pronic bases. Options in §3. This is the one real gap;
   everything else is glue.
2. **Coverage arithmetic otherwise closes exactly.** Even y in
   [62,2000]: 970 bases = frontier per-base theorems 538
   (`h2_frontier_62_to_2000_rq.lean`, e.g. `h2_y62` :13 …
   `h2_y2000` :1090; header :8 claims 863/970 counting generic
   families) + closed_small_52 list 52 + remainder 380, of which
   y%4=2: 216 (mod4 kill), y%12=4: 162 (prime-factor exclusion),
   leaving exactly **{128, 512}** = 2^7, 2^9 (prime-power kill).
   Verified by parsing theorem names (Python, this audit).
   y≤60: `h2_trackB_closed` (`h2_trackB_closed.lean:1254`, all
   2≤y≤60, t≥2). Odd y: RawSol.hy_even already excludes.
3. **Module-import blocker:** `h2_trackB_closed.lean:7` and
   `h2_trackB_engine.lean:8` import `hensel_split`, which does not
   exist (only `hensel_split_full.lean`, whose quad_ideal_bridge
   import is commented out :12). Track B was checked via
   concatenation (`h2_trackB_closed_check.lean:5811`, 5892 lines).
   No `.olean` files in repo root; `h2_check.sh` builds only OAI
   modules, not local deps. Assembly check needs dep oleans built
   serially first (§6) or the hensel module created (§5 step 0).
4. **Equation-form glue is the shared prerequisite.** Every piece
   states `x^2+x+1 = repunit y (2*t)` with its own local `repunit`
   def (all `∑ i ∈ Finset.range n, y^i`: free_kills :31,
   closed52 :134, t22 :54, mod4 namespace def), while RawSol states
   multiplied form `(y-1)*(x^2+x+1) = y^(2*t)-1` (:2826). One glue
   lemma in bridge (define local repunit, cancel y-1>0 via
   `GoormaghtighH2Free.sub_one_mul_repunit_add_one`,
   `h2_free_kills.lean:33`, or reprove 6 lines) + defeq `show`
   conversions discharge all statement matches. Bridge header
   :2797-2805 already flags this as the owed glue lemma.

## 1. closed_mod4 — exact match, smallest discharge

Field :2854 `∀ s : RawSol, s.y % 4 = 2 → False`.
Repo: `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible`
(`h2_y_mod4_eq2_kill.lean:1938`): hy 2≤y, hmod4, ht 2≤t,
hsol repunit form → False. RawSol gives all (ht 3≤t). Only glue
lemma needed. Patch: import file in bridge, delete field, replace
use :3008 with theorem application. Note: importing into bridge
copy only; adapter/v2 copies have no BridgeInputs, untouched.

## 2. prime_factor + exists_prime_two_mod_three — provable in bridge

Fields :2864-2865, :2869-2870. Both elementary, already proved
elsewhere in checked form:
- `prime_dvd_x2x1` in `reductions/Goormaghtigh...R3.lean:151`
  (private there; also `lab/tree/R1.H2.R1.lean:181`). Copy ~35
  lines into bridge (needs ZMod imports: check bridge import list
  first, add `Mathlib.Data.ZMod.Basic` only if absent — minimal
  imports rule). Delete field; use site `not_mod12_four` :2942.
- exists_prime: no repo proof found; prove by strong induction:
  prime divisor p of n (Nat.exists_prime_and_dvd), 3∤n since
  n%3=2, if p%3=2 done, else p%3=1 and quotient n/p < n still
  %3=2, recurse. ~20 lines. Delete field.
- Alternative for mod12=4 slice: `h2_not_mod_three_eq_one`
  (`h2_free_kills.lean:156`, y%3≠1 from repunit eq) kills y%12=4
  directly, making both fields unnecessary for dispatch — but
  prime_factor/dvd machinery is still needed for ht6 (§4), so
  copying prime_dvd is not wasted. Decide at patch time; do not
  keep both routes.

## 3. closed_small assembly + pronic hole

Pieces (all repunit form, t≥2 or 3≤t, RawSol-compatible):
- y≤60: h2_trackB_closed :1254 (import blocker §0.3).
- 62≤y≤2000 even: frontier 538 per-base + closed52 52
  (`closed_small_52` :1674, conclusion t%2520=1 ∧ y∈pronic19)
  + mod4 kill (216) + y%3≠1 (162, y%12=4) + prime-power
  `GoormaghtighH2TrackB.h2_prime_power_impossible`
  (`h2_trackB_engine.lean:144`; needs quad-eq form
  `h2_quad_eq` free_kills :53) for 128=2^7, 512=2^9.
- Pronic 19: conclusion only t%2520=1. With extra hypothesis
  t≤2520: t=1, contradicts 3≤t (omega). Without: open/BHV
  (`h2_pronic_complete_bhv.lean:208` BHVOddLehmerHyp, :219
  conditional closure; STATUS BHV labelled).

Recommended patch (honest, no silent discharge):
- New file `h2_closed_small_assembly.lean` proving
  `closed_small_of_t_le : ∀ s : RawSol, s.y ≤ 2000 → s.t ≤ 2520 → False`
  (or x y t form matching pieces; RawSol import from bridge is
  circular — state in x y t + hy_even + heq form, bridge adapts).
  Dispatch: residue pre-filter (mod4, mod3) then generated
  rcases over remaining literal list (frontier y%12∈{0,8}: 269
  + 52 + 2 = 323 cases, pattern of closed52 :1684-1743),
  script-generated, each case one exact. Do NOT interval_cases
  1939 goals.
- Bridge: replace closed_small field by two fields:
  `closed_small : y ≤ 2000 → t ≤ 2520 → False` (discharged by
  assembly import, then delete) and labelled
  `pronic_large_t : y ∈ pronic19 → 2521 ≤ t → False`
  (BHV-conditional; OBLIGATIONS row). Dispatch :3003-3004 splits
  on t≤2520; large-t + y≤2000 + non-pronic already False by
  assembly contrapositive — state assembly conclusion as
  `t % 2520 = 1 ∧ y ∈ pronic19` instead of False-with-bound to
  make this one step. That form is cleaner: assembly theorem
  `y≤2000 → t%2520=1 ∧ y∈pronic19`, bridge then needs only
  pronic_large_t field + omega for t≤2520 subcase.
- Adapter-variant alternative (bound t for y≥72 pronic via
  spectral ineq): Sol.hy>2000 used materially at :691/:859 and
  :2603/:2617 (1/y≤1/2000), not just log_y. Constants would need
  re-derivation; not smallest. Do not assume.

## 4. ht6 — derivable, delete dispatch hypothesis

`no_rawSol` extra hyp :3002 `ht6 : s.y % 12 = 8 → s.t % 6 = 1`,
comment :2995-2999 says not derivable from RawSol alone — stale:
R3 glue derives it from equation alone
(`reductions/...R3.lean:261-307`): y%3=2 ⇒ t odd (y^t+1 divisor
2 mod 3) and t%3=1 (repunit (y^2) t divisor, %3 = t%3, 9∤N).
Lemmas there: prime_dvd_x2x1 :151, dvd_x2x1_mod_three :187,
not_nine_dvd (private). Patch: copy these + factorisations
hfac1/hfac2 (R3 :237-240, repunit form — glue lemma §0.4 first)
into bridge as `t_mod_six_of_mod12_eight`, delete ht6 argument
from no_rawSol/conclusion_of_no_rawSol :3042, update use :3026,
:3030. OBLIGATIONS row 23 closes.

## 5. curve_A t=22 removal

Field :2875 `y%12=0 → 6≤t → t≤22 → False`; repo
`GoormaghtighH2T22.no_t22_branchA` (`h2_t22_finite.lean:110`):
2000<y≤3640, y%12=0, repunit y 44. Dispatch has t≤22 (:3018)
but no y upper bound; log split gives t≤21 if log y≥8.2
(t_le_21 :2733), else y≤3640 needs exp bound (no lemma in repo;
log_y_of_sol :504 technique insufficient at 3641).
Smallest fix avoiding exp numerics: extend no_t22 to y≤4096
(m≤68, 8 new cases y=60m, m=61..68; certificate primes
Python-verified this audit: 3660→13, 3720→7, 3780→11, 3840→7,
3900→11, 3960→17, 4020→23, 4080→11, kill_mod decide form
:70-74), and split dispatch on y≤4096 vs y>4096, latter
log y > 12 log 2 > 8.2 via Real.log_two_gt_d9 (pattern :504-521)
⇒ t≤21. Then curve_A field becomes t≤21 (6≤t≤21), t=22 case
discharged in dispatch. Import t22 file into bridge; glue lemma
converts heq at t=22 to repunit y 44 (2*22=44 norm_num).
curve_B_small :2887 still t≤22 — t=22 there has t%6=1 hyp,
22%6=4, omega already excludes; tighten to t≤21 for free.

## 6. Exact patch plan, smallest first (main agent, serial checks)

0. hensel module: create `hensel_split.lean` = hensel_split_full
   + uncomment `import quad_ideal_bridge` (:12); or assembly
   imports `h2_trackB_closed_check` concatenated file instead
   (5892 lines, theorem :5811, no wholesale Mathlib import).
   Prefer module fix; check it alone first.
1. Bridge glue: local repunit + heq→repunit lemma + prime_dvd
   copy + exists_prime proof; delete prime_factor,
   exists_prime fields. Check bridge.
2. closed_mod4 discharge (import + delete field). Check bridge.
3. ht6 lemma + delete dispatch hyp. Check bridge.
4. t22 extension to 4096 (8 cases) — check t22 file alone;
   then curve_A t≤21 + dispatch split. Check bridge.
5. Assembly file (generated dispatch) proving
   y≤2000 → t%2520=1 ∧ y∈pronic19; bridge closed_small field
   replaced by pronic_large_t labelled field. Check assembly,
   then bridge.
Each step: update STATUS/OBLIGATIONS rows 14,15,17,18,19,23
(per-field rows rule), README closed/open if claim changes.

Check commands (main only, one at a time, quiesce swarm, free
memory pre-flight per agents.md). Dep oleans first, topo order:
  for f in quad_ideal_bridge hensel_split h2_free_kills \
    h2_real_quad_theory1 h2_small_unit_and_squares \
    h2_zone5_cuts_and_nagell h2_trackB_engine qadic_aligned \
    h2_trackB_ruleB h2_trackB_helpers h2_trackB_closed \
    h2_frontier_62_to_2000_rq h2_y_mod4_eq2_kill \
    h2_closed_small_52 h2_t22_finite; do
    ./h2_check.sh $f.lean drafts/check_20261219_$f.log || break
  done
Caveat: h2_check.sh does not emit .olean for $f (lean without -o);
main must add `-o ${f}.olean` variant or extend script before
assembly import check, else imports fail. Verify qadic_aligned
position in closure (helpers dep) at build time. Bridge check:
  ./h2_check.sh h2_spectral_bridge_full.lean drafts/check_20261219_bridge_wiring.log
Axioms: separate scratch concatenation + print axioms for
no_rawSol, per agents.md; no hash-commands in bridge file
(existing ones :2762-2781 predate, leave).

## Friction footer
- Slowed: OBLIGATIONS line numbers stale by 38 (C19 insertion);
  frontier header 863/970 vs 538 named theorems needed parsing
  to reconcile; hensel_split missing module only visible via
  import-closure script.
- Guessed: qadic_aligned topo position; ZMod import absence in
  bridge (verify at patch); generated 323-case rcases elaboration
  cost unknown until check.
- Rule candidate: every import in a repo .lean must resolve to a
  repo/Mathlib/OAI module; add import-closure lint to check
  script header (missing-module = fail before Lean starts).
