"""Unit tests for batch 3 (fast; no full demos).  python3 -m unittest -v"""
import math
import unittest

import numpy as np

from hyperdual import (HyperDual, bilinear_form, exp_h, hessian_and_grad,
                       hessian_diag, hvp, log_h, quadratic_form, sigmoid_h,
                       sin_h, tanh_h)
from problems import (make_logistic, rosenbrock_grad, rosenbrock_h,
                      rosenbrock_hess)


class TestHyperDual(unittest.TestCase):
    def test_second_derivative_scalar(self):
        # f(x)=exp(sin x), f'' = exp(sin x)(cos^2 x - sin x)
        x = 0.7
        y = exp_h(sin_h(HyperDual(x, 1.0, 1.0)))
        self.assertAlmostEqual(y.val, math.exp(math.sin(x)), places=14)
        self.assertAlmostEqual(y.d1, math.exp(math.sin(x)) * math.cos(x), places=14)
        self.assertAlmostEqual(
            y.d12, math.exp(math.sin(x)) * (math.cos(x) ** 2 - math.sin(x)),
            places=13)

    def test_ops(self):
        # f(x) = log(x^2+1) + tanh(x) + sigmoid(x); FD check at loose tol
        def f_h(xs):
            return log_h(xs[0] ** 2 + 1.0) + tanh_h(xs[0]) + sigmoid_h(xs[0])

        def f(x):
            return math.log(x * x + 1) + math.tanh(x) + 1 / (1 + math.exp(-x))

        _, g, H, passes = hessian_and_grad(f_h, [0.4])
        h = 1e-5
        self.assertEqual(passes, 1)
        self.assertAlmostEqual(g[0], (f(0.4 + h) - f(0.4 - h)) / (2 * h), places=7)
        self.assertAlmostEqual(
            H[0, 0], (f(0.4 + h) - 2 * f(0.4) + f(0.4 - h)) / h ** 2, places=4)

    def test_division_and_pow(self):
        # f(x,y) = x^3 / y ; Hessian known in closed form
        def f_h(xs):
            return xs[0] ** 3 / xs[1]

        _, _, H, _ = hessian_and_grad(f_h, [2.0, 4.0])
        # f_xx = 6x/y = 3 ; f_xy = -3x^2/y^2 = -0.75 ; f_yy = 2x^3/y^3 = 0.25
        np.testing.assert_allclose(H, [[3.0, -0.75], [-0.75, 0.25]], atol=1e-13)

    def test_rosenbrock_hessian_grad(self):
        rng = np.random.default_rng(0)
        x = rng.standard_normal(6)
        _, g, H, passes = hessian_and_grad(rosenbrock_h, x)
        self.assertEqual(passes, 21)
        np.testing.assert_allclose(g, rosenbrock_grad(x), atol=1e-12)
        np.testing.assert_allclose(H, rosenbrock_hess(x), atol=1e-11)

    def test_quadratic_bilinear_hvp_diag(self):
        prob = make_logistic(n_samples=50, d=4, seed=1, l2=1.0)
        w = np.random.default_rng(0).standard_normal(prob["m"]) * 0.5
        H = prob["hess"](w)
        u = np.random.default_rng(1).standard_normal(prob["m"])
        v = np.random.default_rng(2).standard_normal(prob["m"])
        _, uhv = bilinear_form(prob["f_h"], w, u, v)
        self.assertAlmostEqual(uhv, float(u @ H @ v), places=12)
        _, gv, vhv = quadratic_form(prob["f_h"], w, v)
        self.assertAlmostEqual(vhv, float(v @ H @ v), places=12)
        self.assertAlmostEqual(gv, float(prob["grad"](w) @ v), places=12)
        np.testing.assert_allclose(hvp(prob["f_h"], w, v), H @ v, atol=1e-12)
        _, _, diag = hessian_diag(prob["f_h"], w)
        np.testing.assert_allclose(diag, np.diag(H), atol=1e-12)

    def test_lanczos_top(self):
        from demo3_hvp_sharpness import lanczos_top
        A = np.diag([1.0, 2.0, 5.0])
        lam, v, k = lanczos_top(lambda u: A @ u, 3, iters=3)
        self.assertAlmostEqual(lam, 5.0, places=10)
        self.assertAlmostEqual(abs(v[2]), 1.0, places=10)


if __name__ == "__main__":
    unittest.main()
