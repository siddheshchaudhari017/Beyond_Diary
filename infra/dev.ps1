<#
Starts everything the server side needs on the project computer: database,
test inbox, API and worker. Run it from anywhere:

  powershell -ExecutionPolicy Bypass -File infra\dev.ps1

The API and worker open in their own windows. Close those windows to stop them.
#>
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$api = Join-Path $repo 'apps\api'
$postgres = 'S:\dev\pg\Library\bin'
$data = 'S:\dev\pg-data'
$mailpit = 'S:\dev\mailpit\mailpit.exe'

if (-not (Test-Path "$repo\.env")) {
  Copy-Item "$repo\.env.example" "$repo\.env"
  Write-Host 'Created .env from .env.example'
}

& "$postgres\pg_isready.exe" -q -h 127.0.0.1 -p 5433
if ($LASTEXITCODE -ne 0) {
  # A separate process, so the database keeps running after this window closes.
  Start-Process "$postgres\pg_ctl.exe" -WindowStyle Hidden -Wait `
    -ArgumentList "-D $data -l $data\server.log -w start"
  & "$postgres\pg_isready.exe" -q -h 127.0.0.1 -p 5433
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

foreach ($process in 'start:dev', 'start:worker') {
  Start-Process powershell -WorkingDirectory $api `
    -ArgumentList "-NoExit -Command npm run $process"
}

Write-Host 'API:        http://localhost:3000/ready'
Write-Host 'API pages:  http://localhost:3000/docs'
Write-Host 'Test inbox: http://localhost:8025'
