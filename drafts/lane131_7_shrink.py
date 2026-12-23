#!/usr/bin/env python3
"""lane131-7: independent recompute of lane130-7 closed_small
shrink. No Lean run, no dispatch, writes nothing."""
import pathlib, re, subprocess, sys
R = pathlib.Path(__file__).resolve().parent.parent
bridge = (R/"h2_spectral_bridge_full.lean").read_text()
shard = (R/"drafts/lane130_7_pronic_small.lean").read_text()
audit = (R/"drafts/lane131_7_shrink.lean").read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)

# 1. Field counts: canonical 5, shrunk 5 (shrink, not discharge)
bf = re.findall(r"^  (\w+) :", re.search(
    r"structure BridgeInputs where(.*?)\n/-!", bridge, re.S).group(1), re.M)
sf = re.findall(r"^  (\w+) :", re.search(
    r"structure BridgeInputsShrunk where(.*?)\n\n", shard, re.S).group(1), re.M)
print("bridge_fields=", bf); print("shrunk_fields=", sf)
chk("bridge_fields5", bf == ["hg","pronic_large_t","closed_small_t","curve_A","curve_B"])
chk("shrunk_fields5", sf == ["hg","pronic_large_t","closed_small_t_shrunk","curve_A","curve_B"])
chk("fields_impact_5_to_5_not_4", len(bf) == len(sf) == 5)
# other four types verbatim (whitespace-normalised substrings in both)
norm = lambda s: re.sub(r"\s+", " ", s)
for tok in ["hg : Global Shape.Local",
            "pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False",
            "curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 → False",
            "curve_B : ∀ s : RawSol, s.y % 12 = 8 → 82 / 10 ≤ Real.log s.y → (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False"]:
    chk("verbatim:" + tok.split(" :")[0], tok in norm(bridge) and tok in norm(shard))
chk("canonical_closed_small_type",
    "closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False" in norm(bridge))
chk("shrunk_closed_small_type",
    "closed_small_t_shrunk : ∀ s : RawSol, 4096 < s.y → 4 ∣ s.y → s.t ≤ 5 → s.y % 12 = 0 ∨ s.y % 12 = 8 → False" in norm(shard))
chk("audit_type_matches_shrunk",
    "∀ s : RawSol, 4096 < s.y → 4 ∣ s.y → s.t ≤ 5 → s.y % 12 = 0 ∨ s.y % 12 = 8 → False" in norm(audit))

# 2. Domain arithmetic, from scratch
ys = [y for y in range(2001, 4097) if y % 4 == 0]
chk("slice_bases_524", len(ys) == 524 and ys[0] == 2004 and ys[-1] == 4096)
chk("k_parametrisation", ys == [2004 + 4*k for k in range(524)]
    and 2004 + 4*523 == 4096 and 2004 + 4*524 == 4100 > 4096)
chk("cases_1572", len(ys) * 3 == 1572)
# t range: RawSol.ht : 3 <= t (bridge) and ht : t <= 5  =>  t in {3,4,5}
chk("rawsol_ht_3_le_t", "ht : 3 ≤ t" in bridge)
chk("t_set_exact", [t for t in range(0, 20) if 3 <= t <= 5] == [3, 4, 5])
# residues: 4|y => y%12 in {0,4,8}; 4 excluded by not_mod12_four
chk("residues_of_mult4", sorted({y % 12 for y in range(0, 1200) if y % 4 == 0}) == [0, 4, 8])
chk("not_mod12_four_in_bridge", "theorem not_mod12_four" in bridge)
chk("shard_uses_not_mod12_four", shard.count("not_mod12_four s") == 1)
# partition coverage (logic table): every canonical case is slice or shrunk
def covered(y):
    if y <= 4096: return "slice"
    return "shrunk" if y % 12 in (0, 8) else "residue4_excluded"
chk("partition_exhaustive",
    all(covered(y) in ("slice","shrunk","residue4_excluded")
        for y in range(2001, 20000) if y % 4 == 0))

# 3. Finite kill recompute (independent: direct pow-sum mod p)
primes = [11, 17, 23, 53, 67, 79, 83]
chk("primes_in_shard", "[11, 17, 23, 53, 67, 79, 83]" in shard
    and "∀ k < 524" in shard and "2004 + 4 * k" in shard)
bad = {p: {(r*r + 3) % p for r in range(p)} for p in primes}
def killed(y, t, ps):
    for p in ps:
        geom = sum(pow(y, i, p) for i in range(2*t)) % p
        if (4 * geom) % p not in bad[p]:
            return p
    return None
counts = {p: 0 for p in primes}; uncovered = []
for y in ys:
    for t in (3, 4, 5):
        p = killed(y, t, primes)
        if p is None: uncovered.append((y, t))
        else: counts[p] += 1
print("cases=1572 uncovered=", len(uncovered), "first_kill=", counts)
chk("finite_kill_uncovered0", not uncovered and sum(counts.values()) == 1572)
chk("first_kill_matches_lane130",
    counts == {11:858, 17:407, 23:174, 53:59, 67:46, 79:19, 83:9})
for p in primes:  # mutation: each prime load-bearing
    rest = [q for q in primes if q != p]
    u = sum(1 for y in ys for t in (3,4,5) if killed(y, t, rest) is None)
    print(f"mutation_drop_{p}_uncovered={u}")
    chk(f"mutation_drop_{p}", u > 0)

# 4. sorryAx / sorry / admit / native_decide grep (shard + audit)
for name, txt in [("shard", shard), ("audit", audit)]:
    hits = re.findall(r"\b(sorryAx|sorry|admit|native_decide)\b", txt)
    print(name, "forbidden_hits=", hits)
    chk(name + "_clean", not hits)
chk("shard_axioms_x3", shard.count("#print axioms") == 3)
chk("audit_axioms_x1", audit.count("#print axioms") == 1)
chk("shard_decide_kernel_once", shard.count("decide +kernel") == 1)

# 5. Target on ref + repo_deps closure recompute
head = subprocess.run(["git","rev-parse","--short","HEAD"], cwd=R,
                      capture_output=True, text=True).stdout.strip()
tree = subprocess.run(["git","ls-tree","-r","--name-only","HEAD","--",
                       "drafts/lane130_7_pronic_small.lean"],
                      cwd=R, capture_output=True, text=True).stdout.strip()
print("head=", head, "target_on_ref=", tree)
chk("target_on_ref", tree == "drafts/lane130_7_pronic_small.lean")
def imports(f):
    return re.findall(r"^import (\S+)$", (R/f).read_text(), re.M)
seen, stack = [], ["h2_spectral_bridge_full.lean"]
while stack:
    f = stack.pop()
    if f in seen: continue
    seen.append(f)
    for imp in imports(f):
        if (R/(imp+".lean")).exists(): stack.append(imp+".lean")
        elif (R/"drafts"/(imp+".lean")).exists(): stack.append("drafts/"+imp+".lean")
card = ("h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean "
        "h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean "
        "h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean "
        "h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean "
        "hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean "
        "qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean "
        "h2_trackB_closed.lean").split()
print("closure_n=", len(seen), "card_n=", len(card))
chk("card18_exact_closure", set(seen) == set(card) and len(card) == 18)
chk("card_all_on_ref", all(subprocess.run(
    ["git","ls-tree","--name-only","HEAD","--",c], cwd=R,
    capture_output=True, text=True).stdout.strip() == c for c in card))

print("RESULT lane131_7 recompute", "FAIL " + str(fails) if fails else "PASS",
      "fields=5->5 closes=0 lean=UNCHECKED dispatch=BLOCKED_bridge_51204205704")
sys.exit(1 if fails else 0)
