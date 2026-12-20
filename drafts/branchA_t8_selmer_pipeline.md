# Branch A t=8 pilot pipeline — Selmer + Coleman p=3

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Light SymPy computations
this session are marked computed; everything else is design
with pre-registered targets. Uncommitted; focus = closing H2
(agents.md focus rule). Template: `drafts/wall1_c7_selmer_pipeline.md`
(C7 calibration) + `drafts/coleman_p3_redesign.md` (p=3 disks),
adapted to t=8 field data in `drafts/branchA_t8_t9_field_data.md`.

## 0. Why t=8 is the Branch A pilot

- Branch A slice: `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`
  (t=22 eliminated). t=8: n=16, genus `g = 7`, Exact-3 /
  Chabauty threshold `dim Sel^(2) <= t-3 = 5`, equivalently
  rank `<= 5 = g-2` for the Coleman step. (Task brief's
  "threshold3?" is t=6's number; t=8 threshold is **5**.)
- Field is Branch-B-shaped despite `3 | y`: `K = Q[z]/(g16)`,
  `g16 = z^15 + 4(z^14+...+1)`, degree 15, irreducible
  (mod 5/7/23 irreducible; Newton at 2), signature (1,7),
  unit rank 7, index `128 = 2^7`, integral basis
  `1..z^7, z^8/2..z^14/2`,
  `d_K = -2^14 * 107 * 6357811 * 7446626992967`,
  `|d_K| ~ 8.3e25`, ramified `{2,107,6357811,7446626992967}`,
  **3 unramified**, 2 totally ramified (e=15)
  (branchA_t8_t9_field_data.md §§1-5). No class/Selmer/rank
  data exists yet; nothing below claims any.
- Slack prior (assessment, from field draft §7): ambient unit
  dim 8, repo unit bound `t-2 = 6`, threshold 5. So the pilot
  question is sharp: does the stacked matrix kernel land
  `<= 5` (pass, >=1 slack under unit bound), `= 6` (unit bound
  sharp, Selmer alone insufficient — rank could still be
  `<= 5`, needs sharper rank input), or `>= 7` (pipeline or
  normalisation bug, since it would contradict the unit bound
  if that bound's normalisation matches — check before
  believing). Pre-registering these three outcomes now.

## 1. Normalisation declaration (pinned, same as C7)

Model `X^2 = 4f(y)+1`, `f(y) = y+...+y^15`, desk `X = 2x+1`,
`x^2+x = f(y)`. Descent field `K = Q[z]/(g16)`, `theta = 1/z`
root of f, `delta([P-inf]) = y0 - theta`, D0 = point
`(y,x) = (0,0)`, `delta(D0) = -z mod squares`, `N(-z) = 4`,
`N(-1-z) = 3`, `N(-3-z) = 1` (field draft §6).
Ambient: S-unit, D0 counted, torsion not subtracted
(fake-Selmer reconstruction N0-N6, as C7). `J(Q)[2] = 0`
expected from f irreducible (theory bridge, labelled).
`disc(f) = disc(g16)` computed exact this session, so odd
model-bad primes = `{107, 6357811, 7446626992967}`; 3 is not
bad, included in S as safety/anchor prime exactly as C7
(enlarging S leaves Sel unchanged if local condition exact;
minimal-S cross-check specified).

## 2. The S set and dimensions

Decomposition types (e,f): field draft §5 for 2,3,107,
6357811; large prime computed this session (SymPy
`factor_list` mod p, 1.6s): `7446626992967: (2,1),(1,1),
(1,1),(1,2),(1,9)` — Dedekind valid (odd p, p ∤ index=2^7).

    S_fin = {2, 3, 107, 6357811, 7446626992967}, S = S_fin+{inf}
    above 2:             1 prime   (15,1)
    above 3:             6 primes  (1,1),(1,2)x3,(1,4)x2
    above 107:           4 primes  (2,1),(1,1),(1,1),(1,11)
    above 6357811:       4 primes  (2,1),(1,1),(1,4),(1,8)
    above 7446626992967: 5 primes  (2,1),(1,1),(1,1),(1,2),(1,9)
    |S_K| = 20        minimal S (drop 3): |S_K| = 14

    dim U   = r1+r2 = 8
    dim U_S = 8 + 20 = 28   primary
            = 8 + 14 = 22   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

Unlike C7, `Cl_S(K)[2]` is **unknown**: h_K not computed.
If bnfinit+bnfcertify give h_K=1 (or Cl[2]=0), ker psi = 0
and fake=true as C7. If Cl[2] != 0, the matrix below computes
fake dim only, and true dim = fake + dim ker psi with
ker budget `5 - fake` — the pilot then measures exactly how
much ker bound is needed. Either outcome is decisive
information; do not assume h_K=1 in the export.

## 3. Ambient basis (28 generators, pinned order)

As C7 §2 (principal generators, triangular valuations), but
existence of principal generators is conditional on h_K=1:

    a0       = -1
    a1..a7   = fundamental units (bnf.fu, expect 7)
    a8       = pi_{P2} := z^8/2   (pinned; v_{P2}=16-15=1)
    a9       = pi_{3,1} := -1-z   (pinned; N=3, f=1 prime /3)
    a10..a28 = bnfisprincipal generators of remaining 19
               S-primes, idealprimedec order per prime,
               primes in S_fin order

Assertions: each `bnfisprincipal` exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, switch to
bnfsunit ambient and record Cl_S presentation instead);
valuation matrix of a8..a28 is identity on S_K;
`bnfsunit`/`bnfunits` cross-check agrees. Export coefficient
rows in power basis `1,z,...,z^14` (15 rationals), as C7.

D0 coordinates: `(z) = P2^2` (N(z)=-4, supported above 2),
`-z/a8^2 = -4/z^16 = 1/(1+z+...+z^14) =: u_D0`, decompose
via `bnfisunit`, reduce mod 2:
`d0 = (torsion bit, 7 unit bits, 0,...,0) in F2^28`.
Assertions: `d0 != 0`, `d0 in ker M`. Failure = pipeline bug.

## 4. Norm matrix (6 x 28) and local rows (22)

Norm rows: sign, v2, v3, v107, v6357811, v7446626992967
mod 2, from exact `norm(a_j)`. Expected rank 6 (f=1
generators above each odd prime give each valuation row;
a8 gives v2; a0 sign). Sign row = inf condition, do not
double-count. Norm kernel dim 22 expected.

Local dimension table (same derivation as C7 §5: odd v,
c components, norm surjective via f=1 component, rows = c-1;
v=2 totally ramified degree 15, dim K_2*/sq = 17,
ker N_2 dim 14, rows 7):

    v            components  dim ker N_v  dim Im delta_v  rows
    2            1           14           7               7
    3            6           10           5               5
    107          4           6            3               3
    6357811      4           6            3               3
    7446626992967 5          8            4               4
    inf          1           0            0               0 (in norm)
    total local rows = 22

Pairing functionals and beta generation exactly as C7
§5.1-5.2 (`nfhilbert` product, isotropy + span-dim targets
7/5/3/3/4, witnesses exported). Beta search specifics t=8:
v=2 even integer y0 (`f(y0) = 1 mod 8`); odd v: Legendre
`f(y0)` square, avoid double root mod v (root of g16 mod v
squared factor; y0 = inverse of double-root z mod v).
Span short at v=2 (target 7, largest yet) is the likeliest
search failure — fallback rational y0 = a/2^k, then
conjugate-pair divisors flagged as extra theory (C7 §5.2).

## 5. Stacked matrix and pre-registered outcomes

    M = [ norm 6x28; local 22x28 ]  : 28 x 28 over F2
    rank(M) = 28 - dim Sel_fake   (in pinned normalisation)

    ker dim <= 5  PASS: threshold met (rank >= 23). If also
                  Cl[2]=0 certified, dim Sel <= 5 unconditional
                  on computation; Coleman step needs rank<=5
                  generators (§6 gate).
    ker dim = 6   MARGINAL: unit bound sharp. Selmer does not
                  bound rank <= 5. Options: sharper rank bound
                  (4-descent/Sha[2] analysis), or Coleman with
                  rank exactly 6 = g-1 (annihilator dim 1,
                  lead gate still possible but no slack),
                  or MW-sieve hybrid. Decide with data, not now.
    ker dim >= 7  STOP: contradicts unit bound t-2=6 if
                  normalisations match; diagnose beta span /
                  pairing / S omission before any conclusion.
    d0 not in ker STOP: pipeline bug (C7 §3 logic).

Minimal-S cross-check: delete a9..a14 columns (primes above
3), v3 norm row, v=3 local rows: 22x22, same ker dim,
d0 restricted. Both must agree.

Export: JSON as C7 §8 with t=8, ambientDim=28, localRows=28,
fakeDim=ker dim as computed, kerPsiDim/selmerDim/rank only
as certified (GRH flags per artefact; bnfinit output
GRH-conditional until bnfcertify, per bnfcertify semantics
draft). F2KernelCert projection identities verified in
Python before Lean (verifier pattern exists for C7).

## 6. Coleman p=3 disks for Branch A t=8

Computed this session (exact enumeration): desk points mod 3
`(y,x) in {(0,0),(0,2),(1,0),(1,2),(2,1)}`, +inf:
`#C(F_3) = 6`. Good reduction at 3: `resultant(4f+1,(4f+1)')
= 1 mod 3`. (Contrast Branch B t=7,13,19: 4 points, single
endgame disk (2,1); t=8 has more disks but better centres.)

Branch A endgame: `y % 12 = 0` => `y = 0 mod 3`, curve eq
forces `x = 0 or 2 mod 3`. Two endgame disks, both with
**known rational centres**: `(0,0)` = D0 point and `(0,-1)`
(conjugate, x=-1 = 2 mod 3). This is easier than Branch B
p=3 (no rational centre, c0 gate): here c0 = 0 on both
disks for any true annihilator, local parameter `y`
(`f'(0)=1`, `2x+1 = ±1` unit at centres), series
`F_alpha = c1*y + c2*y^2 + ...`, `c1 = a0/(2x0+1) = ±a0`
for `alpha = sum a_i omega_i`, `omega_i = y^i dy/(2x+1)`,
i=0..6. Endgame `3 | y`, `y != 0`:
`F_alpha / y = c1 + y*K`, so **lead gate: some annihilator
row with `3 ∤ a0`** gives `v3(F_alpha) = v3(y)`, finite,
contradicting `F_alpha(P)=0`. Layer-B shape identical to
p=2 series_ne_zero with 2|y replaced by 3|y. No subdisk
refinement, no Hensel centre, no c0 integral needed.
Sage data: log matrix of MW generators (basis factor 2 vs
Sage, as p3 redesign §1), annihilator rows mod 3^prec
(prec=12 export / guard higher), ortho_mod `3^prec | dot`,
minor det prime to 3, lead gate `3 ∤ a0` computed first at
low precision.

**Critical gate (all curves, stated plainly):** annihilator
rows require explicit MW generators spanning `J(Q) ⊗ Q`
(rank r <= 5), not just Selmer dim bound. Known points give
only D0 (rank >= 1 witness pattern exists); small search
`|y| < 200` this session found no other rational point
(computed, desk eq). If rank > 1, generators must come from
descent/Selmer representatives lifted to points, or
Chabauty-Kim / MW-sieve variants — this, not the lead gate,
is the Coleman bottleneck. Selmer kernel basis vectors are
the input to that lift; record them in the export even if
ker dim > 1.

## 7. Order of operations (main agent, serialized CAS)

1. `nfinit(g16)`: confirm d_K, index 128, sign [1,7], basis.
   `idealprimedec` at S_fin: confirm §2 types incl. large p.
2. `bnfinit(g16)`: clgp, fu count 7, tu, reg. GRH-labelled.
   Gate: clgp trivial? If not, record Cl[2] rank; pipeline
   continues as fake-dim measurement (§2).
3. `bnfcertify` / quotient variant: elapsed + result logged;
   quotient suffices for h_K=1 if clgp trivial.
4. Ambient + D0 + norm matrix (§§3-4) with assertions.
5. Beta spans + pairing rows (§4), isotropy checks.
6. Stack M, rank/ker, minimal-S cross-check, export JSON +
   Python verifier (projection identities).
7. Sage (once installed): genus-7 p=3 probe, log matrix for
   available generators, lead gate `3 ∤ a0` on annihilator
   of known span — labelled partial until MW span certified.
8. Only then Lean instantiation (F2KernelCert 28x28 decide
   cost warning: C13 draft flagged 45x45; 28x28 measure first
   in Python/kernel-toy before committing shape).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT line (agents.md). One heavy CAS at
a time; steps 1-2 expected light by C7/C13 calibration
(assessment), step 3 is the unknown cost.

## 8. What t=8 pilot proves for Branch A generally

If ker <= 5 and h_K certifies: template transfers to
t=10,11,14 (3 unramified, similar shape) with only S/matrix
sizes changing. t divisible by 3 (6,9,12,15,18,21) needs
ramified-3 local rows — t=8 does not test that; do not
claim transfer there. If ker = 6: every Branch A t likely
sits at unit bound = threshold+1, and the whole branch
needs the marginal-case machinery (§5) — pilot saves
repeating Selmer computation 13 times before learning that.

## Friction footer

- Slowed by: reconciling three templates (C7 pipeline, p3
  redesign, t8 field draft) whose disk/S conventions differ
  by branch; large-prime splitting type was missing from
  field draft (script cutoff p<1e7) and needed computing.
- Guessed: nothing numeric; local-row dimension formula and
  maximal isotropy are theory bridges (B2a) as at C7;
  bnfcertify cost and h_K are unknown, gated in §7.
- Rule that would help: field-data drafts should compute
  splitting types at all ramified primes regardless of size
  (mod-p factorisation at p~1e13 took 1.6s here), since
  pipeline S_K counts block on exactly that.
