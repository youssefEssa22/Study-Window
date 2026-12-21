# Study Window

**A weather-aware study planner built with Flutter.**

Study Window helps students choose a comfortable time to study outdoors or plan a session around the weather. Explore a city, compare hourly conditions, and save a study window for later.

## Preview

![Illustrative Study Window dashboard preview](docs/dashboard-preview.png)

*Illustrative dashboard preview in the light theme. Forecasts in the running app come from Open-Meteo.*

## Features

- **Dashboard** — View the recommended study window and the next 24 hours of weather.
- **Explore** — Search for cities using live geocoding or choose a quick selection.
- **Hourly details** — Inspect temperature, rain probability, wind speed, and comfort score.
- **Saved sessions** — Name, view, and delete saved study windows.
- **Accounts and sync** — Use Firebase Authentication and Cloud Firestore for account-based sessions. Guests can save sessions locally.
- **Themes** — Start in dark mode and switch between dark and light using the header button.
- **Resilient requests** — Loading, empty, timeout, connection-error, and retry states for weather requests.

## How recommendations work

The app requests hourly forecasts from Open-Meteo for the selected city and uses the city's local time. It scores each hour using temperature, rain probability, and wind speed. The highest-scoring hour between 08:00 and 19:00 in the available outlook is recommended.

The comfort score is an app-defined heuristic from 0 to 100. It is intended as a planning aid and is not a safety or medical assessment.

## Getting started

### Prerequisites

- Flutter SDK with Dart 3.10 or newer, as required by the project.
- Chrome for the web workflow below.
- Internet access for live weather and city search.
- A configured Firebase project if you want to use cloud accounts and session sync.

### Run locally

From the project root, run

~~~sh
flutter pub get
flutter run -d chrome
~~~

Without Firebase configuration, the app runs in local mode. Weather search and forecasts still use the live API.

### Run with Firebase

The app reads Firebase options from Dart compile-time definitions. Copy the example file to a local configuration file.

~~~powershell
Copy-Item config.example.json config.local.json
~~~

Fill in the values in the local file for your Firebase app.

~~~json
{
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_SENDER_ID": "",
  "FIREBASE_PROJECT_ID": ""
}
~~~

Then run

~~~sh
flutter run -d chrome --dart-define-from-file=config.local.json
~~~

The local configuration file is excluded by the project's Git ignore rules. Account sessions are stored under **students/{uid}/plans** and displayed through a Firestore stream. Guest sessions stay on the current device and are separate from account sessions.

## Using the app

1. Open **Dashboard** to see the suggested study window.
2. Select **Change** or open **Explore** to search for another city.
3. Select an hourly card to see its details, then choose **Save this window**.
4. Open **Saved** to review or remove sessions.
5. Open **Account** to use the cloud-enabled flow when Firebase is configured.

## Technology

| Component | Purpose |
| --- | --- |
| Flutter and Dart | Responsive application UI and typed models |
| Provider | Application state and navigation-driven updates |
| http | Open-Meteo requests |
| Open-Meteo | Live forecasts and city geocoding |
| Firebase Authentication | Account sign-in and sign-up |
| Cloud Firestore | Structured session storage and live updates |
| SharedPreferences | Local guest sessions |

## Project structure

~~~text
lib/
  main.dart                 App entry point and navigation
  models/                   Study data and Open-Meteo response models
  screens/                  Dashboard, Explore, Saved, and Account
  services/                 Weather requests, session storage, and state
  theme/                    Light and dark theme definitions
  widgets/                  Shared cards and weather visualizations
test/                       Unit and widget tests
docs/                       Project report, demo guide, and preview
~~~

## Testing

~~~sh
flutter analyze
flutter test
~~~

The automated tests cover API parsing and failure states, retry behavior, session persistence, and the main navigation and save flow. API responses in automated tests use mocks; the running app requests live Open-Meteo data.

## Build for the web

~~~sh
flutter build web
~~~

To include the configured Firebase integration, use

~~~sh
flutter build web --dart-define-from-file=config.local.json
~~~

The generated web files are in **build/web**.

## Documentation

- [Technical project report](docs/Study-Window-Report.pdf)
- [Demo guide](docs/demo-guide.md)
- [Open-Meteo forecast documentation](https://open-meteo.com/en/docs)
- [Open-Meteo geocoding documentation](https://open-meteo.com/en/docs/geocoding-api)

Weather and geocoding data are provided by [Open-Meteo](https://open-meteo.com/).

