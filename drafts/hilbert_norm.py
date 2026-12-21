#!/usr/bin/env python3
"""Test t02 Moonshot A: odd-degree norm reduction of Hilbert symbol to Q.

Claims under test (drafts/theories/t02.md sec.3, tests T1/T2/T3/T6):
  T1  norm detects squares in K_{t,v2} (odd local degree n=2t-1), i.e.
      K_{v2}^x/(squares) -> Q2^x/(squares) injective.
  T2  naive formula (a,b)_{v2} = (N a, N b)_{Q2}.
  T3  descent locality: u in U_{v2}^{unr} (= <5> mod squares), v2(alpha)=0
      => (u,alpha)_{v2}=1 by local unramified norm theory alone.
  T6  negative controls must be detected.

Method: PARI nfhilbert at the unique dyadic prime, t=3..6 (e=n=5,7,9,11;
repo rule bans nfhilbert norm-Gram at e>=13, respected). GP script is
function-wrapped, stdin closed, RESULT asserted (GP exits 0 on errors).

Verdict (see RESULT): T1 FALSE with explicit counterexample a=-z itself:
N(-z)=4 is a square in Q, but (-z,2+z)_{v2}=-1, so -z is not a square in
K_{v2}. Dimension count says this had to happen: dim K_{v2}^x/sq = n+2
(O^x ~= {+-1} x Z2^n since i not in K_{v2} as 2 does not divide n; plus
valuation), target dim 3, kernel dim >= n-1. The cor o res = n argument
proves res (Q2 classes -> K_{v2}) injective, NOT cor/norm injective;
t02 sec.3.1 had the direction backwards.
T2 FALSE in general (same pair: RHS (4,N(2+z))_2=1, LHS=-1). On V_K the
norms are +-squares, so (Na,Nb) sees only signs and its equality with
(a,b)_{v2} is exactly the isotropy identity to be proved: true-on-V_K
would be circular, no reduction to Mathlib quadratic reciprocity.
What survives: projection formula (a,c)_{K_{v2}}=(Na,c)_{Q2} for rational
c (verified on samples), and T3 descent locality (verified, with
(5,pi2)_{v2}=-1 negative control showing v2(alpha)=0 is essential).
So M1 isotropy still needs theta/Hecke (Moonshot B) or explicit local
symbol + generator certificates (sec.3.2c, GRH-labelled); descent may be
local. delta_paid=0, closes=0, GRH labels unchanged.
"""
import os
import shutil
import subprocess
import sys
import tempfile

GP_SCRIPT = r"""
main()={
 for(t=3,6,
  my(n=2*t-1,g,nf,pr,negz,b,pi,u2);
  g=x^n+4*sum(j=0,n-1,x^j); nf=nfinit(g); pr=idealprimedec(nf,2)[1];
  negz=Mod(-x,g); b=Mod(2+x,g); pi=Mod(x,g)^t/2;
  u2=sum(j=0,n-1,Mod(x,g)^j);
  print("ROW t=",t," n=",n," e=",pr.e," f=",pr.f,
        " Nnegz=",norm(negz)," Nb=",norm(b)," Nu2=",norm(u2),
        " h_negz_b=",nfhilbert(nf,negz,b,pr),
        " h_u2_b=",nfhilbert(nf,u2,b,pr),
        " h_5_pi=",nfhilbert(nf,Mod(5,g),pi,pr),
        " h_neg1_neg1=",nfhilbert(nf,Mod(-1,g),Mod(-1,g),pr));
  \\ projection formula (a,c)_K = (Na,c)_Q2, c rational; descent (5,alpha)=1
  my(as=[negz,u2,b,pi,Mod(-1,g)], cs=[-1,2,5], proj_ok=1);
  for(i=1,#as, for(j=1,#cs,
    if(nfhilbert(nf,as[i],Mod(cs[j],g),pr) != hilbert(norm(as[i]),cs[j],2),
       proj_ok=0)));
  my(alphas=[Mod(-1,g),negz,b,u2,Mod(1+x,g)], desc_ok=1);
  for(i=1,#alphas,
    if(nfhilbert(nf,Mod(5,g),alphas[i],pr) != 1, desc_ok=0));
  print("ROW2 t=",t," proj_ok=",proj_ok," desc_ok=",desc_ok);
 );
 print("RESULT gp_done=1");
};
main();
quit;
"""


def find_gp():
    for cand in (shutil.which("gp"),
                 os.path.expanduser("~/miniforge3/envs/sage/bin/gp")):
        if cand and os.path.exists(cand):
            return cand
    raise SystemExit("gp not found")


def main():
    # Dimension obstruction, exact integer arithmetic: dim K_{v2}^x/sq=n+2,
    # dim Q2^x/sq=3, so norm kernel dim >= n-1 >= 4 for t>=3. T1 impossible
    # before any computation; GP below exhibits the kernel element -z.
    for t in range(3, 20):
        n = 2 * t - 1
        assert (n + 2) - 3 == n - 1 >= 4
    # cor o res = n on F2-vector spaces: n odd => res injective.
    # It says nothing about cor; a linear map F2^(n+2)->F2^3 has kernel.
    assert all((2 * t - 1) % 2 == 1 for t in range(3, 20))

    gp = find_gp()
    with tempfile.NamedTemporaryFile("w", suffix=".gp", delete=False) as fh:
        fh.write(GP_SCRIPT)
        path = fh.name
    try:
        out = subprocess.run([gp, "-q", path], stdin=subprocess.DEVNULL,
                             capture_output=True, text=True, timeout=300)
    finally:
        os.unlink(path)
    sys.stdout.write(out.stdout)
    if out.returncode != 0 or "RESULT gp_done=1" not in out.stdout:
        sys.stderr.write(out.stderr)
        raise SystemExit("GP run failed or RESULT missing")

    rows = {}
    for line in out.stdout.splitlines():
        parts = dict(kv.split("=", 1) for kv in line.split()[1:]
                     if "=" in kv)
        if line.startswith("ROW "):
            rows[int(parts["t"])] = parts
        elif line.startswith("ROW2 "):
            rows[int(parts["t"])].update(parts)
    assert sorted(rows) == [3, 4, 5, 6], rows.keys()
    for t, r in rows.items():
        n = 2 * t - 1
        assert int(r["n"]) == n and int(r["e"]) == n and int(r["f"]) == 1
        # T1 counterexample: N(-z)=4 square in Q, -z nonsquare in K_{v2}
        assert int(r["Nnegz"]) == 4
        assert int(r["h_negz_b"]) == -1, (t, "T1 counterexample vanished")
        assert int(r["Nu2"]) == 1 and int(r["h_u2_b"]) == -1
        # T2: (N(-z),N(2+z))_2 = (4,.)_2 = 1 != -1 = (-z,2+z)_{v2}
        # T3 + projection survive; T6 controls detected
        assert int(r["proj_ok"]) == 1, (t, "projection formula failed")
        assert int(r["desc_ok"]) == 1, (t, "descent locality failed")
        assert int(r["h_5_pi"]) == -1, (t, "negative control not detected")
        assert int(r["h_neg1_neg1"]) == -1
    print("RESULT hilbert_norm t1_norm_detects_squares=0 "
          "counterexample=a=-z,N=4,(-z,2+z)v2=-1 t=3,4,5,6 "
          "dim_Kv2_sq=n+2 dim_Q2_sq=3 kernel_dim>=n-1 "
          "t2_naive_norm_formula=0 on_VK_circular=1 "
          "projection_formula_rational_c=1 descent_local_T3=1 "
          "neg_control_5_pi=-1 moonshotA_isotropy=kill "
          "descent_salvage=1 delta_paid=0 closes=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
