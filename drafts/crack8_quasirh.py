#!/usr/bin/env python3
"""Crack8 moonshot: quasi-RH zero-free region Re(s)>theta, theta=31/32,
priced at t17/t18/C19 (delta_class only).  delta_paid=0, closes=0.

EXTERNAL CLAIM, UNVERIFIED LEAD (drafts/theories2/t22.md,
drafts/batchP_P10_quasi_rh.md): AxiomMath/DedekindZetaZeroFree allegedly
proves zeta_K(s)!=0 for Re(s)>31/32 for every K, standard axioms only.
No statement file is in-tree; nothing here audits or imports it.  This
script only prices: IF zeros of zeta_L (L/K putative unramified
elementary 2-extension, d=2^(B+1)) satisfy Re(rho)<=theta, what
explicit-formula margin / B0* results, as a function of theta?
Consumption would still owe: statement audit (domain incl. L, degree
d*n up to 1024*37), general-b Poitou/explicit-formula bridge in Lean,
alpha/pairing witnesses at rho>=rho_needed, cond2, Coleman.  LTS:
closure lead ~1.3M lines, LTS-incompatible regardless.  ERH import
(genuine in-repo possibility, margins +63/+26/+81 at B0=2000) is the
theta=1/2 endpoint calibration below, not re-litigated.

MATH (theta-general BDDF, derived from banked endpoints).
Raw Weil/Poitou (drafts/bddf_hughes_constants.py), F=f/cosh(bx),
b=theta-1/2, f=f_cos(T) autocorrelation (drafts/bddf_fcos_thresholds.py),
divided by d, r1=1:
  prime weight/ideal: sum_m 4 logQ/(Q^(m*theta)+Q^(m*(1-theta)))
                      * f(m logQ)      [theta=1: 4logQ/(Q^m+1) banked;
                                         theta=1/2: 2logQ/Q^(m/2) banked
                                         GRH gate, drafts/grh_gate_t17_19.py]
  ceiling(theta,T) = log|D_K| - n(gamma+log(8pi)) - pi/2
    + int_0^inf (1-f/cosh(bx)) [n/(2sinh(x/2)) + 1/(2cosh(x/2))] dx
    + (4/d) int_0^T f(x) cosh(x/2)/cosh(bx) dx        [pole/d]
  margin = W_all(B0,theta,T) - ceiling, maximised over T grid.
Positivity of the zero sum for |Re(rho)-1/2|<=b under F=f/cosh(bx) is
the general-b analogue of BDDF eqs.(18)-(19) (b=1/2) / GRH (b=0);
it is ASSUMED here as the bridge owed, not proved.  W_all counts every
non-S ideal as certified split (certified=0): margin>0 is necessary,
not sufficient; rho_needed=ceiling/W_all is the fraction of weight
that alpha witnesses must certify split.

ACTUAL SUMS vs PROXY (never conflated).
Actual: GP factormod ideals, odd p<=CAP=50000, all residue degrees,
degree checksum asserted by banked gp_sweep; S ideals free (Cl_S
quotient) via banked gp_ideals factormod (index a 2-power, Dedekind at odd p) + p=2 norm 2, larger S omitted
(labelled lower bound).  Banked anchors: plateau incl-S deficits at
B0=1e6 -18.35/-28.62/-26.35 (drafts/theories/t07.md, plateau f, so
calibration is approximate); f_cos margin>=+2 crossings extrapolated
from cap=200000 actual: t17=1.11e8, t18=3.23e9, C19=7.56e8
(drafts/bddf_fcos_thresholds.py header; brief's 3.06e9/8.32e8 differ,
presumably margin-0/other-f -- calibration uses the f_cos numbers,
same f and target as here); GRH margins +63/+26/+81 at B0=2000.
Proxy (labelled, beyond CAP only): increment
  dW = scale * int_{log CAP}^{log B0} 4 f_T(x) e^{(1-theta)x} dx
(Mertens r_p=1 average; theta=1 reduces to banked f_cos extrapolation
increment 4 int f dx).  Density was 6-300x optimistic in B0 at t9/t12
unanchored; here the actual deficit at CAP is carried in W(CAP), and
scale in {0.7,1.0,1.3} sensitivity is reported.  Candidate counts
beyond CAP are pi(B0) proxies (r_p=1), labelled cand_proxy.

BACH-TYPE BOUND (heuristic scaling proxy, NOT a theorem): GRH Bach
generation bound 12 log^2|D_K| (t22).  Lagarias-Odlyzko shape
log B(theta) ~ C/(1-theta), constant calibrated at theta=1/2 to Bach:
log B(theta) = log(12 log^2|D_K|) * (1/2)/(1-theta).  At theta=31/32
the factor is 16.  Constants in any real quasi-RH Bach theorem could
be far worse; this only shows generation-bound route vs BDDF
averaging route differ by orders of magnitude.

PRE-REGISTERED KILL CRITERIA (before running):
  K1 (primary): B0*(margin>=+2, theta=31/32) > 1e8 at t18 => KILL.
  K2 (practical): margin(theta=31/32, B0=1e8) < +20 at any of
     t17/t18/C19 => rho_needed>~0.8 at crossing scale and candidate
     count ~pi(1e8)=5.8e6 > 1e6 witnesses => not feasible as a
     witness lane even if K1 passes; verdict at best MARGINAL.
  PASS requires K1+K2 both clear (still conditional on unverified
  claim + bridge + witnesses; delta_paid stays 0).

Usage: python3 drafts/crack8_quasirh.py [--cap 50000]
Light: GP sweep cap 50000 x3 fields + numpy grids, target <60s.
No git/Lean/heavy CAS/downloads.

Friction footer: (1) theta notation collides across drafts: t22 uses
theta=1/32 for strip WIDTH, t25/task theta=31/32 for zero bound
Re<=theta; this script fixes theta=zero bound, b=theta-1/2, and
asserts both endpoints against banked weights/ceilings so a notation
flip cannot silently invert the verdict.  (2) Banked crossing numbers
disagree between brief and f_cos header (3.06e9 vs 3.23e9 at t18);
rule: calibrate only against same-f, same-target numbers and quote
the discrepancy.  (3) margin>=+2 crossing has rho_needed~0.97 by
construction -- quoting B0* alone would launder a witness burden of
~all candidates; rule: every B0* row carries margin at fixed caps,
rho_needed, and candidate proxy.  Smallest fixing rule for future
moonshots: pre-register kill on margin-at-cap + rho, not B0* alone.
"""
import argparse, math, sys, time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, f_cos, gp_ideals, gp_sweep, load  # noqa: E402

T_GRID = np.array([6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 34,
                   38, 42, 46, 50, 55, 60, 70, 80, 100, 125, 160, 200,
                   260, 320], dtype=float)
THETAS = [0.5, 0.75, 0.875, 0.9375, 31 / 32, 0.99, 1.0]
BANKED = {17: dict(deficit_1e6=-18.35, cross_fcos=1.11e8, grh_margin=63.0),
          18: dict(deficit_1e6=-28.62, cross_fcos=3.23e9, grh_margin=26.0),
          19: dict(deficit_1e6=-26.35, cross_fcos=7.56e8, grh_margin=81.0)}
XGRID = np.linspace(0.0, 30.0, 3001)  # proxy increment cumulative grid


def terms(Qs):
    """Flattened (x=m logQ, logQ, m) prime-power terms, coeff>~1e-13."""
    xs, lqs, ms = [], [], []
    for Q in Qs:
        lq = math.log(Q)
        m = 1
        while m * lq < 330 and (m == 1 or 4 * lq / Q ** (m * 0.5) > 1e-13):
            xs.append(m * lq); lqs.append(lq); ms.append(m)
            m += 1
    return np.array(xs), np.array(lqs), np.array(ms, dtype=float)


class Field:
    def __init__(self, t, cap):
        self.t, self.cap = t, cap
        F = load(t)
        self.F, self.n, self.d, self.logD = F, F["n"], F["d"], F["logD"]
        idls = [(p, f) for p, f in gp_sweep(self.n, cap)
                if p not in F["s_fin"] and F["index"] % p != 0]
        self.Qs = sorted(p ** f for p, f in idls if p ** f <= cap)
        self.deg1_cap = sum(1 for p, f in idls if f == 1 and p <= cap)
        odd_s = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        self.s_Qs = [2] + [p ** f for p, f in gp_ideals(self.n, odd_s)]
        self.trm_cap = terms(self.Qs)
        self.trm_2000 = terms([q for q in self.Qs if q <= 2000])
        self.trm_s = terms(self.s_Qs)
        self._cache = {}

    def _w(self, trm, theta):
        xs, lqs, ms = trm
        coeff = 4 * lqs / (np.exp(ms * theta * lqs)
                           + np.exp(ms * (1 - theta) * lqs))
        return coeff @ f_cos(xs[:, None], T_GRID[None, :])  # per T

    def ceiling(self, theta):
        b = theta - 0.5
        xs = np.concatenate([np.linspace(0, 1, 201),
                             np.linspace(1, 80, 2001)[1:]])
        with np.errstate(divide="ignore", invalid="ignore"):
            H = self.n / (2 * np.sinh(xs / 2)) + 1 / (2 * np.cosh(xs / 2))
        H[0] = 0.0
        c0 = self.logD - self.n * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
        Fv = f_cos(xs[:, None], T_GRID[None, :]) / np.cosh(b * xs)[:, None]
        arch = np.trapz((1 - Fv) * H[:, None], xs, axis=0)
        xp = np.linspace(0, 320, 3201)
        pole = 4 / self.d * np.trapz(
            f_cos(xp[:, None], T_GRID[None, :])
            * (np.cosh(xp / 2) / np.cosh(b * xp))[:, None], xp, axis=0)
        return c0 + arch + pole

    def setup(self, theta):
        """Per-T: ceiling, W_actual(cap)+W_S, W_actual(2000)+W_S,
        proxy cumulative increment integral on XGRID."""
        key = round(theta, 10)
        if key not in self._cache:
            w_s = self._w(self.trm_s, theta)
            proxy = np.array([np.concatenate(
                [[0], np.cumsum(0.5 * (g[1:] + g[:-1]) * np.diff(XGRID))])
                for g in (4 * f_cos(XGRID[None, :], T_GRID[:, None])
                          * np.exp((1 - theta) * XGRID)[None, :])])
            self._cache[key] = dict(
                ceil=self.ceiling(theta),
                w_cap=self._w(self.trm_cap, theta) + w_s,
                w_2000=self._w(self.trm_2000, theta) + w_s,
                w_s=w_s, proxy=proxy)
        return self._cache[key]

    def margin(self, theta, B0, scale=1.0, s_incl=True):
        """(best margin, T_opt, rho_needed, W, ceil) at B0.
        B0<=2000: actual.  B0>=cap: actual(cap)+proxy increment.
        Between: actual(cap) is an upper bound on W(B0) -- not used
        for verdicts except B0* bisection lower region, where it can
        only understate B0*; crossings there are reported <=cap."""
        s = self.setup(theta)
        w = s["w_cap"].copy() if B0 > 2000 else s["w_2000"].copy()
        if not s_incl:
            w = w - s["w_s"]
        if B0 > self.cap:
            inc = (np.array([np.interp(math.log(B0), XGRID, row)
                             for row in s["proxy"]])
                   - np.array([np.interp(math.log(self.cap), XGRID, row)
                               for row in s["proxy"]]))
            w = w + scale * inc
        marg = w - s["ceil"]
        i = int(np.argmax(marg))
        return float(marg[i]), float(T_GRID[i]), float(s["ceil"][i] / w[i]), \
            float(w[i]), float(s["ceil"][i])

    def b0_star(self, theta, target=2.0, scale=1.0):
        if self.margin(theta, 2000, scale)[0] >= target:
            return 2000.0
        lo, hi = math.log(self.cap), math.log(1e13)
        if self.margin(theta, math.exp(hi), scale)[0] < target:
            return float("inf")
        for _ in range(60):
            mid = 0.5 * (lo + hi)
            if self.margin(theta, math.exp(mid), scale)[0] < target:
                lo = mid
            else:
                hi = mid
        return math.exp(0.5 * (lo + hi))

    def theta_star(self, B0, target):
        """Max theta (weakest zero-free) with margin(B0)>=target."""
        if self.margin(1.0, B0)[0] >= target:
            return 1.0
        if self.margin(0.5, B0)[0] < target:
            return float("nan")
        lo, hi = 0.5, 1.0  # margin decreasing in theta (checked)
        for _ in range(20):
            mid = 0.5 * (lo + hi)
            if self.margin(mid, B0)[0] >= target:
                lo = mid
            else:
                hi = mid
        return lo


def pi_approx(x):
    return x / math.log(x) if x > 2 else 0.0


def controls(fields):
    # endpoint weight identities (mutation: notation flip theta<->1-theta
    # or b sign would break these)
    for Q, m in [(3, 1), (101, 2), (2000, 1)]:
        lq = math.log(Q)
        w1 = 4 * lq / (Q ** m + 1)
        wt = 4 * lq / (Q ** (m * 1.0) + Q ** (m * 0.0))
        assert abs(w1 - wt) < 1e-12
        wg = 2 * lq / Q ** (m / 2)
        wt = 4 * lq / (Q ** (m * 0.5) + Q ** (m * 0.5))
        assert abs(wg - wt) < 1e-12
    for fld in fields:
        # ceiling endpoints vs banked closed forms at T=16 (grid idx 7)
        i = list(T_GRID).index(16.0)
        c_uncond = (fld.logD - fld.n * (GAMMA + math.log(4 * math.pi)) - 1
                    + 16 * 16 / (math.pi ** 2 * fld.d))  # +hint_exact>0
        c1 = fld.setup(1.0)["ceil"][i]
        assert c_uncond < c1 < c_uncond + 3.0, (fld.t, c1, c_uncond)
        c_grh0 = fld.logD - fld.n * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
        c05 = fld.setup(0.5)["ceil"][i]
        assert c_grh0 < c05 < c_grh0 + 22.0, (fld.t, c05, c_grh0)  # arch~11+pole/d
        # monotonicity in theta at B0=1e8 (proxy) and B0=2000 (actual)
        for B0 in (2000, 10 ** 8):
            ms = [fld.margin(th, B0)[0] for th in THETAS]
            assert all(ms[k] >= ms[k + 1] - 0.05 for k in range(len(ms) - 1)), \
                (fld.t, B0, ms)
        # mutation: scale=0 proxy => no crossing beyond cap at theta=31/32
        # unless already crossed at cap; scale 0.7<1<1.3 ordering of B0*
        b_lo = fld.b0_star(31 / 32, scale=1.3)
        b_mid = fld.b0_star(31 / 32, scale=1.0)
        b_hi = fld.b0_star(31 / 32, scale=0.7)
        assert b_lo <= b_mid <= b_hi, (fld.t, b_lo, b_mid, b_hi)
        # mutation: omitting S must not increase margin
        assert fld.margin(31 / 32, 10 ** 8, s_incl=False)[0] \
            <= fld.margin(31 / 32, 10 ** 8)[0] + 1e-9
    print("RESULT crack8_quasirh controls=1 endpoint_weights=1 "
          "endpoint_ceilings=1 theta_monotone=1 scale_ordering=1 "
          "s_omit_direction=1 delta_paid=0 closes=0")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cap", type=int, default=50000)
    a = ap.parse_args()
    t0 = time.time()
    fields = [Field(t, a.cap) for t in (17, 18, 19)]
    controls(fields)
    verdict_rows = {}
    for fld in fields:
        bk = BANKED[fld.t]
        # calibration rows
        m_grh = fld.margin(0.5, 2000)
        m_uncond_1e6 = fld.margin(1.0, 10 ** 6)
        cross_uncond = fld.b0_star(1.0)
        print(f"RESULT crack8_quasirh_calib t={fld.t} n={fld.n} d={fld.d} "
              f"logD={fld.logD:.3f} cap_actual={a.cap} ideals_cap={len(fld.Qs)} "
              f"deg1_cap={fld.deg1_cap} s_ideals={len(fld.s_Qs)} "
              f"grh_margin_B02000_actual={m_grh[0]:.2f} T={m_grh[1]:.0f} "
              f"banked_grh_margin={bk['grh_margin']:.0f} "
              f"uncond_margin_B01e6_proxy={m_uncond_1e6[0]:.2f} "
              f"banked_plateau_deficit_1e6={bk['deficit_1e6']} "
              f"uncond_B0star_proxy={cross_uncond:.4g} "
              f"banked_fcos_cross={bk['cross_fcos']:.4g} "
              f"cross_ratio={cross_uncond / bk['cross_fcos']:.3f} "
              f"delta_paid=0 closes=0")
        # Bach heuristic
        log_bach_grh = math.log(12 * fld.logD ** 2)
        print(f"RESULT crack8_quasirh_bach t={fld.t} "
              f"bach_grh_bound={math.exp(log_bach_grh):.4g} "
              f"bach_theta31_32_proxy_log10="
              f"{log_bach_grh * 16 / math.log(10):.1f} "
              f"bach_theta7_8_proxy_log10="
              f"{log_bach_grh * 4 / math.log(10):.1f} "
              f"heuristic_proxy=1 not_a_theorem=1 delta_paid=0")
        for th in THETAS:
            m6 = fld.margin(th, 10 ** 6)
            m8 = fld.margin(th, 10 ** 8)
            bs = fld.b0_star(th)
            cand = pi_approx(bs) if math.isfinite(bs) else float("inf")
            print(f"RESULT crack8_quasirh t={fld.t} theta={th:.5f} "
                  f"margin_B01e6={m6[0]:.2f} T6={m6[1]:.0f} rho6={m6[2]:.3f} "
                  f"margin_B01e8={m8[0]:.2f} T8={m8[1]:.0f} rho8={m8[2]:.3f} "
                  f"B0star_margin2={bs:.4g} cand_proxy_at_B0star={cand:.4g} "
                  f"actual_cap={a.cap} proxy_beyond_cap=1 "
                  f"delta_paid=0 closes=0")
            if abs(th - 31 / 32) < 1e-12:
                verdict_rows[fld.t] = dict(m6=m6, m8=m8, bs=bs)
        # sensitivity at theta=31/32
        for scale in (0.7, 1.3):
            print(f"RESULT crack8_quasirh_sens t={fld.t} theta=0.96875 "
                  f"proxy_scale={scale} "
                  f"margin_B01e8={fld.margin(31/32, 10**8, scale)[0]:.2f} "
                  f"B0star_margin2={fld.b0_star(31/32, scale=scale):.4g} "
                  f"delta_paid=0")
        print(f"RESULT crack8_quasirh_sens t={fld.t} theta=0.96875 "
              f"s_omitted=1 margin_B01e8="
              f"{fld.margin(31/32, 10**8, s_incl=False)[0]:.2f} delta_paid=0")
        # theta thresholds (max theta = weakest sufficient)
        for B0, target in [(10 ** 6, 2.0), (10 ** 8, 2.0), (10 ** 8, 20.0),
                           (10 ** 6, 20.0)]:
            ts = fld.theta_star(B0, target)
            print(f"RESULT crack8_quasirh_theta_star t={fld.t} B0={B0} "
                  f"target_margin={target:.0f} theta_star={ts:.5f} "
                  f"theta31_32_suffices={int(31/32 <= ts)} "
                  f"proxy_beyond_cap=1 delta_paid=0 closes=0")
    k1 = verdict_rows[18]["bs"] > 1e8
    k2 = any(verdict_rows[t]["m8"][0] < 20 for t in (17, 18, 19))
    verdict = "KILL_K1" if k1 else ("MARGINAL_K2_practical_kill" if k2
                                    else "PASS_conditional")
    print(f"RESULT crack8_quasirh_summary theta=0.96875 "
          + " ".join(f"t{t}_margin1e6={verdict_rows[t]['m6'][0]:.2f} "
                     f"t{t}_margin1e8={verdict_rows[t]['m8'][0]:.2f} "
                     f"t{t}_B0star={verdict_rows[t]['bs']:.4g} "
                     f"t{t}_rho1e8={verdict_rows[t]['m8'][2]:.3f}"
                     for t in (17, 18, 19))
          + f" kill_K1_B0star_t18_gt1e8={int(k1)} "
            f"kill_K2_margin1e8_lt20={int(k2)} verdict={verdict} "
            f"external_claim_unverified=1 bridge_owed=1 witnesses_owed=1 "
            f"elapsed_s={time.time()-t0:.1f} delta_paid=0 closes=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
