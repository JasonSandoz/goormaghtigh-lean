#!/usr/bin/env python3
"""Extract the t17-only enlarged cond2 row from the lane116 monolith.

Why: monolith slots 51148214964 (bridge) / 51148230432 (axioms) both
SIGTERM exit 143, no slot.log/artifact, no Lean verdict (lane117).
Rule: never retry the same shape. The generator refuses enlarged-only
emit (E3), so this script extracts verbatim slices -- preamble defs
(xorVec/combo/allCoeffs/zero35) + the t17 section (lines between the
t17 and t18 enlarged markers) -- from drafts/lane116_t17_bridge.lean
(sha256 pinned). No Bool list is hand-copied or altered; the script
asserts the extracted section is a byte-identical substring, simulates
all four theorems in Python, and refuses on any drift.
"""
import hashlib, itertools, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "drafts/lane116_t17_bridge.lean"
OUT = ROOT / "drafts/lane116_t17_only.lean"
AX = ROOT / "drafts/lane116_t17_only_axioms.lean"
PIN = "fb450f3f85335032b9454c3311e66069b3552373a3907f585b7cb73f45b820a9"

src = SRC.read_text()
assert hashlib.sha256(src.encode()).hexdigest() == PIN, "monolith sha drift"

def slice_between(a, b):
    i, j = src.index(a), src.index(b)
    assert i < j
    return src[i:j]

preamble = slice_between("namespace GoormaghtighH2StollCond2\n",
                         "def zero15")
zero35 = "def zero35 : List Bool := List.replicate 35 false\n"
assert zero35 in src
section = slice_between("/-! ## Enlarged Gamma: t17",
                        "/-! ## Enlarged Gamma: t18")
assert section.rstrip().endswith("decide +kernel")
for bad in ("t18", "sigmaCols15", "qSet", "native_decide", "sorry"):
    assert bad not in section, bad

header = """/-
  t17-only split of drafts/lane116_t17_bridge.lean (sha256
  fb450f3f85335032b9454c3311e66069b3552373a3907f585b7cb73f45b820a9),
  extracted verbatim by drafts/lane116_t17_split.py. The 6146-line
  monolith slots 51148214964/51148230432 SIGTERMed (exit 143, no
  slot.log, no verdict; lane117_t17poitou) -- do not retry that
  shape; this file is the per-row split (32x35 enumerations only).

  Quotable ceiling, whole: t17 cond2 vacuous enlarged-route,
  tag=im_eq_pi2Gamma_enlarged, q_computed=0, GRH=1,
  certifyMode=certifyResult=0, isoUsed=0 (2->0 discharged GHA
  51136831968), kerDim=kerDimUpper=5, s=5, Stage-1 not
  true-annihilator. Nothing here closes t17; S1a/S1c, Coleman logs
  of the 5 basis generators, saturation and delta_class/GRH
  removal remain owed. Basis <D0, D3, D11, crack21_deg16,
  crack30_deg8>; non-basis D31,D33,crack30_deg12_alt,
  crack30_deg12_nonraising are relation/calibration checks.
  Selmer sha256 05e636f3731c374ee61abbab2f3e48ea9b5ab925ed1763baea2960c5748a5829;
  orbit artefact sha256 663bfabb2a9331a29cd22f08ea6678da54caa40ad2fce5e5b039e9cda5316941.
-/

"""
body = header + preamble + zero35 + "\n" + section + \
    "\nend GoormaghtighH2StollCond2\n"
assert section in body and preamble in body
assert body.count("decide +kernel") == 4

# Python simulation of the four theorems from the extracted Bool lists.
def parse_def(name):
    m = re.search(rf"def {name} : List \(List Bool\) :=\n(.*?)\n\n", section, re.S)
    assert m, name
    return [[b == "true" for b in row.split(", ")]
            for row in re.findall(r"\[((?:true|false)(?:, (?:true|false))*)\]", m.group(1))]

sigma, gamma = parse_def("sigmaCols17"), parse_def("gammaCoords17Enlarged")
pi2, im = parse_def("pi2Gamma17Enlarged"), parse_def("imSigma17")
assert len(sigma) == 5 and all(len(c) == 35 for c in sigma)
assert len(gamma) == 5 and all(len(c) == 5 for c in gamma)
assert len(pi2) == len(im) == 32
assert len({tuple(v) for v in pi2}) == len({tuple(v) for v in im}) == 32
assert all(len(v) == 35 for v in pi2 + im)

def combo(cols, coeffs):
    acc = [False] * len(cols[0])
    for c, on in zip(cols, coeffs):
        if on:
            acc = [a ^ b for a, b in zip(acc, c)]
    return acc

coeffs = list(itertools.product([False, True], repeat=5))
# Lean allCoeffs order: first coordinate fastest -- set equality suffices here,
# list equality for cond2 is checked directly below.
span = {tuple(combo(gamma, c)) for c in coeffs}
assert span == {tuple(c) for c in coeffs}          # span_gamma eq univ
assert all(combo(sigma, c) != [False] * 35 or tuple(c) in span
           for c in coeffs)                        # cond1
assert im == pi2                                   # cond2, list equality
assert sorted(tuple(combo(sigma, c)) for c in coeffs) == \
       sorted(tuple(v) for v in im)                # im really is im(sigma)

OUT.write_text(body)
ax = body + """
#print axioms GoormaghtighH2StollCond2.shape_t17_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t17_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t17_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t17_im_eq_pi2Gamma_enlarged
"""
AX.write_text(ax)
for p in (OUT, AX):
    t = p.read_text()
    print(p.relative_to(ROOT), "lines", t.count("\n"),
          "sha256", hashlib.sha256(t.encode()).hexdigest())
print("RESULT lane116_t17_split simulation=4/4 span=5/5 pi2=32 im=32 "
      "section_byte_identical=1 decide_kernel=4 EXIT:0")
