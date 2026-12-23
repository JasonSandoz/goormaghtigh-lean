#!/usr/bin/env python3
"""lane130-7: generate 5-field closed_small_t shrink shard from
lane129_9 (stale 6-field) by exact replacements; mirror checks.
No Lean run."""
import pathlib, re, sys
R = pathlib.Path(__file__).resolve().parent.parent
src = (R/"drafts/lane129_9_assembly.lean").read_text()
bridge = (R/"h2_spectral_bridge_full.lean").read_text()
fails=[]
def chk(name, cond):
    print(("PASS " if cond else "FAIL ")+name)
    if not cond: fails.append(name)

# 1. BridgeInputs field parse (canonical, ba7e9c1)
m = re.search(r"structure BridgeInputs where(.*?)\n/-!", bridge, re.S)
fields = re.findall(r"^  (\w+) :", m.group(1), re.M)
print("bridge_fields=", fields)
chk("fields5_exact", fields==["hg","pronic_large_t","closed_small_t","curve_A","curve_B"])
chk("closed_small_assembly_discharged_in_bridge",
    "theorem closed_small_assembly_of_rawSol" in bridge)
chk("no_rawSol_uses_pronic_and_closed_small_t",
    "H.pronic_large_t s hpronic" in bridge and "H.closed_small_t s hsmall h4 ht5" in bridge)

# 2. finite kill mirror: 524 bases x t in {3,4,5}, primes list
primes=[11,17,23,53,67,79,83]
def geom(y,p,n):
    g=0
    for i in range(n): g=(g+pow(y,i,p))%p
    return g
uncovered=[]; counts={p:0 for p in primes}
for k in range(524):
    y=2004+4*k
    assert 2000<y<=4096 and y%4==0
    for t in (3,4,5):
        hit=None
        for p in primes:
            bad={(r*r+3)%p for r in range(p)}
            if (4*geom(y,p,2*t))%p not in bad: hit=p; break
        if hit is None: uncovered.append((y,t))
        else: counts[hit]+=1
print("cases=1572 uncovered=",len(uncovered),"first_kill=",counts)
chk("finite_kill_1572_uncovered0", not uncovered and sum(counts.values())==1572)
# mutation: drop each prime must uncover >0 (load-bearing)
for p in primes:
    rest=[q for q in primes if q!=p]; u=0
    for k in range(524):
        y=2004+4*k
        for t in (3,4,5):
            if all((4*geom(y,q,2*t))%q in {(r*r+3)%q for r in range(q)} for q in rest): u+=1
    print(f"mutation_drop_{p}_uncovered={u}")
    chk(f"mutation_drop_{p}", u>0)

# 3. transform lane129_9 -> lane130_7 shard (exact anchors)
out=src
repls=[
 ("# lane129-9 assembly: shrink `BridgeInputs.closed_small_t` domain",
  "# lane130-7 pronic/small: shrink `BridgeInputs.closed_small_t` (5-field)"),
 ("Audit (detail `drafts/lane129_9_assembly.md`): of the three",
  "Supersedes stale `drafts/lane129_9_assembly.lean` (6-field\n`BridgeInputsShrunk` incl. now-discharged `closed_small_assembly`,\nwhich no longer typechecks against ba7e9c1 BridgeInputs).\nAudit (detail `drafts/lane129_9_assembly.md`): of the three"),
 ("`drafts/lane129_9_assembly.py`.", "`drafts/lane130_7_pronic_small.py`."),
 ("the field count: `BridgeInputsShrunk` still has 6 fields, five\nverbatim and `closed_small_t_shrunk`",
  "the field count: `BridgeInputsShrunk` still has 5 fields, four\nverbatim and `closed_small_t_shrunk`"),
 ("namespace Lane129Assembly","namespace Lane1307PronicSmall"),
 ("""/-- The six `BridgeInputs` fields with `closed_small_t` shrunk to
`4096 < y` and `y % 12 ∈ {0, 8}`; the other five types are
verbatim from the canonical bridge.  Field count is still 6:
this is a domain shrink, not a discharge. -/""",
  """/-- The five `BridgeInputs` fields (ba7e9c1) with
`closed_small_t` shrunk to `4096 < y` and `y % 12 ∈ {0, 8}`;
the other four types are verbatim from the canonical bridge.
Field count is still 5: domain shrink, not a discharge. -/"""),
 ("""  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
""",""),
 ("  closed_small_assembly := H.closed_small_assembly\n",""),
 ("all six fields (one shrunk)","all five fields (one shrunk)"),
 ("end Lane129Assembly","end Lane1307PronicSmall"),
]
for a,b in repls:
    chk(f"anchor:{a[:40]!r}", out.count(a)==1)
    out=out.replace(a,b)
chk("no_closed_small_assembly_token", "closed_small_assembly" not in out.split("-/")[0].split("Supersedes")[1] if False else out.count("closed_small_assembly :")==0 and "H.closed_small_assembly" not in out)
chk("no_sorry_admit_native", not re.search(r"\b(sorry|admit|native_decide)\b", out))
shrunk=re.findall(r"^  (\w+) :", re.search(r"structure BridgeInputsShrunk where(.*?)\n\n", out, re.S).group(1), re.M)
print("shrunk_fields=",shrunk)
chk("shrunk5_exact", shrunk==["hg","pronic_large_t","closed_small_t_shrunk","curve_A","curve_B"])
# verbatim field types vs bridge (hg/pronic/curve_A/curve_B lines)
for tok in ["hg : Global Shape.Local",
 "pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →",
 "curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →",
 "82 / 10 ≤ Real.log s.y →"]:
    chk(f"verbatim:{tok[:30]}", tok in out and tok in bridge)
chk("axioms_x3", out.count("#print axioms")==3)
(R/"drafts/lane130_7_pronic_small.lean").write_text(out)
print("wrote drafts/lane130_7_pronic_small.lean bytes=",len(out))

# 4. dep closure of bridge (repo-local imports, recursive)
def imports(f):
    return re.findall(r"^import (\S+)$", (R/f).read_text(), re.M)
seen=[]; stack=["h2_spectral_bridge_full.lean"]
while stack:
    f=stack.pop()
    if f in seen: continue
    seen.append(f)
    for imp in imports(f):
        cand=imp+".lean"
        if (R/cand).exists(): stack.append(cand)
        elif (R/"drafts"/cand).exists(): stack.append("drafts/"+cand)
print("bridge_repo_closure=",sorted(seen))
card="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean".split()
chk("card18_covers_closure", set(seen)<=set(card))
chk("card_all_exist", all((R/c).exists() for c in card))
print("card_extra_vs_closure=",sorted(set(card)-set(seen)))
print("RESULT lane130_7 mirror", "FAIL "+str(fails) if fails else "PASS")
sys.exit(1 if fails else 0)
