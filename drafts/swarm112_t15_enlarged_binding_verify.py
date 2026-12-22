#!/usr/bin/env python3
"""swarm112 t15 enlarged span 5/5: Lean-literal binding addendum.

Spec: drafts/swarm112_t15_verifier_audit.md section 3. Binding only:
the mathematics (coords recomputed from the pinned Selmer export,
span 5/5, pi2 = im(sigma)) was independently verified by
drafts/swarm105_orbit_cond2_verify.py (26 mutations at t15); this
script does NOT re-derive coords and does not import the producer.
It hash-pins that verifier, its artefact, the Selmer export, the
producer, and the Lean bridge file, then binds the verified slice-15
values to the Lean literals gammaCoords15Enlarged / sigmaCols15 /
sigmaD0_15 / pi2Gamma15Enlarged / imSigma15 parsed statically
(no Lean run), with F2 arithmetic tying gamma/sigma to the pi2/im
enumerations. Ceilings: GRH=1, Stage-1 not true-annihilator,
q_computed=0, delta_paid=0, closes=0. Quotable only jointly with
swarm105 EXIT:0 and the Lean EXIT:0 + axioms gate.
"""
import ast
import copy
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

PINS = {
    "math_verifier": ("swarm105_orbit_cond2_verify.py",
                      "5b123233684fe89ceaab8b9a32dd9aba2891914d73dbbe167031c8456981f291"),
    "math_artefact": ("swarm105_orbit_cond2_verify.json",
                      "fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9"),
    "selmer_export": ("t15_selmer_fast_v3.json",
                      "ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3"),
    "producer": ("orbit_cond2.py",
                 "1775a3f2d07813fd60d635c29e773a7d4d6382dd3dbe2d75c4f2f120a348d90f"),
    "lean_bridge": ("swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean",
                    "afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e"),
}
ENUM_SHA = "3e60fa456e8ac6581a454e28b79e8bf86c9a0cebca5c308e043b72b29d2004b1"
BASIS = ["D0", "D3", "D6", "D9", "D15"]
BASIS_COORDS = [[0, 1, 1, 1, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 0],
                [0, 0, 0, 1, 1], [0, 0, 1, 0, 0]]
SLICE_LABELS = {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
                "omittedModelBadPrimes": [], "q_computed": 0,
                "tag": "im_eq_pi2Gamma_enlarged"}
LEAN_DEFS = ["gammaCoords15Enlarged", "sigmaCols15", "sigmaD0_15",
             "pi2Gamma15Enlarged", "imSigma15"]


class Refusal(Exception):
    pass


def refuse(label):
    raise Refusal(label)


def enumeration_hash(rows):
    # swarm105 canonicalisation: sha256 of newline-joined sorted
    # 0/1 strings, no trailing newline.
    txt = "\n".join(sorted("".join(str(b) for b in r) for r in rows))
    return hashlib.sha256(txt.encode()).hexdigest()


def parse_lean_literal(text, name):
    if len(re.findall(r"\bdef\s+" + re.escape(name) + r"\b", text)) != 1:
        refuse("lean_def_count:" + name)
    m = re.search(r"\bdef\s+" + re.escape(name) + r"\b.*?:=", text, re.S)
    if not m:
        refuse("lean_def_parse:" + name)
    start = text.find("[", m.end())
    if start < 0:
        refuse("lean_literal_missing:" + name)
    depth, i = 0, start
    while i < len(text):
        if text[i] == "[":
            depth += 1
        elif text[i] == "]":
            depth -= 1
            if depth == 0:
                break
        i += 1
    if depth != 0:
        refuse("lean_literal_unbalanced:" + name)
    toks = re.findall(r"\[|\]|true|false", text[start:i + 1])
    pos = [0]

    def parse():
        tok = toks[pos[0]]
        pos[0] += 1
        if tok == "[":
            out = []
            while toks[pos[0]] != "]":
                out.append(parse())
            pos[0] += 1
            return out
        if tok in ("true", "false"):
            return 1 if tok == "true" else 0
        refuse("lean_literal_token:" + name)

    val = parse()
    if pos[0] != len(toks):
        refuse("lean_literal_trailing:" + name)
    return val


def has_forbidden_key(obj):
    if isinstance(obj, dict):
        return any(k in ("qSet", "Y") or has_forbidden_key(v)
                   for k, v in obj.items())
    if isinstance(obj, list):
        return any(has_forbidden_key(v) for v in obj)
    return False


def bits_ok(rows, nrows, ncols):
    return (isinstance(rows, list) and len(rows) == nrows and
            all(isinstance(r, list) and len(r) == ncols and
                all(b in (0, 1) for b in r) for r in rows))


def combos(vecs):
    out = set()
    for mask in range(1 << len(vecs)):
        v = [0] * len(vecs[0])
        for j in range(len(vecs)):
            if mask >> j & 1:
                v = [x ^ y for x, y in zip(v, vecs[j])]
        out.add(tuple(v))
    return out


def check(state):
    """Accept exactly the pinned truth; raise Refusal otherwise.
    Same checker is run on every mutation."""
    for key, (_fname, pin) in PINS.items():
        if state["input_hashes"].get(key) != pin:
            refuse("input_hash:" + key)
    art, sel, lean = state["artefact"], state["selmer"], state["lean"]
    if has_forbidden_key(art):
        refuse("forbidden_qSet_or_Y_key")
    if art.get("schema") != "swarm105_orbit_cond2_verify/v1":
        refuse("artefact_schema")
    if art.get("imports_orbit_coords_or_cond2") != 0:
        refuse("artefact_imports_producer")
    top = art.get("labels", {})
    if not (top.get("GRH") == 1 and top.get("stage1_not_true_ann") == 1
            and top.get("closes") == 0 and top.get("delta_paid") == 0):
        refuse("artefact_top_labels")
    s = art.get("slices", {}).get("15")
    if not isinstance(s, dict):
        refuse("slice15_missing")
    if s.get("labels") != SLICE_LABELS:
        refuse("slice15_labels")
    if not (s.get("t") == 15 and s.get("branch") == "A"
            and s.get("kerDim") == 5 and s.get("local_dim") == 31
            and s.get("sigma_shape") == [31, 5]
            and s.get("span_enlarged") == 5
            and s.get("cond1_enlarged") == 1
            and s.get("cond2_vacuous_enlarged") == 1
            and s.get("pi2_eq_im_sigma") == 1
            and s.get("extra_old_Gamma_D0") == 30
            and s.get("export_sha256") == PINS["selmer_export"][1]):
        refuse("slice15_scalars")
    if s.get("basis") != BASIS:
        refuse("slice15_basis_order")
    if [s.get("basis_coords", {}).get(b) for b in BASIS] != BASIS_COORDS:
        refuse("slice15_basis_coords")
    if s.get("d0_coords") != BASIS_COORDS[0]:
        refuse("slice15_d0_coords")
    pi2, im = s.get("pi2_enlarged"), s.get("im_sigma")
    if not bits_ok(pi2, 32, 31) or not bits_ok(im, 32, 31):
        refuse("slice15_enumeration_shape")
    if len({tuple(r) for r in pi2}) != 32 or len({tuple(r) for r in im}) != 32:
        refuse("slice15_enumeration_distinct")
    # Reproduce swarm105's hash on the artefact enumeration first,
    # then bind Lean literals to it (t18 spec section 3 pattern).
    if enumeration_hash(pi2) != ENUM_SHA or s.get("pi2_sha256") != ENUM_SHA:
        refuse("pi2_hash")
    if enumeration_hash(im) != ENUM_SHA or s.get("im_sigma_sha256") != ENUM_SHA:
        refuse("im_sigma_hash")
    if {tuple(r) for r in pi2} != {tuple(r) for r in im}:
        refuse("pi2_ne_im_sigma")
    sigma_d0 = s.get("sigmaD0")
    if not (isinstance(sigma_d0, list) and len(sigma_d0) == 31
            and all(b in (0, 1) for b in sigma_d0) and any(sigma_d0)):
        refuse("sigmaD0_shape")
    # Negative control: old Gamma = <D0> gives |pi2| = 2, so the
    # enlarged enumeration has 32 - 2 = 30 extra vectors.
    pi2_d0 = combos([sigma_d0])
    if len(pi2_d0) != 2 or 32 - len(pi2_d0) != s["extra_old_Gamma_D0"]:
        refuse("negative_control_pi2_D0")
    # Selmer export binding.
    ss = sel.get("stollSigma", {})
    sigma_mat = ss.get("sigmaMatrix")
    if not (sel.get("t") == 15 and sel.get("kerDim") == 5
            and sel.get("omittedModelBadPrimes") == []
            and sel.get("isoUsed") == 0
            and sel.get("provenance", {}).get("certifyResult") == 0
            and sel.get("d0Coords") == BASIS_COORDS[0]):
        refuse("selmer_scalars")
    if not bits_ok(sigma_mat, 31, 5):
        refuse("selmer_sigmaMatrix_shape")
    if ss.get("sigmaD0") != sigma_d0:
        refuse("selmer_sigmaD0")
    # F2 arithmetic: sigma applied to the gamma basis coords spans
    # pi2; sigma columns span im(sigma). (Binding arithmetic only;
    # coords themselves are swarm105's recomputation, not redone.)
    mapped = [[sum(sigma_mat[i][j] * c[j] for j in range(5)) % 2
               for i in range(31)] for c in BASIS_COORDS]
    if mapped[0] != sigma_d0:
        refuse("sigma_of_D0_coord_ne_sigmaD0")
    if combos(mapped) != {tuple(r) for r in pi2}:
        refuse("gamma_sigma_span_ne_pi2")
    cols = [[sigma_mat[i][j] for i in range(31)] for j in range(5)]
    if combos(cols) != {tuple(r) for r in im}:
        refuse("sigma_cols_span_ne_im")
    # Lean-literal binding.
    if lean.get("gammaCoords15Enlarged") != BASIS_COORDS:
        refuse("lean_gammaCoords15Enlarged")
    if lean.get("sigmaCols15") != cols:
        refuse("lean_sigmaCols15_ne_transpose_sigmaMatrix")
    if lean.get("sigmaD0_15") != sigma_d0:
        refuse("lean_sigmaD0_15")
    for name, rows in (("pi2Gamma15Enlarged", pi2), ("imSigma15", im)):
        lit = lean.get(name)
        if not bits_ok(lit, 32, 31):
            refuse("lean_" + name + "_shape")
        if {tuple(r) for r in lit} != {tuple(r) for r in rows}:
            refuse("lean_" + name + "_set")
        if enumeration_hash(lit) != ENUM_SHA:
            refuse("lean_" + name + "_hash")
    return True


def mutations(state):
    muts = []

    def add(label, fn):
        muts.append((label, fn))

    for i in range(5):
        add("lean_gamma_row%d_bitflip" % i,
            lambda st, i=i: st["lean"]["gammaCoords15Enlarged"][i].__setitem__(
                0, st["lean"]["gammaCoords15Enlarged"][i][0] ^ 1))
    add("lean_sigmaCols_bitflip",
        lambda st: st["lean"]["sigmaCols15"][0].__setitem__(
            0, st["lean"]["sigmaCols15"][0][0] ^ 1))
    add("lean_sigmaD0_bitflip",
        lambda st: st["lean"]["sigmaD0_15"].__setitem__(
            0, st["lean"]["sigmaD0_15"][0] ^ 1))
    add("lean_pi2_row_drop", lambda st: st["lean"]["pi2Gamma15Enlarged"].pop())
    add("lean_pi2_row_duplicate",
        lambda st: st["lean"]["pi2Gamma15Enlarged"].__setitem__(
            1, list(st["lean"]["pi2Gamma15Enlarged"][0])))
    add("lean_pi2_bitflip",
        lambda st: st["lean"]["pi2Gamma15Enlarged"][1].__setitem__(
            0, st["lean"]["pi2Gamma15Enlarged"][1][0] ^ 1))
    add("lean_im_row_drop", lambda st: st["lean"]["imSigma15"].pop())
    add("lean_im_row_duplicate",
        lambda st: st["lean"]["imSigma15"].__setitem__(
            1, list(st["lean"]["imSigma15"][0])))
    add("lean_im_bitflip",
        lambda st: st["lean"]["imSigma15"][1].__setitem__(
            0, st["lean"]["imSigma15"][1][0] ^ 1))
    add("basis_reorder",
        lambda st: st["artefact"]["slices"]["15"].__setitem__(
            "basis", ["D0", "D6", "D3", "D9", "D15"]))
    add("lean_gamma_reorder",
        lambda st: st["lean"]["gammaCoords15Enlarged"].__setitem__(
            slice(1, 3), [st["lean"]["gammaCoords15Enlarged"][2],
                          st["lean"]["gammaCoords15Enlarged"][1]]))
    for key, val in (("GRH", 0), ("tag", "q_computed"), ("q_computed", 1),
                     ("certifyResult", 1), ("isoUsed", 1),
                     ("omittedModelBadPrimes", [269])):
        add("label_flip_" + key,
            lambda st, k=key, v=val:
            st["artefact"]["slices"]["15"]["labels"].__setitem__(k, v))
    for key in PINS:
        add("input_hash_flip_" + key,
            lambda st, k=key: st["input_hashes"].__setitem__(k, "0" * 64))
    add("artefact_pi2_bitflip",
        lambda st: st["artefact"]["slices"]["15"]["pi2_enlarged"][1].__setitem__(
            0, st["artefact"]["slices"]["15"]["pi2_enlarged"][1][0] ^ 1))
    add("span_5_to_4",
        lambda st: st["artefact"]["slices"]["15"].__setitem__("span_enlarged", 4))
    add("extra_old_30_to_29",
        lambda st: st["artefact"]["slices"]["15"].__setitem__(
            "extra_old_Gamma_D0", 29))
    add("qSet_key_injected",
        lambda st: st["artefact"]["slices"]["15"].__setitem__("qSet", []))
    add("Y_key_injected",
        lambda st: st["artefact"]["slices"]["15"].__setitem__("Y", []))
    add("selmer_sigmaMatrix_bitflip",
        lambda st: st["selmer"]["stollSigma"]["sigmaMatrix"][0].__setitem__(
            0, st["selmer"]["stollSigma"]["sigmaMatrix"][0][0] ^ 1))
    add("top_label_GRH_flip",
        lambda st: st["artefact"]["labels"].__setitem__("GRH", 0))
    results = []
    for idx, (label, fn) in enumerate(muts):
        st = copy.deepcopy(state)
        fn(st)
        try:
            check(st)
            rejected = 0
        except Refusal:
            rejected = 1
        results.append({"id": idx, "label": label, "rejected": rejected})
    return results


def main():
    out_path = os.path.join(HERE, "swarm112_t15_enlarged_binding_verify.json")
    try:
        # Independence guard: this binding script imports no producer.
        tree = ast.parse(open(os.path.abspath(__file__)).read())
        imported = set()
        for node in ast.walk(tree):
            if isinstance(node, ast.Import):
                imported.update(a.name.split(".")[0] for a in node.names)
            elif isinstance(node, ast.ImportFrom) and node.module:
                imported.add(node.module.split(".")[0])
        if imported & {"orbit_cond2", "orbit_coords"}:
            refuse("imports_producer")
        if "orbit_cond2" in sys.modules or "orbit_coords" in sys.modules:
            refuse("producer_in_sys_modules")
        input_hashes, raw = {}, {}
        for key, (fname, pin) in PINS.items():
            data = open(os.path.join(HERE, fname), "rb").read()
            raw[key] = data
            input_hashes[key] = hashlib.sha256(data).hexdigest()
            if input_hashes[key] != pin:
                refuse("input_hash:" + key)
        lean_text = raw["lean_bridge"].decode()
        state = {
            "input_hashes": input_hashes,
            "artefact": json.loads(raw["math_artefact"]),
            "selmer": json.loads(raw["selmer_export"]),
            "lean": {name: parse_lean_literal(lean_text, name)
                     for name in LEAN_DEFS},
        }
        check(state)
        muts = mutations(state)
        rejected = sum(m["rejected"] for m in muts)
        if rejected != len(muts) or len(muts) < 20:
            refuse("mutations_not_all_rejected:%d/%d" % (rejected, len(muts)))
        artefact = {
            "schema": "swarm112_t15_enlarged_binding_verify/v1",
            "verifier": "drafts/swarm112_t15_enlarged_binding_verify.py",
            "inputs": {k: {"path": "drafts/" + PINS[k][0],
                           "sha256": input_hashes[k]} for k in PINS},
            "labels": {"GRH": 1, "stage1_not_true_ann": 1, "q_computed": 0,
                       "delta_paid": 0, "closes": 0,
                       "tag": "im_eq_pi2Gamma_enlarged"},
            "independence": {
                "math_verifier": "drafts/swarm105_orbit_cond2_verify.py",
                "imports_producer": 0,
                "binding_only": 1,
            },
            "slices": {"15": {
                "basis": BASIS,
                "kerDim": 5,
                "span_enlarged": 5,
                "pi2_rows": 32,
                "im_rows": 32,
                "pi2_sha256": ENUM_SHA,
                "im_sigma_sha256": ENUM_SHA,
                "pi2_eq_im": 1,
                "pi2_D0_negative_control": 2,
                "extra_old_Gamma_D0": 30,
                "lean_binding": {"gamma_rows": 5, "sigma_cols": 5,
                                 "pi2_rows": 32, "im_rows": 32,
                                 "all_equal": 1},
            }},
            "mutations": muts,
            "mutations_rejected": rejected,
            "verdict": {"independent_verifier_owed": 0,
                        "quotable_tag": "im_eq_pi2Gamma_enlarged",
                        "GRH": 1, "stage1_not_true_ann": 1,
                        "closes": 0, "delta_paid": 0},
        }
        tmp = out_path + ".tmp"
        with open(tmp, "w") as fh:
            json.dump(artefact, fh, indent=1, sort_keys=True)
            fh.write("\n")
        os.replace(tmp, out_path)
    except Refusal as exc:
        if os.path.exists(out_path):
            os.remove(out_path)
        print("REFUSE swarm112_t15_enlarged_binding_verify label=%s" % exc)
        print("RESULT swarm112_t15_enlarged_binding_verify refused=1 "
              "GRH=1 stage1=1 q_computed=0 delta_paid=0 closes=0 EXIT:1")
        return 1
    print("swarm112 t15 enlarged binding verifier "
          "(spec drafts/swarm112_t15_verifier_audit.md section 3)")
    print("independence: binding_only=1 imports_producer=0 "
          "math_verifier=drafts/swarm105_orbit_cond2_verify.py")
    print("pins: " + " ".join("%s=%s" % (k, input_hashes[k][:12])
                               for k in PINS))
    print("canonicalisation: sha256(newline-joined sorted 0/1 strings); "
          "reproduces swarm105 pi2/im_sigma hash " + ENUM_SHA)
    print("slice15: basis=D0,D3,D6,D9,D15 span=5/5 pi2=32 im_sigma=32 "
          "pi2_eq_im=1 negative_control pi2_D0=2 extra_old=30")
    print("lean_binding=1 gamma_rows=5 sigma_cols=5 pi2_rows=32 im_rows=32 "
          "lean=drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean")
    print("wrote drafts/swarm112_t15_enlarged_binding_verify.json "
          "mutations_rejected=%d" % rejected)
    print("Friction footer: t15's math was already independently "
          "verified by swarm105; the owed piece was only the "
          "Lean-literal binding + preserved log + verdict block, so "
          "this addendum binds rather than re-deriving coords "
          "(a copy would be common-mode). Ceilings GRH=1 Stage-1 "
          "q_computed=0 delta_paid=0 closes=0; quotable only jointly "
          "with swarm105 EXIT:0 and Lean EXIT:0 + axioms gate.")
    print("RESULT swarm112_t15_enlarged_binding_verify span=5/5 "
          "basis=D0,D3,D6,D9,D15 pi2=32 im_sigma=32 pi2_eq_im=1 "
          "lean_binding=1 mutations=%d/%d GRH=1 stage1=1 q_computed=0 "
          "delta_paid=0 closes=0 EXIT:0" % (rejected, len(muts)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
