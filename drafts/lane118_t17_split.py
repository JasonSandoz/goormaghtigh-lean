#!/usr/bin/env python3
"""lane118-3: per-theorem split of the t17 enlarged cond2 bridge row.

Source: drafts/lane116_t17_bridge.lean (6146 lines, sha256 pinned
below; on ref at head 40163f3). Its GHA slots 51148214964 (bridge)
and 51148230432 (axioms) SIGTERMed exit 143, no slot.log, no Lean
verdict (lane117_coordinator.md) -- that shape is not retried.

This script extracts, verbatim (byte-identical substrings, asserted),
only the t17 section (5 defs + 4 theorems) plus the shared preamble
helpers (xorVec/combo/allCoeffs/zero35), and emits four
self-contained Lean targets, one theorem each, each carrying its own
#print axioms. No Bool list is hand-copied or altered; no other
slice is included. It then verifies split integrity (decl-level
union = original t17 section, theorems exactly once, replicated
defs hash-identical, no extra decls) and simulates all four
theorems in Python. Refuses on any drift.

Usage: python3 -B drafts/lane118_t17_split.py [--check]
  default: emit chunks + manifest, then verify.
  --check: verify on-disk chunks/manifest equal a fresh emit.
No local Lean is run. Emitted targets are NOT on the pushed ref
until the coordinator commits them; dispatch commands are in the
manifest and must not be run before that commit+push.
"""
import hashlib, itertools, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "drafts/lane116_t17_bridge.lean"
PIN = "fb450f3f85335032b9454c3311e66069b3552373a3907f585b7cb73f45b820a9"
BRANCH = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"

src = SRC.read_text()
assert hashlib.sha256(src.encode()).hexdigest() == PIN, "monolith sha drift"
assert src.count("\n") == 6146, src.count("\n")

# --- verbatim decl blocks: slice between successive decl starts ---
# (name, start marker, end marker); block = src[start:end] stripped of
# trailing blank lines, plus one newline. Doc comments ride along.
SPECS = [
    ("xorVec", "/-- Coordinatewise xor", "/-- F₂-linear combination"),
    ("combo", "/-- F₂-linear combination", "/-- All 2^s coefficient"),
    ("allCoeffs", "/-- All 2^s coefficient", "\ndef zero15"),
    ("zero35", "def zero35", "\n\ndef zero37"),
    ("sigmaCols17", "/-- Columns of σ at t17", "/-- σ(D0) at t17"),
    ("sigmaD0_17", "/-- σ(D0) at t17", "/-- Basis coords of Gamma_enlarged at t17"),
    ("gammaCoords17Enlarged", "/-- Basis coords of Gamma_enlarged at t17",
     "/-- pi2(Gamma_enlarged) at t17"),
    ("pi2Gamma17Enlarged", "/-- pi2(Gamma_enlarged) at t17",
     "/-- im(sigma) at t17"),
    ("imSigma17", "/-- im(sigma) at t17", "\ntheorem shape_t17_enlarged"),
    ("shape_t17_enlarged", "theorem shape_t17_enlarged",
     "theorem span_gamma_t17_enlarged_eq_univ"),
    ("span_gamma_t17_enlarged_eq_univ",
     "theorem span_gamma_t17_enlarged_eq_univ", "theorem cond1_t17_enlarged"),
    ("cond1_t17_enlarged", "theorem cond1_t17_enlarged",
     "/-- Headline at t17"),
    ("cond2_t17_im_eq_pi2Gamma_enlarged", "/-- Headline at t17",
     "\n/-! ## Enlarged Gamma: t18"),
]
BLOCKS = {}
for name, a, b in SPECS:
    i, j = src.index(a), src.index(b)
    assert i < j, name
    block = src[i:j].rstrip() + "\n"
    assert block.rstrip() in src, name
    decls = re.findall(r"^(?:def|theorem) (\S+)", block, re.M)
    assert decls == [name], (name, decls)
    BLOCKS[name] = block

HELPERS = ["xorVec", "combo", "allCoeffs", "zero35"]
T17_DEFS = ["sigmaCols17", "sigmaD0_17", "gammaCoords17Enlarged",
            "pi2Gamma17Enlarged", "imSigma17"]
T17_THMS = ["shape_t17_enlarged", "span_gamma_t17_enlarged_eq_univ",
            "cond1_t17_enlarged", "cond2_t17_im_eq_pi2Gamma_enlarged"]

# chunk: (file, theorem, decls in order, dependency note)
CHUNKS = [
    ("drafts/lane118_t17_01_shape.lean", "shape_t17_enlarged",
     T17_DEFS + ["shape_t17_enlarged"],
     "none (self-contained; sigmaD0_17 carried verbatim for union "
     "completeness, unused by the theorem)"),
    ("drafts/lane118_t17_02_span.lean", "span_gamma_t17_enlarged_eq_univ",
     ["xorVec", "combo", "allCoeffs", "gammaCoords17Enlarged",
      "span_gamma_t17_enlarged_eq_univ"],
     "none (self-contained)"),
    ("drafts/lane118_t17_03_cond1.lean", "cond1_t17_enlarged",
     ["xorVec", "combo", "allCoeffs", "zero35", "sigmaCols17",
      "gammaCoords17Enlarged", "cond1_t17_enlarged"],
     "none (self-contained)"),
    ("drafts/lane118_t17_04_cond2.lean",
     "cond2_t17_im_eq_pi2Gamma_enlarged",
     ["pi2Gamma17Enlarged", "imSigma17",
      "cond2_t17_im_eq_pi2Gamma_enlarged"],
     "none (self-contained)"),
]

HEADER = """/-
  lane118-3 per-theorem split of the t17 enlarged cond2 row from
  drafts/lane116_t17_bridge.lean (6146 lines, sha256
  fb450f3f85335032b9454c3311e66069b3552373a3907f585b7cb73f45b820a9),
  extracted verbatim by drafts/lane118_t17_split.py; every decl
  below is a byte-identical substring of that file. The monolith
  slots 51148214964/51148230432 SIGTERMed (exit 143, no slot.log,
  no verdict) -- do not retry that shape. This chunk is t17-only,
  one theorem, with its own axioms print; the other three t17
  theorems are sibling lane118_t17_0*.lean targets.

  Quotable ceiling, whole: t17 cond2 vacuous enlarged-route,
  tag=im_eq_pi2Gamma_enlarged, q_computed=0, GRH=1,
  certifyMode=certifyResult=0, isoUsed=0 (2->0 discharged GHA
  51136831968), kerDim=kerDimUpper=5, s=5, span 5/5, Stage-1 not
  true-annihilator. Nothing here closes t17; Coleman logs of the
  5 basis generators, saturation, delta_class/GRH removal and
  Lean assembly remain owed. Basis <D0, D3, D11, crack21_deg16,
  crack30_deg8>; non-basis D31,D33,crack30_deg12_alt,
  crack30_deg12_nonraising are relation/calibration checks.
  Selmer sha256 05e636f3731c374ee61abbab2f3e48ea9b5ab925ed1763baea2960c5748a5829;
  orbit artefact sha256 663bfabb2a9331a29cd22f08ea6678da54caa40ad2fce5e5b039e9cda5316941.
-/

namespace GoormaghtighH2StollCond2

"""

def build():
    out = {}
    for path, thm, decls, _ in CHUNKS:
        body = HEADER + "\n".join(BLOCKS[d] for d in decls)
        body += "\nend GoormaghtighH2StollCond2\n\n"
        body += f"#print axioms GoormaghtighH2StollCond2.{thm}\n"
        out[path] = body
    # manifest (deterministic; hashes of the chunks above)
    rows = []
    for n, (path, thm, decls, dep) in enumerate(CHUNKS, 1):
        text = out[path]
        rows.append(
            f"| {n} | `{path}` | {text.count(chr(10))} | "
            f"`{hashlib.sha256(text.encode()).hexdigest()}` | "
            f"{', '.join('`'+d+'`' for d in decls)} | {dep} |")
    cmds = "\n".join(
        "gh workflow run heavy-slot.yml \\\n"
        f"  --ref {BRANCH} \\\n"
        f"  -f kind=lean -f target={path} \\\n"
        "  -f timeout_minutes=60"
        for path, _, _, _ in CHUNKS)
    out["drafts/lane118_t17_manifest.md"] = f"""# lane118-3 t17 bridge split manifest

Source monolith: `drafts/lane116_t17_bridge.lean`, 6146 lines,
sha256 `{PIN}` (on ref, head 40163f3). GHA 51148214964 +
51148230432 SIGTERM 143, no slot.log, no verdict; monolith shape
not retried. Split: t17-only, one theorem per target, each
self-contained (Init only, no imports) with its own
`#print axioms` (expect "does not depend on any axioms").
Generated + verified by `drafts/lane118_t17_split.py`
(`drafts/lane118_t17_verify.log`, EXIT:0).

| order | target | lines | sha256 | decls (verbatim from monolith) | deps |
|---|---|---|---|---|---|
{chr(10).join(rows)}

Order: chunks are mutually independent; dispatch in order 1-4 or
in parallel (heavy-slot concurrency is per kind+target). No chunk
depends on another chunk or on any file besides itself.

Union accounting: t17 defs {{{", ".join(T17_DEFS)}}} and theorems
{{{", ".join(T17_THMS)}}} -- every theorem exactly once across the
four chunks, every def at least once (replicated only where a
theorem needs it, hash-identical), helpers
{{xorVec, combo, allCoeffs, zero35}} replicated where needed, no
extra decls, no other slice. Verified by the split script.

## Dispatch: NOT-RUN, pending coordinator commit+push

None of the four targets is on the ref yet (`git ls-tree HEAD`
empty for `drafts/lane118_t17_*` at head 40163f3), so dispatching
now would hit the heavy-slot guard / be vacuous. After commit+push
of exactly these files, run:

```sh
{cmds}
```

Acceptance per chunk (Lean slots carry no RESULT token): slot.log
must show the exact `target:` above, `head:` = the committed head,
`EXIT:0`, and the axioms line "does not depend on any axioms" for
that chunk's theorem. A SIGTERM/no-slot.log outcome is no verdict,
not a failure of the row; do not fall back to the monolith shape.
Only with all four chunks EXIT:0 is the t17 row quotable, and
then only with the whole ceiling in each chunk header (never bare
"t17 cond2=1"); closes=0, delta_paid unchanged.
"""
    return out

def verify(files):
    # decl-level union / duplication / extras
    seen_thm, seen_def, seen_helper = [], set(), set()
    for path, thm, decls, _ in CHUNKS:
        text = files[path]
        names = re.findall(r"^(?:def|theorem) (\S+)", text, re.M)
        assert names == decls, (path, names, decls)
        assert text.count("decide +kernel") == 1, path
        assert text.count("#print axioms") == 1 and thm in text, path
        assert text.count("\n") < 200, (path, text.count("\n"))
        for bad in ("sorry", "native_decide", "qSet", "testLabels",
                    "import ", "sigmaCols18", "sigmaCols15",
                    "sigmaCols13", "Enlarged Gamma: t18"):
            assert bad not in text, (path, bad)
        for d in decls:
            assert BLOCKS[d].rstrip() in text, (path, d)  # verbatim
            if d in T17_THMS:
                seen_thm.append(d)
            elif d in T17_DEFS:
                seen_def.add(d)
            else:
                assert d in HELPERS, d
                seen_helper.add(d)
    assert sorted(seen_thm) == sorted(T17_THMS) and len(seen_thm) == 4
    assert seen_def == set(T17_DEFS), seen_def
    assert seen_helper == set(HELPERS), seen_helper
    # replicated decls hash-identical wherever they appear (same block)
    hashes = {d: hashlib.sha256(BLOCKS[d].encode()).hexdigest()
              for d in BLOCKS}
    # Python simulation of all four theorems from the verbatim lists
    def parse(name):
        return [[b == "true" for b in row.split(", ")]
                for row in re.findall(
                    r"\[((?:true|false)(?:, (?:true|false))*)]",
                    BLOCKS[name])]
    sigma, gamma = parse("sigmaCols17"), parse("gammaCoords17Enlarged")
    pi2, im = parse("pi2Gamma17Enlarged"), parse("imSigma17")
    assert len(sigma) == 5 and all(len(c) == 35 for c in sigma)
    assert len(gamma) == 5 and all(len(c) == 5 for c in gamma)
    assert len(pi2) == len(im) == 32
    assert len({tuple(v) for v in pi2}) == 32
    assert len({tuple(v) for v in im}) == 32
    assert all(len(v) == 35 for v in pi2 + im)          # shape
    def combo(cols, coeffs):
        acc = [False] * len(cols[0])
        for c, on in zip(cols, coeffs):
            if on:
                acc = [a ^ b for a, b in zip(acc, c)]
        return acc
    coeffs = list(itertools.product([False, True], repeat=5))
    span = {tuple(combo(gamma, c)) for c in coeffs}
    assert span == {tuple(c) for c in coeffs}            # span = univ
    assert all(combo(sigma, c) != [False] * 35
               or tuple(c) in span for c in coeffs)     # cond1
    assert im == pi2                                     # cond2
    assert sorted(tuple(combo(sigma, c)) for c in coeffs) == \
        sorted(tuple(v) for v in im)                     # im = im(sigma)
    return hashes

def main():
    check = "--check" in sys.argv[1:]
    files = build()
    hashes = verify(files)
    for path, text in files.items():
        p = ROOT / path
        if check:
            assert p.read_text() == text, f"on-disk drift: {path}"
        else:
            p.write_text(text)
    for path, thm, decls, _ in CHUNKS:
        text = files[path]
        print(f"chunk {path} lines={text.count(chr(10))} "
              f"sha256={hashlib.sha256(text.encode()).hexdigest()} "
              f"theorem={thm} decls={len(decls)}")
    for d in T17_DEFS + T17_THMS + HELPERS:
        print(f"decl {d} sha256={hashes[d]}")
    print("union t17_defs=5/5 t17_theorems=4/4 exactly_once=1 "
          "extra_decls=0 verbatim_blocks=1 simulation=4/4 "
          "span=5/5 pi2=32 im=32")
    print("RESULT lane118_t17_split chunks=4 monolith_lines=6146 "
          "max_chunk_lines=" +
          str(max(files[p].count(chr(10)) for p, _, _, _ in CHUNKS)) +
          " lean_check=NOT-RUN dispatch=NOT-RUN_pending_commit "
          "closes=0 EXIT:0")

if __name__ == "__main__":
    main()
