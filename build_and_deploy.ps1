# Script to build Flutter web and move it to FastAPI static folder

$root = Get-Location
$frontend = Join-Path $root "frontend"
$backend = Join-Path $root "backend"
$static = Join-Path $backend "static"

Write-Host "--- 1. Building Flutter Web ---" -ForegroundColor Cyan
Set-Location $frontend
flutter build web --release

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter build failed!" -ForegroundColor Red
    Set-Location $root
    exit 1
}

Write-Host "--- 2. Cleaning backend/static folder ---" -ForegroundColor Cyan
if (Test-Path $static) {
    Remove-Item -Path "$static\*" -Recurse -Force
} else {
    New-Item -ItemType Directory -Path $static
}

Write-Host "--- 3. Copying build files to backend/static ---" -ForegroundColor Cyan
Copy-Item -Path "$frontend\build\web\*" -Destination $static -Recurse -Force

Write-Host "--- DONE! ---" -ForegroundColor Green
Write-Host "You can now run the server:" -ForegroundColor Yellow
Write-Host "cd backend; uvicorn app.main:app --reload" -ForegroundColor White

Set-Location $root
