"""Verify fixed-point matrix congruence from serialized M enclosure and exact Q.
Checks the witness conditional on the M enclosure; does not independently certify M assembly.
Uses Python integer arithmetic only (no NumPy, no eigensolver).
"""
import gzip,json,sys,hashlib
from pathlib import Path
p=Path(sys.argv[1] if len(sys.argv)>1 else 'a24_affine_certificate.json.gz')
with gzip.open(p,'rt') as f:a=json.load(f)
S=int(a['scale']); D=int(a['Q_denominator']);M=a['M0_intervals'];Q=a['Q_integer'];N=100
assert S==1<<512 and D==10**18
assert len(M)==len(Q)==N and all(len(r)==N for r in M+Q)
assert all(type(x) is int for row in Q for x in row)
for i in range(N):
 for j in range(N):
  l,h=M[i][j];assert type(l) is int and type(h) is int and l<=h and M[i][j]==M[j][i]
QT=list(zip(*Q));G=[[sum(x*y for x,y in zip(u,v)) for v in QT] for u in QT]
gm=[G[i][i]-sum(abs(x) for j,x in enumerate(row) if j!=i) for i,row in enumerate(G)]
assert min(gm)>0
# H has denominator 10*S. Exact subtraction of 7/10.
H=[[(10*l-(7*S if i==j else 0),10*h-(7*S if i==j else 0)) for j,(l,h) in enumerate(row)] for i,row in enumerate(M)]
def lincomb(coefs,intervals):
 lo=hi=0
 for c,(l,h) in zip(coefs,intervals):
  if c>=0:lo+=c*l;hi+=c*h
  else:lo+=c*h;hi+=c*l
 return lo,hi
# B denominator 10*S*D^2. No interval rounding.
cols=list(zip(*H));U=[[lincomb(u,v) for v in cols] for u in QT];B=[[lincomb(v,row) for v in QT] for row in U];den=10*S*D*D
# Original stored interval enclosure should contain our recomputed intervals, not just overlap.
for i in range(N):
 for j in range(N):
  lo,hi=a['Gram_intervals'][i][j];assert lo*D*D<=G[i][j]*S<=hi*D*D
  lo,hi=a['congruence_intervals'][i][j];l,h=B[i][j];assert lo*den<=l*S and h*S<=hi*den
pos=[];neg=[];un=[];pm=[];nm=[]
for i,row in enumerate(B):
 r=sum(max(abs(l),abs(h)) for j,(l,h) in enumerate(row) if j!=i)
 l,h=row[i]
 if l-r>0:pos.append(i);pm.append(l-r)
 elif -h-r>0:neg.append(i);nm.append(-h-r)
 else:un.append(i)
assert pos==a['positive'] and neg==a['negative'] and un==a['unresolved']
assert len(neg)==6 and len(un)==0 and len(pos)==94
# Coarser rational decimal bounds, checked with integers, not floating comparisons.
assert min(gm)*1000>999*D*D
assert min(pm)*1000>11*den
assert min(nm)*1000>607*den
print(json.dumps({'certificate_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'inertia':[len(neg),len(un),len(pos)],'gram_margin_gt':'0.999','positive_margin_gt':'0.011','negative_margin_gt':'0.607','all_stored_interval_containment':True,'scope':'congruence conditional on supplied M0 enclosures'},indent=2))
