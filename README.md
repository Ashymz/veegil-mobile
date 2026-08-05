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

## Release APK

```bash
flutter build apk --release
```

Put the APK in the repo or link it from the README before you submit on GitLab.

## Layout

- `lib/core/` — API client, models, services
- `lib/providers/` — auth, wallet, theme, UI state
- `lib/screens/` — app screens
- `lib/widgets/` — shared UI
- `lib/theme/` — colors, typography, palette
