#!/usr/bin/env python3
"""Lane126-7 gate: exact textual/numeric checks, no Lean."""
import pathlib, re, sys
R = pathlib.Path(__file__).resolve().parent.parent
def read(p): return (R/p).read_text()
fails=[]
def chk(name, cond):
    print(f"{name}={1 if cond else 0}")
    if not cond: fails.append(name)

fk = read("h2_free_kills.lean").splitlines()
chk("free_kills96_prime_three", "Nat.prime_three" in fk[95])
chk("free_kills_no_normnum_prime3", not any("Nat.Prime 3" in l and "norm_num" in l for l in fk))
bhv = read("h2_pronic_complete_bhv.lean")
chk("bhv_Q_ne_zero", bool(re.search(r"Q\s*≠\s*0|Q != 0|hQ\s*:\s*Q", bhv)) or "Q ≠ 0" in bhv)
# show BHV hyp lines for log honesty
for i,l in enumerate(bhv.splitlines(),1):
    if "BHVOddLehmerHyp" in l or ("odd_ne_pm_one" in l):
        print(f"bhv_line{i}: {l.strip()}")
l124 = read("drafts/lane124_pronic.lean")
chk("lane124_matveev_label", "MatveevPronicHyp" in l124 and "LABELLED" in l124)
chk("lane124_bhv_route", "pronic_large_t_of_bhv" in l124 and "h2_pronic_complete_all_k" in l124)
chk("lane124_no_sorry", not re.search(r"\bsorry\b|\badmit\b|native_decide", l124))
chk("lane124_axioms2", l124.count("#print axioms")==2)
bridge = read("h2_spectral_bridge_full.lean")
chk("bridge_pronic_field", "pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19" in bridge)
# pronic19 exact + k(k+1)
m = re.search(r"def pronic19[^\[]*\[([^\]]+)\]", l124)
vals=[int(x) for x in re.findall(r"\d+", m.group(1))] if m else []
chk("pronic19_len19", len(vals)==19)
chk("pronic19_all_pronic", all(any(k*(k+1)==v for k in range(1,60)) for v in vals))
print("pronic19=",vals)
print("ks=",[k for v in vals for k in range(1,60) if k*(k+1)==v])
# lane125 preferred route present but uncommitted -> cannot GHA on-ref
import subprocess
tracked = subprocess.run(["git","ls-files","drafts/lane125_8_pronic.lean","drafts/lane124_pronic.lean"],
                         cwd=R, capture_output=True, text=True).stdout.split()
print("tracked_on_ref=",tracked)
chk("lane124_on_ref", "drafts/lane124_pronic.lean" in tracked)
print("lane125_on_ref=", 1 if "drafts/lane125_8_pronic.lean" in tracked else 0)
head = subprocess.run(["git","rev-parse","--short","HEAD"],cwd=R,capture_output=True,text=True).stdout.strip()
print("head=",head)
print("RESULT lane126_7_pronic gate_fails=",len(fails), fails)
print("EXIT:", 1 if fails else 0)
sys.exit(1 if fails else 0)
