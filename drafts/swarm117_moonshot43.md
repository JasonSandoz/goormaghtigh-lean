# swarm117 lane106 moonshot43 — Lattice sieving / CVP (GaussSieve, BDGL, Babai) on the height / Coleman-log lattice

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
(structural, not computational). No Lean/GHA/git.

## Distinctness

Grep over `drafts/theories/`, `drafts/theories2/`, `theories-h2.md`,
`drafts/swarm117_moonshot*.md` present at HEAD: `lattice siev`,
`gausssieve`, `bdgl`, `closest vector`, `babai`, `voronoi`,
`shortest vector` = **0 hits each**. Nearest neighbours, and why this
is not them: theories2 t17 is certified relation-lattice/**BKZ for
the class group** (delta_class, a lattice we already have a basis
for); moonshot8 is Coppersmith small-root (coefficient lattice of
one polynomial equation); moonshot27/30 ISD decode an F2 code. This
lane is sieving/CVP/SVP as a *producer* of the missing MW generator
and as a 3-saturation primitivity test — different lattice,
different target.

## Idea

Two live debts look lattice-shaped. (i) C19 span is 5/6 in the
computed kernel, span = {c : c4+c5=0} (0-indexed), closing test
c4+c5=1, isoUsed=1/kerDimUpper=7, GRH=1 (swarm116_c19_saturation_next
§1); monic-integer Mumford box territories are exhausted as producer.
(ii) 3-saturation (claim C) is UNKNOWN at every span-full slice
(C13 2/2, t15 5/5, t18 11/11, t17 5/5 computed/iso-gated;
swarm112_saturation_next §1) and is consumed by Coleman fusion.
Hope: put the known orbit divisors in their canonical-height pairing
lattice (or Coleman log-lattice L ⊂ Q_p^g), then (a) run a modern
lattice sieve (GaussSieve/BDGL) or CVP (Babai/Voronoi) toward a
target vector encoding the missing Selmer coset to manufacture a
short — hence small-height, hence findable — representative of the
closing class; (b) read 3-primitivity off shortest-vector / covering
data of L instead of the owed integral-lattice normalisation design.

## Cheap test (exact counts, run this lane)

Sieve cost is a non-issue at every relevant dimension — which is
itself the first warning sign, since the debts are not
compute-shaped:

```
C13 rank               d=2   BDGL_time=2^0.58=1.5   list=2^0.41=1.3   Babai_factor=2
t15/t17 rank           d=5   BDGL_time=2^1.46=2.8   list=2^1.04=2.1   Babai_factor=6
C19 rank               d=6   BDGL_time=2^1.75=3.4   list=2^1.24=2.4   Babai_factor=8
t18 rank               d=11  BDGL_time=2^3.21=9.3   list=2^2.28=4.9   Babai_factor=45
t18 genus/Coleman amb. d=17  BDGL_time=2^4.96=31.2  list=2^3.53=11.5  Babai_factor=362
C19 genus/Coleman amb. d=18  BDGL_time=2^5.26=38.2  list=2^3.73=13.3  Babai_factor=512
crack20 coords [1,1,1,1,1,1]: c4+c5 mod 2 = 0  (in span, as banked)
```

(BDGL time 2^{0.292d}, list 2^{0.2075d}, Babai approximation
2^{d/2}.) Even the ambient Coleman dimension g=18 sieves in
~38 operations. If this route worked it would already be free;
it does not, for reasons no sieve variant touches:

## Why killed

1. **The lattice one can sieve is contained in the wrong coset
   (fatal for (a)).** Sieving/CVP/SVP only ever returns integer
   combinations of the input basis. The only basis on hand at C19
   is the known orbit divisors, whose Selmer coordinates all lie in
   the hyperplane c4+c5=0; the Selmer coordinate map is a group
   homomorphism, so *every* lattice vector — shortest, closest,
   sieved, Babai-rounded — also satisfies c4+c5=0. The closing
   class c4+c5=1 is not far from this lattice; it is not in the
   lattice's ambient coset structure at all. CVP toward a target
   encoding the missing coset has no solution to approximate: the
   obstruction is exact linear algebra over F2, upstream of any
   geometry of numbers. Same argument at any gap-1 slice, and it
   is why box search (which samples *outside* the known span) is a
   producer and lattice reduction on known generators never can be.
2. **The lattice one wants is the unknown (circularity).** Sieving
   the full MW height lattice J(Q)/tors would indeed surface short
   generators — but a basis of that lattice *is* a saturated MW
   basis, i.e. exactly claims A+B+C. We have a sublattice of index
   divisible by 2 at C19 (that is the gap) and unknown 3-part
   everywhere; sieving a sublattice finds short vectors of the
   sublattice, never the missing coset representatives. No height
   Gram matrix for the orbit basis is exported in drafts/ either
   (height-pairing mentions are in theory/audit sheets, no artefact),
   so even the sublattice version owes a CAS export before its
   (useless) first sieve step.
3. **3-primitivity is exact, sieving is approximate (fatal for
   (b)).** Claim C asks whether the Coleman log-lattice index is
   divisible by 3 — a Smith-normal-form / determinant question about
   a d≤11 integral lattice once the normalisation is pinned, i.e.
   already trivial linear algebra. Babai's 2^{d/2} approximation
   (factor 512 at ambient d=18, 8 even at C19 rank 6) cannot decide
   an exact mod-3 index, and exact SVP/CVP answers would still only
   describe the known sublattice (point 1). The owed content per
   swarm112 is the integral-lattice *normalisation design*, which
   no lattice algorithm supplies.
4. **No transfer to the coefficient side.** The Mumford condition
   v² ≡ f_t (mod u) is quadratic in the unknown coefficients, not
   a lattice membership; embedding it as CVP is moonshot8
   (Coppersmith) / moonshot19 (SOS) territory, already tested.
   Sieving adds nothing there: the good-u set is not a lattice, and
   its difference set is not contained in any known lattice of
   dimension ≤18 with a usable basis.

## Verdict

**KILLED.** Lattice sieving/CVP/SVP (GaussSieve, BDGL, Babai,
Voronoi-cell, enumeration — all variants) cannot produce the C19
closing generator (known-generator lattice ⊆ c4+c5=0 hyperplane,
exact F2 obstruction) and cannot decide 3-saturation (exact SNF
question, approximation useless, normalisation is the owed design).
Cost was never the barrier: BDGL at d=18 is ~2^5.3 operations.
Closes = 0; C19 span stays 5/6 (iso-gated, GRH=1), 3-saturation
stays UNKNOWN, delta_paid = 0. Do not re-propose lattice-algorithm
producers on the known orbit basis without a basis that already
contains a vector outside the known Selmer span — at which point
the gap is already closed and no sieve is needed. Sole live
residue: none as a producer; if a height Gram export ever lands for
other reasons, LLL on the orbit basis is a free conditioning check
for Coleman fusion numerics, not a moonshot.

## Friction footer

- Friction: STATUS.md headline (12:15) still quotes gap-1 at
  t17/t18, superseded by swarm112 (t18 11/11, t17 5/5 computed,
  C19 sole gap-1). Distinctness/state had to be assembled from
  swarm112/swarm116 sheets, not the headline. Smallest fix: status
  fold lane to refresh the headline span line; until then moonshot
  briefs should name the sheet they take slice state from (done
  above). 
- Moonshot numbering non-contiguous in drafts/ (33–35, 39–42
  absent at HEAD, presumably in flight); distinctness checked
  against files present + theories/theories2/theories-h2.md greps.
- No Lean/GHA/git touched; only this file written.
