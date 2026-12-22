# Moonshot261 — Frobenius charpoly ℤ-factorisation / Q-isogeny-factor screen (t=17,18,19): KILLED

Verdict: **KILLED**, exactly (`drafts/lane129_moonshot261.py`, EXIT:0,
7.2s in-script). `J_17`, `J_18`, `J_19` are each **Q-simple**: no
Q-isogeny factor `J_t ~ A×B`, no `A^n` decomposition over Q, hence no
quotient-splitting bypass of the C19 gap / Coleman / delta gates.
Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still
missing, `delta_paid=0, closes=0, GRH=1`. No commit/push, no local
Lean, no Magma; only `drafts/lane129_moonshot261.{py,md}` written.
Head verified `8d69180` at lane start.

## Gate and mechanism

Gate: the hard slices are treated as one indivisible rank-5..11
Jacobian. If `J_t ~ A×B` over Q (dim A, dim B ≥ 1), rank/Selmer/
Coleman logs would split over the factors and a low-dimensional
factor would admit quotient descent/Chabauty machinery genus 16–18
does not. Necessary condition: at **every** good prime `p`, the
Frobenius charpoly `P_p(x)=det(x−Frob_p|H¹) ∈ ℤ[x]`, deg `2g`
(`g=t−1`), factors over ℤ with a factor of degree `2·dim A ∈
{2,4,…,2g−2}`, the same degree at every `p`. Contrapositive: one
good `p` with `P_p` irreducible over ℤ proves Q-simplicity.

Pre-registered in script: KILLED iff each `t∈{17,18,19}` has a good
`p≤17` with `P_p` irreducible; LIVE (survives, re-brief) iff some `t`
is reducible at every good `p≤17` with a common nontrivial factor
degree. Sequential search stops at the first irreducible witness —
that single prime is the proof, further primes add nothing.

## Distinctness (grepped first)

`theories2/t20.md` §4.1 proposed exactly this test (design only,
never run); `theories2/t24.md` mentions isogeny factors from
Frobenius polynomials in passing. Moonshots: 249 factored `L_p` only
mod ℓ=3,5 hunting an `F_ℓ` root (1-dim quotient of `J[ℓ]`, different
statement); 247 Richelot pair-partition isogeny; 252 extra
automorphisms/quotient curve/Prym (curve-level); 231/234 mod-2 Galois
image. Grep `Q-simple|simple abelian|isogeny factor` over
`drafts/moonshot*.md drafts/lane12*.md`: empty. No executed
ℤ-factorisation screen before this lane (cf. 253 executing the
proposed-but-unrun root-number test).

## Result

PARI `hyperellcharpoly` (sage-env gp, as 244/249), factorisation
recomputed independently in Python (sympy `factor_list` over ℤ,
multiply-back exact). Every `P_p` used checked: degree `2g`, leading
coeff 1, constant `p^g`, Weil functional equation, and trace against
brute-force `#C_t(F_p)=p+1+c₁`. Controls: product of two quadratics
detected `[2,2]`, irreducible quartic detected `[4]`, mutation
breaks the functional equation.

```
t=17 g=16 p=3 #C=6 c1=2  factor_degrees=[32]   IRREDUCIBLE
t=18 p=3 BAD; g=17 p=5 #C=5 c1=-1 factor_degrees=[34] IRREDUCIBLE
t=19 g=18 p=3 #C=4 c1=0  factor_degrees=[36]   IRREDUCIBLE
RESULT moonshot261 verdict=KILLED slices=[17, 18, 19] pmax=17
  irreducible_witness_p={17: 3, 18: 5, 19: 3} delta_paid=0 closes=0
  grh=1 secs=7.2
EXIT:0
```

## Ceiling — what this does not buy

Q-simplicity only. It does **not** prove geometric simplicity
(factors over a field extension, e.g. Weil restriction, can have
irreducible Frobenius charpoly at a given `p`), does **not** prove
`End(J_t)=ℤ` (real multiplication is compatible with irreducible
`P_p`), and gives no rank, Selmer, saturation, Coleman or delta
progress. It removes one hypothetical bypass — splitting the hard
Jacobians over Q — and nothing else. `closes=0`.

## Friction footer

- Slowed by: PARI `Vec` coefficient order (descending degree;
  moonshot249's "low->high" comment is wrong, its asserts are right)
  and one arithmetic slip in the synthetic control
  (`(1−2T+5T²)(1+3T+7T²)` has `T³` coeff 1, not 29) — caught by the
  control assert on first run, EXIT:1, nothing banked.
- Guessed: nothing load-bearing; irreducibility is exact factorisation
  with multiply-back, charpoly pinned by functional equation +
  constant term + brute-force trace.
- Rule that would help: charpoly lanes should state PARI `Vec` order
  (descending) and whether the polynomial is `det(x−Frob)` or
  `det(1−T·Frob)` in the header; the two conventions differ by
  reciprocation and have now cost two lanes a re-derivation.
