import pathlib, re, sys, json
# usage: make_exporter.py t amb Sjson targetsjson normtestjson out
#          [--schema2 [--certify-mode 0|1|2]
#                     [--certify-result N --certify-log PATH]
#                     [--branch NAME] [--expected-ker N]]
# Default (no --schema2): legacy t{t}-selmer-fast-v1 JSON, GRH=1,
# certify skipped (separate capped step, merged by hand -- the
# t4/t5 friction this mode removes).
# --schema2: generic schema-v2 JSON for
# drafts/generic_selmer_verifier.py (schemaVersion=2, branch,
# expectedKerDim/fakeDim/kerPsiDim/selmerDim/rankBound, no "rank",
# modelBadPrimes/omittedModelBadPrimes, fieldDisc string,
# betaSpanDims/isotropyChecks dicts, general-ker kernelCert +
# leftKernelBasis + d0Coords, minimalS, family witnesses with
# verifier-shaped squareCertificate text). Requires square M,
# S sorted with S[0]=2, targets[0]=t-1, and the ambient formula
# amb = t+1+sum_{odd v}(targets[v]+1); generation fails loudly
# otherwise rather than emitting an unverifiable export.
# Certify fields (provenance.certifyMode/certifyResult, flags
# CERTIFIED / CERTIFIED-QUOTIENT / GRH-CONDITIONAL built in GP
# from the actual result, general-exporter vocabulary):
#   mode 0 (default): no certify, result 0, GRH-CONDITIONAL.
#   mode 1/2, no --certify-result: bnfcertify(bnf,1)/(bnf) runs
#     IN-SCRIPT in the tail (after M/sigma, before JSON; a hang
#     loses the export, so only where certify is known cheap /
#     the CAS slot is capped for it -- t4/t5 full certify is
#     milliseconds in their logs, larger t is a Jason decision).
#   --certify-result N --certify-log PATH: merge a separate
#     capped certify run; log path is embedded in provenance +
#     flags. Result without a log pointer is refused (no
#     hand-upgrade). Mode 2 + result 1 = full CERTIFIED;
#     result 1 at mode 0/1 = CERTIFIED-QUOTIENT (units
#     uncertified); any other result = GRH-CONDITIONAL.
# --expected-ker is exported, never asserted in GP (verifier
# --canonical requires it to equal kerDim; mismatch exports and
# fails verification loudly, preserving the diagnosis export).
# Generates a fast Selmer exporter from drafts/t8_selmer_fast.gp.
# Parametrised (t4/t5 hand-patch friction, now done here so
# regeneration cannot silently overwrite it): header, fail label,
# coeffrow degree, fastJson place labels/count (keyed by the actual
# primes in S, nv places), stale print/comment constants, and the
# tail gate+JSON block (file write + RESULT tokens; kerDim reported,
# never asserted). Per-curve predicted-field asserts (e.g. t5
# index/disc/dec counts) are NOT generated: they are curve-specific
# predictions, add them in the brief/spec, not by hand-patching the
# generated file.
if len(sys.argv) < 7:
    print(__doc__ or "usage: make_exporter.py t amb Sjson targetsjson "
          "normtestjson out [--schema2 ...] (see header comment)",
          file=sys.stderr)
    raise SystemExit(2)
t = int(sys.argv[1]); amb = int(sys.argv[2]); S = json.loads(sys.argv[3])
targets = json.loads(sys.argv[4]); norm = json.loads(sys.argv[5]); out = sys.argv[6]
schema = 1; cert_mode = 0; cert_result = None; cert_log = None
branch = "unspecified"; expected_ker = None
opts = sys.argv[7:]; oi = 0
while oi < len(opts):
    a = opts[oi]
    if a == "--schema2":
        schema = 2; oi += 1; continue
    if a not in ("--certify-mode", "--certify-result", "--certify-log",
                 "--branch", "--expected-ker") or oi + 1 >= len(opts):
        print(f"unknown/incomplete option {a!r} (see header comment)",
              file=sys.stderr)
        raise SystemExit(2)
    v = opts[oi + 1]; oi += 2
    if a == "--certify-mode": cert_mode = int(v)
    elif a == "--certify-result": cert_result = int(v)
    elif a == "--certify-log": cert_log = v
    elif a == "--branch": branch = v
    else: expected_ker = int(v)
assert schema in (1, 2) and cert_mode in (0, 1, 2), "schema/certify-mode"
if schema == 1:
    assert cert_mode == 0 and cert_result is None and cert_log is None \
        and branch == "unspecified" and expected_ker is None, \
        "--certify-*/--branch/--expected-ker require --schema2"
assert (cert_result is None) == (cert_log is None), \
    "--certify-result and --certify-log must come together " \
    "(external certify merge needs its log pointer; in-script " \
    "certify is --certify-mode 1|2 with no result)"
assert re.fullmatch(r"[A-Za-z0-9_-]+", branch), "branch label charset"
assert cert_log is None or re.fullmatch(r"[A-Za-z0-9_./-]+", cert_log), \
    "certify-log path charset (embedded verbatim in GP/JSON)"
assert expected_ker is None or expected_ker >= 0, "expected-ker >= 0"
nv = len(S); deg = 2*t - 1; fu = t - 1; piidx = fu + 2
local = sum(targets); normrows = nv + 1; rows = normrows + local
threshold = t - 3
assert len(targets) == nv and len(norm) == nv, "targets/norm must match S"
if schema == 2:
    assert S == sorted(S) and S and S[0] == 2, \
        "schema-v2: descentPrimes sorted, 2 first"
    assert targets[0] == t - 1, "schema-v2: betaSpanDims[2] must be t-1"
    assert rows == amb, \
        f"schema-v2: verifier needs square M, rows={rows} amb={amb}"
    assert amb == t + 1 + sum(tg + 1 for tg in targets[1:]), \
        "schema-v2: amb != t+|S_K| recomputed from targets"
regen_opts = ""
if schema == 2:
    regen_opts = " --schema2"
    if cert_mode: regen_opts += f" --certify-mode {cert_mode}"
    if cert_result is not None:
        regen_opts += f" --certify-result {cert_result} --certify-log {cert_log}"
    if branch != "unspecified": regen_opts += f" --branch {branch}"
    if expected_ker is not None:
        regen_opts += f" --expected-ker {expected_ker}"
script = out
jsonpath = re.sub(r'\.gp$', '.json', out)
if jsonpath == out:
    jsonpath = out + '.json'

def sub1(pat, repl, s, what):
    s2, n = re.subn(pat, repl, s, count=1, flags=re.S)
    assert n == 1, f"template anchor missing: {what}"
    return s2

s = pathlib.Path('drafts/t8_selmer_fast.gp').read_text()
# t8: deg15 amb28 nv5 fu7 pi9 targets[7,5,3,3,4] local22 norm6
s = s.replace('sum(i=1,15,y^i)', f'sum(i=1,{deg},y^i)')
s = re.sub(r'vector\(28, j, \(1-pairing', f'vector({amb}, j, (1-pairing', s)
s = s.replace('matrix(#rows,28,', f'matrix(#rows,{amb},')
s = re.sub(r'vector\(5\)', f'vector({nv})', s)
s = s.replace('for(vi=1, 5,', f'for(vi=1, {nv},')
s = s.replace('vector(28, j,', f'vector({amb}, j,')
s = s.replace('matrix(fastDim[vi], 28,', f'matrix(fastDim[vi], {amb},')
s = s.replace('vector(28 + #extra', f'vector({amb} + #extra')
s = s.replace('if(i <= 28, gens[i], extra[i-28])', f'if(i <= {amb}, gens[i], extra[i-{amb}])')
s = s.replace('vector(28, i, Str("ambient_a", i-1))', f'vector({amb}, i, Str("ambient_a", i-1))')
s = re.sub(r'\[\[-1,2,5\].*?\]\[vi\]', str(norm).replace(' ', '') + '[vi]', s, flags=re.S)
s = s.replace('gens[9]', f'gens[{piidx}]')
s = re.sub(r'P = \d+;', f'P = {S[-1]};', s)
s = s.replace('g = x^15 + 4*sum(i=0,14,x^i);', f'g = x^{deg} + 4*sum(i=0,{deg-1},x^i);')
s = s.replace('pi2elt = Mod(x^8/2, g);', f'pi2elt = Mod(x^{t}/2, g);')
s = s.replace('idealpow(nf, P2fast, 31)', f'idealpow(nf, P2fast, {2*deg+1})')
s = s.replace('#bid2.cyc != 16 || sum(i=1, 16,', f'#bid2.cyc != {deg+1} || sum(i=1, {deg+1},')
s = s.replace('Sfin = [2,3,107,6357811,P];', 'Sfin = ' + str(S).replace(' ', '') + ';')
s = s.replace('dec = vector(5, i,', f'dec = vector({nv}, i,')
s = s.replace('for(i=1,5, print("dec "', f'for(i=1,{nv}, print("dec "')
s = re.sub(r'SK = concat\(.*?\);\n', 'SK = []; for(vi=1,' + str(nv) + ', SK = concat(SK, dec[vi]));\n', s, count=1, flags=re.S)
start = s.index('gens = vector(28);'); end = s.index('stage("ambient basis");')
new = f'''gens = vector({amb});
gens[1] = Mod(-1, g);
assert(#bnf.fu == {fu}, "fu_count != t-1: amb accounting fails");
for(i=1,#bnf.fu, gens[1+i] = bnf.fu[i]);
gens[{piidx}] = Mod(x^{t}/2, g);
rest = [];
for(vi=2,{nv}, rest = concat(rest, dec[vi]));
print("rest=",#rest);
assert(#rest == {amb-piidx}, "rest count: amb accounting fails");
for(k=1,#rest,
  my(bp = bnfisprincipal(bnf, rest[k]));
  gens[{piidx}+k] = nfbasistoalg(nf, bp[2]);
  print("principal gen ", {piidx-1}+k, " p=", rest[k].p, " e=", rest[k].e, " f=", rest[k].f, " eexp=", bp[1]);
);
sprimes = concat([dec[1][1]], rest);
for(k=1,{amb}, assert(gens[k] != 0, Str("ambient gen hole at gens[", k, "]")));
'''
s = s[:start] + new + s[end:]
s = s.replace('uD0 = Mod(1/sum(i=0,14,x^i), g);', f'uD0 = Mod(1/sum(i=0,{deg-1},x^i), g);')
s = s.replace('d0 = vector(28);', f'd0 = vector({amb});')
s = s.replace('normrows = matrix(6,28);', f'normrows = matrix({normrows},{amb});')
s = s.replace('for(j=1,28,\n  my(n = norm(gens[j]));', f'for(j=1,{amb},\n  my(n = norm(gens[j]));')
s = s.replace('for(i=1,5, normrows[1+i,j]', f'for(i=1,{nv}, normrows[1+i,j]')
s = s.replace('targets = [7,5,3,3,4];', 'targets = ' + str(targets).replace(' ', '') + ';')
s = s.replace('vector(5,vi,matrank', f'vector({nv},vi,matrank')
s = s.replace('spandims = vector(5);', f'spandims = vector({nv});')
s = s.replace('for(vi=1,5,', f'for(vi=1,{nv},')
s = s.replace('my(normList=vector(6,i,vector(28,j,normrows[i,j])),', f'my(normList=vector({normrows},i,vector({amb},j,normrows[i,j])),')
s = s.replace('assert(#allrows == 22, "local rows != 22");', f'assert(#allrows == {local}, "local rows");')

# --- t4/t5 friction: header, fail label, coeffrow, fastJson, stale strings ---
if schema == 2:
    if cert_result is not None:
        cert_desc = (f"certifyMode={cert_mode} certifyResult={cert_result} "
                     f"merged from external log {cert_log} (not rerun "
                     "in-script; flags built from that result)")
    elif cert_mode:
        cert_desc = (f"certifyMode={cert_mode}: bnfcertify"
                     f"{'(bnf,1) quotient' if cert_mode == 1 else '(bnf) full'} "
                     "runs IN-SCRIPT in the tail before JSON (hang loses "
                     "the export; capped slot only); certifyResult/flags "
                     "from its actual return")
    else:
        cert_desc = ("certifyMode=0 certifyResult=0: GRH-CONDITIONAL, "
                     "certify is a separate capped step, merged via "
                     "--certify-result/--certify-log on regeneration "
                     "before any unconditional claim")
    schema_desc = (
        f'\\\\ JSON schema-v2 (schemaVersion=2, branch="{branch}", '
        f'expectedKerDim={expected_ker}) written to {jsonpath} on run; '
        "verify with:\n"
        f"\\\\   python3 drafts/generic_selmer_verifier.py --canonical "
        f"--expect-t {t} \\\n"
        f"\\\\     --expect-primes {','.join(map(str, S))} {jsonpath}\n"
        "\\\\ (--canonical also requires certifyMode=2, certifyResult=1, "
        "expectedKerDim=kerDim, omittedModelBadPrimes=[]; drop it for "
        "exploratory/GRH exports.) Fields: provenance certifyMode/"
        "certifyResult/flags, fakeDim/kerPsiDim/selmerDim/rankBound "
        "(no rank value), modelBadPrimes (factor(abs(poldisc(g))) "
        "in tail, unit row dropped) / "
        "omittedModelBadPrimes, fieldDisc string, betaSpanDims + "
        "isotropyChecks dicts, kernelCert (general ker: localMatrix/"
        "kernelBasis/basisLeftInv/projComplement/rowLabels, identity "
        "flags), d0/d0Coords, leftKernelBasis, localWitnesses (family "
        "point/quadpair/divpoly/iso), minimalS (3-anchor drop, computed "
        "ker exported), ambientGeneratorCoeffs deg-"
        f"{deg}, stollSigma, localRowsFast, isoUsed/depUsed/gate.\n"
        f"\\\\ Certify: {cert_desc}.")
else:
    schema_desc = (
        "\\\\ GRH=1: bnfinit uncertified in-script; certify is a separate\n"
        "\\\\ capped main-agent CAS step, merged before any unconditional\n"
        f'\\\\ or Lean claim. JSON schema "t{t}-selmer-fast-v1" (not schema-v2;\n'
        "\\\\ generic verifier adapter owed; regenerate with --schema2) "
        f"written to {jsonpath} on run:\n"
        "\\\\ M/normRows/rowLabels/kernelBasis/kernelCert (M square only, "
        "else null)/d0/Md0/witnesses/ambientGeneratorCoeffs\n"
        f"\\\\ deg-{deg}/betaSpanDims/stollSigma/localRowsFast (places keyed by\n"
        "\\\\ prime)/isoUsed/depUsed/gate.")
header = f'''\\\\ {pathlib.Path(script).name} -- t={t} fast Selmer matrix + sigma + JSON.
\\\\ GENERATED by drafts/make_exporter.py from drafts/t8_selmer_fast.gp:
\\\\   python3 drafts/make_exporter.py {t} {amb} '{json.dumps(S)}' \\
\\\\     '{json.dumps(targets)}' '{json.dumps(norm)}' {script}{regen_opts}
\\\\ Do not hand-patch this file (regeneration overwrites); fix
\\\\ make_exporter.py instead. Curve-specific predicted-field
\\\\ asserts are not generated and must be spec'd separately.
\\\\ Field: g=x^{deg}+4*sum(i=0,{deg-1},x^i), deg {deg}, pi2=x^{t}/2 at
\\\\ gens[{piidx}], ambient a0..a{amb-1} (amb={amb}). Sfin={S},
\\\\ targets={targets}, norm tests={norm}.
\\\\ M is {rows}x{amb}: {normrows} norm rows (sign+{nv} places) + {local} local
\\\\ rows. D0 counted, torsion not subtracted.
\\\\ Gate (reported, NOT asserted; expected ker is never an
\\\\ assert): threshold=t-3={threshold}, slack=threshold-kerDim,
\\\\ kerDimUpper=kerDim+isoUsed (iso rows upper-bound only).
\\\\ Sigma wrt Bmat=full kernel basis (s=kerDim); cond1 canonical.
{schema_desc}
\\\\ Run (main agent only, serialized, one heavy CAS at a time):
\\\\   PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \\
\\\\     gp -q {script} > drafts/pari_20261219_t{t}_selmer_fast1.log 2>&1; echo EXIT:$?
\\\\ Acceptance: EXIT:0 AND RESULT t{t}_selmer line (GP exits 0 on
\\\\ syntax error; missing RESULT = failure) AND JSON present.
\\\\ Nothing committed/pushed/submitted without Jason approval.
\\\\
\\\\ Friction footer:
\\\\ - Slowed: template header/coeffrow/fastJson/JSON were C7/t8
\\\\   shaped; now parametrised in make_exporter.py (see its footer).
\\\\ - Guessed: nothing numeric; kerDim/sigma/certify reported.
\\\\ - Rule: stale-constant grep audit (13/17/18/28/old primes)
\\\\   on the generated file before queueing any CAS run.

'''
s = sub1(r'\A.*?(?=default\(parisize)', lambda m: header, s, 'header')
s = sub1(r'RESULT c7_selmer FAIL', f'RESULT t{t}_selmer FAIL', s, 'fail label')
s = sub1(r'(coeffrow\(gen\) = \{\n  my\(poly=lift\(gen\)\);\n  Str\("\[", concat\(vector\()13(,i,)',
         lambda m: m.group(1) + str(deg) + m.group(2), s, 'coeffrow degree')
fast_lines = ['fastJson() = { Str(',
              '  "{\\"mode\\":", FAST,',
              '  ",\\"places\\":", jvec(Sfin),',
              '  ",\\"coordDims\\":", jvec(fastDim),',
              '  ",\\"setupMs\\":", jvec(fastMs),',
              '  ",\\"nfhilbertCalls\\":", FASTCALLS,']
for key, arr in [('gram', 'fastG'), ('coordGens', 'fastCoordGens'), ('betaCoords', 'fastBetaCoords')]:
    for vi, p in enumerate(S, 1):
        fast_lines.append(f'  ",\\"{key}{p}\\":", jmat({arr}[{vi}]),')
fast_lines += ['  ",\\"flags\\":\\"coords+Gram THEORY-BRIDGE-B2a; Gram calibrated ",',
               '  "by nfhilbert on reps, extended by bilinearity; rows ",',
               '  "verifier-recomputable from gram+coordGens+beta coords\\"}" ); };'.replace('}" );', '}" );')]
fastjson = '\n'.join(fast_lines)
# NB template fastJson ends on one line ('...coords\"}"); };'), so
# anchor on the following Patch B comment, not the next '\n};'
# (that overran and deleted Patch B + isoCompleteCore; caught by
# diffing regenerated t4 against the hand-patched file).
s = sub1(r'fastJson\(\) = \{ Str\(.*?\n(?=\n\\\\ ---- Patch B)',
         lambda m: fastjson + '\n', s, 'fastJson block')
for old, new_ in [
    ('fastDim = vector(%d);    \\\\ [15,6,6,8]' % nv, f'fastDim = vector({nv});'),
    ('\\\\ dim x 18 coord matrices of gens', f'\\\\ dim x {amb} coord matrices of gens'),
    ('j=1..18, by dot product', f'j=1..{amb}, by dot product'),
    ('Pool = 18 ambient gens', f'Pool = {amb} ambient gens'),
    ('pool[1..18]', f'pool[1..{amb}]'),
    ('error("fast: x^13/2 not uniformiser at P2")', f'error("fast: x^{t}/2 not uniformiser at P2")'),
    ('\\\\ ---- ambient basis, pinned order a0..a17 (gens[1]..gens[18]) ----',
     f'\\\\ ---- ambient basis, pinned order a0..a{amb-1} (gens[1]..gens[{amb}]) ----'),
    ('\\\\ ---- norm matrix 5x18 ----', f'\\\\ ---- norm matrix {normrows}x{amb} ----'),
    ('print("norm rank expected 7");',
     f'print("norm rows={normrows} (sign+{nv} places), rank reported not asserted");'),
    ('\\\\ ---- stacked matrix M 18x18 ----\n', ''),  # tail re-adds it parametrised
]:
    s = s.replace(old, new_)
# norm-test comment: replace C7 place list with this curve's tests
norm_comment = '\\\\ norm tests per place: ' + '; '.join(
    f'v={p} {{{",".join(map(str, norm[i]))}}}' for i, p in enumerate(S)) + '.'
s = re.sub(r'\\\\ v=2 \{-1,2,5\} \(dim 3\); v=3 \{-1,3\}; v=17 \{5,17\};\n\\\\ v=P \{2,P\} \(odd v dim 2: nonsquare unit \+ uniformiser\)\.',
           lambda m: norm_comment, s)  # lambda: re.sub would eat a backslash
# template's hard-coded GRH print vs the actual certify plan
if schema == 2 and cert_result is not None:
    cert_print = (f'print("certifyMode={cert_mode} certifyResult='
                  f'{cert_result} external log {cert_log}");')
elif schema == 2 and cert_mode:
    cert_print = (f'print("certifyMode={cert_mode}: bnfcertify runs '
                  'in tail before JSON");')
elif schema == 2:
    cert_print = 'print("certifyMode=0: GRH-CONDITIONAL, certify skipped");'
else:
    cert_print = 'print("GRH-conditional, certify skipped");'
s = s.replace('print("GRH-conditional, certify skipped");', cert_print)

# --- tail: stacked M + gate + JSON block (merged t4 file/kernelCert
# and t5 gate/fields; tokens substituted to avoid brace escaping).
# Common to v1/v2: dynamic rowLabels from spandims (verifier wants
# labels keyed by actual spans, not python targets), general-ker
# kernelCert when M square (t5 ker=2 was null under kerDim=1-only),
# family witnesses with verifier-shaped squareCertificate text.
# v2 adds certify fields/flags, span/isotropy dicts, modelBad,
# minimalS, leftKernelBasis/d0Coords (see header comment). ---
tail = r'''\\ ---- stacked matrix M __ROWS__x__AMB__ (__NORMROWS__ norm + __LOCAL__ local) ----
M = matrix(__ROWS__,__AMB__);
for(i=1,__NORMROWS__, for(j=1,__AMB__, M[i,j]=normrows[i,j]));
for(i=1,__LOCAL__, for(j=1,__AMB__, M[__NORMROWS__+i,j]=allrows[i][j]));
rk = matrank(Mod(M,2));
kerDimV = __AMB__-rk;
kerB = matker(Mod(M,2));
kerBasis = matrix(__AMB__, kerDimV, i, j, lift(kerB[i,j]));
Md0vec = vector(__AMB__,i,sum(j=1,__AMB__,M[i,j]*d0[j])%2);
md0ok = if(vecmax(Md0vec)==0, 1, 0);
kerEqD0 = if(kerDimV==1 && vector(__AMB__,i,kerBasis[i,1])==d0, 1, 0);
print("M rank=", rk, " kerDim=", kerDimV, " threshold=__THR__",
      " slack=", __THR__-kerDimV, " kerDimUpper=", kerDimV+isoUsed);
print("ker=", kerB);
print("Md0=", Md0vec);
print("d0=", d0); print("M=", M);
print("witnesses=", witnesses);
d0coordsSig = vector(kerDimV, i, lift(matsolve(Mod(kerBasis,2), Mod(d0~,2))[i]));
if(vector(__AMB__,i,sum(j=1,kerDimV,kerBasis[i,j]*d0coordsSig[j])%2) != d0,
   error("d0 not in span of kernel basis"));
sig = sigStageFast(gens, __AMB__, __T__, dec[1][1], __PIIDX__, kerBasis, d0, d0coordsSig);
stage("sigma pairing");
\\ kerDim reported, never asserted (see header gate).
gate = if(kerDimV==0, "BUG_ker0_contradicts_d0_in_ker",
       if(!md0ok, "CHECK_Md0_nonzero",
       if(kerDimV<=__THR__ && isoUsed==0, "PASS_threshold",
       if(kerDimV<=__THR__, "PASS_threshold_iso_upper",
          "FAIL_ker_above_threshold"))));
print("ker gate threshold=__THR__ kerDim=", kerDimV,
      " slack=", __THR__-kerDimV, " kerDimUpper=", kerDimV+isoUsed,
      " Md0ok=", md0ok, " kerEqD0=", kerEqD0, " gate=", gate);
labels = ["norm_sign"];
for(vi=1,__NV__, labels = concat(labels, [Str("norm_", Sfin[vi])]));
for(vi=1,__NV__, for(k=1,spandims[vi],
  labels = concat(labels, [Str("loc", Sfin[vi], "_", k)])));
localRowPlaces = [];
for(vi=1,__NV__, for(k=1,spandims[vi],
  localRowPlaces = concat(localRowPlaces, [Sfin[vi]])));
\\ kernelCert for general kerDim when M square, else null;
\\ identities as flags (no assert: failure must still export
\\ JSON + RESULT for diagnosis/fallback). basisLeftInv L via
\\ pivot rows of kerBasis: template f2solve is square-only, so
\\ solving B~*z=e_i with it would silently truncate B~ columns
\\ when kerDim>1 (t5). L[j,idx[k]] = Pinv[j,k] for pivot rows
\\ idx, P[k,j]=kerBasis[idx[k],j], gives L*kerBasis=I.
certJson = "null"; certOk = 0;
d0coords = vector(kerDimV); leftKer = matrix(__AMB__,0);
if(__ROWS__==__AMB__,
  my(leftB=matker(Mod(M~,2)));
  leftKer = matrix(__AMB__,kerDimV,i,j,lift(leftB[i,j]));
  my(L=matrix(kerDimV,__AMB__), C=matrix(__AMB__,__AMB__), ok=1, tmp=0);
  if(kerDimV>0,
    my(A=matrix(__AMB__,kerDimV,i,j,kerBasis[i,j]),
       idx=vector(__AMB__,i,i), r=1); \\ explicit copy, no aliasing
    for(c=1,kerDimV,
      my(sel=0);
      for(i=r,__AMB__, if(sel==0 && A[i,c]==1, sel=i));
      if(sel==0, ok=0);
      if(sel>0,
        if(sel!=r,
          for(j=1,kerDimV, tmp=A[r,j]; A[r,j]=A[sel,j]; A[sel,j]=tmp);
          tmp=idx[r]; idx[r]=idx[sel]; idx[sel]=tmp);
        for(i=r+1,__AMB__, if(A[i,c]==1,
          for(j=c,kerDimV, A[i,j]=(A[i,j]+A[r,j])%2)));
        r++);
    );
    if(ok,
      my(aug=matrix(kerDimV,2*kerDimV,i,j,
        if(j<=kerDimV, kerBasis[idx[i],j], if(j-kerDimV==i,1,0))));
      for(c=1,kerDimV,
        my(sel=0);
        for(i=c,kerDimV, if(sel==0 && aug[i,c]==1, sel=i));
        if(sel==0, ok=0);
        if(sel>0,
          if(sel!=c, for(j=1,2*kerDimV,
            tmp=aug[c,j]; aug[c,j]=aug[sel,j]; aug[sel,j]=tmp));
          for(i=1,kerDimV, if(i!=c && aug[i,c]==1,
            for(j=c,2*kerDimV, aug[i,j]=(aug[i,j]+aug[c,j])%2))));
      );
      if(ok, for(jj=1,kerDimV, for(k=1,kerDimV,
        L[jj,idx[k]]=aug[jj,kerDimV+k])));
    );
  );
  for(i=1,__AMB__,
    my(rhs=vector(__AMB__,k,
      (if(i==k,1,0)+sum(j=1,kerDimV,kerBasis[i,j]*L[j,k]))%2));
    my(z=f2solve(M~,rhs));
    if(#z!=__AMB__, ok=0, for(j=1,__AMB__, C[i,j]=z[j]));
  );
  d0coords = vector(kerDimV,i,sum(j=1,__AMB__,L[i,j]*d0[j])%2);
  my(id1=1, id2=1, id3=1, id0=1);
  for(i=1,__AMB__, for(j=1,kerDimV,
    if(sum(k=1,__AMB__,M[i,k]*kerBasis[k,j])%2!=0, id1=0)));
  for(i=1,kerDimV, for(j=1,kerDimV,
    if(sum(k=1,__AMB__,L[i,k]*kerBasis[k,j])%2!=if(i==j,1,0), id2=0)));
  for(i=1,__AMB__, for(k=1,__AMB__,
    if((sum(j=1,kerDimV,kerBasis[i,j]*L[j,k])
        +sum(j=1,__AMB__,C[i,j]*M[j,k]))%2!=if(i==k,1,0), id3=0)));
  for(i=1,__AMB__,
    if(sum(j=1,kerDimV,kerBasis[i,j]*d0coords[j])%2!=d0[i], id0=0));
  certOk = if(ok && id1 && id2 && id3 && id0, 1, 0);
  certJson = Str("{\"localMatrix\":", jmat(M),
    ",\"kernelBasis\":", jmat(kerBasis),
    ",\"basisLeftInv\":", jmat(L),
    ",\"projComplement\":", jmat(C),
    ",\"rowLabels\":[", concat(vector(#labels,i,Str(if(i>1,",",""),"\"",labels[i],"\""))), "]",
    ",\"identityFlags\":{\"M_times_basis\":", id1,
    ",\"leftInv_times_basis\":", id2,
    ",\"basis_leftInv_plus_projComplement_M\":", id3,
    ",\"basis_times_d0Coords\":", id0, "}}");
);
witjson = Str("[", concat(vector(#witnesses,i,
  my(w=witnesses[i]);
  if(w[2] == "iso",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"iso\"",
        ",\"poolExponents\":", jvec(w[3]),
        ",\"poolLabels\":", sigJstrvec(w[4]),
        ",\"squareCertificate\":\"maximal-isotropic completion, ALGEBRAIC-B2a\"}"),
  if(w[2] == "quadpair",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"quadpair\",\"d\":", w[3],
        ",\"a\":[", numerator(w[4]), ",", denominator(w[4]), "]",
        ",\"b\":[", numerator(w[5]), ",", denominator(w[5]), "]",
        ",\"squareCertificate\":\"f(a+b*sqrt(d)) square in Q_v(sqrt(d)), idealstar ideallog\"}"),
  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"divpoly\",\"coeffs\":", jvec(w[3]),
        ",\"squareCertificate\":\"f mod P square in Q_v[y]/(P), Hensel\"}"),
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"point\"",
        ",\"y0\":[", numerator(w[2]), ",", denominator(w[2]), "]",
        ",\"fY0\":\"", numerator(w[3]), "/", denominator(w[3]), "\"",
        ",\"squareCertificate\":\"",
        if(valuation(w[3],w[1])==0,
          if(w[1]==2, "valuation 0 and unit 1 mod 8 (issquareQp)",
                      "valuation 0 and Legendre symbol 1 (issquareQp)"),
          "even valuation and unit square class (issquareQp)"),
        "\"}")))))), "]");
my(shav = externstr("sha256sum __SCRIPT__"));
sha = if(#shav, shav[1], "unknown");
my(datev = externstr("date -Is"));
date = if(#datev, datev[1], "unknown");
'''
if schema == 2:
    tail += r'''\\ ---- schema-v2 certify + verifier fields ----
certModeV = __CERTMODE__; certResultV = __CERTRESULT__;
__CERTRUN__certFlag = if(certResultV==1 && certModeV==2,
  "CERTIFIED (full bnfcertify __CERTSRC__; class+units)",
  if(certResultV==1,
  "CERTIFIED-QUOTIENT (bnfcertify __CERTSRC__; h_K=1, units uncertified)",
  "GRH-CONDITIONAL (bnfinit uncertified; certify owed)"));
print("certifyMode=", certModeV, " certifyResult=", certResultV,
      " certFlag=", certFlag);
spanJson = Str("{", concat(vector(__NV__,i,
  Str(if(i>1,",",""), "\"", Sfin[i], "\":", spandims[i]))), "}");
isoJson = Str("{", concat(vector(__NV__,i,
  Str(if(i>1,",",""), "\"", Sfin[i], "\":true"))), "}");
\\ model-bad primes dividing disc(g) (general-exporter convention;
\\ disc(f)-only primes, 269-style, are not detected here).
\\ abs + p>1: factor() emits a unit row -1 when poldisc(g)<0
\\ (t4 v2 exported modelBadPrimes=[-1,2,23,282809],
\\ omittedModelBadPrimes=[-1], verifier FAIL: -1 not prime and
\\ canonical omitted nonempty). factor primes are distinct and
\\ ascending, so omittedBad below is exactly the verifier's
\\ sorted(set(modelBadPrimes)-set(descentPrimes)); Sfin is
\\ asserted sorted in make_exporter.py and Set() sorts anyway.
polyBad = [p | p <- factor(abs(poldisc(g)))[,1]~, p>1];
omittedBad = [p | p <- polyBad, !setsearch(Set(Sfin), p)];
print("modelBadPrimes=", polyBad, " omittedModelBadPrimes=", omittedBad);
\\ minimal-S: drop 3-anchor columns/rows when 3 unramified;
\\ computed ker exported (verifier checks it equals kerDim)
minJson = "null"; idx3 = 0;
for(vi=1,__NV__, if(Sfin[vi]==3, idx3=vi));
if(idx3 && valuation(nf.disc,3)==0,
  my(dropc=[__T__+j | j <- [1..#sprimes], sprimes[j].p==3]);
  my(keepc=[j | j <- [1..__AMB__], !setsearch(Set(dropc),j)]);
  my(dropr=[1+idx3]);
  my(off=__NORMROWS__+sum(i=1,idx3-1,spandims[i]));
  for(k=1,spandims[idx3], dropr=concat(dropr,[off+k]));
  my(keepr=[i | i <- [1..__AMB__], !setsearch(Set(dropr),i)]);
  my(Mmin=matrix(#keepr,#keepc,i,j,M[keepr[i],keepc[j]]));
  my(rkmin=matrank(Mod(Mmin,2)));
  print("minimalS size=", #keepc, " rank=", rkmin,
        " kerDim=", #keepc-rkmin);
  minJson = Str("{\"size\":", #keepc, ",\"rank\":", rkmin,
                ",\"kerDim\":", #keepc-rkmin, "}");
);
json = Str(
  "{\"schemaVersion\":2,\"schema\":\"t__T__-selmer-fast-v2\"",
  ",\"provenance\":{\"tool\":\"PARI/gp (version in log)\"",
  ",\"script\":\"__SCRIPT__\",\"sha256\":\"", sha, "\"",
  ",\"date\":\"", date, "\"",
  ",\"certifyMode\":", certModeV, ",\"certifyResult\":", certResultV,
  ",\"certifyLog\":__CERTLOGJSON__",
  ",\"flags\":\"field EXACT (nfinit); class/units ", certFlag,
  "; ambient by construction; norm EXACT; beta witnesses point/quadpair/divpoly EXACT-divisor or iso ALGEBRAIC-B2a per family, isotropy asserted in-script; pairing rows THEORY-BRIDGE-B2a; fake=true/kerPsiDim=0 under certify flag via Cl_S[2]=0, THEORY-BRIDGE-B2b; rankBound THEORY-BRIDGE-B3; sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a wrt full kernel basis s=kerDim; cond1 verifier-recomputed; localRowsFast coords+Gram THEORY-BRIDGE-B2a, Gram nfhilbert-calibrated on reps\"}",
  ",\"normalisation\":\"odd-degree model X^2=f(y); S-unit ambient; S_fin=__S__; D0 counted; torsion not subtracted\"",
  ",\"t\":__T__,\"branch\":\"__BRANCH__\",\"genus\":__GENUS__,\"degree\":__DEG__",
  ",\"threshold\":__THR__,\"expectedKerDim\":__EXPECTEDKER__",
  ",\"kerDim\":", kerDimV,
  ",\"fakeDim\":", kerDimV, ",\"kerPsiDim\":0,\"selmerDim\":", kerDimV,
  ",\"rankBound\":", kerDimV,
  ",\"ambientDim\":__AMB__,\"localRows\":__AMB__",
  ",\"descentPrimes\":__S__",
  ",\"modelBadPrimes\":", jvec(polyBad),
  ",\"omittedModelBadPrimes\":", jvec(omittedBad),
  ",\"fieldDisc\":\"", nf.disc, "\",\"index\":", nf.index,
  ",\"targets\":", jvec(targets),
  ",\"betaSpanDims\":", spanJson,
  ",\"isotropyChecks\":", isoJson,
  ",\"localRowPlaces\":", jvec(localRowPlaces),
  ",\"clgpOrder\":", bnf.clgp[1], ",\"clgpCyc\":", jvec(bnf.clgp[2]),
  ",\"fuCount\":", #bnf.fu,
  ",\"slack\":", __THR__-kerDimV,
  ",\"isoUsed\":", isoUsed, ",\"depUsed\":", depUsed,
  ",\"kerDimUpper\":", kerDimV+isoUsed,
  ",\"gate\":\"", gate, "\"",
  ",\"Md0ok\":", md0ok, ",\"kerEqD0\":", kerEqD0,
  ",\"ambientGeneratorCoeffs\":[", concat(vector(__AMB__,i,Str(if(i>1,",",""),coeffrow(gens[i])))), "]",
  ",\"kernelCert\":", certJson, ",\"kernelCertOk\":", certOk,
  ",\"localMatrix\":", jmat(M),
  ",\"normRows\":", jmat(normrows),
  ",\"rowLabels\":[", concat(vector(#labels,i,Str(if(i>1,",",""),"\"",labels[i],"\""))), "]",
  ",\"kernelBasis\":", jmat(kerBasis),
  ",\"d0\":", jvec(d0), ",\"d0Coords\":", jvec(d0coords),
  ",\"Md0\":", jvec(Md0vec),
  ",\"leftKernelBasis\":", jmat(leftKer),
  ",\"localWitnesses\":", witjson,
  ",\"stollSigma\":", sigJson(sig),
  ",\"localRowsFast\":", if(FAST, fastJson(), "{\"mode\":0}"),
  ",\"minimalS\":", minJson,
  if(isoUsed > 0, Str(",\"pairingPool\":", jmat(isoPair), ",\"isoPoolLabels\":", sigJstrvec(isoPoolLabels)), ""),
  "}");
'''
else:
    tail += r'''json = Str(
  "{\"schema\":\"t__T__-selmer-fast-v1\"",
  ",\"provenance\":{\"tool\":\"PARI/gp (version in log)\"",
  ",\"script\":\"__SCRIPT__\",\"sha256\":\"", sha, "\"",
  ",\"date\":\"", date, "\"",
  ",\"flags\":\"GRH-CONDITIONAL (bnfinit uncertified in-script; separate capped bnfcertify owed, merge before unconditional claim); ambient by construction; norm EXACT; beta witnesses point/quadpair/divpoly EXACT-divisor or iso ALGEBRAIC-B2a per family; pairing rows THEORY-BRIDGE-B2a; selmer_dim_eq THEORY-BRIDGE-B2b; rank_le_selmer THEORY-BRIDGE-B3; sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a wrt full kernel basis s=kerDim; cond1 verifier-recomputed; localRowsFast coords+Gram THEORY-BRIDGE-B2a, Gram nfhilbert-calibrated on reps; generic verifier needs --schema2 regeneration\"}",
  ",\"normalisation\":\"odd-degree model X^2=f(y); S-unit ambient; S_fin=__S__; D0 counted; torsion not subtracted\"",
  ",\"t\":__T__,\"genus\":__GENUS__,\"degree\":__DEG__,\"ambientDim\":__AMB__,\"localRows\":__ROWS__",
  ",\"descentPrimes\":__S__",
  ",\"targets\":", jvec(targets),
  ",\"betaSpanDims\":", jvec(spandims),
  ",\"localRowPlaces\":", jvec(localRowPlaces),
  ",\"disc\":\"", nf.disc, "\",\"index\":", nf.index,
  ",\"clgpOrder\":", bnf.clgp[1], ",\"clgpCyc\":", jvec(bnf.clgp[2]),
  ",\"fuCount\":", #bnf.fu,
  ",\"rank\":", rk, ",\"kerDim\":", kerDimV,
  ",\"threshold\":__THR__,\"slack\":", __THR__-kerDimV,
  ",\"isoUsed\":", isoUsed, ",\"depUsed\":", depUsed,
  ",\"kerDimUpper\":", kerDimV+isoUsed,
  ",\"gate\":\"", gate, "\"",
  ",\"Md0ok\":", md0ok, ",\"kerEqD0\":", kerEqD0,
  ",\"ambientGeneratorCoeffs\":[", concat(vector(__AMB__,i,Str(if(i>1,",",""),coeffrow(gens[i])))), "]",
  ",\"localMatrix\":", jmat(M),
  ",\"normRows\":", jmat(normrows),
  ",\"rowLabels\":[", concat(vector(#labels,i,Str(if(i>1,",",""),"\"",labels[i],"\""))), "]",
  ",\"kernelBasis\":", jmat(kerBasis),
  ",\"kernelCert\":", certJson, ",\"kernelCertOk\":", certOk,
  ",\"d0\":", jvec(d0), ",\"d0Coords\":", jvec(d0coords),
  ",\"Md0\":", jvec(Md0vec),
  ",\"localWitnesses\":", witjson,
  ",\"stollSigma\":", sigJson(sig),
  ",\"localRowsFast\":", if(FAST, fastJson(), "{\"mode\":0}"),
  if(isoUsed > 0, Str(",\"pairingPool\":", jmat(isoPair), ",\"isoPoolLabels\":", sigJstrvec(isoPoolLabels)), ""),
  ",\"GRH\":1,\"certify\":\"skipped-separate-capped-step\"",
  "}");
'''
tail += r'''system("rm -f __JSONPATH__"); \\ GP write appends
write("__JSONPATH__", json);
stage("export");
'''
if schema == 2:
    tail += r'''print("RESULT t__T___selmer schemaVersion=2 rank=", rk,
      " kerDim=", kerDimV, " threshold=__THR__ slack=", __THR__-kerDimV,
      " kerDimUpper=", kerDimV+isoUsed, " gate=", gate,
      " Md0ok=", md0ok, " kerEqD0=", kerEqD0, " certOk=", certOk,
      " certifyMode=", certModeV, " certifyResult=", certResultV,
      " sigma_rank=", sig[3], "/__SIGDIM__ cond1=", sig[17],
      " g0ok=", sig[14], " isoUsed=", isoUsed,
      " depUsed=", depUsed, " clgp=", bnf.clgp,
      " json=__JSONPATH__");
};
main();
quit;
'''
else:
    tail += r'''print("RESULT t__T___selmer rank=", rk, " kerDim=", kerDimV,
      " threshold=__THR__ slack=", __THR__-kerDimV,
      " kerDimUpper=", kerDimV+isoUsed, " gate=", gate,
      " Md0ok=", md0ok, " kerEqD0=", kerEqD0, " certOk=", certOk,
      " sigma_rank=", sig[3], "/__SIGDIM__ cond1=", sig[17],
      " g0ok=", sig[14], " isoUsed=", isoUsed,
      " depUsed=", depUsed, " GRH=1 clgp=", bnf.clgp,
      " json=__JSONPATH__");
};
main();
quit;
'''
if cert_result is not None:
    cert_run = ""
    cert_src = f"external log {cert_log}"
elif cert_mode == 1:
    cert_run = ('certResultV = bnfcertify(bnf,1); '
                'stage("certify quotient");\n')
    cert_src = "in-script"
elif cert_mode == 2:
    cert_run = ('certResultV = bnfcertify(bnf); '
                'stage("certify full");\n')
    cert_src = "in-script"
else:
    cert_run = ""
    cert_src = "not run"
for tok, val in [('__ROWS__', rows), ('__AMB__', amb), ('__NORMROWS__', normrows),
                 ('__LOCAL__', local), ('__THR__', threshold), ('__T__', t),
                 ('__PIIDX__', piidx), ('__NV__', nv), ('__GENUS__', t - 1),
                 ('__DEG__', deg), ('__SIGDIM__', deg + 2),
                 ('__CERTMODE__', cert_mode),
                 ('__CERTRESULT__', cert_result if cert_result is not None else 0),
                 ('__CERTRUN__', cert_run), ('__CERTSRC__', cert_src),
                 ('__CERTLOGJSON__', f'\\"{cert_log}\\"' if cert_log else 'null'),
                 ('__BRANCH__', branch),
                 ('__EXPECTEDKER__', expected_ker if expected_ker is not None else 'null'),
                 ('__S__', str(S).replace(' ', '')),
                 ('__SCRIPT__', script), ('__JSONPATH__', jsonpath)]:
    tail = tail.replace(tok, str(val))
idx = s.index('M = matrix(28,28);')
s = s[:idx] + tail
# GP delimiter audit (2026-12-19 t4 schema2 syntax error: one extra
# ')' in the aug-elimination line closed if(rows==amb) early, so the
# error surfaced ~30 lines later at certJson/basis_times_d0Coords,
# GP exited 0, and a serialized CAS slot was wasted). Scan the whole
# generated file -- template substitutions, header, fastJson, tail,
# every schema/certify variant -- ignoring \\ comments and "..."
# strings (\" escapes), and fail in python before writing.
def gp_balance_audit(src):
    stack = []; i = 0; line = 1
    pairs = {')': '(', ']': '[', '}': '{'}
    while i < len(src):
        c = src[i]
        if c == '\n':
            line += 1; i += 1; continue
        if src.startswith('\\\\', i):  # GP comment to end of line
            while i < len(src) and src[i] != '\n': i += 1
            continue
        if c == '"':
            i += 1
            while i < len(src) and src[i] != '"':
                if src[i] == '\\': i += 1
                elif src[i] == '\n': line += 1
                i += 1
            assert i < len(src), f"unterminated GP string, line {line}"
            i += 1; continue
        if c in '([{':
            stack.append((c, line))
        elif c in ')]}':
            assert stack and stack[-1][0] == pairs[c], \
                f"GP delimiter mismatch {c!r} line {line}, " \
                f"open stack tail {stack[-3:]}"
            stack.pop()
        i += 1
    assert not stack, f"unclosed GP delimiters {stack[-3:]}"
gp_balance_audit(s)
pathlib.Path(out).write_text(s)
print(out)

# Friction footer:
# - Slowed: t4/t5 each hand-patched header/fail label, coeffrow
#   vector(13), fastJson gram17/gramP (t5: 4 places at nv=3, would
#   error if called), stale x^13/2 + norm-rank + 18x18/a0..a17
#   strings, and invented divergent JSON blocks (t4 file+kernelCert,
#   t5 printed line, gramP vs full prime, disc number vs string);
#   regeneration would have silently overwritten all of it.
# - Guessed: merged JSON schema t{t}-selmer-fast-v1 with full-prime
#   fastJson keys + places list, disc as string, gate PASS iff
#   kerDim<=t-3 (iso variant flagged), kernelCert only kerDim=1
#   and M square; GP block unrun (no CAS in this task), syntax
#   checked only by generation + diff vs t4/t5 hand-patched files.
#   Curve-specific predicted asserts (t5 index/disc/dec) deliberately
#   not generated: spec them per curve, never hand-patch output.
# - Rule: parametrise in the generator, assert template anchors
#   (sub1) so template drift fails loudly in python, and diff
#   regenerated /tmp output vs the last hand-patched file before
#   queueing CAS; briefs state amb/targets/norm tests literally.
# - Friction (2026-12-19 swarm5 3/10, schema-v2 mode): t4/t5 v1
#   exports failed generic verifier at the schemaVersion gate
#   (drafts/t45_verify_report.md) with certify=1 logs unmerged.
#   Slowed: verifier field set is scattered (rank forbidden,
#   betaSpanDims dict not list, kernelCert mandatory general-ker
#   -- template f2solve is square-only so B~ solve would truncate
#   at ker=2, point cert text must state 1 mod 8/Legendre at
#   valuation 0 not "even valuation", minimalS/modelBad/d0Coords/
#   leftKernelBasis all owed). Guessed: certify merge semantics
#   (external result requires log pointer, else in-script
#   bnfcertify or GRH mode 0; flags built in GP from result),
#   modelBad=factor(poldisc(g)) general-exporter convention
#   (disc(f)-only 269-style primes undetected), isotropyChecks
#   all-true from in-script asserts. GP tail unrun (no CAS);
#   light test = generate t4/t5 v1+v2 to /tmp + python-simulated
#   v2 JSON from existing t4/t5 data PASSes verifier --canonical
#   (minimalS 10/9/1, 12/10/2). Rule: re-export t4/t5 with
#   --schema2 --certify-mode 2 --certify-result 1 --certify-log
#   <full certify log> --branch zone3 --expected-ker {1,2} in the
#   serial CAS slot, then verifier --canonical EXIT:0 before any
#   unconditional wording; never hand-edit v1 JSON into v2.
# - Friction (2026-12-19 swarm6 1/10, GP syntax error): t4 v2 run
#   died at parse, unexpected ')' at certJson/basis_times_d0Coords
#   (pari_20261219_t4_selmer_v2.log, EXIT:0, no RESULT). Root cause
#   ~30 lines earlier: aug-elimination line had 5 closes after %2
#   instead of 4 (for j / if i!=c / for i / if sel>0; the for(c
#   close is the next line's ');'), closing if(rows==amb) early.
#   Slowed: error site != fault site in nested if/for GP; balance
#   scan with per-line stack tops localised it in one pass.
#   Guessed: nothing; diff regenerated-vs-broken t4 v2 is exactly
#   that one paren. Fix + gp_balance_audit() above (whole generated
#   file, comments/strings skipped, asserts before write; verified
#   it rejects the broken file at line 1152). Light test: t4/t5
#   v1, v2 external-certify, v2 mode0/1/2 regenerated to /tmp, all
#   balanced + gp parse-only (main() call stripped in /tmp copies,
#   definitions only, PARSE_OK, <1s total); no full CAS run, so
#   tail runtime semantics still unproven. Rule: never queue a
#   generated .gp whose generator audit has not passed, and
#   parse-check (main stripped) any new tail variant before the
#   serial CAS slot; regenerate drafts/t4_selmer_fast_v2.gp (and
#   t5 v2) from the fixed generator -- do not hand-patch the .gp.
# - Friction (2026-12-19 swarm7 1/10, modelBad -1): t4 v2 ran but
#   verifier FAILed: factor(poldisc(g)) emits unit row -1 when
#   poldisc(g)<0, so modelBadPrimes=[-1,2,23,282809] and
#   omittedModelBadPrimes=[-1] (-1 not prime; canonical omitted
#   nonempty). Slowed: nothing -- log line named it. Guessed:
#   nothing; omitted computation audited correct otherwise
#   (factor primes distinct/ascending, Set(Sfin) sorted, equals
#   verifier sorted(set(modelBad)-set(descentPrimes)); disc(f)-
#   only 269-style primes still undetected, as before). Fix:
#   polyBad=[p|p<-factor(abs(poldisc(g)))[,1]~,p>1]. Light test:
#   t4/t5 v2 regenerated to /tmp (diff vs t4 v2 = paths + this
#   fix only), gp parse-only PARSE_OK both, tiny poldisc eval
#   t4 modelBad=[2,23,282809] omitted=[] (poldisc<0), t5
#   [2,16739804569] omitted=[] (poldisc>0, was never affected).
#   Rule: any factor() of a possibly-negative integer in GP
#   exports takes abs() first (unit row is not a prime); main
#   agent regenerates + reruns t4 v2 in serial CAS slot, then
#   verifier --canonical, before any t4 canonical claim. The
#   existing t4 v2 .gp/.json are stale, do not hand-edit them.
