# Cantor arithmetic over Fp, polys as low->high coeff lists, trimmed
class FP:
    def __init__(self,p,Fcoeffs):
        self.p=p; self.F=self.trim(Fcoeffs)
    def trim(self,a):
        a=[c%self.p for c in a]
        while a and a[-1]==0: a.pop()
        return a
    def add(self,a,b):
        n=max(len(a),len(b)); return self.trim([( (a[i] if i<len(a) else 0)+(b[i] if i<len(b) else 0)) for i in range(n)])
    def sub(self,a,b):
        n=max(len(a),len(b)); return self.trim([( (a[i] if i<len(a) else 0)-(b[i] if i<len(b) else 0)) for i in range(n)])
    def mul(self,a,b):
        if not a or not b: return []
        r=[0]*(len(a)+len(b)-1)
        for i,ca in enumerate(a):
            for j,cb in enumerate(b): r[i+j]=(r[i+j]+ca*cb)%self.p
        return self.trim(r)
    def scale(self,c,a): return self.trim([c*x for x in a])
    def divmod(self,a,b):
        a=self.trim(a[:]); b=self.trim(b)
        if not b: raise ZeroDivisionError
        q=[0]*max(1,len(a)-len(b)+1)
        inv=pow(b[-1],-1,self.p)
        while a and len(a)>=len(b):
            d=len(a)-len(b); c=a[-1]*inv%self.p; q[d]=c
            for j in range(len(b)): a[d+j]=(a[d+j]-c*b[j])%self.p
            a=self.trim(a)
        return self.trim(q),a
    def div(self,a,b):
        q,r=self.divmod(a,b); assert not r,(a,b,r); return q
    def mod(self,a,b): return self.divmod(a,b)[1] if b else self.trim(a)
    def monic(self,a):
        a=self.trim(a)
        return self.scale(pow(a[-1],-1,self.p),a) if a else a
    def xgcd(self,a,b):
        # returns d,s,t monic d, s a + t b = d
        old_r,r=self.trim(a),self.trim(b); old_s,s=[1],[]; old_t,t=[],[1]
        while r:
            q,rem=self.divmod(old_r,r)
            old_r,r=r,rem
            old_s,s=s,self.sub(old_s,self.mul(q,s))
            old_t,t=t,self.sub(old_t,self.mul(q,t))
        if old_r:
            inv=pow(old_r[-1],-1,self.p)
            old_r,old_s,old_t=self.scale(inv,old_r),self.scale(inv,old_s),self.scale(inv,old_t)
        return old_r,old_s,old_t
    def reduce_pair(self,a,b):
        a=self.monic(a); b=self.mod(b,a) if len(a)>1 else []
        while len(a)-1>3:
            a=self.monic(self.div(self.sub(self.F,self.mul(b,b)),a))
            b=self.mod(self.scale(-1,b),a) if len(a)>1 else []
        return (tuple(a),tuple(b))
    def add_div(self,D1,D2):
        a1,b1=list(D1[0]),list(D1[1]); a2,b2=list(D2[0]),list(D2[1])
        d1,e1,e2=self.xgcd(a1,a2)
        d,c1,c2=self.xgcd(d1,self.add(b1,b2))
        s1=self.mul(c1,e1); s2=self.mul(c1,e2); s3=c2
        a=self.div(self.mul(a1,a2),self.mul(d,d))
        b=self.div(self.add(self.add(self.mul(self.mul(s1,a1),b2),self.mul(self.mul(s2,a2),b1)),
                            self.mul(s3,self.add(self.mul(b1,b2),self.F))),d)
        b=self.mod(b,a) if len(a)>1 else []
        return self.reduce_pair(a,b)
    def mul_div(self,n,D):
        cur=((1,),())
        for _ in range(n): cur=self.add_div(cur,D)
        return cur
