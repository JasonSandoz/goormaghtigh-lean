"""Unit tests for the CS/AI demos.  Run: python3 -m unittest -v"""
import math
import unittest

from demo_pruning import (SignConstraint, check_certificate,
                          make_certificate, prune_class)
from demo_robotics import rodrigues
from dual_numbers import (Dual, DualQuaternion, exp_dual, gradient,
                          hessian, jvp, second_derivative, exp_hyper,
                          sin_dual)


class TestDualAD(unittest.TestCase):
    def test_eps_squared_zero(self):
        eps = Dual(0.0, 1.0)
        self.assertEqual(eps * eps, Dual(0.0, 0.0))

    def test_exact_derivative(self):
        val, der = jvp(lambda x: exp_dual(sin_dual(x)) * x ** 2, 1.3)
        self.assertAlmostEqual(
            der, math.exp(math.sin(1.3)) * (2.6 + 1.69 * math.cos(1.3)),
            places=12)

    def test_gradient_quadratic(self):
        grad = gradient(lambda v: v[0] ** 2 + 3 * v[0] * v[1] + v[1] ** 2,
                        [2.0, -1.0])
        self.assertEqual(grad, [1.0, 4.0])  # [2x+3y, 3x+2y] at (2,-1)

    def test_hyperdual_second_derivative(self):
        _, _, d2 = second_derivative(lambda t: exp_hyper(t) * t ** 3, 0.5)
        self.assertAlmostEqual(d2, math.exp(0.5) * 4.625, places=12)

    def test_hessian_symmetric(self):
        h = hessian(lambda v: v[0] ** 2 * v[1] + exp_hyper(v[0]) * v[1],
                    [0.3, 1.1])
        self.assertAlmostEqual(h[0][1], h[1][0], places=12)
        self.assertAlmostEqual(h[1][1], 0.0, places=12)


class TestPruning(unittest.TestCase):
    def test_killed_locked_open(self):
        killed = [SignConstraint(7, 1, -1), SignConstraint(13, -1, -1)]
        self.assertEqual(prune_class(killed), ("killed", set()))
        self.assertEqual(prune_class([SignConstraint(7, -1, -1)]),
                         ("locked", {1}))
        self.assertEqual(prune_class([SignConstraint(7, 1, 1)]),
                         ("open", {0, 1}))

    def test_certificate_roundtrip_and_tamper(self):
        cert = make_certificate(
            {"A": [SignConstraint(7, 1, -1), SignConstraint(13, -1, -1)]})
        self.assertTrue(check_certificate(cert)[0])
        cert["A"]["status"] = "open"
        self.assertFalse(check_certificate(cert)[0])


class TestDualQuaternion(unittest.TestCase):
    def test_matches_rodrigues(self):
        axis, angle, tr = (1.0, 2.0, 3.0), 0.7, (1.5, -2.0, 0.25)
        dq = DualQuaternion.from_rotation_translation(axis, angle, tr)
        point = (0.3, -1.2, 2.0)
        for g, e in zip(dq.transform_point(point),
                        rodrigues(axis, angle, tr, point)):
            self.assertAlmostEqual(g, e, places=12)

    def test_identity(self):
        dq = DualQuaternion.from_rotation_translation(
            (0.0, 0.0, 1.0), 0.0, (0.0, 0.0, 0.0))
        self.assertEqual(dq.transform_point((1.0, 2.0, 3.0)), (1.0, 2.0, 3.0))


if __name__ == "__main__":
    unittest.main()
