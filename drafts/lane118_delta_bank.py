#!/usr/bin/env python3
"""lane118-9: bank t15/t16 GHA shard slot.log extracts.

Streams each run's artifact zip through memory (sequential, one at a
time, nothing written to /tmp), extracts ONLY slot.log, and banks a
compact extract per slice: per-shard header (run id, target, head,
conclusion, artifact id/size, slot.log sha256/bytes, RESULT, EXIT)
plus every PAIRED record as `shard p r e` (alpha omitted from the
extract; the slot.log sha256 binds the extract to the full alpha
record set in the GHA artifact). Existing banked drafts/bddf_t*.log
are read-only and untouched. Caps frozen, no dispatch, no Lean, no git.
Run ids: t15 lane114_t15.md table (4tail+5..15, 9/12 redispatched);
t16 lane114_t16_dispatch.log (0..31) with shard11 success run
51144986621 (lane115/116; originals 51137130905/51141781788 apt-hung).
"""
import hashlib, io, json, re, subprocess, sys, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"
REPO = "JasonSandoz/goormaghtigh-lean"

T15 = [("4tail", 51127711832), (5, 51127717341), (6, 51127724488),
       (7, 51127733569), (8, 51127745538), (9, 51137987101),
       (10, 51127760394), (11, 51127768664), (12, 51138008003),
       (13, 51127782562), (14, 51127789602), (15, 51127797077)]
T16_RUNS = [51136956686, 51136973575, 51136990329, 51137004840,
            51137022820, 51137039774, 51137055408, 51137070742,
            51137085129, 51137102051, 51137114904, 51144986621,
            51137148356, 51137166941, 51137180466, 51137196387,
            51137213773, 51137230988, 51137246934, 51137260907,
            51137274310, 51137288317, 51137301461, 51137313414,
            51137328894, 51137345772, 51137359698, 51137371503,
            51137386744, 51137401487, 51137415758, 51137426957]
T16 = list(enumerate(T16_RUNS))

PAIRED = re.compile(r"^PAIRED p=(\d+) r=(\d+) e=(\d+) alpha=")
SKIP = re.compile(r"^SKIP p=(\d+) r=(\d+)")


def gh_json(args):
    out = subprocess.run(["gh"] + args, capture_output=True, text=True,
                         check=True).stdout
    return json.loads(out)


def stream_slot_log(artifact_id):
    """gh api zip -> memory -> slot.log bytes only; rest discarded."""
    proc = subprocess.Popen(
        ["gh", "api", f"repos/{REPO}/actions/artifacts/{artifact_id}/zip"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    data, err = proc.communicate()
    if proc.returncode != 0:
        raise RuntimeError(f"artifact {artifact_id} zip stream failed: "
                           f"{err.decode(errors='replace')[:300]}")
    zf = zipfile.ZipFile(io.BytesIO(data))
    names = zf.namelist()
    slot = [n for n in names if n.rsplit("/", 1)[-1] == "slot.log"]
    assert len(slot) == 1, (artifact_id, names[:5])
    return zf.read(slot[0]), len(data), len(names)


def bank_slice(t, shards):
    rec_path = DRAFTS / f"lane118_delta_t{t}_records.txt"
    lines, total, problems = [], 0, []
    with rec_path.open("w") as recf:
        recf.write(f"# lane118_delta t={t} compact PAIRED extracts "
                   f"(shard p r e); alpha in GHA slot.log bound by "
                   f"sha256 in lane118_delta_bank.log\n")
        for shard, run in shards:
            view = gh_json(["run", "view", str(run), "--json",
                            "conclusion,headSha,createdAt,url"])
            arts = gh_json(["api", f"repos/{REPO}/actions/runs/{run}"
                            "/artifacts"])["artifacts"]
            assert len(arts) == 1, (run, len(arts))
            art = arts[0]
            raw, zip_bytes, nfiles = stream_slot_log(art["id"])
            text = raw.decode(errors="replace")
            hdr, result, exit_line = {}, None, "na"
            recs, skips = [], 0
            for line in text.splitlines():
                if line.startswith(("kind:", "target:", "args:", "head:")):
                    k, _, v = line.partition(":")
                    hdr[k.strip()] = v.strip()
                m = PAIRED.match(line)
                if m:
                    recs.append(tuple(int(m.group(i)) for i in (1, 2, 3)))
                elif SKIP.match(line):
                    skips += 1
                elif line.startswith(f"RESULT bddf_t{t}_pairing_gp"):
                    result = line
                elif line.startswith("EXIT:"):
                    exit_line = line.split()[0]
            for p, r, e in recs:
                recf.write(f"{shard} {p} {r} {e}\n")
            total += len(recs)
            ok = (view["conclusion"] == "success" and result is not None
                  and exit_line == "EXIT:0" and skips == 0
                  and hdr.get("kind") == "gp")
            if not ok:
                problems.append(f"t{t}_shard{shard}_run{run}")
            lines.append(
                f"SHARD t={t} shard={shard} run={run} "
                f"conclusion={view['conclusion']} "
                f"run_head={view['headSha']} created={view['createdAt']} "
                f"artifact_id={art['id']} artifact_bytes={art['size_in_bytes']} "
                f"zip_streamed_bytes={zip_bytes} zip_files={nfiles} "
                f"slotlog_bytes={len(raw)} "
                f"slotlog_sha256={hashlib.sha256(raw).hexdigest()} "
                f"kind={hdr.get('kind')} target={hdr.get('target')} "
                f"slot_head={hdr.get('head')} paired={len(recs)} "
                f"skips={skips} exit_line={exit_line} ok={int(ok)}")
            lines.append(f"RESULT_LINE t={t} shard={shard} run={run} | "
                         f"{result}")
            print(lines[-2], flush=True)
    return lines, total, problems


def main():
    all_lines, totals, problems = [], {}, []
    for t, shards in ((15, T15), (16, T16)):
        lines, total, probs = bank_slice(t, shards)
        all_lines += lines
        totals[t] = total
        problems += probs
    summary = (f"RESULT lane118_delta_bank t15_shards_banked=12 "
               f"t15_records_extracted={totals[15]} "
               f"t16_shards_banked=32 t16_records_extracted={totals[16]} "
               f"problems={','.join(problems) or 'none'} "
               f"alpha_in_extract=0 alpha_bound_by_slotlog_sha256=1 "
               f"tmp_written=0 delta_paid=0 closes=0 git=0 lean=0")
    print(summary)
    print("EXIT:0" if not problems else "EXIT:1")
    (DRAFTS / "lane118_delta_bank.log").write_text(
        "\n".join(all_lines + [summary,
                               "EXIT:0" if not problems else "EXIT:1"])
        + "\n")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
