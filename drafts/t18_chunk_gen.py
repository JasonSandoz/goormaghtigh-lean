#!/usr/bin/env python3
"""swarm122+125: emit 8x256-row chunk files for the t18 enlarged bridge.

Parses pi2Gamma18Enlarged / imSigma18 literals from the swarm111
monolith and splits each into 8 chunks of 256 rows (swarm121 resplit).
Default mode writes drafts/swarm122_t18_chunk{k}.lean (k=0..7, B
targets: pi18_k, im18_k, equality theorem), a manifest with SHA-256
hashes, and (swarm125) drafts/swarm121_t18_shape_chunk{k}.lean for
k=1..7 (C targets: same defs + lengths/Nodup theorems, naming as in
the existing C0 pilot file, which is never overwritten -- its hash is
pinned in drafts/swarm124_t18_c0.md). --check writes nothing: it
parses, builds chunks in memory, verifies counts/reconstruction/
JSON-pin rows/per-chunk equality/Nodup/disjointness/sortedness,
shape-file round-trip for k=1..7, that the on-disk C0 rows/theorem
names match chunk 0, and (if present) that on-disk B/C files match
the in-memory emission byte-for-byte.

Canonical hash: sha256 of rows as '0'/'1' strings joined by '\\n'
with trailing '\\n' (see drafts/swarm122_t18_chunk_gen.md).
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean"
PIN_JSON = HERE / "swarm111_t18_orbit_cond2_verify.json"
N_ROWS, WIDTH, N_CHUNKS = 2048, 37, 8
CHUNK = N_ROWS // N_CHUNKS
DEFS = [("pi2Gamma18Enlarged", "pi18", "pi2_enlarged"),
        ("imSigma18", "im18", "im_sigma")]


def parse_literal(lines, name):
    """Rows (list of list of int 0/1) of `def name : List (List Bool)`. """
    start = next(i for i, l in enumerate(lines)
                 if re.match(rf"def {re.escape(name)}\b", l))
    rows, i = [], start + 1
    assert lines[i].strip() == "[", (name, i + 1, lines[i])
    i += 1
    while lines[i].strip() != "]":
        m = re.fullmatch(r"\s*\[((?:true|false)(?:, (?:true|false))*)\],?",
                         lines[i])
        assert m, (name, i + 1, lines[i][:120])
        rows.append([1 if t == "true" else 0
                     for t in m.group(1).split(", ")])
        i += 1
    return rows


def canon_hash(rows):
    s = "".join("".join(str(b) for b in r) + "\n" for r in rows)
    return hashlib.sha256(s.encode()).hexdigest()


def lean_def(name, rows):
    body = ",\n".join(
        "    [" + ", ".join("true" if b else "false" for b in r) + "]"
        for r in rows)
    return f"def {name} : List (List Bool) :=\n  [\n{body}\n  ]\n"


def chunk_file(k, pi_rows, im_rows):
    return (f"/-- swarm122 t18 chunk {k}: rows {CHUNK*k}..{CHUNK*k+CHUNK-1} "
            f"of pi2Gamma18Enlarged/imSigma18\n"
            f"    (swarm111 monolith), emitted by drafts/t18_chunk_gen.py. "
            f"Do not hand-edit. -/\n\n"
            + lean_def(f"pi18_{k}", pi_rows) + "\n"
            + lean_def(f"im18_{k}", im_rows) + "\n"
            + f"theorem eq_chunk{k} : im18_{k} = pi18_{k} := by decide +kernel\n")


def shape_file(k, pi_rows, im_rows):
    """swarm121 C{k} target (k=1..7; C0 already emitted, see header)."""
    return (f"/-- swarm121 t18 C{k}: chunk {k} shape / internal Nodup.\n"
            f"    Rows {CHUNK*k}..{CHUNK*k+CHUNK-1} of "
            f"pi2Gamma18Enlarged/imSigma18 (swarm111 monolith),\n"
            f"    emitted by drafts/t18_chunk_gen.py (swarm125). "
            f"Do not hand-edit. -/\n\n"
            + lean_def(f"pi18_{k}", pi_rows) + "\n"
            + lean_def(f"im18_{k}", im_rows) + "\n"
            + f"theorem shape_chunk{k}_lengths :\n"
            + f"    (∀ v ∈ pi18_{k}, v.length = {WIDTH}) ∧\n"
            + f"    pi18_{k}.length = {CHUNK} ∧\n"
            + f"    (∀ v ∈ im18_{k}, v.length = {WIDTH}) ∧\n"
            + f"    im18_{k}.length = {CHUNK} := by\n"
            + "  decide +kernel\n\n"
            + f"theorem nodup_pi_chunk{k} : pi18_{k}.Nodup := by\n"
            + "  decide +kernel\n\n"
            + f"theorem nodup_im_chunk{k} : im18_{k}.Nodup := by\n"
            + "  decide +kernel\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true",
                    help="verify in memory, write nothing")
    args = ap.parse_args()

    lines = SRC.read_text().splitlines()
    pin = json.load(open(PIN_JSON))["slices"]["18"]
    parsed, failures = {}, []

    def check(label, ok, detail=""):
        print(f"{'ok  ' if ok else 'FAIL'} {label} {detail}".rstrip())
        if not ok:
            failures.append(label)

    for defname, short, jkey in DEFS:
        rows = parse_literal(lines, defname)
        parsed[short] = rows
        check(f"{defname} shape",
              len(rows) == N_ROWS and all(len(r) == WIDTH for r in rows),
              f"rows={len(rows)} width={WIDTH}")
        check(f"{defname} == JSON {jkey} rows (order-sensitive)",
              rows == pin[jkey])
        check(f"{defname} Nodup", len({tuple(r) for r in rows}) == N_ROWS)
        check(f"{defname} rows sorted lexicographically",
              rows == sorted(rows))
        print(f"     {defname} full sha256(canon)={canon_hash(rows)}")
    print(f"     JSON pins pi2_sha256={pin['pi2_sha256']} "
          f"im_sigma_sha256={pin['im_sigma_sha256']}")

    manifest = {"source": SRC.name, "chunk_rows": CHUNK, "chunks": []}
    emitted, emitted_shape = {}, {}
    for k in range(N_CHUNKS):
        pi = parsed["pi18"][CHUNK*k:CHUNK*(k+1)]
        im = parsed["im18"][CHUNK*k:CHUNK*(k+1)]
        check(f"chunk{k} counts", len(pi) == len(im) == CHUNK,
              f"pi={len(pi)} im={len(im)}")
        check(f"chunk{k} im == pi (list equality)", im == pi)
        check(f"chunk{k} pi Nodup",
              len({tuple(r) for r in pi}) == CHUNK)
        check(f"chunk{k} im Nodup + all row lengths {WIDTH} (C{k} facts)",
              len({tuple(r) for r in im}) == CHUNK
              and all(len(r) == WIDTH for r in pi + im))
        hp, hi = canon_hash(pi), canon_hash(im)
        print(f"     chunk{k} pi_sha256={hp}")
        print(f"     chunk{k} im_sha256={hi}")
        manifest["chunks"].append(
            {"k": k, "rows": CHUNK, "pi_sha256": hp, "im_sha256": hi,
             "file": f"swarm122_t18_chunk{k}.lean"})
        emitted[k] = chunk_file(k, pi, im)
        if k >= 1:  # C0 pilot file exists; never regenerate/overwrite it
            text = shape_file(k, pi, im)
            emitted_shape[k] = text
            slines = text.splitlines()
            check(f"shape{k} round-trip rows == chunk{k} rows",
                  parse_literal(slines, f"pi18_{k}") == pi
                  and parse_literal(slines, f"im18_{k}") == im)
            check(f"shape{k} theorem names",
                  all(f"theorem {n}" in text for n in
                      (f"shape_chunk{k}_lengths", f"nodup_pi_chunk{k}",
                       f"nodup_im_chunk{k}"))
                  and "native_decide" not in text
                  and "sorry" not in text)
            print(f"     shape{k} file sha256="
                  f"{hashlib.sha256(text.encode()).hexdigest()} "
                  f"bytes={len(text.encode())}")

    for short in ("pi18", "im18"):
        recon = [r for k in range(N_CHUNKS)
                 for r in parsed[short][CHUNK*k:CHUNK*(k+1)]]
        check(f"{short} chunk concatenation reconstructs literal",
              recon == parsed[short])
    sets = [{tuple(r) for r in parsed["pi18"][CHUNK*k:CHUNK*(k+1)]}
            for k in range(N_CHUNKS)]
    check("pi chunks pairwise disjoint (28 pairs)",
          all(not (sets[a] & sets[b])
              for a in range(N_CHUNKS) for b in range(a+1, N_CHUNKS)))

    # C0 pilot: verify rows/theorem names, not bytes (hand header,
    # hash pinned in swarm124 sheet; default mode must not clobber it).
    c0 = HERE / "swarm121_t18_shape_chunk0.lean"
    if c0.exists():
        c0text = c0.read_text()
        c0lines = c0text.splitlines()
        check("shape0 (C0 pilot) rows == chunk0 rows",
              parse_literal(c0lines, "pi18_0") == parsed["pi18"][:CHUNK]
              and parse_literal(c0lines, "im18_0")
              == parsed["im18"][:CHUNK])
        check("shape0 (C0 pilot) theorem names",
              all(f"theorem {n}" in c0text for n in
                  ("shape_chunk0_lengths", "nodup_pi_chunk0",
                   "nodup_im_chunk0")))
    else:
        print("     shape0 file absent (C0 pilot not emitted)")

    if args.check:
        for k in range(N_CHUNKS):
            p = HERE / f"swarm122_t18_chunk{k}.lean"
            if p.exists():
                check(f"chunk{k} on-disk file matches emission",
                      p.read_text() == emitted[k])
            else:
                print(f"     chunk{k} file absent (not emitted; "
                      f"--check writes nothing)")
        for k in range(1, N_CHUNKS):
            p = HERE / f"swarm121_t18_shape_chunk{k}.lean"
            if p.exists():
                check(f"shape{k} on-disk file matches emission",
                      p.read_text() == emitted_shape[k])
            else:
                print(f"     shape{k} file absent (not emitted; "
                      f"--check writes nothing)")
    else:
        for k in range(N_CHUNKS):
            (HERE / f"swarm122_t18_chunk{k}.lean").write_text(emitted[k])
        (HERE / "swarm122_t18_chunk_manifest.json").write_text(
            json.dumps(manifest, indent=1) + "\n")
        for k in range(1, N_CHUNKS):
            (HERE / f"swarm121_t18_shape_chunk{k}.lean").write_text(
                emitted_shape[k])
        print(f"wrote {N_CHUNKS} B chunk files + manifest + "
              f"{N_CHUNKS - 1} C shape files (k=1..7; C0 untouched)")

    print("CHECK " + ("FAIL: " + ", ".join(failures) if failures
                      else "PASS") if args.check else
          ("FAIL: " + ", ".join(failures) if failures else "EMIT PASS"))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
