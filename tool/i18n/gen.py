import sys,re,importlib
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
# Akar repo = dua tingkat di atas folder ini (dulu jalur tetap /home/claude/infinity-repo).
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
mods=sys.argv[1:]
T={}
for m in mods:
    mod=importlib.import_module(m)
    for i,en,zh in mod.T: T[i]=(en,zh)
# Sejak v7.5.0 hanya kunci yang benar-benar dipakai yang ditulis: kunci yang
# tidak muncul sebagai teks di lib/ (selain file terjemahan) atau di tests/
# adalah sisa fitur yang sudah dihapus atau teks yang sudah diganti.
def literals(src):
    out=[];i=0;n=len(src)
    while i<n:
        c=src[i]
        if src.startswith('//',i):
            j=src.find('\n',i);i=n if j<0 else j;continue
        if src.startswith('/*',i):
            j=src.find('*/',i);i=n if j<0 else j+2;continue
        if c in "'\"":
            raw=src.startswith('r'+c,i-1) and (i<2 or not src[i-2].isalnum())
            triple=src.startswith(c*3,i);qq=c*3 if triple else c
            j=i+len(qq);buf=[]
            while j<n and not src.startswith(qq,j):
                if src[j]=='\\' and not raw:
                    nx=src[j+1];buf.append({'n':'\n','t':'\t'}.get(nx,nx));j+=2;continue
                if src[j]=='\n' and not triple: break
                buf.append(src[j]);j+=1
            out.append((i,j+len(qq),''.join(buf)));i=j+len(qq);continue
        i+=1
    merged=[]
    for a,b,t in out:
        if merged and src[merged[-1][1]:a].strip()=='':
            pa,pb,pt=merged[-1];merged[-1]=(pa,b,pt+t)
        else: merged.append((a,b,t))
    return [t for _,_,t in merged]
import glob
used=set();corpus=[]
for f in glob.glob(os.path.join(ROOT,'lib','**','*.dart'),recursive=True)+glob.glob(os.path.join(ROOT,'tests','*.dart')):
    if re.search(r'4[89]_terjemahan',f): continue
    src=open(f,encoding='utf-8').read()
    used.update(literals(src));corpus.append(src)
corpus='\n'.join(l for c in corpus for l in c.split('\n') if not l.lstrip().startswith('//'))
def in_source(k):
    # Teks di dalam interpolasi ('${tr('...')}') tidak terbaca oleh literals();
    # cari bentuk tertulisnya langsung di kode.
    e=k.replace('\\','\\\\').replace('\n','\\n').replace('$','\\$')
    return ("'"+e.replace("'","\\'")+"'") in corpus or ('"'+e.replace('"','\\"')+'"') in corpus
drop=[k for k in T if k not in used and not in_source(k)]
if len(drop)>len(T)*0.4:
    sys.exit(f'BERHENTI: {len(drop)} dari {len(T)} kunci tidak ditemukan di kode; cek dulu')
for k in drop: del T[k]
print(len(drop),'kunci tidak dipakai dibuang')
bad=0
def ph(s): return sorted(re.findall(r'\{\d+\}',s))
for i,(en,zh) in T.items():
    if ph(i)!=ph(en) or ph(i)!=ph(zh):
        print('PLACEHOLDER MISMATCH',repr(i)); bad+=1
def q(s):
    return "'"+s.replace('\\','\\\\').replace("'","\\'").replace('$','\\$').replace('\n','\\n')+"'"
def emit(idx,name,doc):
    lines=[f'// {doc}','const Map<String, String> %s = {'%name]
    for i,v in T.items(): lines.append(f'  {q(i)}: {q(v[idx])},')
    lines.append('};')
    return '\n'.join(lines)+'\n'
pat=open(os.path.join(ROOT,'lib/src/48_terjemahan_en.dart'),encoding='utf-8').read()
m=re.search(r'/// Pola untuk.*',pat,re.S)
patblock=m.group(0) if m else ''
open(os.path.join(ROOT,'lib/src/48_terjemahan_en.dart'),'w',encoding='utf-8').write("part of '../main.dart';\n\n// Terjemahan English. Kunci = teks Indonesia di kode. {0}, {1} = isian.\n// File ini dibuat dari daftar terjemahan; tambah entri baru di bagian bawah.\n"+emit(0,'kEnStrings','English')+'\n'+patblock)
open(os.path.join(ROOT,'lib/src/49_terjemahan_zh.dart'),'w',encoding='utf-8').write("part of '../main.dart';\n\n// Terjemahan 简体中文. Kunci = teks Indonesia di kode. {0}, {1} = isian.\n"+emit(1,'kZhStrings','简体中文'))
print(len(T),'entri; masalah',bad)
