import glob,os,csv,shutil,hashlib,collections
from PIL import Image,ImageOps
import imagehash
B={'bidri':'Bidri','bidari':'Bidri','deoni':'Deoni','dheoni':'Deoni','gir':'Gir','hallikar':'Hallikar','kenguri':'Kenguri','murrah':'Murrah','sirohi':'Sirohi'}
srcs=[]  # (priority, source, breed, path)
for d in glob.glob('shrunk/field/*'):
    srcs+= [(0,'field_drive',B[os.path.basename(d).lower()],f) for f in glob.glob(d+'/*.jpg')]
for d,b in [('/home/claude/data_raw/KENGURI','Kenguri'),('/home/claude/data_raw/SIROHI','Sirohi')]:
    srcs+= [(1,'project_web',b,f) for f in glob.glob(d+'/**/*.*',recursive=True)]
for d,b in [('Gir','Gir'),('Deoni','Deoni'),('Hallikar','Hallikar')]:
    srcs+= [(2,'github_web',b,f) for f in glob.glob(f'/home/claude/web_dataset/{d}/*')]
for d in glob.glob('shrunk/scraped/*'):
    srcs+= [(3,'scraped_bing',B[os.path.basename(d).lower()],f) for f in glob.glob(d+'/*.jpg')]
srcs.sort()
kept=[];drop=collections.Counter();cross=[]
out='combined'; shutil.rmtree(out,ignore_errors=True)
for pr,src,b,f in srcs:
    try:
        im=ImageOps.exif_transpose(Image.open(f)).convert('RGB')
    except Exception: drop['unreadable']+=1; continue
    if min(im.size)<96: drop['too_small']+=1; continue
    h=imagehash.phash(im); hit=None
    for k in kept:
        if h-k['h']<=6: hit=k;break
    if hit:
        if hit['breed']!=b: cross.append((src,b,f,hit['src'],hit['breed'],hit['path'])); drop['dup_other_breed']+=1
        else: drop['dup_'+src]+=1
        continue
    im.thumbnail((512,512))
    os.makedirs(f'{out}/{b}',exist_ok=True)
    n=f'{out}/{b}/{b.lower()}_{src}_{len(kept):05d}.jpg'; im.save(n,quality=90)
    kept.append(dict(h=h,breed=b,src=src,path=n,orig=f,w=im.size[0],ht=im.size[1]))
with open(f'{out}/manifest.csv','w',newline='') as fh:
    w=csv.writer(fh); w.writerow(['path','breed','source','original','phash'])
    for k in kept: w.writerow([k['path'][len(out)+1:],k['breed'],k['src'],k['orig'],str(k['h'])])
with open(f'{out}/cross_breed_conflicts.csv','w',newline='') as fh:
    csv.writer(fh).writerows([['dropped_src','dropped_breed','dropped_file','kept_src','kept_breed','kept_file']]+cross)
t=collections.Counter((k['breed'],k['src']) for k in kept)
srcl=['field_drive','project_web','github_web','scraped_bing']
print('breed'.ljust(10),*[s.ljust(13) for s in srcl],'total')
for b in sorted(set(B.values())):
    r=[t[(b,s)] for s in srcl]; print(b.ljust(10),*[str(x).ljust(13) for x in r],sum(r))
print('TOTAL',len(kept)); print(dict(drop)); print('cross-breed conflicts',len(cross))
