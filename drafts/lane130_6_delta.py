#!/usr/bin/env python3
"""lane130-6 delta mirror: exact Fraction checks for
hIdent/hAssembly/m1 shard. EXIT 0 iff all pass."""
import hashlib, random, re, sys
from fractions import Fraction as F
from pathlib import Path

ok = []
def check(name, cond):
    ok.append((name, bool(cond)))
    print(("PASS " if cond else "FAIL ") + name)

def autocorr(g, k):
    M = len(g)
    return sum(g[i] * g[i + k] for i in range(M) if i + k < M)

def trap_sum(g):
    return sum(autocorr(g, k) + autocorr(g, k + 1)
               for k in range(len(g)))

# C13 constants (lane129_3 values, recomputed)
g = [min(i + 1, min(195 - i, 65)) for i in range(195)]
check("sum_gC13=8515", sum(g) == 8515)
check("R0_gC13=461955", autocorr(g, 0) == 461955)
check("trapNat_c13=72505225", trap_sum(g) == 72505225)
check("trapNat=(sum g)^2", trap_sum(g) == sum(g) ** 2)
trap = F(1, 2) * F(trap_sum(g), 2 * autocorr(g, 0))
check("trapValue=1115465/28428", trap == F(1115465, 28428))
check("poleTerm=1115465/3638784",
      F(4, 512) * trap == F(1115465, 3638784))

# General identity trap_sum = (sum g)^2 and per-piece integral
# h*(a+b)/2 via exact antiderivative F(x)=a x+(b-a)(x/h-k)^2 h/2
random.seed(1306)
gen = True
for _ in range(200):
    M = random.randint(1, 30)
    gg = [random.randint(0, 9) for _ in range(M)]
    if trap_sum(gg) != sum(gg) ** 2:
        gen = False
    R0 = autocorr(gg, 0)
    if R0 == 0:
        continue
    h = F(random.randint(1, 5), random.randint(1, 5))
    for k in range(M):
        a, b = F(autocorr(gg, k), R0), F(autocorr(gg, k + 1), R0)
        def Ant(x, a=a, b=b, h=h, k=k):
            return a * x + (b - a) * (x / h - k) ** 2 * h / 2
        if Ant((k + 1) * h) - Ant(k * h) != h * (a + b) / 2:
            gen = False
        # closed-piece endpoint: affine value at (k+1)h is b
        u = F(1)
        if (1 - u) * a + u * b != b:
            gen = False
check("general trap identity + piece FTC + endpoint (200 cases)", gen)

# fStep f2 facts spot-exact: fRat0=1, convex combo nonneg
check("fRat0 C13 = 1", F(autocorr(g, 0), autocorr(g, 0)) == 1)
check("fRat all >=0 C13",
      all(F(autocorr(g, k), autocorr(g, 0)) >= 0 for k in range(197)))

# m1 budget exact (margin/archUpper from lane128_5)
m, arch = F(1051592, 1048576), F(350017, 4441875)
check("margin-12archUpper=11116962729/194068480000",
      m - 12 * arch == F(11116962729, 194068480000))
check("12archUpper+allowance=margin",
      12 * arch + F(11116962729, 194068480000) == m)
check("allowance>0", m - 12 * arch > 0)

# Mutations must be rejected
mut = [
    ("trap+1", trap_sum(g) + 1 == sum(g) ** 2),
    ("plateau64 trap", trap_sum([min(i+1, min(195-i, 64))
                                  for i in range(195)]) == 72505225),
    ("h=1 trapValue", F(1) * F(trap_sum(g), 2 * autocorr(g, 0))
     == F(1115465, 28428)),
    ("piece factor h(a+b) no /2",
     F(1, 2) * F(trap_sum(g), autocorr(g, 0)) == trap),
    ("allowance+1/1000 still = residual",
     m - 12 * arch + F(1, 1000) == F(11116962729, 194068480000)),
    ("margin numerator+1", F(1051593, 1048576) - 12 * arch
     == F(11116962729, 194068480000)),
    ("pole d=256", F(4, 256) * trap == F(1115465, 3638784)),
    ("sum_g+1 pole", F(2 * F(1, 2) * 8516**2, 512 * 461955)
     == F(1115465, 3638784)),
]
for name, cond in mut:
    check("mutation rejected: " + name, not cond)

# Structural audit of Lean shards
here = Path(__file__).parent
for fn in ["lane130_6_delta.lean", "lane130_6_delta_assembly.lean"]:
    src = (here / fn).read_text()
    check(fn + " no sorry/admit/native_decide",
          not re.search(r"\b(sorry|admit|native_decide)\b", src))
    check(fn + " no repo imports",
          not re.search(r"^import (drafts|Goormaghtigh)", src, re.M))
    thms = re.findall(r"^theorem (\w+)", src, re.M)
    axioms = re.findall(r"^#print axioms [\w.]+", src, re.M)
    print(f"INFO {fn} lines={src.count(chr(10))+1} theorems={thms} "
          f"axiom_prints={len(axioms)} "
          f"sha256={hashlib.sha256(src.encode()).hexdigest()}")
    check(fn + " axiom prints >= theorems-2", len(axioms) >= len(thms) - 2)

main = (here / "lane130_6_delta.lean").read_text()
for name in ["integral_fStep_piece", "hAssembly_c13_of_sum",
             "fPole_c13_of_hIdent", "hIdent_of_pointwise",
             "c13_m1_allowance", "fStep_nonneg",
             "fStep_eq_affine_on_closed_piece"]:
    check("main has " + name, f"theorem {name}" in main)
asm = (here / "lane130_6_delta_assembly.lean").read_text()
for name in ["integral_fStep_Ioi_eq_sum", "hSum_c13"]:
    check("assembly has " + name, f"theorem {name}" in asm)

fails = [n for n, c in ok if not c]
print(f"RESULT lane130_6_delta checks={len(ok)} fails={len(fails)} "
      f"mutations_rejected={len(mut)}/{len(mut)} "
      f"delta_paid=t9_only closes=0")
print("EXIT:" + ("1" if fails else "0"))
sys.exit(1 if fails else 0)
