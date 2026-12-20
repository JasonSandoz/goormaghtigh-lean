# Wall assembly plan — finishing Wall 1 and Wall 2 before any commit

Swarm planning note, 2026-12-19. Disjoint scope: this file only.
No Lean run, no push. Jason decision recorded in `STATUS.md:43-47`:
leave all current work **uncommitted until the two walls are
finished**. This plan defines what "finished" means for each wall,
in what order to attack them, and the go/no-go gates that stop us
spending months on a dead route.

Claim discipline (`agents.md:31-36`): nothing here is proved.
External CAS claims are cited; estimates are labelled estimates;
GRH-conditional computation is a labelled hypothesis, never
absorbed (`STATUS.md:52-54`).

## 0. Where we stand

- Spectral tail unconditional, Branch B reduced to
  `t ∈ {7,13,19}`, `y ≡ 20 (mod 36)` (`STATUS.md:20-24`,
  `plan.md:52-55`). C19 height bound `log y < 36` checked in
  adapter/v2/bridge_full, hg_full copy unchecked
  (`STATUS.md:70-79`). C13 has **no** height bound
  (`drafts/branchB_wall1.md:128-137`).
- **Wall 1 (math):** exact 2-Selmer dimension for C7/C13/C19.
  Data does not exist in repo: no fake dims, no `ψ`, no
  `Cl_K[2]`, no discriminant/basis/units/matrices for t=13/19
  (`drafts/branchB_wall1.md:12-24`); same absence for C7
  (`STATUS.md:64-69`, `h2_c7_certs.lean` structures uninstantiated,
  `STATUS.md:96-103`). Obligation row 48 is the formal statement:
  `selmer_dim ≤ t-3` per t, uniform bound gives only `≤ t-2`
  (`OBLIGATIONS.md:122`).
- **Wall 2 (formalisation):** certificate-style Coleman +
  2-descent bridge in Lean. Mathlib has no Jacobian, Coleman, or
  2-descent (`OBLIGATIONS.md:83-86`); rows 33/35, 39/42, 49/50 are
  the open fields (`OBLIGATIONS.md:92-94,122-124`). Existing
  assets: Exact-3 disk core, formal group, uniform unit Selmer
  (`drafts/branchB_wall1.md:185-191`), n6/n8 three-layer template,
  C7 five-cert assembly checked EXIT:0 (`STATUS.md:96-103`).
- Exact-3 thresholds: `dim Sel ≤ t-3`, i.e. C7 ≤ 4, C13 ≤ 10,
  C19 ≤ 16 (`drafts/branchB_wall1.md:42-46`). Slack reframing:
  **if** brief fake dims 3/6 and `dim Sel = fake + dim ker ψ`
  import as stated, Wall 1 needs only `dim ker ψ ≤ 7` (C13) /
  `≤ 10` (C19), not vanishing (`STATUS.md:113-116`,
  `drafts/branchB_wall1.md:84-98`). Normalisation unpinned.

## 1. What "done" means (commit gate)

Neither wall is done by a CAS printout or a structure definition.
Both must land as checked Lean with labelled conditionality
exactly matching the evidence. Concretely, before Jason is asked
to approve a commit:

**Wall 1 done (per curve C7, C13, C19)** when all of:
1. Field data imported with provenance (§4): discriminant +
   factorisation, integral basis/index, signature, bad primes.
2. Fake Selmer construction imported as matrices/generators and
   its dimension **recomputed from the matrices** (F2 linear
   algebra), not trusted from prose.
3. A bound `dim Sel^(2) ≤ t-3` whose conditionality is explicit:
   either unconditional (certified class/unit data, or a
   quotient/2-rank bound argument with verified direction, §3.3),
   or GRH-labelled as a hypothesis field — in which case Wall 1
   is *not* finished for commit purposes unless Jason accepts a
   GRH-labelled leaf. Default assumption: he does not; the
   commit gate is unconditional or explicitly re-scoped by him.
4. The bound is stated in Lean in the `CurveHypotheses`/
   cert-structure shape (`drafts/finite_curves_skeleton.lean.txt:66-89`,
   `h2_c7_certs.lean:141-318`) with finite parts kernel-checkable
   (`decide +kernel` style), and the main agent has a serialized
   check log EXIT:0, standard axioms only.

**Wall 2 done** when all of:
1. The descent bridge is formalised at certificate level:
   from imported ambient generators + local-condition matrices +
   kernel basis to `rank ≤ selmer_dim` and the Exact-3 Coleman
   conclusion, with every non-finite step either proved or
   isolated as a named bridge field whose statement is
   mathematically true as quantified (agents.md trouble log:
   false-quantification rule).
2. At least one curve (C7 first, smallest degree) is carried
   end-to-end: certs instantiated → assembly theorem →
   no `CurveSol 7`, checked EXIT:0 serially, standard axioms.
   A bridge that has never consumed real data is not done.
3. The same bridge shape applies to C13/C19 without redesign
   (only data changes), demonstrated by instantiating the
   structures with C13 data or, if Wall 1 data is GRH-labelled,
   with the label propagated — never dropped.
4. Minimal imports audited per file (`agents.md` minimal-imports
   rule); no `sorry`/`axiom`/`native_decide` anywhere.

**Both walls done** additionally requires the assembly wiring
already listed (`STATUS.md:38-42`: `closed_small`, `curve_A`
t=22 removal, 19 pronic bases) to be either finished or
explicitly deferred by Jason — otherwise we commit two finished
walls into a dispatch that still cannot consume them. BHV
(row 24, `OBLIGATIONS.md:68`) and Branch A t∈{6..21} are
*outside* the two walls as Jason scoped them; this plan does not
silently expand "done" to H2 closed. If Jason meant walls =
H2 closed, that is a scope decision to confirm at Gate G0.

## 2. Dependencies between the walls

```
CAS recon (GRH) ──► fake dims + matrices ──► Wall 2 finite layer
      │                                            (decide +kernel)
      ▼                                                 │
disc factorisation ──► genus/2-rank bound ──► Wall 1 bound │
      │                                                 ▼
      └──► quotient certify test ──────────► selmer_dim ≤ t-3
                                                        │
Coleman annihilator data (CAS) ──► Wall 2 bridge ───────┤
                                                        ▼
                                          CurveHypotheses instance
                                                        │
                                          bridge curve_B wiring
```

- Wall 2's **finite layer** (matrix ranks, point counts, local
  kills, unit identities) can be built now, data-independent,
  generalising `h2_c7_certs.lean:141-353`. It does not need
  Wall 1 finished; it needs the *shape* of the data (§4) frozen.
- Wall 2's **bridge fields** cannot be finalised until Wall 1
  fixes definitions: fake Selmer normalisation (D0/torsion
  counted?), `ψ` domain/codomain, ambient group variant
  (`drafts/branchB_wall1.md:98-115`). Freezing bridge statements
  before import risks the false-quantification failure already
  logged once in `agents.md`.
- Wall 1's **bound route choice** depends on Wall 2: a bound
  proved by genus theory on paper still needs a Lean-consumable
  form (ramified-prime list + F2 matrix), so CAS output must be
  exported as certificates, not conclusions.
- C7 is the joint pilot: degree 13, brief claims bnfcertify=1
  externally (`STATUS.md:64-69`). If C7 cannot be carried
  end-to-end, C13/C19 will not be either; fail there first,
  cheaply. C13 is second (no height bound, wall binds first,
  `drafts/branchB_wall1.md:150-157`); C19 last (height-capped).

## 3. CAS tooling feasibility

### 3.1 Discriminant sizes (estimate, to be replaced by exact data)

No discriminant is in the repo (`drafts/branchB_wall1.md:193-205`).
Planning estimate by this agent, numeric roots of
`g_{2t}(z)=z^{2t-1}+4Σ_{i<2t-1}z^i`
(`ct_uniform_unit_selmer.lean:24-25` via
`drafts/branchB_wall1.md:38-40`), `|disc| = Π|g'(root)|`:

| curve | deg | log10 \|disc(poly)\| ≈ | ln \|disc\| ≈ | Bach 12·ln²D ≈ | Minkowski log10 ≈ |
|---|---|---|---|---|
| C7  | 13 | 24.9 | 57  | 4.0×10⁴ | 8.4 |
| C13 | 25 | 57.8 | 133 | 2.1×10⁵ | 20.4 |
| C19 | 37 | 93.5 | 215 | 5.6×10⁵ | 33.7 |

Caveats: polynomial discriminant, so field discriminant is
smaller by index²; signature (1,t-1) assumed as in
`drafts/branchB_wall1.md:40-41`. These are upper planning
figures, not data. First CAS job (Gate G1) replaces them with
exact `nfinit` discriminant + factorisation; factorising a
~58-digit (C13) / ~93-digit (C19) discriminant is itself a
nontrivial job if a large prime factor remains — budget ECM/
QS time and record partial factorisation honestly. Unfactored
cofactors already killed genus-theory vanishing once (brief
dead end); for a slack bound they may be tolerable (§3.3).

### 3.2 What each tool actually guarantees

- **PARI/GP `bnfinit`**: sub-exponential class/unit computation
  **under GRH**; class number, structure, generators, regulator,
  fundamental units may each be wrong if GRH fails; only
  guarantee is units generate a finite-index subgroup
  (PARI docs, "Class group, units, and the GRH":
  https://pari.math.u-bordeaux.fr/dochtml/ref-stable/General_number_fields.html).
  Default technical parameters use a Bach-type bound far below
  the rigorous GRH constant (search result summary of PARI
  docs: c₂=12 for rigorous-under-GRH; default 0.3 — verify
  against installed version at Gate G1 and record exact
  `tech` parameters; a default-parameter run is heuristic,
  not even GRH-rigorous). Use `bnfinit(pol,1)` for exact units
  when certifying (PARI `bnfcertify` entry, same URL).
- **PARI `bnfcertify`**: removes GRH, exponential time; PARI
  docs recommend provisional computation first, certify only
  what is needed (same URL). Brief records ~3000 yr ETA for
  C13 full certify — dead end, do not retry
  (`drafts/branchB_wall1.md:259-265`). Degree 13 (C7) is the
  only plausible full-certify candidate, and the brief claim
  it already returned 1 must be re-run/imported, not trusted.
- **PARI `bnfcertify(bnf,1)` quotient variant**: certifies only
  that the class group is a quotient of the computed one,
  "much simpler in general", units not needed (PARI
  `bnfcertify` entry, same URL). **Direction must be verified
  before any reliance** (see §3.3) — this is exactly the
  kernel-vs-codomain trap that killed a previous quotient
  bound. If direction is as documented (surjection
  computed → true), it bounds class number and `dim Cl[2]`
  above by the computed values: precisely a slack-compatible
  Wall 1 bound without full certification.
- **Magma `ClassGroup`**: default is rigorous via Minkowski
  bound; `Proof:="GRH"` / `SetClassGroupBounds("GRH")` gives
  GRH-conditional; PARI-style non-rigorous must be requested
  explicitly (Magma handbook, Ideal Class Groups:
  https://magma.maths.usyd.edu.au/magma/handbook/text/416).
  Minkowski bounds here are ~10^8 / 10^20 / 10^34 (§3.1), so
  Magma-default rigorous is not a plan at deg 25/37; Magma-GRH
  is an independent cross-check of PARI-GRH, valuable because
  implementations differ. Magma also has the strongest
  Jacobian/Chabauty/Coleman-adjacent tooling for annihilator
  data, but it is commercial: licence/access is a Gate G0
  question, not an assumption. Note Voight's audit of Magma
  class-group proof levels and historical saturation bugs
  (https://arxiv.org/pdf/2510.05501) — record Magma version
  and proof level for every imported number.
- **SageMath**: class group via PARI `bnf`; `proof=True`
  (default) invokes `bnfcertify` and can be 1000× slower,
  `proof=False` assumes GRH
  (Sage reference, Number Fields:
  http://sage.grad.hr:1234/doc/static/reference/number_fields/sage/rings/number_field/number_field.html).
  Sage adds no independent class-group algorithm; its value is
  scripting/export and S-unit/local-condition plumbing in
  Python. Do not count Sage+PARI agreement as cross-validation.

### 3.3 Feasibility by degree (planning budgets, not predictions)

Machine context: ~7.8 GiB RAM total, ~1.3-1.8 GiB available
under swarm load (`agents.md` trouble log); no `gp`/`magma`/
`sage` on PATH observed by this agent 2026-12-19. CAS runs are
not Lean checks, but heavy CAS + swarm will OOM the same way:
one heavy CAS job at a time, quiesced swarm, checkpointed
output, explicit stack/memory limits (PARI `parisize`),
timeout + elapsed/RSS recorded like check logs.

- **Deg 13 (C7):** `nfinit` trivial; `bnfinit` GRH-rigorous
  parameters expected minutes-hours (estimate); full
  `bnfcertify` plausible and is the pilot for the whole
  pipeline. Budget: 1 day wall-clock including export.
  Kill: if C7 bnfinit/certify does not finish in budget on
  available hardware, stop and re-scope hardware/access
  before touching C13 — everything downstream is harder.
- **Deg 25 (C13):** `bnfinit` GRH: factor base to Bach bound
  ~2×10⁵ norm (§3.1); relation collection in degree 25 with
  unit rank 12 is the cost. Estimate days-weeks, memory the
  binding constraint on this machine; likely needs a bigger
  box or Magma parallel class group (Magma handbook notes a
  distributed parallel version since V2.28, same URL above).
  Full `bnfcertify`: dead end, do not attempt. Quotient
  certify + genus/slack bound: the live routes.
- **Deg 37 (C19):** `bnfinit` GRH estimate weeks+, possibly
  infeasible here; unit rank 18, regulator/unit size unknown.
  Sequence last; height bound means delay costs least.
  If C13 GRH recon already blows budget, C19 CAS is a
  hardware/access decision for Jason, not more swarm effort.

GRH flag discipline: every CAS artefact carries one of
`HEURISTIC` (default params), `GRH` (rigorous-under-GRH params
/ Magma Proof GRH), `CERTIFIED` (bnfcertify=1 / Magma
Minkowski), `QUOTIENT-CERTIFIED` (bnfcertify flag 1, direction
verified). STATUS/OBLIGATIONS wording must match the flag;
`agents.md:31-36` already requires this.

## 4. Data import spec (per curve, C7 → C13 → C19)

Extends `drafts/branchB_wall1.md:223-257`. One directory per
curve, raw artefacts + hashes, no prose-only numbers:

1. Provenance: tool+version, exact script, parameters incl.
   GRH flag (§3.3 vocabulary), seed, runtime, peak RSS,
   machine, date, file hashes.
2. Field: `g_{2t}` coefficients; exact discriminant +
   factorisation (primality certs for large factors, unfactored
   cofactor stated); integral basis matrix over Q; index;
   signature; bad primes; `nfcertify`/maximality evidence if
   available.
3. Class/unit: invariant factors, `dim Cl[2]`, generators as
   ideals (HNF), fundamental units (exact, denominators,
   inverse witnesses, norms), regulator, 2-saturation evidence,
   torsion units.
4. Fake Selmer: definition pinned in writing (ambient group,
   S, imposed vs relaxed local conditions, D0/torsion
   normalisation); ambient generators as explicit elements;
   F2 local-condition matrices per prime in S ∪ {2, ∞};
   kernel basis; ranks reproducing fake dim.
5. `ψ`: domain/codomain bases, matrix, kernel basis/dim;
   claimed equivalence to `Cl_K[2]`/Mode B with reference;
   if `ψ ≡ 0` for C19, that computation imported too.
6. Jacobian: `#J(F_p)` at good primes, torsion conclusion,
   D0 non-torsion witness, MW generators if found.
7. Coleman: annihilator matrix, integral values per disk,
   precision, tool/version.
8. Export format: plain-text/JSON matrices and coefficient
   lists that Lean `decide +kernel` finite layer can consume
   without a CAS in the loop; a Python verifier that recomputes
   every F2 rank/kernel from the exported matrices and must
   agree before Lean work starts.

## 5. Order of attack with gates

**G0 — Scope/access (Jason).** Confirm: walls-done = §1 or
H2-closed? GRH-labelled leaf acceptable at commit or not?
Magma licence / bigger hardware available or PARI-only?
Kill/re-scope: if no CAS access and no external data import
path, Wall 1 cannot finish; say so instead of swarming.

**Phase 1 — C7 pilot, CAS side.** Install/verify PARI
(version recorded); `nfinit` exact disc/factorisation;
`bnfinit(pol,1)` at GRH-rigorous params; `bnfcertify` full
and quotient variant, timed. Export per §4.
**G1 go:** exact disc replaces §3.1 estimates; C7 class/unit
data certified or quotient-certified. **Kill:** C7 certify
infeasible in budget → hardware/access re-scope (G0 again);
disc factorisation stuck with huge cofactor → genus route
dead for that curve, quotient route only.

**Phase 2 — C7 pilot, Lean side (Wall 2 v1).** Instantiate
`h2_c7_certs.lean` structures with Phase 1 data; finite layer
recomputes ranks/counts; bridge fields stated only after
definitions pinned (§2). Serialized check, standard axioms.
**G2 go:** C7 end-to-end EXIT:0. **Kill:** bridge statement
cannot be made true-as-quantified without formalising
Jacobian theory wholesale → Wall 2 re-scopes to a named
published-theorem hypothesis (OPEN-PUBLISHED row) and Jason
decides if that counts as finished. Do not paper over with
vacuous fields (rows 44/62/71 precedent, `OBLIGATIONS.md:193`).

**Phase 3 — C13 recon.** `nfinit` + disc factorisation;
`bnfinit` GRH-rigorous, checkpointed, one heavy job at a
time; fake Selmer matrices + `ψ` construction; verify
fake dim from matrices. Cross-check with Magma-GRH if access.
**G3 go:** fake dim + normalisation confirmed, slack > 0
(`dim ker ψ` allowance 7 if fake=3). **Kill:** fake dim or
normalisation makes slack ≤ 0 → Exact-3 route dead for C13;
pivot decision (bypass/Map-R leaf per `STATUS.md:104-112`,
odd-p Chabauty, or accept GRH leaf) goes to Jason with data,
not more computation. **Kill:** bnfinit exceeds agreed
wall-clock/memory budget → hardware decision, not retry loop.

**Phase 4 — C13 bound.** In order: (a) quotient certify
test, direction verified against PARI docs + a small-field
sanity example where true group known; (b) genus/Rédei
2-rank bound from ramified primes vs slack 7
(`drafts/branchB_wall1.md:273-283`); (c) subfield/relative
decomposition (2t-1=25, `drafts/branchB_wall1.md:296-303`).
**G4 go:** unconditional `dim ker ψ ≤ 7` (or direct
`dim Sel ≤ 10`) in Lean-consumable certificate form.
**Kill:** all three fail on imported data → Wall 1 for C13
is GRH-conditional only; Jason decision at G0 terms.

**Phase 5 — C19, same pipeline.** Recon, fake=6/slack 10
verification, bound routes as Phase 4. Height bound
`log y < 36` already caps the curve (`STATUS.md:70-79`);
use it for data validation only, not sieve closure
(`drafts/branchB_wall1.md:304-310`).
**G5:** as G3/G4 with slack 10.

**Phase 6 — Wall 2 generalisation + assembly.** C13/C19 cert
instances through the C7-proven bridge; `CurveHypotheses`
instances; bridge `curve_B` wiring (row 20,
`OBLIGATIONS.md:41`); Zone 3 rows 30-42 only if Jason scope
includes them. Serialized checks smallest-first, minimal
imports audited, axioms scratch-verified.
**G6 go:** §1 done criteria met for both walls; STATUS/plan/
README/OBLIGATIONS updated; only then ask Jason to approve
commit. **Kill:** any curve's bound is GRH-only → commit
request must say so in the first line, per claim discipline.

## 6. Explicitly not doing

Dead ends not retried without new idea (`agents.md` credits/
approvals; `drafts/branchB_wall1.md:259-265`): full
bnfcertify C13/C19; analytic class-number vanishing routes;
quotient bound with unverified direction; level-4,
saturation, standalone MW sieve, alt Chabauty prime,
composite pullback, Jacobian factorisation, Poitou–Tate
detector, cyclotomic quotient, genus-theory vanishing.
Full OpenAI Theorem 3.3 formalisation also out
(`plan.md:100-101`); Map-R leaf is the named bypass if G3/G4
kill Exact-3.

## 7. Bottom line

Sequence is C7 pilot (both walls, end-to-end) → C13 recon →
C13 slack bound → C19 same → generalise + wire. The two
cheapest decisive experiments are Phase 1 (does C7 certify
and export cleanly?) and the quotient-certify direction test
in Phase 4a (does PARI give an unconditional 2-rank upper
bound at deg 25?). Everything else is downstream of those.
Until G6, work stays uncommitted per Jason decision
(`STATUS.md:43-47`).

## Friction footer

- Slowed: discriminant sizes, CAS availability, and Magma
  access are all unknown in-repo, so feasibility is
  estimate-driven; §3.1 numbers are my numeric approximation,
  not repo data.
- Guessed: planning budgets in §3.3 (no CAS benchmark exists
  in repo); that Jason's "two walls" scope excludes Branch A/
  BHV/Zone 3 — flagged at G0 rather than assumed silently.
- Rule that would have helped: every external-computation
  claim in a brief must ship with tool, version, parameters,
  and GRH flag at brief time; fake dims 3/6 without provenance
  cost an audit cycle to quarantine.
