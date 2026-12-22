#!/usr/bin/env python3
"""lane_next_delta: chunked hC discharge for t11/C13 priced subsets.
Base = lane122_poitou_fix.lean through end Lane116Poitou (K checker,
slot-proven EXIT:0 run 51171411826). Witnesses = first N entries of
lane122_delta2_{t11,c13}.lean verbatim, split chunks of 50.
Exact Fraction replication of witnessTermLowerK / ceiling FP;
asserts totals vs banked #eval values before emitting."""
import re, hashlib, math
from fractions import Fraction as F

CH = 50
SLICES = {
 't11': dict(src='drafts/lane122_delta2_t11.lean', ns='LaneNextDeltaT11',
   cert='certT11sub', wit='witnessesT11sub', nsub=3375, B=4, ker=4, t=11,
   fields=dict(n=21,r1=1,d=32,B=4,logDK_num=93082083,logDK_den=1000000,
               M=251,cap=105,h_num=1,h_den=4,logTerms=8),
   W=32475945, C=31427312),
 'c13': dict(src='drafts/lane122_delta2_c13.lean', ns='LaneNextDeltaC13',
   cert='certC13sub', wit='witnessesC13sub', nsub=1187, B=8, ker=2, t=13,
   fields=dict(n=25,r1=1,d=512,B=8,logDK_num=105251684,logDK_den=1000000,
               M=195,cap=65,h_num=1,h_den=2,logTerms=8),
   W=29297118, C=28245526),
}

def atanh_lower(u, terms):
    s, cur = F(0), u
    for k in range(terms):
        s += 2*cur/(2*k+1); cur *= u*u
    return s
def atanh_upper(u, terms):
    return atanh_lower(u,terms) + 2*u*(u*u)**terms/((2*terms+1)*(1-u*u))
def log_bounds(p, terms):
    a = p.bit_length()-1; pow2 = 1<<a
    u = F(p-pow2, p+pow2)
    return a*atanh_lower(F(1,3),terms)+atanh_lower(u,terms), \
           a*atanh_upper(F(1,3),terms)+atanh_upper(u,terms)

class Cert:
    def __init__(s,f):
        s.f=f; M=f['M']
        s.g=[min(i+1, min(M-i, f['cap'])) for i in range(M)]
        s.R0=sum(x*x for x in s.g)
        s.h=F(f['h_num'],f['h_den'])
        s.fr={}
    def fRat(s,k):
        if k not in s.fr:
            M=s.f['M']
            s.fr[k]=F(sum(s.g[i]*s.g[i+k] for i in range(M-k)), s.R0) if k<M else F(0)
        return s.fr[k]
    def fStep(s,x):
        if x<0: return F(0)
        t=x/s.h; k=math.floor(t); th=t-k
        return (1-th)*s.fRat(k)+th*s.fRat(k+1)
    def term_fp(s,p,mult):
        lb,ub=log_bounds(p,s.f['logTerms'])
        fmin=max(F(0),min(s.fStep(lb),s.fStep(ub)))
        coeff=4*mult*lb/(p+1)
        return math.floor(1048576*coeff*fmin)
    def ceil_fp(s):
        f=s.f
        pole=2*s.h*sum(s.g)**2/(f['d']*s.R0)
        m1=f['n']*F(24675,10000)+f['r1']*F(13863,10000)
        m2=f['n']*F(42072,10000)+f['r1']*F(32899,10000)
        arch=(1-s.fRat(1))*(m1/s.h+m2/s.h**2)
        ceil=F(f['logDK_num'],f['logDK_den'])-f['n']*F(3108,1000)-f['r1']+pole+arch
        return math.ceil(1048576*ceil)

base_lines=open('drafts/lane122_poitou_fix.lean').read().splitlines(keepends=True)
# through '#print axioms Lane116Poitou.budget_of_linkage'
end=[i for i,l in enumerate(base_lines) if l.startswith('#print axioms Lane116Poitou.budget_of_linkage')][0]
base=''.join(base_lines[:end+1])
# replace stale header (first comment block before first import)
imp=base.index('import ')
base=base[imp:]

for name,cfg in SLICES.items():
    src=open(cfg['src']).read()
    w=re.findall(r'\{ p := (\d+), m := (\d+), alphaNorm := (\d+), kind := WitnessKind\.principal, mult := (\d+) \}',src)
    assert len(w)>cfg['nsub'], (name,len(w))
    sub=w[:cfg['nsub']]
    assert all(int(x[0])<1048576 and x[1]=='1' and x[0]==x[2] for x in sub)
    cert=Cert(cfg['fields'])
    fps=[cert.term_fp(int(p),int(mult)) for p,_,_,mult in sub]
    W=sum(fps); C=cert.ceil_fp()
    print(name,'len',len(sub),'pmax',sub[-1][0],'W',W,'exp',cfg['W'],'C',C,'exp',cfg['C'],'margin',W-C)
    assert W==cfg['W'] and C==cfg['C'] and W>C
    chunks=[sub[i:i+CH] for i in range(0,len(sub),CH)]
    cfps=[sum(fps[i:i+CH]) for i in range(0,len(fps),CH)]
    ns,certn,witn=cfg['ns'],cfg['cert'],cfg['wit']; f=cfg['fields']
    out=[]
    out.append(f"""-- lane_next_delta_{name}.lean -- chunked hC discharge, {name} priced subset.
-- Base: lane122_poitou_fix.lean verbatim through Lane116Poitou
-- (K kernel-reducible checker; slot 51171411826 EXIT:0 at t10).
-- This fixes the delta2 files' gap: they used the non-K checker,
-- margin was #eval only, and set_option maxRecDepth placement was
-- the prior parse failure. Here: file-level maxRecDepth/
-- maxHeartbeats in base, no set_option after doc comments, subset
-- witnesses literal in {len(chunks)} chunks of <={CH}, each chunk fold
-- by decide +kernel, combined via List.foldl_append (t10 pattern).
-- Witnesses: first {cfg['nsub']} of {cfg['src']} verbatim.
-- Exact FP (scale 2^20): W={W} C={C} margin={W-C}.
-- Even PASS delta_paid=0: gamma/arch/m1/linkage fields owed.
""")
    out.append(base)
    out.append(f"""
namespace {ns}

open PoitouBDDF PoitouLinkageNs
""")
    for i,ch in enumerate(chunks):
        out.append(f"\ndef witnessesChunk{i} : List BDDFWitness :=\n[\n")
        out.append(',\n'.join(f"  {{ p := {p}, m := {m}, alphaNorm := {a}, kind := WitnessKind.principal, mult := {mult} }}" for p,m,a,mult in ch))
        out.append("\n]\n")
    out.append(f"\ndef {witn} : List BDDFWitness :=\n  " +
               ' ++ '.join(f'witnessesChunk{i}' for i in range(len(chunks))) + "\n")
    out.append(f"""
def {certn} : BDDFCertData :=
  {{ n := {f['n']}
    r1 := {f['r1']}
    d := {f['d']}
    B := {f['B']}
    logDK_num := {f['logDK_num']}
    logDK_den := {f['logDK_den']}
    M := {f['M']}
    g := fun i => min (i.val + 1) (min ({f['M']} - i.val) {f['cap']})
    h_num := {f['h_num']}
    h_den := {f['h_den']}
    logTerms := {f['logTerms']}
    witnesses := {witn} }}

example : {certn}.witnesses.length = {cfg['nsub']} := by decide +kernel
example : {certn}.witnesses.all checkWitnessValid = true := by
  decide +kernel
example : {cfg['ker']} + {certn}.B ≤ {cfg['t']} - 3 := by decide
example : {certn}.d = 2 ^ ({certn}.B + 1) := by decide

theorem ceilFP_{certn} :
    poitouCeilingUpperFPK {certn} = {C} := by
  decide +kernel
""")
    for i,v in enumerate(cfps):
        out.append(f"""
theorem chunkFP{i} :
    witnessesChunk{i}.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK {certn} w⌋) 0 = {v} := by
  decide +kernel

theorem chunkFP{i}' (acc : ℤ) :
    witnessesChunk{i}.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK {certn} w⌋) acc = acc + {v} := by
  rw [foldl_add_init, chunkFP{i}]
""")
    simp=', '.join(f"chunkFP{i}'" for i in range(len(chunks)))
    out.append(f"""
theorem weightFP_{certn} :
    certWeightLowerFPK {certn} = {W} := by
  unfold certWeightLowerFPK
  show {witn}.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK {certn} w⌋) 0 = {W}
  unfold {witn}
  simp only [List.foldl_append, {simp}]
  norm_num

theorem check_{certn} : checkBDDFMargin {certn} = true := by
  unfold checkBDDFMargin
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rw [ceilFP_{certn}, weightFP_{certn}]
    norm_num

theorem margin_{certn} :
    poitouCeilingUpper {certn} < certWeightLower {certn} :=
  checkBDDFMargin_spec {certn} check_{certn}

theorem delta_le_{cfg['B']}_of_linkage_{name}sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K {cfg['B']} {certn} deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    deltaClass ≤ {cfg['B']} :=
  delta_class_le_of_linkage K {cfg['B']} {certn} deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_{certn}

theorem budget_{name}sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K {cfg['B']} {certn} deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    {cfg['ker']} + deltaClass ≤ {cfg['t']} - 3 :=
  Lane116Poitou.budget_of_linkage K {cfg['B']} {certn} deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_{certn} {cfg['ker']} {cfg['t']}
    (by decide)

end {ns}

#print axioms PoitouBDDF.checkBDDFMargin_spec
#print axioms {ns}.check_{certn}
#print axioms {ns}.margin_{certn}
#print axioms {ns}.delta_le_{cfg['B']}_of_linkage_{name}sub
#print axioms {ns}.budget_{name}sub
""")
    text=''.join(out)
    assert 'sorry' not in text and 'native_decide' not in text
    # no doc comment immediately followed by set_option
    assert not re.search(r'-/\nset_option', text)
    path=f'drafts/lane_next_delta_{name}.lean'
    open(path,'w').write(text)
    print(path, text.count(chr(10)), 'lines sha256', hashlib.sha256(text.encode()).hexdigest(), 'chunks', len(chunks))
print('GEN_OK')
