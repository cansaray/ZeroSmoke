# Implementation Plan - Bottom Navigation Bar Redesign

This plan aims to improve the visual appearance of the bottom navigation bar by enlarging icons, labels, and the bar itself, while ensuring the SOS button animation is fully visible.

## Proposed Changes

### [Component Name] Dashboard Navigation

#### [MODIFY] [main_navigation_screen.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/presentation/screens/main_navigation_screen.dart)

- **Increase Bottom Bar Height**: Update `height` from `66` to `80` to provide more space for larger icons and labels.
- **Adjust SOS Button Space**: Increase the horizontal gap for the SOS button from `52` to `76`.
- **Enlarge Navigation Items**:
    - Increase icon size from `22` to `26`.
    - Increase label font size from `7.5` to `11`.
    - Add more spacing between icon and label.
- **Improve SOS Button Positioning**: Centering the `UrgeButton` more precisely on the newly enlarged bar.
- **Enhance Visuals**:
    - Soften the glass effect with better opacity values.
    - Strengthen the shadow for more depth.
    - Improve the border definition.

## Verification Plan

### Manual Verification
- Deploy the app to the device.
- Verify that navigation icons are significantly larger and more readable.
- Check the SOS button animation (pulse rings) to ensure it is no longer clipped.
- Confirm the overall layout feels balanced and professional.
