# Elite Macro Cycle: "Deload" Architecture Implementation

This plan implements Step 1 of the Elite Macro Cycle by separating "Current Streak" from "Total Clean Days" (Volume) in the ZeroSmoke app. This allows users to keep their progress (XP/Unlocked templates) even after a relapse.

## User Review Required

> [!IMPORTANT]
> The database schema for `UserStats` and `UserModel` will be updated to include total volume tracking. If the app is already in production, a migration might be needed (Isar handles adding fields gracefully, but we should ensure default values are set).

## Proposed Changes

### Core Models & Database

#### [MODIFY] [UserStats](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/domain/models/user_stats.dart)
- Add `totalVolumeSeconds` to track cumulative clean time across all streaks.

#### [MODIFY] [UserModel](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/auth/domain/models/user_model.dart)
- Add `totalVolumeDays` to stay in sync with `UserStats`.

#### [MODIFY] [IsarService](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/database/isar_service.dart)
- Ensure new fields are handled during save/load.

---

### Logic & Providers

#### [MODIFY] [UserStatsNotifier](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/providers/stats_provider.dart)
- Update `QuitStats` class to include `totalVolumeDuration`.
- Update `quitStats` provider to calculate total volume correctly.
- Implement `reportRelapse()` method to reset `quitDate` but accumulate volume.

#### [MODIFY] [UserNotifier](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/auth/presentation/providers/user_provider.dart)
- Update to support `totalVolumeDays`.

---

### UI Components

#### [MODIFY] [DashboardScreen](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/dashboard_screen.dart)
- Add a new UI element to display "Total Volume" (XP System) alongside the current streak ticker.

#### [MODIFY] [RelapseAutopsyScreen](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/recovery/presentation/screens/relapse_autopsy_screen.dart)
- Wire up the "ANALİZİ TAMAMLA" button to trigger the relapse logic and reset the current streak.

#### [MODIFY] [WallpaperStudioScreen](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/wallpaper/presentation/screens/wallpaper_studio_screen.dart)
- Change template unlocking logic to check against `totalVolumeDuration.inDays` instead of `currentStreak`.

## Verification Plan

### Automated Tests
- N/A (Project doesn't seem to have a robust test suite yet, but I will verify build success).

### Manual Verification
1.  Open the app and check the initial streak and volume.
2.  Go to the Relapse screen and report a failure.
3.  Verify that "Current Streak" resets to 0 but "Total Volume" remains and continues to accumulate.
4.  Check "Wallpaper Studio" and ensure previously unlocked templates remain unlocked if the volume is sufficient.
