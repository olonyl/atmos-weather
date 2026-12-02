# Atmos Weather

Flutter web app (desktop and mobile browsers): demo login, then the weather for
your current location.

> Work in progress. Features, decisions and the live demo will be documented
> here as they are implemented.

## Requirements

- Flutter 3.50.1 (Dart 3.14) or newer stable

## Run

```sh
flutter pub get
flutter run -d chrome
```

## Quality checks

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release
```
