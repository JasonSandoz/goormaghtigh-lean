"""Unit tests for batch10.  Assertions are on deterministic quantities
(iterations, errors, box counts) -- never on wall time, which is noisy
on this shared VM.  Run: python3 -m unittest -v
"""
import math
import unittest

import demo1_newton_scalar as d1
import demo2_newton_system as d2
import demo3_interval_newton as d3
import demo4_differentiable_root as d4
import demo5_halley_hyperdual as d5


class TestDemo1(unittest.TestCase):
    def test_dual_matches_analytic_iterations(self):
        for name, f, fp, x0, root in d1.PROBLEMS:
            rd = d1.newton(f, fp, x0, "dual")
            ra = d1.newton(f, fp, x0, "analytic")
            self.assertEqual(rd["iterations"], ra["iterations"], name)
            self.assertAlmostEqual(rd["root"], root, places=13, msg=name)

    def test_secant_needs_more_iterations(self):
        tot = {m: sum(d1.newton(f, fp, x0, m)["iterations"]
                      for _, f, fp, x0, _ in d1.PROBLEMS)
               for m in ("dual", "secant")}
        self.assertGreater(tot["secant"], tot["dual"])


class TestDemo2(unittest.TestCase):
    def test_dual_jacobian_exact_fd_not(self):
        n = 6
        F = d2.make_F(n)
        probe = [0.3 + 0.1 * i for i in range(n)]
        Jt = d2.jac_analytic(probe)
        err = lambda J: max(abs(J[i][j] - Jt[i][j])
                            for i in range(n) for j in range(n))
        self.assertLess(err(d2.jac_dual(F, probe)), 1e-14)
        self.assertGreater(err(d2.jac_fd(F, probe)), 1e-8)

    def test_newton_system_converges_all_methods(self):
        for method in ("dual", "fd", "analytic"):
            r = d2.newton_system(8, method)
            self.assertLess(r["error"], 1e-12, method)
            self.assertLess(r["residual"], 1e-12, method)


class TestDemo3(unittest.TestCase):
    def test_interval_dual_encloses_value_and_derivative(self):
        # f(x)=x^3-2x-5 on [2,2.2]: f' = 3x^2-2 in [10, 12.52]
        y = d3.PROBLEMS[0][1](d3.IDual(d3.Interval(2.0, 2.2),
                                       d3.Interval(1.0, 1.0)))
        self.assertLessEqual(y.der.lo, 10.0)
        self.assertGreaterEqual(y.der.hi, 12.52 - 1e-12)
        self.assertLessEqual(y.val.lo, -1.0)          # f(2) = -1
        self.assertGreaterEqual(y.val.hi, 2.2 ** 3 - 2 * 2.2 - 5 - 1e-12)

    def test_interval_newton_finds_all_roots_fewer_boxes(self):
        for name, f_id, f_float, box, known in d3.PROBLEMS:
            roots, certified, st = d3.interval_newton(f_id, f_float, box)
            clusters, stb = d3.exclusion_bisection(f_id, box)
            self.assertEqual(len(roots), len(known), name)
            for k in known:
                self.assertTrue(
                    any(r.lo - 1e-9 <= k <= r.hi + 1e-9 for r in roots),
                    f"{name}: root {k} not enclosed")
            self.assertLess(st["boxes"], stb["boxes"], name)
            # All but possibly a boundary root are certified unique.
            self.assertGreaterEqual(certified, len(known) - 1, name)


class TestDemo4(unittest.TestCase):
    def test_implicit_matches_analytic_truth(self):
        x, dx, _ = d4.implicit_scalar(1.0)
        truth = -x / (3 * x ** 2 + 1.0)
        self.assertAlmostEqual(dx, truth, places=14)

    def test_unrolled_derivative_lags_root(self):
        x, dx, _ = d4.implicit_scalar(1.0)
        xk, dxk, _ = d4.unrolled_scalar(1.0, fixed_iters=5)
        self.assertLess(abs(xk - x), 1e-14)        # root converged...
        self.assertGreater(abs(dxk - dx), 1e-13)   # ...derivative not yet

    def test_system_implicit_vs_fd(self):
        z, dz, _ = d4.implicit_system(0.3)
        h = 1e-6
        zp, _ = d4.solve_system(0.3 + h)
        zm, _ = d4.solve_system(0.3 - h)
        for a, b, c in zip(dz, zp, zm):
            self.assertAlmostEqual(a, (b - c) / (2 * h), places=8)


class TestDemo5(unittest.TestCase):
    def test_halley_fewer_iterations_than_newton(self):
        tot = {m: sum(d5.solve(f, fp, x0, m)["iterations"]
                      for _, f, fp, x0, _ in d5.PROBLEMS)
               for m in ("newton_dual", "halley_hyper")}
        self.assertLess(tot["halley_hyper"], tot["newton_dual"])

    def test_all_methods_reach_root(self):
        for name, f, fp, x0, root in d5.PROBLEMS:
            for method in d5.METHODS:
                r = d5.solve(f, fp, x0, method)
                self.assertAlmostEqual(r["root"], root, places=13,
                                       msg=f"{name}/{method}")


if __name__ == "__main__":
    unittest.main()
