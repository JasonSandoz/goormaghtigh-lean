"""Demo 3 -- Pose interpolation: ScLERP (dual quaternion) vs decoupled
slerp+lerp vs naive matrix lerp.

Two keyframe poses of a robot end-effector / camera.  Three ways to
interpolate s in [0, 1]:
  * ScLERP: q0 (q0^-1 q1)^s -- constant screw motion (fixed axis,
    constant angular velocity, constant pitch).  Exactly rigid.
  * Decoupled: quaternion slerp for rotation + lerp for translation.
    Rigid, but the path is not a screw: the effective pitch varies and
    the origin path curves differently.
  * Matrix lerp: (1-s) M0 + s M1.  Not rigid at all in between
    (shrinking/shearing), the interpolation analogue of LBS collapse.

Metrics over 101 samples: max orthonormality error ||R^T R - I||_F,
max |det R - 1|, origin path length, angular-velocity variation
(std/mean of per-step rotation angle), pitch variation for ScLERP
(axial translation per radian, should be constant), and max deviation
of each method's origin path from the ScLERP path.

Honest note: decoupled slerp+lerp is what most animation systems use
and is often visually fine / artist-preferred; ScLERP's claim is
geometric (true screw motion, e.g. for robot trajectory generation and
hand-eye calibration), not that other paths look wrong.
"""
from __future__ import annotations

import numpy as np

from dq_lib import (dq_from_quat_t, dq_from_rt, dq_to_matrix4, dq_to_rt,
                    quat_from_axis_angle, sclerp)


def slerp_quat(qa, qb, s):
    if float(qa @ qb) < 0:
        qb = -qb                                    # sign lock, short arc
    dot = min(1.0, float(qa @ qb))
    if dot > 0.9995:
        q = qa + s * (qb - qa)
        return q / np.linalg.norm(q)
    th = np.arccos(dot)
    return (np.sin((1 - s) * th) * qa + np.sin(s * th) * qb) / np.sin(th)


def path_metrics(mats):
    """mats: list of 4x4. Returns rigidity + path statistics."""
    orth = max(float(np.linalg.norm(M[:3, :3].T @ M[:3, :3] - np.eye(3)))
               for M in mats)
    det = max(abs(float(np.linalg.det(M[:3, :3])) - 1.0) for M in mats)
    origins = np.array([M[:3, 3] for M in mats])
    path_len = float(np.sum(np.linalg.norm(np.diff(origins, axis=0), axis=1)))
    # Per-step rotation angle from R_i^T R_{i+1} (orthonormalised by polar
    # factor implicitly via trace clamp; for matrix lerp this is nominal).
    angs = []
    for A, B in zip(mats[:-1], mats[1:]):
        R = A[:3, :3].T @ B[:3, :3]
        angs.append(np.arccos(min(1.0, max(-1.0, (np.trace(R) - 1) / 2))))
    angs = np.array(angs)
    return {"max_orthonormality_err": orth, "max_abs_det_minus_1": det,
            "origin_path_length": path_len,
            "step_angle_mean_rad": float(np.mean(angs)),
            "step_angle_cv": float(np.std(angs) / np.mean(angs)),
            "origins": origins}


def main() -> dict:
    q0 = dq_from_rt((0, 0, 1), 0.0, (0.0, 0.0, 0.0))
    q1 = dq_from_rt((1, 2, 3), 2.4, (0.8, -0.5, 0.6))
    R0, t0 = dq_to_rt(q0)
    R1, t1 = dq_to_rt(q1)
    qa, qb = q0[:4], q1[:4]
    M0, M1 = dq_to_matrix4(q0), dq_to_matrix4(q1)
    ss = np.linspace(0, 1, 101)

    mats_sclerp = [dq_to_matrix4(sclerp(q0, q1, s)) for s in ss]
    mats_decoupled = [dq_to_matrix4(dq_from_quat_t(
        slerp_quat(qa, qb, s), (1 - s) * t0 + s * t1)) for s in ss]
    mats_lerp = [(1 - s) * M0 + s * M1 for s in ss]

    # Endpoints must match exactly for ScLERP / decoupled.
    for mats in (mats_sclerp, mats_decoupled):
        assert np.max(np.abs(mats[0] - M0)) < 1e-12
        assert np.max(np.abs(mats[-1] - M1)) < 1e-12

    methods = {}
    for name, mats in [("sclerp", mats_sclerp),
                       ("decoupled_slerp_lerp", mats_decoupled),
                       ("matrix_lerp", mats_lerp)]:
        m = path_metrics(mats)
        methods[name] = m

    ref = methods["sclerp"]["origins"]
    for name in methods:
        dev = np.linalg.norm(methods[name]["origins"] - ref, axis=1)
        methods[name]["max_origin_deviation_from_sclerp"] = float(np.max(dev))
        del methods[name]["origins"]

    # ScLERP pitch constancy: relative screw between consecutive samples
    # should have identical (theta, d) each step.
    from dq_lib import dq_inverse_unit, dq_mul, dq_screw_params
    poses = [sclerp(q0, q1, s) for s in ss]
    thetas, ds = [], []
    for a, b in zip(poses[:-1], poses[1:]):
        th, d, _, _ = dq_screw_params(dq_mul(dq_inverse_unit(a), b))
        thetas.append(th); ds.append(d)
    pitch = np.array(ds) / np.array(thetas)         # axial trans per radian

    result = {
        "keyframes": {"q0": "identity",
                      "q1": "axis (1,2,3), angle 2.4 rad, t (0.8,-0.5,0.6)"},
        "samples": 101,
        "methods": methods,
        "sclerp_step_theta_std": float(np.std(thetas)),
        "sclerp_pitch_mean_m_per_rad": float(np.mean(pitch)),
        "sclerp_pitch_std": float(np.std(pitch)),
    }
    print("== Demo3: ScLERP vs decoupled slerp+lerp vs matrix lerp ==")
    print(f"{'method':<24}{'orth err':>11}{'|det-1|':>11}"
          f"{'path len':>10}{'ang CV':>9}{'dev vs ScLERP':>15}")
    for name, m in methods.items():
        print(f"{name:<24}{m['max_orthonormality_err']:>11.2e}"
              f"{m['max_abs_det_minus_1']:>11.2e}"
              f"{m['origin_path_length']:>10.4f}"
              f"{m['step_angle_cv']:>9.2e}"
              f"{m['max_origin_deviation_from_sclerp']:>15.4f}")
    print(f"ScLERP pitch: mean {np.mean(pitch):.6f} m/rad, "
          f"std {np.std(pitch):.2e} (constant screw); "
          f"step theta std {np.std(thetas):.2e} rad")
    assert methods["sclerp"]["max_orthonormality_err"] < 1e-12
    assert methods["matrix_lerp"]["max_orthonormality_err"] > 0.1
    return result


if __name__ == "__main__":
    main()
