#!/usr/bin/env python3
"""lane116: generate GP exact-verify script for t16 shard11 from
drafts/lane116_t16_tmp/shard11.log, same check() semantics as lane115
/tmp/lane115_t16/verify_*.gp (isprime, g(r)=0 mod p, alpha integral
via nfalgtobasis denominator 1, alpha in (p,z-r), |norm alpha|=p).
Alpha Mod(..., x^31+...+4) rewritten Mod(...,g)."""
import re, sys
src, dst = "drafts/lane116_t16_tmp/shard11.log", "drafts/lane116_t16_tmp/verify11.gp"
head = """default(parisize,2000000000);
g=x^31+4*sum(i=0,30,x^i);
nf=nfinit(g);
cnt=0; ok=0; bad=0;
check(p,r,a)={
 cnt++;
 my(v=subst(lift(a),x,r));
 my(basis=nfalgtobasis(nf,a));
 my(integ=(denominator(basis)==1));
 my(good=isprime(p) && subst(g,x,r)%p==0 && integ && denominator(v)%p!=0 && numerator(v)%p==0 && abs(norm(a))==p);
 if(good,ok++,bad++;print("BAD p=",p," r=",r," integ=",integ," v=",v," norm=",norm(a)));
};
"""
pat = re.compile(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=(Mod\(.*), x\^31 \+ 4\*x\^30.*\)$")
n = 0
with open(dst, "w") as out:
    out.write(head)
    for line in open(src):
        if not line.startswith("PAIRED "):
            continue
        mm = pat.match(line.strip())
        assert mm, line[:200]
        out.write(f"check({mm.group(1)},{mm.group(2)},{mm.group(3)},g));\n")
        n += 1
    out.write('print("RESULT lane116_gpverify_shard11 cnt=",cnt," ok=",ok," bad=",bad);\nquit;\n')
print(f"generated {dst} checks={n}")
