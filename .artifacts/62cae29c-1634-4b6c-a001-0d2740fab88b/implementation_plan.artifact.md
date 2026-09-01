# Implementation Plan - Motivation Card Integration

This plan details the steps to integrate a daily motivation slogan from a JSON asset file into the `DashboardScreen` using MVVM architecture and Clean Code principles.

## Proposed Changes

### 1. Project Configuration

#### [MODIFY] [libs.versions.toml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/gradle/libs.versions.toml)
- Add `kotlinx-serialization` version and library.
- Add `kotlin-serialization` plugin.

#### [MODIFY] [build.gradle.kts (root)](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/build.gradle.kts)
- Apply `kotlinx-serialization` plugin.

#### [MODIFY] [app/build.gradle.kts](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/build.gradle.kts)
- Apply `kotlinx-serialization` plugin.
- Add `kotlinx-serialization-json` dependency.

### 2. Data Layer

#### [NEW] `Slogan.kt` (in `com.example.zerosmoke.core.data.model`)
- Define `@Serializable` data class for slogan objects.

#### [NEW] `SloganRepository.kt` (in `com.example.zerosmoke.core.data`)
- Implement a function to read and parse `zero_smoke_slogan.json` from assets using `kotlinx.serialization`.

### 3. Business Logic

#### [MODIFY] [MainViewModel.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/ui/MainViewModel.kt)
- Initialize `SloganRepository`.
- Load all slogans into a list.
- Expose `currentSlogan: StateFlow<String?>`.
- Update `currentSlogan` within the `startUiTicker` logic based on `stats.days % 365`.

### 4. UI Layer

#### [MODIFY] [DashboardScreen.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/features/dashboard/DashboardScreen.kt)
- Add `MotivationCard` composable using Material 3 `Card`, `Icon` (FormatQuote), and elegant typography.
- Update `DashboardScreen` to accept `slogan: String?` as a parameter.
- Place `MotivationCard` at the top of the `Column`, before the timer.

#### [MODIFY] [MainActivity.kt](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/app/src/main/java/com/example/zerosmoke/MainActivity.kt)
- Observe `viewModel.currentSlogan` as state.
- Pass the slogan to `DashboardScreen`.

## Verification Plan

### Automated Tests
- Verify that the app builds successfully after adding dependencies.

### Manual Verification
- Check the Dashboard to see if the motivation card appears at the top.
- Verify that the slogan changes correctly based on the days since quitting (or mock the days to test).
