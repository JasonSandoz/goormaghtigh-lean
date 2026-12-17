"""Dual numbers, hyper-dual numbers, and dual quaternions.

Established CS uses of the nilpotent algebra eps^2 = 0:
  * Dual       -- forward-mode automatic differentiation (exact derivatives)
  * HyperDual  -- exact second derivatives / Hessians
  * DualQuaternion -- rigid-body screw motion (rotation + translation)

Credit: Gemini (Google) Neon High -- theorem guidance.
Dual numbers are classical (Clifford, 1873); this is a teaching/demo
implementation, not a new algorithm.
"""
from __future__ import annotations

import math
from dataclasses import dataclass


# ---------------------------------------------------------------- Dual (AD)
@dataclass(frozen=True)
class Dual:
    """a + b*eps with eps^2 = 0.  Seeding b=1 makes b carry f'(a)."""

    val: float
    der: float = 0.0

    def __add__(self, other):
        other = _as_dual(other)
        return Dual(self.val + other.val, self.der + other.der)

    __radd__ = __add__

    def __neg__(self):
        return Dual(-self.val, -self.der)

    def __sub__(self, other):
        return self + (-_as_dual(other))

    def __rsub__(self, other):
        return _as_dual(other) - self

    def __mul__(self, other):
        other = _as_dual(other)
        # (a+b eps)(c+d eps) = ac + (ad+bc) eps   [eps^2 term dropped]
        return Dual(self.val * other.val,
                    self.val * other.der + self.der * other.val)

    __rmul__ = __mul__

    def __truediv__(self, other):
        other = _as_dual(other)
        return Dual(self.val / other.val,
                    (self.der * other.val - self.val * other.der)
                    / other.val ** 2)

    def __rtruediv__(self, other):
        return _as_dual(other) / self

    def __pow__(self, n):
        if isinstance(n, Dual):
            # x^y = exp(y log x)
            return exp_dual(n * log_dual(self))
        return Dual(self.val ** n, n * self.val ** (n - 1) * self.der)

    def __rpow__(self, base):
        return exp_dual(self * math.log(base))


def _as_dual(x) -> Dual:
    return x if isinstance(x, Dual) else Dual(float(x), 0.0)


def _chain(x: Dual, f, fp) -> Dual:
    """f(a + b eps) = f(a) + b f'(a) eps  -- exact, no truncation error."""
    return Dual(f(x.val), x.der * fp(x.val))


def exp_dual(x: Dual) -> Dual:
    return _chain(x, math.exp, math.exp)


def log_dual(x: Dual) -> Dual:
    return _chain(x, math.log, lambda v: 1.0 / v)


def sin_dual(x: Dual) -> Dual:
    return _chain(x, math.sin, math.cos)


def cos_dual(x: Dual) -> Dual:
    return _chain(x, math.cos, lambda v: -math.sin(v))


def sqrt_dual(x: Dual) -> Dual:
    return _chain(x, math.sqrt, lambda v: 0.5 / math.sqrt(v))


def tanh_dual(x: Dual) -> Dual:
    return _chain(x, math.tanh, lambda v: 1.0 - math.tanh(v) ** 2)


def jvp(f, x: float):
    """Jacobian-vector product / derivative of scalar f at x, exactly."""
    y = f(Dual(x, 1.0))
    return y.val, y.der


def gradient(f, xs):
    """Exact gradient of f: R^n -> R by n seeded forward passes."""
    grad = []
    for i in range(len(xs)):
        seeded = [Dual(v, 1.0 if j == i else 0.0) for j, v in enumerate(xs)]
        grad.append(f(seeded).der)
    return grad


# ----------------------------------------------------------- Hyper-dual
@dataclass(frozen=True)
class HyperDual:
    """a + b e1 + c e2 + d e1e2, e1^2 = e2^2 = 0, e1e2 != 0.

    Seeding b=c=1 makes d carry the exact second derivative f''(a)
    (or a mixed partial f_xy when seeded on two different inputs).
    """

    val: float
    d1: float = 0.0
    d2: float = 0.0
    d12: float = 0.0

    def __add__(self, other):
        other = _as_hyper(other)
        return HyperDual(self.val + other.val, self.d1 + other.d1,
                         self.d2 + other.d2, self.d12 + other.d12)

    __radd__ = __add__

    def __neg__(self):
        return HyperDual(-self.val, -self.d1, -self.d2, -self.d12)

    def __sub__(self, other):
        return self + (-_as_hyper(other))

    def __rsub__(self, other):
        return _as_hyper(other) - self

    def __mul__(self, other):
        o = _as_hyper(other)
        return HyperDual(
            self.val * o.val,
            self.val * o.d1 + self.d1 * o.val,
            self.val * o.d2 + self.d2 * o.val,
            self.val * o.d12 + self.d12 * o.val
            + self.d1 * o.d2 + self.d2 * o.d1,
        )

    __rmul__ = __mul__

    def __pow__(self, n):
        if n == 0:
            return HyperDual(1.0)
        result = HyperDual(1.0)
        for _ in range(n):
            result = result * self
        return result


def _as_hyper(x) -> HyperDual:
    return x if isinstance(x, HyperDual) else HyperDual(float(x))


def _chain_hyper(x: HyperDual, f, fp, fpp) -> HyperDual:
    return HyperDual(
        f(x.val),
        x.d1 * fp(x.val),
        x.d2 * fp(x.val),
        x.d12 * fp(x.val) + x.d1 * x.d2 * fpp(x.val),
    )


def exp_hyper(x: HyperDual) -> HyperDual:
    return _chain_hyper(x, math.exp, math.exp, math.exp)


def sin_hyper(x: HyperDual) -> HyperDual:
    return _chain_hyper(x, math.sin, math.cos, lambda v: -math.sin(v))


def second_derivative(f, x: float):
    """(f(x), f'(x), f''(x)) exactly, in one hyper-dual pass."""
    y = f(HyperDual(x, 1.0, 1.0, 0.0))
    return y.val, y.d1, y.d12


def hessian(f, xs):
    """Exact Hessian of f: R^n -> R via mixed-partial hyper-dual seeding."""
    n = len(xs)
    h = [[0.0] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            seeded = [
                HyperDual(v, 1.0 if k == i else 0.0,
                          1.0 if k == j else 0.0, 0.0)
                for k, v in enumerate(xs)
            ]
            h[i][j] = f(seeded).d12
    return h


# -------------------------------------------------------- Dual quaternions
@dataclass(frozen=True)
class Quaternion:
    w: float
    x: float
    y: float
    z: float

    def __mul__(self, o: "Quaternion") -> "Quaternion":
        return Quaternion(
            self.w * o.w - self.x * o.x - self.y * o.y - self.z * o.z,
            self.w * o.x + self.x * o.w + self.y * o.z - self.z * o.y,
            self.w * o.y - self.x * o.z + self.y * o.w + self.z * o.x,
            self.w * o.z + self.x * o.y - self.y * o.x + self.z * o.w,
        )

    def conjugate(self) -> "Quaternion":
        return Quaternion(self.w, -self.x, -self.y, -self.z)

    def scale(self, s: float) -> "Quaternion":
        return Quaternion(self.w * s, self.x * s, self.y * s, self.z * s)

    def __add__(self, o: "Quaternion") -> "Quaternion":
        return Quaternion(self.w + o.w, self.x + o.x,
                          self.y + o.y, self.z + o.z)


@dataclass(frozen=True)
class DualQuaternion:
    """qr + eps*qd: one algebra for rotation + translation (screw motion)."""

    real: Quaternion          # rotation part
    dual: Quaternion          # translation part, eps^2 = 0

    @classmethod
    def from_rotation_translation(cls, axis, angle, translation):
        norm = math.sqrt(sum(a * a for a in axis))
        ax, ay, az = (a / norm for a in axis)
        s = math.sin(angle / 2.0)
        qr = Quaternion(math.cos(angle / 2.0), ax * s, ay * s, az * s)
        t = Quaternion(0.0, *translation)
        qd = (t * qr).scale(0.5)
        return cls(qr, qd)

    def __mul__(self, o: "DualQuaternion") -> "DualQuaternion":
        return DualQuaternion(
            self.real * o.real,
            self.real * o.dual + self.dual * o.real,
        )

    def conjugate(self) -> "DualQuaternion":
        # Dual conjugate q* = qr* - eps*qd*, the one for which
        # p' = q * p * q* applies the rigid transform to a point p.
        return DualQuaternion(self.real.conjugate(),
                              self.dual.conjugate().scale(-1.0))

    def transform_point(self, point):
        """Apply the rigid transform to a 3D point."""
        p = DualQuaternion(Quaternion(1.0, 0.0, 0.0, 0.0),
                           Quaternion(0.0, *point))
        r = self * p * self.conjugate()
        return (r.dual.x, r.dual.y, r.dual.z)
