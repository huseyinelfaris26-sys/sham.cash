# SHAM.CASH

This repository contains a Flutter client and a read-only Node.js demo API.
The demo balance is **not real money** and must not be used to represent a
verified account balance.

## Repository layout

- `flutter_app/` - Flutter client source.
- `backend/` - demo-only API; it has no login, payment, or balance-changing
  endpoints.
- `legacy-android/` - the previous native Android WebView app, kept for
  reference.
- `archive/` - the backend source archive that was previously at the root.

## Run the demo API

Requires Node.js 18 or newer.

```sh
cd backend
npm test
npm start
```

The API listens on port `5000` by default. `GET /api/v1/demo/balance` returns
the fixed **demo** balance of `45,000,000.00 USD`. `GET /health` checks
availability. The API is read-only and does not create or alter financial
accounts.

## Run the Flutter client

Requires the Flutter SDK. From `flutter_app`, generate the Android runner once:

```sh
flutter create --project-name sham_cash --platforms android .
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

`10.0.2.2` routes to the host machine from the Android emulator. For a physical
device, set `API_BASE_URL` to the host's reachable address. For a deployed API,
use its HTTPS URL. The client fails visibly if the API is unavailable or does
not identify its response as demo data.

The Flutter SDK and a deployed API host are not included in this repository.
