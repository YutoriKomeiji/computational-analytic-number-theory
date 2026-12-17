"""Exact min-max bounds from the frozen verified A24 witness.
Run a24_verify_witness.py on the same certificate before this checker.
The M0 enclosure is a premise, as in that verifier.
"""
import gzip, json, hashlib, sys
from pathlib import Path
from fractions import Fraction as F
p=Path(sys.argv[1] if len(sys.argv)>1 else 'a24_affine_certificate.json.gz')
assert hashlib.sha256(p.read_bytes()).hexdigest()=='a9e09296316b4987d5697413d22609436f039867eee9630dbc0211ba58cae355'
with gzip.open(p,'rt') as f:a=json.load(f)
B=a['congruence_intervals'];G=a['Gram_intervals'];pos=a['positive'];neg=a['negative']
assert len(pos)==94 and len(neg)==6 and sorted(pos+neg)==list(range(100))
def margin(i,ids,sign):
 return sign*B[i][i][0 if sign==1 else 1]-sum(max(abs(x) for x in B[i][j]) for j in ids if i!=j)
def bound(ids,sign):
 m=min(margin(i,ids,sign) for i in ids)
 g=max(G[i][i][1]+sum(max(abs(x) for x in G[i][j]) for j in ids if i!=j) for i in ids)
 assert m>0 and g>0
 return F(7,10)+sign*F(m,g)
worst=min(pos,key=lambda i:margin(i,pos,1));p93=[i for i in pos if i!=worst]
lo7=bound(pos,1);lo8=bound(p93,1);hi6=bound(neg,-1)
assert worst==6
assert lo7>F(711,1000) and lo8>F(7377,10000) and hi6<F(919,10000)
print(json.dumps({'lambda6_upper':'0.0919','lambda7_lower':'0.711','lambda8_lower':'0.7377','excluded_zero_based_witness_column':worst,'exact_rational_comparisons_pass':True,'scope':'same finite M0; conditional on checked interval witness'},indent=2))
