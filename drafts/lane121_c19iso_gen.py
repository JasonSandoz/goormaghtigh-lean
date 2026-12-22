#!/usr/bin/env python3
"""lane121-8: build lane121_c19iso_exporter_v4.gp =
c19_exporter_port.gp (JSON emit, pinned provenance) + exact patches
A (cert block+toy from c19_selmer_fast_v4.gp) B (Family C exact)
C (witjson certTag) D (RESULT tokens), output redirected to
drafts/lane121_c19iso_export.json. Counted replacements, fail-closed."""
from pathlib import Path
R=Path(__file__).resolve().parent
base=(R/"c19_exporter_port.gp").read_text()
v4=(R/"c19_selmer_fast_v4.gp").read_text()
def rep(s,old,new,n=1):
    c=s.count(old); assert c==n,f"count {c}!={n} for {old[:80]!r}"
    return s.replace(old,new)
# Patch A: exact block lines from v4 between hensel end marker and rowCode comment
a=v4.index("\\\\ exact square test R in"); b=v4.index("\\\\ classify a candidate beta")
block=v4[a:b]
anchor="\\\\ classify a candidate beta"
s=rep(base,anchor,block+anchor)
# Patch B1 famCBreak init
s=rep(s,"reserve=[], depUsed=0, attempts=0, done=0);",
        "reserve=[], depUsed=0, attempts=0, done=0, famCBreak=0);")
# B2 Family C header + remove m>4 skip
s=rep(s,"""  \\\\ ---- Family C: divisor polys m=3..6 (cert cap m<=4 at 2)
  if(#rows<target,
    for(mi=1,4,
      if(done, break);
      my(m=[3,4,5,6][mi]);
      if(p==2 && m>4,
        print("v=2 divisor m=",m,
              " skipped: Hensel cert cap 8^m, quad/m3/m4 first");
        next);""",
"""  \\\\ ---- Family C: divisor polys m=3..6 (p=2 m5/6 exact-only
  \\\\ Route B, no Hensel there; odd p Hensel as before)
  if(#rows<target,
    for(mi=1,4,
      if(done || famCBreak, break);
      my(m=[3,4,5,6][mi]);""")
# B3 loop guards (code/var) - only within Family C: these exact strings occur once each after B2? check counts in gen run
s=rep(s,"""      for(code=0,total-1,
        if(done, break);""",
"""      for(code=0,total-1,
        if(done || famCBreak, break);""")
s=rep(s,"""        for(var=1,4,
          if(done, break);""",
"""        for(var=1,4,
          if(done || famCBreak, break);""")
# B4 cert logic
s=rep(s,"""          if(rc[3]==0, next);
          if(!henselSquareCert(P,R,p),
            uncert++; next);""",
"""          if(rc[3]==0, next);
          my(certTag="Hensel", certOk=0);
          if(p==2 && m>4,
            exactDiagTag=Str("routeb_m",m);
            if(exactTests<EXACTCAP,
              if(exactSquareCert(P,R,p)==1,
                certTag="exact"; exactCertAccepted++; certOk=1,
                uncert++),
              if(#rows<target, exactCapHit=1);
              famCBreak=1; uncert++),
          if(henselSquareCert(P,R,p),
            certOk=1;
            if(p==2 && exactTests<EXACTCAP,
              exactDiagTag="control";
              exactControlTests++;
              if(exactSquareCert(P,R,p)==1,
                exactControlAccepted++)),
            if(p==2,
              exactDiagTag="hensel_fail";
              if(exactTests<EXACTCAP,
                if(exactSquareCert(P,R,p)==1,
                  certTag="exact"; exactCertAccepted++;
                  certOk=1,
                  uncert++),
                if(#rows<target, exactCapHit=1);
                famCBreak=1; uncert++),
              uncert++)));
          if(!certOk,
            if(famCBreak, break, next));""")
s=rep(s,'my(wit=[p,"divpoly",cv]);','my(wit=[p,"divpoly",cv,certTag]);')
s=rep(s,"""      print("v=",p," divpoly m=",m," tried=",tried,
            " normpass=",normpass," uncertifiedIndependent=",
            uncert," accepted=",acc," reserve=",res,
            " span=",#rows,"/",target);""",
"""      print("v=",p," divpoly m=",m," tried=",tried,
            " normpass=",normpass," uncertifiedIndependent=",
            uncert," exactCertAccepted=",exactCertAccepted,
            " exactTests=",exactTests," exactMs=",exactMs,
            " accepted=",acc," reserve=",res,
            " span=",#rows,"/",target);""")
# Patch C witjson certTag branch
s=rep(s,"""  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\\"v\\":", w[1],
        ",\\"family\\":\\"divpoly\\",\\"coeffs\\":", jvec(w[3]),
        ",\\"squareCertificate\\":\\"f mod P square in Q_v[y]/(P), Hensel; exporter-asserted\\"}"),""",
"""  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\\"v\\":", w[1],
        ",\\"family\\":\\"divpoly\\",\\"coeffs\\":", jvec(w[3]),
        ",\\"squareCertificate\\":\\"f mod P square in Q_v[y]/(P), ",
        if(#w>=4 && w[4]=="exact",
          "exact-component ideallog, exporter-asserted",
          "Hensel; exporter-asserted"), "\\"}"),""")
# Patch D RESULT tokens
s=rep(s,'" depUsed=", depUsed, " GRH=1");',
        '" depUsed=", depUsed, " exactCertAccepted=", exactCertAccepted, " exactTests=", exactTests, " exactMs=", exactMs, " exactControlTests=", exactControlTests, " exactControlAccepted=", exactControlAccepted, " exactErrors=", exactErrors, " exactCap=", EXACTCAP, " exactCapHit=", exactCapHit, " GRH=1");')
# Redirect output + self sha (scope copy; never overwrite pinned)
for old,new in [
 ('extern("rm -f drafts/c19_selmer_export.json");','extern("rm -f drafts/lane121_c19iso_export.json");'),
 ('print("c19_exporter_port schemaVersion=2 out=drafts/c19_selmer_export.json");','print("lane121_c19iso_exporter_v4 schemaVersion=2 out=drafts/lane121_c19iso_export.json");'),
 ('sha = externstr("sha256sum drafts/c19_exporter_port.gp")[1];','sha = externstr("sha256sum drafts/lane121_c19iso_exporter_v4.gp")[1];'),
 ('",\\"script\\":\\"drafts/c19_exporter_port.gp\\"','",\\"script\\":\\"drafts/lane121_c19iso_exporter_v4.gp\\"'),
 ('fd = fileopen("drafts/c19_selmer_export.json", "w");','fd = fileopen("drafts/lane121_c19iso_export.json", "w");'),
 ('print("JSON_WRITTEN drafts/c19_selmer_export.json ",','print("JSON_WRITTEN drafts/lane121_c19iso_export.json ",'),
 ('externstr("sha256sum drafts/c19_selmer_export.json")[1]);','externstr("sha256sum drafts/lane121_c19iso_export.json")[1]);'),
]:
    s=rep(s,old,new)
hdr="""\\\\ lane121_c19iso_exporter_v4.gp -- C19 exporter + exactSquareCert.
\\\\ Base c19_exporter_port.gp (JSON emit; pinned JSON provenance)
\\\\ + patches A/B/C/D from c19_selmer_fast_v4.gp / swarm122 sec.2-4.
\\\\ Generated by drafts/lane121_c19iso_gen.py (counted replacements).
\\\\ Exact cap env C19V4_EXACT_CAP DEFAULT 120; cap400 = separate
\\\\ Jason decision, NOT authorised by t17 cap400. Toy C19V4_TOY=1.
\\\\ Output drafts/lane121_c19iso_export.json (pinned never overwritten).
\\\\ Ceilings: isoUsed=1 kerDimUpper=7 s in {5,6} span5/6 GRH=1 closes=0.
"""
s=hdr+s
out=R/"lane121_c19iso_exporter_v4.gp"; out.write_text(s)
import hashlib
print(f"RESULT lane121_c19iso_gen lines={len(s.splitlines())} sha256={hashlib.sha256(s.encode()).hexdigest()} block_lines={len(block.splitlines())}")
