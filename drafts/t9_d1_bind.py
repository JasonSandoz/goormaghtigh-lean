#!/usr/bin/env python3
"""Bind t9 D1 record to its slot artefact + driver toy/calib light.

H2 Branch A, t=9. Standing labels whole: GRH-conditional (GRH=1,
certifyMode=0, clgp order 2), s=kerDim=4, threshold 6, slack B=2,
kerSigmaDim=1, cond1=0 under <D0>, cond1 repaired ONLY under
enlarged Gamma=<D0,D1>, saturation UNKNOWN, cond2 NOT run,
Stage-1/halving not true-Ann. Closes no curve/leaf, nothing
uploadable.

Slot artefact (authoritative): GitHub Actions run 50855564578,
head 4754ede78b4f30b2d8ebe61b693126d3777ec479, target
drafts/t9_box_search.py --stage B, artefact slot.log sha256
6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b388f19f2621ec8b7,
EXIT:0, RESULT t9_d1 scanned=6161972 survivors=2 target_hits=2
offtarget_hits=0 status=EXHAUSTED exact=1. The 2 SURVIVOR records
(B2/B3) are ONE distinct divisor; dedupe on (u,v,coords,label)
before any hit quote. Verbatim extraction landed in
drafts/t9_survivors.md; this binder parses THAT file (the landed
slot-artefact transcript) and refuses on any drift from the pins
below, so the D1 record cannot float free of the slot that
produced it.

Binding chain checked conjunctively:
  slot transcript (run/head/slot.log sha/RESULT/SURVIVOR lines)
  -> distinct survivor (u,v,label=T1,coords=[1,0,1,1],ambient,
     selmer_sha256,sieve_hash=cond_hash,saturation=UNKNOWN)
  -> drafts/t9_t1_record.json (mumford/coords/label/selmer sha)
  -> exact-verifier artefact file+sha+RESULT inside it
  -> t9_enlarged_cond2.accept_d1 (gate acceptance, recomputed)
  -> drafts/t9_t1_enlarged_config.json D1 coset + prod_N gated
  -> driver toy/calib light: t9_cond2_4coset_driver.py
     --self-test and --check as subprocesses (no GP, no tree CAS,
     no production halving), RESULT tokens required, timeout 120s.

Driver self-test/check print d1_accepted=0 by construction (they
do not read the record); acceptance here is gate.accept_d1=1 on
the bound record, never inferred from driver output. Production
cond2 (diag/prod halving, verifier same slot) remains owed.

Usage:
  python3 drafts/t9_d1_bind.py             # bind + driver light
  python3 drafts/t9_d1_bind.py --self-test # bind + mutations
  python3 drafts/t9_d1_bind.py --no-driver # bind only
Every path prints RESULT last; missing RESULT = failure.
Exit: 0 pass; 2 refusal/drift; 1 failure.
"""
import hashlib
import importlib.util
import json
import os
import re
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent.parent
SURVIVORS = ROOT / "drafts/t9_survivors.md"
RECORD = ROOT / "drafts/t9_t1_record.json"
CONFIG = ROOT / "drafts/t9_t1_enlarged_config.json"
DRIVER = ROOT / "drafts/t9_cond2_4coset_driver.py"

RUN_ID = "50855564578"
HEAD = "4754ede78b4f30b2d8ebe61b693126d3777ec479"
SLOT_LOG_SHA = ("6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b"
                "388f19f2621ec8b7")
SELMER_SHA = ("7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6"
              "cd0512bd43521944")
COND_HASH = "2e91be995e2beee6"
U = [1, -1, -1, 1, 0, 1, -1, -2, 1]
V = ["-7", "2", "8", "-2", "-2", "-10", "-2", "12"]
COORDS = [1, 0, 1, 1]
AMBIENT_SUPPORT = [0, 2, 4, 5, 6, 8]


class Refuse(Exception):
    pass


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


def parse_slot(text):
    """Extract slot identity + RESULT + SURVIVOR records verbatim."""
    if f"run {RUN_ID}" not in text and f"rerun {RUN_ID}" not in text:
        raise Refuse("slot_run_id_missing")
    if HEAD not in text:
        raise Refuse("slot_head_missing")
    if SLOT_LOG_SHA not in text:
        raise Refuse("slot_log_sha_missing")
    m = re.search(r"^RESULT t9_d1 stage=B scanned=(\d+) survivors=(\d+) "
                  r"target_hits=(\d+) offtarget_hits=(\d+) s=4 cond1=0 "
                  r"GRH=1 status=EXHAUSTED cond_hash=([0-9a-f]+) "
                  r".* exact=1$", text, re.M)
    if not m:
        raise Refuse("slot_result_missing_or_drift")
    scanned, survivors, target, offtarget, cond_hash = m.groups()
    if (int(scanned), int(survivors), int(target), int(offtarget)) != \
            (6161972, 2, 2, 0) or cond_hash != COND_HASH:
        raise Refuse("slot_result_fields_drift")
    if "EXIT:0" not in text:
        raise Refuse("slot_exit0_missing")
    recs = []
    for line in text.splitlines():
        if line.startswith("SURVIVOR "):
            recs.append(json.loads(line[len("SURVIVOR "):]))
    if len(recs) != 2:
        raise Refuse(f"survivor_records={len(recs)}_want_2")
    return recs


def distinct(recs):
    seen = {}
    for r in recs:
        key = (tuple(r["u"]), tuple(r["v"]), tuple(r["coords"]),
               r["label"])
        seen.setdefault(key, []).append(r["stage"])
    return seen


def bind_checks(text, record, config, verifier_bytes):
    """Pure binding checks; returns dict name->bool (mutations use it)."""
    try:
        recs = parse_slot(text)
    except (Refuse, ValueError, KeyError):
        return {"slot_parse": False}
    seen = distinct(recs)
    r = recs[0]
    mum = record.get("mumford") or {}
    cosets = {c.get("name"): c for c in config.get("cosets", [])}
    d1 = cosets.get("D1") or {}
    checks = {
        "slot_parse": True,
        "records_2_distinct_1": len(recs) == 2 and len(seen) == 1,
        "stages_B2_B3": sorted(r_["stage"] for r_ in recs) == ["B2", "B3"],
        "survivor_u_v": r["u"] == U and r["v"] == V,
        "survivor_label_coords": r["label"] == "T1"
        and r["coords"] == COORDS and r["status"] == "ok",
        "survivor_ambient": [i for i, b in enumerate(r["ambient"]) if b]
        == AMBIENT_SUPPORT and len(r["ambient"]) == 32,
        "survivor_hashes": r["selmer_sha256"] == SELMER_SHA
        and r["sieve_hash"] == COND_HASH,
        "survivor_labels": r["saturation"] == "UNKNOWN",
        "record_mumford": mum.get("u") == [str(c) for c in U]
        and mum.get("v") == V,
        "record_label_coords": record.get("label") == "T1"
        and record.get("coords") == COORDS,
        "record_selmer_sha": record.get("selmer_sha256") == SELMER_SHA,
        "record_labels": record.get("saturation") == "UNKNOWN"
        and record.get("GRH") == 1,
        "verifier_artefact_sha":
        sha256_bytes(verifier_bytes)
        == record.get("exact_verifier_artefact_sha256"),
        "verifier_result_inside":
        (record.get("exact_verifier_result") or "").encode()
        in verifier_bytes
        and b"label=T1" in verifier_bytes,
        "config_d1_coset": d1.get("coords") == COORDS
        and (d1.get("mumford") or {}).get("u") == [str(c) for c in U]
        and (d1.get("mumford") or {}).get("v") == V,
        "config_labels": config.get("cond1_enlarged") == 1
        and config.get("d1_label") == "T1"
        and config.get("selmer_sha256") == SELMER_SHA
        and (config.get("pricing") or {}).get("prod_N") is None,
    }
    return checks


def gate_accept(record):
    """Recompute enlarged-Gamma gate acceptance on bound record."""
    os.chdir(ROOT)  # gate SELMER path is repo-relative
    spec = importlib.util.spec_from_file_location(
        "t9_enlarged_cond2", ROOT / "drafts/t9_enlarged_cond2.py")
    gate = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gate)
    _, sigma, ker = gate.load_pinned()
    coords, label = gate.accept_d1(record, sigma, ker)
    return coords, label


def driver_light():
    """Driver toy/calib light: --self-test + --check, no GP/tree."""
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    results = {}
    for mode, token in (("--self-test", "self_test=1"),
                        ("--check", "check=1")):
        out = subprocess.run(
            [sys.executable, str(DRIVER), mode], cwd=ROOT, env=env,
            capture_output=True, text=True, timeout=120)
        for line in out.stdout.splitlines():
            if line.startswith("RESULT t9_cond2_4coset_driver"):
                print(line, flush=True)
        results[mode] = (
            out.returncode == 0
            and f"RESULT t9_cond2_4coset_driver {token}" in out.stdout
            and "cond2_claim=none" in out.stdout)
    return results


def load_all():
    text = SURVIVORS.read_text()
    record = json.loads(RECORD.read_text())
    config = json.loads(CONFIG.read_text())
    art = ROOT / (record.get("exact_verifier_artefact") or "")
    if not art.is_file():
        raise Refuse("exact_verifier_artefact_missing")
    return text, record, config, art.read_bytes()


def self_test():
    text, record, config, vbytes = load_all()
    base = bind_checks(text, record, config, vbytes)
    ok = all(base.values())
    print("checks " + " ".join(f"{k}={int(v)}" for k, v in base.items()))

    def mut(name, fn):
        nonlocal ok
        t, r, c, vb = text, json.loads(json.dumps(record)), \
            json.loads(json.dumps(config)), vbytes
        t, r, c, vb = fn(t, r, c, vb)
        rejected = not all(bind_checks(t, r, c, vb).values())
        print(f"mutation {name}={'PASS' if rejected else 'FAIL'}")
        ok = ok and rejected

    mut("slot_sha_tamper",
        lambda t, r, c, vb: (t.replace(SLOT_LOG_SHA, "0" * 64), r, c, vb))
    mut("survivor_v_tamper",
        lambda t, r, c, vb: (t.replace('"-7"', '"-6"', 1), r, c, vb))
    mut("record_coords_tamper",
        lambda t, r, c, vb: (t, dict(r, coords=[0, 0, 1, 0]), c, vb))
    mut("verifier_bytes_tamper",
        lambda t, r, c, vb: (t, r, c, vb + b"x"))
    mut("config_prodN_ungated",
        lambda t, r, c, vb: (t, r, dict(c, pricing={"prod_N": 1800}), vb))
    print(f"RESULT t9_d1_bind self_test={1 if ok else 0} "
          f"run={RUN_ID} records=2 distinct=1 label=T1 "
          f"coords=1,0,1,1 GRH=1 s=4 slack=2 saturation=UNKNOWN "
          f"cond2=not_run closes=none")
    return 0 if ok else 1


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    try:
        if "--self-test" in argv:
            return self_test()
        text, record, config, vbytes = load_all()
        checks = bind_checks(text, record, config, vbytes)
        print("checks " + " ".join(f"{k}={int(v)}"
                                   for k, v in checks.items()))
        if not all(checks.values()):
            bad = [k for k, v in checks.items() if not v]
            raise Refuse("bind_fail_" + ",".join(bad))
        coords, label = gate_accept(record)
        if list(coords) != COORDS or label != "T1":
            raise Refuse("gate_accept_mismatch")
        drv = {"--self-test": None, "--check": None}
        if "--no-driver" not in argv:
            drv = driver_light()
            if not all(drv.values()):
                raise Refuse(f"driver_light_fail={drv}")
        print(f"RESULT t9_d1_bind pass=1 run={RUN_ID} "
              f"slot_log_sha256={SLOT_LOG_SHA} records=2 distinct=1 "
              f"label=T1 coords=1,0,1,1 gate_accept=1 "
              f"driver_self_test={int(bool(drv['--self-test']))} "
              f"driver_check={int(bool(drv['--check']))} "
              f"cond1_enlarged=1 "
              f"cond2=not_run GRH=1 s=4 slack=2 "
              f"saturation=UNKNOWN closes=none")
        return 0
    except Refuse as exc:
        print(f"RESULT t9_d1_bind pass=0 refuse={exc} run={RUN_ID} "
              f"GRH=1 s=4 slack=2 saturation=UNKNOWN cond2=not_run "
              f"closes=none")
        return 2
    except Exception as exc:
        print(f"RESULT t9_d1_bind pass=0 fail={type(exc).__name__}:{exc} "
              f"run={RUN_ID} GRH=1 cond2=not_run closes=none")
        return 1


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: D1 record bound to exact-verifier log but not to the
#   slot artefact that produced the survivor; a record could be
#   quoted with no provenance chain to run/slot.log. Rule: bind
#   slot transcript (run/head/slot.log sha/RESULT/SURVIVOR) ->
#   record -> verifier artefact -> gate -> config in one checker,
#   drift anywhere refuses.
# - Trouble: survivors=2 is B2/B3 records of ONE divisor, and
#   driver --self-test/--check hardcode d1_accepted=0. Rule:
#   dedupe before quoting; acceptance is gate.accept_d1 on the
#   bound record, driver light is toy/calib only, cond2 not run.
# - Measure: next t9 artefact = driver diag/prod slot RESULT +
#   export + verifier same slot under enlarged Gamma, 0 new
#   binding sheets.
