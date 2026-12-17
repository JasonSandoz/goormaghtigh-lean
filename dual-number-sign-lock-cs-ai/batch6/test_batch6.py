"""Unit tests: quotient condition is sound (never prunes a true hit)
and each demo's pruned result equals brute force on small instances."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import demo1_signlock_pell_orbit as d1
import demo2_abstract_interpretation as d2
import demo3_xor_parity_sat as d3
import demo4_modular_sieve_repunit as d4
import demo5_state_abstraction_planning as d5


class TestBatch6(unittest.TestCase):
    def test_demo1_quotient_identity(self):
        # U_k mod D == u0*T^k mod D exactly (dual-number quotient identity)
        for D, T, W, u0, v0 in d1.CLASSES[:12]:
            for k in (0, 1, 2, 5, 17):
                U, _ = d1.pair_pow(u0, v0, T, W, D, k)
                self.assertEqual(U % D, u0 * pow(T, k, D) % D)

    def test_demo1_methods_agree(self):
        self.assertEqual(d1.method_exact()[0], d1.method_quotient()[0])
        self.assertEqual(d1.method_exact()[0], d1.method_mod_recurrence())

    def test_demo2_abstract_sound(self):
        for target in d2.REACHABLE_TARGETS + d2.UNREACHABLE_TARGETS:
            _, sols_c = d2.search(target, None)
            for m in (3, 11):
                _, sols_a = d2.search(target, m)
                self.assertEqual(sols_c, sols_a)

    def test_demo3_parity_prop_sound(self):
        for seed in range(3):
            clauses, xors = d3.make_instance(seed)
            self.assertEqual(d3.solve(clauses, xors, False)[1],
                             d3.solve(clauses, xors, True)[1])

    def test_demo4_sieve_sound_small(self):
        # every true repunit square passes all quotient tables
        for a, M in [(3, 5), (7, 4)]:
            for q in d4.PRIMES:
                self.assertTrue(d4.TABLES[q][M][a % q])
        self.assertEqual(d4.brute()[0], d4.sieve_table()[0])

    def test_demo5_abstraction_exact(self):
        for seed in range(3):
            m = d5.make_map(seed)
            self.assertEqual(d5.bfs(m, False)[1], d5.bfs(m, True)[1])


if __name__ == "__main__":
    unittest.main()
