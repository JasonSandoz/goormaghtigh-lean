# swarm119 lane1 moonshot94 (retry) — Quantum error-correction decoding (surface-code MWPM / union-find / belief-matching) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write.
A killed moonshot is not progress: closes=0, δ_paid unchanged,
no span vector produced.

## Distinctness

Grep `quantum error|MWPM|minimum.weight perfect matching|
union-find decoder|belief.matching` over `theories-h2.md`,
`drafts/theories/`, `drafts/theories2/`,
`drafts/swarm117_moonshot*.md`: no hits outside this file.
False friends, already staffed/killed and distinct: moonshots
13/14 mention surface code only as fault-tolerance *overhead*
for Grover/Hallgren, never as a classical decoder; moonshots
27/30 = information-set decoding (Prange/Stern/BJMM) of a
general syndrome problem, killed; moonshot24 = belief
propagation, moonshot67 = polar codes, moonshot39/41 =
Reed–Solomon list decoding. None is the graphlike matching
decoder (MWPM / union-find / belief-matching, Dennis–Kitaev–
Landahl–Preskill; Delfosse–Nickerson) whose polynomial-time
guarantee is the whole point here. B1–B50 contain no
QEC-decoder item.

## Idea (steelmanned)

H2 hard slices (t12/t17/t18/C19) sit at orbit-span gap 1:
one missing generator / saturation certificate. Steelman:
cast the search as *decoding*. Variables = Mumford
coefficients `(u,v,w)`, `uv + w² = f_t` (deg `f_t = 2g+1`,
`g = t−1`); checks = coefficient equations plus the linear
F₂ Selmer/local conditions; a candidate generator is a
low-weight "error" whose syndrome (violated checks) the
decoder must explain. Surface-code decoders are the fastest
syndrome decoders known — MWPM and union-find run in
near-linear time on millions of checks — *provided* the
code is graphlike: every variable flips ≤ 2 checks, so
syndrome defects pair up along graph edges. If the Mumford
system were graphlike (or near-graphlike, so belief-matching
could soften the rest), the missing generator would fall out
of a matching instead of a box search, and the same decoder
would certify minimality (no lighter correction) as a
saturation-flavoured certificate.

## Cheap test (exact incidence count, python3, EXIT:0)

Incidence hyperedge of a variable = set of coefficient
equations `eq_k: Σ_{i+j=k} u_i v_j + Σ_{i+j=k} w_i w_j = f_k`
it occurs in, at faithful Mumford degrees (`deg u ≤ g`,
`deg v ≤ g−1`, `deg w ≤ g`):

```
g=5  vars=17 eqs=11 hyperedge min=5  mean=5.65  max=6  graphlike(<=2)=0/17
g=11 vars=35 eqs=23 hyperedge min=11 mean=11.66 max=12 graphlike(<=2)=0/35
g=16 vars=50 eqs=33 hyperedge min=16 mean=16.66 max=17 graphlike(<=2)=0/50
g=17 vars=53 eqs=35 hyperedge min=17 mean=17.66 max=18 graphlike(<=2)=0/53
```

1. **Not graphlike, not near-graphlike.** Every variable
   occurs in ≥ g equations (convolution: `u_i` meets every
   `v_j`), so a single flip toggles ≥ g syndrome bits —
   16–17 at t17/t18 scale, 0% graphlike at every genus.
   MWPM/union-find have no graph to match on; belief-matching
   degrades to belief propagation on a dense hypergraph
   (moonshot24, killed). General hypergraph syndrome
   decoding is exactly ISD/MQ (moonshots 27/30/12, killed):
   the QEC machinery buys its speed solely from the ≤2
   structure that convolution destroys.
2. **Variables are integers, not bits.** Flipping bit `b ≥ 1`
   of `u_i` changes `eq_k` by `±2^b·v_{k−i} ≡ 0 (mod 2)` —
   invisible to any F₂ syndrome; flipping bit 0 gives the
   ≥g hyperedge above. There is no bit-level error model
   for the decoder to decode; carries make the "syndrome"
   over ℤ, where matching is undefined.
3. **Linear part is syndrome-blind.** On the Selmer side
   every kernel vector has syndrome exactly 0 by definition
   (demo: random 6×11 F₂ matrix, |ker|=32, one distinct
   syndrome on ker, namely 0). MWPM on zero syndrome returns
   the empty correction; it cannot rank, select, or certify
   the missing kernel vector — and that kernel is already
   known by linear algebra. The gap is existence/saturation
   of a rational generator, not correction of a noisy
   codeword; there is no noise channel and no planted error.

## Verdict

RESULT moonshot94 qec_mwpm_decoder=1 graphlike_vars=0 hyperedge_min=g integer_not_bits=1 selmer_syndrome_blind=1 collapses_to_isd_mq=1 verdict=KILLED closes=0

What would revive it: a change of variables making the
Mumford system graphlike (each new variable in ≤2 checks)
without blowing up the box — convolution incidence ≥g per
variable says no linear change does this, and a nonlinear
one is the original search in disguise.

## Friction footer

- Friction: "surface code" and "syndrome decoding" greps hit
  moonshots 13/14/27/30, so distinctness needed the narrower
  MWPM/union-find/belief-matching grep plus reading the hits
  (overhead accounting and ISD, not matching decoders).
- Rule applied: write-first-then-fill (skeleton landed before
  the test ran); grep the specific mechanism, not the field
  name, before claiming novelty — and state the collapse
  target (ISD/MQ) in the verdict so the kill is reusable.
