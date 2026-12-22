#!/usr/bin/env python3
"""Lane124-10 gate. RESULT template:
RESULT lane124_pronic fields=[...] pronic19_match=1 rawsol_match=1 bhv_Q_ne_zero=1 matveev_bases=19 gamma_total=62 worst_t_red=11.21 pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 delta_paid=0 closes=0
Re-runs drafts/pdf_matveev.py end-to-end (GP via sage env PATH)."""
import os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def read(p): return open(os.path.join(ROOT, p)).read()
bridge, lean, bhv = read("h2_spectral_bridge_full.lean"), read("drafts/lane124_pronic.lean"), read("h2_pronic_complete_bhv.lean")
# exact BridgeInputs field-name list (names, not counts)
m = re.search(r"structure BridgeInputs where(.*?)\n/-!", bridge, re.S)
fields = re.findall(r"^  (\w+) :", m.group(1), re.M)
assert fields == ['hg','closed_small_assembly','pronic_large_t','closed_small_t','curve_A','curve_B'], fields
# pronic19 verbatim both files, all k(k+1)
def plist(src):
    mm = re.search(r"def pronic19 : List ℕ :=\s*\[(.*?)\]", src, re.S)
    return [int(x) for x in re.findall(r"\d+", mm.group(1))]
b19, l19 = plist(bridge), plist(lean)
assert b19 == l19 and len(b19) == 19, (b19, l19)
ks = []
for y in b19:
    k = int(y**0.5)
    assert k*(k+1) == y, y; ks.append(k)
# RawSol fields verbatim
def sfields(src, name):
    mm = re.search(rf"structure {name} where(.*?)\n\n", src, re.S)
    return re.findall(r"^  (\w+) :", mm.group(1), re.M)
assert sfields(bridge, "RawSol") == sfields(lean, "PronicRawSol") == \
    ['x','y','t','hx','hy','ht','hy_even','heq']
assert "(y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1" in bridge and \
       "(y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1" in lean
# BHV repaired form + consumer present; labels whole in lean header
assert "Q ≠ 0" in bhv and "pow_ne_zero" in bhv and "h2_pronic_complete_all_k" in lean
for tok in ["MatveevPronicHyp","PronicSeqBridgeHyp","LABELLED","supplier_wired=0","t_red"]:
    assert tok in lean, tok
assert "sorry" not in lean
# Matveev rerun
env = dict(os.environ, PATH=os.path.expanduser("~/miniforge3/envs/sage/bin:") + os.environ["PATH"])
out = subprocess.run([sys.executable, "-u", os.path.join(ROOT, "drafts/pdf_matveev.py")],
                     capture_output=True, text=True, env=env, timeout=600)
print(out.stdout[-2000:]); print(out.stderr[-500:], file=sys.stderr)
assert out.returncode == 0
r = re.search(r"RESULT pdf_matveev bases=19 gamma_total=(\d+) certify_all=1 worst_T0=([\d.e+]+) worst_t_red=([\d.]+) t_red_below_2521=1", out.stdout)
assert r, "pdf_matveev RESULT missing/mismatch"
assert float(r.group(3)) <= 11.21 < 2521
print(f"RESULT lane124_pronic fields={fields} pronic19_match=1 rawsol_match=1 ks={ks} "
      f"bhv_Q_ne_zero=1 matveev_bases=19 gamma_total={r.group(1)} worst_T0={r.group(2)} "
      f"worst_t_red={r.group(3)} pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 delta_paid=0 closes=0")
