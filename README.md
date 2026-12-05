# Apka Flatmate

Apka Flatmate is a Flutter mobile app prototype for finding a flatmate with
compatible habits, budget, and expectations. The project explores a
people-first flatmate discovery experience with a bold Neubrutalist design.

> **Status:** Prototype. Discover, Matches, and Chats use local sample content.
> Profile edits persist on this device only. Authentication, cloud profiles and
> images, real matches/chat, and other Supabase-backed features are not
> implemented.

## What is in the app

- **Discover:** Sample flatmate profiles with lifestyle tags, budget, and
  functional quick and advanced filters against local demo data.
- **Matches:** Sample match cards and compatibility labels.
- **Chats:** A local message composer and a meetup-sheet prototype.
- **Profile:** Editable personal details, lifestyle preferences, and
  expectations backed by device-local storage. Profile pictures are not
  editable.
- **Shared design:** App colors and typography, plus reusable bordered cards,
  buttons, and tags.

Discover, Matches, and Chats are demonstrations, not connected product
features. Like and pass both advance through sample profiles. Match data is
fixed demo content. Chat messages exist only in screen memory and are not sent
or persisted. Profile edits are saved locally, not associated with an
authenticated account. Meetup options do not save or propose anything.

## Getting started

### Requirements

| Tool | Requirement |
| --- | --- |
| Flutter | Stable channel; the bundled Dart SDK must satisfy `^3.14.0` from `pubspec.yaml` |
| Android | Android Studio, Android SDK, and an emulator or connected device |
| iOS | macOS with Xcode and an iOS simulator or connected device; deployment target is iOS 15 |
| Java | Java 17-compatible Android build environment |

This repository currently contains Android and iOS platform projects. Web,
desktop, and other platform targets are **not configured**.

Install Flutter using the [official installation guide](https://docs.flutter.dev/get-started/install),
then check the local toolchain:

```bash
flutter --version
flutter doctor -v
```

For Android, install the SDK tools through Android Studio, accept the Android
SDK licenses if requested, and make sure `flutter doctor -v` detects the SDK.
For iOS, use a Mac with Xcode configured; iOS builds cannot be produced on
Linux or Windows.

### Get the project running

Clone the repository, fetch its Dart and Flutter packages, then check for a
connected simulator or device:

```bash
git clone https://github.com/Shashank-Venkatesh/Apka-Flatmate.git
cd Apka-Flatmate
flutter pub get
flutter devices
flutter run
```

If more than one device is available, choose one explicitly:

```bash
flutter run -d <device-id>
```

`flutter devices` prints the available device IDs. Start an emulator or
simulator before running if none is listed.

## Day-to-day commands

Run these from the repository root:

```bash
# Fetch packages declared in pubspec.yaml / pubspec.lock
flutter pub get

# Format Dart source and tests
dart format lib test

# Run static analysis and project lints
flutter analyze

# Run automated tests
flutter test

# Run the app on a detected device
flutter run
```

Platform builds:

```bash
# Android debug APK (requires Android SDK setup)
flutter build apk --debug

# iOS simulator build (requires macOS and Xcode)
flutter build ios --simulator
```

Tests cover the Discover screen, onboarding walkthrough, and local filter
matching/state behavior. Backend and production end-to-end behavior are not
tested because those integrations are not configured.

## Project structure

```text
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart          # Palette and global Material theme
│   └── widgets/
│       └── neubrutalist.dart       # Shared card, button, and tag widgets
├── data/
│   └── demo/
│       └── demo_profiles.dart      # Sample profiles and filterable demo traits
├── features/
│   ├── chat/
│   │   └── chat_screen.dart
│   ├── discover/
│   │   ├── discover_screen.dart
│   │   └── filtering/              # Filter model, state, engine, and UI
│   ├── matches/
│   │   └── matches_screen.dart
│   └── profile/
│       └── profile_screen.dart
└── main.dart                       # App initialization and navigation

test/
└── widget_test.dart

android/                            # Android app and Gradle configuration
ios/                                # iOS app and Xcode configuration
```

The app is currently organized by feature. Shared theme and UI components live
under `core/`, while clearly separated demo profile data lives under `data/`.
Feature screens contain presentation and local prototype state. Discover
filtering has a separate filter model, Riverpod draft/applied state, and
matching engine; production repositories and backend business logic are not
configured.

## App architecture

```mermaid
flowchart TD
    Entry["main.dart"] --> Init["Optional Supabase client initialization"]
    Entry --> Scope["Riverpod ProviderScope"]
    Scope --> Router["GoRouter stateful tab shell"]
    Router --> Discover["Discover"]
    Router --> Matches["Matches"]
    Router --> Chats["Chats"]
    Router --> Profile["Profile"]
    Discover --> FilterState["Riverpod draft / applied filters"]
    Discover --> FilterEngine["Local filter and preference ranking"]
    FilterEngine --> Demo["Local demo profile data"]
    Matches --> Demo
    Discover --> Core["Shared theme and UI widgets"]
    Matches --> Core
    Chats --> Core
    Profile --> Core
```

Navigation uses `GoRouter` with four stateful bottom-navigation branches:
Discover, Matches, Chats, and Profile. Riverpod's `ProviderScope` wraps the app.
Discover filters use a Riverpod notifier to keep draft changes separate from
applied filters; the other prototype screens retain local widget state.

## Dependencies and configuration

### Main dependencies

| Package | Current role |
| --- | --- |
| `material_ui` | Flutter Material UI widgets used by the app |
| `flutter_riverpod` | App-level `ProviderScope` and Discover filter state |
| `go_router` | Bottom-tab routing and navigation |
| `supabase_flutter` | Optional Supabase client initialization |
| `cupertino_icons` | Cupertino icon assets dependency |

Development dependencies are `flutter_test` and `flutter_lints`. The project
does not currently use code generation, a REST/GraphQL client, Firebase,
`.env` files, custom fonts, or application image assets. Native launcher and
launch-screen assets are present in the platform folders.

### Supabase

Supabase is optional. When both values below are supplied, `main.dart`
initializes the Supabase client. Otherwise the app starts without initializing
Supabase and displays its local demo content.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

`SUPABASE_ANON_KEY` is the Dart define name expected by the app; the code
passes its value as Supabase's `publishableKey`. These values currently only
initialize the client. The app does not yet use Supabase Auth, database
queries, Storage, or Realtime messaging. No Supabase project schema or backend
configuration is included in this repository.

Never put a Supabase `service_role` key in a mobile app or commit credentials
to source control. The Supabase publishable key is intended for client use;
secure access must be enforced with appropriate Supabase policies when backend
features are implemented.

### Platform configuration

- Android application ID: `com.example.apka_flatmate` (template value; replace
  before publishing).
- Android release signing: not configured for production; the generated
  Android build currently uses debug signing.
- iOS bundle ID: `com.example.apkaFlatmate` (template value; replace before
  publishing).
- iOS minimum deployment target: 15.0.
- Android SDK compile/min/target values: use the Flutter Gradle plugin defaults.
- Android Gradle configuration uses Kotlin DSL and the Gradle wrapper.

## Working on the code

1. Keep profile examples in `lib/data/demo/demo_profiles.dart` clearly marked
   as demo data; do not treat them as production users.
2. Put shared visual tokens and reusable Neubrutalist components in
   `lib/core/`.
3. Keep screen-specific UI in its corresponding `lib/features/<feature>/`
   folder.
4. When adding backend behavior, introduce repository/service boundaries and
   connect screens to real state rather than expanding prototype-only local
   lists.
5. Add or update tests alongside behavior changes.
6. Before submitting a change, run:

   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```

There are no project-specific code-generation commands or CI workflows
configured at this time.

## Discover walkthrough progress

- **Status:** Complete for the current prototype. Google OAuth/signup-only
  triggering remains deferred until authentication exists.
- **Files created:** `lib/features/discover/discover_tour.dart`,
  `test/discover_tour_test.dart`.
- **Files modified:** `lib/features/discover/discover_screen.dart`,
  `pubspec.yaml`, `pubspec.lock`, and this README.
- **Files removed:** None.
- **Architecture decisions:** The coach marks live in a separate
  `DiscoverTour` module with four GlobalKey anchors on existing Discover
  elements. Its overlay dims the screen, outlines the active target, positions
  the Neubrutalist pop-up nearby, and scrolls the card/actions into view when
  needed. `appTourCompleted` is persisted separately from the
  `onboardingCompleted` key. Debug builds show the tour once per process run
  for local testing; non-debug builds show it once per installation. No new
  package was added; `shared_preferences` was promoted from transitive to
  direct use for the completion flag.
- **Authentication limitation:** Signup, login, and Google OAuth do not exist
  in this prototype. The temporary non-debug trigger is therefore the first
  Discover visit on an installation, not a new-signup event. Connect it to
  successful signup and bypass it for login when OAuth is added.
- **Bugs and failed attempts:** The first layout check exposed an unconstrained
  pop-up that filled the screen; the custom layout now caps width and positions
  the measured pop-up against its target. Initial analysis also found an
  integer/double width mismatch, corrected with double-valued constraints.
  Engram's graph refresh was attempted but could not run because the CLI is
  unavailable and this repository has no `.engram/graph.json`.
- **Testing:** Focused analysis passed with no issues. All four tests passed
  across `test/discover_tour_test.dart` and the existing Discover smoke test.
  Coverage includes step messages/order, Back, Skip, Done, preference
  persistence/isolation, and location/filter pop-up positioning. `dart format`
  completed on the changed Dart files.
- **Remaining work:** When OAuth/signup is introduced, replace the temporary
  first-install trigger with an explicit successful-signup handoff.

## Discover filtering progress

- **Status:** Quick filter sheet and advanced filter route apply filters to the
  local demo profiles. Location, monthly affordability budget, and lifestyle
  preferences support `MUST HAVE`, `PREFER`, and `DOESN'T MATTER`.
- **Behavior:** Draft changes are discarded on cancel and applied only from
  **SHOW PEOPLE** or **APPLY FILTERS**. Mandatory filter groups combine with
  AND; selected values within a group combine with OR. Soft preferences rank
  eligible demo profiles without excluding them.
- **Data limits:** Sample profiles have explicit demo locations, budgets, and
  lifestyle traits. Missing traits do not satisfy mandatory filters. There is
  no current-user preference profile, Supabase profile query, authentication,
  coordinates, pagination, or production compatibility service; the app does
  not claim to provide those capabilities.
- **Compatibility:** Discover does not show a fabricated compatibility
  percentage. Compatibility scoring needs both users' saved preferences and is
  deferred until those profiles exist.
- **Files:** Filter state, model, engine, and UI are under
  `lib/features/discover/filtering/`; focused filter tests are in
  `test/discover_filtering_test.dart`.

## Profile maintenance progress

### Completed

- **Edit profile:** The profile screen opens a dedicated form for name, age,
  profession, preferred location, monthly budget, and move-in date. Fields are
  prefilled, validated, saved, and reflected on return. A selected move-in date
  is applied when confirming or backing out of the picker; the explicit Cancel
  action discards it.
- **Lifestyle and expectations:** A separate editor includes every existing
  Discover `FilterField` plus privacy, bill splitting, guest preferences, and
  communication expectations. Single-select fields replace their selection;
  fields marked multi-select retain multiple choices.
- **Local persistence:** Profile details and preferences are serialized with
  `shared_preferences`; malformed data and failed saves surface errors rather
  than pretending to succeed.
- **Completion:** Recalculated from data: required personal fields contribute
  80% equally, while every lifestyle and expectation field contributes to the
  remaining 20%. The indicator is no longer hardcoded.
- **Scope:** The existing initial avatar remains. Profile picture selection,
  upload, and removal are not implemented.

### Currently ongoing

- None for the profile feature. The complete test suite currently has unrelated
  Discover failures against the pre-existing uncommitted expanded demo dataset.

### Planned

- Profile picture selection, preview, upload, persistence, replacement, and
  removal after authentication and backend storage are configured.
- Cloud-backed per-user profile persistence after a Supabase user/profile
  schema, Storage bucket, and access policies are available.

### Bugs identified

- **EDIT PROFILE** and **EDIT LIFESTYLE** are nonfunctional because both buttons
  called `_noop` in `lib/features/profile/profile_screen.dart`. **Resolved:**
  they now navigate to dedicated editing interfaces.
- The profile screen's displayed name, age, details, lifestyle, expectations,
  avatar, and 82% completion were hardcoded. **Resolved for editable profile
  data:** fields/preferences now load from device storage and completion is
  calculated; avatar remains initial-based by design.
- The move-in date selection was discarded when backing out of the picker
  without pressing OK. **Resolved:** backing out now applies the selected date;
  the explicit Cancel action still discards it.

### Successful attempts

- Inspected profile callbacks, data models, persistence, Supabase setup, routing,
  state management, and Neubrutalist components before implementation.
- Added profile data and local repository boundaries, an async Riverpod
  controller, validated detail editing, preference editing, and display UI.
- Modified `lib/features/profile/profile_screen.dart`,
  `lib/main.dart`, and this README. Created
  `lib/features/profile/profile_data.dart`,
  `lib/features/profile/profile_repository.dart`,
  `lib/features/profile/profile_state.dart`,
  `lib/features/profile/profile_edit_screen.dart`,
  `lib/features/profile/profile_preferences_screen.dart`, and
  `test/profile_maintenance_test.dart`.
- Verified the focused profile suite: persistence round-trip, completion
  recalculation, malformed storage, form validation, move-in date selection on
  back, and preference editing all pass (6 tests).

### Failed attempts and troubleshooting

- The first focused test run expected 100% completion, but the verified
  data-driven calculation for the demo profile is 86%; the assertion was
  corrected to test recalculation rather than an arbitrary fixed score.
- The first widget-test harness lacked the project's `material_ui` localization
  setup; it now uses the same UI package as the app. A lazy-list test also needed
  to scroll until its offscreen preference and save button were built.
- Initial shell lookup reported `flutter: command not found`; located the
  installed SDK at `/home/scatterzz/development/flutter/bin/` and ran tests.
- Full `flutter test` fails in `discover_filtering_test.dart`: several assertions
  expect results from the original three-profile demo dataset, but the
  pre-existing uncommitted `lib/data/demo/demo_profiles.dart` now contains a
  much larger dataset. Its filter-widget test also expects `KABIR, 24` from the
  original fixture. This task did not modify that file or those unrelated tests.

### Architecture and technical decisions

- Uses the existing Riverpod `AsyncNotifier`, GoRouter child routes,
  `NBCard`/`NBButton`, and `shared_preferences`; no dependency was added.
- Profile data is a separate model/repository, not a Discover `DemoProfile`.
  `shared_preferences` is prototype-only device storage; it is not user-linked
  cloud persistence or an image upload service.
- Supabase is optionally initialized, but this repository has no Supabase
  schema/configuration, authentication, database queries, Storage bucket, or
  access policies. No image-picker package is present. No image upload is
  claimed or faked.

### Testing

- Passed: `flutter test test/profile_maintenance_test.dart` (6 profile tests).
- Passed: `flutter test test/profile_maintenance_test.dart test/discover_tour_test.dart test/widget_test.dart`
  (10 tests).
- Full `flutter test`: failed on the unrelated Discover fixture mismatch
  described above.
- `flutter analyze` reports only two existing `use_build_context_synchronously`
  informational lints in `discover_screen.dart` and `discover_tour.dart`;
  neither is part of this feature.
- Image lifecycle/upload tests are deferred with profile picture support.

### Remaining work

- Profile-picture selection, editing, upload, persistence, and removal are
  deferred until backend storage and authenticated user association are
  configured.
- Device-local profile data is not synchronized to other devices or a user
  account.

## Current gaps

- Authentication and onboarding are not implemented. Profile edits currently
  persist only on this device.
- Discover filtering uses local sample profiles only; profile selection is
  local demo behavior.
- Match cards use fixed sample data; mutual matching is not implemented.
- Chat is not connected to another user, Supabase Realtime, or persistent
  storage.
- Meetup options remain a prototype. Profile picture image upload/storage and
  production release signing are not configured.
- Additional app-level loading, error, and empty states are not implemented.

## Useful documentation

- [Flutter installation](https://docs.flutter.dev/get-started/install)
- [Flutter documentation](https://docs.flutter.dev/)
- [Dart language documentation](https://dart.dev/guides)
- [Riverpod documentation](https://riverpod.dev/)
- [GoRouter package](https://pub.dev/packages/go_router)
- [Supabase Flutter quickstart](https://supabase.com/docs/reference/dart/introduction)
- [Android Studio](https://developer.android.com/studio)
- [Xcode](https://developer.apple.com/xcode/)
