# GF Tracker – Flutter

Flutter UI starter matching the native Java project design and feature specification.

## Included
- Pastel / translucent-card dashboard.
- Multi-device registration UI (in-memory prototype).
- All requested interval choices: manual, 1, 5, 20, 30 minutes, 1, 2, 5 and 24 hours.
- Per-device interval field and tracking state.
- Location accuracy caution.

## Not yet wired
SMS sending/receiving, native Android SMS permissions, persistent Room/SQLite storage, background scheduling, Google Maps rendering, and XTGPS integration are not implemented in this UI starter. The SMS buttons deliberately show an explanatory message rather than pretending to send messages.

## Run
Install Flutter, then:
    flutter pub get
    flutter run

## Next implementation stage
Add Android platform-channel methods for SMS send/receive and a native foreground service for reliable background scheduling; persist devices, schedules, messages and locations using SQLite (e.g. sqflite) or Drift; then add Google Maps integration and API key configuration.

## Android constraints
Android may restrict SMS permissions and background work. Exact scheduling is not guaranteed by ordinary Dart timers. For active tracking, use an Android foreground service and respect notification, battery-optimization and SMS permission requirements. Dual-SIM sending requires selecting the intended subscription.
