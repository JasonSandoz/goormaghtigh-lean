# Phi t10 split emit — EXECUTE light (swarm109, 2026-12-21)

Per `drafts/swarm108_phi_t10_lean_split_spec.md` §2–§3. No git / Lean /
heavy / GHA run. State after this file: **emitted + byte-check PASS,
Lean-unchecked** (not piecewise-checked, not integrated-checked).
Ceiling unchanged: t10 φ finite layer only; δ_class/GRH unmoved.

## Deviation (write scope, main action owed)

Spec §2 says extend `drafts/gen_phi_bridge.py` with `--split-dir`.
This task's write scope was ONLY this report + `drafts/phi_t10_split/`,
so the generator was **not** edited and no persistent `--split-dir`
flag exists yet. Instead the emit/`--check` logic was implemented and
run as the inline script reproduced verbatim in §4 below (source-sha
pinned, exclusive-create emit, byte-compare `--check` that exits 1 on
any drift). Main should port that logic into `gen_phi_bridge.py`
(`--split-dir`, default off, existing `--out/--check` byte-unchanged)
before treating re-emission as a one-command operation; until then
§4 is the reproducible emit/check path and the emitted files are
sha-pinned by `MANIFEST.sha256`, never hand-edit.

## 1. What was emitted

Source pinned and re-verified before emit:
`drafts/h2_phi_t10_bridge.lean`, 644 lines / 22781 B, sha256
`e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053`
(matches spec §0).

Construction (all slices verbatim from the pinned source):
prefix = ll.1–578; `common.lean` = prefix + ll.622–642
(`shape_ok`/`a0_row_ok`/`constants_ok`) + `end`;
`row{i}.lean` (i=0..9) = prefix + exactly the one original
`row_ok_i` theorem (2 lines, same literal, `decide +kernel`) + `end`;
`assembly.lean` = prefix + new `rows_ok_of` + `end`, where
`rows_ok_of` takes hypotheses `h0..h9 : rowOk <literal_i> = true`
(literals extracted from the original `row_ok_i` statements, certRows
order 0..9), then the original `show` chain ll.610–619 verbatim, then
`simp only [h0, …, h9, Bool.true_and]`. No row is re-decided in
assembly. All twelve files: standalone, import-free, no
`native_decide`, namespace `GoormaghtighH2PhiT10` unchanged, exactly
one closing `end`. Structural assertions for all of the above ran
inside both emit and `--check` (assert failure = nonzero exit).

Known cosmetic artefact of verbatim prefix: ll.575–578 doc comment
("rows_ok below is assembled by rewriting with these…") now sits above
`shape_ok`/`rows_ok_of`/the single row in common/assembly/row files.
Harmless comment, left verbatim per spec; fix only via generator
re-emit, never hand-edit.

## 2. Results — EXITs and shas

Emit: `RESULT phi_t10_split_emit PASS`, **EXIT:0**.
`--check` (re-derive from pinned source, byte-compare all 12 files +
manifest): 12/12 `OK`, `RESULT phi_t10_split_check PASS`, **EXIT:0**.
`sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo root:
12/12 `OK`, **EXIT:0**. (Manifest entries carry the
`drafts/phi_t10_split/` path prefix, so `-c` must run from repo root,
exactly as spec §3 writes it; running it inside the split dir will
fail to find files — that is a cwd error, not drift.)
Grep for `native_decide` / leading `import` over the 12 files: none
found (grep EXIT:1).

| File | Lines | Bytes | sha256 |
|---|---:|---:|---|
| `drafts/phi_t10_split/common.lean` | 602 | 21398 | `083be74985e90d464a26a306fd12b0ae374b5e6cc69aca496c1e10add6673b67` |
| `drafts/phi_t10_split/row0.lean` | 583 | 20770 | `1dfa98dc5b911eb21e9e0eed151d2ea67c87ebec316507e4ebf773787b6a80fa` |
| `drafts/phi_t10_split/row1.lean` | 583 | 20770 | `427c40032d176e6afd2429e405ef882b73b3799d664f7b1e40548551c12bcb06` |
| `drafts/phi_t10_split/row2.lean` | 583 | 20767 | `ea8c237226857d79546e2f105407f2db409156a3e65f91d16ae633bfa02d77ea` |
| `drafts/phi_t10_split/row3.lean` | 583 | 20767 | `0b2617d8a465e98c9c985119667a58bacb367ffde44fa8a86179998b5a0457bb` |
| `drafts/phi_t10_split/row4.lean` | 583 | 20815 | `04f30594534220f8078aabdf1c2336f85339c296370687ec663f88ea79f6ee81` |
| `drafts/phi_t10_split/row5.lean` | 583 | 20774 | `79406b0cc9212a5186bc2ede59b5f5574e6be853245f678a6b32c72a4268fb82` |
| `drafts/phi_t10_split/row6.lean` | 583 | 20768 | `c7cba54e92e6333fbac7252f5612e4546ba46b277200686b5951f64a5a7b682f` |
| `drafts/phi_t10_split/row7.lean` | 583 | 20770 | `8ae41a2143cf82124e593e7e449ead23507a43f650f137b26557dfb5c787527c` |
| `drafts/phi_t10_split/row8.lean` | 583 | 20771 | `80abf97b93838b7a4860d628b4e8669c3cee4ebafde68c4d2858a7bf55bee909` |
| `drafts/phi_t10_split/row9.lean` | 583 | 20768 | `8279a426ef424ffa9ebb3f7bf3d3149fda3ebfd30efdb5b6a8a56b51de4d9bd6` |
| `drafts/phi_t10_split/assembly.lean` | 604 | 21705 | `438a6f1bc34605a8db061557c8aa45cb01402f41cc11a3db5f741517ec3e79f5` |
| `drafts/phi_t10_split/MANIFEST.sha256` | 12 | 1170 | `cab707f545d995838f0192a4a7df3d16c0c451ece5235b65f4361c8143854f9d` |

Exactly these 13 files exist in `drafts/phi_t10_split/`; nothing else
was written by this task besides this report.

## 3. Next (main-held, not run here)

Commit/push split dir (GHA cannot see uncommitted files), then
dispatch the twelve targets per spec §3 (cheap-first order
common, assembly, row2, row3, row6, row9, row0, row1, row7, row8,
row5, row4; `kind=lean`, `inner_timeout_seconds=600` frozen,
`timeout_minutes=30`, `oai=false`). Note spec §3's dispatch snippet
omits `--ref`; standing rule requires
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` on every dispatch
(wrong-ref runs are vacuous) — main must add it. Banking per file:
run success **and** `slot.log` `EXIT:0` **and** `/usr/bin/time -v`
max RSS recorded; row4 OOM/timeout = localisation success, bank the
other eleven, no same-shape retry, no cap raise without Jason.
After 12/12: axioms scratch + mutations M1–M6 per spec §3, then the
integrated single-file confirmation (§5). Claim wording until then:
"φ t10 finite layer emitted piecewise (12 files, shas above),
Lean-unchecked" — never "bridge checked".

## 4. Emit / --check script (verbatim, as run)

Run as `timeout 60 python3 - emit` then `timeout 60 python3 - --check`
with this text on stdin. Emit uses exclusive create and refuses if
`drafts/phi_t10_split/` already exists; `--check` re-derives every
byte from the sha-pinned source and exits 1 on any drift (a refusal
is a stop, not a re-pin).

```python
import hashlib, pathlib, re, sys
root = pathlib.Path.home()/"workspace/goormaghtigh-lean"
src = root/"drafts/h2_phi_t10_bridge.lean"
outdir = root/"drafts/phi_t10_split"
data = src.read_bytes()
sha = hashlib.sha256(data).hexdigest()
assert sha == "e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053", sha
lines = data.decode().splitlines()
assert len(lines) == 644, len(lines)
assert lines[68] == "namespace GoormaghtighH2PhiT10"
assert lines[643] == "end GoormaghtighH2PhiT10"
assert lines[621].startswith("theorem shape_ok")
assert lines[633].startswith("theorem a0_row_ok")
assert lines[637].startswith("theorem constants_ok")
assert lines[608].startswith("theorem rows_ok")
prefix = "\n".join(lines[:578]) + "\n"          # ll.1-578 verbatim
end = lines[643] + "\n"
rows, lits = {}, {}
for i in range(10):
    idx = [j for j,l in enumerate(lines) if l.startswith(f"theorem row_ok_{i} ")]
    assert len(idx) == 1, (i, idx)
    j = idx[0]
    assert lines[j+1] == "  decide +kernel"
    rows[i] = lines[j] + "\n" + lines[j+1] + "\n"
    m = re.fullmatch(rf"theorem row_ok_{i} : (rowOk .* = true) := by", lines[j])
    assert m, lines[j]
    lits[i] = m.group(1)
common_body = "\n".join(lines[621:642]) + "\n"   # ll.622-642
show_block = "\n".join(lines[609:619]) + "\n"    # ll.610-619 verbatim
assert show_block.startswith("  show (rowOk (5, [3, 3, 1], 620) &&")
assert show_block.rstrip().endswith("&& true) = true")
hyps = "\n".join(f"    (h{i} : {lits[i]})" for i in range(10))
assembly_body = (
    "theorem rows_ok_of\n" + hyps + " :\n"
    "    certRows.all rowOk = true := by\n"
    + show_block
    + "  simp only [" + ", ".join(f"h{i}" for i in range(10)) + ", Bool.true_and]\n"
)
files = {"common.lean": prefix + "\n" + common_body + "\n" + end,
         "assembly.lean": prefix + "\n" + assembly_body + "\n" + end}
for i in range(10):
    files[f"row{i}.lean"] = prefix + "\n" + rows[i] + "\n" + end
# structural assertions
for name, text in files.items():
    assert text.startswith(prefix), name
    assert "\nimport " not in text and not text.startswith("import "), name
    assert "native_decide" not in text, name
    assert text.count("\nend GoormaghtighH2PhiT10\n") == 1, name
    assert text.endswith(end), name
for i in range(10):
    t = files[f"row{i}.lean"]
    assert t.count("theorem row_ok_") == 1 and f"theorem row_ok_{i} " in t
    assert "theorem rows_ok" not in t and "theorem shape_ok" not in t
c = files["common.lean"]
assert all(f"theorem {n}" in c for n in ("shape_ok","a0_row_ok","constants_ok"))
assert "theorem row_ok_" not in c and "theorem rows_ok" not in c
a = files["assembly.lean"]
assert "theorem rows_ok_of" in a and "decide" not in a.split("theorem rows_ok_of")[1]
order = ["common.lean"] + [f"row{i}.lean" for i in range(10)] + ["assembly.lean"]
manifest = "".join(
    f"{hashlib.sha256(files[n].encode()).hexdigest()}  drafts/phi_t10_split/{n}\n"
    for n in order)
mode = sys.argv[1]
if mode == "emit":
    outdir.mkdir(parents=False, exist_ok=False)
    for n in order:
        with open(outdir/n, "xb") as f: f.write(files[n].encode())
    with open(outdir/"MANIFEST.sha256", "xb") as f: f.write(manifest.encode())
    print(f"EMIT source_sha256={sha} files=12 manifest=1")
elif mode == "--check":
    ok = True
    for n in order:
        p = outdir/n
        got = p.read_bytes() if p.exists() else b""
        match = got == files[n].encode()
        ok &= match
        print(f"{'OK' if match else 'DRIFT'} {n} bytes={len(got)} "
              f"lines={got.decode(errors='replace').count(chr(10))} "
              f"sha256={hashlib.sha256(got).hexdigest()}")
    mp = outdir/"MANIFEST.sha256"
    mmatch = mp.exists() and mp.read_bytes() == manifest.encode()
    ok &= mmatch
    print(f"{'OK' if mmatch else 'DRIFT'} MANIFEST.sha256 "
          f"sha256={hashlib.sha256(mp.read_bytes()).hexdigest() if mp.exists() else 'MISSING'}")
    print("RESULT phi_t10_split_check " + ("PASS" if ok else "FAIL"))
    sys.exit(0 if ok else 1)
else:
    sys.exit(2)
for n in order:
    b = files[n].encode()
    print(f"{n} bytes={len(b)} lines={b.decode().count(chr(10))} sha256={hashlib.sha256(b).hexdigest()}")
print(f"MANIFEST.sha256 bytes={len(manifest.encode())} sha256={hashlib.sha256(manifest.encode()).hexdigest()}")
print("RESULT phi_t10_split_emit PASS")
```

## Friction footer

- Trouble: spec §2 (extend the generator) and the task write scope
  (report + split dir only) conflict; silently editing the generator
  would break scope, silently skipping it would fake spec compliance.
  Rule: when spec and scope conflict, execute the artefact-producing
  part inside scope, reproduce the exact logic in the report, and
  name the port as main-owed. Measure: zero out-of-scope writes;
  deviation named in the first section, not buried.
- Trouble: `MANIFEST.sha256` path prefix makes `sha256sum -c` cwd-
  sensitive; a future agent running it inside the split dir gets 12
  "No such file" and may misread it as drift/corruption. Rule: every
  manifest mention states the cwd it must be checked from.
- Trouble: verbatim-prefix doc comment (ll.575–578) is now misleading
  in common/assembly; a reader may think `rows_ok` exists there.
  Rule: note stale-comment artefacts at emit time; fix via generator
  re-emit only, never hand-edit sha-pinned files.
- Guessed: nothing about file contents (all slices/assertions derived
  from the pinned source and verified); assembly hypothesis layout
  (one binder per line, `:` on the `h9` line) is formatting only —
  its Lean validity is exactly what the assembly GHA slot tests.
  Not guessed: source sha/lines/bytes, all 13 output shas, EXITs
  (all measured this run). No Lean/GHA/git/heavy command was run.
