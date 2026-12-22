# swarm117 lane124 moonshot61 — Delsarte LP / association-scheme bound on the Selmer kernel as a binary code

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m61_test.py`). **A killed moonshot is not progress:**
H2 OPEN, C19 span 5/6 (missing functional `c5+c6=1`, isoUsed=1,
kerDimUpper=7, GRH=1), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..57}.md` (present
subset; 54, 58–60 absent at check time), `theories-h2.md`,
`master-theory.md`, `drafts/theories/` and `drafts/theories2/`
(B1–B50 range as represented there). Grep for
`delsarte|association scheme` = 0 hits in all of those;
`hamming` occurs only incidentally (moonshot36 isometry remark,
moonshot40 transport cost), never as coding theory. Nearest
neighbours, all different mechanisms: moonshot27/30 (information-set
decoding — search for a codeword), moonshot28 (Boolean Fourier /
Goldreich–Levin — heavy-character recovery), moonshot39/41
(Reed–Solomon list decoding), moonshot44 (slice rank). This lane is
the *upper-bound* side of coding theory: Delsarte's linear-programming
bound in the Hamming association scheme, Krawtchouk polynomials and
MacWilliams identities, applied to bound the Selmer kernel itself.

## Idea

The hard slices have span gap 1 (t12 6/7, t17 4/5, t18 10/11,
C19 5/6): known orbit divisors span a hyperplane `S` of the computed
Selmer kernel `K`, and no generator with the missing functional = 1
has been found. Moonshot: view `K ⊆ F2^k` (C19: `k = 6`) as a binary
linear code. If arithmetic (local conditions / reciprocity) forced a
minimum Hamming distance `d ≥ 2` on `K`, Delsarte's LP bound
`A(6, d)` would cap `|K| ≤ 32`, i.e. `dim K ≤ 5 = dim S` — closing
the gap from the other side, by proving the computed kernel is one
dimension too big and the known span already *is* the Selmer group,
with no missing generator needed. Krawtchouk/MacWilliams machinery
might even extract this from the known weight distribution of `S`
alone. Same shape would apply at t12/t17/t18.

## Cheap test (run, `/tmp/m61_test.py`, EXIT:0)

Banked C19 base coords (7 rows, 6 distinct, as in
`drafts/swarm112_crack35_12_7.md` and `swarm117_c19_gap.md`):

```text
base distinct 6 |S| 32 rank 5
S == {c5+c6=0}? True
weight dist S [(0,1),(1,4),(2,7),(3,8),(4,7),(5,4),(6,1)]
weight dist K=F2^6 [(0,1),(1,6),(2,15),(3,20),(4,15),(5,6),(6,1)]
min distance S 1  K 1
weight-1 words in S [e1, e2, e3, e4]  (four of them)
dual S^perp [(0,0,0,0,0,0), (0,0,0,0,1,1)] weights [0, 2]
distinct hyperplane weight-dists under GL(6,2) basis change: 6
  (normal-vector weights 1..6 give 6 different distributions;
   e.g. weight-6 normal: [(0,1),(2,15),(4,15),(6,1)], d=2;
   our weight-2 normal: d=1 as above)
```

## Why it is killed (structural, three independent reasons)

1. **The distance hypothesis is already false in these coordinates.**
   `S` itself — built from known, banked generators — contains the
   four weight-1 words `e1,…,e4`, so `d(S) = 1`, and a fortiori no
   arithmetic argument can force `d(K) ≥ 2` in kernel-basis
   coordinates: it would contradict the known span. With `d = 1`
   the Delsarte bound is `A(6,1) = 64`, vacuous. This is general,
   not C19-specific: in a basis of `K`, `K = F2^k` and a gap-1 span
   is a hyperplane; unless the missing functional is the all-ones
   functional (it is `c5+c6`, weight 2), the hyperplane contains
   weight-1 words. Same obstruction at t12/t17/t18 for any
   missing functional of weight `< k`.
2. **Hamming weight here is not intrinsic.** The coordinates are a
   chosen basis of `K`; `GL(6,2)` basis change moves `S` to any of
   the 63 hyperplanes, with 6 distinct weight distributions and
   minimum distance 1 or 2 depending on the normal vector's weight
   (test above). A bound whose hypothesis (`d ≥ 2`) can be created
   or destroyed by relabelling the basis proves nothing about the
   Selmer group. Delsarte needs a *canonical* coordinate system;
   kernel-basis coordinates are the opposite.
3. **The canonical-coordinate variant collapses to done linear
   algebra.** Embedding Selmer elements by their local signs at the
   places in `S` does give intrinsic coordinates, but there the code
   is *linear*, cut out by reciprocity/local-condition equations —
   and for a linear code Delsarte/MacWilliams is exactly the dual
   code: `S^⊥ = {0, 000011}` (test above) is precisely the
   annihilator mask 48 already computed in `swarm117_c19_gap.md`.
   Extracting `dim ≤ 5` would need a proven minimum-distance lower
   bound in that embedding, and none exists: local conditions are
   linear equations, not weight restrictions, and a global point
   can be locally trivial at most places. For ambient length `n`
   large, `A(n,d) < 64` needs `d` a constant fraction of `n`
   (Plotkin regime), which no local-condition argument supplies.

Direction-of-inequality footnote: even a successful Delsarte bound
would not produce the missing generator; it would contradict the
computed (GRH-conditional) kernel dimension. The gap is a
missing-generator / kernel-sharpness question, and coding-theory
upper bounds have no purchase on either side of it.

## Verdict

**KILLED.** Structural: minimum distance 1 already inside the known
span, Hamming weight basis-dependent in kernel coordinates, and the
intrinsic-coordinate version is MacWilliams = the annihilator
computation already banked. Pays 0 toward span gap / delta_class /
spectral tail. Do not re-dispatch as "Krawtchouk / MacWilliams /
LP-bound / association scheme" variants; ISD (27/30) and RS list
decoding (39/41) remain the (already killed) search-side coding
lanes, distinct from this bound-side one.

## Friction footer

- Friction: distinctness again required scanning 50+ moonshot titles
  plus theories/theories2 by grep, and moonshots 54, 58–60 were
  absent from `drafts/` at check time, so "distinct from swarm117
  moonshots" is only verifiable against files already landed.
- Rule that would help: parent appends each dispatched moonshot's
  one-line title+verdict to a single ledger before launching the
  lane; briefs cite the ledger instead of requiring a directory scan
  (same friction as moonshot57 — still unfixed).
- No Lean/GHA/git used; only this file written.
