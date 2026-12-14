# Name Picker

A simple, clean Flutter application for picking a random name from a user-entered list, built in a single `lib/main.dart` file with no external packages.

## Features

- Add names using the `TextField` and **Add** button (with empty-input validation via `SnackBar`)
- Scrollable `ListView` displaying all added names with individual delete buttons
- **Pick a Random Name** button powered by Dart's `Random` class (with empty-list `SnackBar` check)
- Highlighted top `Card` displaying the selected winner name
- **Clear All** button to reset the list

## How to Run

```bash
flutter pub get
flutter run -d chrome
```

To run widget tests:

```bash
flutter test
```
