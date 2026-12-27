import re,sys
from vnx import V
t=open('KCET_bq.html',encoding='utf-8').read()
P=[l.rstrip('\n').split('\t') for l in open('web_en.txt',encoding='utf-8') if '\t' in l]
for a,b in sorted(P,key=lambda p:-len(p[0])):
    if a not in t: print('KHONG THAY',a[:70]) if len(a)<9999 else 0
    t=t.replace(a,b)
t=t.replace('lang="vi"','lang="en"')
for i,l in enumerate(t.split('\n'),1):
    c=re.sub(r'(^|\s)//.*$','',l); c=re.sub(r'/\*.*?\*/','',c)
    if V.search(c): print('CON',i,c.strip()[:200])
open('bq_en.html','w',encoding='utf-8',newline='\n').write(t)
