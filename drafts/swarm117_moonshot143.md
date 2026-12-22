# swarm119 moonshot143 (swarm117 series) — Jones subfactor / planar-algebra index quantization (Temperley–Lieb, group–subgroup) for the missing generator

## Target

The last orbit-span gap: known span is full at C13 (2/2) and t15 (5/5),
gap 1 on t17 (4/5), t18 (10/11), C19 (5/6), t12 (6/7); saturation /
Coleman fusion still owed. Question: can subfactor index quantization
force the missing generator (or force saturation of the known span)?

## Distinctness

Checked titles of swarm117 moonshots 1–142 and grepped
`theories-h2.md` + `drafts/theories2/` for
subfactor / planar algebra / Temperley–Lieb / Jones index: no hits.
Nearest neighbours are different objects: moonshot80 (knot/Heegaard
Floer d-invariants of a branched cover — topology of a 3-manifold, no
index quantization), moonshot59 (Kasteleyn dimer / Arf sign),
moonshot115 (Yang–Baxter / six-vertex — integrable lattice model, not
a subfactor constructed from the descent data), moonshot136
(ZX-calculus diagrammatic rewriting). Note the 132/133 abstract-
interpretation collision: this lane deliberately avoids that area.
No B1–B50 overlap found by the same grep.

## The moonshot

Jones index theorem: a subfactor N ⊂ M of II₁ factors has index
[M:N] ∈ {4cos²(π/n) : n ≥ 3} ∪ [4, ∞), i.e.
1, 2, 2.618034…, 3, 3.246980…, 3.414214…, …, → 4, then continuous.
Hope: encode the 2-descent / halving tower of J_t (the saturation
question: is the known orbit span saturated, is there P with 2P in
the span, is there one more generator?) as a bimodule category /
planar algebra, so that a saturation defect would appear as an index
in a forbidden interval — e.g. strictly between 2 and 2.618034… —
and quantization would rule the defect out, closing the gap-1 slices
without finding the generator explicitly.

## Cheap test (run, seconds, pure Python)

1. Tabulate the quantized values (above): 1, 2, 2.618034, 3,
   3.246980, 3.414214, 3.532089, 3.618034 for n = 3…10.
2. Enumerate the natural constructions from arithmetic data and
   compute their indices:
   - Group–subgroup subfactor R^G ⊂ R^H: index = [G:H] ∈ ℤ.
   - Representation / fusion category of a finite group or of the
     finite étale algebra behind J_t[2] as an 𝔽₂[G_ℚ]-module:
     Frobenius–Perron dimension = dim_ℂ of the algebra = an integer
     (for Rep(G) it is |G|); halving-type defects give 2^r
     (1, 2, 4, 8, 16, 32, 64 for r = 0…6), all already in the
     allowed set and already known from kerDim.
3. Invariance check: any construction factoring through J_t[2] (or
   any fixed finite quotient of the descent data) has identical
   input whether or not the extra Mordell–Weil generator exists —
   the curve, its 2-torsion Galois module, and kerDim do not change
   when the known span is enlarged by the missing point. Hence its
   index cannot distinguish "span saturated / gap closed" from
   "generator still missing".

## Verdict: KILLED (cheap, structural)

- Quantization only bites for non-integer index < 4. Every
  subfactor/planar algebra constructible functorially from the
  finite descent data (finite group, finite étale algebra, J_t[2])
  has integer index / integer FP-dimension, landing in the allowed
  set automatically — no forbidden interval is ever approached, so
  no saturation defect is excluded.
- Getting a non-integer index requires importing extra structure
  (a quantum group at a root of unity, a chosen TQFT/modular
  category) that is not in the arithmetic data. The resulting
  invariant then depends on that arbitrary choice, not on the
  Selmer class, and by the invariance check above it is blind to
  exactly the thing we need: existence of one more rational point.
- Feeding the full J_t(ℚ) / known span in as input instead is
  circular: saturation of that span is the open question.
- No computation on t12/t17/t18/C19 can revive this: the obstruction
  is at the level of what the invariant can see, before any numbers.
  Do not spend a slot on planar-algebra formalisation.

Residual value: none for H2. (Index quantization remains a real
constraint in settings with genuinely non-integer FP-dimensions;
2-descent data never produces one.)

## Friction footer

- Friction: first candidates (motivic integration/Denef–Loeser,
  anabelian geometry) turned out to already appear in
  `theories-h2.md` / B-series material despite not being moonshot
  titles — title-only distinctness checks are insufficient.
- Rule applied: grep the B-series/theories files for the candidate's
  key terms, not just moonshot titles, before writing. That check
  (seconds) is what cleared subfactor/planar algebra as genuinely
  new. Also noted the 132/133 abstract-interpretation collision and
  stayed away from program-analysis-flavoured ideas.
- No Lean, no GHA, no git touched, per brief.
