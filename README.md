# Study Window

**A weather-aware campus study planner with live forecasts, personal session sync, and a real-time study lounge.**

Built with Flutter and Dart. Study Window helps students compare hourly weather conditions, find a comfortable time to study, save a session, and chat with other signed-in students.

## Demo video

**Video coming soon.** The demo will show city search, study recommendations, saved sessions and live chat.

<!-- Replace the line above with a link when the video is uploaded:
[Watch the Study Window demo](VIDEO_URL)
-->

## Dashboard preview
![Study Window dashboard preview](docs/dashboard-preview.png)

*Illustrative light-theme dashboard preview. Live forecasts in the app are supplied by Open-Meteo.*

## What you can do

| Area | Experience |
| --- | --- |
| Dashboard | View the recommended study hour and the next 24 hours of conditions. |
| Explore | Search cities using live geocoding or select a quick option. |
| Window details | Inspect temperature, rain probability, wind and the comfort score. |
| Saved | Name, review and delete sessions. Guests save on the current device; signed-in users sync through Firestore. |
| Account | Create an email/password account, sign in or sign out when Firebase is configured. |
| Chat | Join the shared campus lounge while signed in. Messages update live and include read counts for the sender. |
| Appearance | Switch between dark and light themes from the header. |

## Getting started

### Requirements

- Flutter SDK with Dart 3.10 or newer, compatible with the constraints in `pubspec.yaml`.
- Chrome for the web run commands below.
- Internet access for live forecasts, city search and Firebase services.
- A Firebase project for account sync and chat.

### Run in local mode

From the repository root:

```sh
flutter pub get
flutter run -d chrome
```

Without Firebase definitions, guest sessions are saved using SharedPreferences on the current device. Account sync and cloud chat are unavailable in this mode. Weather requests still use the live API.

### Enable Firebase

1. In Firebase Console, create or select a project and register a Web app for the Chrome workflow.
2. Under Authentication > Sign-in method, enable Email/Password.
3. Create a Cloud Firestore database. Configure Security Rules for private user plans and authenticated lounge access before using the app with real users.
4. Copy the example configuration locally:

```powershell
Copy-Item config.example.json config.local.json
```

5. Fill in the four values from your registered Firebase app:

```json
{
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_SENDER_ID": "",
  "FIREBASE_PROJECT_ID": ""
}
```

6. Start the app with the local definitions:

```sh
flutter run -d chrome --dart-define-from-file=config.local.json
```

The local file is ignored by Git. Keep separate platform configurations where needed. The app reads these values at build time through Dart environment definitions. Do not put service-account credentials or other private secrets in client configuration.

## How the data flows

```text
Flutter UI
  |-- StudyController --> WeatherService --> Open-Meteo HTTP APIs
  |-- PlanService -----> SharedPreferences (guest sessions)
  |                 \-> Firebase Auth + Firestore (account sessions)
  \-- ChatRepository --> Firestore campus lounge stream
```

| Data | Location |
| --- | --- |
| Account sessions | `students/{uid}/plans/{planId}` |
| Lounge messages | `study_rooms/campus_lounge/messages/{messageId}` |
| Guest sessions | Local SharedPreferences key `study_plans_v1` |

Firestore snapshot streams update the session list and lounge. The lounge requests the latest 100 messages and tracks readers using user IDs. Guest and account sessions remain separate.

### Recommendation logic

The app requests hourly forecasts from Open-Meteo and selects the highest comfort score among available hours from 08:00 through 19:00. The score uses distance from 23°C, rain probability and wind speed, clamped to 0-100. The displayed outlook covers up to 24 upcoming hours in the city's local time.

The score is a planning heuristic. It does not assess medical or outdoor safety risks.

### API resilience

Typed Dart models parse the forecast and geocoding responses. Requests have a 12-second timeout and the UI provides feedback for connection failures, unavailable services, invalid responses and empty forecasts. Retry is available from the weather error flow.

## Firebase security

- Restrict `students/{uid}/plans` to the authenticated owner in Firestore Security Rules.
- Restrict lounge access to authenticated users and validate message fields, sender identity and read-receipt updates in rules.
- Test rules with multiple accounts and deny access to unrelated data. Never leave production rules in open test mode.
- Firebase client API keys identify the app. Apply appropriate API restrictions and protect data with rules. Keep service-account private keys and signing credentials out of Git.

Rules must be configured in the Firebase project. Review the deployed rules before inviting other users. See [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started) and [Firebase API key guidance](https://firebase.google.com/docs/projects/api-keys).

## Try the live chat

1. Run the Firebase-enabled web command in two terminals. Use different web ports if needed, for example `--web-port=8081` and `--web-port=8082`.
2. Sign in with two different accounts in separate browser profiles or private sessions.
3. Open **Chat** in both windows and send a message. Verify it appears in both and the sender sees a read count after the other user opens the lounge.

Both instances must use the same Firebase project and compatible deployed rules.

## Project layout

```text
lib/
  main.dart          App bootstrap, theme and navigation
  models/            Forecast, session and chat models
  screens/           Dashboard, Explore, Saved, Account and Chat
  services/          HTTP, session, chat and state management
  theme/             Light and dark theme definitions
  widgets/           Shared UI components
test/                Unit and widget tests
docs/                Project report, demo guide and preview
```

## Validation and builds

```sh
flutter analyze
flutter test
flutter build web --dart-define-from-file=config.local.json
```

The web build is generated in `build/web`. Automated tests use controlled inputs and mocks where appropriate; the running app requests live weather data. For Android builds, install the Android SDK and a compatible JDK and use the Android app's Firebase configuration.

## Documentation and credits

- [Technical project report (PDF)](docs/Study-Window-Report.pdf)
- [Five-minute demo guide](docs/demo-guide.md)
- [Open-Meteo forecast API](https://open-meteo.com/en/docs) and [geocoding API](https://open-meteo.com/en/docs/geocoding-api)
- [Firebase Authentication for Flutter](https://firebase.google.com/docs/auth/flutter/start)

Weather and geocoding data are provided by [Open-Meteo](https://open-meteo.com/). Firebase provides authentication and cloud storage for structured session and chat data.
