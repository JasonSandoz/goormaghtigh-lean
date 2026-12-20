# t=17/t=18 probe plan — before any exporter slot

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS in this sheet. Companion:
`branchA_t17_t18_export.md` (pinned numbers, literal port,
run protocol — authoritative for exporter construction).
This sheet is only the probe stage that must land first.
Nothing committed (Jason: uncommitted until both walls
finished).

Context at writing: Branch B Selmer done (C7 ker1
unconditional, C13 ker2, C19 ker6, all sigma cond1=1);
Branch A t6 ker3, t8 ker3, t9 ker4, t10 ker2, t11 ker4,
t14 running. t17/t18 are the two heavyweights: t17 deg33
root disc ~149, hardest bnfinit, no 3-index collapse;
t18 deg35, F(18)<0 (no height bound at any constant),
3 wild-ramified, c3 unknown, v3(disc f18)=34 with index
collapse shrinking |d_K|. Probe both, export whichever
bnfinit returns first; never serialise one behind the
other's hang.

## 0. Closed-form inputs (use, don't re-derive)

    f_t(z) = z^(2t-1) + 4(z^(2t-2)+...+1)
    (z-1) f_t(z) = z^(2t) + 3 z^(2t-1) - 4,  f_t(1) = 8t-3
    |disc f_t| = 2^(4t-4) (4(2t)^(2t) + 3^(2t)(2t-1)^(2t-1))
                 / (8t-3)^2
    signature (1, t-1), torsion {+-1}, unit+torsion F2-rank t
    2 totally tamely ramified: e=2t-1, f=1, pi2 = z^t/2,
      dim K_{p2}^x/squares = 2t+1, v2 target t-1
    odd p in S: target = |S_p| - 1 (norm surjective, since
      sum e_p f_p = 2t-1 odd forces an e,f-odd component)
    ambient = t + |S_K| + dim Cl_S(K)[2]

Audit status (2026-12-19): disc formula exact vs sympy
t=3..12 and repo factorisations; signature/ambient and
2-adic structure verified; 3 unramified iff 3∤t at disc
level, field-level c3 still to probe at t18. disc(f_t)
is not d_K: index-prime audit (269 lesson) is part of
the probe output, not removed by the closed form.

Pre-factoring: compute disc(f_t) from the formula in
Python, factor the odd numerator externally (ECM/MPQS in
swarm, light), and pass explicit prime lists into
nfinit/bnfinit (`nfinit([f, listP])` shape per PARI docs
— verify argument shape in-script before the timed run)
so PARI never stalls factoring disc internally at
deg 33/35. Expected factorisations to assert against:

    t17: d_K = 2^32 * P25 * P38, index 2^16
      P25 = 3405562174779838581949267
      P38 = 35742965420537345919218091786679028107
    t18: disc(g36) = -2^68 * 3^34 * 179 * 891571
           * 246392311046971547
           * 12692574480911494768673177; index unknown

## 1. Probe script per curve (one serialized slot each)

Light stage first (seconds–minutes, hard print after
every step so a hang localises):

1. nfinit with pre-factored prime list; print disc,
   index, sign, integral basis height. Assert sign
   (1,16)/(1,17) and disc/index vs §0. Any mismatch =
   stop, report, do not proceed to bnfinit on a wrong
   field.
2. idealprimedec at every p in S_fin; print (e,f) types.
   - t17 S={2,3,P25,P38}: confirm 2:(33,1),
     3:(1,1),(1,16)x2, P25:(2,1),(1,1)x2,(1,9)x2,(1,11),
     P38:(2,1),(1,6),(1,8),(1,17); |S_K|=14, amb=31,
     targets [16,2,5,3].
   - t18 S={2,3,179,891571,246392311046971547,
     12692574480911494768673177}: this settles c3 =
     #primes above 3 (wild), hence |S_K|=27+c3,
     amb=45+c3, targets [17,c3-1,5,9,3,5], fast dims
     [37,2*c3,12,20,8,12], and whether -1-z pins a
     (1,1) prime above 3. Until this prints, every t18
     ambient/target number in any sheet is symbolic.
3. nfsubfields gate: t17 expected none (S33 deduction);
   t18 deg35=5x7 genuinely open. A subfield at either
   curve is a routing event (descent/norm shortcut
   review), not a probe failure — print and stop for
   re-plan before bnfinit spend.
4. Index-prime audit: primes dividing index but not
   d_K (269 shape) listed explicitly; if one exists it
   joins S or gets an enlarged-S variant pre-registered
   before export, never discovered mid-run.

Heavy stage, only after 1–4 print clean:

5. bnfinit, GRH-labelled, pre-registered timebox 1800s,
   heartbeat prints, result checkpointed to file
   (clgp, fu count = t-1 asserted, regulator, unit
   coefficient heights) so the exporter slot never
   re-pays a successful bnfinit. Keep f_t in native
   sparse basis: no polredabs; polredbest only if LLL
   visibly lowers coefficient height without breaking
   the v=2 exporter basis (pi2 = z^t/2 pinning).
6. No bnfcertify in the probe. C13 precedent: full and
   quotient certify both EXIT:124 at deg25. At deg33/35
   certify is not a plan; a quotient attempt needs fast
   trivial clgp plus its own capped slot and never
   blocks export.

## 2. Routing on probe outcomes

- bnfinit returns, clgp trivial or Cl[2]=0: export per
  companion sheet §4 (timeout 1800, verifier same slot).
  Ker reported never asserted: t17 ker<=14 PASS /
  =15 MARGINAL / >=16 STOP; t18 ker<=15 / =16 / >=17.
- Cl[2] != 0: fake dim measured, not abort. Ambient
  gains dim Cl_S[2] (§0 formula), ker-psi budget =
  threshold - fake; Stoll cond1/cond2 route first,
  generator search at s~14/15 not staffed unless Stoll
  fails. (Precedent: t9 clgp order 2, ker4 still PASS.)
- bnfinit timeout at 1800s: record EXIT:124 with stage
  reached, do not extend silently. Fallbacks in order:
  (a) pre-factored prime list audit — was PARI factoring
  internally anyway? (b) polredbest basis retry, one
  slot; (c) park curve, export the other heavyweight,
  Coleman-side work (below) proceeds without Selmer.
  A longer bnfinit is a Jason-level machine commitment.
- c3 large / v3 target c3-1 large at t18: true-row
  search at wild 3 has no precedent; pre-register
  span/rank split per place in the export log before
  any family widening.

## 3. Coleman-side prep that does not wait for probe

- t17 (3∤t): p=3 two-disk, P0=(0,+-1) in (y,W) coords.
  Gate corrected 2026-12-19: alpha0 a p-adic unit
  (j0=0), or finite c_e Newton-polygon unique-minimum
  check on the exported row — j0 in {0,2,3} alone is
  insufficient (counterexample rows at m=1). Export
  c_e, never alpha_j patterns alone.
- t18 (3|t): p=5 four-disk collapse verified: surviving
  y mod 5 in {0,1}, two conjugate pairs; y=1 disk has
  Q5 points by Hensel (g18(1)=141 nonsquare kills only
  the rational centre), so both pairs need Coleman
  gates under the same corrected c_e rule. t12 is the
  two-disk validator for this bridge (only y=0 disk
  pair, known points (0,0),(0,-1), #C12(F5)=3).
- Jacobi(8t-3, y-1)=+1 (gcd=1) cuts exactly half of
  coprime Branch A classes at t17/18/19: sieve
  pre-filter only, no Selmer/Coleman interaction, do
  not quote conditional percentages as intrinsic.

## 4. Budgets

Probe light stage: minutes. bnfinit: 1800s cap each,
serialized, PATH=$HOME/miniforge3/envs/sage/bin:$PATH,
tee to drafts/pari_20261219_t{17,18}_probe1.log with
RESULT line (disc/index/c3/clgp/fu/EXIT) on every exit
path. Export budgets live in companion sheet §4
(v2 norm-image Gram ~100s scale, nfhilbert at P2
banned, cubic nonsquare family from the start,
classify cap 20000, isoUsed<=2 pre-registered
acceptable-with-flag at v2 target 16/17).

## Friction footer

- Trouble: t17/t18 are where every earlier shortcut
  compounds — unmeasured per-call prices (C13
  nfhilbert EXIT:124), nonsquare-family degeneracy at
  large f (C19 f=18, two runs), brief dims as asserts,
  symbolic c3 copied as numbers, certify optimism
  (C13 full+quotient EXIT:124). A probe that merges
  into the export run burns the whole slot on the
  first hang and returns no data.
- Rule: outlier fields get a staged probe with
  timebox, heartbeat, checkpoint, and pre-registered
  routing before the export slot is booked; closed-form
  invariants (disc/signature/targets) are asserted
  against probe output, never substituted for it;
  symbolic dims stay symbolic in every sheet until the
  probe prints the number.
