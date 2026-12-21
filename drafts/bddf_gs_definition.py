#!/usr/bin/env python3
"""Pin: does G_S contain S?  YES -- S-prime ideals split in putative L.

DELTA ONLY.  No git/Lean/heavy CAS.  delta_paid=0: this pins a
definition/inclusion only; it certifies no prime reduction, proves no
delta_class <= B, and the GRH label stays whole.

THE AMBIGUITY BEING PINNED.  BDDF scripts write the certified-split
condition as [p] in G_S + 2Cl_S(K) (bddf_all_exact.py,
bddf_prime_witness.py) and bddf_plateau_actual_t9.py flagged its
include-S-odd mode "legitimate only if G_S contains the S prime ideals
by construction -- that inclusion is load-bearing (gain ~3.98)".
G_S was never defined in-tree.  Pin it as follows, which is the only
reading under which the condition is correct:

  Cl_S(K) := Cl(K) / < [q] : q prime ideal above S_fin >
             (S-class group; design_delta_class_fix.md sec.0:
              "ideal classes modulo classes of primes above S").
  G_S     := image in Cl_S(K) of the known/computed subgroup
             H_known (bddf_exact.py's H_known).  G_S may be taken = 0
             for the S-inclusion question; nothing below uses it.

PROOF THAT S-PRIMES SPLIT IN L (so their weight may be counted in W).
  1. delta_class is by definition the defect in Cl_S(K)[2]
     (design sec.0), NOT in Cl(K)[2].  Hence delta_class > B yields
     (modulo the separate H_known/computed-contribution accounting,
     e.g. t9 computed clgp=[2]) an elementary abelian 2-quotient
        Cl_S(K) / (G_S + 2Cl_S(K))  ->>  (Z/2)^{B+1},
     i.e. a quotient of Cl(K) factoring through Cl_S(K).
  2. By class field theory that quotient cuts out an abelian
     extension L/K, unramified at every finite prime (quotient of
     Cl(K)), of degree d = 2^{B+1}; r1 = 1 gives narrow = ordinary
     (alpha, -alpha: one is positive at the sole real place), so the
     real place splits and r1(L) = d, as the ceiling assumes.
  3. A prime ideal p splits completely in L iff its Frobenius
     (= Artin image of [p]) is trivial in the quotient, iff
     [p] in G_S + 2Cl_S(K) inside Cl_S(K).
  4. For q above S_fin: [q] = 0 in Cl_S(K) BY DEFINITION of Cl_S.
     Hence [q] in 2Cl_S(K) subseteq G_S + 2Cl_S(K) for EVERY G_S,
     in particular G_S = 0.  So every S-prime ideal splits
     completely in L, unconditionally on any witness/reduction.
     (Equivalent Cl(K) reading: if G_S instead denotes
     <[q] : q|S> <= Cl(K), then S is in G_S by definition and the
     same conclusion holds.  Both readings agree; the Cl_S reading
     above is the one to quote.)
  5. Therefore in W = sum_{split p} sum_{m>=1}
     4 log Q/(Q^m+1) f(m log Q), Q = Np, ALL prime ideals above
     S_fin may be included with no alpha witness owed.  Excluding
     them (bddf_t9_production.py, bddf_plateau_actual_t9.py default
     mode) is skip-safe but lossy; including them is not an extra
     assumption.

CAVEATS / WHERE THIS CAN STILL GO WRONG.
  a. If L were instead cut out from Cl(K) (bounding dim Cl(K)[2]),
     S-splitting would NOT be automatic.  That is not our delta:
     any BDDF artefact must state L is the Cl_S quotient.  This is
     the load-bearing sentence, not "G_S contains S".
  b. Enumeration must be ALL prime ideals above each p in S_fin,
     norms Q = p^{f}, each counted once -- not only degree-1 roots.
     factormod gives them only when p does not divide the index
     [O_K : Z[z]] (Dedekind); p = 2 is totally ramified (one ideal,
     norm 2; design sec.0), added by hand.  Omitting some S-ideals
     is skip-safe (all W terms >= 0 for f >= 0); miscounting norms
     or multiplicities is not.
  c. Large S primes contribute 0 once log p >= supp f (Q >= p);
     below that their terms are positive and may be omitted only as
     a labelled lower bound.
  d. This does not touch the separate gates: existence/dimension of
     the (Z/2)^{B+1} quotient beyond H_known (computed-contribution
     accounting), certified reduction of non-S primes, Poitou in
     Lean.  delta_paid=0.

NUMERICS BELOW.  Lower bound on the free S weight at the plateau
density optima (t9: A=6.125, B_taper=13.375; t12: A=10, B_taper=
21.125; bddf_plateau.py), counting only S-ideals above p <= 5000
(p=2 by hand; odd p via factormod, p not | index asserted, degree
checksum sum f*e = n asserted).  S primes > 5000 omitted, so the
quoted gain is a lower bound at those (A,B_taper).

Friction: G_S was used in five BDDF scripts and defined in none, and
the include-S gain (~3.98 at t9, before p=2) is larger than the
margins being priced -- an undefined symbol carrying the margin.
Rule: every BDDF artefact states "L = Cl_S quotient, S classes
vanish in Cl_S, S weight included/excluded = X" in its header;
never bare G_S.
"""
import json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402

CASES = {  # t: (export, A, B_taper) plateau density optima
    9: ("t9_selmer_fast_v3.json", 6.125, 13.375),
    12: ("t12_selmer_fast_v3.json", 10.000, 21.125),
}
P_CUT = 5000  # S primes above this omitted -> gain is a lower bound


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_gs_definition fail=no_gp delta_paid=0")


def s_ideals(t, export):
    """[(p, f)] prime ideals above S_fin primes p <= P_CUT.
    p=2: totally ramified, one ideal f=1.  Odd p: factormod factors,
    valid since p not | index (asserted); checksum sum f*e = n."""
    n, index, s_fin = export["degree"], export["index"], export["descentPrimes"]
    assert n == 2 * t - 1 and s_fin[0] == 2
    odd = [p for p in s_fin if 2 < p <= P_CUT]
    for p in odd:
        assert index % p != 0, (t, p, index)  # Dedekind applies
    prog = ("main()={my(g=x^%d+4*sum(i=0,%d,x^i));" % (n, n - 1)
            + "".join(
                "my(f=factormod(g,%d));"
                "for(i=1,#f[,1],print(%d,\",\",poldegree(f[i,1]),\",\",f[i,2]));"
                % (p, p) for p in odd)
            + "};\nmain();\nquit;\n")
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=300)
    assert out.returncode == 0, out.stderr[:500]
    ideals, tot = [(2, 1)], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        assert p in odd
        tot[p] = tot.get(p, 0) + fdeg * exp
        ideals.append((p, fdeg))
    assert set(tot) == set(odd) and all(v == n for v in tot.values()), tot
    omitted = [p for p in s_fin if p > P_CUT]
    return ideals, omitted


def weight(ideals, A, Bt):
    """sum_{ideals} sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ), Q=p^f."""
    supp, tot = A + 2 * Bt, 0.0
    for p, fdeg in ideals:
        Q, lQ = p ** fdeg, fdeg * math.log(p)
        m = 1
        while m * lQ < supp:
            tot += 4.0 * lQ / (Q ** m + 1) * f_plateau(m * lQ, A, Bt)
            m += 1
    return tot


def toy_check():
    """Finite model of step 4: Cl=(Z/2)^2, S class s=(1,0),
    Cl_S = Cl/<s>; s maps to 0, and 0 in G+2Cl_S for G=0."""
    cl = [(a, b) for a in (0, 1) for b in (0, 1)]
    s = (1, 0)
    coset = {x: (x[1],) for x in cl}          # quotient by <s>
    assert coset[s] == coset[(0, 0)] == (0,)  # [q]=0 in Cl_S
    assert (0,) in {(0,)}                     # in G_S+2Cl_S, G_S=0
    # mutation: without quotienting by S, s is nonzero -- the Cl(K)
    # reading (caveat a) really would not give S-splitting for free.
    assert s != (0, 0)


def main():
    toy_check()
    gains = {}
    for t, (fname, A, Bt) in sorted(CASES.items()):
        export = json.loads((ROOT / "drafts" / fname).read_text())
        assert export["t"] == t
        ideals, omitted = s_ideals(t, export)
        w = weight(ideals, A, Bt)
        w_no2 = weight([i for i in ideals if i[0] != 2], A, Bt)
        gains[t] = w
        print(f"t={t} S_fin={export['descentPrimes']} A={A} B_taper={Bt} "
              f"S_ideals_counted={len(ideals)} omitted_p_gt_{P_CUT}={omitted} "
              f"S_gain_lb={w:.4f} S_gain_lb_no_p2={w_no2:.4f} "
              f"p2_gain={w - w_no2:.4f}")
        assert w > w_no2 > 0
    print(f"RESULT bddf_gs_definition gs_contains_S=1 "
          f"s_classes_vanish_in_ClS=1 L_is_ClS_quotient_required=1 "
          f"t9_S_gain_lb={gains[9]:.4f} t12_S_gain_lb={gains[12]:.4f} "
          f"witness_owed_for_S=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
