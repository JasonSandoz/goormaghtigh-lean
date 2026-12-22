# Lane127-6 — saturation244: t5 sat3=sat5=1, maximal-order witness cert + Lean row emitted (UNCHECKED)

Verdict: **genuine advance; new slice + stronger certificate form.**
H2 OPEN, `closes=0`, `delta_paid` t9 only (0 from this lane).
Scope only `drafts/lane127_6_sat.{py,md,log,lean}`; no commit/
dispatch, no local Lean, no Magma, caps frozen. Run:
`~/miniforge3/envs/sage/bin/python -u drafts/lane127_6_sat.py`,
EXIT:0, RESULT in log. **CAS-only**: the Lean file is emitted and
its exact Python mirror passes; the Lean itself is UNCHECKED
(serialized main/GHA slot owed).

## What is new vs moonshot244 / solve121_sat / lane126_6 / lane_next

Prior rows bank coords of `m·γ̄_i` in `H/ℓH`, `H` = ℓ-Sylow
generated and certified by `|H|=ℓ^k`; lane_next's Lean row proves
only coord-matrix invertibility, coord realisation external.
This lane eliminates `H` entirely with a **maximal-order witness**:
for a line `e∈F_ℓ²`, good `p`, `N=#J(F_p)`, `k=v_ℓ(N)≥1`,
`m=N/ℓ^k`, `W=ℓ^(k−1)m`,

  `W·(e₀D̄₀+e₁D̄₃) ≠ 0 in J(F_p)`  ⟹  `e₀D₀+e₁D₃ ∉ ℓJ(Q)`

(reduce `=ℓD` mod p, scale by W: LHS becomes `N·D̄=0`).
Covering all lines of `F_ℓ²` gives `Γ∩ℓJ(Q)=ℓΓ` + Z-independence.
Sufficient, not necessary (needs maximal order of the projection;
an element of `A_ℓ∖ℓA_ℓ` of non-maximal order is missed) — primes
scanned for coverage. Finite check is now pure Mumford/Cantor
arithmetic mod p: no Sylow generation, no coset enumeration, no
coord-basis dependence. That is what makes it Lean-consumable.

## Slice and rows

t5: genus 4, kerDim=s=2 full span (kernel coords D0=[0,1],
D3=[1,0], mumford_gap Slice(5) probed this lane; label only,
saturation does not use it), Γ=⟨D0,D3⟩ basis-only, D0: u=y,v=1;
D3: u=Φ₃=1+y+y²,v=1 (A-family, 3|2t−1). Coleman prime at t5 is
labelled p=5 in `coleman_t5_export.py` (small-t closed slice) and
p=3 in the zone3 pipeline, so **both ℓ=3 and ℓ=5 certified** —
no adjudication needed. t5 was untested in moonshot244/lane126_6.

| ℓ | p | N | k | m | W | lines covered |
|---:|---:|---:|---:|---:|---:|---|
| 3 | 5 | 603 | 2 | 67 | 201 | (1,0),(1,1),(1,2) |
| 3 | 23 | 268200 | 2 | 29800 | 89400 | (0,1) |
| 5 | 17 | 68450 | 2 | 2738 | 13690 | (1,0),(0,1),(1,1),(1,2),(1,3) |
| 5 | 23 | 268200 | 2 | 10728 | 53640 | (1,4) |

All lines covered at both ℓ ⇒ **t5 sat3=1 and sat5=1**,
unconditional (no Selmer/GRH input to saturation; finite-index
identification keeps its labels; cond2 second vector at t5 was
UNIDENTIFIED in the exporter — Γ here is the orbit-span basis,
transfer to any enlarged Γ not claimed). Scan context (Sage,
p≤59): ℓ=3 hits p=5,7(empty),23,29,47; ℓ=5 hits p=17,23,29,41,59;
chosen rows minimise W. Witness pairs banked in log + Lean file
(e.g. ℓ=3,p=5: u=[4,1,1,1,1], v=[1,1,2,4] for all three lines —
order-3 multiples).

## Verification (exact, in-script)

- Own Cantor/Mumford code (moonshot244 not imported), written to
  mirror the emitted Lean definitions function-for-function incl.
  fuel (div/xgcd 64, reduction 16, mul 32; fuel-exhaustion asserts).
- Sage Jacobian (targeted imports): all 10 witness pairs verbatim
  equal, N agrees. N also from PARI gp `hyperellcharpoly`
  (same engine as before — labelled) + direct `#X(F_p)` count vs
  L coefficient + `N·R=0`, 5 random rational divisors/prime, own
  Cantor + orbit relations `D0+D3+D9=0`, `3D0+D7=0` mod p +
  exact `u|v²−f₅` over Z for D0/D3/D7/D9.
- Per row also `ℓW·combo=0` (N-consistency), f₅ separable mod p,
  generator pairs valid+separable — all inside the Lean check too.
- Mutations 4/4 detected: M1 W→W+1 (N-consistency fails);
  M2 uncovered line at same prime ((0,1)@p5/ℓ3, (1,4)@p17/ℓ5:
  witness=0); M3 v=1→2 (exact division + pair validity fail);
  M4 prime/N mismatch (p23 data at p29) + banked-witness coeff flip.

## Lean certificate (`drafts/lane127_6_sat.lean`, emitted, UNCHECKED)

Prelude-only, no imports, `decide +kernel`, never `native_decide`.
Computable Cantor over `List Nat` coeff polys; `certCheck` =
10 rows (N=ℓ^k·m, ℓ∤m, W=ℓ^(k−1)m, f separable, gens valid,
witness ≠ zero, witness = banked pair, ℓW·combo=0) + line
coverage at ℓ=3,5. `certCheck_true` by `decide +kernel`,
`#print axioms` included; expected axioms none/propext only.
Kernel cost estimate (judgement, not a run): ~870 Cantor adds of
deg≤4 polys, W≤89400 — seconds-scale plausible, slot must confirm.
Labelled transfer fields (`Saturation244T5`, no instance claimed):
Cantor=Mumford group law + uniqueness; reduction hom +
generator identification at p∈{5,17,23}; annihilator `N·J(F_p)=0`
(i.e. `#J(F_p)=N`). Quote only whole, never bare "saturation
proved in Lean". Next: parent GHA slot on this file (RESULT+EXIT+
axioms); then same witness form at C13 (s=2, W up to ~2.7e14 —
kernel cost is the question) / t8 (s=3, 13 lines ℓ=3); larger s
(t12/t15/t17/t18/C19) line count (ℓ^s−1)/(ℓ−1) makes coord form
cheaper — witness form is a small-s tool.

```
RESULT lane127_6_sat t5:s2,Gamma_D0_D3,sat3=1(p5,23,W201/89400),sat5=1(p17,23,W13690/53640),maximal_order_witness=1,H_enumeration=0,lean_cert_emitted_unchecked=1,sage_crosscheck=1,mutations=4/4_detected delta_paid=0 closes=0
EXIT:0
```

Parent fold candidates: saturation ledger add t5 sat3=sat5=1
(basis D0/D3, witness rows above); lane_next realisation gap
closed in form for small s (Cantor in Lean, transfer labelled);
dispatch Lean slot for `lane127_6_sat.lean`.

## Friction footer

- Trouble: GP `my()` at top level + `hyperellcharpoly(Mod(f,p))`
  fails; moonshot244's function-wrapped `scan(t,p)` form works
  verbatim — copied that. Rule: GP snippets copied in function
  form, never flattened.
- Trouble: own `padd` returned untrimmed `[0]` when v₁+v₂
  cancelled, sending `pdivmod` into fuel exhaustion (caught by
  N·R calibration, not by a false witness). Fix: trim in padd/psub
  base cases, mirrored in Lean. Rule: poly ops trim on every exit.
- Trouble: first t5 scan (lane126 SliceP reuse) died silently at
  p=67 with stderr suppressed; rows needed were already printed.
  Rule: never suppress stderr on scans whose tail matters.
- Guessed: nothing in verdicts; Coleman-ℓ ambiguity at t5
  resolved by certifying both ℓ=3,5; Lean kernel cost is an
  estimate until the slot runs.
