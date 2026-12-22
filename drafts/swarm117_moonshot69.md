# swarm117 lane132 moonshot69 — Borsuk–Ulam / Tucker topological combinatorics to force the missing generator

HEAD `acb792a` (as cited by sibling lanes; not re-verified — no git
per brief). One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m69_test.py`). **A killed moonshot is not progress:**
H2 OPEN, span gap 1 on hard slices (t12 6/7, t17 4/5, t18 10/11,
C19 5/6), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Checked titles of the 62 `drafts/swarm117_moonshot*.md` present at
check time (1–62, 67 present; 63–66, 68 absent — presumably in
flight), `theories-h2.md`, `master-theory.md`, `drafts/theories/`
and `drafts/theories2/` (B1–B50 range as represented there). Grep
for `borsuk|tucker|sperner|ky fan|ham.sandwich|necklace|
lyusternik|schnirelmann` = 0 hits in all of those. Nearest
neighbours, all different mechanisms: moonshot15 (homotopy
continuation — numerical path-following of polynomial systems),
moonshot19 (sum-of-squares/Lasserre SDP), moonshot32 (real QE/CAD),
moonshot36 (persistent homology of a point cloud — descriptive
topology, no antipodal forcing), moonshot61 (Delsarte LP bound).
This lane is topological *combinatorics*: Borsuk–Ulam, its discrete
form Tucker/Ky Fan lemma, and Lyusternik–Schnirelmann covering —
odd maps / antipodally symmetric labelings forcing a zero or a
complementary edge.

## Idea

Hard slices have span gap 1: known orbit divisors span a hyperplane
`S` of the computed Selmer kernel `K`, missing functional `φ`
(C19: `K = F2^6`, `φ = c5+c6`, need a generator with `φ = 1`).
Moonshot: put an antipodally symmetric labeling on the candidate
space (cube vertices `K`, or the Mumford box embedded in a sphere)
encoding the local conditions / `φ`, and let Tucker/Borsuk–Ulam
force a complementary edge or a zero of an odd map — i.e. a
candidate on the `φ = 1` side — purely from symmetry, without
searching the box. Same shape at t12/t17/t18.

## Cheap test (run, `/tmp/m69_test.py`, EXIT:0)

```text
|K| 64 |S=phi^-1(0)| 32 |phi^-1(1)| 32
antipodal pairs 32 pairs with phi same on both ends 32 pairs with phi flipped 0
phi(111111)= 0 (wt(phi)=2 even => phi(c+1)=phi(c)+0)
intrinsic negation on F2^6: -c==c for all c: True ; -1 mod 2 = 1
fractional zero of x5+x6-1: (0,0,0,0,0.5,0.5) sum-1= 0.0 is vertex: False
oddness violations 64 / 64
```

## Why it is killed (structural, three independent reasons)

1. **The needed functional is even under the cube antipode.**
   Tucker/Borsuk–Ulam needs an *odd* labeling, `λ(-x) = -λ(x)`.
   For the cube antipode `a(c) = c + 111111`,
   `φ(a(c)) = φ(c) + φ(111111) = φ(c) + 0` at C19 because
   `wt(φ) = 2` is even: all 32 antipodal pairs have `φ` *equal* on
   both ends, 0 flipped, oddness violated at 64/64 vertices (test
   above). There is no sign change for the lemma to detect; the
   antipode of every known generator is again in `S`, and of every
   abstract missing vector again outside it. (Relabelling the basis
   to make `wt(φ)` odd also moves the antipode — `c + 111111` is a
   coordinate artifact, not arithmetic; cf. moonshot61 reason 2.)
2. **Intrinsically, negation is trivial mod 2.** The only canonical
   involution available is `[-1]` on `J_t`, and on any `F2`-vector
   space (Selmer kernel, `J[2]`, `φ`-values) `-1 ≡ 1 (mod 2)`, so
   `-c = c` for every `c ∈ K` (test above). Hence *every* labeling
   factoring through the `F2` Selmer coordinates satisfies
   `λ(-P) = λ(P)`, and Tucker's hypothesis `λ(-P) = -λ(P) ≠ 0` is
   unsatisfiable in principle, at every slice, not just C19. The
   parity that makes the problem a 2-descent is exactly what
   destroys oddness. A real-valued odd lift would have to come from
   extra structure (heights, Coleman logs) with its own antipodal
   symmetry — that is the already-staffed Coleman/height machinery,
   not a new topological input, and its zero would still need
   rounding to an `F2` class (reason 3).
3. **Existence is not the bottleneck; realisation is.** Abstractly
   `φ⁻¹(1)` already has 32 elements by linear algebra
   (`dim K = 6 > dim S = 5`); nobody needs topology to prove a
   missing *vector* exists. The gap is producing one as an orbit
   divisor / Mumford point satisfying the arithmetic conditions.
   On the actual candidate space there is no antipodal symmetry to
   exploit: Mumford conditions (`u` monic, `v² ≡ f_t mod u`, local
   conditions) are not invariant under coefficient complementation,
   and the continuous Borsuk–Ulam zero of any interpolation is
   generically fractional — e.g. `(0,0,0,0,½,½)` zeroes `x5+x6−1`
   without being a vertex (test above). Rounding that zero to an
   integral candidate *is* the original search problem.

## Verdict

**KILLED.** Structural: `φ` is antipodally even at C19
(`wt(φ)=2`, 0/32 pairs flipped), intrinsic negation is the identity
mod 2 so no odd `F2` labeling exists at any slice, and topological
existence would only re-prove the known dimension count while
leaving arithmetic realisation untouched. Pays 0 toward span gap /
delta_class / spectral tail. Do not re-dispatch as
"Sperner / Ky Fan / ham-sandwich / necklace-splitting /
Lyusternik–Schnirelmann" variants — all share the odd-labeling
hypothesis killed in reasons 1–2.

RESULT swarm117_moonshot69 theory=borsuk_ulam_tucker novel=1 antipodal_pairs_flipped=0/32 oddness_violations=64/64 neg_trivial_mod2=1 verdict=KILLED

## Friction footer

- Friction: distinctness required scanning 62 moonshot titles plus
  theories/theories2 by grep, and moonshots 63–66, 68 were absent
  from `drafts/` at check time, so "distinct from swarm117
  moonshots" is only verifiable against files already landed;
  a parallel lane could in principle have claimed this topic.
- Rule that would help: parent appends each dispatched moonshot's
  one-line title+verdict to a single ledger before launching the
  lane; briefs cite the ledger instead of requiring a directory
  scan, and in-flight claims become visible.
- Friction: HEAD could not be quoted from first-hand check because
  the brief forbids git; sibling-cited `acb792a` may be stale.
- Rule that would help: briefs state HEAD explicitly when they
  forbid git, so lanes don't propagate a possibly stale hash.
