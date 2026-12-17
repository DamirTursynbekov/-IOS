# SneakShop — Mobile Sneaker Store

**Mobile Development (iOS) | Flutter / Dart | Narxoz University**

SneakShop is a demonstration sneaker shopping app. New arrivals are loaded from DummyJSON; a separate local catalog includes six sneaker photographs. Users may register locally or browse as a guest, inspect products, manage a cart and favorites, and keep notes or a photo diary. It is not a real checkout or payment service.

## Features

- Connected catalog, product details, shopping cart, favorites, account, notes and photo diary screens.
- Product gallery, Hero animation, pull-to-refresh and debounced search.
- BLoC / Cubit and Provider for shared cart, authentication and settings state.
- Asynchronous REST API, safe numeric JSON parsing, loading/success/error states, retry and cached catalog.
- Persistent theme, cart, favorites and notes with SharedPreferences; protected local authentication storage with Flutter Secure Storage.
- Deep links (`narxoz://store/product/<id>`), custom app icon and splash screen.

## Architecture

| Path | Responsibility |
|---|---|
| `lib/main.dart` | Startup, global providers and routing |
| `lib/models/` | Product and note models |
| `lib/bloc/` | Cart and authentication state |
| `lib/providers/` | Auth and vault/preferences state |
| `lib/services/` | Product API and cache |
| `lib/screens/` | UI screens and link handling |
| `lib/widgets/` | Reusable UI components |
| `lib/diary/` | Photo diary storage and device services |
| `test/` | Unit and widget tests |

## Networking

The online catalog uses `https://dummyjson.com/products/category/mens-shoes`. Local catalog assets are separate from the network catalog. If a network request fails, the app can restore cached data or offer Retry. The products, prices and stock are demonstration data.

## Main dependencies

`provider`, `flutter_bloc`, `equatable`, `http`, `shared_preferences`, `flutter_secure_storage`, `cryptography`, `image_picker`, `geolocator`, `permission_handler` and `path_provider`. Exact constraints are in [pubspec.yaml](pubspec.yaml).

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

Real screenshots captured on a physical Android 14 device. The iOS build has not been verified on an iPhone. All captures below show the running app in dark mode.

| Product catalog | Product details and gallery | Favorites |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01-catalog.jpg" width="230" alt="Product catalog"> | <img src="docs/screenshots/02-product-details.jpg" width="230" alt="Product details and gallery"> | <img src="docs/screenshots/03-favorites.jpg" width="230" alt="Favorites"> |

| Shopping cart | Notes, Secure Vault and dark theme |
| :---: | :---: |
| <img src="docs/screenshots/04-cart.jpg" width="230" alt="Shopping cart"> | <img src="docs/screenshots/05-settings-dark.jpg" width="230" alt="Notes, Secure Vault and dark theme"> |

## Course documentation

- [Defense checklist](docs/DEFENSE_CHECKLIST.md)
- [Rubric mapping (Russian)](RUBRIC_RU.md)
- [Technical defense notes (Russian)](DEFENSE_RU.md)

## Source history and credits

The supplied archive identifies prior source history from `beka5995/IOS-Sneakers`. Existing source documentation and [photograph credits](IMAGE_ASSETS.md) are retained. This branch preserves its existing GitHub history; the final archive is imported as a new snapshot, not represented as a series of original personal development commits.
