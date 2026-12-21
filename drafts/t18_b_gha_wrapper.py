"""t18 subset-diag wrapper for GitHub Actions (heavy-slot).

Armed port of drafts/t15_b_gha_wrapper.py chain per
drafts/now_t18.md: toy cap600 -> calib (y0=16) cap600 ->
tree reps 16,32 DIAG_N=7500 cap1800, inner GNU timeout per
step; dispatch timeout_minutes=60 is job headroom only, never
an inner-cap extension. DIAG_N=7500 basis: top of authorised
6500-7500 band; t15 B censored loss 6306 at N=6200 ceiling
(EXIT:4, no measured Lmax, cross-curve anchoring dead); t18
larger e=35/T=80/s=11; band top is judgement, not pricing.
Stale N=8660 banned; above 7500 needs Jason decision.

GHA-ONLY: driver hardcodes ~/miniforge3/envs/sage/bin/gp;
wrapper symlinks that path to runner apt gp and refuses if a
real file sits there, so local VM fails closed. Never run locally.

Labels: GRH-conditional (certifyMode=0/certifyResult=0,
certify unattempted), cond1=1, s=kerDim=11, kerSigmaDim=0,
isoUsed=0, kerDimUpper=11, slack=4, threshold=15, e=35, T=80,
Stage-1/halving subset-diag reps 16,32, not true-Ann, export
DISCARD, no verifier, no cond2/constancy claim. EXIT:4 =
precision exhaustion, EXIT:124 = inner-timeout wall; neither
is a cond2 failure. Diag EXIT:0 prices prod Np only, authorises
no prod launch. Caps frozen toy600/calib600/tree1800, gp-timeout600 tree.

DISPATCH: --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 REQUIRED.
Run 50853111127 dispatched on default R1.H1 (head 9ac88bc) where this
file does not exist: EXIT:2 No such file, zero wrapper code ran.

Exit contract: tree rc verbatim; preflight/gate 2; toy/calib rc
propagates; shape mismatches 4. No arguments accepted.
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
    DRIVER: "5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9",
    HELPER: "a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07",
    SELMER: "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850",
}
# DISCARD name kept; moved inside slot-out/ so heavy-slot.yml
# uploads it (only path deviation from card:127; echoed in START).
OUT_JSON = "slot-out/stoll_q_t18_subsetdiag16_32_v7_export_DISCARD.json"
TOY_LOG = "slot-out/t18b_toy.log"
CAL_LOG = "slot-out/t18b_calib.log"
TREE_LOG = "slot-out/t18b_tree.log"
TOY_CAP = 600
CAL_CAP = 600
TREE_CAP = 1800
DIAG_N = 7500
TOY_N = 220

_print_lock = threading.Lock()


def utc():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def fail(code, msg):
    print(f"GATE FAIL: {msg}", flush=True)
    print(f"RESULT t18_b_wrapper pass=0 gate_fail=1 exit={code}", flush=True)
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
    print(f"PREFLIGHT t18b wrapper {utc()} GHA-only GRH-conditional", flush=True)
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
    for f in (TOY_LOG, CAL_LOG, TREE_LOG, OUT_JSON):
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
            f"export_DISCARD sha256={sha256(OUT_JSON)} "
            f"size={Path(OUT_JSON).stat().st_size} path={OUT_JSON}",
            flush=True,
        )
    else:
        print("export_DISCARD=absent", flush=True)
    print(
        f"CHAIN DONE {utc()} treeEXIT:{tree_rc} "
        f"export_DISCARD={OUT_JSON} subset-diag reps16,32 "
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

    common_start = (
        "memGateB-substituted-GHA gp=apt "
        "queue=drafts/now_t18.md GRH-conditional "
        "cond1=true s=kerDim=11 isoUsed=0 "
        "subset-diag-not-prod export-discarded"
    )
    rc = run_step(
        "toy", TOY_CAP,
        ["--toy-batch", "--t", "18", "--selmer-json", SELMER,
         "--N", str(TOY_N), "--gp-helper", HELPER, "--gp-timeout", "300",
         "--d0-a", "0,1", "--d0-b", "1"],
        TOY_LOG,
        [f"START t18 subsetdiag toy v7 N220 cap600 gp-timeout300 "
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
         "--disk-reps", "16,32", "--N", str(TOY_N), "--guard", "10",
         "--branch", "A", "--sqrt-sign", "1", "--d0-a", "0,1",
         "--d0-b", "1", "--gp-helper", HELPER, "--gp-timeout", "300"],
        CAL_LOG,
        [f"START t18 subsetdiag calib v7 N220 cap600 gp-timeout300 "
         f"{utc()} IN-RUN disk y==0 mod4 reps=16,32 calib-y0=16 "
         f"branch A {common_start}"],
    )
    if rc != 0:
        print(f"CHAIN STOP calib EXIT:{rc} tree not run", flush=True)
        return rc
    if not re.search(r"y0=16 calib=1",
                     Path(CAL_LOG).read_text(errors="replace")):
        print("CHAIN STOP calib shape tree not run", flush=True)
        return 4

    memgate()  # re-checked before tree (card:154); fail -> exit 2
    tree_rc = run_step(
        "tree", TREE_CAP,
        ["--t", "18", "--selmer-json", SELMER,
         "--disk-mod", "4", "--disk-residue", "0",
         "--disk-reps", "16,32", "--N", str(DIAG_N), "--guard", "10",
         "--depth-cap", "40", "--branch", "A", "--sqrt-sign", "1",
         "--d0-a", "0,1", "--d0-b", "1",
         "--gp-helper", HELPER, "--gp-timeout", "600",
         "--output", OUT_JSON],
        TREE_LOG,
        [f"START t18 SUBSET-DIAG reps16,32 v7 N7500-bandtop "
         f"cap1800-frozen gp-timeout600 {utc()} IN-RUN "
         f"{common_start} auth=defaults-band6500-7500-top-judgement "
         "no-cond2-claim no-constancy-claim export-DISCARDED "
         f"export_DISCARD={OUT_JSON} no-verifier "
         "kerDimUpper=11 slack=4 Stage1-not-trueAnn",
         "DISK branch A y==0 mod4 FULL reps=4,8,12,16,20,24,28,32 "
         "RUN reps=16,32 ONLY (v2=4,5 worst classes; "
         "rep32 binding path)",
         "PRICE DIAG_N7500 band-top judgement not pricing "
         "t15-censored-loss6306-at-ceiling6200 t18-e35-T80-s11 "
         "cap1800-held-no-extension stale8660-banned"],
        heartbeat=True,
    )
    extraction(tree_rc)
    return tree_rc


if __name__ == "__main__":
    sys.exit(main())
