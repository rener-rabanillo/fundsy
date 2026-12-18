# R8 rules for release builds. The Flutter Gradle plugin adds this file to
# the release build type automatically.

# google_mlkit_text_recognition references the optional Chinese, Devanagari,
# Japanese and Korean recognizers. The app only bundles the default (Latin)
# model, so those classes are absent on purpose: don't fail the build on them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit looks some of its classes up by reflection. Shrunk by R8, text
# recognition failed in release builds only (a NullPointerException in
# InputImage, shown as "Something went wrong"), so keep its classes as they are.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google_mlkit_commons.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
