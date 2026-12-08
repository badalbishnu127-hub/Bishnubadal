# flutter_local_notifications uses Gson with generic types.
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
# Google Maps / Play services
-keep class com.google.android.gms.maps.** { *; }
-dontwarn com.google.android.play.core.**
