"""Jagruthi breed classifier - partial fine-tuning on cached intermediate features.
Frozen: stem + blocks[:-1]. Trained: blocks[-1] + head. K augmented views per train image are cached.
Usage: python3 train_tail.py <model_name> <weights.pth> <img_size> <out_dir>
"""
import sys, os, csv, json, time, random, math
import numpy as np, torch, torch.nn as nn, torch.nn.functional as F
import timm
from PIL import Image
from torchvision import transforms as T

torch.set_num_threads(2); torch.manual_seed(42); random.seed(42); np.random.seed(42)
name, wpath, S, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
K = int(os.environ.get('VIEWS', 8)); os.makedirs(out, exist_ok=True)
ROOT = '/home/claude/ds/combined'
CLASSES = ['Bidri', 'Deoni', 'Gir', 'Hallikar', 'Kenguri', 'Murrah', 'Sirohi']
rows = list(csv.DictReader(open(f'{ROOT}/splits.csv')))
def load(split): return [r for r in rows if r['split'] == split]
tr, va, te = load('train'), load('val'), load('test')
log = open(f'{out}/log.txt', 'a')
def P(*a):
    s = ' '.join(str(x) for x in a); print(s, flush=True); log.write(s + '\n'); log.flush()

m = timm.create_model(name, pretrained=False, num_classes=1000)
m.load_state_dict(torch.load(wpath, map_location='cpu')); m.reset_classifier(len(CLASSES)); m.eval()
cfg = timm.data.resolve_data_config({}, model=m); mean, std = cfg['mean'], cfg['std']
aug = T.Compose([T.RandomResizedCrop(S, scale=(0.45, 1.0), ratio=(0.75, 1.33)), T.RandomHorizontalFlip(),
                 T.RandomApply([T.ColorJitter(0.35, 0.35, 0.3, 0.04)], p=0.8), T.RandomRotation(10),
                 T.RandomGrayscale(0.05), T.ToTensor(), T.Normalize(mean, std)])
ev = T.Compose([T.Resize(int(S * 1.143)), T.CenterCrop(S), T.ToTensor(), T.Normalize(mean, std)])

def front(x):
    x = m.conv_stem(x); x = m.bn1(x)
    for b in m.blocks[:-1]: x = b(x)
    return x
def tail(x):
    return head(m.blocks[-1](x))
is_mbv3 = 'mobilenetv3' in name
def head(x):
    if is_mbv3:
        return m.forward_head(x)           # global_pool, conv_head, act, flatten, classifier
    x = m.conv_head(x); x = m.bn2(x)
    return m.forward_head(x)

imgs = {r['path']: Image.open(f"{ROOT}/{r['path']}").convert('RGB') for r in rows}
def cache(rs, tf, views):
    feats = []
    with torch.inference_mode():
        for v in range(views):
            buf = []
            for i in range(0, len(rs), 32):
                x = torch.stack([tf(imgs[r['path']]) for r in rs[i:i + 32]])
                buf.append(front(x).half())
            feats.append(torch.cat(buf)); P(f'  cached view {v + 1}/{views}')
    return torch.stack(feats)  # V,N,C,H,W

t0 = time.time()
cpath = f'{out}/cache.pt'
if os.path.exists(cpath):
    Xtr, Xva, Xte = torch.load(cpath)
else:
    P(f'[{name}] caching train x{K}'); Xtr = cache(tr, aug, K)
    P('caching val/test'); Xva = cache(va, ev, 1)[0]; Xte = cache(te, ev, 1)[0]
    torch.save((Xtr, Xva, Xte), cpath)
P(f'cache shapes {tuple(Xtr.shape)} {tuple(Xva.shape)} in {time.time() - t0:.0f}s')
ytr = torch.tensor([CLASSES.index(r['breed']) for r in tr]); yva = torch.tensor([CLASSES.index(r['breed']) for r in va])
yte = torch.tensor([CLASSES.index(r['breed']) for r in te])

frozen = [m.conv_stem, m.bn1] + list(m.blocks[:-1])
fz = {id(p) for mod in frozen for p in mod.parameters()}
for p in m.parameters(): p.requires_grad = id(p) not in fz
train_mods = [c for n_, c in m.named_children() if n_ not in ('conv_stem', 'bn1', 'blocks')] + [m.blocks[-1]]
blk = {id(p) for p in m.blocks[-1].parameters()}
params = [{'params': list(m.blocks[-1].parameters()), 'lr': 3e-4},
          {'params': [p for p in m.parameters() if p.requires_grad and id(p) not in blk], 'lr': 1e-3}]
opt = torch.optim.AdamW(params, weight_decay=0.02)
EPOCHS = int(os.environ.get('EPOCHS', 25)); sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, EPOCHS)
cnt = torch.bincount(ytr, minlength=len(CLASSES)).float(); w = (1 / cnt)[ytr]

def predict(X, bs=64):
    for mod in train_mods: mod.eval()
    with torch.inference_mode():
        return torch.cat([tail(X[i:i + bs].float()).softmax(1) for i in range(0, len(X), bs)])
def bacc(p, y):
    pr = p.argmax(1); return float(np.mean([(pr[y == c] == c).float().mean() for c in range(len(CLASSES))]))

best, bad, patience = -1, 0, 6
for ep in range(EPOCHS):
    for mod in train_mods: mod.train()
    idx = torch.multinomial(w, len(ytr), replacement=True); tl = 0
    for i in range(0, len(idx), 32):
        b = idx[i:i + 32]; v = torch.randint(0, Xtr.shape[0], (len(b),))
        x = Xtr[v, b].float(); y = ytr[b]
        loss = F.cross_entropy(tail(x), y, label_smoothing=0.1)
        opt.zero_grad(); loss.backward(); opt.step(); tl += loss.item() * len(b)
    sched.step()
    pv = predict(Xva); ba = bacc(pv, yva); acc = float((pv.argmax(1) == yva).float().mean())
    P(f'ep {ep + 1:2d} loss {tl / len(idx):.3f} val_acc {acc:.3f} val_bacc {ba:.3f}')
    if ba > best:
        best, bad = ba, 0; torch.save(m.state_dict(), f'{out}/best.pth')
    else:
        bad += 1
        if bad >= patience: P('early stop'); break

m.load_state_dict(torch.load(f'{out}/best.pth'))
pv, pt = predict(Xva), predict(Xte)
np.save(f'{out}/val_probs.npy', pv.numpy()); np.save(f'{out}/test_probs.npy', pt.numpy())
res = dict(model=name, size=S, val_bacc=bacc(pv, yva), val_acc=float((pv.argmax(1) == yva).float().mean()),
           test_bacc=bacc(pt, yte), test_acc=float((pt.argmax(1) == yte).float().mean()),
           params_M=sum(p.numel() for p in m.parameters()) / 1e6, minutes=(time.time() - t0) / 60)
json.dump(res, open(f'{out}/result.json', 'w'), indent=1); P(json.dumps(res))
