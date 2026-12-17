# StayGo — Hotel Discovery & Booking Planner

**Mobile Development (Android) | Flutter / Dart | Narxoz University**

StayGo helps users explore hotels, compare indicative room rates, save favorites and plan a demonstration booking. Hotel listings and rates are fetched from the Xotelo REST API. Booking calculations, history and cancellation are local; the app does not make real reservations or process payments.

## Features

- Hotel discovery by city, search with debounce, price/rating filtering and pull-to-refresh.
- Hotel detail screens, photo gallery, favorites and demo booking with dates, guests and total price.
- Provider / ChangeNotifier for shared state and booking updates across screens.
- Asynchronous HTTP requests, typed JSON models, loading/success/error states, retry and offline cache.
- Persistent light/dark theme, favorites and notes through SharedPreferences; booking history through Flutter Secure Storage.
- Deep links (`narxoz://hotel/details/<hotel-id>`), custom app icon and native splash screen.

## Architecture

| Path | Responsibility |
|---|---|
| `lib/main.dart` | Startup, provider registration and routing |
| `lib/models/` | Hotel, rate, booking and note models |
| `lib/providers/booking_store.dart` | Booking state and protected persistence |
| `lib/state/` | Hotel catalog, preferences and cache |
| `lib/services/` | Xotelo HTTP requests, API configuration and links |
| `lib/screens/` | Home, detail, booking and deep-link views |
| `lib/widgets/` | Reusable cards and galleries |
| `test/` | Unit and widget tests |

## Networking

Native builds use `https://data.xotelo.com/api` (list and rates endpoints). The web build uses a local proxy for API and image requests; on Windows launch it with `./run_web.ps1` from PowerShell. On macOS/Linux use `bash run_web.sh`. An API failure can display cached data; with no cache, use Retry after restoring connectivity. Rates and local booking estimates are not guaranteed hotel offers.

## Main dependencies

`provider`, `http`, `shared_preferences`, `flutter_secure_storage`, `flutter_test` and `flutter_lints`. Exact constraints are in [pubspec.yaml](pubspec.yaml).

## Getting started

Requirements: Flutter SDK compatible with `pubspec.yaml`, Dart, Git, Android SDK and a device or emulator. On iOS, use macOS with Xcode and configure signing for a physical iPhone.

From the repository root:

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the ID printed by `flutter devices`. For an Android APK use `flutter build apk --debug`. The first build may download Gradle dependencies.

## Testing

```sh
flutter analyze
flutter test
```

See [testing notes](TESTING_RU.md) for the archived test report and [defense guide](DEFENSE_RU.md) for code locations. The historical test report is not a new CI run. Native iOS execution requires separate verification.

## Screenshots

Real screenshots captured on a physical Android 14 device. All captures below show the running app in dark mode.

| Explore and filters | Hotel details and gallery | Saved hotels |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01-explore.jpg" width="230" alt="Explore and filters"> | <img src="docs/screenshots/02-hotel-details.jpg" width="230" alt="Hotel details and gallery"> | <img src="docs/screenshots/03-saved.jpg" width="230" alt="Saved hotels"> |

| Demo booking history | Profile and dark theme |
| :---: | :---: |
| <img src="docs/screenshots/04-bookings.jpg" width="230" alt="Demo booking history"> | <img src="docs/screenshots/05-profile-dark.jpg" width="230" alt="Profile and dark theme"> |

## Course documentation

- [Defense checklist](docs/DEFENSE_CHECKLIST.md)
- [Rubric mapping (Russian)](RUBRIC_RU.md)
- [Technical defense notes (Russian)](DEFENSE_RU.md)

## Source history and credits

The supplied archive identifies the project as based on `staygo-hotel-booking`. Existing source documentation and [artwork notes](assets/branding/IMAGE_NOTES.md) are retained. This branch preserves its existing GitHub history; the final archive is imported as a new snapshot, not represented as a series of original personal development commits.
