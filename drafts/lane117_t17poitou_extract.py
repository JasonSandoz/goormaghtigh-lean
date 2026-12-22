import pathlib,re
out=[]
for id,target in [(51148214964,'drafts/lane116_t17_bridge.lean'),(51148230432,'drafts/lane116_t17_axioms.lean'),(51148246381,'drafts/lane116_poitou.lean')]:
    lines=pathlib.Path(f'/tmp/lane117_t17poitou/{id}.log').read_text(errors='replace').splitlines()
    out.append(f'=== run {id} target={target} ===')
    for l in lines:
        # actual (non-script-echo) lines: timestamp then content without ansi colour marker
        if '\x1b[36;1m' in l: continue
        if re.search(r'target ok:|^(slot\tRun slot\t\S+Z )?(kind:|target:|head:|Lean \(version|EXIT:|elapsed_seconds:)|depends on axioms|Process completed with exit code|Maximum resident|Elapsed \(wall',l):
            out.append(re.sub(r'^slot\t[^\t]+\t','',l)[:300])
    out.append('')
slot=pathlib.Path('/tmp/lane117_t17poitou/poitou_slot.log').read_text()
out.append('=== artifact slot.log run 51148246381 (id 17583459885, zip sha256 14b69c65c7a4b6d6084ab962168505df167c7081816ab895e5dd98c8904d787d, slot.log sha256 feff80bed203a1b2d7c92dd7d25a7f49b532010a54f5cd6fc99523ee3c4766fc) ===')
out.append(slot)
pathlib.Path('/home/hatch/workspace/goormaghtigh-lean/drafts/lane117_t17poitou.log').write_text('\n'.join(out))
print('\n'.join(out))
