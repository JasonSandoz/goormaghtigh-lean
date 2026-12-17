"""Dual-number machinery for geometry / CAD / implicit-surface demos.

Four flavours of the same nilpotent idea (eps^2 = 0), all classical
forward-mode automatic differentiation (Clifford 1873; Griewank & Walther):

  Dual      scalar a + b*eps                 -> exact first derivative
  HyperDual scalar a + b*e1 + c*e2 + d*e1e2  -> exact second derivative
  VD        NumPy-vectorised Dual            -> batched directional derivs
  Dual2     batched value + gradient + Hessian (second-order forward AD)

Nothing here is a new algorithm.  The demos measure, honestly, where exact
derivatives beat finite differences (accuracy, evaluation count) and where
they do not (raw Python/NumPy throughput vs. a few float evaluations).
"""
from __future__ import annotations

import math
import time
from dataclasses import dataclass

import numpy as np


# --------------------------------------------------------------------- utils
def median_time(fn, repeats=7):
    """Median wall time (seconds) of fn() over `repeats`, after 1 warmup."""
    fn()
    ts = []
    for _ in range(repeats):
        t0 = time.perf_counter()
        fn()
        ts.append(time.perf_counter() - t0)
    return float(np.median(ts))


# --------------------------------------------------------------- scalar Dual
@dataclass(frozen=True)
class Dual:
    val: float
    der: float = 0.0

    def __add__(self, o):
        o = _as_dual(o)
        return Dual(self.val + o.val, self.der + o.der)

    __radd__ = __add__

    def __neg__(self):
        return Dual(-self.val, -self.der)

    def __sub__(self, o):
        return self + (-_as_dual(o))

    def __rsub__(self, o):
        return _as_dual(o) - self

    def __mul__(self, o):
        o = _as_dual(o)
        return Dual(self.val * o.val,
                    self.val * o.der + self.der * o.val)

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _as_dual(o)
        return Dual(self.val / o.val,
                    (self.der * o.val - self.val * o.der) / o.val ** 2)

    def __rtruediv__(self, o):
        return _as_dual(o) / self

    def __pow__(self, n):
        return Dual(self.val ** n, n * self.val ** (n - 1) * self.der)

    def unary(self, f, fp):
        return Dual(f(self.val), self.der * fp(self.val))


def _as_dual(x):
    return x if isinstance(x, Dual) else Dual(float(x), 0.0)


# ----------------------------------------------------------- scalar HyperDual
@dataclass(frozen=True)
class HyperDual:
    """a + b e1 + c e2 + d e1e2, e1^2 = e2^2 = 0, e1e2 != 0.

    Seeding b = c = 1 on one input makes d carry f''(a) exactly.
    """

    val: float
    d1: float = 0.0
    d2: float = 0.0
    d12: float = 0.0

    def __add__(self, o):
        o = _as_hyper(o)
        return HyperDual(self.val + o.val, self.d1 + o.d1,
                         self.d2 + o.d2, self.d12 + o.d12)

    __radd__ = __add__

    def __neg__(self):
        return HyperDual(-self.val, -self.d1, -self.d2, -self.d12)

    def __sub__(self, o):
        return self + (-_as_hyper(o))

    def __rsub__(self, o):
        return _as_hyper(o) - self

    def __mul__(self, o):
        o = _as_hyper(o)
        return HyperDual(
            self.val * o.val,
            self.val * o.d1 + self.d1 * o.val,
            self.val * o.d2 + self.d2 * o.val,
            self.val * o.d12 + self.d12 * o.val
            + self.d1 * o.d2 + self.d2 * o.d1,
        )

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _as_hyper(o)
        return self * o.unary(lambda v: 1.0 / v,
                               lambda v: -1.0 / v ** 2,
                               lambda v: 2.0 / v ** 3)

    def __rtruediv__(self, o):
        return _as_hyper(o) / self

    def __pow__(self, n):
        return self.unary(lambda v: v ** n,
                          lambda v: n * v ** (n - 1),
                          lambda v: n * (n - 1) * v ** (n - 2))

    def unary(self, f, fp, fpp):
        return HyperDual(f(self.val), self.d1 * fp(self.val),
                         self.d2 * fp(self.val),
                         self.d12 * fp(self.val)
                         + self.d1 * self.d2 * fpp(self.val))


def _as_hyper(x):
    return x if isinstance(x, HyperDual) else HyperDual(float(x))


# ------------------------------------------------------ vectorised Dual (VD)
class VD:
    """Dual numbers over NumPy arrays: val and der are ndarrays."""

    __slots__ = ("val", "der")

    def __init__(self, val, der=None):
        self.val = np.asarray(val, dtype=float)
        self.der = (np.zeros_like(self.val) if der is None
                    else np.asarray(der, dtype=float))

    def __add__(self, o):
        o = _as_vd(o)
        return VD(self.val + o.val, self.der + o.der)

    __radd__ = __add__

    def __neg__(self):
        return VD(-self.val, -self.der)

    def __sub__(self, o):
        return self + (-_as_vd(o))

    def __rsub__(self, o):
        return _as_vd(o) - self

    def __mul__(self, o):
        o = _as_vd(o)
        return VD(self.val * o.val,
                  self.val * o.der + self.der * o.val)

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _as_vd(o)
        return VD(self.val / o.val,
                  (self.der * o.val - self.val * o.der) / o.val ** 2)

    def __rtruediv__(self, o):
        return _as_vd(o) / self

    def __pow__(self, n):
        return VD(self.val ** n, n * self.val ** (n - 1) * self.der)

    def unary(self, f, fp):
        return VD(f(self.val), self.der * fp(self.val))


def _as_vd(x):
    return x if isinstance(x, VD) else VD(np.asarray(x, dtype=float))


def vd_gradient(f, pts):
    """Exact gradient of scalar field f at pts (N,3) via 3 seeded VD passes.

    f takes a list [x, y, z] whose entries may be VD or ndarray.
    Returns (values (N,), grad (N,3)).
    """
    pts = np.asarray(pts, dtype=float)
    grad = np.empty_like(pts)
    vals = None
    for i in range(pts.shape[1]):
        seeded = [VD(pts[:, j], np.ones(len(pts)) if j == i else None)
                  for j in range(pts.shape[1])]
        y = f(seeded)
        vals = y.val
        grad[:, i] = y.der
    return vals, grad


# ------------------------------------------- batched grad+Hessian (Dual2)
class Dual2:
    """Second-order forward AD, batched over N points in R^3.

    val: (N,)   grad: (N,3)   hess: (N,3,3)
    Chain rule for phi(f):  g' = phi' g,  H' = phi' H + phi'' g g^T.
    """

    __slots__ = ("val", "grad", "hess")

    def __init__(self, val, grad=None, hess=None):
        self.val = np.asarray(val, dtype=float)
        n = self.val.shape[0]
        self.grad = np.zeros((n, 3)) if grad is None else grad
        self.hess = np.zeros((n, 3, 3)) if hess is None else hess

    @classmethod
    def coordinate(cls, pts, i):
        n = len(pts)
        g = np.zeros((n, 3))
        g[:, i] = 1.0
        return cls(pts[:, i].copy(), g, np.zeros((n, 3, 3)))

    def __add__(self, o):
        o = _as_dual2(o, len(self.val))
        return Dual2(self.val + o.val, self.grad + o.grad,
                     self.hess + o.hess)

    __radd__ = __add__

    def __neg__(self):
        return Dual2(-self.val, -self.grad, -self.hess)

    def __sub__(self, o):
        return self + (-_as_dual2(o, len(self.val)))

    def __rsub__(self, o):
        return _as_dual2(o, len(self.val)) - self

    def __mul__(self, o):
        o = _as_dual2(o, len(self.val))
        outer = (self.grad[:, :, None] * o.grad[:, None, :]
                 + o.grad[:, :, None] * self.grad[:, None, :])
        return Dual2(self.val * o.val,
                     self.val[:, None] * o.grad + o.val[:, None] * self.grad,
                     self.val[:, None, None] * o.hess
                     + o.val[:, None, None] * self.hess + outer)

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _as_dual2(o, len(self.val))
        return self * o.unary(lambda v: 1.0 / v,
                               lambda v: -1.0 / v ** 2,
                               lambda v: 2.0 / v ** 3)

    def __rtruediv__(self, o):
        return _as_dual2(o, len(self.val)) / self

    def __pow__(self, n):
        if n == 2:
            return self * self
        return self.unary(lambda v: v ** n,
                          lambda v: n * v ** (n - 1),
                          lambda v: n * (n - 1) * v ** (n - 2))

    def unary(self, f, fp, fpp):
        a, b = fp(self.val), fpp(self.val)
        return Dual2(f(self.val),
                     a[:, None] * self.grad,
                     a[:, None, None] * self.hess
                     + b[:, None, None]
                     * (self.grad[:, :, None] * self.grad[:, None, :]))


def _as_dual2(x, n):
    if isinstance(x, Dual2):
        return x
    return Dual2(np.full(n, float(x)))


def dual2_grad_hess(f, pts):
    """(values, grad, hess) of scalar field f at pts (N,3), one pass."""
    pts = np.asarray(pts, dtype=float)
    y = f([Dual2.coordinate(pts, i) for i in range(3)])
    return y.val, y.grad, y.hess


# ------------------------------------------- generic elementary functions
# Each dispatches on type so one implicit/CAD formula works for float,
# ndarray, Dual, HyperDual, VD and Dual2 inputs unchanged.
def dsqrt(x):
    if isinstance(x, (Dual, VD)):
        return x.unary(np.sqrt if isinstance(x, VD) else math.sqrt,
                       lambda v: 0.5 / (np.sqrt(v) if isinstance(x, VD)
                                        else math.sqrt(v)))
    if isinstance(x, (HyperDual, Dual2)):
        sq = np.sqrt if isinstance(x, Dual2) else math.sqrt
        return x.unary(sq, lambda v: 0.5 / sq(v),
                       lambda v: -0.25 / (v * sq(v)))
    return np.sqrt(x)


def dsin(x):
    if isinstance(x, (Dual, VD)):
        s, c = (np.sin, np.cos) if isinstance(x, VD) else (math.sin, math.cos)
        return x.unary(s, c)
    if isinstance(x, (HyperDual, Dual2)):
        s, c = (np.sin, np.cos) if isinstance(x, Dual2) else (math.sin, math.cos)
        return x.unary(s, c, lambda v: -s(v))
    return np.sin(x)


def dcos(x):
    if isinstance(x, (Dual, VD)):
        s, c = (np.sin, np.cos) if isinstance(x, VD) else (math.sin, math.cos)
        return x.unary(c, lambda v: -s(v))
    if isinstance(x, (HyperDual, Dual2)):
        s, c = (np.sin, np.cos) if isinstance(x, Dual2) else (math.sin, math.cos)
        return x.unary(c, lambda v: -s(v), lambda v: -c(v))
    return np.cos(x)


def dexp(x):
    if isinstance(x, (Dual, VD)):
        e = np.exp if isinstance(x, VD) else math.exp
        return x.unary(e, e)
    if isinstance(x, (HyperDual, Dual2)):
        e = np.exp if isinstance(x, Dual2) else math.exp
        return x.unary(e, e, e)
    return np.exp(x)


def dabs(x):
    """|x| with subgradient sign(x) (0 at the kink -- a branch choice)."""
    if isinstance(x, (Dual, VD)):
        return x.unary(np.abs if isinstance(x, VD) else abs,
                       np.sign if isinstance(x, VD)
                       else lambda v: (v > 0) - (v < 0))
    if isinstance(x, (HyperDual, Dual2)):
        if isinstance(x, Dual2):
            return x.unary(np.abs, np.sign, lambda v: np.zeros_like(v))
        return x.unary(abs, lambda v: (v > 0) - (v < 0), lambda v: 0.0)
    return np.abs(x)
