<!-- Copilot/AI Agent Instructions for flutter_application_1 -->

# Quick Orientation

- **Project type:** Flutter application (multi-platform templates present: Android, iOS, macOS, Linux, Windows, web).
- **Entry point:** `lib/main.dart` — standard Flutter `runApp` + `MyApp` widgets.
- **Where app logic belongs:** `lib/` (UI + business logic). `lib/calculator.dart` exists as a domain file but is currently empty — create pure Dart logic there and import into widgets.
- **Package config:** `pubspec.yaml` (Dart SDK constraint `^3.10.0`, uses `flutter_lints`).

# Architecture & Patterns (what to know)

- The repo follows the default Flutter template structure: `lib/` for Dart code, `android/`, `ios/`, `windows/`, `macos/`, `linux/`, `web/` for platform hosts. Expect generated plugin registrant files under each platform directory (do not modify generated files directly).
- UI is built with Flutter widgets (see `lib/main.dart`). Keep UI code in `lib/`; move testable pure logic into separate Dart files (e.g., `lib/calculator.dart`) so it can be unit-tested in `test/`.
- Gradle builds use Kotlin DSL (`*.gradle.kts`) in the Android module — edits there follow Gradle Kotlin DSL conventions.

# Developer Workflows & Useful Commands

- Get dependencies: `flutter pub get`
- Run app (default device): `flutter run`
- Run on specific device (Windows example): `flutter run -d windows`
- Build Android APK: `flutter build apk`
- Build iOS (macOS only): `flutter build ios`
- Build Windows exe: `flutter build windows`
- Run tests: `flutter test` or `flutter test test/widget_test.dart`
- Lint/analysis: `dart analyze` or use the IDE's analyzer; repo includes `analysis_options.yaml` powered by `flutter_lints`.

# Project-Specific Guidelines for AI Agents

- Make minimal, focused edits: prefer small PRs that change one logical area (UI vs business logic vs platform config).
- Keep pure logic decoupled from widgets: add/expand functions in `lib/calculator.dart` rather than embedding logic in `State` classes in `lib/main.dart`.
- Don't edit generated platform files under `**/Flutter/Generated*.xcodeproj` or `**/generated_plugin_registrant.*`; instead, change plugin usage via Dart code or platform-hosted plugin registration entry points when necessary.
- If changing dependencies, update `pubspec.yaml` and run `flutter pub get` (add a note in the PR about dependency upgrade impact on platform builds).

# Examples (concrete snippets & references)

- Add a pure function to `lib/calculator.dart` and unit-test it from `test/`:

  - `lib/calculator.dart` — implement `int add(int a, int b) => a + b;`
  - `test/calculator_test.dart` — import `package:flutter_application_1/calculator.dart` and assert behavior.

- To run only widget tests: `flutter test test/widget_test.dart`

# Platform & Integration Notes

- Android uses `android/app/build.gradle.kts` (Kotlin DSL). When modifying Android-specific gradle settings, prefer editing `android/app` module files.
- iOS runner and plugin registrant files live under `ios/Runner/` and `ios/Flutter/` — iOS builds require macOS tooling (Xcode) and code signing; do not attempt iOS builds on Windows.
- The repository includes platform runner scaffolding for desktop (`windows/`, `linux/`, `macos/`) and a web folder — these are standard Flutter hosts.

# Tests and CI hints

- Tests live in `test/`. Keep business logic small and pure to enable fast unit tests.
- There is no CI workflow file detected in the repo root. If you add CI workflows, include `flutter pub get` as the first step and run `dart analyze` and `flutter test`.

# When You Need Human Help

- Ask about intended separation of concerns if you find UI code containing significant business logic (we prefer moving it into `lib/` helpers/services).
- Confirm platform-specific changes (Android/iOS) before editing build scripts or platform source files.

# Finish

If anything in these instructions is unclear or you'd like more examples (unit test template, sample `calculator.dart` implementation, or a small CI workflow), tell me which part to expand and I will update this file.
