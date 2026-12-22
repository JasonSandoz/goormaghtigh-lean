# swarm126 moonshot208 (swarm117 series) — Burnside / Pólya cycle-index orbit counting (fixed-point congruence) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤206 on disk; 207 allocated to a
parallel lane, not yet on disk) plus `drafts/theories{,2}/*.md`
(B1–B50 territory) for
`burnside|pólya|polya|cycle.index|fixed.point congruence`
= 0 hits outside this file. Closest neighbours, different mechanisms:
the live orbit-divisor route (explicit group/automorphism images of
known divisors — construction, not orbit *counting*), moonshot74
(matroid basis exchange), moonshot181 (Erdős–Ko–Rado/Katona circle
method — extremal intersecting families, no group-action counting),
moonshot104 (cut-and-project model sets). This lane is Burnside's
lemma / Pólya cycle-index enumeration and the `p`-group fixed-point
congruence `|Fix| ≡ |X| (mod p)`.

## The idea

Let a finite group `G` act on Mumford coefficient tuples (coordinate
permutations, sign flips, Galois/automorphism actions). Hope:
(i) Burnside/Pólya counting of orbits of screen-good tuples, split by
the missing-coset functional `φ=c5+c6`, forces an orbit in the
`φ=1` coset that the known span (all `φ=0`) cannot account for;
(ii) sharper, a `p`-group action with `|X| ≢ 0 (mod p)` on the
missing coset forces a fixed point there by `|Fix| ≡ |X| (mod p)`,
and a fixed tuple is rigid enough to name/check as the missing
generator; (iii) the cycle index packages this into a certificate.

## Cheap test (run, exact enumeration, `/tmp/m208.py`, EXIT:0)

C19-shaped model `X=F2^6`, `φ=c5+c6`, known hyperplane `φ=0`,
missing coset `φ=1`, screen-good set taken as `G=known` (the worst
case consistent with current data: no `φ=1` good point in hand).

```
|X|=64 |known phi0|=32 |missing phi1|=32
A translation e5: Fix=0 Burnside orbits=32 phi(x+e5)=1-phi(x) for all: True
G=known only: |G|=32 G phi1 count=0 A maps G into G? False A(G) subset missing? True
B swap c5c6 on X:       |S|=64 Fix=32 orbits=48 congruence holds=True
B swap c5c6 on known:   |S|=32 Fix=32 orbits=32 congruence holds=True
B swap c5c6 on missing: |S|=32 Fix=0  orbits=16 congruence holds=True
B fixed in missing coset (ambient)=0 of which screen-good=0
Polya 2-colourings=48
```

## Why it dies (dichotomy, both horns exact in the model)

1. **Coset-swapping action: circular or not an action on the good
   set.** Translation by `e5` swaps the cosets (`φ(x+e5)=1−φ(x)`,
   Burnside orbits `32`, `Fix=0`), but it does not preserve the
   screen-good set `G` (`A(G)⊆missing`, `A(G)⊄G`), so Burnside on
   `G` is simply undefined for it — the lemma counts orbits of an
   action on a set one must already supply, and supplying the
   `φ=1` part of that set is the missing generator. Conversely, if
   some group element `g` *did* preserve screen-goodness and move
   `φ`, then `g(known good)` would already *be* a missing generator:
   the producer would be `g` itself (that is the live orbit-divisor
   route), and Burnside counting adds exactly nothing to it.
2. **Coset-preserving action: counting stays inside each coset, and
   the fixed-point congruence is satisfied by zero.** Swap
   `c5↔c6` preserves `φ`; its fixed points all satisfy `c5=c6`,
   hence `φ=0`: `Fix=32` on known, `Fix=0` on missing, orbits
   `32`/`16`, Pólya count `48` on `X`. The congruence
   `|Fix|≡|missing|=32≡0 (mod 2)` holds with `Fix=0` — it forces a
   fixed point only when `|X|≢0 (mod p)`, and the missing coset
   here has even cardinality, as does any `φ`-coset in `F2^g`,
   `g≥2` (size `2^{g−1}`), and likewise the t12 gap-2 cosets.
   Even where a fixed point is forced in the *ambient* box, fixed
   ≠ screen-good: goodness (mod-`p` screens, `u∣f−v²`, saturation)
   is an extra arithmetic predicate the cycle index never sees,
   and intersecting `Fix` with the screens is the original search
   restricted to a subspace — no forcing, no named divisor, no
   Lean-checkable certificate. Pays 0 toward span, saturation,
   cond2, Coleman, or δ_class.

Do not retry with larger symmetry groups / full cycle index of
`S_g` or sign flips (same dichotomy: preserves `φ` ⇒ counts within
cosets; moves `φ` + preserves goodness ⇒ `g` is already the
producer), with weighted Pólya (weights are supplied data, horn 1),
or with Burnside as a heuristic orbit-ranking score (ranks known
orbits, i.e. proximity to known span — opposite of the missing
coset; ranking lanes already killed).

Salvage: none for H2.

`RESULT swarm126_moonshot208 theory=burnside_polya_cycle_index novel=1 coset_swap_preserves_good=0 fix_missing=0 congruence_forces_fix=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; distinctness grep needed both `pólya` and
  ASCII `polya` (accent evasion, same family as the en-dash trap in
  moonshot206) plus `cycle.index` with `.` not `-`.
- 207 was allocated but not on disk at test time, so distinctness
  vs ≤207 is verified against ≤206 content + title allocation only;
  a parallel 207 landing on Burnside/Pólya would need a merge note.
- Model choice matters: taking screen-good `G=known` is the honest
  worst case; assuming any `φ=1` good point in `G` would beg the
  question and make horn 1 look spuriously live.
