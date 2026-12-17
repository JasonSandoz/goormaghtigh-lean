"""Dual-quaternion library for batch5 (robotics / graphics demos).

A unit dual quaternion  q = qr + eps*qd,  eps^2 = 0,  encodes a rigid
transform (rotation + translation, i.e. a screw motion) in 8 numbers:

    qr = cos(theta/2) + sin(theta/2) * axis          (unit quaternion)
    qd = 0.5 * (0, t) * qr                            (translation part)

Conventions
-----------
* Quaternions are numpy arrays [w, x, y, z], Hamilton product.
* A dual quaternion is a numpy array of 8 floats [qr(4), qd(4)].
* q and -q represent the SAME pose (double cover).  Every blending /
  interpolation routine here sign-aligns inputs first -- the practical
  analogue of a "sign lock": pick the representative in one hemisphere
  before averaging, or the average cancels itself.
* transform:  p' = R p + t  with R, t extracted from q (see dq_to_rt).

Also included: DualScalar, a scalar dual number a + b*delta, delta^2 = 0,
for forward-mode AD *through* dual-quaternion kinematics (demo5).  Note
delta (AD nilpotent) and eps (dual-quaternion nilpotent) are two
different nilpotents; demo5 composes them.

Dual numbers / dual quaternions are classical (Clifford 1873; Study
1903).  This is a teaching/benchmark implementation, not a new algorithm.
Credit: Gemini (Google) Neon High -- theorem guidance (parent folder).
"""
from __future__ import annotations

import math

import numpy as np

# --------------------------------------------------------------- quaternions
def quat_mul(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    aw, ax, ay, az = a
    bw, bx, by, bz = b
    return np.array([
        aw * bw - ax * bx - ay * by - az * bz,
        aw * bx + ax * bw + ay * bz - az * by,
        aw * by - ax * bz + ay * bw + az * bx,
        aw * bz + ax * by - ay * bx + az * bw,
    ])


def quat_conj(q: np.ndarray) -> np.ndarray:
    return np.array([q[0], -q[1], -q[2], -q[3]])


def quat_from_axis_angle(axis, angle: float) -> np.ndarray:
    axis = np.asarray(axis, dtype=float)
    axis = axis / np.linalg.norm(axis)
    s = math.sin(angle / 2.0)
    return np.array([math.cos(angle / 2.0), *(axis * s)])


def quat_to_matrix(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q / np.linalg.norm(q)
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y)],
        [2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x)],
        [2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y)],
    ])


def quat_rotate(q: np.ndarray, p: np.ndarray) -> np.ndarray:
    """Rotate vector(s) p (...,3) by unit quaternion q."""
    w, v = q[0], q[1:]
    return p + 2.0 * np.cross(v, np.cross(v, p) + w * p)


# ----------------------------------------------------------- dual quaternions
def dq_from_rt(axis, angle: float, t) -> np.ndarray:
    qr = quat_from_axis_angle(axis, angle)
    t = np.asarray(t, dtype=float)
    qd = 0.5 * quat_mul(np.array([0.0, *t]), qr)
    return np.concatenate([qr, qd])


def dq_from_quat_t(qr: np.ndarray, t) -> np.ndarray:
    qr = qr / np.linalg.norm(qr)
    qd = 0.5 * quat_mul(np.array([0.0, *np.asarray(t, dtype=float)]), qr)
    return np.concatenate([qr, qd])


def dq_identity() -> np.ndarray:
    return np.array([1.0, 0, 0, 0, 0, 0, 0, 0])


def dq_mul(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    """Composition: dq_mul(a, b) applies b first, then a."""
    ar, ad = a[:4], a[4:]
    br, bd = b[:4], b[4:]
    return np.concatenate([
        quat_mul(ar, br),
        quat_mul(ar, bd) + quat_mul(ad, br),
    ])


def dq_conjugate(q: np.ndarray) -> np.ndarray:
    """q* = qr* - eps*qd*  (the conjugate for p' = q p q*)."""
    return np.concatenate([quat_conj(q[:4]), -quat_conj(q[4:])])


def dq_inverse_unit(q: np.ndarray) -> np.ndarray:
    """Inverse of a UNIT dual quaternion: qr^-1 + eps*(-qr^-1 qd qr^-1)."""
    qr_inv = quat_conj(q[:4]) / float(q[:4] @ q[:4])
    qd_inv = -quat_mul(quat_mul(qr_inv, q[4:]), qr_inv)
    return np.concatenate([qr_inv, qd_inv])


def dq_normalize(q: np.ndarray) -> np.ndarray:
    """Project onto unit dual quaternions: |qr| = 1 and qr . qd = 0."""
    qr, qd = q[:4].copy(), q[4:].copy()
    n = np.linalg.norm(qr)
    qr /= n
    qd /= n
    qd -= qr * float(qr @ qd)          # enforce orthogonality condition
    return np.concatenate([qr, qd])


def dq_to_rt(q: np.ndarray):
    """Extract (R 3x3, t 3) from a (near-)unit dual quaternion."""
    q = dq_normalize(q)
    qr, qd = q[:4], q[4:]
    t = 2.0 * quat_mul(qd, quat_conj(qr))[1:]
    return quat_to_matrix(qr), t


def dq_to_matrix4(q: np.ndarray) -> np.ndarray:
    R, t = dq_to_rt(q)
    M = np.eye(4)
    M[:3, :3] = R
    M[:3, 3] = t
    return M


def dq_transform_points(q: np.ndarray, P: np.ndarray) -> np.ndarray:
    """Transform points P (N,3): rotate by qr, add t extracted from qd."""
    q = dq_normalize(q)
    qr, qd = q[:4], q[4:]
    t = 2.0 * quat_mul(qd, quat_conj(qr))[1:]
    return quat_rotate(qr, P) + t


def matrix4_from_rt(axis, angle: float, t) -> np.ndarray:
    M = np.eye(4)
    M[:3, :3] = quat_to_matrix(quat_from_axis_angle(axis, angle))
    M[:3, 3] = t
    return M


# ------------------------------------------------------- screw / interpolation
def dq_screw_params(q: np.ndarray):
    """Screw parameters (theta, d, axis l, moment m) of a unit DQ.

    q = cos((theta+eps d)/2) + sin((theta+eps d)/2) (l + eps m),
    m = c x l for any point c on the screw axis.  Sign is locked to
    qr_w >= 0 (theta in [0, pi], the short screw).  For a pure
    translation theta ~ 0 and (d, l) describe the translation instead.
    """
    q = dq_normalize(q)
    if q[0] < 0:                        # sign lock: same pose, short screw
        q = -q
    qr, qd = q[:4], q[4:]
    theta = 2.0 * math.acos(min(1.0, max(-1.0, qr[0])))
    s = math.sin(theta / 2.0)
    if s < 1e-12:                       # pure translation
        t = 2.0 * quat_mul(qd, quat_conj(qr))[1:]
        d = float(np.linalg.norm(t))
        axis = t / d if d > 0 else np.array([1.0, 0.0, 0.0])
        return 0.0, d, axis, np.zeros(3)
    axis = qr[1:] / s
    d = -2.0 * qd[0] / s                # pitch * theta (axial translation)
    m = (qd[1:] - 0.5 * d * math.cos(theta / 2.0) * axis) / s
    return theta, d, axis, m


def dq_from_screw(theta: float, d: float, axis: np.ndarray,
                  m: np.ndarray) -> np.ndarray:
    if theta == 0.0:                    # pure translation by d * axis
        return dq_from_quat_t(np.array([1.0, 0, 0, 0]), d * axis)
    c, s = math.cos(theta / 2.0), math.sin(theta / 2.0)
    qr = np.array([c, *(s * axis)])
    qd = np.array([-0.5 * d * s, *(s * m + 0.5 * d * c * axis)])
    return np.concatenate([qr, qd])


def dq_power(q: np.ndarray, s: float) -> np.ndarray:
    """q^s along its screw: angle and axial translation both scale by s."""
    theta, d, axis, m = dq_screw_params(q)
    return dq_from_screw(s * theta, s * d, axis, m)


def sclerp(q0: np.ndarray, q1: np.ndarray, s: float) -> np.ndarray:
    """Screw linear interpolation: q0 * (q0^-1 q1)^s.  Constant screw
    velocity; every intermediate pose is exactly rigid."""
    rel = dq_mul(dq_inverse_unit(dq_normalize(q0)), dq_normalize(q1))
    return dq_normalize(dq_mul(q0, dq_power(rel, s)))


def dq_blend(quats, weights) -> np.ndarray:
    """Dual-quaternion linear blending (DLB) with sign alignment.

    Inputs whose qr points into the opposite hemisphere from the
    highest-weight input are negated first (same pose, opposite sign);
    without this, q + (-q) = 0.  Result is renormalised to a unit DQ,
    hence exactly rigid -- the property LBS lacks (demo2).
    """
    quats = [np.asarray(q, dtype=float) for q in quats]
    weights = np.asarray(weights, dtype=float)
    ref = quats[int(np.argmax(weights))]
    acc = np.zeros(8)
    for q, w in zip(quats, weights):
        if float(q[:4] @ ref[:4]) < 0:
            q = -q                      # sign lock
        acc += w * q
    return dq_normalize(acc)


# ------------------------------------------- scalar dual numbers (for AD)
class DualScalar:
    """a + b*delta, delta^2 = 0: forward-mode AD (demo5).

    Arithmetic mirrors parent folder's dual_numbers.Dual; kept local so
    batch5 is self-contained.  Only the ops demo5 needs.
    """
    __slots__ = ("val", "der")

    def __init__(self, val: float, der: float = 0.0):
        self.val = float(val)
        self.der = float(der)

    def __add__(self, o):
        o = o if isinstance(o, DualScalar) else DualScalar(o)
        return DualScalar(self.val + o.val, self.der + o.der)

    __radd__ = __add__

    def __neg__(self):
        return DualScalar(-self.val, -self.der)

    def __sub__(self, o):
        return self + (-(o if isinstance(o, DualScalar) else DualScalar(o)))

    def __rsub__(self, o):
        return DualScalar(o) - self

    def __mul__(self, o):
        o = o if isinstance(o, DualScalar) else DualScalar(o)
        return DualScalar(self.val * o.val,
                          self.val * o.der + self.der * o.val)

    __rmul__ = __mul__


def sin_dual(x: DualScalar) -> DualScalar:
    return DualScalar(math.sin(x.val), x.der * math.cos(x.val))


def cos_dual(x: DualScalar) -> DualScalar:
    return DualScalar(math.cos(x.val), -x.der * math.sin(x.val))


# ------------------------------------------------------------------ timing
def median_time(fn, repeats: int = 7, warmup: int = 1) -> float:
    """Median CPU seconds of fn() over `repeats` runs (after warmup).

    CPU time (time.process_time), not wall: this VM is shared/throttled
    and wall times were 5-10x CPU with load spikes fabricating ratios
    (measured during development).  Caveat: process_time sums all
    threads, so BLAS matrix timings include any multithreading."""
    import time
    for _ in range(warmup):
        fn()
    times = []
    for _ in range(repeats):
        t0 = time.process_time()
        fn()
        times.append(time.process_time() - t0)
    return float(np.median(times))


def median_times(fns: dict, repeats: int = 7) -> dict:
    """Median CPU seconds per callable, timed INTERLEAVED round-robin
    (order rotated each repeat).  On a shared/throttled VM, sequential
    timing lets a load spike hit one method only and fabricate a ratio;
    interleaving makes contention hit all methods alike."""
    import time
    names = list(fns)
    for name in names:                  # warmup
        fns[name]()
    samples = {name: [] for name in names}
    for r in range(repeats):
        order = names[r % len(names):] + names[:r % len(names)]
        for name in order:
            t0 = time.process_time()
            fns[name]()
            samples[name].append(time.process_time() - t0)
    return {name: float(np.median(samples[name])) for name in names}
