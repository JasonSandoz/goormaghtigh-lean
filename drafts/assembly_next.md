# Assembly — next step (single landing, main-agent serial)

Date: 2026-12-19 ~21:50 PST. H2 slice 6/10. No Lean/git/heavy CAS
by author; main agent applies + checks serially, smallest first.
Supersedes the "ready/blockers" split in
`drafts/assembly_wiring_ready.md` (18:48) where Selmer/certify
state has moved; wiring patch content there and in
`drafts/t20_t21_wiring.md` / `drafts/assembly_wiring_patch.md`
is unchanged. Nothing committed until both walls finished
(Jason 2026-12-19). Credit: Gemini (Google) Neon High.

Exact target (`lab/tree/R1.lean:33-36`):

```lean
def H2: Prop:=
  ∀ x y n: ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

## 0. State re-verified this draft (grep, not memory)

- Sole `BridgeInputs`: `h2_spectral_bridge_full.lean:3019`;
  still pre-patch — `closed_small :3027` (undischargable as
  stated), `curve_A … s.t ≤ 22 :3051`, dispatch
  `exact H.curve_A s h0 (by omega) ht22 :3197`,
  `no_rawSol :3177`. Neither wiring patch applied.
- `h2_closed_small_assembly.lean` and
  `h2_coleman_gate_bridge.lean` still absent;
  `h2_assembly_restatement.lean`, `h2_t20_t21_finite.lean`
  present (checked EXIT:0 earlier, per status sheets).
- Math data since 18:48: **all Selmer done** — Branch B
  C7 ker1 / C13 ker2 / C19 ker6; Branch A t6=3, t8=3, t9=4,
  t10=2, t11=4, t12=7, t14=6, t15=5, t16=3, t17=5, t18=11,
  all σ full rank cond1=1, all under threshold t−3.
  **t6 and t8 now unconditional** (bnfcertify=1); C7 already
  was. t9–t12 full certify EXIT:124 @900s, t9 quotient
  launched, no RESULT at sheet time (`drafts/status_2150.md`).
  Iso rows C19/t16/t17 not critical-path (kerDimUpper 7/5/7
  vs thresholds 16/13/14).

## 1. THE next step — one landing, in this order

Do not split across swarms; each numbered item is one
serialized main-agent check, stop on first non-EXIT:0.

1. **Pre-build oleans** for glue inputs only:
   `h2_free_kills`, `h2_t22_y4096_ext`, `h2_t20_t21_finite`
   (sha256 of finite file recorded in log header). Quiesce
   swarm/heavy CAS first (~7.8 GiB RAM).
2. **Glue lemmas** (input forms pinned, per friction rule):
   `repunit_finite_eq_of_rawSol` (RawSol multiplied form →
   finite-cert repunit form), `no_t20_of_rawSol`,
   `no_t21_of_rawSol` (height constA=202/100 + finite cert),
   `no_t22_of_rawSol` + `log_ge_of_gt_4096`
   (`h2_t22_y4096_ext` EXIT:0 + log split).
   Pre-registered fallback: `geom_sum_mul` name failure →
   induction identity copied from `h2_free_kills.lean:33`;
   never import a heavy file for one lemma.
3. **Field patch** in `BridgeInputs`:
   - delete `closed_small`; add `closed_small_assembly` +
     labelled `pronic_large_t` (fields kept — interim resting
     point, §2);
   - restate `curve_A` to `6 ≤ s.t → s.t ≤ 19` — **not ≤21**:
     t=20/21 are proved slices and must leave the hypothesis;
   - restate `curve_B_small ≤ 21` (free by omega).
   Canonical `pronic19`: bridge-local verbatim copy until
   assembly file checks, then bridge imports assembly
   namespace; defeq `show`s budgeted, names qualified.
4. **Dispatch patch** in `no_rawSol`: Branch A t≤19 → field,
   t=20/21 → glue, t=22 → glue+log split; y≤2000 →
   `closed_small_assembly` + `pronic_large_t` via
   `t%2520=1 ⇒ t≥2521`. This replaces the single
   `H.curve_A … ht22` line — one dispatch edit, not two.
5. **Axioms scratch check**: `propext / Classical.choice /
   Quot.sound` only; `#`-commands live in scratch only,
   never in submission copies.
6. **Docs same turn as EXIT:0, not before**: STATUS / plan /
   README / OBLIGATIONS record curve_A ≤19, t20/21/22
   dispatched, closed_small restated. No % bump from wiring
   alone — it removes re-labelled slices, discharges no
   curve field.

Acceptance: bridge check EXIT:0 with fields exactly
{`hg`, `closed_small_assembly`, `pronic_large_t`,
`closed_mod4`, `closed_small_t`, `curve_A ≤19`, `curve_B`,
`curve_B_small ≤21`, `prime_factor`,
`exists_prime_two_mod_three`} (re-grep actual list at patch
time; line numbers above will drift).

## 2. Interim resting point — what stays a field, and why

- `closed_small_assembly`: assembly Lean file absent;
  blockers hensel_split rename/fix, dependency olean topo
  order, per-file `repunit` defeq, 323-case elaboration
  cost unknown. Coverage 970/970 is script-verified only.
  Pull its import closure into the bridge only after its
  standalone check EXIT:0.
- `pronic_large_t`: m=1 bridge lemma unproved (solution →
  `pronicSeq = ±1` is the content) + checked unconditional
  non-Wieferich sequence kill. BHV **not** wired:
  `BHVOddLehmerHyp` false as quantified (Q=0); Q≠0 repair
  still needs the same bridge. Never "closed modulo BHV".
- `curve_A t∈{6..19}`: Selmer data complete (above), but
  discharge needs Coleman true-Ann assembly per t — Stoll
  cond2 halving is critical path (C7 cond2 vacuous,
  im σ = π₂(Γ); C13 first real gate), P₀ gate = α₀-unit /
  c_e Newton polygon, j₀ patterns insufficient. Field
  shrinks only as slices actually discharge in dispatch,
  smallest still-open range each time; GRH labels travel
  with each t (unconditional only t6/t8 on Branch A).
- `curve_B / curve_B_small`: Selmer done, Coleman Stage-1
  rows pass t7/13/19 (necessary-not-sufficient), true-Ann
  + GRH (C13 certify EXIT:124 full and quotient) owed.
  No restatement until a slice discharges.
- Small-t {3,4,5} stays inside `closed_small_t` field;
  `y%4=2` kill checked, wiring is a separate small patch
  after this landing, not bundled into it.

## 3. Do-not-write list (until named check EXIT:0)

- "t=20/21 closed" unqualified before step 4 lands (today:
  height+finite checked separately, composition pending).
- "`curve_A ≤ 19`" as current state (today ≤22 in file).
- "Selmer done ⇒ curve_A/B discharged" — data ≠ assembly;
  cond2/true-Ann and GRH provenance are part of the field.
- Any H2-closure claim, commit, push, or LTS submission
  from this landing; R3 leaves H1–H4 unchanged.

## Friction footer

- Trouble: assembly state is described in ≥4 sheets
  (`assembly_wiring_ready`, `assembly_wiring_patch`,
  `t20_t21_wiring`, `lts_assembly_bridge`) written at
  different Selmer states; the 18:48 sheet already lists
  t12–t18 Selmer as owed, now stale, while its patch text
  is still the live one — a reader can re-staff finished
  Selmer or double-apply the dispatch edit.
- Rule: every assembly sheet opens with a dated
  supersedes-line naming which prior sheets' *state* it
  replaces and which *patch text* remains live, plus a
  grep-verified §0 (file:line of fields/dispatch, absent
  files named) — state claims never copied from memory.
- Expected effect: one live state + one live patch at any
  time; swarm briefs stop re-deriving finished data.
