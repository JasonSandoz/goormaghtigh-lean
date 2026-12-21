#!/usr/bin/env python3
"""Phi t10 split Lean check wrapper -- MAIN AGENT ONLY, serialized.

Implements drafts/phi_split_resume_card.md (swarm73 8/10) exactly:

  * Executor: main agent only, one Lean job at a time, swarm/heavy
    CAS quiesced. Enforced here by (a) requiring the explicit
    --main-serialized flag and (b) a non-blocking exclusive flock;
    quiescence of swarm/CAS remains the caller's attestation.
  * Gate: MemAvailable >= 2 GiB = 2097152 kB, re-read from
    /proc/meminfo in the launch minute, computed and logged as
    memGate=PASS/FAIL. FAIL = defer (logged), never lower silently;
    lowering the gate or changing the cap is a Jason decision.
  * Bytes pinned: drafts/h2_phi_t10_bridge.lean sha256
    e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053
    (22781 B / 644 lines). Drift = stop; never hand-edit the emitted
    file, never re-pin silently -- regenerate + --check + re-issue
    the card at the new sha.
  * Cap: 600 s, pre-registered, no mid-run extension. Timeout is
    reported as EXIT:124; a signal-killed child keeps its negative
    code (e.g. EXIT:-9 OOM), matching the prior logs' convention.
  * Peak RSS: resource.getrusage(RUSAGE_CHILDREN).ru_maxrss (KiB on
    Linux; max RSS of the largest waited-for child). Never
    /usr/bin/time (absent on this host, EXIT:127 precedent).
  * Log: opened O_EXCL, never overwritten. Default name
    drafts/check_<YYYYMMDD>_phi_t10_split_resume<N>.log with the
    smallest N >= 1 that does not exist. In particular the
    interrupted check_20261220_phi_t10_split.log (START, no EXIT =
    not checked) and the monolith check_20261220_phi_t10_bridge.log
    are never touched.
  * Header (computed, not asserted) + mandatory footer
    wall_s= / peak_rss_kb= / EXIT:<n>. The EXIT line is written on
    every path after the log is opened, including gate FAIL, sha
    drift, timeout, signals, and wrapper exceptions; a log without
    it is interrupted/not-checked, never a pass.
  * Lean shape: ~/.elan/bin/lean -j1 -s65536
    drafts/h2_phi_t10_bridge.lean (import-free; no LEAN_PATH).
    Bare `lean` is not on PATH (EXIT:127 trap); resolved path is
    logged. Do NOT route through ./h2_check.sh (inner timeout 3600,
    tee overwrite, no RSS -- all violate the card).
  * Never retry the monolith shape: this wrapper checks only the
    pinned split bytes, once per invocation. EXIT:-9/124 on the
    split is inconclusive, not a math failure; the next step is the
    card's localisation package, not a same-shape rerun, not
    re-monolithing rows_ok, not raising cap600.
  * EXIT:0 alone accepts nothing: axioms gate, then mutations
    M1-M6, then docs fold, in that order (card section 3).

Usage (main agent, serialized slot only):
    python3 drafts/phi_t10_check_wrapper.py --main-serialized
    python3 drafts/phi_t10_check_wrapper.py --main-serialized \
        --mutations-pre-registered "M6-log:<path>;M1-M5-after-axioms"
    python3 drafts/phi_t10_check_wrapper.py --dry-run   # no Lean, no log

Exit codes: the child's code on a Lean run (124 timeout, -9 OOM);
3 = mem gate FAIL (deferred); 4 = sha/size drift; 5 = lock held;
127 = lean binary missing/not executable; 2 = usage/refusal.
Nothing committed/pushed/submitted without Jason approval.
"""

import argparse
import fcntl
import hashlib
import os
import resource
import signal
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

# --- Pinned constants (card sections 0-2; change only via new card) ---
PINNED_SHA256 = (
    "e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053"
)
PINNED_BYTES = 22781
PINNED_LINES = 644
REQ_FREE_KB = 2097152  # 2 GiB, in kB next to every GiB mention
CAP_S = 600
STEP = "phi_t10_split"
TARGET_REL = Path("drafts/h2_phi_t10_bridge.lean")
LEAN_REL = Path(".elan/bin/lean")  # under $HOME; bare `lean` not on PATH
LEAN_ARGS = ["-j1", "-s65536"]


def read_meminfo() -> dict:
    """Parse /proc/meminfo into {field: kB int} (unitless fields kept)."""
    info = {}
    with open("/proc/meminfo", "r", encoding="utf-8") as fh:
        for line in fh:
            name, _, rest = line.partition(":")
            parts = rest.split()
            if parts:
                try:
                    info[name.strip()] = int(parts[0])
                except ValueError:
                    pass
    return info


def sha256_of(path: Path) -> tuple:
    """Return (hexdigest, size_bytes, line_count) of exact bytes."""
    h = hashlib.sha256()
    size = 0
    lines = 0
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
            size += len(chunk)
            lines += chunk.count(b"\n")
    return h.hexdigest(), size, lines


def pick_log_path(drafts: Path) -> Path:
    """First absent check_<date>_phi_t10_split_resume<N>.log (N>=1)."""
    date = datetime.now(timezone.utc).strftime("%Y%m%d")
    n = 1
    while True:
        cand = drafts / f"check_{date}_phi_t10_split_resume{n}.log"
        if not cand.exists():
            return cand
        n += 1


def open_log_exclusive(path: Path):
    """Open log O_EXCL: refuse to overwrite any existing log, ever."""
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
    return os.fdopen(fd, "w", encoding="utf-8")


def peak_rss_kb() -> int:
    """ru_maxrss of waited-for children, KiB on Linux."""
    return resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss


class Log:
    """Line-buffered log writer; every line flushed + fsynced so a
    killed wrapper still leaves header/footer evidence on disk."""

    def __init__(self, fh):
        self.fh = fh
        self.exit_written = False

    def line(self, text: str = "") -> None:
        self.fh.write(text + "\n")
        self.fh.flush()
        os.fsync(self.fh.fileno())

    def footer(self, start: float, code: int) -> None:
        if self.exit_written:
            return
        self.line(f"wall_s={time.monotonic() - start:.2f}")
        self.line(f"peak_rss_kb={peak_rss_kb()}")
        self.line(
            "peak_rss_semantics=resource.getrusage(RUSAGE_CHILDREN)"
            ".ru_maxrss KiB, max RSS of largest waited-for child"
        )
        try:
            end = read_meminfo()
            self.line(f"avail_kb_end={end.get('MemAvailable', 'unknown')}")
        except OSError:
            self.line("avail_kb_end=unknown")
        self.line(f"EXIT:{code}")
        self.exit_written = True


def build_header(repo: Path, lean_path: Path, mutations: str) -> tuple:
    """Compute header lines from live reads. Returns (lines, facts).

    facts: avail_kb, mem_gate_pass, sha_ok, lean_ok.
    """
    mem = read_meminfo()
    avail = mem.get("MemAvailable")
    gate_pass = avail is not None and avail >= REQ_FREE_KB
    target = repo / TARGET_REL
    try:
        digest, size, lines = sha256_of(target)
    except OSError:
        digest, size, lines = "unreadable", -1, -1
    sha_ok = (
        digest == PINNED_SHA256
        and size == PINNED_BYTES
        and lines == PINNED_LINES
    )
    lean_ok = lean_path.is_file() and os.access(lean_path, os.X_OK)
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    header = [
        f"START {STEP} {now}",
        f"step={STEP}",
        f"cap={CAP_S}",
        f"avail_kb={avail if avail is not None else 'unknown'}",
        f"swapFree_kb={mem.get('SwapFree', 'unknown')}",
        f"balloon_kb={mem.get('Balloon', 'unknown')}",
        f"reqFree_kb={REQ_FREE_KB}",
        f"memGate={'PASS' if gate_pass else 'FAIL'}",
        f"target={TARGET_REL}",
        f"sha256={digest}",
        f"sha256_pinned={PINNED_SHA256}",
        f"bytes={size} bytes_pinned={PINNED_BYTES}",
        f"lines={lines} lines_pinned={PINNED_LINES}",
        f"shaPin={'PASS' if sha_ok else 'FAIL'}",
        f"lean_path={lean_path}",
        f"lean_executable={'yes' if lean_ok else 'no'}",
        f"lean_argv={lean_path} {' '.join(LEAN_ARGS)} {TARGET_REL}",
        f"mutations_pre_registered={mutations}",
        "executor=main-agent-only serialized; swarm/heavy CAS "
        "quiesced per caller attestation (--main-serialized)",
        "shape=split per-row row_ok_i; monolith retry forbidden",
    ]
    facts = {
        "avail_kb": avail,
        "gate_pass": gate_pass,
        "sha_ok": sha_ok,
        "lean_ok": lean_ok,
    }
    return header, facts


def run_lean(repo: Path, lean_path: Path, log: Log) -> int:
    """Run pinned Lean under cap; stream output into log; return code.

    Timeout -> kill process group -> 124. Signal death keeps the
    negative returncode (e.g. -9). SIGINT/SIGTERM to the wrapper are
    forwarded to the child so the footer still gets written.
    """
    proc = subprocess.Popen(
        [str(lean_path), *LEAN_ARGS, str(TARGET_REL)],
        cwd=repo,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        start_new_session=True,
    )

    def forward(signum, _frame):
        try:
            os.killpg(proc.pid, signum)
        except (ProcessLookupError, PermissionError):
            pass

    old_handlers = {
        sig: signal.signal(sig, forward)
        for sig in (signal.SIGINT, signal.SIGTERM)
    }
    try:
        try:
            out, _ = proc.communicate(timeout=CAP_S)
            code = proc.returncode
        except subprocess.TimeoutExpired:
            log.line(f"timeout cap={CAP_S}s reached; killing process group")
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except (ProcessLookupError, PermissionError):
                pass
            out, _ = proc.communicate()
            code = 124
    finally:
        for sig, handler in old_handlers.items():
            signal.signal(sig, handler)
    if out:
        for out_line in out.splitlines():
            log.line(out_line)
    return code


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(
        description="Phi t10 split Lean check (main agent only, "
        "serialized; see drafts/phi_split_resume_card.md)."
    )
    parser.add_argument(
        "--main-serialized",
        action="store_true",
        help="required attestation: main agent, serialized slot, "
        "swarm/heavy CAS quiesced, no other Lean job live",
    )
    parser.add_argument(
        "--mutations-pre-registered",
        default="M6-first-if-not-run;M1-M5-after-lean+axioms-green "
        "(drafts/phi_m1_m6_mutation_card.md)",
        help="recorded verbatim in the log header",
    )
    parser.add_argument(
        "--log",
        default=None,
        help="explicit log path (still opened O_EXCL, never "
        "overwritten); default: first absent resume<N> name",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="compute and print the header (gate/sha/lean) only; "
        "creates no log and runs no Lean",
    )
    args = parser.parse_args(argv)

    repo = Path(__file__).resolve().parent.parent
    drafts = repo / "drafts"
    lean_path = Path.home() / LEAN_REL

    if args.dry_run:
        header, facts = build_header(
            repo, lean_path, args.mutations_pre_registered
        )
        print("\n".join(header))
        print(f"dry_run=yes lean_run=no log_created=no facts={facts}")
        print("EXIT:0")
        return 0

    if not args.main_serialized:
        print(
            "refusing: main-agent-only serialized slot; pass "
            "--main-serialized only when swarm/heavy CAS are "
            "quiesced and no other Lean job is live",
            file=sys.stderr,
        )
        print("EXIT:2")
        return 2

    # Serialized: one wrapper instance at a time (non-blocking flock).
    lock_fh = open(drafts / ".phi_t10_check.lock", "a+", encoding="utf-8")
    try:
        fcntl.flock(lock_fh, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        print("refusing: another phi t10 check holds the lock",
              file=sys.stderr)
        print("EXIT:5")
        return 5

    log_path = Path(args.log) if args.log else pick_log_path(drafts)
    if not log_path.is_absolute():
        log_path = repo / log_path
    try:
        fh = open_log_exclusive(log_path)
    except FileExistsError:
        print(f"refusing: log exists, never overwrite: {log_path}",
              file=sys.stderr)
        print("EXIT:2")
        return 2

    start = time.monotonic()
    log = Log(fh)
    code = 2
    try:
        header, facts = build_header(
            repo, lean_path, args.mutations_pre_registered
        )
        try:
            log_name = str(log_path.relative_to(repo))
        except ValueError:
            log_name = str(log_path)
        log.line(f"log={log_name}")
        for header_line in header:
            log.line(header_line)

        if not facts["gate_pass"]:
            log.line(
                f"DEFER memGate=FAIL avail_kb={facts['avail_kb']} "
                f"< reqFree_kb={REQ_FREE_KB}; do not lower the gate "
                "silently (Jason decision); no Lean run"
            )
            code = 3
        elif not facts["sha_ok"]:
            log.line(
                "STOP shaPin=FAIL bytes drifted from pinned "
                f"{PINNED_SHA256[:8]}; never hand-edit, never "
                "re-pin silently; regenerate + --check + re-issue "
                "card; no Lean run"
            )
            code = 4
        elif not facts["lean_ok"]:
            log.line(
                f"STOP lean not executable at {lean_path}; bare "
                "`lean` is not on PATH; no Lean run"
            )
            code = 127
        else:
            code = run_lean(repo, lean_path, log)
            if code == 0:
                log.line(
                    "note EXIT:0 alone accepts nothing: axioms gate, "
                    "then mutations M1-M6, then docs fold (card s.3)"
                )
            elif code in (-9, 124):
                log.line(
                    "note inconclusive, not a math failure; next "
                    "step is localisation package (card s.4), NOT "
                    "same-shape retry / re-monolith / cap raise"
                )
    except Exception as exc:  # EXIT line is mandatory even here
        log.line(f"wrapper_exception={type(exc).__name__}: {exc}")
        code = 2
    finally:
        log.footer(start, code)
        fh.close()
        lock_fh.close()

    print(f"log={log_path}")
    print(f"EXIT:{code}")
    return code if code >= 0 else 128 + abs(code)


if __name__ == "__main__":
    sys.exit(main())
