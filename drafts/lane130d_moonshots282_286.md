# lane130d — novel ideas 282–286: 282/283/284/285 KILLED, 286 SURVIVES_GATE

**Verdict first: closes=0, delta_paid=t9 only, promotions=0,
judgement ~86%/~60% unchanged. H2 OPEN.** No sixth C19
generator, span 5/6 gap c5+c6=1 unchanged. Four territory
eliminations + one priced next step (286: Coleman at p=5).
Head 58a1236 at start. Scope drafts/lane130d* only, no
commit/Lean/Magma. Test `drafts/lane130d_moonshots282_286.py`
(stdlib) + gp poldisc cross-check, log
`drafts/lane130d_moonshots282_286.log`, EXIT:0.
Equation x²+x+1=R_{2t}(y), y even; X=2x+1,
X²=f_t(y)=1+4(y+…+y^{2t−1}), genus g=t−1.
Avoided in-tree dead: cyclotomic/Eisenstein norm sieve,
Aurifeuillean (230), S-unit (235), quadratic Chabauty (236),
fake Selmer ℓ=2 p=7 (265, LIVE), Gal=S37 (269), p=2 Coleman.

## 282 — ramified base-change rescue of Coleman unit minor: KILLED

C13 annihilator SNF over Z₃ is diag(1,3), no unit 2×2 minor
(lane129_4). Hope: over ramified Q₃(π), π²=3, rescale rows
by π^a,π^b to get integral rows + unit minor. Exact test on
both SNF-(1,3) models (diag(1,3); congruent-rows [[1,1],[1,4]]),
a,b∈[−3,3], ring Z[π]/(π²−3): **integral+unit-minor scalings
= [] for both**. Mutation diag(1,1) passes. Reason: v_π(det)
=2·v₃(det)=2>0 invariant under base change; primitive row
(d₁=1) forces a,b≥0 for integrality, so v_π(det)≥2 always.
Unit minor appears iff a row is made non-integral, which
scales Coleman values/Strassmann bound by the same factor —
no free rescue. Do not staff ramified/unramified base change
for the minor; fix must be new annihilator rows or new prime
(cf. 286).

## 283 — biquadratic Q(ζ₁₂) norm sieve, t even: KILLED, no gain

B=y^t+1 (t even) is an Eisenstein norm (coprime factor of
R_{2t}=R_t·B) and a sum of two squares (y^{t/2})²+1, so
naively every p≠1 mod 12, p>3, has even exponent in B —
stronger than Eisenstein alone. **It is not stronger:**
odd p|B ⇒ (y^{t/2})²≡−1 mod p ⇒ p≡1 mod 4 automatically,
so p≠1 mod 12 (p>3) ⟺ p≡2 mod 3, exactly the Eisenstein
condition. Census confirms identity: t=12, y even ≤400:
both=32/200 = eis=32, gauss=200/200; t=18: both=30=eis
(1 Pollard-cap unknown), gauss never false. Survival 15.5%
either way. Biquadratic compositum adds exactly zero over
the already-dead Eisenstein sieve. KILLED.

## 284 — odd-ℓ stem-field fake Selmer, all ℓ≠2: KILLED (generalises 255)

Moonshot255 killed stem-field fake 3-descent at C19. Same
proof kills every odd ℓ at once: φ(P)=θ−y ∈ K*/K*^ℓ has
principal image given by squaring (divisor of θ−y is a
square ideal; N(θ−y)=f(y)=X² shape), and squaring is a
bijection on K*/K*^ℓ iff gcd(2,ℓ)=1. Exact finite-model
test ℓ≤101 odd: non-bijective=[]; mutation ℓ=2 correctly
non-bijective (that is the real 2-descent). So no odd-ℓ
stem-field fake Selmer/Selmer analogue can ever cut the
C19 missing coset — do not staff ℓ=5,7,… variants of 255.
(ℓ=2 fake Selmer p=7, moonshot265, is the only member of
this family that works, precisely because 2 is not coprime
to 2.)

## 285 — modularity/conductor route at C19: KILLED (conductor ~10⁷²)

Hope: few bad primes ⇒ feasible modular level. Scan exact:
bad primes ≤2000 for f₁₉ are only {433,467} (t17: none;
t18: {3,179}); gcd-recheck p≤200 PASS. But gp `poldisc`
(exact, `~/miniforge3/envs/sage/bin/gp`):
disc(f₁₉)=2⁷²·433·467·22259·393611657377·P₅₃ (P₅₃ prime,
all odd exponents 1). Each odd disc prime has one double
root mod p ⇒ nodal/semistable, conductor exponent 1, so
conductor(J₁₉) is divisible by the odd radical ~10⁷².
Modular parametrisation/Mazur at that level is dead.
Useful residue: good reduction at every small prime except
433,467 — in particular p=3,5,7 all good at t=19, feeding 286.

## 286 — Coleman prime scan, hard slices: SURVIVES_GATE (p=5)

Chabauty cost grows with #C_t(F_p) residue disks (rank<g:
C19 kerDim=6<18, GRH=1). Exact scan p≤101, p>3, incl.
infinity: minima are at **p=5** for every hard slice —
t17: #C(F₅)=5, t18: 5, t19: 7 (next p=7: 10,10,15);
t12 min is p=3 (3). Brute recheck PASS. C19(F₅) affine
points: (0,±1) [known], (1,±2), (2,±2), +∞ = 7 disks,
only 3 containing known points; p=5 good reduction by 285.
For comparison #C₁₉(F₃)=4 (current p=3 route, fewer disks)
— so p=5 is not better than p=3 on disk count, it is the
priced fallback if the p=3 annihilator/unit-minor gate
(282: unrescuable by base change) blocks C19/C13 fusion:
annihilator dim g−rank=12 at C19, 7 disks, Strassmann per
disk. Next step if staffed: Sage Coleman integrals at p=5,
t=19 (genus-18 Frobenius cost is the risk; t17/t18 first,
5 disks each). Explicitly not progress: no annihilator
computed here, promotions=0.

```
282 integral+unit-minor scalings=[[],[]] mutation_diag11_pass=True
283 t=12 both=32/200 eis=32 gauss=200; t=18 both=30 eis=30 unk=1; survival=62/400=0.1550
284 odd_ell<=101 nonbijective=[] mutation_ell2_bijective=False
285 t19 bad<=2000=[433,467] disc=2^72*433*467*22259*393611657377*P53
286 min#C(Fp): t17 (5,p5) t18 (5,p5) t19 (7,p5) t12 (3,p3)
RESULT lane130d m282=KILLED m283=KILLED_NO_GAIN_OVER_EISENSTEIN m284=KILLED_ALL_ODD_ELL m285=KILLED_CONDUCTOR_HUGE m286=SURVIVES_GATE closes=0 delta_paid=t9_only promotions=0 EXIT:0
```

## Friction

- 283 first version fully factored B=y^t+1 (≤10⁵⁹) for
  4000 values: >250s, killed. Rule: norm-condition censuses
  must early-exit on small bad primes, split B algebraically
  (gcd of factors |3), and cap Pollard-rho with UNKNOWN
  accounting — survivors are exactly the expensive cases.
- sympy `discriminant` degree-37 timed out at 90s; gp
  `poldisc` did t=17–19 in <1s (needs parisizemax for
  `factor`). Rule: discriminant/resultant of f_t goes to gp
  first, never sympy.
- 285 scan alone (bad primes ≤2000 sparse) would have
  mislabelled modularity LIVE; only the exact disc
  factorisation priced the conductor. Rule: sparse-bad-prime
  scans must be paired with disc radical size before any
  LIVE label.
