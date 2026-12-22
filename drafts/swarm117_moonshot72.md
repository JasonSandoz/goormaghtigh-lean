# swarm117 lane135 moonshot72 — Prismatic cohomology / F-gauges (Bhatt–Lurie) at p=2 for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m72_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing functional
c5+c6=1), delta_paid=0, closes=0, all GRH/Stage-1 labels
whole.

## Distinctness

Grepped `drafts/`, `theories-h2.md`, `master-theory.md`,
`STATUS.md` for `prismatic|perfectoid|f-gauge|syntomic|
bhatt|breuil.kisin|nygaard`: only hits are a passing comment
in `drafts/b26_2.py:112` ("A syntomic regulator vanishing
equation is not produced") and "Bhattacharyya" in moonshot67.
No prismatic/F-gauge proposal in theories/B1–B50 or swarm117
moonshots 1–67 on disk. Nearest neighbours are distinct
mechanisms: Coleman/formal-group-log lanes (p-adic integration
on residue disks, no prismatic site, no Nygaard filtration),
moonshot38 (level-2 theta/Kummer embedding), moonshot47
(supersingular/isogeny graph mod p). The specific claim below
— the F-gauge of J_t over the prism (Z_2,(2)) *produces* the
missing global span vector via syntomic cohomology — is none
of those.

## The moonshot

For a gap-1 slice (C19: known orbit span dim 5 in a 6-dim
kernel, missing functional φ = c5+c6), take the Jacobian J of
C19 over Spf Z_2 and its prismatic cohomology
H^1_Δ(J/(Z_2,(2))) with Frobenius φ and Nygaard filtration —
equivalently the F-gauge / Breuil–Kisin module classifying
the 2-divisible group J[2^∞]. Syntomic cohomology
H^1_syn(J, Z_2(1)) recovers the flat/Kummer local condition
H^1_f(Q_2, T_2J) exactly, with no Coleman-integral choices.
Hope: the F-gauge is a *complete* invariant of the 2-adic
realisation, so some canonical syntomic class, or a
Frobenius-eigenspace relation in H^1_Δ mod 2, separates the
missing coset and yields a Mumford-realizable generator —
for every gap-1 slice at once, no box search, no saturation.

## Cheap test (run, EXIT:0)

Locality counterexample on an elliptic-curve proxy, exact
arithmetic. Prismatic cohomology over (Z_2,(2)) is a functor
of the formal scheme over Spf Z_2: it sees only 2-adic local
data. So any output it produces is invariant under replacing
the global curve by another curve isomorphic over Q_2. But
the thing we need (a global Selmer/orbit-span generator) is
not.

Proxy: E_d : y² = x³ − d²x, d = 1 vs d = 41.

- 41 ≡ 1 (mod 8), so 41 ∈ Z_2^{*2} (Hensel; test lifts
  √41 mod 2^40 explicitly). Hence E_41 ≅ E_1 over Q_2 —
  identical prismatic/F-gauge data.
- Globally they differ: E_1 has rank 0 (classical:
  1 is not a congruent number), while 41 is congruent —
  triangle (369, 800, 881), area 147600 = 41·60² — and
  E_41 has the explicit rational point (841, 24360),
  checked exactly: 24360² = 841³ − 41²·841. Rank ≥ 1.

```text
triple 369 800 881 area 147600 =41* 3600
sqrt41 mod 2^40 ok: True x mod 256 = 205
E41 point: (Fraction(841, 1), Fraction(24360, 1)) check: True
RESULT moonshot72 prismatic_is_2local=1 twist41_same_Q2=1 global_rank_differs=1 new_global_input=0 verdict=KILLED EXIT:0
```

## Verdict: KILLED

The F-gauge/syntomic package is exactly a repackaging of the
2-local condition — the same local input the existing
Coleman/Stoll machinery already consumes — and the proxy
shows 2-local data provably cannot determine the global
generator (same Q_2-isomorphism class, rank 0 vs ≥1). Any
prismatic route to φ = c5+c6 must therefore import the same
global input (orbit divisors / saturation / class-group data)
that is already the bottleneck; prismatic cohomology adds
formalism, not information. It also says nothing about
delta_class, which is global class-group data at all places.
Do not staff. (Caveat, for honesty: this kills prismatic as
a *producer* of the missing generator; it does not touch the
separate, already-known use of syntomic/flat cohomology as a
language for the local condition at 2, which buys nothing
over current Coleman Stage-1 exports.)

## Friction footer

- Distinctness grep initially matched "Bhattacharyya"
  (moonshot67) via the `bhatt` alternative — false positive,
  resolved by inspecting hits; also surfaced the one genuine
  prior mention (`drafts/b26_2.py:112`, a comment, not a
  proposal), recorded above rather than claiming 0 hits.
- First proxy choice d=17 was wrong (17 is not a congruent
  number; triple search to m<500 found nothing) and the first
  Hensel lift used the wrong bit step (2^{k−1} instead of
  2^{k−2}, derivative 2x) — both caught by the test itself
  before writing; d=41 (≡1 mod 8, congruent) is the working
  proxy. Rule: verify the proxy's two defining properties
  numerically before drafting around it.
- No Lean/GHA/git run, per brief; only this file written.
