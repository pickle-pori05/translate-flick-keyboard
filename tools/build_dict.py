"""Mozcの辞書から、ブラウザで読める小さな変換辞書を作る

準備: pip install numpy
      git clone --depth 1 https://github.com/google/mozc.git
実行: python tools/build_dict.py <mozcのフォルダ> web
出力: web/dict.txt（読みと単語） web/conn.txt（単語のつながりやすさ）
"""
import glob,re,collections,sys
import numpy as np
D=sys.argv[1].rstrip('/')+'/src/data/dictionary_oss/'
OUT=sys.argv[2].rstrip('/')+'/'
CUT=int(sys.argv[3]) if len(sys.argv)>3 else 6900   # これより珍しい語は捨てる
ids={}
for l in open(D+'id.def',encoding='utf8'):
    a,b=l.rstrip('\n').split(' ',1);ids[int(a)]=b
M=np.loadtxt(D+'connection_single_column.txt',dtype=np.int32,skiprows=1).reshape(2672,2672)
ent=[]
for f in sorted(glob.glob(D+'dictionary0*.txt')):
    for l in open(f,encoding='utf8'):
        p=l.rstrip('\n').split('\t')
        if len(p)>5:continue
        r,li,ri,c,s=p;c=int(c)
        if len(r)>14 or len(s)>14:continue
        if c>CUT and not('助' in ids[int(li)][:3] or '動詞' in ids[int(li)][:3]):continue
        if c>CUT+1500:continue
        if '固有名詞' in ids[int(li)] and c>(CUT if '人名' in ids[int(li)] else CUT-700):continue
        ent.append((r,s,int(li),int(ri),c))
L=sorted({e[2] for e in ent}|{0});R=sorted({e[3] for e in ent}|{0})
K=int(sys.argv[4]) if len(sys.argv)>4 else 1000   # 品詞のつながりを何グループにまとめるか
X=np.clip(M[np.ix_(R,L)],0,11000).astype(np.float32)
cr=collections.Counter();cl=collections.Counter()
for e in ent:
    w=2.0**(-e[4]/700);cl[e[2]]+=w;cr[e[3]]+=w
def km(A,w,k):
    rng=np.random.default_rng(0);k=min(k,len(A));order=np.argsort(-w);C=A[order[:k]].copy();n2=(A*A).sum(1)
    for _ in range(12):
        d=n2[:,None]-2*A@C.T+(C*C).sum(1)[None];a=d.argmin(1)
        for c in range(k):
            m=a==c
            if m.any():C[c]=np.average(A[m],axis=0,weights=w[m])
    return a,C
wr=np.array([cr[x]+1e-4 for x in R]);wl=np.array([cl[x]+1e-4 for x in L])
wr[R.index(0)]=wl[L.index(0)]=1e3
ri,C1=km(X,wr,K);li,C2=km(C1.T.copy(),wl,K)
q=np.clip(np.rint(C2.T/64),0,172).astype(np.uint8)
RM=dict(zip(R,ri));LM=dict(zip(L,li))
kata=lambda s:''.join(chr(ord(c)+96) if 'ぁ'<=c<='ゖ' else c for c in s)
# 文節の頭になれる品詞か（自立語）
indep=lambda i:int(not re.match('助詞|助動詞|記号|動詞,非自立|動詞,接尾|形容詞,非自立|形容詞,接尾|名詞,接尾|名詞,非自立|BOS',ids[i]))
g=collections.defaultdict(dict)
for r,s,l,rr,c in ent:
    s='' if s==r else '*' if s==kata(r) else s
    k=(s,LM[l],RM[rr],indep(l));v=(c+8)//16
    if v<g[r].get(k,9999):g[r][k]=v
b36=lambda n:np.base_repr(n,36).lower()
out=[]
for r in sorted(g,key=lambda x:x.encode('utf-16-be')):
    if re.search('[\t,;]',r):continue
    e=sorted(g[r].items(),key=lambda x:x[1])
    e=[x for x in e if not re.search('[\t,;]',x[0][0])]
    if e:out.append(r+'\t'+';'.join(f'{s},{b36(a)},{b36(b)},{b36(v)}'+(',1' if i else '') for (s,a,b,i),v in e))
t='\n'.join(out).encode()
open(OUT+'dict.txt','wb').write(t);open(OUT+'conn.txt','w').write('\n'.join(''.join(chr(35+v) for v in r) for r in q))
meta=f'{q.shape[0]} {q.shape[1]} {RM[0]} {LM[0]}'
print(f'語:{len(ent)} 読み:{len(out)} dict.txt:{len(t)}バイト')
print(f'web/index.html の makeConv(a,b,"…") に入れる値: {meta}')
