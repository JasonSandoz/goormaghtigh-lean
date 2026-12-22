#!/usr/bin/env python3
"""lane123-8: verify A3 shard data + defs verbatim vs cond1 shard."""
import hashlib, re, sys
src = open('drafts/swarm121_t18_cond1.lean').read()
out = open('drafts/lane123_8_t18bridge.lean').read()
def parse(name, text):
    m = re.search(r'def ' + name + r'[^=]*:=\s*\[(.*?)\n  \]', text, re.S)
    rows = re.findall(r'\[([^\]]*)\]', m.group(1))
    return [[x.strip() == 'true' for x in r.split(',')] for r in rows]
s, g = parse('sigmaCols18', out), parse('gammaCoords18Enlarged', out)
assert len(s) == 11 and all(len(r) == 37 for r in s)
assert len(g) == 11 and all(len(r) == 11 for r in g)
assert s == parse('sigmaCols18', src) and g == parse('gammaCoords18Enlarged', src)
body = out.split('theorem shape_t18_enlarged_core')[0]
body = body[body.find('namespace GoormaghtighH2StollCond2'):]
assert body in src, "defs not verbatim slice of cond1 shard"
assert 'sorry' not in out and 'native_decide' not in out
assert len(re.findall(r'^theorem ', out, re.M)) == 1
print(f"bytes={len(out)} sha256={hashlib.sha256(out.encode()).hexdigest()}")
print("RESULT lane123_8_t18bridge_a3_verify sigma=11x37 gamma=11x11 defs_verbatim=1 theorems=1 EXIT:0")
