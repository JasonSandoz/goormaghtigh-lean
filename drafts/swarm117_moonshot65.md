# swarm117 lane128 moonshot65 — Kudla arithmetic theta lifting / Borcherds special cycles for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..64,66..77}.md` (present
subset at write time; 60/73/76 absent), `theories-h2.md`,
`master-theory.md`, `drafts/theories/`, `drafts/theories2/` (theories +
B1–B50 range as represented there, incl. theories2/t01 N01–N25).
Grep for `kudla|borcherds|theta lift|arithmetic theta|special cycle`
over those files: **no hits**. Nearest neighbours, all different
mechanisms: moonshot38 level-2 theta/Kummer embedding (finite Heisenberg
representation of J[2], not modular generating series), moonshot47
supersingular/Brandt isogeny graph, moonshot52 Fourier–Mukai, theories2
t07 automorphy/Hilbert modular forms for L(J_t,s), theories2 t01 N13
Euler system/Kolyvagin and N14 parity/root-number (checked and
deliberately not reused), theories2 t19 Chebotarev mod-2 density.
None proposes realising a class on J_t as a Kudla special cycle or
reading it off an arithmetic theta/Borcherds generating series.

## The moonshot

H2 state aimed at: orbit-divisor span gap 1 on t12 (6/7), t17 (4/5),
t18 (10/11), C19 (5/6); one more independent generator per hard slice
is owed, and exhaustive Mumford-box search is the bottleneck.
Curve model: C_t : X^2 = f_t(y), f_t = 4R_{2t}(y) − 3,
R_{2t}(y) = (y^{2t}−1)/(y−1), genus g = t−1, J_t = Jac(C_t).

Claim: in the Kudla program, special cycles Z(m) on an orthogonal
Shimura variety (for a quadratic lattice of signature (2,n)) have a
generating series Σ_m Z(m) q^m that is a modular form (Kudla–Millson /
Borcherds theta lift, arithmetic version: Kudla–Rapoport, Yuan–Zhang–
Zhang). If J_t (with its principal polarisation) lay in such a
PEL/orthogonal Shimura locus, the missing orbit/Selmer class could in
principle be produced as a special-cycle class and its height pairing
read off a Fourier coefficient of a Borcherds product — existence and
independence forced by modularity instead of box enumeration.

Necessary condition, testable cheaply: a PEL/orthogonal Shimura locus
imposes extra endomorphisms (real/quaternionic multiplication, CM, or a
proper factor) on J_t. Equivalently End^0(J_t) ⊋ Q or J_t non-simple,
so the Sato–Tate group is a proper subgroup of USp(2g) and Frobenius
traces a_p(J_t) = p+1−#C_t(F_p) deviate from USp(2g) trace moments
E[(a_p/√p)^2] = 1, E[(a_p/√p)^4] = 3 (g ≥ 2; Wick pairings).
Any nontrivial factorisation J_t ~ A×B forces
E[(a_p/√p)^2] = m_2(A) + m_2(B) ≥ 2 (each simple factor contributes
≥ 1, CM elliptic factor included; isogenous repetition contributes
more). Dimension count points the same way: hyperelliptic locus has
dim 2g−1 inside A_g of dim g(g+1)/2 (t19: 35 inside 171), so a generic
C_t is in no small PEL locus; Kudla needs the opposite of generic.

## Cheap test (run, python3/sympy/numpy, ~1 min)

(1) Frobenius traces for the hard slices, all good primes p < 20000
(disc(f_t) ∤ p; a_p = −Σ_{y mod p} Legendre(f_t(y))):

| t | g | primes p≥1000 | E[a_p/√p] | E[a_p²/p] | E[a_p⁴/p²] |
|---|---|---|---|---|---|
| 12 | 11 | 2093 | −0.079 | 1.047 | 3.424 |
| 17 | 16 | 2094 | −0.041 | 1.010 | 3.054 |
| 18 | 17 | 2094 | −0.080 | 1.056 | 3.205 |
| 19 | 18 | 2094 | −0.028 | 1.006 | 3.023 |

m_2 → 1 and m_4 → 3 as the prime cutoff rises (p≥3 rows: m_2 =
1.083/1.045/1.139/1.033), i.e. exactly the USp(2g) values for a simple
J_t with End^0 = Q, and nowhere near the m_2 ≥ 2 that any proper
factor — the minimum structure a Kudla/PEL realisation needs — would
force. (Statistical evidence for hard t, not a proof of simplicity;
labelled as such.)

(2) Exact corroboration at small t: L_5(T) = ∏(1−α_i T) for J_t
computed exactly from #C_t(F_{5^k}), k = 1..g (Newton identities +
functional equation; a_5 cross-checked by direct Legendre sum):

| t | g | factor degrees of L_5 over Z |
|---|---|---|
| 4 | 3 | [6] irreducible |
| 5 | 4 | [2, 6] |
| 6 | 5 | [10] irreducible |
| 7 | 6 | [12] irreducible |
| 8 | 7 | [14] irreducible |

Irreducible Frobenius polynomial at one good prime proves J_t simple
over Q (a factorisation J_t ~ A×B would factor L_5 in degrees
2dim A, 2dim B) — so for t = 4, 6, 7, 8 there is provably no PEL
factor structure for a theta lift to act on, and t = 5's quadratic
factor at the single prime 5 is the expected occasional accident, not
an elliptic factor (that would split L_p at every good p).

## Verdict

**KILLED.** Structural, not parametric: the Kudla/Borcherds machine
only sees abelian varieties with extra endomorphisms in an orthogonal
Shimura locus; J_t is (exactly at small t, statistically at
t12/t17/t18/C19) simple with End^0 = Q and full USp(2g) Sato–Tate
group, so there is no lattice, no special cycle, and no generating
series to read the missing generator from. Even counterfactually,
arithmetic theta lifting produces Chow/height classes, not a Mumford
(u,v) representative in the 2-Selmer orbit span, and nothing in the
Kudla program is formalised in Mathlib — pays 0 toward span gap /
delta_class / Coleman / saturation. Revival condition: a proof that
some hard-slice J_t has End^0 ⊋ Q or a proper factor, which the trace
moments above say will not come. Do not re-dispatch as
"theta-flavoured" — moonshot38 (level-2 theta) already covers that
word; this was the modular-generating-series mechanism specifically.

## Friction footer

- Friction: distinctness race is real — moonshots 66–77 landed while
  this lane ran, and two first-choice mechanisms (Euler
  system/Kolyvagin, prismatic/syntomic) turned out already taken by
  theories2/t01 N13 and moonshots 72/77 respectively, found only by
  grepping theories2 + sibling files, not from the brief. A
  dispatch-time title/mechanism ledger (as moonshot57's footer also
  asked) would have saved two pivots.
- Friction: no Sage/PARI on PATH, so exact L_p factorisation needed a
  hand-rolled GF(5^k) counter (~80 lines, one irreducible-polynomial
  gcd bug caught by assertion); a shared `drafts/` Frobenius-trace
  utility would make every future Sato–Tate/factor test one import.
- Rule that would help: parent appends each dispatched moonshot's
  one-line mechanism (not just title) to a single ledger before
  launching the lane; briefs cite the ledger.
- No Lean/GHA/git used; only this file written.
