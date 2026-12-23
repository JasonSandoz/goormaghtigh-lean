# lane130-10 — genuine moonshots 267–269: 267 KILLED, 268 census-survives/blocked, 269 LIVE (negative)

**Verdict first: closes=0, delta_paid=t9 only, Coleman
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
C19 span 5/6, gap c5+c6=1 unchanged; no sixth generator.
One LIVE negative result (269, independently recomputed
in-lane): Gal(f₁₉)=S₃₇, killing all intermediate-field
trace producers at C19. That is territory elimination,
not progress toward closure. Head ba7e9c1 at brief. Caps
frozen, no R3/Magma/git/local-Lean. Only owned files
`drafts/lane130_10_moonshots.{md,py}` (stdlib-only own
code, no repo imports). Moonshot265 fake-Selmer not
duplicated. Avoided known-dead Route A / immunity R3 /
kappa-Louboutin. Exact test EXIT:0, ~15s.

Equation: x²+x+1=R_{2t}(y), y even; slice curve
X²=f_t(y)=1+4(y+…+y^{2t−1}), X=2x+1.

## 267 — prime-power local-obstruction depth scan: KILLED

Mechanism (new vs Jacobi fixed-modulus character
conditions): maybe some hard slice t dies locally at
depth p^k even though mod-p conditions pass.
Pre-registered kill: solutions exist at every tested
(t,p,k). Tested t=3..22, primes p≤43, p^k≤20000
(y even imposed at p=2; mod odd prime powers every
residue is realised by an even y by CRT): **1200/1200
(t,p^k) pairs have solutions, empty=[]**. Mutation
R_{2t}+1: 280/1200 empty, so the scan discriminates.
Independent direct double-loop check at m∈{27,49,32,125},
all t: PASS. Local depth ≤20000 at p≤43 obstructs
nothing. KILLED.

## 268 — norm-form near-miss census (Baker-separation gate): SURVIVES CENSUS, BLOCKED

Mechanism: (2y^t)²−(y−1)X²=3y+1, X odd. A Baker/linear-
forms route needs the norm value −(3y+1) separated from
near misses |D X²−4y^{2t}|≤3y+1. Pre-registered kill:
a nontrivial near miss at y≥100. Census y even ≤1000,
t=3..22, X nearest the real root: **near misses=0,
exact solutions=0, best ratio |val|/(3y+1)=4.429**
(y=2,t=3,val=−31). Mutation D→D+2: hits still 0 but
best ratio drops to 1.571 (discriminates). Independent
streaming brute-X check y≤20,t≤6: PASS. So the census
does not kill separation — but this buys nothing
without explicit Baker constants, already paper-blocked
(batchP P12 audit, no Lean artefact). Labelled
SURVIVES_CENSUS_BLOCKED, explicitly not LIVE progress.

## 269 — Galois group of f₁₉: LIVE, Gal=S₃₇ (negative)

Mechanism (new vs 261 Jacobian isogeny factors, 252
automorphisms, 259/260/262/264 specific-field traces):
if Gal(f₁₉) is full S₃₇, the C19 stem field has no
nontrivial intermediate field and no block system, so
*every* intermediate-field/subfield trace producer is
dead at once, not just the fields already searched.
Dedekind: factor degrees of f₁₉=1+4(y+…+y³⁷) mod p
(p∤disc, squarefree-checked in-script) = Frobenius
cycle type. Witnesses, each recomputed by an
independent direct-Frobenius-gcd implementation
(no remainder reduction), exact match:

- p=59: degrees [2,3,3,29]. Raising to the 87th power
  (87 odd, multiple of 3 and 29) gives a transposition
  in Gal(f₁₉).
- p=457: degrees [37], irreducible ⇒ 37-cycle ⇒
  transitive; prime degree ⇒ primitive.

Primitive + transposition ⇒ **Gal(f₁₉)=S₃₇** (Jordan).
Mutation coeff 4→5 also yields S₃₇ witnesses
(p=61 [2,35], p=277 [37]), confirming the code is not
tuned to f₁₉. Ceiling: this produces no divisor, does
not touch span 5/6, saturation, Coleman annihilator,
or delta_class. It only closes the subfield-trace
producer family permanently — do not re-run field-trace
arms at C19 in any intermediate field (none exist).

```
267 tested=1200 empty=[] mutation_shift1_empty=280 bruteforce_check=PASS verdict=KILLED
268 near_misses_y>=100=[] exact_solutions=[] best_ratio=4.429 at y=2 t=3 val=-31 mutation_D+2_hits=0 bruteforce_check=PASS verdict=SURVIVES_CENSUS_BLOCKED
269 witnesses={'transp': (59, [2, 3, 3, 29]), 'cycle37': (457, [37])}
269 recheck transp p=59 degs=[2, 3, 3, 29] via=direct-frobenius-gcd MATCH
269 recheck cycle37 p=457 degs=[37] via=direct-frobenius-gcd MATCH
269 mutation_coeff5_witnesses={'transp': (61, [2, 35]), 'cycle37': (277, [37])}
RESULT lane130_10_moonshots m267=KILLED m268=SURVIVES_CENSUS_BLOCKED m269=LIVE_S37 closes=0 delta_paid=t9_only promotions=0 EXIT:0
```

## Friction

- First full run OOM-killed (EXIT:137) under shared
  load: root cause was my own brute-force check
  materialising a list of ~y^t values, not the census.
  Rule: brute-force cross-checks must stream and cap
  (y,t) so the scan length is <10⁶; census code that
  only probes nearest-X is fine at y≤1000,t≤22.
- Mutation coeff=5 crashed at p=5 (leading coefficient
  ≡0 mod p, degree drop). Rule: Dedekind scans must
  skip p dividing the leading coefficient, not just p=2.
