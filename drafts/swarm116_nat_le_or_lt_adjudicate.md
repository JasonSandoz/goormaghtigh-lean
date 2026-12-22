# swarm116 — adjudication: `Nat.le_or_lt` core or not (Lean v4.34.1 pin)

Light read-only audit 2026-12-21; this note is the only write.
No edits/git/Lean/GHA/CAS run. H2 OPEN, closes=0.

## Verdict

**`drafts/swarm116_rcases_fix_spec.md` §0 is correct;
`drafts/swarm116_zero_import_grep.md` §1 is wrong on this lemma.**
`Nat.le_or_lt` is **not** Lean core at the v4.34.1 pin. Line 313 of
`drafts/ColemanTrueAnnihilator.lean` (428 lines, 18273 bytes, sha256
`bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`,
recomputed this slot; 0 `import` lines) carries **two** non-core
names, not one:

```lean
313:  rcases Nat.le_or_lt m (tailHorizon p V) with h | h
```

the `rcases` tactic **and** the lemma `Nat.le_or_lt`. A fix that
only swaps `rcases` → core `cases` while keeping `Nat.le_or_lt`
(prep §2(a), as the rcases spec warns) would still fail zero-import.
The rcases spec's replacement via core `Nat.lt_or_ge` stands.

## Evidence (pinned toolchain sources, read this slot)

Toolchain: `~/.elan/toolchains/leanprover--lean4---v4.34.1/`
(core sources under `src/lean/Init/`).

1. **No `Nat.le_or_lt` anywhere in core sources.**
   `grep -rn "Nat\.le_or_lt" <toolchain>/src/` → no hits
   (grep exit 1). A declaration-pattern grep
   `(theorem|lemma|def|abbrev|alias) …le_or_lt` over all of
   `<toolchain>/src/` returns exactly 11 declarations, none in
   namespace `Nat`:
   - `Init/Data/UInt/Lemmas.lean:3526–3530` —
     `UInt8/UInt16/UInt32/UInt64/USize.le_or_lt`
   - `Init/Data/SInt/Lemmas.lean:3364–3368` —
     `Int8/Int16/Int32/Int64/ISize.le_or_lt`
   - `Init/Data/Fin/Lemmas.lean:204` — `Fin.le_or_lt`
     (`namespace Fin` at :22; statement over `Fin n`, not `Nat`)

   All are `protected theorem … (a b : T) : a ≤ b ∨ b < a` for
   fixed-width/`Fin` types. There is no generic core `le_or_lt`
   either: the only unqualified `theorem le_or_lt` in `Init/` is
   the `Fin` one above.

2. **The core `Nat` dichotomy is `Nat.lt_or_ge`, as the rcases
   spec cites.** `Init/Prelude.lean:2004`:
   `protected theorem Nat.lt_or_ge (n m : Nat) : Or (LT.lt n m) (GE.ge n m)`.
   Core's own `cases Nat.lt_or_ge x y with` precedent:
   `Init/Data/Nat/Basic.lean:1107`. So the spec's swapped-argument
   replacement (`Nat.lt_or_ge (tailHorizon p V) m`, inl=tail,
   inr=checked, boundary `m = tailHorizon p V` → checked) uses
   only verified core names.

3. **The other two lemma names in the zero-import grep §1 are
   genuinely core** — that part of its claim survives:
   - `Nat.mul_le_mul_left` (:258 use) —
     `Init/Data/Nat/Basic.lean:751`, inside `namespace Nat`:
     `theorem mul_le_mul_left {n m : Nat} (k : Nat) (h : n ≤ m) : k * n ≤ k * m`
   - `Nat.mul_comm` (:259 use) —
     `Init/Data/Nat/Basic.lean:215`, inside `namespace Nat`:
     `protected theorem mul_comm : ∀ (n m : Nat), n * m = m * n`

   So zero-import §1 is right on 2 of 3 lemma names and on
   `rcases` :313 being the sole Mathlib tactic; only the blanket
   "all Lean-core `Nat.*`, no Mathlib lemma" sentence is false.
   Its RESULT line (tactic/instance-risk fields) is unaffected,
   since it never encoded lemma provenance. Its instance-risk
   warning (`LE`/`OfNat`/`HSub` at :63 before :313) is untouched
   by this adjudication and still stands as a prediction.

## Scope / what is not claimed

- Whether Batteries/Mathlib supplies `Nat.le_or_lt` (and with what
  signature) is **unverified locally**: this clone has no
  `.lake/packages`, and no Lean run was made this slot. The
  verdict is only "not core at v4.34.1", which is all the
  zero-import question needs. Do not quote a Mathlib signature
  for it from either sheet.
- Absence-of-declaration is by exhaustive grep of the pinned
  toolchain `src/` tree, not by elaboration; a `#check
  @Nat.le_or_lt` in a zero-import scratch file at the pin would
  be the machine form of the same fact if main wants it banked
  (expected: unknown identifier). Not run here per brief.
- No file was edited: neither sheet is corrected in place by
  this note. Main, when folding: strike/annotate the
  "all Lean-core" sentence in `swarm116_zero_import_grep.md` §1,
  keep `swarm116_rcases_fix_spec.md` §0–§1 as the operative fix,
  and do not dispatch any variant retaining `Nat.le_or_lt`
  under zero imports.

RESULT swarm116_nat_le_or_lt_adjudicate verdict=rcases_fix_spec_correct_zero_import_grep_wrong_on_lemma Nat.le_or_lt_core_at_v4.34.1=0 evidence=grep_Nat.le_or_lt_toolchain_src_0_hits le_or_lt_decls_in_core=11_UInt5_SInt5_Fin1_none_Nat core_dichotomy=Nat.lt_or_ge_Init_Prelude_2004 mul_le_mul_left_core=Init_Data_Nat_Basic_751 mul_comm_core=Init_Data_Nat_Basic_215 target=drafts/ColemanTrueAnnihilator.lean:313 noncore_names_at_313=2_rcases_plus_Nat.le_or_lt mathlib_supply_unverified=1_no_lake_packages closes=0 lean_run=0 EXIT:0

## Friction footer

- Trouble: the zero-import grep classified lemma provenance by
  namespace shape (`Nat.*` ⇒ core) instead of by declaration
  lookup, and the one name it got wrong is exactly the one a
  follow-up fix was about to retain — namespace is not provenance,
  since Mathlib/Batteries also declare into `Nat`. Rule: every
  dotted name quoted as "core" in a zero-import audit carries a
  core file:line citation from the pinned toolchain sources, or
  is flagged unverified; measure = audit sheet has one citation
  per name claimed core (here that would have caught
  `Nat.le_or_lt` immediately, as the other two cite cleanly).
- Trouble: two swarm sheets asserted opposite facts about the
  same name with no cross-reference, so a reader dispatching
  from the wrong sheet buys an EXIT:1. Rule: when a sheet
  contradicts an earlier sheet on a checkable fact, it names
  the earlier sheet+section it overrides (rcases spec §0 did
  this for prep §2(a) but not for the zero-import grep);
  measure = contradiction is discoverable from either sheet.
- Guessed: nothing load-bearing. Measured/read this slot:
  target :313, imports, bytes/sha; toolchain `src/` greps for
  `Nat.le_or_lt` (0 hits) and `le_or_lt` declarations (11,
  listed); `Init/Prelude.lean:2004`, `Init/Data/Nat/Basic.lean:215,751,1107`,
  `Init/Data/Fin/Lemmas.lean:22,204`; absence of `.lake/packages`.
  Not verified: elaboration behaviour, Mathlib/Batteries supply
  or signature of `Nat.le_or_lt`, instance-risk prediction.
