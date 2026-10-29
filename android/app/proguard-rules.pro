# Flutter Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.fullScreen.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }

# Isar Rules
-keep class io.isar.** { *; }
-dontwarn io.isar.**

# WorkManager / Desugaring Rules
-keep class androidx.work.** { *; }
-dontwarn com.google.errorprone.annotations.**
