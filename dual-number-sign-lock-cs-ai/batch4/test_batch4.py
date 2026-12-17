"""Unit tests for Batch 4 (fast checks only; full demos run via run_all.py).

Run: python3 -m unittest -v
"""
import math
import unittest

import numpy as np

import demo1_gd_exact_vs_fd as d1
import demo2_mlp_training as d2
import demo3_newton_hyperdual as d3
import demo4_hessian_vector as d4
import demo5_hypergradient as d5


class TestBatch4(unittest.TestCase):
    def test_demo1_dual_grad_exact_with_offset(self):
        _, loss_dual = d1.make_loss(1e8)
        from dual_ml_common import gradient
        g = np.array(gradient(loss_dual, list(d1.X0)))
        self.assertLess(np.max(np.abs(g - d1.true_grad(d1.X0))), 1e-12)

    def test_demo2_dual_grad_matches_backprop(self):
        err = np.max(np.abs(d2.grad_dual(d2.P0) - d2.grad_backprop(d2.P0)))
        self.assertLess(err, 1e-12)

    def test_demo3_hyperdual_hessian_exact(self):
        w0 = np.zeros(d3.P)
        err = np.max(np.abs(d3.hess_hyper(w0) - d3.hess_np(w0)))
        self.assertLess(err, 1e-12)

    def test_demo4_hvp_exact(self):
        rng = np.random.default_rng(0)
        x = rng.normal(size=8)
        v = rng.normal(size=8)
        err = np.max(np.abs(d4.hvp_dual(d4.rosen_grad_dual, x, v)
                            - d4.rosen_hess_float(x) @ v))
        self.assertLess(err, 1e-9)

    def test_demo5_hypergradient_matches_fd(self):
        theta = math.log(0.01)
        val, hyper = d5.val_loss_and_hypergrad(theta)
        self.assertAlmostEqual(val, d5.val_loss_float(theta), places=10)
        h = 1e-4
        fd = (d5.val_loss_float(theta + h)
              - d5.val_loss_float(theta - h)) / (2 * h)
        self.assertLess(abs(fd - hyper), 1e-5)


if __name__ == "__main__":
    unittest.main()
