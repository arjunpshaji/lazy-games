# Keep constructors stripped by R8 full mode (AGP 9.x) for WorkManager and Room.
# androidx.room:room-runtime:2.2.5 and androidx.work:work-runtime:2.7.0 (pulled in by
# google_mobile_ads) only keep class names without their constructors, causing a startup crash:
# RuntimeException: Failed to create an instance of androidx.work.impl.WorkDatabase
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep class * extends androidx.work.InputMerger {
    <init>();
}
-keep class * extends androidx.work.Worker {
    <init>(...);
}
