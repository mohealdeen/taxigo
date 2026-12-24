# TaxiGo

TaxiGo is a Flutter-based passenger app prototype. The passenger experience explores how someone can select a pickup, search for a destination, compare vehicles and follow a simulated trip. It supports Arabic and English.

**Status:** Phase 1 is in development. The working prototype is on [`feat/phase-1-foundation`](https://github.com/mohealdeen/taxigo/tree/feat/phase-1-foundation), with [pull request #1](https://github.com/mohealdeen/taxigo/pull/1) still open. The default branch is the initial project foundation.

## Passenger preview

Original Chromium test captures from [revision `63c9344`](https://github.com/mohealdeen/taxigo/commit/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64). All displayed rides, fares and driver details are simulated.

<p align="center">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/04-01-home.webp" alt="Arabic passenger home" width="205">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/09-05-route-vehicles.webp" alt="Vehicle selection" width="205">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/16-13-in-progress.webp" alt="Simulated trip progress" width="205">
</p>

[Full screenshot gallery](https://github.com/mohealdeen/taxigo/blob/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/README.md)

## Run the passenger app

Install Git, Flutter 3.41.9 and Chrome. From an empty working directory:

```powershell
git clone --branch feat/phase-1-foundation --single-branch https://github.com/mohealdeen/taxigo.git
cd taxigo/taxigo
flutter pub get --enforce-lockfile
flutter run -d chrome --web-port 7350
```

The default build uses local demo assets and a simulation, so it does not require a live dispatch backend. See the [passenger app instructions](https://github.com/mohealdeen/taxigo/blob/feat/phase-1-foundation/taxigo/README.md) for configuration and map limitations.

## Technologies and checks

Flutter, Dart, Riverpod, Flutter Map and GoRouter. The Phase 1 PR also includes a driver prototype, shared UI and an operations dashboard/API foundation.

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub --no-web-resources-cdn
```

The [Phase 1 PR](https://github.com/mohealdeen/taxigo/pull/1) records analysis, unit/widget tests, web builds and browser checks, including Arabic mobile layouts and the booking lifecycle.

## Limits

This is not a launched taxi service. Matching, tracking, fares, payments, driver identity and accounts are simulated. Real dispatch, production authentication and payments are separate work. There is no live AI integration in this prototype.

Developed by Mohe Aldeen Abo Harb.
