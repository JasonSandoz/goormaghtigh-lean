"""Hyper-dual numbers for exact second derivatives (batch 3).

    x = a + b*e1 + c*e2 + d*e1*e2,   e1^2 = e2^2 = 0, e1*e2 != 0

Seeding input i with b=1 and input j with c=1 makes the e1*e2 coefficient
of f carry the exact mixed partial d^2 f / dx_i dx_j (i == j gives the
diagonal second derivative).  Seeding b = v (a direction) and c = u gives
the bilinear form u^T H v in one pass; b = c = v gives v^T H v.

Classical algebra (Clifford 1873; hyper-dual: Fike & Alonso 2011).
Teaching/benchmark implementation, pure Python + NumPy only for arrays
returned to callers.  No step size, no truncation error: the only error
is floating-point roundoff in the underlying float arithmetic.
"""
from __future__ import annotations

import math

import numpy as np


class HyperDual:
    """Slots-based (faster than the frozen dataclass in ../dual_numbers.py)."""

    __slots__ = ("val", "d1", "d2", "d12")

    def __init__(self, val, d1=0.0, d2=0.0, d12=0.0):
        self.val = float(val)
        self.d1 = float(d1)
        self.d2 = float(d2)
        self.d12 = float(d12)

    def __repr__(self):
        return (f"HyperDual({self.val!r}, {self.d1!r}, "
                f"{self.d2!r}, {self.d12!r})")

    def __add__(self, other):
        if isinstance(other, HyperDual):
            return HyperDual(self.val + other.val, self.d1 + other.d1,
                             self.d2 + other.d2, self.d12 + other.d12)
        return HyperDual(self.val + other, self.d1, self.d2, self.d12)

    __radd__ = __add__

    def __neg__(self):
        return HyperDual(-self.val, -self.d1, -self.d2, -self.d12)

    def __sub__(self, other):
        if isinstance(other, HyperDual):
            return HyperDual(self.val - other.val, self.d1 - other.d1,
                             self.d2 - other.d2, self.d12 - other.d12)
        return HyperDual(self.val - other, self.d1, self.d2, self.d12)

    def __rsub__(self, other):
        return HyperDual(other - self.val, -self.d1, -self.d2, -self.d12)

    def __mul__(self, other):
        if isinstance(other, HyperDual):
            return HyperDual(
                self.val * other.val,
                self.val * other.d1 + self.d1 * other.val,
                self.val * other.d2 + self.d2 * other.val,
                self.val * other.d12 + self.d12 * other.val
                + self.d1 * other.d2 + self.d2 * other.d1,
            )
        return HyperDual(self.val * other, self.d1 * other,
                         self.d2 * other, self.d12 * other)

    __rmul__ = __mul__

    def __truediv__(self, other):
        if isinstance(other, HyperDual):
            return self * other ** -1
        return HyperDual(self.val / other, self.d1 / other,
                         self.d2 / other, self.d12 / other)

    def __rtruediv__(self, other):
        return HyperDual(other) * self ** -1

    def __pow__(self, n):
        # f = a^n, f' = n a^(n-1), f'' = n(n-1) a^(n-2)  (real n, a > 0 if
        # n is not an integer; integer n also works for a < 0 / a == 0
        # except the derivative terms when n in {0, 1}, handled below).
        a = self.val
        if n == 0:
            return HyperDual(1.0)
        if n == 1:
            return HyperDual(a, self.d1, self.d2, self.d12)
        fp = n * a ** (n - 1)
        fpp = n * (n - 1) * a ** (n - 2) if n != 0 else 0.0
        return HyperDual(a ** n, self.d1 * fp, self.d2 * fp,
                         self.d12 * fp + self.d1 * self.d2 * fpp)


def _chain(x: HyperDual, f, fp, fpp) -> HyperDual:
    a = x.val
    d = fp(a)
    return HyperDual(f(a), x.d1 * d, x.d2 * d,
                     x.d12 * d + x.d1 * x.d2 * fpp(a))


def exp_h(x):
    return _chain(x, math.exp, math.exp, math.exp)


def log_h(x):
    return _chain(x, math.log, lambda a: 1.0 / a, lambda a: -1.0 / a ** 2)


def sin_h(x):
    return _chain(x, math.sin, math.cos, lambda a: -math.sin(a))


def cos_h(x):
    return _chain(x, math.cos, lambda a: -math.sin(a),
                  lambda a: -math.cos(a))


def sqrt_h(x):
    return _chain(x, math.sqrt, lambda a: 0.5 / math.sqrt(a),
                  lambda a: -0.25 / a ** 1.5)


def tanh_h(x):
    def fp(a):
        t = math.tanh(a)
        return 1.0 - t * t

    def fpp(a):
        t = math.tanh(a)
        return -2.0 * t * (1.0 - t * t)

    return _chain(x, math.tanh, fp, fpp)


def sigmoid_h(x):
    # Numerically stable value; derivatives from s = sigmoid(a).
    def sig(a):
        if a >= 0:
            return 1.0 / (1.0 + math.exp(-a))
        e = math.exp(a)
        return e / (1.0 + e)

    return _chain(x, sig,
                  lambda a: (lambda s: s * (1.0 - s))(sig(a)),
                  lambda a: (lambda s: s * (1.0 - s) * (1.0 - 2.0 * s))(sig(a)))


# ------------------------------------------------------------- drivers
def hessian_and_grad(f, xs):
    """Exact (value, gradient, Hessian) of f: R^n -> R.

    Exploits symmetry: n(n+1)/2 seeded passes (not n^2).  The gradient
    is read off the diagonal passes (d1 when i == j).  This pass count
    is the honest cost of hyper-dual Hessians: O(n^2) function passes,
    versus O(1) passes for reverse-over-forward AD in a framework.
    """
    xs = [float(v) for v in xs]
    n = len(xs)
    H = np.zeros((n, n))
    g = np.zeros(n)
    val = None
    passes = 0
    for i in range(n):
        for j in range(i, n):
            seeded = [HyperDual(xs[k],
                                1.0 if k == i else 0.0,
                                1.0 if k == j else 0.0)
                      for k in range(n)]
            y = f(seeded)
            passes += 1
            val = y.val
            H[i, j] = H[j, i] = y.d12
            if i == j:
                g[i] = y.d1
    return val, g, H, passes


def hessian_diag(f, xs):
    """Exact diagonal of the Hessian in n passes (one per input)."""
    xs = [float(v) for v in xs]
    diag = np.empty(len(xs))
    grad = np.empty(len(xs))
    val = None
    for i in range(len(xs)):
        seeded = [HyperDual(xs[k], 1.0 if k == i else 0.0,
                            1.0 if k == i else 0.0)
                  for k in range(len(xs))]
        y = f(seeded)
        val, grad[i], diag[i] = y.val, y.d1, y.d12
    return val, grad, diag


def bilinear_form(f, xs, u, v):
    """u^T H v exactly in ONE pass (seed d1 = v, d2 = u)."""
    seeded = [HyperDual(float(xs[k]), float(v[k]), float(u[k]))
              for k in range(len(xs))]
    y = f(seeded)
    return y.val, y.d12


def quadratic_form(f, xs, v):
    """(f(x), grad.v, v^T H v) exactly in ONE pass (seed d1 = d2 = v)."""
    seeded = [HyperDual(float(xs[k]), float(v[k]), float(v[k]))
              for k in range(len(xs))]
    y = f(seeded)
    return y.val, y.d1, y.d12


def hvp(f, xs, v):
    """Exact Hessian-vector product H v, at a cost of n passes.

    Pass j seeds d1 = v, d2 = e_j, so d12 = e_j^T H v = (H v)_j.
    Honest limitation: a framework's reverse-over-forward HVP is one
    forward + one reverse pass; hyper-dual alone cannot do that.
    """
    xs = [float(t) for t in xs]
    out = np.empty(len(xs))
    for j in range(len(xs)):
        seeded = [HyperDual(xs[k], float(v[k]),
                            1.0 if k == j else 0.0)
                  for k in range(len(xs))]
        out[j] = f(seeded).d12
    return out
