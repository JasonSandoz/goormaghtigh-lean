"""t18 cond2 production wrapper for GitHub Actions (heavy-slot).

GATED: refuses unless env T18_PROD_N and T18_DIAG_LMAX are set
from a landed full/subset diag LOSSCHECK, with
T18_PROD_N == ceil10(80 + T18_DIAG_LMAX + 15) (T=80, margin 15).
No diag pricing on disk: subset diag reps16,32 N=7500 ran
EXIT:4 (run 50853836543), no measured Lmax; this wrapper
must not be dispatched with invented N/Lmax.
Prod tree cap is NOT asserted here: env T18_PROD_CAP and
T18_PROD_CAP_DECISION (recorded Jason decision, with Lmax in
hand) are required; absent either, fail closed. No default cap.

Chain: toy cap600 -> calib full reps cap600 -> prod full reps
4,8,12,16,20,24,28,32 cap=T18_PROD_CAP -> Q-verifier same slot.
Acceptance conjunctive: prod RESULT cond2=1 stable=1 calib=1
GRH=1 AND verifier RESULT ok=1 AND export JSON in slot-out/.
Missing RESULT = failure. Labels: GRH-conditional, cond1=1,
s=kerDim=11, kerSigmaDim=0, isoUsed=0, kerDimUpper=11, slack=4,
threshold=15, e=35, T=80, Stage-1/halving not true-Ann.
EXIT:4 precision exhaustion / EXIT:124 wall: no cond2 claim,
no cap/N raise without Jason decision.

GHA-ONLY (apt gp symlink, fails closed locally), dispatch
--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2, env via
heavy-slot env input: T18_PROD_N=<n> T18_DIAG_LMAX=<lmax>
T18_PROD_CAP=<seconds> T18_PROD_CAP_DECISION=<jason-decision-ref>.
"""

import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import threading
from datetime import datetime, timezone
from pathlib import Path

DRIVER = "drafts/stoll_halving_v7.py"
HELPER = "drafts/stoll_halving_hilbert_fast.gp"
SELMER = "drafts/t18_selmer_fast_v3.json"
PINS = {
    "drafts/stoll_q_verifier.py": "0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee",
    DRIVER: "5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9",
    HELPER: "a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07",
    SELMER: "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850",
}
# Export inside slot-out/ so heavy-slot.yml uploads it.
OUT_JSON = "slot-out/stoll_q_t18_prod_v7_export.json"
TOY_LOG = "slot-out/t18prod_toy.log"
CAL_LOG = "slot-out/t18prod_calib.log"
TREE_LOG = "slot-out/t18prod_tree.log"
VERIFY_LOG = "slot-out/t18prod_verify.log"
VERIFIER = "drafts/stoll_q_verifier.py"
TOY_CAP = 600
CAL_CAP = 600
FULL_REPS = "4,8,12,16,20,24,28,32"
TOY_N = 220

_print_lock = threading.Lock()


def utc():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def fail(code, msg):
    print(f"GATE FAIL: {msg}", flush=True)
    print(f"RESULT t18_cond2_prod_wrapper pass=0 gate_fail=1 exit={code}", flush=True)
    raise SystemExit(code)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def meminfo_mib():
    vals = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        key, _, rest = line.partition(":")
        if key in ("MemAvailable", "SwapFree"):
            vals[key] = int(rest.split()[0]) // 1024
    return vals.get("MemAvailable", 0), vals.get("SwapFree", 0)


def memgate():
    avail, swap = meminfo_mib()
    print(
        f"memGateB=SUBSTITUTED-GHA avail={avail}Mi swapFree={swap}Mi "
        "req>=1024/512",
        flush=True,
    )
    if avail < 1024 or swap < 512:
        fail(2, "memGateB substituted-GHA floor; record and stop, never lower")


def preflight():
    print(f"PREFLIGHT t18prod wrapper {utc()} GHA-only GRH-conditional", flush=True)
    try:
        head = subprocess.run(
            ["git", "rev-parse", "HEAD"],
            capture_output=True, text=True, timeout=30,
        ).stdout.strip() or "unknown"
    except Exception:
        head = "unknown"
    print(f"head={head}", flush=True)
    ref = os.environ.get("GITHUB_REF_NAME", "")
    print(f"github_ref={ref or 'unset'}", flush=True)
    if ref and ref != "Goormaghtigh.goormaghtigh_conjecture.R1.H2":
        fail(2, f"wrong dispatch ref {ref}; redispatch --ref R1.H2")
    avail, swap = meminfo_mib()
    print(f"memAvailable={avail}Mi swapFree={swap}Mi", flush=True)

    for path, pin in PINS.items():
        got = sha256(path) if Path(path).exists() else "missing"
        print(f"sha256 {got}  {path}", flush=True)
        if got != pin:
            fail(2, f"pin drift {path}: {got} != {pin}; stop + reprice")

    d = json.loads(Path(SELMER).read_text())
    s = d["stollSigma"]
    assert d["t"] == 18 and d["branch"] == "A" and d["degree"] == 35
    assert s["cond1"] is True, s.get("cond1")
    assert len(s["sigmaMatrix"]) == 37
    assert len(s["sigmaMatrix"][0]) == d["kerDim"] == 11
    assert s["localDim"] == s["rankAug"] == 37 and s["complete"] is True
    assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"])
    assert d["isoUsed"] == 0 and d["depUsed"] == 0
    assert d["slack"] == 4 and d["kerDimUpper"] == 11
    assert d["threshold"] == 15 and d["gate"] == "PASS_threshold"
    assert d["Md0ok"] == 1
    assert d["provenance"]["certifyMode"] == 0
    assert d["provenance"]["certifyResult"] == 0
    print(
        "GATE OK cond1=true s=kerDim=11 kerSigmaDim=0 isoUsed=0 "
        "slack=4 GRH-conditional",
        flush=True,
    )

    Path("slot-out").mkdir(exist_ok=True)
    for f in (TOY_LOG, CAL_LOG, TREE_LOG, VERIFY_LOG, OUT_JSON):
        if Path(f).exists():
            fail(2, f"{f} exists; never overwrite")

    # Blocker 1 fix: symlink the driver's hardcoded gp path to apt gp.
    gp_apt = shutil.which("gp")
    if not gp_apt or not os.access(gp_apt, os.X_OK):
        fail(2, "apt gp not executable")
    link = Path.home() / "miniforge3/envs/sage/bin/gp"
    if link.is_symlink():
        if link.resolve() != Path(gp_apt).resolve():
            fail(2, f"{link} symlink target drift")
    elif link.exists():
        fail(2, f"{link} exists and is not our symlink; refusing")
    else:
        link.parent.mkdir(parents=True, exist_ok=True)
        link.symlink_to(gp_apt)
    assert os.access(link, os.X_OK)
    print(f"gp_link={link} -> {gp_apt}", flush=True)
    ver = subprocess.run(
        [gp_apt, "--version"], capture_output=True, text=True, timeout=60,
    )
    first = (ver.stdout or ver.stderr).splitlines()
    print(f"gp_version={first[0] if first else 'unknown'}", flush=True)

    memgate()


def prod_n():
    n_raw, l_raw = os.environ.get("T18_PROD_N",""), os.environ.get("T18_DIAG_LMAX","")
    if not n_raw.isdigit() or not l_raw.isdigit():
        fail(2, "T18_PROD_N/T18_DIAG_LMAX unset: diag pricing required, no invented N")
    n, lmax = int(n_raw), int(l_raw)
    expect = -(-(80 + lmax + 15) // 10) * 10
    print(f"prod_N={n} diag_Lmax={lmax} expect_ceil10_80_Lmax_15={expect}", flush=True)
    if n != expect:
        fail(2, f"prod N {n} != priced {expect}; stop + reprice")
    return n


def prod_cap():
    cap_raw = os.environ.get("T18_PROD_CAP", "")
    decision = os.environ.get("T18_PROD_CAP_DECISION", "").strip()
    if not cap_raw.isdigit() or int(cap_raw) <= 0 or not decision:
        fail(2, "T18_PROD_CAP/T18_PROD_CAP_DECISION unset: prod cap "
                "is a Jason decision with Lmax in hand, no default")
    cap = int(cap_raw)
    print(f"prod_cap={cap} cap_decision={decision}", flush=True)
    return cap, decision


def run_step(name, cap, args, log_path, start_lines, heartbeat=False):
    argv = ["timeout", str(cap), "python3", "-u", DRIVER, *args]
    stop_hb = threading.Event()
    with open(log_path, "w") as log:
        def emit(line):
            with _print_lock:
                print(line, flush=True)
                log.write(line + "\n")
                log.flush()

        for line in start_lines:
            emit(line)
        emit(f"CMD {' '.join(argv)}")

        def beat():
            while not stop_hb.wait(60):
                try:
                    n = sum(
                        1 for ln in Path(log_path).read_text(
                            errors="replace").splitlines()
                        if ln.startswith("NODE")
                    )
                except OSError:
                    n = 0
                with _print_lock:  # stdout only; log stays clean
                    print(f"HEARTBEAT {utc()} {n} NODEs", flush=True)

        hb = None
        if heartbeat:
            hb = threading.Thread(target=beat, daemon=True)
            hb.start()
        proc = subprocess.Popen(
            argv, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, bufsize=1,
        )
        assert proc.stdout is not None
        for line in proc.stdout:
            emit(line.rstrip("\n"))
        rc = proc.wait()
        stop_hb.set()
        if hb is not None:
            hb.join(timeout=5)
        emit(f"EXIT:{rc}")
    return rc


def extraction(tree_rc):
    text = Path(TREE_LOG).read_text(errors="replace") \
        if Path(TREE_LOG).exists() else ""
    nodes = []
    for ln in text.splitlines():
        if not ln.startswith("NODE"):
            continue
        f = dict(re.findall(r"(stage|rep|depth|loss_from_N)=([a-z_0-9]+)", ln))
        if len(f) == 4:
            nodes.append((int(f["loss_from_N"]), int(f["rep"]),
                          f["stage"], int(f["depth"])))
    print("NODE max loss by rep/stage (both stability trees):", flush=True)
    best = {}
    for loss, rep, stage, depth in nodes:
        key = (rep, stage)
        if key not in best or loss > best[key][0]:
            best[key] = (loss, depth)
    for (rep, stage), (loss, depth) in sorted(
        best.items(), key=lambda kv: -kv[1][0]
    )[:10]:
        print(f"{loss} rep={rep} stage={stage} depth={depth}", flush=True)
    print("deepest depth per rep:", flush=True)
    deepest = {}
    for _loss, rep, _stage, depth in nodes:
        deepest[rep] = max(deepest.get(rep, 0), depth)
    for rep in sorted(deepest):
        print(f"rep={rep} depth={deepest[rep]}", flush=True)
    top3 = sorted((n[0] for n in nodes), reverse=True)[:3]
    print(f"top3 loss_from_N={top3}", flush=True)
    tail = [ln for ln in text.splitlines()
            if re.match(r"^(RESULT|FAIL|EXIT:)", ln)][-5:]
    for ln in tail:
        print(ln, flush=True)
    if Path(OUT_JSON).exists():
        print(
            f"export_prod sha256={sha256(OUT_JSON)} "
            f"size={Path(OUT_JSON).stat().st_size} path={OUT_JSON}",
            flush=True,
        )
    else:
        print("export_prod=absent", flush=True)
    print(
        f"CHAIN DONE {utc()} treeEXIT:{tree_rc} "
        f"export_prod={OUT_JSON} prod full-reps "
        "export-discarded GRH-conditional s=kerDim=11 isoUsed=0 "
        "no-cond2-claim",
        flush=True,
    )


def main():
    if len(sys.argv) != 1:
        print("GATE FAIL: wrapper takes no arguments", flush=True)
        return 2
    try:
        preflight()
    except (AssertionError, KeyError, TypeError, IndexError) as e:
        print(f"GATE FAIL: export shape drift {e!r}", flush=True)
        return 2

    n_prod = prod_n()
    tree_cap, cap_decision = prod_cap()
    common_start = (
        "memGateB-substituted-GHA gp=apt "
        "queue=drafts/now_t18.md GRH-conditional "
        "cond1=true s=kerDim=11 isoUsed=0 "
        "cond2-prod full-reps verifier-same-slot"
    )
    rc = run_step(
        "toy", TOY_CAP,
        ["--toy-batch", "--t", "18", "--selmer-json", SELMER,
         "--N", str(TOY_N), "--gp-helper", HELPER, "--gp-timeout", "300",
         "--d0-a", "0,1", "--d0-b", "1"],
        TOY_LOG,
        [f"START t18 prod toy v7 N220 cap600 gp-timeout300 "
         f"{utc()} IN-RUN {common_start}"],
    )
    if rc != 0:
        print(f"CHAIN STOP toy EXIT:{rc} calib/tree not run", flush=True)
        return rc
    if not re.search(r"pass=1(?!\d)", Path(TOY_LOG).read_text(errors="replace")):
        print("CHAIN STOP toy shape pass=1 absent calib/tree not run",
              flush=True)
        return 4

    rc = run_step(
        "calib", CAL_CAP,
        ["--calibration-only", "--t", "18", "--selmer-json", SELMER,
         "--disk-mod", "4", "--disk-residue", "0",
         "--disk-reps", FULL_REPS, "--N", str(TOY_N), "--guard", "10",
         "--branch", "A", "--sqrt-sign", "1", "--d0-a", "0,1",
         "--d0-b", "1", "--gp-helper", HELPER, "--gp-timeout", "300"],
        CAL_LOG,
        [f"START t18 prod calib v7 N220 cap600 gp-timeout300 "
         f"{utc()} IN-RUN disk y==0 mod4 reps=full calib-y0=4 "
         f"branch A {common_start}"],
    )
    if rc != 0:
        print(f"CHAIN STOP calib EXIT:{rc} tree not run", flush=True)
        return rc
    if not re.search(r"y0=4 calib=1",
                     Path(CAL_LOG).read_text(errors="replace")):
        print("CHAIN STOP calib shape tree not run", flush=True)
        return 4

    memgate()  # re-checked before tree (card:154); fail -> exit 2
    tree_rc = run_step(
        "tree", tree_cap,
        ["--t", "18", "--selmer-json", SELMER,
         "--disk-mod", "4", "--disk-residue", "0",
         "--disk-reps", FULL_REPS, "--N", str(n_prod), "--guard", "10",
         "--depth-cap", "40", "--branch", "A", "--sqrt-sign", "1",
         "--d0-a", "0,1", "--d0-b", "1",
         "--gp-helper", HELPER, "--gp-timeout", "600",
         "--output", OUT_JSON],
        TREE_LOG,
        [f"START t18 COND2-PROD full-reps v7 N{n_prod} "
         f"cap{tree_cap} cap_decision={cap_decision} gp-timeout600 {utc()} IN-RUN "
         f"{common_start} priced-from-diag-Lmax "
         f"export_prod={OUT_JSON} verifier-same-slot "
         "kerDimUpper=11 slack=4 Stage1-not-trueAnn GRH-conditional",
         "DISK branch A y==0 mod4 FULL reps=4,8,12,16,20,24,28,32"],
        heartbeat=True,
    )
    extraction(tree_rc)
    if tree_rc != 0:
        print(f"CHAIN STOP prod EXIT:{tree_rc} verifier not run no-cond2-claim", flush=True)
        return tree_rc
    tree_text = Path(TREE_LOG).read_text(errors="replace")
    for pat in (r"RESULT stoll_q t=18 .*cond2=1", r"stable=1", r"calib=1", r"GRH=1"):
        if not re.search(pat, tree_text):
            print(f"CHAIN FAIL prod RESULT pattern absent: {pat}", flush=True)
            return 4
    if not Path(OUT_JSON).exists():
        print("CHAIN FAIL export JSON absent", flush=True)
        return 4
    # verifier CLI is positional, not driver-style: run directly
    with open(VERIFY_LOG, "w") as log:
        argv = ["timeout", "600", "python3", "-u", VERIFIER, OUT_JSON, SELMER]
        log.write(f"CMD {' '.join(argv)}\n")
        proc = subprocess.run(argv, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True)
        log.write(proc.stdout)
        log.write(f"VERIFY_EXIT:{proc.returncode}\n")
        print(proc.stdout, end="", flush=True)
        print(f"VERIFY_EXIT:{proc.returncode}", flush=True)
        vrc = proc.returncode
    if vrc != 0 or not re.search(r"RESULT stoll_q_verifier t=18 .*ok=1",
                                 Path(VERIFY_LOG).read_text(errors="replace")):
        print("CHAIN FAIL verifier ok=1 absent no-cond2-claim", flush=True)
        return 4
    print(f"RESULT t18_cond2_prod pass=1 cond2=1 verifier_ok=1 N={n_prod} "
          f"export_sha256={sha256(OUT_JSON)} GRH-conditional s=11 isoUsed=0 "
          "Stage1-not-trueAnn", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
