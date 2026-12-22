#!/usr/bin/env python3
"""lane116 t18 splits. Scope: drafts/lane116_t18* only. No git, no Lean.

Emits, from hash-pinned verbatim sources:
- B1-B7: swarm122 chunks + `set_option maxRecDepth 10000` prepend
  (B0 with this prepend PASSED EXIT:0 8s, lane115 run 51140591008).
- C0-C7 shape-only + nodup_pi-only: swarm121 shape chunks split,
  nodup_im dropped (redundant via B eq_chunk k: im18_k = pi18_k).
  C0 supersedes lane115 c0 splits (same content modulo header).
- A1 inverse-witness route (primary): explicit inverse columns
  gammaInvCols18 (computed + verified here over F2, all 2048 c),
  split into inv_eq / inv_len / mem-lemma / self-contained assembly
  files, replacing the >191s membership-search decide.
- A1 direct chunks 0-7 (fallback): original span statement restricted
  by c.take 3, 256 c per chunk, decide +kernel each. Assembly from
  chunks still owed if this route is used; inverse route assembles.

Python-side verification (not Lean): source sha256 pins, row counts,
pi=im per chunk, nodup pi, shape 37, inverse identity on all 2048,
chunk partition 8x256, bracket balance, no sorry/import/nodup_im.
"""
import hashlib, itertools, json, pathlib, re

D = pathlib.Path("drafts")
HEAD = "set_option maxRecDepth 10000\n\n"
SRC_SHA = {
    "swarm122_t18_chunk1.lean": "12d74c303aeb8b2b9a5bdcaca3be21ebeb5ee4c2a58bf7545f55440f89002283",
    "swarm122_t18_chunk2.lean": "a0471417c6c7f61246421190688eff442657c33b86d33988dc4a14f3c48c21f8",
    "swarm122_t18_chunk3.lean": "ca5838a08fcd88b2c0bd7367655c4c15d6d5f94c872b65d6da0a46ffcb3ce59b",
    "swarm122_t18_chunk4.lean": "73f6b0f462dc08aea12d0d92a565ca5af062bc58116c03c498c75bb694e849ea",
    "swarm122_t18_chunk5.lean": "a92069bc7713fa5e0e5aa476070447f1e1d8c6795cf038502201152e60e48fd4",
    "swarm122_t18_chunk6.lean": "f8c6d649ff333a3c6e9f3a98bfb9cfe26e563c2958f2b34c81ed049783470381",
    "swarm122_t18_chunk7.lean": "9d1cfff0de75670247e91c7094f2c835e4a9ca03cc8f0178f4f6422aab88ddfd",
    "swarm121_t18_shape_chunk0.lean": "afced44ca38231597b711b050aa6851ee52589b30173ca0fdc2e06acb8ab2e91",
    "swarm121_t18_shape_chunk1.lean": "c26c40c982389a04ef05bfe916b09fbe1ae9154bfabfa070ed8c2819638ba4d2",
    "swarm121_t18_shape_chunk2.lean": "3c7a178adf2a2f91c4759be76bd442a0cc6d1a2f804dd93f9b603cc90db92a05",
    "swarm121_t18_shape_chunk3.lean": "7ff164dcd1d1b4ea801d6f979db0da081771d54554ab10a53e4ea7450ffab9d7",
    "swarm121_t18_shape_chunk4.lean": "65aa7d8ed2dec4f8dff96b8fb0963fed202cb16c3506017c9213e14c7075560b",
    "swarm121_t18_shape_chunk5.lean": "4f7ceccb2e91a034856f54e560533cd02414341467b3a341aa7b9efc40b8ba3a",
    "swarm121_t18_shape_chunk6.lean": "a2a9c987638e0c7829ddeec8285f0e7e269c3a284e5f472868c106faeca5fe34",
    "swarm121_t18_shape_chunk7.lean": "ad578480b95dc45f6cd79cb556cfa46192e8e71b91c4877e4118847954961a5e",
    "swarm121_t18_core_span.lean": "5ddb87a8d6efe14a404eac3053772cbfd6d88d73051a00286cf2074b4f88495b",
}
ROW = re.compile(r"\[((?:true|false)(?:, (?:true|false))+)\]")
manifest = []

def load(name):
    t = (D / name).read_text()
    assert hashlib.sha256(t.encode()).hexdigest() == SRC_SHA[name], name
    assert "maxRecDepth" not in t, name
    return t

def rows(seg):
    return [tuple(x == "true" for x in m.split(", ")) for m in ROW.findall(seg)]

def emit(name, text, kind, thms):
    assert "sorry" not in text and "\nimport " not in text, name
    assert "theorem nodup_im" not in text, name
    for a, b in [("[", "]"), ("(", ")"), ("{", "}")]:
        assert text.count(a) == text.count(b), (name, a)
    (D / name).write_text(text)
    manifest.append({"file": f"drafts/{name}", "kind": kind,
                     "bytes": len(text.encode()),
                     "sha256": hashlib.sha256(text.encode()).hexdigest(),
                     "theorems": thms})
    print(name, len(text.encode()), manifest[-1]["sha256"][:12], thms)

# ---- B1-B7 + C0-C7 -------------------------------------------------------
for k in range(8):
    csrc = load(f"swarm121_t18_shape_chunk{k}.lean")
    pi_s, im_s = csrc.index(f"def pi18_{k}"), csrc.index(f"def im18_{k}")
    sh_s = csrc.index(f"theorem shape_chunk{k}_lengths")
    nd_s = csrc.index(f"theorem nodup_pi_chunk{k}")
    ni_s = csrc.index(f"theorem nodup_im_chunk{k}")
    pi_def, im_def = csrc[pi_s:im_s], csrc[im_s:sh_s]
    pi_rows, im_rows = rows(pi_def), rows(im_def)
    assert len(pi_rows) == len(im_rows) == 256, k
    assert all(len(r) == 37 for r in pi_rows + im_rows), k
    assert pi_rows == im_rows, f"chunk{k} pi != im (B eq would fail)"
    assert len(set(pi_rows)) == 256, f"chunk{k} pi not nodup"
    print(f"chunk{k}: pi=im, nodup, sorted={pi_rows == sorted(pi_rows)}")
    if k >= 1:
        bsrc = load(f"swarm122_t18_chunk{k}.lean")
        assert rows(bsrc[bsrc.index(f"def pi18_{k}"):bsrc.index(f"def im18_{k}")]) == pi_rows
        emit(f"lane116_t18_b{k}.lean",
             f"/- lane116 t18 B{k}: verbatim drafts/swarm122_t18_chunk{k}.lean\n"
             f"   + maxRecDepth prepend (B0 PASS lane115). Do not hand-edit. -/\n"
             + HEAD + bsrc, f"B{k}", [f"eq_chunk{k}"])
    emit(f"lane116_t18_c{k}_shape.lean",
         f"/- lane116 t18 C{k}-shape: verbatim defs+shape theorem from\n"
         f"   drafts/swarm121_t18_shape_chunk{k}.lean; nodup split out. -/\n"
         + HEAD + pi_def + im_def + csrc[sh_s:nd_s],
         f"C{k}shape", [f"shape_chunk{k}_lengths"])
    emit(f"lane116_t18_c{k}_nodup_pi.lean",
         f"/- lane116 t18 C{k}-nodup-pi: verbatim pi18_{k} def + nodup_pi_chunk{k}\n"
         f"   from drafts/swarm121_t18_shape_chunk{k}.lean; im dropped\n"
         f"   (nodup_im follows from B{k} eq_chunk{k} by rewriting). -/\n"
         + HEAD + pi_def + csrc[nd_s:ni_s],
         f"C{k}nodup", [f"nodup_pi_chunk{k}"])

# ---- A1 ------------------------------------------------------------------
asrc = load("swarm121_t18_core_span.lean")
prelude = asrc[asrc.index("namespace GoormaghtighH2StollCond2"):asrc.index("def zero15")]
allcoeffs = asrc[asrc.index("def allCoeffs"):asrc.index("def zero15")]
gamma_seg = asrc[asrc.index("/-- Basis coords"):asrc.index("theorem span_gamma")]
gamma = rows(gamma_seg)                      # 11 cols, each len 11
assert len(gamma) == 11 and all(len(r) == 11 for r in gamma)
# M[i][j] = gamma[j][i]; combo gamma d = M d. Invert M over F2.
M = [[int(gamma[j][i]) for j in range(11)] for i in range(11)]
aug = [row[:] + [int(i == j) for j in range(11)] for i, row in enumerate(M)]
r = 0
for c in range(11):
    p = next(i for i in range(r, 11) if aug[i][c])
    aug[r], aug[p] = aug[p], aug[r]
    for i in range(11):
        if i != r and aug[i][c]:
            aug[i] = [a ^ b for a, b in zip(aug[i], aug[r])]
    r += 1
Minv = [row[11:] for row in aug]
inv_cols = [tuple(bool(Minv[i][k]) for i in range(11)) for k in range(11)]

def combo(cols, d):
    out = [False] * len(cols[0])
    for col, bit in zip(cols, d):
        if bit:
            out = [a ^ b for a, b in zip(out, col)]
    return tuple(out)

allc = list(itertools.product([False, True], repeat=11))
assert all(combo(gamma, combo(inv_cols, c)) == c for c in allc)
assert all(len(combo(inv_cols, c)) == 11 for c in allc)
assert {combo(gamma, d) for d in allc} == set(allc)   # span stmt true
print("A1 inverse verified on all 2048 c; gamma map is bijection")

def lit(cols):
    return "[\n" + ",\n".join(
        "    [" + ", ".join(str(b).lower() for b in col) + "]"
        for col in cols) + "\n  ]\n"

inv_def = ("/-- Inverse columns for gammaCoords18Enlarged over F2,\n"
           "    computed/verified by drafts/lane116_t18_gen.py:\n"
           "    combo gammaCoords18Enlarged (combo gammaInvCols18 c) = c\n"
           "    for all 2048 c of length 11. -/\n"
           "def gammaInvCols18 : List (List Bool) :=\n  " + lit(inv_cols) + "\n")
base = ("/- lane116 t18 A1 split: prelude+gamma verbatim from\n"
        "   drafts/swarm121_t18_core_span.lean (zero*/sigma* dropped,\n"
        "   unused by span); inverse-witness route, see lane116_t18.md. -/\n"
        + HEAD + prelude + gamma_seg + inv_def)
end = "\nend GoormaghtighH2StollCond2\n"
inv_eq = ("theorem gamma_inv_eq :\n"
          "    ∀ c ∈ allCoeffs 11,\n"
          "      combo gammaCoords18Enlarged (combo gammaInvCols18 c) = c := by\n"
          "  decide +kernel\n")
inv_len = ("theorem gamma_inv_length :\n"
           "    ∀ c ∈ allCoeffs 11, (combo gammaInvCols18 c).length = 11 := by\n"
           "  decide +kernel\n")
mem_lemma = (
    "theorem mem_allCoeffs_of_length :\n"
    "    ∀ (n : Nat) (d : List Bool), d.length = n → d ∈ allCoeffs n\n"
    "  | 0, [], _ => by simp [allCoeffs]\n"
    "  | 0, _ :: _, h => by simp at h\n"
    "  | _ + 1, [], h => by simp at h\n"
    "  | n + 1, b :: d, h => by\n"
    "      have hd : d ∈ allCoeffs n :=\n"
    "        mem_allCoeffs_of_length n d (by simpa using h)\n"
    "      have hmem : b :: d ∈ (allCoeffs n).flatMap\n"
    "          (fun c => [false :: c, true :: c]) :=\n"
    "        List.mem_flatMap.mpr ⟨d, hd, by cases b <;> simp⟩\n"
    "      simpa [allCoeffs] using hmem\n")
emit("lane116_t18_a1_inv_eq.lean", base + inv_eq + end, "A1inv_eq", ["gamma_inv_eq"])
emit("lane116_t18_a1_inv_len.lean", base + inv_len + end, "A1inv_len", ["gamma_inv_length"])
emit("lane116_t18_a1_mem_lemma.lean",
     "/- lane116 t18 A1 mem lemma: allCoeffs verbatim from\n"
     "   drafts/swarm121_t18_core_span.lean; no data. -/\n"
     + HEAD + "namespace GoormaghtighH2StollCond2\n\n" + allcoeffs + "\n"
     + mem_lemma + end, "A1mem", ["mem_allCoeffs_of_length"])
emit("lane116_t18_a1_assembly.lean",
     base + inv_eq + "\n" + inv_len + "\n" + mem_lemma + "\n"
     + "theorem span_gamma_t18_enlarged_eq_univ :\n"
       "    ∀ c ∈ allCoeffs 11,\n"
       "      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by\n"
       "  intro c hc\n"
       "  exact List.mem_map.mpr ⟨combo gammaInvCols18 c,\n"
       "    mem_allCoeffs_of_length 11 _ (gamma_inv_length c hc),\n"
       "    gamma_inv_eq c hc⟩\n" + end,
     "A1assembly",
     ["gamma_inv_eq", "gamma_inv_length", "mem_allCoeffs_of_length",
      "span_gamma_t18_enlarged_eq_univ"])
for k, pref in enumerate(itertools.product([False, True], repeat=3)):
    chunk = [c for c in allc if c[:3] == pref]
    assert len(chunk) == 256
    p = "[" + ", ".join(str(b).lower() for b in pref) + "]"
    emit(f"lane116_t18_a1_chunk{k}.lean",
         base.replace("inverse-witness route, see lane116_t18.md.",
                      "direct-chunk fallback, see lane116_t18.md.")
         + f"theorem span_gamma_t18_chunk{k} :\n"
           f"    ∀ c ∈ (allCoeffs 11).filter (fun c => c.take 3 == {p}),\n"
           "      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by\n"
           "  decide +kernel\n" + end,
         f"A1chunk{k}", [f"span_gamma_t18_chunk{k}"])

(D / "lane116_t18_manifest.json").write_text(json.dumps(
    {"source_sha256": SRC_SHA, "files": manifest,
     "python_checks": "pi=im+nodup+shape all chunks; A1 inverse all 2048; "
                      "A1 chunks partition 8x256; brackets balanced; "
                      "no sorry/import/nodup_im",
     "lean_checked": False}, indent=1) + "\n")
print(f"files={len(manifest)} manifest=drafts/lane116_t18_manifest.json")
print("EXIT:0")
