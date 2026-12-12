# R8 rules for release builds. The Flutter Gradle plugin adds this file to
# the release build type automatically.

# google_mlkit_text_recognition references the optional Chinese, Devanagari,
# Japanese and Korean recognizers. The app only bundles the default (Latin)
# model, so those classes are absent on purpose: don't fail the build on them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
