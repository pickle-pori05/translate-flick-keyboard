"""読み上げの開始・停止と、再生中の印のテスト"""
import os,sys
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));OUT=os.path.join(ROOT,'tests','out');os.makedirs(OUT,exist_ok=True);NG=0
def bad(*a):
    global NG;NG+=1
    if a:print(*a)
from playwright.sync_api import sync_playwright as PW
import glob,subprocess,time
srv=subprocess.Popen([sys.executable,'-m','http.server','8127','-d',os.path.join(ROOT,'web')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);time.sleep(1)
try:
  with PW() as p:
    ex=glob.glob('/opt/pw-browsers/chromium-*/chrome-linux*/chrome');b=p.chromium.launch(executable_path=ex[0]) if ex else p.chromium.launch()
    g=b.new_context(viewport={'width':390,'height':760}).new_page();g.add_init_script("window.claude={use:async n=>n==='tts'?{stop:async()=>{},speak:()=>new Promise(r=>setTimeout(r,2000))}:null}");g.on('pageerror',lambda e:bad('ERR',e));g.goto('http://localhost:8127/index.html');g.wait_for_function("document.querySelector('#cand button')")
    v=lambda:g.is_visible('#play')
    def ck(n,a,e):
        print('ok ' if a==e else 'NG ',n,a)
        if a!=e:bad()
    def sw(dx):
        r=g.locator('.tr').bounding_box();x,y=r['x']+30,r['y']+20;g.mouse.move(x,y);g.mouse.down();g.mouse.move(x+dx,y,steps=2);g.mouse.up()
    ck('before',v(),False);sw(15);g.wait_for_timeout(100);ck('playing',v(),True);g.wait_for_timeout(500);g.wait_for_timeout(2500);ck('ended',v(),False)
    sw(15);g.wait_for_timeout(100);g.click('#keys button:text-is("か")');ck('typing stops',v(),False)
finally:srv.kill()
sys.exit(1 if NG else 0)
