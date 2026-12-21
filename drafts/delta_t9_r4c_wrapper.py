"""t9 R4c certify diag wrapper, cap1800 frozen, heartbeat.

Scope: wrapper only. Building this file authorises nothing.
R4c (longer t9 certify) was NOT authorised by defaults
(drafts/defaults_launch.md, drafts/apply_r4b_fold_card.md);
R4b cap600 diag (GHA 50850919084) expired EXIT:124 at
passing p=37131307/47685028 (77.87%), Phase-1 linear floor
~771s, Phase-2 units cost unmeasured. This wrapper therefore
REFUSES to run the t9 slot unless env R4C_AUTHORIZED=1 is set
by main after a Jason decision naming cap1800. No silent cap
escalation: cap is a constant, no CLI/env override.

Slot: T=9 MODE=diag timeout 1800 gp -q drafts/certify_one.gp
(full bnfcertify + debug=1; cert=1 => delta_class=delta_unit=0
for t9, GRH removed at t9 only, slack B=2 paid outright;
cert!=1 / ABORT / EXIT:124 = record verbatim, no rerun, no
cap raise in-slot). Labels whole: t9 GRH-conditional,
kerDim=4/threshold6/slack2, cond1=0 genuine (paircheck PASS
50848701579, enlarged-Gamma still owed regardless), Stage-1.
Certify success does NOT repair cond1 or close any leaf.

Heartbeat: every 60s to stdout (slot.log via workflow tee):
elapsed, last passing-p / bound / pct, passing-p line count,
instantaneous rate since last beat, child RSS. Fixes R4b
friction (rate inferred from endpoints only).

Acceptance (main fold): artefact slot.log EXIT + GP RESULT
line `RESULT t9_certify mode=diag cert=...` verbatim; missing
GP RESULT = failure/expiry even if wrapper RESULT present.
Wrapper RESULT is bookkeeping only, never a cert claim.

Toy gate (light, no authorisation needed):
  R4C_TOY=1 python3 -u drafts/delta_t9_r4c_wrapper.py
runs T=3 MODE=full cap60, expects GP RESULT cert reported.

Dispatch (only after Jason authorises R4c cap1800):
  gh workflow run heavy-slot.yml \
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
    -f kind=python -f target=drafts/delta_t9_r4c_wrapper.py \
    -f env="R4C_AUTHORIZED=1" \
    -f inner_timeout_seconds=1900 -f timeout_minutes=60
(inner 1900 = wrapper overhead headroom; GP cap stays 1800.)

Exit contract: GP rc verbatim (124 expiry preserved);
preflight/authorisation refusal 2; EXIT:0 with missing GP
RESULT 4. No arguments accepted.
"""

import hashlib
import os
import re
import shutil
import subprocess
import sys
import threading
import time
from datetime import datetime, timezone
from pathlib import Path

GP_SCRIPT = "drafts/certify_one.gp"
GP_SCRIPT_SHA = (
    "ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8"
)
CAP = 1800          # frozen; Jason decision required to change
TOY_CAP = 60
HEARTBEAT_S = 60
LOG = "slot-out/t9_r4c_diag.log"
TOY_LOG = "slot-out/t9_r4c_toy.log"
PASSING = re.compile(r"passing p = (\d+) / (\d+)")

_lock = threading.Lock()
_state = {"lines": 0, "passing_lines": 0, "last_p": None,
          "bound": None, "last_line": "", "gp_result": None}


def utc():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def fail(code, msg):
    print(f"GATE FAIL: {msg}", flush=True)
    print(f"RESULT t9_r4c_wrapper pass=0 gate_fail=1 exit={code}",
          flush=True)
    raise SystemExit(code)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def child_rss_kib(pid):
    try:
        for ln in Path(f"/proc/{pid}/status").read_text().splitlines():
            if ln.startswith("VmRSS:"):
                return int(ln.split()[1])
    except OSError:
        pass
    return -1


def preflight(toy):
    print(f"PREFLIGHT t9_r4c wrapper {utc()} toy={int(toy)} "
          f"cap={TOY_CAP if toy else CAP} frozen", flush=True)
    if sys.argv[1:]:
        fail(2, f"no arguments accepted: {sys.argv[1:]}")
    if not toy and os.environ.get("R4C_AUTHORIZED") != "1":
        fail(2, "R4c not authorised: set R4C_AUTHORIZED=1 only "
                "after Jason decision naming cap1800")
    ref = os.environ.get("GITHUB_REF_NAME", "")
    print(f"github_ref={ref or 'unset'}", flush=True)
    if ref and ref != "Goormaghtigh.goormaghtigh_conjecture.R1.H2":
        fail(2, f"wrong dispatch ref {ref}; redispatch --ref R1.H2")
    if not Path(GP_SCRIPT).exists():
        fail(2, f"{GP_SCRIPT} missing")
    got = sha256(GP_SCRIPT)
    print(f"sha256 {got}  {GP_SCRIPT}", flush=True)
    if got != GP_SCRIPT_SHA:
        fail(2, f"pin drift {GP_SCRIPT}: {got} != {GP_SCRIPT_SHA}")
    gp = os.environ.get("GP_BIN") or shutil.which("gp") or str(
        Path.home() / "miniforge3/envs/sage/bin/gp")
    if not gp or not os.access(gp, os.X_OK):
        fail(2, "gp not executable (GP_BIN/PATH)")
    ver = subprocess.run([gp, "--version"], capture_output=True,
                         text=True, timeout=60)
    first = (ver.stdout or ver.stderr).splitlines()
    print(f"gp={gp} gp_version={first[0] if first else 'unknown'}",
          flush=True)
    Path("slot-out").mkdir(exist_ok=True)
    log = TOY_LOG if toy else LOG
    if Path(log).exists():
        fail(2, f"{log} exists; never overwrite")
    return gp, log


def run(gp, log_path, t, mode, cap):
    env = dict(os.environ, T=str(t), MODE=mode)
    argv = ["timeout", str(cap), gp, "-q", GP_SCRIPT]
    t0 = time.monotonic()
    stop = threading.Event()
    proc_holder = {}

    with open(log_path, "w") as log:
        def emit(line):
            with _lock:
                print(line, flush=True)
                log.write(line + "\n")
                log.flush()

        emit(f"START t9_r4c_wrapper {utc()} T={t} MODE={mode} "
             f"cap={cap} heartbeat_s={HEARTBEAT_S}")
        emit(f"CMD {' '.join(argv)}")

        def beat():
            prev_p, prev_t = None, t0
            while not stop.wait(HEARTBEAT_S):
                now = time.monotonic()
                with _lock:
                    last_p, bound = _state["last_p"], _state["bound"]
                    n_pass = _state["passing_lines"]
                    last = _state["last_line"][:120]
                pct = (f"{100.0 * last_p / bound:.2f}%"
                       if last_p is not None and bound else "na")
                rate = "na"
                if last_p is not None and prev_p is not None \
                        and now > prev_t:
                    rate = f"{(last_p - prev_p) / (now - prev_t):.0f}/s"
                if last_p is not None:
                    prev_p, prev_t = last_p, now
                pid = proc_holder.get("pid", -1)
                print(f"HEARTBEAT {utc()} elapsed_s={now - t0:.0f} "
                      f"passing_p={last_p}/{bound} pct={pct} "
                      f"rate={rate} passing_lines={n_pass} "
                      f"rss_kib={child_rss_kib(pid)} "
                      f"last={last!r}", flush=True)

        hb = threading.Thread(target=beat, daemon=True)
        hb.start()
        proc = subprocess.Popen(argv, env=env, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True,
                                bufsize=1)
        proc_holder["pid"] = proc.pid
        assert proc.stdout is not None
        for raw in proc.stdout:
            line = raw.rstrip("\n")
            with _lock:
                _state["lines"] += 1
                _state["last_line"] = line
                m = PASSING.search(line)
                if m:
                    _state["passing_lines"] += 1
                    _state["last_p"] = int(m.group(1))
                    _state["bound"] = int(m.group(2))
                if line.startswith("RESULT ") and "_certify" in line:
                    _state["gp_result"] = line
            emit(line)
        rc = proc.wait()
        stop.set()
        hb.join(timeout=5)
        elapsed = time.monotonic() - t0
        emit(f"EXIT:{rc}")
        emit(f"RESULT t9_r4c_wrapper exit={rc} cap={cap} "
             f"elapsed_s={elapsed:.0f} "
             f"passing_p={_state['last_p']}/{_state['bound']} "
             f"gp_result={'present' if _state['gp_result'] else 'absent'}")
    if rc == 0 and not _state["gp_result"]:
        print("GATE FAIL: EXIT:0 but GP RESULT absent = failure",
              flush=True)
        return 4
    return rc


def main():
    toy = os.environ.get("R4C_TOY") == "1"
    gp, log = preflight(toy)
    if toy:
        rc = run(gp, log, t=3, mode="full", cap=TOY_CAP)
    else:
        rc = run(gp, log, t=9, mode="diag", cap=CAP)
    raise SystemExit(rc)


if __name__ == "__main__":
    main()

# Friction footer:
# - Trouble: R4b cap600 expiry had no in-Phase-1 timestamps;
#   rate/curvature inferred from endpoints, Phase-2 unpriced.
#   Rule: diag wrappers heartbeat elapsed/last-p/rate/RSS
#   every 60s (this file); fold reads slot.log RESULT+EXIT.
# - Trouble: R4c longer cap is Jason-gated, yet a ready wrapper
#   invites silent dispatch. Rule: authorisation env gate
#   fails closed (exit 2) until Jason names cap1800; cap is a
#   constant with no override path.
# - Measure: next artefact is Jason decision record, then (if
#   authorised) one slot.log with heartbeats + GP RESULT or
#   EXIT:124 tail; 0 new R4 prep sheets.
