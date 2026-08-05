# Veegil

Flutter banking app for the Veegil Technologies Mobile Developer role.

**ASHIMOLOWO KAROHUNWI**

## Overview

Veegil talks to the hosted Bank Dump API. You can sign up and log in with a phone number (used as the account number), see your balance, deposit, transfer to other users, browse transaction history, and view deposit/withdrawal charts.

Auth is Bearer JWT. Deposit, withdraw, and transfer requests send an `Idempotency-Key` so retries stay safe.

## API

- Base: `https://bankapi.veegil.com/api/v1`
- Spec: `https://bankapi.veegil.com/openapi.json`
- Health: `https://bankapi.veegil.com/health`

## Run

Needs Flutter 3.8+ (`flutter doctor -v`).

```bash
flutter pub get
flutter run
```

Optional test account:

| | |
|---|---|
| Phone | `08100177435` |
| Password | `password` |

## Download APK

Release build: [Download app-release.apk](https://drive.google.com/uc?export=download&id=1iYiOHbeE2XIr7RIeswVnQ2SfrJCdoNEp)

If the direct link asks for a confirmation, use this Drive page instead: [app-release.apk on Google Drive](https://drive.google.com/file/d/1iYiOHbeE2XIr7RIeswVnQ2SfrJCdoNEp/view?usp=sharing)

## Build APK locally

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Layout

- `lib/core/` — API client, models, services
- `lib/providers/` — auth, wallet, theme, UI state
- `lib/screens/` — app screens
- `lib/widgets/` — shared UI
- `lib/theme/` — colors, typography, palette
