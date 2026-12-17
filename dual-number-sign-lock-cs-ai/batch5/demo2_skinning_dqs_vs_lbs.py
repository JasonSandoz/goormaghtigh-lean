"""Demo 2 -- Graphics skinning: dual-quaternion skinning (DQS) vs linear
blend skinning (LBS), the "candy-wrapper" artifact.

Setup: a cylinder (forearm) along the x-axis.  Bone 0 is identity;
bone 1 twists about the x-axis by angle phi.  Vertices in the blend
zone carry weights (0.5, 0.5).  LBS averages the two 4x4 matrices --
the average of two rotations is not a rotation, so the cross-section
shrinks, collapsing to zero radius at phi = 180 degrees.  DQS averages
(sign-aligned) dual quaternions and renormalises, which is exactly
rigid, so the radius is preserved at every phi.

Metric: mean cross-section radius ratio r'/r of a 64-vertex ring, and
the implied cross-section area ratio (r'/r)^2 (volume proxy per unit
length).  Also a full-mesh check: 20k vertices, per-vertex DQS vs LBS
timing in vectorised NumPy, and max radius error.

Honest limits: DQS is not free -- it can bulge at joints with
translation, needs sign alignment per bone pair, and in a shader costs
more arithmetic per vertex than LBS matrix blending.  It wins on
rigidity/volume preservation, which is why games/film pipelines use it
for characters despite the cost.
"""
from __future__ import annotations

import numpy as np

from dq_lib import dq_blend, dq_from_rt, dq_to_matrix4, dq_transform_points, median_times


def ring(n=64, radius=0.05, x=0.0):
    a = np.linspace(0, 2 * np.pi, n, endpoint=False)
    return np.column_stack([np.full(n, x),
                            radius * np.cos(a), radius * np.sin(a)])


def main() -> dict:
    verts = ring()
    r0 = 0.05
    sweep = []
    print("== Demo2: DQS vs LBS candy-wrapper (50/50 blend, twist about x) ==")
    print(f"{'twist_deg':>9} {'LBS r/r0':>9} {'LBS area':>9} "
          f"{'DQS r/r0':>9} {'DQS area':>9}")
    for deg in [0, 30, 60, 90, 120, 150, 180]:
        phi = np.deg2rad(deg)
        q1 = dq_from_rt((1, 0, 0), phi, (0, 0, 0))
        q0 = dq_from_rt((1, 0, 0), 0.0, (0, 0, 0))
        # LBS: average matrices, apply.
        M = 0.5 * dq_to_matrix4(q0) + 0.5 * dq_to_matrix4(q1)
        lbs = verts @ M[:3, :3].T + M[:3, 3]
        # DQS: sign-aligned blend + renormalise, apply.
        dqs = dq_transform_points(dq_blend([q0, q1], [0.5, 0.5]), verts)
        r_lbs = float(np.mean(np.linalg.norm(lbs[:, 1:], axis=1))) / r0
        r_dqs = float(np.mean(np.linalg.norm(dqs[:, 1:], axis=1))) / r0
        sweep.append({"twist_deg": deg, "lbs_radius_ratio": r_lbs,
                      "lbs_area_ratio": r_lbs ** 2,
                      "dqs_radius_ratio": r_dqs,
                      "dqs_area_ratio": r_dqs ** 2})
        print(f"{deg:>9} {r_lbs:>9.4f} {r_lbs**2:>9.4f} "
              f"{r_dqs:>9.4f} {r_dqs**2:>9.4f}")
    # Analytic check: LBS radius ratio should be cos(phi/2).
    for row in sweep:
        assert abs(row["lbs_radius_ratio"]
                   - abs(np.cos(np.deg2rad(row["twist_deg"]) / 2))) < 1e-12
        assert abs(row["dqs_radius_ratio"] - 1.0) < 1e-12

    # Sign-lock failure mode: blending q with -q WITHOUT alignment = 0.
    q = dq_from_rt((1, 0, 0), 2.0, (0.1, 0, 0))
    naive_norm = float(np.linalg.norm(0.5 * q + 0.5 * (-q)))
    aligned = dq_blend([q, -q], [0.5, 0.5])
    aligned_err = float(np.max(np.abs(dq_to_matrix4(aligned)
                                      - dq_to_matrix4(q))))

    # Mesh-scale timing: 20k vertices, weights varying along x.
    rng = np.random.default_rng(1)
    N = 20_000
    ang = rng.uniform(0, 2 * np.pi, N)
    P = np.column_stack([rng.uniform(0, 0.3, N),
                         0.05 * np.cos(ang), 0.05 * np.sin(ang)])
    w = np.clip(P[:, 0] / 0.3, 0, 1)               # weight of bone 1
    phi = np.deg2rad(150)
    q1 = dq_from_rt((1, 0, 0), phi, (0, 0, 0))
    q0 = dq_from_rt((1, 0, 0), 0.0, (0, 0, 0))
    M0, M1 = dq_to_matrix4(q0), dq_to_matrix4(q1)

    def lbs_mesh():
        # Per-vertex blended matrix (vectorised): M_i = (1-w) M0 + w M1.
        R = (1 - w)[:, None, None] * M0[:3, :3] + w[:, None, None] * M1[:3, :3]
        return np.einsum("nij,nj->ni", R, P)

    def dqs_mesh():
        # Per-vertex blended DQ (vectorised), sign-aligned (dot > 0 here),
        # renormalised, then rotate+translate via extracted R_i, t_i.
        Q = (1 - w)[:, None] * q0 + w[:, None] * q1        # (N,8)
        qr, qd = Q[:, :4], Q[:, 4:]
        n = np.linalg.norm(qr, axis=1, keepdims=True)
        qr, qd = qr / n, qd / n
        qd = qd - qr * np.sum(qr * qd, axis=1, keepdims=True)
        # t_i = 2 * vec(qd * conj(qr))
        cw, cx, cy, cz = qr[:, 0], -qr[:, 1], -qr[:, 2], -qr[:, 3]
        dw, dx, dy, dz = qd[:, 0], qd[:, 1], qd[:, 2], qd[:, 3]
        t = 2.0 * np.column_stack([
            dw * cx + dx * cw + dy * cz - dz * cy,
            dw * cy - dx * cz + dy * cw + dz * cx,
            dw * cz + dx * cy - dy * cx + dz * cw])
        # rot = P + 2*cross(v, cross(v, P) + w*P), written out componentwise
        # (np.cross on (N,3) is notoriously slow; this is the same math a
        # shader would do).
        vx, vy, vz = qr[:, 1], qr[:, 2], qr[:, 3]
        px, py, pz = P[:, 0], P[:, 1], P[:, 2]
        cx = vy * pz - vz * py + qr[:, 0] * px
        cy = vz * px - vx * pz + qr[:, 0] * py
        cz = vx * py - vy * px + qr[:, 0] * pz
        rot = np.column_stack([px + 2.0 * (vy * cz - vz * cy),
                               py + 2.0 * (vz * cx - vx * cz),
                               pz + 2.0 * (vx * cy - vy * cx)])
        return rot + t

    lbs_out, dqs_out = lbs_mesh(), dqs_mesh()
    # Vectorised DQS must match per-vertex reference blend on a subset.
    for i in range(0, N, 4000):
        ref = dq_transform_points(
            dq_blend([q0, q1], [1 - w[i], w[i]]), P[i:i + 1])[0]
        assert np.max(np.abs(ref - dqs_out[i])) < 1e-12
    # Mid-blend vertices (w in [0.45, 0.55]) radius error.
    mid = (w > 0.45) & (w < 0.55)
    r_mid_lbs = float(np.mean(np.linalg.norm(lbs_out[mid][:, 1:], axis=1))) / r0
    r_mid_dqs = float(np.mean(np.linalg.norm(dqs_out[mid][:, 1:], axis=1))) / r0
    mesh_t = median_times({"lbs": lbs_mesh, "dqs": dqs_mesh}, repeats=7)
    t_lbs, t_dqs = mesh_t["lbs"], mesh_t["dqs"]

    result = {
        "sweep_5050_blend": sweep,
        "lbs_radius_ratio_matches_cos_phi_over_2": True,
        "sign_lock": {"naive_blend_q_with_minus_q_norm": naive_norm,
                      "aligned_blend_max_matrix_err_vs_q": aligned_err},
        "mesh_20000_vertices_twist150": {
            "mid_blend_radius_ratio": {"lbs": r_mid_lbs, "dqs": r_mid_dqs},
            "time_ms": {"lbs_numpy": t_lbs * 1e3, "dqs_numpy": t_dqs * 1e3},
        },
    }
    print(f"sign lock: naive 0.5q+0.5(-q) norm = {naive_norm:.1e} (collapse); "
          f"sign-aligned blend err vs q = {aligned_err:.2e}")
    print(f"20k-vertex mesh, twist 150deg: mid-blend radius ratio "
          f"LBS {r_mid_lbs:.4f} vs DQS {r_mid_dqs:.4f}; "
          f"CPU time LBS {t_lbs*1e3:.2f} ms vs DQS {t_dqs*1e3:.2f} ms (NumPy)")
    return result


if __name__ == "__main__":
    main()
