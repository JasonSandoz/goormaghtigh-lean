# Immunity mechanism 4c — Cassels–Tate literature check for (I1)/(I2)

Date: 2026-12-20 (H2 swarm67 3/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Literature/paper check only —
it authorises no run, no cap change, and no label change.

Question (from `drafts/immunity_scoping.md` §4c): can
Cassels–Tate (CT) / pairing constraints on the missing
Selmer directions `Q = Sel_true / Sel_c` prove immunity

- **(I1)** `ker σ_true ⊆ ⟨d0⟩`, equivalently (landed rows:
  `ker σ_c = 0`, `σ(d0) ≠ 0`) the induced map
  `Q → F2^{2t+1}/im σ_c` is injective;
- **(I2)** `Y ∩ im σ_true ⊆ {0, σ(d0)}`, equivalently no
  missing direction has `σ(w) mod im σ_c` in either
  forbidden coset `{v, v+σ(d0)} mod im σ_c`,

without computing `Q` / `Cl_S(K)[2]` representatives
(that would be mechanism 4d = certify in different
clothes, scoping §4d) and without Sha[2] input?
Consumers: C13, C19, t10, t11, t12, t14 (scoping §5).
t9 is immunity-impossible and t15–t18 have no `Y` yet;
neither is revived by anything below.

Companions: `drafts/immunity_scoping.md` §2/§4c (statement,
kill-first brief), `drafts/cassels_tate_target.md`
(CT formula shape, PARI feasibility, bridges CT1–CT3 —
this sheet reuses its §0/§2/§4 and does not overturn it),
`drafts/stoll_bypass_design.md` §1/§3 (σ is 2-adic
localisation, cond1/cond2 shapes).

## 0. Verdict: 4c is killed, on paper, in both directions

**No literature lemma links the Cassels–Tate pairing to
σ, and none can be assembled from the standard CT
package: CT data — even the full pairing on `Sel_true`,
granted for free — does not determine (I1) or (I2).**
Three independent kills, any one sufficient:

1. **Wrong quotient (§2).** CT lives on
   `Sha(J)[2]` modulo the divisible part, i.e. on
   `Sel_true` modulo (at least) `J(Q)/2J(Q)`. σ is
   localisation at the single place 2. The pairing is a
   global sum of local terms; no individual local term
   is intrinsic, and the `v = 2` term is a function of
   covering-point choices, not of the coset `σ(w)` or
   of `Y`. There is no term in any CT formula that
   `Y` (2-adic halving data for `Γ = ⟨D0⟩`) could
   appear in.
2. **Countermodels (§3).** Abstract extensions
   `Sel_c ⊂ Sel_true` with identical CT form (on
   `Sel_c` and on `Sel_true`), identical `s_true`,
   rank, and Sha[2]/div accounting, realise
   σ(w) = 0 (I1 fails), σ(w) = v (I2 fails), and
   σ(w) a fresh coset (immune). Hence no argument
   whose inputs are CT values/rank/parity/nondegeneracy
   can conclude (I1) or (I2), at any curve, even
   assuming Sha finite. This is a logical kill, not a
   feasibility complaint.
3. **Circularity / vacuity at the prototype (§4).**
   CT on `Sel_true` needs a basis of `Sel_true`, i.e.
   representatives for the missing directions —
   exactly the `Cl_S(K)[2]` input 4c was supposed to
   avoid. CT on `Sel_c` only is computable-in-principle
   from covering data not in current exports, and at
   C13/t10 (`s = 2`, `d0` in the radical) it is
   **identically zero for trivial reasons**: the one
   experiment 4c could run at the prototype curve
   returns no information at all.

**Queue consequence:** remove 4c from the immunity
mechanism list permanently (scoping §6 step 3 is hereby
discharged as a cited kill, which scoping §4c explicitly
counted as a deliverable). Immunity, if it lives at all,
lives in 4a/4b (Poitou–Tate / allowed profiles — a
different duality input, §5 boundary). CT retains its
separate, already-priced role from
`cassels_tate_target.md`: rank/Sha target count
(`r ≤ s − ρ`) *after* a true Selmer basis exists. It
must never appear in an immunity claim sentence, and
`ρ`/parity must never be quoted as σ evidence.

## 1. The exact lemma 4c would need (and does not have)

For 4c to work, literature would need a statement of
the shape:

> **(Needed, not found, and false as stated.)** Given
> `Sel_c ⊂ Sel_true`, computed `σ_c`, `Y`, and the CT
> pairing restricted to `Sel_c` (the only part not
> requiring missing representatives), every extension
> class `w ∈ Sel_true ∖ Sel_c` compatible with the CT
> pairing satisfies `σ(w) mod im σ_c ∉
> {0, v, v+σ(d0)}` (the `0` clause is I1, the rest I2).

§3 shows the compatibility clause is vacuous for this
conclusion: all three forbidden/allowed σ-values are
compatible with the same CT data. Any true lemma of
this shape must therefore import an extra input that
sees σ or `Q` directly — local-condition structure
(4a), reciprocity profiles (4b), or representatives
(4d). At that point it is no longer a CT mechanism and
must be budgeted under that mechanism's kill test.

## 2. What CT actually sees

Standard package (Cassels; Tate; Poonen–Stoll,
*Annals* 150 (1999) 1109–1149): from
`0 → J(Q)/2J(Q) → Sel_true → Sha(J)[2] → 0`, CT is a
bilinear pairing on `Sha(J) × Sha(J^∨) → Q/Z`,
nondegenerate after quotienting by the maximal
divisible subgroups; via the principal polarisation it
pulls back to `Sel_true × Sel_true → (1/2)Z/Z`, with
radical containing `J(Q)/2J(Q)` and equalling the
preimage of `Sha_div[2]` (equivalently, kernel = image
of `Sel^(4)`, Fisher's formulation). Consequences are
dimension/parity statements only:
`s_true − r = ρ + dim(Sha[2] ∩ Sha_div)`,
`r ≤ s_true − ρ`, `ρ` even — with `s_true = s + q`
itself unknown here, so even the parity conclusion is
about `q` mod 2 at best, never about `σ(Q)`
(`cassels_tate_target.md` §0.2, bridges CT1/CT2 there).

Alternating vs antisymmetric, checked because §4 uses
it: for a general principally polarised abelian variety
CT is only antisymmetric, with obstruction element
`c` (Poonen–Stoll); for a Jacobian it is alternating
when the curve has a rational divisor of degree
`g − 1`. Our curves have the rational point at infinity
(odd-degree model), and `(g−1)·[∞]` is such a divisor,
so **alternating holds here** — but this only sharpens
the kill in §4 (zero diagonal + `d0` radical ⇒ zero
matrix at `s = 2`); the §3 countermodels do not even
need it, since they can be built with zero form, which
is alternating under every convention.

Why σ is invisible: in every explicit formula
(homogeneous-space, Albanese–Picard, Weil-pairing,
visualisation/Brauer–Manin), `⟨α, β⟩_CT` is a sum over
all places of local terms depending on choices of local
points on a 2-covering of `β` (repo shape:
`∏_{P|v}(α, θ_{j,v})_P`, `θ² = u_{j,v}(z)/β_j`,
`cassels_tate_target.md` §2). Changing the local point
changes individual terms; only the total is intrinsic.
The naive pairwise-symbol matrix `∏_v⟨α,β⟩_v` is
identically 1 by Hilbert reciprocity (ibid. §0.1) —
that reciprocity is mechanism 4b's input, not CT's.
And `Y` is not covering data at all: it is the halving
set `q(i(X) + Γ)` in `J(Q_2)/2J(Q_2)` (Stoll Thm 2.1),
an object CT formulas never mention. A pairing that
cannot see `Y` cannot prove a statement whose content
is `σ(w) ∉ Y`-cosets.

## 3. Countermodels: same CT, all three σ outcomes

Fix a consumer curve's landed data: `Sel_c` dim `s`,
`d0 ∈ Sel_c` with `σ(d0) ≠ 0`, `σ_c` injective,
`Y = {0, σ(d0), v, v+σ(d0)}`, `v ∉ im σ_c` cosets as
in scoping §1. Consider abstract one-direction
extensions `Sel_true = Sel_c ⊕ F2·w` (so `q = 1`, which
no δ bound excludes: scoping §3 slack kill) equipped
with:

- CT form: extend the form on `Sel_c` by declaring
  `w` in the radical, `⟨w, ·⟩ = 0`. Accounting:
  declare the radical to be `J(Q)/2J(Q)` (i.e. `w`,
  and whatever part of `Sel_c` was already radical,
  are Mordell–Weil classes; Sha[2]/div is the
  nondegenerate quotient of the `Sel_c` form). This
  satisfies every standard CT axiom: alternating,
  radical ⊇ `J(Q)/2`, nondegenerate on Sha/div,
  `ρ` unchanged, parity unchanged. (Variant with Sha
  finite and rank pinned to 1: add a hyperbolic pair
  `w, w'` with `⟨w,w'⟩ = 1` instead; conclusions
  identical, `q = 2`.)
- σ extension, three ways, all extending `σ_c` and
  landing in `Im δ_2` (choose representatives in the
  effective quotient; if `Im δ_2 / im σ_c` were too
  small to contain a fresh coset, that is the
  unmeasured-dimension problem of scoping §3, which
  hurts immunity, not this kill — the two failing
  options need no fresh coset):
  (a) `σ(w) = 0`: **I1 fails** (`w ∈ ker σ_true`,
  `w ∉ ⟨d0⟩`). Arithmetically: a new MW class locally
  divisible at 2 — exactly what Stoll cond1 exists to
  exclude, and CT does not.
  (b) `σ(w) = v`: **I2 fails**, I1 holds.
  (c) `σ(w) =` fresh coset outside `Y + im σ_c`:
  **immune**.

All three share the same `Sel_c`, `σ_c`, `Y`, CT form
on `Sel_c` *and* on `Sel_true`, `s_true`, `ρ`, rank,
and Sha accounting. Therefore no function of CT data
distinguishes them, and (I1)/(I2) are not consequences
of CT. ∎ (This is a countermodel to the implication,
not a claim that any of (a)–(c) occurs at a specific
curve; ruling out (a)/(b) at a specific curve is
precisely the immunity problem, and it needs 4a/4b/4d
input.)

Note what nondegeneracy *does* force: if `w` maps to a
nonzero class in `Sha[2]/div`, some partner pairs
nontrivially with it. That partner is another unknown
direction or a computed class; either way it constrains
pairing values among unknowns, not `σ(w)`. Isotropic/
lagrangian language for `Sel_c ⊂ Sel_true` (scoping
§4c's hope) is exactly this and nothing more: `Sel_c`
need not be isotropic or coisotropic in any way that
mentions σ, because σ is not part of the symplectic
data.

## 4. Computability: circular on `Sel_true`, vacuous at C13

- **On `Sel_true`:** requires representatives for `Q`,
  i.e. `Cl_S(K)[2]` ideal representatives added to the
  ambient — mechanism 4d, GRH-circular unless certified
  (scoping §4d). Sha[2] input is therefore not an
  accidental gap in 4c; it is the mechanism's domain.
  Scoping §4c's pre-registered kill condition
  ("whether Sha[2] input is required — if yes: dead")
  is met.
- **On `Sel_c`:** not in current exports. Needs local
  covering combinations `e_{j,v}`, Mumford data
  `u_{j,v}`, `w_{j,v} = u_{j,v}(z)/β_j`, and Hilbert
  symbols `(α, θ_{j,v})` with `θ ∉ K` — quadratic
  extensions of degree `2(2t−1)` or hand-rolled local
  sqrt/symbol code; PARI `nfhilbert` does not typecheck
  on `θ` (`cassels_tate_target.md` §2, bridge CT1
  unpinned). Software check, Magma-free constraint
  applied: Magma's `CasselsTatePairing` is documented
  for 2-coverings of an **elliptic curve** (degree-4
  hyperelliptic models mapping to the same elliptic
  curve), in the elliptic-curve Mordell–Weil chapter —
  not for genus ≥ 2 Jacobians, and Jason has no Magma
  licence in any case. PARI/gp has Fisher's method
  inside `ellrank` — elliptic curves again. Published
  Jacobian computations are genus-2 special cases
  (Yan, Richelot isogeny, all 2-torsion rational;
  Fisher–Yan covering models), none covering our
  genus `t−1` Jacobians with `J(Q)[2] = 0`. No
  off-the-shelf route exists, and §3 shows building
  one would buy nothing for immunity.
- **Vacuity at the prototype:** at C13 and t10,
  `s = 2` with basis `{d0, x}`, `d0` radical (global
  point) and alternating diagonal zero force the whole
  CT matrix on `Sel_c` to be `0`. At t11/t14/C19/t12
  (`s = 4,6,6,7`) a nonzero `ρ_c ≤ s−2` is possible in
  principle and would bound Sha/rank *of the computed
  subspace's image* — still no σ content by §3, and
  still not exportable as a statement about `Sel_true`
  without `q`. Do not staff a CT computation as an
  immunity experiment at any consumer curve; the C13
  reading is known in advance to be `0`, and a `0`
  there must not be misread as "pairing constraints
  satisfied, immunity plausible" — it is forced.

## 5. Boundary with 4a/4b (do not re-import CT under PT's name)

Poitou–Tate duality for `J[2]` with *modified local
conditions at 2* (strict: `σ = 0`; relaxed: no
condition) is a genuinely different input from CT on
Sha: Greenberg–Wiles-type formulas relate
`dim ker σ_true`-type quantities to dual Selmer groups.
That is mechanisms 4a/4b, with their own pre-registered
C13 kill test (scoping §6.1–6.2), and this sheet neither
kills nor supports them. The boundary rule: an argument
is 4c (dead) if its pairing is CT on Sha/`Sel_true`;
it is 4a/4b (alive until its kill test) only if it
explicitly modifies the local condition at 2 and
computes/bounds the dual side from exported data.
"Pairing constraints" without that specification
defaults to 4c and is dead on arrival.

## 6. Revival conditions (exhaustive)

4c revives only on a cited theorem that breaks §3 —
i.e. a statement in which σ (localisation at a named
place) or `Y`-type halving data appears as a term and
is constrained by CT values, with hypotheses checkable
from landed exports. By the countermodels, such a
theorem must use input beyond CT axioms (specific
curve/field arithmetic), so in practice revival means
reclassification under 4a/4b/4d with that mechanism's
kill test. Absent that: no CT slot, no CT matrix
export, no `ρ` in immunity sentences, permanently.
CT's rank-target role (`cassels_tate_target.md` §5
gates) is unaffected and remains gated on a true
Selmer basis existing first.

## Sources

- B. Poonen, M. Stoll, *The Cassels–Tate pairing on
  polarized abelian varieties*, Annals of Math. 150
  (1999), 1109–1149 (antisymmetric in general,
  alternating criterion, Jacobian oddness).
  http://www-math.mit.edu/~poonen/papers/sha.pdf
- T. Fisher, *On binary quartics and the Cassels–Tate
  pairing*, ANTS-XV (2022) (CT kernel = image of
  `S^(n²)`, elliptic-curve methods, PARI `ellrank`,
  Yan genus-2 thesis pointer).
  https://people.maths.bris.ac.uk/~jb12407/ANTS-XV/papers/ANTS-XV_fisher.pdf
- T. Fisher, R. Newton, *Computing the Cassels–Tate
  pairing on the 3-Selmer group of an elliptic curve*,
  Int. J. Number Theory 10 (2014) (local/global parts,
  Hilbert-symbol local pairing, Magma implementation
  scope for elliptic curves).
  https://reading-pure-test.eprints-hosting.org/58175/9/ctpairing-ijnt-v2.pdf
- J. Yan, *Computing the Cassels–Tate pairing in the
  case of a Richelot isogeny* (2021) (genus-2,
  split-torsion hypotheses — the Jacobian frontier,
  not our case). https://arxiv.org/pdf/2109.08257
- Magma Handbook, *Mordell–Weil Groups and Descent
  Methods* (`CasselsTatePairing` signature: 2-coverings
  of an elliptic curve). https://docs.magma-maths.org/ArithmeticGeometry/EllipticCurvesOverQAndNumberFields/mordell-weil.html
- M. Stoll, *Chabauty without the Mordell–Weil group*
  (2017) (σ, cond1/cond2, `Y` halving data — no CT).
  http://ftp.mathe2.uni-bayreuth.de/stoll/papers/ratpts-selmer-2016-12-07.pdf
- Repo: `drafts/immunity_scoping.md` §2/§4c/§5/§6,
  `drafts/cassels_tate_target.md` §0/§2/§4/§5,
  `drafts/stoll_bypass_design.md` §1/§3.

## Friction footer

- Trouble: 4c was carried in scoping as "pairing
  constraints on Q" with the hope that isotropic/
  lagrangian restrictions on `Sel_c ⊂ Sel_true` might
  see σ through local Tate duality at 2. They cannot:
  CT is a global sum over covering choices with `Y`
  absent from every formula, its domain is
  Sha[2]/div (so `Sel_true` representatives = 4d
  circularity), at the C13 prototype its computed
  matrix is forced to `0` (`s = 2`, `d0` radical,
  alternating), and §3 countermodels show identical
  CT data with I1 failing, I2 failing, or immunity —
  so even a free, exact CT computation would leave
  (I1)/(I2) untouched. Software hope also fails:
  Magma/PARI CT is elliptic-curve only, Jacobian
  literature is genus-2 special-case, and there is
  no Magma licence regardless.
- Rule: CT/`ρ`/parity never appears as immunity
  evidence; "pairing constraints" claims must specify
  modified-local-condition-at-2 duality (4a/4b, own
  kill test) or be recorded as 4c-dead; a forced-zero
  CT matrix at `s = 2` is never quoted as a satisfied
  constraint; CT computation is staffed only under
  `cassels_tate_target.md` §5 gates (true Selmer
  basis first, rank target only).
- Expected effect: immunity effort concentrates on
  the 4a/4b C13 kill test (scoping §6.1–6.2), the
  only mechanisms that mention σ's local condition;
  no slot is spent computing a pairing whose C13
  value is known in advance and whose best possible
  output cannot distinguish immunity from its failure.
- Guessed: nothing load-bearing. Alternating at our
  curves via `(g−1)[∞]` rational divisor (Poonen–Stoll
  criterion) is used only for the `s = 2` vacuity
  sharpening; the §3 kill uses the zero form and
  survives under antisymmetric-only conventions.
  Not guessed: CT domain/radical, reciprocity
  triviality of naive symbols, Magma/PARI scope —
  read from cited sources and repo sheets.
