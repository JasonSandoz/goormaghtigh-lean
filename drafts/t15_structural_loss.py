#!/usr/bin/env python3
"""t15 structural-loss analysis + C1 dedup-verify (split-tree) prototype.

Light desk analysis only: parses landed halving diag logs, no CAS/Lean.
Labels whole: t15 GRH-conditional, cond1=1, s=kerDim=5, kerSigmaDim=0,
isoUsed=0, kerDimUpper=5, slack=7, Stage-1/halving, not true-Ann.
EXIT:4 = precision exhaustion, never a cond2 failure. No cond2 claim.

Gate artefacts used:
  - drafts/halving_t15_diag_v7_n3460_retry1_20261220.log (EXIT:4, N=3460)
  - B subset diag GHA run 50850926820 (reps 16,32, N=6200 ceiling,
    EXIT:4; numbers below quoted from drafts/fold_t15b_exit4.md, the
    slot.log itself is a GHA artefact, not on disk)
  - t11/t12/t14 diag logs (completed trees, for transfer + dedup audit)
  - drafts/stoll_q_t14_export.json (real export, split-tree assembly test)

Findings encoded as asserts where measured; extrapolations labelled.
"""
import copy
import json
import math
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"

LOGS = {
    11: "halving_t11_diag_v7_n4200_20261220.log",
    12: "halving_t12_diag_v7_n5700_retry3_20261220.log",
    14: "halving_t14_diag_v7_n2800_retry1_20261220.log",
    15: "halving_t15_diag_v7_n3460_retry1_20261220.log",
}
REPS = [4, 8, 12, 16, 20, 24, 28, 32]
T15 = 68  # trust floor T = 2e+10, e=29


def v2(n):
    return (n & -n).bit_length() - 1


NODE_RE = re.compile(
    r"^NODE stage=(?P<stage>\S+) rep=(?P<rep>\d+) depth=(?P<depth>\d+) "
    r"path=(?P<path>\S+) deg_a=(?P<deg>\d+) min_abs_prec=(?P<prec>-?\d+) "
    r"loss_from_N=(?P<loss>\d+) coset=(?P<coset>\S+)"
    r"(?: role=(?P<role>\S+))?(?: vec=\[(?P<vec>[0-9, ]+)\])?"
)


def parse_log(t):
    nodes = []
    for line in (DRAFTS / LOGS[t]).read_text().splitlines():
        m = NODE_RE.match(line)
        if not m:
            continue
        d = m.groupdict()
        if d["path"] == "calibration":
            continue
        nodes.append({
            "stage": d["stage"], "rep": int(d["rep"]),
            "depth": int(d["depth"]), "path": d["path"],
            "deg": int(d["deg"]), "prec": int(d["prec"]),
            "loss": int(d["loss"]), "coset": d["coset"],
            "role": d["role"],
            "vec": tuple(int(x) for x in d["vec"].split(",")) if d["vec"] else None,
        })
    return nodes


def loss_at(nodes, rep, depth, stage, role=None, coset=None):
    """Max loss over matching nodes (the binding one)."""
    vals = [n["loss"] for n in nodes
            if n["rep"] == rep and n["depth"] == depth
            and n["stage"] == stage
            and (role is None or n["role"] == role)
            and (coset is None or n["coset"] == coset)]
    return max(vals) if vals else None


# ---------------------------------------------------------------- loss audit
def within_class_audit(nodes):
    """Group by (stage,depth,path,coset,role); compare reps in same v2 class.

    Returns (vec_groups, vec_divergent, loss_groups, max_loss_spread).
    Pairing-vector identity is the load-bearing half of C1; loss identity
    is falsified on t11/t12/t14 (audit sheet), exact at t15 through d1.
    """
    groups = defaultdict(dict)   # key -> rep -> node (max-loss node)
    for n in nodes:
        key = (n["stage"], n["depth"], n["path"], n["coset"], n["role"])
        cur = groups[key].get(n["rep"])
        if cur is None or n["loss"] > cur["loss"]:
            groups[key][n["rep"]] = n
    vec_groups = vec_div = loss_groups = 0
    max_spread = 0
    worst = None
    for key, by_rep in groups.items():
        by_class = defaultdict(list)
        for rep, n in by_rep.items():
            by_class[v2(rep)].append(n)
        for cls, ns in by_class.items():
            if len(ns) < 2:
                continue
            vecs = [n["vec"] for n in ns if n["vec"] is not None]
            if len(vecs) >= 2:
                vec_groups += 1
                if len(set(vecs)) > 1:
                    vec_div += 1
            losses = [n["loss"] for n in ns]
            loss_groups += 1
            spread = max(losses) - min(losses)
            if spread > max_spread:
                max_spread, worst = spread, (key, cls, sorted(losses))
    return vec_groups, vec_div, loss_groups, max_spread, worst


def stage_profile(nodes, rep):
    """(d0 half, d1 Q+D0 input, d1 half, tree max loss) for one rep."""
    return (
        loss_at(nodes, rep, 0, "halve", role="half"),
        loss_at(nodes, rep, 1, "pairing", coset="D0"),
        loss_at(nodes, rep, 1, "halve", role="half"),
        max(n["loss"] for n in nodes if n["rep"] == rep),
    )


def analyse_loss():
    print("== within-v2-class identity (measured, landed logs) ==")
    all_nodes = {}
    for t in (11, 12, 14, 15):
        nodes = parse_log(t)
        all_nodes[t] = nodes
        vg, vd, lg, spread, worst = within_class_audit(nodes)
        print(f"t{t}: NODEs={len(nodes)} vec_groups={vg} vec_divergent={vd} "
              f"loss_groups={lg} max_loss_spread={spread}"
              + (f" worst={worst}" if spread else ""))
        # C1 load-bearing half: pairing vectors never diverge in class.
        assert vd == 0, f"t{t} pairing-vector divergence in v2 class!"
    # Loss identity falsified in general; t15 exact only through d1 (censored).
    assert within_class_audit(all_nodes[15])[3] == 0
    assert within_class_audit(all_nodes[12])[3] >= 10

    print("\n== stage decomposition by v2 class (rep = class max) ==")
    for t in (11, 15):
        for rep in (4, 8, 16, 32):
            d0, d1in, d1half, mx = stage_profile(all_nodes[t], rep)
            print(f"t{t} rep{rep:2d} v2={v2(rep)} d0half={d0} "
                  f"d1input(Q+D0)={d1in} d1half={d1half} nodemax={mx}")
    # t15 rep32 d1: addition is the dominant toll (structural diag §1).
    d0, d1in, _, _ = stage_profile(all_nodes[15], 32)
    d1half15 = 4024  # embedded deg_w=14 candidate loss, FAIL line (not a NODE)
    add, halve = d1in - d0, d1half15 - d1in
    print(f"t15 rep32 d1 split: d0={d0} addition={add} halve={halve} "
          f"total={d1half15} shares="
          f"{d0/d1half15:.0%}/{add/d1half15:.0%}/{halve/d1half15:.0%}")
    assert (d0, add, halve) == (355, 2362, 1307)

    print("\n== B EXIT:4 at N=6200 ceiling (GHA 50850926820, quoted) ==")
    # Quoted gate numbers: rep32 depth2 path=root/D0/D0 deg_a=14 node
    # loss 5620 (min_abs_prec=580); worst deg_w=14 trust floor
    # min_abs_prec=-106, loss 6306; deg_w=13 loss 5686. Censored.
    node_d2, worst_d2 = 5620, 6306
    print(f"rep32: d1half={d1half15} -> d2node={node_d2} "
          f"(+{node_d2-d1half15}) -> d2worst={worst_d2} "
          f"(+{worst_d2-node_d2}); tail beyond d1 >= {worst_d2-d1half15}")
    # Depth-axis check vs completed curves: tail beyond d1 half, rep32.
    for t in (11, 12, 14):
        _, _, d1h, mx = stage_profile(all_nodes[t], 32)
        print(f"t{t} rep32 completed: d1half={d1h} nodemax={mx} "
              f"tail={mx-d1h} tail/d1half={(mx-d1h)/d1h:.2f}")
    # t15 tail is already >=2282 at depth 2 of 4 (v2=5 -> terminal d4),
    # i.e. depth-deceleration seen at t11 does NOT rescue pricing:
    # Lmax >= 6306 is a floor, d3/d4 increments unmeasured.
    n_node = math.ceil((worst_d2 + T15 + 15) / 10) * 10
    print(f"N to price THIS node only (loss N-invariant, +T+15 guard): "
          f"{n_node}; true Lmax censored above 6306, tree N unpriced. "
          f"Raising ceiling to ~{n_node} buys one more node, not prod.")
    # Structural reading: addition toll is affine in v2 (+769/step at d1)
    # and depth-2 addition increment (+1596 over d1half to node) is the
    # same order; no measured mechanism makes d3/d4 cheap. Options that
    # cut loss (not N): scaled-coordinate Q+D0 addition (59% share),
    # equilibrated (5.1) solve (32% share). Per-class N cuts wall only;
    # rep32 is a singleton class, dedup cannot touch its loss.
    return all_nodes


# ------------------------------------------------- dedup-verify (split-tree)
class Reject(Exception):
    pass


def assemble_split_tree(exports, expected_reps=REPS, trust_floor=T15):
    """Sound-with-verify assembly: constancy from per-rep Y actually run.

    Each export: {reps_run, Y_per_representative (aligned), N_per_rep,
    loss_per_rep, stability (bool, N/N+10 per rep), constancy_at_mod}.
    Rejects: coverage gap/overlap, Y mismatch, missing stability,
    per-rep N < loss+T (trust floor), and any subset export claiming
    constancy_at_mod as proof (label quarantine: a subset's mod-4 label
    is unearned; constancy is assembled here, never inherited).
    Returns assembled Y (list of vecs) on success.
    """
    seen = {}
    for ex in exports:
        reps = ex["reps_run"]
        if ex.get("constancy_at_mod") is not None and len(reps) < len(expected_reps):
            raise Reject(f"subset reps={reps} claims constancy_at_mod="
                         f"{ex['constancy_at_mod']} (quarantine)")
        if not ex.get("stability"):
            raise Reject(f"reps={reps} missing N/N+10 stability")
        if len(ex["Y_per_representative"]) != len(reps):
            raise Reject(f"reps={reps} Y_per_representative misaligned")
        for rep, y in zip(reps, ex["Y_per_representative"]):
            if rep in seen:
                raise Reject(f"rep {rep} run twice (overlap)")
            n_rep = ex["N_per_rep"][str(rep)] if isinstance(
                ex["N_per_rep"], dict) else ex["N_per_rep"]
            loss = ex["loss_per_rep"][str(rep)]
            if n_rep < loss + trust_floor:
                raise Reject(f"rep {rep} N={n_rep} < loss {loss}+T{trust_floor}")
            seen[rep] = sorted(tuple(v) for v in y)
    missing = [r for r in expected_reps if r not in seen]
    if missing:
        raise Reject(f"coverage gap: reps {missing} never run "
                     f"(dedup assumption, unsound)")
    ys = [seen[r] for r in expected_reps]
    if any(y != ys[0] for y in ys):
        bad = [r for r in expected_reps if seen[r] != ys[0]]
        raise Reject(f"Y mismatch at reps {bad}: constancy false")
    return [list(v) for v in ys[0]]


def split_export(real, reps, n_per_rep, loss_per_rep):
    """Carve a subset export out of a real full export (prototype only)."""
    hdr = real["header"]
    idx = [hdr["representatives"].index(r) for r in reps]
    return {
        "reps_run": list(reps),
        "Y_per_representative": [real["Y_per_representative"][i] for i in idx],
        "N_per_rep": n_per_rep,
        "loss_per_rep": {str(r): loss_per_rep[r] for r in reps},
        "stability": bool(real["acceptance"]["N_stability"]),
        "constancy_at_mod": None,  # quarantined: subset earns no label
    }


def prototype_dedup_verify(all_nodes):
    print("\n== dedup-verify prototype (split-tree assembly) ==")
    real = json.loads((DRAFTS / "stoll_q_t14_export.json").read_text())
    # Per-rep measured max loss from t14 diag log; per-class N allocation:
    # singleton/deep reps at prod N, shallow skipped reps at per-class N.
    loss14 = {r: max(n["loss"] for n in all_nodes[14] if n["rep"] == r)
              for r in REPS}
    print(f"t14 per-rep max loss: {loss14}")
    deep = split_export(real, [4, 8, 16, 32], 2520, loss14)
    shallow = split_export(real, [12, 20, 24, 28],
                           {str(r): math.ceil((loss14[r] + 64 + 15) / 10) * 10
                            for r in (12, 20, 24, 28)}, loss14)
    y = assemble_split_tree([deep, shallow], trust_floor=64)
    assert y == sorted(real["Y"]), "assembled Y != real export Y"
    print(f"PASS split assembly {{4,8,16,32}}@2520 + {{12,20,24,28}}@per-class"
          f" -> Y matches real t14 export ({len(y)} vecs)")

    # Node-share accounting (upper bound only, audit §4).
    nodes14 = all_nodes[14]
    skipped = sum(1 for n in nodes14 if n["rep"] in (12, 20, 24, 28))
    print(f"t14 NODE share in skipped reps: {skipped}/{len(nodes14)} "
          f"= {skipped/len(nodes14):.0%} (NODE bound, not wall)")

    # Mutation tests: every unsound shortcut must reject.
    def expect_reject(name, exports, **kw):
        try:
            assemble_split_tree(exports, **kw)
        except Reject as e:
            print(f"REJECT ok [{name}]: {e}")
            return
        raise AssertionError(f"mutation {name} was ACCEPTED")

    expect_reject("pure dedup (skipped reps never run)", [deep],
                  trust_floor=64)
    bad = copy.deepcopy(shallow)
    bad["Y_per_representative"][0][0][0] ^= 1
    expect_reject("flipped Y bit in verified rep", [deep, bad],
                  trust_floor=64)
    bad = copy.deepcopy(deep)
    bad["constancy_at_mod"] = 4
    expect_reject("subset constancy label", [bad, shallow], trust_floor=64)
    bad = copy.deepcopy(shallow)
    bad["stability"] = False
    expect_reject("no N/N+10 stability", [deep, bad], trust_floor=64)
    bad = copy.deepcopy(shallow)
    bad["N_per_rep"] = {str(r): 100 for r in (12, 20, 24, 28)}
    expect_reject("per-class N below loss+T", [deep, bad], trust_floor=64)
    expect_reject("overlap", [deep, deep], trust_floor=64)

    # t15 pricing of the verify form (judgement Ns from audit, checked
    # against measured t15 losses): skipped reps are non-binding.
    loss15_d1 = {r: stage_profile(all_nodes[15], r)[2] or
                 stage_profile(all_nodes[15], r)[1] for r in REPS}
    print(f"t15 measured d1 loss by rep (censored tree): {loss15_d1}")
    print("t15 verify form: {12,20,28} terminal d1 loss 79 -> N~160; "
          "{24} d1half 1031 + tail -> N~1200 (judgement, audit §4); "
          "binding rep32 singleton loss >=6306 untouched by dedup.")
    print("VERDICT: dedup-verify assembly sound as prototyped; it cuts "
          "wall (<=36% NODEs), never rep32 loss. t15 stays blocked on "
          "structural loss (addition 59% / halve 32%) or Jason N decision.")


def main():
    all_nodes = analyse_loss()
    prototype_dedup_verify(all_nodes)
    print("\nRESULT t15_structural_loss vec_divergent=0 loss_identity=falsified "
          "rep32_Lmax_censored>=6306 addition_share=59% halve_share=32% "
          "dedup_verify=pass mutations_rejected=6 cond2_claim=none")
    return 0


if __name__ == "__main__":
    sys.exit(main())
