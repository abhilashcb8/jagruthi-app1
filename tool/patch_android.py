"""Run in CI after `flutter create`: sets app name, minSdk, Android 11+ intent queries,
keeps the .tflite model uncompressed, and relaxes the Kotlin/Java JVM-target check
(the tflite_flutter plugin compiles Java for 11 and Kotlin for 17)."""
import re, pathlib

# 1. AndroidManifest: app name + intent queries (phone dialer, maps, browser, camera)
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
print('patched AndroidManifest.xml')

# 2. App build file: minSdk 26 and keep .tflite uncompressed
for name in ['android/app/build.gradle.kts', 'android/app/build.gradle']:
    p = pathlib.Path(name)
    if not p.exists():
        continue
    g = p.read_text()
    kts = name.endswith('kts')
    g = re.sub(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion',
               'minSdk = 26' if kts else 'minSdkVersion 26', g)
    if 'noCompress' not in g:
        block = ('\n    androidResources {\n        noCompress += "tflite"\n    }\n' if kts
                 else '\n    aaptOptions {\n        noCompress "tflite"\n    }\n')
        g = re.sub(r'(android\s*\{)', r'\1' + block, g, count=1)
    p.write_text(g)
    print('patched', name)

# 3. gradle.properties: do not fail on plugins whose Java and Kotlin JVM targets differ
gp = pathlib.Path('android/gradle.properties')
props = gp.read_text() if gp.exists() else ''
if 'kotlin.jvm.target.validation.mode' not in props:
    props = props.rstrip('\n') + '\nkotlin.jvm.target.validation.mode=warning\n'
gp.write_text(props)
print('patched android/gradle.properties')
print(props)
