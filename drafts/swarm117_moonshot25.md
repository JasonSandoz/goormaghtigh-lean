# swarm117 lane86 moonshot25 — TMF / elliptic cohomology (chromatic) invariant of C_t / J_t

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script `/tmp/m25_test.py`). **A killed
moonshot is not progress:** H2 OPEN, C19 span 5/6 (missing
functional `c5+c6=1`), delta_paid=0, closes=0, all GRH labels
whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`
(incl. theories2 t01's N01–N25 list), `drafts/batchP*.md`,
`drafts/pdf_breakthroughs.md` (B1–B25), `drafts/b26_*.py`
(B26–B50 headers), and `drafts/swarm117_moonshot*.md`
(1–10, 12–17, 19–21, 23, 24 on disk) for: `TMF`,
`elliptic cohomology`, `chromatic`, `stable homotopy`,
`cobordism`, `Witten genus`, `A-hat`, `Todd genus`,
`characteristic class`, `K-theory`, `topological modular`,
`string orientation`, `MString`. **Zero hits** (the sole
`Pontryagin` hit is Pontryagin *dual* in theories2 t06,
Iwasawa, unrelated). Distinct from theories/B1–B50 and from
swarm117 moonshots 1–24 (square sieve, GA, determinant
method, Vieta, Wagner assembly, affine sieve, CDCL/SMT,
Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL,
quantum ×2, homotopy continuation, ultraproducts,
tensor-network, SOS/Lasserre, Belyi/dessin, digit DP,
arithmetic dynamics, belief/survey propagation): none is a
stable-homotopy / chromatic invariant.

## The moonshot

`C_t : X² = 4R_{2t}(y) − 3` (`X = 2x+1`, genus `g = t−1`;
C19: `g = 18`), Jacobian `J_t`. Hope: a TMF-valued /
elliptic-cohomology invariant — Witten genus / string
orientation pushforward of `J_t` (or `C_t`, `Sym^g C_t`),
or `TMF^*(J_t)` classes — supplies an extra annihilator /
coset-distinguishing invariant beyond the `g`-dimensional
Coleman differential space, e.g. one that sees the C19
missing functional `c5+c6` or pays toward `delta_class`,
the way elliptic cohomology sees arithmetic of elliptic
curves via the moduli stack `M_ell`.

## Cheap test (run, `/tmp/m25_test.py`, EXIT:0)

```text
t=17 g=16 chi(O_J)=0 chi(O_C)=-15 betti_C=(1, 32, 1) betti_J_sum=4294967296
t=18 g=17 chi(O_J)=0 chi(O_C)=-16 betti_C=(1, 34, 1) betti_J_sum=17179869184
t=19 g=18 chi(O_J)=0 chi(O_C)=-17 betti_C=(1, 36, 1) betti_J_sum=68719476736
Todd series: x**6/30240 - x**4/720 + x**2/12 + x/2 + 1 top-deg>0 part at x=0: 0
Ahat series: -31*x**6/967680 + 7*x**4/5760 - x**2/24 + 1 top-deg>0 part at x=0: 0
invariant inputs: g only; t-specific data (f_t coeffs, Selmer c5+c6, delta_class) absent
EXIT:0
```

Why this is decisive, not just suggestive:

1. **Genera vanish.** `J_t` is a complex torus: tangent
   bundle trivial, all Chern/Pontryagin classes `0` in
   positive degree, Chern roots `x_i = 0`. Todd, Â and
   elliptic/Witten genera are the top-degree (`g > 0`)
   component of `∏ φ(x_i)`; every positive-degree monomial
   contains a root factor, so the genus is `0`
   (equivalently `χ(O_{J_t}) = Σ_q (−1)^q C(g,q) = 0`,
   computed above). `J_t` is even string (`p₁/2 = 0`), so
   the TMF pushforward is defined — and is this same `0`.
2. **Everything else sees only `g`.** Any invariant
   factoring through the diffeomorphism / stable-homotopy
   type of `C_t`, `J_t` or `Sym^g C_t` is a function of
   `g` alone: closed orientable surfaces are classified by
   genus (`χ = 2−2g`, Betti `(1, 2g, 1)`), tori by
   dimension (Betti `C(2g, k)`), and Macdonald's formula
   gives `Sym^g C_t` Betti numbers from those of `C_t`.
   Two genus-18 curves with different Selmer groups /
   class-group defects have identical such invariants, so
   no invariant of this type can distinguish the C19
   `c5+c6 = 0` span from a closing `c5+c6 = 1` generator,
   or see `delta_class` / GRH at all. The arithmetic that
   makes elliptic cohomology powerful for elliptic curves
   lives on `M_ell` (moduli, `g = 1`); there is no
   analogous TMF moduli input for a genus-18 Jacobian in
   any usable form.
3. **Scope of the kill.** This kills the topological
   TMF/elliptic-cohomology route as stated. A derived
   *algebraic* TMF of the group scheme `J_t` (spectral
   algebraic geometry) is not ruled out by (1)–(2), but it
   comes with no known map to a Coleman annihilator,
   Selmer coset, or class group, no computable model at
   `g = 18`, and no Lean presence — it is a research
   programme, not a live lane, and pays `0` toward every
   current blocker. Do not staff.

## Verdict

**KILLED.** TMF / elliptic-cohomology invariants of
`C_t`/`J_t` are either `0` (all genera, trivial tangent
bundle) or functions of genus `g` alone (diffeomorphism
type), hence blind to `f_t`'s coefficients, the C19
missing functional, `delta_class`, and GRH. No follow-up
lane; do not install chromatic-homotopy tooling for H2.

```text
RESULT swarm117_moonshot25 tmf_elliptic_cohomology=KILLED genera_J=0 invariant_inputs=g_only c5plusc6_seen=0 delta_paid=0 closes=0 grh=1 EXIT:0
```

## Friction footer

- Friction: the most "powerful-sounding" invariants
  (TMF/Witten genus) collapse fastest here because `J_t`
  is a torus — trivial tangent bundle makes every genus
  `0` before any arithmetic enters. Rule: before proposing
  a cohomology-theory moonshot, check what it evaluates to
  on a complex torus / genus-`g` surface; if the answer is
  `0` or a function of `g` alone, kill it in the brief, not
  after a lane.
- Friction: `Pontryagin` grep hit was Pontryagin dual
  (Iwasawa), a false novelty alarm. Rule: novelty greps
  report the hit's sense, not just the count.
