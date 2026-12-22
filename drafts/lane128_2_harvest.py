#!/usr/bin/env python3
"""lane128_2 assembly harvest: parse slot artifacts under lane128_2_slot/.

Reads run<id>/{oai,repo-deps,slot}.log (slot.log only if deps stage
passed), recomputes EXIT/error/axiom/sorryAx counts, writes
lane128_2_harvest.{md,log}. No Lean, no dispatch, no commit.
Usage: python3 drafts/lane128_2_harvest.py [run_id ...]
Default: every run* dir present, sorted.
"""
import collections, hashlib, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SLOT = ROOT / "drafts" / "lane128_2_slot"
DEPS = ("h2_t20_t21_finite h2_t22_y4096_ext h2_y_mod4_eq2_kill "
        "h2_spectral_bridge_full h2_free_kills h2_real_quad_theory1 "
        "h2_small_unit_and_squares h2_zone5_cuts_and_nagell "
        "h2_frontier_62_to_2000_rq h2_closed_small_52 quad_ideal_bridge "
        "hensel_split h2_trackB_engine small_bases_3_4_7 "
        "qadic_aligned_jay h2_trackB_ruleB h2_trackB_helpers "
        "h2_trackB_closed").split()

def parse(run):
    d = SLOT / f"run{run}"
    out = {"run": run}
    for name in ("oai", "repo-deps", "slot"):
        p = d / f"{name}.log"
        out[name] = p.read_text(errors="replace") if p.exists() else None
        out[name + "_sha"] = (hashlib.sha256(p.read_bytes()).hexdigest()[:8]
                              if p.exists() else "-")
    rd = out["repo-deps"] or ""
    out["deps_ok"] = re.findall(r"^REPO_DEP (\S+) EXIT:0$", rd, re.M)
    tim = re.findall(r'Command being timed: "timeout \d+ lean .*? (\S+\.lean)"'
                     r'.*?Elapsed \(wall clock\).*?: ([0-9:.]+)'
                     r'.*?Maximum resident set size \(kbytes\): (\d+)'
                     r'.*?Exit status: (\d+)', rd, re.S)
    out["timing"] = tim
    out["dep_fail"] = [t for t in tim if t[3] != "0"]
    errs = re.findall(r"^(\S+\.lean):(\d+):(\d+): error: (.*)$", rd, re.M)
    out["dep_errs"] = errs
    out["dep_err_by_file"] = collections.Counter(e[0] for e in errs)
    out["dep_err_kind"] = collections.Counter(e[3].split(" (")[0] for e in errs)
    goals = re.findall(r"^⊢ (.*(?:\n {6,}.*)*)$", rd, re.M)
    out["goals"] = len(goals)
    out["goals_if_even"] = sum("if Even" in g for g in goals)
    ax = re.findall(r"'[^']+' (?:depends on axioms: \[([^\]]*)\]|"
                    r"does not depend on any axioms)", rd)
    out["dep_axioms"] = len(ax)
    out["dep_axiom_sets"] = collections.Counter(
        re.sub(r"\s+", " ", a) or "none" for a in ax)
    out["oai_ok"] = len(re.findall(r"^OAI .* EXIT:0$", out["oai"] or "", re.M))
    sl = out["slot"]
    if sl is not None:
        m = re.search(r"^EXIT:(\d+)$", sl, re.M)
        out["slot_exit"] = m.group(1) if m else "?"
        out["target"] = (re.search(r"^target: (.*)$", sl, re.M) or [0, "?"])[1]
        out["head"] = (re.search(r"^head: (\S+)", sl, re.M) or [0, "?"])[1][:7]
        out["slot_errs"] = re.findall(
            r"^(\S+\.lean):(\d+):(\d+): error: (.*)$", sl, re.M)
        sax = re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|"
                         r"does not depend on any axioms)", sl)
        # slot.log body is duplicated by workflow; dedupe by name
        seen = {}
        for name_, axs in sax:
            seen[name_] = re.sub(r"\s+", " ", axs) or "none"
        out["slot_axioms"] = seen
        out["elapsed"] = (re.search(r"^elapsed_seconds: (\d+)$", sl, re.M)
                          or [0, "?"])[1]
    out["sorryAx"] = sum((out[k] or "").count("sorryAx")
                         for k in ("repo-deps", "slot"))
    out["result_lines"] = sum(len(re.findall(r"^RESULT", out[k] or "", re.M))
                              for k in ("oai", "repo-deps", "slot"))
    return out

def main():
    runs = sys.argv[1:] or sorted(
        p.name[3:] for p in SLOT.glob("run[0-9]*") if p.is_dir())
    parsed = [parse(r) for r in runs]
    lines, log = [], []
    for o in parsed:
        fail = o["dep_fail"][0] if o["dep_fail"] else None
        slot = (f"target {o.get('target','?')} EXIT:{o.get('slot_exit','-')}"
                if o["slot"] is not None else "target never ran (no slot.log)")
        lines.append(
            f"- run {o['run']}: OAI {o['oai_ok']}/7 EXIT:0; deps "
            f"{len(o['deps_ok'])}/18 EXIT:0"
            + (f", dep{len(o['deps_ok'])+1} {fail[0]} EXIT:{fail[3]} "
               f"({fail[1]}, maxRSS {fail[2]}kB)" if fail else "")
            + f"; {slot}; dep errors {len(o['dep_errs'])} "
              f"{dict(o['dep_err_by_file'])} kinds={dict(o['dep_err_kind'])}; "
              f"goals {o['goals']} (if-Even {o['goals_if_even']}); "
              f"dep axiom lines {o['dep_axioms']} "
              f"{dict(o['dep_axiom_sets'])}; sorryAx={o['sorryAx']}; "
              f"RESULT lines={o['result_lines']}; "
              f"sha8 repo-deps={o['repo-deps_sha']} oai={o['oai_sha']} "
              f"slot={o['slot_sha']}")
        if o["slot"] is not None:
            lines.append(f"  slot head={o['head']} elapsed={o['elapsed']}s "
                         f"errors={len(o['slot_errs'])} "
                         f"axioms={o['slot_axioms']}")
            for e in o["slot_errs"][:10]:
                lines.append(f"  slot error {e[0]}:{e[1]}:{e[2]} {e[3]}")
        log.append(lines[-1] if o["slot"] is None else lines[-2])
    body = "\n".join(lines)
    (ROOT / "drafts" / "lane128_2_harvest_body.txt").write_text(body + "\n")
    print(body)

if __name__ == "__main__":
    main()
