# t=20/21 wiring — height + finite certificate → `curve_A` dispatch

Date: 2026-12-19. Focus H2, 2/10. No Lean run, no git, no heavy
CAS by author; main agent applies + checks serially.
Credit: Gemini (Google) Neon High, theorem guidance (all pieces);
spectral tail additionally OpenAI openai/math + Tariolle (existing
bridge credits, unchanged).

## 0. Inputs, checked status, and the one decision

| piece | artifact | status |
|---|---|---|
| Height t=20 | `GoormaghtighH2Spectral.y_lt_1800000_of_t_eq_20_branchA` (`h2_spectral_bridge_full.lean:2882`) | CHECKED EXIT:0, `drafts/check_20261219_bridge_full_const202_v3.log` (89s) |
| Height t=21 | `GoormaghtighH2Spectral.y_lt_12800_of_t_eq_21_branchA` (`:2908`) | same check |
| Finite t=20 | `GoormaghtighH2T20T21Finite.no_t20_branchA` (`h2_t20_t21_finite.lean:291`) | CHECKED EXIT:0, `drafts/check_20261219_t20_t21_finite_v5.log` (101s) |
| Finite t=21 | `GoormaghtighH2T20T21Finite.no_t21_branchA` (`:694`) | same check |
| Assembly restatement | `drafts/assembly_wiring_patch.md` (curve_A ≤21 + t22 dispatch) | patch designed, NOT yet applied (bridge still `curve_A ≤ 22` at `:3051`, dispatch `:3197`) |

**Decision: restate `curve_A` to `s.t ≤ 19`, not ≤21.** The
assembly patch's ≤21 was written before t=20/21 closed; landing
≤21 now would re-label two proved slices as a hypothesis.
Dispatch becomes: t≤19 → field; t=20 → height+finite; t=21 →
height+finite; t=22 → existing t22 finite/log split (assembly
patch §2, unchanged). Remaining Branch A obligation after this
patch: t ∈ {6,…,19} (row 19 restated accordingly).

Order vs assembly patch: either order works; if this patch lands
first, assembly patch §1 `curve_A` line and §2 Branch A branch
are superseded by §2–§3 below (its closed_small/pronic/
curve_B_small parts unchanged). Do not apply both Branch A
branches.

## 1. Import / olean mechanics (do this first)

Bridge file has no repo-local imports today (imports `:1-11` are
OAI + Mathlib). `h2_check.sh` puts repo root on `LEAN_PATH` but
builds only OAI oleans, so `import h2_t20_t21_finite` fails
until its olean exists at repo root. Serialized pre-step (main
agent, before bridge check):

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/.elan/bin:$PATH"
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)" \
  timeout 900 lean -j1 -s65536 -o h2_t20_t21_finite.olean h2_t20_t21_finite.lean \
  > drafts/check_20261219_t20_t21_finite_olean.log 2>&1; echo EXIT:$?
```

Accept EXIT:0. Then add as last import in bridge header
(after `:11` `import Mathlib.Tactic.IntervalCases`):

```lean
import h2_t20_t21_finite
```

Stale-olean risk: olean is uncommitted build state. Record
`sha256sum h2_t20_t21_finite.lean` in the check log header
comment (§5) and rebuild whenever the generator reruns —
never hand-edit the finite file (generator header rule).
LTS packaging later concatenates instead of importing; that is
a packaging step, not this patch. Namespace collision: none
(`GoormaghtighH2T20T21Finite.repunit` vs bridge — bridge has no
`repunit` def; qualify every finite-file name in glue).

Minimal-import note: finite file imports BigOperators/ZMod/
IntervalCases/NormNum/Ring — all already in bridge closure
except possibly `Mathlib.Data.ZMod.Basic`; acceptable, it is
the certificate's own dependency, not a new wholesale import.

## 2. Glue lemmas (add in bridge §3, after `solOfRaw`)

Interface mismatches being glued, all three named:
(a) height theorems consume adapter `Sol` (`2000 < y`, `4 ∣ y`,
`y%12∈{0,8}`, `6 ≤ t`, multiplied `heq`), dispatch has
`RawSol` + `hsmall : 2000 < s.y` + `h4` + `h0` — exactly
`solOfRaw s hsmall h4 (Or.inl h0) ht6`, and `(solOfRaw …).y`
is definitionally `s.y`, so height conclusion types as
`s.y < 1800000` with no cast.
(b) finite theorems consume repunit form
`x^2+x+1 = GoormaghtighH2T20T21Finite.repunit y 40` (resp. 42)
+ `12 ≤ y` + `y % 12 = 0`; `RawSol.heq` is multiplied form.
(c) `12 ≤ s.y` from `h0 : s.y % 12 = 0` + `s.hy : 2 ≤ s.y`
by omega (y=0 excluded by hy).

```lean
/-- Multiplied form → finite-file repunit form at fixed length.
Geometric identity in ℤ (`geom_sum_mul`), cancel `y - 1 > 0`.
Specialised to n = 40/42 at use sites via `ht : s.t = 20/21`
(`2 * s.t = 40/42` by omega, `rw` before applying). -/
theorem repunit_finite_eq_of_rawSol (s : RawSol) (n : ℕ)
    (hn : n = 2 * s.t) :
    s.x ^ 2 + s.x + 1
      = GoormaghtighH2T20T21Finite.repunit s.y n := by
  have hy1 : (1 : ℤ) < s.y := by
    have := s.hy; exact_mod_cast (by omega : 1 < s.y)
  have hgeom : ((s.y : ℤ) - 1)
        * GoormaghtighH2T20T21Finite.repunit s.y n
      = (s.y : ℤ) ^ n - 1 := by
    unfold GoormaghtighH2T20T21Finite.repunit
    push_cast
    rw [← geom_sum_mul]  -- (∑ i<n, y^i) * (y - 1) = y^n - 1
    ring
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
        * GoormaghtighH2T20T21Finite.repunit s.y n := by
    rw [heqZ, hgeom]
  have hZ : (s.x : ℤ) ^ 2 + s.x + 1
      = GoormaghtighH2T20T21Finite.repunit s.y n :=
    mul_left_cancel₀ (by positivity : (s.y : ℤ) - 1 ≠ 0) hcancel
  exact_mod_cast hZ

/-- t=20 Branch A, discharged: height (hg) + finite certificate.
No field, no label — proved. -/
theorem no_t20_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 20) : False := by
  have hbound : s.y < 1800000 :=
    y_lt_1800000_of_t_eq_20_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t20_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_finite_eq_of_rawSol s 40 (by omega))

/-- t=21 Branch A, discharged: height (hg) + finite certificate. -/
theorem no_t21_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 21) : False := by
  have hbound : s.y < 12800 :=
    y_lt_12800_of_t_eq_21_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t21_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_finite_eq_of_rawSol s 42 (by omega))
```

Placement caveat: `BridgeInputs` is defined at `:3019`, after
`solOfRaw` (§3). `no_t20/21_of_rawSol` take `H : BridgeInputs`,
so they go after the structure (end of §1 / start of §2);
`repunit_finite_eq_of_rawSol` needs only `RawSol`, §3 fine.
Height theorems are in the first `GoormaghtighH2Spectral`
namespace block (ends `:2958`), dispatch in the second
(`:2979`) — same namespace name, names resolve unqualified.
`geom_sum_mul` exact name/form is the one unverified identifier
here: if it fails, fallback is induction identity
`(y-1) * repunit y n + 1 = y^n` copied from
`h2_free_kills.lean:33` (`sub_one_mul_repunit_add_one`,
namespace/def adapted) — do not import h2_free_kills for one
lemma (its import closure is heavier than the copy).

Note `no_t20_of_rawSol` needs `hsmall` only because height
consumes `Sol` with `2000 < y`; finite cert alone covers
`12 ≤ y`. In dispatch `hsmall` is in context. A standalone
t=20/21 closure for `y ≤ 2000` still routes through
closed_small assembly — do not claim these two lemmas alone
close t=20/21 for all y; dispatch composition does.

## 3. Exact field + dispatch patch

Field (`:3047-3052`), old:

```lean
  /-- Branch A finite curves: y ≡ 0 (mod 12), t ∈ {6,…,22}.
  OPEN — per-curve work (t=22 finite range first, t=6 Selmer,
  prime t ∈ {7,11,13,17,19}, composites via Eisenstein/
  cyclotomic cuts; composite t does NOT pull back to C_d). -/
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 22 →
    False
```

New:

```lean
  /-- Branch A finite curves: y ≡ 0 (mod 12), t ∈ {6,…,19}.
  OPEN — per-curve work (Selmer/Coleman; composite t does NOT
  pull back to C_d). t=20/21 discharged in dispatch
  (height constA=202/100 + finite certificate
  h2_t20_t21_finite.lean, both EXIT:0 2026-12-19);
  t=22 discharged in dispatch (finite y≤4096 + log split). -/
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
```

Dispatch Branch A branch (`:3197`), old:

```lean
  · exact H.curve_A s h0 (by omega) ht22
```

New (t22 lines = assembly patch §2 verbatim; if assembly patch
already applied, only the first three `by_cases` layers are
new and the t22 tail is already present — merge, don't dup):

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
      have h21 := t_le_21 H.hg
        (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) hlog
      omega
```

Context names at `:3197` verified: `hsmall : 2000 < s.y`
(pushed negation), `h4 : 4 ∣ s.y`, `h0 : s.y % 12 = 0`,
`ht22 : s.t ≤ 22`, and `6 ≤ s.t` recoverable by omega from
`ht5` negation in context. `no_t22_of_rawSol` /
`log_ge_of_gt_4096` are assembly patch §3 glue — if that patch
has not landed, this patch must land them too (same shapes);
t=20/21 wiring does not depend on them except sharing the
dispatch branch.

Header/comment updates same patch: §5 case-tree comment
(Branch A line: t≤19 field, 20/21 height+finite, 22 finite+log),
file header status (still conditional on remaining fields —
curve_A t∈{6..19}, curve_B, closed_small_t, etc.; do not claim
H2 closure), `branchA_t_le` doc if it mentions curve_A range
(it proves t≤22 only — unchanged, still true).

## 4. Axioms + check protocol (serialized, main agent)

Add after existing `#print axioms` block in second namespace
(scratch verification only; strip before any LTS submission —
`#` commands forbidden there):

```lean
#print axioms no_t20_of_rawSol
#print axioms no_t21_of_rawSol
#print axioms no_rawSol
```

Accept: only `propext`, `Classical.choice`, `Quot.sound`.
Finite cert `decide`/`fin_cases` must not introduce
`Lean.ofReduceBool` (no native_decide anywhere — generator
lint already scans; re-grep emitted file at apply time).

```bash
./h2_check.sh h2_spectral_bridge_full.lean \
  drafts/check_20261219_bridge_full_t2021_wiring.log
```

Accept EXIT:0. Expected cost: bridge ~90s + finite import
olean load (decide certificates already kernel-checked in
olean; import should not re-elaborate them — if check time
balloons past ~5 min, suspect olean rebuild/stale and check
§1 step, don't raise timeouts blindly). Pre-flight: `free -h`,
no other Lean/CAS running (serialized rule), finite olean
fresh per §1.

Failure triage pre-registered: `geom_sum_mul` name/form →
induction fallback (§2); `(solOfRaw …).y` not defeq in height
application → `show s.y < 1800000` / `simpa using …`;
`exact_mod_cast hZ` shape → cast repunit sum explicitly;
unknown `h2_t20_t21_finite` module → §1 olean step skipped.

## 5. Docs/bookkeeping (same turn as EXIT:0, not before)

- OBLIGATIONS row 19: `curve_A` OPEN t∈{6..19}; t=20/21/22
  slices DISCHARGED (height+finite / finite+log), citing check
  log + finite sha256. Sweep rows 174/175/179/180/181/182
  (drafts/obligations_sweep_rows.md) close on this check.
- STATUS/plan/README: t=20/21 Branch A closed in dispatch;
  C70 ECM + degree-41 bnfinit removed from critical path and
  queues (parked, not deleted — revival only if wiring check
  fails); worst Branch A curve is now t=18.
- Do-not-write until EXIT:0: "t=20/21 closed" unqualified
  (today: height+finite checked separately, wiring pending);
  "curve_A ≤19" as current state (today ≤22 in file).

## Friction footer

- Trouble: three interface forms for one curve (adapter `Sol`
  multiplied, `RawSol` multiplied, finite repunit) and two
  assembly patches (≤21 vs ≤19) written hours apart — merge
  point is the dispatch branch, easy to double-apply.
- Rule: wiring briefs state, per consumed theorem, its exact
  input form (structure + equation shape + bound strictness)
  and which prior patch it supersedes; field restatements
  always shrink to the smallest still-open range, never land
  an intermediate bound a same-day result already passed.
- Expected effect: one dispatch edit instead of two; no
  re-labelled proved slices; glue lemma written once for
  20/21/22 (t22 glue reuses `repunit_finite_eq_of_rawSol`
  shape with its own repunit def — check defeq there too).
