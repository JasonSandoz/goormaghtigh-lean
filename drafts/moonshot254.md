# Moonshot254 — Néron component-group 5-saturation at bad primes (t18): KILLED

Verdict: **KILLED**, exactly. H2 OPEN, `closes=0`, `delta_paid=0`,
promotions=0, t18 Coleman-ℓ=5 saturation still owed (rank 5/11,
unchanged). Test `drafts/moonshot254.py`, log
`drafts/moonshot254.log`, EXIT:0, 25 checks. No commit/push, no
local Lean; only `drafts/moonshot254.{py,md,log}` written.

## Mechanism and gate (pre-registered in script)

Moonshot244 proved ℓ-saturation by reduction
`Γ/ℓΓ → Π_p J(F_p)/ℓJ(F_p)` at **good** primes only, leaving t18
at Coleman ℓ=5 rank 5/11 (p≤127; bad p=3 skipped). Moonshot246
killed reduction mod the Coleman prime itself. Neither touched
**bad** primes, where the Néron component group `Φ_p` gives a
genuinely different target:

  `Γ/5Γ → Φ_p/5Φ_p`,

since `γ = 5D`, `D ∈ J(Q)`, has component class `5·[D]`. A
functional on `Φ_p/5Φ_p` detecting `γ` certifies `γ ∉ 5J(Q)`,
exactly as in 244 but with no finite-field Jacobian. Gate: LIVE
partial iff some bad `p` has `dim_{F5} Φ_p/5Φ_p ≥ 1`; LIVE
finisher iff new rank ≥ 6 (5/11 → 11/11); KILLED iff all bad
primes contribute 0. Distinctness: grep for
`component.group.*saturation|saturation.*component.group|Tamagawa.*saturation|cluster.*saturation`
over `drafts/*.md`, `drafts/theories{,2}/*.md` is empty;
theories2 N07 (tropical/cluster annihilator) and t23 (component
groups as Faltings-height correction) never use `Φ_p` as a
saturation target.

Curve: `C_18: X² = f(y) = 1+4y+…+4y³⁵`, genus 17.

## Exact computation

**Bad primes.** `disc(f) = -2⁶⁸·3³⁴·179·891571·246392311046971547·12692574480911494768673177`
(gp `poldisc`, product and primality re-verified in-script). For
odd `p` the model is good iff `p ∤ disc(f)`. At `p=2` the model
`X=1+2z`, i.e. `z²+z = y+…+y³⁵` over `Z₂`, is smooth: affine
`∂/∂z = 2z+1` is a unit; infinity chart `y=1/u, z=w/u¹⁸` gives
`w²+u¹⁸w = u(1+…+u³⁴)`, `∂/∂u = -1` at the unique point
`(0,0)`. So `Φ₂=0` despite `2⁶⁸ ‖ disc`.

**p=3 cluster picture.** Newton polygons of `f(a+u)` (own exact
coefficient valuations; `a=±i` in `Z[i]`, 3 inert) give segments
`(0,1)-(8,0)` at `a=1` and `(0,1)-(9,0)` at `a=-1,±i`: top
clusters of sizes 8,9,9,9 (all 35 roots), roots at distance
`v₃=1/8` resp. `1/9` from the centre, cross-cluster differences
units. Inside a cluster, distinct roots `ζ,ζ'` also root
`T=4y³⁶-3y-1=(y-1)f`, so `4S=3` for
`S=Σ_{m=1}^{36} C(36,m)ζ'^{36-m}d^{m-1}`, `d=ζ-ζ'`, i.e.
`v₃(S)=1`. The verified table `v₃(C(36,m))=0 ⟺ m∈{9,27,36}`
forces `v₃(d)=1/8` exactly: if `0<v₃(d)<1/8` the `m=9` term
`8v₃(d)` is the unique minimum `<1`; if `v₃(d)>1/8` every term
has valuation `>1`. Hence every top cluster has depth `1/8` and
singleton children (pair-sum check `28/8+3·36/8=17=v₃(disc)/2`).
Dual graph (labelled standard input: cluster-picture dual graph,
Dokchitser–Dokchitser–Maistret–Morgan): vertices
`R,A,B₋₁,B_i,B₋ᵢ`, component genera `[1,3,4,4,4]` from branch
counts 4,8,10,10,10, edges `R-A` double (even annulus splits)
plus `R-B` single ×3. Cyclomatic number 1, toric rank 1, total
genus `16+1=17` ✓. The only cycle is the two parallel `R-A`
edges of thickness `1/8`; over the semistable extension
`Q₃(i,π)`, `π⁸=3`, degree `e=16`, they have length 1 and
`Φ' = Z/2` (graph Jacobian; bridges contract).

**Disc-exponent-1 primes** `179, 891571, 246392311046971547,
12692574480911494768673177`: own Euclid gives
`deg gcd(f,f') mod p = 1` at each — one double root, rest
simple, i.e. one twin cluster of depth `1/2` (disc exponent 1),
component genera 16+0, cyclomatic 1, `Φ'=Z/2` over the quadratic
semistable extension (`e=2`).

**Conclusion.** Labelled standard input: Néron restriction/norm
`Φ_p → Φ' → Φ_p` composes to multiplication by `e`. With
`e∈{16,2}` prime to 5, restriction is injective on 5-parts;
`Φ'=Z/2` has trivial 5-part, so `Φ_p` has trivial 5-part and
`Φ_p/5Φ_p=0` at every bad prime (and `Φ_p=0` at good primes).
New rank **0**, not ≥1, let alone the +6 needed. Controls in
script: `Z/2` would be detected at ℓ=2 (`dim Φ'/2Φ'=1`), and an
`I₅` cycle would give `dim=1` at ℓ=5 — the gate discriminates;
this curve simply has no 5-part in any component group. This
closes the bad-prime loophole left by 244/246: no reduction
target, good or bad, certifies t18 5-saturation; remaining
routes are more good primes in 244's map (unbounded search, not
a mechanism), Coleman log-lattice primitivity, or 5-descent.

Salvage: exact cluster picture at p=3 for t18 (sizes 8,9,9,9,
depth 1/8, toric rank 1, genera [1,3,4,4,4]) and bad-prime list
with twin structure — reusable for conductor/Tamagawa bookkeeping
(`c_p` a 2-power at every bad prime; 5-part trivial everywhere).

```
RESULT moonshot254 verdict=KILLED mechanism=neron_component_group_5saturation_t18 bad_primes=2,3,179,891571,246392311046971547,12692574480911494768673177 p2_good=1 p3_clusters=8,9,9,9_depth1/8 toric_rank_p3=1 Phi'_p3=Z/2 twin_primes_Phi'=Z/2 dim_Phi_over_5Phi_all_p=0 new_rank=0 t18_ell5_rank=5/11->5/11 saturation_owed=1 promotions=0 delta_paid=0 closes=0 checks=25
EXIT:0
```

## Friction footer

- Slowed: first subcluster guess for the size-9 clusters
  (depths 5/18, 11/18 from a θ=η⁴ scaling) violated the
  pair-valuation budget `Σv₃(ζ-ζ')=v₃(disc)/2=17`; caught by
  that budget before any claim, and the correct depth 1/8 came
  from the exact identity `4S=3`. Rule: any cluster-depth claim
  must pass the disc pair-sum budget `Σ_{pairs} v_p(diff) =
  v_p(disc)/2` (leading coefficient a unit) before use.
- Guessed: nothing numeric; cluster-picture dual graph and
  Néron restriction/norm are labelled standard inputs, all
  curve-specific numbers asserted in-script.
- Rule: saturation briefs must state whether bad primes were
  included — 244's "skipped 3:bad" was the only untested
  reduction target, and it is now killed, not merely untested.
