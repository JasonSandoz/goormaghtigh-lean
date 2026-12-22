#!/usr/bin/env python3
"""Lane10 solve121 pronic/Matveev wiring+check gate.

Executes (not prep): (1) wiring audit of pronic_large_t in
h2_spectral_bridge_full.lean BridgeInputs; (2) per-base arithmetic:
y=k(k+1) and a non-Wieferich prime p|(2k+1) for the already-formalised
h2_pronic_universal_non_wieferich sequence kill; (3) runs
drafts/pdf_matveev.py end-to-end (GP bnfcertify gamma enumeration +
Matveev external bound + exact lattice reduction) and asserts its
RESULT. Ceiling: Matveev is EXTERNAL/labelled, no Lean Matveev on
this pin, pronic_large_t NOT discharged, closes=0.
"""
import math, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
bridge = (ROOT / "h2_spectral_bridge_full.lean").read_text()
univ = (ROOT / "h2_pronic_universal.lean").read_text()
bhv = (ROOT / "h2_pronic_complete_bhv.lean").read_text()

# --- wiring: pronic19 list + BridgeInputs fields ---
m = re.search(r"def pronic19 : List ℕ :=\s*\[([0-9, \n]+)\]", bridge)
assert m, "pronic19 def not found"
bases = [int(v) for v in m.group(1).replace("\n", " ").split(",") if v.strip()]
assert len(bases) == 19, bases
si = bridge.index("structure BridgeInputs where")
struct = bridge[si:bridge.index("\ntheorem dvd_N_of_heq", si)]
fields = re.findall(r"^  ([A-Za-z_]+) :", struct, re.M)
assert len(fields) == 7, fields  # post closed_mod4 discharge
assert "pronic_large_t" in fields, fields
assert "H.pronic_large_t s hpronic" in bridge, "use site missing"
# no supplier wired in bridge: universal kill not imported/called there
assert not re.search(r"^import .*pronic", bridge, re.M)
assert "h2_pronic_universal_non_wieferich" not in bridge  # doc mention only
assert "theorem h2_pronic_universal_non_wieferich" in univ
assert "sorry" not in re.sub(r"--[^\n]*|/-.*?-/", "", univ, flags=re.S)
q_ne_zero = bhv.count("Q ≠ 0")
print(f"wiring fields={len(fields)} {fields}")
print(f"wiring pronic19={bases} bhv_Q_ne_zero_count={q_ne_zero} "
      f"supplier_wired=0 use_site=1")

# --- per-base non-Wieferich arithmetic (sequence-kill route) ---
def prime_factors(n):
    out, d = [], 2
    while d * d <= n:
        if n % d == 0:
            out.append(d)
            while n % d == 0:
                n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        out.append(n)
    return out

rows = []
for y in bases:
    k = (math.isqrt(4 * y + 1) - 1) // 2
    assert k * (k + 1) == y and k >= 2, (y, k)
    cands = [p for p in prime_factors(2 * k + 1)
             if pow(2, p - 1, p * p) != 1]
    assert cands, (y, k, 2 * k + 1)  # every base has non-Wieferich p
    rows.append((y, k, cands[0]))
    print(f"base y={y} k={k} 2k+1={2*k+1} nonwieferich_p={cands[0]}")
# mutation controls: 73 not pronic; 1093 IS Wieferich (detector fires)
assert (math.isqrt(4 * 73 + 1) - 1) // 2 * ((math.isqrt(4 * 73 + 1) - 1) // 2 + 1) != 73
assert pow(2, 1092, 1093 * 1093) == 1
print("mutations nonpronic73_rejected=1 wieferich1093_detected=1")

# --- Matveev route: execute pdf_matveev.py, assert RESULT ---
out = subprocess.run([sys.executable, str(ROOT / "drafts/pdf_matveev.py")],
                     capture_output=True, text=True, timeout=300)
print(out.stdout, end="")
assert out.returncode == 0, out.stderr[-2000:]
res = re.search(r"RESULT pdf_matveev bases=19 gamma_total=(\d+) "
                r"certify_all=1 worst_T0=([0-9.e+]+) worst_t_red=([0-9.]+) "
                r"t_red_below_2521=1 matveev_external=1", out.stdout)
assert res, "matveev RESULT shape changed"
gamma_total, worst_t0, worst_tred = int(res.group(1)), res.group(2), float(res.group(3))
assert worst_tred < 2521
assert "EXIT:0" in out.stdout
# bases in matveev script == bridge pronic19 (same slice, no drift)
mv = (ROOT / "drafts/pdf_matveev.py").read_text()
mb = re.search(r"BASES = \[([0-9, \n]+)\]", mv)
assert [int(v) for v in mb.group(1).split(",") if v.strip()] == bases

print(f"RESULT solve121_pronic fields={len(fields)} pronic_large_t=LABELLED_UNDISCHARGED "
      f"bases=19 nonwieferich_all=1 p_max={max(r[2] for r in rows)} "
      f"matveev_gamma_total={gamma_total} certify_all=1 worst_T0={worst_t0} "
      f"worst_t_red={worst_tred} t_red_below_2521=1 matveev_external=1 "
      f"lean_matveev_on_pin=0 supplier_wired=0 bhv_Q_ne_zero={q_ne_zero} "
      f"delta_paid=0 closes=0")
print("EXIT:0")
