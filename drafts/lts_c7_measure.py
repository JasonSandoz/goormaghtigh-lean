#!/usr/bin/env python3
"""Measure drafts/lts_c7_calibration.lean for LTS sizing (spec
drafts/lts_c7_calibration.md section 6.5). Text-only: NO Lean run,
so check wall time / peak RSS stay null here and must come from the
serialized/GHA check slot.log (EXIT + elapsed + peak RSS). This
script fills the static half: lines/bytes split generic / C7 data /
GateCert3+glue / header+imports / concluding, decide count by kind,
import list, forbidden-token lint, sha256. Extrapolation to H3
(t=7,13,19) is labelled ESTIMATE: generic once + per-curve data
scaled by ambientDim^2/18^2 -- it does not size Branch A 56x56
decide, H4, or theory fields.
RESULT line last on every path; missing RESULT = did not run."""
import hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEAN = ROOT / "drafts/lts_c7_calibration.lean"
FORBIDDEN = ["sorry","admit","axiom","native_decide","macro",
             "syntax","elab","attribute"]
# section anchors (marker -> section starting there)
ANCHORS = [("namespace LtsC7Calibration", "generic"),
           ("def repunit", "gate_glue"),
           ("def c7Cert :", "c7_data"),
           ("theorem c7_calibration_conditional", "concluding")]

def measure(text):
    lines = text.splitlines()
    starts = []
    for marker, name in ANCHORS:
        idx = [i for i, l in enumerate(lines) if marker in l]
        if len(idx) != 1:
            raise ValueError(f"anchor {marker!r} count={len(idx)}")
        starts.append((idx[0], name))
    starts.sort()
    sections, prev, prev_name = {}, 0, "header_imports"
    for idx, name in starts:
        seg = lines[prev:idx]
        sections[prev_name] = (len(seg), sum(len(l)+1 for l in seg))
        prev, prev_name = idx, name
    seg = lines[prev:]
    sections[prev_name] = (len(seg), sum(len(l)+1 for l in seg))
    # decide by kind: section of occurrence
    bounds = [(0, "header_imports")] + starts
    def section_of(i):
        s = "header_imports"
        for idx, name in bounds:
            if i >= idx: s = name
        return s
    decides = {}
    for i, l in enumerate(lines):
        for _ in re.finditer(r"\bdecide\b", l):
            k = section_of(i)
            decides[k] = decides.get(k, 0) + 1
    imports = [l.split()[1] for l in lines if l.startswith("import ")]
    lint = {t: len(re.findall(rf"\b{t}\b", text)) for t in FORBIDDEN}
    lint["hash_cmd"] = sum(1 for l in lines if l.startswith("#"))
    lint["dquote"] = text.count('"')
    lint["attr"] = text.count("@[")
    return sections, decides, imports, lint

def main(argv):
    if "--self-test" in argv:
        base = LEAN.read_text()
        s, d, imp, lint = measure(base)
        assert sum(v[0] for v in s.values()) == len(base.splitlines())
        assert d.get("c7_data", 0) >= 3, d  # 3 Selmer identities+
        mut = base.replace("def c7Cert :", "def c7CertX")
        try:
            measure(mut); print("RESULT lts_c7_measure self_test=0 mut_anchor=accepted"); return 1
        except ValueError:
            pass
        _, _, _, ml = measure(base + "\n-- sorry\n")
        assert ml["sorry"] == lint["sorry"] + 1
        print(f"RESULT lts_c7_measure self_test=1 sections={len(s)} "
              f"decides={sum(d.values())} mutations_rejected=2 lean_checked=0")
        return 0
    text = LEAN.read_text()
    sha = hashlib.sha256(text.encode()).hexdigest()
    s, d, imp, lint = measure(text)
    total_lines, total_bytes = len(text.splitlines()), len(text.encode())
    # H3 estimate: generic+gate_glue+header+concluding once,
    # c7_data scaled amb^2 (C13 amb45, C19 amb52 vs C7 amb18)
    fixed = total_lines - s["c7_data"][0]
    scale = 1 + (45/18)**2 + (52/18)**2
    h3_est = round(fixed + s["c7_data"][0] * scale)
    out = {"file": "drafts/lts_c7_calibration.lean", "sha256": sha,
           "totalLines": total_lines, "totalBytes": total_bytes,
           "sections": {k: {"lines": v[0], "bytes": v[1]} for k, v in s.items()},
           "decideByKind": d, "decideTotal": sum(d.values()),
           "imports": imp, "lint": lint,
           "checkWallTime": None, "peakMemory": None,
           "h3LinesEstimate": h3_est,
           "labels": "calibration only, visibly conditional B1/B2a/B2b/B3+"
                     "shape/vanishes; closes no curve/leaf; estimate "
                     "sizes H3-shaped curves only"}
    if "--json" in argv:
        print(json.dumps(out, indent=1))
    lint_bad = sum(lint.values())
    print(f"RESULT lts_c7_measure lines={total_lines} bytes={total_bytes} "
          f"generic={s['generic'][0]} c7_data={s['c7_data'][0]} "
          f"gate_glue={s['gate_glue'][0]} concluding={s['concluding'][0]} "
          f"decides={sum(d.values())} selmer_decides={d.get('c7_data',0)} "
          f"imports={len(imp)} lint_hits={lint_bad} h3_est_lines={h3_est} "
          f"wall_rss=owed_from_check_slot lean_checked=0 sha256={sha[:12]}")
    return 0 if lint_bad == 0 else 1

if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except Exception as e:
        print(f"RESULT lts_c7_measure pass=0 error={type(e).__name__}:{e}")
        sys.exit(2)
