# AGENTS.md — Carex (Flutter)

## 1. Project Overview
- **App Name:** Carex
- **Framework:** Flutter (Dart SDK `>=3.4.0 <4.0.0`, Flutter `3.44.2`)
- **Platforms:** Android (primary), iOS
- **Domain:** Care management / Healthcare companion application. Stores the users medical reports and aggregates and generates analytics. 
- **Design System:** Google Material Design 3 (Material You) with tonal surface elevation (`surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`), dynamic/semantic `ColorScheme`, and `Roboto` / `Google Sans` typography.

---

## 2. Repository & Folder Structure
Follow a **feature-first Clean Architecture** layout under `lib/`:

```text
lib/
├── main.dart                  # App entry point, ProviderScope / root initialization
├── app/
│   ├── router.dart            # GoRouter configuration & route guards
│   └── theme/
│       ├── app_theme.dart     # Material 3 Light & Dark ThemeData
│       ├── app_colors.dart    # Semantic ColorScheme & custom ThemeExtensions
│       └── app_typography.dart# M3 TextTheme definitions
├── core/
│   ├── constants/             # App-wide constants, API endpoints, keys
│   ├── errors/                # Failure classes & exception mappers
│   ├── network/               # HTTP client (Dio), interceptors, connectivity
│   ├── storage/               # Secure storage & local cache wrappers
│   └── utils/                 # Formatters, validators, date/time helpers
├── shared/
│   ├── widgets/               # Reusable M3 UI components (buttons, cards, states)
│   └── extensions/            # BuildContext, String, DateTime extensions
└── features/
    └── <feature_name>/        # e.g., auth, dashboard, appointments, records, profile
        ├── data/              # DTOs, remote/local data sources, repository impls
        ├── domain/            # Pure Dart entities, repository interfaces, use cases
        └── presentation/      # Screens, feature widgets, state controllers/notifiers
```

---

## 3. Tech Stack & Conventions
*(Verify against `pubspec.yaml` before adding new dependencies)*
- **State Management:** Riverpod (`flutter_riverpod` / `riverpod_annotation`) — *adjust if using BLoC or Provider*.
- **Navigation:** `go_router` with typed route names and centralized redirect logic.
- **Data Models & Serialization:** `freezed` + `json_serializable`.
- **Networking:** `dio` with centralized error handling returning typed `Result` / `Either<Failure, T>`.
- **Local Persistence:** `flutter_secure_storage` for tokens/sensitive user data; `shared_preferences` or `drift`/`isar` for non-sensitive preferences and offline caching.

---

## 4. Coding & Architecture Standards
1. **Strict Layer Boundaries:**
   - `domain/` must contain **zero** Flutter UI imports (`package:flutter/material.dart` is forbidden in domain) and no direct data-source dependencies.
   - `presentation/` must never call APIs or databases directly; interact exclusively via state controllers/notifiers or use cases.
2. **Widget Composition:**
   - Prefer small, composable `StatelessWidget` / `ConsumerWidget` classes over large helper methods (`Widget _buildHeader()`).
   - Always use `const` constructors wherever possible to minimize rebuild overhead.
   - Keep `build()` methods pure—never trigger network calls, navigation, or state mutations synchronously inside `build()`.
3. **Null Safety & Typing:**
   - Avoid `dynamic` and forced unwraps (`!`). Handle nullable states explicitly.
   - Use exhaustive `switch` expressions on sealed classes (e.g., async UI states: `Loading`, `Data`, `Error`).
4. **Error & Async State Handling:**
   - Every async screen or section must gracefully render **Loading**, **Empty**, **Error** (with retry action), and **Success** states.

---

## 5. UI, Styling & Accessibility Rules (Material Design 3)
- **No Hardcoded Colors or Text Styles:**
  - Always pull colors from `Theme.of(context).colorScheme` (e.g., `colorScheme.surfaceContainerLow`, `colorScheme.primary`, `colorScheme.onSurfaceVariant`).
  - Always pull typography from `Theme.of(context).textTheme` (e.g., `titleMedium`, `bodyLarge`, `labelMedium`).
- **Elevation & Shapes:**
  - Favor Material 3 tonal surface fills (`surfaceContainer*`) and `16.dp`–`24.dp` rounded corners (`BorderRadius.circular(16)`) over heavy drop shadows.
  - Use pill shapes (`StadiumBorder`) for primary CTAs, chips, and segmented controls.
- **Responsiveness & Safe Areas:**
  - Wrap top-level screen bodies in `SafeArea` (or use `Scaffold` + `CustomScrollView` / `SliverAppBar`).
  - Ensure all interactive tap targets are at least `48x48dp`.
  - Provide `Semantics` labels on icon-only buttons and custom status indicators.
- **Privacy & Sensitive Data (Carex Specific):**
  - Never log PII, health metrics, or auth tokens via `print()` or `debugPrint()`.
  - Mask sensitive identifiers in UI previews where appropriate.

---

## 6. Agent Commands & Verification Workflow
Before considering any task complete, run the following checks from the repository root:

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run code generation (if freezed / riverpod_generator / json_serializable files were modified)
dart run build_runner build --delete-conflicting-outputs

# 3. Format code according to Dart standards
dart format .

# 4. Run static analysis (must pass with zero warnings/errors)
flutter analyze

# 5. Run unit and widget tests
flutter test
```

---

## 7. Do's and Don'ts for AI Agents
- **DO** inspect `pubspec.yaml` and existing features before introducing new third-party packages.
- **DO** reuse components from `lib/shared/widgets/` before creating duplicate buttons, dialogs, or cards.
- **DO** write unit tests for new domain logic/notifiers and widget tests for critical user flows under `test/`.
- **DON'T** modify `android/` or `ios/` native build files (Gradle, Info.plist, permissions) unless explicitly requested.
- **DON'T** leave commented-out dead code, `TODO` placeholders without explanation, or hardcoded mock strings where localization (`l10n`) is configured.