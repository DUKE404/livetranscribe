# WorkManager (a dependency of the Mobile Ads SDK) creates its Room database by
# reflection. R8 full mode drops the constructor, and the app then crashes
# before the first frame, in release builds only.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
