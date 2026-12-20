# Annihilator rows without MW generators, rank > 1 — design

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean run, no git, no heavy CAS. Uncommitted until walls finished.
Context: `drafts/coleman_c7_data_spec.md` (rank 1 template),
`drafts/coleman_p3_redesign.md` §3/§6 (generator import is the
C13/C19 dependency), `drafts/rank_lower_bound_c7.md`,
`drafts/wall1_c13_selmer_pipeline.md`,
`drafts/wall1_c19_selmer_pipeline.md`, `h2_coleman_exact3_bridge.lean`
(`AnnihilatorCert`, `ColemanLogCert`, C1 `annihilator_vanishes`),
`h2_coleman_p3_bridge.lean`.

## 0. Headline

1. **Selmer basis alone does not give annihilator rows.** A
   2-Selmer class has no Coleman log vector: a local lift to
   `J(Q_p)` is defined only up to `2J(Q_p)`, so its log is
   defined only up to `2·log J(Q_p)`. At the p = 3 prime of
   the redesign, 2 is a unit, so the ambiguity is the whole
   log lattice — the "log matrix of a Selmer basis" is
   meaningless there. At p = 2 the ambiguity is `2·(lattice)`,
   so a Selmer log mod 2 is meaningful, but that is exactly
   Stoll's halving/q formalism (§5), not a log matrix.
   Any export claiming `logMatrix` rows from Selmer classes
   at p = 3 is false data; do not build it.
2. **What is actually needed is weaker than MW generators:**
   a subgroup `H ⊆ J(Q)` of finite index (equivalently
   `rank H = rank J(Q)`), because annihilators depend only
   on the `Q_p`-span of `log J(Q)`. Saturation/index data
   matter only mod `p^prec` (§4), not for the span.
3. **Cheapest sufficient certificate:** find `s` independent
   divisor classes, where `s = dim Sel^(2)` from Wall 1.
   Then `rank = s`, `Sha[2] = 0`, `H` finite index, done.
   C13 needs 2 more independent classes beyond `D0`
   (s = 3 expected); C19 needs 5 more (s = 6 expected).
   If search stalls below `s`, the gap is either Sha[2]
   (attack by Cassels–Tate pairing, §3.3) or generator
   height (attack by descent-guided search, §3.1–3.2).
4. **Bypass exists:** Stoll's Chabauty without the MW group
   (§5) uses only the 2-Selmer group, the known subgroup
   `Γ = ⟨D0⟩`, and 2-adic halving. Its conditions are
   testable from Wall 1 output. It does not produce
   annihilator rows; it replaces the Coleman step. Keep as
   parallel gate, not primary, because its Lean bridge is
   a new labelled structure, whereas rows feed the checked
   `h2_coleman_p3_bridge.lean` shape.

## 1. The exact gap, per curve

Setup (all `C_t : x^2+x = y+...+y^(2t-1)`, genus `g = t-1`,
`J(Q)[2] = 0` by irreducibility, `D0 = [(0,0)-∞]`,
`δ(D0) = -z` non-square, so `rank ≥ 1`):
`1 ≤ rank r ≤ s := dim Sel^(2)`, annihilator space
`A = (log J(Q) ⊗ Q_p)^⊥ ⊆ Q_p^g`, `dim A = g - r ≥ g - s`.
Exact-3/p3 assembly consumes only: ≥ 2 exported rows,
independent mod p (minor det prime to p), `ortho_mod`
against exported log rows, lead gate on one row, and C1
carrying "rows annihilate all of `J(Q)`". C1 is false if
rows merely annihilate a subgroup `H` of infinite index.

| curve | g | s (expected) | r range | dim A ≥ | extra indep. classes needed |
|---|---|---|---|---|---|
| C7 | 6 | 1 | 1 | 5 | 0 (D0, done in design) |
| C13 | 12 | 3 | 1..3 | 9 | ≤ 2 |
| C19 | 18 | 6 | 1..6 | 12 | ≤ 5 |
| Branch A t | t-1 | ? | 1..s | g-s | s-1 |
| Zone t=5 | 4 | ? (rank 2 prose) | ? | ? | ? |

Note the slack: annihilator dimension is large. The problem
is never row count; it is certifying that exported rows lie
in the true `A`, i.e. that the log rows they annihilate
span `log J(Q) ⊗ Q_p`. Two failure modes, both silent:
(i) `H` infinite index ⇒ exported rows ⊋ A, C1 false;
(ii) `H` finite index but index divisible by p ⇒ rows
correct over `Q_p` but `ortho_mod`/lead congruences
computed against `H`-logs need not hold for true
generators, and primitivised rows can be p-divisible in
the true annihilator lattice `A ∩ Z_p^g` (§4).

## 2. Why "Coleman log of Selmer basis" does not work

Let `α ∈ Sel^(2) ⊆ K*/K*2` (S-unit representative from
Wall 1 export). Locally at p, `α` is in the image of
`δ_p : J(Q_p)/2J(Q_p) → K_p*/K_p*2`, so lifts
`D_p ∈ J(Q_p)` with `δ_p(D_p) = α` exist, unique up to
`2J(Q_p) + J(Q_p)[2]`. Hence `log D_p` is defined up to
`2·log J(Q_p)`. The log lattice `log J(Q_p)` has finite
index in `Z_p^g` (dual basis conventions aside), so:

- p = 3: ambiguity `2·log J(Q_3) = log J(Q_3)` up to finite
  index prime to 3. No information. Kernel of a matrix
  built from arbitrary lifts is an artefact of lift choices.
- p = 2: ambiguity is `2·log J(Q_2)`, so `log D_2 mod 2`
  is well defined given α. This gives annihilator rows
  mod 2 only — enough for a lead gate in principle, not
  for `ortho_mod` at `prec = 24`, and the p = 2 Coleman
  tooling gap (spec §0.1) remains. The correct packaging
  of the mod-2 information is Stoll's q-map (§5).

Height-pairing variant: the Nekovář/Coleman–Gross p-adic
height pairing extends to Selmer classes (that is the
input to quadratic Chabauty), giving a symmetric matrix
on `Sel^(2)`. Its kernel is related to Sha/radical, not
to `A ⊆ Q_p^g`: heights pair classes with classes, they
do not produce differentials. Quadratic Chabauty would
replace the whole Coleman bridge (new labelled fields,
Néron–Severi rank of J presumably 1, so no dimension gain
over classical since `r ≤ s ≤ g-2` already). Not a route
to rows; do not staff unless classical + Stoll both fail.

Conclusion: rows require actual divisor classes (or the
Stoll bypass). Descent's job is to *find* those classes
and to *certify* finite index.

## 3. Descent generators: finding independent classes

### 3.1 Point/divisor search on C_t (first, cheap)

Rational points give classes `[P-∞]`; only `∞, (0,0),
(0,-1)` known, all in `⟨D0⟩`. Search `y = a/b` small
height: `f_t(y)` must be a square times denominator
factors. Expected yield beyond D0: low (points are what
H2 says barely exist), but a single extra point is a
free independent class candidate. Budget: hours, exact
rational arithmetic, record height bound searched.
Independence test for any found class: descent image
`δ(D) ∈ Sel^(2)` coordinates in Wall 1 basis (F2 linear
algebra), or height-pairing determinant ≠ 0, or log
matrix minor ≠ 0 mod p. Descent coordinates are cheapest
and reuse Wall 1 export.

### 3.2 Homogeneous-space / Mumford divisor search (main route)

Each Selmer basis class `α_i` (S-unit representative
`a_i ∈ K*` from Wall 1) defines a 2-covering; a rational
point on it is a divisor class `D` with `δ(D) = α_i`.
Schaefer form: for `D = Σ(P_j) - d·∞`, Mumford pair
`(u, v)`, `u` monic degree `d ≤ g`, `v^2 ≡ f_t mod u`,
and `δ(D) = ∏ (z - y(P_j)) = u(z)` up to squares and the
pinned normalisation factor (sign/leading-coefficient
convention must be imported with Wall 1 normalisation
declaration; `δ(D0) = -z` is the calibration: `u = y`
gives `u(z) = z`, so the factor is `-1` in repo
convention — verify, do not assume).

Search: monic `u ∈ Z[y]`, degree `d = 2..g`, coefficients
bounded by height `B`; test (i) `u(z)/a_i` is a square in
`K*` up to the normalisation factor — via Wall 1 ambient
coordinates: compute class of `u(z)` in `U_S/U_S^2`
coordinates and compare with `α_i` (F2 vector equality);
(ii) `f_t mod u` is a square in `(Q[y]/(u))*` — solve
`v^2 ≡ f_t (mod u)` by CRT/factorisation of u, Hensel.
Order matters: test (i) first, it is F2-linear and kills
almost all u. Equivalent formulation as norm equation:
`a_i = c · u(z) · β^2`, `β ∈ K*`, is the homogeneous
space; solving it directly (S-unit equation in K) is
PARI/Magma territory, degree 25/37 — search over u is
the elementary substitute and its completeness is only
up to height B. Record B; failure to find is not proof
of Sha.

Practical scaling: coefficient box `(2B+1)^d` explodes;
use lattice/LLL reduction on the condition that `u(z)`
has prescribed S-unit square class: valuations of `u(z)`
at S-primes are constrained mod 2 by `α_i`, which is a
set of congruence conditions on coefficients of u modulo
prime ideals — sieve u by those congruences first, then
test (ii). This is the same shape as the Wall 1 local
matrices; reuse their prime-ideal data. Gate: implement
for C13 (d ≤ 12, need 2 classes) before C19 (d ≤ 18,
need 5). If C13 search at modest B finds nothing, that
is evidence for Sha[2] ≠ 0 or large generator height —
go to §3.3 before raising B blindly.

Tooling note: Magma `RankBounds`/`TwoDescent` returns
Selmer generators and, when points are found, MW
generators with saturation; Sage has hyperelliptic
Jacobian arithmetic but no general 2-descent generator
search at genus 12/18. Magma access is the single
biggest accelerator here (see `drafts/sage_availability.md`
recommendation to ask Jason); design above assumes
PARI + Python only.

### 3.3 If rank < s: Cassels–Tate / visualisation

`dim Sha[2] = s - r` (J[2]=0). Cassels–Tate pairing on
`Sel^(2)` has kernel = image of `J(Q)/2J(Q)` (mod Sha
divisible part); computing its matrix (local Hilbert
symbols of Selmer representatives — same `nfhilbert`
machinery as Wall 1 local rows) gives `r = rank of
pairing` if pairing is alternating and Sha[2] is
exactly the radical. Then target count drops from s to
r, and §3.2 search only needs r classes. Also
visualisation (Fisher): realise Selmer classes in a
larger abelian variety where they become points, pull
back. Both are labelled-theory imports for Lean (C1
span claim), same status as rank bound itself.
Pre-register: compute CT matrix as soon as Selmer basis
exports land, before generator search, since it sets
the target count and may already prove `r = s`
(pairing rank s, s odd/even constraints: s - r even
expected by parity conjectures — do not use as proof).

## 4. Saturation: what index data rows actually need

Given independent classes generating `H`, `rank H = r`
certified (§3 count or CT), `H` has finite index in
`J(Q)/tors`. For annihilator *span* nothing more is
needed. For exported congruences:

- `logMatrix` rows are logs of H-generators; rows
  annihilating them mod `p^prec` annihilate `log J(Q)`
  over `Q_p`, but a row primitive mod p against H-logs
  may satisfy `a·log D ≡ 0 mod p^prec` for all
  `D ∈ J(Q)` only after dividing by index factors:
  if `D = (1/m)Σ n_i D_i`, `a·log D = (1/m)Σ n_i
  (a·log D_i)`, so `ortho_mod` at prec needs
  `v_p(m) = 0` or prec reduced by `v_p(m)`, or rows
  scaled by `p^{v_p(m)}` (killing lead gate if lead
  coefficient becomes 0 mod p).
- Therefore certify **p-saturation** of H for p = 3
  (and p = 2 if that bridge revives): H is p-saturated
  iff no `D ∈ J(Q) \ H` with `pD ∈ H`. Tests:
  (a) index bound via height regulator: `det height
  pairing on H` vs regulator lower bounds — analytic,
  labelled, hard at genus 18;
  (b) ℓ-descent saturation: for ℓ = p, compute
  `Sel^(p)`-style obstruction or division-point search
  on homogeneous spaces for `p`-covering — expensive;
  (c) descent-image saturation at ℓ = 2 is free from
  Wall 1: if found classes' δ-images span `Sel^(2)`
  (count = s case), then `J(Q)/2J(Q)` is spanned, i.e.
  H is 2-saturated up to Sha[2]=0 conclusion; for
  p = 3 no such free lunch.
- Pragmatic export rule: state `index_p_part` as
  CERTIFIED-1 / BOUNDED / UNKNOWN in provenance; if
  UNKNOWN, export rows at reduced prec and treat lead
  gate as conditional on 3-saturation, named in C1
  header. Never silently primitivise log rows per
  generator (redesign §3 step 2) without recording
  scaling: primitivising an H-generator log by `3^k`
  when the true generator is `D/3^k` corrupts ortho.

## 5. Stoll bypass: Chabauty without MW group (parallel gate)

Stoll, "Chabauty without the Mordell-Weil group"
(2017, based on Poonen–Stoll; McCallum): given
`Sel^(2)`, known subgroup `Γ ⊆ J(Q)` (here `⟨D0⟩`),
and 2-adic halving algorithm for odd-degree
hyperelliptic Jacobians, test on each residue disk X:
(1) `ker σ ⊆ δ(π(Γ))` where
`σ : Sel^(2) → J(Q_2)/2J(Q_2)` is localisation;
(2) `q(i(X) + Γ) ∩ im σ ⊆ π_2(Γ)`, where q collects
`π_2(Q)` over iterated halves `2^n Q ∈ i(X)+Γ`.
If both hold, X contains no rational point beyond known.
Endgame disk(s) only need testing, not all disks.

Fit to repo: Wall 1 export already gives Selmer basis
in S-unit coordinates; σ is the v=2 local matrix block
plus identification `J(Q_2)/2J(Q_2) ≅` local Selmer
coordinates (B2a bridge). Halving in Mumford form over
`Q_2` is implementable in Python/PARI (Stoll §5
algorithm; genus 12/18, precision a few bits since
q stabilises). Condition (1) is the likely failure:
`dim ker σ` vs `dim δ(π(Γ)) = 1`. Compute `dim ker σ`
from Wall 1 matrices first — one F2 rank computation —
before implementing halving. If `dim ker σ > 1`, enlarge
Γ with any classes found in §3 or abandon bypass.
Lean cost: new labelled bridge structure (conditions
(1)(2) as fields over exported F2 data + halving tree
certificate), comparable to Coleman C1–C3. Value: no
Sage, no Coleman data, no MW generators. Worth the
ker σ computation immediately when C13 Selmer lands.

## 6. Export schema additions (rows package)

Extend Coleman JSON (spec §6 / p3 redesign §3) with:

```json
{
  "rank_input": {"selmer_dim": 3, "rank_lower": 1,
    "rank_exact": null, "ct_pairing_rank": null,
    "source": "Wall1 export + CT, labelled"},
  "generators": [
    {"mumford_u": [coeffs], "mumford_v": [coeffs],
     "descent_coords_F2": [bits in Selmer basis],
     "found_by": "point|mumford-search B=..|magma",
     "height_pairing_row": [rationals or null]}],
  "independence_cert": "descent coords rank = k | height det != 0 | log minor",
  "finite_index_cert": "k = selmer_dim | CT rank = k | UNKNOWN",
  "index_p_part": {"p": 3, "status": "CERTIFIED-1|BOUNDED|UNKNOWN"},
  "log_matrix": "logs of generators above, scaling exponents per row",
  "annihilator_rows": "kernel of log_matrix mod p^prec, >=2 rows, minor det prime to p"
}
```

Lean mapping: `genCount = k` (not rank — rename in
header comment; `ColemanLogCert.genCount` already free),
`rank` in `AnnihilatorCert g rank` remains the Wall 1
upper bound s (rows_card needs `s + 2 ≤ g`), C1 header
states finite-index + p-saturation status verbatim.
Per-field OBLIGATIONS rows: finite-index cert,
p-saturation, CT pairing (if used), each generator's
descent-coordinate computation.

## 7. Order of attack and gates

1. C13 Selmer export lands → compute CT pairing matrix
   and `dim ker σ` (F2, cheap). Targets: r target count,
   Stoll gate.
2. Point search C13 (hours) → Mumford search §3.2 at
   increasing B with congruence sieve. Gate: 2 extra
   independent classes or B budget exhausted.
3. If classes found: Sage Coleman logs p=3 (genCount=3),
   annihilator rows, lead gate. Saturation status per §4.
4. If not found and CT says r < 3: retarget count r,
   repeat. If CT unavailable/inconclusive and search
   fails: Stoll bypass if ker σ gate passed; else
   Magma access decision (Jason) — generator search at
   genus 12/18 without Magma is the known hard step
   (Stoll intro: medium genus is exactly where Step 3
   stalls).
5. C19 same pipeline, 5 extra classes; do not start
   C19 search until C13 search cost at given B is
   measured (scaling in d and coefficient box).
6. Branch A t: same per curve; s unknown until Selmer
   matrices run, so generator search queues behind
   Wall 1 per t. Curves with s = 1 need no search.

Kill criteria: CT rank + search both indicate r ≤ g-2
but no finite-index H found at budget B and ker σ > 1
⇒ Coleman rows route blocked for that curve; escalate
to Magma/Sha visualisation, do not export rows from
infinite-index H.

## 8. Sources

- Stoll, Chabauty without the Mordell-Weil group,
  http://ftp.mathe2.uni-bayreuth.de/stoll/papers/ratpts-selmer-2016-12-07.pdf
  (algorithm §2, halving §5; Step 3 stumbling block).
- Balakrishnan–Dogra, Quadratic Chabauty I/II
  (height pairing on Selmer; not a rows route, §2):
  https://arxiv.org/html/1601.00388v2
- Repo: `drafts/coleman_c7_data_spec.md` §0.2/§2/§5,
  `drafts/coleman_p3_redesign.md` §3/§6,
  `drafts/rank_lower_bound_c7.md` §3 (saturation not
  certified by rank chain), Wall 1 pipeline drafts.

## Friction footer

- Slowed by: "Coleman log of Selmer basis" sounds like a
  computation but is a category error at p = 3; had to
  derive the ambiguity argument before designing, and
  repo specs state generator dependency without naming
  the finite-index/p-saturation distinction, so §1/§4
  had to be built from the consumed Lean fields.
- Guessed: expected s = 3/6 (brief fake dims, normalisation
  unpinned), δ(D) = -u(z) normalisation factor, CT pairing
  computability from Wall 1 exports at genus 12/18,
  Mumford search height needed — all flagged as gates.
- Rule that would help: data-spec briefs state which
  subgroup the log rows come from and its index status
  (finite-index cert + p-part), since rows are only as
  honest as that certificate; and name the fallback
  (Stoll/CT/Magma) in the brief when generator existence
  is the risk.
