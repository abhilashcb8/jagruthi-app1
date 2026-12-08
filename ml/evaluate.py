"""Per-breed report, field-only accuracy, bootstrap 95% CIs, confusion matrix figure for each trained model."""
import csv, json, numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
CLASSES = ['Bidri', 'Deoni', 'Gir', 'Hallikar', 'Kenguri', 'Murrah', 'Sirohi']
rows = [r for r in csv.DictReader(open('/home/claude/ds/combined/splits.csv')) if r['split'] == 'test']
y = np.array([CLASSES.index(r['breed']) for r in rows]); field = np.array([r['origin'] == 'field' for r in rows])
rng = np.random.default_rng(0)

def bacc(p, t): return np.mean([(p[t == c] == c).mean() for c in range(7) if (t == c).any()])
def ci(fn, p, t, n=2000):
    v = [fn(p[i], t[i]) for i in (rng.integers(0, len(t), len(t)) for _ in range(n))]
    return [round(float(np.percentile(v, 2.5)), 3), round(float(np.percentile(v, 97.5)), 3)]

report = {}
for tag, d in [('MobileNetV3-Large', 'out_mbv3'), ('EfficientNet-B0', 'out_b0'), ('EfficientNet-B2', 'out_b2')]:
    try: P = np.load(f'{d}/test_probs.npy'); res = json.load(open(f'{d}/result.json'))
    except FileNotFoundError: continue
    p = P.argmax(1); acc = lambda a, b: (a == b).mean()
    per = {}
    for c, n in enumerate(CLASSES):
        tp = ((p == c) & (y == c)).sum(); fp = ((p == c) & (y != c)).sum(); fn = ((p != c) & (y == c)).sum()
        pr = tp / max(tp + fp, 1); rc = tp / max(tp + fn, 1)
        per[n] = dict(n=int((y == c).sum()), precision=round(float(pr), 3), recall=round(float(rc), 3),
                      f1=round(float(2 * pr * rc / max(pr + rc, 1e-9)), 3))
    report[tag] = dict(test_acc=round(float(acc(p, y)), 3), test_acc_ci=ci(acc, p, y),
                       test_bacc=round(float(bacc(p, y)), 3), test_bacc_ci=ci(bacc, p, y),
                       field_only_acc=round(float(acc(p[field], y[field])), 3), field_n=int(field.sum()),
                       val_bacc=round(res['val_bacc'], 3), params_M=round(res['params_M'], 2), per_breed=per)
    cm = np.zeros((7, 7), int)
    for a, b in zip(y, p): cm[a, b] += 1
    fig, ax = plt.subplots(figsize=(6, 5)); ax.imshow(cm, cmap='Blues')
    for i in range(7):
        for j in range(7): ax.text(j, i, cm[i, j], ha='center', va='center', color='white' if cm[i, j] > cm.max() / 2 else '#0B3558', fontsize=10)
    ax.set_xticks(range(7), CLASSES, rotation=35, ha='right'); ax.set_yticks(range(7), CLASSES)
    ax.set_xlabel('Predicted'); ax.set_ylabel('True'); ax.set_title(f'{tag} — test set (n={len(y)})')
    fig.tight_layout(); fig.savefig(f'{d}/confusion.png', dpi=150); plt.close(fig)
json.dump(report, open('model_report.json', 'w'), indent=1)
for k, v in report.items():
    print(k, {a: b for a, b in v.items() if a != 'per_breed'})
    print('   ', {n: d['f1'] for n, d in v['per_breed'].items()})
