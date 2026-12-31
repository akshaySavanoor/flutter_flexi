# Flexi UI example

Run the responsive dashboard and settings playground from this directory with Flutter 3.47+ and Dart 3.13+. The example uses material_ui. The library itself supports earlier SDKs.

```sh
flutter pub get
flutter test
flutter run
```

The dashboard lifecycle test mounts the app ten times, changes from phone to desktop width and checks for undisposed tracked objects. For frame and heap measurements, run on a physical device with `flutter run --profile` and switch off the debug overlay in settings.

## Web preview

Run `flutter build web --release --base-href /flutter_flexi/` for the project’s GitHub Pages path. Serve the output at that path to check the dashboard and navigation. For a different host, update the canonical URL and social preview links in `web/index.html` before deployment.

## Android

Use JDK 17 with an Android SDK configured for Flutter. The example targets Flutter's compile SDK and NDK versions and uses Gradle 9.9.4 and AGP 9.3.1 with built-in Kotlin. Run `flutter build apk --debug` to generate local SDK paths and build the example. The sample uses debug signing even for release builds.

## Library checks on older SDKs

Flutter 3.16 can look for the example's dependency file even with `--no-example`. To check the library alone, create a separate checkout from the repository root. The original checkout keeps the full example.

```sh
git clone --sparse . ../flexi-library-check
cd ../flexi-library-check
git sparse-checkout set lib test
flutter pub get
flutter analyze --no-pub lib test
flutter test --no-pub
```
