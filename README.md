# Hotel Reservation App

[![CI](https://github.com/ericbrandon682-ctrl/TMA3084_G02_102543_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/ericbrandon682-ctrl/TMA3084_G02_102543_Hotel_Reservation_App/actions/workflows/ci.yml)

TMA3084 Software Engineering Laboratory, Group 02, Lab 06 Lesson 08 (Lab 6.1).

A two-screen Flutter prototype:

- **Book a Room**: a booking form with validation for name, phone, check-in date and hotel policy, plus a guest slider, room type buttons and a breakfast switch.
- **Choose Your Room**: one expansion panel for each room type. The room picked on the form starts open.

## Run it

```bash
flutter pub get
flutter run
```

## Tests and coverage

```bash
flutter analyze
flutter test
flutter test --coverage   # writes coverage/lcov.info
```

There are 22 tests: 15 validator unit tests, 5 booking form widget tests (REQ-12, AC1 to AC5) and 2 room list widget tests.

## CI

`.github/workflows/ci.yml` runs on every push and pull request to `main`. It runs `flutter analyze` and `flutter test --coverage`, fails if line coverage is below 60%, and uploads `coverage/lcov.info` as the **coverage-report** artifact.

## Release

`v0.2.0-prototype`: milestone M2 prototype. See `release_notes.md`.
