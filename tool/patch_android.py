"""Run in CI after `flutter create`: sets app name, minSdk, and Android 11+ intent queries."""
import re, pathlib

man = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = man.read_text()
s = re.sub(r'android:label="[^"]*"', 'android:label="Jagruthi"', s)
queries = """    <queries>
        <intent><action android:name="android.intent.action.PROCESS_TEXT"/><data android:mimeType="text/plain"/></intent>
        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="geo"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
        <intent><action android:name="android.media.action.IMAGE_CAPTURE"/></intent>
    </queries>
"""
s = re.sub(r'\s*<queries>.*?</queries>\s*', '\n', s, flags=re.S)
s = s.replace('</manifest>', queries + '</manifest>')
man.write_text(s)

for name in ['android/app/build.gradle.kts', 'android/app/build.gradle']:
    p = pathlib.Path(name)
    if not p.exists():
        continue
    g = p.read_text()
    g = re.sub(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion', lambda m: 'minSdk = 26' if name.endswith('kts') else 'minSdkVersion 26', g)
    # keep .tflite uncompressed so the interpreter can memory-map it
    if 'noCompress' not in g:
        block = '\n    androidResources {\n        noCompress += "tflite"\n    }\n' if name.endswith('kts') else '\n    aaptOptions {\n        noCompress "tflite"\n    }\n'
        g = re.sub(r'(android\s*\{)', r'\1' + block, g, count=1)
    p.write_text(g)
    print('patched', name)
print(man.read_text())
