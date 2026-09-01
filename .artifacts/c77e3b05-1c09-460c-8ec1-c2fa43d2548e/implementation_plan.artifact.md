# ZeroSmoke Anti-Addiction & Performance Dashboard Migration Plan

Transform ZeroSmoke from a gamified tree-growing app into a high-performance, data-driven dashboard using Isar and Riverpod.

## User Review Required

> [!IMPORTANT]
> This migration involves removing the tree-growing mechanics and Cloudflare R2 CDN integration. The UI will shift to a "True Black" OLED-optimized theme.

> [!WARNING]
> Existing user data related to tree growth will be deprecated. We will focus on migration of core smoking cessation data (quit date, etc.) to the new Isar schema.

## Proposed Changes

### Core Foundation & UI (STEP 1)

#### [MODIFY] [pubspec.yaml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/pubspec.yaml)
- Add: `workmanager`, `home_widget`, `pdf`, `printing`, `fl_chart`, `vibration`.
- Remove: `archive`, `lottie` (optional, if not needed), `geolocator` (if we don't need location-based sky engine anymore).

#### [MODIFY] [lib/core/theme.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/theme.dart)
- Implement `True Black (#000000)` OLED dark mode.
- Define Monospace font styles for counters.

### Data & State Management (STEP 2)

#### [NEW] [lib/core/database/isar_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/database/isar_service.dart)
- Setup Isar with collections: `UserStats`, `UrgeLog`, `Achievement`.

#### [NEW] [lib/features/dashboard/domain/models/urge_log.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/domain/models/urge_log.dart)
- Model for tracking crisis moments and "Relapse Autopsy" data.

### Dashboard & Telemetry (STEP 3)

#### [MODIFY] [lib/features/dashboard/presentation/screens/dashboard_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/dashboard_screen.dart)
- Implement high-performance counters for financial/health metrics.
- Integrate "Dream Chest" progress bar.

#### [NEW] [lib/features/dashboard/presentation/widgets/health_metrics_card.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/widgets/health_metrics_card.dart)
- Visual metrics for lung capacity, blood pressure, etc.

### Crisis Management (STEP 4)

#### [NEW] [lib/features/dashboard/presentation/widgets/crisis_heatmap.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/widgets/crisis_heatmap.dart)
- GitHub-style heatmap for urge logs.

#### [NEW] [lib/features/recovery/presentation/screens/relapse_autopsy_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/recovery/presentation/screens/relapse_autopsy_screen.dart)
- Questionnaire for relapse analysis.

### Monetization & Production (STEP 5)

#### [MODIFY] [lib/core/services/revenuecat_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/services/revenuecat_service.dart)
- Configure Pro features (Heatmap, PDF Export).

## Verification Plan

### Automated Tests
- `flutter test` for Isar data integrity and Riverpod state transitions.

### Manual Verification
- Verify OLED Black theme on device.
- Test "Urge" logging and heatmap rendering.
- Verify PDF report generation.
