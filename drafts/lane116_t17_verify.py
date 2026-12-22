#!/usr/bin/env python3
"""lane116 t17 cond2 bridge-row verify prep (light; no Lean, no git).

Runs drafts/lane116_t17_gen.py (scope copy of gen_cond2_bridge.py +
swarm112 t17 entry + spec section 2 de-hardcoding) through:
  R1 regression: canonical + C13/t15 enlarged == swarm107 staging sha
  R2 regression: canonical + C13/t15/t18 enlarged == swarm111 staging sha
     (proves de-hardcoding changed no existing byte)
  R3 t17 emit: canonical + C13/t15/t17/t18 -> lane116_t17_bridge.lean,
     --check byte-identical, t17 section/header assertions, no dup defs
  M  mutation gate: every swarm112 section 4 / section 6.3 refusal that
     is reachable via CLI inputs must EXIT != 0 and emit nothing
Exit 0 iff all pass.  Lean check itself is NOT run here (serialized,
main only / GHA heavy slot post-commit; see lane116_t17.md).
"""
import copy
import hashlib
import importlib.util
import json
import os
import subprocess
import sys
import tempfile

GEN = "drafts/lane116_t17_gen.py"
CANON = [
    "--c7", "drafts/stoll_q_c7_export.json",
    "--c13", "drafts/stoll_q_c13_export.json",
    "--t6", "drafts/stoll_q_t6_export.json",
    "--t6-selmer", "drafts/t6_selmer_fast_v3.json",
    "--t8", "drafts/stoll_q_t8_export.json",
    "--t8-selmer", "drafts/t8_selmer_fast_v3.json",
    "--t5", "drafts/stoll_q_t5_export.json",
    "--t5-selmer", "drafts/t5_selmer_fast_v3.json",
    "--c19", "drafts/stoll_q_c19_export.json",
    "--c19-selmer", "drafts/c19_selmer_export.json",
    "--t12", "drafts/stoll_q_t12_export.json",
    "--t12-selmer", "drafts/t12_selmer_fast_v3.json",
    "--t14", "drafts/stoll_q_t14_export.json",
    "--t14-selmer", "drafts/t14_selmer_fast_v3.json",
    "--t10", "drafts/stoll_q_t10_export.json",
    "--t10-selmer", "drafts/t10_selmer_fast_v3.json",
    "--t11", "drafts/stoll_q_t11_export.json",
    "--t11-selmer", "drafts/t11_selmer_fast_v3.json",
    "--t4-selmer", "drafts/t4_selmer_fast_v3.json",
]
ENL = {
    "c13": ["--c13-enlarged-selmer", "drafts/c13_selmer_export.json",
            "--c13-enlarged-orbit",
            "drafts/swarm105_orbit_cond2_verify.json"],
    "t15": ["--t15-enlarged-selmer", "drafts/t15_selmer_fast_v3.json",
            "--t15-enlarged-orbit",
            "drafts/swarm105_orbit_cond2_verify.json"],
    "t17": ["--t17-enlarged-selmer",
            "drafts/lane115_t17_selmer_v4.json",
            "--t17-enlarged-orbit",
            "drafts/lane115_t17_enlarged_verify.json"],
    "t18": ["--t18-enlarged-selmer", "drafts/t18_selmer_fast_v3.json",
            "--t18-enlarged-orbit",
            "drafts/swarm111_t18_orbit_cond2_verify.json"],
}
SHA107 = "de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389"
SHA111 = "afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e"
fails = []


def run(args):
    p = subprocess.run([sys.executable, GEN] + args,
                       capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def check(name, cond, detail=""):
    print(f"{'PASS' if cond else 'FAIL'} {name} {detail}")
    if not cond:
        fails.append(name)


def emit(keys, out):
    args = list(CANON)
    for k in keys:
        args += ENL[k]
    return run(args + ["--out", out])


with tempfile.TemporaryDirectory() as td:
    # R1/R2 regression byte-identity
    for name, keys, want in (("R1_c13t15", ["c13", "t15"], SHA107),
                             ("R2_c13t15t18", ["c13", "t15", "t18"],
                              SHA111)):
        out = os.path.join(td, name + ".lean")
        rc, log = emit(keys, out)
        got = sha(out) if rc == 0 and os.path.exists(out) else "none"
        check(name, rc == 0 and got == want, f"rc={rc} sha={got}")
        if rc != 0:
            print(log[-2000:])

    # R3 t17 emit (the apply-ready staging bridge)
    bridge = "drafts/lane116_t17_bridge.lean"
    rc, log = emit(["c13", "t15", "t17", "t18"], bridge)
    check("R3_t17_emit", rc == 0,
          [ln for ln in log.splitlines() if ln.startswith("RESULT")][0])
    rc2, log2 = run(CANON + ENL["c13"] + ENL["t15"] + ENL["t17"]
                    + ENL["t18"] + ["--check", "--out", bridge])
    check("R3_check_byte_identical", rc2 == 0 and "PASS" in log2,
          [ln for ln in log2.splitlines() if ln.startswith("RESULT")][0])
    text = open(bridge).read()
    for needle in (
            "def sigmaCols17", "def sigmaD0_17", "def zero35",
            "def gammaCoords17Enlarged", "def pi2Gamma17Enlarged",
            "def imSigma17", "theorem shape_t17_enlarged",
            "theorem span_gamma_t17_enlarged_eq_univ",
            "theorem cond1_t17_enlarged",
            "theorem cond2_t17_im_eq_pi2Gamma_enlarged",
            "t17-enlarged selmer_json_sha256 = "
            "05e636f3731c374ee61abbab2f3e48ea9b5ab925ed1763baea2960c"
            "5748a5829",
            "Basis D0,D3,D11 (orbit) + crack21_deg16 +",
            "crack30_deg8 (Mumford deg 16/8, u|v^2-f_17 exact)",
            "D31,D33,crack30_deg12_alt,crack30_deg12_nonraising are",
            "isoUsed 2->0 discharged GHA 51136831968",
            "kerDim = kerDimUpper = 5",
            "Nothing here closes t17"):
        check(f"R3_has[{needle[:44]}]", needle in text)
    check("R3_no_qSet17", "qSet17" not in text
          and "testLabels17" not in text)
    check("R3_no_native_decide_sorry",
          "native_decide" not in text.replace("never native_decide", "")
          .replace("no `native_decide`", "") and "sorry" not in text)
    names = [ln.split()[1] for ln in text.splitlines()
             if ln.startswith(("def ", "theorem "))]
    dups = sorted({n for n in names if names.count(n) > 1})
    check("R3_no_dup_defs", not dups, f"defs+theorems={len(names)} "
          f"dups={dups}")
    # t17 section enumerations: 32+32 length-35 Bool vectors
    sec = text.split("## Enlarged Gamma: t17")[1].split(
        "## Enlarged Gamma: t18")[0]
    vecs = [ln.strip() for ln in sec.splitlines()
            if ln.strip().startswith("[true")
            or ln.strip().startswith("[false")]
    check("R3_t17_vec_counts", len(vecs) == 5 + 1 + 5 + 32 + 32,
          f"vecs={len(vecs)} (5 sigma cols + sigmaD0 + 5 gamma "
          "+ 32 pi2 + 32 im)")

    # M mutation gate.  Base = genuine lane115 inputs; each mutation
    # must refuse (rc != 0) with the canonical curves present.
    selmer = json.load(open("drafts/lane115_t17_selmer_v4.json"))
    art = json.load(open("drafts/lane115_t17_enlarged_verify.json"))

    def mutated(name, sel=None, a=None, extra=()):
        # Genuine Selmer path unless mutated: re-dumping it would
        # break the sha256 pin and mask the artefact gate under test.
        sp = "drafts/lane115_t17_selmer_v4.json"
        if sel is not None:
            sp = os.path.join(td, name + "_selmer.json")
            with open(sp, "w") as fh:
                json.dump(sel, fh)
        ap = os.path.join(td, name + "_art.json")
        with open(ap, "w") as fh:
            json.dump(art if a is None else a, fh)
        out = os.path.join(td, name + ".lean")
        rc, log = run(CANON + ["--t17-enlarged-selmer", sp,
                               "--t17-enlarged-orbit", ap]
                      + list(extra) + ["--out", out])
        check(f"M_{name}", rc != 0 and not os.path.exists(out),
              f"rc={rc} " + (log.strip().splitlines()[-2][:110]
                              if len(log.strip().splitlines()) > 1
                              else ""))

    def A(mut):
        a = copy.deepcopy(art)
        mut(a, a["slices"]["17"])
        return a

    def S(mut):
        s = copy.deepcopy(selmer)
        mut(s)
        return s

    # iso gate: v3 export supplied as enlarged Selmer input
    out = os.path.join(td, "v3.lean")
    rc, log = run(CANON + ["--t17-enlarged-selmer",
                           "drafts/t17_selmer_fast_v3.json",
                           "--t17-enlarged-orbit",
                           "drafts/lane115_t17_enlarged_verify.json",
                           "--out", out])
    check("M_v3_iso_gate", rc != 0 and not os.path.exists(out),
          f"rc={rc}")
    mutated("q_flag", extra=["--t17-enlarged-q", "x.json"])
    mutated("qSet_field", a=A(lambda a, sl: sl.update(qSet=[])))
    mutated("q_computed_1",
            a=A(lambda a, sl: sl["labels"].update(q_computed=1)))
    mutated("label_isoUsed_2",
            a=A(lambda a, sl: sl["labels"].update(isoUsed=2)))
    mutated("label_GRH_0",
            a=A(lambda a, sl: sl["labels"].update(GRH=0)))
    mutated("label_tag",
            a=A(lambda a, sl: sl["labels"].update(tag="q_computed")))
    mutated("schema_flip", a=A(lambda a, sl: a.update(schema="x/v9")))
    mutated("imports_1",
            a=A(lambda a, sl: a.update(
                imports_orbit_coords_or_cond2=1)))
    mutated("mutations_0", a=A(lambda a, sl: a.update(
        mutations_rejected=0)))
    mutated("basis_swap_deg8_alt", a=A(lambda a, sl: sl.update(
        basis=["D0", "D3", "D11", "crack21_deg16",
               "crack30_deg12_alt"])))
    mutated("basis_promote_D31", a=A(lambda a, sl: sl.update(
        basis=["D31", "D3", "D11", "crack21_deg16",
               "crack30_deg8"])))
    mutated("coord_x4_flip", a=A(lambda a, sl: (
        sl["basis_coords"]["crack30_deg8"].__setitem__(3, 0),
        sl["coords"]["crack30_deg8"].__setitem__(3, 0))))
    mutated("coord_D3_flip", a=A(lambda a, sl:
            sl["coords"]["D3"].__setitem__(0, 0)))
    mutated("nonbasis_coord_flip", a=A(lambda a, sl:
            sl["coords"]["D33"].__setitem__(0, 0)))
    mutated("orbit_family_flip", a=A(lambda a, sl:
            sl["orbit"]["31"].update(families=["A"])))
    mutated("invented_C_divisor", a=A(lambda a, sl:
            sl["orbit"].update({"34": sl["orbit"]["33"]})))
    mutated("mumford_in_orbit", a=A(lambda a, sl:
            sl["orbit"].update({"crack30_deg8": {}})))
    mutated("u_drift", a=A(lambda a, sl:
            sl["mumford"]["crack30_deg8"]["u"].__setitem__(0, 2)))
    mutated("v_sign_flip", a=A(lambda a, sl: sl["mumford"]
            ["crack21_deg16"].update(
                v=[-c for c in
                   sl["mumford"]["crack21_deg16"]["v"]])))
    mutated("q_drift", a=A(lambda a, sl:
            sl["mumford"]["crack30_deg12_alt"]["q"].__setitem__(0, 99)))
    mutated("pairing_flip", a=A(lambda a, sl:
            sl["mumford"]["crack30_deg8"]["pairing"].__setitem__(
                0, 1 - sl["mumford"]["crack30_deg8"]["pairing"][0])))
    mutated("pi2_drop", a=A(lambda a, sl: sl.update(
        pi2_enlarged=sl["pi2_enlarged"][:-1])))
    mutated("pi2_dup", a=A(lambda a, sl: sl.update(
        pi2_enlarged=sl["pi2_enlarged"][:-1]
        + [sl["pi2_enlarged"][0]])))
    mutated("pi2_old_D0", a=A(lambda a, sl: sl.update(
        pi2_enlarged=sl["pi2_enlarged"][:2])))
    mutated("pi2_span4", a=A(lambda a, sl: sl.update(
        pi2_enlarged=sl["pi2_enlarged"][:16])))
    mutated("im_sigma_flip", a=A(lambda a, sl:
            sl["im_sigma"][0].__setitem__(
                0, 1 - sl["im_sigma"][0][0])))
    mutated("verdict_flip", a=A(lambda a, sl: sl.update(
        cond2_vacuous_enlarged=0)))
    mutated("export_sha_flip", a=A(lambda a, sl: sl.update(
        export_sha256="0" * 64)))
    mutated("kerDim_6", a=A(lambda a, sl: sl.update(kerDim=6)))
    # Selmer-side drift (sha pin refuses before anything else)
    mutated("selmer_sha_drift", sel=S(lambda s: s.update(t=18)))

    # Unknown slices t16/C19 still refused (direct registry gate)
    spec = importlib.util.spec_from_file_location("gen116", GEN)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    for key in ("t16", "c19"):
        try:
            mod.validate_enlarged(key, "x", "y", [])
            check(f"M_slice_{key}_refused", False, "accepted!")
        except mod.Refuse as exc:
            check(f"M_slice_{key}_refused", True, str(exc)[:80])
    check("M_registry_order",
          mod.ENLARGED_ORDER == ["c13", "t15", "t17", "t18"]
          and mod.ENLARGED["t17"]["expected_iso_used"] == 0
          and mod.ENLARGED["t17"]["expected_ker_dim_upper"] == 5)

print(f"RESULT lane116_t17_verify fails={len(fails)} "
      f"bridge_sha256={sha('drafts/lane116_t17_bridge.lean')} "
      f"EXIT:{1 if fails else 0}")
sys.exit(1 if fails else 0)
