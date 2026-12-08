"""Partial, exact objective check using Python stdlib; NOT full feasibility verification."""
from fractions import Fraction
from pathlib import Path
import argparse
import hashlib
import json

ROOT=Path(__file__).resolve().parent

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('witness',nargs='?',type=Path,default=ROOT/'data/certificate.txt')
    path=p.parse_args().witness
    meta=json.loads((ROOT/'artifact.json').read_text())['witness']
    h=hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda:f.read(1024*1024),b''):
            h.update(block)
    digest=h.hexdigest()
    if path.stat().st_size!=meta['bytes'] or digest!=meta['sha256']:
        raise ValueError('Witness size/SHA256 mismatch')
    scalars=[]; f0=None
    with path.open() as f:
        if f.readline().rstrip()!='N18_D24_B163809//10_RATIONAL_CERTIFICATE':
            raise ValueError('Wrong model header')
        for kind,count in [('F',25),('a',49)]:
            for k in range(count):
                if f.readline().rstrip()!=f'(:{kind}, {k})':
                    raise ValueError('Wrong matrix order')
                s=int(f.readline()); expected=25-k if kind=='F' else 1
                if s!=expected: raise ValueError('Wrong matrix dimension')
                values=[Fraction(f.readline().strip().replace('//','/')) for _ in range(s*s)]
                if any(values[j*s+i]!=values[i*s+j] for i in range(s) for j in range(s)):
                    raise ValueError('Nonsymmetric matrix')
                if kind=='F' and k==0:f0=sum(values,Fraction(0))
                if kind=='a':scalars.append(values[0])
    B=1+sum(scalars,Fraction(0))+f0
    if B!=Fraction(163809,10) or any(a<0 for a in scalars):
        raise ValueError('Wrong objective or negative scalar')
    print('PARTIAL_OBJECTIVE_CHECK_OK B=163809/10=16380.90; all 49 a_k nonnegative')
    print('This does not verify the polynomial identities or all PSD matrices; run verify.jl.')

if __name__=='__main__':main()
