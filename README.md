# Apex Eleven (batch 1)
Godot 4.4.1, Compatibility renderer, arm64-v8a.

1. Create a GitHub repo and push the CONTENTS of this folder to `main` (include the hidden `.github` folder).
2. Actions tab > Build APK (runs on push, or "Run workflow").
3. Download the `apex-eleven-apk` artifact, unzip it, open the APK on the Note 9 and allow "install unknown apps".
4. Optional release signing: add secrets ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS (key password = store password).
5. Profiling: FPS is shown in the top bar. For frame times, enable Developer options > Profile HWUI rendering, or use `adb logcat -s godot` for errors.

Controls: left half = joystick; PASS, SHOOT (hold for power; tackles when you don't have the ball), SPRINT.

Defending buttons: SWITCH, PRESS (hold), TACKLE, SLIDE. Attacking: hold PASS for a driven pass, swipe up on THROUGH to lob, drag sideways on SHOOT to curl, tap SPRINT to feint. Full stick also sprints.
