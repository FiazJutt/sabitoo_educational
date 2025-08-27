# Sabitoo

Sabitoo is a Flutter application that provides authentication flows (login, sign up, forgot/reset password) with a clean UI and shared widgets. It targets Android, iOS, Web, and Desktop (Windows/macos) using a single Flutter codebase.

## Required toolchain (project constraints)

- **Flutter SDK**: 3.32.x or newer
- **Dart SDK**: 3.8.1 (constraint in `pubspec.yaml`)
- **Android NDK**: 27.0.12077973 (from `android/app/build.gradle.kts`)
- **Gradle**: 8.12 (from `android/gradle/wrapper/gradle-wrapper.properties`)
- **Java**: 11 (compile/target compatibility in Gradle)

If you already have Flutter installed, ensure your `flutter --version` reports a Flutter version 3.32.x or newer and Dart 3.8.x. For Android builds, install NDK r27 (27.0.12077973) via Android Studio.

## Project structure (high level)

- `lib/`
  - `main.dart`: app entry point
  - `screens/`: UI screens such as `login_screen.dart`, `signUp_screen.dart`, `forgotPassword_screen.dart`, `code_screen.dart`, `create_NewPassword.dart`, `reset_successfull.dart`, `splash_screen.dart`, `login_or_signup.dart`
  - `Widgets/Auth/`: shared authentication input fields (`input_Fields.dart`)
  - `Utills/auth_functions.dart`: auth-related helpers
- `assets/`: icons, images, logos (declared in `pubspec.yaml`)
- `android/`, `ios/`, `macos/`, `windows/`, `web/`: platform-specific runners

## Prerequisites

- Flutter installed and on PATH. Verify:
  ```bash
  flutter --version
  ```
  Should be Flutter >= 3.29.0 and Dart 3.8.x.
- Android Studio with:
  - Android SDK, Android SDK Platform tools
  - NDK r27 (27.0.12077973) installed
  - Java 11 (bundled with recent Android Studio or install separately)
- Xcode (for iOS/macOS builds) with command line tools
- Chrome (for Web) and a recent Windows SDK (for Windows desktop builds)

## Setup

1. Clone the repository
   ```bash
   git clone <your-repo-url>
   cd sabitoo
   ```
2. Ensure the correct Flutter channel/version
   ```bash
   flutter --version
   # If needed: flutter upgrade
   ```
3. Install dependencies
   ```bash
   flutter pub get
   ```
4. Configure Android toolchain
   - Open Android Studio > SDK Manager > SDK Tools
   - Check "NDK (Side by side)" and install version 27.0.12077973
   - Confirm Java 11 is used for Gradle (Gradle config targets Java 11)

## Running the app

- Run on a connected device or emulator:
  ```bash
  flutter run
  ```

- Specify a platform/device:
  ```bash
  # Android
  flutter run -d android

  # iOS (on macOS with a configured simulator or device)
  flutter run -d ios

  # Web
  flutter run -d chrome

 
  ```

## Asset management

Assets are declared in `pubspec.yaml` under `flutter/assets`:

```yaml
assets:
  - assets/
  - assets/icons/
  - assets/images/
  - assets/logos/
```

Place new images/icons in the appropriate folder and run `flutter pub get` if you update `pubspec.yaml`.

## Linting and tests

- Lints: configured via `analysis_options.yaml` and `flutter_lints: ^5.0.0`
- Unit/widget tests:
  ```bash
  flutter test
  ```

## Troubleshooting

- NDK not found / wrong version: Install NDK 27.0.12077973 in Android Studio > SDK Manager > SDK Tools. Reopen Android Studio and/or clear Gradle caches if needed.
- Java version errors: Ensure Gradle uses Java 11. On macOS/Linux you can set `JAVA_HOME` to a JDK 11 installation if required.
- Flutter version mismatch: Upgrade Flutter to >=3.29.0 (`flutter upgrade`).
- Gradle sync issues: Delete `android/.gradle` and `build/` directories, then re-run `flutter clean && flutter pub get`.

## License

Proprietary or add your license here.
