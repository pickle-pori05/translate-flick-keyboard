"""絵文字の一覧と、読みからの候補を作る

準備: npm pack emojibase-data@15.3.2 を実行し、できた .tgz を展開する
実行: python tools/build_emoji.py <mozcのフォルダ> <展開したpackageフォルダ> web
"""
import json,re,sys
MOZC,EB,OUT=[x.rstrip('/') for x in sys.argv[1:4]]
g={}
for e in sorted(json.load(open(EB+'/ja/data.json',encoding='utf8')),key=lambda e:e.get('order',9999)):
    k=e.get('group')
    if k is None or k==2 or e.get('version',0)>15:continue
    g.setdefault(k,[]).append(e['emoji'])
cats=[g[k] for k in [0,1,3,4,5,6,7,8,9] if k in g]
have={e for c in cats for e in c};m={}
for l in open(MOZC+'/src/data/emoji/emoji_data.tsv',encoding='utf8'):
    if l[0]=='#' and not l.startswith('#\t'):continue
    p=l.rstrip('\n').split('\t')
    if len(p)>3 and p[1] in have:
        for r in p[2].split():
            if re.fullmatch('[ぁ-ゖー]{2,8}',r):m.setdefault(r,[]).append(p[1])
json.dump({"c":cats,"r":{r:v[:5] for r,v in m.items()}},open(OUT+'/emoji.json','w',encoding='utf8'),ensure_ascii=False,separators=(',',':'))
