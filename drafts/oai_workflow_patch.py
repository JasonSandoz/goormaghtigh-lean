#!/usr/bin/env python3
"""Scripted OAI patch for .github/workflows/heavy-slot.yml.

Usage: oai_workflow_patch.py [--check|--dry-run|--apply] [path]
Default --dry-run (prints unified diff, writes nothing).
Count-asserted, atomic: any anchor count !=1 -> refuse, no write.
Pin-or-refuse: clone rev + 7 sha256 source pins verified on runner;
acceptance lines tee'd to slot-out/oai.log (uploaded artefact).
oai=false invariant: OAI_LEAN_PATH unset => LEAN_PATH byte-identical.
"""
import difflib, pathlib, sys
REV="d8a83e95f2784780115951f4e26343f0de305676"
PINS=[
 ("7a3d0a46c0c7d3a8402868dbeba7ad1b02c6d2ae244a6f21263ce026ecc01020","OAI/NumberTheory/Beal/Cyclic/Cover.lean"),
 ("ce46f676335b66537c4f83f64feed6fdfa09cf5260a924aa48369f70df6c53a3","OAI/NumberTheory/Beal/Cyclic/Global.lean"),
 ("001fa74527532d9ce47412594d3c0bb537d4ecef4820ee58e16ec1f1275ab656","OAI/NumberTheory/Beal/Cyclic/Local.lean"),
 ("75af588feef213de2d06bacc78b1280598e0db8e388920cc1243d74e7fa46111","OAI/NumberTheory/Beal/Jets.lean"),
 ("87dc03ed000273cd0b98ee63f89e8f1382dfd56927c5a2aec058ad0743e2532f","OAI/NumberTheory/Beal/Jets/Algebra.lean"),
 ("c2673061a6b7f4d0a425c3e41a884663c55f51f4d62f3ae3fc65986477d2e925","OAI/NumberTheory/Beal/Jets/Cast.lean"),
 ("de840a830d066b0d44fffb408ddcfcfa147bfadcfd911693f4049e487d205a30","OAI/NumberTheory/Beal/Jets/Valuation.lean")]
MODS="Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation Jets/Algebra Jets/Cast"
def rep(s,old,new,label):
    n=s.count(old); assert n==1,f"REFUSE {label}: anchor count {n} != 1"
    return s.replace(old,new)
def patch(s):
    assert "inputs.oai" not in s and "Install OAI" not in s,"REFUSE already patched"
    s=rep(s,"# Mathlib d13f23b7, Sage 10.10 (conda-forge).",
            f"# Mathlib d13f23b7, Sage 10.10 (conda-forge), OAI {REV[:8]} (oai=true only).","header")
    s=rep(s,'''      timeout_minutes:
        description: "Job timeout (max 350)"
        required: false
        default: "120"
''','''      timeout_minutes:
        description: "Job timeout (max 350)"
        required: false
        default: "120"
      oai:
        description: "Build OAI 7-module closure (lean only)"
        required: false
        default: "false"
''',"input")
    pins="\n".join(f"          {h}  {p}" for h,p in PINS)
    step=f'''      - name: Install OAI modules
        if: inputs.kind == 'lean' && inputs.oai == 'true'
        run: |
          set -e
          mkdir -p slot-out
          exec > >(tee slot-out/oai.log) 2>&1
          git clone --filter=blob:none https://github.com/openai/math "$HOME/oai-lean"
          git -C "$HOME/oai-lean" checkout {REV}
          cd "$HOME/oai-lean"
          cat > /tmp/oai.sha256 <<'EOF'
{pins}
          EOF
          sha256sum -c /tmp/oai.sha256
          DEPS=$(ls -d "$HOME"/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
          export LEAN_PATH="$HOME/oai-lean:$HOME/mathlib4/.lake/build/lib/lean${{DEPS:+:$DEPS}}"
          for m in {MODS}; do
            src="$HOME/oai-lean/OAI/NumberTheory/Beal/$m.lean"
            echo "building OAI $m"
            timeout 1800 lean -j1 -s65536 -DautoImplicit=false -R . -o "${{src%.lean}}.olean" "$src"
            echo "OAI $m EXIT:0"
          done
          echo "OAI_LEAN_PATH=$HOME/oai-lean" >> "$GITHUB_ENV"
          echo "oai_rev: {REV}"
'''
    s=rep(s,"      - name: Install PARI/GP\n",step+"      - name: Install PARI/GP\n","step")
    s=rep(s,'export LEAN_PATH="$GITHUB_WORKSPACE:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"',
            'export LEAN_PATH="$GITHUB_WORKSPACE${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"',"leanpath")
    for h,_ in PINS: assert s.count(h)==1
    assert s.count("OAI $m EXIT:0")==1 and "slot-out/oai.log" in s
    return s
def main():
    mode="--dry-run"; args=[]
    for a in sys.argv[1:]:
        if a in ("--check","--dry-run","--apply"): mode=a
        else: args.append(a)
    path=pathlib.Path(args[0] if args else ".github/workflows/heavy-slot.yml")
    orig=path.read_text(); new=patch(orig)
    try:
        import yaml; yaml.safe_load(new)
    except ImportError: print("yaml: pyyaml absent, skipped")
    if mode=="--check":
        print(f"RESULT oai_workflow_patch check=1 anchors=4 pins=7 rev={REV} writes=0")
    elif mode=="--dry-run":
        sys.stdout.writelines(difflib.unified_diff(orig.splitlines(True),new.splitlines(True),str(path),str(path)+".patched"))
        print("RESULT oai_workflow_patch dry_run=1 writes=0")
    else:
        tmp=path.with_suffix(".yml.tmp"); tmp.write_text(new); tmp.replace(path)
        print(f"RESULT oai_workflow_patch applied=1 path={path} pins=7 rev={REV}")
if __name__=="__main__": main()
