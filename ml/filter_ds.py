import timm,torch,glob,csv
from PIL import Image
m=timm.create_model('resnet50',pretrained=False,num_classes=1000)
m.load_state_dict(torch.load('weights/resnet50_ram-a26f946b.pth',map_location='cpu')); m.eval()
cfg=timm.data.resolve_data_config({},model=m); tf=timm.data.create_transform(**cfg)
torch.set_num_threads(2)
LIVE=set(range(339,358))|{341,342,343}  # horse..llama: ungulates incl ox, water buffalo, ram, ibex
fs=sorted(glob.glob('ds/combined/*/*.jpg')); rows=[]
B=32
with torch.inference_mode():
    for i in range(0,len(fs),B):
        x=torch.stack([tf(Image.open(f).convert('RGB')) for f in fs[i:i+B]])
        p=m(x).softmax(1)
        for f,pp in zip(fs[i:i+B],p):
            top=pp.topk(5); live=float(pp[list(LIVE)].sum()); anim=float(pp[:398].sum())
            rows.append([f,anim,live,int(top.indices[0]),float(top.values[0]),int(any(int(t) in LIVE for t in top.indices))])
with open('ds/animal_scores.csv','w',newline='') as fh:
    w=csv.writer(fh); w.writerow(["path","p_animal","p_livestock",'top1','top1_p','livestock_in_top5']); w.writerows(rows)
print(len(rows))
