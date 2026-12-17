"""Shared finance helpers for batch8: dual-number Greeks / risk demos.

Reuses the parent folder's Dual (forward-mode AD). Adds:
  * erf / normal-CDF lifted to Dual and to a local HyperDual2
    (parent HyperDual has no division/log/sqrt/erf, which Black-Scholes
    needs, so a minimal full-featured hyper-dual lives here);
  * a Black-Scholes pricer generic over float / Dual / HyperDual2 --
    seed any input and the same code returns price + exact Greek(s);
  * analytic Greeks as ground truth;
  * NumPy-vectorised dual pricer (value,derivative array pair) for
    benchmarks, and a plain NumPy pricer for finite differences.

Honesty note: dual numbers / forward-mode AD in finance are classical
and widely used (pathwise Greeks, AAD's forward cousin). Nothing here
is a new algorithm; these are measured demos with real baselines
(analytic formulas, bump-and-revalue FD, likelihood-ratio MC).
"""
from __future__ import annotations

import math
import os
import sys
from dataclasses import dataclass

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from dual_numbers import Dual, exp_dual, log_dual, sqrt_dual  # noqa: E402

import numpy as np  # noqa: E402
from scipy.special import ndtr  # noqa: E402

SQRT2 = math.sqrt(2.0)


# ------------------------------------------------------------- hyper-dual
@dataclass(frozen=True)
class HyperDual2:
    """a + b e1 + c e2 + d e1e2, e1^2 = e2^2 = 0, e1e2 != 0.

    Seed e1 on input i and e2 on input j: d carries d2f/(dx_i dx_j)
    exactly (gamma, vanna, volga, bond convexity, ...).
    """

    val: float
    d1: float = 0.0
    d2: float = 0.0
    d12: float = 0.0

    def __add__(self, o):
        o = _as_hd(o)
        return HyperDual2(self.val + o.val, self.d1 + o.d1,
                          self.d2 + o.d2, self.d12 + o.d12)

    __radd__ = __add__

    def __neg__(self):
        return HyperDual2(-self.val, -self.d1, -self.d2, -self.d12)

    def __sub__(self, o):
        return self + (-_as_hd(o))

    def __rsub__(self, o):
        return _as_hd(o) - self

    def __mul__(self, o):
        o = _as_hd(o)
        return HyperDual2(
            self.val * o.val,
            self.val * o.d1 + self.d1 * o.val,
            self.val * o.d2 + self.d2 * o.val,
            self.val * o.d12 + self.d12 * o.val
            + self.d1 * o.d2 + self.d2 * o.d1,
        )

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _as_hd(o)
        inv = _chain_hd(o, lambda v: 1.0 / v, lambda v: -1.0 / v ** 2,
                        lambda v: 2.0 / v ** 3)
        return self * inv

    def __rtruediv__(self, o):
        return _as_hd(o) / self


def _as_hd(x) -> HyperDual2:
    return x if isinstance(x, HyperDual2) else HyperDual2(float(x))


def _chain_hd(x: HyperDual2, f, fp, fpp) -> HyperDual2:
    return HyperDual2(
        f(x.val),
        x.d1 * fp(x.val),
        x.d2 * fp(x.val),
        x.d12 * fp(x.val) + x.d1 * x.d2 * fpp(x.val),
    )


# ------------------------------------------------- generic elementary fns
def _exp(x):
    if isinstance(x, Dual):
        return exp_dual(x)
    if isinstance(x, HyperDual2):
        return _chain_hd(x, math.exp, math.exp, math.exp)
    return math.exp(x)


def _log(x):
    if isinstance(x, Dual):
        return log_dual(x)
    if isinstance(x, HyperDual2):
        return _chain_hd(x, math.log, lambda v: 1.0 / v,
                         lambda v: -1.0 / v ** 2)
    return math.log(x)


def _sqrt(x):
    if isinstance(x, Dual):
        return sqrt_dual(x)
    if isinstance(x, HyperDual2):
        return _chain_hd(x, math.sqrt, lambda v: 0.5 / math.sqrt(v),
                         lambda v: -0.25 / v ** 1.5)
    return math.sqrt(x)


def norm_pdf(x: float) -> float:
    return math.exp(-0.5 * x * x) / math.sqrt(2.0 * math.pi)


def norm_cdf(x):
    """Phi(x) lifted to float / Dual / HyperDual2 via erf."""
    if isinstance(x, Dual):
        return Dual(0.5 * (1.0 + math.erf(x.val / SQRT2)),
                    x.der * norm_pdf(x.val))
    if isinstance(x, HyperDual2):
        return _chain_hd(
            x,
            lambda v: 0.5 * (1.0 + math.erf(v / SQRT2)),
            norm_pdf,
            lambda v: -v * norm_pdf(v),
        )
    return 0.5 * (1.0 + math.erf(x / SQRT2))


# --------------------------------------------------------- Black-Scholes
def bs_price(S, K, T, r, sigma, kind="call"):
    """Black-Scholes price; any of S,T,r,sigma may be Dual/HyperDual2.

    Seeding one input with derivative 1 returns that Greek in .der;
    seeding two inputs on e1/e2 returns the cross-Greek in .d12.
    """
    sqrtT = _sqrt(T)
    d1 = (_log(S / K) + (r + 0.5 * sigma * sigma) * T) / (sigma * sqrtT)
    d2 = d1 - sigma * sqrtT
    disc = _exp(-r * T)
    if kind == "call":
        return S * norm_cdf(d1) - K * disc * norm_cdf(d2)
    if kind == "put":
        return K * disc * norm_cdf(-d2) - S * norm_cdf(-d1)
    raise ValueError(kind)


def bs_greeks_analytic(S, K, T, r, sigma, kind="call"):
    """Closed-form price + Greeks (ground truth). Vega per 1.00 vol,
    rho per 1.00 rate, dVdT = -theta_calendar (per year of expiry)."""
    sqrtT = math.sqrt(T)
    d1 = (math.log(S / K) + (r + 0.5 * sigma ** 2) * T) / (sigma * sqrtT)
    d2 = d1 - sigma * sqrtT
    disc = math.exp(-r * T)
    pdf = norm_pdf(d1)
    sgn = 1.0 if kind == "call" else -1.0
    price = sgn * (S * norm_cdf(sgn * d1) - K * disc * norm_cdf(sgn * d2))
    delta = sgn * norm_cdf(sgn * d1)
    gamma = pdf / (S * sigma * sqrtT)
    vega = S * pdf * sqrtT
    rho = sgn * K * T * disc * norm_cdf(sgn * d2)
    dVdT = S * pdf * sigma / (2.0 * sqrtT) + sgn * r * K * disc * norm_cdf(sgn * d2)
    vanna = -pdf * d2 / sigma
    volga = vega * d1 * d2 / sigma
    return dict(price=price, delta=delta, gamma=gamma, vega=vega,
                rho=rho, dVdT=dVdT, vanna=vanna, volga=volga,
                d1=d1, d2=d2)


def digital_call_price(S, K, T, r, sigma):
    d2 = (math.log(S / K) + (r - 0.5 * sigma ** 2) * T) / (sigma * math.sqrt(T))
    return math.exp(-r * T) * norm_cdf(d2)


def digital_call_delta(S, K, T, r, sigma):
    d2 = (math.log(S / K) + (r - 0.5 * sigma ** 2) * T) / (sigma * math.sqrt(T))
    return math.exp(-r * T) * norm_pdf(d2) / (S * sigma * math.sqrt(T))


# ------------------------------------------------------ NumPy pricers
def bs_price_np(S, K, T, r, sigma):
    """Vectorised call price (float arrays)."""
    sqrtT = np.sqrt(T)
    d1 = (np.log(S / K) + (r + 0.5 * sigma ** 2) * T) / (sigma * sqrtT)
    d2 = d1 - sigma * sqrtT
    return S * ndtr(d1) - K * np.exp(-r * T) * ndtr(d2)


def bs_delta_analytic_np(S, K, T, r, sigma):
    d1 = (np.log(S / K) + (r + 0.5 * sigma ** 2) * T) / (sigma * np.sqrt(T))
    return ndtr(d1)


def bs_dual_np(S, K, T, r, sigma, seed="S"):
    """Vectorised dual pricer: returns (price, dPrice/d<seed>) arrays.

    Dual arithmetic on (value, derivative) array pairs -- one pass
    yields price and one exact Greek for the whole book.
    """
    zero = np.zeros_like(np.asarray(S, dtype=float))

    def pair(v, name):
        v = np.asarray(v, dtype=float)
        return v, (np.ones_like(v) if name == seed else zero)

    Sv, Sd = pair(S, "S")
    Tv, Td = pair(T, "T")
    rv, rd = pair(r, "r")
    gv, gd = pair(sigma, "sigma")
    K = np.asarray(K, dtype=float)

    # sqrt(T), log(S/K)
    sqrtT_v = np.sqrt(Tv)
    sqrtT_d = Td / (2.0 * sqrtT_v)
    logSK_v = np.log(Sv / K)
    logSK_d = Sd / Sv
    # numerator n = log(S/K) + (r + sigma^2/2) T
    a_v = rv + 0.5 * gv ** 2
    a_d = rd + gv * gd
    n_v = logSK_v + a_v * Tv
    n_d = logSK_d + a_d * Tv + a_v * Td
    # denominator m = sigma sqrt(T)
    m_v = gv * sqrtT_v
    m_d = gd * sqrtT_v + gv * sqrtT_d
    d1_v = n_v / m_v
    d1_d = (n_d * m_v - n_v * m_d) / m_v ** 2
    d2_v = d1_v - m_v
    d2_d = d1_d - m_d
    pdf1 = np.exp(-0.5 * d1_v ** 2) / math.sqrt(2.0 * math.pi)
    pdf2 = np.exp(-0.5 * d2_v ** 2) / math.sqrt(2.0 * math.pi)
    cdf1_v, cdf1_d = ndtr(d1_v), pdf1 * d1_d
    cdf2_v, cdf2_d = ndtr(d2_v), pdf2 * d2_d
    disc_v = np.exp(-rv * Tv)
    disc_d = disc_v * (-(rd * Tv + rv * Td))
    price_v = Sv * cdf1_v - K * disc_v * cdf2_v
    price_d = (Sd * cdf1_v + Sv * cdf1_d
               - K * (disc_d * cdf2_v + disc_v * cdf2_d))
    return price_v, price_d


def median_time(fn, reps=7):
    """Median wall time (s) of fn() over reps; returns (seconds, last result)."""
    import time
    times, out = [], None
    for _ in range(reps):
        t0 = time.perf_counter()
        out = fn()
        times.append(time.perf_counter() - t0)
    times.sort()
    return times[len(times) // 2], out
