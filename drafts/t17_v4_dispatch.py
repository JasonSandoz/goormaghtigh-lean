#!/usr/bin/env python3
"""t17 Selmer v4 dispatch: exporter + verifier, one GHA slot.

Scope: this file only. No git/Lean/heavy CAS run by the author.
One reduction at a time: R1.H2.R1.H1 (Branch A) first.

State quotable whole: t17 Branch A GRH-conditional, kerDim=5,
kerDimUpper=7, isoUsed=2, threshold=14, slack=9 (honest B=7
vs kerDimUpper), cond1=1, delta_class<=7 open. v4 exporter
(drafts/t17_selmer_fast_v4.gp, exact-component ideallog cert,
Hensel first pass, exact p=2 Hensel-fail + m5/6 exact-only
Route B, exact cap env default 120) toy PASS.

GATE (fail closed): drafts/verify_t17_v4.py landed with the
exact-component branch; its sha256 is pinned below
(VERIFIER_PIN, swarm97 measured). --print/--run-slot refuse
on pin drift. Exporter-only slot self-defeats; do not
dispatch around this gate. t16-before-t17 order kept.

Frozen slot: toy gate gp cap120 (T17V4_TOY=1, RESULT
t17_v4_toy pass=1, no stage lines), exporter gp cap900 frozen,
verifier cap300, workflow inner_timeout_seconds=1500,
timeout_minutes=60. Dispatch (main, after commit+push):
  gh workflow run heavy-slot.yml \\
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\
    -f kind=python -f target=drafts/t17_v4_dispatch.py \\
    -f args="--run-slot" \\
    -f inner_timeout_seconds=1500 -f timeout_minutes=60

Acceptance (all same slot, artefact slot.log): toy RESULT
pass=1, then acceptance = accept(): RESULT fields (cond1/
Md0ok/certOk/g0ok=1, kerDimUpper=kerDim, depUsed/exactTests/
exactMs reported, certify 0/0) + JSON (provenance v4+pin, no
iso witness/pool keys, exact cert text) + verifier PASS 0
errors no ALGEBRAIC-B2a. Missing RESULT = failure even at
EXIT:0 (GP false-green). isoUsed>0 or exactCertAccepted=0
= finding, quote kerDimUpper, cond2 halving stays locked.
GRH label unchanged by v4. Closes no leaf.

Diag slot (swarm111 route A, after GHA 50896493486: isoUsed=2,
exact 0/63, exactMs=-72318 gettime bug): --run-diag-slot runs
toy + exporter with T17V4_DIAG=1 (getwalltime fix; exact also on
the 7 Hensel-accepted p=2 controls, 63+7=70<=120 cap, no raise;
one exactDiag rejection-reason line per exact test) + verifier.
Diag acceptance is NOT accept(): isoUsed=2 / exactCertAccepted=0
expected, B2a warning allowed. ok=1 means diag complete
(controlTests=7, exactDiag lines=exactTests, exactMs>=0,
verifier PASS 0 errors); verdict field carries the finding:
genuine_routeA_closed (controls 7/7, exactCertAccepted=0) /
bug_localised_production_shape (any control rejects) /
unexpected_exact_accept. Dispatch: same heavy-slot command with
args="--run-diag-slot" (caps unchanged 120/900/300, inner1500).
NOTE post-Route-B exporter: diag mode now also enters the m5
pool at cap120 (truncates, exactCapHit=1), so the diag verdict
semantics above describe the pre-Route-B pin that produced the
precondition verdict; do not re-run diag to re-derive it.

Route B (swarm112 prep, precondition diag verdict
genuine_routeA_closed ONLY): exporter p=2 m5/6 exact-only (no
Hensel there), controls + exactDiag logging permanent in every
mode, exact error containment (sentinel -1, exactErrors token).
Exact cap env T17V4_EXACT_CAP default 120 NOT raised by prep;
--run-slot/--run-diag-slot scrub it (=>120), --run-routeb-slot
sets T17V4_EXACT_CAP=400 in the driver (single source, no env
inheritance). Dispatching Route B at 400 is the explicit
Jason/main decision; this file authorises no dispatch.
accept() (all modes) requires controls 7/7, exactDiag lines ==
exactTests, exactCap token == mode cap, exactCapHit/exactErrors
tokens present. Route B ok=1 only on routeb_discharged
(isoUsed=0, kerDimUpper=kerDim, gate=PASS_threshold, span
16/16, exactCertAccepted>=1 quoted, exactTests<=400,
verifier PASS 0 errors no ALGEBRAIC-B2a, fresh JSON, no iso
keys/witnesses, exact witness shape); otherwise ok=0 with
finding= routeb_exhausted_lt2 (capHit=0, exactErrors=0,
controls 7/7, m5 tried=972 + m6 tried=2916, <2 accepts; only
this triggers kill) / routeb_truncated_cap (capHit=1, proves
nothing beyond truncation) / routeb_partial1 (isoUsed=1,
kerDimUpper=6; re-price, no auto tranche) / routeb_incomplete
(exactErrors>0, controls !=7/7, diag mismatch, verifier fail,
or unclassified acceptance failure). Frozen otherwise:
toy120/exporter900/verifier300, inner1500, timeout60, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2, RESULT+EXIT in
slot.log or vacuous. --print-routeb prints the dispatch line.

Exit: 0 ok, 2 refusal, 1 slot failure. RESULT last always.
"""

import argparse
import copy
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "t17_selmer_fast_v4.gp"
VERIFIER = ROOT / "drafts" / "verify_t17_v4.py"
OUT = ROOT / "drafts" / "t17_selmer_fast_v4.json"
EXPORTER_PIN = ("6bd5c2972a333101e56754bd05c7f6b4f9354a99"
                "75de603f8aa9ac775174b046")
VERIFIER_PIN = ("39665be95cf2561bd7619ce4f9d17d42b327c7b6"
                "66bddf18cd320ee537e6ecb4")
TOY_CAP, EXPORTER_CAP, VERIFIER_CAP = 120, 900, 300


def result(mode, ok, fail="none", extra=""):
    print(f"RESULT t17_v4_dispatch mode={mode} ok={ok} "
          f"fail={fail}{extra}", flush=True)


def sha256(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def gate():
    """Return refusal string or None. Light checks only."""
    if not EXPORTER.exists():
        return "exporter absent"
    got = sha256(EXPORTER)
    print(f"pin exporter sha256={got}", flush=True)
    if got != EXPORTER_PIN:
        return f"exporter pin drift {got} != {EXPORTER_PIN}; STOP"
    if VERIFIER_PIN is None or not VERIFIER.exists():
        return ("verifier gate shut: drafts/verify_t17_v4.py with "
                "exact-component branch + pin owed; generic verifier "
                "would reject rescued rows")
    got = sha256(VERIFIER)
    print(f"pin verifier sha256={got}", flush=True)
    if got != VERIFIER_PIN:
        return f"verifier pin drift {got} != {VERIFIER_PIN}; STOP"
    if "exact-component" not in VERIFIER.read_text():
        return "verifier lacks exact-component branch; STOP"
    return None


def run(cmd, cap, env=None):
    # env value None deletes the key: driver is the single source
    # for T17V4_* (no inheritance from workflow/shell env)
    e = dict(os.environ)
    for k, v in (env or {}).items():
        if v is None:
            e.pop(k, None)
        else:
            e[k] = v
    p = subprocess.run(cmd, cwd=ROOT, env=e, timeout=cap,
                       stdin=subprocess.DEVNULL,
                       capture_output=True, text=True)
    sys.stdout.write(p.stdout)
    sys.stderr.write(p.stderr)
    return p.returncode, p.stdout


def parse_result(out):
    m = re.findall(r"RESULT t17_selmer .*", out)
    if not m:
        return None
    return dict(re.findall(r"(\w+)=([^\s]+)", m[-1]))


def iget(f, k):
    try:
        return int(f[k])
    except (KeyError, TypeError, ValueError):
        return None


def accept(f, data, exp_out, ver_out, cap=120):
    """Return list of acceptance failures ([] = isoUsed=0 success).
    f: parsed exporter RESULT dict; data: parsed v4 JSON;
    exp_out/ver_out: exporter/verifier stdout; cap: exact cap the
    mode set (120 default/run-slot, 400 Route B)."""
    bad = []
    def req(cond, msg):
        if not cond:
            bad.append(msg)
    ker, upper = iget(f, "kerDim"), iget(f, "kerDimUpper")
    req(f.get("cert") == "exact-component-v4", "cert tag")
    req(f.get("schemaVersion") == "2", "schemaVersion")
    req(iget(f, "isoUsed") == 0, "isoUsed!=0")
    req((iget(f, "exactCertAccepted") or 0) > 0,
        "exactCertAccepted=0")
    req(ker is not None and ker <= 7, "kerDim>7/absent")
    req(upper is not None and upper == ker,
        "kerDimUpper!=kerDim")
    req(f.get("gate") == "PASS_threshold", "gate")
    req(iget(f, "threshold") == 14, "threshold")
    req(iget(f, "cond1") == 1, "cond1")
    req(iget(f, "Md0ok") == 1, "Md0ok")
    req(iget(f, "certOk") == 1, "certOk")
    req(iget(f, "g0ok") == 1, "g0ok")
    req(iget(f, "certifyMode") == 0
        and iget(f, "certifyResult") == 0,
        "certify label drift (GRH expected)")
    req(iget(f, "depUsed") is not None
        and iget(f, "depUsed") >= 0, "depUsed absent")
    req(iget(f, "exactTests") is not None
        and 1 <= iget(f, "exactTests") <= cap, "exactTests")
    req(iget(f, "exactMs") is not None
        and iget(f, "exactMs") >= 0, "exactMs absent")
    req(iget(f, "exactCap") == cap,
        f"exactCap token !={cap}")
    req(iget(f, "exactCapHit") in (0, 1),
        "exactCapHit token absent")
    req(iget(f, "exactErrors") is not None
        and iget(f, "exactErrors") >= 0,
        "exactErrors token absent")
    req(iget(f, "exactControlTests") == 7
        and iget(f, "exactControlAccepted") == 7,
        "controls !=7/7")
    diag_lines = sum(1 for ln in exp_out.splitlines()
                     if ln.startswith("exactDiag "))
    req(diag_lines == iget(f, "exactTests"),
        f"exactDiag lines {diag_lines}!=exactTests")
    req(f.get("json") == "drafts/t17_selmer_fast_v4.json",
        "json path")
    req("iso-completing" not in exp_out, "iso-completing line")
    req("place v=2 span=16/16" in exp_out, "v=2 span!=16/16")
    # JSON cross-checks (RESULT alone never suffices)
    prov = data.get("provenance") or {}
    req(prov.get("script") == "drafts/t17_selmer_fast_v4.gp",
        "provenance.script")
    req(str(prov.get("sha256", "")).startswith(EXPORTER_PIN),
        "provenance.sha256 != EXPORTER_PIN")
    req("ALGEBRAIC-B2a" not in str(prov.get("flags", "")),
        "flags still claim ALGEBRAIC-B2a")
    req("GRH-CONDITIONAL" in str(prov.get("flags", "")),
        "flags lost GRH label")
    req(data.get("t") == 17 and data.get("isoUsed") == 0,
        "json t/isoUsed")
    req(data.get("kerDim") == ker
        and data.get("kerDimUpper") == ker, "json kerDim")
    req(data.get("depUsed") == iget(f, "depUsed"),
        "json depUsed mismatch")
    req("pairingPool" not in data
        and "isoPoolLabels" not in data, "iso pool keys present")
    wits = data.get("localWitnesses") or []
    req(not any(w.get("family") == "iso" for w in wits),
        "iso witness present")
    exact = [w for w in wits if w.get("family") == "divpoly"
             and "exact-component ideallog"
             in str(w.get("squareCertificate", ""))]
    req(len(exact) >= 1, "no exact witness row")
    for w in exact:
        req(set(w) == {"v", "family", "coeffs",
                       "squareCertificate"},
            "exact witness key set")
        req(w["squareCertificate"] ==
            "f mod P square in Q_v[y]/(P), exact-component "
            "ideallog, exporter-asserted",
            "exact cert text")
    # verifier: PASS, 0 errors, no ALGEBRAIC-B2a warning
    req(re.search(r": PASS \(0 errors, \d+ warnings\)",
                  ver_out) is not None, "verifier not PASS/0err")
    req("ALGEBRAIC-B2a" not in ver_out, "verifier B2a warning")
    req("ERROR:" not in ver_out, "verifier ERROR line")
    return bad


def _slot(mode, exporter_env, finish):
    """Toy gate + exporter + fresh JSON + verifier, then
    finish(f, data, exp_out, ver_out) -> (ok, fail, extra).
    exporter_env is the ONLY T17V4_* source (None scrubs)."""
    bad = gate()
    if bad:
        result(mode, 0, bad)
        return 2
    gp = shutil.which("gp")
    if not gp:
        result(mode, 0, "gp not on PATH")
        return 2
    rc, out = run([gp, "-q", str(EXPORTER.relative_to(ROOT))],
                  TOY_CAP, {"T17V4_TOY": "1",
                            "T17V4_DIAG": None,
                            "T17V4_EXACT_CAP": None})
    if rc != 0 or "RESULT t17_v4_toy pass=1" not in out \
            or "stage " in out:
        result(mode, 0, f"toy gate rc={rc}")
        return 1
    if OUT.exists():
        OUT.unlink()  # exporter rm -f's too; stale JSON must not pass
    rc, out = run([gp, "-q", str(EXPORTER.relative_to(ROOT))],
                  EXPORTER_CAP, exporter_env)
    f = parse_result(out)
    if rc != 0 or f is None:
        result(mode, 0, f"exporter rc={rc} result={bool(f)}")
        return 1
    if not OUT.exists():
        result(mode, 0, "JSON absent")
        return 1
    print(f"json sha256={sha256(OUT)}", flush=True)
    try:
        data = json.loads(OUT.read_text())
    except (OSError, ValueError) as e:
        result(mode, 0, f"JSON unparsable {e}")
        return 1
    if data.get("t") != 17:
        result(mode, 0, "json t!=17")
        return 1
    rc, vout = run([sys.executable,
                    str(VERIFIER.relative_to(ROOT)),
                    str(OUT.relative_to(ROOT))], VERIFIER_CAP)
    if rc != 0:
        result(mode, 0, f"verifier rc={rc}")
        return 1
    ok, fail, extra = finish(f, data, out, vout)
    result(mode, ok, fail, extra=extra)
    return 0 if ok else 1


def _exact_rows(data):
    return sum(1 for w in data.get("localWitnesses", [])
               if "exact-component ideallog"
               in str(w.get("squareCertificate", "")))


def run_slot():
    def finish(f, data, out, vout):
        bad = accept(f, data, out, vout, cap=120)
        if bad:
            return 0, "acceptance " + ";".join(bad), ""
        return 1, "none", (
            f" kerDim={f['kerDim']} isoUsed=0"
            f" exactCertAccepted={f['exactCertAccepted']}"
            f" exactRows={_exact_rows(data)}"
            f" exactTests={f['exactTests']}"
            f" exactMs={f['exactMs']}"
            f" exactCap={f['exactCap']}"
            f" exactCapHit={f['exactCapHit']}"
            f" exactErrors={f['exactErrors']}"
            f" control={f['exactControlAccepted']}/7"
            f" depUsed={f['depUsed']} GRH=1")
    return _slot("run-slot",
                 {"T17V4_TOY": None, "T17V4_DIAG": None,
                  "T17V4_EXACT_CAP": None}, finish)


def diag_accept(f, exp_out, ver_out):
    """Diag completeness failures ([] = diag complete) + verdict.
    Finding itself (controls pass/fail) is verdict, not failure."""
    bad = []
    def req(cond, msg):
        if not cond:
            bad.append(msg)
    tests, ms = iget(f, "exactTests"), iget(f, "exactMs")
    ctl = iget(f, "exactControlTests")
    ctl_ok = iget(f, "exactControlAccepted")
    acc = iget(f, "exactCertAccepted")
    req(tests is not None and 1 <= tests <= 120, "exactTests")
    req(ms is not None and ms >= 0, "exactMs<0/absent")
    req(iget(f, "exactCap") == 120, "exactCap token !=120")
    req(iget(f, "exactCapHit") in (0, 1),
        "exactCapHit token absent")
    req(iget(f, "exactErrors") is not None
        and iget(f, "exactErrors") >= 0,
        "exactErrors token absent")
    req(ctl == 7, f"exactControlTests={ctl}!=7")
    req(ctl_ok is not None and 0 <= ctl_ok <= 7,
        "exactControlAccepted absent")
    req(acc is not None and acc >= 0, "exactCertAccepted absent")
    lines = [ln for ln in exp_out.splitlines()
             if ln.startswith("exactDiag ")]
    req(tests is not None and len(lines) == tests,
        f"exactDiag lines {len(lines)}!=exactTests {tests}")
    req(sum("tag=control" in ln for ln in lines) == 7,
        "control diag lines!=7")
    req(all("reason=" in ln and "comps=" in ln
            and "v2NormA=" in ln for ln in lines),
        "diag line missing reason/comps/v2NormA")
    req(re.search(r": PASS \(0 errors, \d+ warnings\)",
                  ver_out) is not None, "verifier not PASS/0err")
    req("ERROR:" not in ver_out, "verifier ERROR line")
    if ctl_ok is not None and ctl_ok < 7:
        verdict = "bug_localised_production_shape"
    elif acc:
        verdict = "unexpected_exact_accept"
    else:
        verdict = "genuine_routeA_closed"
    reasons = {}
    for ln in lines:
        m = re.search(r"reason=(\w+)", ln)
        if m:
            reasons[m.group(1)] = reasons.get(m.group(1), 0) + 1
    return bad, verdict, reasons


def run_diag_slot():
    def finish(f, data, out, vout):
        bad, verdict, reasons = diag_accept(f, out, vout)
        if bad:
            return 0, "diag " + ";".join(bad), ""
        return 1, "none", (
            f" verdict={verdict}"
            f" kerDim={f.get('kerDim')}"
            f" kerDimUpper={f.get('kerDimUpper')}"
            f" isoUsed={f.get('isoUsed')}"
            f" exactCertAccepted={f['exactCertAccepted']}"
            f" exactTests={f['exactTests']}"
            f" exactMs={f['exactMs']}"
            f" exactCap={f['exactCap']}"
            f" exactCapHit={f['exactCapHit']}"
            f" exactErrors={f['exactErrors']}"
            f" control={f['exactControlAccepted']}/7"
            f" reasons={reasons} GRH=1 closes=0")
    return _slot("run-diag-slot",
                 {"T17V4_TOY": None, "T17V4_DIAG": "1",
                  "T17V4_EXACT_CAP": None}, finish)


def routeb_classify(f, data, exp_out, ver_out):
    """(finding, acceptance failures). ok iff discharged.
    Precedence: discharged > incomplete (errors/controls/diag/
    verifier) > partial1 > truncated_cap > exhausted_lt2 >
    incomplete fallback. Only exhausted_lt2 triggers kill."""
    bad = accept(f, data, exp_out, ver_out, cap=400)
    if not bad:
        return "routeb_discharged", bad
    tests = iget(f, "exactTests")
    diag_lines = sum(1 for ln in exp_out.splitlines()
                     if ln.startswith("exactDiag "))
    incomplete = (
        (iget(f, "exactErrors") or 0) > 0
        or iget(f, "exactControlTests") != 7
        or iget(f, "exactControlAccepted") != 7
        or diag_lines != tests
        or re.search(r": PASS \(0 errors, \d+ warnings\)",
                     ver_out) is None
        or "ERROR:" in ver_out)
    if incomplete:
        return "routeb_incomplete", bad
    if iget(f, "isoUsed") == 1 and iget(f, "kerDimUpper") == 6:
        return "routeb_partial1", bad
    if iget(f, "exactCapHit") == 1:
        return "routeb_truncated_cap", bad
    if (iget(f, "exactCapHit") == 0
            and iget(f, "exactErrors") == 0
            and (iget(f, "exactCertAccepted") or 0) < 2
            and re.search(r"v=2 divpoly m=5 tried=972\b",
                          exp_out)
            and re.search(r"v=2 divpoly m=6 tried=2916\b",
                          exp_out)):
        return "routeb_exhausted_lt2", bad
    return "routeb_incomplete", bad


def run_routeb_slot():
    def finish(f, data, out, vout):
        finding, bad = routeb_classify(f, data, out, vout)
        ok = 1 if finding == "routeb_discharged" else 0
        extra = (f" finding={finding}"
                 f" kerDim={f.get('kerDim')}"
                 f" kerDimUpper={f.get('kerDimUpper')}"
                 f" isoUsed={f.get('isoUsed')}"
                 f" exactCertAccepted={f.get('exactCertAccepted')}"
                 f" exactRows={_exact_rows(data)}"
                 f" exactTests={f.get('exactTests')}"
                 f" exactMs={f.get('exactMs')}"
                 f" exactCap={f.get('exactCap')}"
                 f" exactCapHit={f.get('exactCapHit')}"
                 f" exactErrors={f.get('exactErrors')}"
                 f" control={f.get('exactControlAccepted')}/7"
                 f" depUsed={f.get('depUsed')}"
                 + ("" if ok else
                    " acceptance=" + ";".join(bad))
                 + " GRH=1 closes=0")
        return ok, "none" if ok else finding, extra
    # cap 400 set here only; dispatch itself is Jason/main's call
    return _slot("run-routeb-slot",
                 {"T17V4_TOY": None, "T17V4_DIAG": None,
                  "T17V4_EXACT_CAP": "400"}, finish)


def self_test():
    fake = ("RESULT t17_selmer cert=exact-component-v4 kerDim=5 "
            "isoUsed=0 exactCertAccepted=3 gate=PASS_threshold\n")
    f = parse_result(fake)
    assert f["isoUsed"] == "0" and f["kerDim"] == "5"
    assert parse_result("no result here") is None
    assert gate() is not None or VERIFIER_PIN is not None
    fake = ("RESULT t17_selmer cert=exact-component-v4 "
            "schemaVersion=2 kerDim=5 threshold=14 "
            "kerDimUpper=5 gate=PASS_threshold Md0ok=1 "
            "certOk=1 certifyMode=0 certifyResult=0 "
            "sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=0 "
            "depUsed=0 exactCertAccepted=2 exactTests=40 "
            "exactMs=123 exactControlTests=7 "
            "exactControlAccepted=7 exactErrors=0 exactCap=120 "
            "exactCapHit=0 json=drafts/t17_selmer_fast_v4.json\n")
    f = parse_result(fake)
    data = {"t": 17, "isoUsed": 0, "kerDim": 5,
            "kerDimUpper": 5, "depUsed": 0,
            "provenance": {
                "script": "drafts/t17_selmer_fast_v4.gp",
                "sha256": EXPORTER_PIN + "  drafts/x.gp",
                "flags": "GRH-CONDITIONAL; no iso rows"},
            "localWitnesses": [{
                "v": 2, "family": "divpoly", "coeffs": [0, 1],
                "squareCertificate":
                    "f mod P square in Q_v[y]/(P), "
                    "exact-component ideallog, "
                    "exporter-asserted"}]}
    exp = ("place v=2 span=16/16\n"
           + "exactDiag tag=control m=3 out=1 reason=accept "
             "comps=[] v2NormA=0 ms=1\n" * 40 + fake)
    ver = "drafts/t17_selmer_fast_v4.json: PASS (0 errors, 2 warnings)\n"
    assert accept(f, data, exp, ver) == []
    muts = [
        (dict(f, cond1="0"), data, exp, ver),
        (dict(f, kerDimUpper="7"), data, exp, ver),
        (dict(f, exactTests="121"), data, exp, ver),
        (f, {**data, "pairingPool": []}, exp, ver),
        (f, data, exp + "iso-completing\n", ver),
        (f, data, exp, ver + "warning: ALGEBRAIC-B2a\n"),
        (f, data, exp, ver.replace("0 errors", "1 errors")),
        (dict(f, exactControlAccepted="6"), data, exp, ver),
        (dict(f, exactCap="400"), data, exp, ver),
        (f, data, exp.replace("exactDiag", "x", 1), ver),
    ]
    for mf, md, me, mv in muts:
        assert accept(mf, md, me, mv), "mutation accepted"
    bad_prov = copy.deepcopy(data)
    bad_prov["provenance"]["script"] = \
        "drafts/t17_selmer_fast_v3.gp"
    assert accept(f, bad_prov, exp, ver)
    diag_lines = "".join(
        f"exactDiag tag=control m=3 coeffs=[0,0,0,1] out=1 "
        f"reason=accept comps=[[3,1,1,0,[0]]] v2NormA=0 ms=1\n"
        for _ in range(7)) + "".join(
        f"exactDiag tag=hensel_fail m=4 coeffs=[0,0,0,0,1] out=0 "
        f"reason={'valuation_odd' if i % 2 else 'unit_class'} "
        f"comps=[[4,1,1,1,[]]] v2NormA=2 ms=1\n"
        for i in range(63))
    df = dict(f, exactTests="70", exactMs="5000",
              exactCertAccepted="0", exactControlTests="7",
              exactControlAccepted="7")
    bad, verdict, reasons = diag_accept(df, diag_lines, ver)
    assert bad == [] and verdict == "genuine_routeA_closed", \
        (bad, verdict)
    assert reasons == {"accept": 7, "valuation_odd": 31,
                       "unit_class": 32}, reasons
    bad, verdict, _ = diag_accept(
        dict(df, exactControlAccepted="6"), diag_lines, ver)
    assert bad == [] and \
        verdict == "bug_localised_production_shape", (bad, verdict)
    for mf, mout in ((dict(df, exactControlTests="6"), diag_lines),
                     (dict(df, exactMs="-1"), diag_lines),
                     (df, diag_lines.replace("exactDiag", "x", 1))):
        assert diag_accept(mf, mout, ver)[0], "diag mutation ok"
    # Route B: discharged fixture + finding classification
    def rb_exp(tests, extra=""):
        return ("place v=2 span=16/16\n" + extra
                + "exactDiag tag=routeb_m5 m=5 out=0 "
                  "reason=unit_class comps=[] v2NormA=0 ms=1\n"
                * tests)
    rf = dict(f, exactCap="400", exactTests="330")
    rexp = rb_exp(330)
    assert accept(rf, data, rexp, ver, cap=400) == []
    assert routeb_classify(rf, data, rexp, ver)[0] == \
        "routeb_discharged"
    # mutations: exactTests=401 / exactCap=120 / controls 6/7
    mf = dict(rf, exactTests="401")
    assert accept(mf, data, rb_exp(401), ver, cap=400)
    assert routeb_classify(mf, data, rb_exp(401), ver)[0] != \
        "routeb_discharged"
    mf = dict(rf, exactCap="120")
    assert accept(mf, data, rexp, ver, cap=400)
    assert routeb_classify(mf, data, rexp, ver)[0] != \
        "routeb_discharged"
    mf = dict(rf, exactControlAccepted="6")
    assert accept(mf, data, rexp, ver, cap=400)
    assert routeb_classify(mf, data, rexp, ver)[0] == \
        "routeb_incomplete"
    # findings: truncated / incomplete(errors) / partial / exhausted
    tried = ("v=2 divpoly m=5 tried=972 normpass=80\n"
             "v=2 divpoly m=6 tried=2916 normpass=200\n")
    ff = dict(rf, isoUsed="2", kerDimUpper="7",
              exactCertAccepted="1", exactCapHit="1")
    assert routeb_classify(ff, data, rb_exp(330, tried),
                           ver)[0] == "routeb_truncated_cap"
    assert routeb_classify(dict(ff, exactErrors="1"), data,
                           rb_exp(330, tried), ver)[0] == \
        "routeb_incomplete"
    assert routeb_classify(
        dict(ff, isoUsed="1", kerDimUpper="6",
             exactCapHit="0"), data, rb_exp(330), ver)[0] == \
        "routeb_partial1"
    assert routeb_classify(
        dict(ff, exactCapHit="0", exactCertAccepted="1"),
        data, rb_exp(330, tried), ver)[0] == \
        "routeb_exhausted_lt2"
    # exhausted needs both tried lines: m6 short => not exhausted
    assert routeb_classify(
        dict(ff, exactCapHit="0", exactCertAccepted="0"),
        data, rb_exp(330, tried.replace("2916", "2000")),
        ver)[0] != "routeb_exhausted_lt2"
    result("self-test", 1,
           extra=f" mutations={2 + len(muts) + 1} gate_checked=1"
                 f" diag_fixtures=5 routeb_fixtures=9")
    return 0

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--print", action="store_true", dest="print_")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--run-slot", action="store_true")
    ap.add_argument("--run-diag-slot", action="store_true")
    ap.add_argument("--run-routeb-slot", action="store_true")
    ap.add_argument("--print-diag", action="store_true")
    ap.add_argument("--print-routeb", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    if a.run_slot:
        return run_slot()
    if a.run_diag_slot:
        return run_diag_slot()
    if a.run_routeb_slot:
        return run_routeb_slot()
    mode = ("print-routeb" if a.print_routeb else
            "print-diag" if a.print_diag else
            "print" if a.print_ else "check")
    bad = gate()
    if bad:
        result(mode, 0, bad)
        return 2
    if a.print_ or a.print_diag or a.print_routeb:
        slot_args = ("--run-routeb-slot" if a.print_routeb else
                     "--run-diag-slot" if a.print_diag
                     else "--run-slot")
        print("gh workflow run heavy-slot.yml \\\n"
              "  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\\n"
              "  -f kind=python -f target=drafts/t17_v4_dispatch.py \\\n"
              f"  -f args=\"{slot_args}\" \\\n"
              "  -f inner_timeout_seconds=1500 -f timeout_minutes=60")
    result(mode, 1)
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: t17 v4 exporter landed without its verifier; generic
#   verifier has no exact-component branch, so the obvious slot
#   (exporter+generic verifier) would reject exactly the rows v4
#   rescues. Dispatcher gates shut instead of dispatching doomed.
# - Rule: exporter+verifier land in one bundle or dispatcher
#   refuses; acceptance fields parsed from RESULT, never EXIT.
# - Measure: next artefact = verify_t17_v4.py + pin + slot
#   RESULT isoUsed=0, 0 new t17 dispatch sheets.
# - Friction (2026-12-21 swarm112 Route B prep): cap400 must
#   exist as a mode without pre-empting Jason's dispatch call,
#   so cap is driver-set env (default 120 scrubbed in other
#   modes) and finding classes separate truncated/incomplete
#   from exhausted -- only exhausted_lt2 may trigger kill.
#   GP top-level error() does not stop file reading, hence
#   exporter invalid-cap RESULT FAIL + quit(1).
