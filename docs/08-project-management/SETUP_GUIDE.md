# Setup Guide

Updated: 31 December 2026

## Quick start on the project computer

| Goal | Do this |
|---|---|
| See the app in a browser | Double-click `infra\start-app.cmd`; stop it with `infra\stop-app.cmd` |
| Develop the server | `powershell -ExecutionPolicy Bypass -File infra\dev.ps1` |

| Page | Address |
|---|---|
| App | http://localhost:5050 |
| Test inbox, where email codes arrive | http://localhost:8025 |
| API reference | http://localhost:3000/docs |

`start-app.cmd` uses little memory because it runs the last build. After changing the app, rebuild the copy it shows:

```powershell
$env:TMP='S:\dev\tmp'; $env:TEMP='S:\dev\tmp'
cd apps\mobile
Copy-Item lib,assets,pubspec.yaml,pubspec.lock,l10n.yaml S:\dev\beyond-diary-web-preview -Recurse -Force
cd S:\dev\beyond-diary-web-preview
flutter build web --profile --no-wasm-dry-run --dart-define=API_BASE_URL=http://localhost:3000
```

After changing the server, run `stop-app.cmd`, then `npm run build` in `apps\api`, then `start-app.cmd`. Do not build the app and run the database tests at the same time: this computer runs out of memory.

### An account with several months of entries

With the database running, in `apps\api`:

```powershell
npm run build
npm run seed
```

It fills `demo.diary@example.com`, for development only, and prints a new password each time. It never touches other accounts. The worker then writes the book within a few minutes.

### Real AI

Without keys, entries can be saved in the user's own words and search compares words only. For the rest, put `GROQ_API_KEY` and `COHERE_API_KEY` in `.env`, then run `stop-app.cmd` and `start-app.cmd`. Diary text is then sent to those companies.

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

### On the project computer: portable PostgreSQL

Installed in `S:\dev\pg`, with its data in `S:\dev\pg-data`. It needs no Docker or administrator rights. Start it after each restart of the computer:

```powershell
S:\dev\pg\Library\bin\pg_ctl.exe -D S:\dev\pg-data -l S:\dev\pg-data\server.log start
```

To stop it, replace the end with `stop`. It is PostgreSQL 16, because no ready-made Windows pgvector exists for 17. Avoid SQL that only 17 supports.

### A hosted database such as Neon (untested)

Put its **direct** connection address, not the pooled one, in `DATABASE_URL` in your own `.env`. The job queue needs a direct connection. Never share the address in chat or commit it. The automated tests create and delete databases, so keep them on the local one.

### Elsewhere: Docker (untested)

```powershell
docker compose -f infra/docker-compose.yml up -d
```

Both use port 5433 and the address in `.env.example`.

### Create or update the tables

```powershell
cd apps/api
npm run db:migrate
```

| Task | Command |
|---|---|
| Database tests, each in its own temporary database | `$env:DATABASE_URL = "postgres://beyond:beyond@localhost:5433/beyonddiary"; npm run test:db` |
| Refresh the table types after a new migration | The same variable, then `npm run db:types` |

## 4. Server

```powershell
cd apps/api
npm ci
npm run start:dev       # API: http://localhost:3000/health
npm run start:worker    # second terminal; needs the database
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
flutter test -j 1                 # one at a time saves memory; on macOS or Linux add: --exclude-tags golden
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` is this computer as seen from the Android emulator. A real phone needs the computer's network address. `flutter run` is untested until the Android SDK is installed.
