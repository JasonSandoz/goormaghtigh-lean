# swarm119 moonshot193 (swarm117 series) — Finite-field Kakeya / Dvir polynomial-method line-richness for the missing generator

**Verdict: KILLED** (as producer and as certificate; the Dvir bound is
either vacuous or unused — see Kill 2). Cheap exact toy test below,
<0.1s, no Lean/GHA/git. Ceilings unchanged: H2 OPEN, delta_paid=0,
closes=0; nothing here touches saturation/Coleman/δ_class.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md` (1–192 as present on disk;
185/191 still placeholder titles, 188/192 absent at writing time —
concurrent lanes) plus `drafts/theories{,2}` (B1–B50),
`theories-h2.md`, `master-theory.md` for
`kakeya|besicovitch|dvir|line in every direction|direction set`:
**zero hits**. Nearest neighbours, all different mechanisms:

- moonshot44 (slice rank / Croot–Lev–Pach): also polynomial method, but
  it bounds cap-type sets with no 3-term progression / diagonal tensor
  rank. No lines-in-all-directions hypothesis, no Dvir bound.
- moonshot100 (discrete tomography / finite-field Radon): lines appear
  as *measurement* functionals summed over, not as subsets that a
  survivor set is assumed to contain.
- moonshot69 (Borsuk–Ulam/Tucker), moonshot148 (Ramsey/Hales–Jewett):
  topological/combinatorial forcing, no finite-field line-richness.

## Setting (what it would have to produce)

Live gap per `drafts/swarm116_moonshot_ledger.md`: C19 known orbit span
5/6, missing vector has `c5+c6=1` in kernel coordinates (t17/t18 spans
since closed 5/5, 11/11; t12 6/7 unverified). A producer must output an
actual divisor class / Mumford pair `(u,v)`, `v² ≡ f (mod u)`, in the
searched height box, independent of the known span, with a checkable
certificate; a certificate must prove no such vector exists in the box.
A cardinality lower bound on some auxiliary set pays 0 unless it
delivers one of those.

## The moonshot

Dvir's theorem: a Kakeya set `K ⊆ F_q^n` — one containing a full affine
line in every direction — satisfies `|K| ≥ C(q+n−1, n)` (polynomial
method: a nonzero polynomial of degree `< q` vanishing on `K` would
have its top homogeneous part vanishing in every direction, hence be
zero, contradiction). For `q=2` the bound is `n+1`; for fixed `n`,
`|K| ≳ q^n/n!`.

Steelmanned proposal: reduce the Mumford coefficient box / prime-screen
survivor set mod a prime `p` to `S_p ⊆ F_p^n` (`n` = number of free
`u`-coefficients, up to ~19 at C19). Claim the orbit action / screen
symmetries force `S_p` to contain a line in every direction. Then
Dvir makes `S_p` large (`≳ p^n/n!`), so some survivor residue has the
missing-coordinate functional `=1`; Hensel/CRT-lift it to an integer
`(u,v)` in the box, giving the missing generator. Contrapositive
variant: a computed survivor count below `C(p+n−1,n)` certifies
something about the gap.

## Kill

**Kill 1 — the premise is false, and backwards.** Nothing in the screen
system produces affine lines in coefficient space. The defining
condition `v² ≡ f (mod u)` is a nonlinear congruence; an affine line
`{a + tv : t ∈ F_p}` in `u`-coefficient space is not preserved by it,
and each prime screen is designed to *kill* almost every candidate —
the survivor set is thin by construction, the opposite of line-rich.
The only symmetries available (orbit/Galois actions) have small finite
orbits, while "every direction" in `F_p^n` means `(p^n−1)/(p−1)`
directions (already 7 at `F_2^3`, 15 at `F_2^4`, astronomically many at
`n≈19`). No mechanism on disk forces even one full line, let alone all
directions. Establishing line-richness would itself be the whole
arithmetic problem, with no input from Dvir.

**Kill 2 — even granting the premise, Dvir is unused; without it,
vacuous.** If `S_p` contains a line in a direction `v` with
`φ(v) ≠ 0` for the missing-coordinate functional `φ`, that line already
meets every value of `φ`, in particular `φ=1` — by elementary affine
geometry, no polynomial method, no cardinality bound. So the hitting
conclusion comes from the (false) premise alone and Dvir contributes
nothing. Conversely the contrapositive pays nothing either: a survivor
count below `C(p+n−1,n)` only says `S_p` is not Kakeya, i.e. some
direction lacks a full line — already obvious for a thin screen
survivor set, and it identifies neither a missing vector nor a proof
of absence in the box. The inequality also points the wrong way for a
box-kill certificate, which needs an *upper* bound (zero survivors),
not a lower bound on an assumed line-rich set.

**Kill 3 — mod-`p` hitting ≠ generator.** Even a residue class in
`S_p` with `φ=1` is not a Mumford pair: Hensel lifting needs a smooth
point with nonvanishing derivative (not supplied), the lifted
representative need not lie in the height/coefficient box actually
searched, `v² ≡ f (mod u)` over `ℤ` is strictly stronger than its
mod-`p` shadow, and independence is over `F_2` in Selmer/kernel
coordinates (`c5+c6=1`), not a mod-`p` functional value. Each step is
exactly the existing hard work (screens, saturation, Coleman), so the
Kakeya detour adds a false premise on top of it.

Cheap exact test (brute-force minimum Kakeya sets; mechanism check
that the bound is a weak lower bound on an assumed line-rich set, not
a producer):

```
F_2^2: points=4  directions=3  min_kakeya=3  Dvir_bound=3
F_2^3: points=8  directions=7  min_kakeya=5  Dvir_bound=4
F_2^4: points=16 directions=15 min_kakeya=6  Dvir_bound=5
F_3^2: points=9  directions=4  min_kakeya=7  Dvir_bound=6
```

Note the scale: at `n=19, q=2` Dvir gives `|K| ≥ 20` inside a
`2^19 = 524288`-point space — even as a largeness statement it is
negligible next to what a producer needs, and per Kill 2 the largeness
is not what would do the work anyway.

**No salvage reading.** If someone proved the survivor set contains a
line in a `φ`-transverse direction, that new arithmetic input would
give the mod-`p` hitting directly and Dvir would still be unused
(Kills 2–3 then apply to the lift). If line-richness is not proved,
Dvir is vacuous. The polynomial-method *technique* is already
represented by moonshot44; importing Dvir's statement adds no screen,
no bound in the needed direction, and no certificate.

## Salvage

None for production or certification. Pays 0 toward the C19 gap,
δ_class, and saturation. Do not revisit unless a line-richness (or
many-directions) theorem for an actual screen survivor set is proved
from arithmetic input — at which point the useful content is that
theorem, not Kakeya/Dvir.

## Friction footer

- Title-first stub was written before the distinctness scan, per
  brief; 185/191 were placeholder titles and 188/192 absent on disk at
  writing time (concurrent lanes), so distinctness is against
  1–184/186/187/189/190 present plus the B1–B50 theories grep. A
  collision with an in-flight lane on Kakeya/Dvir is possible in
  principle; the grep-clean history makes it unlikely. No rule change.
- The brute-force minima are a mechanism/scale check only, not a
  computation on `J_t`; load-bearing kills are Kill 1 (premise false,
  screens make survivors thin) and Kill 2 (premise ⇒ hitting without
  Dvir; no premise ⇒ Dvir vacuous).
- Gap coordinates quoted from `drafts/swarm116_moonshot_ledger.md`
  (C19 5/6, `c5+c6=1`), not the older t17/t18 gap-1 framing still used
  in many moonshot files — worth a ledger pointer in future briefs.
- No Lean, no GHA, no git, per brief.
