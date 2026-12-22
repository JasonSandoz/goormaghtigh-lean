# swarm123 PoitouLinkage spelling audit

Scope: `drafts/PoitouLinkage.lean` only, against swarm122
checklist risk 2. Method: grep Mathlib-name usage across repo
`*.lean` (no `.lake`/Mathlib checkout on this host, so no
source-of-truth grep possible). No Lean/GHA/git run.
Labels unchanged: delta_paid=0 poitou_owed=1 grh=1.

## Verdict per flagged name

| Name | Repo evidence (excl. PoitouLinkage) | Verdict |
|---|---|---|
| `NumberField.nrRealPlaces` + `Mathlib.NumberTheory.NumberField.Embeddings` import | 0 uses; import occurs only in this file. `NumberField` class itself used in frozen PoitouBDDFCert (imports NumberField.Basic, which Embeddings pulls transitively) | KEEP, unverified-in-repo. Spelling is the standard Mathlib one; main check is the arbiter. Fallback if unknown: `NumberField.Embeddings.nrRealPlaces` — do not pre-emptively change |
| `Module.finrank` + `Mathlib.LinearAlgebra.Dimension.Finrank` | Used in theory_b1_selmer, lts_c7_calibration, h2_selmer_kernel_cert; import in 3 files | OK, banked spelling |
| `Ideal.span`, `𝔭.IsPrime`, `Mathlib.RingTheory.Ideal.Basic` | Import in 3 files; span/IsPrime 0 other uses | KEEP. `Ideal.IsPrime` is a class, dot notation `𝔭.IsPrime` is correct form; both defined in Ideal/Defs, re-exported via Basic |
| `Real.sinh`, `Real.cosh`, Trigonometric.Basic import | 0 uses anywhere | KEEP, unverified-in-repo; standard Mathlib names, defined in that file |
| `Real.log`, Log.Basic import | Real.log used h2_spectral_adapter; import only here | OK |
| `add_add_add_comm`, `neg_add` | 0 uses (only neg_add_cancel) | KEEP; standard Algebra.Group.Basic names, pulled via Subgroup.Basic. `add_add_add_comm : a+b+(c+d) = a+c+(b+d)` matches goal shape |
| `AddSubgroup` + Subgroup.Basic import, fields carrier/add_mem'/zero_mem'/neg_mem' | 0 uses | KEEP; additive mirror of Subgroup (extends AddSubmonoid, flattened fields), AddCommGroup supplies AddGroup. Import only in this file |
| twoTorsion proofs | — | HARDENED (below) |

## Other names checked

- Cert-side (frozen PoitouBDDFCert, read directly): all match —
  BDDFWitness fields p/m/kind/mult, WitnessKind.principal/
  sPaired, BDDFCertData n/r1/d/B/M/g/logTerms/witnesses
  (List, so `w ∈ cert.witnesses` is List.mem), stepH,
  logDKUpper, fStepRat, logNatLower/Upper, poleTerm,
  certWeightLower, poitouCeilingUpper, checkBDDFMargin,
  checkBDDFMargin_spec. `open PoitouBDDF` covers them.
- `Nat.lt_of_not_ge`: used in frozen cert line 623 and
  h2_assembly_restatement — banked spelling, OK.
- `Nat.Prime`, `Finset.card`, `insert … Sfin`, `Disjoint`
  on Finset, `exact_mod_cast`, `by_contra`, `le_trans`:
  Nat.Prime/exact_mod_cast/by_contra/le_trans banked in repo;
  Finset.card/insert/Disjoint not separately grepped to a
  banked use but are core names, transitively imported via
  cert's Finset imports. Low risk, noted not changed.

## Fixes applied (this file only, 2)

1. twoTorsion: `rw […, ha, hb, …]` relied on membership
   `ha : a ∈ {x | x + x = 0}` elaborating as an equation for
   rw. Added explicit `have ha' : a + a = 0 := ha` (and hb',
   and in neg_mem') and rewrote with those. Defeq, no
   statement change.
2. fDom: `(max 0 (min (fStepRat …) (fStepRat …)) : ℝ)`
   left max/min's type to expected-type propagation with
   ℚ arguments (coercions inserted per-argument at best).
   Now `((max 0 (min … …) : ℚ) : ℝ)` — explicit ℚ max/min,
   single cast. Same value (cast commutes with max/min).

No other spelling looked wrong enough to change blind;
changing nrRealPlaces/sinh/AddSubgroup on speculation would
trade a probably-right name for a guess.

## Residual risk for main check (unchanged from swarm122)

1. `import drafts.PoitouBDDFCert` needs pre-built olean on
   LEAN_PATH in same slot (swarm122 risk 1).
2. Unverified-in-repo names above (nrRealPlaces, sinh/cosh,
   AddSubgroup fields, Ideal.span/IsPrime) — first check
   either banks them or returns a short fix-forward list.
3. True placeholder fields r2/f3/f4/m2pin (swarm122 risk 3)
   untouched by this audit.

RESULT swarm123_poitou_spelling audited=PoitouLinkage.lean flagged=7 banked_ok=finrank,Real.log,Nat.lt_of_not_ge,cert_names keep_unverified=nrRealPlaces,sinh,cosh,AddSubgroup,Ideal.span,IsPrime,add_add_add_comm,neg_add fixes=2_twoTorsion_eq_haves+fDom_explicit_Qcast lean_run=0 delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: no Mathlib checkout on host (no .lake), so
  "grep Mathlib usage" only proves repo-banked spellings;
  0-use names stay unverified until main check. Rule:
  spelling audits state banked-vs-standard-knowledge per
  name (done in table), never claim verified from grep
  absence.
- Trouble: expected-type cast `(max … : ℝ)` and rw-on-
  membership are silent elaboration gambles that read fine.
  Rule: emitted drafts write casts at the inner type and
  equation haves explicitly; audit greps for `: ℝ)` around
  ℚ-valued max/min.
- Measure: main check EXIT:0, or fix-forward confined to
  the keep-unverified row; 0 further spelling sheets.
