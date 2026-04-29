# Context-Aware Recipe Discovery

A Flutter app built for the IVTEX Corporate Solutions recruitment assignment.

## Features

- **Smart Discovery** — time-based meal suggestions (Breakfast / Lunch / Dinner) + location-based cuisine recommendations
- **Search** — debounced real-time search via TheMealDB API
- **Offline-First** — favorites persisted with Hive, images cached, graceful no-internet states
- **Scheduled Notifications** — 8 AM breakfast, 2 PM lunch, 7 PM dinner reminders
- **Polished UI** — shimmer loaders, animated favourite heart, Hero transitions, Snackbar error states

## Tech Stack

| Layer | Choice |
|---|---|
| State Management | Riverpod 2.x |
| Architecture | Clean Architecture (domain / data / presentation) |
| Networking | Dio + TheMealDB public API |
| Local Storage | Hive |
| Location | Geolocator + Geocoding |
| Notifications | flutter_local_notifications + timezone |

## CI/CD

GitHub Actions pipeline on every push to `main`:

1. `flutter analyze` — static analysis
2. `flutter test` — unit & widget tests
3. `flutter build apk --release` — release APK
4. On version tags (`v*.*.*`) → automatically publishes a **GitHub Release** with the APK attached

## Getting Started

```bash
flutter pub get
flutter run
```

## Build APK locally

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Release a new version

```bash
git tag v1.0.0
git push origin v1.0.0
# GitHub Actions will build and publish the release automatically
```
