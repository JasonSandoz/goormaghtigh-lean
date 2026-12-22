# swarm119 moonshot153 (swarm117 series) — Cheeger / expander-mixing / Alon–Boppana spectral gap of the candidate Cayley graph for the missing generator

Status: **KILLED** (cheap, structural + exact Parseval bound; no Lean/GHA/git used).
Distinctness: no Cheeger/expander-mixing/Alon–Boppana title among
swarm117 moonshots 1–152 (title scan 2026-12-21) and not a B1–B50
theory. Nearest neighbours, different mechanism: moonshot6 affine
sieve / super-approximation (expansion of an orbit in an algebraic
group to sieve, not spectral mixing on the candidate graph to locate
one vector), 28 Boolean Fourier/Walsh (character spectrum as signal
recovery — see §2c: this pitch collapses into it), 112
Marcus–Spielman–Srivastava interlacing/sparsification (constructing
expanders, not using mixing to find a generator), 137 Bakry–Émery
log-Sobolev mixing (continuous-time semigroup on the box, not
Cheeger/mixing-lemma edge counting), 116 Szemerédi regularity.

## 1. The pitch

Gap-1 slices (known orbit-divisor span one short of the Selmer kernel:
t17 4/5, t18 10/11, C19 5/6, t12 6/7) need one more generator
realising the last class. Build the Cayley graph of the candidate
space `V = F2^n` (orbit-divisor combinations / Mumford bits) with
generating set `S` = known moves, degree `d = |S|`, `N = 2^n`
vertices. If the graph is a good expander (Cheeger constant `h`
large, second eigenvalue `λ` with `λ/d ≪ 1`), the expander mixing
lemma

```
|e(A,B) − d|A||B|/N| ≤ λ √(|A||B|(1−|A|/N)(1−|B|/N))
```

should force edges from the known region `A` into the survivor /
target set `B` (candidates realising the missing class), and a random
walk should mix onto `B` in `O(log N)` steps — locating the missing
generator by spectral forcing instead of enumeration/saturation.

## 2. Cheap kill

### 2a. With the moves we actually have, the graph is disconnected — h = 0, λ = d

`S` can only contain moves we already know: combinations of the known
orbit divisors. Those span a codimension-1 subspace `W ⊊ ker L` —
that is exactly what "gap 1" means. The Cayley graph of `V` generated
by `S ⊆ W` has connected components = cosets of `W`; there are **no
edges at all** between the known coset and the coset containing the
missing generator. Hence Cheeger constant `h = 0` and `λ = d`
(character trivial on `W`, nontrivial on the quotient, is an
eigenfunction with eigenvalue `d`). Expansion is not merely weak, it
is exactly zero in the one direction that matters. Adding a
component-crossing edge to `S` *is* exhibiting a generator outside
`W` — the object being searched for. The pitch assumes its conclusion
as a graph hypothesis.

### 2b. Even granting extra moves, mixing is vacuous at singleton/small-target scale (exact)

Suppose we enlarge `S` by fiat to a spanning set. Eigenvalues of an
abelian Cayley graph are `λ_χ = Σ_{s∈S} χ(s)`, `χ ∈ V̂`. Parseval:
`Σ_χ λ_χ² = N·d`, and `λ_1 = d`, so

```
max_{χ≠1} λ_χ² ≥ (Nd − d²)/(N−1) = d(N−d)/(N−1),   i.e.  (λ/d)² ≳ 1/d
```

(the elementary shadow of Alon–Boppana `λ ≥ 2√(d−1) − o(1)`).
For `A` = half the cube and `B` = target set of size `m`, mixing
error/main `= (λ/d)·√(N/m) ≳ √(N/(dm))`. This is `< 1` (mixing
says anything) only if `m ≳ N/d`. Dichotomy:

- `m ≲ N/d` (the real regime: one missing class, few survivors):
  error bound exceeds the main term, mixing forces nothing.
- `m ≳ N/d`: uniform random sampling already hits `B` with
  probability `≳ 1/d` per draw — expansion buys nothing over sampling.

For a singleton target, non-vacuity needs `λ/d < 1/√N`, which by the
Parseval bound forces `d > N²/(2N−1) ≈ N/2`: a dense graph whose
adjacency list is the whole box — enumeration again, wearing a
spectral hat.

Toy check (pure Python, seed 153, random spanning `S`; `A` = half-cube,
`B` = singleton):

```
n=10 N=1024  d=16 λ=14 λ/d=0.875 need<0.0312 main=8  err=224  ratio=28
n=12 N=4096  d=24 λ=16 λ/d=0.667 need<0.0156 main=12 err=512  ratio=43
n=14 N=16384 d=32 λ=20 λ/d=0.625 need<0.0078 main=16 err=1280 ratio=80
n=16 N=65536 d=64 λ=32 λ/d=0.500 need<0.0039 main=32 err=4096 ratio=128
```

Error/main grows with `N` at fixed relative degree, as predicted.

### 2c. What spectrum there is, is Walsh — already moonshot28

For abelian `V` the eigenfunctions are exactly the characters, i.e.
the Walsh basis; `λ_χ` is the Walsh transform of `1_S`. Any
information extracted from the spectrum is Fourier information about
`S`, already covered (and killed as a generator-producer) by
moonshot28. Cheeger theory adds inequalities *about* that spectrum
(`h²/2 ≤ 1 − λ₂/d ≤ 2h` in normalised form), not new data, and
inequalities cannot manufacture the missing divisor: even a perfect
mixing bound counts edges into `B` in aggregate; it does not name a
vertex, let alone prove saturation/Coleman fusion for it. Survivor
status is defined by nonlinear screens (bad roots, Coleman logs), not
by adjacency, so `B` is not even a spectrally defined set.

### 2d. Ramanujan/LPS rescue does not apply

Explicit Ramanujan graphs (Lubotzky–Phillips–Sarnak) are Cayley
graphs of `PSL₂(F_q)` with quaternion generators — a graph we would
have to *choose*, on a vertex set that is not our candidate space.
Transporting its expansion to `V = F2^n` requires a bijection
preserving both adjacency and the screen/syndrome structure; no such
map is known, and an arbitrary bijection destroys the algebraic
meaning of a "hit". The graph is given by the problem, not designed.

## 3. Verdict

**KILLED, no live residue.** Three independent obstructions, each
sufficient: (i) with known moves the candidate graph is disconnected
across exactly the gap (`h=0`, `λ=d`) — expansion in the needed
direction is equivalent to already having the generator; (ii) even
with granted moves, Parseval/Alon–Boppana makes mixing vacuous for
targets of size `≲ N/d` and redundant with sampling above that;
(iii) the abelian spectrum is Walsh (moonshot28) and aggregate edge
counts do not realise a Selmer class. Do not revisit unless a
non-abelian candidate group with known generators acting transitively
across the gap appears — which would itself be the missing structure.

## Friction footer

- Friction: moonshots 147/149/151/152 were title-only stubs at scan
  time, so distinctness vs 1–152 rests on titles for the in-flight
  tail; mechanism-level overlap with a stub cannot be excluded beyond
  its title. Mitigation used: grep of full draft tree for
  Cheeger/expander-mixing/Alon–Boppana (no hits in moonshot files).
- Friction: none computational; toy check is seconds of pure Python,
  no Lean/GHA/git touched, caps untouched.
- Rule candidate: title-first stub then fill (as instructed) worked;
  keep, and fill in the same session so stubs do not accumulate.
