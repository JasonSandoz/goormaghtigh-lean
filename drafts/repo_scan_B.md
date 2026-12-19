# Repo scan B — finite-curve endgame of R1.H2 (t = 6..22)

Date: 2026-12-18. Read-only scan, **no Lean check run** (serialized by main
agent). Companion skeleton: `drafts/finite_curves_skeleton.lean.txt`.
Credit per repo convention: Gemini (Google) Neon High — theorem guidance.

## 0. Where the spectral tail leaves us

Desk letters: `x²+x+1 = R_{2t}(y)`, `y` small base, `x` large base.
Open slice after repo closures: `4 ∣ y`, `y > 2000`, `y % 12 ∈ {0,8}`,
`t ≥ 6`. Spectral tail (adapter in progress, conditional on
`hg : Global Shape.Local` + `AdapterInputs`): `t ≤ 22` on the whole
slice, `t ≤ 21` for `log y ≥ 8.2` (adapter form; audit exact constants
give `t=22` only for `y ≲ 3010`).

- **Branch A** `y ≡ 0 (mod 12)` (so `3 ∣ y`, leaf H1 of R1.H2.R1):
  `t ∈ {6,…,22}`.
- **Branch B** `y ≡ 8 (mod 12)` (so `y ≡ 2 (mod 3)`, leaf H2):
  every divisor of `t` is `≡ 1 (mod 6)`, hence `t ∈ {7,13,19}`
  (and `y ≡ 20 (mod 36)` from `y ≡ 2 (mod 9)`).
- `C_t : x²+x+1 = R_{2t}(y)`, genus `g = t-1`, known affine points
  `(x,y) ∈ {(0,0),(-1,0)}` plus `∞`. Composite `t` does **not** pull
  back to `C_d` for `d ∣ t` (only `R_{2d}(y) ∣ x²+x+1`).

So the endgame is 17 curves on branch A (3 of them shared with B),
each needing: no integral point with `y > 2000`, `4 ∣ y`,
`y % 12 ∈ {0,8}` (branch restrictions per t). Note this is weaker
than `C_t(ℚ) = {∞,(0,0),(-1,0)}` — congruence-restricted integral
points only — which matters for sieve/Chabauty-with-congruences routes.

## 1. Inventory: what the repo already has

### 1.1 Closures that shrink the endgame (LEAN-GREEN per README §21)

| Result | File | Effect here |
|---|---|---|
| All `y ≡ 2 (mod 4)`, all `t` | `h2_y_mod4_eq2_kill.lean` (Z5-13) | slice is exactly `4 ∣ y` |
| All `y ≤ 2000` | `h2_frontier_62_to_2000_rq.lean` + Track B (`h2_trackB_closed.lean`, `composite_certs.lean` base certs) | only `y > 2000` |
| Pronic `y=k(k+1)`, all `k` | `h2_pronic_complete_bhv.lean` | closed modulo labelled `BHVOddLehmerHyp` (BHV 2001 Thm 1.4) for Lehmer index `ℓ ≥ 15`; `ℓ ≤ 14` unconditional |
| Richaud–Degert `y-1=m²+r (r∣4m)`, `y=m²+5`, square `y=z²` (t<y principal; t≥y all classes via T1-5), `y=m²±…` families, 75% of `3y+1=m²` | `h2_m2_add_five_complete.lean`, `h2_small_unit_and_squares.lean`, `h2_ok_cubic_small_unit.lean`, `h2_3y_plus_1_square.lean`, `h2_real_quad_theory1.lean` | infinite subfamilies of every `C_t` dead |
| Small-unit Nagell ladder: `T < D/2`, `T<D` (even W), `T ≤ D²/49` half-period, `T ≲ D²` norm-−1, `T < D³/16` cubic, `T ≲ D⁶` sextic, conductor `T_D ~ D^{f/2}` | `h2_zone5_cuts_and_nagell.lean`, `h2_half_period_nagell.lean`, `h2_neg_norm_nagell.lean`, `h2_ok_cubic_small_unit.lean`, `h2_conductor_descent.lean` | per-curve: only huge-regulator bases survive; **not** a fixed-t closure |
| Z5 cuts: prime divisors of `y+1`, `3y+1` are `3` or `≡1 (mod 3)`, `9∤y+1`; `y≡2 (mod 3)` lock (t odd, `3∤t`, …); class-group order structure `8t ∣ h(𝒪_y)` on ℓ=0 wall | `h2_zone5_cuts.lean` | congruence filters on every curve; BHV-in-`𝒪_y` blocked (see §3) |
| Eisenstein locks: inert/split prime reciprocity on `Z`, odd-trace ternary form, `4∣y` local-image dichotomy (local congruences on Z cannot kill all `4∣y`) | `h2_eisenstein_inert_locks.lean`, `h2_eisenstein_split_and_ternary.lean`, `h2_y_mod4_eq0_local_obstruction.lean` | sieve ingredients; also a no-go for pure local sieves |
| Dual-number sign lock, CM biquadratic triple-norm identity | `h2_dual_number_sign_lock.lean`, `h2_cm_biquad_theory2.lean` | per-base kills/parity locks, not per-t |
| Free kills: odd y, `y≡1 (mod 3)`, prime-power y, aligned | `h2_free_aligned.lean`, `h2_free_kills.lean` | already consumed |

### 1.2 Fixed-t Chabauty material (t = 3,4,5 only; CONDITIONAL)

Mathlib has no hyperelliptic Jacobians / 2-descent / Selmer / Coleman,
so repo style is three layers: (1) finite certificates, (2) **labelled
hypothesis structure fields**, (3) elementary consequences. Nothing
fakes the analytic step.

- `h2_n6_chabauty.lean` (C₃, g=2): point counts, Jacobian orders
  `7,23,24,109`, torsion trivial, local-kill data proved;
  `ChabautyHypotheses` fields: `discr_g`, `rank`, `selmer_dim = 1`,
  `rank_le_selmer`, `chabauty : rank < 2 → rational_points ⊆ {(0,0),(-1,0)}`.
  Sieve `c3_mod13_sieve.lean` green. **Not closed unconditionally.**
- `h2_n8_chabauty.lean` (C₄, g=3): counts, `h_{K_8}=1` certificate
  proof on paper (49 prime ideals), units `u₁,u₂,u₃`, saturation mod
  squares; `ChabautyHypothesesN8` fields incl. `selmer_dim = 1`,
  Coleman direction `(2,2,3) mod 5`. Sieve `c4_mod5_sieve.lean` green.
  Open: Selmer local kills for `u₃`, S-unit norm-square cut, Coleman.
- `c5_mod3_sieve.lean` (C₅, g=4): mod-3 orbit sieve green; rank 2
  claimed; flag `|⟨D₀,D₃⟩|=72` not 36; `h_{K_10}=1` analytic only.
- `h2_architectureA_hypotheses.lean`: `ArchAHypotheses t` — the
  template to clone per curve: `selmer_dim = τ(2t-1)-1` (cyclotomic
  rank mechanism, **conjectural**), `rank ≤ selmer_dim`,
  `class_group_control : Prop`, `chabauty_points`. Note its
  `p2_trap`/`class_group_control` fields are bare `Prop`s — weaker
  than the n6/n8 style; skeletons should use concrete fields.

### 1.3 Uniform-in-t Architecture A (the per-curve engine, if it lands)

- `ct_uniform_unit_selmer.lean`: square-closure
  `𝒪_{K_{2t},2} = ℤ₂[z] + (z^t/2)ℤ₂[z]`, universal half-integer unit
  `v_t` (`N=+1`, coeff `-3/2`), forcing `dim(unit Selmer) ≤ g-1`
  **unconditionally** (algebra green). `K_{2t}=ℚ[z]/(g_{2t})`,
  `g_{2t}=z^{2t-1}+4∑_{i<2t-1}z^i`, signature `(1,t-1)`, unit rank `g`.
- `ct_padic2_chabauty_exact3.lean`: exactly 3 `𝔽₂`-disks
  `{∞,(0,0),(0,-1)}` all t; tail-strictness deg 1–4. Exact-3
  multi-differential Chabauty needs `dim Sel⁽²⁾ ≤ g-2`.
- `ct_phi2_formal_group.lean`: exact `Φ₂` formal group law,
  `Φ₂(v_t)=1`.
- **Blocker A1**: uniform `Cl(K_{2t})[2]` control + one more
  `𝔽₂`-obstruction. For **fixed** t this is a finite computation
  (class group + units of one degree-`2t-1` field), not a uniform
  theorem — that is the whole point of the spectral tail.
- `C₆` stress test (README §7.2/§14.4, UNVERIFIED): non-cyclotomic
  unit `w=u₂u₃ ∈ ℤ[z]ˣ`, `dim unit Selmer = 3 = g-2`; closure needs
  Sha[2]/4-descent check on two extra classes. Warning: cyclotomic
  rank formula `τ(2t-1)-1` is **false as a unit count** already at
  t=6 (predicted 1, actual unit Selmer 3) — still `< g`, but per-curve
  Selmer must be computed, not read off τ.

### 1.4 Other engines and their status

- **BHV primitive divisors**: only pronic closure uses it (labelled
  hyp). Relative BHV in `𝒪_y` is a documented dead end: on the ℓ=0
  wall `t ∣ h(𝒪_y)/8`, so every prime `p ∣ t` divides `h(𝒪_y)` —
  Bugeaud–Shorey hypothesis `p ∤ h` never holds (README §14.3).
  For fixed t, BHV could still apply to the Lehmer sequence in the
  *other* variable only in pronic-type families. Not a per-curve route.
- **Nagell–Ljunggren / Lebesgue–Ramanujan–Nagell**: appear as
  `h2_half_period_nagell.lean`, `h2_neg_norm_nagell.lean` (Nagell
  fundamental-domain descent in `ℤ[√(y-1)]`, not the classical
  Nagell–Ljunggren equation), Jacobi-symbol Lebesgue-style
  obstructions preloaded in leaf H1/H2 (`lab/tree/R1.H2.R1.lean`:
  mod 17/13/7/19/241 filters by `t mod 6`). The `y=2` Ramanujan–Nagell
  case is inside leaf H2's `y-1` nonsquare argument. No general
  Nagell–Ljunggren solver in repo.
- **Effective abc** (`h2_abc_reduction.lean`): conditional tow₆ box;
  superseded for the endgame by spectral `t ≤ 22` (but abc box is
  unconditional-on-hg; spectral is conditional-on-hg — keep both).
- **Alpöge–Anonymous–Claude** (`lab/alpoge-h1-scan.md`,
  `lab/round11-alpoge.md`): proved effective Goormaghtigh bound +
  explicit abc, same Lean/Mathlib pins, but closures are
  2.5k–7k files / tower constants — finiteness backstop and cited
  labelled-hypothesis material only, **not importable**, and
  Faltings/Vojta there do not classify `C_t(ℚ)` for our t.
  Fallback value: if a curve's rank turns out `≥ g`, their
  subspace/Ridout statements give effectivity in principle, nothing
  checkable. Do not plan on it.

## 2. Per-t table (branch A: all; branch B: t ∈ {7,13,19})

`g=t-1`; `τ(2t-1)-1` = cyclotomic rank prediction (unverified,
already wrong as unit count at t=6 — use only as prior).
Leaf filters: t odd ⇒ `y mod 17 ∈ {0,2,3,4,5,6,8,12,13}`;
t≡1 (3) ⇒ `y mod 7 ∈ {0,2,5,6}`, `y mod 13 ∈ {0,2,3,4,6,7,12}`;
t≡2 (3), 3∣y ⇒ `y mod 19 ∈ {0,5,6,8,9,12,13,14,15,17}`;
t≡1 (6) ⇒ `J(4y+1|241) ≠ -1`; t even ⇒ `y²+1 ∣ x²+x+1`.

| t | g | τ(2t-1)-1 | type | branch | proposed route (priority order) |
|---|---|---|---|---|---|
| 6 | 5 | 1 (actual unit Selmer 3, claimed) | composite 2·3 | A | **First target.** Existing C₆ data (§7.2/14.4): finish Selmer (Sha[2]/4-descent on 2 extra classes) + Exact-3 p=2 integral. Also `R₁₂=R₆·R₂(y⁶)`-type factorisation `R_{2t}=R_d·R_k(y^d)` Eisenstein-norm Thue descent as cross-check. |
| 7 | 6 | 1 | prime | A+B | Rank/Selmer reconnaissance first (Magma/Sage 2-descent on `K₁₃`, deg 13). If `dim Sel ≤ 4=g-2`: Exact-3 p=2. Leaf filters mod 17/7/13/241 + branch B `y≡20 (36)` sieve assist. |
| 8 | 7 | 3 | composite 2³ | A | Cyclotomic cuts: `y⁴+1 ∣ N`, prime factors `≡1 (mod 24)`-type filters (Angle 1, README §20.2: t≡4 mod 8 kills via mod 17 on many bases — but y unbounded, so only sieve). Selmer recon deg 15; Exact-3 if `dim Sel ≤ 5`. |
| 9 | 8 | 1 | composite 3² | A | `3∣t`: no cyclotomic cut (factors are Eisenstein norms). Factorisation `R₁₈=R₉(y)·R₂(y⁹)`? use `R_{dk}=R_d·R_k(y^d)`: `R₁₈=R₂(y)·R₉(y²)=(y+1)R₉(y²)`, coprime factors each Eisenstein norm ⇒ Thue-type. Selmer recon deg 17. |
| 10 | 9 | 1 | composite 2·5 | A | t even: `y²+1∣N` filter. Selmer recon deg 19. |
| 11 | 10 | 3 | prime | A | Selmer recon deg 21. t≡2 (3): mod-19 filter. |
| 12 | 11 | 1 | composite 2²·3 | A | t≡0 mod 4 cuts (`y²+1`, `y⁴+1` factors). Selmer deg 23 — getting heavy; quotient-curve check first (see §3). |
| 13 | 12 | 2 | prime | A+B | Selmer recon deg 25. Branch B filters strong. |
| 14 | 13 | 3 | composite 2·7 | A | t≡2 mod 4 cut. Selmer deg 27 heavy. |
| 15 | 14 | 1 | composite 3·5 | A | `3∣t` no cut; factorisation Thue. Selmer deg 29. |
| 16 | 15 | 1 | composite 2⁴ | A | 2-power cyclotomic tower `y^{2^a}+1` filters strongest here. Selmer deg 31. |
| 17 | 16 | 3 | prime | A | Selmer deg 33. |
| 18 | 17 | 3 | composite 2·3² | A | Mixed cuts. Selmer deg 35. |
| 19 | 18 | 1 | prime | A+B | Selmer deg 37 — hardest prime; branch B only needs `y≡20 (36)`, `y>2000`. Consider Chabauty at odd p with Mordell–Weil sieve if p=2 Selmer too big. |
| 20 | 19 | 3 | composite 2²·5 | A | Selmer deg 39. |
| 21 | 20 | 1 | composite 3·7 | A | `3∣t`; factorisation. Selmer deg 41. |
| 22 | 21 | 1 | composite 2·11 | A, only `y ≲ 3010` (audit) / `log y < 8.2` | **Finite y-range!** `2000 < y ≲ 3010`, `4∣y`, `y≡0 (12)`: ~84 bases. Per-base Track B / Nagell-box / sign-lock certificates (existing engines) — no curve machinery needed. Cheapest curve; do early. |

## 3. Route assessment

1. **Per-curve 2-Selmer + Exact-3 p=2 Chabauty (main route).**
   Needs per t: `Cl(K_{2t})[2]`, unit group mod squares, bad-prime
   local kills, `dim Sel⁽²⁾ ≤ g-2`, then Exact-3 disk argument
   (algebraic core already green: `ct_padic2_chabauty_exact3.lean`,
   `ct_phi2_formal_group.lean`, square-closure). Feasibility drops
   with degree `2t-1` (11 at t=6 → 41 at t=21): class-group/unit
   computation in degree ≥ 25 is the bottleneck, and formalising
   each certificate in Lean is the second bottleneck. Reconnaissance
   (Magma/Sage/PARI, outside Lean) for t=6,7,13,19 first — if
   `dim Sel > g-2` anywhere, route dies for that curve and we pivot
   to odd-p Chabauty + MW sieve or quotient curves.
2. **Quotient/automorphism reductions (composite t).** `C_t` may have
   automorphisms/quotients of smaller genus (e.g. `y ↦` reciprocal
   symmetry of `R_{2t}`); audit flags this as possible per curve,
   unexplored in repo. Cheap to check computationally per composite
   t before Selmer. Also factorisation `R_{2t}(y)=R_d(y)·R_k(y^d)`
   with coprime Eisenstein-norm factors gives Thue equations —
   plausible for t with a large prime factor, undeveloped in repo.
3. **Modular/sieve (assist only).** Leaf Jacobi filters + Z5 cuts +
   Eisenstein locks thin `y` residue classes but CRT ceiling +
   local-image dichotomy prove pure local sieves cannot close any
   curve. Use as MW-sieve input, not standalone.
4. **BHV**: dead for fixed t except pronic subfamily (already done).
5. **Alpöge Faltings/Vojta/abc**: finiteness backstop only (§1.4).

## 4. Priorities

1. **t=22 finite range** (~84 bases): existing per-base engines.
   Also `2000<y≤3010` slice of every t is finite — same certificates
   may clear small-y part of all curves, leaving `y>3010, t≤21`.
2. **C₆ completion**: most data already exists; validates the
   Selmer+Exact-3 pipeline end-to-end at smallest genus.
3. **Selmer reconnaissance t=7,13,19** (branch B primes) + t=11,17:
   decide Exact-3 viability before formalising anything.
4. **Quotient-curve check** for composite t ∈ {8,9,10,12,14,15,16,18,20,21}.
5. Skeleton integration (companion file): one labelled structure
   `CurveHypotheses t` cloned from n6/n8 style (concrete fields, no
   bare `Prop`s), branch theorems, finite `interval_cases` dispatch
   from spectral `t ≤ 22`. Each curve then discharges fields
   independently; no curve blocks another.

## 5. Risks / honesty

- Rank predictions `τ(2t-1)-1` are conjectural and unit-count-wrong
  at t=6; treat every `dim Sel` as unknown until computed.
- Degree-`2t-1` class groups for t≥13 may be computationally
  infeasible to certify; those curves may need odd-p Chabauty with
  rank from analytic/2-descent bounds instead of exact Selmer.
- All repo "LEAN-GREEN" statuses above are as recorded in README;
  this scan did not re-run any check.
