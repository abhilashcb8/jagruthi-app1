"""Export a trained timm model to TFLite (NHWC input, softmax output) and verify against PyTorch.
Usage: python3 export_tflite.py <model_name> <best.pth> <img_size> <out_dir>
"""
import sys, os, csv, json, subprocess, numpy as np, torch, timm
from PIL import Image
from torchvision import transforms as T

name, ckpt, S, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
os.makedirs(out, exist_ok=True); torch.set_num_threads(1)
CLASSES = ['Bidri', 'Deoni', 'Gir', 'Hallikar', 'Kenguri', 'Murrah', 'Sirohi']
m = timm.create_model(name, num_classes=7); m.load_state_dict(torch.load(ckpt, map_location='cpu')); m.eval()

class Wrap(torch.nn.Module):
    def __init__(s, m): super().__init__(); s.m = m
    def forward(s, x): return torch.softmax(s.m(x), 1)

w = Wrap(m).eval(); x = torch.randn(1, 3, S, S)
onnx_path = f'{out}/model.onnx'
torch.onnx.export(w, x, onnx_path, input_names=['input'], output_names=['probs'], opset_version=17, dynamo=False)
subprocess.run(['onnx2tf', '-i', onnx_path, '-o', f'{out}/tf', '-n', '-nuo', '-odrqt'], check=True, capture_output=True)
for f in os.listdir(f'{out}/tf'):
    if f.endswith('float16.tflite'): os.remove(f'{out}/tf/{f}')
tfl = [f for f in os.listdir(f'{out}/tf') if f.endswith('.tflite')]
print('tflite files:', tfl)

# verify float16 model on the test split
from ai_edge_litert.interpreter import Interpreter
cfg = timm.data.resolve_data_config({}, model=m)
ev = T.Compose([T.Resize(int(S * 1.143)), T.CenterCrop(S), T.ToTensor(), T.Normalize(cfg['mean'], cfg['std'])])
rows = [r for r in csv.DictReader(open('/home/claude/ds/combined/splits.csv')) if r['split'] == 'test']
res = {}
for f in sorted(tfl):
    it = Interpreter(model_path=f'{out}/tf/{f}'); it.allocate_tensors()
    inp, outp = it.get_input_details()[0], it.get_output_details()[0]
    agree = correct = 0; maxdiff = 0
    for r in rows:
        t = ev(Image.open(f"/home/claude/ds/combined/{r['path']}").convert('RGB')).unsqueeze(0)
        with torch.no_grad(): pt = w(t).numpy()[0]
        it.set_tensor(inp['index'], t.permute(0, 2, 3, 1).numpy().astype(np.float32)); it.invoke()
        pl = it.get_tensor(outp['index'])[0]
        agree += int(pt.argmax() == pl.argmax()); correct += int(CLASSES[pl.argmax()] == r['breed'])
        maxdiff = max(maxdiff, float(np.abs(pt - pl).max()))
    res[f] = dict(size_MB=round(os.path.getsize(f'{out}/tf/{f}') / 1e6, 2), input_shape=[int(v) for v in inp['shape']],
                  agree_with_torch=agree / len(rows), test_acc=correct / len(rows), max_prob_diff=maxdiff)
    print(f, res[f])
json.dump(res, open(f'{out}/verify.json', 'w'), indent=1)
