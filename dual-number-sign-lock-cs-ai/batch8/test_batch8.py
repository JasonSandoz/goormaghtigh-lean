"""Unit tests for batch8 finance dual demos (fast subset)."""
import unittest

import numpy as np

from demo3_bond_risk import bond_analytic, bond_price, key_rate_dv01s
from finance import (Dual, HyperDual2, bs_dual_np, bs_greeks_analytic,
                     bs_price, digital_call_delta)


class TestGreeks(unittest.TestCase):
    def test_dual_greeks_match_analytic(self):
        S, K, T, r, sig = 90.0, 110.0, 0.5, 0.03, 0.35
        truth = bs_greeks_analytic(S, K, T, r, sig, "put")
        self.assertAlmostEqual(
            bs_price(Dual(S, 1), K, T, r, sig, "put").der,
            truth["delta"], places=12)
        self.assertAlmostEqual(
            bs_price(S, K, T, r, Dual(sig, 1), "put").der,
            truth["vega"], places=10)
        self.assertAlmostEqual(
            bs_price(HyperDual2(S, 1, 1), K, T, r, sig, "put").d12,
            truth["gamma"], places=12)

    def test_vectorised_dual_matches_scalar(self):
        S = np.array([80.0, 100.0, 130.0])
        price, delta = bs_dual_np(S, 100.0, 1.0, 0.05, 0.2, seed="S")
        for i, s in enumerate(S):
            y = bs_price(Dual(float(s), 1), 100.0, 1.0, 0.05, 0.2)
            self.assertAlmostEqual(price[i], y.val, places=12)
            self.assertAlmostEqual(delta[i], y.der, places=12)

    def test_put_call_parity_dual(self):
        # delta_call - delta_put = 1 exactly through dual arithmetic
        dc = bs_price(Dual(100.0, 1), 95.0, 0.75, 0.04, 0.25, "call").der
        dp = bs_price(Dual(100.0, 1), 95.0, 0.75, 0.04, 0.25, "put").der
        self.assertAlmostEqual(dc - dp, 1.0, places=13)


class TestBondRisk(unittest.TestCase):
    def test_dv01_convexity(self):
        price, dpdy, d2 = bond_analytic(0.045)
        self.assertAlmostEqual(bond_price(Dual(0.045, 1)).der, dpdy, places=9)
        self.assertAlmostEqual(
            bond_price(HyperDual2(0.045, 1, 1)).d12, d2, places=7)

    def test_key_rate_sum_is_parallel(self):
        times = [1.0, 5.0, 10.0]
        rates = [0.03, 0.04, 0.045]
        cfs = [2.0, 2.0, 102.0]
        _, dv01s = key_rate_dv01s(rates, cfs, times)
        # parallel shift derivative via one dual seeded on all rates
        from finance import exp_dual
        total = Dual(0.0, 0.0)
        for r, c, t in zip(rates, cfs, times):
            total = total + c * exp_dual(-Dual(r, 1.0) * t)
        self.assertAlmostEqual(sum(dv01s), total.der * 1e-4, places=12)


class TestDigitalLimitation(unittest.TestCase):
    def test_pathwise_digital_is_zero_but_true_delta_is_not(self):
        # The documented failure mode: payoff derivative 0 a.e.
        self.assertGreater(digital_call_delta(100, 100, 1, 0.05, 0.2), 0.01)


if __name__ == "__main__":
    unittest.main()
