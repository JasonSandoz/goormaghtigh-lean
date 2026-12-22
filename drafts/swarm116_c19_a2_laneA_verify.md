# swarm116 C19 non-monic a=2 lane A — script/invocation verify (rank 1)

Read-only audit 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS by author (counts re-derived by hand
from the closed form; script read, not run). Source:
`swarm116_c19_live_queue.md` rank 1, spec
`swarm116_c19_nonmonic_a2_spec.md`, controls
`swarm116_nonmonic_controls_spec.md`, existing script
`drafts/crack99_nonmonic_a2.py` (493 lines).

## Verdict

**Not dispatch-ready as-is: there is no lane-A invocation.**
`crack99_nonmonic_a2.py` is hard-coded lane B only — no argv/
argparse anywhere; `main()` builds cells C0 (m1..4 dense) +
C (m5..12 w1..4) + B (m5..12 w5..8), asserts
`total == 49831520`, and computes lane A only as the deferred
count (`lane_a == 79488304` asserted, printed in RESULT as
`laneA_deferred_count`). Running it unchanged re-runs the dead
lane B (banked: tested=49,831,520, hits=0, unresolved=0,
EXIT:0, 43.5s, header RESULT) and searches zero lane-A
candidates. The machinery (screens, exact stage, coords,
controls skeleton) is lane-A-shaped already; the gap is a
small, well-defined edit (§4), not a new script. Do not fork:
edit this file (preserving the lane-B header RESULT) or copy
it under a new crack label with the lane-B result cited —
either way K2a is quotable only folded with banked lane B.

Ceilings unchanged: span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0. A lane-A kill
completes K2a (a=2 sparse |c|≤2 dead deg13..18 w≤6 +
deg≤12 w≤8/dense≤4, c₀≠0 modulo D0 reduction); a raising hit
is still iso/saturation/Coleman/delta_class-gated.

## 1. Counts — verified

Per (m,w): `C(m−1,w−1)·(4^w−2^w)`, c₀ forced nonzero,
odd-present assignments w1..6 = 2, 12, 56, 240, 992, 4,032.
Lane A = 36 cells (m13..18 × w1..6, all w≤m, none skipped):

- By degree: m13=3,741,026; m14=5,971,630; m15=9,157,682;
  m16=13,577,438; m17=19,558,530; m18=27,481,998.
  Sum = 79,488,304 ✓ (matches queue, spec, script assert).
- By weight: w1=12; w2=1,044; w3=33,376; w4=615,600;
  w5=7,713,792; w6=71,124,480. Sum = 79,488,304 ✓.
- Spot re-derivations: m13 row (2+144+3,696+52,800+491,040+
  3,193,344) = 3,741,026 ✓; m18 row (2+204+7,616+163,200+
  2,360,960+24,950,016) = 27,481,998 ✓; largest single cell
  (18,6) = C(17,5)·4,032 = 6,188·4,032 = 24,950,016 (31% of
  lane — the deferral tail if the guard fires).
- Script asserts already present and reusable: `assignments(w)`
  length `4^w−2^w`; per-cell `seen == expect`; odd-present
  asserted per exact-stage row. Missing for lane A:
  `tested + deferred == 79,488,304` accounting (deferred is
  currently B-label-only, see §4).

Cost: lane B realised 49.8M/43.5s ≈ 1.15M/s incl. controls ⇒
lane A ≈ 70s at that rate, ≈227s at the spec's slow end
0.35M/s — one light lane inside the frozen 300s cap/270s
guard, judgement not guarantee (m17/18 root matrices larger,
contention unknown at dispatch).

## 2. Machinery — lane-A-ready parts (read, not run)

- Root screen `root_screen_sparse(m,w)`: support combinations
  from positions 1..m−1 with c₀ in support, leading term
  `2·powm[m]` (a=2 adaptation correct), multiple-bad-root
  retention, primes `crack33.ROOT_PRIMES` = spec literal
  [5..101] (24, inspected), p=2 exclusion asserted at import.
- Norm screen: coeffs scaled by inv2 mod p, `crack19`
  batch determinant + QR-or-0, primes
  `crack19.SCREEN_PRIMES` = spec literal [101..149] (10).
  Batch shapes are width-m generic; root survivors accumulate
  as int8 rows (lane B: 5,944 root → 5 norm; lane A same
  order expected, memory trivial).
- Exact stage: `u=U/2` Fractions, exact rational norm
  (own Fraction determinant), `is_square_fraction`,
  sympy gcd/factor for nonseparable, `sqrt_numeric`
  (roots+signs+recognition, denom cap 10,000) with exact
  `crack33.verify_hit` per hit; recognition failure ⇒
  UNRESOLVED, counted, blocks kill. At m=18 the sign search
  is 2^18 rows — fine for the expected ~0 exact-norm passers
  (lane B: 0), but see gaps below.
- Coords via `Slice.beta_of_u(u)`, u=U/2 (a-factor carried by
  monic scaling); raising assert `(gap==1) == (new_span==6)`
  per kernel-classified hit.
- Dependencies all on disk: `drafts/{orbit_coords,crack19,
  crack33,mumford_gap}.py`; script chdirs to repo root and
  inserts `drafts/` itself, so invocation is path-simple.
  Interpreter not pinned in script/header (shebang
  `env python3`; imports numpy, sympy-on-survivors only) —
  dispatch must name the exact python that ran lane B; this
  audit cannot confirm which that was from disk.

## 3. Controls — vs the 7-control spec (per-lane, in-slot)

Present and sound: planted 2Φ₁₄ / 2(y⁷−y⁶−1) / 2y survive
root+norm screens, odd-present filter excludes them, coords
reproduce [1,1,0,1,0,0] / [1,1,1,1,1,1]; mutation
(a-factor dropped) asserted to change local coords ≥1 of 3;
root-screen vs brute 30 draws × (9,6),(12,5),(7,3);
scaled batch norm vs exact norm mod 101/103, 25 rows × same
cells; seed 20261221; base via `crack33.build_base(19)`
asserts kerDim=6, isoUsed=1, span rank 5 local=kernel,
gap=0 on base, crack20 exact division. Conjunction-form
screen asserts (survivor count ==1 after all primes) are
logically equivalent to per-prime booleans for pass/fail —
spec-literal deviation only, not a correctness gap.

Gaps to close in the lane-A edit (K2c is per-lane; lane B's
pass does not transfer):

1. **Control 2 vacuous as written:** `u3 = [Fraction(3c,3)…]`
   is just Φ₁₄ again — it does not construct/assert
   `beta(3Φ₁₄,3)` literal, so a-hardcoding in the beta path
   would pass undetected. Fix per controls spec §2.
2. **No planted exact-decision recovery** (control 1.4):
   screens+coords tested, `v` recovery / exact Q-division
   `U | v²−f` for planted U not asserted (D14's v is None in
   crack33 extras, so build_base doesn't cover it either).
   D0 coords not asserted against `Slice(19).d0_coords`
   (planted entry carries coords=None sentinel, skipped).
3. **f+2y at Φ₁₁ mutation absent** (control 3b, norm
   13573979 nonsquare) — exact-norm stage has no pinned
   nonsquare control in this script.
4. **Root-vs-brute cells are lane-B-shaped:** (9,6),(12,5),
   (7,3) — no lane-A extreme (13,6)/(18,6) per controls
   spec §4a (120 draws). Norm-vs-exact likewise; and the
   identities `Norm = Res(U,f)/2^37`, `Res(U,f)·2` square
   equivalence, `Res(u,f)=Res(u,v)²` (controls 4c/5) are
   absent; `Res(u,v)` is not recorded on hits (spec §3/§7
   hit record also wants factorisation of U + independent
   coords recomputation — absent; only matters if a hit
   lands, but then it is owed before quoting).
5. **Base control partial:** kerDimUpper printed, not
   asserted (=7 K0 tripwire); exhaustive 64-vector
   raising⇔gap equivalence absent; prime lists not asserted
   literal (verified by inspection this audit only).

Kill-condition gaps (would matter on lane A, did not bite
lane B where ramified=0, hits=0):

6. `kill = not raising and not deferred and not unresolved`
   **ignores `ramified_other`** (repeated factor, odd
   exponent ⇒ squarefree cofactor unscored, spec §3c) and
   ignores a hit with `kernel=None` (unclassified; combined
   span also ignores it). Both must block the kill or be
   resolved/scored. `ramified_square` assert also permits
   kernel=None.
7. No local-obstruction stage: an exact-norm passer that is
   truly nonsquare ⇒ sqrt recognition fails ⇒ UNRESOLVED ⇒
   kill blocked. Safe direction (no false kill), but a
   single norm-passer could strand K2a; lane B had 0.
8. No survivor-rate reserve (spec §4: root survivors
   >~100k ⇒ stop/reprice); time guard fires only for
   `label == 'B'` and `rate` is last-cell-only (noisy after
   tiny w1/w2 cells) — both must be fixed for lane A or the
   270s guard is decorative.

## 4. Minimal lane-A edit + invocation (for main to dispatch)

1. Cells: `[('A',m,w,box_count(m,w)) for m in 13..18 for w
   in 1..6]` (m ascending, w ascending; deferred tail =
   named (m,w,count), largest (18,6)=24,950,016); assert
   total 79,488,304; keep lane-B banked RESULT in header.
2. Guard: defer check unconditional on label; rate from
   cumulative tested/search-elapsed, armed only after
   ≥1M tested; projection `elapsed + 1.15·expect/rate >
   270` ⇒ defer + name. Add root-survivor >100k stop.
3. Controls: close §3 gaps 1–5 (a3 beta literal, planted
   exact v + D0 coords, Φ₁₁ mutation, (13,6)/(18,6)
   root-vs-brute + norm draws, Res identities, kerDimUpper
   assert, 64-vector equivalence); print CONTROL lines.
4. Kill/RESULT: block on ramified_other>0 and
   kernel-None hits; assert tested+deferred=79,488,304;
   RESULT names lane A executed/deferred, hits with
   (U,v,coords,c5+c6,Res(u,v)), `kill_laneA`, and
   `kill_K2a_claimed` = lane-A kill ∧ banked lane-B kill
   (cite header), labels grh=1 isoUsed=1 kerDimUpper=7
   delta_paid=0 closes=0, EXIT. Header: append lane-A
   result, do not overwrite lane-B RESULT.
5. Invocation (after edit, exact interpreter = lane B's,
   to be pinned by main): `python3 drafts/crack99_nonmonic_a2.py`
   from repo root — no args exist or are needed if cells are
   hard-coded as above; single-(m,w) rerun by argv (spec §2)
   is optional and currently absent — needed only if a
   deferred tail must be rerun standalone, in which case
   add argv cell selection in the same edit.

RESULT swarm116_c19_a2_laneA_verify audit_only=1 executed=0 script=drafts/crack99_nonmonic_a2.py laneA_invocation=none_hardcoded_laneB_only rerun_as_is=dead_laneB counts_laneA=79488304_verified_36cells_m13_18_w1_6 machinery=screens_exact_coords_laneA_ready controls=partial gaps=a3_vacuous,planted_exact_v_absent,D0_coords_unasserted,Phi11_mutation_absent,brute_cells_not_laneA_extremes,Res_identities_absent,kerDimUpper_unasserted kill_gaps=ramified_other_ignored,kernelNone_hit_ignored,no_local_obstruction_safe_direction,guard_Blabel_only_lastcell_rate,no_survivor_reserve dispatch=1_light_lane_after_minimal_edit_sec4 projected_70_227s_cap300_guard270 K2a=quotable_only_folded_with_banked_laneB span=5/6 delta_paid=0 closes=0 grh=1 isoUsed=1 kerDimUpper=7 EXIT:0

## Friction footer

- Slowed by: "existing script" for rank 1 exists only as the
  lane-B file — queue/spec language ("lane A deferred",
  "argv must allow single (m,w) rerun") reads as if a lane-A
  invocation might already exist; it does not, and the
  deferral is a count in a RESULT line, not a runnable cell
  selection. Rule: a deferred lane should name whether the
  deferring script can execute it by argv or needs an edit;
  measure: next queue rank-1 item states invocation-or-edit
  in one line.
- Guessed: runtime projection (lane-B rate + spec slow end,
  no lane-A run exists); interpreter identity for lane B
  (not on disk); exact-norm passer rate at m13..18 (~0 by
  lane-B analogy, judgement).
- Rule that would help: controls that simplify to the object
  they guard (u3 = Φ₁₄) should be caught by asserting the
  constructed literal, per controls spec §2 — measure: zero
  vacuous controls at next controls audit.
