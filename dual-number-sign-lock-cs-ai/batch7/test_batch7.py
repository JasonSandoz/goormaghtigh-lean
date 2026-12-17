"""Unit tests for batch7. Run: python3 -m unittest -v (from this folder)."""
import math
import unittest

import demo1_oscillator as d1
import demo2_projectile_drag as d2
import demo3_lorenz_chaos as d3
import demo4_sir_epidemic as d4
import demo5_neural_ode_fit as d5


class TestBatch7(unittest.TestCase):
    def test_oscillator_matches_analytic(self):
        r = d1.run()
        self.assertLess(r["zeta"]["dual_err_vs_analytic"], 1e-7)
        self.assertLess(r["omega"]["dual_err_vs_analytic"], 1e-7)
        # FD of the same RK4 map converges toward the dual value.
        self.assertLess(r["zeta"]["fd_err_vs_dual"]["central_h1e-06"], 1e-6)

    def test_projectile_nodrag_anchor(self):
        r = d2.run()
        self.assertLess(r["nodrag_check"]["dy_err"], 1e-8)
        self.assertLess(r["c"]["best_fd_err_vs_dual"], 1e-6)
        self.assertLess(r["c"]["dy_dparam_dual"], 0)  # more drag -> lower y(T)

    def test_lorenz_tangent_grows_and_matches_variational(self):
        r = d3.run()
        norms = [r["horizons"][t]["tangent_norm_dual"] for t in ("1.0", "2.0", "5.0", "10.0")]
        self.assertTrue(all(b > a for a, b in zip(norms, norms[1:])))
        self.assertLess(r["horizons"]["1.0"]["dual_vs_variational_rel_err"], 1e-6)

    def test_sir_final_size_and_peak(self):
        r = d4.run()
        self.assertLess(r["beta"]["dR_err_vs_analytic"], 5e-5)
        self.assertLess(r["gamma"]["dR_err_vs_analytic"], 5e-5)
        self.assertGreater(r["beta"]["dpeak_dparam_dual_at_argmax_step"], 0)
        self.assertLess(r["gamma"]["dpeak_dparam_dual_at_argmax_step"], 0)
        self.assertAlmostEqual(
            r["beta"]["dpeak_dparam_dual_at_argmax_step"],
            r["beta"]["dpeak_dparam_central_fd_h1e-6"], delta=1e-4)

    def test_pendulum_fit_recovers_g(self):
        r = d5.run()
        self.assertLess(r["noiseless"]["dual"]["g_err"], 1e-8)
        self.assertLess(r["noise_sigma_1e-3"]["dual"]["g_err"], 0.05)
        self.assertTrue(math.isfinite(r["jacobian_cost"]["dual_over_float"]))


if __name__ == "__main__":
    unittest.main()
