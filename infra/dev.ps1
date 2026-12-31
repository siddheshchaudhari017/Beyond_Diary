<#
Starts everything the server side needs on the project computer: database,
test inbox, API and worker. Run it from anywhere:

  powershell -ExecutionPolicy Bypass -File infra\dev.ps1

The API and worker open in their own windows. Close those windows to stop them.

-Light is for looking at the app on a computer with little memory. It runs the
code as it was last built, without watching for changes, and also serves the
built web preview at http://localhost:5050. It uses no windows; its logs are in
S:\dev\logs. Double-click infra\start-app.cmd to start or restart it, and
infra\stop-app.cmd to stop it.
#>
param([switch]$Light, [switch]$Stop)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$api = Join-Path $repo 'apps\api'
$postgres = 'S:\dev\pg\Library\bin'
$data = 'S:\dev\pg-data'
$mailpit = 'S:\dev\mailpit\mailpit.exe'
$web = 'S:\dev\beyond-diary-web-preview\build\web'
$logs = 'S:\dev\logs'

if ($Light -or $Stop) {
  # Only the processes that -Light starts, recognised by their exact commands.
  Get-CimInstance Win32_Process -Filter "Name='node.exe'" |
    Where-Object { $_.CommandLine -match '--enable-source-maps dist/(main|worker)\.js|infra\\serve-web\.mjs' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
  Start-Sleep -Seconds 1
}
if ($Stop) {
  Write-Host 'Beyond Diary is stopped.'
  exit
}

if (-not (Test-Path "$repo\.env")) {
  Copy-Item "$repo\.env.example" "$repo\.env"
  Write-Host 'Created .env from .env.example'
}

& "$postgres\pg_isready.exe" -q -h 127.0.0.1 -p 5433
if ($LASTEXITCODE -ne 0) {
  # A separate process, so the database keeps running after this window closes.
  # Not -Wait: that would also wait for the database, which never ends.
  Write-Host 'Starting the database. This can take a minute after a restart.'
  Start-Process "$postgres\pg_ctl.exe" -WindowStyle Hidden `
    -ArgumentList "-D $data -l $data\server.log start"
  for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep -Seconds 1
    & "$postgres\pg_isready.exe" -q -h 127.0.0.1 -p 5433
    if ($LASTEXITCODE -eq 0) { break }
  }
  if ($LASTEXITCODE -ne 0) { throw "The database did not start. See $data\server.log" }
}

if (-not (Get-Process mailpit -ErrorAction SilentlyContinue)) {
  Start-Process $mailpit -WindowStyle Hidden `
    -ArgumentList '--listen 127.0.0.1:8025 --smtp 127.0.0.1:1025'
  Start-Sleep -Seconds 2
  if (-not (Get-Process mailpit -ErrorAction SilentlyContinue)) {
    Write-Warning 'The test inbox did not start. Another program may use port 8025 or 1025. Run this script again.'
  }
}

Push-Location $api
try {
  npm run -s db:migrate
  if ($LASTEXITCODE -ne 0) { throw 'The database could not be updated' }
}
finally { Pop-Location }

function Test-Port($port) {
  [bool](Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)
}

if (Test-Port 3000) {
  Write-Host 'The API is already running. Close its window and the worker window first to restart them.'
}
elseif ($Light) {
  if (-not (Test-Path "$api\dist\main.js")) {
    Push-Location $api
    try { npm run -s build } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { throw 'The API could not be built' }
  }
  New-Item -ItemType Directory -Force $logs | Out-Null
  foreach ($file in 'main', 'worker') {
    Start-Process node -WorkingDirectory $api -WindowStyle Hidden `
      -ArgumentList "--enable-source-maps dist/$file.js" `
      -RedirectStandardOutput "$logs\$file.log" -RedirectStandardError "$logs\$file-errors.log"
  }
}
else {
  foreach ($process in 'start:dev', 'start:worker') {
    Start-Process powershell -WorkingDirectory $api `
      -ArgumentList "-NoExit -Command npm run $process"
  }
}

if ($Light) {
  if (-not (Test-Path "$web\index.html")) { throw "The web preview is not built: $web" }
  if (-not (Test-Port 5050)) {
    Start-Process node -WindowStyle Hidden `
      -ArgumentList "`"$PSScriptRoot\serve-web.mjs`" `"$web`" 5050"
  }
  for ($i = 0; -not (Test-Port 3000) -and $i -lt 30; $i++) { Start-Sleep -Seconds 1 }
  if (-not (Test-Port 3000)) { throw "The API did not start. See $logs" }
  Write-Host 'App:        http://localhost:5050'
}
Write-Host 'API:        http://localhost:3000/ready'
Write-Host 'API pages:  http://localhost:3000/docs'
Write-Host 'Test inbox: http://localhost:8025'
