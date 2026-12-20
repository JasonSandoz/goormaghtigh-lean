# Branch A landscape — `y % 12 = 0`, `t = 6..21`

Audit date: 2026-12-19. Repo head audited: `1c3418e`.
Scope: read-only audit; no Lean run by this agent (agents.md: Lean checks
are serialized and main-agent only). Credit: Gemini (Google) Neon High —
theorem guidance, per repo convention.

Desk letters: `x^2 + x + 1 = R_{2t}(y)`, `y` small base, `x` large base.
Branch A here means the post-tail slice `y > 2000`, `4 ∣ y`,
`y % 12 = 0`, `6 ≤ t ≤ 21`, minus families already closed for all `t`
(small `y`, pronic modulo BHV, square/Richaud–Degert/small-unit families,
etc.). Curve `C_t : x^2 + x + 1 = R_{2t}(y)`, genus `g = t - 1`
(`plan.md:52-55`, `drafts/repo_scan_B.md:21-25`). The descent field is
`K_{2t} = ℚ[z]/(g_{2t})`, `g_{2t} = z^(2t-1) + 4∑_{i<2t-1} z^i`, degree
`2t - 1` (`ct_uniform_unit_selmer.lean:24-25`,
`drafts/finite_curves_skeleton.lean.txt:48-54`).

## 0. Headline verdict

**No Branch A curve `t = 6..21` is closed in this repo, and no per-`t`
Lean file for any of them exists.** There is no `h2_c6_*`, `h2_t7_*`, …
file; the only fixed-curve Chabauty files are `h2_n6_chabauty.lean`
(`n = 6`, i.e. `t = 3`) and `h2_n8_chabauty.lean` (`n = 8`, i.e. `t = 4`),
plus sieves `c3/c4/c5_mod*_sieve.lean` for `t = 3,4,5` — templates, not
Branch A coverage (`drafts/repo_scan_B.md:47-68`). What exists for
`t = 6..21` is: (i) uniform-in-`t` algebraic cores, (ii) congruence /
Eisenstein / Jacobi filters, (iii) one unchecked labelled-hypothesis
skeleton, and (iv) prose reconnaissance claims, almost all explicitly
unverified. Rank and true 2-Selmer dimension are **absent for every
`t = 6..21`** except a claimed unit-Selmer dimension at `t = 6`
(prose only, see §3).

`t = 22` is out of scope and done: eliminated on Branch A, checked
EXIT:0, log `drafts/check_logs_overnight/t22v2.log`, recorded
`STATUS.md:18`. Note the integration debt: `h2_spectral_bridge_full.lean`
still carries `curve_A` as a labelled field for `6 ≤ t ≤ 22`
(`h2_spectral_bridge_full.lean:2836-2839`, field block
`BridgeInputs` at `:2805`), i.e. the checked `t = 22` elimination and
the unconditional `hg` (`STATUS.md:17`) have not yet been wired into
that dispatch; its header still says `hg` build running
(`h2_spectral_bridge_full.lean:2800-2803`). Similarly `plan.md:59`
still lists `t = 22` as an open checkbox and `README.md:133-141` still
describes the tail as conditional/in progress — stale against
`STATUS.md:15-20`, which is the single source of truth.

## 1. Shared coverage that applies to every `t = 6..21`

### 1.1 Unconditional, with check logs on this branch

- **Spectral tail**: `t ≤ 22` on `4 ∣ y, y > 2000, y % 12 ∈ {0,8},
  t ≥ 6`, and `t ≤ 21` once `log y ≥ 8.2`; now unconditional
  (`hg_proved`, `t_le_22_unconditional`, `t_le_21_unconditional`,
  standard axioms, EXIT:0) — `STATUS.md:17`, log
  `h2_spectral_hg_check.log`. This bounds `t`; it closes no curve.
- **`y ≡ 2 (mod 4)` killed for all `t`** (`h2_y_mod4_eq2_kill.lean:24-30`
  header; consumed to get `4 ∣ y`), and **all `y ≤ 2000` closed**
  (frontier + Track B; e.g. `h2_frontier_62_to_2000_rq_final.log`
  axiom lines; summary `README.md:100-110`, `STATUS.md:20-23` check
  queue: all 75 pass except stale `h2_trackB_check` and 3 external-module
  `lab/tree` files). So every curve below only owes `y > 2000`.
- **Exact-3 `p = 2` core, all `t ≥ 2`**: `#C_t(𝔽_2) = 3`, disks
  `{∞, (0,0), (0,-1)}`, central-binomial evenness, tail-strictness
  deg 1–4 — `ct_padic2_chabauty_exact3.lean:14-27`, log
  `ct_padic2_chabauty_exact3_check1.log` (standard axioms). This is
  algebra/valuation bookkeeping; the Coleman vanishing it serves is
  **not** in Lean (Mathlib has no Jacobian/Coleman/2-descent,
  `drafts/finite_curves_skeleton.lean.txt:20-26`).
- **Square-closure + universal half-integer unit, all `t ≥ 2`**:
  `ct_uniform_unit_selmer.lean:10-18`, log
  `ct_uniform_unit_selmer_check1.log`. Header inference
  `dim(unit Selmer) ≤ g - 1` is the intended consequence; the Lean
  theorems are the two polynomial identities. Exact-3 needs
  `dim Sel⁽²⁾ ≤ g - 2 = t - 3` — one dimension more, per curve
  (`drafts/finite_curves_skeleton.lean.txt:77-81`).
- **`Φ_2` formal-group algebra**: `ct_phi2_formal_group.lean:12-25`,
  log `ct_phi2_formal_group_check1.log`.
- **`p = 2` trap algebraic core** (unit `u₁ = -3 - z`, 2-Eisenstein
  data, slot count, norm-slot congruences):
  `h2_p2_trap_core.lean:12-33`, log `h2_p2_trap_core_check1.log`.
  The trap itself (local image in top slots) is explicitly **not**
  proved there — Cassels–Schaefer/Tate duality gap, labelled
  (`h2_p2_trap_core.lean:15-19`).
- **Eisenstein locks, all even `y`**: inert-prime Z5-11/12
  (`h2_eisenstein_inert_locks.lean:14-36`; latest log
  `h2_eisenstein_inert_locks_check4.log`, 0 errors, standard axioms),
  split-prime Z5-6/7 + ternary form + Legendre lock at `p ∣ y`
  (`h2_eisenstein_split_and_ternary.lean:14-36`; latest log
  `h2_eisenstein_split_and_ternary_check5.log`, 0 errors). Sieve
  ingredients for every curve; they close none.
- **Zone-5 cuts Z5-1..4**: prime divisors of `y+1` are `3` or
  `≡ 1 (mod 3)`, `9 ∤ y+1`; prime divisors of `3y+1` are `≡ 1 (mod 3)`;
  class-group order structure `8t ∣ h(𝒪_y)` on the `ℓ = 0` wall —
  `h2_zone5_cuts.lean:18-41`, log `h2_zone5_cuts_check1.log`.
- **Leaf H1 filters** (Branch A is leaf H1 of R1.H2.R1 intersected with
  `4 ∣ y`): cube split `y = ab`, `a^3 ∣ x - y`, `b^3 ∣ x + y + 1`, and
  Jacobi residue filters by `t mod 6` — `lab/tree/R1.H2.R1.lean:63-73`
  (statement), lemmas at `:394` (mod 17), `:512/:528` (mod 13/7),
  `:643/:696` (mod 19), `:665` (241). Caveat: `lab/tree` files import
  external `OMAReductions` modules and are among the check-queue
  exceptions (`STATUS.md:22`); treat as reduction-side statements, not
  re-verified here.
- **Jacobi extensions**: `jacobi_205` (`t % 5 = 1`),
  `jacobi_3277` (`t % 7 = 1`) — `jacobi205.lean:108-142`, log
  `jacobi205.log`; `jacobi_257` (`t % 4 = 1`), `jacobi_65537`
  (`t % 8 = 1`) — `jacobi257.lean:165-174`, log `jacobi257.log`.
  Both headers state: branch narrowing only, cannot close H2
  (`jacobi205.lean:13`, `jacobi257.lean:16`).
- **Local-obstruction no-go**: local congruences on `Z` cannot kill
  all `4 ∣ y` — `h2_y_mod4_eq0_local_obstruction.lean:12-27`, latest
  log `h2_y_mod4_eq0_local_obstruction_check4.log` (0 errors).
  Pure local sieve is a dead end as a standalone closer (see §5).

### 1.2 Conditional / labelled — never absorb into unconditional claims

- **Pronic `y = k(k+1)`**: closed only modulo labelled
  `BHVOddLehmerHyp` for `ℓ ≥ 15` (`h2_pronic_complete_bhv.lean:205-219`;
  `ℓ ≤ 14` unconditional at `:181`). Pronic `y ≡ 0 (mod 12)` bases
  therefore remain owed on every curve unless the curve argument does
  not assume non-pronic (`drafts/repo_scan_A.md:69-72`).
- **`CurveHypotheses t` skeleton**: rank, `rank ≥ 1`, `selmer_dim`,
  `selmer_dim ≤ t - 3`, `rank ≤ selmer_dim`, and the Chabauty
  conclusion are all **fields**; file is a draft, unchecked, no Lean
  run — `drafts/finite_curves_skeleton.lean.txt:1,66-96`. Its
  `no_branchA_sol` dispatch (`:113-121`) is only as good as 16
  instantiations that do not exist.
- **`ArchAHypotheses t`**: `selmer_dim = τ(2t-1) - 1` is a labelled
  field, and `p2_trap` / `class_group_control` are bare `Prop`
  placeholders; `chabauty_points` is the conclusion as a field —
  `h2_architectureA_hypotheses.lean:27-45`, log
  `h2_architectureA_hypotheses_check1.log` (the log checks only the
  arithmetic dispatch, not the hypotheses). The `τ` formula is
  conjectural and already wrong as a unit count at `t = 6`
  (`drafts/repo_scan_B.md:89-94`).
- **`BridgeInputs.curve_A`**: the whole Branch A finite-curve
  obligation as one labelled field, `6 ≤ t ≤ 22`
  (`h2_spectral_bridge_full.lean:2836-2839`); dispatch theorem
  `no_rawSol` is conditional on it and on `closed_small_t` (Zone 3),
  `closed_small`, `closed_mod4`, `hg` fields (`:2805-2849`).
- **Templates `t = 3,4`**: `ChabautyHypotheses` /
  `ChabautyHypothesesN8` with `selmer_dim = 1` as fields
  (`h2_n6_chabauty.lean:263-270`, `h2_n8_chabauty.lean:176-185`;
  logs `h2_n6_chabauty_check2.log`, `h2_n8_chabauty_check1.log`).
  Even there, `h_K = 1` / `bnfcertify` and Coleman are pending
  (`h2_n8_chabauty.lean:42-44,177`). Do not read `n6/n8` as `C_6/C_8`.

### 1.3 Absent for all `t = 6..21`

No rank value, no true `dim Sel⁽²⁾`, no `Cl(K_{2t})[2]`, no integral
basis / fundamental units / bad-prime local-condition matrices, no
Jacobian orders or torsion data, no Coleman integrals, no quotient-curve
computation, and no per-`t` sieve file in the repo. Searches for
`bnfcertify`, `root_data`, class-number or Selmer data at these `t`
return only the `t = 3,4,5` material and prose. The single partial
exception is `t = 6` prose (§3) and two one-line plan claims —
`plan.md:95`: “C6 Selmer local conditions (PARI, h_K=1 certified);
C7 field h=1 certified, Selmer dim go/no-go” — with **no data files,
PARI output, or logs in the repo to audit**. Treat both as unverified
until the underlying computation is committed.

## 2. Per-`t` table

`g = t - 1`; `deg K = 2t - 1`; Exact-3 needs `dim Sel⁽²⁾ ≤ t - 3`;
`τ-1` is the conjectural cyclotomic prior `τ(2t-1) - 1` (prior only,
§1.2). “Filters” = leaf/Jacobi residue restrictions from §1.1 that
apply at that `t` (all thinning only). “Data” = rank/Selmer/class-group
data actually present in repo.

| t | g | deg K | Sel ≤ | τ-1 | type | filters beyond generic | data present | cheapest next step |
|---|---|---|---|---|---|---|---|---|
| 6 | 5 | 11 | 3 | 1 (unit Selmer 3 claimed) | 2·3 | `t%3=0`: no mod-7/13/19 leaf filter; even `t`: `y²+1 ∣ N`; `jacobi_205` (`t%5=1`) | prose only: unit Selmer dim 3, point counts, non-cyclotomic unit (§3) | commit/recompute C₆ PARI data (units, local conditions, Sha[2]/4-descent on 2 extra classes); first end-to-end Exact-3 test |
| 7 | 6 | 13 | 4 | 1 | prime (also Branch B) | odd: mod 17; `t%3=1`: mod 7/13; `t%6=1`: J(241) | none (`plan.md:95` h=1 claim, no data) | rank/2-Selmer reconnaissance on deg-13 `K₁₄`; go/no-go for Exact-3 |
| 8 | 7 | 15 | 5 | 3 | 2³ | even, `t%3=2`: mod 19; `jacobi_3277` (`t%7=1`); 2-power cyclotomic cuts (prose) | none | quotient/automorphism check + cyclotomic-cut formalisation scoping before deg-15 Selmer |
| 9 | 8 | 17 | 6 | 1 | 3² | odd: mod 17; `t%3=0`; `jacobi_257`+`jacobi_65537` (`t%8=1`) | none; norm-only Thue is a dead end (`dead_end.md:7`) | factorisation `R₁₈=(y+1)R₉(y²)` mixed-β Thue scoping; do not retry norm-only |
| 10 | 9 | 19 | 7 | 1 | 2·5 | even; `t%3=1`: mod 7/13 | none | quotient check, then Selmer recon deg 19 |
| 11 | 10 | 21 | 8 | 3 | prime | odd: mod 17; `t%3=2`: mod 19; `jacobi_205` | none | Selmer recon deg 21 (prime-curve batch with 7/13/17/19) |
| 12 | 11 | 23 | 9 | 1 | 2²·3 | even, `t%3=0`; `t%4=0` cyclotomic cuts (prose) | none | quotient-curve check first; deg-23 class group is the bottleneck |
| 13 | 12 | 25 | 10 | 2 | prime (also Branch B) | odd: mod 17; `t%3=1`: mod 7/13; `t%6=1`: J(241); `jacobi_257` | none | Selmer recon deg 25; expect fake-vs-true Selmer gap to be the issue |
| 14 | 13 | 27 | 11 | 3 | 2·7 | even; `t%3=2`: mod 19 | none | quotient check before any deg-27 Selmer attempt |
| 15 | 14 | 29 | 12 | 1 | 3·5 | odd: mod 17; `t%3=0`; `jacobi_3277` | none | factorisation/Thue scoping (`3 ∣ t`: no cyclotomic cut, prose) |
| 16 | 15 | 31 | 13 | 1 | 2⁴ | even; `t%3=1`: mod 7/13; `jacobi_205`; 2-power tower filters (prose) | none | formalise/scope `y^(2^a)+1` cyclotomic cuts; Selmer deg 31 last resort |
| 17 | 16 | 33 | 14 | 3 | prime | odd: mod 17; `t%3=2`: mod 19; `jacobi_257`+`jacobi_65537` | none | Selmer recon deg 33 only if smaller primes show Exact-3 viable |
| 18 | 17 | 35 | 15 | 3 | 2·3² | even, `t%3=0` | none | quotient check; mixed cuts; deg-35 Selmer unlikely certifiable |
| 19 | 18 | 37 | 16 | 1 | prime (also Branch B) | odd: mod 17; `t%3=1`: mod 7/13; `t%6=1`: J(241) | none | height-bound side first (spectral corollary territory); deg-37 Selmer is hardest prime |
| 20 | 19 | 39 | 17 | 3 | 2²·5 | even; `t%3=2`: mod 19 | none | quotient check; cyclotomic cuts |
| 21 | 20 | 41 | 18 | 1 | 3·7 | odd: mod 17; `t%3=0`; `jacobi_205`, `jacobi_257` | none | factorisation/Thue scoping; deg-41 Selmer not a first move |

Route notes behind the table, all prose-level in repo:
prime `t ∈ {7,11,13,17,19}` need rank/Selmer reconnaissance before
committing to `p = 2` Chabauty (`plan.md:63-66`); composite
`t ∈ {8,9,10,12,14,15,16,18,20,21}` (and 6) should get quotient-curve /
cyclotomic-factor / Eisenstein-Thue checks before Selmer
(`plan.md:67-69`, `drafts/repo_scan_B.md:167-176,190`). Quotient and
automorphism reductions are explicitly **unexplored** in repo
(`drafts/repo_scan_B.md:167-171`); cyclotomic cuts for even `t` are
computation-only, not Lean (`drafts/repo_scan_A.md:119-121`).
Composite `t` does not pull back to `C_d` for `d ∣ t` — only
`R_{2d}(y) ∣ x²+x+1` (`dead_end.md:5`, `plan.md:54-55`).
`composite_certs.lean` / `composite_helpers.lean` are about composite
**bases** `y ∈ [6,39]` (Track B), not composite `t`
(`composite_certs.lean:8-10`) — do not cite them as per-`t` coverage.

## 3. `t = 6` — the only curve with any (prose) data

Claimed, explicitly UNVERIFIED in the sources: non-cyclotomic unit
`w = u₂u₃`, `dim(unit Selmer) = 3 = g - 2`, point counts
`N = [3,9,3,9,13]`, `ord_{𝔽₅}(D₀) = 1406`, closure needs
Sha[2]/4-descent on two extra classes before the 2-adic integral —
`master-theory.md:413-426,689-694`, `h2_plan.md:171,208-210`,
`drafts/finite_curves_skeleton.lean.txt:57-58`,
`drafts/repo_scan_B.md:89-94,136`. The explicit unit was in a chat
formula image, not the repo (`master-theory.md:416-418`). No Lean file,
no PARI/Sage output, no log. `plan.md:60-62` makes finishing
2-Selmer + Exact-3 at `t = 6` step 2 of the order of attack, and
`plan.md:95` claims `h_K = 1` certified in PARI — again, no artefact
in repo. Cheapest next step is therefore not Lean: commit the C₆
computation (field data, units, local conditions, the two extra
classes) in auditable form, then decide Sha[2]/4-descent vs Exact-3
directly. Until then `t = 6` is open like the rest, just smallest.

## 4. What would actually close a curve (obligation shape)

Per curve, in order: (1) reconnaissance computation outside Lean
(rank bound / fake 2-Selmer / class group of `K_{2t}`) with artefacts
committed; (2) decide route — Exact-3 `p = 2` if
`dim Sel⁽²⁾ ≤ t - 3`, else odd-`p` Chabauty + MW sieve (needs rank
bound + generators; no repo template, `dead_end.md:11`), quotient
curve, or Thue/factorisation for composites; (3) formalise finite
certificates (point counts, local kills, unit identities) in the
`h2_n6/n8` three-layer style with concrete fields, not bare `Prop`s
(`drafts/repo_scan_B.md:67-68`); (4) the Coleman/Jacobian bridge stays
a labelled field until Mathlib grows that theory — a curve closed
modulo `CurveHypotheses t` fields is conditional, full stop.
Feasibility warning already in repo: degree `2t - 1 ≥ 25` (`t ≥ 13`)
class-group certification may be computationally infeasible
(`drafts/repo_scan_B.md:200-203`); rank `= g` on some curve would kill
Chabauty there (`drafts/repo_scan_A.md:221-222`).

## 5. Dead ends — do not retry on Branch A

- Composite-`t` pullback to lower curve: divisibility only
  (`dead_end.md:5`).
- Jacobian cyclotomic factorisation `C_t`, `t = 6..22`:
  `4R_{2t}(y) - 3` irreducible over ℚ; `τ(2t-1) - 1` is a prior, not a
  rank/unit count (`dead_end.md:6`).
- `t = 9` norm-only Thue: infinitely many `y`; mixed-β coupling is the
  content (`dead_end.md:7`).
- Pure local/Jacobi/CRT sieve as closer: local-image dichotomy no-go
  (§1.1) plus Jacobi headers (§1.1); thinning only.
- Odd-`p` MW sieve as Selmer dodge for `C₁₃/C₁₉` without rank bound +
  MW generators (`dead_end.md:11`); same warning applies Branch A.
- Relative BHV in `𝒪_y`: `p ∣ t ⇒ p ∣ h(𝒪_y)`, hypothesis never holds
  (`drafts/repo_scan_B.md:98-103`); BHV only via pronic labelled hyp.
- Bounded search / frontier extension alone: density argument, never
  finishes (`drafts/repo_scan_A.md:136-138`, `plan.md:83-86`).
- Effective-abc Zone 4: moot post-tail (`plan.md:85`).
- Spectral `q = 4`: slope fails; `q = 7/4` is the working choice
  (`dead_end.md:9`) — relevant if anyone reopens the tail to shrink
  Branch A further.

## 6. Recommended order (Branch A only)

1. `t = 6` artefact commit + Sha[2]/4-descent decision (§3) — validates
   the whole Selmer + Exact-3 pipeline at genus 5.
2. Prime reconnaissance batch `t = 7, 11` first (deg 13/21), then
   `13, 17, 19` only if Exact-3 thresholds look attainable; commit
   computation artefacts, not just dimensions.
3. Composite quotient/automorphism + factorisation-Thue scoping for
   `t = 8, 9, 10, 12, 14, 15, 16, 18, 20, 21` in parallel (cheap,
   computational), before any deg-≥27 Selmer attempt.
4. Wire already-checked results into dispatch: `t = 22` elimination +
   unconditional `hg` into `BridgeInputs`/`curve_A` range
   (`6 ≤ t ≤ 21`), and fix stale `plan.md:59` / `README.md:133-141`
   against `STATUS.md` (main-agent integration, per agents.md).
5. Instantiate `CurveHypotheses t` per curve only as data lands;
   keep every un-discharged field labelled in STATUS/OBLIGATIONS.
