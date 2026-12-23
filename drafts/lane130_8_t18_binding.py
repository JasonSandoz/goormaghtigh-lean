#!/usr/bin/env python3
"""lane130-8 t18 binding: exact mirror + set_option/doc-trap audit +
chunked-fallback statement audit. No Lean run. EXIT:0 iff all pass."""
import re, sys
R = "drafts/"
def read(f): return open(R+f).read()
def lit(src, name):
    m = re.search(rf"def {name} : List \(List Bool\) :=\s*(\[.*?\n  \])", src, re.S)
    assert m, name
    return [[b == "true" for b in row.split(", ")]
            for row in re.findall(r"\[((?:true|false)(?:, (?:true|false))*)\]", m.group(1))]

a3, merged, s1c, bind = (read(f) for f in
    ["lane123_8_t18bridge.lean","lane125_6_t18.lean",
     "lane127_4_t18.lean","lane129_6_t18.lean"])
sigma, gamma = lit(a3,"sigmaCols18"), lit(a3,"gammaCoords18Enlarged")
pi_chunks = [lit(merged,f"pi18_{k}") for k in range(8)]
im_chunks = [lit(merged,f"im18_{k}") for k in range(8)]
assert (len(sigma),len(sigma[0]),len(gamma),len(gamma[0])) == (11,37,11,11)
assert all(len(c)==256 and all(len(r)==37 for r in c) for c in pi_chunks+im_chunks)
pi_tree = [r for c in pi_chunks for r in c]
im_tree = [r for c in im_chunks for r in c]
# tree defs are exactly the chunk concatenations (source text)
for d,ch in [("pi2Gamma18EnlargedTree","pi"),("imSigma18Tree","im")]:
    assert f"(({ch}18_0 ++ {ch}18_1) ++ ({ch}18_2 ++ {ch}18_3))" in merged, d

def all_coeffs(n):
    return [[]] if n==0 else [ [b]+c for c in all_coeffs(n-1) for b in (False,True)]
def combo(cols, coeffs):
    acc=[False]*len(cols[0])
    for col,b in zip(cols,coeffs):
        if b: acc=[x^y for x,y in zip(acc,col)]
    return acc
coeffs = all_coeffs(11); assert len(coeffs)==2048
pi_enum=[combo(sigma,combo(gamma,c)) for c in coeffs]
im_enum=[combo(sigma,c) for c in coeffs]
T=lambda rows:{tuple(r) for r in rows}
assert T(pi_enum)==T(pi_tree) and T(im_enum)==T(im_tree)==T(pi_tree)
assert len(T(pi_tree))==2048  # nodup mirror; span/cond1 mirrors:
assert len(T(im_enum))==2048 and tuple(combo(sigma,[False]*11)) in T(im_enum)
assert sum(1 for c in coeffs if combo(sigma,c)==[False]*37)==1  # ker={0}

# Chunked fallback mirror: reverse 8x256 (chunk rows in enum),
# forward 8x256 coeff-index blocks (enum rows in tree).
rev = sum(all(tuple(r) in T(pi_enum) for r in c) and
          all(tuple(r) in T(im_enum) for r in c2)
          for c,c2 in zip(pi_chunks,im_chunks))
fwd = sum(all(tuple(r) in T(pi_tree) for r in pi_enum[256*k:256*(k+1)]) and
          all(tuple(r) in T(im_tree) for r in im_enum[256*k:256*(k+1)])
          for k in range(8))
assert (rev,fwd)==(8,8), (rev,fwd)
# index blocks = last-3-coordinate patterns (head fastest in allCoeffs:
# (allCoeffs n).flatMap fun c => [false::c, true::c])
for k in range(8):
    pat=[bool(k&1),bool(k&2),bool(k&4)]
    assert coeffs[256*k:256*(k+1)]==[c+pat for c in all_coeffs(8)], k
# decide-work model: outer x avg inner scan position (exact positions)
def scan_work(outer, inner):
    pos={tuple(r):i+1 for i,r in enumerate(inner)}
    return sum(pos[tuple(r)] for r in outer)
w_full = scan_work(pi_enum,pi_tree)+scan_work(pi_tree,pi_enum) \
       + scan_work(im_enum,im_tree)+scan_work(im_tree,im_enum)
w_chunk_max = max(
    [scan_work(pi_enum[256*k:256*(k+1)],pi_tree) for k in range(8)] +
    [scan_work(c,pi_enum) for c in pi_chunks] +
    [scan_work(im_enum[256*k:256*(k+1)],im_tree) for k in range(8)] +
    [scan_work(c,im_enum) for c in im_chunks])

# set_option placement / doc-comment trap audit over the chain:
# trap = set_option between a /-- -/ doc comment and its declaration,
# or after the first declaration it must protect. Require: exactly the
# recorded top-level placement, before first theorem/def it guards
# (lane126_4 abstract: no literal/decide, none needed).
chain = {"lane123_8_t18bridge.lean":a3,"lane125_6_t18.lean":merged,
         "lane127_4_t18.lean":s1c,"lane129_6_t18.lean":bind}
for f,src in chain.items():
    lines=src.splitlines()
    so=[i for i,l in enumerate(lines) if l.startswith("set_option maxRecDepth 10000")]
    assert len(so)==1, (f,so)
    # doc trap = a /-- -/ doc comment opened before set_option and not
    # yet attached to a declaration (set_option would orphan/error it).
    # A plain /- -/ header block ending above set_option is fine.
    head="\n".join(lines[:so[0]])
    assert head.count("/--") == 0, (f,"doc comment before set_option")
    decls=[i for i,l in enumerate(lines) if re.match(r"(theorem|def) ",l)]
    assert so[0] < decls[0], (f,"set_option after first decl")
# fallback names must not collide with anything already in tree chain
for k in range(8):
    for nm in [f"piChunk{k}_subset_piEnum",f"imChunk{k}_subset_imEnum",
               f"piEnumBlock{k}_subset_piTree",f"imEnumBlock{k}_subset_imTree"]:
        assert nm not in merged+bind+s1c, nm
print(f"RESULT lane130_8_t18_binding mirror=pi+im_set_eq_2048of2048 "
      f"chunks_rev={rev}/8 fwd={fwd}/8 ker_sigma=1 span_image=2048 "
      f"decide_scan_work_full={w_full} chunk_max={w_chunk_max} "
      f"set_option_chain=4of4_top_level_no_doc_trap lean_NOT_RUN "
      f"closes=0 delta_paid=t9_only EXIT:0")
