# Assembly wiring — readiness snapshot

Date: 2026-12-19 ~18:48 PST. FOCUS H2. No Lean/git/heavy CAS by
author; main agent applies + checks serially, smallest first.
Nothing committed until both walls finished (Jason 2026-12-19).
Credit: Gemini (Google) Neon High, theorem guidance.

Exact target (`lab/tree/R1.lean:33-36`):

```lean
def H2: Prop:=
  ∀ x y n: ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

## 0. Current bridge state (grep-verified this draft)

Sole `BridgeInputs` copy: `h2_spectral_bridge_full.lean:3019`,
dispatch `no_rawSol :3177`. Still pre-patch: `closed_small`
undischargable field `:3027`, `curve_A ≤ 22` `:3051`, dispatch
`exact H.curve_A s h0 (by omega) ht22` `:3197`. Neither
`drafts/assembly_wiring_patch.md` nor `drafts/t20_t21_wiring.md`
has been applied. Line numbers drift — re-grep before patching.

## 1. Ready to wire now (checked inputs, patch text exists)

| slice | inputs | patch |
|---|---|---|
| t=20/21 Branch A | height constA=202/100 EXIT:0 89s + finite cert EXIT:0 101s | `t20_t21_wiring.md` §1–3: finite olean pre-build, `repunit_finite_eq_of_rawSol`, `no_t20/21_of_rawSol`, restate `curve_A ≤ 19` (NOT ≤21 — proved slices must not be re-labelled) |
| t=22 Branch A | `h2_t22_y4096_ext.lean` EXIT:0 + log split | `assembly_wiring_patch.md` §2–3 glue `no_t22_of_rawSol`, `log_ge_of_gt_4096` |
| closed_small restatement | `h2_assembly_restatement.lean` EXIT:0, coverage 970/970 | delete `closed_small`, add `closed_small_assembly` + labelled `pronic_large_t` fields, dispatch via `t%2520=1 ⇒ t≥2521` |
| curve_B_small ≤21 | free by omega from ht22+ht6 | restate in same patch |

Recommended single landing order (merge the two patches, do not
apply both Branch A branches): (1) glue lemmas + imports
`h2_free_kills`, `h2_t22_y4096_ext`, `h2_t20_t21_finite`
(oleans first, sha256 of finite file in log header);
(2) field patch with `curve_A ≤ 19`; (3) dispatch patch
t≤19 field / 20 / 21 / 22; (4) axioms scratch check
(`propext/Classical.choice/Quot.sound` only, strip `#` before
any LTS submission); (5) STATUS/plan/README/OBLIGATIONS same
turn as EXIT:0, not before. Failure triage pre-registered in
`t20_t21_wiring.md` §4 (`geom_sum_mul` name → induction
fallback from `h2_free_kills.lean:33`; defeq `show`s budgeted).

Interim resting point = fields kept for `closed_small_assembly`
+ `pronic_large_t`. This avoids pulling the assembly import
closure (frontier/trackB oleans, ~7.8 GiB RAM) into the bridge
check before it is proven to fit.

## 2. Not ready — blockers, in dependency order

1. **Closed-small assembly Lean file does not exist yet**
   (`h2_closed_small_assembly.lean` absent; generator script
   coverage PASS only). Blockers: `hensel_split` module
   rename/fix, dependency oleans topo order, per-file `repunit`
   defeq, 323-case elaboration cost unknown. Until its own
   check EXIT:0, `closed_small_assembly` stays a field.
2. **Pronic bridge lemma unproved.** `pronic_large_t` discharge
   = m=1 bridge (solution → `pronicSeq = ±1`, ℓ relation is the
   content) + checked `h2_pronic_universal_non_wieferich`
   (all 19 bases, non-Wieferich p≤89). BHV route NOT wired:
   `BHVOddLehmerHyp` false as quantified (Q=0 counterexample);
   repaired form still needs the same bridge.
3. **curve_A t∈{6..19} field** — Selmer σ cond1=1 done
   t6 ker3, t8 ker3, t9 ker4, t10 ker2, t11 ker4 (GRH-labelled
   where applicable); t12/14/15/16/17/18 Selmer + all Coleman
   true-Ann assembly owed. P₀ gate corrected: α₀ unit or
   c_e Newton-polygon check, j₀ patterns insufficient
   (`drafts/user_thm1_p0_audit.md`). Field shrinks only as
   slices discharge in dispatch, smallest open range each time.
4. **curve_B / curve_B_small** — Selmer done C7 ker1
   unconditional, C13 ker2, C19 ker6 (GRH, certify EXIT:124
   both full and quotient at C13); Coleman Stage-1 rows pass
   t7/13/19, true-Ann owed. No field restatement until a slice
   actually discharges.
5. **Other fields** (`hg` assumed in bridge, `closed_mod4`,
   `closed_small_t`, `prime_factor`,
   `exists_prime_two_mod_three`): discharges are separate
   patches; `y%4=2` kill exists checked, wiring owed.

## 3. Definition-ownership decisions to record at wiring

- `pronic19`: ONE canonical definition. Prefer bridge imports
  assembly namespace and reuses its list once assembly checks;
  interim bridge-local copy must be verbatim (defeq `show`
  budgeted). Three copies exist today (restatement,
  assembly-generated, closed52 literals).
- `repunit`: per-file Finset.range sums, expected defeq across
  H2Free/T22Ext/finite/assembly; qualify every name in glue,
  never import a heavy file for one lemma (copy induction
  identity instead).
- Import only needed Mathlib modules; finite cert's ZMod
  dependency is its own, acceptable.

## 4. Do-not-write list (until the named check EXIT:0)

- "t=20/21 closed" unqualified (today: height+finite checked
  separately, wiring pending; dispatch composition closes).
- "`curve_A ≤ 19`" as current state (today ≤22 in file).
- "closed modulo BHV" anywhere (correct: modulo
  `pronic_large_t`, bridge owed, sequence kill unconditional).
- Any H2-closure or % claim in STATUS from wiring alone —
  wiring removes re-labelled slices, it does not discharge
  curve fields.

## Friction footer

- Trouble: two assembly patches written hours apart
  (`curve_A ≤21` vs `≤19`) plus three `pronic19` copies and
  three equation forms (adapter Sol / RawSol multiplied /
  finite repunit) — merge point is one dispatch branch, easy
  to double-apply or re-label proved slices.
- Rule: wiring briefs state per consumed theorem its exact
  input form, which prior patch it supersedes, the canonical
  definition owner for every shared list/structure, and the
  interim resting point (fields-kept vs fully discharged)
  before patch design; field restatements always shrink to
  the smallest still-open range.
- Expected effect: one dispatch edit instead of two, no
  proved slice re-labelled as hypothesis, assembly closure
  pulled into bridge only after its standalone check passes.
