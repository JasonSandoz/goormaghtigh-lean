"""t10 quotient certify wrapper, cap900 frozen, heartbeat, env-gated.

Scope: wrapper only. Building this file authorises nothing.
Route 2 of drafts/design_delta_class_fix.md: quotient certify
bnfcertify(bnf,1) at t10, the smallest field where quotient mode
is unattempted (deg 19, log10|d_K|=35.48, computed clgp trivial,
fu=9; full certify EXIT:124 @900 already recorded). Quotient
expired at t9 @900 and C13 @3600, so cliff evidence says success
is unlikely; it remains the cheapest STRONG test in the queue.

Authorisation: this is decision D2 (bundled with D1 t9 cap1800).
The wrapper REFUSES to run the t10 slot unless env
T10_QUOTIENT_AUTHORIZED=1 is set by main after a Jason decision
naming t10 quotient cap900. No silent cap escalation: cap is a
constant, no CLI/env override, cap-shaped env vars refuse.

Slot: T=10 MODE=quotient timeout 900 gp -q drafts/certify_one.gp
Reading of outcomes (labels whole, never shortened):
  cert=1 => true Cl_K is a quotient of computed trivial clgp,
    hence Cl_K trivial and delta_class=0 at t10. This is the
    CLASS HALF ONLY: never quote as "field certified". Unit half
    delta_unit=0 comes from the separate delta_unit sweep; only
    the sum delta=0 is STRONG and feeds Stoll sigma.
  cert=0 => computed clgp wrong: STOP-and-rederive ambient at
    t10, no rerun, no cap raise in-slot.
  EXIT:124 => expiry finding; quotient route then priced dead
    at deg>=19, not retried at larger fields. Cap raise beyond
    900 is a fresh Jason decision, priced only if the log shows
    Phase-1 fraction >50% (quotient mode prints no debug
    passing-p lines, so fraction may be na = not priceable).
  ABORT (clgp/fu mismatch) => provenance failure, certify was
    never run on the Selmer exporter's bnf; record verbatim.
Labels: t10 GRH-conditional until cert=1 lands, kerDim=2,
threshold7, slack B=5, cond2 verifier ok=1 GRH-conditional
Stage-1 (not true-annihilator). Certify success closes no leaf
and discharges no Coleman/theory field.

Heartbeat: every 60s to stdout (slot.log via workflow tee):
elapsed, last stage line, passing-p/bound/pct if GP prints any
(quotient mode normally does not), passing-p line count,
instantaneous rate since last beat, child RSS. An expiry log
must self-localise (bnfinit vs certify) from stage lines.

Acceptance (main fold): artefact slot.log EXIT + GP RESULT line
`RESULT t10_certify mode=quotient cert=... clgp=1 fu=9 ...`
verbatim, head sha contains this wrapper; missing GP RESULT =
failure/expiry even if wrapper RESULT present. Wrapper RESULT
is bookkeeping only, never a cert claim.

Toy gate (light, no authorisation needed):
  T10_QUOTIENT_TOY=1 python3 -u drafts/t10_quotient_certify_wrapper.py
runs T=3 MODE=quotient cap60, expects GP RESULT cert reported.

Dispatch (only after Jason authorises D2 t10 quotient cap900):
  gh workflow run heavy-slot.yml \
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
    -f kind=python -f target=drafts/t10_quotient_certify_wrapper.py \
    -f env="T10_QUOTIENT_AUTHORIZED=1" \
    -f inner_timeout_seconds=1000 -f timeout_minutes=45
(inner 1000 = wrapper overhead headroom; GP cap stays 900.
Explicit --ref is mandatory: dispatch without it checks out the
default H1 branch where this target is absent.)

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
CAP = 900           # frozen; Jason decision (D2) required to change
TOY_CAP = 60
HEARTBEAT_S = 60
LOG = "slot-out/t10_quotient_certify.log"
TOY_LOG = "slot-out/t10_quotient_toy.log"
PASSING = re.compile(r"passing p = (\d+) / (\d+)")
CERT = re.compile(r"\bcert=(\S+)")
CAP_ENV = ("T10_CAP", "CAP", "TIMEOUT", "INNER_TIMEOUT_SECONDS")

_lock = threading.Lock()
_state = {"lines": 0, "passing_lines": 0, "last_p": None,
          "bound": None, "last_line": "", "last_stage": "",
          "gp_result": None}


def utc():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def fail(code, msg):
    print(f"GATE FAIL: {msg}", flush=True)
    print(f"RESULT t10_quotient_wrapper pass=0 gate_fail=1 exit={code}",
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
    print(f"PREFLIGHT t10_quotient wrapper {utc()} toy={int(toy)} "
          f"cap={TOY_CAP if toy else CAP} frozen", flush=True)
    if sys.argv[1:]:
        fail(2, f"no arguments accepted: {sys.argv[1:]}")
    for var in CAP_ENV:
        if os.environ.get(var):
            fail(2, f"cap override env {var} refused; cap is a "
                    f"constant, Jason decision required to change")
    if not toy and os.environ.get("T10_QUOTIENT_AUTHORIZED") != "1":
        fail(2, "t10 quotient not authorised: set "
                "T10_QUOTIENT_AUTHORIZED=1 only after Jason "
                "decision D2 naming cap900")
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

        emit(f"START t10_quotient_wrapper {utc()} T={t} MODE={mode} "
             f"cap={cap} heartbeat_s={HEARTBEAT_S}")
        emit(f"CMD {' '.join(argv)}")

        def beat():
            prev_p, prev_t = None, t0
            while not stop.wait(HEARTBEAT_S):
                now = time.monotonic()
                with _lock:
                    last_p, bound = _state["last_p"], _state["bound"]
                    n_pass = _state["passing_lines"]
                    stage = _state["last_stage"][:120]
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
                      f"stage={stage!r} last={last!r}", flush=True)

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
                if line.startswith("stage "):
                    _state["last_stage"] = line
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
        cert = "absent"
        if _state["gp_result"]:
            m = CERT.search(_state["gp_result"])
            cert = m.group(1) if m else "unparsed"
            if "ABORT" in _state["gp_result"]:
                cert = "ABORT"
        emit(f"EXIT:{rc}")
        emit(f"RESULT t10_quotient_wrapper exit={rc} cap={cap} "
             f"elapsed_s={elapsed:.0f} cert={cert} "
             f"passing_p={_state['last_p']}/{_state['bound']} "
             f"gp_result={'present' if _state['gp_result'] else 'absent'}")
    if rc == 0 and not _state["gp_result"]:
        print("GATE FAIL: EXIT:0 but GP RESULT absent = failure",
              flush=True)
        return 4
    return rc


def main():
    toy = os.environ.get("T10_QUOTIENT_TOY") == "1"
    gp, log = preflight(toy)
    if toy:
        rc = run(gp, log, t=3, mode="quotient", cap=TOY_CAP)
    else:
        rc = run(gp, log, t=10, mode="quotient", cap=CAP)
    raise SystemExit(rc)


if __name__ == "__main__":
    main()

# Friction footer:
# - Trouble: quotient success is routinely overquoted as "field
#   certified"; it certifies the class half only, units come
#   from the delta_unit sweep. Rule: outcome readings are
#   spelled whole in this header and wrapper RESULT carries
#   cert= verbatim from the GP line, never a paraphrase.
# - Trouble: quotient mode has no debug passing-p stream, so an
#   EXIT:124 log cannot price a cap raise by Phase-1 fraction.
#   Rule: heartbeat stage/last-line/RSS every 60s so expiry at
#   least localises bnfinit vs certify; fraction=na means the
#   cap raise is unpriceable, not implicitly justified.
# - Trouble: a ready wrapper invites silent dispatch of a
#   Jason-gated slot (D2). Rule: authorisation env gate fails
#   closed (exit 2), cap is a constant, cap-shaped env vars
#   refuse, log never overwrites.
# - Measure: next artefact is Jason D1/D2 decision record, then
#   (if authorised) one slot.log with GP RESULT cert=1/0/ABORT
#   or EXIT:124 tail; 0 new t10 quotient prep sheets.
