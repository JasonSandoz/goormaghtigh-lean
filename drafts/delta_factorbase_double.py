#!/usr/bin/env python3
"""Delta factor-base doubling probe (design + gated runner). DELTA ONLY.

Purpose (Jason paste 2026-12-21 §4 detection protocol): before heavy
certification, re-run bnfinit with factor-base constant c1 scaled
2x/4x/8x. A missing 2-class of moderate norm shows as a jump in
computed class number h~ or a drop in regulator R~ (h~*R~ is the
analytic invariant: missing generators I_gen>=8 would force
I_rel*I_unit>=8 to keep h~R~/(hR)~1). Stability across doublings is
EVIDENCE ONLY: it pays delta_class=0 for nobody, GRH label stays.

PARI semantics (docs, verified 2026-12-21): bnfinit(P,flag,tech),
tech=[c1,c2,...], 0<=c1<=c2, B_i=c_i*(log|dK|)^2, S(B1) factor base
for tentative Cl, S(B2) checked to lie in span S(B1). Defaults are
chosen GRH-correct in current PARI (older default c1=c2=0.3, Bach
rigorous c2=12); exact default c1 is NOT exposed, so rung 0 is
tech=[] (whatever exporter used) and explicit rungs are absolute
c1=c2 in {0.6,1.2,2.4} (2x/4x/8x the historical 0.3). If a future
PARI default exceeds 2.4 the explicit rungs are weaker than baseline
-- comparison still valid (any rung disagreeing is a finding), but
'stable' then only certifies stability up to max(default,2.4).
Record gp version in every RESULT so this is auditable.

Fields: t9/t12 first (B=2 tightest), then any t in table.
g=x^(2t-1)+4*sum(i=0,2t-2,x^i), deg 2t-1, sig (1,t-1).
Expected baseline (provenance assert, abort rung if violated at
rung0): clgp=2 at t9, 1 at t>=6; #fu=t-1. Later rungs REPORT clgp,
never assert it (a jump is the signal we are probing for).

Frozen caps (no CLI/env override): per-rung GP cap 600s t9,
900s t12, 900s other t; 4 rungs sequential in one slot.
Expiry EXIT:124 = record rung reached, no cap raise, verdict
INCONCLUSIVE. Missing RESULT at any rung = failure (GP exits 0 on
syntax error / missing file; false-green rule).

Run gate: production refuses unless env DELTA_FB_AUTHORIZED=1
(main dispatch after Jason go). Toy: --toy runs t3 all rungs cap60
each, light, no gate. --self-test: parser/verdict mutations, no GP.
--emit-gp PATH: write GP rung script (refuse-overwrite).
--print: exact GHA dispatch command.

Acceptance: slot.log EXIT:0 + one GP RESULT per rung +
final RESULT delta_factorbase_double verdict=STABLE|JUMP|INCONCLUSIVE
hR_ratio_max=... clgp_seq=... delta_paid=0 grh=1.
STABLE never quoted as delta_class<=B proof.
"""
import json, math, os, re, shutil, subprocess, sys
from pathlib import Path

# t: (honest B from kerDimUpper, expected clgp, per-rung cap s)
FIELDS = {9:(2,2,600),10:(5,1,900),11:(4,1,900),12:(2,1,900),
          13:(8,1,900),14:(5,1,900),15:(7,1,900),16:(8,1,900),
          17:(7,1,900),18:(4,1,900),19:(9,1,900)}
RUNGS = [0.0, 0.6, 1.2, 2.4]  # 0.0 = tech=[] default baseline
TOY_T, TOY_CAP = 3, 60

GP = r'''\\ delta factor-base rung: env T, C (0=default tech, else c1=c2=C)
default(parisize,2000000000);
main()={my(t=eval(getenv("T")),c=eval(getenv("C")),t0=getwalltime());print("START delta_fb t=",t," c=",getenv("C")," gp=",version());my(g=x^(2*t-1)+4*sum(i=0,2*t-2,x^i));my(bnf=if(c==0,bnfinit(g,1),bnfinit(g,1,[c,c])));print("RESULT delta_fb_rung t=",t," c=",getenv("C")," clgp=",bnf.clgp[1]," cyc=",bnf.cyc," fu=",#bnf.fu," reg=",bnf.reg," hR=",bnf.clgp[1]*bnf.reg," ms=",getwalltime()-t0)};
main();
quit;
'''

RUNG_RE = re.compile(
    r"RESULT delta_fb_rung t=(\d+) c=([\d.]+) clgp=(\d+) cyc=\[([^\]]*)\] "
    r"fu=(\d+) reg=([\d.eE+-]+) hR=([\d.eE+-]+) ms=(\d+)")

def parse_rungs(text):
    out = []
    for m in RUNG_RE.finditer(text):
        out.append(dict(t=int(m.group(1)), c=float(m.group(2)),
                        clgp=int(m.group(3)),
                        cyc=[int(x) for x in m.group(4).split(",") if x.strip()],
                        fu=int(m.group(5)), reg=float(m.group(6)),
                        hR=float(m.group(7)), ms=int(m.group(8))))
    return out

def verdict(rungs, t):
    """STABLE / JUMP / INCONCLUSIVE. hR invariant tol 1e-3 relative
    (regulator printed ~28 digits; analytic product must match)."""
    if len(rungs) < len(RUNGS):
        return "INCONCLUSIVE", float("nan")
    base = rungs[0]
    exp_clgp = FIELDS.get(t, (None, None, None))[1]
    if exp_clgp is not None and base["clgp"] != exp_clgp:
        return "INCONCLUSIVE", float("nan")  # provenance drift, not a jump claim
    if any(r["fu"] != t - 1 for r in rungs):
        return "INCONCLUSIVE", float("nan")
    ratio = max(abs(r["hR"] / base["hR"] - 1.0) for r in rungs)
    clgps = [r["clgp"] for r in rungs]
    # jump: class number changes at any rung, or hR invariant breaks
    # (regulator drop without h jump = missing units/relations signal)
    if len(set(clgps)) > 1 or ratio > 1e-3:
        return "JUMP", ratio
    return "STABLE", ratio

def find_gp():
    for cand in (shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")):
        if cand and Path(cand).exists():
            return cand
    return None

def run_rungs(t, cap, gp_path):
    gp = find_gp()
    if not gp:
        print("RESULT delta_factorbase_double verdict=INCONCLUSIVE fail=no_gp delta_paid=0")
        return 2
    tmp = Path("/tmp/delta_fb_rung.gp")
    tmp.write_text(GP)
    all_text, rungs = "", []
    for c in RUNGS:
        env = dict(os.environ, T=str(t), C=str(c))
        try:
            p = subprocess.run(["timeout", str(cap), gp, "-q", str(tmp)],
                               capture_output=True, text=True, env=env,
                               stdin=subprocess.DEVNULL)
            out, rc = p.stdout + p.stderr, p.returncode
        except Exception as e:  # noqa
            out, rc = str(e), -1
        print(out, end="" if out.endswith("\n") else "\n", flush=True)
        all_text += out
        got = parse_rungs(out)
        if rc == 124:
            print(f"RESULT delta_factorbase_double t={t} verdict=INCONCLUSIVE "
                  f"expiry_rung_c={c} cap={cap} delta_paid=0 grh=1")
            return 124
        if rc != 0 or len(got) != 1:
            print(f"RESULT delta_factorbase_double t={t} verdict=INCONCLUSIVE "
                  f"fail=rung_c{c}_rc{rc}_results{len(got)} delta_paid=0 grh=1")
            return 4
        rungs += got
    v, ratio = verdict(rungs, t)
    B = FIELDS.get(t, ("na",))[0]
    print(f"RESULT delta_factorbase_double t={t} B={B} verdict={v} "
          f"clgp_seq={','.join(str(r['clgp']) for r in rungs)} "
          f"hR_ratio_max={ratio:.3g} rungs={len(rungs)} "
          f"delta_paid=0 grh=1 evidence_only=1")
    return 0 if v != "INCONCLUSIVE" else 4

def self_test():
    def rung(c, clgp, reg, fu=8, t=9):
        return (f"RESULT delta_fb_rung t={t} c={c} clgp={clgp} cyc=[2] "
                f"fu={fu} reg={reg} hR={clgp*reg} ms=1000")
    stable = parse_rungs("\n".join(rung(c, 2, 10.0) for c in RUNGS))
    jump_h = parse_rungs("\n".join([rung(0.0,2,10.0), rung(0.6,2,10.0),
                                    rung(1.2,16,1.25), rung(2.4,16,1.25)]))
    jump_r = parse_rungs("\n".join([rung(0.0,2,10.0), rung(0.6,2,10.0),
                                    rung(1.2,2,5.0), rung(2.4,2,5.0)]))
    short = stable[:3]
    drift = parse_rungs("\n".join(rung(c, 4, 5.0) for c in RUNGS))
    checks = {
        "stable": verdict(stable, 9)[0] == "STABLE",
        "jump_h": verdict(jump_h, 9)[0] == "JUMP",
        "jump_reg_drop": verdict(jump_r, 9)[0] == "JUMP",
        "short_inconclusive": verdict(short, 9)[0] == "INCONCLUSIVE",
        "baseline_drift_inconclusive": verdict(drift, 9)[0] == "INCONCLUSIVE",
        "parse_count": len(stable) == 4 and stable[0]["cyc"] == [2],
        "gp_one_line_main": GP.count("main()=") == 1 and GP.rstrip().endswith("quit;"),
        "caps_frozen": FIELDS[9][2] == 600 and FIELDS[12][2] == 900,
        "rungs_doubling": RUNGS[1:] == [0.6, 1.2, 2.4],
    }
    ok = all(checks.values())
    print(f"RESULT delta_factorbase_double self_test={int(ok)} "
          f"checks={','.join(k for k, v in checks.items() if v)} "
          f"failed={','.join(k for k, v in checks.items() if not v) or 'none'} "
          f"delta_paid=0")
    return 0 if ok else 1

def main(argv):
    if "--self-test" in argv:
        return self_test()
    if "--emit-gp" in argv:
        p = Path(argv[argv.index("--emit-gp") + 1])
        if p.exists():
            print(f"RESULT delta_factorbase_double fail=emit_exists_{p}"); return 2
        p.write_text(GP); print(f"RESULT delta_factorbase_double emitted={p}"); return 0
    if "--print" in argv:
        for t in (9, 12):
            print(f"gh workflow run heavy-slot.yml --ref "
                  f"Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python "
                  f"-f target=drafts/delta_factorbase_double.py "
                  f"-f args=\"--run-slot --t {t}\" "
                  f"-f env=\"DELTA_FB_AUTHORIZED=1\" "
                  f"-f inner_timeout_seconds={4*FIELDS[t][2]+300} -f timeout_minutes=90")
        print("RESULT delta_factorbase_double mode=print delta_paid=0")
        return 0
    if "--toy" in argv:
        return run_rungs(TOY_T, TOY_CAP, None)
    if "--run-slot" in argv:
        t = int(argv[argv.index("--t") + 1]) if "--t" in argv else 9
        if t not in FIELDS:
            print(f"RESULT delta_factorbase_double fail=bad_t{t}"); return 2
        if os.environ.get("DELTA_FB_AUTHORIZED") != "1":
            print("RESULT delta_factorbase_double fail=not_authorized "
                  "gate=DELTA_FB_AUTHORIZED delta_paid=0"); return 2
        return run_rungs(t, FIELDS[t][2], None)
    print(__doc__.split("Acceptance:")[0][-800:])
    print("RESULT delta_factorbase_double mode=help delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
