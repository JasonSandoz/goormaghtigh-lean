# C13 v=2 Gram without nfhilbert: norm-image annihilator

Date: 2026-12-19. FOCUS H2. Scope: this file only; no Lean/git/heavy
CAS. Light GP toy on C7 only (below). Nothing committed.

## 0. Problem

`drafts/c13_selmer_fast.gp` timed out EXIT:124 after 3600 s in
`setupFastPlaces` at v=2 (`drafts/pari_20261219_c13_selmer_fast1.log`
ends after ambient basis, before any `fast place` line): the Gram
`fastG[1]` is built by `gramFromReps` = 378 `nfhilbert` calls at the
totally ramified prime above 2 (e=25, deg 25). At C7 (e=13) the same
step was 121 calls / 9.4 s; per-call cost at e=25 is evidently
>10 s and possibly far worse. Do not rerun, do not raise timeout:
replace the v=2 Gram construction. Odd places keep the existing
3-calls-per-prime Gram (unmeasured at C13, separately gated).

## 1. Method: chi_b = annihilator of the norm image

Local setup (both curves): K_P2 totally ramified over Q2, e = t
(13 at C7, 25 at C13), f=1, uniformiser pi = z^t/2 (z root of g),
V = K_P2^*/squares, dim_F2 V = e+2 (15 / 27), coords already
available fast: `coord2` = valuation parity + `ideallog % 2` against
`idealstar(nf, P2^(2e+1), 2, 2)` (structure cost ~10 ms at C7;
C13 log shows it completed before ambient basis).

Hilbert pairing B(a,b) in F2 (additive form, (a,b)=(-1)^B).
For fixed nonsquare b, a |-> B(a,b) is the unique nonzero character
of V with kernel = N_{L_b/K}(L_b^*)/squares, L_b = K(sqrt b)
(local class field theory / norm residue symbol; index exactly 2
since b nonsquare). So:

  chi_b := unique F2-linear functional on coord space annihilating
           coords of norm-group elements;  B(a,b) = chi_b(coord(a)).

Certificate property (load-bearing): we do NOT need to prove our
norm generators span V_{L_b}. Any explicit list of norms whose
coords span a codimension-1 subspace of V must span the whole norm
group (it is contained in it, and the norm group has codim 1), so
the annihilator is exactly chi_b. Acceptance gate per b:
image rank = dim V - 1, ker dim = 1. If rank < dim-1, add norm
generators; never accept an arbitrary ker vector (see friction).

Sparse basis of V (assert coord rank = e+2 at runtime):

  B = [pi, 5] ++ [1 + pi^i : i odd, 1 <= i < 2e]     (e+2 elements)

(-1 is dependent: -1 = 1-2, v(2)=e; do not include it. 5 = 1+4 is
the i=2e direction.) Gram in this basis G_B[a,b] = chi_b(coord(B_a));
coord Gram for the exporter: G_coord = Cb^{-T} G_B Cb^{-1} over F2,
Cb = coord matrix of B. This replaces `gramFromReps(1,...)` only;
`pairCoord/rowFast/sigma` consume `fastG[1]=G_coord` unchanged.

## 2. Norm generators per basis b (explicit, no nfhilbert)

Write ng(b) = list of elements of K that are norms from L_b.

(a) b = pi. L ramified, pi_L = sqrt(pi), e_L = 2e.
    Norms of V_L filtration generators pi_L, 5, 1+pi_L^i (i odd < 4e):
      N(pi_L) = -pi,  N(5) = 25,  N(1+pi_L^i) = 1 - pi^i.
    ng = [-pi, 25] ++ [1-pi^i : i odd < 4e]        (2e+2 elements)

(b) b = 5. L unramified (residue F4), sqrt5 in L, u=(1+sqrt5)/2
    (Tr u = 1, N u = -1; u^2: Tr 3, N 1). Norms of sqrt5, pi,
    1+4sqrt5, 1+4u, u, and 1+c*pi^i (i odd < 2e; c = sqrt5, u, u^2):
      N(sqrt5)=-5, N(pi)=pi^2, N(1+4sqrt5)=-79, N(1+4u)=-11,
      N(u)=-1,
      N(1+sqrt5 pi^i) = 1-5 pi^{2i},
      N(1+u pi^i)     = 1+pi^i-pi^{2i},
      N(1+u^2 pi^i)   = 1+3 pi^i+pi^{2i}.
    ng = [-5, pi^2, -79, -11, -1] ++ those 3e values.
    (First toy attempt with only c=sqrt5 gave image rank 6/15 at C7:
    the F4-residue directions c=u,u^2 are essential. Rank gate
    caught it; see friction.)

(c) b = 1+pi^j, j odd, 1<=j<2e. L ramified,
    pi_L = (sqrt b - 1)/pi^{(j-1)/2} is a uniformiser
    (v_L(sqrt b -1)=j), N(pi_L) = (1-b)/pi^{j-1} = -pi,
    Tr(pi_L) = -2/pi^{(j-1)/2}. Norms of pi_L, 5, 1+pi_L^k
    (k odd < 4e):
      N(1+pi_L^k) = 1 + T_k - pi^k,  T_k = Tr(pi_L^k),
      T_1 = Tr(pi_L), T_2 = T_1^2 + 2 pi,
      T_{k} = T_1 T_{k-1} + pi T_{k-2}   (pi_L^2 = T_1 pi_L + pi).
    ng = [-pi, 25] ++ [1+T_k-pi^k : k odd < 4e]    (2e+2 elements)
    All arithmetic exact in Mod(g); T_k for k<4e=100 at C13.

Then per b: C = coord matrix of ng(b) (dim x #ng), assert
rank_F2(C) = dim-1, chi_b = generator of ker(C^T), column of G_B
as above. Final gates: G_B symmetric, rank = dim, diagonal
G_B[a,a] = chi_{-1}-check i.e. B(a,a)=B(a,-1) on basis (compute
coord(-1), evaluate chi_b at a=-1 row), G_coord symmetric rank dim.

## 3. Toy validation on C7 (light GP, 2026-12-19, EXIT:0)

Script /tmp/c7_normimage.gp (not in repo; code in sec.4 is the
generalised form). e=13, dim 15, basis as above, coord rank 15.

- Every b (15/15): norm image rank 14, ker dim 1
  (b=5: 44 norm gens after F4 fix; others 28).
- G_B rank 15, symmetric; coord Gram rank 15, symmetric.
- Exact match with nfhilbert Gram on the same basis:
  120 nfhilbert calls 9.1 s vs norm-image total 0.69 s
  (incl. ~440 ideallog coords). match=1.
- G_B rows (basis pi,5,1+pi,1+pi^3,...,1+pi^25): first row
  [1,1,1,0,1,1,1,1,1,0,0,0,0,0,0], anti-diagonal tail as
  filtration predicts (B(1+pi^i,1+pi^j)=0 for i+j>2e in the
  computed matrix beyond the pi/5 rows/cols), diag
  [1,0,1,0,1,1,1,1,1,0,0,0,0,0,0] = B(a,-1) pattern.

Not validated: C13 timing (deg 25 ideallog x ~1400, T_k coefficient
growth k<100), odd-place Grams at C13, FAST_SPOT at v=2 (must be
disabled/replaced: it calls nfhilbert; spot-check v=2 instead by
symmetry + diagonal + reciprocity row5=row13-style global check
once M is assembled, or one single nfhilbert call with its own
timeout as a priced probe, never 378).

## 4. Paste-ready GP (general e; replace v=2 branch of setupFastPlaces)

Assumes globals nf,g,pi2elt (=pi),coord2,FASTCALLS as in
c13_selmer_fast.gp; e = poldegree(g) (13/25), dim = e+2.
Function-wrapped, one-line signatures where multi-line defs trap.

```gp
\\ Norm-image Gram at v=2: no nfhilbert. Returns coord Gram G_coord.
gram2NormImage(e) = {
  my(dim = e+2, pi = pi2elt, basis, Cb, GB, Ci);
  basis = concat([pi, Mod(5,g)], vector(e, i, 1+pi^(2*i-1)));
  Cb = matrix(dim, dim, i, j, coord2(basis[j])[i]);
  if(matrank(Mod(Cb,2)) != dim,
     error("gram2: sparse basis does not span V2"));
  GB = matrix(dim, dim);
  for(idx=1, dim,
    my(ng = normGens2(idx, e, pi), C, ker, chi, t0 = getwalltime());
    C = matrix(dim, #ng, i, j, coord2(ng[j])[i]);
    if(matrank(Mod(C,2)) != dim-1,
       error(Str("gram2: norm image rank != dim-1, b idx=", idx,
                 " rank=", matrank(Mod(C,2)))));
    ker = matker(Mod(C~,2));
    if(matsize(ker)[2] != 1, error("gram2: ker dim != 1"));
    chi = vector(dim, i, lift(ker[i,1]));
    for(a=1, dim,
      GB[a,idx] = sum(i=1, dim, chi[i]*Cb[i,a]) % 2);
    print("gram2 b idx=", idx, " ng=", #ng,
          " ms=", getwalltime()-t0);
  );
  if(GB != GB~, error("gram2: GB not symmetric"));
  if(matrank(Mod(GB,2)) != dim, error("gram2: GB rank != dim"));
  Ci = lift(Mod(Cb,2)^-1);
  my(Gc = matrix(dim, dim, i, j,
       sum(a=1, dim, sum(b=1, dim, Ci[a,i]*GB[a,b]*Ci[b,j])) % 2));
  if(Gc != Gc~, error("gram2: Gcoord not symmetric"));
  Gc;
};

normGens2(idx, e, pi) = {
  my(ng);
  if(idx == 1,
    ng = concat([-pi, Mod(25,g)],
                vector(2*e, i, 1-pi^(2*i-1)));
  , idx == 2,
    ng = concat(concat([Mod(-5,g), pi^2, Mod(-79,g), Mod(-11,g),
                        Mod(-1,g)],
                vector(e, i, 1-5*pi^(2*(2*i-1)))),
         concat(vector(e, i, 1+pi^(2*i-1)-pi^(2*(2*i-1))),
                vector(e, i, 1+3*pi^(2*i-1)+pi^(2*(2*i-1)))));
  ,
    my(j = 2*(idx-2)-1, tr = -2/pi^((j-1)/2), T = vector(4*e));
    T[1] = tr; T[2] = tr^2 + 2*pi;
    for(k=3, 4*e, T[k] = tr*T[k-1] + pi*T[k-2]);
    ng = concat([-pi, Mod(25,g)],
                vector(2*e, i, 1+T[2*i-1]-pi^(2*i-1)));
  );
  ng;
};
```

Call site: in `setupFastPlaces`, vi=1 branch replace
`reps=...; fastG[1]=gramFromReps(1,reps,dec[1])` with
`fastDim[1]=e+2; fastG[1]=gram2NormImage(e);` (e=poldegree(g)).
Set FAST_SPOT=0 for v=2 (keep odd-place spot checks), or gate the
spot block on vi>1. Definitions-load check before run (main stripped).

## 5. C13 budget and run gates (pre-registered)

- Calls: coord2/ideallog count = sum #ng = 52 (b=pi) + 80 (b=5)
  + 25*52 (b=1+pi^j) = 1432, plus 27 basis coords. Zero nfhilbert
  at v=2. C7 measured 0.69 s for ~440 coords at deg 13; deg-25
  ideallog price unmeasured -- per-b ms prints above are the gate:
  if b idx=1 exceeds ~120 s, stop and redesign (truncate T_k /
  norm gens modulo P2^51 before coord; coord only needs the class
  mod squares), do not let it run into another 3600 s timeout.
- Acceptance: basis coord rank 27; every b image rank 26, ker 1;
  GB/Gcoord symmetric rank 27; then existing gates unchanged
  (spans 12/8/5/5/3/5, M rank report-not-assert, ker<=10 success,
  sigma 27/27, cond1, GRH label, isoUsed/depUsed reported).
- Failure routing: image rank <26 at some b => add norm gens for
  that b type (filtration generators 1+pi_L^k even k / 1+4c in L)
  in same slot design, not nfhilbert fallback. Asymmetry =>
  coord/basis bug, stop. b=5 rank short => F4 directions missing
  (sec.2b), check u/u^2 terms present.

## Friction footer

- Trouble: Gram-by-nfhilbert scaled catastrophically e=13->25
  (9.4 s -> >3600 s timeout, no per-call price measured at target
  e before launch); first norm-image toy also silently produced a
  plausible column for b=5 from a 9-dim ker (image rank 6) --
  arbitrary ker vector happened to match nfhilbert.
- Rule: pairing/Gram constructions must (i) price one call at
  target degree/ramification before budgeting hundreds, and
  (ii) carry a codimension certificate (image rank = dim-1,
  ker dim = 1 asserted per column) -- never take ker[.,1] from
  an unasserted kernel, however plausible the output looks.
