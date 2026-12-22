# Moonshot251 — SMT (z3 QF_BV) dense Mumford box at C19 with φ=c5+c6 circuit: KILLED at budget

Verdict: **KILLED at budget** (exact test `drafts/moonshot251.py`,
log `drafts/moonshot251.log`, EXIT:0, 132.7s). Not progress: H2
OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`delta_paid=0, closes=0, GRH=1`. No commit/push, no local Lean;
only `drafts/moonshot251.{py,md,log}` written. The dense box
itself is **not** killed (no UNSAT); SMT/QF_BV as a producer for
it at the stated budget is.

## Distinctness (grepped first)

`grep -ri 'smt|sat solver|z3-solver|cp-sat|constraint programming'`
over `drafts/theories/*.md`, `drafts/theories2/*.md`,
`drafts/moonshot*.md`, `drafts/lane*moonshot*.md`, `theories-h2.md`:
empty. The only `z3` hits in `drafts/` are the 3-adic ring
ℤ_[3] (e.g. `swarm95_t8_z3_consumer_lemma.md`). No SMT/SAT/CP
lane in theories/moonshots ≤250; nearest neighbours are the
enumeration producer boxes (deg17 weight-7 coeffs[−3,3], 2.11e9,
exhausted 72/72) and v-first factorisation (239/241/245), neither
of which searches the dense box below.

## Idea and box (whole, pre-registered in script)

C19: `X²=f(y)=1+4y+…+4y³⁷`, genus 18, kerDim=6, span 5/6,
missing `φ=c5+c6=1`. Encode monic `u` deg `m`, coeffs in [−3,3]
(dense: 7¹⁸≈1.6e15 at m=18, weight≥8 part uncovered by sparse
boxes, not enumerable), `v` coeffs in [−15,15] (`v₀≥0`), quotient
`q` coeffs in [−64,64] (`q_top=−4`), 38 coefficient equations
`u·q=v²−f` as z3 QF_BV (width 18, overflow impossible under the
bounds), plus `φ(u)=1` as an exact circuit (below). LIVE iff a
main solve (m=12/45s, m=18/60s) is sat and exact-verifies
(own division, full Slice kernel coords, span 6/6);
KILLED-at-budget iff both unknown with positive control sat.

## φ circuit (salvage, reusable)

`φ(u)` depends only on `u` coeffs mod 4: `β=(−1)^m rev_u(z)z^{m mod 2}`
has π-valuation 0 or 2; changing a coeff by 4 changes β by
valuation ≥74 (`val(2)=37`), so the unit part changes by `1+ε`,
`val(ε)≥72`; the annihilator functional `a` (derived in-script as
in 239) has support exactly local coords {20,22,23,24}, i.e. unit
coords `1+π^i`, `i=39,43,45,47<72`, `a₀=a₃₈=0`, and coords
`i<72` are unchanged by `1+ε`. The circuit mirrors
`LocalRing.coords_of_poly/local_coords_unit` symbolically over
ℤ/8 (BV3 basis vectors, valuation min, constant-factor
multiplications from `LocalRing.mul/inv_unit/pi_pow`, odd-m unit
extraction `β/π²` as exact ℤ/8-linear map). Validated in-script:
mod-4 invariance 24/24 random perturbations, circuit=φ 18/18
random `u` (m=6,17,18), `φ(D0)=0`. φ is not quadratic in the
mod-4 bits (scout fit inconsistent), hence the circuit.

## Result

```
[10.6s] self_test phi_mod4_invariant=24 circuit_eq_phi=18 a_support=[20,22,23,24] phi_i=[39,43,45,47]
[23.9s] solve m=6 B=3 C=7 Q=64 phi=0 -> sat 13.3s u=[1,-1,1,-1,1,-1,1] v=[1,0,2,0,2,0]  (D14, exact divides=1, phi=0)
[70.8s] solve m=12 B=3 C=15 Q=64 phi=1 timeout=45000ms -> unknown 45.2s
[132.7s] solve m=18 B=3 C=15 Q=64 phi=1 timeout=60000ms -> unknown 60.3s
RESULT moonshot251 verdict=KILLED_AT_BUDGET control_m6=sat control_exact=1 main_m12=unknown main_m18=unknown box=u[-3,3]_v[-15,15]_q[-64,64] phi_circuit=1 span=5/6->5/6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=132.7s
```

Scouting (not banked, same encoding): z3 Int/NIA unknown even at
m=6 (30s); OR-Tools CP-SAT unknown m=6 (30s) and m=12 (60s);
z3 QF_BV m=12 no-φ unknown 45s; QR-mod-p linear constraints
(p≤31, 62 constraints) did not rescue m=12 (unknown 90s). Solver
hardness is already at m=12, far below the m=18 target; a longer
budget or a SAT solver with better multiplier handling is the
only revival path, unpriced here. Dependency: `z3-solver`
(pip; script also looks in `/tmp/z3test`).

## Friction footer

- Slowed: `c33.build_base(19)` ~9s and FastLocal φ ~50ms/eval
  dominate validation; first scout swapped `build_base` return
  order (local/kernel) and got a nonsense annihilator — caught by
  `φ(D0)=1` sanity check before any claim.
- Guessed: nothing numeric in the verdict; box bounds
  (v≤15, q≤64) are stated scope, not proved sufficient.
- Rule: SMT/SAT producer lanes must run the smallest known-solution
  control (here m=6 D14, sat 13s) and one mid-size instance
  before pricing the target size — m=12 unknown at 45s already
  killed the m=18 hope (measure: zero target-size solves launched
  without a mid-size datapoint).
