# Branch B Wall 1 audit — C13 / C19 fake 2-Selmer, ker psi, Cl_K[2]

Swarm research note, 2026-12-19. Repo head audited: `1c3418e`
(branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`). Read-only audit;
no Lean run, no other file edited. Claim discipline per `agents.md`:
nothing below is proved/closed/green unless a repo check log is named;
brief claims not found in the repo are flagged as external/unverified,
never absorbed.

## 0. Headline

**Wall 1 data for C13/C19 does not exist in this repo at `1c3418e`.**
There are no fake 2-Selmer dimensions, no map `psi`, no `ker psi`, no
`Cl_K[2]` computation, no discriminant value/factorisation, no integral
basis, no unit/S-unit generators, and no local-condition matrices for
`t = 13` or `t = 19` anywhere in the tree. What exists is (a) the
uniform-in-`t` algebraic cores, (b) a labelled-hypothesis skeleton whose
`selmer_dim` field is exactly the missing input, and (c) planning text
saying reconnaissance has not been done. The brief's numbers
(fake dims 3 and 6, Assembly v14 atomic props, Poitou–Tate detector
`psi = 0` for C19) must be imported with provenance before they can be
used; until then they are external claims, on a par with the C7
`bnfcertify`/`root_data` claims that are likewise absent.

One genuinely useful reframing falls out of the brief's own formula
(§3): **if** `dim Sel = fake + dim ker psi` with fake dims 3 (C13) and
6 (C19), then Exact-3 does **not** need `ker psi = 0`. It needs only
`dim ker psi <= 7` (C13) resp. `<= 10` (C19). Bounding a 2-rank is a
strictly weaker target than proving `Cl_K[2] = 0`, and several listed
dead ends were aimed at the stronger vanishing statement.

## 1. Setup and thresholds (repo-supported)

Desk letters `x^2 + x + 1 = R_{2t}(y)`, Branch B `y = 20 (mod 36)`,
`t in {7, 13, 19}` after the spectral tail (`STATUS.md:20`,
`plan.md:52-55`, `README.md:136`). Curve `C_t` has genus `g = t - 1`
(`plan.md:54-55`); the 2-descent field is
`K_{2t} = Q[z]/(g_{2t})`, `g_{2t}(z) = z^(2t-1) + 4*sum_{i<2t-1} z^i`
(`ct_uniform_unit_selmer.lean:24-25`, `h2_zones_readme.md:139-147`),
signature `(1, t-1)`, unit rank `g` (`h2_zones_readme.md:147`,
claimed, not Lean-proved). Hence:

| curve | t | genus g | deg K = 2t-1 | Exact-3 need: dim Sel <= g-2 = t-3 | cyclotomic prior tau(2t-1)-1 |
|---|---|---|---|---|---|
| C13 | 13 | 12 | 25 | <= 10 | 2 (2t-1 = 25) |
| C19 | 19 | 18 | 37 | <= 16 | 1 (2t-1 = 37) |

The threshold `selmer_dim <= t - 3` is the skeleton field
`drafts/finite_curves_skeleton.lean.txt:79-81`; the skeleton is
explicitly unchecked draft (`finite_curves_skeleton.lean.txt:1`) and
its `selmer_dim` is a labelled field to discharge per curve
(`finite_curves_skeleton.lean.txt:73-77`), with `rank <= selmer_dim`
also a field (`:82-83`). The cyclotomic prior values 2 and 1 are
recorded as **conjectural** (`finite_curves_skeleton.lean.txt:59-60`,
`drafts/repo_scan_B.md:143,149`) and are already wrong as a unit count
at `t = 6` (`drafts/repo_scan_B.md:90-94`; also `dead_end.md:5`).
`plan.md:63-65` still lists prime-curve rank/Selmer reconnaissance
(Magma/Sage/PARI) as not yet done; `drafts/repo_scan_B.md:188-189`
same. `STATUS.md` never mentions C13/C19 Selmer data at all.

## 2. Brief claims vs repo contents

| Brief claim | In repo at 1c3418e? | Evidence |
|---|---|---|
| C13 fake 2-Selmer dim 3, C19 fake dim 6 | **No.** Zero hits for fake Selmer dims; only tau priors 2/1 (conjectural) | grep `fake` over md/lean/txt/py/log: no Selmer hit; `finite_curves_skeleton.lean.txt:59-60` |
| true dim = fake + dim ker psi | **No.** No map psi defined; no such formula | grep `ker psi`/`ker ψ`: zero hits. The `ψ/Ψ/Φ` in `composite_*.lean`, `h2_trackB_*.lean`, `hensel_split_full.lean` are QuadElt Lehmer-sequence elements, unrelated |
| Wall 1 = Mode B Phi-injectivity `J(Q) ∩ 2J(Q_2) = 2J(Q)`, equiv. ker psi = 0 / Cl_K[2] = 0 | **No.** No Mode B, no Phi-injectivity statement; equivalence not stated or proved | grep `Mode B`, `injectiv` in Selmer context: zero. `ct_phi2_formal_group.lean:55-63` defines a different `Phi_2` (formal-group obstruction coordinate `R * P^-1`), not a Jacobian local-global map |
| Assembly v14, 34 atomic props (C13: 15, C19: 14) | **No.** Zero hits for Assembly v14 / atomic props | grep: zero |
| C19 Poitou–Tate detector psi = 0 (dead end) | **No record.** Not in `dead_end.md` (7 entries, none is this) | `dead_end.md:3-11` |
| C13 stays negative (-0.391) under n=3 hex; C19 log y >= 42 killed at q=7/4, (19,18) | Numbers **not in repo**; but see §4 — repo constants give a stronger C19 bound and a similar C13 coefficient | grep `0.391`, `39.44`, `1.737`: zero |
| deg-25 / deg-37 fields | **Yes**, as degrees only | `drafts/repo_scan_B.md:143,149,162` |
| Mathlib has no Jacobian/Coleman/2-descent (Wall 2) | **Yes**, repeatedly | `finite_curves_skeleton.lean.txt:23-26`, `h2_architectureA_hypotheses.lean:9-13`, `drafts/repo_scan_B.md:49-52` |

Consequence: any STATUS/plan/obligation update by the main agent should
record fake dims 3/6 and the ker-psi formula as **external, provenance
owed**, not as repo state. Per `agents.md` documentation rule, stale or
unsupported claims are corrected in place with superseding evidence
named; this note is that evidence for Wall 1.

## 3. The slack observation (new framing, conditional on brief formula)

Assume, purely conditionally, the brief's identity
`dim Sel^(2) = fake + dim ker psi` with fake = 3 (C13), 6 (C19), and
that `rank <= dim Sel` (skeleton field, standard). Exact-3 at p=2
needs `dim Sel <= g - 2` (`finite_curves_skeleton.lean.txt:79-81`,
`ct_padic2_chabauty_exact3.lean` header). Therefore:

- C13: need `3 + dim ker psi <= 10`, i.e. **`dim ker psi <= 7`**.
- C19: need `6 + dim ker psi <= 16`, i.e. **`dim ker psi <= 10`**.

`ker psi = 0` / `Cl_K[2] = 0` is sufficient but far from necessary.
This matters because the recorded dead ends attack vanishing:
full `bnfcertify` (~3000 yr ETA), analytic class-number routes
(excess > log 2), genus-theory single-prime `Cl_K[2] = 0`, quotient
bound dim <= 6/12 (false kernel-vs-codomain). A 2-rank **bound**
`dim Cl_K[2] <= 7` resp. `<= 10` — or directly `dim ker psi <= 7/10`
— is a different, weaker statement that those dead ends do not
foreclose. Caveats before this is used anywhere:

1. The identity itself, the definition of fake Selmer (which local
   conditions are imposed/relaxed, whether the known class
   `D0 = [(0,0) - inf]` and torsion are counted in fake), and the
   identification of `ker psi` with a class-group 2-part must be
   pinned down from the external source. An off-by-one in fake
   (D0 counted or not) changes slack by one, not the conclusion.
2. If fake dims 3/6 turn out to be unit-Selmer dims only (excluding
   class-group ambient generators), the formula and slack change.
   The repo's own uniform bound is on unit Selmer:
   `dim(unit Selmer) <= g - 1` via square-closure + universal unit
   `v_t` (`ct_uniform_unit_selmer.lean:55,65`, header `:16-18`;
   `h2_zones_readme.md:456-467`, labelled UNVERIFIED as a whole).
   That gives <= 11 (C13) / <= 17 (C19) for the unit part — one more
   than Exact-3 needs, which is exactly Blocker A1
   (`drafts/repo_scan_B.md:85-88`): uniform `Cl(K_{2t})[2]` control
   plus one more F2 obstruction.
3. Rank could still exceed `g - 2` via Sha[2] even if Selmer bound
   holds in the wrong direction — no: `rank <= dim Sel` is the safe
   direction; Sha inflates Selmer, so a Selmer upper bound is what
   Exact-3 consumes. The risk is the bound failing, not Sha.

## 4. Height bound for C19: log y < 36, and what it does/doesn't do

Not yet a Lean theorem in repo (grep `log_y_lt_36`: zero), but it is
pure arithmetic from the adapter's master inequality
`(slopeLB - 2/3)*t*L <= (7/6 + radLossUB/(2t-1))*L + constUB`,
`L = log y`, with `slopeLB = 73639/100000`, `radLossUB = 34032/10000`,
`constUB = 235/100` (`h2_spectral_adapter.lean:205,208,212`;
cutoff pattern `:227-291`). At `t = 19` the net coefficient is
`733691/11100000 = 0.066098...`, so
`L <= 2.35 / 0.066098... = 35.553... < 36`, hence `y < e^36 ≈ 4.31e15`
(stronger than the brief's `log y >= 42` kill; brief constants are not
the repo's). At `t = 13` the coefficient is `-0.39639... < 0`:
**no height bound for C13** from this inequality (qualitatively the
brief's negative C13, different number). `t = 18` is also negative
(-0.00888); `t = 19` is the first positive case, which is why C19
alone gets a bound. The bound applies only inside the spectral slice
(`4 | y`, `y > 2000`, `y % 12 in {0,8}`, equation; Branch B
`y = 20 mod 36` lands in it) and only once the corollary is actually
added and kernel-checked by the main agent (serialized check rule);
until then cite it as arithmetic from checked constants, not as a
checked theorem. `hg` itself is discharged per
`STATUS.md:16-17` (`h2_spectral_hg_full.lean`, log
`h2_spectral_hg_check.log`, standard axioms).

Implications, honestly sized:

- C19 becomes finite-height but not finite-checkable: `y < 4.31e15`,
  `y = 20 (mod 36)` is still ~1.2e14 candidate bases. Bounded search
  alone is a recorded dead end; per-base certificates at that scale
  are not a route.
- The bound's real value is as an input to methods that need an
  explicit height: e.g. making a Mordell–Weil sieve / Chabauty–Kim
  style argument effective **if** rank and generators were known —
  but odd-p MW sieve as a Selmer dodge is already a dead end
  (`dead_end.md:11`: still needs rank bound + MW generators), and
  saturation is on the brief's do-not-retry list. So the height bound
  does not by itself unlock a non-Wall-1 route; it mainly caps C19
  so that a future Selmer/Chabauty closure need only handle
  `log y < 36`, and it kills any `y >= e^36` tail unconditionally
  (modulo the corollary check).
- C13 has no such cap: Wall 1 (or a bypass) is unavoidable there
  within current machinery. Prioritise C13 data import; C19 can wait
  behind its height bound.

## 5. Field/discriminant data: present vs absent

Present in repo (uniform in t, mostly algebraic cores):

- Defining polynomial `g_{2t}` and field `K_{2t}`
  (`ct_uniform_unit_selmer.lean:24-25`).
- 2-Eisenstein data: non-leading coefficients divisible by 4,
  constant term 4 not divisible by 8 (`h2_p2_trap_core.lean` header
  and `gPoly_zero`/`four_dvd_const`/`eight_not_dvd_const`); total
  ramification conclusion itself labelled, not proved.
- Universal units: `u1 = -3 - z` with inverse `S_{2t-1}`
  (`h2_p2_trap_core.lean:72` `neg_three_sub_mul_geom_correct`) and
  half-integer unit `v_t` (`ct_uniform_unit_selmer.lean:65`).
- Square-closure identity (`ct_uniform_unit_selmer.lean:55`) and
  Exact-3 disk core `ct_mod2_exact_three`
  (`ct_padic2_chabauty_exact3.lean:47`), `Phi_2` formal group
  (`ct_phi2_formal_group.lean:55-63,95`).
- Claimed (UNVERIFIED, prose only): `v2(disc g_{2t}) = 4t - 4`,
  `v2(d_K) = 2t - 2` (`h2_zones_readme.md:409-422`, full closed form
  explicitly not recorded); signature `(1, t-1)`
  (`h2_zones_readme.md:147`).

Absent for both C13 and C19 (no exceptions found):

- Discriminant value or factorisation of `g_26`/`g_38` (deg 25/37),
  bad-prime list, index `[O_K : Z[z]]`, integral basis.
- Class group structure/order, `Cl_K[2]` dimension, `bnfcertify`
  status. (Contrast C3/C4: `h2_n6_chabauty.lean:51,264` discr
  `1430784 = 2^8*3^5*23`, `h_K = 1`, basis, units as labelled fields;
  `h2_n8_chabauty.lean:44,102,177-179` `d_{K8} = -2^6*23*282809`,
  `h_K = 1` pending bnfcertify. Those are the format precedent.)
- Fundamental units, regulator, S-unit/ambient generators, local
  condition matrices at any prime (including 2 and infinity),
  kernel basis, `D0` identification, psi matrix.
- Jacobian orders at good primes, torsion data, Coleman annihilator
  matrix/values.
- Any PARI/Magma/Sage script or output for t=13/19. The only
  class-group computation artefact in tree is for K8 (degree 7):
  `lab/c4-audit/k8_class1.py`, `lab/c4-audit/k8_prime_generators.json`
  — usable as an import-format precedent, not as C13/C19 data.
  No file matches `*c13*`, `*c19*`, `*wall*`; only Selmer-named file
  is `ct_uniform_unit_selmer.lean`.

So: **no repo file already contains usable C13/C19 matrices or
generators.** The reusable assets are the uniform cores above plus the
n6/n8 three-layer template (finite certs / labelled fields /
consequences) described in `drafts/repo_scan_B.md:49-68`.

## 6. External data that must be imported (per curve, C13 first)

Import as raw artefacts with provenance, not as prose numbers.
Minimum package before any Wall-1 claim can enter STATUS/plan:

1. **Provenance header**: software + version (PARI/gp, Magma, Sage),
   exact commands/scripts, date, GRH/conditional flags
   (`bnfinit` under GRH vs `bnfcertify` unconditional), runtime,
   file hashes. Conditional computations stay labelled hypotheses
   (`agents.md` claim discipline).
2. **Field data**: `g_{2t}` coefficients as used; discriminant value
   + factorisation with primality certificates for large factors;
   integral basis (transformation matrix over Q) and index;
   signature; bad primes = prime divisors of discr, with the
   smoothness bridge stated.
3. **Class/unit data**: class group structure (invariant factors, not
   just order), `dim Cl_K[2]`; fundamental units as explicit
   polynomials with denominators, inverse witnesses, norms,
   regulator; 2-saturation evidence for the unit lattice.
4. **Fake Selmer construction**: precise definition used (ambient
   group `K(S,2)_1` or variant, set S, which local conditions are
   imposed vs relaxed, D0/torsion normalisation); ambient generator
   list as explicit field elements; local-condition matrices over F2
   at each `p in S` plus 2 and infinity; kernel basis; resulting
   fake dim with the matrix ranks that produce it. This is what makes
   fake = 3/6 checkable by `decide +kernel` linear algebra later
   (Wall 2 certificate style) instead of trusted.
5. **psi / ker psi**: domain, codomain, matrix in the imported bases,
   kernel basis and dimension; statement of the claimed equivalence
   with `Cl_K[2]` / Mode B injectivity, with reference. If psi is
   identically zero for C19 (brief dead end), that computation too —
   it would mean fake dim already equals true dim contribution
   structure needs re-examination, not that Wall 1 is solved.
6. **Jacobian data**: `#J(F_p)` at several good primes, torsion
   conclusion, rank lower bound witness (D0 non-torsion), any MW
   generators found and their heights/saturation status.
7. **Coleman data** (for the Exact-3 step after Wall 1):
   annihilating differential matrix, integral values on the three
   disks, precision used.

Items 2–5 are the Wall-1 blockers; 6–7 are needed immediately after.
Degree 25/37 class-group computation is the known bottleneck
(`drafts/repo_scan_B.md:162,201-203`); import must state whether
results are GRH-conditional, since that determines whether they can
ever discharge a labelled field or only guide reconnaissance.

## 7. Routes: dead ends not retried, and new-idea proposals

Not retried (brief + `dead_end.md`): full bnfcertify; analytic
explicit-formula/Louboutin/Weil–Stark–Odlyzko class-number route;
quotient bound dim <= 6/12; level-4; saturation; standalone MW sieve
(also `dead_end.md:11`); alt descent/Chabauty prime; composite
pullback (`dead_end.md:3`); Jacobian factorisation (`dead_end.md:5`);
C19 Poitou–Tate detector; cyclotomic/palindromic quotient;
genus-theory single-prime `Cl_K[2] = 0`; odd-p MW sieve dodge.

New-idea routes only, each with rationale and a kill criterion:

1. **Slack-threshold 2-rank bound instead of vanishing** (§3).
   Target `dim ker psi <= 7` (C13) / `<= 10` (C19), e.g. via a
   genus-theory/Rédei-type bound on `dim Cl_K[2]` in terms of
   ramified primes once disc factorisation is imported — bounding
   the 2-rank by ramification data is weaker than the dead-end
   single-prime vanishing argument and may succeed where it failed,
   because the allowance is 7/10 dimensions, not 0.
   Kill criterion: imported disc has so many ramified primes that
   the genus bound exceeds slack; then this route is dead on data,
   cheaply.
2. **Import-first go/no-go on fake dims.** Before any theory, import
   §6 items 2–5 for C13 and verify fake = 3 by F2 linear algebra on
   the imported matrices (kernel-checkable finite data, Wall-2
   style). Rationale: every downstream number (slack, thresholds)
   depends on fake dims and their normalisation, currently external
   and unverifiable. Kill criterion: fake dim or normalisation
   differs enough that slack <= 0; then Exact-3 via this route is
   dead for that curve and effort moves to bypasses.
3. **C13 before C19, explicitly because of §4.** C19 has a height
   cap; C13 does not and its spectral coefficient is negative, so
   C13 is the curve where Wall 1 is truly load-bearing. Rationale:
   sequencing by where the wall binds, not by degree. Kill
   criterion: none — this is ordering, revisit if C13 import shows
   infeasibility and C19 import is ready first.
4. **Subfield/relative 2-rank reduction for C13.** `2t - 1 = 25 =
   5^2`: cyclotomic substructure (tau prior 2) suggests checking
   whether `K_26` has a nontrivial subfield or a relative class
   group decomposition that splits `Cl_K[2]` into smaller-degree
   pieces. This is not the dead-end cyclotomic/palindromic quotient
   of the Jacobian; it is a field-arithmetic decomposition of the
   2-rank bound in route 1. Kill criterion: Galois group/subfield
   computation on imported field data shows no useful subfield.
   (For C19, `2t - 1 = 37` prime, expect nothing here.)
5. **Height-capped C19 as certificate stress test, not closure.**
   Use `log y < 36` plus Branch B congruence to bound the search
   space for MW generator / rational point search that feeds
   route 2's normalisation checks (e.g. confirming D0 is the only
   known class), without claiming sieve closure. Rationale: turns
   the height bound into data validation. Kill criterion: search
   cost at height `e^36` exceeds budget — then skip; it is optional.

## 8. Proposed obligation rows (for main agent; not edited here)

- `C13-fake-selmer-import`: fake dim 3 + matrices/generators (§6.4),
  provenance + GRH flags. Owner: external computation. Status: OPEN,
  brief claim unverified in repo.
- `C19-fake-selmer-import`: same, fake dim 6. Status: OPEN.
- `ker-psi-definition`: psi domain/codomain/matrix, equivalence to
  Cl_K[2]/Mode B stated with reference. Status: OPEN — currently
  undefined in repo.
- `ker-psi-slack-bound`: `dim ker psi <= 7` (C13) / `<= 10` (C19)
  in place of vanishing, conditional on the two rows above.
  Status: OPEN, new framing §3.
- `C19-height-corollary`: add + serialized kernel-check of
  `log y < 36` at t=19 from adapter constants (§4). Status: OPEN,
  arithmetic ready, theorem not in repo.
- `C13/C19-field-data-import`: disc factorisation, integral basis,
  class/unit data (§6.2-6.3). Status: OPEN, absent from tree.

## 9. Bottom line

In-repo Wall 1 status for C13/C19 is: **not started beyond uniform
cores and a labelled skeleton** (`plan.md:63-65`,
`finite_curves_skeleton.lean.txt:59-81`). The brief's fake dims and
ker-psi machinery are external and must be imported with matrices and
provenance (§6) before they support any claim. If they import as
stated, Exact-3 needs only a 2-rank bound with slack 7 (C13) / 10
(C19), not `Cl_K[2] = 0` (§3) — that is the most promising reframing.
C19 additionally has `log y < 36` from repo spectral constants (§4),
useful but not a closure; C13 has no height bound and is where Wall 1
binds first.
