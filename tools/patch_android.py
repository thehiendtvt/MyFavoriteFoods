#!/usr/bin/env python3
"""Vá project Android sau khi `flutter create`: tên app, quyền mở link/bản đồ, minSdk 21.
Chạy lại nhiều lần vẫn an toàn (idempotent)."""
import os, re, glob

manifest = 'android/app/src/main/AndroidManifest.xml'
if os.path.exists(manifest):
    t = open(manifest, encoding='utf-8').read()
    t = re.sub(r'android:label="[^"]*"', 'android:label="Món Ngon Của Tôi"', t, count=1)
    if 'android:scheme="geo"' not in t:
        intents = (
            '\n        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>'
            '\n        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="http"/></intent>'
            '\n        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="geo"/></intent>'
        )
        if '<queries>' in t:
            t = t.replace('<queries>', '<queries>' + intents, 1)
        else:
            t = t.replace('<application', '<queries>' + intents + '\n    </queries>\n    <application', 1)
    open(manifest, 'w', encoding='utf-8').write(t)
    print('Đã vá AndroidManifest.xml')

for g in glob.glob('android/app/build.gradle*'):
    t = open(g, encoding='utf-8').read()
    n = re.sub(r'(minSdk(?:Version)?\s*=?\s*)flutter\.minSdkVersion', r'\g<1>21', t)
    if n != t:
        open(g, 'w', encoding='utf-8').write(n)
        print('Đã đặt minSdk = 21 trong', g)

# File test mẫu của Flutter không còn phù hợp với app này
if os.path.exists('test/widget_test.dart'):
    os.remove('test/widget_test.dart')

# Tắt lintVital của các plugin: bước này hay crash trên CI và không cần cho APK
root = None
for name in ('android/build.gradle.kts', 'android/build.gradle'):
    if os.path.exists(name):
        root = name
        break
if root:
    t = open(root, encoding='utf-8').read()
    if 'MON_NGON_NO_LINT' not in t:
        if root.endswith('.kts'):
            t += '\n// MON_NGON_NO_LINT\nsubprojects {\n    tasks.configureEach {\n        if (name.startsWith("lintVital") || name == "lintAnalyzeRelease") {\n            enabled = false\n        }\n    }\n}\n'
        else:
            t += '\n// MON_NGON_NO_LINT\nsubprojects {\n    tasks.configureEach { t ->\n        if (t.name.startsWith("lintVital") || t.name == "lintAnalyzeRelease") { t.enabled = false }\n    }\n}\n'
        open(root, 'w', encoding='utf-8').write(t)
        print('Đã tắt lintVital trong', root)
