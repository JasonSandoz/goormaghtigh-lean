#!/usr/bin/env python3
"""BDDF t10 pairing reduction emit B0=100000 + exact verifier.
DELTA ONLY. t10 n=19 B=5 d=64 index512 clgp=1 fu=9
S=[2,3,3253,346501,17594986063,58665747109] plateau A=10.5 Bt=27.5
Computed Cl trivial => pairing degenerates principal e=[]; every
candidate alpha witness (alpha)=p. delta_paid=0 GRH whole.
GP: PAIRED p r e=0 alpha=nfbasistoalg(...) ; abort clgp!=1/fu!=9.
Verifier: bddf_prime_witness.verify exact norm/inclusion, S excluded.
Dispatch parent kind=gp target=drafts/bddf_t10_pairing.gp cap1800 --ref R1.H2
Friction: clgp trivial != rho proved; alpha records + exact verify gate.
"""
import argparse,hashlib,json,math,os,re,shutil,subprocess,sys,tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent;sys.path.insert(0,str(ROOT/"drafts"))
from bddf_plateau import f_plateau
import bddf_prime_witness as wit
S=[2,3,3253,346501,17594986063,58665747109];N=19;A,BT=10.5,27.5;B0D=100000
def gp_bin():
 for c in [os.environ.get("GP_BIN"),shutil.which("gp"),str(Path.home()/"miniforge3/envs/sage/bin/gp")]:
  if c and Path(c).exists():return c
 raise SystemExit("no gp")
def load():
 e=json.loads((ROOT/"drafts/t10_selmer_fast_v3.json").read_text())
 assert (e["t"],e["degree"],e["kerDimUpper"],e["threshold"],e["index"],e["descentPrimes"],e["clgpOrder"],e["clgpCyc"],e["fuCount"])==(10,19,2,7,512,S,1,[],9)
 return e
def weight(p):
 lp,w,m=math.log(p),0.,1
 while m*lp<A+2*BT:w+=4*lp/(p**m+1)*f_plateau(m*lp,A,BT);m+=1
 return w
def candidates(b0):
 prog=f"g=x^19+4*sum(i=0,18,x^i);\nforprime(p=3,{b0},f=factormod(g,p);for(i=1,#f[,1],if(poldegree(f[i,1])==1,print(p,\" \",lift(-polcoeff(f[i,1],0))%p))));\nquit;\n"
 out=subprocess.run([gp_bin(),"-q"],input=prog,capture_output=True,text=True,timeout=600);assert out.returncode==0,out.stderr[:500]
 c=[]
 for l in out.stdout.splitlines():
  q=l.split()
  if len(q)==2 and q[0].isdigit():
   p,r=int(q[0]),int(q[1])%int(q[0])
   if p not in S:c.append((p,r))
 assert c and len(c)==len(set(c)) and all(wit.gmod(r,p,N)==0 for p,r in c)
 return sorted(c,key=lambda x:-weight(x[0]))
def emit(cands,path,b0):
 if path.exists():raise SystemExit(f"refuse overwrite {path}")
 lst=",".join(f"[{p},{r}]" for p,r in cands)
 s=f"""\\\\ BDDF t10 pairing/principal B0={b0} generated bddf_t10_pairing.py UNRUN
main()={{my(g=x^19+4*sum(i=0,18,x^i),cands=[{lst}],ok=0,skip=0,t0=getwalltime());
print("START bddf_t10_pairing_gp gp=",version()," candidates=",#cands," B0={b0}");
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||#bnf.fu!=9,print("RESULT bddf_t10_pairing_gp ABORT clgp=",bnf.clgp[1]," fu=",#bnf.fu," delta_paid=0");return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 if(k%250==0,print("heartbeat k=",k,"/",#cands," paired=",ok," skip=",skip," elapsed_ms=",getwalltime()-t0));
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0,skip++;print("SKIP p=",p," r=",r," why=error"),
   if(#res[1]==0,ok++;print("PAIRED p=",p," r=",r," e=0 alpha=",nfbasistoalg(bnf,res[2])),
    skip++;print("SKIP p=",p," r=",r," why=coord_outside e=",res[1])))));
print("RESULT bddf_t10_pairing_gp candidates=",#cands," paired0=",ok," skipped=",skip," B0={b0} delta_paid=0 grh=1")}};
main();quit;
"""
 path.write_text(s);return hashlib.sha256(s.encode()).hexdigest()
def verify_log(path,b0):
 recs=[]
 for l in Path(path).read_text().splitlines():
  m=re.search(r"PAIRED\s+p=(\d+)\s+r=(\d+)\s+e=(\d+)\s+alpha=(.+)$",l)
  if m:recs.append((int(m.group(1)),int(m.group(2)),int(m.group(3)),wit.parse_gp_poly(m.group(4))))
 seen=set();uniq=[]
 for r in recs:
  if (r[0],r[1]%r[0]) not in seen:seen.add((r[0],r[1]%r[0]));uniq.append(r)
 v=rej=unv=0;w=0.
 for p,r,e,co in uniq:
  if e!=0 or p in S or p>b0:st,why="REJECTED","e_or_S_or_B0"
  else:st,why=wit.verify(10,p,r,co,512)
  print(f"{st} p={p} r={r%p} e={e} why={why}")
  v+=st=="VERIFIED";rej+=st=="REJECTED";unv+=st=="UNVERIFIED"
  if st=="VERIFIED":w+=weight(p)
 ok=bool(uniq) and v==len(uniq)
 print(f"RESULT bddf_t10_pairing_verify records={len(uniq)} dupes_dropped={len(recs)-len(uniq)} verified={v} rejected={rej} unverified={unv} W_paired_plateau={w:.4f} A={A} B_taper={BT} B0={b0} pass={int(ok)} delta_paid=0 grh=1")
 return 0 if ok else 1
def self_test():
 load();c=candidates(200);assert c and all(p not in S for p,_ in c)
 with tempfile.TemporaryDirectory() as td:
  toy=Path(td)/"toy.gp";emit(c[:3],toy,200)
  out=subprocess.run([gp_bin(),"-q",str(toy)],capture_output=True,text=True,timeout=300);assert out.returncode==0,out.stderr[:500]
  log=Path(td)/"toy.log";log.write_text(out.stdout);assert verify_log(log,200)==0,out.stdout
  try:emit(c[:1],toy,200);raise AssertionError
  except SystemExit:pass
 print(f"RESULT bddf_t10_pairing self_test=1 toy_verified=3 cands_le200={len(c)} delta_paid=0");return 0
def main():
 ap=argparse.ArgumentParser();ap.add_argument("--b0",type=int,default=B0D);ap.add_argument("--emit-gp",type=Path);ap.add_argument("--verify-log",type=Path);ap.add_argument("--self-test",action="store_true");a=ap.parse_args();load()
 if a.self_test:return self_test()
 if a.verify_log:return verify_log(a.verify_log,a.b0)
 c=candidates(a.b0);sha=emit(c,a.emit_gp,a.b0) if a.emit_gp else "none"
 print(f"RESULT bddf_t10_pairing_emit B0={a.b0} candidates={len(c)} p_min={min(p for p,_ in c)} p_max={max(p for p,_ in c)} W_all_deg1_plateau={sum(weight(p) for p,_ in c):.4f} A={A} B_taper={BT} gp_sha256={sha} gp_run=0 certified=0 delta_paid=0 grh=1");return 0
if __name__=="__main__":sys.exit(main())
