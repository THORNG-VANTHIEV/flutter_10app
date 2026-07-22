# Flutter 10 Exercises

A single Material 3 Flutter application containing ten progressive learning
exercises. The dashboard keeps every exercise discoverable while each feature
remains isolated under its own folder.

## Prerequisites

- Flutter 3.44 or a compatible stable release
- Dart 3.12 or newer
- Android Studio/Xcode and a configured emulator or physical device
- Internet access and enabled device location for the Weather exercise

## Run the project

From this directory:

    flutter pub get
    flutter run

For a specific connected device:

    flutter devices
    flutter run -d DEVICE_ID

## Screen list

1. Counter App — StatefulWidget, setState, and floating action buttons
2. Profile Card — responsive composition with common Material widgets
3. BMI Calculator — controllers, parsing, validation, and conditional UI
4. To-Do List — dialogs, immutable list updates, checkboxes, and swipe delete
5. Quiz App — models, indexed state, scoring, results, and restart
6. Calculator — decimal input, operators, safe arithmetic, and button grids
7. Stopwatch — Timer.periodic, Duration formatting, pause, reset, and cleanup
8. Notes App — JSON CRUD persistence using shared_preferences
9. Weather App — HTTP, Open-Meteo JSON, FutureBuilder, retry, and refresh
10. Expense Tracker — bottom-sheet forms, categories, dates, fold, and deletion

## Project structure

    lib/
      app/                 App setup, bindings, and named routes
      core/                Theme, shared widgets, validators, and formatters
      services/            Local storage and weather API access
      ui/home/             Responsive ten-exercise dashboard
      ui/exercises/        One independent folder per exercise
    test/
      core/                Calculation, formatting, model, and parsing tests
      exercises/           Dashboard and interaction widget tests
      fixtures/            Local weather API fixture

## Packages

- get: named navigation and lightweight service registration
- geolocator: current device coordinates and location permission handling
- http: REST requests for current weather
- shared_preferences: persistent local note storage
- flutter_lints: static analysis rules

## Data behavior

Notes are serialized to JSON and saved after every add, edit, or delete. They are
loaded when the Notes screen initializes and survive application restarts.

Weather is loaded from the keyless Open-Meteo endpoint using the device's current
coordinates. Android and iOS foreground location permissions are configured.
Disabled location services, denied permissions, offline access, timeouts,
invalid responses, and server errors display a friendly retry state.

To-Do and Expense data are intentionally temporary so those exercises focus on
in-memory list state. Notes demonstrate the persistence learning objective.

## Quality checks

    flutter analyze
    flutter test

Manual checks should include a small Android phone, an iPhone simulator,
rotation/resizing, form keyboards, weather online/offline behavior, and a full
restart to verify notes persistence.
