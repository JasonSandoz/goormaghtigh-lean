"""Unit tests: dual machinery + each demo against closed-form truth."""
import math
import unittest

import numpy as np

from dual_geom import Dual, HyperDual, VD, dsin, dsqrt, dual2_grad_hess, vd_gradient
import demo1_implicit_normals as d1
import demo2_ray_implicit_newton as d2
import demo3_bezier_cad as d3
import demo4_csg_sensitivity as d4
import demo5_implicit_curvature as d5


class TestMachinery(unittest.TestCase):
    def test_scalar_dual(self):
        y = dsin(Dual(0.7, 1.0)) * Dual(0.7, 1.0) ** 2
        self.assertAlmostEqual(y.val, math.sin(0.7) * 0.49, places=14)
        self.assertAlmostEqual(
            y.der, math.cos(0.7) * 0.49 + math.sin(0.7) * 1.4, places=14)

    def test_hyperdual_second_derivative(self):
        x = HyperDual(0.7, 1.0, 1.0, 0.0)
        y = dsin(x) * x * x
        # f = x^2 sin x; f'' = 2 sin x + 4x cos x - x^2 sin x
        self.assertAlmostEqual(
            y.d12, 2 * math.sin(0.7) + 2.8 * math.cos(0.7)
            - 0.49 * math.sin(0.7), places=13)

    def test_vd_gradient_sphere(self):
        pts = np.array([[1.0, 2.0, 2.0], [-0.5, 0.25, 1.0]])
        vals, grad = vd_gradient(
            lambda p: p[0] ** 2 + p[1] ** 2 + p[2] ** 2 - 9.0, pts)
        np.testing.assert_allclose(vals, [0.0, -7.6875], atol=1e-14)
        np.testing.assert_allclose(grad, 2 * pts, atol=1e-14)

    def test_dual2_hessian_sphere_curvature(self):
        # f = |p|^2 - R^2 on sphere radius 2: kappa1 = kappa2 = 1/2.
        pts = np.array([[2.0, 0.0, 0.0], [0.0, 0.0, -2.0],
                        [2 / math.sqrt(3)] * 3])
        _, g, H = dual2_grad_hess(
            lambda p: p[0] ** 2 + p[1] ** 2 + p[2] ** 2 - 4.0, pts)
        np.testing.assert_allclose(H, 2 * np.eye(3)[None].repeat(3, 0),
                                   atol=1e-14)
        k = d5.principal_curvatures(g, H)
        np.testing.assert_allclose(k, 0.5, atol=1e-13)


class TestDemos(unittest.TestCase):
    def test_demo1_dual_exact_fd_not(self):
        r = d1.run(n=2000)
        for name in ("torus", "gyroid"):
            self.assertLess(r[name]["dual_max_grad_abs_err"], 1e-12)
            self.assertGreater(
                r[name]["fd"]["h=0.001"]["max_grad_abs_err"], 1e-7)

    def test_demo2_newton_dual_hits_exact(self):
        for y0, z0 in [(0.0, 0.0), (0.2, -0.2), (-0.15, 0.1)]:
            t, iters, evals, ok = d2.newton_dual(y0, z0)
            self.assertTrue(ok)
            self.assertAlmostEqual(t, d2.exact_t(y0, z0), places=11)
            self.assertEqual(evals, iters)  # 1 dual eval per step

    def test_demo3_bezier_exact(self):
        r = d3.run(n_curve=201, n_surf_side=9)
        self.assertLess(r["curve"]["hyperdual_max_curvature_err"], 1e-12)
        self.assertLess(r["surface"]["dual_max_partial_err"], 1e-12)
        self.assertGreater(r["curve"]["fd_max_curvature_err"], 1e-9)

    def test_demo4_sensitivity_and_tracking(self):
        r = d4.run(n=3000)
        self.assertLess(
            r["sensitivity_df_dr1_dual_vs_fd_max_abs_diff_smooth"], 1e-7)
        tr = r["surface_tracking"]["delta_r=0.01"]
        self.assertLess(tr["mean_abs_f_at_predicted_point"],
                        0.05 * tr["mean_abs_f_at_unmoved_point"])

    def test_demo5_curvature_exact(self):
        r = d5.run(n=1000)
        self.assertLess(r["dual2_max_curvature_err"], 1e-12)
        self.assertGreater(r["fd"]["h=0.001"]["max_curvature_err"],
                           100 * r["dual2_max_curvature_err"])


if __name__ == "__main__":
    unittest.main()
