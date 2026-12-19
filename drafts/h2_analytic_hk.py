"""Analytic route evaluation C13/C19: h_K*R_K/R(U) < 2 ?

No Lean.  Run:
  python3 drafts/h2_analytic_hk.py > drafts/h2_analytic_hk.out
System python3 provides numpy/scipy; PARI parts (nfinit, candidate-unit
regulator R(U), splitting types via factormod, lfun probe) are run in a
subprocess with ~/workspace/tools/pari-venv/bin/python (cypari2, PARI 2.17.2)
and exchanged as JSON.  Candidate units are proposals from bnfinit saved in
~/workspace/tools/pari/c13_certify2_units.txt / c19_saturation_units.txt;
here they are re-verified (integral, norm +-1) and R(U) is recomputed from
embeddings at 80-digit PARI precision.  Everything labelled "estimate" is
numerical/heuristic, not a rigorous bound.
"""
import json, math, os, subprocess, sys, time
import numpy as np
from scipy.special import digamma, gammaln

T0 = time.time()
PARI_PY = os.path.expanduser("~/workspace/tools/pari-venv/bin/python")
XMAX = 50000

PARI_HELPER = r'''
import json, math, re, sys
from cypari2 import Pari
out = {}
for deg, var, unitsfile in [(25,'z','/home/hatch/workspace/tools/pari/c13_certify2_units.txt'),
                            (37,'x','/home/hatch/workspace/tools/pari/c19_saturation_units.txt')]:
    p = Pari(); p.allocatemem(500_000_000); p.set_real_precision(80)
    p(f"g={var}^{deg}+4*sum(i=0,{deg-1},{var}^i)")
    p("nf=nfinit(g)")
    disc = int(str(p("nf.disc"))); poldisc = int(str(p("poldisc(g)")))
    units = []
    for line in open(unitsfile):
        if line.startswith('fu'):
            units.append(line.split('lift=')[1].strip())
    p("units=[" + ",".join(f"({u})" for u in units) + "]")
    norms = [str(p(f"norm(Mod(units[{j}],g))")) for j in range(1, len(units)+1)]
    denoms = [str(p(f"denominator(nfalgtobasis(nf,units[{j}]))")) for j in range(1, len(units)+1)]
    p("roots=polroots(g)")
    idx = []
    for i in range(1, deg+1):
        if float(str(p(f"imag(roots[{i}])"))) >= -1e-30:
            idx.append(i)
    rows = []
    for i in idx:
        im = float(str(p(f"imag(roots[{i}])"))); w = 1 if abs(im) < 1e-20 else 2
        rows.append([float(str(p(f"{w}*log(abs(subst(units[{j}],{var},roots[{i}])))")))
                     for j in range(1, len(units)+1)])
    def det(M):
        n = len(M); A = [r[:] for r in M]; d = 1.0
        for i in range(n):
            piv = max(range(i, n), key=lambda r: abs(A[r][i]))
            if piv != i: A[i], A[piv] = A[piv], A[i]; d *= -1
            d *= A[i][i]
            for r in range(i+1, n):
                f = A[r][i]/A[i][i]
                for c in range(i, n): A[r][c] -= f*A[i][c]
        return d
    dets = [abs(det([rows[i] for i in range(len(rows)) if i != k])) for k in range(len(rows))]
    # splitting types, primes <= 50000, one GP loop
    v = p("{my(v=vector(50000)); forprime(pr=2,50000, my(f=factormod(g,pr));"
          " v[pr]=vector(matsize(f)[1],i,[poldegree(f[i,1]),f[i,2]])); v}")
    sieve = [True]*50001; primes = []
    for i in range(2, 50001):
        if sieve[i]:
            primes.append(i)
            if i*i <= 50000:
                for j in range(i*i, 50001, i): sieve[j] = False
    split = {}
    for pr in primes:
        if poldisc % pr == 0:   # ramified or index prime: prime-ideal residue degrees
            cnt = int(str(p(f"#idealprimedec(nf,{pr})")))
            degs = [int(str(p(f"idealprimedec(nf,{pr})[{i}].f"))) for i in range(1, cnt+1)]
        else:
            pairs = re.findall(r"\[(\d+), (\d+)\]", str(v[pr-1]))
            degs = []
            for dd, e in pairs: degs += [int(dd)]*int(e)
            assert sum(degs) == deg, (pr, degs)
        split[str(pr)] = degs
    # lfun probe (expected overflow: conductor = |disc|)
    lfun_msg = ""
    try:
        p("L=lfuncreate(nf)")
        lfun_msg = "lfuncreate ok, params conductor digits=" + str(len(str(abs(disc))))
        r = p("lfunzeros(L,1)")
        lfun_msg += f"; lfunzeros(L,1)={r}"
    except Exception as e:
        lfun_msg += f"; lfunzeros(L,1) raised: {e}"
    out[str(deg)] = dict(disc=str(disc), disc_factor=str(p("factor(nf.disc)")),
                         norms=norms, denoms=denoms, dets=dets, split=split,
                         lfun=lfun_msg)
print(json.dumps(out))
'''

def main():
    print("h2_analytic_hk: analytic h_K*R_K/R(U)<2 route, C13/C19")
    print(f"run {time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}  XMAX={XMAX}")
    t = time.time()
    raw = subprocess.run([PARI_PY, "-c", PARI_HELPER], capture_output=True,
                         text=True, timeout=600)
    if raw.returncode != 0:
        print("PARI helper FAILED", raw.returncode); print(raw.stderr[-3000:]); sys.exit(1)
    data = json.loads(raw.stdout.strip().splitlines()[-1])
    print(f"PARI helper (nfinit+regulator+splitting+lfun probe) {time.time()-t:.1f}s")

    for deg, r2, Rbnf, label in [(25, 12, 1.98375337271716e13, "C13"),
                                 (37, 18, 7.529646432418545e26, "C19")]:
        d = data[str(deg)]; disc = int(d["disc"]); logdisc = math.log(abs(disc))
        split = {int(k): v for k, v in d["split"].items()}
        RU = d["dets"][0]
        respred = (2*math.pi)**r2 * RU / math.sqrt(abs(disc))
        print(f"\n===== {label}: deg n={deg}, signature (1,{r2}), unit rank {r2} =====")
        print(f"disc factor {d['disc_factor']}")
        print(f"log|disc|={logdisc:.4f}  rootdisc={math.exp(logdisc/deg):.3f}  "
              f"Minkowski={(4/math.pi)**r2*math.factorial(deg)/deg**deg*math.sqrt(abs(disc)):.3g}  "
              f"Bach 12log^2={12*logdisc**2:.3g}")
        print(f"candidate units: norms={d['norms']}")
        print(f"candidate units: integral-basis denominators={sorted(set(d['denoms']))}")
        print(f"R(U) (delete real place)={RU:.8e}  det spread over deleted place: "
              f"min/max ratio={min(d['dets'])/max(d['dets']):.10f}")
        print(f"R(U)/R_bnfinit(GRH)={RU/Rbnf:.10f}   [R_K/R(U)=1/I, I=[O^x:U] odd by 2-saturation, I unknown]")
        print(f"Res_pred=(2pi)^{r2} R(U)/sqrt|disc|={respred:.6f}  target Res<2*Res_pred={2*respred:.6f}")
        print(f"  i.e. Q:=h_K*R_K/R(U)=h_K/I=Res/Res_pred < 2 ; expected Q=1 if h_K=I=1")
        print(f"lfun probe: {d['lfun']}")
        print(f"  sqrt|disc|={math.sqrt(abs(disc)):.3g} (AFE coefficient scale before archimedean cancellation)")

        # ---- splitting / Euler ----
        primes = sorted(split)
        ap = np.array([sum(1 for f in split[p] if f == 1) for p in primes], dtype=float)
        print(f"\nsplitting p<={XMAX}: {len(primes)} primes, mean a_p={ap.mean():.4f} "
              f"var={ap.var():.3f} max={int(ap.max())}  (S_n/Poisson(1) heuristic: mean=var=1)")
        dist = {int(k): int((ap == k).sum()) for k in sorted(set(ap.astype(int)))}
        print(f"  a_p distribution {dist}")
        print(f"  a_p for p<=50: {[(p, int(sum(1 for f in split[p] if f==1))) for p in primes if p<=50]}")
        sigmas = [1.01, 1.02, 1.05, 1.1, 1.2, 1.3, 1.5]
        logL = {s: 0.0 for s in sigmas}; logL1 = 0.0; mert = 0.0
        print("  Euler partials L_X(s)=prod_{p<=X}[(1-p^-s)prod_i(1-p^{-f_i s})^-1], L=zeta_K/zeta:")
        for pr in primes:
            degs = split[pr]
            for s in sigmas:
                logL[s] += -sum(math.log1p(-pr**(-f*s)) for f in degs) + math.log1p(-pr**(-s))
            logL1 += -sum(math.log1p(-pr**(-f)) for f in degs) + math.log1p(-1/pr)
            mert += sum(pr**(-f) for f in degs) - 1/pr
            if pr in (97, 997, 4999, 19997, 49999):
                print(f"   X={pr}: L_X(1)={math.exp(logL1):.4f} MertensDiff={mert:.4f} " +
                      " ".join(f"L_X({s})={math.exp(logL[s]):.4f}" for s in sigmas))
        print(f"  L_X(1)/Res_pred={math.exp(logL1)/respred:.4f} at X={XMAX} (heuristic only: tail is the problem)")

        # ---- sigma / Z table ----
        print("\nsigma table: logL(1)=logL(sigma)+arch(sigma)-Z(sigma),")
        print(" arch=0.5(sigma-1)logdisc+r2*log(Gamma_C(sigma)/Gamma_C(1)),")
        print(" Z=sum_{zero pairs t>0} log[(t^2+(sigma-1/2)^2)/(t^2+1/4)] (critical-line form;")
        print(" off-line/Siegel pairs have the quartet analogue and contribute >=0 to Lambda growth).")
        print(" Z_req = arch-log(2Res_pred/L_X(sigma)) must be proved <= Z; Z_act implied by Res_pred,L_X.")
        for s in sigmas:
            delta = s-1; Lx = math.exp(logL[s])
            arch = 0.5*delta*logdisc + r2*(-delta*math.log(2*math.pi) + gammaln(s))
            Zreq = arch - math.log(2*respred/Lx); Zact = arch - math.log(respred/Lx)
            print(f"  sigma={s}: L_X={Lx:.4f} arch={arch:.3f} exp(arch)={math.exp(arch):.3g} "
                  f"Z_req={Zreq:.3f} Z_act~{Zact:.3f} frac_req={Zreq/Zact:.3f}")
        print(" crude Euler tail log|L(sigma)/L_X(sigma)| order estimates (a_p<=n, no cancellation):")
        for X in (50000, 10**6, 10**8):
            row = []
            for s in (1.02, 1.05, 1.1, 1.2, 1.3, 1.5):
                pnt = deg * X**(1-s)/((s-1)*math.log(X))  # PNT-shaped sum_{p>X}p^-s times n
                row.append(f"s{s}:{pnt:.3g}")
            print(f"   X={X:g} PNT-shaped n*sum_{{p>X}}p^-s: " + " ".join(row) +
                  "   [need <<0.69; actual tail ~0.001-0.01 by L_X(1) stability]")

        # ---- zero density / AFE ----
        def A_L(t): return logdisc + r2*(-2*math.log(2*math.pi) + 2*np.real(digamma(0.5+1j*t)))
        def A_K(t): return A_L(t) + (-math.log(math.pi) + np.real(digamma(0.25+0.5j*t)))
        ts = np.linspace(0, 60, 12001); AK = A_K(ts); AL = A_L(ts)
        print("\nzero density (main term): density_K(t)=A_K(t)/(2pi), A_L(t)=logdisc+r2[-2log2pi+2Re psi(1/2+it)]")
        for T in (0, 0.5, 1, 2, 5, 10, 20):
            m = ts <= T
            Nest = np.trapz(AK[m]/(2*math.pi), ts[m]) if T > 0 else 0.0
            print(f"  T={T}: A_K={A_K(T):.1f} A_L={A_L(T):.1f} density={A_K(T)/(2*math.pi):.2f}/unit "
                  f"N_est(0<t<{T})={Nest:.1f} AFE_len~exp(A_L(T)/2)={math.exp(A_L(T)/2):.3g}")
        for sigma in (1.05, 1.1, 1.2):
            h = np.log((ts**2+(sigma-0.5)**2)/(ts**2+0.25))
            dens = AL/(2*math.pi)
            tails = {T: float(np.trapz(dens[ts >= T]*h[ts >= T], ts[ts >= T])) for T in (0.5, 1, 2, 5, 10, 20)}
            print(f"  Z(sigma={sigma}) density-integral={np.trapz(dens*h, ts):.3f} tails " +
                  " ".join(f"T{T}:{v:.3f}" for T, v in tails.items()) +
                  "  [certifying zeros to T where tail<0.2 needs T~10-20]")

        # ---- prime terms for explicit formula ----
        px, pc = [], []
        for pr, degs in split.items():
            for f in degs: px.append(f*math.log(pr)); pc.append(1.0)
            px.append(math.log(pr)); pc.append(-1.0)
        px = np.array(px); pc = np.array(pc)

        # Fejer/Odlyzko: F=(1-|x|/alpha)_+, h=alpha*sinc^2(alpha t/2) >=0
        print("\nFejer test function (Odlyzko shape): sum_rho h(gamma)=arch_int-2*prime_diff,")
        print(" logdisc lower bound RHS=logdisc-(arch_int-2prime_diff), margin=sum_h:")
        tsf = np.linspace(0, 60, 12001); ALf = A_L(tsf)
        for alpha in (2, 4, 6, 8, 10.8):
            h = alpha*(np.sinc(alpha*tsf/(2*math.pi)))**2
            arch_int = np.trapz(h*ALf, tsf)/math.pi
            m = px < alpha
            prime = np.sum(pc[m]*px[m]*np.exp(-px[m]/2)*(1-px[m]/alpha))
            margin = arch_int - 2*prime
            print(f"  alpha={alpha}: arch_int={arch_int:.3f} prime_diff={prime:.3f} margin={margin:.3f} "
                  f"logdisc>={logdisc-margin:.3f} rootdisc>={math.exp((logdisc-margin)/deg):.2f} "
                  f"(actual {math.exp(logdisc/deg):.2f})")

        # Bandlimited g_sigma minorant attempt, quartic smoothing
        print("\nbandlimited g_sigma test function: F(x)=g_sigma(x)(1-(x/alpha)^2)^2, |x|<alpha,")
        print(" g_sigma(x)=(e^{-|x|/2}-e^{-(1/2+delta)|x|})/|x| (Fourier transform h_sigma), delta=sigma-1.")
        print(" RHS=arch_int-2prime_diff = sum_rho h_F(gamma) by Weil explicit formula for L=zeta_K/zeta")
        print(" (assuming formula; off-line zeros enter with complex gamma).  diff=RHS-2Z_act>0 is")
        print(" the excess that a rigorous minorant/zero-density argument must bound; budget log2=0.693")
        print(" in Z (i.e. 1.386 in RHS) minus Euler-tail and other errors.")
        for delta in (0.02, 0.05, 0.1, 0.2):
            sigma = 1+delta; Lx = math.exp(logL[sigma]) if sigma in logL else None
            if Lx is None:
                Lx = math.exp(sum(-sum(math.log1p(-pr**(-f*sigma)) for f in split[pr])
                                  + math.log1p(-pr**(-sigma)) for pr in primes))
            arch = 0.5*delta*logdisc + r2*(-delta*math.log(2*math.pi) + gammaln(sigma))
            Zact = arch - math.log(respred/Lx)
            for alpha in (8.0, 10.8):
                xs = np.linspace(0, alpha, 2001); dx = xs[1]-xs[0]
                g = np.where(xs < 1e-9, delta,
                             (np.exp(-xs/2)-np.exp(-(0.5+delta)*xs))/np.maximum(xs, 1e-12))
                F = g*(1-(xs/alpha)**2)**2
                tsh = np.linspace(0, 60, 6001)
                h = 2*(np.cos(np.outer(tsh, xs)) @ F)*dx
                arch_int = np.trapz(h*A_L(tsh), tsh)/math.pi
                m = px < alpha
                gx = (np.exp(-px[m]/2)-np.exp(-(0.5+delta)*px[m]))/px[m]
                prime = np.sum(pc[m]*px[m]*np.exp(-px[m]/2)*gx*(1-(px[m]/alpha)**2)**2)
                rhs = arch_int - 2*prime
                hsig = np.log((tsh**2+(sigma-0.5)**2)/(tsh**2+0.25))
                dens = A_L(tsh)/(2*math.pi)
                excess = np.trapz(dens*np.maximum(h-hsig, 0), tsh)
                deficit = np.trapz(dens*np.maximum(hsig-h, 0), tsh)
                print(f"  delta={delta} alpha={alpha}: h_F(0)={h[0]:.4f} h_sigma(0)={hsig[0]:.4f} "
                      f"RHS={rhs:.4f} 2Z_act={2*Zact:.4f} diff={rhs-2*Zact:.4f} "
                      f"excess_int={excess:.3f} deficit_int={deficit:.3f}")
    print(f"\ntotal {time.time()-T0:.1f}s")

if __name__ == "__main__":
    main()
