# Coleman alternative prime for 3 | t curves — p = 5

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS (light sympy enumeration only).
Uncommitted until walls finished. Inputs:
`drafts/coleman_p3_redesign.md` (Branch B p=3 design, consumed
forms), `drafts/coleman_c7_data_spec.md` (Sage BBK limits),
Branch A field data drafts t6/t8-t9/t12-t13/t14-t15/t18-t19.

## 0. Headline

- **p = 3 is bad reduction for every 3 | t curve**, so the
  Branch B p=3 design does not transfer: for
  `C_t : x^2+x = f_t(y)`, `f_t = y+...+y^(2t-1)`, Sage model
  `X^2 = g_t(y)`, `g_t = 4 f_t + 1`, `X = 2x+1`, sympy exact:
  `deg gcd(g_t, g_t') mod 3 = 2t-2` (10,16,22,28,34,40 for
  t = 6,9,12,15,18,21). Consistent with 3 ramified / `3|disc`
  iff `3|t` pattern in field-data drafts. BBK hypotheses fail.
- **p = 5 is good reduction for all six t** (`gcd` degree 0 mod 5)
  and the point counts are tiny: `#C_t(F_5) = 4,7,3,5,5,6`.
  That is the alternative prime. Odd p, good reduction, odd
  degree `2t-1`: Sage BBK Coleman applies in principle, genus
  `g = t-1 = 5,8,11,14,17,20` is the scaling risk, not p.
- Unlike Branch B at p=3, **Branch A endgame `y % 12 = 0` gives
  no mod-5 restriction**: every affine F_5 disk can occur.
  So this is a genuine multi-disk Chabauty computation
  (2–6 affine disks), not a single endgame disk. Still small.
- t=12 is Exact-3-shaped at p=5: only disks `(0,0),(0,4),∞`.
  t=15 also has `#C(F_11)=3` as a backup prime (below).

## 1. Reduction counts (sympy exact, this session)

Affine points `(y,x) mod 5`, `x^2+x ≡ f_t(y)`, plus `∞`:

| t | g | #C(F5) | affine disks (y,x) | known-point disks |
|---|----|--------|---------------------|-------------------|
| 6  | 5  | 4 | (0,0) (0,4) (1,2) | (0,0),(0,-1) |
| 9  | 8  | 7 | (0,0) (0,4) (1,1) (1,3) (2,1) (2,3) | (0,0),(0,-1) |
| 12 | 11 | 3 | (0,0) (0,4) | both |
| 15 | 14 | 5 | (0,0) (0,4) (2,1) (2,3) | (0,0),(0,-1) |
| 18 | 17 | 5 | (0,0) (0,4) (1,0) (1,4) | (0,0),(0,-1) |
| 21 | 20 | 6 | (0,0) (0,4) (1,2) (2,1) (2,3) | (0,0),(0,-1) |

`f_t(y) mod 5` by y=0..4 (reproduce in export bundle):
t6: 0,1,4,4,4 · t9: 0,2,2,3,4 · t12: 0,3,4,4,4 ·
t15: 0,4,2,3,4 · t18: 0,0,4,4,4 · t21: 0,1,2,3,4.
`x^2+x mod 5 ∈ {0,2,1,2,0}` for x=0..4, hence the table.
Elementary Lean proof shape per t: finite enumeration mod 5,
no CAS in proof.

Backup primes (same sympy run, gcd degree 0 = good):
`#C(F_7)=13,13,15,13,15,15` — too many disks, reject.
`#C(F_11)=12,16,11,3,15,11` — only t15 useful (3 disks
`(0,0),(0,10),∞`, Exact-3-shaped; keep as t15 cross-check /
fallback if p=5 lead gate fails there).
`#C(F_13)=25,18,25,17,25,18` — reject.
p=5 is the unique small prime with few disks across all six.

## 2. Disks, local parameters, lead gates

Basis `ω_i = y^i dy/(2x+1)`, i<g; Sage basis is half ours
(factor 2, a 5-adic unit; record in export, cf. p3 redesign §1).
Annihilator rows `α = ∑ a_i ω_i`, `a ∈ Z_5^g`, from Coleman
log matrix of supplied MW generators (Wall 1 rank input:
need rank ≤ g-2 for ≥2 rows; Exact-3 threshold rank ≤ t-3
gives ≥2 rows with slack — same input as p=2/p=3 designs).
`F_α(P)=∫_∞^P α` vanishes at rational points given rank input.

Per disk, centre `P* ∈ C(Q_5)` Hensel-lifted from the F_5 point
(smooth: good reduction), series `F_α = c0 + c1 u + ...`,
endgame points have `5 | u` in the parameter below.

- **Known-point disks (0,0), (0,4):** centres are the rational
  points `(0,0)`, `(0,-1)` themselves. `c0 = 0` for rows
  annihilating `D0=[(0,0)-∞]` resp. its conjugate.
  Parameter `u = y` (`2x+1 = ±1`, unit). Lead gate:
  **some row with `v5(c1) = 0`**, `c1 = A(0)/(2x0+1) = ±a0`.
  So gate = some annihilator row has `a0` a 5-adic unit.
  Then only zero in disk is the centre; endgame `y>2000`
  excluded. This is the p=2-style gate, at p=5.
- **Other disks:** no known rational point (check per t on
  import: any extra known point changes gate type).
  Lead gate: **some row with `v5(c0) = 0`**,
  `c0 = ∫_{(0,0)}^{P*} α` genuine Coleman integral.
  Parameter: `u = y-y0` if `2x0+1 ≢ 0 mod 5`; the ramified
  cases `x0=2` occur at t6 (1,2) and t21 (1,2), where
  `u = x-2` and `f_t'(1) ≡ 1 mod 5` (both t), so
  `ω_i = y^i du/f_t'(y)`, centre values units × `y0^i`.
  All other listed disks: `2x0+1 ∈ {±1,±3}` unit, `u=y-y0`.
- **∞ disk:** endgame y finite, no data needed; record only
  that ∞ is the basepoint, as in p3 design.
- Gate failure continuation, in order: (i) more annihilator
  rows if rank slack allows; (ii) subdisk refinement mod 25,
  125 (cap depth stated in export, Lean coeffs indexed by
  subdisk — same mechanism as p3 redesign §7); (iii) backup
  prime (t15 p=11; others: MW sieve at auxiliary prime to
  kill surviving disks, not a new Coleman prime by default).
  Do not silently switch prime: disk table above is the
  reason p=5 was chosen.

Gate count per t (affine disks needing a gate): 3,6,2,4,4,5.
t12 cheapest (2 known-point gates, both `a0` unit check);
t9 most expensive (6 disks, genus 8).

## 3. Sage BBK feasibility, precision

- BBK (Balakrishnan–Besser–Kaya in Sage): odd p, good
  reduction, odd-degree hyperelliptic — all hold at p=5.
  Model `X^2 = g_t(y)`, degree 11..41.
- Scaling risk is genus: Frobenius matrix `2g × 2g` =
  10,16,22,28,34,40. Published Sage Coleman experience is
  mostly genus ≤3 (see sage_availability draft); genus 20
  at p=5 is unbenchmarked. **Probe order t6 → t9 → t12**
  with time/RSS logged; do not promise t18/t21 until t12
  timing extrapolates inside RAM (7.8 GiB, serialize Sage
  like Lean/CAS).
- Precision: export `prec` with `5^prec` modulus, internal
  guard digits, `ortho_mod: 5^prec | dot(row, log gen)`,
  minor det prime to 5, rows read as mod-`5^prec` reductions
  of true Z_5 rows (same honesty labelling as p3 spec:
  integer rows do not exactly annihilate).
- c0 integrals to non-rational centres P*: Coleman integral
  `(0,0) → P*` via Sage `coleman_integral` on the disk;
  record P* coordinates to working precision as data.
  Verification: stability at prec+4, `F_α((0,-1)) ≡ 0`,
  known-point disk c1 vs `±a0` exact, Python JSON verifier
  re-checking dots/minor/gates from exported integers only.

## 4. Lean consumed forms (delta from p3 bridge)

Same structure as `coleman_p3_bridge_draft.lean.txt` with:
prime 5; disk type = per-t finite list from §1 table (not
4 disks); `lead_spec` per disk: known-point disks
`∃ row, ¬5 ∣ a0_row`-form, other disks `∃ row, ¬5 ∣ c0`;
tail `= 5*K` in parameter u (endgame `5|u`); C3 diskOf
spec: supplied disk assignment lands in table, no single
endgame congruence to shrink to a proved lemma (contrast
Branch B p3) — C3 stays labelled, or prove disk membership
from equation mod 5 by finite enumeration (preferred:
`y mod 5, x mod 5` cases, elementary).
Assembly: rank+2 ≤ g → cert → CurveSol t → False, per t,
with Branch A slice `y%12=0, y>2000` only used to exclude
centres `(0,0),(0,-1)` and ∞. Note curve closure at given t
closes both branches for that t; 3|t list here is Branch A
t∈{6,9,12,15,18,21} (t=21 beyond t≤22 tail slice edge:
still needed, tail leaves t≤22).

## 5. Order of attack

1. Sage probe t6 p=5: log matrix, annihilator rows, a0 gate,
   (1,2) c0 gate. Kill criterion: genus-5 BBK already
   infeasible in RAM/time → p=5 route dead for all six,
   escalate (Magma access question / formal-group log).
2. t12 (2 gates, genus 11) and t9 (6 gates, genus 8) —
   whichever probe scaling favours.
3. t15 (p=5, p=11 backup), t18, t21 by genus.
4. Each t: export JSON + verifier + Lean instantiation
   skeleton before next t (pipeline, not batch).

## Friction footer

- Slowed by: no per-t known-rational-point list in repo for
  Branch A curves; assumed only (0,0),(0,-1),∞ and flagged
  recheck on import. Sage genus scaling is assessment, not
  measurement (no Sage run, per scope).
- Guessed: rank ≤ t-3 input will import for these t (Wall 1
  data not yet computed for Branch A); gate success itself
  is a computation, not claimed.
- Rule that would help: Coleman briefs state endgame
  congruence slice explicitly (Branch A y%12=0 gives no
  mod-p restriction — single-disk intuition from Branch B
  p=3 does not transfer), and repo keeps a known-points
  table per curve t.
