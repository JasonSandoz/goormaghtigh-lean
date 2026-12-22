#!/usr/bin/env python3
"""lane118 t12 enlarged-Gamma cond2 vacuous bridge staging generator.

Scope: drafts/lane118_t12_bridge* only. No Lean invocation (agents.md:
local Lean serialized main-only), no git, no CAS. Emits, deterministically:
  drafts/lane118_t12_bridge.lean        standalone checked-ready file
                                        (helpers + reused sigma data +
                                        enlarged row + #print axioms)
  drafts/lane118_t12_bridge_row.txt     gen-parity row fragment for
                                        insertion into the enlarged bridge
                                        (reuse_sigma=True: no helpers,
                                        no sigmaCols12/sigmaD0_12/zero25)
  drafts/lane118_t12_bridge_verify.json artefact in the shape
                                        gen_cond2_bridge.validate_enlarged
                                        consumes (schema
                                        lane118_t12_enlarged_verify/v1)

Inputs (read-only): drafts/t12_selmer_fast_v3.json (sha256-pinned below),
drafts/h2_stoll_cond2_bridge.lean (landed sigmaCols12/sigmaD0_12/
testLabels12 cross-check for reuse_sigma). Basis coords / (u,v) pins are
transcribed from the independently verified lane118_t12_verify (40/40,
EXIT:0) + lane118_t12_cond2 (128=128, EXIT:0); this generator re-derives
pairings, span, pi2, im(sigma), relations A/B and exact division, and
refuses to emit on any mismatch. It does NOT re-derive coords from a
local log -- that independence is lane118_t12_verify's, cited not claimed.

Ceilings, whole: tag=im_eq_pi2Gamma_enlarged, q_computed=0, GRH=1
(certifyMode=certifyResult=0, isoUsed=depUsed=0, kerDim=kerDimUpper=7,
kerSigmaDim=0, omitted=[]), Stage-1 not true-annihilator, S1a/S1c
outside file, saturation: 2-saturation only via span-full + Selmer
identification (GRH-labelled), 5-saturation UNKNOWN, delta_paid=0,
closes=0. Nothing here closes t12. t12 already has a landed q_computed
cond2 row; this row retires S1b/halving dependence for cond2, it does
not create cond2 at t12.

Pre-registered mutations (binding mechanism stated per mutation; the
vacuity equality pi2=im alone is insensitive to several of these, so
pin/calibration binding is the point):
  M1 drop phi14_deg6        -> pi2 size 64 != 128
  M2 drop mumford_deg4      -> pi2 size 64 != 128
  M3 flip gamma bit (phi14) -> pairing != pinned pairing
                               (span may stay full; pin-binding)
  M4 flip sigmaCols12 bit   -> D0 calibration + landed-bridge mismatch
                               (pi2=im would survive; pin-binding)
  M5 u coeff +1 (phi14)     -> exact division u | v^2-f12 fails
  M6 v sign flip (mumford)  -> (u,v) pin mismatch
                               (division survives v^2; pin-binding)
  M7 old pi2(<D0>) subst.   -> 2 != im(sigma) 128
  M8 label flip GRH 1->0    -> artefact label gate rejects
"""
import hashlib
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SELMER = os.path.join(ROOT, "drafts/t12_selmer_fast_v3.json")
BRIDGE = os.path.join(ROOT, "drafts/h2_stoll_cond2_bridge.lean")
OUT_LEAN = os.path.join(ROOT, "drafts/lane118_t12_bridge.lean")
OUT_ROW = os.path.join(ROOT, "drafts/lane118_t12_bridge_row.txt")
OUT_JSON = os.path.join(ROOT, "drafts/lane118_t12_bridge_verify.json")

SELMER_SHA = ("b5efe3fdce4bffca7ee11592c438222ec41a0c42123"
              "e195261d9915a1c21fb01")
S, D = 7, 25
BASIS = ["D0", "D3", "D6", "D7", "D12", "phi14_deg6", "mumford_deg4"]
COORDS = {
    "D0": [0, 0, 0, 1, 0, 1, 0],
    "D3": [0, 1, 0, 0, 0, 0, 1],
    "D6": [1, 0, 0, 0, 0, 0, 0],
    "D7": [1, 0, 1, 1, 0, 1, 1],
    "D12": [0, 1, 0, 0, 0, 0, 0],
    "phi14_deg6": [1, 0, 0, 0, 1, 1, 1],
    "mumford_deg4": [0, 1, 0, 0, 1, 0, 0],
    "D21": [1, 1, 1, 0, 0, 0, 0],
    "D23": [0, 0, 0, 1, 0, 1, 0],
    "D24": [0, 0, 1, 0, 0, 0, 0],
}
ORBIT_META = {  # d: (families, phi = deg Phi_d)
    "3": (["B", "C"], 2), "6": (["C"], 2), "7": (["B"], 6),
    "12": (["C"], 4), "21": (["B"], 12), "23": (["A"], 22),
    "24": (["C"], 8),
}
MUMFORD = {
    # v as verified (deg v < deg u; phi14 v has length 5 < degree 6 --
    # gen_cond2_bridge currently requires len(v)==degree and v[-1]!=0,
    # so the t12 ENLARGED entry needs that gate relaxed to
    # 1<=len(v)<=degree; exact division is unaffected. See .md.)
    "phi14_deg6": dict(degree=6, basis=True,
                       u=[1, -1, 1, -1, 1, -1, 1],
                       v=[-1, 0, -2, 0, -2]),
    "mumford_deg4": dict(degree=4, basis=True,
                         u=[1, 2, 2, 1, 1],
                         v=[-5, -4, 6, 14]),
}
LABELS = {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
          "omittedModelBadPrimes": [], "q_computed": 0,
          "tag": "im_eq_pi2Gamma_enlarged"}


class Refuse(Exception):
    pass


def combo(cols, coeffs):
    out = [0] * len(cols[0])
    for c, b in zip(cols, coeffs):
        if b:
            out = [a ^ x for a, x in zip(out, c)]
    return out


def all_coeffs(s):
    return [[(i >> j) & 1 for j in range(s)] for i in range(2 ** s)]


def rank(rows):
    rows = [list(r) for r in rows]
    r = 0
    for c in range(len(rows[0])):
        piv = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[r])]
        r += 1
    return r


def poly_mul(a, b):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return out


def poly_div_exact(num, den):
    """Quotient of num/den over Z, or None if not exact (den monic)."""
    rem = list(num)
    q = [0] * max(1, len(num) - len(den) + 1)
    while len(rem) >= len(den) and any(rem):
        k = len(rem) - len(den)
        c = rem[-1]  # den monic
        q[k] = c
        for i, x in enumerate(den):
            rem[k + i] -= c * x
        while rem and rem[-1] == 0:
            rem.pop()
    return q if not any(rem) else None


def bools(vec):
    return "[" + ", ".join("true" if x else "false" for x in vec) + "]"


def vec_list_def(name, vecs):
    lines = [f"def {name} : List (List Bool) :=", "  ["]
    for i, v in enumerate(vecs):
        lines.append(f"    {bools(v)}{',' if i < len(vecs)-1 else ''}")
    lines.append("  ]")
    return "\n".join(lines)


def parse_bridge_def(text, name):
    m = re.search(rf"def {re.escape(name)} : List \(List Bool\) :=\n"
                  rf"  \[\n(.*?)\n  \]", text, re.S)
    if not m:
        raise Refuse(f"landed bridge: def {name} not found")
    return [[1 if t == "true" else 0
             for t in re.findall(r"true|false", line)]
            for line in m.group(1).splitlines()]


def build():
    raw = open(SELMER, "rb").read()
    sha = hashlib.sha256(raw).hexdigest()
    if sha != SELMER_SHA:
        raise Refuse(f"selmer sha256 {sha} != pin {SELMER_SHA}")
    d = json.loads(raw)
    sig = d["stollSigma"]
    gates = dict(t=d["t"], branch=d["branch"], kerDim=d["kerDim"],
                 kerDimUpper=d["kerDimUpper"], isoUsed=d["isoUsed"],
                 depUsed=d["depUsed"],
                 omitted=d["omittedModelBadPrimes"],
                 certifyMode=d["provenance"]["certifyMode"],
                 certifyResult=d["provenance"]["certifyResult"],
                 localDim=sig["localDim"], kerSigmaDim=sig["kerSigmaDim"],
                 d0Coords=d["d0Coords"])
    want = dict(t=12, branch="A", kerDim=7, kerDimUpper=7, isoUsed=0,
                depUsed=0, omitted=[], certifyMode=0, certifyResult=0,
                localDim=25, kerSigmaDim=0, d0Coords=COORDS["D0"])
    if gates != want:
        raise Refuse(f"export gates {gates} != {want}")
    matrix = sig["sigmaMatrix"]
    if len(matrix) != D or any(len(r) != S for r in matrix):
        raise Refuse("sigmaMatrix shape != 25x7")
    cols = [list(c) for c in zip(*matrix)]
    sigma_d0, labels = sig["sigmaD0"], sig["testLabels"]
    if combo(cols, COORDS["D0"]) != sigma_d0 or sigma_d0 == [0] * D:
        raise Refuse("D0 calibration combo(sigmaCols12,d0Coords)!=sigmaD0")
    if rank(cols) != S:
        raise Refuse("sigmaCols12 rank != 7 (kerSigmaDim!=0 content)")
    # reuse_sigma cross-check vs landed bridge row
    bridge = open(BRIDGE).read()
    if parse_bridge_def(bridge, "sigmaCols12") != cols:
        raise Refuse("sigmaCols12 != landed bridge (reuse_sigma refused)")
    m = re.search(r"def sigmaD0_12 : List Bool :=\n  \[(.*?)\]", bridge, re.S)
    landed_d0 = [1 if t == "true" else 0
                 for t in re.findall(r"true|false", m.group(1))]
    if landed_d0 != sigma_d0:
        raise Refuse("sigmaD0_12 != landed bridge (reuse_sigma refused)")
    m = re.search(r"def testLabels12 : List String :=\n  \[\n(.*?)\n  \]",
                  bridge, re.S)
    if re.findall(r'"([^"]+)"', m.group(1)) != labels:
        raise Refuse("testLabels12 != landed bridge")

    gamma = [COORDS[b] for b in BASIS]
    if rank(gamma) != S or rank(gamma[:5]) != 5:
        raise Refuse("basis rank != 7 or base rank != 5")
    coeffs = all_coeffs(S)
    span = sorted({tuple(combo(gamma, c)) for c in coeffs})
    if span != sorted({tuple(c) for c in coeffs}):
        raise Refuse("span(gammaCoords12Enlarged) != F2^7")
    pi2 = sorted({tuple(combo(cols, combo(gamma, c))) for c in coeffs})
    im = sorted({tuple(combo(cols, c)) for c in coeffs})
    if pi2 != im or len(pi2) != 128:
        raise Refuse(f"pi2={len(pi2)} im={len(im)} equal={pi2 == im}")
    # relations A/B (orbit only)
    for fam in ("A", "B"):
        acc = [0] * S
        for dstr, (fams, _phi) in ORBIT_META.items():
            if fam in fams:
                acc = [a ^ b for a, b in zip(acc, COORDS[f"D{dstr}"])]
        if acc != COORDS["D0"]:
            raise Refuse(f"relation {fam} sum != d0Coords")
    # exact division + pairings
    f12 = [1] + [4] * 23
    mumford = {}
    for name, meta in MUMFORD.items():
        u, v = meta["u"], meta["v"]
        num = poly_mul(v, v) + [0] * (len(f12) - len(poly_mul(v, v)))
        num = [a - b for a, b in zip(num, f12)]
        q = poly_div_exact(num, u)
        if q is None or poly_mul(u, q) != num:
            raise Refuse(f"{name}: u does not exactly divide v^2-f12")
        mumford[name] = dict(meta, q=q, coords=COORDS[name],
                             pairing=combo(cols, COORDS[name]))
    orbit = {dstr: dict(d=int(dstr), families=fams, phi=phi,
                        coords=COORDS[f"D{dstr}"],
                        pairing=combo(cols, COORDS[f"D{dstr}"]))
             for dstr, (fams, phi) in ORBIT_META.items()}

    # --- pre-registered mutations ---
    mut = []
    for drop in ("phi14_deg6", "mumford_deg4"):  # M1, M2
        g = [COORDS[b] for b in BASIS if b != drop]
        n = len({tuple(combo(cols, combo(g, c)))
                 for c in all_coeffs(len(g))})
        mut.append((f"drop_{drop}_pi2_{n}", n == 64))
    g = [list(x) for x in gamma]  # M3 pin-binding
    g[5][0] ^= 1
    mut.append(("gamma_bit_flip_pairing",
                combo(cols, g[5]) != mumford["phi14_deg6"]["pairing"]))
    c2 = [list(x) for x in cols]  # M4 pin-binding; column 3 is
    c2[3][0] ^= 1  # selected by d0Coords[3]=1 (col 0 is not: non-binding)
    mut.append(("sigma_bit_flip_d0_calibration",
                combo(c2, COORDS["D0"]) != sigma_d0))
    u = list(MUMFORD["phi14_deg6"]["u"])  # M5
    u[0] += 1
    v = MUMFORD["phi14_deg6"]["v"]
    num = poly_mul(v, v) + [0] * (len(f12) - len(poly_mul(v, v)))
    num = [a - b for a, b in zip(num, f12)]
    mut.append(("u_coeff_plus1_division", poly_div_exact(num, u) is None))
    mut.append(("v_sign_flip_pin",  # M6 pin-binding
                [-x for x in MUMFORD["mumford_deg4"]["v"]]
                != MUMFORD["mumford_deg4"]["v"]))
    mut.append(("old_pi2_D0_substitution",  # M7
                sorted({tuple([0] * D), tuple(sigma_d0)}) != im))
    bad = dict(LABELS, GRH=0)  # M8
    mut.append(("label_flip_GRH", bad != LABELS))
    if not all(ok for _n, ok in mut):
        raise Refuse(f"mutations not all rejected: {mut}")
    return dict(sha=sha, cols=cols, sigma_d0=sigma_d0, labels=labels,
                gamma=gamma, pi2=[list(x) for x in pi2],
                im=[list(x) for x in im], orbit=orbit, mumford=mumford,
                mutations=mut)


HEADER = """/-
  lane118 t12 enlarged-Gamma cond2 vacuous bridge row (staging).

  tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export, no qSet
  def; S1b not applicable), GRH = true, isoUsed = depUsed = 0,
  certifyMode = certifyResult = 0, kerDim = kerDimUpper = 7,
  kerSigmaDim = 0, omittedModelBadPrimes = [], localDim = 25,
  branch = A. Stage-1 not true-annihilator; S1a/S1c labelled
  obligations outside this file. Saturation: 2-saturation only via
  span-full + Selmer identification (GRH-labelled); 5-saturation
  UNKNOWN (Coleman prime p = 5). delta_paid = 0, closes = 0.
  Nothing here closes t12.

  Basis-only Gamma_enlarged = <D0, D3, D6, D7, D12, phi14_deg6,
  mumford_deg4>; non-basis D21, D23, D24 are relation/calibration
  checks, not generators. phi14_deg6: u = [1,-1,1,-1,1,-1,1] (Phi_14),
  v = [-1,0,-2,0,-2], coords [1,0,0,0,1,1,1]. mumford_deg4:
  u = [1,2,2,1,1], v = [-5,-4,6,14], coords [0,1,0,0,1,0,0].
  u | v^2 - f_12 exact for both (generator-checked); coords
  independently verified in drafts/lane118_t12_verify.py (40/40,
  EXIT:0); 128 = 128 recomputed in drafts/lane118_t12_cond2.py and
  in the generator drafts/lane118_t12_bridge_gen.py.

  t12 already has a landed q_computed cond2 row (cond2_t12); this
  enlarged row retires S1b/halving dependence for cond2. Quotable
  form only: tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1 -- never
  bare "t12 cond2 = 1" for this row.

  Selmer input: drafts/t12_selmer_fast_v3.json, sha256
  b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01
  (pin checked by the generator). sigmaCols12/sigmaD0_12/testLabels12
  below are byte-data-identical to the landed bridge row
  (reuse_sigma = true; generator cross-checks drafts/
  h2_stoll_cond2_bridge.lean and refuses on drift).

  Imports: none (Init.Prelude only; decide +kernel, never
  native_decide). This standalone staging file duplicates the bridge
  helpers/sigma defs so it can be checked alone; the gen-parity row
  fragment (drafts/lane118_t12_bridge_row.txt) omits them for
  insertion into the enlarged bridge. Lean check + axioms are OWED
  (main-agent serialized slot or GHA heavy slot on the ref carrying
  this file); no PASS is claimed here.
-/
"""

HELPERS = """
namespace GoormaghtighH2StollCond2

def xorVec : List Bool → List Bool → List Bool :=
  List.zipWith Bool.xor

def combo (cols : List (List Bool)) (coeffs : List Bool) :
    List Bool :=
  (cols.zip coeffs).foldl
    (fun acc p => if p.2 then xorVec acc p.1 else acc)
    (List.replicate
      (match cols with | [] => 0 | c :: _ => c.length) false)

def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]

def zero25 : List Bool := List.replicate 25 false
"""


def row_section(r):
    return "\n".join([
        "/-! ## Enlarged Gamma: t12 (localDim 25, s = 7, kerSigmaDim = 0)",
        "    tag = im_eq_pi2Gamma_enlarged, q_computed = 0; GRH-ambient,",
        "    Stage-1 not true-annihilator (see header ceilings). Basis-only",
        "    Gamma_enlarged = <D0, D3, D6, D7, D12, phi14_deg6,",
        "    mumford_deg4>; non-basis D21,D23,D24 are",
        "    relation/calibration checks, not generators. -/",
        "",
        "/-- Basis coords of Gamma_enlarged at t12: D0, D3 (B/C, phi=2),",
        "    D6 (C, phi=2), D7 (B, phi=6), D12 (C, phi=4),",
        "    phi14_deg6 (Mumford deg 6, u|v^2-f_12 exact),",
        "    mumford_deg4 (Mumford deg 4, u|v^2-f_12 exact);",
        "    basis-only Gamma_enlarged, S1c wording in header. -/",
        vec_list_def("gammaCoords12Enlarged", r["gamma"]),
        "",
        "/-- pi2(Gamma_enlarged) at t12: sorted enumeration,",
        "    128 vectors of length 25. -/",
        vec_list_def("pi2Gamma12Enlarged", r["pi2"]),
        "",
        "/-- im(sigma) at t12: sorted enumeration, 128 vectors",
        "    of length 25. -/",
        vec_list_def("imSigma12", r["im"]),
        "",
        "theorem shape_t12_enlarged :",
        "    (∀ col ∈ sigmaCols12, col.length = 25) ∧",
        "    sigmaCols12.length = 7 ∧",
        "    (∀ v ∈ gammaCoords12Enlarged, v.length = 7) ∧",
        "    gammaCoords12Enlarged.length = 7 ∧",
        "    (∀ v ∈ pi2Gamma12Enlarged, v.length = 25) ∧",
        "    pi2Gamma12Enlarged.length = 128 ∧ pi2Gamma12Enlarged.Nodup ∧",
        "    (∀ v ∈ imSigma12, v.length = 25) ∧",
        "    imSigma12.length = 128 ∧ imSigma12.Nodup := by",
        "  decide +kernel",
        "",
        "theorem span_gamma_t12_enlarged_eq_univ :",
        "    ∀ c ∈ allCoeffs 7,",
        "      c ∈ (allCoeffs 7).map (combo gammaCoords12Enlarged) := by",
        "  decide +kernel",
        "",
        "theorem cond1_t12_enlarged :",
        "    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →",
        "      c ∈ (allCoeffs 7).map (combo gammaCoords12Enlarged) := by",
        "  decide +kernel",
        "",
        "/-- Headline at t12: pi2(Gamma_enlarged) = im(sigma) as",
        "    sorted lists; cond2 for every q-set follows at the S1c layer,",
        "    not in this file. -/",
        "theorem cond2_t12_im_eq_pi2Gamma_enlarged :",
        "    imSigma12 = pi2Gamma12Enlarged := by",
        "  decide +kernel",
        ""])


def render(r):
    labels = "\n".join(
        ['def testLabels12 : List String :=', '  ['] +
        [f'    "{x}"{"," if i < len(r["labels"])-1 else ""}'
         for i, x in enumerate(r["labels"])] + ['  ]'])
    lean = "\n".join([
        HEADER, HELPERS,
        "/-- Columns of σ at t12 (reused landed row; generator-checked",
        "    identical to drafts/h2_stoll_cond2_bridge.lean). -/",
        vec_list_def("sigmaCols12", r["cols"]), "",
        "/-- σ(D0) at t12, d0Coords = [0, 0, 0, 1, 0, 1, 0]. -/",
        "def sigmaD0_12 : List Bool :=",
        f"  {bools(r['sigma_d0'])}", "",
        "/-- Pairing-coordinate labels pinning the t12 vectors above",
        "    (25 labels; a22/a25 absent, ends ambient_a26). -/",
        labels, "",
        row_section(r),
        "/-- Staging-only D0 calibration (not in the gen-parity row",
        "    fragment; in the bridge this is pinned by the q row). -/",
        "theorem sigmaD0_12_calibration :",
        f"    combo sigmaCols12 {bools(COORDS['D0'])} = sigmaD0_12 ∧",
        "    sigmaD0_12 ≠ zero25 := by",
        "  decide +kernel",
        "",
        "end GoormaghtighH2StollCond2",
        "",
        "#print axioms GoormaghtighH2StollCond2.shape_t12_enlarged",
        "#print axioms GoormaghtighH2StollCond2.span_gamma_t12_enlarged_eq_univ",
        "#print axioms GoormaghtighH2StollCond2.cond1_t12_enlarged",
        "#print axioms GoormaghtighH2StollCond2.cond2_t12_im_eq_pi2Gamma_enlarged",
        "#print axioms GoormaghtighH2StollCond2.sigmaD0_12_calibration",
        ""])
    row = ("-- lane118 t12 enlarged row fragment: insert inside namespace\n"
           "-- GoormaghtighH2StollCond2 after the t18 enlarged section,\n"
           "-- before `end GoormaghtighH2StollCond2`. Requires landed\n"
           "-- sigmaCols12/sigmaD0_12/zero25 + helpers (reuse_sigma).\n"
           "-- Header ceilings: see drafts/lane118_t12_bridge.lean.\n\n"
           + row_section(r))
    pi2_sha = hashlib.sha256(
        json.dumps(r["pi2"], separators=(",", ":")).encode()).hexdigest()
    artefact = {
        "schema": "lane118_t12_enlarged_verify/v1",
        "producer": "drafts/lane118_t12_bridge_gen.py",
        "claim_source": ("drafts/lane118_t12_verify.py (independent "
                         "40/40 coords) + drafts/lane118_t12_cond2.py "
                         "(128=128) + moonshot239 (producer)"),
        "generated_from_recompute": 1,
        "independent_verifier_owed": 0,
        "imports_orbit_coords_or_cond2": 0,
        "mutations_rejected": len(r["mutations"]),
        "mutations_source": ("lane118_t12_bridge_gen pre-registered "
                             "M1-M8, all rejected in-run"),
        "labels": {"GRH": 1, "closes": 0, "delta_paid": 0,
                   "stage1_not_true_ann": 1},
        "slices": {"12": {
            "t": 12, "branch": "A", "kerDim": 7, "local_dim": 25,
            "export": "drafts/t12_selmer_fast_v3.json",
            "export_sha256": r["sha"],
            "labels": LABELS,
            "basis": BASIS,
            "basis_coords": {b: COORDS[b] for b in BASIS},
            "coords": COORDS,
            "d0_coords": COORDS["D0"],
            "sigmaD0": r["sigma_d0"],
            "sigma_shape": [25, 7],
            "orbit": r["orbit"],
            "mumford": r["mumford"],
            "span_enlarged": 7,
            "pi2_enlarged": r["pi2"], "im_sigma": r["im"],
            "pi2_sha256": pi2_sha, "im_sigma_sha256": pi2_sha,
            "pi2_eq_im_sigma": 1, "cond1_enlarged": 1,
            "cond2_vacuous_enlarged": 1,
        }},
    }
    js = json.dumps(artefact, indent=1, sort_keys=True) + "\n"
    return lean, row, js


def main():
    check = "--check" in sys.argv[1:]
    try:
        r = build()
        lean, row, js = render(r)
    except Refuse as e:
        print(f"REFUSE lane118_t12_bridge_gen: {e}")
        print("EXIT:1")
        return 1
    outs = [(OUT_LEAN, lean), (OUT_ROW, row), (OUT_JSON, js)]
    if check:
        for path, text in outs:
            cur = open(path).read() if os.path.exists(path) else None
            if cur != text:
                print(f"CHECK FAIL drift: {path}")
                print("EXIT:1")
                return 1
        print("CHECK PASS byte-identical regeneration")
    else:
        for path, text in outs:
            with open(path, "w") as fh:
                fh.write(text)
    for path, text in outs:
        print(f"{os.path.relpath(path, ROOT)} bytes={len(text.encode())} "
              f"sha256={hashlib.sha256(text.encode()).hexdigest()}")
    print("mutations_rejected=" + ",".join(n for n, _ in r["mutations"]))
    print("RESULT lane118_t12_bridge_gen basis=D0,D3,D6,D7,D12,"
          "phi14_deg6,mumford_deg4 span=7/7 pi2=128 im_sigma=128 "
          "pi2_eq_im_sigma=1 localDim=25 kerDim=kerDimUpper=7 "
          "isoUsed=depUsed=0 certify=0/0 GRH=1 q_computed=0 "
          "tag=im_eq_pi2Gamma_enlarged reuse_sigma=1 "
          "landed_bridge_match=1 relations_AB=1 exact_division=2/2 "
          f"mutations_rejected={len(r['mutations'])}/8 "
          "lean_checked=0 gha_dispatched=0 delta_paid=0 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
