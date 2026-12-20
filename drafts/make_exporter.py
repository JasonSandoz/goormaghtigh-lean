import pathlib,re,sys,json
# usage: make_exporter.py t amb Sjson targetsjson normtestjson out
t=int(sys.argv[1]); amb=int(sys.argv[2]); S=json.loads(sys.argv[3]); targets=json.loads(sys.argv[4]); norm=json.loads(sys.argv[5]); out=sys.argv[6]
nv=len(S); deg=2*t-1; fu=t-1; piidx=fu+2; local=sum(targets); normrows=nv+1
s=pathlib.Path('drafts/t8_selmer_fast.gp').read_text()
# t8: deg15 amb28 nv5 fu7 pi9 targets[7,5,3,3,4] local22 norm6
s=s.replace('sum(i=1,15,y^i)',f'sum(i=1,{deg},y^i)')
s=re.sub(r'vector\(28, j, \(1-pairing',f'vector({amb}, j, (1-pairing',s)
s=s.replace('matrix(#rows,28,',f'matrix(#rows,{amb},')
s=re.sub(r'vector\(5\)',f'vector({nv})',s)
s=s.replace('for(vi=1, 5,',f'for(vi=1, {nv},')
s=s.replace('vector(28, j,',f'vector({amb}, j,')
s=s.replace('matrix(fastDim[vi], 28,',f'matrix(fastDim[vi], {amb},')
s=s.replace('vector(28 + #extra',f'vector({amb} + #extra')
s=s.replace('if(i <= 28, gens[i], extra[i-28])',f'if(i <= {amb}, gens[i], extra[i-{amb}])')
s=s.replace('vector(28, i, Str("ambient_a", i-1))',f'vector({amb}, i, Str("ambient_a", i-1))')
s=re.sub(r'\[\[-1,2,5\].*?\]\[vi\]',str(norm).replace(' ','')+'[vi]',s,flags=re.S)
s=s.replace('gens[9]',f'gens[{piidx}]')
s=re.sub(r'P = \d+;',f'P = {S[-1]};',s)
s=s.replace('g = x^15 + 4*sum(i=0,14,x^i);',f'g = x^{deg} + 4*sum(i=0,{deg-1},x^i);')
s=s.replace('pi2elt = Mod(x^8/2, g);',f'pi2elt = Mod(x^{t}/2, g);')
s=s.replace('idealpow(nf, P2fast, 31)',f'idealpow(nf, P2fast, {2*deg+1})')
s=s.replace('#bid2.cyc != 16 || sum(i=1, 16,',f'#bid2.cyc != {deg+1} || sum(i=1, {deg+1},')
s=s.replace('Sfin = [2,3,107,6357811,P];','Sfin = '+str(S).replace(' ','')+';')
s=s.replace('dec = vector(5, i,',f'dec = vector({nv}, i,')
s=s.replace('for(i=1,5, print("dec "',f'for(i=1,{nv}, print("dec "')
s=re.sub(r'SK = concat\(.*?\);\n', 'SK = []; for(vi=1,'+str(nv)+', SK = concat(SK, dec[vi]));\n',s,count=1,flags=re.S)
start=s.index('gens = vector(28);'); end=s.index('stage("ambient basis");')
new=f'''gens = vector({amb});
gens[1] = Mod(-1, g);
for(i=1,#bnf.fu, gens[1+i] = bnf.fu[i]);
gens[{piidx}] = Mod(x^{t}/2, g);
rest = [];
for(vi=2,{nv}, rest = concat(rest, dec[vi]));
print("rest=",#rest);
for(k=1,#rest,
  my(bp = bnfisprincipal(bnf, rest[k]));
  gens[{piidx}+k] = nfbasistoalg(nf, bp[2]);
  print("principal gen ", {piidx-1}+k, " p=", rest[k].p, " e=", rest[k].e, " f=", rest[k].f, " eexp=", bp[1]);
);
sprimes = concat([dec[1][1]], rest);
'''
s=s[:start]+new+s[end:]
s=s.replace('uD0 = Mod(1/sum(i=0,14,x^i), g);',f'uD0 = Mod(1/sum(i=0,{deg-1},x^i), g);')
s=s.replace('d0 = vector(28);',f'd0 = vector({amb});')
s=s.replace('normrows = matrix(6,28);',f'normrows = matrix({normrows},{amb});')
s=s.replace('for(j=1,28,\n  my(n = norm(gens[j]));',f'for(j=1,{amb},\n  my(n = norm(gens[j]));')
s=s.replace('for(i=1,5, normrows[1+i,j]',f'for(i=1,{nv}, normrows[1+i,j]')
s=s.replace('targets = [7,5,3,3,4];','targets = '+str(targets).replace(' ','')+';')
s=s.replace('vector(5,vi,matrank',f'vector({nv},vi,matrank')
s=s.replace('spandims = vector(5);',f'spandims = vector({nv});')
s=s.replace('for(vi=1,5,',f'for(vi=1,{nv},')
s=s.replace('my(normList=vector(6,i,vector(28,j,normrows[i,j])),',f'my(normList=vector({normrows},i,vector({amb},j,normrows[i,j])),')
s=s.replace('assert(#allrows == 22, "local rows != 22");',f'assert(#allrows == {local}, "local rows");')
idx=s.index('M = matrix(28,28);')
tail=f'''M = matrix({amb},{amb});
for(i=1,{normrows}, for(j=1,{amb}, M[i,j]=normrows[i,j]));
for(i=1,{local}, for(j=1,{amb}, M[{normrows}+i,j]=allrows[i][j]));
rk = matrank(Mod(M,2));
print("M rank=", rk, " kerDim=", {amb}-rk);
print("ker=", matker(Mod(M,2)));
print("Md0=", vector({amb},i,sum(j=1,{amb},M[i,j]*d0[j])%2));
print("d0=", d0); print("M=", M);
sig = sigStageFast(gens, {amb}, {t}, dec[1][1], {piidx}, matrix({amb},1,i,j,d0[i]), d0, [1]);
print("RESULT t{t}_selmer rank=", rk, " kerDim=", {amb}-rk, " sigma_rank=", sig[3], "/{deg+2} cond1=", sig[17], " g0ok=", sig[14], " isoUsed=", isoUsed, " depUsed=", depUsed, " GRH=1 clgp=", bnf.clgp);
}};
main();
quit;
'''
s=s[:idx]+tail
pathlib.Path(out).write_text(s)
print(out)
