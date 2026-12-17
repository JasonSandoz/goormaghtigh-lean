"""Demo 4 -- Point-cloud / mesh vertex transform throughput.

One rigid transform applied to N points, four implementations:
  * python_loop_dq : per-point dual-quaternion sandwich in pure Python
                     (the naive teaching implementation)
  * numpy_dq       : vectorised quaternion rotation formula + t from qd
  * numpy_matrix   : P @ R.T + t  (BLAS)
  * numpy_float32_matrix : same in float32 (what a GPU/shader would use;
                     included for the accuracy cost, CPU timing only)

Sizes 1k / 10k / 100k / 1M (Python loop capped at 10k -- it would take
~seconds at 100k+, which is itself the finding).  Accuracy: max point
error vs the float64 matrix result.  Also storage: bytes per pose and
per-vertex bone data (8-float DQ vs 12/16-float matrix).

Honest expectation: batched BLAS matrix multiply beats vectorised DQ
arithmetic on CPU; DQ's case is per-vertex blending/interpolation
(demo2/3) and compactness, not bulk rigid transform of a whole cloud.
On a GPU both are bandwidth-bound and the gap shrinks; no GPU here, so
no GPU claim is made.
"""
from __future__ import annotations

import math

import numpy as np

from dq_lib import dq_from_rt, dq_to_rt, median_times, quat_mul, quat_conj

Q = dq_from_rt((0.3, -1.0, 2.0), 1.1, (1.5, -2.0, 0.25))
R, T = dq_to_rt(Q)


def python_loop_dq(P):
    """Per-point q p q* sandwich with plain floats (qr, qd unpacked)."""
    wr, xr, yr, zr = (float(v) for v in Q[:4])
    # t = 2 * vec(qd * conj(qr)), computed once.
    t = 2.0 * quat_mul(Q[4:], quat_conj(Q[:4]))[1:]
    tx, ty, tz = (float(v) for v in t)
    out = np.empty_like(P)
    for i in range(len(P)):
        px, py, pz = (float(v) for v in P[i])
        # v' = p + 2 * cross(v_q, cross(v_q, p) + w_q p)
        cx = yr * pz - zr * py + wr * px
        cy = zr * px - xr * pz + wr * py
        cz = xr * py - yr * px + wr * pz
        out[i, 0] = px + 2.0 * (yr * cz - zr * cy) + tx
        out[i, 1] = py + 2.0 * (zr * cx - xr * cz) + ty
        out[i, 2] = pz + 2.0 * (xr * cy - yr * cx) + tz
    return out


def numpy_dq(P):
    # Same rotation formula as python_loop_dq, componentwise vectorised
    # (np.cross on (N,3) is notoriously slow; a shader does this math).
    q = Q
    t = 2.0 * quat_mul(q[4:], quat_conj(q[:4]))[1:]
    w, vx, vy, vz = q[0], q[1], q[2], q[3]
    px, py, pz = P[:, 0], P[:, 1], P[:, 2]
    cx = vy * pz - vz * py + w * px
    cy = vz * px - vx * pz + w * py
    cz = vx * py - vy * px + w * pz
    return np.column_stack([px + 2.0 * (vy * cz - vz * cy),
                            py + 2.0 * (vz * cx - vx * cz),
                            pz + 2.0 * (vx * cy - vy * cx)]) + t


def numpy_matrix(P):
    return P @ R.T + T


def numpy_float32_matrix(P):
    return (P.astype(np.float32) @ R.astype(np.float32).T
            + T.astype(np.float32)).astype(np.float64)


def main() -> dict:
    rng = np.random.default_rng(7)
    rows = []
    print("== Demo4: point-cloud transform throughput (median CPU ms) ==")
    print(f"{'N':>8} {'py-loop DQ':>12} {'numpy DQ':>10} {'numpy mat':>10} "
          f"{'f32 mat':>10} {'max err DQ':>12} {'max err f32':>12}")
    for N in [1_000, 10_000, 100_000, 1_000_000]:
        P = rng.normal(size=(N, 3))
        ref = numpy_matrix(P)
        err_dq = float(np.max(np.abs(numpy_dq(P) - ref)))
        err_f32 = float(np.max(np.abs(numpy_float32_matrix(P) - ref)))
        reps = 7 if N <= 100_000 else 5
        fns = {"dq": lambda: numpy_dq(P),
               "mat": lambda: numpy_matrix(P),
               "f32": lambda: numpy_float32_matrix(P)}
        if N <= 10_000:
            assert float(np.max(np.abs(python_loop_dq(P) - ref))) < 1e-12
            fns["py"] = lambda: python_loop_dq(P)
        t = median_times(fns, repeats=reps)   # interleaved, see dq_lib
        row = {"N": N,
               "numpy_dq_ms": t["dq"] * 1e3,
               "numpy_matrix_ms": t["mat"] * 1e3,
               "numpy_float32_matrix_ms": t["f32"] * 1e3,
               "max_err_numpy_dq_vs_matrix": err_dq,
               "max_err_float32_vs_float64": err_f32,
               # capped above 10k: would dominate runtime
               "python_loop_dq_ms": t["py"] * 1e3 if "py" in t else None}
        rows.append(row)
        py = (f"{row['python_loop_dq_ms']:>12.2f}"
              if row["python_loop_dq_ms"] is not None else f"{'capped':>12}")
        print(f"{N:>8} {py} {row['numpy_dq_ms']:>10.3f} "
              f"{row['numpy_matrix_ms']:>10.3f} "
              f"{row['numpy_float32_matrix_ms']:>10.3f} "
              f"{err_dq:>12.2e} {err_f32:>12.2e}")

    # Many poses, one point each (e.g. per-object / per-bone transforms):
    # composition cost was demo1; here storage + bandwidth accounting.
    storage = {
        "bytes_per_pose_float32": {"dual_quaternion_8": 32,
                                   "matrix3x4_12": 48, "matrix4x4_16": 64},
        "bytes_10000_bone_poses_float32": {"dual_quaternion": 320_000,
                                           "matrix3x4": 480_000,
                                           "matrix4x4": 640_000},
    }
    print("storage/pose (f32): DQ 32 B vs 3x4 matrix 48 B vs 4x4 64 B "
          "(10k poses: 320 KB vs 480 KB vs 640 KB)")
    assert all(r["max_err_numpy_dq_vs_matrix"] < 1e-12 for r in rows)
    return {"rows": rows, "storage": storage}


if __name__ == "__main__":
    main()
