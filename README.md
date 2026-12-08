# Jagruthi — Livestock Breed Identification (Beta)

**Veterinary College Bidar** · Powered by **AI-Powered Healthcare CoE, JSSATE Bengaluru**

Android app (Flutter) that identifies 7 breeds from one photo, fully offline, and guides the farmer to care.

| Breed | Species | Type |
|---|---|---|
| Bidri | Goat | Meat |
| Deoni | Cattle | Dual-purpose |
| Gir | Cattle | Dairy |
| Hallikar | Cattle | Draught |
| Kenguri | Sheep | Meat |
| Murrah | Buffalo | Dairy |
| Sirohi | Goat | Dual-purpose |

## Model (v1, 29 Nov 2026)
EfficientNet-B2 (ImageNet-pretrained, last stage + head fine-tuned) on dataset v1 (2,241 images).
Test accuracy 94.2% (95% CI 91.5–96.7%), balanced accuracy 92.5%. Shipped as float32 TFLite (31 MB),
verified identical to PyTorch on all 330 test images. Below 50% confidence the app asks for a retake
(covers ~7% of photos; accuracy above the threshold 97.4% on validation). See `ml/`.

## Build the APK (no local setup needed)
1. Create a GitHub repository and push this folder (branch `main`).
2. GitHub Actions (`.github/workflows/build-apk.yml`) generates the Android project, builds the release APK
   and uploads it as the artifact **Jagruthi-beta-apk** (Actions tab → latest run → Artifacts).
3. Install on Android 8.0+ (allow "install from unknown sources").

Local build (optional): `flutter create --platforms=android --org in.ac.jssateb --project-name jagruthi . && python3 tool/patch_android.py && flutter build apk --release`

## Structure
- `lib/` — app (screens: home, result + health check, contact doctor, history)
- `assets/model/` — TFLite model + `model_meta.json` (labels, input size, normalisation, threshold)
- `assets/data/breeds.json` — breed cards, vital signs, vaccines, checklists (EN + Kannada) — **edit here; vet review required**
- `ml/` — training, export and evaluation scripts, model report

## Privacy
No login, no uploads. Photos and history stay on the phone. Location is never read by the app;
"Nearby vets" hands off to Google Maps.

Disclaimer: guidance only; always confirm with a veterinarian.
