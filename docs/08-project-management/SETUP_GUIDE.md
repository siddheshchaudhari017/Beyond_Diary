# Setup Guide

Updated: 31 December 2026

## 1. Tools

| Tool | Version | On the project computer |
|---|---|---|
| Node.js | 24.15 or later in the 24 line recommended | 24.12.0 works, but one build tool prints a version warning |
| Flutter | 3.50.3 | Installed |
| Java | 17 | Installed |
| Docker Desktop | Current | **Not installed** |
| Android SDK | Current | **Not installed** |

Drive C: is nearly full. Keep large tools on S:.

### Docker (administrator needed)

1. Free some space on C:.
2. In an administrator PowerShell, run `wsl --install --no-distribution`, then restart.
3. Install Docker Desktop, start it and accept its terms.
4. In Docker's settings, under Resources, move the disk image to S:.

### Android SDK

1. Download "Command line tools only" for Windows from the [Android Studio page](https://developer.android.com/studio#command-line-tools-only).
2. Extract it so that `S:\dev\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat` exists. `ANDROID_HOME` already points to `S:\dev\android-sdk`.
3. Run `S:\dev\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat "platform-tools"`.
4. Run `flutter doctor --android-licenses`, and read and accept the licences.
5. Run `flutter doctor`. It names any other package to install.

## 2. Configuration

From the repository folder:

```powershell
Copy-Item .env.example .env
```

The development defaults work without any keys. Never commit `.env`. The Flutter app receives only public values.

## 3. Database

```powershell
docker compose -f infra/docker-compose.yml up -d
cd apps/api
$env:DATABASE_URL = "postgres://beyond:beyond@localhost:5433/beyonddiary"
npm run test:db
```

It uses port 5433, because PostgreSQL already uses 5432 on the project computer. Test emails will appear at http://localhost:8025.

This section has not been tested yet, because Docker is not installed.

## 4. Server

```powershell
cd apps/api
npm ci
npm run start:dev       # API: http://localhost:3000/health
npm run start:worker    # second terminal
```

| Check | Command |
|---|---|
| Unit tests | `npm test` |
| API tests | `npm run test:api` |
| Lint, types, formatting | `npm run lint`, `npm run typecheck`, `npm run format:check` |
| Build | `npm run build` |

`npm run format` fixes formatting. Stop the watch commands before `npm run build`, because both use the `dist` folder.

## 5. Mobile app

```powershell
cd apps/mobile
flutter pub get
flutter analyze
flutter test                      # on macOS or Linux add: --exclude-tags golden
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` is this computer as seen from the Android emulator. A real phone needs the computer's network address. `flutter run` is untested until the Android SDK is installed.
