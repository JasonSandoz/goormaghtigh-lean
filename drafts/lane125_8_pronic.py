#!/usr/bin/env python3
"""Gate for lane125_8_pronic.lean: copy fidelity, fields, witnesses."""
import re, sys
R = "/home/hatch/workspace/goormaghtigh-lean/"
bridge = open(R + "h2_spectral_bridge_full.lean").read()
shard = open(R + "drafts/lane125_8_pronic.lean").read()
zones = open(R + "h2_zones1_to_4_master.lean").read()
ok = True
def chk(name, cond):
    global ok
    print(name, int(bool(cond))); ok = ok and bool(cond)

# BridgeInputs fields = 6 exact
m = re.search(r"structure BridgeInputs where(.*?)\n\n", bridge, re.S)
fields = re.findall(r"^  (\w+) :", m.group(1), re.M)
chk("fields6", fields == ["hg", "closed_small_assembly", "pronic_large_t",
                          "closed_small_t", "curve_A", "curve_B"])
# pronic19 copy fidelity
def plist(src):
    mm = re.search(r"def pronic19 : List ℕ :=\s*\[(.*?)\]", src, re.S)
    return [int(x) for x in re.findall(r"\d+", mm.group(1))]
chk("pronic19_match", plist(bridge) == plist(shard) and len(plist(shard)) == 19)
# RawSol fields copy (names/types, modulo structure name)
def sfields(src, name):
    mm = re.search(r"structure %s where(.*?)\n\n" % name, src, re.S)
    return [re.sub(r"\s+", " ", l.strip()) for l in mm.group(1).splitlines()
            if l.strip() and not l.strip().startswith("/--")]
chk("rawsol_match", sfields(bridge, "RawSol") == sfields(shard, "PronicRawSol"))
# witness table in shard vs recomputation
wit = [(int(a), int(b)) for a, b in
       re.findall(r"exact ⟨(\d+), (\d+), by decide", shard)]
ys = plist(shard)
def prime(p): return p > 1 and all(p % d for d in range(2, int(p**.5) + 1))
chk("witnesses19", len(wit) == 19 and all(
    k * (k + 1) == y and k >= 2 and prime(p) and (2 * k + 1) % p == 0
    and (pow(2, p - 1, p * p) - 1) % (p * p) != 0
    for (k, p), y in zip(wit, ys)))
# zone3 shapes present verbatim-ish in zones master
chk("zone3_shapes", all(
    ("GoormaghtighH2Free.repunit y %d" % n) in zones and
    ("GoormaghtighH2Free.repunit y %d" % n) in shard for n in (6, 8, 10)))
# field shapes in shard
chk("pronic_shape", "∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False" in shard)
chk("small_t_shape", "∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False" in shard)
chk("no_sorry", not re.search(r"\bsorry\b|\bnative_decide\b|\badmit\b",
                              re.sub(r"/-!.*?-/", "", shard, flags=re.S)))
chk("axioms5", shard.count("#print axioms") == 5)
print("RESULT lane125_8_pronic gate=%d fields=6 witnesses=19" % ok)
print("EXIT:%d" % (0 if ok else 1))
sys.exit(0 if ok else 1)
