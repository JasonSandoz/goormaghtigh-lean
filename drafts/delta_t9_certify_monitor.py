#!/usr/bin/env python3
"""Monitor/score a t9 certify slot.log (R4b banked or R4c cap1800 live).

DELTA ONLY. Parses one artefact slot.log; runs no CAS, no Lean, no git.
Acceptance discipline (repo rule): artefact slot.log EXIT + GP RESULT
verbatim; missing GP RESULT = failure/expiry even at EXIT:0 (GP exits 0
on syntax error / missing file). Wrapper RESULT/HEARTBEAT lines are
bookkeeping/pricing only, never a cert claim.

Verdicts:
  CERTIFIED          EXIT:0 + RESULT t9_certify cert=1
                     => delta_class(t9)=0, GRH removed at t9 only,
                        slack B=2 paid outright. Cond1/leaf untouched.
  CERT_ZERO          GP RESULT cert=0 => STOP, rederive ambient;
                     measured missing relation, do not rerun blind.
  ABORT              GP RESULT ABORT (clgp/fu mismatch etc).
  EXPIRY_PHASE1      EXIT:124, last passing p < bound.
  EXPIRY_AFTER_PHASE1 EXIT:124, Phase 1 complete / Phase 2 seen;
                     prices Phase 2, cap raise is a Jason decision.
  RUNNING_PHASE1/2   no EXIT yet (partial/live log); ETA priced.
  FALSE_GREEN        EXIT:0 with no GP RESULT.
  FAIL / NO_EVIDENCE other exit / no certify evidence at all.

Pricing: rate from HEARTBEAT lines when present (R4c wrapper), else
endpoint last_p/elapsed (R4b, curvature unmeasured, labelled so).
Phase-1 ETA = bound/rate; Phase-2 budget at cap1800 = 1800 - ETA.
Reference R4b (GHA 50850919084, cap600): 37131307/47685028 = 77.87%,
rate ~61886/s, Phase-1 total ~771s, EXIT:124, no RESULT.
Labels whole: t9 GRH-conditional until CERTIFIED, kerDim=4/threshold6/
slack B=2, cond1 defect separate, closes no leaf.
Usage: python3 drafts/delta_t9_certify_monitor.py <slot.log>
       [--expect-head SHA] [--cap 1800]
       python3 drafts/delta_t9_certify_monitor.py --self-test
"""
import argparse
import hashlib
import re
import sys
from pathlib import Path

ANSI = re.compile(r"\x1b\[[0-9;]*m")
PASSING = re.compile(r"passing p\s*=\s*(\d+)\s*/\s*(\d+)")
HEART = re.compile(
    r"HEARTBEAT .*?elapsed_s=(\d+) passing_p=(\d+|None)/(\d+|None)"
    r"(?: pct=([\d.]+)%| pct=na)?(?: rate=([\d.]+)/s| rate=na)?"
    r"(?: passing_lines=(\d+))?(?: rss_kib=(-?\d+))?")
GP_RESULT = re.compile(r"^RESULT t9_certify\b.*$", re.M)
CERT = re.compile(r"\bcert=(-?\d+)")
EXIT = re.compile(r"^EXIT:(-?\d+)\s*$", re.M)
ELAPSED = re.compile(r"^elapsed_seconds:\s*(\d+)", re.M)
RSS = re.compile(r"Maximum resident set size \(kbytes\):\s*(\d+)")
HEAD = re.compile(r"^head:\s*([0-9a-f]{40})", re.M)
BNFINIT = re.compile(r"stage bnfinit_done .*?clgp=(\d+) fu=(\d+)")
PHASE = re.compile(r"PHASE\s*([12])\b")


def parse(text):
    t = ANSI.sub("", text)
    passing = [(int(a), int(b)) for a, b in PASSING.findall(t)]
    hearts = []
    for m in HEART.finditer(t):
        hearts.append({
            "elapsed": int(m.group(1)),
            "p": None if m.group(2) == "None" else int(m.group(2)),
            "bound": None if m.group(3) == "None" else int(m.group(3)),
            "rate": float(m.group(5)) if m.group(5) else None,
            "rss_kib": int(m.group(7)) if m.group(7) else None,
        })
    gp = GP_RESULT.findall(t)
    cert = None
    if gp:
        m = CERT.search(gp[-1])
        cert = int(m.group(1)) if m else None
    exits = EXIT.findall(t)
    elapsed = ELAPSED.findall(t)
    rss = RSS.findall(t)
    head = HEAD.search(t)
    bnf = BNFINIT.search(t)
    phases = [int(x) for x in PHASE.findall(t)]
    return {
        "sha256": hashlib.sha256(text.encode()).hexdigest(),
        "head": head.group(1) if head else None,
        "start": "START certify t=9" in t or "START t9_r4c_wrapper" in t,
        "clgp": int(bnf.group(1)) if bnf else None,
        "fu": int(bnf.group(2)) if bnf else None,
        "passing_lines": len(passing),
        "last_p": passing[-1][0] if passing else None,
        "bound": passing[-1][1] if passing else None,
        "monotonic": all(passing[i][0] <= passing[i + 1][0]
                         for i in range(len(passing) - 1)),
        "bound_consistent": len({b for _, b in passing}) <= 1,
        "phase_max": max(phases) if phases else 0,
        "hearts": hearts,
        "gp_result": gp[-1] if gp else None,
        "cert": cert,
        "abort": bool(gp and "ABORT" in gp[-1]),
        "exit": int(exits[-1]) if exits else None,
        "elapsed_s": int(elapsed[-1]) if elapsed else (
            hearts[-1]["elapsed"] if hearts else None),
        "peak_rss_kib": int(rss[-1]) if rss else (
            max((h["rss_kib"] for h in hearts if h["rss_kib"]),
                default=None)),
    }


def score(d, cap=1800, expect_head=None):
    pct = (100.0 * d["last_p"] / d["bound"]
           if d["last_p"] is not None and d["bound"] else None)
    phase1_done = bool(d["bound"] and d["last_p"] is not None
                       and d["last_p"] >= d["bound"]) or d["phase_max"] >= 2
    # rate: last heartbeat rate, else heartbeat endpoints, else endpoint
    rate, rate_src = None, "none"
    hr = [h for h in d["hearts"] if h["rate"]]
    if hr:
        rate, rate_src = hr[-1]["rate"], "heartbeat"
    elif len(d["hearts"]) >= 2 and d["hearts"][0]["p"] is not None \
            and d["hearts"][-1]["p"] is not None \
            and d["hearts"][-1]["elapsed"] > d["hearts"][0]["elapsed"]:
        a, b = d["hearts"][0], d["hearts"][-1]
        rate = (b["p"] - a["p"]) / (b["elapsed"] - a["elapsed"])
        rate_src = "heartbeat_endpoints"
    elif d["last_p"] and d["elapsed_s"]:
        rate, rate_src = d["last_p"] / d["elapsed_s"], "endpoint"
    eta1 = d["bound"] / rate if rate and d["bound"] else None
    budget2 = cap - eta1 if eta1 is not None else None

    if expect_head and d["head"] != expect_head:
        verdict = "HEAD_MISMATCH"
    elif not d["start"] and not d["gp_result"] and not d["passing_lines"]:
        verdict = "NO_EVIDENCE"
    elif d["abort"]:
        verdict = "ABORT"
    elif d["cert"] == 1 and d["exit"] == 0:
        verdict = "CERTIFIED"
    elif d["cert"] == 0:
        verdict = "CERT_ZERO"
    elif d["exit"] == 124:
        verdict = "EXPIRY_AFTER_PHASE1" if phase1_done else "EXPIRY_PHASE1"
    elif d["exit"] == 0:
        verdict = "FALSE_GREEN" if not d["gp_result"] else "FAIL"
    elif d["exit"] is not None:
        verdict = "FAIL"
    else:
        verdict = "RUNNING_PHASE2" if phase1_done else "RUNNING_PHASE1"
    return {"verdict": verdict, "pct": pct, "rate": rate,
            "rate_src": rate_src, "eta1_s": eta1, "budget2_s": budget2,
            "phase1_done": phase1_done,
            "delta_paid": 1 if verdict == "CERTIFIED" else 0}


def report(path, cap=1800, expect_head=None):
    text = Path(path).read_text(errors="replace")
    d, s = parse(text), None
    s = score(d, cap, expect_head)
    f = lambda v, fmt="{:.2f}": "na" if v is None else fmt.format(v)
    print(f"log={path} sha256={d['sha256'][:12]} head={d['head']}")
    print(f"clgp={d['clgp']} fu={d['fu']} passing_lines={d['passing_lines']} "
          f"last_p={d['last_p']}/{d['bound']} pct={f(s['pct'])} "
          f"monotonic={int(d['monotonic'])} phase_max={d['phase_max']}")
    print(f"heartbeats={len(d['hearts'])} rate={f(s['rate'],'{:.0f}')}/s "
          f"src={s['rate_src']} phase1_eta_s={f(s['eta1_s'],'{:.0f}')} "
          f"phase2_budget_cap{cap}_s={f(s['budget2_s'],'{:.0f}')} "
          f"elapsed_s={d['elapsed_s']} peak_rss_kib={d['peak_rss_kib']}")
    print(f"gp_result={d['gp_result']!r} cert={d['cert']} exit={d['exit']}")
    print(f"RESULT delta_t9_certify_monitor verdict={s['verdict']} "
          f"pct={f(s['pct'])} rate={f(s['rate'],'{:.0f}')} "
          f"rate_src={s['rate_src']} phase1_eta_s={f(s['eta1_s'],'{:.0f}')} "
          f"delta_paid={s['delta_paid']} grh={0 if s['delta_paid'] else 1} "
          f"closes=none")
    return 0 if s["verdict"] in ("CERTIFIED", "RUNNING_PHASE1",
                                 "RUNNING_PHASE2") else 1


def self_test():
    base = ("head: " + "a" * 40 + "\nSTART certify t=9 mode=diag\n"
            "stage bnfinit_done bnfinit_ms=130 clgp=2 fu=8\n"
            "PHASE 1 [CLASS GROUP]: are all primes good ?\n")
    cases = [
        ("certified", base + "passing p = 47685028 / 47685028\n"
         "RESULT t9_certify mode=diag cert=1 clgp=2 fu=8\nEXIT:0\n",
         "CERTIFIED", 1),
        ("cert_zero", base + "RESULT t9_certify mode=diag cert=0\nEXIT:0\n",
         "CERT_ZERO", 0),
        ("expiry_p1", base + "passing p = 37131307 / 47685028\n"
         "elapsed_seconds: 600\nEXIT:124\n", "EXPIRY_PHASE1", 0),
        ("expiry_p2", base + "passing p = 47685028 / 47685028\n"
         "PHASE 2 [UNITS]\nelapsed_seconds: 1800\nEXIT:124\n",
         "EXPIRY_AFTER_PHASE1", 0),
        ("false_green", base + "EXIT:0\n", "FALSE_GREEN", 0),
        ("running", base + "passing p = 10000000 / 47685028\n"
         "HEARTBEAT 2026-12-21T17:12:00Z elapsed_s=180 "
         "passing_p=10000000/47685028 pct=20.97% rate=60000/s "
         "passing_lines=500 rss_kib=26000 last='x'\n",
         "RUNNING_PHASE1", 0),
        ("abort", base + "RESULT t9_certify ABORT clgp_mismatch\nEXIT:0\n",
         "ABORT", 0),
        ("no_evidence", "hello\nEXIT:0\n", "NO_EVIDENCE", 0),
        # wrapper RESULT alone must never certify
        ("wrapper_only", base + "RESULT t9_r4c_wrapper exit=0 cap=1800\n"
         "EXIT:0\n", "FALSE_GREEN", 0),
    ]
    bad = []
    for name, text, want, paid in cases:
        s = score(parse(text))
        if s["verdict"] != want or s["delta_paid"] != paid:
            bad.append(f"{name}:{s['verdict']}!={want}")
    # head mismatch + R4b pricing sanity
    s = score(parse(cases[2][1]), expect_head="b" * 40)
    if s["verdict"] != "HEAD_MISMATCH":
        bad.append("head_mismatch")
    s = score(parse(cases[2][1]))
    if not (abs(s["pct"] - 77.87) < 0.01 and abs(s["eta1_s"] - 771) < 2):
        bad.append(f"r4b_pricing pct={s['pct']} eta={s['eta1_s']}")
    print(f"RESULT delta_t9_certify_monitor self_test={0 if bad else 1} "
          f"cases={len(cases)+2} bad={','.join(bad) or 'none'} delta_paid=0")
    return 1 if bad else 0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("log", nargs="?")
    ap.add_argument("--cap", type=int, default=1800)
    ap.add_argument("--expect-head")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if not a.log:
        ap.error("log path required (or --self-test)")
    return report(a.log, a.cap, a.expect_head)


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: R4b expiry had no heartbeats; rate/ETA endpoint-inferred,
#   Phase 2 unpriced. Rule: monitor labels rate_src, never quotes an
#   endpoint ETA as measured; R4c heartbeats supersede when present.
# - Trouble: wrapper RESULT / EXIT:0 alone invites false-green cert
#   claims (GP exits 0 on error). Rule: CERTIFIED requires GP RESULT
#   cert=1 + EXIT:0 in slot.log; self-test pins wrapper_only refusal.
# - Measure: next artefact is R4c cap1800 slot.log scored by this file
#   (verdict + pct + rate_src), 0 new delta monitor sheets.
