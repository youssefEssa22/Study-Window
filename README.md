# Study Window

Study Window is a Flutter campus planner that recommends a comfortable study time using live hourly weather. Students can explore cities, inspect conditions, and save named sessions.

## Features

- Four connected sections: Dashboard, Explore, Saved, and Account.
- Live city search and hourly forecasts from Open-Meteo.
- A daylight comfort ranking based on temperature, rain probability, and wind.
- Local session storage for guests and Firebase Authentication plus Cloud Firestore for signed-in users.
- Responsive layouts, loading and empty states, and retry actions for failed weather requests.

## Run

Use a current Flutter stable SDK with Dart 3.10 or newer. This project was analyzed with Flutter 3.50.2.

~~~sh
flutter pub get
flutter run
~~~

The default run uses local mode. Internet access is needed for city search and weather.

## Firebase connection

Use an Android app registered in your own Firebase project with Email/Password Authentication and a Cloud Firestore database available. Copy `config.example.json` to `config.local.json` and fill in the four values from the Firebase app configuration.

~~~sh
flutter run --dart-define-from-file=config.local.json
~~~

The app initializes Firebase from these values. Signed-in sessions are stored under `students/{uid}/plans` and update through a Firestore stream. Guest sessions remain on the device and are separate from account sessions. A Firebase project with appropriate access to that collection is required for the cloud flow. The local configuration file is excluded from version control.

## Tests

~~~sh
flutter analyze
flutter test
~~~

The automated suite covers typed API parsing, empty search results, service errors, offline retry, stale responses, local persistence, and the main navigation/save flow. The live Open-Meteo service was also exercised with the Dart service implementation. Firebase end-to-end testing requires a configured project and account.

## Structure

~~~text
lib/
  models/       City, hourly conditions, and saved session models
  services/     Weather API, local/cloud storage, and app state
  screens/      Dashboard, city search, saved sessions, and account
  widgets/      Shared surfaces, hourly cards, and hero artwork
test/           Unit and widget tests
docs/           Technical report, demo guide, and illustrative preview
~~~

## Deliverables

The technical report is in `docs/Study-Window-Report.pdf`. The five-minute demo outline is in `docs/demo-guide.md`. The preview image uses illustrative data. Build an Android APK with `flutter build apk` after installing the Android toolchain. To include Firebase, pass `--dart-define-from-file=config.local.json`.

Weather data and geocoding are provided by [Open-Meteo](https://open-meteo.com/).
