"""全部のテストを動かす。 python tests/run_all.py"""
import os,subprocess,sys
d=os.path.dirname(os.path.abspath(__file__));bad=0
for f in('test_flick.py','test_mixed.py','test_sound.py'):
    r=subprocess.run([sys.executable,os.path.join(d,f)],capture_output=True,text=True,encoding='utf8',env={**os.environ,'PYTHONIOENCODING':'utf8'})
    ok=r.stdout.count('\nok ')+r.stdout.startswith('ok ');print(('成功' if r.returncode==0 else '失敗'),f,f'{ok}件')
    if r.returncode:bad=1;print('\n'.join(l for l in r.stdout.splitlines() if l.startswith(('NG','ERR'))) or r.stderr[-1500:])
sys.exit(bad)
