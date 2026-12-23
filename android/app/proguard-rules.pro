# Keep generated Room database classes and their default constructors
# (work-runtime 2.7.0 / room-runtime 2.2.5 pulled in by play-services-ads
# omits `<init>()` under AGP 9.x R8 full mode, crashing on launch).
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
}
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# Keep WorkManager / AndroidX Startup initializers and workers
-keep class * extends androidx.startup.Initializer {
    public <init>();
    *;
}
-keep class * extends androidx.work.Worker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# Keep Google Mobile Ads classes invoked via reflection
-keep class com.google.android.gms.ads.** { *; }
-keep class io.flutter.plugins.googlemobileads.** { *; }
