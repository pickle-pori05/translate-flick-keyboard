"""英語キーボード・ローマ字・英語と日本語が混ざった文のテスト"""
import os,sys
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));OUT=os.path.join(ROOT,'tests','out');os.makedirs(OUT,exist_ok=True);NG=0
def bad(*a):
    global NG;NG+=1
    if a:print(*a)
from playwright.sync_api import sync_playwright as PW
import glob,subprocess,time
srv=subprocess.Popen([sys.executable,'-m','http.server','8128','-d',os.path.join(ROOT,'web')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);time.sleep(1)
B='''window.P=[];window.__spoke=[];window.claude={use:async n=>n==='sample'?async(p,o)=>{const w=JSON.parse(p.split('Message: ').pop());const g=p.includes('mixes');P.push(w);const D={'予約':['book','reserve','grab'],'よやく':['book','reserve','grab'],'食べる':['eat','have','eat'],'たべる':['eat','have','eat'],'参加':['join','attend','join'],'ともだち':['friends','friends','buddies']},fx=i=>w.replace(/予約|よやく|食べる|たべる|参加|ともだち/g,x=>D[x][i])+'.';await new Promise(r=>setTimeout(r,300));return{text:g?[0,1,2].map(fx).join('\\n'):'Sent.\\nSentP.\\nSentC.'}}:n==='tts'?{stop:async()=>{},speak:async t=>{__spoke.push(t)}}:null}'''
try:
  with PW() as p:
    ex=glob.glob('/opt/pw-browsers/chromium-*/chrome-linux*/chrome');b=p.chromium.launch(executable_path=ex[0]) if ex else p.chromium.launch()
    def page(w=390,**k):
        g=b.new_context(viewport={'width':w,'height':760},**k).new_page();g.add_init_script(B);g.on('pageerror',lambda e:bad('ERR',e));g.goto('http://localhost:8128/index.html');g.wait_for_function("document.querySelector('#cand button')",timeout=20000);return g
    g=page()
    V=lambda:g.input_value('#txt');E=lambda:g.inner_text('#en').strip();C=lambda:[x.strip() for x in g.locator('#cand button').all_inner_texts()][:4]
    def ck(n,a,e):
        print('ok ' if a==e else 'NG ',n,repr(a),'' if a==e else 'want '+repr(e))
        if a!=e:bad()
    def k(fn):g.evaluate("f=>{const b=[...document.querySelectorAll('#keys button')].find(b=>b.fn===f),r=b.getBoundingClientRect();window.__p=[r.x+r.width/2,r.y+r.height/2]}",fn);x,y=g.evaluate('__p');return x,y
    def press(fn,dx=0,dy=0,shot=None):
        x,y=k(fn);g.mouse.move(x,y);g.mouse.down();g.mouse.move(x+dx,y+dy,steps=2)
        if shot:g.wait_for_timeout(50);g.screenshot(path=shot)
        g.mouse.up()
    def ty(s):
        for c in s:
            if c==' ':press('space');g.wait_for_timeout(650);continue
            p=g.evaluate("c=>{const b=[...document.querySelectorAll('#keys button')].find(b=>b.ch&&b.ch.toLowerCase()===c.toLowerCase());if(!b)return null;const r=b.getBoundingClientRect();return[r.x+r.width/2,r.y+r.height/2]}",c);g.mouse.move(*p);g.mouse.down();g.mouse.up()
    g.click('#send');press('abc');g.screenshot(path=(os.path.join(OUT,'1.png')))
    ty('i want to ');ck('auto caps, English only',(V(),E(),C()),('I want to ','',[]))
    press('sw');ty('yoyaku');ck('romaji',V(),'I want to よやく');print(C());g.wait_for_timeout(900);ck('preview',E(),'I want to book');print(g.evaluate('P.splice(0)'));g.screenshot(path=(os.path.join(OUT,'2.png')))
    press('tr',0,-40,os.path.join(OUT,'3.png'));g.wait_for_timeout(500);ck('polite word only',V(),'I want to reserve')
    ty(' a table');ck('back to English, continues',V(),'I want to reserve a table');g.screenshot(path=(os.path.join(OUT,'4.png')))
    press('tr',-40,0);g.wait_for_timeout(500);ck('left restores word',V(),'I want to よやく a table');press('tr');g.wait_for_timeout(900);ck('again',V(),'I want to book a table');print(g.evaluate('P.splice(0)'))
    press('tr',15);g.wait_for_timeout(100);ck('reads whole',g.evaluate('__spoke'),['I want to book a table'])
    # 訳さずに英語の続きを打ってから翻訳
    g.click('#send');ty('can we ');press('sw');ty('sannka');press('space');ck('space converts',V(),'Can we 参加');press('sw');ty(' the party');ck('English after gap',V(),'Can we 参加 the party');g.evaluate('P.splice(0)');press('tr');g.wait_for_timeout(700);ck('gap filled later',V(),'Can we join the party');print(g.evaluate('P.splice(0)'),g.evaluate("txt=document.getElementById('txt'),[txt.selectionEnd,txt.value.length]"))
    # 何度も混ぜてから、一度だけ翻訳
    g.click('#send');ty('i want to ');press('sw');ty('yoyaku');press('sw');ty(' a table and ');press('sw');ty('taberu');press('sw');ty(' with my ');press('sw');ty('tomodati');press('sw');ty(' ok')
    ck('mixed text',V(),'I want to よやく a table and たべる with my ともだち ok');g.wait_for_timeout(1300);print('preview',E());g.evaluate('P.splice(0)');press('tr');g.wait_for_timeout(900)
    ck('all parts converted at once',V(),'I want to book a table and eat with my friends ok');ck('used the preview',g.evaluate('P.splice(0)'),[])
    press('tr',-40,0);g.wait_for_timeout(600);ck('left',V(),'I want to よやく a table and たべる with my ともだち ok');press('tr',0,40);g.wait_for_timeout(900);ck('casual',V(),'I want to grab a table and eat with my buddies ok')
    ty(' ');press('sym');ty('.');press('sym');ty(' I can ');press('sw');ty('taberu');press('tr');g.wait_for_timeout(900);print('next sentence',V(),g.evaluate('P.at(-1)'))
    g.click('#send');ty('i want to');press('sw');ty('yoyaku');press('sw');ty('a table');press('tr');g.wait_for_timeout(900);print('no spaces:',V(),g.evaluate('P.at(-1)'))
    g.click('#send');press('sw');ty('yoyaku');press('sw');ty(' a table');press('tr');g.wait_for_timeout(900);ck('starts with Japanese',V(),'book a table')
    g.click('#send');ty('i can ');press('sw');ty('taberu');press('tr');g.wait_for_timeout(700);ty(' and ');press('sw');ty('yoyaku');press('tr');g.wait_for_timeout(900);ck('one by one in a sentence',V(),'I can eat and book')
    # ローマ字
    g.click('#send');press('sw')
    for a,w in (('kyouhagakkouniikanakattan','きょうはがっこうにいかなかったn'),('shinnyuusei','しんゆうせい'),('konnna','こんな'),('tyottomatte','ちょっとまって'),('honnya','ほんや'),('sanpo','さんぽ')):
        ty(a);ck(a,V(),w);g.click('#send')
    ty('kyouhanerun');press('tr');g.wait_for_timeout(700);ck('whole Japanese sentence on qwerty',V(),'Sent.');print(g.evaluate('P.splice(0)'));ty('mata');g.wait_for_timeout(700);ck('next is sentence not gap',E(),'Sent.');print(g.evaluate('P.splice(0)'))
    g.click('#send');press('sw');press('sym');g.screenshot(path=(os.path.join(OUT,'5.png')));ty('12?');press('sym');ty('ok');press('space');press('space');ck('sym, double space',V(),'12?ok. ')
    press('sym');press('emoji');g.wait_for_timeout(100);g.click('#cats button:text-is("ABC")');g.screenshot(path=(os.path.join(OUT,'5.png')));press('sym');press('home');g.screenshot(path=(os.path.join(OUT,'6.png')));press('emoji');g.wait_for_timeout(100);g.locator('#grid button').first.click();print(V())
    d=page(color_scheme='dark');g=d;g.click('#send');press('abc');press('sw');g.screenshot(path=(os.path.join(OUT,'7.png')));d=page(w=360);g=d;press('abc');g.screenshot(path=(os.path.join(OUT,'8.png')));print('overflow',g.evaluate('document.documentElement.scrollWidth'))
finally:srv.kill()
sys.exit(1 if NG else 0)
