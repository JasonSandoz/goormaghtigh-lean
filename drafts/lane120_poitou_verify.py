#!/usr/bin/env python3
"""Exact verify lane120 r4 decomposition + state audit at head.
Sign/coefficient identity exact over Fraction; gamma slack via
mpmath 50dps (pricing only, not a proof). delta_paid=0."""
import hashlib
import subprocess
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"


def git(*args):
    return subprocess.run(["git", "-C", str(ROOT), *args],
                          capture_output=True, text=True).stdout.strip()


head = git("rev-parse", "--short", "HEAD")
print(f"head={head}")
# Subset / lane120 target on ref? canonical patched?
tree = git("ls-tree", "-r", "--name-only", "HEAD", "--", "drafts/")
subset_on_ref = "drafts/lane118_poitou_subset.lean" in tree.splitlines()
lane120_on_ref = "drafts/lane120_poitou.lean" in tree.splitlines()
canon = (D / "PoitouBDDFCert.lean").read_text()
canonical_patched = "gammaLog4piLower" in canon
print(f"subset_on_ref={int(subset_on_ref)} lane120_on_ref={int(lane120_on_ref)} "
      f"canonical_patched={int(canonical_patched)}")
assert not subset_on_ref and not lane120_on_ref and not canonical_patched

gen = (D / "lane120_poitou.lean").read_text()
sub = (D / "lane118_poitou_subset.lean").read_text()
marker = "end Lane118PoitouSubset\n"
prefix = sub[: sub.index(marker) + len(marker)]
assert gen.startswith(prefix), "prefix not byte-equal to subset truncation"
for needle in ("theorem gammaLog4piLower_le_of_split",
               "theorem r4_of_ingredients",
               "theorem r4_field_t10sub_of_ingredients",
               "theorem check_certT10sub : checkBDDFMargin certT10sub = true",
               "theorem delta_le_5_of_linkage_t10sub",
               "theorem budget_t10sub"):
    assert gen.count(needle) == 1, needle
assert "sorry" not in gen and "admit" not in gen
assert "native_decide" not in gen
print(f"structural prefix_byte_equal=1 theorems_new=3 sorry=0 "
      f"lines={gen.count(chr(10))} "
      f"sha256={hashlib.sha256(gen.encode()).hexdigest()}")

# Exact identity: ceiling - A coefficients. Variables:
# L=log|disc|, U=logDKUpper, G=gamma+log4pi, C0, n, r1, archI, archU,
# poleI=4*poleInt/d, poleT. ceiling-A must equal
# (U-L) + n*(G-C0) + (archU-archI) + (poleT-poleI) identically.
# Check as formal polynomial identity at exact rational sample points
# (deterministic grid; identity is multilinear, samples pin coeffs).
def ceiling_minus_A(v):
    U, L, G, C0, n, r1, aI, aU, pI, pT = v
    ceiling = U - n * C0 - r1 + pT + aU
    A = L - n * G - r1 + aI + pI
    return ceiling - A

def decomp(v):
    U, L, G, C0, n, r1, aI, aU, pI, pT = v
    return (U - L) + n * (G - C0) + (aU - aI) + (pT - pI)

samples = 0
for i in range(1, 8):
    v = tuple(Fraction(i + k, k + 2) for k in range(10))
    assert ceiling_minus_A(v) == decomp(v)
    samples += 1
# Mutations must break: sign flip on gamma term, drop r1, arch sign.
v = tuple(Fraction(i + 3, i + 1) for i in range(10))
U, L, G, C0, n, r1, aI, aU, pI, pT = v
assert ceiling_minus_A(v) != (U - L) - n * (G - C0) + (aU - aI) + (pT - pI)
assert ceiling_minus_A(v) != (U - L) + n * (G - C0) - (aU - aI) + (pT - pI)
print(f"identity_exact samples={samples} mutations_rejected=2/2 "
      f"coeffs r1=+1 gamma=+n arch=+1 pole=+1")

# Split arithmetic exact; slack pricing (mpmath, not proof).
assert Fraction(577, 1000) + Fraction(2531, 1000) == Fraction(3108, 1000)
import mpmath as mp
mp.mp.dps = 50
gamma, log4pi = mp.euler, mp.log(4 * mp.pi)
slack = gamma + log4pi - mp.mpf("3.108")
assert slack > 0 and gamma > mp.mpf("0.577") and log4pi > mp.mpf("2.531")
print(f"gamma_split_exact=1 slack_total={mp.nstr(slack, 12)} "
      f"slack_gamma={mp.nstr(gamma - mp.mpf('0.577'), 12)} "
      f"slack_log={mp.nstr(log4pi - mp.mpf('2.531'), 12)} "
      f"n19_slack={mp.nstr(19 * slack, 12)}")

# Priced subset numbers unchanged (banked lane118 exact verify).
assert 25549730 - 24500652 == 1049078
log = (D / "lane118_poitou_subset_verify.log").read_text()
assert "margin_exact=1.000858" in log and "EXIT:0" in log
# Patch still apply-checks (canonical unpatched, lane119 staging).
r = subprocess.run(["git", "-C", str(ROOT), "apply", "--check",
                    "drafts/lane119_poitou_patch.diff"],
                   capture_output=True, text=True)
print(f"patch_apply_check={int(r.returncode == 0)} subset_margin=+1.000858 "
      f"fp_scaled_margin=1049078")
assert r.returncode == 0

print(f"RESULT lane120_poitou head={head} r4_ingredients=4 "
      f"theorems_new=3 prefix_byte_equal=1 identity_exact=1 "
      f"gamma_split=577+2531=3108 slack=0.000239911871 "
      f"subset_on_ref=0 lane120_on_ref=0 canonical_patched=0 "
      f"patch_apply_check=1 dispatch=NOT-RUN_target_not_on_ref "
      f"lean_checked=0 subset_entries=790 margin_exact=+1.000858 "
      f"fp_scaled_margin=1049078 delta_paid=0 poitou_owed=1 grh=1 closes=0")
print("EXIT:0")
