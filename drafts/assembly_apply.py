#!/usr/bin/env python3
"""Apply BridgeInputs fields 6 -> 7 -> 4 patch to h2_spectral_bridge_full.lean.

Source spec: drafts/assembly_fields_6_7_4.patch.txt (UNCHECKED patch text).
Count-asserted, atomic: every anchor must occur exactly once in the
pre-state for the requested step; any drift or partial prior application
aborts with no write. Default is dry-run; --apply writes.

Usage:
  python3 drafts/assembly_apply.py [--step 6|7|4|all] [--target PATH]
                                   [--apply] [--self-test]

Steps must run in order 6,7,4 with a Lean check per step (main-held;
this generator runs no Lean). --step all exists for dry-run preview /
self-test only and refuses --apply unless --allow-all-apply is given
(recorded deviation: one EXIT:0 covering all three deletions).
Acceptance per step (main): EXIT:0 log+sha, axioms subset of
{propext, Classical.choice, Quot.sound}, fields 10->9->8->7.
Step 4 precondition: h2_y_mod4_eq2_kill.olean built (checked on GHA
50852376977); kill #print axioms rides import, strip in LTS copy only.
Credit: Gemini (Google) Neon High; spectral OpenAI openai/math
d8a83e95f278 + Tariolle arXiv:2612.26449. Pays zero math debt; H2 open.
"""
import argparse, hashlib, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TARGET = ROOT / "h2_spectral_bridge_full.lean"
FIELDS = ["hg", "closed_small_assembly", "pronic_large_t", "closed_mod4",
          "closed_small_t", "prime_factor", "exists_prime_two_mod_three",
          "curve_A", "curve_B", "curve_B_small"]

PRIME_BODY = '''
private lemma prime_dvd_x2x1 (x p : ℕ) (hp : p.Prime)
    (h : p ∣ x ^ 2 + x + 1) : p = 3 ∨ p % 3 = 1 := by
  have := Fact.mk hp
  by_contra hcon
  rw [not_or] at hcon
  obtain ⟨h3, h1⟩ := hcon
  have h2 : p % 3 = 2 := by
    have hlt := Nat.mod_lt p (show 3 > 0 by norm_num)
    interval_cases hr : p % 3
    · exfalso
      have h3p : 3 ∣ p := Nat.dvd_of_mod_eq_zero hr
      exact h3 ((Nat.prime_dvd_prime_iff_eq (by norm_num) hp).mp h3p).symm
    · exact absurd rfl h1
    · rfl
  have hx : (x : ZMod p) ^ 2 + x + 1 = 0 := by
    have := (ZMod.natCast_eq_zero_iff (x ^ 2 + x + 1) p).mpr h
    push_cast at this
    exact this
  have hx3 : (x : ZMod p) ^ 3 = 1 := by
    have e : (x : ZMod p) ^ 3 - 1 =
        ((x : ZMod p) - 1) * ((x : ZMod p) ^ 2 + x + 1) := by ring
    rw [hx, mul_zero] at e
    exact sub_eq_zero.mp e
  have hx0 : (x : ZMod p) ≠ 0 := by
    intro h0
    rw [h0] at hx
    simp at hx
  have hferm := ZMod.pow_card_sub_one_eq_one hx0
  obtain ⟨k, hk⟩ : ∃ k, p - 1 = 3 * k + 1 := ⟨p / 3, by omega⟩
  rw [hk, pow_succ, pow_mul, hx3, one_pow, one_mul] at hferm
  rw [hferm] at hx
  have h3z : ((3 : ℕ) : ZMod p) = 0 := by
    rw [← hx]
    norm_num
  rw [ZMod.natCast_eq_zero_iff] at h3z
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3z)

theorem prime_factor_of_rawSol (s : RawSol) (p : ℕ) (hp : p.Prime)
    (h : p ∣ s.x ^ 2 + s.x + 1) : p = 3 ∨ p % 3 = 1 :=
  prime_dvd_x2x1 s.x p hp h
'''

EXISTS_BODY = '''
theorem exists_prime_two_mod_three (n : ℕ) (hn : 1 < n)
    (h3 : n % 3 = 2) :
    ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2 := by
  induction n using Nat.recOnMul with
  | zero => omega
  | one => omega
  | prime p hp =>
    exact ⟨p, hp, dvd_refl p, h3⟩
  | mul a b iha ihb =>
    have hab : (a % 3) * (b % 3) % 3 = 2 := by
      rw [← Nat.mul_mod]
      exact h3
    have ha3 : a % 3 = 0 ∨ a % 3 = 1 ∨ a % 3 = 2 := by omega
    have hb3 : b % 3 = 0 ∨ b % 3 = 1 ∨ b % 3 = 2 := by omega
    rcases ha3 with ha | ha | ha <;> rcases hb3 with hb | hb | hb <;>
      simp [ha, hb] at hab
    · obtain ⟨p, hp, hpd, hp3⟩ := ihb (by omega) hb
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_left b a), hp3⟩
    · obtain ⟨p, hp, hpd, hp3⟩ := iha (by omega) ha
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_right a b), hp3⟩
'''

CLOSED_BODY = '''
/-- closed_mod4 discharged: kill theorem (repunit form) +
`repunit_sum_eq_of_rawSol` conversion. Kill `repunit` unfolds to
the identical Finset sum, so the sum-form equation is defeq to
`hsol`'s type. hy_even unused (kill derives Even from hmod4). -/
theorem closed_mod4_of_rawSol (s : RawSol)
    (hmod4 : s.y % 4 = 2) : False :=
  GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible
    s.hy hmod4 (by omega : 2 ≤ s.t)
    (repunit_sum_eq_of_rawSol s (2 * s.t) rfl)
'''

# (old, new) pairs per step; each old must occur exactly once pre-step.
STEPS = {
    "6": [
        ("import Mathlib.Data.Nat.Factorization.Basic\n"
         "import Mathlib.FieldTheory.IsAlgClosed.Basic\n",
         "import Mathlib.Data.Nat.Factorization.Basic\n"
         "import Mathlib.Data.ZMod.Basic\n"
         "import Mathlib.FieldTheory.Finite.Basic\n"
         "import Mathlib.Tactic.NormNum.Prime\n"
         "import Mathlib.FieldTheory.IsAlgClosed.Basic\n"),
        ("   1056, 1260, 1332, 1560, 1640, 1892, 1980]\n",
         "   1056, 1260, 1332, 1560, 1640, 1892, 1980]\n" + PRIME_BODY),
        ("""  /-- Prime-factor condition on N = x^2+x+1: every prime divisor
  is 3 or ≡ 1 (mod 3). Proved in lab/tree/R1.H2.R1.lean
  reduction (x^3 ≡ 1 mod p, Fermat); restated here in RawSol
  form. Used only for the y % 12 = 4 exclusion. -/
  prime_factor : ∀ s : RawSol, ∀ p : ℕ, p.Prime →
    p ∣ s.x ^ 2 + s.x + 1 → p = 3 ∨ p % 3 = 1
""", ""),
        ("  rcases H.prime_factor s p hp hpN with h | h <;> omega\n",
         "  rcases prime_factor_of_rawSol s p hp hpN with h | h <;> omega\n"),
    ],
    "7": [
        ("import Mathlib.Data.Nat.Factorization.Basic\n",
         "import Mathlib.Data.Nat.Factorization.Basic\n"
         "import Mathlib.Data.Nat.Factorization.Induction\n"),
        ("  prime_dvd_x2x1 s.x p hp h\n",
         "  prime_dvd_x2x1 s.x p hp h\n" + EXISTS_BODY),
        ("""  /-- A number ≡ 2 (mod 3), > 1, has a prime factor ≡ 2 (mod 3)
  (product of residues: 0 impossible, 1s multiply to 1).
  Elementary; prove at integration or import from repo. -/
  exists_prime_two_mod_three : ∀ n : ℕ, 1 < n → n % 3 = 2 →
    ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2
""", ""),
        ("theorem not_mod12_four (H : BridgeInputs) (s : RawSol) :\n",
         "theorem not_mod12_four (s : RawSol) :\n"),
        ("    H.exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)\n",
         "    exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)\n"),
        ("  have hne4 : s.y % 12 ≠ 4 := not_mod12_four H s\n",
         "  have hne4 : s.y % 12 ≠ 4 := not_mod12_four s\n"),
    ],
    "4": [
        ("import h2_t20_t21_finite\nimport h2_t22_y4096_ext\n",
         "import h2_t20_t21_finite\nimport h2_t22_y4096_ext\n"
         "import h2_y_mod4_eq2_kill\n"),
        ("/-- Log split for the t=22 dispatch:",
         CLOSED_BODY.lstrip("\n") + "\n/-- Log split for the t=22 dispatch:"),
        ("""  /-- Closed region: y ≡ 2 (mod 4), all t. Repo:
  h2_y_mod4_eq2_kill.lean. -/
  closed_mod4 : ∀ s : RawSol, s.y % 4 = 2 → False
""", ""),
        ("  · exact H.closed_mod4 s hmod4\n",
         "  · exact closed_mod4_of_rawSol s hmod4\n"),
    ],
}
ORDER = ["6", "7", "4"]
# markers proving a step already applied (partial-application guard)
APPLIED = {"6": "theorem prime_factor_of_rawSol",
           "7": "theorem exists_prime_two_mod_three (n : ℕ)",
           "4": "theorem closed_mod4_of_rawSol"}


def field_count(text):
    return sum(1 for f in FIELDS if f"\n  {f} :" in text)


def apply_step(text, step):
    if APPLIED[step] in text:
        raise SystemExit(f"STOP step {step} already applied; no write")
    for i, (old, new) in enumerate(STEPS[step]):
        n = text.count(old)
        if n != 1:
            raise SystemExit(
                f"STOP step {step} hunk {i}: anchor count {n} != 1; no write")
        text = text.replace(old, new, 1)
    return text


def run(target, steps, do_apply):
    text = target.read_text()
    before = field_count(text)
    out = text
    for s in steps:
        out = apply_step(out, s)
    after = field_count(out)
    expect = before - len(steps)
    if after != expect:
        raise SystemExit(f"STOP field count {before}->{after}, want {expect}")
    sha = hashlib.sha256(out.encode()).hexdigest()
    if do_apply:
        target.write_text(out)
    print(f"RESULT assembly_apply steps={','.join(steps)} "
          f"fields={before}->{after} apply={int(do_apply)} "
          f"target={target} out_sha256={sha} lean_checked=0")
    return out


def self_test():
    import tempfile
    src = DEFAULT_TARGET.read_text()
    with tempfile.TemporaryDirectory() as d:
        t = Path(d) / "bridge.lean"
        t.write_text(src)
        for s in ORDER:  # sequential, as main would check between steps
            run(t, [s], True)
        out = t.read_text()
        assert field_count(out) == 7, field_count(out)
        for gone in ("H.prime_factor", "H.exists_prime_two_mod_three",
                     "H.closed_mod4", "not_mod12_four H s"):
            assert gone not in out, gone
        for kept in ("prime_factor_of_rawSol s p hp hpN",
                     "exists_prime_two_mod_three (s.y + 1)",
                     "closed_mod4_of_rawSol s hmod4",
                     "import h2_y_mod4_eq2_kill",
                     "import Mathlib.Data.Nat.Factorization.Induction"):
            assert kept in out, kept
        try:  # re-apply must refuse
            run(t, ["6"], True)
            raise AssertionError("re-apply not refused")
        except SystemExit as e:
            assert "already applied" in str(e)
    print("RESULT assembly_apply self_test=1 fields=10->7 mutations_refused=1")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--step", choices=ORDER + ["all"], default="6")
    ap.add_argument("--target", type=Path, default=DEFAULT_TARGET)
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--allow-all-apply", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        self_test(); return
    if a.step == "all" and a.apply and not a.allow_all_apply:
        raise SystemExit("STOP --step all --apply needs --allow-all-apply "
                         "(per-step Lean check discipline)")
    run(a.target, ORDER if a.step == "all" else [a.step], a.apply)


if __name__ == "__main__":
    main()
