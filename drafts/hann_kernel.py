#!/usr/bin/env python3
"""Hann-squared kernel audit (Breakthrough 1, 2026-12-21 paste).

Claim tested: replace f_cos (autocorr of cos(pi t/T) 1_{[-T/2,T/2]})
by f_H = autocorr(g)/||g||_2^2, g(t) = cos^2(pi t/T) 1_{[-T/2,T/2]},
giving f_H in C_c^4([-T,T]), 18% smaller unconditional pole term,
zero-tail archimedean bound, exact GRH pole term, and quartic strip
decay enabling a ~120-LOC finite-Blaschke contour closure deleting
Hadamard M3.  Formulas in the paste were partly stripped; every
constant below is re-derived and quadrature-checked here.

DERIVED CLOSED FORM (u = |x|/T <= 1, else f_H = 0):
  f_H(x) = (2/3)(1-u)(1 + cos(2 pi u)/2) + sin(2 pi u)/(2 pi)
  ||g||_2^2 = 3T/8,  ||g'||_2^2 = pi^2/(2T),  int g = T/2,
  int_0^inf f_H = (int g)^2/(2||g||^2) = T/3   (int/T = 1/3 <= 1/2)
  pole_uncond = 4 int f_H / d = 4T/(3d)
    vs f_cos 16T/(pi^2 d): ratio pi^2/12 = 0.8225 (17.8% smaller, SAME T)
  1 - f_H(x) <= ||g'||^2/(2||g||^2) x^2 = 2 pi^2 x^2/(3 T^2)  (all x;
    Minkowski on g(.+x)-g; coefficient 4/3 x the f_cos pi^2/(2T^2))
  arch_uncond <= 2pi^2/(3T^2) * (n I1 + I2), I1 = int x^2/sinh x,
    I2 = int x^2/(1+cosh x) = pi^2/3  =>  (27.68 n + 21.65)/T^2,
    no e^{-T} tail term (f_cos bound: (20.76 n + 16.23)/T^2 + tail)
  arch_GRH <= 2pi^2/(3T^2) * (14 zeta(3) n + pi^3/2)
    = (110.7 n + 102.0)/T^2  (f_cos: (83.0 n + 76.5)/T^2)
  int g(t) e^{t/2} dt = 32 pi^2 sinh(T/4)/(T^2 + 16 pi^2)  [paste: exact]
  pole_GRH = int f_H 2cosh(x/2) dx
           = 2 (int g e^{t/2})^2 / ||g||^2
           = 16/(3T) * [32 pi^2 sinh(T/4)/(T^2+16 pi^2)]^2
    (both Fhat(1)+Fhat(0) terms, repo convention grh_gate_t17_19.py;
     ratio vs f_cos pole 0.42 at T=16, 0.24 at T=25 -- endpoint
     vanishing order 5 vs 3: f_H(T-eps) ~ 4 pi^4 eps^5/(45 T^5))
  f_H >= 0 pointwise (g >= 0), fhat_H = |ghat|^2/||g||^2 >= 0.
  Smoothness: g, g' vanish at +-T/2, g'' jumps => f_H in C^4,
  f_H^{(j)}(+-T) = 0 for j <= 4 (paste says j <= 3, conservative).
  MUTATION: sin coefficient 1/pi instead of 1/(2 pi) (the natural
  algebra slip) gives f(0.75 T) < 0, impossible for autocorr of
  g >= 0 -- positivity check catches it; asserted below.

PRICING (actual sums, GP factormod, degree checksum; S ideals free,
Cl_S quotient, larger S omitted = labelled lower bound, f >= 0):
  GRH(zeta_L) gate t17/t18/C19 at B0=2000, T optimised per kernel,
  margin_bound (arch bound + exact pole) primary, margin_exact too.
  Unconditional t12/t17/t18/C19 at B0=20000 actual, T optimised;
  plus density-shape proxy at f_cos-threshold B0 (labelled proxy,
  corr/S omitted both kernels) to price the large-T regime.
W_all counts every non-S ideal as certified split: certified=0,
delta_paid=0, GRH label whole where applicable.  Margin>0 is
necessary, not sufficient (alpha witnesses + Poitou Lean owed).

FINITE-BLASCHKE / M3-DELETION: not proved here (no Lean run).
Numeric Fourier decay of f_H vs f_cos vs plateau at sigma=1/2 and
endpoint orders are measured; local pinned Mathlib does contain
Analysis/Complex/JensenFormula.lean and BorelCaratheodory.lean
(checked if present).  Note f_cos/plateau already decay quartically
piecewise (endpoint order 3, f''' jump), so Hann smoothness is
margin, not a qualitative unlock, for horizontal-edge killing
against an O(Y^2 log^2 Y) Blaschke log-derivative bound; the
120-LOC estimate and strip constants (e^{O(T)} at Re s in [-1,2])
remain unaudited Lean work.  delta_paid=0 closes=0.

MEASURED (2026-12-21, this script EXIT:0): constants/pole/GRH
integral exact as above; Fourier envelope slopes Hann -5.99 vs
f_cos -4.01 vs plateau -3.97.  But optimised-T margins: GRH gate
B0=2000 Hann WORSE by 3.29/3.10/3.42 (t17/t18/C19; margins still
+59.7/+22.9/+77.8 bound) -- pole saving is spent on larger T and
prime weight f_H(T/2)=1/6 << 1/pi dominates.  Unconditional Hann
better by only +0.01..+0.09 actual at B0=20000 and +0.03..+0.14
density-proxy at threshold B0, negligible vs t17-19 deficits
18-29.  Verdict: keep f_cos for GRH gate; Hann is a valid,
smoother, marginally better unconditional kernel whose real value
is contour-decay margin (Y^-6) for the finite-Blaschke M4, not
margin.  It does not rescue t17/t18/C19 unconditionally.

Friction: pole/arch/shape must be quoted at optimised T per kernel,
never same-T pole ratio alone -- Hann at same T has smaller pole
but larger arch (+38% exact) and smaller prime weight
(f_H(T/2)=1/6 vs f_cos(T/2)=1/pi); optimised-T gain is the number.
"""
import math, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, f_cos, gp_s_ideals, gp_sweep, load

ZETA3 = 1.2020569031595942


def f_hann(x, T):
    x = np.abs(np.asarray(x, dtype=float))
    u = x / T
    return np.where(u >= 1.0, 0.0,
                    (2.0 / 3.0) * (1.0 - u) * (1.0 + np.cos(2 * np.pi * u) / 2.0)
                    + np.sin(2 * np.pi * u) / (2.0 * np.pi))


def g_hann(t, T):
    t = np.asarray(t, dtype=float)
    return np.where(np.abs(t) <= T / 2.0, np.cos(np.pi * t / T) ** 2, 0.0)


def pole_grh_hann(T):
    ig = 32.0 * math.pi ** 2 * math.sinh(T / 4.0) / (T * T + 16.0 * math.pi ** 2)
    return 16.0 / (3.0 * T) * ig * ig


def pole_grh_cos(T):
    xs = np.linspace(-T, T, 20001)
    return float(np.trapz(f_cos(xs, T) * 2.0 * np.cosh(xs / 2.0), xs))


def arch_exact(n, T, f, grh=False):
    xs = np.concatenate([np.linspace(0, 1, 801), np.linspace(1, 8, 1401)[1:],
                         np.linspace(8, 64, 1601)[1:]])
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        if grh:
            H = n / (2.0 * np.sinh(xs / 2.0)) + 1.0 / (2.0 * np.cosh(xs / 2.0))
        else:
            H = n / np.sinh(xs) + 1.0 / (1.0 + np.cosh(xs))
    H[0] = 0.0
    g = (1.0 - f(xs, T)) * H
    g[0] = 0.0  # (1-f) ~ x^2, H ~ n/x
    return float(np.trapz(g, xs))


def arch_bound(n, T, kernel, grh=False):
    coeff = (2.0 * math.pi ** 2 / 3.0) if kernel == "hann" \
        else (math.pi ** 2 / 2.0)
    if grh:
        return coeff / T ** 2 * (14.0 * ZETA3 * n + math.pi ** 3 / 2.0)
    # I1 = int x^2/sinh x = 7 zeta(3)/2; I2 = pi^2/3 (self-test)
    return coeff / T ** 2 * (n * 3.5 * ZETA3 + math.pi ** 2 / 3.0) \
        + (0.0 if kernel == "hann" else 2.0 * (n + 1) * math.exp(-T))


def ceiling(F, T, kernel, grh=False, bound=True):
    f = f_hann if kernel == "hann" else f_cos
    arch = arch_bound(F["n"], T, kernel, grh) if bound \
        else arch_exact(F["n"], T, f, grh)
    if grh:
        c0 = F["logD"] - F["n"] * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
        pole = pole_grh_hann(T) if kernel == "hann" else pole_grh_cos(T)
    else:
        c0 = F["C0"]
        pole = (4.0 * T / 3.0) if kernel == "hann" else (16.0 * T / math.pi ** 2)
    return c0 + arch + pole / F["d"], arch, pole / F["d"]


def terms(logQs, grh=False):
    """Flattened (x=m logQ, coeff) prime-weight terms, x < 60."""
    xs, cs = [], []
    for lQ in logQs:
        m = 1
        while m * lQ < 60.0:
            x = m * lQ
            c = (2.0 * lQ * math.exp(-x / 2.0)) if grh \
                else (4.0 * lQ / (math.exp(x) + 1.0))
            if c < 1e-15 and m > 1:
                break
            xs.append(x); cs.append(c); m += 1
    return np.asarray(xs), np.asarray(cs)


def W_of(xs, cs, T, kernel):
    f = f_hann if kernel == "hann" else f_cos
    return float(np.sum(cs * f(xs, T)))


_S_CACHE = {}


def s_logQs(F):
    key = (F["n"], tuple(F["s_fin"]))
    if key not in _S_CACHE:
        odd = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        idls = [(2, 1)] + gp_s_ideals(F["n"], odd)
        _S_CACHE[key] = [f * math.log(p) for p, f in idls]
    return _S_CACHE[key]


def optimise(F, xs, cs, xsS, csS, kernel, grh, Tgrid):
    best = None
    for T in Tgrid:
        T = float(T)
        ceil_b, arch_b, pole_d = ceiling(F, T, kernel, grh, bound=True)
        ceil_e, arch_e, _ = ceiling(F, T, kernel, grh, bound=False)
        assert ceil_b >= ceil_e - 1e-9, (kernel, T, ceil_b, ceil_e)
        w = W_of(xs, cs, T, kernel) + W_of(xsS, csS, T, kernel)
        row = dict(T=T, ceil_b=ceil_b, ceil_e=ceil_e, arch_b=arch_b,
                   arch_e=arch_e, pole_d=pole_d, W=w,
                   margin_b=w - ceil_b, margin_e=w - ceil_e)
        if best is None or row["margin_b"] > best["margin_b"]:
            best = row
    return best


def self_test():
    for T in (10.0, 16.0, 25.0, 40.0):
        ts = np.linspace(-T / 2, T / 2, 20001)
        g = g_hann(ts, T)
        assert abs(np.trapz(g * g, ts) - 3 * T / 8) < 1e-6 * T
        assert abs(np.trapz(g, ts) - T / 2) < 1e-9 * T
        gp = -(math.pi / T) * np.sin(2 * math.pi * ts / T)
        assert abs(np.trapz(gp * gp, ts) - math.pi ** 2 / (2 * T)) < 1e-8
        # paste GRH integral, exact
        ig = 32 * math.pi ** 2 * math.sinh(T / 4) / (T * T + 16 * math.pi ** 2)
        assert abs(np.trapz(g * np.exp(ts / 2), ts) - ig) < 1e-8 * ig
        # closed form vs direct autocorrelation quadrature
        for x in (0.0, 0.13 * T, 0.5 * T, 0.75 * T, 0.97 * T):
            tt = np.linspace(-T / 2, T / 2 - x, 8001)
            direct = np.trapz(g_hann(tt, T) * g_hann(tt + x, T), tt) / (3 * T / 8)
            assert abs(direct - float(f_hann(x, T))) < 1e-7, (T, x, direct)
        xs = np.linspace(0, T, 20001)
        assert abs(np.trapz(f_hann(xs, T), xs) - T / 3) < 1e-8 * T
        assert f_hann(xs, T).min() >= -1e-15
        assert abs(float(f_hann(0.0, T)) - 1.0) < 1e-15
        assert abs(float(f_hann(T / 2, T)) - 1.0 / 6.0) < 1e-15
        # 1-f bound, all x incl. beyond support
        xs2 = np.linspace(0, 2 * T, 40001)
        assert np.all(1 - f_hann(xs2, T)
                      <= 2 * math.pi ** 2 * xs2 ** 2 / (3 * T ** 2) + 1e-12)
        # GRH pole closed form vs quadrature; ratio vs f_cos
        xq = np.linspace(-T, T, 40001)
        quad = float(np.trapz(f_hann(xq, T) * 2 * np.cosh(xq / 2), xq))
        assert abs(quad - pole_grh_hann(T)) < 1e-8 * quad, (T, quad)
        # endpoint order 5
        eps = 0.01 * T  # smaller eps: closed form cancels, float noise dominates
        ratio = float(f_hann(T - eps, T)) / eps ** 5
        expect = 4 * math.pi ** 4 / (45 * T ** 5)
        assert abs(ratio / expect - 1) < 0.02, (T, ratio, expect)
        # fhat = |ghat|^2/||g||^2 >= 0 at sampled xi
        for xi in (0.0, 0.3, 1.0, 2.7, 10.0):
            fh = 2 * np.trapz(f_hann(xs, T) * np.cos(xi * xs), xs)
            gh = np.trapz(g * np.exp(-1j * xi * ts), ts)
            assert abs(fh - abs(gh) ** 2 / (3 * T / 8)) < 1e-6, (T, xi, fh)
            assert fh >= -1e-9
    # mutation: sin coeff 1/pi (algebra slip) -> f(0.75T) < 0, caught
    u = 0.75
    f_mut = (2 / 3) * (1 - u) * (1 + math.cos(2 * math.pi * u) / 2) \
        + math.sin(2 * math.pi * u) / math.pi
    assert f_mut < 0 < float(f_hann(u * 16.0, 16.0)), f_mut
    # arch constants I1, I2 and bound >= exact, both kernels/regimes
    xs = np.concatenate([np.linspace(0, 1, 2001), np.linspace(1, 40, 8001)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        i1v = xs ** 2 / np.sinh(xs); i1v[0] = 0.0
        i1 = float(np.trapz(i1v, xs))
        i2 = float(np.trapz(xs ** 2 / (1 + np.cosh(xs)), xs))
    assert abs(i1 - 3.5 * ZETA3) < 1e-5, i1
    assert abs(i2 - math.pi ** 2 / 3) < 1e-4, i2
    for n, T in [(23, 16.0), (33, 25.0), (37, 40.0)]:
        for kernel, f in [("hann", f_hann), ("cos", f_cos)]:
            for grh in (False, True):
                assert arch_exact(n, T, f, grh) \
                    <= arch_bound(n, T, kernel, grh) + 1e-9, (n, T, kernel, grh)
    # pole ratio unconditional = pi^2/12
    assert abs((4 / 3) / (16 / math.pi ** 2) - math.pi ** 2 / 12) < 1e-15
    print(f"RESULT hann_kernel self_test=1 norms=1 closed_form=1 "
          f"int_f=T/3 pole_ratio_uncond={math.pi**2/12:.4f} "
          f"one_minus_f_coeff=2pi2/3T2 grh_integral_exact=1 "
          f"pole_grh_closed=1 endpoint_order=5 fhat_nonneg=1 "
          f"mutation_sin_coeff_caught=1 arch_bound_ge_exact=1 "
          f"f_half=1/6_vs_cos_1/pi delta_paid=0")
    return 0


def fourier_decay():
    """Envelope slope of fhat(Y)=|ghat(Y)|^2/||g||^2, Y in [20,320],
    T=16, analytic ghat (quadrature aliases at large Y; bin maxima
    avoid fhat zeros).  Theory: Hann g in C^1, g'' jump => fhat
    O(Y^-6); f_cos/plateau g,G in C^0, derivative jump => O(Y^-4).
    Paste quartic decay for Hann is true and conservative."""
    from bddf_f_audit import ghat_sq
    T = 16.0
    def fhat_hann(xi):
        a = 2 * math.pi / T
        gh = (math.sin(xi * T / 2) / xi
              + 0.5 * (math.sin((xi - a) * T / 2) / (xi - a)
                       + math.sin((xi + a) * T / 2) / (xi + a)))
        return gh * gh / (3 * T / 8)
    def fhat_cos(xi):
        a = math.pi / T
        gh = math.sqrt(2 / T) * (math.sin((xi - a) * T / 2) / (xi - a)
                                 + math.sin((xi + a) * T / 2) / (xi + a))
        return gh * gh
    def fhat_plat(xi):  # A=4, B_taper=6, support A+2B=16=T
        return ghat_sq(xi, 4.0, 6.0) / (4.0 + 4.0)
    rows = {}
    for name, f in [("hann", fhat_hann), ("cos", fhat_cos),
                    ("plateau", fhat_plat)]:
        pts = []
        for lo, hi in [(20, 40), (40, 80), (80, 160), (160, 320)]:
            ys = np.linspace(lo, hi, 2001)
            pts.append((math.sqrt(lo * hi),
                        max(f(float(y)) for y in ys)))
        rows[name] = float(np.polyfit(np.log([q[0] for q in pts]),
                                      np.log([q[1] for q in pts]), 1)[0])
    assert rows["hann"] < -5.5 and -4.5 < rows["cos"] < -3.5 \
        and -4.5 < rows["plateau"] < -3.5, rows
    ml = Path.home() / "workspace/mathlib4/Mathlib/Analysis/Complex"
    jensen = int((ml / "JensenFormula.lean").exists())
    borel = int((ml / "BorelCaratheodory.lean").exists())
    print(f"RESULT hann_kernel fourier_decay_T16 slope_hann={rows['hann']:.2f} "
          f"slope_cos={rows['cos']:.2f} slope_plateau={rows['plateau']:.2f} "
          f"mathlib_jensen_file={jensen} mathlib_borel_caratheodory_file={borel} "
          f"blaschke_120loc_audited=0 delta_paid=0")
    return rows


def run_grh(B0=2000):
    out = {}
    for t in (17, 18, 19):
        F = load(t)
        idls = [(p, f) for p, f in gp_sweep(F["n"], B0)
                if p not in F["s_fin"]]
        logQs = [f * math.log(p) for p, f in idls if p ** f <= B0]
        xs, cs = terms(logQs, grh=True)
        xsS, csS = terms(s_logQs(F), grh=True)
        rows = {}
        for kernel in ("hann", "cos"):
            best = optimise(F, xs, cs, xsS, csS, kernel, True,
                            np.arange(6.0, 40.25, 0.5))
            lo = max(4.0, best["T"] - 0.5)
            best = optimise(F, xs, cs, xsS, csS, kernel, True,
                            np.arange(lo, best["T"] + 0.51, 0.25))
            rows[kernel] = best
        h, c = rows["hann"], rows["cos"]
        out[t] = h["margin_b"] - c["margin_b"]
        print(f"RESULT hann_kernel regime=GRH_zetaL t={t} n={F['n']} d={F['d']} "
              f"B0={B0} ideals={len(logQs)} "
              f"hann_T={h['T']:.2f} hann_margin_bound={h['margin_b']:+.3f} "
              f"hann_margin_exact={h['margin_e']:+.3f} hann_W={h['W']:.3f} "
              f"hann_ceil_bound={h['ceil_b']:.3f} hann_pole_d={h['pole_d']:.3f} "
              f"cos_T={c['T']:.2f} cos_margin_bound={c['margin_b']:+.3f} "
              f"cos_margin_exact={c['margin_e']:+.3f} cos_W={c['W']:.3f} "
              f"cos_ceil_bound={c['ceil_b']:.3f} cos_pole_d={c['pole_d']:.3f} "
              f"gain_hann_minus_cos={out[t]:+.3f} "
              f"certified=0 delta_paid=0 grh_zetaL=1")
    return out


def run_uncond(B0=20000):
    out = {}
    for t in (12, 17, 18, 19):
        F = load(t)
        idls = [(p, f) for p, f in gp_sweep(F["n"], B0)
                if p not in F["s_fin"] and F["index"] % p != 0]
        logQs = [f * math.log(p) for p, f in idls if p ** f <= B0]
        xs, cs = terms(logQs, grh=False)
        xsS, csS = terms(s_logQs(F), grh=False)
        rows = {}
        for kernel in ("hann", "cos"):
            grid = np.concatenate([np.arange(8.0, 120.0, 4.0),
                                   np.arange(120.0, 401.0, 10.0)])
            rows[kernel] = optimise(F, xs, cs, xsS, csS, kernel, False, grid)
        h, c = rows["hann"], rows["cos"]
        out[t] = h["margin_b"] - c["margin_b"]
        print(f"RESULT hann_kernel regime=uncond t={t} n={F['n']} d={F['d']} "
              f"B0={B0} ideals={len(logQs)} "
              f"hann_T={h['T']:.0f} hann_margin_bound={h['margin_b']:+.3f} "
              f"hann_W={h['W']:.3f} hann_ceil_bound={h['ceil_b']:.3f} "
              f"cos_T={c['T']:.0f} cos_margin_bound={c['margin_b']:+.3f} "
              f"cos_W={c['W']:.3f} cos_ceil_bound={c['ceil_b']:.3f} "
              f"gain_hann_minus_cos={out[t]:+.3f} "
              f"certified=0 delta_paid=0 grh=1")
    return out


def run_proxy():
    """Density-shape proxy at large B0: 4 int_0^L f - arch - pole/d,
    corr/S omitted both kernels; gain only, labelled proxy."""
    cases = [(12, 2.0e6), (17, 1.11e8), (18, 3.23e9), (19, 7.56e8)]
    gains = {}
    for t, B0 in cases:
        F = load(t); L = math.log(B0)
        vals = {}
        for kernel, f in [("hann", f_hann), ("cos", f_cos)]:
            best = None
            for T in np.arange(10.0, 601.0, 2.0):
                xs = np.linspace(0, min(L, T), 2001)
                shape = 4.0 * float(np.trapz(f(xs, T), xs))
                pole = (4.0 * T / 3.0) if kernel == "hann" \
                    else (16.0 * T / math.pi ** 2)
                v = shape - arch_exact(F["n"], float(T), f) - pole / F["d"]
                if best is None or v > best[0]:
                    best = (v, float(T))
            vals[kernel] = best
        gains[t] = vals["hann"][0] - vals["cos"][0]
        print(f"RESULT hann_kernel regime=uncond_proxy t={t} B0={B0:.3g} "
              f"hann_T={vals['hann'][1]:.0f} cos_T={vals['cos'][1]:.0f} "
              f"gain_hann_minus_cos={gains[t]:+.3f} proxy=1 delta_paid=0")
    return gains


def main():
    self_test()
    fourier_decay()
    grh = run_grh()
    unc = run_uncond()
    proxy = run_proxy()
    print(f"RESULT hann_kernel_summary constants_exact=1 "
          f"pole_uncond_ratio={math.pi**2/12:.4f} "
          f"grh_gain_t17={grh[17]:+.3f} grh_gain_t18={grh[18]:+.3f} "
          f"grh_gain_c19={grh[19]:+.3f} "
          f"uncond_gain_B020k_t12={unc[12]:+.3f} t17={unc[17]:+.3f} "
          f"t18={unc[18]:+.3f} c19={unc[19]:+.3f} "
          f"proxy_gain_t12={proxy[12]:+.3f} t17={proxy[17]:+.3f} "
          f"t18={proxy[18]:+.3f} c19={proxy[19]:+.3f} "
          f"certified=0 delta_paid=0 closes=0 grh_labels_whole=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
