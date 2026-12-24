#!/usr/bin/env python3
"""lane136-7: build the 798-module OAI closure that discharges BridgeInputs.hg.

Venue builder for drafts/lane132_5_assembly.lean (fields 5->4, hg supplier
`global_of_spectral @Spectral.inequality localBridge`). The current heavy-slot
venue builds only 7 OAI modules; this script, run inside a new `oai_full`
workflow variant (patch: drafts/lane136_7_workflow.patch), discovers the exact
import closure of the 3 spectral roots at pin d8a83e95, topo-sorts it, and
builds oleans level-by-level in parallel with resume.

Design invariants:
- Closure is DISCOVERED from imports, never hard-coded; --expect-count makes
  pin drift fail loud instead of silently building the wrong closure.
- Only OAI.* imports are followed; Mathlib.* comes from the cache oleans.
- Resume (skip existing .olean) is trusted ONLY if the stamp file in the root
  matches --pin + manifest sha256, so a partial/poisoned CI cache cannot
  masquerade as a complete closure. Stamp is written only after every module
  in the closure has built EXIT:0 in this or a stamp-validated prior run.
- Fail-fast within a level: first failing module aborts, named, with its log
  tail; no stamp written.
"""
import argparse, hashlib, json, os, re, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

ROOTS = [
    "OAI.NumberTheory.Beal.SpectralBound.Inequality",
    "OAI.NumberTheory.Beal.Cyclic.LocalEstimate",
    "OAI.NumberTheory.Beal.Cyclic.Bridge",
]
IMPORT_RE = re.compile(
    r"^(?:public\s+|private\s+)?import\s+(?:all\s+)?([A-Za-z0-9_.]+(?:\s+[A-Za-z0-9_.]+)*)\s*$"
)
STAMP = ".oai_full_stamp.json"


def module_path(root: Path, mod: str) -> Path:
    return root.joinpath(*mod.split(".")).with_suffix(".lean")


def parse_imports(path: Path):
    """OAI imports of one module file. Anchored line scan; block/line
    comments stripped first so commented imports never enter the closure."""
    text = path.read_text(encoding="utf-8", errors="strict")
    # Nesting-aware block-comment strip (Lean /- -/ nests; a non-greedy
    # regex would resurrect imports after an inner -/).
    buf, depth, i = [], 0, 0
    while i < len(text):
        if text.startswith("/-", i):
            depth += 1
            i += 2
        elif depth and text.startswith("-/", i):
            depth -= 1
            i += 2
        else:
            if depth == 0:
                buf.append(text[i])
            i += 1
    out = []
    for line in "".join(buf).splitlines():
        line = line.split("--", 1)[0].strip()
        m = IMPORT_RE.match(line)
        if m:
            out.extend(t for t in m.group(1).split() if t.startswith("OAI."))
    return out


def closure(root: Path, roots):
    """BFS import closure. Returns (deps dict mod->[oai deps], missing list)."""
    deps, missing, stack = {}, [], list(roots)
    while stack:
        mod = stack.pop()
        if mod in deps:
            continue
        p = module_path(root, mod)
        if not p.is_file():
            missing.append(mod)
            deps[mod] = []
            continue
        ds = parse_imports(p)
        deps[mod] = ds
        stack.extend(d for d in ds if d not in deps)
    return deps, sorted(set(missing))


def topo_levels(deps):
    """Kahn levels (deps before dependents). Raises ValueError on cycle."""
    remaining = {m: set(ds) for m, ds in deps.items()}
    levels, done = [], set()
    while remaining:
        ready = sorted(m for m, ds in remaining.items() if ds <= done)
        if not ready:
            raise ValueError(f"import cycle among {sorted(remaining)[:10]}")
        levels.append(ready)
        done.update(ready)
        for m in ready:
            del remaining[m]
    return levels


def manifest_sha(deps) -> str:
    h = hashlib.sha256()
    for m in sorted(deps):
        h.update(m.encode()); h.update(b"\0")
        for d in sorted(deps[m]):
            h.update(d.encode()); h.update(b"\n")
    return h.hexdigest()


def stamp_valid(root: Path, pin: str, sha: str, count: int) -> bool:
    try:
        s = json.loads((root / STAMP).read_text())
    except Exception:
        return False
    return (s.get("pin") == pin and s.get("manifest_sha256") == sha
            and s.get("modules") == count)


def build_one(root, mod, lean, lean_path, timeout, lean_j):
    src = module_path(root, mod)
    out = src.with_suffix(".olean")
    env = dict(os.environ, LEAN_PATH=lean_path)
    t0 = time.time()
    r = subprocess.run(
        [lean, f"-j{lean_j}", "-s65536", "-DautoImplicit=false",
         "-R", str(root), "-o", str(out), str(src)],
        capture_output=True, text=True, timeout=timeout, env=env)
    return mod, r.returncode, time.time() - t0, (r.stdout + r.stderr)[-4000:]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", required=True, help="dir containing OAI/ (upstream lean/)")
    ap.add_argument("--roots", nargs="+", default=ROOTS)
    ap.add_argument("--expect-count", type=int, default=798,
                    help="fail loud if closure size differs (0 = accept any)")
    ap.add_argument("--pin", default="d8a83e95f2784780115951f4e26343f0de305676")
    ap.add_argument("--manifest", default="", help="write JSON manifest here")
    ap.add_argument("--build", action="store_true", help="actually run lean")
    ap.add_argument("--lean", default="lean")
    ap.add_argument("--lean-path", default="", help="extra LEAN_PATH entries (Mathlib cache)")
    ap.add_argument("--jobs", type=int, default=3)
    ap.add_argument("--lean-j", type=int, default=1)
    ap.add_argument("--module-timeout", type=int, default=1800)
    a = ap.parse_args(argv)
    root = Path(a.root).resolve()

    deps, missing = closure(root, a.roots)
    if missing:
        print(f"FAIL missing {len(missing)} modules, e.g. {missing[:10]}")
        return 2
    try:
        levels = topo_levels(deps)
    except ValueError as e:
        print(f"FAIL {e}")
        return 2
    sha = manifest_sha(deps)
    print(f"closure modules={len(deps)} levels={len(levels)} "
          f"widest={max(len(l) for l in levels)} manifest_sha256={sha}")
    if a.expect_count and len(deps) != a.expect_count:
        print(f"FAIL expect-count {a.expect_count} != {len(deps)} "
              f"(pin drift? refusing to build a different closure)")
        return 2
    if a.manifest:
        Path(a.manifest).write_text(json.dumps(
            {"pin": a.pin, "roots": a.roots, "modules": len(deps),
             "levels": [len(l) for l in levels], "manifest_sha256": sha,
             "deps": {m: sorted(deps[m]) for m in sorted(deps)}},
            indent=1, sort_keys=True))
        print(f"manifest written {a.manifest}")
    if not a.build:
        print("dry-run only (no --build); EXIT:0")
        return 0

    lean_path = str(root) + (":" + a.lean_path if a.lean_path else "")
    resume = stamp_valid(root, a.pin, sha, len(deps))
    print(f"resume_trusted={resume} (stamp pin+manifest match required)")
    built = skipped = 0
    for i, level in enumerate(levels):
        def _cached(m):
            o = module_path(root, m).with_suffix(".olean")
            return resume and o.is_file() and Path(str(o) + ".server").is_file()
        todo = [m for m in level if not _cached(m)]
        skipped += len(level) - len(todo)
        if not todo:
            continue
        print(f"level {i}/{len(levels)-1} building {len(todo)} modules", flush=True)
        with ThreadPoolExecutor(max_workers=a.jobs) as ex:
            futs = {ex.submit(build_one, root, m, a.lean, lean_path,
                              a.module_timeout, a.lean_j): m for m in todo}
            for fut in as_completed(futs):
                mod, ec, dt, tail = fut.result()
                print(f"  {mod} EXIT:{ec} {dt:.1f}s", flush=True)
                if ec != 0:
                    print(f"FAIL module {mod}\n{tail}")
                    return 1
                built += 1
    # Stamp only now: every closure module built or stamp-validated present.
    (root / STAMP).write_text(json.dumps(
        {"pin": a.pin, "manifest_sha256": sha, "modules": len(deps)}))
    print(f"built={built} skipped_resume={skipped} stamp written")
    print("OAI_FULL_EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
