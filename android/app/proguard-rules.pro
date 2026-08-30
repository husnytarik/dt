# Flutter wrapper – keep the embedding entry points R8 can't see through JNI.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

# Keep annotations and generic signatures (plugin reflection, Hive type ids).
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
