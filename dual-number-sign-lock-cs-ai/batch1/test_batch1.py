"""Accuracy-only unit tests (no timing assertions -- throttled CPU).

Run: python3 -m unittest -v   (from this folder)
These call the small-size paths directly, not the full benchmarks.
"""
import unittest

import numpy as np

import demo01_scalar_accuracy_sweep as d1
import demo02_jvp_many_outputs as d2
import demo03_gradient_scaling as d3
import demo04_hyperdual_hessian as d4
import demo05_mlp_gradient_check_training as d5
from common import Dual


class TestBatch1(unittest.TestCase):
    def test_demo1_dual_exact(self):
        for case in d1.CASES:
            got = case["f_dual"](Dual(case["x"], 1.0)).der
            self.assertAlmostEqual(got, case["fp"](case["x"]), places=12)

    def test_demo2_jvp(self):
        A, x, b, v = d2.make(16, 16)
        _, der = d2.jvp_dual_np(A, x, b, v)
        z = A @ x
        truth = ((1 - np.tanh(z + b) ** 2) + 0.1 * np.cos(z)) * (A @ v)
        self.assertLess(np.max(np.abs(der - truth)), 1e-12)

    def test_demo3_gradients(self):
        x = np.linspace(-0.9, 1.1, 8)
        truth = d3.grad_analytic(x)
        self.assertLess(np.max(np.abs(d3.grad_dual_python(x) - truth)), 1e-10)
        self.assertLess(np.max(np.abs(d3.grad_dual_numpy_batched(x) - truth)), 1e-10)
        self.assertGreater(np.max(np.abs(d3.grad_fd_batched(x) - truth)), 1e-5)

    def test_demo4_hessian(self):
        from common import hessian
        x = np.linspace(-0.9, 1.1, 4)
        H = np.array(hessian(d4.rosenbrock_generic, list(x)))
        self.assertLess(np.max(np.abs(H - d4.hessian_analytic(x))), 1e-10)

    def test_demo5_gradient_check(self):
        X, y = d5.make_data()
        theta = d5.pack(d5.init_params())
        g_dual = d5.grad_dual_numpy(theta, X, y)
        self.assertLess(np.max(np.abs(g_dual - d5.grad_reverse(theta, X, y))), 1e-12)
        self.assertGreater(
            np.max(np.abs(g_dual - d5.grad_reverse(theta, X, y, buggy=True))), 1e-3)


if __name__ == "__main__":
    unittest.main()
