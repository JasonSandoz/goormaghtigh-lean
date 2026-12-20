# Coleman ramified-disk route — C7 endgame centre P* at p=3

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light Sage 10.10 probes run
this session (prec 10, seconds each); all numbers below are
probe output, HEURISTIC until exported with provenance/guard
precision per `drafts/coleman_p3_redesign.md` §5. Uncommitted
until both walls finished (Jason).

## 0. Headline

1. **Direct `coleman_integrals_on_basis(P0,P*)` fails in Sage**,
   both algorithms, because `P*` lies in a ramified residue
   disk: residue point `(y,x) ≡ (2,1) mod 3`, `X = 2x+1 ≡ 0`.
   Frobenius algorithm dies in `_frob` (sqrt extension /
   Symbolic Ring coercion `TypeError`); Teichmüller dies
   `IndexError` in `teichmuller` (no Teichmüller point lifts a
   ramified residue point — `lift_x` finds no matching `y`).
   This is structural, not a precision issue: prec 10 and 20
   fail identically.
2. **Working route, no boundary extension needed:** the disk
   contains a genuine `Q_3`-rational Weierstrass point
   `W = (r,0)`, `g_7(r) = 0`, `r ≡ 2 mod 81` (Hensel: `g_7(2)`
   has `v3 = 4`, `g_7'(2)` a unit). Split
   `∫_{P0}^{P*} = ∫_W^{P*} − ∫_W^{P0}`:
   - `∫_W^{P*}`: `tiny_integrals_on_basis(W,P*)` — same disk,
     works, all 12 basis values `v3 = 1`.
   - `∫_W^{P0}`: `coleman_integrals_on_basis(W,P0)` — Weierstrass
     endpoint to non-ramified disk, works under **both**
     Frobenius and Teichmüller, identical output (cross-check).
   Boundary-point machinery (`get_boundary_point`, `P_to_S`,
   `S_to_Q`, `coleman_integral_from_weierstrass_via_boundary`)
   is therefore unnecessary for C7; keep it documented as
   fallback only if a future centre's disk has no rational
   Weierstrass point (e.g. root only in an extension).
3. **Lead gate as stated FAILS at P\* (rank-1 annihilator).**
   Holomorphic `c = ∫_{P0}^{P*} ω_i` valuations are
   `[1,1,3,1,1,1]`, so every integral annihilator row has
   `v3(c0) ≥ 1`; primitive kernel-basis rows give
   `v3(c0) ∈ {2,1,1,1,2}`. No row has `v3(c0) = 0`.
   Subdisk refinement (§4) is the continuation, exactly as
   pre-registered in the p=3 redesign §7 — and the first
   refinement step already excludes 2 of 3 subdisks.

## 1. Model pinning (scaled monic model actually used)

Desk model `x^2 + x = f_7(y)`, `f_7 = y+...+y^13`, is not
Sage-Coleman-ready in either form tried earlier:
`X^2 = 4f_7+1` has leading coefficient 4 (Sage:
`NotImplementedError: polynomial must be monic`), and
`y^2+y = f_7` (`h ≠ 0`) gives `NotImplementedError` in
`coleman_integrals_on_basis`. Working scaling:

- `u = y/4`, `V = (2x+1)/4^7`, curve
  `V^2 = ∑_{i=1}^{13} u^i/4^{13-i} + 1/4^14` (monic, rational
  coefficients, denominators prime to 3).
- Points: `P0 = (0,0)_desk ↦ (0, 1/4^7)`,
  conjugate `(0,-1) ↦ (0,-1/4^7)`,
  `P* = (y*,1) ↦ (y*/4, 3/4^7)`, `y*` Hensel root of
  `f_7(y*) = 2`, `y* = 2 + 3^2 + 2·3^4 + ...`,
  `W = (r/4, 0)`, `r = 2 + 3^4 + 3^6 + ...` root of `g_7`.
- Basis conversion (must be in every export):
  Sage differential `u^i du/(2V) = 2^{11-2i} ω_i` where
  `ω_i = y^i dy/(2x+1)` is the bridge basis, `i = 0..5`
  holomorphic. So `∫ω_i = 2^{2i-11} · (Sage value)_i`, and an
  annihilator row `a` (bridge coords) pairs against
  `2^{2i-11} logD_i`. All factors are 3-adic units: valuations
  and the lead gate are unaffected, values are not.
- Sage returns 12 values (`i = 0..2g-1`, incl. meromorphic);
  only `i = 0..5` enter the annihilator. Kernel computations
  over all 12 (dim 11) are meaningless for the gate — restrict
  first. (Probe initially did this wrong; caught by dimension.)

## 2. Probe results (prec 10, t=7)

- `logD = ∫_{P0}^{conj} ` holomorphic valuations `[2,2,1,1,2,2]`
  (bridge coords); consistency `logD + 2∫_W^{P0}` has
  valuations `≥ 5` componentwise (precision limit), as required
  by `conj(W) = W`.
- `c = ∫_{P0}^{P*} ω` valuations `[1,1,3,1,1,1]`.
- Annihilator kernel (rank-1 input, `D0` only): dim 5.
  Primitive basis rows: `v3(c0) = [2,1,1,1,2]`,
  `v3(c1) = [≥5,0,0,0,2]` with `c1 = A(y*)/f_7'(y*)`.
- Hence `F_α(P) = c0 + c1·v + ...`, `v = x-1`, `3 ∣ v` on the
  endgame disk, gives only `v3(F) ≥ 1` — no contradiction.
  **Do not export a `v3(c0)=0` lead claim for C7.**

## 3. Why c0 is divisible by 3 (sanity, not a proof)

`P*` is 3-adically close to `W` (`v3(y*-r) = 2`), and
`∫_W^{P*} ω_i` all have `v3 = 1`; `∫_W^{P0} ω_i` holomorphic
valuations `[2,2,1,1,2,2]`. The `v3 = 1` components do not
cancel against the annihilator because the annihilator is
cut out by `logD`, whose own `v3 = 1` components are at the
same indices `i = 2,3` where `c` has `v3 = 3,1`. Any future
centre choice should expect `v3(c0) ≥ 1` unless the centre is
moved off the `x ≡ 1 mod 3` locus — but the endgame disk is
that locus, so refinement, not recentring, is the tool.

## 4. Subdisk refinement: first step computed

Endgame `x mod 9 ∈ {1,4,7}` (all occur with `y ≡ 20 mod 36`
congruence-wise). `F_α = 0 mod 9` needs
`c0/3 + k·c1 ≡ 0 mod 3`, `k = (x-1)/3 mod 3`. Probe, over the
5 primitive annihilator rows:

| k | x mod 9 | min over rows of v3(c0/3 + k·c1) | verdict |
|---|---------|----------------------------------|---------|
| 0 | 1 | 0 | excluded |
| 1 | 4 | 1 | survives mod 9 |
| 2 | 7 | 0 | excluded |

Recentring at `x = 4` (centre `f_7(y) = 20`,
`y = 2 + 2·3^4 + ...`): row `v3(c0) = [4,2,2,2,5]`, vs
`[2,1,1,1,2]` at both `x = 1` and `x = 7` centres. So the
surviving subdisk is `x ≡ 4 mod 9`, and there `F_α` vanishes
to order `≥ 2` at centre for every row — consistent with a
genuine Coleman zero in that subdisk (expected: rank 1,
genus 6, zeros exist; Chabauty needs the zero isolated from
the endgame congruence, i.e. further refinement against
`y ≡ 20 mod 36`, which restricts `(x-4)/9 mod 3` jointly with
`y mod 27 ∈ {2,11,20}`).

Next steps, in order:
1. Joint congruence table: `(y mod 27, x mod 27)` pairs with
   `y ≡ 20 mod 36` and curve equation mod 27; for each
   surviving `x mod 27` class, centre `x = x0`, compute row
   `v3(c0)`, `v3(c1)`; gate = some row with
   `v3(c0) < v3(c1) + v3(x-x0)`-style strict dominance on
   every surviving class (exact consumed form to be pinned
   against the Lean bridge series shape before exporting).
2. If a class survives to `x mod 81`, escalate precision
   (prec 10 gives `c` to `O(3^5)`–`O(3^7)`; valuations above
   are exact at this precision, values are not export-grade).
3. Same W-split route for t=13,19: check `g_t` has a
   `Q_3`-root `r ≡ 2 mod 3` (Hensel needs `g_t(2) ≡ 0 mod 3`,
   `g_t'(2)` unit — verify per t before assuming; redesign
   §2 gives `v3(f_t(2)-2) = 2,2,3`, suggestive but not the
   same check).

## 5. Reproduction (light, ~8s)

Sage env: `PATH=$HOME/miniforge3/envs/sage/bin:$PATH
~/miniforge3/envs/sage/bin/python` (bare `sage` binary fails
without env `bin` on PATH: `gap` not found). Script shape:
scaled model §1, Newton for `r` and `y*` in `Qp(3,10)`,
`tiny_integrals_on_basis(W,P*)`,
`coleman_integrals_on_basis(W,P0)` (both algorithms),
basis conversion `2^{2i-11}`, holomorphic restriction,
kernel of `logD` row, primitive-normalise rows
(min entry valuation 0), evaluate `c0`, `c1 = A(y*)/f_7'(y*)`,
subdisk table §4, recentred centres `x ∈ {1,4,7}`.
Probe script was ephemeral (`/tmp/ram.py`); fold into
`drafts/sage_coleman_general_script.py` as the ramified-disk
path before any export run — do not re-derive from this doc.

## Friction footer

- Slowed by: three model forms failing for three different
  reasons (non-monic, `h ≠ 0`, ramified endpoint) with
  uninformative exceptions (`IndexError`, Symbolic Ring
  coercion); the redesign doc's "monic" claim for `4f_t+1`
  is wrong (leading coefficient 4) and cost a probe cycle.
- Guessed: W-split route from the residue-disk structure
  rather than Sage docs; boundary machinery turned out
  unnecessary because `W ∈ C(Q_3)`. Lead-gate failure is
  probe-exact at prec 10 for the valuations claimed, but
  row primitivity/normalisation conventions must be pinned
  against the Lean cert shape before the subdisk gate is
  stated as consumed.
- Rule that would help: Coleman briefs state the exact Sage
  model (scaling + basis conversion factor per index) and
  whether each endpoint's residue disk is ramified, with the
  endpoint-handling route (direct / W-split / boundary)
  named per endpoint — endpoint type, not genus, is what
  breaks Sage calls.
