# swarm104 paper-check 5 — Shafarevich correction c at C13 (light, paper only)

Date: 2026-12-21. Inputs: `drafts/design_delta_class_fix.md` (§0 slack table,
Route 5) and `drafts/swarm103_delta_routes_audit.md` (route 3c). No
git/Lean/heavy/GHA/CAS run. This file authorises nothing and changes no cap.

## Verdict: cited kill

The exact Shafarevich correction terms at C13 give **c = 0**, and the only
cited variant that drops a term gives **c = 1 for a different group** and
still does not pay. The needed refinement is **c >= 2**. Route 5's
relation-rank lane at C13 is therefore dead as a paper route; reopening
would need a field-specific tower-unit computation (below), not a
correction term, and even then the output would be conditional on
2-tower finiteness.

## C13 inputs (repo, not re-derived here)

- Field: degree 25, signature (r1, r2) = (1, 12), root discriminant 67.36,
  computed class group trivial (design §0 table).
- Honest slack **B_C13 = 8** (design §0, sole quotable source). Computed
  contribution is 0, so `delta_class = dim Cl_S(K)[2]_true <= d`, where
  `d = dim Cl_K[2]` is the 2-rank of the class group. Target: `d <= 8`.
- `mu_2 subset K`, `mu_4 not subset K`, one dyadic prime (design Route 5).
- Slot V landed `s = 0`, so no S-quotient shave exists to combine with c
  (design Route 5; swarm103 audit). c must pay alone.

## The cited bound and its exact correction terms

For `G` = Galois group of the maximal unramified pro-2 extension of K,
`d = d(G)` is the 2-rank of `Cl_K` and `r = r(G)` the relation rank
(Hajir–Maire–Ramakrishna, arXiv:2103.09508, introduction). Shafarevich's
bound, as stated e.g. in Mayer, arXiv:1908.01982, Theorem 4.1, is

```text
d <= r <= d + r_unit + theta,
r_unit = r1 + r2 - 1          (Dirichlet unit rank)
theta  = 1 if K contains a primitive p-th root of unity, else 0   (p = 2)
```

Equivalently `0 <= Def(G) := r - d <= dim O_K^x/(O_K^x)^2 = r1+r2-1+theta`
(HMR, arXiv:2103.09508, abstract and introduction). At C13 every term is
forced:

- `r_unit = 1 + 12 - 1 = 12`. No freedom: this is the signature.
- `theta = 1`, because the test is for a primitive **2nd** root of unity
  and `-1 in K` always. `mu_4 not subset K` does not enter the formula;
  there is no `mu_4` correction term to collect.
- The single (totally ramified) dyadic prime does not enter the
  unramified formula either. In the tame variant below, the ramification
  set T must consist of prime ideals **away from 2**
  (Hajir–Maire, *Tamely Ramified Towers and Discriminant Bounds for
  Number Fields—II*, J. Symbolic Computation 33 (2002), 415–423, §2),
  so the dyadic prime cannot be used as the nonempty T that drops theta.

Hence the cited bound at C13 is exactly

```text
r - d <= 12 + 1 = 13,        i.e. c = 0.
```

## Slack comparison (all bounds conditional on finite 2-tower)

Golod–Shafarevich (finite nontrivial 2-group: `d^2 < 4r`, in the
Vinberg–Gaschütz-improved form used in Hajir–Maire II, §2, proof of
Theorem 1) plus `r - d <= M` gives, **if G is finite**,
`d < 2 + 2 sqrt(M+1)`. Against B_C13 = 8:

| c | r - d <= | finite-tower bound on d | vs B = 8 |
|---|---|---|---|
| 0 (cited, exact terms) | 13 | d <= 9 (`2+2sqrt14 = 9.48`) | exceeds by 1 |
| 1 (theta-drop variant, see below) | 12 | d <= 9 (`2+2sqrt13 = 9.21`; d=9: `81 < 4*21`) | exceeds by 1 |
| 2 (needed, not available) | 11 | d <= 8 (`2+2sqrt12 = 8.93`) | meets B exactly |

So even the conditional bound actually in hand, `d <= 9`, misses the
slack by one, and c = 1 would miss by the same one. This is the
pre-registered reading in design Route 5 ("needed r-d <= 11; c=1 is a
kill"), now with the terms cited.

## The theta-drop variant does not rescue c = 1

Hajir–Maire II, §2 defines `theta_{K,T} = 1` if T is empty and K contains
a primitive ell-th root of unity, else 0, for `G_{K,T}` = Galois group of
the maximal ell-extension unramified outside T, T away from ell; then
`r(G_{K,T}) - d(G_{K,T}) <= r1 + r2 - 1 + theta_{K,T}`. Taking T nonempty
(odd primes only) gives `r - d <= 12`, but for the **ray-class** group:
`d(G_{K,T})` is the 2-rank of the ray class group modulo T, not of `Cl_K`.
Since the T-ramified tower contains the unramified tower, `d <= d(G_{K,T})`,
and finiteness of that larger tower would give `d(G_{K,T}) <= 9`, hence
`d <= 9` — the same bound as c = 0, under a stronger finiteness
hypothesis. No c = 1 refinement of the unramified `r - d` is obtained,
and d <= 9 does not pay regardless (table above).

## What c >= 2 would actually require (not a correction term)

HMR (arXiv:2103.09508, Theorem A in the introduction) refine the upper
bound to `Def(G) <= dim O_K^x/(O_K^x)^2 - lambda`, where `lambda` is the
number of independent Minkowski units in the tower `K^H/K`. So a proven
c >= 2 via this route is exactly a proof that `lambda >= 2` at C13.
That is a field-specific statement about units in the unramified tower,
not a signature/root-of-unity/dyadic correction term; no cited source
gives a value of lambda for this field, HMR's exact deficiency formula
is stated under `mu_p not subset K` (false at p = 2, where the beta term
in Theorem A can be nonzero), and HMR record the expectation that the
Shafarevich–Koch upper bound is "almost always" sharp, i.e. lambda = 0
is the expected case, not lambda >= 2. Computing lambda is tower CAS
work of exactly the kind already banned/priced dead in this lane
(design Route 5: no GS CAS slots, `nfhilbert` at P2 e >= 13 banned;
C13 GS slot EXIT:124 @600 undecided, not live). It is not staffed here.

## delta_paid accounting

- `delta_paid = 0` before and after this check. Nothing is paid at C13
  or anywhere else; the GRH label at C13 is unchanged.
- The best bound this lane produces, `d <= 9`, is (i) one over the honest
  slack B = 8, and (ii) conditional on finiteness of the maximal
  unramified 2-tower, which is unproved at root discriminant 67.36.
  It trades GRH for a named finiteness hypothesis; it does not remove
  the label (design Route 5 ceiling).
- Even a hypothetical c = 2 would give only `delta_class <= 8 = B`
  (WEAK, rank-bound only, finiteness-conditional). With B > 0 it would
  not de-condition any Stoll sigma/cond2 row at C13 (design §0 ceiling 1).
- Do not re-staff: Shafarevich correction-term hunting at C13 (terms are
  now cited and sum to 13), theta-drop transfer arguments, or GS CAS
  slots. Remaining C13 delta routes are unchanged from swarm103:
  no certify slot without diag pricing + Jason cap decision, else R6
  labelled fallback at the delta-exhaustion trigger.

## Citations (only sources actually consulted)

- F. Hajir, C. Maire, R. Ramakrishna, *Deficiency of p-class tower groups
  and Minkowski units*, arXiv:2103.09508 — deficiency bound
  `0 <= Def(G) <= dim O_K^x/(O_K^x)^p`, unit-rank evaluation
  `r1+r2-1+delta`, Theorem A (`Def <= unit rank term - lambda`),
  exact-formula hypothesis `mu_p not subset K`, sharpness expectation.
  https://arxiv.org/pdf/2103.09508
- D. C. Mayer, *Harmonically balanced capitulation over quadratic fields
  of type (9,9)*, arXiv:1908.01982, Theorem 4.1 — Shafarevich bound
  `d1 <= d2 <= d1 + r + theta` with `r = r1+r2-1` and theta the
  primitive-p-th-root-of-unity indicator.
  https://arxiv.org/pdf/1908.01982
- F. Hajir, C. Maire, *Tamely Ramified Towers and Discriminant Bounds for
  Number Fields—II*, J. Symbolic Computation 33 (2002), 415–423, §2 —
  `G_{K,T}` with T away from ell, `theta_{K,T}` definition (1 iff T empty
  and primitive ell-th root of unity present), Golod–Shafarevich
  criterion Theorem 1 and its proof inputs.
  https://members.femto-st.fr/christian-maire/sites/members.christian-maire/files/content/fichiers/hajir-maire-journal_symbolic_computation.pdf

RESULT swarm104_paper5_shafarevich_c13 verdict=kill c_standard=0 c_theta_variant=1_group_changed c_needed=2 r_minus_d_hi=13 d_hi_cond_finite_tower=9 B_C13=8 shortfall=1 lambda_needed_for_c2=2 delta_paid=0
EXIT:0

## Friction footer

- Trouble: the design's "exact Shafarevich correction terms" phrasing
  invited hunting for mu_4/dyadic-prime terms that do not exist in the
  formula; theta tests mu_2 only, and the dyadic prime is excluded from
  the tame T by the away-from-2 hypothesis. Rule: quote the formula's
  term list (unit rank + theta) in the brief itself, so paper checks
  evaluate terms instead of searching for new ones.
- Trouble: c units are weaker than s units (c=1 still allows d=9 while
  s=1 would have paid), which the shave table in design Route 5 does not
  make obvious at a glance. Rule: always state the d-bound per c value
  (as in the table above), never a bare shave count.
- Measure: this lane is closed by cited kill; next delta artefacts are
  the D1/D2 decision record or certify slot logs, not further GS sheets.
