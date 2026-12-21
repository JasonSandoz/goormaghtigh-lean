# Bridge wiring patch — apply-ready hunks (single merged landing)

Date: 2026-12-19 ~22:18 PST, corrected ~22:53 PST per
`drafts/bridge_wiring_review.md` C1–C5 (H2 swarm4 2/10; grep only,
no Lean/git/heavy CAS). H2 swarm2 6/10. Author: no Lean check,
no git, no heavy CAS. Main agent applies + checks serially.
Target: `h2_spectral_bridge_full.lean` ONLY (sole `BridgeInputs`,
grep-verified :3019; dispatch `no_rawSol` :3177).
Credit: Gemini (Google) Neon High, theorem guidance; spectral
input OpenAI openai/math + Tariolle (existing bridge credits).

Supersedes for landing purposes: `drafts/assembly_wiring_patch.md`
§1 `curve_A ≤ 21` line and §2 Branch A branch (written before
t=20/21 closed — landing ≤21 would re-label proved slices as a
hypothesis), and `drafts/t20_t21_wiring.md` as a *separate*
landing. This sheet merges both into the ONE dispatch edit of
`drafts/bridge_finish.md` §1.3/§2.8 + `drafts/assembly_next.md` §1:
`curve_A t ≤ 19` (never ≤21), `closed_small` →
`closed_small_assembly` + labelled `pronic_large_t`,
`curve_B_small ≤ 21`, t=20/21 height+finite and t=22 finite+log
dispatched in-file. Do not apply the older Branch A branches in
addition to Hunk 5 — that is the double-apply trap.

## 0. Grep-verified identifiers (this turn, verbatim)

| identifier | source | status |
|---|---|---|
| `BridgeInputs`, `closed_small` :3027, `curve_A … s.t ≤ 22` :3051, `curve_B_small … s.t ≤ 22` :3062, `no_rawSol` :3177, dispatch `exact H.curve_A s h0 (by omega) ht22` :3197 | `h2_spectral_bridge_full.lean` | pre-patch, as read |
| `y_lt_1800000_of_t_eq_20_branchA` :2882, `y_lt_12800_of_t_eq_21_branchA` :2908, `t_le_21` :2855, `t_le_22` :2847, `solOfRaw` :3132 | same file, namespace `GoormaghtighH2Spectral` (both blocks) | checked EXIT:0 (`drafts/check_20261219_bridge_full_const202_v3.log`) |
| `GoormaghtighH2T20T21Finite.no_t20_branchA` :291 `(hy1 : 12 ≤ y) (hy2 : y < 1800000) (h12 : y % 12 = 0) (h : x^2+x+1 = repunit y 40)`; `no_t21_branchA` :694 (12800, `repunit y 42`); `repunit` :18 `∑ i ∈ Finset.range n, y ^ i` | `h2_t20_t21_finite.lean` | checked EXIT:0, 101s (`drafts/check_20261219_t20_t21_finite_v5.log`) |
| `GoormaghtighH2T22Ext.no_t22_branchA_y4096` :112 `(hy1 : 2000 < y) (hy2 : y ≤ 4096) (h12 : y % 12 = 0) (h : x^2+x+1 = repunit y 44)`; `repunit` :55, same sum body | `h2_t22_y4096_ext.lean` | checked EXIT:0 (`drafts/check_20261219_t22_y4096_ext.log`); file header still says UNCHECKED — stale header, correct at landing, do not trust it over the log |
| `pronic19` list (19 bases) | `h2_assembly_restatement.lean:33-35` (def :33) | shape checked EXIT:0; own `RawSol` copy there is NOT imported |
| `geom_sum_mul (a : ℤ) (2 * t)` usage pattern | `h2_free_aligned.lean:64` | name/form precedent in-repo |
| `Real.log_two_gt_d9`, `Real.log_pow`, `Real.log_le_log` | already used in bridge (`log_y_of_sol` :557-569) | in-file precedent |
| `h2_closed_small_assembly.lean`, `h2_coleman_gate_bridge.lean` | repo root | ABSENT (ls-verified) — hence fields kept, §2 |
| repo-root `*.olean` | repo root | none present — pre-build required, §1 |

New names introduced by this patch (no collision grep-hit in
bridge): `pronic19` (bridge-local), `repunit_sum_eq_of_rawSol`,
`log_ge_of_gt_4096`, `no_t20_of_rawSol`, `no_t21_of_rawSol`,
`no_t22_of_rawSol`.

## 1. Pre-flight (main agent, serialized, before any hunk)

Quiesce swarm/heavy CAS first (~7.8 GiB RAM); `free -h`.
Double-apply guard (must be 0, else landing already happened — stop):
`grep -c "def pronic19\|no_t20_of_rawSol" h2_spectral_bridge_full.lean`
(grep-verified 0 on 2026-12-19 ~22:53 PST). `h2_check.sh` puts
repo root on `LEAN_PATH` but builds only OAI oleans, so the two
repo-local imports in Hunk 1 fail until their oleans exist:

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/.elan/bin:$PATH"
sha256sum h2_t20_t21_finite.lean h2_t22_y4096_ext.lean \
  | tee drafts/check_20261219_bridge_wiring_oleans.log
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)" \
  timeout 900 lean -j1 -s65536 -R . -o h2_t20_t21_finite.olean h2_t20_t21_finite.lean \
  >> drafts/check_20261219_bridge_wiring_oleans.log 2>&1; echo EXIT:$?
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)" \
  timeout 900 lean -j1 -s65536 -R . -o h2_t22_y4096_ext.olean h2_t22_y4096_ext.lean \
  >> drafts/check_20261219_bridge_wiring_oleans.log 2>&1; echo EXIT:$?
```

Accept EXIT:0 twice; stop otherwise (a failed olean build means
the finite/t22 inputs moved — diagnose, do not patch around it).
`-R .` mirrors `h2_check.sh`'s OAI loop and pins module names
`h2_t20_t21_finite` / `h2_t22_y4096_ext` regardless of cwd.
Fail-fast before touching the bridge: scratch file containing only
`import h2_t20_t21_finite` + `import h2_t22_y4096_ext`, checked with
the same `LEAN_PATH`/`-R .`; a module-name mistake then costs
seconds, not a bridge check. Delete scratch after.
Oleans are uncommitted build state: rebuild whenever the finite
generator reruns; never hand-edit `h2_t20_t21_finite.lean`.
Do NOT import `h2_free_kills` (heavier closure for one identity;
Hunk 3 inlines it) and do NOT import any assembly file (absent).

## 2. The hunks — ONE merged edit, apply BOTTOM-UP 5→4→3→2→1 (C5)

Line anchors below are pre-patch. Top-down application invalidates
them (Hunk 1 +2 lines, Hunk 2 +~9, Hunk 3 +~85 at :3135), so apply
in reverse order 5→4→3→2→1, or by the grep-unique text anchors
quoted per hunk; re-grep anchors between hunks either way. Every
replacement range quotes its first and last line (review rule).
Verified grep-unique anchors (2026-12-19 ~22:53 PST):
`import Mathlib.Tactic.IntervalCases` :11, `structure BridgeInputs`
:3019, `def solOfRaw` :3132, `exact H.closed_small s hsmall` :3180,
`rcases hmod with h0` :3196, `exact H.curve_A s h0` :3197,
`curve_B_small s h8 hlog` :3206.

### Hunk 1 — imports (after :11 `import Mathlib.Tactic.IntervalCases`)

```lean
import h2_t20_t21_finite
import h2_t22_y4096_ext
```

Minimal-import note: both files import only
BigOperators/Finset.Range/ZMod.Basic/IntervalCases/Ring/NormNum
subsets — the certificates' own dependencies, no wholesale
Mathlib, no new OAI surface.

### Hunk 2 — canonical `pronic19` (insert between :3010 blank and :3011 `/-! ## 1. Labelled inputs…`; `RawSol` last line :3009 `heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1`)

Bridge-local verbatim copy is canonical until the assembly file
checks (`assembly_next.md` §1.3); then bridge imports the assembly
namespace and this copy is deleted — one definition at a time,
never two live copies with different owners.

```lean
/-- The 19 pronic bases surviving the small-base assembly
(verbatim list, `h2_assembly_restatement.lean:33-35`). Canonical
copy lives here until `h2_closed_small_assembly.lean` checks and
is imported instead. -/
def pronic19 : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]
```

### Hunk 3 — glue lemmas (insert between :3135 blank and :3136 `/-! ## 4. Leaf-facing corollaries`; `solOfRaw` ends :3134 `⟨s.x, s.y, s.t, hy, h4, hmod, ht, s.heq⟩`, keep :3135 blank before glue and one blank after it)

Placement is forced by scope order: `no_t20/21_of_rawSol` consume
both `H.hg` (`BridgeInputs` :3019) and `solOfRaw` (§3, :3132),
so Hunk 3 goes immediately after `solOfRaw` (ends :3134), before §4
(`branchA_t_le` :3143). All names it uses (`BridgeInputs`,
`RawSol`, `solOfRaw`, `t_le_21`, height theorems) are in scope
there; `no_rawSol` (§5) is downstream. One generic conversion
lemma serves t=20/21/22: both finite files define
`repunit y n := ∑ i ∈ Finset.range n, y ^ i` verbatim, so the
sum form is definitionally each `repunit` and `exact` unifies.

```lean
/-! ## 3.5 Wiring glue: t = 20/21/22 Branch A slices, discharged

Height theorems consume adapter `Sol`; dispatch has `RawSol` +
`hsmall : 2000 < s.y` + `h4` + `h0`, i.e. exactly
`solOfRaw s hsmall h4 (Or.inl h0) (by omega)`, and
`(solOfRaw …).y` is definitionally `s.y`. Finite theorems consume
repunit form; `RawSol.heq` is multiplied form — converted once
below. `12 ≤ s.y` from `h0` + `s.hy` by omega. -/

/-- Multiplied form → sum (repunit) form at length `n = 2 * s.t`.
Geometric identity in ℤ via `geom_sum_mul`, cancel `y - 1 > 0`.
The conclusion is defeq to both
`GoormaghtighH2T20T21Finite.repunit s.y n` and
`GoormaghtighH2T22Ext.repunit s.y n` (identical sum bodies). -/
theorem repunit_sum_eq_of_rawSol (s : RawSol) (n : ℕ)
    (hn : n = 2 * s.t) :
    s.x ^ 2 + s.x + 1 = ∑ i ∈ Finset.range n, s.y ^ i := by
  have hy1 : (1 : ℤ) < s.y := by
    have := s.hy; exact_mod_cast (by omega : 1 < s.y)
  have hgeom : ((s.y : ℤ) - 1)
        * ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ)
      = (s.y : ℤ) ^ n - 1 := by
    rw [Nat.cast_sum]
    simp only [Nat.cast_pow]
    have h := geom_sum_mul (s.y : ℤ) n
    linear_combination h
  have heqZ : ((s.y : ℤ) - 1) * (s.x ^ 2 + s.x + 1)
      = (s.y : ℤ) ^ n - 1 := by
    rw [hn]
    have h := s.heq
    have hcast : ((s.y - 1 : ℕ) : ℤ) = (s.y : ℤ) - 1 := by
      rw [Nat.cast_sub (by have := s.hy; omega : 1 ≤ s.y)]; norm_num
    have hcast2 : ((s.y ^ (2 * s.t) - 1 : ℕ) : ℤ)
        = (s.y : ℤ) ^ (2 * s.t) - 1 := by
      rw [Nat.cast_sub
        (Nat.one_le_pow (2 * s.t) s.y (by have := s.hy; omega))]
      push_cast; ring
    have := congrArg (fun m : ℕ => (m : ℤ)) h
    push_cast [hcast] at this
    rw [hcast2] at this
    convert this using 1 <;> ring
  have hcancel : ((s.y : ℤ) - 1) * (s.x ^ 2 + s.x + 1)
      = ((s.y : ℤ) - 1)
        * ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ) := by
    rw [heqZ, hgeom]
  have hZ : (s.x : ℤ) ^ 2 + s.x + 1
      = ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ) :=
    mul_left_cancel₀ (ne_of_gt (by linarith [hy1] : (0 : ℤ) < (s.y : ℤ) - 1)) hcancel
  exact_mod_cast hZ

/-- Log split for the t=22 dispatch: `y > 4096 = 2^12` gives
`log y > 12 log 2 > 8.2`. Pattern: `log_y_of_sol`. -/
theorem log_ge_of_gt_4096 (s : RawSol) (hy : 4096 < s.y) :
    82 / 10 ≤ Real.log s.y := by
  have h1 : Real.log 4096 = 12 * Real.log 2 := by
    rw [show (4096 : ℝ) = 2 ^ 12 by norm_num, Real.log_pow]
    norm_num
  have h2 := Real.log_two_gt_d9
  have h3 : Real.log 4096 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hy.le)
  linarith

/-- t=20 Branch A, discharged in dispatch: height (`hg`,
constA=202/100, `y < 1800000`) + finite certificate. No field. -/
theorem no_t20_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 20) : False := by
  have hbound : s.y < 1800000 :=
    y_lt_1800000_of_t_eq_20_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t20_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_sum_eq_of_rawSol s 40 (by omega))

/-- t=21 Branch A, discharged in dispatch: height (`y < 12800`)
+ finite certificate. No field. -/
theorem no_t21_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 21) : False := by
  have hbound : s.y < 12800 :=
    y_lt_12800_of_t_eq_21_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t21_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_sum_eq_of_rawSol s 42 (by omega))

/-- t=22 Branch A, bounded range `2000 < y ≤ 4096`: finite
certificate. The `y > 4096` half is the log split in dispatch
(`log_ge_of_gt_4096` + `t_le_21`), not a field. -/
theorem no_t22_of_rawSol (s : RawSol) (hy1 : 2000 < s.y)
    (hy2 : s.y ≤ 4096) (h0 : s.y % 12 = 0) (ht : s.t = 22) :
    False :=
  GoormaghtighH2T22Ext.no_t22_branchA_y4096 hy1 hy2 h0
    (repunit_sum_eq_of_rawSol s 44 (by omega))
```

C4: the `mul_left_cancel₀` side goal uses `ne_of_gt … linarith
[hy1]`, NOT `positivity` (positivity does not use `hy1` for a
cast-minus-one; likely first-check failure, pre-registered fix
applied in place above).

Note: `no_t20/21_of_rawSol` need `hsmall` only because height
consumes `Sol` with `2000 < y`; the finite certs alone cover
`12 ≤ y`. Do not claim these lemmas alone close t=20/21 for
`y ≤ 2000` — dispatch composition (small branch first) does.

### Hunk 4 — `BridgeInputs` field patch (three replacements, nothing else)

4a. Replace :3024-3027 — first line `  /-- Closed region: small base. Repo: all y ≤ 2000 closed`,
last line `  closed_small : ∀ s : RawSol, s.y ≤ 2000 → False`
(doc + `closed_small`, undischargable as stated — 19 pronic bases
survive at `t % 2520 = 1`):

```lean
  /-- Small base, assembly half: `y ≤ 2000` forces a pronic
  survivor at `t % 2520 = 1`. Conclusion is NOT `False`.
  Discharge: `h2_closed_small_assembly.lean` (absent; coverage
  970/970 script-verified only) — delete field and supply the
  theorem at the use site once it checks. -/
  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
  /-- LABELLED: pronic base at `t ≥ 2521` impossible. Discharge
  route: m=1 pronic bridge (solution → `pronicSeq = ±1`, owed)
  + checked unconditional non-Wieferich sequence kill
  (`h2_pronic_universal.lean`). NOT BHV: `BHVOddLehmerHyp` is
  false as quantified (Q=0 counterexample); never wire it
  unrepaired, never write "closed modulo BHV". OBLIGATIONS row
  required; never absorb silently. -/
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
```

4b. Replace :3047-3052 — first line `  /-- Branch A finite curves: y ≡ 0 (mod 12), t ∈ {6,…,22}.`,
last line `    False` (:3052, field at :3051); ≤22 → **≤19**:

```lean
  /-- Branch A finite curves: y ≡ 0 (mod 12), t ∈ {6,…,19}.
  OPEN — per-curve Selmer/cond2/Coleman assembly (composite t
  does NOT pull back to C_d). t=20/21 discharged in dispatch
  (height constA=202/100 + `h2_t20_t21_finite.lean`, both
  EXIT:0 2026-12-19); t=22 discharged in dispatch (finite
  y ≤ 4096 + log split). Never restate to ≤21: proved slices
  must not re-enter the hypothesis. -/
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
```

4c. Replace :3058-3064 — first line `  /-- Branch B, bounded y: y ≡ 8 (mod 12), log y < 8.2`,
last line `    s.t % 6 = 1 → False` (:3064); KEEP the blank :3065
before `/-! ## 2` (:3066) — replacement below has no trailing
blank. ≤22 → ≤21, free: `t % 6 = 1` excludes 22. `curve_B`
(:3053-3057) is
UNCHANGED — its `{7, 13, 19}` list already matches the proved
`t ≤ 21` tail; that is the whole "bounds aligned" content for
Branch B in this landing, no slice discharges yet.

```lean
  /-- Branch B, bounded y: y ≡ 8 (mod 12), log y < 8.2
  (so y ≲ 3641), 7 ≤ t ≤ 21, t ≡ 1 (mod 6) from leaf H2.
  Finite base range; discharge by frontier-style computation
  extended to ~3641 or by curve_B with a sharper tail. -/
  curve_B_small : ∀ s : RawSol, s.y % 12 = 8 →
    Real.log s.y < 82 / 10 → 7 ≤ s.t → s.t ≤ 21 →
    s.t % 6 = 1 → False
```

Unchanged fields, verbatim: `hg`, `closed_mod4`,
`closed_small_t`, `prime_factor`, `exists_prime_two_mod_three`,
`curve_B`. Do NOT add `t22_branchA` / `tail21_of_large` fields
(restated-inputs artefacts; both discharged in Hunk 5 — keeping
them would re-label proved facts).

### Hunk 5 — dispatch patch in `no_rawSol` (one edit, three sites)

Context names at the sites, verified in current file:
`hsmall : 2000 < s.y` (pushed negation, Branch A/B sites),
`h4 : 4 ∣ s.y`, `h0 : s.y % 12 = 0`, `h8 : s.y % 12 = 8`,
`ht22 : s.t ≤ 22`, `6 ≤ s.t` by omega from `ht5` negation.

5a. Small branch, replace :3179-3180 — first line
`  by_cases hsmall : s.y ≤ 2000` (re-included below), last line
`  · exact H.closed_small s hsmall`:

```lean
  by_cases hsmall : s.y ≤ 2000
  · obtain ⟨hmod, hpronic⟩ := H.closed_small_assembly s hsmall
    have ht3 := s.ht
    exact H.pronic_large_t s hpronic (by omega)
    -- t % 2520 = 1 ∧ t ≥ 3 ⇒ t ≥ 2521
```

5b. Branch A branch, replace **:3197 ONLY** (C1) — the single line
`  · exact H.curve_A s h0 (by omega) ht22`. KEEP :3196
`  rcases hmod with h0 | h8` verbatim: the block below does not
re-include it, and replacing :3196-3197 would delete the case
split and put `h0`/`h8` out of scope:

```lean
  · by_cases ht19 : s.t ≤ 19
    · exact H.curve_A s h0 (by omega) ht19
    by_cases ht20 : s.t = 20
    · exact no_t20_of_rawSol H s hsmall h4 h0 ht20
    by_cases ht21 : s.t = 21
    · exact no_t21_of_rawSol H s hsmall h4 h0 ht21
    have ht_eq : s.t = 22 := by omega
    by_cases hy4096 : s.y ≤ 4096
    · exact no_t22_of_rawSol s hsmall hy4096 h0 ht_eq
    · have hlog : 82 / 10 ≤ Real.log s.y :=
        log_ge_of_gt_4096 s (Nat.lt_of_not_ge hy4096)
      have h21 : s.t ≤ 21 :=
        t_le_21 H.hg (solOfRaw s hsmall h4 (Or.inl h0)
          (by omega)) hlog
      omega
```

5c. Branch B small call, replace :3206 only — old line
`      exact H.curve_B_small s h8 hlog (by omega) ht22 (ht6 h8)`,
`ht22` → `(by omega)` (`t ≤ 21` from `ht22` + `ht6 h8`):

```lean
      exact H.curve_B_small s h8 hlog (by omega) (by omega)
        (ht6 h8)
```

5d. Comments, same merged edit (C2 — ranges corrected; apply
these before Hunks 4/3/2/1 shift lines, i.e. first within Hunk 5
bottom-up: 5c, 5b, 5a, §5 comment, header).

(i) §5 case-tree comment: KEEP :3163 `/-! ## 5. Full dispatch`
and :3164 blank; replace text lines :3165-3175 — first line
`Every RawSol is impossible, given BridgeInputs. Case tree:`,
last line `need strengthening; flagged in notes. -/` — with:

```lean
Every RawSol is impossible, given BridgeInputs. Case tree:
y ≤ 2000 → closed_small_assembly + pronic_large_t
(t % 2520 = 1 ∧ t ≥ 3 ⇒ t ≥ 2521). y > 2000: y even ⇒
y % 4 ∈ {0,2}; = 2 → closed_mod4; = 0 ⇒ 4 ∣ y. t ≤ 5 →
closed_small_t; t ≥ 6: y % 12 ∈ {0,4,8}; 4 excluded (§2);
0 → tail t ≤ 22, then t ≤ 19 → curve_A; 20/21 →
height+finite glue; 22 → finite y ≤ 4096 + log split;
8 → tail t ≤ 22, then log split: ≥ 8.2 needs t % 6 = 1 to
list {7,13,19} — that congruence comes from leaf H2, NOT
from RawSol alone, so dispatch takes ht6 as an extra
hypothesis on the y % 12 = 8 side (equivalently: run
dispatch inside leaf H2, where ht6 is preloaded); log < 8.2
→ curve_B_small (t ≤ 21). Without ht6, branch B large-y
list is t ∈ {6,…,21} — curve_B would need strengthening;
flagged in notes. -/
```

(ii) Second-namespace header: replace **:2959-2977** — first line
`-- DRAFT v2 (UNCHECKED — no Lean run; hg closure build running,`
(the stale claim itself; starting at :2960 would leave it behind),
last line `-- only IntervalCases (dispatch lists) — omega/ring are core.`
KEEP :2978 blank and :2979 `namespace GoormaghtighH2Spectral`.
The imports comment (:2975-2977, "only IntervalCases") is false
after Hunk 1 and is rewritten below to name the two finite
imports. Replacement text:

```lean
-- Bridge (second namespace): conditional on the labelled
-- `BridgeInputs` fields below — no `sorry` anywhere; every
-- unproved input is a field naming its discharge route, and
-- a discharged field is deleted with the theorem supplied
-- at the use site. Wiring landing 2026-12-19: t=20/21
-- Branch A discharged in dispatch (height modulo `hg` +
-- `h2_t20_t21_finite.lean` certificate), t=22 discharged
-- (finite y ≤ 4096 + log split modulo `hg`), small base
-- split into `closed_small_assembly` + `pronic_large_t`,
-- `curve_A` shrunk to t ≤ 19, `curve_B_small` to t ≤ 21.
-- Status of this text is whatever
-- `drafts/check_20261219_bridge_wiring.log` records — cite
-- that log, not this header, for checked/EXIT:0 claims.
--
-- Bridge: repunit equation x^2+x+1 = R_{2t}(y) (desk letters:
-- y small base, x large base) → adapter Sol slice or a closed
-- region → finite-curve dispatch.
--
-- Credit: Gemini (Google) Neon High — theorem guidance.
-- Spectral input: OpenAI openai/math d8a83e95f278;
-- oriented-bound pattern: Tariolle arXiv:2612.26449v1.
-- Leaf reduction: @rickmanelius (lab/tree/R1.H2.R1.lean).

-- Minimal imports: adapter brings Real.log, Global/Shape, tactics
-- Linarith/NormNum/LinearCombination transitively. This file adds
-- IntervalCases (dispatch lists) and the two finite-certificate
-- files `h2_t20_t21_finite` + `h2_t22_y4096_ext` (oleans prebuilt
-- per the wiring sheet §1) — omega/ring are core.
```

Do not touch the first namespace's `#print axioms` block
(:2929-2954) in this patch. Do NOT rename the t22 theorem to
`GoormaghtighH2T22.no_t22_branchA` (stale instruction in that
file's header) — Hunk 3 calls
`GoormaghtighH2T22Ext.no_t22_branchA_y4096`; fix that header's
text only, or leave it and note in STATUS.

## 3. Check + axioms (main agent, serialized; stop on first failure)

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_spectral_bridge_full.lean \
  drafts/check_20261219_bridge_wiring.log; echo EXIT:$?
```

Accept EXIT:0. Expected cost: bridge ~90s + olean loads of the
two finite files (decide certificates already kernel-checked in
the oleans; import must not re-elaborate them — if elapsed
balloons past ~5 min, suspect stale/missing olean from §1, do
not raise timeouts blindly). Pre-flight `free -h`, no other
Lean/CAS running.

Axioms via scratch only — no new `#` commands in the bridge file
(LTS lint forbids `#`; existing first-namespace block is a
separate packaging cleanup). Scratch needs the bridge olean:

```bash
export PATH="$HOME/.elan/bin:$PATH"
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)"
LEAN_PATH="$LEAN_PATH" timeout 900 lean -j1 -s65536 \
  -R . -o h2_spectral_bridge_full.olean h2_spectral_bridge_full.lean \
  >> drafts/check_20261219_bridge_wiring.log 2>&1; echo EXIT:$?
cat > /tmp/bridge_wiring_axioms_scratch.lean <<'EOF'
import h2_spectral_bridge_full
#print axioms GoormaghtighH2Spectral.no_t20_of_rawSol
#print axioms GoormaghtighH2Spectral.no_t21_of_rawSol
#print axioms GoormaghtighH2Spectral.no_t22_of_rawSol
#print axioms GoormaghtighH2Spectral.no_rawSol
#print axioms GoormaghtighH2Spectral.conclusion_of_no_rawSol
EOF
LEAN_PATH="$LEAN_PATH" timeout 900 lean -j1 -s65536 \
  /tmp/bridge_wiring_axioms_scratch.lean \
  >> drafts/check_20261219_bridge_wiring.log 2>&1; echo EXIT:$?
```

Accept: only `propext`, `Classical.choice`, `Quot.sound` for
each (×5 theorems). NEVER re-run `h2_check.sh` after appending
axioms output to the same log — it `tee`s and clobbers. After the
bridge check, re-run the §1 `sha256sum` on both finite files and
diff against the olean log: Lean import reads the olean, so a
regenerated finite file between olean build and check would
otherwise pass silently (`h2_t20_t21_finite.lean` is GENERATED —
regenerate, never hand-edit). Finite-cert `decide` must not introduce
`Lean.ofReduceBool` (no `native_decide` anywhere; re-grep the
two imported files at apply time). Delete the scratch file
after; record its output in the log (already appended).

Acceptance re-greps (C3 — corrected regexes; each was run on the
PRE-patch file 2026-12-19 ~22:53 PST with output recorded, per
review rule). Pre-patch: field grep yields exactly 9 fields
`hg, closed_small, closed_mod4, closed_small_t, prime_factor,
exists_prime_two_mod_three, curve_A, curve_B, curve_B_small`;
`H\.closed_small( |[^_])` yields one hit (:3180);
`H\.closed_small_assembly\|H\.pronic_large_t` yields zero.
(The old `^  [a-z_]+ :` regex silently dropped `closed_mod4`,
`curve_A`, `curve_B`, `curve_B_small`; plain `H.closed_small`
prefix-matches its own replacements — neither may be used.)

```bash
# Post-patch field list: exactly these 10, in this order:
# hg, closed_small_assembly, pronic_large_t, closed_mod4,
# closed_small_t, prime_factor, exists_prime_two_mod_three,
# curve_A (≤19), curve_B, curve_B_small (≤21)
# — and no closed_small, no t22_branchA, no tail21_of_large.
sed -n '/^structure BridgeInputs/,/^\/-! ## 2/p' \
  h2_spectral_bridge_full.lean | grep -E '^  [a-zA-Z0-9_]+ :'
grep -nE 'H\.closed_small( |[^_])' h2_spectral_bridge_full.lean
# expect: zero hits.
grep -n 'H\.closed_small_assembly\|H\.pronic_large_t' \
  h2_spectral_bridge_full.lean
# expect: one use each, both in 5a.
grep -n "H.curve_A\|no_t2._of_rawSol" h2_spectral_bridge_full.lean
# expect: one curve_A use (ht19); no_t20/21/22 glue uses, one each.
grep -n "s.t ≤ 21\|s.t ≤ 22" h2_spectral_bridge_full.lean
# inside BridgeInputs: only curve_B_small ≤ 21 remains, no ≤ 22 field
# (≤ 22 legitimately remains in tail/dispatch text outside it).
```

## 4. Failure triage (pre-registered; fix in place, one variable at a time)

- Unknown module `h2_t20_t21_finite` / `h2_t22_y4096_ext` → §1
  olean step skipped or stale; rebuild, re-check sha256.
- `geom_sum_mul` name/form mismatch → fallback: induction
  identity `(y-1) * repunit y n + 1 = y^n` copied from
  `h2_free_kills.lean:33` (`sub_one_mul_repunit_add_one`,
  namespace/def adapted to the sum form); never import
  `h2_free_kills` for one lemma.
- Sum form not defeq to a finite `repunit` at `exact` → insert
  `show s.x ^ 2 + s.x + 1
  = GoormaghtighH2T20T21Finite.repunit s.y 40` (resp. T22Ext/44)
  before the application, or `unfold` that `repunit` in a
  `have`; do not restate the finite theorems.
- `(solOfRaw …).y` not defeq in height application →
  `show s.y < 1800000` / `simpa using …` around `hbound`.
- `∑` notation unavailable in bridge scope → the Hunk 1 imports
  bring BigOperators; if still failing, the import order is
  wrong (Hunk 1 must precede Hunk 3 textually — it does, :12-13).
- `exact_mod_cast hZ` shape → cast the sum explicitly
  (`Nat.cast_sum`, `Nat.cast_pow` already in `hgeom`).
- `linarith [hy1]` side goal in `repunit_sum_eq_of_rawSol` fails
  (C4 fix already applied; do not revert to `positivity`) →
  `ne_of_gt (sub_pos.mpr hy1)`.
- omega fails at 5a/5c → context drifted; re-grep `ht6`/`s.ht`
  shapes before touching the field statements.

## 5. What this proves / does not prove (write exactly this at EXIT:0)

Proves (composition only, conditional on the remaining fields):
dispatch is total with the honest field set of §3; t=20/21
Branch A slices are discharged in-file (height modulo `hg` +
finite certificate), t=22 discharged (finite + log split modulo
`hg`); small base `y ≤ 2000` reduces to exactly
`closed_small_assembly` + `pronic_large_t`; `curve_A` obligation
is t ∈ {6,…,19}, `curve_B_small` t ≤ 21.

Does NOT prove: H2 closure; discharge of `hg`,
`closed_small_assembly` (assembly file absent),
`pronic_large_t` (m=1 bridge owed; BHV not wired),
`curve_A` t ∈ {6,…,19}, `curve_B`, `curve_B_small`,
`closed_mod4`, `closed_small_t`, `prime_factor`,
`exists_prime_two_mod_three`; any Selmer/cond2/Coleman/GRH
progress (data complete ≠ assembly); LTS-submittability (OAI
imports + `#` block remain packaging work). No percentage bump
from wiring alone — it removes re-labelled slices, discharges
no curve field. Do-not-write before EXIT:0: "t=20/21/22 closed"
unqualified, "`curve_A ≤ 19`" as current state.

Docs same turn as EXIT:0, not before: STATUS / plan / README /
OBLIGATIONS (per-field rows: `closed_small` row → assembly +
`pronic_large_t` rows, `curve_A` row t∈{6..19} with 20/21/22
DISCHARGED citing log + finite sha256, `curve_B_small` ≤21,
BHV row false-as-stated/not-wired; sweep rows 174/175/179-182
close on this check). Nothing committed/pushed/submitted
without Jason approval; R3 leaves H1–H4 unchanged.

## Friction footer

- Friction: this landing was described by three sheets at three
  states (`assembly_wiring_patch` ≤21, `t20_t21_wiring` ≤19 as a
  separate landing, `assembly_next`/`bridge_finish` merged) with
  two different glue placements and a stale UNCHECKED header on
  a checked t22 file — the merge point (one dispatch branch) is
  exactly where a double-apply or a re-labelled proved slice
  would land silently.
- Rule (smallest fix): a wiring sheet that merges prior patches
  names, per hunk, which prior text it supersedes and gives
  old→new text with current grep-verified line anchors; field
  restatements always shrink to the smallest still-open range
  (≤19, never the intermediate ≤21); glue placement is justified
  by scope order (`solOfRaw` after `BridgeInputs`), not by
  section numbering.
- Expected effect: main agent applies five hunks in order with
  zero merge decisions left; measure by first-check EXIT:0 or a
  triage-table hit (not a new design question); keep/revise/prune
  at the next bridge RESULT-line change.

## Friction footer — correction pass (swarm4 2/10, C1–C5 applied)

- Friction: three of the five review defects were ranges/regexes
  written from memory (`rcases` swallowed by 5b range, header off
  by one at exactly the stale line, acceptance regex blind to
  capitals/digits, `H.closed_small` prefix-matching replacements)
  plus top-down line anchors that Hunks 1–3 themselves invalidate;
  5d also had no literal replacement text, so "apply-ready" still
  left a writing decision at landing time.
- Rule (smallest fix, adopted in this sheet): every replacement
  range quotes first+last line; every acceptance grep is run
  pre-patch with expected pre-patch output recorded; hunks apply
  bottom-up 5→1 or by grep-unique text anchor; comment hunks ship
  full replacement text, not a description of the edit.
- Expected effect: main agent lands one merged edit with zero
  range/regex/wording decisions left; measure by first-check
  EXIT:0 or a §4 triage hit, and by next wiring sheet needing
  zero reviewer corrections of this species; keep/revise/prune
  at the next bridge RESULT-line change.
