# swarm119 moonshot126 (swarm117 series) — Taylor–Wiles patching / R = T deformation theory for the missing generator

Status: **KILLED (cheap, type/dimension mismatch + p = 2)** — no Lean/GHA/git used.
Distinctness: `grep -ril -E 'Taylor.Wiles|patching' drafts/swarm117_moonshot*.md
drafts/theories*.md` returned nothing; not among B1–B50 or swarm117 moonshots
1–125 titles (nearest neighbours are moonshot84 Katz–Sarnak family symmetry,
moonshot101 Jacquet/Kuznetsov periods, moonshot91 Gross–Zagier Heegner —
all analytic/automorphic-period routes, none deformation-theoretic R = T).

## Target recap (self-contained)

Goormaghtigh R1.H2 is reduced, on the hard slices, to a 2-descent / Stoll–
Mumford sieve on Jacobians J_t of curves C_t. Known orbit divisors span all
but one dimension of the relevant 2-Selmer kernel on t17 (4/5), t18 (10/11),
C19 (5/6), t12 (6/7); C13 (2/2) and t15 (5/5) are full. Under enlarged
Γ = ⟨D0, D1⟩, cond2 is vacuous where applicable, so the live debt is: one
explicit missing generator (a Mumford pair (u, v), u monic of degree ≤ g,
v² ≡ f_t mod u, with prescribed Selmer/local-condition classes), plus
saturation and Coleman fusion. Separately δ_class (a class-group defect) is
paid only at t9. A moonshot must either (a) produce that explicit (u, v), or
(b) prove the Selmer kernel is exactly the known span, making the missing
vector unnecessary, or (c) pay δ_class.

## The idea

Taylor–Wiles patching is the machine that proves R = T (deformation ring =
Hecke algebra) and, as a by-product, bounds Selmer groups: choose auxiliary
"Taylor–Wiles primes" q ≡ 1 mod ℓⁿ at which Frobenius has distinct
eigenvalues, add diamond-operator level structure, patch the resulting
modules over a power-series ring S_∞ = W[[x₁, …, x_q]] in the limit n → ∞,
and use freeness of the patched module M_∞ over S_∞ plus Wiles's numerical
criterion (length of congruence ideal vs. tangent-space dimension) to force
R_∞ ≅ T_∞ and complete-intersection properties. Applied here at ℓ = 2 to
the Galois representation ρ = J_t[2] (or its Tate module), the hope would be
(b): a patched-module freeness statement bounding dim H¹_f(ℚ, ad⁰ρ)-type
Selmer groups, hence showing the known orbit span already exhausts the
kernel — no explicit generator needed. Variant (c): run patching for a
character of the class group to pay δ_class.

## Why it dies cheaply (no computation needed)

1. **Wrong group, wrong dimension.** Classical patching is for GL₂
   (odd, absolutely irreducible residual ρ̄ : G_ℚ → GL₂(k), ℓ odd or ℓ = 2
   with extra hypotheses). Here ρ = J_t[2^∞] is a 2g-dimensional symplectic
   representation (g > 1 on every hard slice; kerDim alone runs 5–11), i.e.
   a GSp_{2g}-valued representation. Patching for GSp_{2g} / Siegel-type
   Shimura varieties exists only as deep, conditional research
   (Boxer–Calegari–Gee–Pilloni and successors), with hypotheses
   (Taylor–Wiles primes with regular semisimple Frobenius, Ihara-type
   lemmas, existence of automorphic lifts of the right weight/level) that
   are not verified — and not plausibly verifiable in this project — for
   these specific Jacobians. There is no off-the-shelf R = T to invoke.
2. **ℓ = 2 is exactly where the machine breaks.** The descent is a
   2-descent, so ℓ = 2 is forced. Residual characteristic 2 kills the
   standard inputs: ρ̄ lands in GSp_{2g}(𝔽₂) where −1 = 1 (oddness is
   vacuous/meaningless), diamond operators at q ≡ 1 mod 2ⁿ have
   2-power order colliding with the coefficient characteristic, the
   Taylor–Wiles prime condition "distinct Frobenius eigenvalues" must be
   checked in a group where the similitude character is trivial mod 2, and
   local deformation conditions at 2 (crystalline/Fontaine–Laffaille range)
   are unavailable for J_t at 2 — 2 is a bad/ramified prime for these
   curves, not a crystalline one. Every published patching theorem either
   assumes ℓ odd or imposes conditions that fail here.
3. **Even if it worked, it proves the wrong shape of statement.** Patching
   outputs dimension/freeness statements about deformation Selmer groups
   H¹(ℚ, ad⁰ρ). The H2 debt is an *explicit* Mumford pair with exact local
   conditions feeding a finite sieve, or an exact equality
   kerDim = known span. A patched bound would at best give an inequality
   on a Selmer group for the adjoint representation — not the 2-Selmer
   group of J_t itself, whose dimension is already computed exactly
   (kerDim known on every slice) and is *larger* than the known span by
   exactly 1. So there is nothing for patching to bound: the kernel really
   is one dimension bigger than the known generators; the missing vector
   exists as a Selmer class, and the problem is realising it explicitly
   (or proving it is not in J_t(ℚ)/2J_t(ℚ) via saturation/Coleman). No
   deformation-theoretic dimension count can manufacture the coordinates.
4. **δ_class variant is a category error.** δ_class is a finite class-group
   defect of an auxiliary field, already attacked directly (paid at t9 via
   enlarged Γ; BDDF/Poitou numeric gates elsewhere). Patching a 1-dimensional
   character's deformation ring is class field theory in disguise and yields
   no new annihilator/principality certificate.

## Cheap test performed

Desk check only (the kill is structural, so computation would be waste):
(i) distinctness grep above — clean; (ii) dimension check — target
representation is GSp_{2g}, g > 1, ℓ = 2, vs. GL₂, ℓ odd in every usable
patching theorem; (iii) statement-shape check — kerDim is already exact and
exceeds span by 1, so a Selmer *bound* cannot close the gap even in
principle. All three fail independently; any one suffices.

## Verdict

**KILLED.** Taylor–Wiles patching cannot produce the missing Mumford
generator, cannot shrink an already-exact Selmer kernel, and does not apply
at ℓ = 2 for higher-genus Jacobians without research-level GSp_{2g}
R = T input that does not exist for J_t. No follow-up lane; do not revisit
unless a future slice reduces to a genuine GL₂, odd-ℓ problem (none in
H2 does — the descent is intrinsically 2-primary).

## Friction footer

- Friction: moonshot numbering is now crowded (122/125 absent, 123 a TBD
  stub); distinctness required grepping all moonshot titles + keyword
  greps across drafts, ~3 shell calls. Smallest fix: keep a one-line
  title index file for moonshots so each lane greps one file.
- No Lean/GHA/git used, per brief. File written title-first, then filled.
