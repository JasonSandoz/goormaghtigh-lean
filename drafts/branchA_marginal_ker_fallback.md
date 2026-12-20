# Branch A marginal-kernel fallback — ker = t−2 (threshold+1)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Design only; no Selmer
matrix has been computed at any Branch A t yet, so nothing
below claims a kernel dimension. Uncommitted; focus = closing
H2. Sources: per-t pipelines `drafts/branchA_t*_pipeline.md`
(t=8: `branchA_t8_selmer_pipeline.md`), generalization draft,
`stoll_bypass_design.md`, `mw_generators_rank_gt1.md`,
`cassels_tate_target.md`, `coleman_alt_prime_3divt.md`.

## 0. What "marginal" means, exactly

For every distinct Branch A curve t ∈ {6,8,9,10,11,12,14,15,
16,17,18,20,21} (7/13/19 shared with Branch B):

    genus g = t−1
    Exact-3 / Chabauty threshold   dim Sel ≤ t−3 = g−2
    repo unit bound                dim Sel_fake ≤ t−2 = g−1
    ambient unit dim               t   (threshold+3: zero slack)

**Marginal outcome: ker M = t−2**, i.e. the stacked Selmer
matrix kernel lands exactly on the unit bound, one above
threshold. This is pre-registered in every per-t pipeline
(t6 ker=4, t8 ker=6, t9 ker=7, t10 ker=8, t11 ker=9,
t12 ker=10, t14 ker=12, t15 ker=13, t16 ker=14, t17 ker=15,
t18 ker=16, t20 ker=18, t21 ker=19). It is not a failure of
the curve and not a pipeline bug (that is ker ≥ t−1, or
d0 ∉ ker). It means: **Selmer alone does not bound
rank ≤ g−2.** Rank could still be ≤ g−2 (if Sha[2] ≠ 0 eats
the extra dimension), or rank could be exactly g−1, in which
case classical Chabauty still has a 1-dimensional annihilator
and the lead gates are still meaningful — with zero slack.

Two warnings before any fallback spend:

1. **Fake vs true.** ker M measures dim Sel_fake in the pinned
   normalisation. If Cl[2] ≠ 0 / ker ψ ≠ 0 is unresolved,
   true dim Sel = fake + dim ker ψ ≥ fake, so marginal-fake
   is *worse* than marginal-true. Conversely the Stoll route
   (§3) consumes fake Selmer directly and is robust to this.
   Record which quantity is marginal in the export; never
   silently upgrade GRH-conditional class data.
2. **Exploratory export first.** The general exporter asserts
   ker ≤ threshold before exporting, so a marginal run under
   canonical settings exports nothing. Per-t pipelines already
   specify the two-phase pattern (`SELMER_THRESHOLD=99`
   exploratory, canonical rerun only on pass). A marginal
   matrix is still a full data asset (kernel basis, σ-matrix,
   witnesses) — losing it to an assertion is the one
   unforced error here.

## 1. Step 0 — audit before machinery (cheap, always first)

A marginal ker is exactly where a subtle S-omission or
local-row error hides, because the result looks plausible.
In order, all from the existing export (no new CAS slot
except 1c):

- **1a. Minimal-S / enlarged-S agreement.** Where 3 is an
  unramified anchor (3∤t curves), minimal-S submatrix ker
  must equal primary ker. Where no anchor exists (3∣t),
  enlarged-S variant (add one inert prime, e.g. smallest
  prime with a degree-1 component not in S) must reproduce
  ker. Disagreement = S omission or beta-span defect; stop
  and diagnose, do not proceed to §2–§6. (269-at-C13 is the
  template: model-bad prime omitted from S, audit stage
  pre-registered.)
- **1b. d0 and left-kernel sanity.** d0 ∈ ker, d0 ≠ 0,
  left kernel dim = ker dim, projection identities verified
  by the generic verifier. Any failure is a bug, not data.
- **1c. σ-matrix present.** `stollSigma` block exported with
  rankAug = 2t+1 (augmented columns; ambient-only rank gate
  is unattainable) and g0ok. If absent, the exporter rerun
  is owed before anything else — retrofitting σ later costs
  a second full CAS run at the largest primes.
- **1d. idealstar cross-check (optional, cheap).** Independent
  local coordinates at 𝔓₂ via `idealstar(nf, P2^(2e+1), 2, 2)`
  + valuation-strip + `ideallog % 2` (corrected form per
  `user_sigma_snippet_audit.md`; cycmod does not quotient by
  squares). Agreement of ker Σ between nfhilbert and
  idealstar routes certifies the σ data feeding §3.

Only a marginal ker surviving 1a–1c earns fallback spend.

## 2. Parity / Cassels–Tate read (free information)

With s = dim Sel = t−2 (assuming fake=true; adjust if not)
and r = rank, CT parity gives r ≡ s (mod 2) modulo the
labelled bridge CT2 (Sha[2] ∩ Sha_div = 0), and
r = s − ρ − dim(Sha[2]∩Sha_div) ≤ s − ρ where ρ = CT
pairing rank (even). Consequences at marginal s = g−1:

- r ∈ {g−1, g−3, g−5, …} (same parity as g−1), r ≥ 1.
- **Finding s−1 = g−2 independent classes forces r = g−1**
  by parity — but a rank-(g−2) subgroup is still infinite
  index, so Coleman rows still need the last class or §3.
  (C19 parity trap, same shape.)
- If generator search stalls at k classes with s−k even and
  ≥ 2, CT ρ = s−k would close the rank count at that k —
  but CT is not computable from kernel basis + ambient
  coeffs (naive Hilbert matrix is identically zero by
  reciprocity; needs local covering data / Rédei-type
  computation, PARI feasibility poor). CT is a last resort
  (§6), not a plan.

Parity's real use: it sets the generator-search target
honestly before spending (§4).

## 3. Stoll bypass — first fallback, try before generators

Stoll Thm 2.1 with Γ = ⟨D0⟩: if cond1 (`ker σ ⊆ ⟨d0⟩`,
i.e. dim ker Σ ≤ 1 with the kernel spanned by d0Coords) and
cond2 (halving-tree inclusion, finite check) hold, every
endgame point satisfies i(P) ∈ saturation(⟨D0⟩), and the
Coleman annihilator rows need only annihilate log D0 — one
known log vector. No MW generators, no finite-index or
3-saturation certificate, and it consumes **fake** Selmer,
so unresolved ker ψ / uncertified h_K does not block it.

Why marginal ker does not hurt Stoll directly: cond1 is a
condition on ker Σ (σ restricted to the Selmer kernel), not
on s itself. A marginal s = g−1 with dim ker Σ ≤ 1 is fully
usable. The cost is only that Σ is (2t+1)×(t−2) and cond1
must kill t−3 dimensions — plausible, not guaranteed.

Gate order at marginal t:
  G1 cond1 from exported σ-matrix (verifier recomputes).
     Fail (dim ker Σ ≥ 2) → Stoll dead at this t unless Γ
     enlarged by a found generator (§4 feeds back here:
     each extra class in Γ relaxes cond1 by one dimension).
  G2 cond2 halving computation (unique halves since
     J(Q₂)[2]=0; tree is a path per coset). Cost measured
     at C13 first; Branch A t inherits the measurement.
  G3 Coleman lead gates with D0-only annihilator rows:
     3∤t: p=3 two-disk, gate 3∤a0 on some row annihilating
     log D0. 3∣t: p=5 multi-disk, a0-unit on known disks,
     v5(c0)=0 on other disks. Annihilator space is now
     (g−1)-dimensional (rows ⊥ log D0 in g-dim H⁰), so lead
     gates have *more* rows to choose from than rank-(g−1)
     Chabauty — Stoll marginal is strictly easier at the
     Coleman step than §5.

Lean shape: fuse into Coleman C1 as labelled sub-fields
S1a–S1c per stoll design; cond1/cond2 as finite decide /
F2KernelCert checks. No new bridge structure needed.

## 4. Generator search — parity-targeted, timeboxed

If Stoll cond1 fails, each independent class found both
enlarges Γ (relaxing cond1) and moves toward finite index.
Target from §2: s−1 classes force r = s = g−1; s classes
give finite index directly. Known: D0 only, at every t
(known-points table). So marginal t needs up to g−2 extra
classes — at t=21 that is 17, unrealistic by search; Stoll
is primary there, search is not staffed. Realistic search
range: t ≤ 12 (≤ 8 extra), and only after C13 search cost/
height is measured (C13 needs 1 extra to force r=3, 2 for
finite index — the calibration case).

Method per `c13_generator_search_design.md`, generalised:
Mumford divisor search, monic u, square-class of u(θ)
tested against Selmer kernel coordinates first (cheap kill),
Legendre sieve at auxiliary primes, exact stage with
u ∣ v²−f certificate, δ-coordinates via idealfactor +
bnfisunit, independence over F2. δ normalisation pinned:
δ(D) = (−1)^d·u(θ), θ=1/z; calibration u=y reproduces d0.
Compiled sieve, per-stage caps, checkpointed; exhaustion at
budget is evidence only, never a rank claim. Saturation:
2-saturation free from Wall 1 when count = s; p-saturation
status (CERTIFIED-1/BOUNDED/UNKNOWN) recorded in provenance
— primitivising log rows without recording scaling corrupts
ortho_mod.

Kill criterion: budget exhausted with < s−1 classes and
cond1 still failing → park t, escalate §6 decision; do not
export Coleman rows from a subgroup of unknown index.

## 5. Rank-(g−1) Coleman — if r = g−1 is certified

If parity + search certify r = g−1 exactly (s−1 classes
found, or s classes), classical Chabauty applies with
annihilator dim 1: a single row (up to scale) annihilating
the full log matrix. Lead gates become single-row checks:
3∤t p=3: need 3∤a0 for that row on both endgame disks
(c1 = ±a0, same row both disks — one bit decides).
3∣t p=5: a0-unit on known disks and v5(c0)=0 on every other
disk, all for the same row — the most fragile gate in
Branch A; t=12 (Exact-3-shaped at p=5, known disks only)
is the exception and the cheapest marginal Coleman in the
family. Gate failure continuations, in order: subdisk
refinement (mod 9/27 at p=3, mod 25 at p=5; cap stated in
advance), alternative good prime (p=11 Exact-3-shaped at
t=15; p=7/13 rejected generally — too many disks), MW sieve
hybrid (§6). No silent prime switch: each continuation is a
named gate with its own Lean bridge delta (checked p3/p5
bridges cover the primary shapes; subdisk and p=11 variants
are new drafts).

Note the asymmetry: §3 Stoll gives g−1 annihilator rows to
choose from; §5 gives 1. Prefer §3 whenever cond1 passes,
even if generators are in hand.

## 6. Heavier machinery — decision points, not defaults

- **MW sieve hybrid.** Coleman rows + sieve at auxiliary
  primes to exclude residual cosets when lead gate fails on
  some disk. Needs coset representatives (generator search
  output) and per-prime point counts; Lean bridge is new.
  Staff only if a single disk blocks an otherwise-closed t.
- **4-descent / Sha[2] analysis.** Would show r ≤ g−2
  directly by killing the extra Selmer dimension. No
  PARI/Sage implementation at these genera without Magma
  (no licence — confirmed 2026-12-19); hand-rolled is a
  research project, not a fallback. Record as parked.
- **Cassels–Tate.** §2: needs local covering data not in
  export; degree-2(t−1) extension symbols or wild 2-adic
  code. Only if search stalls at s−2 classes (ρ=2 closes)
  and Stoll cond1 fails by exactly the CT-killable amount.
  C7 calibration first (known answer 1×1 zero).
- **Enlarged Γ Stoll.** §4 classes feed cond1 relaxation;
  cheapest interaction between fallbacks, already in §3 G1.

## 7. Per-t marginal posture (summary)

    t   ker_marg  Coleman   posture if marginal
    6   4         p=5       Stoll first; search ≤2 extra
                            realistic; p=5 gates 3 disks
    8   6         p=3       pilot: marginal here ⇒ marginal
                            is Branch A norm; decide machinery
                            before t=10 spend
    9   7         p=5       6 disks, most gates; Stoll primary
    10  8         p=3       Stoll; search gated on C13 cost
    11  9         p=3       fewest odd disc primes; Stoll
    12  10        p=5       Exact-3-shaped; §5 viable
    14  12        p=3       gate-0 subfields first (deg 27)
    15  13        p=5/11    p=11 backup Exact-3-shaped
    16  14        p=3       Stoll; search unrealistic
    17  15        p=3       smallest S, hardest bnfinit; Stoll
    18  16        p=5       fake-dim+Stoll primary already
    20  18        p=3       C70 split gates everything
    21  19        p=5       Stoll only; search not staffed

Queue discipline: marginal at t=8 (pilot) triggers the
machinery decision for all larger t before their CAS slots;
marginal at a single large t with pass below it is handled
locally by §3 and does not re-plan the family. Ker ≥ t−1 at
any t is stop/diagnose (contradicts unit bound), never
"marginal-plus".

## 8. Lean / export consequences

- Rank-bound field restated honestly: marginal export proves
  dim Sel_fake = t−2 (matrix level), not rank ≤ t−3. The
  Coleman cert's rank input must come from §3 (Stoll
  sub-fields), §5 (certified r = g−1, annihilator dim 1),
  or §4 finite index — three distinct C1 discharge shapes,
  labelled, never conflated. Checked bridges already accept
  rank as a parameter; no bridge rewrite needed for §5,
  S1a–S1c fields added for §3.
- Export must include: kernel basis with d0 column marked,
  σ-matrix + kerSigmaBasis + cond1, generator Mumford pairs
  + δ-coordinates + saturation status if §4 ran, provenance
  flags (CERTIFIED / CERTIFIED-QUOTIENT / GRH-CONDITIONAL)
  unchanged by fallback route.
- Obligations: one row per fallback gate actually invoked
  at each t (cond1, cond2, lead gate per disk, search
  budget outcome), closing evidence named; conditional
  results stay OPEN.

## Friction footer

Slowed by: marginal options scattered across 13 per-t
pipelines with slightly different orderings (t6 puts
enlarged-S audit first, t8 lists 4-descent before Coleman
rank g−1, later pipelines defer to "marginal machinery
decision" without defining it) — this file is that
definition; per-t pipelines should now point here instead of
restating options. Guessed: cond1 pass likelihood at
marginal s (no σ data at any Branch A t yet; C13 cond1 is
the first measurement), generator heights at t≥9, subdisk
refinement success rates. Rule that would help: per-t
pipeline briefs state marginal posture in one line pointing
at this file (Stoll-first / search-staffed-or-not / Coleman
shape), and every marginal outcome updates §7's row same
turn, like STATUS.
