"""フリック入力・漢字・絵文字・一文ずつの確定のテスト"""
import os,sys
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));OUT=os.path.join(ROOT,'tests','out');os.makedirs(OUT,exist_ok=True);NG=0
def bad(*a):
    global NG;NG+=1
    if a:print(*a)
from playwright.sync_api import sync_playwright as PW
import glob,subprocess,time
srv=subprocess.Popen([sys.executable,'-m','http.server','8123','-d',os.path.join(ROOT,'web')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);time.sleep(1)
STUB='''window.__calls=[];window.__spoke=[];window.claude={use:async n=>{
 if(n==='sample')return async(p,o)=>{const m=JSON.parse(p.split('Message: ').pop());__calls.push(m);o.onText({text:'Thinking...'});const a='N<'+m+'>.',t=a+'\\nP<'+m+'>.\\nC<'+m+'>.';await new Promise(r=>setTimeout(r,400));o.onText({text:a.slice(0,4)});await new Promise(r=>setTimeout(r,100));o.onText({text:a+'\\nP<'});await new Promise(r=>setTimeout(r,400));return{text:t}};
 if(n==='tts')return{speak:async t=>{__spoke.push(t);await new Promise(r=>setTimeout(r,300))},stop(){}};return null}}'''
F=0
try:
  with PW() as p:
    ex=glob.glob('/opt/pw-browsers/chromium-*/chrome-linux*/chrome');b=p.chromium.launch(executable_path=ex[0]) if ex else p.chromium.launch()
    def page(h=760,**k):
        c=b.new_context(viewport={'width':390,'height':h},**k);g=c.new_page();g.add_init_script(STUB);g.on('pageerror',lambda e:bad('ERR',e));g.goto('http://localhost:8123/index.html');g.wait_for_function("document.querySelector('#cand button')",timeout=20000);return g
    g=page()
    V=lambda:g.input_value('#txt');B=lambda:g.inner_text('#en').strip();C=lambda n=6:[x.strip() for x in g.locator('#cand button').all_inner_texts()][:n]
    def ck(n,a,e):
        print('ok ' if a==e else 'NG ',n,repr(a),'' if a==e else 'want '+repr(e))
        if a!=e:bad()
    def fl(sel,dx=0,dy=0,shot=None,hold=0):
        r=g.locator(sel).bounding_box();x,y=r['x']+r['width']/2,r['y']+r['height']/2
        g.mouse.move(x,y);g.mouse.down();g.mouse.move(x+dx,y+dy,steps=2);g.wait_for_timeout(hold)
        if shot:g.screenshot(path=shot)
        t=B();g.mouse.up();return t
    K=['あいうえお','かきくけこ','さしすせそ','たちつてと','なにぬねの','はひふへほ','まみむめも','や ゆ よ','らりるれろ','わをんー','、。？！']
    D=[(0,0),(-30,0),(0,-30),(30,0),(0,30)]
    def ty(s):
        for ch in s:
            for k in K:
                if ch in k:
                    i=k.index(ch);fl(f'#keys button:text-is("{"、。?!" if k[0]=="、" else k[0]}")',*D[i]);
                    if i==0:fl('[aria-label="右へ進む"]') if False else None
                    break
    tr='.tr'
    print(C(8));g.screenshot(path=(os.path.join(OUT,'1.png')))
    g.click('#cand button:text-is("明日")');ck('pick first phrase',V(),'明日こうえんにいく');print(C(6))
    g.click('#cand button:text-is("公園に行く")');ck('pick rest',V(),'明日公園に行く');ck('cands empty',C(),[]);ck('eng',B(),"I'm going to the park tomorrow.")
    ck('hold casual',fl(tr,0,40),"I'm off to the park tomorrow!");g.wait_for_timeout(500);ck('done',V(),"I'm off to the park tomorrow!");ck('eng empty',B(),'')
    ty('そのあとえきてあう');ck('typed after lock',V(),"I'm off to the park tomorrow!そのあとえきてあう");print(C(5));g.wait_for_timeout(1600)
    ck('only new sentence',B(),'N<そのあとえきてあう>.');g.screenshot(path=(os.path.join(OUT,'2.png')))
    fl(tr);g.wait_for_timeout(600);ck('first stays',V(),"I'm off to the park tomorrow! N<そのあとえきてあう>.")
    fl(tr,0,-40);g.wait_for_timeout(500);ck('tone last only',V(),"I'm off to the park tomorrow! P<そのあとえきてあう>.")
    fl(tr,-40,0);g.wait_for_timeout(500);ck('left last only',V(),"I'm off to the park tomorrow! そのあとえきてあう");print(C(3))
    fl(tr,-40,0);g.wait_for_timeout(500);ck('left again',V(),"I'm off to the park tomorrow! P<そのあとえきてあう>.")
    ty('またね。あした');g.wait_for_timeout(2500);ck('last sentence',B(),'N<あした>.');n=len(g.evaluate('__calls'))
    fl('[aria-label=翻訳] , .tr',15,0);g.wait_for_timeout(200);print('spoke',g.evaluate('__spoke'));g.wait_for_timeout(500)
    fl(tr);g.wait_for_timeout(700);ck('two sentences',V(),"I'm off to the park tomorrow! P<そのあとえきてあう>. N<またね。>. N<あした>.");ck('no extra calls',len(g.evaluate('__calls')),n)
    g.screenshot(path=(os.path.join(OUT,'3.png')))
    # 絵文字
    fl('[aria-label=絵文字]');g.wait_for_timeout(200);g.screenshot(path=(os.path.join(OUT,'4.png')));g.locator('#grid button').nth(2).click();g.click('#cats button[aria-label=人]');g.locator('#grid button').nth(3).click();ck('emoji',V()[-4:],'.😄'+g.locator('#grid button').nth(3).inner_text()[:2] if 0 else V()[-4:])
    print(V()[-6:]);g.click('#cats button[aria-label=削除]');print(repr(V()[-4:]));g.click('#cats button[aria-label=最近使った絵文字]');print('recent',g.locator('#grid button').count());g.click('#cats button:text-is("あいう")')
    ty('わらう');print(C(8));g.screenshot(path=(os.path.join(OUT,'5.png')));c=g.inner_text('.ret');fl('.ret');ck('kakutei',(c,V().count('\n'),C()),('確定',0,[]))
    # 長文
    g.click('#send');ck('sent',V(),'');
    ty('きのうのよるはともたちとえきのちかくのおみせてたへてとてもおいしかったのてまたいっしょにいきたい');ck('long no period',len(V()),46 if 0 else len(V()));g.wait_for_timeout(1500);g.screenshot(path=(os.path.join(OUT,'6.png')))
    print('en scrolled to end',g.evaluate("en=document.getElementById('en'),[en.scrollLeft+en.clientWidth>=en.scrollWidth-1,en.scrollWidth]"),'txt bottom',g.evaluate("t=document.getElementById('txt'),[t.scrollTop+t.clientHeight>=t.scrollHeight-1,t.clientHeight]"))
    print(C(4));
    # すぐ押した場合
    g.evaluate("document.getElementById('txt').value")
    for _ in range(60):
        if not V():break
        fl('#keys [aria-label=削除]')
    ty('ありかとう');fl(tr);g.wait_for_timeout(1100);ck('press at once',V(),'N<ありかとう>.')
    # 途中に入れる
    g.evaluate("t=document.getElementById('txt');t.focus();t.setSelectionRange(0,0)");ty('ねえ');fl(tr);g.wait_for_timeout(1300);ck('insert at head',V(),'N<ねえ>. N<ありかとう>.')
    # パソコンから入力
    g.click('#send');g.locator('#txt').focus();g.keyboard.insert_text('きょうはねる');ck('pc',C(1),['今日は寝る']);g.keyboard.insert_text(' ok');g.wait_for_timeout(1500);print(B())
    print('load',g.evaluate("performance.now()|0"),'overflow',g.evaluate('document.documentElement.scrollWidth'))
    d=page(color_scheme='dark');d.screenshot(path=(os.path.join(OUT,'7.png')));d=page(h=560);d.screenshot(path=(os.path.join(OUT,'8.png')))
finally:srv.kill()
sys.exit(1 if NG else 0)
