# Setup Guide

Updated: 31 December 2026

**There is no application to run yet.** Section 1 can be prepared now. Section 3 describes the intended commands and will be corrected and tested in Sprint 1.

## 1. Tools

Checked on the project computer (Windows 11, i5-12450HX, 11.7 GB RAM):

| Tool | Found | Action |
|---|---|---|
| Git, GitHub CLI | Yes | None |
| Node.js | 24.12.0 | None |
| Flutter | 3.50.3 | None |
| Java | 17.0.13 | Confirm with the Android build |
| Android SDK | **Missing** | Install to `S:\dev\android-sdk`, where `ANDROID_HOME` already points |
| PostgreSQL | 17.12, running on port 5432 | pgvector is **missing** (OD-06) |
| Docker | **Missing** | Install if OD-06 option A is approved |
| Mac / Xcode | Not available on Windows | OD-07 |

Drive C: has about 6 GB free and S: about 105 GB. Keep the Android SDK, emulators, Gradle cache and Docker data on S:. Free some space on C: first.

A Docker database must use a port other than 5432 while the existing PostgreSQL is running.

## 2. Secrets

- Copy `.env.example` to `.env` (from Sprint 1). Never commit `.env`.
- The Flutter app receives only public values, such as the API address.
- If a key is exposed, replace it immediately.

The variable list is in [16-environment-configuration.md](../04-engineering/16-environment-configuration.md). If OD-01 and OD-02 are approved, speech and text will use the same Groq key.

## 3. Intended commands (not yet available)

```text
docker compose -f infra/docker-compose.yml up -d

cd apps/api
npm install
npm run migrate
npm run start:dev       # API
npm run start:worker    # worker, in a second terminal
npm test

cd apps/mobile
flutter pub get
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` is the computer's address as seen from the Android emulator. A real phone needs the computer's network address.
