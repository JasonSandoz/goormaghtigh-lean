# lane_next (Lane4) — saturation244 extension: C19/t18 Lean row + verify

Verdict: **finite Lean row built + independently verified (exact,
EXIT:0); semantic transfer still labelled/open. H2 OPEN, closes=0,
delta_paid t9 only (0 from this lane).** Scope: this file only
(disjoint); no commit/push, no local Lean (serialized main/GHA slot
only — Lean below is UNCHECKED, `decide`+kernel only, never
`native_decide`), no Magma/R3, caps frozen, no new GP scan.

Sources: `drafts/moonshot244.md` (C13/t12/t15/t17 Coleman-ℓ sat,
t18 sat5 rank 5/11), `drafts/solve121_sat.md`+`.log` (t18 sat5
11/11 to p=281; C19 known-5 sat3 5/5), STATUS lane123-1 fold
(C19 isoUsed 1→0 discharged, kerDim=kerDimUpper=6, GRH=1 — this
supersedes the isoUsed=1 label inside solve121_sat; span still
5/6, gap c5+c6=1). Curve `X²=f_t(y)=1+4y+…+4y^(2t−1)`, genus
t−1; Γ basis-only (swarm110 convention) in both rows.

## What the row is / is not

Per selected good prime p (r=dim H_p/ℓH_p=1 in every selected
row), the banked coord row is the functional
Γ/ℓΓ → J(F_p)/ℓJ(F_p) ≅ F_ℓ, γ_i ↦ coord of m_p·γ̄_i,
m_p=#J(F_p)/ℓ^(v_ℓ(#J(F_p))). Basis choice of the 1-dim quotient
scales a row by F_ℓ^× only, so invertibility of the square coord
matrix is basis-invariant. The Lean row proves exactly that
invertibility (explicit inverse, both sides, by `decide`) and
binds it to named (u,v) generators + prime list. It does NOT
prove coord realisation (Cantor arithmetic, H_p generation with
|H_p|=ℓ^k certification, #J(F_p) charpoly — external exact
computation, controls in moonshot244/solve121_sat), nor the
reduction transfer Γ∩ℓJ(Q)=ℓΓ. Those two are the labelled
fields of `SaturationFiniteRow` below, following the
statement-only pattern of `drafts/theory_c1_coleman.lean`.
Quote only whole: "t18 sat5 / C19-known5 sat3, finite row
invertible, transfer+realisation labelled" — never bare
"saturation proved in Lean".

| slice | s | Coleman ℓ | selected primes | det mod ℓ | claim |
|---|---:|---:|---|---:|---|
| t18 | 11 | 5 | 17,47,53,61,79,157,181,197,199,263,281 | 2 | Γ∩5J(Q)=5Γ, basis-only, unconditional modulo labelled realisation/transfer; full-span Selmer identification remains GRH-labelled separately |
| C19 known-5 | 5 | 3 | 3,17,19,67,83 | 1 | known-5 subgroup 3-primitivity + Z-independence ONLY; full-Γ claim NA (span 5/6); closing generator enlarges Γ and row must be extended/redone |

C19 extra banked ℓ=3 rows p=29,73 unused (rank already 5/5);
C19 ℓ=5 rank 3/5 rechecked, not claimed (not Coleman ℓ).
t18 sat3=1 (moonshot244) is not in this row.

## Independent verify (this lane, exact, no GP)

Inline python3 (PYTHONDONTWRITEBYTECODE=1, disjoint scope),
parsing banked coords from `drafts/solve121_sat.log` (not
retyped), own rank/det/inverse/generator arithmetic:
t18 rank 11/11, det₅=2, A·A⁻¹=A⁻¹·A=I; C19 rank 5/5 (all 7
ℓ=3 rows), det₃=1, both inverse products I; mutation control
A₀₀+1 breaks inverse at both slices. Cross-lane: the 5 hits in
`drafts/lane123_4_t18sat.log` (p=157,181,197,199,263; that log
has no RESULT/EXIT — duplicate scan superseded by solve121_sat
completion at p=281, cite agreement only, never as a completed
scan) agree verbatim with solve121_sat rows; scripts share
moonshot244 machinery, so this is agreement, not independence
of method. Generators (u,v) taken from
moonshot244.SLICES["t18"] / solve121_sat.C19_GENS, then own
exact check: all 16 monic, deg u ≤ genus, u | v²−f_t over Z,
u squarefree over Q. All 16 selected primes: f_t separable
mod p (good reduction, incl. C19 p=3=ℓ) and every u_i separable
mod p. EXIT:0.

## Lean row (extract to drafts/lane_next_saturation.lean for slot)

No imports; `decide`+kernel only. Expected axioms: none
(decide, not native_decide) — slot must confirm RESULT+EXIT
and `#print axioms` before any fold quotes it as checked.

```lean
/-
  Saturation244 finite row: t18 ell=5 (11x11), C19 known-5 ell=3
  (5x5).  Finite layer ONLY: coord-matrix invertibility over
  F_ell, bound to (u,v) generators and prime lists.  Coord
  realisation (Cantor/H-certification/charpoly) and reduction
  transfer Gamma cap ell*J(Q) = ell*Gamma are labelled fields,
  NOT proved here.  C19 is known-5 only (span 5/6, full-Gamma
  claim NA).  H2 OPEN, closes=0, delta_paid t9 only.
-/
namespace GoormaghtighH2Saturation244

def dotMod (ell : Nat) (xs ys : List Nat) : Nat :=
  (List.zipWith (· * ·) xs ys).foldl (· + ·) 0 % ell

def matMulMod (ell : Nat) (A B : List (List Nat)) :
    List (List Nat) :=
  A.map fun row =>
    (List.range B.length).map fun j =>
      dotMod ell row (B.map fun r => r[j]?.getD 0)

def ident (n : Nat) : List (List Nat) :=
  (List.range n).map fun i =>
    (List.range n).map fun j => if i = j then 1 else 0

/-- Statement-only interface (theory_c1 pattern).  A consumer
    constructs this only when realisation + transfer are
    discharged; the finite_inverse field is the decide layer. -/
structure SaturationFiniteRow
    (t ell s : Nat) (primes : List Nat)
    (A Ainv : List (List Nat))
    (CoordsRealised SaturationConclusion : Prop) where
  ht : 3 ≤ t
  primes_length : primes.length = s
  finite_inverse :
    matMulMod ell A Ainv = ident s ∧
    matMulMod ell Ainv A = ident s
  coords_realised : CoordsRealised
  transfer :
    matMulMod ell A Ainv = ident s →
    CoordsRealised → SaturationConclusion

theorem saturation_of_row
    {t ell s : Nat} {primes : List Nat}
    {A Ainv : List (List Nat)}
    {CoordsRealised SaturationConclusion : Prop}
    (row : SaturationFiniteRow t ell s primes A Ainv
      CoordsRealised SaturationConclusion) :
    SaturationConclusion :=
  row.transfer row.finite_inverse.1 row.coords_realised

/-- t18 basis-only Gamma, (name, u, v) low-to-high coeffs. -/
def gensT18 : List (String × List Int × List Int) :=
  [ ("D0", [0, 1], [1]),
    ("D3", [1, 1, 1], [1, 2]),
    ("D5", [1, 1, 1, 1, 1], [1]),
    ("D6", [1, -1, 1], [1, 0, 2]),
    ("D7", [1, 1, 1, 1, 1, 1, 1], [1]),
    ("D9", [1, 0, 0, 1, 0, 0, 1], [1, 0, 0, 2]),
    ("D11", [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 2]),
    ("D12", [1, 0, -1, 0, 1], [1, 0, 0, 0, 2]),
    ("D18", [1, 0, 0, -1, 0, 0, 1], [1, 0, 0, 0, 0, 0, 2]),
    ("crack21",
      [1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1],
      [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]),
    ("crack24",
      [1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1, -1, 1],
      [7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2]) ]

def primesT18 : List Nat :=
  [17, 47, 53, 61, 79, 157, 181, 197, 199, 263, 281]

/-- Coord rows mod 5, row i at primesT18[i], columns gensT18. -/
def coordsT18 : List (List Nat) :=
  [ [1, 2, 1, 0, 1, 2, 4, 1, 0, 1, 0],
    [1, 3, 4, 4, 0, 1, 1, 1, 1, 1, 3],
    [0, 0, 1, 1, 3, 0, 3, 4, 1, 0, 2],
    [1, 3, 3, 4, 1, 4, 2, 0, 1, 2, 0],
    [3, 0, 0, 1, 0, 3, 0, 1, 1, 4, 0],
    [3, 0, 1, 0, 0, 1, 1, 3, 1, 1, 4],
    [1, 0, 0, 4, 2, 1, 4, 4, 0, 3, 2],
    [1, 0, 0, 3, 4, 0, 2, 1, 2, 1, 1],
    [0, 2, 1, 2, 3, 0, 3, 0, 4, 2, 2],
    [3, 3, 0, 2, 4, 2, 3, 3, 0, 2, 4],
    [0, 2, 2, 4, 0, 2, 0, 4, 1, 1, 0] ]

def coordsT18Inv : List (List Nat) :=
  [ [4, 0, 3, 1, 3, 4, 2, 2, 2, 2, 2],
    [2, 4, 0, 4, 1, 1, 2, 2, 4, 0, 0],
    [2, 4, 0, 2, 2, 2, 4, 1, 3, 0, 1],
    [3, 3, 4, 4, 3, 2, 3, 3, 2, 3, 0],
    [4, 4, 3, 0, 2, 3, 1, 2, 2, 3, 1],
    [2, 0, 2, 1, 2, 4, 3, 2, 0, 3, 2],
    [2, 3, 0, 0, 2, 2, 4, 4, 3, 0, 3],
    [2, 1, 4, 1, 2, 3, 4, 1, 0, 2, 2],
    [0, 2, 3, 0, 3, 1, 1, 4, 0, 2, 4],
    [3, 1, 1, 1, 2, 0, 3, 0, 3, 2, 3],
    [2, 3, 2, 0, 1, 4, 3, 0, 0, 4, 0] ]

theorem t18_shape :
    gensT18.length = 11 ∧ primesT18.length = 11 ∧
    (coordsT18.map List.length) = List.replicate 11 11 ∧
    (coordsT18Inv.map List.length) = List.replicate 11 11 := by
  decide

theorem t18_finite_inverse :
    matMulMod 5 coordsT18 coordsT18Inv = ident 11 ∧
    matMulMod 5 coordsT18Inv coordsT18 = ident 11 := by
  decide

/-- C19 known-5 Gamma_known, (name, u, v).  Span 5/6: NOT a
    full-Gamma basis. -/
def gensC19Known5 : List (String × List Int × List Int) :=
  [ ("D0", [0, 1], [1]),
    ("D5", [1, 1, 1, 1, 1], [1, 2]),
    ("D7", [1, 1, 1, 1, 1, 1, 1], [1, 2]),
    ("D14", [1, -1, 1, -1, 1, -1, 1], [1, 0, 2, 0, 2]),
    ("crack20", [-1, 0, 0, 0, 0, 0, -1, 1],
      [-29, -24, -18, -14, -10, -8, -34]) ]

def primesC19Known5 : List Nat := [3, 17, 19, 67, 83]

/-- Coord rows mod 3, row i at primesC19Known5[i]. -/
def coordsC19Known5 : List (List Nat) :=
  [ [2, 2, 1, 2, 0],
    [1, 2, 1, 1, 0],
    [0, 0, 1, 1, 0],
    [2, 2, 0, 2, 1],
    [1, 1, 1, 1, 0] ]

def coordsC19Known5Inv : List (List Nat) :=
  [ [0, 2, 2, 0, 2],
    [0, 1, 0, 0, 2],
    [2, 0, 0, 0, 2],
    [1, 0, 1, 0, 1],
    [1, 0, 0, 1, 2] ]

theorem c19_known5_shape :
    gensC19Known5.length = 5 ∧ primesC19Known5.length = 5 ∧
    (coordsC19Known5.map List.length) = List.replicate 5 5 ∧
    (coordsC19Known5Inv.map List.length) =
      List.replicate 5 5 := by
  decide

theorem c19_known5_finite_inverse :
    matMulMod 3 coordsC19Known5 coordsC19Known5Inv = ident 5 ∧
    matMulMod 3 coordsC19Known5Inv coordsC19Known5 = ident 5 := by
  decide

end GoormaghtighH2Saturation244
```

## Extension recipe (when C19 closing generator lands)

Append its coord column at the 5 selected primes (recompute
those rows with the enlarged Γ — coords of old gens unchanged,
same H_p/basis must be pinned or rows rescaled), add prime
rows until 6×6 invertible (expected ~5 primes scanned at
hit-rate ≈1/5, ≥60s/prime GP under load per solve121_sat
friction; cap needs fresh approval if it exceeds frozen caps),
recompute inverse certificate, extend the Lean defs. Same
recipe ports the row to C13/t12/t15/t17 from moonshot244.log
coords if banked there; do not retype — parse the log.

## Parent fold candidates

- Saturation ledger: add "finite Lean row (unchecked, slot
  owed) t18 ell5 det=2 / C19-known5 ell3 det=1, inverse
  certificates, transfer+realisation labelled" — no status
  upgrade until slot RESULT+EXIT+axioms.
- lane123_4 duplicate t18 scan: superseded, no RESULT; do not
  relaunch (solve121_sat already completed at p=281).

```
RESULT lane_next_saturation t18:s11,ell5,rank11/11,det5=2,inv_cert=1,lean_row=finite_unchecked,transfer=labelled C19known5:s5,ell3,rank5/5,det3=1,inv_cert=1,lean_row=finite_unchecked,fullGamma_claimC=NA_span5of6_isoUsed0 cross_lane123_4_agree=5/5 gen_exact_div=16/16 good_primes=16/16 delta_paid=0 closes=0
EXIT:0
```

## Friction footer

- Trouble: brief was one line ("extend C19/t18 Lean row /
  verify"); interpreted as finite decide row + labelled
  transfer interface, no Lean run (serialized rule), md-only
  disjoint scope so Lean lives in a code block for parent
  extraction. Rule: saturation briefs name row strength
  (finite vs transfer) and extraction target up front.
- Trouble: solve121_sat.log banks coords+k but not N=#J(F_p)
  or m, so coord realisation cannot be rechecked from the log
  alone — rerunning GP/Cantor is the only re-derivation.
  Rule: saturation logs bank (p,ell,k,N,coords) per row.
- Trouble: lane123_4 rescanned t18 p=131..277 (no RESULT)
  duplicating solve121_sat, which had already completed at
  p=281. Rule: before launching a scan, grep sibling lane
  logs for the same (slice,ell,range) RESULT.
- Guessed: nothing in verdicts; Lean syntax/axioms unchecked
  by design (slot owed), det/inverse values exact-verified.
