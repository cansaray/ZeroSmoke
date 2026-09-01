# Database & Offline-First Architecture

This plan covers the integration of Firebase Auth and Cloud Firestore, along with an offline-first synchronization strategy using Isar.

## User Review Required

> [!IMPORTANT]
> - I will add Firebase dependencies to `pubspec.yaml`. You will need to provide `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) or run `flutterfire configure` to finalize the connection.
> - I will implement **Anonymous Authentication** as the default to ensure every user has a UID for data storage, with the option to link accounts later.

## Proposed Changes

### Dependencies

#### [MODIFY] [pubspec.yaml](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/pubspec.yaml)
- Add `firebase_core`, `firebase_auth`, and `cloud_firestore`.

---

### Data Models (Sync Ready)

#### [MODIFY] [tree_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/features/dashboard/domain/models/tree_model.dart)
- Add `toMap()` and `fromMap()` methods for Firestore serialization.
- Add `lastModified` timestamp for conflict resolution.

#### [MODIFY] [settings_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/settings/domain/models/settings_model.dart)
- Add `toMap()` and `fromMap()` methods.
- Add `lastModified` timestamp.

#### [NEW] [user_model.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/auth/domain/models/user_model.dart)
- Create a composite model for Firestore: `streak_days`, `is_premium`, `unlocked_trees`, etc.

---

### Firebase Services

#### [NEW] [auth_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/auth/data/auth_service.dart)
- Handle anonymous sign-in and auth state changes.

#### [NEW] [firestore_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/database/firestore_service.dart)
- CRUD operations for user data in Firestore.

#### [NEW] [sync_service.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/core/database/sync_service.dart)
- Background service to synchronize Isar data with Firestore.
- Handles "Offline-First": Writes to Isar first, then attempts to push to Firestore.

---

### App Initialization

#### [MODIFY] [main.dart](file:///home/kadircansaray/AndroidStudioProjects/ZeroSmoke/lib/main.dart)
- Initialize Firebase.
- Setup `SyncService`.

## Verification Plan

### Automated Tests
- Unit tests for `SyncService` logic: verify it correctly identifies newer data (Isar vs Firestore).
- Mock tests for `FirestoreService`.

### Manual Verification
1. **Offline Mode:** Turn off internet, change a setting, verify it's saved in Isar. Turn internet on, verify it's pushed to Firestore.
2. **Fresh Install:** Log in (or anonymous), verify data is pulled from Firestore into Isar.
