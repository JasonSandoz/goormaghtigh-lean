# Moonshot232 — Brauer–Manin / Albanese / étale-Brauer obstruction on the C19 gap-1 descent covers

Verdict: **KILLED** (exact test run, `drafts/moonshot232.py`, EXIT:0).
H2 OPEN, closes=0, δ_paid=0, GRH label of the C19 export unchanged.
No commit, no local Lean; only `drafts/moonshot232.{py,md}` written.

## Distinctness / duplicate check

`grep -ril albanese drafts/*.md` → only `immunity_4c_cassels_tate.md`;
`grep -ril "étale-brauer|etale-brauer" drafts/*.md` → nothing. Nearest
neighbours: `drafts/bm_pilot.py` (generic BM pilot at t10/C13, kerDim=2,
known span 1 — it already noted the pairing is forced to zero there and
left the rule "BM pilots first check kerDim − known span ≥ 2");
moonshot146/195 mention Brauer only in passing. This lane is the
specifically-gap-1 version at the live slice C19 (span 5/6), including
the Albanese and étale refinements the pilot did not address. The pivot
the duplicate check forces: apply the pilot's own rule at C19 first —
it kills the lane before any Brauer class is computed.

## The hope

C19 (branch B, t=19, genus 18): Selmer kernel V, kerDim=6
(`drafts/c19_selmer_export.json`, isoUsed=1, kerDimUpper=7,
GRH-conditional). Known orbit-divisor span W ⊂ V, dim 5, in kernel
coordinates W = ker(φ), φ(c)=c5+c6; missing coset φ=1 has 32 classes.
Orbit divisors are rational divisor classes, so
W ≤ im(δ : J(ℚ)/2J(ℚ) → V). Instead of producing the missing generator
(saturation side), kill all 32 missing-coset covers D_δ by a
Brauer–Manin / Albanese / étale-Brauer obstruction, forcing im(δ)=W
and closing the slice from the obstruction side.

## Exact test (run, EXIT:0, ~6s)

1. **Cassels–Tate / Albanese / full BM linear algebra.** The CT pairing
   on V is alternating with im(δ) — hence W — in its radical. Enumerated
   all 2^15 = 32768 alternating bilinear forms on 𝔽₂⁶ with W in the
   radical: **exactly 1 admissible, the zero form** (mask 0). This is
   forced: V/W is 1-dimensional and an alternating form on a 1-dim
   quotient is zero, whichever of im(δ)=W or im(δ)=V holds. For a
   torsor under an abelian variety, Manin/Skorobogatov: the full
   Brauer–Manin obstruction on D_δ (transcendental Brauer classes
   included) is detected by the CT pairing of [δ] against Sha(Jᵗ)[2],
   and the Albanese obstruction is the same pairing. So **no
   BM/Albanese obstruction exists on any of the 32 missing-coset
   covers** — by theorem + this enumeration, not by computing Br(D_δ).
   Calibration: φ(d0Coords)=φ(1,0,1,0,0,0)=0, d0 ∈ W as required.
2. **Quaternion candidates on an explicit missing-coset cover.**
   δ = kernel-basis column c5 (φ=1), built exactly from the export's
   ambient generators (coeff height 4851749508826064). Candidates
   (a, g(y)), 24 values of a × g ∈ {y, y−1, y+1, 2y+1} = 96; local
   variation of inv_p on integral disks at p ≤ 31 (δ(y−θ) square in
   K_p tested componentwise in K⊗𝔽_p, Hensel unit disks; d0 control
   lifts y=0 at every tested p, control_ok=1). Killed by variation:
   8/96. The 88 "survivors" are **not evidence**: integral lift
   residues are empty at p ∈ {5,7,11,13,19} and singletons at
   p ∈ {3,17,23,29} (only p=31 gives 6 residues), so most candidates
   were never actually tested — the local point sits in a non-integral
   disk. And by (1) no such class can obstruct anyway if it is
   unramified on D_δ; a ramified one is not a BM class.
3. **Étale refinement.** Beyond Br(D_δ), étale-Brauer = descent wrt
   torsors under linear algebraic groups (Harari–Skorobogatov); the
   2-primary isogeny part is 4-descent — lifting [δ] to H¹(ℚ, J[4])
   locally everywhere. The export carries no J[4] data (isoUsed=1 even
   at level 2, kerDimUpper=7); genus 18 ⇒ dim H¹_ét(D̄, μ₂)=36,
   |J[2]|=2³⁶. No certificate is producible from landed data. This is
   an infeasibility statement, **not** a proof the étale obstruction
   vanishes — but as a closing route it is higher descent in disguise,
   i.e. strictly harder than the saturation problem it was meant to
   bypass.

## Why it dies, and the one pivot it leaves

Gap=1 is exactly the degenerate case for obstruction-side arguments:
the only pairing that can detect BM/Albanese obstruction on a J-torsor
factors through the 1-dim quotient V/im(δ) and is alternating, hence
zero. Obstruction can never substitute for the missing generator at a
gap-1 slice (C19 now; t17/t18 before their spans filled). The single
place the mechanism is not a priori dead is a gap-≥2 slice — currently
t12 (span 5/7): there V/W is 2-dimensional and a nonzero alternating
form is possible in principle, so a CT computation at t12 is not
ruled out by this argument. That is a remark, not a live lane here:
it needs im(δ) pinned at t12 (span may still grow) and a CT pairing
computation nobody has landed.

```
C19 kerDim=6 kerDimUpper=7 isoUsed=1 genus=18 d0Coords=[1,0,1,0,0,0] phi(d0)=0
ct_forms_total=32768 admissible_W_in_radical=1 masks=[0]
W_dim=5 coset_size=32 quotient_dim=1 alternating_on_quotient=0_forced
extra_integral_lift_residues={3:[0],5:[],7:[],11:[],13:[],17:[0],19:[],23:[2],29:[9],31:[0,2,3,15,17,30]}
control_d0_y0_lifts=1
quaternion_candidates=96 killed_by_variation=8 not_killed_integral_disks_only=88
RESULT moonshot232 verdict=KILLED ct_admissible_forms=1(zero_only) coset_covers=32 bm_albanese_obstruction=0_forced quaternion_killed=8/96 quaternion_survivors_integral_only=88 control_ok=1 etale_certificate=none delta_paid=0 closes=0 grh=1 EXIT:0
```

Friction footer: gap=1 is exactly where BM/Albanese dies — quotient
V/W is 1-dim and CT is alternating, so the pairing that detects the
full BM obstruction on a J-torsor is forced to zero before any Brauer
class is computed; bm_pilot's kerDim−span≥2 rule already implied this
at C19, and the duplicate check should have applied it before the lane
was priced as "specifically now gap=1". Étale-Brauer beyond Br is
higher descent in disguise and needs J[4] data the export does not
carry. Rule: before any obstruction-side moonshot, check
dim(V/im) ≥ 2 for CT-type pairings, and name the descent level whose
data actually exists in the export.
