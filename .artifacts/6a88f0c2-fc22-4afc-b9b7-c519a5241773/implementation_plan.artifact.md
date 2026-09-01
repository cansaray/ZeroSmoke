# Sun and Water Progress Rings Implementation Plan

Replace numerical credit indicators with visual progress rings and implement "active effect" durations for the tree care system.

## Proposed Changes

### [Component] Domain Models

#### [MODIFY] [tree_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/achievements/domain/models/achievement_model.dart)
*   Add `sunActiveUntil` (DateTime?) and `waterActiveUntil` (DateTime?) fields to track the duration of applied care.
*   Update `copyWith` to include these new fields.

### [Component] State Management

#### [MODIFY] [dashboard_provider.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/providers/dashboard_provider.dart)
*   Update `useSun` to set `sunActiveUntil` to `now + 2 hours`.
*   Update `useWater` to set `waterActiveUntil` to `now + 12 hours`.
*   (Optional) Add logic to ensure effects don't stack indefinitely but refresh the duration.

### [Component] Presentation Layer

#### [MODIFY] [dashboard_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/dashboard_screen.dart)
*   Redesign `_miniCreditButton` to remove the badge and add a `CircularProgressIndicator` around the icon.
*   The ring will represent credit accumulation (0-20 scale).
*   Add visual feedback (glow or color pulse) when an effect is currently active (`DateTime.now().isBefore(activeUntil)`).

## Verification Plan

### Automated Tests
*   Run `flutter test` (if applicable) to ensure model serialization still works.
*   Note: Isar code generation (`build_runner`) will be required.

### Manual Verification
1.  Open the app and check the new Sun/Water button designs.
2.  Earn credits and verify the rings fill up.
3.  Click a button and verify the credit decreases and the button shows an "active" state.
4.  Wait (or simulate time) to see the active state expire.
