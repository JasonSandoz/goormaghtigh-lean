"""Unit tests for batch5.  Run: python3 -m unittest -v  (from batch5/)"""
import unittest

import numpy as np

from dq_lib import (dq_blend, dq_from_rt, dq_identity, dq_inverse_unit,
                    dq_mul, dq_normalize, dq_power, dq_screw_params,
                    dq_to_matrix4, dq_to_rt, dq_transform_points,
                    matrix4_from_rt, sclerp)
from demo1_fk_chain import fk_dq, fk_matrix
from demo5_differentiable_fk_jacobian import jacobian_analytic, jacobian_dual


class TestDualQuaternionLib(unittest.TestCase):
    def setUp(self):
        self.rng = np.random.default_rng(123)

    def random_q(self):
        return dq_from_rt(self.rng.normal(size=3),
                          self.rng.uniform(-3, 3),
                          self.rng.normal(size=3))

    def test_rt_roundtrip_vs_matrix(self):
        for _ in range(50):
            ax, ang, t = (self.rng.normal(size=3),
                          self.rng.uniform(-3, 3), self.rng.normal(size=3))
            q = dq_from_rt(ax, ang, t)
            self.assertTrue(np.allclose(dq_to_matrix4(q),
                                        matrix4_from_rt(ax, ang, t),
                                        atol=1e-12))

    def test_inverse_and_composition(self):
        for _ in range(50):
            q, r = self.random_q(), self.random_q()
            self.assertTrue(np.allclose(dq_mul(q, dq_inverse_unit(q)),
                                        dq_identity(), atol=1e-12))
            P = self.rng.normal(size=(20, 3))
            lhs = dq_transform_points(dq_mul(q, r), P)
            rhs = dq_transform_points(q, dq_transform_points(r, P))
            self.assertTrue(np.allclose(lhs, rhs, atol=1e-12))

    def test_sign_double_cover(self):
        q = self.random_q()
        self.assertTrue(np.allclose(dq_to_matrix4(q), dq_to_matrix4(-q),
                                    atol=1e-12))
        # Sign-aligned blend of q and -q is q, not zero.
        b = dq_blend([q, -q], [0.5, 0.5])
        self.assertTrue(np.allclose(dq_to_matrix4(b), dq_to_matrix4(q),
                                    atol=1e-12))

    def test_normalize_projects_to_unit(self):
        q = self.random_q() * 3.7 + 0.01
        u = dq_normalize(q)
        self.assertAlmostEqual(float(u[:4] @ u[:4]), 1.0, places=12)
        self.assertAlmostEqual(float(u[:4] @ u[4:]), 0.0, places=12)

    def test_screw_power_and_sclerp(self):
        for _ in range(50):
            q, r = self.random_q(), self.random_q()
            half = dq_power(q, 0.5)
            sq = dq_mul(half, half)
            self.assertTrue(np.allclose(dq_to_matrix4(sq), dq_to_matrix4(q),
                                        atol=1e-10))
            for s, expect in [(0.0, q), (1.0, r)]:
                self.assertTrue(np.allclose(
                    dq_to_matrix4(sclerp(q, r, s)), dq_to_matrix4(expect),
                    atol=1e-10))
            # Intermediate ScLERP pose is exactly rigid.
            R, _ = dq_to_rt(sclerp(q, r, 0.37))
            self.assertTrue(np.allclose(R.T @ R, np.eye(3), atol=1e-12))

    def test_pure_translation_screw(self):
        q = dq_from_rt((0, 0, 1), 0.0, (2.0, -1.0, 0.5))
        theta, d, axis, m = dq_screw_params(q)
        self.assertEqual(theta, 0.0)
        self.assertAlmostEqual(d, np.linalg.norm([2, -1, 0.5]), places=12)
        mid = sclerp(dq_identity(), q, 0.5)
        self.assertTrue(np.allclose(dq_to_rt(mid)[1],
                                    [1.0, -0.5, 0.25], atol=1e-12))


class TestDemos(unittest.TestCase):
    def test_fk_dq_matches_matrix(self):
        rng = np.random.default_rng(5)
        for _ in range(50):
            ang = rng.uniform(-np.pi, np.pi, 6)
            self.assertTrue(np.allclose(dq_to_matrix4(fk_dq(ang)),
                                        fk_matrix(ang), atol=1e-12))

    def test_dual_jacobian_matches_analytic(self):
        rng = np.random.default_rng(6)
        for _ in range(10):
            ang = rng.uniform(-1.5, 1.5, 6)
            self.assertTrue(np.allclose(jacobian_dual(ang),
                                        jacobian_analytic(ang), atol=1e-12))


if __name__ == "__main__":
    unittest.main()
