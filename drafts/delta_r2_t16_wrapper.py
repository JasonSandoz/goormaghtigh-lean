#!/usr/bin/env python3
"""R2 Slot V t16 main-only wrapper (H2 swarm76 8/10). WRITTEN, NOT RUN by swarm.

Implements drafts/r2_slotv_t16_run_card.md (wrapper/gates/decision tree)
+ drafts/delta_t16_slotv_exact.md + drafts/delta_r2_next_exact.md.
Launch is main-agent only, main-held foreground, serialised: one heavy
CAS at a time, no concurrent Lean check. Nothing committed/pushed/
submitted without Jason approval. Do NOT run from a swarm subagent.

Pinned (card sec.0): script drafts/t16_sgen_valuations.gp sha256
ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30;
export drafts/t16_selmer_fast_v3.json sha256
dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a;
log drafts/pari_20261220_t16_sgen_valuations.log (frozen name, no-overwrite);
cap 300 s frozen; parisize 2000000000 pinned in script, never shrunk.
Expected RESULT (pre-registered, s=0 is landed identification, not failure):
  RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1

Memory gate, computed + logged at launch minute from /proc/meminfo
(MemAvailable, never MemFree):
  Gate B+D (Jason defaults 2026-12-21): MemAvailable >= 1024 MiB AND
  SwapFree >= 512 MiB. (D = platform RAM/balloon ask in parallel; the
  numeric gate is B.)
  Stricter card gate, verbatim (r2_slotv_t16_run_card.md sec.1.3):
  "Variant A (in force unless Jason amends): MemAvailable >= 2560 MiB,
   logged in START as memGate=pass(>=2560Mi)."
  delta_t16_slotv_exact.md sec.0/sec.2 and delta_r2_next_exact.md sec.1
  record Jason's 2026-12-21 defaults approval putting variant B in force.
  Stricter wins by default in this wrapper: without the explicit flag
  below it enforces the componentwise stricter gate
  MemAvailable >= 2560 MiB AND SwapFree >= 512 MiB. Main may invoke
  --variant-b-jason-approved-20261221 to enforce B+D instead, citing
  that recorded approval; the choice and both computations are logged
  in START (or in the pre-log REFUSE line), so the log self-describes
  its gate. Never lower either gate silently; deferral is correct.

Usage (main agent only, held foreground to EXIT):
  python3 drafts/delta_r2_t16_wrapper.py --main-agent-held \
      [--variant-b-jason-approved-20261221]
  python3 drafts/delta_r2_t16_wrapper.py --check-only \
      [--variant-b-jason-approved-20261221]   # gates/shas/greps only;
                                              # creates no log, runs no CAS
Exit codes: 99 = REFUSE pre-log (log name unburned, nothing ran);
child rc otherwise (124 = cap300 timeout, 128+sig = trapped signal);
3 = child EXIT:0 but RESULT missing/not exact (defect stop, card sec.3).
PASS is RESULT-scored from the log, never wrapper rc alone.
"""
import argparse
import hashlib
import os
import re
import resource
import signal
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LOG = REPO / "drafts/pari_20261220_t16_sgen_valuations.log"
SCRIPT = REPO / "drafts/t16_sgen_valuations.gp"
SCRIPT_SHA = "ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30"
EXPORT = REPO / "drafts/t16_selmer_fast_v3.json"
EXPORT_SHA = "dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a"
import os, shutil
GP = Path(os.environ.get("GP_BIN") or (Path.home() / "miniforge3/envs/sage/bin/gp" if (Path.home() / "miniforge3/envs/sage/bin/gp").exists() else shutil.which("gp") or "gp"))
CAP_S = 300
EXPECTED_RESULT = ("RESULT t16_valuations rankV=40 kerVdim=16 "
                   "permBlock=1 unitValsZero=1 decPinned=1")
HEARTBEAT_S = 30
# Gate B+D numeric part; stricter card Variant A avail floor.
BD_AVAIL_MI, BD_SWAP_MI = 1024, 512
CARD_A_AVAIL_MI = 2560


def sha256_of(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def meminfo_mi() -> dict:
    out = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        m = re.match(r"^(MemAvailable|SwapFree|Balloon):\s+(\d+) kB", line)
        if m:
            out[m.group(1)] = int(m.group(2)) // 1024
    return out


def running_cas() -> list:
    """Pids whose comm is gp/sage/lean/lake, excluding self/ancestors."""
    mine = {os.getpid()}
    pid = os.getpid()
    while pid > 1:
        try:
            pid = int(Path(f"/proc/{pid}/stat").read_text().rsplit(") ", 1)[1].split()[1])
        except Exception:
            break
        mine.add(pid)
    found = []
    for d in Path("/proc").iterdir():
        if not d.name.isdigit() or int(d.name) in mine:
            continue
        try:
            comm = (d / "comm").read_text().strip()
        except Exception:
            continue
        if comm in ("gp", "sage", "lean", "lake") or comm.startswith("gp-"):
            found.append(f"{comm}:{d.name}")
    return found


def gate(variant_b: bool):
    """Return (ok, label, detail) with B+D and stricter-card computations."""
    mi = meminfo_mi()
    avail, swap, balloon = mi.get("MemAvailable", 0), mi.get("SwapFree", 0), mi.get("Balloon", 0)
    bd_ok = avail >= BD_AVAIL_MI and swap >= BD_SWAP_MI
    strict_ok = avail >= CARD_A_AVAIL_MI and swap >= BD_SWAP_MI
    if variant_b:
        ok, label = bd_ok, ">=1024Mi+swapFree>=512Mi"
        enforced = "B+D(variant-B,Jason-approved-2026-12-21)"
    else:
        ok, label = strict_ok, ">=2560Mi+swapFree>=512Mi"
        enforced = "stricter-card-VariantA+B-swap(default)"
    detail = (f"avail={avail}Mi swapFree={swap}Mi balloon={balloon}Mi "
              f"gateBD_computed={'pass' if bd_ok else 'FAIL'}"
              f"(>={BD_AVAIL_MI}Mi+swapFree>={BD_SWAP_MI}Mi) "
              f"stricter_card_gate='Variant A: MemAvailable >= 2560 MiB' "
              f"stricter_computed={'pass' if strict_ok else 'FAIL'} "
              f"enforced={enforced}")
    return ok, label, detail


def preflight(variant_b: bool):
    """All pre-log refusals. Returns (label, gate_detail) or exits 99."""
    def refuse(msg):
        print(f"REFUSE {msg} driver-not-started log-not-created", flush=True)
        sys.exit(99)
    if LOG.exists():
        refuse(f"log-exists {LOG.relative_to(REPO)} (name collision; stop, never overwrite)")
    if not SCRIPT.is_file():
        refuse(f"script-missing {SCRIPT.relative_to(REPO)}")
    if not (GP.is_file() and os.access(GP, os.X_OK)):
        refuse(f"gp-not-executable {GP}")
    if sha256_of(SCRIPT) != SCRIPT_SHA:
        refuse(f"script-sha-drift {SCRIPT.relative_to(REPO)} (stop, re-date card)")
    if not EXPORT.is_file() or sha256_of(EXPORT) != EXPORT_SHA:
        refuse(f"export-sha-drift {EXPORT.relative_to(REPO)}")
    text = SCRIPT.read_text(errors="replace")
    if EXPORT_SHA not in text:
        refuse("export-sha-not-asserted-in-script")
    if re.search(r"(?m)^\\[^\\]", text):
        refuse("single-backslash comment lines in script")
    if re.search(r"bnf(certify|init)\(", text):
        refuse("bnfinit/bnfcertify call present in script (nf-only slot)")
    if not re.search(r"default\(parisize,\s*2000000000\)", text):
        refuse("parisize-not-pinned-2e9 in script (gate arithmetic void)")
    busy = running_cas()
    if busy:
        refuse(f"exclusivity gp/sage/lean/lake already running: {','.join(busy)}")
    ok, label, detail = gate(variant_b)
    if not ok:
        refuse(f"memGate {detail} gate={label}")
    return label, detail


def rss_mib(pid: int) -> float:
    """VmRSS of pid + descendants, MiB (sampled peak; rusage is authoritative)."""
    total_kb = 0
    stack = [pid]
    seen = set()
    while stack:
        p = stack.pop()
        if p in seen:
            continue
        seen.add(p)
        try:
            for line in Path(f"/proc/{p}/status").read_text().splitlines():
                if line.startswith("VmRSS:"):
                    total_kb += int(line.split()[1])
        except Exception:
            pass
        try:
            for task in Path(f"/proc/{p}/task").iterdir():
                kids = (task / "children").read_text().split()
                stack.extend(int(k) for k in kids)
        except Exception:
            pass
    return total_kb / 1024.0


def last_stage() -> str:
    stage = "none"
    try:
        for line in LOG.read_text(errors="replace").splitlines():
            if line.startswith("stage "):
                stage = line.split()[1]
    except Exception:
        pass
    return stage


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--main-agent-held", action="store_true",
                    help="required to launch; main agent holds foreground to EXIT")
    ap.add_argument("--check-only", action="store_true",
                    help="preflight gates/shas/greps only; no log, no CAS")
    ap.add_argument("--variant-b-jason-approved-20261221", action="store_true",
                    help="enforce gate B+D (>=1024Mi+swap>=512Mi) citing Jason's "
                         "2026-12-21 defaults approval; default is stricter card gate")
    args = ap.parse_args()
    variant_b = args.variant_b_jason_approved_20261221

    label, detail = preflight(variant_b)
    if args.check_only:
        print(f"CHECK-ONLY pass {detail} memGate=pass({label}) cap{CAP_S} "
              f"script_sha256={SCRIPT_SHA} log={LOG.relative_to(REPO)} (absent, unburned)")
        return 0
    if not args.main_agent_held:
        print("REFUSE main-only: pass --main-agent-held (held foreground, "
              "serialised); log-not-created", flush=True)
        return 99

    # No-overwrite: O_EXCL create is the guard (preflight checked, race-safe here).
    try:
        fd = os.open(LOG, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
    except FileExistsError:
        print(f"REFUSE log-exists {LOG.relative_to(REPO)} (never overwrite)", flush=True)
        return 99
    logf = os.fdopen(fd, "a", buffering=1)
    start = time.monotonic()
    utc = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    logf.write(f"START t16_sgen_valuations {utc} cap{CAP_S} pid={os.getpid()} "
               f"{detail} memGate=pass({label}) gp_path={GP} "
               f"script={SCRIPT.relative_to(REPO)} script_sha256={SCRIPT_SHA} "
               f"expected=kerVdim16-s0\n")
    logf.write(f"{SCRIPT_SHA}  {SCRIPT.relative_to(REPO)}\n")
    logf.write(f"{EXPORT_SHA}  {EXPORT.relative_to(REPO)}\n")
    logf.flush(); os.fsync(logf.fileno())

    child = subprocess.Popen([str(GP), "-q", str(SCRIPT)],
                             stdin=subprocess.DEVNULL, stdout=logf,
                             stderr=subprocess.STDOUT, cwd=REPO,
                             start_new_session=True)
    caught = {}

    def on_signal(signum, _frame):
        caught["sig"] = signum
        try:
            os.killpg(child.pid, signal.SIGTERM)
        except Exception:
            pass
    signal.signal(signal.SIGTERM, on_signal)
    signal.signal(signal.SIGINT, on_signal)

    peak_rss = 0.0
    last_beat = 0.0
    timed_out = False
    while True:
        rc = child.poll()
        peak_rss = max(peak_rss, rss_mib(child.pid))
        elapsed = time.monotonic() - start
        if rc is not None:
            break
        if elapsed >= CAP_S and not timed_out:
            timed_out = True
            try:
                os.killpg(child.pid, signal.SIGTERM)
            except Exception:
                pass
            try:
                child.wait(timeout=10)
            except subprocess.TimeoutExpired:
                try:
                    os.killpg(child.pid, signal.SIGKILL)
                except Exception:
                    pass
                child.wait()
            rc = child.returncode
            break
        if elapsed - last_beat >= HEARTBEAT_S:
            last_beat = elapsed
            beat = (f"heartbeat wrapper elapsed_s={elapsed:.0f} cap{CAP_S} "
                    f"child_pid={child.pid} stage={last_stage()} "
                    f"log_bytes={LOG.stat().st_size} peak_rss_mib_sofar={peak_rss:.0f}")
            logf.write(beat + "\n"); logf.flush()
            print(beat, flush=True)
        time.sleep(0.5)

    wall = time.monotonic() - start
    rusage_peak_mib = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss / 1024.0
    peak_rss = max(peak_rss, rusage_peak_mib)
    if timed_out:
        exit_rc = 124
        logf.write(f"EXIT:124 TIMEOUT cap{CAP_S} stage={last_stage()} "
                   f"wall_s={wall:.1f} peak_rss_mib={peak_rss:.0f}\n")
    elif "sig" in caught:
        signum = caught["sig"]
        exit_rc = 128 + signum
        logf.write(f"EXIT:{exit_rc} SIGNAL={signal.Signals(signum).name} "
                   f"stage={last_stage()} wall_s={wall:.1f} peak_rss_mib={peak_rss:.0f}\n")
    else:
        exit_rc = rc if rc >= 0 else 128 + (-rc)
        logf.write(f"EXIT:{exit_rc} stage={last_stage()} wall_s={wall:.1f} "
                   f"peak_rss_mib={peak_rss:.0f} rusage_peak_rss_mib={rusage_peak_mib:.0f}\n")
    logf.flush(); os.fsync(logf.fileno()); logf.close()

    # RESULT/EXIT parsing from the log (card sec.3); RESULT is the pass signal.
    text = LOG.read_text(errors="replace")
    results = [l for l in text.splitlines() if l.startswith("RESULT")]
    counts = {k: len(re.findall(p, text, re.M)) for k, p in
              [("SK", r"^SK\["), ("Vrow", r"^Vrow "), ("gp_err", r"^\*\*\*"),
               ("stage_FAIL", r"^stage FAIL")]}
    print(f"DONE rc={exit_rc} stage={last_stage()} wall_s={wall:.1f} "
          f"peak_rss_mib={peak_rss:.0f} counts={counts} log={LOG.relative_to(REPO)}")
    for line in text.splitlines():
        if re.match(r"^(START|RESULT|stage FAIL|EXIT)", line):
            print(line)
    if exit_rc == 0 and results != [EXPECTED_RESULT]:
        print("DEFECT EXIT:0 without exact expected RESULT (missing/off-shape "
              "RESULT is failure, card sec.3/4); do not quote as pass")
        return 3
    if exit_rc == 0 and (counts["SK"] != 40 or counts["Vrow"] != 40
                         or counts["gp_err"] or counts["stage_FAIL"]):
        print("DEFECT exact RESULT but shape counts off (expect SK=40 Vrow=40 "
              "gp_err=0 stage_FAIL=0); defect stop, card sec.3")
        return 3
    return exit_rc


if __name__ == "__main__":
    sys.exit(main())
