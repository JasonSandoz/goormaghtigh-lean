"""Extract t18 subset-diag pricing from a heavy-slot artefact log.

Input: artefact slot.log (toy+calib+tree concatenated) and/or
slot-out/t18b_tree.log from drafts/t18_b_gha_wrapper.py
(reps 16,32, DIAG_N=7500, cap1800, export DISCARD).
Usage: python3 drafts/t18_diag_extract.py <log> [<log>...]
       python3 drafts/t18_diag_extract.py --self-test

Acceptance discipline (pre-registered, build_t18_diag_card.md):
- Parse artefact log only; workflow conclusion is not evidence.
- Tree segment only: NODE lines before the SUBSET-DIAG START
  (toy/calib at N=220) never enter Lmax.
- EXIT:0 + RESULT stoll_q t=18 (cond2/stable/calib/GRH fields
  quoted whole) => measured subset Lmax, prices prod
  Np = ceil10(T + Lmax + 15), T = 2e+10 = 80 (e=35).
  Subset diag is NOT cond2/constancy, export DISCARD, labels:
  GRH-conditional, cond1=1, s=kerDim=11, kerSigmaDim=0,
  isoUsed=0, kerDimUpper=11, slack=4, Stage-1 not true-Ann.
- EXIT:4 precision exhaustion / EXIT:124 wall => censored
  Lmax lower bound only, NO prod price, stop-and-report for
  Jason structural-vs-ceiling decision. No rerun authorised.
- Missing RESULT at EXIT:0, missing EXIT, wrong t, or
  toy/calib failure => extraction FAIL (exit 4), no price.
- Lmax = max loss_from_N over tree NODE lines and FAIL lines
  carrying loss_from_N (both stability trees; loss is
  N-relative by construction, cf. t14 LOSSCHECK precedent).

WARNING priced in: drafts/t18_cond2_prod_wrapper.py gates on
ceil10(64+Lmax+15) -- 64 is t14's T, not t18's T=80. This
extractor prices with T=80 and flags the mismatch; prod
dispatch must fix the wrapper gate first or it under-prices
by 10-20 and/or refuses the correctly priced N.

Exit: 0 priced or censored-extracted, 4 shape failure, 2 usage.
RESULT line last on every path.
"""

import re
import sys
from pathlib import Path

T18_T = 80          # 2e+10, e = 2t-1 = 35
MARGIN = 15
DIAG_N = 7500
PROD_WRAPPER_T = 64  # t14 value, wrong for t18; flagged, not used

NODE_RE = re.compile(
    r"^NODE stage=(?P<stage>\w+) rep=(?P<rep>\d+) depth=(?P<depth>\d+)"
    r" path=(?P<path>\S+) deg_a=(?P<deg_a>\d+)"
    r" min_abs_prec=(?P<min_abs_prec>-?\d+)"
    r" loss_from_N=(?P<loss>\d+)")
FAIL_LOSS_RE = re.compile(r"loss_from_N=(\d+)")  # all, FAIL lines embed many
RESULT_RE = re.compile(r"^RESULT stoll_q t=(\d+) (.*)$")
EXIT_RE = re.compile(r"^EXIT:(-?\d+)\s*$")
HEAD_RE = re.compile(r"^head=([0-9a-f]{40})")
CHAIN_RE = re.compile(r"treeEXIT:(-?\d+)")


def ceil10(n):
    return -(-n // 10) * 10


def extract(text):
    lines = text.splitlines()
    head = next((m.group(1) for ln in lines
                 if (m := HEAD_RE.match(ln))), None)
    # Tree segment starts at SUBSET-DIAG START (slot.log) or at
    # file start (bare t18b_tree.log, whose first line is START).
    start = next((i for i, ln in enumerate(lines)
                  if "SUBSET-DIAG" in ln and ln.startswith("START")), None)
    toy_ok = any("RESULT stoll_q_toy t=18" in ln and "pass=1" in ln
                 for ln in lines)
    calib_ok = any("RESULT stoll_q_calibration t=18" in ln
                   and "y0=16 calib=1" in ln for ln in lines)
    if start is None:
        return {"ok": 0, "why": "no_tree_start", "head": head}
    seg = lines[start:]
    nodes = []
    for ln in seg:
        m = NODE_RE.match(ln)
        if m:
            d = m.groupdict()
            nodes.append({k: (int(v) if k not in ("stage", "path") else v)
                          for k, v in d.items()})
    fail_losses = [int(x) for ln in seg if ln.startswith("FAIL")
                   for x in FAIL_LOSS_RE.findall(ln)]
    results = [(int(m.group(1)), ln) for ln in seg
               if (m := RESULT_RE.match(ln))]
    exits = [int(m.group(1)) for ln in seg if (m := EXIT_RE.match(ln))]
    chain = [int(m.group(1)) for ln in seg if (m := CHAIN_RE.search(ln))]
    tree_exit = chain[-1] if chain else (exits[-1] if exits else None)
    losses = [n["loss"] for n in nodes] + fail_losses
    out = {
        "head": head, "toy_ok": toy_ok, "calib_ok": calib_ok,
        "nodes": nodes, "fail_losses": fail_losses,
        "results": results, "tree_exit": tree_exit,
        "lmax": max(losses) if losses else None,
        "per_depth": {}, "per_rep": {}, "deepest": {},
    }
    for n in nodes:
        for key, field in (("per_depth", "depth"), ("per_rep", "rep")):
            k = n[field]
            out[key][k] = max(out[key].get(k, 0), n["loss"])
        out["deepest"][n["rep"]] = max(out["deepest"].get(n["rep"], 0),
                                       n["depth"])
    # Verdict.
    if tree_exit is None:
        out.update(ok=0, why="missing_exit")
    elif tree_exit == 0:
        good = [ln for t, ln in results if t == 18
                and "stable=1" in ln and "calib=1" in ln
                and "GRH=1" in ln and "isoUsed=0" in ln]
        if not good:
            out.update(ok=0, why="exit0_missing_result_t18")
        elif out["lmax"] is None:
            out.update(ok=0, why="exit0_no_node_loss")
        else:
            out.update(ok=1, verdict="PRICED", result_line=good[-1],
                       prod_np=ceil10(T18_T + out["lmax"] + MARGIN),
                       prod_np_wrapper64=ceil10(
                           PROD_WRAPPER_T + out["lmax"] + MARGIN))
    elif tree_exit in (4, 124):
        out.update(ok=1, verdict="CENSORED", prod_np=None)
    else:
        out.update(ok=0, why=f"tree_exit_{tree_exit}")
    return out


def report(name, r):
    print(f"== {name} head={r.get('head') or 'absent'} "
          f"toy_ok={int(bool(r.get('toy_ok')))} "
          f"calib_ok={int(bool(r.get('calib_ok')))}")
    if not r.get("ok"):
        print(f"RESULT t18_diag_extract pass=0 why={r.get('why')} "
              "price=none GRH-conditional s=11 isoUsed=0 "
              "subset-diag-not-cond2")
        return 4
    print(f"tree_exit={r['tree_exit']} nodes={len(r['nodes'])} "
          f"fail_losses={r['fail_losses']} Lmax={r['lmax']}")
    print(f"per_depth={dict(sorted(r['per_depth'].items()))} "
          f"per_rep={dict(sorted(r['per_rep'].items()))} "
          f"deepest={dict(sorted(r['deepest'].items()))}")
    if r["verdict"] == "PRICED":
        print(r["result_line"])
        print(f"prod_Np=ceil10({T18_T}+{r['lmax']}+{MARGIN})={r['prod_np']} "
              f"pair={r['prod_np']}/{r['prod_np'] + 10}")
        if r["prod_np"] != r["prod_np_wrapper64"]:
            print(f"WARNING prod wrapper gate T={PROD_WRAPPER_T} would "
                  f"price {r['prod_np_wrapper64']} / refuse "
                  f"{r['prod_np']}: fix t18_cond2_prod_wrapper.py "
                  f"to T={T18_T} before dispatch")
        print(f"RESULT t18_diag_extract pass=1 verdict=PRICED "
              f"Lmax={r['lmax']} prod_Np={r['prod_np']} "
              f"T={T18_T} diag_N={DIAG_N} GRH-conditional cond1=1 "
              "s=11 kerSigmaDim=0 isoUsed=0 kerDimUpper=11 slack=4 "
              "Stage1-not-trueAnn subset-diag-not-cond2 "
              "export-DISCARD prod-cap-Jason-decision")
    else:
        print(f"RESULT t18_diag_extract pass=1 verdict=CENSORED "
              f"tree_exit={r['tree_exit']} Lmax_censored>={r['lmax']} "
              "price=none no-rerun-authorised GRH-conditional "
              "s=11 isoUsed=0 subset-diag-not-cond2 "
              "Jason-structural-vs-ceiling-decision")
    return 0


FIXTURE_HEAD = "head=" + "a" * 40 + "\n"
FIXTURE_PRE = (
    "START t18 subsetdiag toy v7 N220 cap600\n"
    "RESULT stoll_q_toy t=18 s=11 pass=1\nEXIT:0\n"
    "START t18 subsetdiag calib v7 N220 cap600\n"
    "NODE stage=pairing rep=16 depth=0 path=calibration deg_a=1 "
    "min_abs_prec=10 loss_from_N=9999 coset=x\n"
    "RESULT stoll_q_calibration t=18 s=11 y0=16 calib=1 N=220\nEXIT:0\n"
    "START t18 SUBSET-DIAG reps16,32 v7 N7500-bandtop cap1800-frozen\n")
FIXTURE_NODES = (
    "NODE stage=pairing rep=16 depth=0 path=root deg_a=17 "
    "min_abs_prec=7400 loss_from_N=100\n"
    "NODE stage=halve rep=32 depth=2 path=root/c deg_a=17 "
    "min_abs_prec=1000 loss_from_N=6500\n"
    "NODE stage=verify rep=32 depth=3 path=root/c/d deg_a=17 "
    "min_abs_prec=95 loss_from_N=7405\n")


def self_test():
    cases = []
    priced = extract(FIXTURE_HEAD + FIXTURE_PRE + FIXTURE_NODES +
                     "RESULT stoll_q t=18 s=11 cond2=1 depth=3 |Y|=4 "
                     "N=7500/7510 stable=1 constancy=mod4 calib=1 "
                     "GRH=1 isoUsed=0\nEXIT:0\n"
                     "CHAIN DONE treeEXIT:0\nEXIT:0\n")
    cases.append(("priced_lmax_excludes_calib", priced["ok"] == 1
                  and priced["lmax"] == 7405
                  and priced["prod_np"] == ceil10(80 + 7405 + 15) == 7500
                  and priced["per_depth"] == {0: 100, 2: 6500, 3: 7405}))
    cens4 = extract(FIXTURE_PRE + FIXTURE_NODES +
                    "FAIL: FAIL stage=halve loss_from_N=7000 :: deg_w=14: "
                    "min_abs_prec=-20 loss_from_N=7420\n"
                    "EXIT:4\nCHAIN DONE treeEXIT:4\nEXIT:4\n")
    cases.append(("censored4_fail_loss_counts", cens4["ok"] == 1
                  and cens4["verdict"] == "CENSORED"
                  and cens4["lmax"] == 7420 and cens4["prod_np"] is None))
    cens124 = extract(FIXTURE_PRE + FIXTURE_NODES + "EXIT:124\n")
    cases.append(("censored124", cens124["verdict"] == "CENSORED"))
    nores = extract(FIXTURE_PRE + FIXTURE_NODES + "EXIT:0\n")
    cases.append(("exit0_no_result_fails", nores["ok"] == 0))
    wrongt = extract(FIXTURE_PRE + FIXTURE_NODES +
                     "RESULT stoll_q t=15 s=5 cond2=1 stable=1 calib=1 "
                     "GRH=1 isoUsed=0\nEXIT:0\n")
    cases.append(("wrong_t_fails", wrongt["ok"] == 0))
    notree = extract(FIXTURE_HEAD + "RESULT stoll_q_toy t=18 pass=1\n")
    cases.append(("no_tree_fails", notree["ok"] == 0))
    for name, ok in cases:
        print(f"self_test {name}={'PASS' if ok else 'FAIL'}")
    passed = all(ok for _, ok in cases)
    print(f"RESULT t18_diag_extract self_test={int(passed)} "
          f"cases={len(cases)} T={T18_T} wrapper_T_flagged="
          f"{PROD_WRAPPER_T}")
    return 0 if passed else 4


def main(argv):
    if argv == ["--self-test"]:
        return self_test()
    if not argv:
        print("usage: t18_diag_extract.py <log>... | --self-test")
        print("RESULT t18_diag_extract pass=0 why=usage price=none")
        return 2
    rc = 0
    for name in argv:
        p = Path(name)
        if not p.exists():
            print(f"RESULT t18_diag_extract pass=0 why=missing:{name} "
                  "price=none")
            rc = 4
            continue
        rc = report(name, extract(p.read_text(errors="replace"))) or rc
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
