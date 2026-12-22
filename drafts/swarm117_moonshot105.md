# swarm119 lane16 moonshot105 — Bridgeland tilt stability / wall-crossing on J_t as missing-generator producer

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write.
A killed moonshot is not progress: closes=0, δ_paid unchanged,
no span vector produced. H2 remains OPEN.

## Distinctness

Grep `bridgeland` and `stability condition` over
`drafts/theories/`, `drafts/theories2/`,
`drafts/swarm117_moonshot*.md`: **zero hits** (checked this lane).
Adjacent but distinct, already staffed: moonshot52 =
Fourier–Mukai / spherical twists (autoequivalences, not a
stability condition or wall-crossing enumeration); moonshot46 =
Okounkov body / SAGBI semigroup; moonshot38 = level-2 theta /
Kummer embedding; moonshot87 = mirror symmetry / SYZ / HMS
(mentions the mirror side, not tilt stability on J_t as a
producer). B1–B50 (theories + theories2) and swarm117
moonshots 1–93 contain no Bridgeland/tilt-stability item.
Caveat: moonshots 97–104 and 106 were still stubs when checked
(parallel lanes), so distinctness vs those is against their
stub state only.

## Idea (steelmanned)

Context: `C_t: X² = 4R_{2t}(y) − 3`, genus `g = t−1`,
`J_t = Jac(C_t)`. Hard slice C19 (t=19, g=18): orbit-divisor
span 5/6 in the Selmer kernel (kerDim 6), missing functional
`c5+c6=1` (`drafts/swarm116_moonshot_ledger.md`); huge Mumford
boxes already exhausted with hits=0.

Steelman: put a Bayer–Macrì tilt stability condition
`σ_{β,ω}` on `D^b(J_t)`. For an orbit divisor `D`, scan the
walls for `E = O(D)` (or ideal sheaves of orbit points) as
`(β,ω)` varies: at a wall, `E` is strictly semistable and a
destabilising sequence `A → E → B` splits off a factor whose
class could be the missing generator — wall-crossing as a
finite, structured enumeration replacing the exhausted
coefficient boxes. Wilder: nonemptiness of the moduli space
`M_σ(v)` for the Mukai vector `v` encoding the missing
coordinate would *prove existence* of the missing object, and
a rational point of `M_σ(v)` would hand over the generator.

## Cheap test (exact, decisive against the steelman)

Tilt stability data factor through the Chern character.
The central charge `Z_{β,ω}(E)`, tilt slope `ν_{β,ω}(E)`,
heart membership, wall loci, and numerical types of
Harder–Narasimhan factors all depend only on `ch(E)`
(in fact only on its first three numerical components paired
with powers of `ω`). But for any `P ∈ Pic⁰(J_t) = Ĵ_t`,
`c₁(P) = 0` in `H²(J_t, ℚ)`, so `ch(P) = 1` and

    ch(O(D) ⊗ P) = ch(O(D))   for every P ∈ Ĵ_t.

Consequences, computed/checked this lane (python3, EXIT:0):

1. **18-dimensional blindness.** `Ext¹(O(D),O(D)) ≅ H¹(O_{J_t})`
   has dimension `g = 18` at C19: the Pic⁰-twists `O(D)⊗P`
   form an 18-dimensional family with *identical* stability
   data at every `(β,ω)`. No wall, slope, or HN type can
   isolate one member.
2. **2³⁶ invisible twists.** `|Ĵ_t[2]| = 2^{2g} = 2^36 =
   68,719,476,736` twists by 2-torsion line bundles are
   stability-indistinguishable from `O(D)`. The missing
   coordinate `c5+c6=1` is exactly arithmetic mod-2
   (Kummer/Selmer) information: over `ℚ̄` every such `P` is
   2-divisible in the divisible group `Ĵ_t(ℚ̄)`, so the twist
   is invisible even in `Pic(J_{t,ℚ̄})/2`; whether a half is
   ℚ-rational is the Selmer obstruction itself. A geometric
   (ℚ̄) stability datum cannot certify it.
3. **Moduli nonemptiness buys nothing arithmetic.**
   `M_σ(v)` for `v = ch(O(D))` contains the whole Pic⁰ family
   above; its nonemptiness is automatic and selecting the
   ℚ-rational point with `c5+c6=1` from it *is* the original
   saturation/producer problem, restated. Collapse, not a
   shortcut.
4. **No finite wall list helps.** Walls for fixed `v` are
   governed by numerical classes of potential subobjects;
   by (1)–(2) every wall statement is constant along the
   Pic⁰ family, while the target functional is not a
   function of `ch` — so the enumeration cannot terminate
   with the missing vector singled out, at any box size.

## Verdict

RESULT moonshot105 bridgeland_tilt_stability=1 ch_invariant_under_Pic0=1 ext1_dim_C19=18 invisible_2torsion_twists=2^36 missing_c5c6_arithmetic_mod2=1 collapses_to_saturation=1 verdict=KILLED closes=0 delta_paid=0

What would revive it: an *arithmetic* stability condition
whose central charge sees `Pic(J_t)/2Pic(J_t)` or Selmer
classes (not just `ch`) with a wall-crossing finiteness
theorem — no such theory is on the shelf; standard
Bridgeland stability is geometric and provably blind here.

## Friction footer

- Friction: moonshots 97–104/106 are parallel-lane stubs, so
  "distinct from 1–104" could only be verified against titles
  1–93 plus stub files; a same-idea landing in a stub lane
  would duplicate. Rule: moonshot lanes should claim their
  keyword in the stub title immediately (as 1–93 do), so
  distinctness is checkable while lanes run in parallel.
- Friction: first candidate (Pila–Wilkie/o-minimal) was
  already theories2 t01 N08 — caught only by grepping the
  keyword inside file bodies, not titles. Rule: grep bodies
  of theories/theories2, not just headings, before steelmanning.
- Guessed: nothing load-bearing; g=18, kerDim/span/missing
  functional quoted from `swarm116_moonshot_ledger.md`;
  `ch(P)=1` for `P∈Pic⁰` and `dim H¹(O_J)=g` are standard.
