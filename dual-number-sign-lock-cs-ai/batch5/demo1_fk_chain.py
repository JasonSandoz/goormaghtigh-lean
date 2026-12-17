"""Demo 1 -- Robot forward kinematics: dual-quaternion chain vs 4x4 matrices.

A 6-DOF serial arm (alternating joint axes, fixed link offsets).  Each
joint transform is composed either as dual quaternions (8 numbers,
one product per joint) or as 4x4 homogeneous matrices (16 numbers).
Checked against each other on 2000 random configurations; then a long
composition chain (1000 random small motions) measures orthonormality
drift with and without renormalisation, and composition throughput.

Honest expectation: in NumPy, 4x4 matmul is heavily optimised C; the DQ
product here is several small NumPy calls, so matrices may well win on
raw Python throughput.  The DQ win is representation (8 vs 16 floats,
cheaper renormalisation than re-orthonormalising a matrix) and blending
(demo2/3), not necessarily speed in this implementation.
"""
from __future__ import annotations

import numpy as np

from dq_lib import (dq_from_rt, dq_mul, dq_normalize, dq_to_matrix4,
                    matrix4_from_rt, median_times)

AXES = [(0, 0, 1), (0, 1, 0), (0, 1, 0), (1, 0, 0), (0, 1, 0), (1, 0, 0)]
LINKS = [(0, 0, 0.34), (0.30, 0, 0), (0.28, 0, 0),
         (0.10, 0, 0), (0.08, 0, 0), (0.12, 0, 0)]


def fk_dq(angles):
    q = dq_from_rt(AXES[0], angles[0], LINKS[0])
    for ax, ang, link in zip(AXES[1:], angles[1:], LINKS[1:]):
        q = dq_mul(q, dq_from_rt(ax, ang, link))
    return q


def fk_matrix(angles):
    M = matrix4_from_rt(AXES[0], angles[0], LINKS[0])
    for ax, ang, link in zip(AXES[1:], angles[1:], LINKS[1:]):
        M = M @ matrix4_from_rt(ax, ang, link)
    return M


def main() -> dict:
    rng = np.random.default_rng(42)
    configs = rng.uniform(-np.pi, np.pi, size=(2000, 6))

    max_pos_err = max_rot_err = 0.0
    for ang in configs:
        Mdq = dq_to_matrix4(fk_dq(ang))
        Mm = fk_matrix(ang)
        max_pos_err = max(max_pos_err,
                          float(np.max(np.abs(Mdq[:3, 3] - Mm[:3, 3]))))
        max_rot_err = max(max_rot_err,
                          float(np.max(np.abs(Mdq[:3, :3] - Mm[:3, :3]))))
    assert max_pos_err < 1e-12 and max_rot_err < 1e-12

    # Throughput: full FK evaluations per second (median of repeats).
    sample = configs[:200]
    fk_t = median_times({"dq": lambda: [fk_dq(a) for a in sample],
                         "m": lambda: [fk_matrix(a) for a in sample]}, repeats=5)
    t_dq, t_m = fk_t["dq"], fk_t["m"]

    # Drift: compose 1000 random small motions, no renormalisation,
    # vs renormalising every 50 steps.  Orthonormality error ||R^T R - I||_F.
    steps_dq = [dq_from_rt(rng.normal(size=3), rng.uniform(-0.05, 0.05),
                           rng.normal(scale=0.01, size=3))
                for _ in range(1000)]
    steps_m = [dq_to_matrix4(q) for q in steps_dq]

    def chain_dq(renorm_every=None):
        q = steps_dq[0]
        for i, s in enumerate(steps_dq[1:], 1):
            q = dq_mul(q, s)
            if renorm_every and i % renorm_every == 0:
                q = dq_normalize(q)
        R = dq_to_matrix4(q)[:3, :3]
        return float(np.linalg.norm(R.T @ R - np.eye(3)))

    def chain_m(renorm_every=None):
        M = steps_m[0]
        for i, s in enumerate(steps_m[1:], 1):
            M = M @ s
            if renorm_every and i % renorm_every == 0:
                U, _, Vt = np.linalg.svd(M[:3, :3])   # closest rotation
                M[:3, :3] = U @ Vt
        R = M[:3, :3]
        return float(np.linalg.norm(R.T @ R - np.eye(3)))

    drift = {
        "dq_no_renorm": chain_dq(),
        "dq_renorm_50": chain_dq(50),
        "matrix_no_renorm": chain_m(),
        "matrix_svd_50": chain_m(50),
    }
    # Cost of one renormalisation, DQ vs matrix SVD re-orthonormalisation.
    q0, M0 = steps_dq[0], steps_m[0].copy()
    def svd_once():
        U, _, Vt = np.linalg.svd(M0[:3, :3])
        return U @ Vt
    renorm_t = median_times(
        {"dq": lambda: [dq_normalize(q0) for _ in range(1000)],
         "svd": lambda: [svd_once() for _ in range(1000)]}, repeats=5)
    t_dq_renorm, t_svd = renorm_t["dq"] / 1000, renorm_t["svd"] / 1000

    result = {
        "configs_checked": 2000,
        "max_end_effector_pos_err_dq_vs_matrix": max_pos_err,
        "max_rotation_entry_err": max_rot_err,
        "fk_us_per_eval": {"dual_quaternion": t_dq / 200 * 1e6,
                           "matrix4x4": t_m / 200 * 1e6},
        "drift_1000_compositions_orthonormality_frobenius": drift,
        "renorm_us_each": {"dq_normalize": t_dq_renorm * 1e6,
                           "matrix_svd": t_svd * 1e6},
        "storage_floats_per_pose": {"dual_quaternion": 8, "matrix4x4": 16,
                                    "matrix3x4": 12},
    }
    print("== Demo1: 6-DOF FK, dual quaternion vs 4x4 matrix ==")
    print(f"2000 random configs: max |pos err| = {max_pos_err:.2e}, "
          f"max |R entry err| = {max_rot_err:.2e}")
    print(f"FK CPU time/eval: DQ {result['fk_us_per_eval']['dual_quaternion']:.1f} us"
          f" vs matrix {result['fk_us_per_eval']['matrix4x4']:.1f} us")
    print("orthonormality drift after 1000 compositions "
          f"||R^T R-I||_F: DQ raw {drift['dq_no_renorm']:.2e}, "
          f"DQ renorm/50 {drift['dq_renorm_50']:.2e}, "
          f"matrix raw {drift['matrix_no_renorm']:.2e}, "
          f"matrix SVD/50 {drift['matrix_svd_50']:.2e}")
    print(f"renormalise CPU cost: DQ {t_dq_renorm*1e6:.2f} us vs "
          f"matrix SVD {t_svd*1e6:.2f} us")
    print("storage: 8 floats/pose (DQ) vs 16 (4x4) / 12 (3x4)")
    return result


if __name__ == "__main__":
    main()
