# lane130j — novel ideas 312–316: all 5 KILLED, closes=0

**Verdict first: H2 OPEN, closes=0, delta_paid=t9 only,
promotions=0, judgement ~86%/~60% unchanged.** C19 span 5/6
gap c5+c6=1 untouched; no generator, no new functional.
Five mechanisms tested exact, all killed at pre-registered
gates (territory elimination only, not progress). Head
58a1236 at brief. No commit/Lean/GHA/cap change. Owned:
`drafts/lane130j_moonshots312_316.{md,py,log}`, EXIT:0.
Equation x²+x+1=R₂ₜ(y), y even; X²=f_t(y)=1+4(y+…+y²ᵗ⁻¹).
Avoided dead: Route A, immunity R3, κ-Louboutin, 251–269.

## 312 — covering sieve by forbidden primes: KILLED (CRT)

Mechanism: p∣x²+x+1 ⇒ p=3 or p≡1 (mod 3), so any prime
p≡2 (mod 3) dividing R₃₈(y) forbids that y class. Could a
finite set of such primes cover every even y class (a
covering-system proof at C19, distinct from 267's existence
scan)? Pre-registered kill: CRT survivor density >0.
Exact: root counts of R₃₈ mod p for p≡2 (mod 3), p≤199 are
1 for all but p=191 (37 roots; y=−1 always, others need
19∣p−1). Survivor density Π(1−d_p)=0.210245. Exact check
mod 21505=5·11·17·23: survivors 14080 = prediction exactly;
even-y survivors mod 43010 also 14080. CRT independence
means **no finite forbidden-prime set can cover**: survivor
proportion is a product of positive factors. Infinite sieve
gives density only, no finiteness. KILLED permanently.

## 313 — 2-adic disk pruning: KILLED (unpruned)

Mechanism: solutions have y even, so Chabauty over Q₂ on the
disk y∈2Z₂ might prune residue disks at depth 2^k.
Pre-registered kill: proportion of even y mod 2^k with f_t(y)
a square mod 2^k equals 1. Exact t=12,18,19, k=3..14:
**all** even classes survive (8192/8192 at k=14). Proof:
y even ⇒ f_t(y)≡1 (mod 8) ⇒ square in Z₂. Mutation coeff
4→2 drops to exactly 1/2, code discriminates. No 2-adic
residue-disk elimination exists; only Coleman functions on
the full disk could cut, which is the existing route. KILLED.

## 314 — Sato–Tate moments / extra endomorphisms: KILLED

Mechanism: if End(J₁₉)⊋Z or J₁₉ had an isogeny factor
(beyond 261's charpoly screen), a_p=Tr Frob_p moments would
deviate from USp(36): E[a_p/√p]=0, E[(a_p/√p)²]=1,
E[(a_p/√p)⁴]=3 (Diaconis–Shahshahani). Exact a_p, good
p≤5000 (665 primes, excl. 433/467), brute-force checked
p=5,7,11 (#C=7,10,14): mean −0.100, E[u²]=1.008,
E[u⁴]=3.564 (sampling sd ≈0.4), max|u|=3.92. CM control
y²=x³+x: mean 0.038, E[u²]=0.975, pipeline sane. Fully
consistent with generic USp(36)/End=Z; no endomorphism
signal to exploit. KILLED as a lead (statistical gate, not
a proof of End=Z — 261 already covers the exact screen).

## 315 — new small bad prime / component-group lever: KILLED

Mechanism: a bad prime of f₁₉ outside the known S might give
a fresh local condition on the missing coset. Exact
gcd(f₁₉,f₁₉′) mod p, p≤10000: bad primes exactly
{433, 467} — both already in S_fin={2,3,433,467,22259,…}
(c19_export_fast_plan.md), next bad prime 22259 consistent.
Mutation coeff 5: bad {2,7} ≤1000, discriminates. No new
bad prime ≤10000; route already fully in the Selmer setup.
KILLED / already-known, independently reconfirmed.

## 316 — ℓ=2 descent splitting of J₁₉[2]: KILLED (irreducible)

Mechanism: split J[2] as Galois representation to get a
2-descent bypass of the missing 3-coset. V={even-weight
F₂³⁷}/⟨1⟩, dim 36, S₃₇ action (269: Gal(f₁₉)=S₃₇).
Exact: orbit-span of every one of 666 weight-2 vectors under
transposition+37-cycle = 36=dim V. Proof: invariant W∋w,
0<wt(w)<37, transposition in/out of support gives weight-2
vector in W, whose S₃₇-orbit spans V. So J₁₉[2] is
**irreducible**; no ℓ=2 splitting/isogeny descent exists.
Mutation (action only on 18 coordinates): span 18<36,
discriminates. Corollary-strengthening of 269, not progress.

```
312 survivor_density=0.210245 exact=14080 pred=14080 even=14080 KILLED_CRT
313 t12/18/19 coeff4 all even classes square mod2^k k<=14; coeff2 =1/2 KILLED
314 C19 n=665 mean=-0.100 E[u2]=1.008 E[u4]=3.564 CMctrl E[u2]=0.975 KILLED
315 bad_f19<=10000=[433,467] already in S_fin KILLED
316 weight2 orbit spans min=max=36/36 mutation=18 KILLED_irreducible
RESULT lane130j 312-316 all_KILLED closes=0 delta_paid=t9_only promotions=0 EXIT:0
```

## Friction

- First-draft 313 (Cartier p-rank) and 314 (Nagao) replicated
  moonshot47 and lane129-258 **exactly** (t19 p-ranks
  3,12,11,14,15; Nagao C19≈1.7) — novelty-grep after the
  first run caught it; both replaced (313/314 above) before
  reporting. Rule: novelty-grep mechanism keywords
  (`cartier|nagao|covering|brauer|…`) **before** coding, not
  after; the ledger is too large to eyeball.
- 316 first mutation (partition-preserving cycle+transposition)
  still spanned 36 — mutation must break the mechanism, not
  just relabel it; lo-only action gives 18 as designed.
- 314 CM control expectation initially mis-stated (E[u²]=1,
  not 2); fixed in script, rerun EXIT:0 so log matches code.
