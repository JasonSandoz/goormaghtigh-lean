# swarm119 moonshot146 (swarm117 series) — Galois representation theory / isotypic projection (character theory, Maschke averaging) for the missing generator

Status: **KILLED (cheap, structural + exact toy).** No Lean/GHA/git.

## Target recap (self-contained)

Hard slices (t17, t18, C19) have orbit-divisor span gap 1: known
Galois-orbit divisors span a codimension-1 subspace $W$ of the
relevant $\mathbf{F}_2$-Selmer/kernel space $V$ (dims $4/5$, $10/11$,
$5/6$ resp.), and one further generator — a discrete
$\mathbf{F}_2$ vector outside $W$, equivalently a Mumford pair
$(u,v)$, $u\mid v^2-f_t$, surviving all prime screens — is missing.
Any moonshot must *produce* a vector outside $W$ (or prove none is
needed), not merely re-encode known data.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–145: all
`drafts/swarm117_moonshot*.md` titles and `drafts/theories{,2}/`
titles checked, and `grep -Ril "isotypic|Maschke|character theory"`
over all `drafts/**/*.md` returns only this file (the one
"Schur" hit elsewhere is Schur *numbers*, moonshot7's SAT
combinatorics). Nearest neighbours, all different mechanisms:
142 Frobenius-twisted orbit divisor (one Frobenius element +
norm-residue pairing, not the full group algebra / character
decomposition), theories2 t19/t25 Chebotarev density and
$H^1$ bounds (counting/bounding, no isotypic projector),
88 Gowers uniformity and 28 Walsh spectrum (Fourier on the
*box*, not a Galois-group representation), 74 matroid basis
exchange (no group action). None decomposes $V$ under
$G=\mathrm{Gal}(K_t/\mathbf{Q})$ or averages over $G$. This lane
does, and kills it.

## The moonshot (steelman)

$W$ is spanned by full Galois orbits, so $W$ is $G$-stable and $V$
is an $\mathbf{F}_2[G]$-module. Decompose $V$ into isotypic
components via character theory: the central idempotents
$e_\chi=\frac{\chi(1)}{|G|}\sum_g\overline{\chi(g)}\,g$ project onto
each irreducible type. The known span $W$ should occupy some
isotypic components; the missing direction, living in the
1-dimensional quotient $V/W$, should be isolated by the projector
for whichever character occurs in $V$ but is underrepresented in
$W$. Apply that projector to a seed divisor (or to the orbit
divisors themselves) and read off a vector outside $W$ — a
canonical, search-free producer of the missing generator, with
multiplicities certified by character inner products
$\langle\chi_V,\chi\rangle$ computed from Frobenius traces.

## Cheap test (run, python3, seconds, EXIT:0)

Exact toy: $G=C_2$ acting on $V=\mathbf{F}_2^2$ by swap
$g(x,y)=(y,x)$, $W=\mathrm{span}\{(1,1)\}$, codimension 1,
$G$-stable — the minimal model of the gap-1 situation. Output:

```
G-stable lines: [[(0, 0), (1, 1)]]        # only W itself
all 4 elements of F2[C2] map W->W: OK
image(I+g)= [(0, 0), (1, 1)] = W; rank 1, not a projector onto a complement
sign vector (1,-1) mod 2 = (1, 1) in W: True
EXIT:0
```

Three independent obstructions, each general (not toy-specific):

1. **Projectors cannot leave $W$ (circularity).** Every isotypic
   projector, if it exists at all, is an element $P\in\mathbf{F}_2[G]$
   (resp. $F[G]$ after scalar extension), i.e. a polynomial in the
   group action. Since $W$ is $G$-stable, $P(W)\subseteq W$
   (verified for all 4 elements of $\mathbf{F}_2[C_2]$ above).
   So projecting any *known* divisor stays in the known span, by
   construction. Projecting a vector outside $W$ would work —
   but producing such a vector is exactly the missing-generator
   problem. Representation theory is a linear operator on data
   one must already have; it is not a producer. (If $W$ were
   *not* $G$-stable, applying $g\in G$ to known divisors could
   leave $W$ — but that is just orbit completion, the existing
   orbit-divisor route itself, and the gap-1 statement already
   says full orbits span only $W$.)
2. **Maschke fails at 2, exactly where we live.** The averaging
   projector $\frac1{|G|}\sum_g g$ and the idempotents $e_\chi$
   require dividing by $|G|$, which is even ($G$ for the hard
   slices has order divisible by 2 many times over), so they do
   not exist over $\mathbf{F}_2$; $\mathbf{F}_2[G]$ is not
   semisimple and $V$ need not split as $W\oplus(\text{complement})$
   as $G$-modules. Toy: the only $G$-stable line is $W$ itself,
   so *no* $G$-stable complement exists, and the unnormalised
   average $I+g$ has image $=$ kernel $=W$ — it annihilates the
   missing direction instead of isolating it. Character inner
   products $\frac1{|G|}\sum_g\chi_V(g)\overline{\chi(g)}$ hit the
   same division-by-even wall, so even the *multiplicity
   bookkeeping* is unavailable mod 2.
3. **Lifting to characteristic 0 collapses back into $W$.**
   Over $\mathbf{C}$ the toy splits as trivial $\oplus$ sign, and
   the "missing" sign component is spanned by $(1,-1)$ — which
   reduces mod 2 to $(1,1)\in W$. This is the general phenomenon:
   distinct characteristic-0 isotypic components whose characters
   agree mod 2 (e.g. trivial vs sign, since $-1\equiv1$) become
   indistinguishable over $\mathbf{F}_2$, and their projectors
   either fail to reduce (denominators) or reduce to operators
   preserving $W$ (point 1). Consistently, the quotient $V/W$ is
   a 1-dimensional $\mathbf{F}_2$-representation, and
   $\mathbf{F}_2^\times=\{1\}$, so it is necessarily the *trivial*
   representation: the missing direction carries no character
   label that could single it out. There is nothing for character
   theory to aim at.

## Verdict

**KILLED.** Isotypic projection is an $\mathbf{F}_2[G]$-operator,
hence preserves the $G$-stable known span $W$ and cannot produce
a vector outside it from known data (circularity); the averaging
idempotents do not exist mod 2 since $2\mid|G|$ (Maschke failure,
no stable complement even in the minimal toy); and the
characteristic-0 decomposition collapses mod 2 into $W$, with the
gap-1 quotient forced to be the trivial representation, carrying
no distinguishing label. No producer, no new constraint, nothing
to formalise. Salvage: none — $G$-stability of $W$ is already
implicit in "orbit span". Do not revisit via Brauer characters,
decomposition matrices, or modular representation theory of
$\mathbf{F}_2[G]$ (blocks/Ext$^1$ between $W$ and $V/W$): points
1 and 3 are representation-theoretic facts about *any* such
operator, and Ext classes classify extensions of known data
rather than exhibiting a Mumford pair. The missing generator must
come from arithmetic input outside the span (a new divisor, a
screen survivor), not from reorganising the span.

## Friction footer

- Friction: moonshots 142–145 were still title-only stubs when
  checked, so distinctness against the most recent numbers rests
  on titles plus a full-drafts keyword grep
  (`isotypic|Maschke|character theory` → only this file), not on
  bodies. Smallest fixing rule (repeat of moonshot140's): keep a
  one-line-per-moonshot title registry so distinctness is O(1)
  and stub bodies stop being a blind spot.
- Rule applied: wrote this file's title first, then filled it;
  grep-checked all prior titles before choosing the mechanism.
- No Lean/GHA/git run, per brief; cheap test is pure
  python3/exact $\mathbf{F}_2$ arithmetic, seconds, EXIT:0.
