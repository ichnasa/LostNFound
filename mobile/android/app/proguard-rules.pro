# Pertahankan kelas ML Kit & Google Play Services agar tidak di-strip R8
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }

# Model aksara non-Latin tidak disertakan; abaikan referensinya saat R8.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
