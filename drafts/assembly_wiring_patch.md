# Assembly wiring patch — restatement + closed_small + t22 + pronic → bridge

Date: 2026-12-19. Focus H2, 1/10. No Lean run, no git, no heavy CAS
(light Python coverage script only). Target file (sole copy of
`BridgeInputs`, grep-verified): `h2_spectral_bridge_full.lean`,
structure at :2843, dispatch `no_rawSol` at :3001. Adapter copies
(`h2_spectral_adapter{,_v2}.lean`) have no `BridgeInputs` — do not
patch them for this; only bridge_full.

Credit: Gemini (Google) Neon High, theorem guidance (all pieces).

## 0. Inputs and their checked status

| piece | artifact | status |
|---|---|---|
| Restatement shapes/composition | `h2_assembly_restatement.lean` (`RestatedInputs`, `closed_small_restated`, `curve_A_dispatch`, `curve_B_small_t_le_21`) | CHECKED EXIT:0 2026-12-19 (`drafts/check_20261219_assembly_restatement.log`); uninstantiated, own `RawSol`/`pronic19` copies to delete at wiring |
| Assembly theorem | `drafts/closed_small_assembly_script.py --lean` → `h2_closed_small_assembly.lean`, `GoormaghtighH2ClosedSmallAssembly.closed_small_assembly` | coverage PASS 970/970, 323 literal cases; Lean UNCHECKED; blockers: `hensel_split` module missing, dep oleans, per-file `repunit` defeq `show`s, 323-case cost |
| t22 extension | `h2_t22_y4096_ext.lean:112` `GoormaghtighH2T22Ext.no_t22_branchA_y4096` | CHECKED EXIT:0 2026-12-19; standalone, rename-back owed |
| Pronic kill (sequence) | `h2_pronic_universal.lean:391` `h2_pronic_universal_non_wieferich`, QuadElt form :474 | checked (repo); **no consumer**; bridge solution→`pronicSeq/QuadElt = ±1` missing (`drafts/bhv_pronic_audit.md` §4.1, §4.4) |
| BHV hypothesis | `h2_pronic_complete_bhv.lean:208` `BHVOddLehmerHyp` | **FALSE as quantified** (Q=0 counterexample, audit §0.1). Never wire as a bridge field in current form |

## 1. Exact `BridgeInputs` field patch (`h2_spectral_bridge_full.lean:2843`)

DELETE:
```lean
  closed_small : ∀ s : RawSol, s.y ≤ 2000 → False          -- :2851, undischargable as stated
```

ADD (verbatim shapes from `h2_assembly_restatement.lean:44-51`;
`pronic19` = bridge-local copy of the list at restatement :35-37,
or import assembly namespace and use its `pronic19` — pick ONE
definition, §3):
```lean
  /-- Assembly (h2_closed_small_assembly.lean): small base forces
  pronic survivor. Conclusion NOT False. Delete field once
  assembly import checks; supply theorem at use site. -/
  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
  /-- LABELLED: pronic base, t ≥ 2521 impossible. Discharge route:
  m=1 pronic bridge + h2_pronic_universal_non_wieferich (all 19
  bases, §4) — unconditional once bridge lands. NOT BHV:
  BHVOddLehmerHyp is false as quantified (Q ≠ 0 missing).
  OBLIGATIONS row required; never absorb silently. -/
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
```

RESTATE:
```lean
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 21 →  -- was ≤ 22 (:2875)
    False
  curve_B_small : ∀ s : RawSol, s.y % 12 = 8 →
    Real.log s.y < 82 / 10 → 7 ≤ s.t → s.t ≤ 21 →            -- was ≤ 22 (:2886-2890), free via ht6
    s.t % 6 = 1 → False
```

DO NOT ADD as fields (proved inline in dispatch, §2):
`t22_branchA`, `tail21_of_large` from `RestatedInputs` — both are
discharged at wiring (checked t22 theorem + `t_le_21` log split).
Keeping them as fields would re-label proved facts.

UNCHANGED fields: `hg`, `closed_mod4`, `closed_small_t`,
`prime_factor`, `exists_prime_two_mod_three`, `curve_B`.
(Their discharges are separate patches: audit §6 steps 1–3.)

## 2. Exact dispatch patch (`no_rawSol`, :3001-3030)

Replace small-base branch (:3003-3004):
```lean
  by_cases hsmall : s.y ≤ 2000
  · -- was: exact H.closed_small s hsmall
    obtain ⟨hmod, hpronic⟩ := H.closed_small_assembly s hsmall
    have ht3 := s.ht
    exact H.pronic_large_t s hpronic (by omega)   -- t%2520=1, t≥3 ⇒ t≥2521
```
(`closed_small_restated` shape, restatement :69-73, checked.
Bounded variant `closed_small_of_t_le` needs no pronic field —
keep as corollary if assembly import lands first.)

Replace Branch A branch (:3021 `exact H.curve_A s h0 (by omega) ht22`):
```lean
  · by_cases ht21 : s.t ≤ 21
    · exact H.curve_A s h0 (by omega) ht21
    have ht_eq : s.t = 22 := by omega
    by_cases hy4096 : s.y ≤ 4096
    · exact no_t22_of_rawSol s hsmall hy4096 h0 ht_eq      -- §3 glue
    · -- y > 4096 ⇒ log y > 12·log 2 > 8.2 ⇒ t ≤ 21, contra ht_eq
      have hlog : 82 / 10 ≤ Real.log s.y := log_ge_of_gt_4096 s (Nat.lt_of_not_ge hy4096)
      have h21 := t_le_21 H.hg (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) hlog
      omega
```
(`curve_A_dispatch` shape, restatement :83-94, checked, with
`t22_branchA`/`tail21_of_large` fields replaced by §3 lemmas.
Note `hsmall : 2000 < s.y` here is the pushed-negation form.)

Branch B small call (:3030): pass `h21`-form bound instead of
`ht22`: `H.curve_B_small s h8 hlog (by omega) (by omega) (ht6 h8)`
— `t ≤ 21` from `ht22` + `ht6 h8 : s.t % 6 = 1` by omega
(`curve_B_small_t_le_21`, restatement :98-100).

Header/comment updates owed same patch: §5 case-tree comment
:2989-2999 (small-base and Branch A lines), `curve_A` doc
`t ∈ {6,…,21}`, `curve_B_small` doc `7 ≤ t ≤ 21`, file header
status (bridge still conditional on remaining fields — do not
claim closure).

## 3. Glue lemmas to add to bridge (before `BridgeInputs` or §5)

All shapes exact; proofs are main-agent serial-check work.

```lean
/-- Multiplied form → repunit form. Via
GoormaghtighH2Free.sub_one_mul_repunit_add_one (h2_free_kills.lean:33):
(y-1)*R_{2t}(y)+1 = y^(2t) and s.heq give
(y-1)*(x^2+x+1) = (y-1)*R_{2t}(y); cancel y-1 > 0. -/
theorem repunit_eq_of_rawSol (s : RawSol) :
    s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t)

/-- t22 in RawSol form. repunit_eq_of_rawSol at t=22 (2*22=44),
then GoormaghtighH2T22Ext.no_t22_branchA_y4096
(h2_t22_y4096_ext.lean:112). repunit defs: T22Ext.repunit vs
H2Free.repunit both Finset.range sums — defeq, `show` if exact fails. -/
theorem no_t22_of_rawSol (s : RawSol) (hy1 : 2000 < s.y)
    (hy2 : s.y ≤ 4096) (h12 : s.y % 12 = 0) (ht : s.t = 22) : False

/-- log split. y > 4096 = 2^12 ⇒ log y > 12 log 2 > 12·0.6931
> 8.2. Pattern log_y_of_sol :504-521 (Real.log_pow,
Real.log_two_gt_d9, Real.log_le_log, exact_mod_cast). -/
theorem log_ge_of_gt_4096 (s : RawSol) (hy : 4096 < s.y) :
    82 / 10 ≤ Real.log s.y
```

Assembly discharge of `closed_small_assembly` field (delete field,
supply at use site) once `h2_closed_small_assembly.lean` checks:
```lean
  fun s hsmall => GoormaghtighH2ClosedSmallAssembly.closed_small_assembly
    s.hy hsmall s.ht (repunit_eq_of_rawSol s)
```
Assembly theorem signature (generated): `{x y t} (hy2 : 2 ≤ y)
(hy2000 : y ≤ 2000) (ht : 3 ≤ t) (h : x^2+x+1 =
GoormaghtighH2Free.repunit y (2*t)) : t % 2520 = 1 ∧ y ∈ pronic19`
— matches field exactly modulo `pronic19` definition identity.
DECISION (pick at wiring, record in STATUS): bridge imports
assembly namespace and reuses its `pronic19`, OR bridge keeps own
`pronic19` and assembly conclusion needs list-equality `show`
(lists verbatim equal, defeq). Prefer import-reuse: one definition.

Imports to add to bridge (minimal-imports rule; bridge already has
IntervalCases/NormNum/Linarith/ExponentialBounds at :1-11):
`import h2_free_kills`, `import h2_t22_y4096_ext` (later folded
into `h2_t22_finite.lean` per extension header — then import that
and rename `no_t22_branchA_y4096` back), `import
h2_closed_small_assembly` (only when deleting the field).
Import-closure risk: assembly imports frontier/trackB/engine —
bridge check then pulls that closure (hensel_split fix is a
prerequisite, audit §6 step 0). Interim wiring (fields kept,
t22+glue only) avoids the heavy closure: recommended order §5.

Delete after wiring: `h2_assembly_restatement.lean` copies of
`RawSol`/`pronic19`/`RestatedInputs` (file retired or reduced to
the two corollaries in bridge namespace); standalone
`h2_t22_y4096_ext.lean` after fold into `h2_t22_finite.lean`.

## 4. Pronic field discharge (exact target)

`pronic_large_t` is the ONLY new labelled field. Two-stage:

Stage 1 (now): field as §1, OBLIGATIONS row: "pronic_large_t —
discharge = m=1 bridge + non-Wieferich kill; NOT BHV (hypothesis
false as quantified, Q≠0 repair owed separately if ever used)".
Correct plan/README "closed modulo BHV" → "closed modulo
pronic_large_t (bridge owed; sequence kill unconditional)".

Stage 2 (discharge, delete field): need bridge lemma (design:
parallel `drafts/pronic_bridge_design.md`):
```lean
theorem pronic_bridge (s : RawSol) (hpronic : s.y ∈ pronic19)
    (ht : 2521 ≤ s.t) :
    ∃ k p ℓ : ℕ, s.y = k * (k + 1) ∧ 2 ≤ k ∧ p.Prime ∧
      p ∣ 2 * k + 1 ∧ ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1 ∧ 1 ≤ ℓ ∧
      (pronicSeq (s.y : ℤ) ((2 * k + 1 : ℤ) ^ 2 * ((s.y : ℤ) - 1)) ℓ = 1 ∨
       pronicSeq (s.y : ℤ) ((2 * k + 1 : ℤ) ^ 2 * ((s.y : ℤ) - 1)) ℓ = -1)
```
then `h2_pronic_universal_non_wieferich hk hp hp_dvd hnw hℓ`
contradicts the ±1. Per-base data (k, smallest prime factor of
2k+1, all ≤ 89, none Wieferich — audit §3 table, Python-verified):
72:(8,17) 132:(11,23) 156:(12,5) 240:(15,31) 272:(16,3)
380:(19,13) 420:(20,41) 552:(23,47) 600:(24,7) 756:(27,5)
812:(28,3) 992:(31,3) 1056:(32,5) 1260:(35,71) 1332:(36,73)
1560:(39,3) 1640:(40,3) 1892:(43,3) 1980:(44,89).
(Re-verified this draft in Python: k(k+1)=y, p | 2k+1,
2^(p-1) ≢ 1 mod p², all 19.)
In Lean: 19-case `fin_cases`/`rcases` on `hpronic`, each
`⟨k, p, ℓ, by norm_num, by norm_num, by norm_num, by decide,
by decide, hℓ, hseq⟩` — prime/Wieferich facts are `decide`/
`norm_num` at these sizes. ℓ and ±1 come from bridge lemma only;
do not invent ℓ = (t-1)/2 or similar without bridge proof
(t % 2520 = 1 ⇒ t odd is available from assembly, but the
sequence-index relation is exactly the owed bridge content).

BHV route explicitly NOT wired: even repaired (`Q ≠ 0`),
`h2_pronic_complete_all_k` needs the same bridge and adds a
published-hypothesis dependency the non-Wieferich route avoids
for all 19 bases. Keep BHV only as fallback for pronic y > 2000
if finite curves ever assume non-pronic (audit §4.2).

## 5. Wiring order (main agent, serial Lean checks, smallest first)

1. Glue only: `repunit_eq_of_rawSol` + `log_ge_of_gt_4096` +
   imports `h2_free_kills`, `h2_t22_y4096_ext`; check bridge.
   (Dep oleans first; `h2_check.sh` needs `-o` variant for deps,
   audit §6 caveat.)
2. Field patch §1 + dispatch §2 (assembly/pronic as fields);
   check bridge. Update OBLIGATIONS rows 14 (closed_small →
   assembly + pronic_large_t rows), 19 (curve_A t≤21, t22 slice
   discharged), 24 (BHV false-as-stated / not wired), STATUS,
   plan/README wording. Per-field rows rule.
3. Assembly file: hensel_split fix → dep oleans topo → generate
   `--lean` → check assembly alone → bridge import + delete
   `closed_small_assembly` field; check bridge.
4. Pronic bridge lemma → discharge `pronic_large_t`, delete field;
   check. Axioms scratch check for `no_rawSol` (standard only;
   no `#` commands in bridge).
5. Fold t22 ext into `h2_t22_finite.lean`, retire restatement +
   standalone ext files, final bridge check.

Each step: STATUS/plan/README/OBLIGATIONS same turn; nothing
committed until both walls finished (Jason 2026-12-19).

## 6. Risks / open guesses

- `repunit` defeq across H2Free/T22Ext/assembly namespaces:
  all `∑ i ∈ Finset.range n, y^i`, expected defeq; `show`
  conversions budgeted, not verified (no Lean run here).
- Bridge import closure after step 3 (frontier/trackB oleans,
  RAM ~7.8 GiB): check cost unknown; interim field form (step 2)
  is the safe resting point.
- Assembly 323-case elaboration cost unknown until its check.
- `pronic_bridge` statement above is a target shape, not proved;
  ℓ relation is the mathematical content (parallel design draft).
- Line numbers bridge :2843-3030 as read 2026-12-19; re-grep
  before patching (file drifts with C19/adapter insertions).

## Friction footer
- Slowed: three `pronic19`/`pronicBases` definitions (restatement,
  assembly-generated, closed52 literal list) with no declared
  canonical one; BHV audit landing mid-swarm changed pronic field
  rationale from "BHV-labelled" to "bridge + unconditional kill".
- Guessed: repunit defeq across namespaces; bridge check cost
  with assembly closure; pronic_bridge ℓ shape.
- Rule candidate: wiring briefs name the canonical definition
  owner for every shared list/structure and the interim resting
  point (fields-kept vs fully discharged) before patch design.
