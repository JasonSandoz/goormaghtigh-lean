"""Demo 3 -- dual quaternions in robotics / graphics.

qr + eps*qd encodes rotation and translation in one algebra (screw
motion); composition of rigid transforms is one dual-quaternion product.
Checked against an independent Rodrigues rotation-matrix computation.
"""
import math

from dual_numbers import DualQuaternion


def rodrigues(axis, angle, translation, point):
    norm = math.sqrt(sum(a * a for a in axis))
    x, y, z = (a / norm for a in axis)
    c, s, t = math.cos(angle), math.sin(angle), 1 - math.cos(angle)
    r = [
        [t * x * x + c, t * x * y - s * z, t * x * z + s * y],
        [t * x * y + s * z, t * y * y + c, t * y * z - s * x],
        [t * x * z - s * y, t * y * z + s * x, t * z * z + c],
    ]
    return tuple(sum(r[i][j] * point[j] for j in range(3)) + translation[i]
                 for i in range(3))


def main():
    axis, angle, translation = (1.0, 2.0, 3.0), 0.7, (1.5, -2.0, 0.25)
    dq = DualQuaternion.from_rotation_translation(axis, angle, translation)
    point = (0.3, -1.2, 2.0)

    got = dq.transform_point(point)
    expected = rodrigues(axis, angle, translation, point)
    print("dual-quaternion transform:", tuple(round(v, 12) for v in got))
    print("Rodrigues matrix transform:", tuple(round(v, 12) for v in expected))
    assert all(abs(g - e) < 1e-12 for g, e in zip(got, expected))

    print("\n== Composition: two screws = one product ==")
    dq2 = DualQuaternion.from_rotation_translation(
        (0.0, 0.0, 1.0), -0.4, (0.0, 1.0, 1.0))
    composed = (dq2 * dq).transform_point(point)
    sequential = dq2.transform_point(dq.transform_point(point))
    print("composed  :", tuple(round(v, 12) for v in composed))
    print("sequential:", tuple(round(v, 12) for v in sequential))
    assert all(abs(g - e) < 1e-12 for g, e in zip(composed, sequential))
    print("\nAll robotics checks passed.")


if __name__ == "__main__":
    main()
