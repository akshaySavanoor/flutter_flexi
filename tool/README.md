# Release checks

Run from the repository root using stable Flutter. The analyzer used for API checks has its own dependency lockfile and requires Dart 3.11 or later.

```sh
flutter pub get
flutter analyze --no-pub lib test benchmark tool/check_readme.dart
flutter test --no-pub
(cd tool/api && dart pub get --enforce-lockfile)
dart analyze tool/api
dart tool/api/check.dart
dart tool/check_readme.dart
dart doc --output build/api
(cd example && flutter analyze && flutter test)
```

The README check combines the Dart examples, compiles them and renders the quick start and inbox layout. The [benchmark](../benchmark/README.md) checks lazy construction and object lifetimes. The [example instructions](../example/README.md) cover the minimum SDK and platform builds.

## Reviewing public API changes

The checker walks exports from `lib/flexi_ui.dart`. It compares declarations, constructors, parameters, defaults, fields and ordered enum values against `tool/api/baseline.txt`. Removed or changed signatures fail the check. New declarations are reported separately. Optional parameters and export moves can trigger a review even if callers still compile.

Inspect each difference and run existing consumer tests. The checker compares syntax. It cannot prove behavioral compatibility, resolve all inferred types or inspect third-party re-exports. Do not overwrite a baseline simply to clear an error.

After reviewing a release, generate a candidate and inspect the diff before replacing the baseline.

```sh
mkdir -p build
dart tool/api/check.dart --snapshot > build/api-candidate.txt
diff -u tool/api/baseline.txt build/api-candidate.txt
```
