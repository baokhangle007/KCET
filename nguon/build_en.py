import json,re,sys
from vnx import *
src,out=sys.argv[1:3]; t=open(src,encoding='utf-8').read()
k=json.load(open('vn_list.json',encoding='utf-8')); M={}
def put(v,e): # giu dung khoang trang dau/cuoi nhu ban goc
    a=v[:len(v)-len(v.lstrip(' '))]; b=v[len(v.rstrip(' ')):]
    M[v]=(a+e.strip(' ')+b) if e.strip(' ') else e
for f in ('en1.txt','en2.txt'):
    for l in open(f,encoding='utf-8'):
        i,e=l.rstrip('\n').split('\t',1); s=k[int(i)]; put(s[1:-1],e)
for s in k:
    m=re.match(r'\[KIT_CET\] lỗi khởi tạo (\w+): $',s[1:-1])
    if m: M[s[1:-1]]='[KIT_CET] failed to start %s: '%m.group(1)
for l in open('en3.txt',encoding='utf-8'):
    v,e=l.rstrip('\n').split('\t'); M[v]=e
EXTRA={'** qua **':'** passed **','Alt Robo (theo acc main)':'Alt Robo (follow main)','Alt Robo: theo ':'Alt Robo: following ',' cho ':' for ','Royal Jelly cho':'Royal Jelly for','🤖 RBC xong':'🤖 RBC finished',' round** trong ':' rounds** in ','🤖 **RBC xong**: qua **':'🤖 **RBC finished**: passed **',' ong | Field: ':' bees | Field: ',': xong ':': done ','` trong config':'` in the config',') xong':') finished','\\" trong ':'\\" in ','Sau khi ':'After '}
M.update(EXTRA)
M.update(json.load(open('en_fix.json',encoding='utf-8')))
RUN=re.compile(r'(return|and|or|\.Text =|\.text =|\.status =|hint =|why =|kcEggWhy =|(?:Say|say|status|Status|dcSend|dcStatus|note|warn|log|Notify|notify|presetNotify|post|sendNote|antWhy|kcStickStatus|error|Kick)\((?:[^"()]*,)?)\s*$')
SKIP=re.compile(r'(has\(|tostring\(message\), |(?:word|which|first) == |string\.lower\(raw\) ~= )$')
items=[];miss={};static=set()
BI=[(t.index('local function '+n+'()'),t.index('lỗi khởi tạo '+n)-20) for n in ('kitcetTeamInit','kitcetPilotInit','kitcetAskInit','kitcetHopInit','kitcetStingInit','kitcetArtInit','kitcetSbInit','kitcetWayInit','kitcetFlowInit','kitcetCatchInit','kitcetMedalInit','kitcetLiftInit','kitcetYardInit','kitcetGoalInit','kitcetFinderInit','kitcetSleepInit','kitcetReportInit','kitcetFightInit','kitcetGuideInit','kitcetBoostInit','kitcetTimeInit','kitcetSoonInit','kitcetTrialInit','kitcetSmoothInit','kitcetBagInit','kitcetRoadInit','kitcetHistoryInit','kitcetSquadInit','kitcetLinkInit','kitcetRulesInit','kitcetHealthInit','kitcetCupInit','kitcetLabInit','kitcetBoardsInit','kitcetPagesInit','kitcetNewsInit','kitcetCatalogInit','kitcetRuneInit','kitcetLogInit','kitcetGiftInit','kitcetInboxInit','kitcetFeedInit','kitcetSelfInit','kitcetEasyInit','kitcetEggsInit','kitcetAdviceInit','kitcetPlanInit') if 'local function '+n+'()' in t] # ham da viet san 2 thu tieng
for a,b,s in scan(t):
    if any(x<=a<y for x,y in BI): continue
    if not V.search(s) and s[1:-1] not in EXTRA: continue
    before=t[max(0,a-160):a]; line=before.split('\n')[-1]
    if SKIP.search(line) or 'áàảãạ' in s or re.match(r'["\'](éèẻ|íìỉ|óòỏ|úùủ|ýỳỷ|đĐ)',s): continue
    if re.search(r'_G\.KcT\((?:"(?:\\.|[^"\\\n])*"), $|\bT\((?:"(?:\\.|[^"\\\n])*"), $|\badd\(.*, $',before) and t.count('\n',0,a)>1000: continue # da co ban tieng Anh ben canh
    v=s[1:-1]
    if v not in M: miss[v]=t.count('\n',0,a)+1; continue
    nxt=t[b:b+4].lstrip(); prv=before.rstrip()
    frag=nxt.startswith('..') or prv.endswith('..')
    mode='frag' if frag else 'run' if RUN.search(line) else 'static'
    if mode=='static': static.add(v)
    items.append((a,b,s,v,mode))
for v,l in miss.items(): print('THIEU',l,v[:120])
if miss: sys.exit(1)
o=[];p=0;D={};names={}
for a,b,s,v,mode in items:
    q=s[0]; e=q+M[v]+q; o.append(t[p:a]); p=b
    if mode=='static' or (v in static and mode=='run'): o.append(e); D.setdefault(M[v],s)
    else: o.append('_G.KcT(%s, %s)'%(e,s))
    if mode=='run': D.setdefault(M[v],s)
    if re.search(r'\.Add(Switch|Folder|Dropdown|Slider|Button|TextBox|Tab)\($|controls\[$|kitcetBeesmasFolder\($',t[max(0,a-60):a]) : names.setdefault(M[v],set()).add(v)
o.append(t[p:]); r=''.join(o)
for e,vs in names.items():
    if len(vs)>1: print('TRUNG TEN',e,vs)
i=r.index('	local viDict = {\n')+len('	local viDict = {\n'); j=r.index('ui.Tr = function(text)'); have=set(re.findall(r'\n\t\t\["((?:\\.|[^"\\])*)"\] =',r[i-1:j]))
add=''.join('\t\t["%s"] = %s,\n'%(e,s) for e,s in D.items() if e not in have and s[0]=='"')
r=r[:i]+add+r[i:]
a='_G.KitcetModernUI = true\n'; assert r.count(a)==1
if '_G.KcT = function' not in r:
 r=r.replace(a,a+'-- b136: câu ghép có sẵn 2 thứ tiếng, mặc định tiếng Anh\n_G.KcLangVi = false\n_G.KcT = function(en, vi) return _G.KcLangVi and vi or en end\n')
if '_G.KcLangVi = lang ==' not in r:
    a='	state.language = (lang == "vi") and "vi" or "en"\n'; assert r.count(a)==1
    r=r.replace(a,a+'	_G.KcLangVi = lang == "vi"\n')
# gia tri da luu bang tieng Viet trong config -> tieng Anh
a='	if type(c.vars)=="table" and c.vars.walkspeed~=nil'; assert r.count(a)==1
VAL=json.load(open('en_values.json',encoding='utf-8'))
r=r.replace(a,'	if not self.kcEn then self.kcEn={%s} end\n	local function kcSwap(node,depth) local moved for key,value in pairs(node) do if type(value)=="string" and self.kcEn[value] then node[key]=self.kcEn[value] elseif type(value)=="table" and depth<4 then kcSwap(value,depth+1) end if type(key)=="string" and self.kcEn[key] then moved=moved or {} moved[key]=self.kcEn[key] end end if moved then for old,new in pairs(moved) do if node[new]==nil then node[new]=node[old] end node[old]=nil end end end\n	kcSwap(c,0)\n'%','.join('["%s"]="%s"'%(v,M[v]) for v in VAL)+a)
open(out,'w',encoding='utf-8',newline='\n').write(r)
json.dump(M,open('en_map.json','w',encoding='utf-8'),ensure_ascii=False)
from collections import Counter
print(Counter(x[4] for x in items),'tu dien them',add.count('\n'))
left=Counter()
