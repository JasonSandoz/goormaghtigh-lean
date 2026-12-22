# Lane125_10 MOONSHOT252 — mod-4 phi-steered coset v-first at C19: KILLED

Verdict: **KILLED** for the searched cosets (exact test
`drafts/lane125_10_moonshot252.py`, log
`drafts/lane125_10_moonshot252.log`, EXIT:0, 264.8s under shared
load). Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap
`c5+c6=1` still missing, `delta_paid=0, closes=0, GRH=1`
(kerDim=6, lane124_2 isoUsed=0). Head verified `d2e1946` at lane
start on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`; shared tree
advanced to `af8df49` during the run, our files disjoint/untracked.
Caps frozen, no Magma, no local Lean, no commit.

Numbering collision, flagged: `drafts/moonshot252.{md,py}` already
exists (extra automorphisms/quotient/Prym, KILLED all t). This lane
was assigned 252 again; the mechanism below is unrelated to that
file. Coordinator should renumber one of them.

## Mechanism (new) and distinctness

`phi(D_u)=c5+c6` is a purely 2-local functional
`a.local_coords(beta)`, `beta=(-1)^m u(theta)` (moonshot239
machinery, imported). **Stage-1 exact finding: `phi(u)` depends
only on `u mod 4`** — exhaustive deg 2,3 over all mod-8 reps
(576 values): phi constant on every mod-4 class (ambiguous 0),
not constant on mod-2 classes (ambiguous 8); plus 40 random
deg≤18 invariance pairs `u vs u+4h`, all equal; controls
`phi(y)=phi(D14)=phi(Phi37)=0`, base span 5/6, `phi=[[0,0,0,0,1,1]]`
asserted. (Checked computationally, not proved; a proof should
follow from beta mod 4 determining the unit coords `a` reads.)

Steering: for `v=1+2w`, factors `u≠y` of `v²−f` divide
`(v²−f)/4 = w²+w−R`, `R=y+…+y³⁷`, so `u mod 4` must divide
`(w²+w−R) mod 4` in `(Z/4)[y]`. Call a pattern `w0 mod 4`
**steerable** if `(w0²+w0−R) mod 4` has a monic divisor pattern
`u0 mod 4` (deg 2..10, `u0(0)` odd) with `phi(u0)=1`; then any
rational factor `u ≡ u0 (mod 4)` from the coset `w ≡ w0 (mod 4)`
automatically raises span. **Blocked** patterns (no such `u0`)
predict all small (deg≤10) factors have `phi=0` — a falsifiable
control on the steering logic itself.

Nearest killed neighbours and difference: 239/241/251 unsteered
v-boxes (ternary / parity-flipped / reciprocal high-support) with
no pattern pre-selection by phi — and mod-2 pattern choice (241)
provably cannot steer since phi is not mod-2 determined; 242
Eisenstein mod-p² sieve (odd p, repunit side, no phi); 244 mod-p
saturation (index bound, not construction); u-first producer
cells (u coefficient boxes, no phi pre-imposition); existing
moonshot252 automorphisms (unrelated). No prior lane uses the
mod-4 dependence of phi.

## Exact kill test

Stage 2: 512 patterns `w0` deg≤7 (all 256 binary + 256 seeded
random mod-4). F2 factorisation of `(w0²+w0−R) mod 2` via GP
(product re-verified in-script on sample), all monic F2 divisors
deg 2..10 with `u(0)` odd, all mod-4 lifts tested for divisibility
in `(Z/4)[y]` by own monic division, phi by cached mod-4
representative. Result: **steerable 265/512, blocked 247/512**;
best pattern `w0=(0,1,0,1,1,1,1,1)` has 17 phi=1 divisor patterns
(min deg 4). So the steering premise is not vacuous: half of all
patterns can in principle produce a raising factor, half cannot
(deg≤10).

Stage 3 cosets `w = w0 + 4w1`, `v=1+2w`, ternary-`w` members
excluded (239 space, already killed), GP batch factorisation of
`v²−f` (RESULT asserted), every distinct factor exact-verified
`u | v²−f` by own division, phi via mod-4 cache, and the
`div(X−v)=0` relation `Σ phi = 0` asserted on **every** group
(16,876/16,876 — validates phi scoring end-to-end):
- Arm A (pre-registered): top steerable patterns + 1 blocked
  control, `w1` ternary deg≤6, reps 0..3 — 5 cosets, 10,931 v.
- Arm B (added after Arm A, disclosed): top-24 steerable + 4
  blocked patterns with `w0(0)=0`, balanced reps `{-2,-1,0,1}`,
  `w1` ternary deg≤4 — 28 cosets. Union with A: **16,876 v**
  (833 duplicates removed).

## Result

```
RESULT lane125_10_moonshot252 patterns=512 steerable=265 blocked=247 cosets=33 tested=16876 nontrivial=16876 distinct_u=16877 raising=0 phi1_big=0 blocked_small_phi1=0 span=5/6->5/6 verdict=KILLED delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=264.8s
```

Why it died: **splitting collapse, not steering failure.** Across
16,876 coset v there is exactly **1 distinct small factor**
(deg 4, phi=0, B-steer) besides `y` and the deg-36/37 cofactor —
versus 239's rich small-factor splitting for ternary `w`. Any
`|w_i|≥2` (forced outside the ternary box by the mod-4 step
`4w1`, even sparse/balanced) essentially destroys small-factor
splitting of `w²+w−R`, same collapse lane124_2 saw for `a>1` and
251 at infinity. The blocked-control prediction held vacuously
(no small factors at all, `blocked_small_phi1=0`), so steering
logic is untested as a producer: it correctly identifies which
patterns *could* raise, but coset members do not split.

Reusable residue (not progress): (i) phi mod-4 lemma (computational)
— any future v-first/u-first lane can score phi from `u mod 4`
alone and can pre-filter patterns: 247/512 deg≤7 patterns are
phi-blocked for deg≤10 factors, so searching them for a small
raising factor is provably (modulo the lemma) futile; (ii) the
height≥2 splitting collapse now has a third independent witness,
arguing against the priced dense height-2 deg6 arm (lane124_2)
without a splitting mechanism. Do not extend coset arms (larger
`w1`, more patterns) — coefficient growth is the obstruction.
Remaining C19 routes unchanged: producer cells, saturation,
Coleman fusion, delta_class formalisation (lane124_delta: t14
2-line `decide +revert` fix still coordinator-owed).

## Friction footer

- Slowed: shared-tree load stretched the run (65.6s Arm-A-only
  first pass → 264.8s full); head moved `d2e1946→af8df49` mid-lane.
  Rule: quote head at start and end; disjoint untracked scope
  made this safe.
- Bug: `Vecrev(factor(Mod(...),2))` transposes the factor matrix;
  fixed by printing per-factor rows from GP. Rule: never parse
  GP matrix prints — emit flat `|`-delimited rows (as 239/251 do).
- Guessed: Arm B added adaptively after Arm A showed splitting
  collapse; disclosed above, both arms reported, no hit claimed.
  The mod-4 phi lemma is exact-checked on the stated sets, not
  proved for all deg — do not cite as theorem without proof.
- Rule: moonshot numbering collided (252 twice). Coordinator:
  assign numbers from a single ledger checked against
  `drafts/moonshot*.md` titles at spawn.
